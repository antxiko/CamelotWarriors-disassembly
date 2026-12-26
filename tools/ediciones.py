#!/usr/bin/env python3
"""Compara la clam case con las otras dos ediciones de la cinta, cada fichero en el sitio donde lo deja su cargador.

La "Jewel case" y la inglesa parten CAMEL1 en dos trozos de 16384 y 7457 bytes cuyas cabeceras dicen 0x88B8; su cargador no hace
caso de la cabecera y los lee directamente en 0x4100 y 0x8100 (0xCA14 y 0xCA1D del cargador de la Jewel case). Las cintas no se distribuyen: se saca antes cada una con tools/tsx_parse.py a work/ed/2 y work/ed/3.
"""
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))


def cuerpo(ed, i):
    d = os.path.join(RAIZ, "work", "ed", str(ed))
    n = sorted(f for f in os.listdir(d) if f.endswith(".bin"))[i]
    return open(os.path.join(d, n), "rb").read()[6:]


def partes(ed):
    if ed == 1:
        return cuerpo(1, 0), cuerpo(1, 1), cuerpo(1, 2), cuerpo(1, 3)
    return cuerpo(ed, 0), cuerpo(ed, 1), cuerpo(ed, 2) + cuerpo(ed, 3), cuerpo(ed, 4)


def tramos(a, b, org):
    out = []
    for i, (x, y) in enumerate(zip(a, b)):
        if x != y:
            if out and org + i - out[-1][1] <= 3:
                out[-1][1] = org + i
            else:
                out.append([org + i, org + i])
    return [(p, a[p - org:q - org + 1], b[p - org:q - org + 1]) for p, q in out]


def compara(ed):
    """{fichero: [(direccion, clam case, la otra)]}"""
    x, y = partes(1), partes(ed)
    assert [len(z) for z in x[1:]] == [len(z) for z in y[1:]]
    return {n: tramos(x[i], y[i], o) for i, n, o in ((1, "pantalla", 0xCB00), (2, "CAMEL1", 0x4100), (3, "CAMEL2", 0xA000))}


if __name__ == "__main__":
    for ed, n in ((2, "Jewel case"), (3, "inglesa, Infogrames 1987")):
        print("== " + n)
        for f, t in compara(ed).items():
            print("  %s: %d bytes distintos en %d tramos" % (f, sum(sum(p != q for p, q in zip(a, b)) for _, a, b in t), len(t)))
            if f != "pantalla":
                for d, a, b in t:
                    print("    %04X  %s\n          %s" % (d, a.hex(" "), b.hex(" ")))
