#!/usr/bin/env python3
"""Monta la cinta TSX entera con los cuatro ficheros reensamblados y compara su sha256.

De la original solo se toma lo que no es del juego: los textos de la cabecera TSX y los tiempos de cada bloque
(src/cinta.json, que se guarda la primera vez con --guarda). Las cabeceras de fichero (diez 0xD0 y el nombre) y las tres
direcciones de cada BIN se escriben aqui.   Uso: monta_cinta.py <carpeta con los .bin> <sha256>   |   monta_cinta.py --guarda
"""
import hashlib
import json
import os
import struct
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
from modulos import MODULOS                                                                                  # noqa: E402

EJECUCION = {"camcar": 0xC9DA, "cabe": 0xA189, "camel1": 0xA189, "camel2": 0xA000}


def guarda():
    man = json.load(open(os.path.join(RAIZ, "work", "cinta", "manifest.json")))
    for b in man["blocks"]:
        b.pop("data", None)
    json.dump(man, open(os.path.join(RAIZ, "src", "cinta.json"), "w", encoding="utf-8"), indent=1)


def monta(carpeta):
    man = json.load(open(os.path.join(RAIZ, "src", "cinta.json"), encoding="utf-8"))
    cuerpos = []
    for m, d in MODULOS.items():
        b = open(os.path.join(carpeta, m + ".bin"), "rb").read()
        cuerpos.append(b"\xD0" * 10 + m.upper().ljust(6).encode())
        cuerpos.append(struct.pack("<HHH", d["org"], d["org"] + len(b) - 1, EJECUCION[m]) + b)
    out = bytearray(b"ZXTape!\x1a") + bytes(man["version"])
    for b in man["blocks"]:
        cab = bytes.fromhex(b["head"])
        out.append(b["id"])
        if b["id"] == 0x4B:
            c = cuerpos.pop(0)
            out += struct.pack("<I", len(cab) + len(c)) + cab + c
        else:
            out += cab
    assert not cuerpos
    return bytes(out)


if __name__ == "__main__":
    if sys.argv[1] == "--guarda":
        guarda()
        sys.exit()
    c = monta(sys.argv[1])
    h = hashlib.sha256(c).hexdigest()
    print("  %d bytes  %s" % (len(c), h))
    ok = h == sys.argv[2]
    print("OK: la cinta sale identica" if ok else "DIFIERE de la original")
    sys.exit(0 if ok else 1)
