#!/usr/bin/env python3
"""La pantalla del emulador a imagen (numpy), y los GIF con el tiempo del MSX: 50 cuadros por segundo.

Jugando se hace una foto por pasada del bucle (0xB670), cuando el juego ya ha movido todo; fuera de el, una por cuadro."""
import numpy as np
from PIL import Image

import formatos as F
import vdp

PAL = []
for _c in F.PALETA:
    PAL += list(_c)
PAL += [0] * (768 - len(PAL))
_FILA = ((np.arange(192) >> 3)[:, None] * 256 + np.arange(32)[None, :] * 8 + (np.arange(192) & 7)[:, None])


def pantalla(vram, regs, borde=0):
    """256x192 (mas el borde) en indices de color. SCREEN 2 con los nombres en orden, como la deja el juego."""
    v = np.frombuffer(bytes(vram), np.uint8)
    fondo = regs[7] & 15
    if not regs[1] & 0x40:
        t = np.full((192, 256), fondo, np.uint8)
    else:
        bits = np.unpackbits(v[_FILA], axis=1).reshape(192, 256)
        col = np.repeat(v[0x2000 + _FILA], 8, axis=1)
        t = np.where(bits, col >> 4, col & 15).astype(np.uint8)
        t[t == 0] = fondo
        lista = t.tolist()
        vdp.sprites(bytes(vram), bytes(regs), lista)
        t = np.array(lista, np.uint8)
    if borde:
        g = np.full((192 + 2 * borde, 256 + 2 * borde), fondo, np.uint8)
        g[borde:-borde, borde:-borde] = t
        t = g
    return t


def imagen(t, z=1):
    im = Image.fromarray(np.repeat(np.repeat(t, z, 0), z, 1) if z > 1 else t, "P")
    im.putpalette(PAL)
    return im


class Camara:
    def __init__(self, m, borde=0, recorte=None):
        self.m, self.borde, self.recorte = m, borde, recorte
        self.fotos, self.cuadro0, self.ultimo = [], m.cuadro, None
        self.activa = True

    def foto(self):
        if not self.activa:
            return
        t = pantalla(self.m.vdp.vram, self.m.vdp.regs, self.borde)
        if self.recorte:
            x0, y0, x1, y1 = self.recorte
            t = t[y0:y1, x0:x1]
        b = t.tobytes()
        if b != self.ultimo:
            self.ultimo = b
            self.fotos.append((self.m.cuadro - self.cuadro0, t))
        self.vista = self.m.cuadro

    vista = 0

    def cuadro(self, m):
        """Para el parametro `cada`: si hace mas de cuatro cuadros que no hay pasada, foto."""
        if m.cuadro - self.vista > 4:
            v = self.vista
            self.foto()
            self.vista = v

    def corta(self):
        """Un salto de escena: el tiempo sigue desde aqui."""
        self.fin = self.m.cuadro - self.cuadro0

    def gif(self, ruta, z=1, espera=50, tope=0):
        """tope: cuadros maximos de una imagen quieta (los menus que esperan una tecla)."""
        fs = self.fotos
        durs = [b[0] - a[0] for a, b in zip(fs, fs[1:])] + [espera]
        if tope:
            durs = [min(d, tope) for d in durs]
        ims, out, ac, hecho = [], [], 0, 0
        for (c, t), d in zip(fs, durs):
            ac += d * 2                                                # centesimas: un cuadro son 2
            v = ac - hecho
            if v < 2:
                continue
            hecho += v
            ims.append(imagen(t, z))
            out.append(v * 10)
        ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=out, loop=0, optimize=False, disposal=1)
        return len(ims), sum(out) / 1000.0
