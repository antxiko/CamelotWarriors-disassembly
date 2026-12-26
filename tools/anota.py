#!/usr/bin/env python3
"""Monta src/<modulo>.notes con lo escrito a mano en src/<modulo>.mano y con el nombre de cada variable donde se usa.

El .mano sigue el listado instruccion a instruccion:

    = texto                     cabecera antes de la etiqueta que viene
    @L_A022 nombre | que hace   etiqueta
    ld a,(ee98) > comentario    busca hacia delante la siguiente instruccion que empiece asi y la comenta
    @+a09a                      sigue buscando desde esa direccion
    D / F ...                   pasan tal cual a las notas

Las variables (src/variables.txt) ponen su frase en las instrucciones que las usan y que no llevan comentario a mano, y los
atributos de sprite dicen de que sprite son. Si algo no casa, falla.  Uso: anota.py  (sin argumentos, los cuatro modulos)
"""
import json
import os
import re
import subprocess
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
from modulos import MODULOS                                                                                  # noqa: E402


def instrucciones(mod):
    """[(direccion, texto normalizado)] del modulo, con z80dasm sobre cada tramo de codigo."""
    org = MODULOS[mod]["org"]
    d = open(os.path.join(RAIZ, "work", mod + ".raw"), "rb").read()
    out = []
    for t, a, b in json.load(open(os.path.join(RAIZ, "work", mod + ".trace.json")))["blocks"]:
        if t != "c":
            continue
        tmp = os.path.join(RAIZ, "work", "_anota.bin")
        open(tmp, "wb").write(d[a - org:b - org])
        w = os.path.join(RAIZ, "work")
        r = subprocess.run(["z80dasm", "-a", "-g", hex(a), tmp], capture_output=True, text=True,
                           env=dict(os.environ, TMP=w, TEMP=w))
        os.unlink(tmp)
        for ln in r.stdout.splitlines():
            m = re.match(r"^\t(.*?)\s*;\s*([0-9a-f]{4})\b", ln)
            if m:
                s = re.sub(r"\s+", " ", m.group(1))
                pc = int(m.group(2), 16)
                s = re.sub(r"\$([+-]\d+)", lambda q: "0%04xh" % (pc + int(q.group(1))), s)
                out.append((int(m.group(2), 16), re.sub(r"\b0([0-9a-f]{2,4})h\b", r"\1", s)))
    return out


def variables():
    v = {}
    for ln in open(os.path.join(RAIZ, "src", "variables.txt"), encoding="utf-8"):
        if ln.startswith("0x"):
            a, r = ln.split(None, 1)
            n, frase = r.split("|", 1)
            v[int(a, 0)] = (n.strip(), frase.strip())
    return v


CAMPO = ("y", "x", "dibujo", "color")


