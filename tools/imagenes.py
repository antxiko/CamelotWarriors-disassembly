#!/usr/bin/env python3
"""Las imagenes fijas, dibujadas con tools/formatos.py desde los bytes de la cinta. El emulador no interviene.

Uso: imagenes.py <carpeta>
"""
import os
import sys

import formatos as F
from PIL import Image, ImageDraw

CINTA = F.memoria()
FONDO = (30, 30, 34)

# donde va cada sala en el mapa: sale de las salidas de 0x8540 que tienen vuelta (ver mapa_coherente en tests/test_juego.py)
SITIO = {1: (0, 0), 6: (1, 0), 5: (2, 0), 2: (0, 1), 3: (1, 1), 4: (2, 1),
         9: (0, 2), 8: (1, 2), 7: (2, 2), 0xC: (0, 3), 0xB: (1, 3), 0xA: (2, 3),
         0xD: (2, 4), 0xE: (3, 4), 0xF: (4, 4), 0x10: (5, 4), 0x11: (6, 4), 0x12: (7, 4),
         0x13: (8, 4), 0x16: (9, 4), 0x17: (10, 4), 0x18: (11, 4), 0x14: (8, 3), 0x1B: (9, 3), 0x19: (10, 3), 0x1A: (11, 3),
         0x15: (8, 2), 0x1C: (9, 2), 0x1D: (10, 2), 0x1E: (11, 2)}
MUNDOS = {1: (1, 2, 3, 4, 5, 6), 2: (7, 8, 9, 0xA, 0xB, 0xC), 3: (0xD, 0xE, 0xF, 0x10, 0x11, 0x12), 4: tuple(range(0x13, 0x1F))}


def imagen(f, z=1):
    im = Image.new("RGB", (len(f[0]), len(f)))
    im.putdata([F.PALETA[c] for r in f for c in r])
    return im.resize((im.width * z, im.height * z), Image.NEAREST) if z > 1 else im


def anima(v, s):
    """Los dibujos con que empieza cada enemigo: base + (cuadro - 1) x sprites x 4 (0xC306)."""
    for i, e in enumerate(s["enemigos"]):
        a = 0x1B30 + 16 * i
        for k in range(e["trozos"]):
            v[a + 4 * k + 2] = e["dibujo"] + 4 * k + 4 * e["trozos"] * (max(e["fase"], 1) - 1)
        if s["suelo_formas"] and e["eje"] == 0:                        # salas de suelo movil: la y, por el campo de velocidad
            y0, x0 = e["velocidad"], 60 + 110 * i
            F.coloca(v, a, e["trozos"], y0, x0)
    return v


def pers(v, x, y, izq=0, rana=0, postura=None, color=0x0F):
    """El personaje, con sus dibujos ya puestos en 0x3800."""
    if rana:
        v[0x3800:0x3B00] = CINTA[0x4AC0:0x4DC0]
        p = postura if postura is not None else (0x30 if izq else 0)
        F.coloca(v, 0x1B20, 4, y, x, 2)
        for k in range(4):
            v[0x1B22 + 4 * k] = p + 4 * k
    else:
        g = 0x45E0 if izq else 0x4100
        v[0x3800:0x3BE0] = CINTA[g:g + 0x3E0]
        p = 0x18 if postura is None else postura
        for k, c in enumerate(COLORES):
            v[0x1B20 + 4 * k:0x1B24 + 4 * k] = bytes([y + 16 * k & 255, x, p + 4 * k, c])
    return v


COLORES = (0x0F, 0x0F, 0x0F)


def vram_sala(n, con=True, quita=False):
    v = F.vram_sala(CINTA, n)
    s = F.sala(CINTA, n)
    if con:
        anima(v, s)
    for k in range(4):
        v[0x1B20 + 4 * k] = 0xD1                                       # sin el caballero
    v[0x1B50] = 0xD1 if len(s["enemigos"]) < 3 else v[0x1B50]
    return v


def sala(n, con=True):
    v = vram_sala(n, con)
    f = F.pinta_fondo(v)
    return F.pinta_sprites(f, v) if con else f


# ------------------------------------------------ letras
def codigo(c):
    if c == " ":
        return 0x1B
    if c in "0123456789":
        return 0x1C + int(c)
    return {":": 0x1A, "(": 0x27, ")": 0x28, "W": 0x26, "X": 0x17, "Y": 0x18, "Z": 0x19}.get(c, ord(c) - 64)


