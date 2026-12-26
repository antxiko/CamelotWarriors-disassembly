#!/usr/bin/env python3
"""Juega en el emulador, pasada a pasada, un guion de mando, y compara con tools/reglas.py."""
import maquina as M
import reglas as R

DIR = {0: (), 1: ("arriba",), 3: ("der",), 7: ("izq",)}


def mando(m, d, boton):
    m.pulsa(*(DIR[d] + (("espacio",) if boton else ())))


def estado(m):
    """Lo que se compara: x, y, mira_izq, espada, muerto y los enemigos (y, x)."""
    v = m.vdp.vram
    n = m.mem[0x4DC0]
    return (m.mem[0xEE45], m.mem[0xEE46], m.mem[0xEE43], tuple((v[0x1B30 + 16 * i], v[0x1B31 + 16 * i]) for i in range(n)))


def desde(m, sala=None):
    """Un Juego de reglas.py con el estado que tiene la maquina, parada en el bucle (0xB670)."""
    b = m.mem
    n = b[0xEEC2]
    ficha = {1: 0x4005, 8: 0x4006, 0xE: 0x4007, 0x15: 0x4008}.get(n)
    j = R.Juego(sala or R.Sala(n, b[ficha] if ficha else 0, b[0xEE44]), b[0xEE45], b[0xEE46], b[0xEE43], b[0xEE44])
    for c, a in dict(anda_der=0xEE52, anda_izq=0xEE53, saltando=0xEE4F, en_salto=0xEE4B, queda=0xEE4C, agachado=0xEE5B,
                     cayendo=0xEE5A, aire=0xEE5F, pared_izq=0xEE5E, pared_der=0xEE6A, techo=0xEE6C, cuenta_mando=0xEE57,
                     pisado=0xEE6D, lado=0xEE6E, corrido=0xEE59, espada=0xEE63, postura=0xEE51, esp_lado=0xEE8E,
                     acierta=0xEE64, escalera=0xEE85).items():
        setattr(j, c, b[a])
    pide = {2: 0x4005, 0x0A: 0x4006, 0x12: 0x4007}.get(n, 0x4008)
    j.altar = int(b[pide] == 1 and not (n == 2 and j.rana))
    if j.en_salto:
        j.tabla = ((b[0xEE47] | b[0xEE48] << 8) - (0xC02B if j.rana else 0xBFDB)) // 2
    v = m.vdp.vram
    if v[0x1B2C] < 0xC0 and not j.rana and j.espada:
        j.hoja = (v[0x1B2C], v[0x1B2D])
    j.burb[0], j.burb[1] = b[0xB524], b[0xB525]
    j.burb[3], j.burb[2] = v[0x1B50], v[0x1B51]
    j.vaiven = b[0xEE60]
    for i in range(len(j.enem)):
        p = 0x4DC1 + 13 * i
        d = b[p:p + 16]
        j.enem[i] = (d[0], d[2], d[3], d[4], d[9], v[0x1B30 + 16 * i], v[0x1B31 + 16 * i], d[15])
    if j.fcu:
        j.fcu[0] = b[0x7DC3]
    if len(j.fcu) > 1:
        j.fcu[1] = b[0x7DCB]
    j.dragon = [b[0xEE98], b[0xEE99]]
    j.muro_vuelve, j.muro_x = b[0xEE9A], b[0xEE9B]
    return j


def muere(m, k=0, cada=None):
    """Hasta el letrero de las vidas (0xA437), una pulsacion y otra vez en el bucle."""
    vidas = m.mem[0xEE84]
    m.hasta_pc(0xA437, tope=600, cada=cada)
    tecla(m, cada)
    if vidas > 1:
        m.hasta_pc(M.BUCLE, tope=900, cada=cada)
    return ("fin", k, "muerto", m.mem[0xEEC2], vidas - m.mem[0xEE84], m.mem[0xEE45], m.mem[0xEE46])


def tecla(m, cada=None, t="espacio"):
    m.pulsa()
    m.cuadros(25, cada)
    m.pulsa(t)
    m.cuadros(5, cada)
    m.pulsa()


def juega(m, guion, compara=None, cada=None):
    """guion: [(direccion, boton)] por pasada. Devuelve la primera diferencia, o None. Acaba si sale de la sala o muere."""
    for k, (d, bo) in enumerate(guion):
        mando(m, d, bo)
        n = m.mem[0xEEC2]
        vidas = m.mem[0xEE84]
        if compara:
            compara.pasada(d, bo)
            if compara.fin in ("objeto", "altar"):                    # el juego se para a esperar una tecla
                return ("fin", k, compara.fin)
        if compara and compara.fin == "muerto":
            return muere(m, k, cada)
        m.pasada(cada=cada)
        if compara:
            if compara.fin:
                return ("fin", k, compara.fin, m.mem[0xEEC2], vidas - m.mem[0xEE84], m.mem[0xEE45], m.mem[0xEE46])
            e = (compara.x, compara.y, compara.izq, tuple((x[5], x[6]) for x in compara.enem))
            if e != estado(m):
                return ("distinto", k, e, estado(m))
        elif m.mem[0xEEC2] != n or m.mem[0xEE84] != vidas:
            return ("sale", k, m.mem[0xEEC2], m.mem[0xEE84])
    return None


def coloca(m, n, x, y, izq=0, rana=0, objetos=None):
    """Entra en la sala n como lo hace el juego al cruzar un borde: con las 25 variables guardadas en 0xED80 y sala_nueva a 0.
    La maquina tiene que estar parada en entra_en_sala (0xB580)."""
    b = m.mem
    b[0xEEC2], b[0xEE7C] = n, 0
    b[0xED80:0xED99] = bytes(25)
    b[0xED80:0xED84] = bytes([izq, rana, x, y])
    b[0xED8E] = 0x30 if rana and izq else 0 if rana else 0x18
    if objetos:
        b[0x4005:0x4009] = bytes(objetos)
    m.hasta_pc(M.BUCLE)
    return m