def solo_nombre(txt, v):
    """El comentario que pone la variable, o el sprite, cuando no hay otro."""
    m = re.search(r"\(([0-9a-f]{4})\)", txt)
    if m and int(m.group(1), 16) in v:
        n, frase = v[int(m.group(1), 16)]
        return "%s: %s" % (n, frase)
    m = re.match(r"ld (?:hl|de|bc|ix|iy),([0-9a-f]{4})$", txt)
    if m:
        a = int(m.group(1), 16)
        if a in v:
            return "%s: %s" % v[a]
        if 0x1B00 <= a < 0x1B80:
            return "atributos del sprite %d (%s)" % ((a - 0x1B00) // 4, CAMPO[a & 3])
    return None


def etiquetas():
    """La frase de cada rutina, para ponerla donde se la llama."""
    e = {}
    for m in MODULOS:
        for ln in open(os.path.join(RAIZ, "src", m + ".mano"), encoding="utf-8"):
            x = re.match(r"@L_([0-9A-F]{4}) \w+ \| (.+)", ln)
            if x and not x.group(2).startswith("entrada de"):
                e[int(x.group(1), 16)] = x.group(2).strip()
            elif x:
                e[int(x.group(1), 16)] = x.group(2).strip()[len("entrada de "):]
    return e


def monta(mod, v):
    fuente = os.path.join(RAIZ, "src", mod + ".mano")
    ins = instrucciones(mod)
    sitio = {a: i for i, (a, _) in enumerate(ins)}
    notas, coment, i, errores, cab = [], {}, 0, [], []
    for n, ln in enumerate(open(fuente, encoding="utf-8"), 1):
        ln = ln.rstrip("\n")
        if not ln.strip() or ln.startswith("#"):
            continue
        if ln.startswith("= "):
            cab.append(ln[2:])
        elif ln.startswith("@+"):
            a = int(ln[2:].split()[0], 16)
            while a not in sitio:
                a += 1
            i = sitio[a]
        elif ln.startswith("@"):
            etq, resto = ln[1:].split(None, 1)
            a = int(etq[2:], 16)
            nom, frase = [x.strip() for x in (resto.split("|", 1) + [""])[:2]]
            if a not in sitio:
                errores.append("linea %d: %s no es una instruccion" % (n, etq))
                continue
            i = sitio[a]
            notas += ["B 0x%04X %s" % (a, c) for c in cab]
            cab = []
            notas.append("L 0x%04X %s %s" % (a, nom, frase))
        elif ln[:2] in ("D ", "F ", "B "):
            notas.append(ln)
        else:
            pat, com = [x.strip() for x in ln.split(">", 1)]
            m = re.search(r"L_([0-9A-F]{4})", pat)
            pat = re.sub(r"L_([0-9A-F]{4})", lambda q: q.group(1).lower(), pat) if m else pat
            j = i
            while j < len(ins) and j < i + 70 and not ins[j][1].startswith(pat):
                j += 1
            if j >= len(ins) or j >= i + 70:
                errores.append("linea %d: no encuentro '%s' tras 0x%04X" % (n, pat, ins[i][0] if i < len(ins) else 0))
                continue
            if com:
                coment[ins[j][0]] = com
            i = j + 1
    mano, frases = len(coment), etiquetas()
    for a, txt in ins:
        if a not in coment:
            c = solo_nombre(txt, v)
            m = re.match(r"(?:call|jp) (?:\w+,)?([0-9a-f]{4})$", txt)
            if m and not c:
                c = frases.get(int(m.group(1), 16))
            if c:
                coment[a] = c
    # `ld a,(var) / dec a / jr z`: la pregunta que hay detras, en el salto
    for (_, x), (_, y), (c, z) in zip(ins, ins[1:], ins[2:]):
        m = re.match(r"ld a,\(([0-9a-f]{4})\)$", x)
        q = re.match(r"(?:jr|jp|ret|call) (n?z)\b", z)
        if m and q and y == "dec a" and c not in coment and int(m.group(1), 16) in v:
            f = v[int(m.group(1), 16)][1]
            if f.startswith("1 = "):
                coment[c] = ("si " if q.group(1) == "z" else "si no: ") + f[4:]
    with open(os.path.join(RAIZ, "src", mod + ".notes"), "w", encoding="utf-8", newline="\n") as f:
        f.write("# Lo monta tools/anota.py con src/%s.mano y src/variables.txt: no tocar a mano\n" % mod)
        f.write("\n".join(notas) + "\n")
        for a in sorted(coment):
            f.write("C 0x%04X %s\n" % (a, coment[a]))
    for e in errores:
        print("  %s.mano, %s" % (mod, e))
    print("%s: %d instrucciones, %d comentadas a mano, %d por su variable o por la rutina que llaman, %.1f %%"
          % (mod, len(ins), mano, len(coment) - mano, 100.0 * len(coment) / max(1, len(ins))))
    return len(errores)


if __name__ == "__main__":
    v = variables()
    sys.exit(1 if sum(monta(m, v) for m in MODULOS) else 0)