def escribe(v, texto, d, c1, c2):
    """0xA5B0: letras de 8x16; mitad de arriba en un color y mitad de abajo en otro. texto: bytes hasta 0xFF."""
    n = 0
    for b in texto:
        g = 0xA74D + 16 * (b - 1)
        v[d + 8 * n:d + 8 * n + 8] = CINTA[g:g + 8]
        v[d + 256 + 8 * n:d + 264 + 8 * n] = CINTA[g + 8:g + 16]
        n += 1
    F.rellena(v, d + 0x2000, 8 * n, c1)
    F.rellena(v, d + 0x2100, 8 * n, c2)


def texto(a):
    b = CINTA.index(0xFF, a)
    return bytes(CINTA[a:b])


# (fila y x en la VRAM, color de arriba, de abajo, direccion del texto): los operandos de 0xA43D y 0xA4E9
MENU = ((0x0358, 0x21, 0x91, 0xA6E7), (0x0758, 0x41, 0xA1, 0xA6F2), (0x0C20, 0xC1, 0xD1, 0xA6FD), (0x1010, 0xB1, 0x21, 0xA718),
        (0x1530, 0x91, 0xA1, 0xA737))
MENSAJES = {"fuego": (0x0B28, 0x21, 0xA1, 0xA65A), "espejo": (0x0B18, 0xD1, 0xB1, 0xA670), "elixir": (0x0B30, 0x91, 0x21, 0xA68A),
            "voz": (0x0B30, 0x21, 0x91, 0xA69F)}
FINAL = ((0x0F18, 0x21, 0xA1, 0xA6B4), (0x1228, 0x71, 0x81, 0xA6D0))


def menu():
    v = bytearray(0x4000)
    F.rellena(v, 0x2000, 0x1800, 0x10)
    for d, a, b, t in MENU:
        escribe(v, texto(t), d, a, b)
    return v


def marco():
    return F.pinta_formas(bytearray(0x4000), CINTA, F.sala(CINTA, 31))


def mensaje(cual):
    v = marco()
    d, a, b, t = MENSAJES[cual]
    escribe(v, texto(t), d, a, b)
    return v


def vidas(n):
    v = marco()
    escribe(v, texto(0xA651), 0x0B60, 0xA1, 0x21)
    g = 0xA74D + 16 * (n + 0x1C - 1)
    v[0x0B98:0x0BA0], v[0x0C98:0x0CA0] = CINTA[g:g + 8], CINTA[g + 8:g + 16]
    return v


def final():
    """La sala 1E con los ojos abiertos (0x78EA en 0x0A70) y el mensaje; los RING ya se han borrado."""
    v = F.vram_sala(CINTA, 0x1E, False)
    for f in range(3):
        F.rellena(v, 0x2640 + 256 * f, 24, 0x61 - 0x20 * f)
    F.pon_bloque(v, CINTA, 0x78EA, 0x0A70)
    for d, a, b, t in FINAL:
        escribe(v, texto(t), d, a, b)
    return v


