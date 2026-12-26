#!/usr/bin/env python3
"""Las reglas de una pasada del bucle de juego (0xB670), transcritas del listado, para calcular el camino de cada sala sin
tantear. tools/solucion.py busca con ellas y despues lo juega de verdad en el emulador, que es quien decide.

No estan los enemigos de las salas de suelo movil (0xC5AB): dependen del reloj del MSX (JIFFY), no de las pasadas.
"""
import formatos as F

CINTA = F.memoria()
SALTO = {0: [(CINTA[0xBFDB + 2 * i], CINTA[0xBFDC + 2 * i]) for i in range(40)],
         1: [(CINTA[0xC02B + 2 * i], CINTA[0xC02C + 2 * i]) for i in range(42)]}


def m8(a):
    """El signo que deja `cp`: cierto si es negativo."""
    return a & 0x80 != 0


class Sala:
    """Lo fijo de una sala: colores, salidas, enemigos en su sitio, fondos animados."""

    def __init__(self, n, ficha=0, rana=0):
        self.n = n
        s = self.s = F.sala(CINTA, n)
        v = F.vram_sala(CINTA, n)
        if ficha:                                                     # el objeto ya cogido: color 0
            a = {1: 0x7E79, 8: 0x8BAD, 0x0E: 0x90B5, 0x15: 0x9651}[n]
            m = bytearray(CINTA)
            m[a] = 0
            v = bytearray(0x4000)
            F.pinta_formas(v, m, F.sala(m, n))
            F.pon_sprites(v, m, F.sala(m, n))
        if rana:                                                      # por debajo de la fila 23 se leen los dibujos de sprite
            v[0x3800:0x3B00] = CINTA[0x4AC0:0x4DC0]
        if n == 0x14:                                                 # prepara_muro (0xA158) tine toda la franja
            for f in range(8):
                v[0x2F58 + 256 * f:0x2FF0 + 256 * f] = b"\xA0" * 0x98
        self.v = v
        self.suelo_corre = s["suelo_formas"] != 0
        self.pies = 0x30 if n in (0x13, 0x14) else 0x31
        self.cabeza = 3 if n in (7, 8, 0xD, 0xE, 0x17, 0x18, 0x13, 0x14) else 0x0A
        self.inicio = (v[0x1B21], v[0x1B20])
        self.fondos = []
        m, a = CINTA, s["animacion_dir"]
        if s["animacion"]:
            nc = m[a + 1]
            cu = [F.le(m, a + 4), F.le(m, a + 6)] + ([F.le(m, a + 10), F.le(m, a + 12)] if nc == 4 else [])
            # el cuadro que se pone va por el estado; el primero que se pone es b, porque la ficha trae estado 1
            self.fondos.append((3, F.le(m, a + 2), [(m[g], m[g + 1]) for g in cu]))
            if s["animacion"] == 2:
                cu = [F.le(m, a + 12), F.le(m, a + 10)]
                self.fondos.append((2, F.le(m, a + 14), [(m[g], m[g + 1]) for g in cu]))
        self.enemigos0 = []
        for i, e in enumerate(s["enemigos"]):
            p = 0x1B30 + 16 * i
            self.enemigos0.append((e["sentido"], 0, 1, e["dibujo"], e["dibujo_2"], v[p], v[p + 1], 0))
        self.muro = None
        if n == 0x14:
            self.muro = [[sum(v[0x0F58 + 256 * f + 8 * c + li] << 8 * (18 - c) for c in range(19)) for li in range(8)]
                         for f in range(8)]

    def color(self, x, y):
        return self.v[0x2000 + (((y >> 3) << 8 | (x & 0xF8) | (y & 7)) & 0x1FFF)]


