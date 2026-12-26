#!/usr/bin/env python3
"""La solucion del juego, de la sala 1 al final, sin tocar la memoria y sin perder vidas.

El orden de las salas sale del mapa (0x8540), de los objetos (0xB354) y de los altares (0xC80F). El camino dentro de cada sala
se calcula con tools/reglas.py, que es el listado puesto en Python: se prueban a la vez todos los mandos posibles, pasada a
pasada, y se queda el primero que llega. Despues se juega en el emulador y se compara pasada a pasada. En las salas de suelo
movil, donde los enemigos salen segun el reloj del MSX, se busca directamente en el emulador.

    solucion.py rehace    juega los guiones de src/solucion.json de un tiron, desde el menu
    solucion.py exporta   escribe src/solucion.json
    solucion.py           juega entero y guarda work/solucion_b.pkl (el guion y una foto al entrar en cada tramo)
"""
import json
import os
import pickle
import sys
import time

import formatos as F
import juega as J
import maquina as M
import reglas as R

GUARDA = os.path.join(F.RAIZ, "work", "solucion_b.pkl")


def cerca(e):
    """Hay un enemigo vivo delante, a tiro de espada o a punto."""
    for q in e.enem:
        d = q[6] - e.x
        if q[5] != 0xD1 and abs(q[5] - e.y - 7) < 40 and 0 < (-d if e.izq else d) < 80:
            return True
    return False


