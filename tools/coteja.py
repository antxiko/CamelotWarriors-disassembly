#!/usr/bin/env python3
"""Lo que dibuja tools/formatos.py desde la cinta, contra la VRAM que pinta el propio juego en el emulador.

    salas()    las 30 salas y el marco de los mensajes: formas, colores, atributos y dibujos de sprite
    carga_()   la pantalla de carga
    textos()   el menu, las vidas y los mensajes
"""
import sys

import formatos as F
import maquina as M

POR_SALA = 0xB5A2                       # detras de `call salto_carga_sala`
_partida = None


def partida():
    """La maquina parada en entra_en_sala (0xB580), con el mando en cursores."""
    global _partida
    if _partida is None:
        m = M.carga()
        m.pulsa("1")
        m.hasta_pc(M.ENTRA)
        m.pulsa()
        _partida = m.guarda()
    m = M.Maquina()
    m.vuelve(_partida)
    m.cinta_puesta = True
    return m


def entra(n, hasta=M.BUCLE, objetos=(0, 0, 0, 0), rana=False, m=None):
    """Se pone la sala en num_sala (0xEEC2) antes de entra_en_sala y se deja correr hasta el bucle de juego."""
    m = m or partida()
    m.mem[0xEEC2] = n
    m.mem[0xEE7C] = 1
    m.mem[0x4005:0x4009] = bytes(objetos)
    m.hasta_pc(hasta)
    if rana:                            # lo mismo que hace vuelve_rana (0xB7F8)
        m.mem[0xEE44] = 1
    return m


def salas():
    """[(sala, bytes de formas, de colores, de atributos y de dibujos de sprite distintos)]"""
    cinta, out = F.memoria(), []
    base = partida().guarda()
    for n in range(1, 31):
        m = M.Maquina()
        m.vuelve(base)
        entra(n, POR_SALA, m=m)
        a, b = bytes(m.vdp.vram), F.vram_sala(cinta, n)
        s = F.sala(cinta, n)
        nd = sum(x[1] for x in s["sprites"])
        cmp_ = [sum(x != y for x, y in zip(a[p:q], b[p:q])) for p, q in
                ((0, 0x1800), (0x2000, 0x3800), (0x3800, 0x3800 + nd))]
        cmp_.insert(2, sum(a[i] != b[i] for i in F.escritos(cinta, s)))
        out.append((n, *cmp_))
    return out


def carga_():
    m = M.carga(0xCA39)
    v = F.pantalla_carga()
    return sum(x != y for p, q in ((0, 0x1800), (0x2000, 0x3800)) for x, y in zip(m.vdp.vram[p:q], v[p:q]))


def pantallas():
    """{pantalla: bytes de formas y colores distintos}: el menu, las vidas, los cuatro mensajes y el final. Los textos de los
    objetos se provocan poniendo en la sala el color que se busca bajo el personaje, sin andar hasta el."""
    import imagenes as I

    def dif(m, v):
        return sum(x != y for p, q in ((0, 0x1800), (0x2000, 0x3800)) for x, y in zip(m.vdp.vram[p:q], v[p:q]))
    o = {}
    m = M.carga()
    m.hasta_pc(0xA4CB)
    o["menu"] = dif(m, I.menu())
    for k, n, color in (("fuego", 1, 0xF1), ("espejo", 8, 0x70), ("elixir", 0x0E, 0xF1), ("voz", 0x15, 0x61)):
        m = entra(n)
        m.mem[0xEE6D] = color
        m.pc = 0xB354
        m._push(M.BUCLE)
        m.hasta_pc(0xB3D5, tope=900)
        o["mensaje_" + k] = dif(m, I.mensaje(k))
    m = entra(1)
    m.mem[0xEE5D] = 1
    m.pc = 0xB6EC
    m.hasta_pc(0xA437, tope=900)
    o["vidas"] = dif(m, I.vidas(9))
    m = partida()
    m.mem[0xEEC2] = 0x1E
    m.hasta_pc(0xA437, tope=3000)
    o["final"] = dif(m, I.final())
    return o


if __name__ == "__main__":
    print("pantalla de carga: %d bytes distintos de 12288" % carga_())
    mal = 0
    for n, x in pantallas().items():
        print("%-15s %d bytes distintos" % (n, x))
        mal += x
    for x in salas():
        print("sala %02X: formas %d, colores %d, atributos %d, dibujos %d" % x)
        mal += sum(x[1:])
    print("total: %d bytes distintos" % mal)
    sys.exit(1 if mal else 0)