class Juego:
    """El estado que cambia. clave() es lo que lo distingue para la busqueda."""
    CAMPOS = ("x", "y", "izq", "rana", "anda_der", "anda_izq", "saltando", "en_salto", "queda", "tabla", "agachado", "cayendo",
              "aire", "pared_izq", "pared_der", "techo", "cuenta_mando", "pisado", "lado", "corrido", "espada", "postura", "hoja",
              "esp_lado", "acierta", "escalera", "boton")

    def __init__(self, sala, x, y, izq=0, rana=0):
        self.sala = sala
        for c in self.CAMPOS:
            setattr(self, c, 0)
        self.x, self.y, self.izq, self.rana = x, y, izq, rana
        self.hoja = None
        self.enem = list(sala.enemigos0)
        self.vaiven = 0
        self.t = 0
        a = sala.s["animacion_dir"]                                  # la ficha trae la cuenta ya empezada
        self.fcu = [CINTA[a + 9], 0][:len(sala.fondos)]
        self.burb = [0, 0, 0xB8, 0]                                   # espera, sube, x, y
        self.dragon = [0, 0]
        self.muro_x = 0
        self.muro_vuelve = 0
        self.fin = None
        self.corre = 0
        self.altar = 1                                                # 0 si el altar no hace nada: sin objeto, o ya usado

    def copia(self):
        j = Juego.__new__(Juego)
        j.__dict__.update(self.__dict__)
        j.enem, j.fcu, j.burb, j.dragon = self.enem[:], self.fcu[:], self.burb[:], self.dragon[:]
        return j

    def clave(self):
        esp = {0x40, 0x41, 0xF1, 0x70, 0x61}
        return (self.x, self.y, self.izq, self.anda_der, self.anda_izq, self.saltando, self.en_salto,
                self.queda if self.en_salto else 0, self.tabla if self.en_salto else 0, self.agachado, self.cayendo, self.aire,
                self.pared_izq, self.pared_der, self.cuenta_mando, self.pisado if self.pisado in esp else 0,
                self.lado if self.lado in esp else 0, self.corrido, self.espada, self.postura if self.espada else 0, self.hoja,
                self.esp_lado if self.espada else 0, self.escalera, self.boton, tuple(e[5] == 0xD1 for e in self.enem))

    # ------------------------------------------------ una pasada: mando = direccion (0, 1, 3, 7), boton
    def pasada(self, dire, boton=0):
        s = self.sala
        self.t += 1
        self.corre = 0
        if s.suelo_corre:
            if self.x == 0x78:
                self.corre = 1
            elif (self.x - 1 if self.izq else self.x + 1) == 0x78:
                self.x = 0x78
                self.corre = 1
        self._mando(dire, boton)
        muerto = False
        if not s.suelo_corre:
            for i in range(len(self.enem)):
                if self._enemigo(i):
                    muerto = True
                    break
        muerto |= self._fondos() | self._burbuja()
        if self.pisado == 0x40 and not self.rana and self.y >= 0x8A:
            muerto = True
        if s.n == 0x12:
            muerto |= self._dragon()
        if s.n == 0x14:
            muerto |= self._muro()
        if muerto:
            self.fin = "muerto"
            return
        if self.pisado == 0x41 and self.altar:
            self.fin = "altar"
            return
        if s.n in (1, 8, 0xE, 0x15):
            c = {1: 0xF1, 8: 0x70, 0xE: 0xF1, 0x15: 0x61}[s.n]
            if c in (self.pisado, self.lado):
                self.fin = "objeto"
                return
        if self._salidas():
            return
        if s.n in (0x18, 0x1A) and not self.escalera:
            self._escalera_entra()
            if self.escalera:                                         # en la pasada de subir a ella no se mueve
                return
        if self.escalera:
            self._escalera(dire)
            return
        self._suelo()
        if self.aire:
            self._cae()
        if not self.rana:
            if self.espada:
                self._espada(self.boton)
            elif self.boton:
                self.espada, self.esp_lado, self.postura = 1, self.izq, 0x30
        if self.anda_der:
            self._anda(3, dire)
        if self.anda_izq:
            self._anda(7, dire)
        if self.saltando:
            self._salta()

    def _mando(self, d, boton):
        if self.escalera or self.saltando or self.aire:
            return                                                    # el boton se queda como estaba
        self.boton = boton
        if boton or self.espada:
            self.anda_der = self.anda_izq = self.saltando = 0
            return
        if self.anda_der or self.anda_izq:
            return
        if d == 1:
            self.saltando = 1
        elif d == 3:
            self.anda_der, self.izq = 1, 0
        elif d == 7:
            self.anda_izq, self.izq = 1, 1

    # ------------------------------------------------ los colores
    def _mira(self, x, y):
        c = self.pisado = self.sala.color(x & 255, y & 255)
        return c & 15

    def _lado(self, x):
        if self.rana:
            hasta, e = self.y + 0x16, self.y
        else:
            hasta, e = self.y + 0x2E, self.y + 0x0B
        while True:
            e += 3
            if hasta < e:
                return 0
            p = self._mira(x, e)
            self.lado = self.pisado
            if p:
                return 1

    def _prueba_izq(self):
        if not self.corre:
            self.pared_izq = self._lado(self.x - 2)

    def _prueba_der(self):
        if not self.corre:
            self.pared_der = self._lado(self.x + (0x22 if self.rana else 0x12))

    def _suelo(self):
        e = self.y + (0x19 if self.rana else self.sala.pies)
        self.aire = 1
        for c in range(self.x + 4, self.x + 0x11, 2):
            if self._mira(c, e):
                self.aire = 0
                return

    def _techo(self):
        e = self.y + (0 if self.rana else self.sala.cabeza)
        self.techo = 0
        for c in range(self.x + 2, self.x + 0x11, 2):
            if self._mira(c, e):
                self.techo = 1
                return

    # ------------------------------------------------ moverse
    def _cae(self):
        if self.saltando:
            return
        self.anda_der = self.anda_izq = 0
        if not self.cayendo:
            self.cayendo = 1
            self._postura(0x6C)
        self.y += 3
        self._suelo()
        if not self.aire:
            self.y -= 2
        self._suelo()
        if not self.aire:
            self.cayendo = 0
            self._postura(0x18)

    def _postura(self, p):
        """La rana, ademas, se ajusta a la fila de casillas: postura_rana (0xC4CA) sigue en ajusta_rana_a_casilla."""
        if self.rana:
            self.y = (self.y - 4) & 255 | 7
        else:
            self.postura = p

    def _corre_suelo(self, d):
        """El suelo un punto; al completar la vuelta el personaje vuelve a andar."""
        self.corrido = (self.corrido - 1 if d == 3 else self.corrido + 1) & 255
        if self.corrido == (0 if d == 3 else 0xFA):
            self.corre = 0
        return self.corre

    def _anda(self, d, dire):
        quieto = self.corre and self._corre_suelo(d)
        if not quieto:
            if d == 3:
                if self.pared_der:
                    self.pared_der = 0
                else:
                    self.x += 1
            elif self.pared_izq:
                self.pared_izq = 0
            else:
                self.x -= 1
        self.cuenta_mando += 1
        if self.cuenta_mando == 2:
            self.cuenta_mando = 0
            if self.aire or dire != d:
                self.anda_der = self.anda_izq = self.cayendo = 0
                if self.rana:
                    self._postura(0)
        if d == 3:
            self._prueba_der()
        else:
            self._prueba_izq()

    def _salta(self):
        if not self.en_salto:
            self.agachado += 1
            self._postura(0x54)
            if self.agachado != 4:
                return
            self._postura(0x60)
            self.en_salto, self.agachado, self.tabla, self.queda = 1, 1, 0, 0x28
        if self.queda == 3:
            self.tabla -= 5
            self.queda = 8
        if self.queda == 1:
            self.agachado += 1
            self._postura(0x54)
            if self.agachado != 4:
                return
            self.en_salto = self.saltando = self.agachado = 0
            self._postura(0x18)
            self.y = (self.y - 4) & 255 | 7
            return
        self.queda -= 1
        self._prueba_der()
        self._prueba_izq()
        self._techo()
        c, b = SALTO[self.rana][self.tabla]
        self.tabla += 1
        b = b - 256 if b & 0x80 else b
        if b <= 0:
            self._suelo()
            if not self.rana:
                self.postura = 0x6C
            if not self.aire:
                self.queda = 1
                self.y = (self.y - 4) & 255 | 7
                self._postura(0x18)
                if self.rana:                                         # postura_rana gasta BC, que llevaba el avance y la subida
                    b = c = 0
                self.cayendo = 0
        pared = self.pared_izq if self.izq else self.pared_der
        if self.techo:
            if pared:
                self.queda = 1
                self.en_salto = self.saltando = self.agachado = 0
                return
            b = min(b, 0)
        elif pared:
            c = 0
        self.y = (self.y - b) & 255                                   # de y = 3 a 0xFF: entonces sale por abajo, no por arriba
        if self.corre and self._corre_suelo(7 if self.izq else 3):
            return
        self.x += -c if self.izq else c

    def _salidas(self):
        s = self.sala.s
        # los `sbc hl,bc` de 0xC675 arrastran el acarreo de la resta anterior: por la izquierda se sale ya con x = 3
        if self.x >= (0xDD if self.rana else 0xED):
            self.fin = ("sale", s["der"], 5, self.y)
        elif self.x < 4:
            self.fin = ("sale", s["izq"], 0xDC if self.rana else 0xEB, self.y)
        elif self.y < 2:
            self.fin = ("sale", s["arriba"], self.x, 0x89)
        elif self.y >= (0xA5 if self.rana else 0x8C):
            self.fin = ("sale", s["abajo"], self.x, 5)
        return self.fin is not None

    # ------------------------------------------------ espada
    def _pon_hoja(self):
        self.hoja = ((self.y + 7) & 255, (self.x + (-16 if self.esp_lado else 16)) & 255)

    def _espada(self, boton):
        if self.espada == 1:
            if self.postura == 0x48:
                self.espada = 2
                return
            self.postura += 0x0C
            if self.postura == 0x3C:
                self._pon_hoja()
            if self.postura == 0x48:
                self.hoja = None
            return
        if self.espada != 3:
            if boton:
                return
            self.espada = 3
        if self.postura == 0x30:
            self.postura = 0x18
            self.espada = 0
            return
        self.postura -= 0x0C
        if self.postura == 0x3C:
            self._pon_hoja()
        if self.postura == 0x30:
            self.hoja = None

    # ------------------------------------------------ enemigos y trampas
    def _toca(self, b, c):
        x, y = self.x, self.y
        if self.rana:
            return not (not m8(x - 0x14 - c) or m8(x + 0x16 - c) or not m8(y - 0x14 - b) or m8(y + 0x16 - b))
        return not (not m8(x - 0x0E - c) or m8(x + 0x0C - c) or not m8(y - 0x0E - b) or m8(y + 0x28 - b))

    def _da_espada(self, b, c):
        if self.sala.n in (0x0D, 0x14):
            return self.acierta
        self.acierta = 0
        if self.hoja is None:
            return 0
        hy, hx = self.hoja
        if not m8(hy - 10 - b) or m8(hy + 16 - b):
            return 0
        if self.izq:
            if m8(hx - c) or not m8(hx - 0x14 - c):
                return 0
        elif m8(hx + 14 - c) or not m8(hx - 6 - c):
            return 0
        self.acierta = 1
        return 1

    def _enemigo(self, i):
        e = self.sala.s["enemigos"][i]
        for _ in range(e["velocidad"]):
            sen, pas, fase, dib, dib2, y, x, antes = self.enem[i]
            pas += 1
            if pas == e["ritmo"]:
                pas = 0
                if dib == dib2:
                    if self.vaiven:
                        fase -= 1
                        if fase == 1:
                            self.vaiven = 0
                    else:
                        fase += 1
                        if fase == e["fases"]:
                            self.vaiven = 1
                else:
                    fase = 1 if fase == e["fases"] else fase + 1
            toca = self._toca(y, x)
            if not self.rana:
                if y == 0xD1:
                    self.enem[i] = (sen, pas, fase, dib, dib2, y, x, antes)
                    if toca:
                        return True
                    continue
                if self._da_espada(y, x):
                    self.enem[i] = (sen, pas, fase, dib, dib2, 0xD1, x, antes)
                    if toca:
                        return True
                    continue
            if e["eje"] == 2:
                sen, y, x, antes, giro = self._diagonal(e, sen, y, x, antes)
                if giro:
                    dib, dib2 = dib2, dib
            else:
                p = y if e["eje"] else x
                if sen != 1:
                    if p == e["max"]:
                        sen, dib, dib2 = 1, dib2, dib
                    else:
                        p += 1
                elif p == e["min"]:
                    sen, dib, dib2 = 0, dib2, dib
                else:
                    p -= 1
                if e["eje"]:
                    y = p
                else:
                    x = p
            self.enem[i] = (sen, pas, fase, dib, dib2, y, x, antes)
            if toca:
                return True
        return False

    def _diagonal(self, e, sen, y, x, antes):
        antes = sen
        if sen == 1:
            y, x = y - 1, x + 1
            nuevo = 3 if y == e["y_max"] else 2 if x == e["max"] else 0
        elif sen == 2:
            y, x = y - 1, x - 1
            nuevo = 4 if y == e["y_max"] else 1 if x == e["min"] else 0
        elif sen == 3:
            y, x = y + 1, x + 1
            nuevo = 1 if y == e["y_min"] else 4 if x == e["max"] else 0
        else:
            y, x = y + 1, x - 1
            nuevo = 2 if y == e["y_min"] else 3 if x == e["min"] else 0
        if not nuevo:
            return sen, y & 255, x & 255, antes, False
        y0 = y + (1 if sen in (1, 2) else -1)
        x0 = x - (1 if sen in (1, 3) else -1)
        cambia = not self.sala.s["cambia_dibujo"] == 1 and not (nuevo + 2 == antes or nuevo - 2 == antes)
        return nuevo, y0 & 255, x0 & 255, antes, cambia

    def _fondos(self):
        mal = False
        for k, (cada, d, cuadros) in enumerate(self.sala.fondos):
            self.fcu[k] += 1
            if self.fcu[k] % cada:                                    # k = 1 (salas 1C y 1D): su cuenta no se pone a cero
                continue
            w, h = cuadros[self.fcu[k] // cada % len(cuadros)]
            fy, fx, y, x = (d >> 8) * 8 & 255, d & 255, self.y, self.x
            alto, ancho = (0x18, 0x16) if self.rana else (0x2C, 0x0C)
            if not m8(y - h * 8 - fy) or m8(y + alto - fy) or m8(x + ancho - fx) or not m8(x + 4 - w - fx):
                continue
            mal = True
        return mal

    def _burbuja(self):
        if self.sala.n not in (4, 0x10):
            return False
        b = self.burb
        if not b[1]:
            b[0] += 1
            if b[0] != 0x28:
                return False
            b[0], b[1] = 0, 1
            b[3], b[2] = 0xD1, (0xB8 if self.sala.n == 4 else 0x50)
        b[3] -= 1
        if b[3] == 0x3C:
            b[1] = 0
            b[3] = 0xD1
        y, x, px, py = b[3], b[2], self.x, self.y
        # aqui las restas son de 16 bits (0xB4FA)
        a = px + 16
        if px - 0x14 < 0 or a - x < 0 or a - 0x20 - x >= 0 or a - 0x20 < 0:
            return False
        c = py + 0x24
        if c - y < 0 or c - 0x34 < 0 or c - 0x34 - y >= 0:
            return False
        return True

    def _dragon(self):
        d = self.dragon
        if d[0] == 0:
            d[1] += 1
            if d[1] != 0x9E:
                return False
            d[1], d[0] = 0, 1
        d[1] += 1
        if d[1] != 2:
            return False
        d[1] = 0
        x = {1: 0x80, 2: 0x60, 3: 0x40, 4: 0x20, 5: 0}[d[0]]
        d[0] = d[0] + 1 if d[0] < 5 else 0
        return self.x >= x

    def _muro(self):
        # el muro es una columna de 8 puntos en la primera casilla de la franja, que corre muro_x puntos
        px, py = self.x + 8, self.y
        if 0x78 <= py < 0xB8 and 0x58 <= px < 0xF0:
            f, li, c = (py - 0x78) >> 3, py & 7, (px - 0x58) >> 3
            if self.sala.muro[f][li] >> self.muro_x >> 8 * (18 - c) & 0xFF:
                return True
        if not self.muro_vuelve:
            self.muro_x += 1
            if self.muro_x == 0x90:
                self.muro_vuelve = 1
        else:
            self.muro_x -= 1
            if self.muro_x == 8:
                self.muro_vuelve = 0
        return False

    # ------------------------------------------------ la escalera
    def _escalera_entra(self):
        ab, ar, xb = (0x77, 0x17, 0xD8) if self.sala.n == 0x18 else (0x87, 0x2F, 0xD0)
        if (self.y == ab and self.x == xb and self.izq) or (self.y == ar and self.x == 0x78 and not self.izq):
            self.escalera = 1

    def _escalera(self, d):
        n18 = self.sala.n == 0x18
        if not self.izq:
            if self.y >= (0x76 if n18 else 0x86) and self.x >= (0xD7 if n18 else 0xCF):
                self.escalera = 0
                return
        elif self.y < (0x18 if n18 else 0x30) and self.x < 0x79:
            self.escalera = 0
            return
        if d == 3:
            self.izq = 0
            self.x, self.y = self.x + 1, self.y + 1
        elif d == 7:
            self.izq = 1
            self.x, self.y = self.x - 1, self.y - 1
