#!/usr/bin/env python3
"""Los formatos de Camelot Warriors, leidos de los ficheros de la cinta. Sin ejecutar nada: cada funcion hace lo mismo que
la rutina del juego que cita, sobre 16 KB de VRAM propios.

    memoria()          CAMEL1 (0x4100) y CAMEL2 (0xA000) colocados en 64 KB
    sala(m, n)         la descripcion de la sala n (tabla 0xB040), tal como la reparte 0xB07E
    pinta_sala(...)    la VRAM de la sala: formas, colores, atributos y dibujos de sprite
    pantalla_carga()   el fichero CABE: 6144 bytes de formas y 768 colores, uno por casilla
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CINTA = os.path.join(RAIZ, "work", "cinta")

# TMS9918: los quince colores fijos
PALETA = [(0, 0, 0), (0, 0, 0), (33, 200, 66), (94, 220, 120), (84, 85, 237), (125, 118, 252), (212, 82, 77),
          (66, 235, 245), (252, 85, 84), (255, 121, 120), (212, 193, 84), (230, 206, 128), (33, 176, 59),
          (201, 91, 186), (204, 204, 204), (255, 255, 255)]

TABLA_SALAS, SALIDAS = 0xB040, 0x8540
FILAS = 24


def fichero(nombre):
    """El contenido de un BIN de la cinta, sin sus seis bytes de direcciones, y donde carga."""
    for f in sorted(os.listdir(CINTA)):
        if f.endswith("_%s.bin" % nombre):
            d = open(os.path.join(CINTA, f), "rb").read()
            return d[6:], d[0] | d[1] << 8
    raise FileNotFoundError(nombre)


def memoria():
    m = bytearray(0x10000)
    for n in ("CAMEL1", "CAMEL2"):
        d, a = fichero(n)
        m[a:a + len(d)] = d
    return m


def be(m, a):
    return m[a] << 8 | m[a + 1]


def le(m, a):
    return m[a] | m[a + 1] << 8


def sala(m, n):
    """La descripcion de la sala n (1 a 31). La 31 es el marco de los mensajes y acaba tras los bloques."""
    p = le(m, TABLA_SALAS + 2 * (n - 1))
    s = dict(n=n, dir=p, bloques=[], con_color=m[p + 1])
    q = p + 2
    for _ in range(m[p]):
        s["bloques"].append(dict(dir=q, dibujo=be(m, q), vram=be(m, q + 2), paso=be(m, q + 4), veces=m[q + 6],
                                 color=m[q + 7]))
        q += 8
    if n == 31:
        s["fin"] = q
        return s
    s["atributos"] = be(m, q)
    q += 2
    s["sprites"] = []
    for i in range(m[q]):
        s["sprites"].append((be(m, q + 1 + 4 * i), le(m, q + 3 + 4 * i)))
    q += 1 + 4 * m[q]
    e, largo = be(m, q), m[q + 2]
    s["enemigos_dir"], s["enemigos_largo"], s["fin"] = e, largo, q + 3
    s["enemigos"] = [dict(zip(CAMPOS, m[e + 1 + 13 * i:e + 16 + 13 * i])) for i in range(m[e])]
    x = SALIDAS + 10 * (n - 1)
    s["izq"], s["der"], s["arriba"], s["abajo"], s["cambia_dibujo"], s["suelo_formas"], s["suelo_color"], s["animacion"] = \
        m[x:x + 8]
    s["animacion_dir"] = be(m, x + 8) if m[x + 7] else 0
    return s


# Los 13 bytes de un enemigo (0x4DC1); el que se mueve en diagonal usa dos mas, que ya son de otra cosa si no hay otro detras
CAMPOS = ("sentido", "eje", "pasadas", "fase", "dibujo", "sprite", "max", "min", "fases", "dibujo_2", "ritmo", "trozos",
          "velocidad", "y_max", "y_min")


def pon_bloque(v, m, g, d, filas_color=None):
    """0xA110 / 0xB1B2: ancho en bytes, filas y los datos; cada fila de casillas esta 256 bytes mas alla."""
    w, h = m[g], m[g + 1]
    p = g + 2
    for f in range(h):
        for i in range(w):
            v[(d + 256 * f + i) & 0x3FFF] = m[p + i]
        p += w


def rellena(v, d, n, x):
    for i in range(n):
        v[(d + i) & 0x3FFF] = x


def pinta_formas(v, m, s, color=True):
    """0xB07E-0xB0FF: todo negro, las formas de todos los bloques y luego los colores de los primeros."""
    rellena(v, 0x2000, 0x1800, 0x10)
    rellena(v, 0x0000, 0x1800, 0)
    for b in s["bloques"]:
        d = b["vram"]
        for _ in range(b["veces"] or 256):
            pon_bloque(v, m, b["dibujo"], d)
            d = (d + b["paso"]) & 0xFFFF
    if not color:
        return v
    for b in s["bloques"][:s["con_color"]]:
        w, h = m[b["dibujo"]], m[b["dibujo"] + 1]
        d = b["vram"] + 0x2000
        for _ in range(b["veces"] or 256):
            for f in range(h):
                rellena(v, d + 256 * f, w, b["color"])
            d = (d + b["paso"]) & 0xFFFF
    return v


def pon_sprites(v, m, s):
    """0xB106-0xB197: atributos de los grupos 8, 12, 16 y 20, los dibujos y los enemigos colocados por 0xB230."""
    for g in range(4):
        a = s["atributos"] + 4 * g
        v[0x1B20 + 16 * g:0x1B24 + 16 * g] = m[a:a + 4]
    d = 0x3800
    for g, n in s["sprites"]:
        v[d:d + n] = m[g:g + n]
        d += n
    y = 0xB8 if s["n"] in (4, 0x10) else 0xD1
    for k in range(1, 5):
        v[0x1B04 + 4 * k] = y                       # 0xB17A suma antes de escribir: sprites 2 a 5
    for i, e in enumerate(s["enemigos"]):
        a = 0x1B30 + 16 * i
        y0, x0, _, c = v[a:a + 4]
        coloca(v, a, e["trozos"], y0, x0, c)
    for k in range(1, 5):
        v[0x1B07 + 4 * k] = 0
    return v


def escritos(m, s):
    """Los bytes de la tabla de atributos que la carga de la sala escribe; el resto se queda como estuviera."""
    d = set(range(0x1B20, 0x1B24)) | set(range(0x1B30, 0x1B34)) | set(range(0x1B40, 0x1B44)) | set(range(0x1B50, 0x1B54))
    d |= {0x1B04 + 4 * k + j for k in range(1, 5) for j in (0, 3)}
    for i, e in enumerate(s["enemigos"]):
        d |= {0x1B30 + 16 * i + 4 * k + j for k in range(e["trozos"]) for j in (0, 1, 3)}
    return d


def coloca(v, a, trozos, y, x, color=None):
    """0xB276 / 0xB28B / 0xB26B: uno, dos o cuatro sprites en damero."""
    for k in range(4 if trozos not in (1, 2) else trozos):
        v[a + 4 * k] = (y + (16 if k >= 2 else 0)) & 255
        v[a + 4 * k + 1] = (x + (16 if k & 1 else 0)) & 255
        if color is not None:
            v[a + 4 * k + 3] = color


def vram_sala(m, n, sprites=True):
    v = bytearray(0x4000)
    s = sala(m, n)
    pinta_formas(v, m, s)
    if sprites and n < 31:
        pon_sprites(v, m, s)
    return v


def pinta_fondo(v, borde=0):
    """SCREEN 2 con la tabla de nombres por orden: devuelve 192 filas de 256 indices de color."""
    f = [bytearray(256) for _ in range(192)]
    for y in range(192):
        for c in range(32):
            a = (y >> 3) * 256 + c * 8 + (y & 7)
            b, k = v[a], v[0x2000 + a]
            t, n = k >> 4, k & 15
            for x in range(8):
                f[y][c * 8 + x] = (t if b & (0x80 >> x) else n) or borde
    return f


def pinta_sprites(f, v, cuatro=True, atrib=0x1B00):
    """Los 32 sprites de 16x16, con la regla de los cuatro por linea del VDP."""
    lineas = [0] * 192
    ocupa = [bytearray(256) for _ in range(192)]
    for k in range(32):
        y, x, p, c = v[atrib + 4 * k:atrib + 4 * k + 4]
        if y == 0xD0:
            break
        y = (y + 1) & 255
        if y > 224:
            y -= 256
        if c & 0x80:
            x -= 32
        d = 0x3800 + (p & 0xFC) * 8
        for j in range(16):
            yy = y + j
            if not 0 <= yy < 192:
                continue
            lineas[yy] += 1
            if cuatro and lineas[yy] > 4:
                continue
            w = v[d + j] << 8 | v[d + 16 + j]
            for i in range(16):
                if w & (0x8000 >> i) and 0 <= x + i < 256 and not ocupa[yy][x + i]:
                    if c & 15:
                        ocupa[yy][x + i] = 1
                        f[yy][x + i] = c & 15
    return f


def pantalla_carga():
    """CABE: 0xCB00 son las formas (0xCA0D las lleva a la VRAM 0) y 0xE300 un color por casilla, repetido ocho veces."""
    d, a = fichero("CABE")
    v = bytearray(0x4000)
    v[0:0x1800] = d[:0x1800]
    for i in range(0x300):
        rellena(v, 0x2000 + 8 * i, 8, d[0x1800 + i])
    return v
