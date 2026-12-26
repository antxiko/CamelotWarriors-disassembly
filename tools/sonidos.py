#!/usr/bin/env python3
"""Todos los sonidos del juego, sacados jugando en el emulador: se graba lo que el Z80 escribe en el PSG, con el ciclo en que
lo escribe, y tools/psg_sintesis.py lo pasa a sonido.

    musica           0xAA0E: tres voces, 432 pasos de dos cuadros. Suena con la pantalla de carga, en las salas 1C y 1D y al final
    paso, paso_rana  0xA0C1            salto, salto_rana, caida  0xB2A4 y 0xB2BD
    espada           0xA61C            muerte                    0xA3D8 (y el destello 0xA0FE: objeto y altar)
    telefono         0xB45F: el pitido del BIOS, cinco veces por letrero

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import coteja as C  # noqa: E402
import juega as J  # noqa: E402
import maquina as M  # noqa: E402

TROZOS = 24                                                            # los barridos de espada y muerte cambian varias veces por cuadro


class Grabadora:
    def __init__(self, m):
        self.m, self.cuadros = m, []
        self.regs0 = {r: m.maq.psg[r] for r in range(14)}

    def __call__(self, m):
        self.cuadros.append(m.psg_cuadro)

    def cierra(self):
        self.cuadros.append(self.m.psg_escr)
        return self

    def trozos(self):
        """[[(registro, valor)]], TROZOS por cuadro."""
        o = [[] for _ in range(TROZOS * len(self.cuadros))]
        for i, c in enumerate(self.cuadros):
            for t, r, v in c:
                if r != "clic":
                    o[min(len(o) - 1, i * TROZOS + int(t * TROZOS / M.CICLOS_CUADRO))].append((r, v))
        return o


def rutina(d, cuadros=0, m=None):
    """call d en mitad del juego, y los cuadros que se dejen pasar detras."""
    m = m or C.entra(1)
    m.psg_escr = []
    g = Grabadora(m)
    vuelta = m.pc
    m._push(vuelta)
    m.pc = d
    fin = m.sp + 2
    while not (m.pc == vuelta and m.sp == fin):
        if m.ciclos >= M.CICLOS_CUADRO:
            m.un_cuadro()
            g(m)
            continue
        m.para = (vuelta,)
        if not m.un_cuadro():
            g(m)
    m.para = ()
    g.cierra()
    g.cuadros += [[]] * cuadros                                        # la envolvente acaba sola
    return g, m


def jugado(n, guion, rana=0, x=None, y=None):
    if x is None:
        m = C.entra(n)
    else:
        m = J.coloca(C.partida(), n, x, y, 0, rana)
    m.mem[0xEE83] = 0                                                  # sin colisiones: que ningun enemigo corte la grabacion
    J.juega(m, [(0, 0)] * 20)
    m.psg_escr = []
    g = Grabadora(m)
    J.juega(m, guion, cada=g)
    return g.cierra()


def musica():
    m = C.partida()
    m.mem[0xAA0D] = 1
    m.pc = 0xAA0E
    m._push(0xE000)
    m.mem[0xE000:0xE002] = b"\x18\xFE"                                 # jr $: solo la interrupcion
    m.iff = True
    m.psg_escr = []
    g = Grabadora(m)
    m.cuadros(870, g)
    return g


def telefono():
    m = C.partida()
    m.mem[0xEEC2], m.mem[0xEE7C] = 0x1E, 1
    m.hasta_pc(0xB3FA, tope=900)
    m.psg_escr = []
    g = Grabadora(m)
    m.hasta_pc(0xB43E, tope=900, cada=g)                               # justo antes de arrancar la musica
    return g.cierra()


def todos():
    A, D = (1, 0), (3, 0)
    return {
        "musica": musica(),
        "paso": jugado(0x10, [D] * 40, x=20, y=127),
        "paso_rana": jugado(0x0B, [D] * 40, 1, 20, 71),
        "salto": jugado(0x10, [A] + [(0, 0)] * 52, x=20, y=127),
        "salto_rana": jugado(0x0B, [A] + [(0, 0)] * 52, 1, 20, 71),
        "caida": jugado(0x10, [(0, 0)] * 40, x=20, y=20),
        "espada": rutina(0xA61C, 12)[0],
        "muerte": rutina(0xA3D8, 25)[0],
        "telefono": telefono(),
    }


def sintetiza(g):
    import psg_sintesis as ps
    return ps.sintetiza(g.trozos(), 50 * TROZOS, dict(g.regs0, **{8: 0, 9: 0, 10: 0}) if not g.cuadros[0] else g.regs0)


if __name__ == "__main__":
    import psg_sintesis as ps
    d = sys.argv[1] if len(sys.argv) > 1 else "work/web/audio"
    os.makedirs(d, exist_ok=True)
    for n, g in todos().items():
        ps.a_mp3(sintetiza(g), os.path.join(d, n + ".mp3"))
        esc = sum(len(c) for c in g.cuadros)
        print("%-11s %4d cuadros, %5.2f s, %d escrituras" % (n, len(g.cuadros), len(g.cuadros) / 50, esc))
