#!/usr/bin/env python3
"""Los GIF, jugados en el emulador con las teclas y al ritmo del MSX europeo (50 cuadros por segundo).

    solucion_mundo_N   la partida de tools/solucion.py, entera, repartida en los cuatro mundos
    los demas          trozos de esa partida, o escenas propias. Las que cambian memoria lo dicen en ESCENAS y en el informe

Uso: escenas.py <carpeta> [nombre...]
"""
import os
import pickle
import sys

import coteja as C
import juega as J
import maquina as M
import solucion as S
from camara import Camara

BORDE = 8


def tramos():
    return pickle.load(open(S.GUARDA, "rb"))


def sala_de(t):
    return t["meta"][0] if isinstance(t["meta"], tuple) else t["meta"]


def maquina(foto=None):
    m = M.Maquina()
    m.cinta_puesta = True
    if foto:
        m.vuelve(foto)
        m.cinta_puesta = True
    return m


def pasa(m, c, d=0, b=0):
    """Una pasada, con foto al final. Si el juego se para a esperar una tecla, se la da un segundo despues."""
    J.mando(m, d, b)
    m.hasta_pc(M.BUCLE + 2, tope=900, cada=c.cuadro)
    while True:
        m.hasta_pc(M.BUCLE, 0xB3D5, 0xA437, 0xB842, tope=1500, cada=c.cuadro)
        if m.pc == M.BUCLE:
            break
        if m.pc == 0xB842:
            return "final"
        c.foto()
        m.pulsa()
        m.cuadros(60, c.cuadro)
        J.tecla(m, c.cuadro)
    c.foto()


def recorre(m, c, ts, desde=0, hasta=None):
    """Juega los guiones de esos tramos, seguidos."""
    for k, t in enumerate(ts):
        g = t["guion"]
        a, b = (desde if k == 0 else 0), (hasta if k == len(ts) - 1 else None)
        if k == 0:
            m.vuelve(t["antes"])
            m.cinta_puesta = True
            c.activa = False
            for d, bo in g[:a]:
                pasa(m, c, d, bo)
            c.activa = True
            c.cuadro0, c.vista = m.cuadro, m.cuadro
            c.foto()
        for d, bo in g[a:b]:
            if pasa(m, c, d, bo) == "final":
                return "final"
        m.pulsa()


