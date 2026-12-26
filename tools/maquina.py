#!/usr/bin/env python3
"""Camelot Warriors ejecutado entero en un Z80 escrito en Python (tools/z80run.py), con los ciclos de tools/ciclos.py.

Un MSX1 europeo de 50 Hz: la ROM de un Philips VG-8020 (variable MSX_BIOS) arrancada de verdad hasta el BASIC, 64 KB de RAM en
la ranura 3 y el TMS9918 de z80run. Despues se hace lo que hace BLOAD"CAS:",R: CAMCAR a su sitio y salto a su direccion; el
cargador lee los otros tres ficheros por TAPION/TAPIN, que aqui sirven los bytes de la cinta.

Para no tardar horas, siete rutinas y bucles se hacen de golpe, cobrando los ciclos que cuestan (medidos ejecutandolos paso a
paso, ver mide_trucos): FILVRM, LDIRVM y LDIRMV de la BIOS y los cuatro bucles de espera del juego.
Un cuadro: 313 lineas de 228 ciclos (71.364, 50 Hz) y una interrupcion.
"""
import os
import pickle
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from ciclos import ciclos  # noqa: E402
from z80run import Z80  # noqa: E402

CICLOS_CUADRO = 228 * 313
# teclas: fila y bit de la matriz
TECLA = {"1": (0, 1), "2": (0, 2), "n": (4, 3), "m": (4, 2), "f1": (6, 5), "espacio": (8, 0), "izq": (8, 4), "arriba": (8, 5),
         "abajo": (8, 6), "der": (8, 7), "0": (0, 0), "3": (0, 3)}
FOTO_BIOS = os.path.join(F.RAIZ, "work", "arranque.pkl")
FOTO_JUEGO = os.path.join(F.RAIZ, "work", "cargado.pkl")
# direcciones del listado
TITULO, ENTRA, BUCLE = 0xA43D, 0xB580, 0xB670


def bios():
    r = os.environ.get("MSX_BIOS") or "C:/Users/Antxiko/Documents/openMSX/share/systemroms/vg8020_basic-bios1.rom"
    if not os.path.exists(r):
        raise SystemExit("falta la BIOS de un MSX1 europeo: pon su ruta en MSX_BIOS")
    return open(r, "rb").read()[:0x8000]


