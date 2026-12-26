#!/usr/bin/env python3
"""El juego ejecutado: lo dibujado contra lo que pinta el, las reglas contra lo que hace, la solucion y los fallos.
Hace falta la BIOS de un MSX1 europeo (MSX_BIOS); sin ella, falla. Tarda unos minutos: juega la partida entera."""
import os
import random
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja as C                                                                                           # noqa: E402
import formatos as F                                                                                         # noqa: E402
import juega as J                                                                                            # noqa: E402
import maquina as M                                                                                          # noqa: E402
import reglas as R                                                                                           # noqa: E402
import solucion as S                                                                                         # noqa: E402

if not os.path.exists(S.GUARDA):
    S.rehace()
import secretos as X                                                                                         # noqa: E402


class Dibujado(unittest.TestCase):
    def test_pantalla_de_carga(self):
        self.assertEqual(C.carga_(), 0)

    def test_las_30_salas(self):
        r = C.salas()
        self.assertEqual(len(r), 30)
        self.assertEqual([x for x in r if sum(x[1:])], [])

    def test_menu_mensajes_y_final(self):
        r = C.pantallas()
        self.assertEqual(len(r), 7)
        self.assertEqual({k: v for k, v in r.items() if v}, {})

    def test_camara_igual_que_el_vdp(self):
        import numpy as np
        import camara
        import vdp
        m = C.entra(0x10)
        for _ in range(10):
            m.pasada()
            a = np.array(vdp.imagen(bytes(m.vdp.vram), bytes(m.vdp.regs), 1))
            self.assertEqual(int((a != camara.pantalla(m.vdp.vram, m.vdp.regs)).sum()), 0)

    def test_mapa_coherente(self):
        """Donde pone cada sala el mapa sale de las salidas: toda flecha une dos salas vecinas."""
        from imagenes import SITIO
        m, n = F.memoria(), 0
        for a, (x, y) in SITIO.items():
            s = F.sala(m, a)
            for k, dx, dy, o in (("der", 1, 0, "izq"), ("abajo", 0, 1, "arriba")):
                b = s[k]
                if b != 1 and SITIO[b] == (x + dx, y + dy) and F.sala(m, b)[o] == a:
                    n += 1
        self.assertEqual(n, 32)


class Reglas(unittest.TestCase):
    def test_una_pasada_de_reglas_es_una_del_juego(self):
        """Mandos al azar (semilla fija) en las 24 salas de suelo fijo: x, y, sentido y enemigos iguales en cada pasada."""
        azar, base, total = random.Random(7), C.partida().guarda(), 0
        for n in range(1, 0x1E):
            s = R.Sala(n)
            if s.suelo_corre:
                continue
            rana = int(7 <= n <= 12)
            for _ in range(2):
                m = M.Maquina()
                m.vuelve(base)
                m.cinta_puesta = True
                while True:
                    x, y = azar.randrange(8, 0xD8), azar.randrange(5, 0x85)
                    if all(s.color(x + a, y + b) & 15 == 0 for a in range(0, 33 if rana else 17, 4)
                           for b in range(0, 30 if rana else 48, 4) if y + b < 190):
                        break
                J.coloca(m, n, x, y, azar.random() < .5, rana)
                g = []
                while len(g) < 100:
                    g += [(azar.choice((0, 1, 3, 3, 7, 7, 1)), azar.random() < .15)] * azar.choice((1, 2, 5, 20))
                r = J.juega(m, g, J.desde(m))
                total += r[1] if r else len(g)
                if r is None or len(r) == 3:
                    continue
                self.assertEqual(r[0], "fin", (hex(n), r))
                if r[2] == "muerto":
                    self.assertEqual(r[4], 1)
                else:
                    self.assertEqual(tuple(r[2][1:]), (r[3], r[5], r[6]))
        self.assertGreater(total, 1000)


class Partida(unittest.TestCase):
    def test_la_solucion_de_un_tiron(self):
        """Del menu al mensaje final solo con el teclado, sin tocar la memoria y sin perder una vida."""
        m = S.rehace(False)
        self.assertEqual(m.mem[0xEEC2], 0x1E)
        self.assertEqual(m.mem[0xEE84], 10)
        self.assertEqual(bytes(m.mem[0x4005:0x4009]), b"\x01\x02\x02\x02")
        m.hasta_pc(0xA437, tope=3000)


class Fallos(unittest.TestCase):
    def test_tecla_m(self):
        r = X.tecla_m()
        self.assertEqual((r["minimo"], r["maximo"]), (1, 15))

    def test_f1(self):
        self.assertLess(X.tecla_f1()["cuadros"], 10)

    def test_el_tono_del_canal_b_sale_de_la_direccion_de_la_tabla(self):
        b = X.tono_b()["canal_b"]
        esperado = [((0xBFDB + 2 * (k + 1)) & 255) - 3 & 255 for k in range(16)]
        self.assertEqual(b[1:17], esperado)

    def test_registro_13(self):
        self.assertEqual(X.salto_registros()["registro_13"][-1], 0xF5)

    def test_por_arriba_a_la_sala_1(self):
        self.assertEqual(X.sale_por_abajo()["sala"], 1)

    def test_espada_acierta_no_se_limpia(self):
        r = X.sin_espada()
        self.assertEqual(r["0D con 1"], [209, 209])
        self.assertEqual(r["14 con 1"], [209])
        self.assertNotIn(209, r["0D con 0"] + r["14 con 0"])

    def test_la_espada_no_llega_al_suelo(self):
        r = X.espada_y_suelo()
        self.assertEqual(r["y_bola"] - r["y_caballero"], 32)
        self.assertGreater(r["hoja_encima_de_su_x"], 0)
        self.assertTrue(r["sigue"])

    def test_entrada_mortal(self):
        r = X.entrada_mortal()
        self.assertEqual(r["vidas"], list(range(10, -1, -1)))
        self.assertEqual(len(set(r["pasadas_hasta_morir"])), 1)
        self.assertTrue(r["vuelve_al_menu"])


if __name__ == "__main__":
    unittest.main()
