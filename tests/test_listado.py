#!/usr/bin/env python3
"""Lo que se puede comprobar sin emulador: los listados, la cinta y los formatos. Sin numpy ni PIL."""
import hashlib
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F                                                                                         # noqa: E402
import monta_cinta                                                                                           # noqa: E402
from modulos import MODULOS                                                                                  # noqa: E402

SHA = "0443a180f3a111f5b5750f55adcee6a9615425965b360394776083b62e759032"


def lee(*p):
    return open(os.path.join(RAIZ, *p), encoding="utf-8").read()


def bytes_del_listado(mod):
    """Los bytes que el listado dice que hay: los de datos. {direccion: byte}"""
    out = {}
    for ln in lee("src", mod + ".asm").splitlines():
        m = re.match(r"^\tdef([bw]) ([0-9a-fh,]+)\s*; ([0-9a-f]{4})", ln)
        if m:
            a = int(m.group(3), 16)
            for v in m.group(2).split(","):
                x = int(v.rstrip("h"), 16)
                for k in range(2 if m.group(1) == "w" else 1):
                    out[a] = x >> 8 * k & 255
                    a += 1
    return out


class Listado(unittest.TestCase):
    def test_la_cinta_original(self):
        self.assertEqual(hashlib.sha256(open(os.path.join(RAIZ, "camelot.tsx"), "rb").read()).hexdigest(), SHA)

    def test_la_cinta_montada_es_la_original(self):
        c = monta_cinta.monta(os.path.join(RAIZ, "work", "monta"))
        self.assertEqual(hashlib.sha256(c).hexdigest(), SHA)

    def test_los_datos_del_listado_son_los_de_la_cinta(self):
        for mod, d in MODULOS.items():
            raw = open(os.path.join(RAIZ, "work", mod + ".raw"), "rb").read()
            b = bytes_del_listado(mod)
            self.assertTrue(b, mod)
            self.assertEqual([hex(a) for a, v in b.items() if raw[a - d["org"]] != v], [], mod)

    def test_comentarios(self):
        for mod, minimo in (("camcar", 50), ("camel2", 49)):
            n = c = 0
            for ln in lee("src", mod + ".asm").splitlines():
                m = re.match(r"^\t(?!def)[^;]*;([0-9a-f]{4})(.*)$", ln)
                if m:
                    n += 1
                    c += ";" in m.group(2)
            self.assertGreaterEqual(100.0 * c / n, minimo, mod)

    def test_rutinas_con_nombre(self):
        for mod in ("camcar", "camel2"):
            self.assertEqual(re.findall(r"\bcall\s+(?:\w+,)?L_[0-9A-F]{4}", lee("src", mod + ".asm")), [], mod)

    def test_sin_saltos_indirectos(self):
        t = json.load(open(os.path.join(RAIZ, "work", "juego.trace.json")))
        self.assertEqual(t["blind"], [])


class Formatos(unittest.TestCase):
    def setUp(self):
        self.m = F.memoria()

    def test_31_salas_seguidas(self):
        fin = None
        for n in range(1, 32):
            s = F.sala(self.m, n)
            if n != 7 and fin:
                self.assertEqual(s["dir"], fin, n)
            fin = s["fin"]

    def test_los_enemigos_van_de_lado_o_en_diagonal(self):
        ejes = {e["eje"] for n in range(1, 31) for e in F.sala(self.m, n)["enemigos"]}
        self.assertEqual(ejes, {0, 2})

    def test_pantalla_de_carga(self):
        d, a = F.fichero("CABE")
        self.assertEqual((a, len(d)), (0xCB00, 0x1800 + 0x300 + 1))

    def test_objetos_con_su_color(self):
        for a, c in ((0x7E79, 0xF1), (0x8BAD, 0x70), (0x90B5, 0xF1), (0x9651, 0x61)):
            self.assertEqual(self.m[a], c)

    def test_textos(self):
        def t(a):
            b = self.m[a:self.m.index(0xFF, a)]
            return "".join(chr(64 + x) if x < 0x17 else {0x17: "X", 0x18: "Y", 0x19: "Z", 0x1A: ":", 0x1B: " "}.get(x, "?") for x in b)
        self.assertEqual(t(0xA65A), "EL FUEGO QUE NO QUEMA")
        self.assertEqual(t(0xA670), "EL ESPEJO DE LA SABIDURIA")
        self.assertEqual(t(0xA68A), "EL ELIXIR DE LA VIDA")
        self.assertEqual(t(0xA69F), "LA VOZ DE OTRO MUNDO")
        self.assertEqual(t(0xA6B4), "NO TEMAS JOHNY SOLO HA SIDO")
        self.assertEqual(t(0xA6D0), "UNA HORRIBLE PESADILLA")
        self.assertEqual(t(0xA718), "ELIAS CAMINA Y GERVASIO MARCOS")
        self.assertEqual(bytes(self.m[0xA746:0xA74D]).hex(), "141b1d252422ff")       # T, espacio, 1 9 8 6

    def test_nadie_pide_el_bicho(self):
        piden = [(a, a + n) for x in range(1, 31) for a, n in F.sala(self.m, x)["sprites"]]
        for a, b in ((0x5CC0, 0x5E40), (0x5EC0, 0x5FC0)):
            self.assertFalse([p for p in piden if p[0] < b and p[1] > a])

    def test_la_musica(self):
        for a, notas, pasos in ((0xAC00, 49, 432), (0xACA0, 53, 440), (0xAD40, 57, 432)):
            t = n = 0
            while self.m[a] != 0xFF and self.m[a + 1] != 0xFF:
                t += self.m[a + 2]
                n += 1
                a += 3
            self.assertEqual((n, t), (notas, pasos))


if __name__ == "__main__":
    unittest.main()