class Maquina(Z80):
    def __init__(self):
        super().__init__()
        self.rom = bios()
        self.ram = bytearray(0x10000)
        self.a8 = 0
        self.mem = bytearray(0x10000)
        self._mapa(0, True)
        self.iff, self.pend, self.parado = False, False, False
        self.ciclos = self.cuadro = 0
        self.psg_escr, self.psg_cuadro = [], []
        self.cinta, self.cinta_i = [], 0
        self.para = ()
        self.estado = 0
        self.pulsos = 0                                                # cambios del bit 7 del puerto 0xAA (el pitido)
        self.trucos = True
        self.ejecutado = None
        self._psg_reg = 0
        self._puertos()
        self.pc = 0

    # ---- ranuras: 0 = ROM (paginas 0 y 1), 3 = RAM
    def _mapa(self, v, primera=False):
        for p in range(4):
            s0, s1, a = self.a8 >> 2 * p & 3, v >> 2 * p & 3, p << 14
            if s0 == s1 and not primera:
                continue
            if s0 == 3 and not primera:
                self.ram[a:a + 0x4000] = self.mem[a:a + 0x4000]
            self.mem[a:a + 0x4000] = (self.ram[a:a + 0x4000] if s1 == 3 else self.rom[a:a + 0x4000] if s1 == 0 and p < 2
                                      else b"\xFF" * 0x4000)
        self.a8 = v
        self.escribible = [v >> 2 * p & 3 == 3 for p in range(4)]

    def _puertos(self):
        maq, escribe, lee = self.maq, type(self.maq).escribe, type(self.maq).lee

        def sale(p, v):
            p &= 0xFF
            if p == 0xA0:
                self._psg_reg = v & 15
            elif p == 0xA1 and self._psg_reg < 14:
                self.psg_escr.append((self.ciclos, self._psg_reg, v))
            elif p == 0xA8:
                self._mapa(v)
            elif p == 0xAB and not v & 0x80 and v >> 1 & 7 == 7:
                self.psg_escr.append((self.ciclos, "clic", v & 1))
            elif p == 0xAA:
                self.psg_escr.append((self.ciclos, "clic", v >> 7))
            escribe(maq, p, v)

        def entra(p):
            p &= 0xFF
            if p == 0x99:
                self.vdp.medio = None
                v, self.estado = self.estado, 0
                return v
            if p == 0xA8:
                return self.a8
            if p == 0xAA:
                return maq.fila
            return lee(maq, p)
        maq.escribe, maq.lee = sale, entra

    NO = ("maq", "vdp", "rom", "psg_escr", "psg_cuadro", "para", "ejecutado")

    def guarda(self):
        d = {k: v for k, v in self.__dict__.items() if k not in self.NO}
        v, q = self.vdp, self.maq
        return pickle.dumps((d, bytes(v.vram), bytes(v.regs), v.dir, v.medio, bytes(q.psg), q.psg_reg, q.fila, bytes(q.teclado)))

    def vuelve(self, foto):
        d, vr, rg, di, me, ps, pr, fi, te = pickle.loads(foto)
        self.__dict__.update(d)
        v, q = self.vdp, self.maq
        v.vram[:], v.regs[:], v.dir, v.medio = vr, rg, di, me
        q.psg[:], q.psg_reg, q.fila, q.teclado[:] = ps, pr, fi, te
        self.psg_escr, self.psg_cuadro = [], []

    def _escribir(self, d, v):
        d &= 0xFFFF
        if self.escribible[d >> 14]:
            self.mem[d] = v & 0xFF

    # ---- los atajos: lo mismo que la rutina, y sus ciclos
    def _truco(self, pc):
        v = self.vdp.vram
        if pc == 0x0056 or pc == 0x0059 or pc == 0x005C:
            if self.a8 & 3:
                return False
            hl, de, n = self.hl, self.de, self.bc or 0x10000
            if pc == 0x0056:
                for i in range(n):
                    v[(hl + i) & 0x3FFF] = self.a
                self.ciclos += FILVRM[0] + FILVRM[1] * n
            elif pc == 0x005C:
                for i in range(n):
                    v[(de + i) & 0x3FFF] = self.mem[(hl + i) & 0xFFFF]
                self.hl, self.de = de, (hl + n) & 0xFFFF
                self.ciclos += LDIRVM[0] + LDIRVM[1] * n
            else:
                for i in range(n):
                    self._escribir(de + i, v[(hl + i) & 0x3FFF])
                self.de = (de + n) & 0xFFFF
                self.ciclos += LDIRMV[0] + LDIRMV[1] * n
            self.bc = 0
            self.a = 0
            self.iff = True                                            # las tres pasan por SETWRT/SETRD, que acaba en ei
            self.pc = self._pop()
            return True
        if self.a8 >> 4 & 3 != 3:
            return False
        if pc == 0xBFD2:                                               # dec a / jr nz: 18 ciclos
            n, c = self.a or 256, 18
        elif pc == 0xC474:                                             # push af / pop af / dec a / jr nz
            n, c = self.a or 256, 12 + 11 + 5 + 13
        elif pc == 0xA3E5:
            n, c = self.a or 256, 18
        elif pc == 0xA629:                                             # push af / pop af / djnz
            n, c = self.b or 256, 12 + 11 + 14
            self.b = 0
            self.ciclos += n * c - 5
            self.pc = 0xA62D
            return True
        else:
            return False
        self.a = 0
        self.f |= 0x42
        self.ciclos += n * c - 5
        self.pc = {0xBFD2: 0xBFD5, 0xC474: 0xC479, 0xA3E5: 0xA3E8}[pc]
        return True

    TRUCOS = frozenset((0x0056, 0x0059, 0x005C, 0xBFD2, 0xC474, 0xA3E5, 0xA629))

    def _cinta(self, pc):
        """TAPION espera la guia del bloque siguiente, TAPIN da un byte y TAPIOF para."""
        if pc == 0x00E1:
            self.bloque, self.cinta_i = self.cinta.pop(0), 0
        elif pc == 0x00E4:
            self.a = self.bloque[self.cinta_i]
            self.cinta_i += 1
        self.f &= ~1
        self.ciclos += 200
        self.pc = self._pop()

    def paso(self):
        pc = self.pc
        if self.trucos and pc in self.TRUCOS and self._truco(pc):
            return
        if self.cinta_puesta and pc in (0xE1, 0xE4, 0xE7):
            return self._cinta(pc)
        op = self.mem[pc]
        if op == 0xF3:
            self.iff = False
        elif op == 0xFB:
            self.iff = True
        if self.ejecutado is not None:
            self.ejecutado.add(pc)
        bc = self.bc
        self._una()
        self.ciclos += ciclos(self.mem, pc, self.pc, bc, self.bc)

    cinta_puesta = False

    def un_cuadro(self):
        """Un cuadro entero, o hasta self.para (devuelve True si ha parado ahi)."""
        mem = self.mem
        while self.ciclos < CICLOS_CUADRO:
            if self.pend and self.iff and mem[(self.pc - 1) & 0xFFFF] != 0xFB:
                self.pend = self.iff = False
                self.estado |= 0x80
                if self.parado:
                    self.parado = False
                    self.pc = (self.pc + 1) & 0xFFFF
                self._push(self.pc)
                self.pc = 0x0038
                self.ciclos += 14
            if self.parado:
                self.ciclos = CICLOS_CUADRO
                break
            self.paso()
            if self.pc in self.para:
                return True
        self.ciclos -= CICLOS_CUADRO
        self.cuadro += 1
        self.pend = True
        self.psg_cuadro, self.psg_escr = self.psg_escr, []
        return False

    def hasta_pc(self, *pcs, tope=3000, cada=None):
        """Hasta que toque ejecutar uno de esos sitios. Devuelve los cuadros que ha tardado."""
        self.para, n = pcs, 0
        while not self.un_cuadro():
            n += 1
            if cada:
                cada(self)
            assert n < tope, "no llega a %s" % [hex(x) for x in pcs]
        self.para = ()
        return n

    def cuadros(self, n, cada=None):
        for _ in range(n):
            self.un_cuadro()
            if cada:
                cada(self)

    def pasada(self, cada=None, tope=600):
        """Una vuelta entera del bucle de juego (0xB670)."""
        # si la interrupcion cae justo en 0xB670 se vuelve a pasar por ahi: primero hay que salir de el
        n = self.hasta_pc(BUCLE + 2, tope=tope, cada=cada)
        return n + self.hasta_pc(BUCLE, tope=tope, cada=cada)

    def pulsa(self, *teclas):
        self.maq.teclado[:] = bytes([0xFF]) * 12
        for t in teclas:
            f, b = TECLA[t]
            self.maq.teclado[f] &= ~(1 << b) & 0xFF

    def imagen(self, escala=1):
        import vdp
        return vdp.imagen(bytes(self.vdp.vram), bytes(self.vdp.regs), escala)