# ------------------------------------------------ el mapa
def mapa(salas, rotula=True, sep=0):
    xs, ys = [SITIO[n][0] for n in salas], [SITIO[n][1] for n in salas]
    w, h = max(xs) - min(xs) + 1, max(ys) - min(ys) + 1
    im = Image.new("RGB", (w * (256 + sep) - sep, h * (192 + sep) - sep), FONDO)
    d = ImageDraw.Draw(im)
    for n in salas:
        x, y = (SITIO[n][0] - min(xs)) * (256 + sep), (SITIO[n][1] - min(ys)) * (192 + sep)
        im.paste(imagen(sala(n)), (x, y))
        if rotula:
            t = "%02X" % n
            d.rectangle((x + 2, y + 2, x + 18, y + 13), fill=(0, 0, 0), outline=(255, 255, 0))
            d.text((x + 4, y + 2), t, fill=(255, 255, 0))
    if sep:
        for n in salas:                                                # las salidas de la ficha, con una flecha por el hueco
            s = F.sala(CINTA, n)
            x, y = (SITIO[n][0] - min(xs)) * (256 + sep), (SITIO[n][1] - min(ys)) * (192 + sep)
            for k, dx, dy in (("der", 1, 0), ("izq", -1, 0), ("arriba", 0, -1), ("abajo", 0, 1)):
                b = s[k]
                if b in salas and SITIO[b] == (SITIO[n][0] + dx, SITIO[n][1] + dy):
                    cx, cy = x + 128 + dx * (128 + sep // 2), y + 96 + dy * (96 + sep // 2)
                    o = 26 if dx + dy > 0 else -26                     # ida y vuelta, separadas
                    cx, cy = (cx, cy + o) if dx else (cx + o, cy)
                    t = sep // 2 - 2
                    p = [(cx + dx * t, cy + dy * t), (cx - dx * t + dy * t, cy - dy * t + dx * t),
                         (cx - dx * t - dy * t, cy - dy * t - dx * t)]
                    d.polygon(p, fill=(255, 220, 0))
    return im


def dos(im, d, nombre, ancho=1000):
    """La real y la reducida, sin difuminar."""
    im.save(os.path.join(d, nombre + ".png"))
    if im.width > ancho:
        k = -(-im.width // ancho)
        im.resize((im.width // k, im.height // k), Image.BOX).save(os.path.join(d, nombre + "_peq.png"))


# ------------------------------------------------ hojas
def hoja_sprites(filas, z=3):
    """filas: [(titulo, color, [(direccion, trozos)])]: cada postura con sus trozos en damero."""
    alto = [max(48 if t == 3 else 32 if t in (4, 5) else 16 for _, t in g) * z + 18 for _, _, g in filas]
    ancho = max(sum((16 if t in (1, 3, 5) else 32) * z + 10 for _, t in g) for _, _, g in filas) + 12
    im = Image.new("RGB", (ancho, sum(alto) + 8), (0, 0, 0))
    d = ImageDraw.Draw(im)
    y = 6
    for (tit, col, g), h in zip(filas, alto):
        d.text((6, y), tit, fill=(255, 255, 0))
        x = 6
        for a, t in g:
            pon_sprite(im, a, t, x, y + 13, z, col)
            x += (16 if t in (1, 3, 5) else 32) * z + 10
        y += h
    return im


def pon_sprite(im, a, t, x, y, z, col, m=CINTA):
    lugar = {1: ((0, 0),), 2: ((0, 0), (16, 0)), 3: ((0, 0), (0, 16), (0, 32)), 5: ((0, 0), (0, 16)), 4: ((0, 0), (16, 0), (0, 16), (16, 16))}[t]
    for k, (dx, dy) in enumerate(lugar):
        for j in range(16):
            w = m[a + 32 * k + j] << 8 | m[a + 32 * k + 16 + j]
            for i in range(16):
                if w & (0x8000 >> i):
                    X, Y = x + (dx + i) * z, y + (dy + j) * z
                    im.paste(F.PALETA[col], (X, Y, X + z, Y + z))


def hojas(d):
    blanco = 15
    p = lambda g, l: [(g + 96 * k, 3) for k in l]                      # noqa: E731
    hoja_sprites([("andar 0x4100: 0, 0C, 18, 24", blanco, p(0x4100, range(4))), ("espada 0x4280: 30, 3C, 48", blanco, p(0x4100, (4, 5, 6))),
                  ("salto 0x43A0: 54, 60, 6C", blanco, p(0x4100, (7, 8, 9))), ("la hoja de la espada 0x44C0", blanco, [(0x44C0, 1)]),
                  ("escalera 0x44E0: 0 y 8", blanco, [(0x44E0, 5), (0x4520, 5)])]).save(
        os.path.join(d, "hoja_caballero.png"))
    hoja_sprites([("rana 0x4AC0, a la derecha", 2, [(0x4AC0 + 128 * k, 4) for k in range(3)]),
                  ("y a la izquierda", 2, [(0x4AC0 + 128 * k, 4) for k in range(3, 6)])]).save(os.path.join(d, "hoja_rana.png"))
    hoja_sprites([("mariposa 0x4E80", 11, [(0x4E80 + 32 * k, 1) for k in range(4)]),
                  ("bola con patas 0x4F00", 15, [(0x4F00 + 32 * k, 1) for k in range(8)]),
                  ("bicho de las escaleras 0x5000", 10, [(0x5000 + 64 * k, 2) for k in range(4)]),
                  ("pez de pinchos 0x5100", 10, [(0x5100 + 32 * k, 1) for k in range(6)]),
                  ("tortuga 0x51C0", 5, [(0x51C0 + 64 * k, 2) for k in range(4)]),
                  ("chispas 0x5E40", 7, [(0x5E40 + 32 * k, 1) for k in range(4)]),
                  ("burbuja 0x4E00", 7, [(0x4E00 + 32 * k, 1) for k in range(4)])]).save(os.path.join(d, "hoja_enemigos_pequenos.png"))
    hoja_sprites([("caracol con alas 0x5640 (derecha)", 7, [(0x5640 + 128 * k, 4) for k in range(5)]),
                  ("caracol con alas 0x53C0 (izquierda)", 7, [(0x53C0 + 128 * k, 4) for k in range(5)]),
                  ("pez 0x58C0", 13, [(0x58C0 + 128 * k, 4) for k in range(8)]),
                  ("fantasma 0x52C0", 15, [(0x52C0 + 128 * k, 4) for k in range(2)]),
                  ("pulpo 0x5FC0", 7, [(0x5FC0 + 128 * k, 4) for k in range(2)])], 2).save(os.path.join(d, "hoja_enemigos_grandes.png"))
    hoja_sprites([("0x5CC0: tres cuadros", 15, [(0x5CC0 + 128 * k, 4) for k in range(3)]),
                  ("0x5EC0: dos cuadros", 15, [(0x5EC0 + 128 * k, 4) for k in range(2)])]).save(os.path.join(d, "hoja_bicho_sin_sala.png"))
    # los dibujos de decorado, tal como estan en CAMEL1, y aparte los que no pide nadie
    pide, sin = {}, []
    a = 0x6100
    usados = set()
    for n in range(1, 32):
        for b in F.sala(CINTA, n)["bloques"]:
            usados.add(b["dibujo"])
            pide.setdefault(b["dibujo"], b["color"])
    todos = []
    while a < 0x7DB3:
        if a == 0x6EB2:
            a = 0x6EC0
        if a == 0x6BB2:
            a = 0x6BB8
        w, h = CINTA[a], CINTA[a + 1]
        if not w:                                                      # un cero suelto de relleno (0x78F4)
            a += 1
            continue
        todos.append((a, w, h))
        a += 2 + w * h
    otros = usados | {0x70B2, 0x7176, 0x7452, 0x725A, 0x7907, 0x7933, 0x794D, 0x7967, 0x79AF, 0x79C9, 0x79E3, 0x78EA, 0x735E}
    sin = [x for x in todos if x[0] not in otros]
    formas = [x for x in todos if x[0] in otros and x[0] < 0x79FD]
    hoja_bloques(formas, 2, 1000, pide).save(os.path.join(d, "hoja_decorado.png"))
    hoja_bloques(sin, 6, 700, {}).save(os.path.join(d, "hoja_decorado_sin_sala.png"))
    # el juego de letras
    im = Image.new("RGB", (10 * 40, 4 * 44), (0, 0, 0))
    for k in range(40):
        g = 0xA74D + 16 * k
        for j in range(16):
            for i in range(8):
                if CINTA[g + j] & (0x80 >> i):
                    X, Y = 8 + (k % 10) * 40 + i * 2, 6 + (k // 10) * 44 + j * 2
                    im.paste(F.PALETA[10 if j < 8 else 2], (X, Y, X + 2, Y + 2))
    im.save(os.path.join(d, "hoja_letras.png"))
    return sin


def hoja_bloques(lista, z, ancho, colores):
    im = Image.new("RGB", (ancho, 3000), (0, 0, 0))
    d = ImageDraw.Draw(im)
    x = y = 6
    alto = 0
    for a, w, h in lista:
        W, H = max(w * z, 32), h * 8 * z + 14
        if x + W > ancho - 4:
            x, y, alto = 6, y + alto + 6, 0
        d.text((x, y), "%04X" % a, fill=(255, 255, 0))
        c = colores.get(a, 0xF0) >> 4 or 15
        p = a + 2
        for f in range(h):
            for i in range(w):
                b = CINTA[p]
                p += 1
                for q in range(8):
                    if b & (0x80 >> q):
                        X, Y = x + (i // 8 * 8 + q) * z, y + 13 + (f * 8 + i % 8) * z
                        im.paste(F.PALETA[c if c != 1 else 15], (X, Y, X + z, Y + z))
        x += W + 8
        alto = max(alto, H)
    return im.crop((0, 0, ancho, y + alto + 6))


def main(d):
    os.makedirs(d, exist_ok=True)
    g = lambda n, f, z=2: imagen(f, z).save(os.path.join(d, n + ".png"))          # noqa: E731
    g("pantalla_carga", F.pinta_fondo(F.pantalla_carga()))
    g("menu", F.pinta_fondo(menu()))
    g("vidas", F.pinta_fondo(vidas(9)))
    for k in MENSAJES:
        g("mensaje_" + k, F.pinta_fondo(mensaje(k)))
    g("final", F.pinta_fondo(final()))
    for n in range(1, 31):
        g("sala_%02X" % n, sala(n))
    for k, s in MUNDOS.items():
        dos(mapa(s, sep=16), d, "mapa_mundo_%d" % k)
    dos(mapa(tuple(SITIO), sep=16), d, "mapa_completo")
    hojas(d)
    print("%d imagenes en %s" % (len(os.listdir(d)), d))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web/imagenes")
