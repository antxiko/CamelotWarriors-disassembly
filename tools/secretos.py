#!/usr/bin/env python3
"""Los fallos y curiosidades que se leen en el listado, comprobados ejecutandolos en el emulador.

    secretos.py          los pasa todos y guarda work/secretos.json
"""
import json
import os
import pickle
import sys

import coteja as C
import formatos as F
import juega as J
import maquina as M
import reglas as R
import solucion as S


def tramos():
    return pickle.load(open(S.GUARDA, "rb"))


def en(k):
    m = M.Maquina()
    m.vuelve(tramos()[k]["antes"])
    m.cinta_puesta = True
    return m


def indice(sala, meta):
    for k, t in enumerate(tramos()):
        q = t["meta"][0] if isinstance(t["meta"], tuple) else t["meta"]
        if t["sala"] == sala and q == meta:
            return k
    raise KeyError((sala, meta))


def tecla_m():
    """0xAA3F: con la musica puesta, la M baja el volumen hasta 1 y lo vuelve a subir hasta 15."""
    m = C.partida()
    m.mem[0xEEC2], m.mem[0xEE7C] = 0x1C, 1
    m.hasta_pc(M.BUCLE, tope=900)
    m.pulsa("m")
    v = []
    m.cuadros(130, lambda q: v.append(q.mem[0xAA09]))
    return dict(minimo=min(v), maximo=max(v), primeros=v[:12:2])


def tecla_f1():
    """0xB717: F1 abandona la partida y vuelve al cargador (0xCA86)."""
    m = C.entra(1)
    m.pulsa("f1")
    return dict(cuadros=m.hasta_pc(0xCA86, tope=200))


def tono_b():
    """0xB2D6: `ld a,l` donde hacia falta `ld l,a`. El periodo del canal B sale de L, que es la direccion de la tabla."""
    m = J.coloca(C.partida(), 0x10, 20, 127)
    m.mem[0xEE83] = 0
    J.juega(m, [(0, 0)] * 6)
    esc = []

    def ve(q):
        esc.extend(x for x in q.psg_cuadro if x[1] in (2, 4))
    J.juega(m, [(1, 0)] + [(0, 0)] * 44, cada=ve)
    b, c = [v for _, r, v in esc if r == 2], [v for _, r, v in esc if r == 4]
    return dict(canal_b=b, canal_c=c)


def sale_por_abajo():
    """0xC698: la y pasa de 2 o 3 a 0xFE o 0xFF en un paso de salto y la sala que toca es la de abajo. En la 17 es la 1."""
    k = indice(0x17, 0x19)
    m = en(k)
    g = S.busca(J.desde(m), ("sala", 1), tope=500, paso=4)
    if not g:
        return dict(guion=None)
    r = J.juega(m, g)
    return dict(pasadas=len(g), sala=m.mem[0xEEC2], y_al_salir=0xFF, fin=str(r))


def sin_espada():
    """0xB1E7: en las salas 0D y 14 no se mira la espada y espada_acierta (0xEE64) conserva el ultimo valor. Aqui se pone a 1 a
    mano antes de entrar: solo vale 1 al salir de una sala si se ha matado a sus enemigos y el ultimo ha sido el de la prueba.
    Con 0, los enemigos siguen."""
    r = {}
    for n, x, y in ((0x0D, 200, 31), (0x14, 170, 47)):
        for v in (0, 1):
            m = C.partida()
            m.mem[0xEE64] = v
            J.coloca(m, n, x, y)
            m.mem[0xEE83] = 0
            m.pasada()
            r["%02X con %d" % (n, v)] = [m.vdp.vram[0x1B30 + 16 * i] for i in range(m.mem[0x4DC0])]
    return r