# ciclos fijos y por byte de las tres rutinas de bloques de la BIOS del VG-8020, medidos por mide_trucos()
FILVRM, LDIRVM, LDIRMV = (129, 65), (111, 57), (138, 57)


def mide_trucos():
    """Los ejecuta paso a paso y da (fijo, por byte) de cada una."""
    out = {}
    for nom, d in (("FILVRM", 0x56), ("LDIRVM", 0x5C), ("LDIRMV", 0x59)):
        t = []
        for n in (0x100, 0x200, 0x300):
            m = arranca()
            m.trucos, m.iff, m.pend = False, False, False
            m.a, m.hl, m.de, m.bc, m.sp = 0, 0x2000, 0xD000, n, 0xF000
            if d == 0x5C:
                m.hl, m.de = m.de, m.hl
            m._push(0xE000)
            m.pc, m.ciclos = d, 0
            while m.pc != 0xE000:
                m.iff = False
                m.paso()
            t.append(m.ciclos)
        out[nom] = (t[0] - (t[1] - t[0]), (t[1] - t[0]) / 256.0, t)
    return out


def arranca():
    """El MSX encendido y en el BASIC."""
    m = Maquina()
    if os.path.exists(FOTO_BIOS):
        m.vuelve(open(FOTO_BIOS, "rb").read())
        return m
    m.cuadros(400)
    open(FOTO_BIOS, "wb").write(m.guarda())
    return m


def carga(hasta=TITULO):
    """BLOAD"CAS:",R: hasta el menu del juego."""
    if hasta == TITULO and os.path.exists(FOTO_JUEGO):
        m = Maquina()
        m.vuelve(open(FOTO_JUEGO, "rb").read())
        m.cinta_puesta = True
        return m
    m = arranca()
    d, a = F.fichero("CAMCAR")
    m.mem[a:a + len(d)] = d
    m.cinta = []
    for f in ("06", "07", "08", "09", "10", "11"):
        m.cinta.append(open(os.path.join(F.CINTA, "block%s.raw" % f), "rb").read())
    m.cinta_puesta = True
    m.pc = a
    m.hasta_pc(hasta, tope=20000)
    if hasta == TITULO:
        open(FOTO_JUEGO, "wb").write(m.guarda())
    return m


if __name__ == "__main__":
    print(mide_trucos())
