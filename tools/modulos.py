#!/usr/bin/env python3
"""Los cuatro ficheros de la cinta, y la traza y el listado de cada uno.

    modulos.py saca      de los bloques de la cinta (work/cinta) a work/<modulo>.raw, sin los seis bytes de direcciones
    modulos.py traza     work/<modulo>.trace.json. CAMEL1 y CAMEL2 se trazan juntos, colocados en su sitio
    modulos.py listado   src/<modulo>.asm
"""
import json
import os
import subprocess
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODULOS = {
    "camcar": dict(cinta="05_CAMCAR.bin", org=0xC9DA, titulo="el cargador (fichero CAMCAR)"),
    "cabe": dict(cinta="07_CABE.bin", org=0xCB00, titulo="la pantalla de carga (fichero CABE)"),
    "camel1": dict(cinta="09_CAMEL1.bin", org=0x4100, titulo="graficos, mapa y enemigos (fichero CAMEL1)"),
    "camel2": dict(cinta="11_CAMEL2.bin", org=0xA000, titulo="el programa (fichero CAMEL2)"),
}
JUNTOS = ("camel1", "camel2")


def r(*p):
    return os.path.join(RAIZ, *p)


def saca():
    for m, d in MODULOS.items():
        b = open(r("work", "cinta", d["cinta"]), "rb").read()
        assert b[0] | b[1] << 8 == d["org"] and (b[2] | b[3] << 8) - d["org"] + 1 == len(b) - 6, m
        open(r("work", m + ".raw"), "wb").write(b[6:])
    a, b = (open(r("work", m + ".raw"), "rb").read() for m in JUNTOS)
    a += bytes(MODULOS["camel2"]["org"] - MODULOS["camel1"]["org"] - len(a)) + b
    open(r("work", "juego.raw"), "wb").write(a)


def z80trace(m, org):
    s = subprocess.run([sys.executable, r("tools", "z80trace.py"), r("work", m + ".raw"), hex(org), r("src", m + ".entries"),
                        r("work", m), r("src", m + ".nocode")], capture_output=True, text=True)
    if s.returncode:
        sys.exit(s.stderr)
    print("\n".join(x for x in s.stdout.splitlines() if "codigo" in x or "RECHAZ" in x or "CIEGOS" in x or "binario" in x))


def traza():
    z80trace("camcar", MODULOS["camcar"]["org"])
    z80trace("cabe", MODULOS["cabe"]["org"])
    z80trace("juego", MODULOS["camel1"]["org"])
    t = json.load(open(r("work", "juego.trace.json")))
    for m in JUNTOS:
        a = MODULOS[m]["org"]
        b = a + os.path.getsize(r("work", m + ".raw"))
        bl = [[k, max(a, x), min(b, y)] for k, x, y in t["blocks"] if x < b and y > a]
        n = sum(y - x for k, x, y in bl if k == "c")
        json.dump(dict(report=dict(code_bytes=n, data_bytes=b - a - n), entries=t["entries"], blind=[], params=[], blocks=bl),
                  open(r("work", m + ".trace.json"), "w"), indent=1)


def listado():
    for m, d in MODULOS.items():
        ajenas = [r("src", x + ".notes") for x in MODULOS if x != m]
        subprocess.run([sys.executable, r("tools", "mkasm.py"), r("work", m + ".raw"), hex(d["org"]),
                        r("work", m + ".trace.json"), r("src", m + ".notes"), r("work", "msx.sym"), r("src", m + ".asm"),
                        "CAMELOT WARRIORS (Dinamic) - MSX - " + d["titulo"]] + ajenas, check=True)


if __name__ == "__main__":
    dict(saca=saca, traza=traza, listado=listado)[sys.argv[1]]()