def mandos(e, espada, paso):
    """Lo que se prueba en esta pasada. Para no abrir demasiado, solo se cambia de idea en una de cada `paso` x."""
    if e.escalera:
        return [(3, 0), (7, 0)]
    if e.saltando or e.aire:
        return [(0, 0)]
    if e.espada:
        return [(0, 0)]
    if e.anda_der or e.anda_izq:
        d = 3 if e.anda_der else 7
        parado = e.pared_der if e.anda_der else e.pared_izq
        # el mando solo se vuelve a mirar una de cada dos pasadas (0xB9DA)
        cambia = e.cuenta_mando == 1 and ((e.x >> 1) % max(paso // 2, 1) == 0 or parado)
        return [(d, 0), (0, 0)] if cambia else [(d, 0)]
    r = [(3, 0), (7, 0), (1, 0), (0, 0)]
    if espada and not e.rana and cerca(e):
        r.append((0, 1))
    return r


def explora(j, tope=600, espada=True, ancho=20000, paso=4):
    """Todas las formas de salir de la sala: {fin: (pasadas, x, y)}, la primera de cada una."""
    capa, fines = {j.clave(): j}, {}
    for t in range(tope):
        sig = {}
        for e in capa.values():
            for d, b in mandos(e, espada, paso):
                n = e.copia()
                n.pasada(d, b)
                if n.fin:
                    c = n.fin if isinstance(n.fin, str) else (n.fin[1], "x%d" % (n.fin[2] >> 5), "y%d" % (n.fin[3] >> 4))
                    fines.setdefault(c, (t, n.x, n.y))
                else:
                    sig.setdefault(n.clave(), n)
        capa = sig
        if not capa or len(capa) > ancho:
            break
    return fines, t, len(capa)


MOVILES = (3, 6, 0x0F, 0x11, 0x1B, 0x1E)
_cache = {}


def sigue_vivo(n, pasadas=90):
    """n acaba de salir de su sala: se puede seguir en la siguiente? Entra con las mismas 25 variables (0xC774)."""
    _, sala, x, y = n.fin
    if sala in MOVILES or sala in (n.sala.n,):
        return True
    k = (sala, x, y) + n.clave()[2:15]
    if k not in _cache:
        q = R.Juego(R.Sala(sala, sala in (1, 8, 0x0E, 0x15), n.rana), x, y, n.izq, n.rana)
        for c in ("anda_der", "anda_izq", "saltando", "en_salto", "queda", "tabla", "agachado", "cayendo", "aire", "cuenta_mando",
                  "postura", "pared_izq", "pared_der", "pisado", "lado", "acierta"):
            setattr(q, c, getattr(n, c))
        q.altar = 0
        fines, _, quedan = explora(q, pasadas, espada=not n.rana, paso=8)
        _cache[k] = bool(quedan or [f for f in fines if f != "muerto" and f[0] != n.sala.n])
    return _cache[k]


def busca(j, meta, tope=900, espada=False, xmeta=None, ancho=6000, paso=4):
    """Capas de estados por pasada. meta: ('sala', n), 'objeto' o 'altar'. Devuelve el guion o None."""
    capa = {j.clave(): (j, None)}
    previos = []
    for t in range(tope):
        sig = {}
        for k, (e, _) in capa.items():
            for d, b in mandos(e, espada, paso):
                n = e.copia()
                n.pasada(d, b)
                if n.fin:
                    if n.fin == "muerto":
                        continue
                    bien = n.fin == meta if isinstance(meta, str) else \
                        (n.fin[0] == "sale" and n.fin[1] == meta[1] and (xmeta is None or xmeta(n.fin[2], n.fin[3])) and
                         sigue_vivo(n))
                    if bien:
                        g = [(d, b)]
                        c = k
                        for p in reversed(previos + [capa]):
                            a = p[c][1]
                            if a is None:
                                break
                            c, m = a
                            g.append(m)
                        return g[::-1]
                    continue
                q = n.clave()
                if q not in sig:
                    sig[q] = (n, (k, (d, b)))
        previos.append(capa)
        capa = sig
        if not capa or len(capa) > ancho * 4:
            return None
    return None


def una(m, d, b):
    """Una pasada en el emulador: None si sigue, 'muerto' o ('sala', n)."""
    J.mando(m, d, b)
    n = m.mem[0xEEC2]
    m.hasta_pc(M.BUCLE + 2, tope=600)
    m.hasta_pc(M.BUCLE, 0xA00C, 0xB3CA, tope=900)
    if m.pc == 0xA00C:
        return "muerto"
    if m.pc == 0xB3CA:
        return "objeto"
    return None if m.mem[0xEEC2] == n else ("sala", m.mem[0xEEC2])


def macro(m, nombre, d, n=0):
    """anda: ocho pasadas; salto: hasta que cae; espada: sacarla y guardarla. Da (fin, guion)."""
    g = []
    b = m.mem
    for k in range(90):
        if nombre == "anda":
            if k >= (4 if n % 2 else 8) and not b[0xEE4F] and not b[0xEE5F]:
                break
            o = (d, 0)
        elif nombre == "salto":
            if k > 4 and not b[0xEE4F]:
                break
            # al dejar de andar tarda hasta dos pasadas en atender el salto
            o = (1, 0)
        else:                                                         # espada, o vuelta: girarse antes, a por el que viene detras
            q = k - 2 if nombre == "vuelta" else k
            if q > 3 and not b[0xEE63]:
                break
            o = (10 - d, 0) if q < 0 else (0, 1 if q < 4 else 0)
        g.append(o)
        f = una(m, *o)
        if f:
            return f, g
    return None, g


def vive(m, pasadas=90):
    """Se puede seguir jugando desde ahi? En las salas de suelo movil no se mira: alli decide el reloj."""
    if m.mem[0xEEC2] in (3, 6, 0x0F, 0x11, 0x1B, 0x1E):
        return True
    fines, _, quedan = explora(J.desde(m), pasadas, espada=not m.mem[0xEE44], paso=8)
    return bool(quedan or [f for f in fines if f != "muerto"])


def luz(m):
    """Hay un enemigo de paso a menos de 60 puntos: entonces se decide cada cuatro pasadas."""
    v, x = m.vdp.vram, m.mem[0xEE45]
    return any(v[0x1B30 + 16 * i] < 0xC0 and abs(v[0x1B31 + 16 * i] - x) < 60 for i in range(2))


def busca_movil(m, d, meta, tope=80, luego=None):
    """Sala de suelo movil: andar hacia d y, cuando eso acaba mal, volver atras y saltar o sacar la espada antes."""
    pila = [(m.guarda(), [], iter(("anda", "salto", "espada", "vuelta")))]
    vistos = 0
    while pila:
        foto, g0, ops = pila[-1]
        op = next(ops, None)
        if op is None or len(pila) > tope:
            pila.pop()
            continue
        m.vuelve(foto)
        if op in ("espada", "vuelta") and (m.mem[0xEE44] or not luz(m)):
            continue
        fin, g = macro(m, op, d, 1 if luz(m) else 0)
        vistos += 1
        bien = fin == ("sala", meta) and vive(m)
        if bien and luego:                                            # hay que llegar de un modo que deje cruzar la siguiente
            bien = busca(J.desde(m), ("sala", luego), paso=2, tope=300) is not None
        if bien:
            total = []
            for _, x, _ in pila[1:]:
                total += x
            return total + g, vistos
        if fin:
            continue
        pila.append((m.guarda(), g, iter(("anda", "salto", "espada", "vuelta"))))
    return None, vistos


def llega_vivo(m, foto, g, malas):
    """Juega el guion y mira si en la sala siguiente se puede seguir; si no, apunta por donde ha salido."""
    m.vuelve(foto)
    for d, b in g:
        una(m, d, b)
    bien = vive(m)
    if not bien:
        malas.add((m.mem[0xEE45], m.mem[0xEE46]))
    m.vuelve(foto)
    return bien


# Merlin esta en el suelo de la sala 2 y desde arriba no se llega a el: la planta corta el paso. Hay que ir por la 4 y volver
# por la 3 por abajo ("suelo": salir con y mayor que 90). La rana no salta la planta del suelo de la 4 si entra andando, porque
# tropieza antes con unas piedras: tiene que entrar ya en el aire, con un salto empezado en la 3 (el 7 de "4, 3, 7").
# (meta, ayuda): la sala a la que hay que ir, 'objeto' o 'altar'. En las de suelo movil, hacia donde se anda
CAMINO = [2, 3, (4, 3), 5, 6, (1, 7), "objeto", 2, 3, (4, 3), (3, "suelo"), (2, 7), "altar", 3, (4, 3, 7), 7, 8, 9, (8, "suelo", 140), "objeto", 9, (8, "suelo"), (7, "suelo"), 0x0A, 0x0B, 0x0C, (0x0B, "suelo", 140),
          (0x0A, "suelo", 140), "altar", 0x0E, "objeto",
          0x0D, (0x0E, "suelo"), 0x0F, (0x10, 3), 0x11, (0x12, 3), "altar", 0x14, 0x15, "objeto", (0x14, "x", 44), 0x13, 0x16, 0x17, (0x18, "suelo"),
          (0x17, "techo"), 0x19, (0x1A, "suelo"), (0x19, "techo"), (0x1B, 7), (0x14, 7), 0x15, 0x1C, 0x1D, "altar"]


def juega_todo(hasta=None):
    import coteja as C
    m = C.partida()
    m.hasta_pc(M.BUCLE)
    tramos, camino = [], list(CAMINO)
    if os.path.exists(GUARDA):
        tramos = pickle.load(open(GUARDA, "rb"))
        if tramos:
            m.vuelve(tramos[-1]["despues"])
            m.cinta_puesta = True
            print("sigue desde el tramo", len(tramos))
    for meta in camino[len(tramos):hasta]:
        n = m.mem[0xEEC2]
        t0 = time.time()
        foto = m.guarda()
        antes = (m.mem[0xEE45], m.mem[0xEE46], m.mem[0xEE44])
        m.pulsa()
        if isinstance(meta, tuple) and isinstance(meta[1], int):
            g, v = busca_movil(m, meta[1], meta[0], luego=meta[2] if len(meta) > 2 else None)
        else:
            q = meta[0] if isinstance(meta, tuple) else meta
            j = J.desde(m)
            malas, suelo, techo = set(), 0, 255
            maxx = meta[2] if isinstance(meta, tuple) and meta[1] == "x" else 255
            if isinstance(meta, tuple):
                suelo, techo = (0, 255) if meta[1] == "x" else (0, 80) if meta[1] == "techo" else (meta[2] if len(meta) > 2 else 90, 255)
            vale = lambda x, y: (x, y) not in malas and suelo < y < techo and x <= maxx      # noqa: E731
            for esp, paso in ((False, 8), (True, 8), (False, 4), (True, 4), (False, 2)):
                if esp and m.mem[0xEE44]:
                    continue
                g = busca(j, q if isinstance(q, str) else ("sala", q), espada=esp, paso=paso, tope=600,
                          xmeta=vale)
                while g and not isinstance(q, str) and not llega_vivo(m, foto, g, malas):
                    g = busca(J.desde(m), ("sala", q), espada=esp, paso=paso, tope=600, xmeta=vale)
                if g:
                    break
        print("sala %02X %s -> %s: %s pasadas, %.0f s" % (n, antes, meta, g and len(g), time.time() - t0), flush=True)
        if not g:
            return False
        m.vuelve(foto)
        vidas = m.mem[0xEE84]
        for d, b in g[:-1]:
            assert una(m, d, b) is None, "se sale antes de tiempo"
        J.mando(m, *g[-1])
        m.hasta_pc(M.BUCLE + 2, tope=600)
        if meta == "objeto":
            m.hasta_pc(0xB3D5, tope=900)                                # el mensaje, ya escrito, espera una tecla
            J.tecla(m)
        m.hasta_pc(M.BUCLE, 0xB842, tope=900)
        m.pulsa()
        assert m.mem[0xEE84] == vidas
        q = meta[0] if isinstance(meta, tuple) else meta
        assert isinstance(q, str) or m.mem[0xEEC2] == q, hex(m.mem[0xEEC2])
        print("     ahora: sala %02X x=%d y=%d rana=%d objetos=%s vidas=%d" % (
            m.mem[0xEEC2], m.mem[0xEE45], m.mem[0xEE46], m.mem[0xEE44], m.mem[0x4005:0x4009].hex(), m.mem[0xEE84]), flush=True)
        tramos.append(dict(sala=n, meta=meta, guion=g, antes=foto, despues=m.guarda()))
        pickle.dump(tramos, open(GUARDA, "wb"))
    return True


GUIONES = os.path.join(F.RAIZ, "src", "solucion.json")


def exporta():
    """Los mandos de la solucion, sin las fotos de memoria: [sala, meta, "direccion x pasadas ..."], con + si el boton va apretado."""
    out = []
    for t in pickle.load(open(GUARDA, "rb")):
        g, r = [], None
        for d, b in t["guion"]:
            c = "%d%s" % (d, "+" if b else "")
            if g and g[-1][0] == c:
                g[-1][1] += 1
            else:
                g.append([c, 1])
        out.append([t["sala"], t["meta"], " ".join("%sx%d" % (c, n) for c, n in g)])
    with open(GUIONES, "w", encoding="utf-8", newline="\n") as f:
        f.write("[\n" + ",\n".join(json.dumps(x) for x in out) + "\n]\n")
    print("%d tramos, %d pasadas" % (len(out), sum(len(t["guion"]) for t in pickle.load(open(GUARDA, "rb")))))


def lee_guiones():
    out = []
    for sala, meta, g in json.load(open(GUIONES, encoding="utf-8")):
        r = []
        for x in g.split():
            c, n = x.split("x")
            r += [(int(c[0]), int(c.endswith("+")))] * int(n)
        out.append((sala, tuple(meta) if isinstance(meta, list) else meta, r))
    return out


def rehace(guarda=True):
    """Juega src/solucion.json de un tiron desde el menu, solo con el teclado, y vuelve a hacer work/solucion_b.pkl."""
    import coteja as C
    m = C.partida()
    m.hasta_pc(M.BUCLE)
    tramos = []
    for sala, meta, g in lee_guiones():
        assert m.mem[0xEEC2] == sala and m.mem[0xEE84] == 10, (sala, meta, m.mem[0xEEC2], m.mem[0xEE84])
        foto = m.guarda()
        for d, b in g:
            J.mando(m, d, b)
            m.hasta_pc(M.BUCLE + 2, tope=600)
            m.hasta_pc(M.BUCLE, 0xB3D5, 0xB842, tope=900)
        if meta == "objeto":
            J.tecla(m)
            m.hasta_pc(M.BUCLE, tope=900)
        m.pulsa()
        tramos.append(dict(sala=sala, meta=meta, guion=g, antes=foto, despues=m.guarda()))
    if guarda:
        pickle.dump(tramos, open(GUARDA, "wb"))
    return m


if __name__ == "__main__":
    if sys.argv[1:] == ["exporta"]:
        exporta()
    elif sys.argv[1:] == ["rehace"]:
        rehace()
    else:
        sys.exit(0 if juega_todo(int(sys.argv[1]) if len(sys.argv) > 1 else None) else 1)