def guarda(c, d, nombre, z=1, tope=0, espera=50):
    n, s = c.gif(os.path.join(d, nombre + ".gif"), z, espera, tope)
    print("%-28s %4d imagenes, %5.1f s, %d KB" % (nombre, n, s, os.path.getsize(os.path.join(d, nombre + ".gif")) // 1024), flush=True)


# ------------------------------------------------ la solucion
def mundo(k):
    """Los tramos de cada mundo: el altar cierra el 2 y el 3; el primero acaba al bajar al agua."""
    ts = tramos()
    cortes = [0]
    for i, t in enumerate(ts):
        s = sala_de(t)
        if (len(cortes) == 1 and s == 7) or (s == "altar" and t["sala"] in (0x0A, 0x12, 0x1D)):
            cortes.append(i + 1)
    return ts[cortes[k - 1]:cortes[k]]


def solucion(d, k):
    m = maquina()
    c = Camara(m)
    fin = recorre(m, c, mundo(k))
    if fin == "final":
        final_de(m, c)
    guarda(c, d, "solucion_mundo_%d" % k)


def final_de(m, c):
    """La sala 1E: dos segundos, cuatro timbrazos, los ojos y el mensaje, que espera una tecla."""
    m.pulsa()
    m.hasta_pc(0xA437, tope=3000, cada=lambda q: c.foto())
    c.foto()
    m.cuadros(200, None)
    c.foto()


# ------------------------------------------------ escenas cortas
def corto(d, nombre, busca, antes=40, despues=40, borde=0, tope=0):
    """El tramo que cumple busca(t): sus ultimas pasadas y las primeras del siguiente."""
    ts = tramos()
    i = next(n for n, t in enumerate(ts) if busca(t))
    m = maquina()
    c = Camara(m, borde)
    r = [ts[i]] + ([ts[i + 1]] if i + 1 < len(ts) else [])
    fin = recorre(m, c, r, max(0, len(ts[i]["guion"]) - antes), despues if len(r) > 1 else None)
    if fin == "final":
        final_de(m, c)
    guarda(c, d, nombre, tope=tope)


def quieto(n, pasadas, d, nombre, colision=0, borde=0, x=None, y=None, rana=0, izq=0, guion=None, objetos=(0, 0, 0, 0), previo=0):
    """Una sala vista sin moverse, o con un guion corto. Con colision=0 se pone a 0 la variable colisiones (0xEE83)."""
    m = J.coloca(C.partida(), n, x, y, izq, rana, objetos) if x is not None else C.entra(n, objetos=objetos)
    m.mem[0xEE83] = colision
    c = Camara(m, borde)
    c.activa = False
    for _ in range(previo):
        pasa(m, c)
    c.activa = True
    c.cuadro0, c.vista = m.cuadro, m.cuadro                            # sin foto antes de la primera pasada: los enemigos de
    for d_, b in (guion or [(0, 0)] * pasadas):
        pasa(m, c, d_, b)                                              # cuatro sprites aun no tienen puestos sus dibujos
    guarda(c, d, nombre)


def demostracion(d):
    """Nadie toca nada en el menu: 29 salas, 40 pasadas de cada una (0xB85E). De ella sale tambien un GIF por sala."""
    m = M.carga()
    m.cinta_puesta = True
    m.pulsa()
    c = Camara(m)
    c.foto()
    m.hasta_pc(0xB85E, tope=2000)
    c.cuadro0 = c.vista = m.cuadro
    n = 0
    salas = {}
    while True:
        m.hasta_pc(0xB899, 0xB8BA, 0xCA86, tope=900, cada=c.cuadro)
        if m.pc == 0xCA86 or (m.pc == 0xB899 and m.mem[0xEEC2] == 0x1E):
            break
        if m.pc == 0xB899:
            s = m.mem[0xEEC2]
            if s not in salas:
                salas[s] = None                                        # la primera pasada pone los dibujos de los enemigos
            elif salas[s] is None:
                salas[s] = Camara(m)
            c.foto()
            if salas[s]:
                salas[s].foto()
            n += 1
        m.hasta_pc(0xB8AE, 0xCA86, tope=900, cada=c.cuadro)
        if m.pc == 0xCA86:
            break
    guarda(c, d, "demostracion")
    for s, k in salas.items():
        k.gif(os.path.join(d, "sala_%02X.gif" % s), 1, 2)
    print("%d salas, %d pasadas" % (len(salas), n))


def arranque(d):
    """Del primer cuadro del cargador al menu."""
    m = M.arranca()
    import formatos as F
    b, a = F.fichero("CAMCAR")
    m.mem[a:a + len(b)] = b
    m.cinta = [open(os.path.join(F.CINTA, "block%s.raw" % x), "rb").read() for x in ("06", "07", "08", "09", "10", "11")]
    m.cinta_puesta = True
    m.pc = a
    m.hasta_pc(0xCA0D, tope=9000)
    c = Camara(m)
    m.hasta_pc(M.TITULO, tope=20000, cada=lambda q: c.foto())
    m.hasta_pc(0xA4CB, tope=100, cada=lambda q: c.foto())
    c.foto()
    guarda(c, d, "arranque", tope=100, espera=150)


def muerte_y_vidas(d):
    m = C.entra(1)
    c = Camara(m, BORDE)
    c.foto()
    for _ in range(100):
        v = m.mem[0xEE84]
        pasa(m, c)
        if m.mem[0xEE84] != v:
            break
    for _ in range(12):
        pasa(m, c)
    guarda(c, d, "muerte")


def por_arriba(d):
    """De un salto por el hueco del techo de la 17: la y pasa de 3 a 0xFF y se sale por abajo, a la sala 1."""
    import secretos as X
    k = X.indice(0x17, 0x19)
    m = maquina(tramos()[k]["antes"])
    g = S.busca(J.desde(m), ("sala", 1), tope=500, paso=4)
    m = maquina(tramos()[k]["antes"])
    c = Camara(m)
    for a in g[:-60]:
        pasa(m, c, *a)
    c = Camara(m)
    for a in g[-60:]:
        pasa(m, c, *a)
    for _ in range(30):
        pasa(m, c)
    guarda(c, d, "por_arriba_a_la_1")


def entrada_mortal(d):
    """Entrar en la sala 2 a mitad de un salto que cae encima de la tortuga: se muere igual una y otra vez."""
    import secretos as X
    k = X.indice(3, 2)
    vive, S.vive = S.vive, lambda q, pasadas=90: not vive(q, pasadas)
    try:
        g, _ = S.busca_movil(maquina(tramos()[k]["antes"]), 7, 2)
    finally:
        S.vive = vive
    m = maquina(tramos()[k]["antes"])
    for a in g[:-40]:
        S.una(m, *a)
    c = Camara(m)
    for a in g[-40:]:
        pasa(m, c, *a)
    while m.mem[0xEE84] > 7:
        pasa(m, c)
    guarda(c, d, "entrada_mortal")


DER, IZQ, SALTA, NADA, ESP = (3, 0), (7, 0), (1, 0), (0, 0), (0, 1)

# nombre: (funcion, que cambia de la memoria del juego)
ESCENAS = {
    "arranque": (arranque, ""),
    "demostracion": (demostracion, ""),
    "muerte": (muerte_y_vidas, ""),
    "fuego": (lambda d: corto(d, "fuego", lambda t: t["meta"] == "objeto" and t["sala"] == 1, 40, 40, BORDE), ""),
    "espejo": (lambda d: corto(d, "espejo", lambda t: t["meta"] == "objeto" and t["sala"] == 8, 40, 30, BORDE), ""),
    "elixir": (lambda d: corto(d, "elixir", lambda t: t["meta"] == "objeto" and t["sala"] == 0xE, 60, 30, BORDE), ""),
    "voz": (lambda d: corto(d, "voz", lambda t: t["meta"] == "objeto" and t["sala"] == 0x15, 60, 30, BORDE), ""),
    "altar_merlin": (lambda d: corto(d, "altar_merlin", lambda t: t["meta"] == "altar" and t["sala"] == 2, 60, 60, BORDE), ""),
    "altar_neptuno": (lambda d: corto(d, "altar_neptuno", lambda t: t["meta"] == "altar" and t["sala"] == 0xA, 60, 50), ""),
    "altar_dragon": (lambda d: corto(d, "altar_dragon", lambda t: t["meta"] == "altar" and t["sala"] == 0x12, 120, 50), ""),
    "altar_rey_y_final": (lambda d: corto(d, "altar_rey_y_final", lambda t: t["meta"] == "altar" and t["sala"] == 0x1D, 80, 0), ""),
    "escalera": (lambda d: corto(d, "escalera", lambda t: t["sala"] == 0x18, 300, 10), ""),
    "suelo_movil": (lambda d: corto(d, "suelo_movil", lambda t: t["sala"] == 0x11, 300, 10), ""),
    "rana_salta": (lambda d: corto(d, "rana_salta", lambda t: t["sala"] == 4 and sala_de(t) == 7, 170, 60), ""),
    "espada_mata": (lambda d: corto(d, "espada_mata", lambda t: t["sala"] == 0x1B, 110, 10), ""),
    "por_arriba_a_la_1": (por_arriba, ""),
    "entrada_mortal": (entrada_mortal, ""),
    "dragon": (lambda d: quieto(0x12, 176, d, "dragon", 1, x=90, y=135), "se entra en la sala 12 por num_sala"),
    "muro": (lambda d: quieto(0x14, 290, d, "muro", 0, x=170, y=47), "sala 14 por num_sala y colisiones a 0"),
    "muro_mata": (lambda d: quieto(0x14, 60, d, "muro_mata", 1, x=150, y=126), "sala 14 por num_sala, el caballero en el foso"),
    "burbuja": (lambda d: quieto(4, 170, d, "burbuja", 0, x=20, y=47), "sala 4 por num_sala y colisiones a 0"),
    "caballero": (lambda d: quieto(0x16, 0, d, "caballero", 0, x=20, y=127, guion=[DER] * 36 + [NADA] * 4 + [ESP] * 12 + [NADA] * 12
                                   + [SALTA] * 2 + [NADA] * 48 + [IZQ] * 26 + [ESP] * 8 + [NADA] * 12),
                  "sala 16 por num_sala y colisiones a 0"),
    "rana": (lambda d: quieto(0x0B, 0, d, "rana", 0, x=40, y=71, rana=1, guion=[DER] * 30 + [NADA] * 4 + [SALTA] * 2 + [NADA] * 52
                              + [IZQ] * 30 + [NADA] * 10), "sala 0B por num_sala, ya de rana, y colisiones a 0"),
}
for _k in range(1, 5):
    ESCENAS["solucion_mundo_%d" % _k] = (lambda d, k=_k: solucion(d, k), "")


if __name__ == "__main__":
    d = sys.argv[1] if len(sys.argv) > 1 else "work/web/gif"
    os.makedirs(d, exist_ok=True)
    for n in sys.argv[2:] or ESCENAS:
        ESCENAS[n][0](d)