def espada_y_suelo():
    """0xB1F0: la hoja alcanza a un enemigo cuya y este entre la del caballero - 2 y + 22. Los de un sprite de alto que andan por su
    mismo suelo quedan 32 mas abajo."""
    m = J.coloca(C.partida(), 1, 100, 135)
    m.mem[0xEE83] = 0
    v = m.vdp.vram
    J.juega(m, [(0, 0)] * 3)
    r = dict(y_caballero=m.mem[0xEE46], y_bola=v[0x1B30])
    juntos = 0
    for k in range(400):
        J.juega(m, [(0, 1 if k // 8 % 2 else 0)])
        if v[0x1B2C] < 0xC0 and abs(v[0x1B2D] - v[0x1B31]) < 10:
            juntos += 1
    return dict(r, hoja_encima_de_su_x=juntos, sigue=v[0x1B30] != 0xD1)


def entrada_mortal():
    """0xC774: al morir se vuelve a la sala con el mismo estado con que se entro, salto incluido. Si esa entrada acaba siempre
    encima de un enemigo, se repite hasta gastar las vidas."""
    k = indice(3, 2)
    m = en(k)
    vive, S.vive = S.vive, lambda q, pasadas=90: not vive(q, pasadas)
    try:
        g, _ = S.busca_movil(m, 7, 2)
    finally:
        S.vive = vive
    if not g:
        return dict(guion=None)
    m = en(k)
    for d, b in g:
        S.una(m, d, b)
    donde = (m.mem[0xEE45], m.mem[0xEE46])
    vidas = [m.mem[0xEE84]]
    muertes = []
    while m.mem[0xEE84]:
        m.pulsa()
        n = 0
        while True:
            m.hasta_pc(M.BUCLE + 2, tope=600)
            m.hasta_pc(M.BUCLE, 0xA00C, tope=900)
            n += 1
            if m.pc == 0xA00C or n > 200:
                break
        if n > 200:
            break
        muertes.append(n)
        vidas.append(m.mem[0xEE84])
        m.hasta_pc(0xA437, tope=600)
        J.tecla(m)
        if m.mem[0xEE84]:
            m.hasta_pc(M.BUCLE, tope=900)
    if not m.mem[0xEE84]:                                              # sin vidas: pantalla de carga y otra vez el menu
        m.hasta_pc(M.TITULO, tope=900)
    return dict(entra=donde, vidas=vidas, pasadas_hasta_morir=muertes, vuelve_al_menu=m.pc == M.TITULO)


def altares():
    """Sin el objeto, desde la entrada de la 1D no hay modo de llegar a la 1E: solo se vuelve a la 1C."""
    k = indice(0x1D, "altar")
    j = J.desde(en(k))
    j.altar = 0
    f, t, n = S.explora(j, 420, True, paso=4)
    return dict(salidas=[str(x) for x in f], pasadas=t)


def salto_registros():
    """0xBFC4: escribe_psg lee once valores y la tabla trae diez: el registro 13 recibe 0xF5, el `push af` de detras."""
    m = J.coloca(C.partida(), 0x10, 20, 60)
    m.mem[0xEE83] = 0
    v = []

    def ve(q):
        v.extend(x[2] for x in q.psg_cuadro if x[1] == 13)
    J.juega(m, [(0, 0)] * 40, cada=ve)
    return dict(registro_13=v)


DUDOSOS = {"spr_sin_sala_1": (0x5CC0, 0x5E40), "spr_sin_sala_2": (0x5EC0, 0x5FC0), "dib_690E": (0x690E, 0x6920), "dib_69B2": (0x69B2, 0x69BC),
           "dib_6A24": (0x6A24, 0x6A36), "dib_6BE6": (0x6BE6, 0x6BF0), "dib_7010": (0x7010, 0x7032), "dib_705A": (0x705A, 0x7064),
           "dib_7086": (0x7086, 0x7090), "dib_7830": (0x7830, 0x783A), "dib_7981": (0x7981, 0x7995)}


def lecturas():
    """Lo que ninguna sala pide, lo lee alguien? Se apunta cada lectura de memoria en la demostracion entera y en la solucion
    entera, hasta el mensaje final."""
    leido = bytearray(0x10000)

    class Vigila(M.Maquina):
        def _leer(self, d):
            leido[d & 0xFFFF] = 1
            return self.mem[d & 0xFFFF]

        def _truco(self, pc):
            if pc == 0x005C:
                for i in range(self.bc):
                    leido[(self.hl + i) & 0xFFFF] = 1
            return super()._truco(pc)
    m = Vigila()
    m.vuelve(M.carga().guarda())
    m.cinta_puesta = True
    m.pulsa()
    m.hasta_pc(0xCA86, tope=9000)
    ts, pasadas = tramos(), 0
    for t in ts:
        m.vuelve(t["antes"])
        m.cinta_puesta = True
        for d, b in t["guion"]:
            J.mando(m, d, b)
            m.hasta_pc(M.BUCLE + 2, tope=600)
            m.hasta_pc(M.BUCLE, 0xB3D5, 0xB842, tope=1500)
            pasadas += 1
    m.pulsa()
    m.hasta_pc(0xA437, tope=3000)
    r = {n: sum(leido[a:b]) for n, (a, b) in DUDOSOS.items()}
    r["testigo_sprites"] = sum(leido[0x58C0:0x5CC0])
    r["testigo_bombilla"] = sum(leido[0x6100:0x6132])
    r["musica_1voz"] = sum(leido[0xAB58:0xABCF])
    r["pasadas"] = pasadas
    return r


TODOS = dict(tecla_m=tecla_m, tecla_f1=tecla_f1, tono_b=tono_b, salto_registros=salto_registros, sale_por_abajo=sale_por_abajo,
             sin_espada=sin_espada, espada_y_suelo=espada_y_suelo, entrada_mortal=entrada_mortal, altares=altares, lecturas=lecturas)

if __name__ == "__main__":
    ruta = os.path.join(F.RAIZ, "work", "secretos.json")
    r = json.load(open(ruta)) if os.path.exists(ruta) else {}
    for n in sys.argv[1:] or TODOS:
        r[n] = TODOS[n]()
        print(n, r[n], flush=True)
        json.dump(r, open(ruta, "w", encoding="utf-8"), indent=1)
