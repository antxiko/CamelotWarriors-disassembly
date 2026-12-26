; ==========================================================================
; CAMELOT WARRIORS (Dinamic) - MSX - el programa (fichero CAMEL2)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0a000


; ======================================================================
; CODIGO 0xa000..0xa0e8  (232 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Tabla de saltos de las rutinas sueltas (pantallas, efectos, peligros de sala) =====
; ----------------------------------------------------------------------
salto_sonido_espada:		; entrada de sonido_espada
	jp sonido_espada		;a000   ; barrido rapido al sacar y al guardar la espada
salto_dragon:		; entrada de dragon (sala 0x12)
	jp dragon		;a003   ; cuenta, abre la boca y echa fuego
salto_muro:		; entrada de mueve_muro (sala 0x14)
	jp mueve_muro		;a006   ; si toca la cabeza se muere; si no, corre un punto
salto_prepara_muro:		; entrada de prepara_muro
	jp prepara_muro		;a009   ; copia a RAM el dibujo que se va a mover y lo pinta de amarillo
salto_pantalla_vidas:		; entrada de pantalla_vidas
	jp pantalla_vidas		;a00c   ; "VIDAS:" y las que quedan, y espera una tecla
salto_titulo:		; entrada de titulo
	jp titulo		;a00f   ; menu de mando y creditos; sin tecla en unos 15 segundos, demostracion
salto_escalera:		; entrada de escalera (salas 0x18 y 0x1A)
	jp escalera		;a012   ; lo sube a la escalera, lo mueve por ella o lo baja
salto_mensaje:		; entrada de mensaje_de_sala
	jp mensaje_de_sala		;a015   ; el texto de cada objeto, o el del final
salto_sonido_paso:		; entrada de sonido_paso
	jp sonido_paso		;a018   ; el paso del caballero o el salto corto de la rana
salto_destello:		; entrada de destello
	jp destello		;a01b   ; suena el golpe y el borde pasa por los quince colores
salto_sonido_muerte:		; entrada de sonido_muerte
	jp sonido_muerte		;a01e   ; barrido hacia el grave en dos canales
dragon_borra:		; un xor a delante de dragon; la tabla entra un byte despues
	xor a			;a021

; ----------------------------------------------------------------------
; ===== El dragon de la sala 0x12: 158 pasadas quieto y luego cinco llamaradas, cada vez mas a la izquierda =====
; ----------------------------------------------------------------------
dragon:		; cuenta, abre la boca y echa fuego
	ld bc,0ee98h		;a022   ; dragon_fase: 0 espera; 1 a 5, llamaradas
	ld hl,0ee99h		;a025   ; contador de pasadas del dragon
	ld a,(bc)			;a028
	cp 000h		;a029   ; 0 = aun esperando
	jr nz,dragon_fuego		;a02b
	inc (hl)			;a02d   ; una pasada mas de espera
	ld a,(hl)			;a02e
	cp 09eh		;a02f   ; 158 pasadas sin hacer nada
	ret nz			;a031   ; todavia no toca
	ld (hl),000h		;a032   ; el contador vuelve a cero para la llamarada
	ld a,001h		;a034
	ld (bc),a			;a036   ; fase 1: empieza a echar fuego
	ld hl,0735eh		;a037   ; -> DATA_dragon_abierto | dibujo de la cabeza con la boca abierta, 32x6 letras de 8 bytes por fila
	ld de,010a0h		;a03a   ; fila 0x10, x 0xA0
	call pinta_bloque		;a03d   ; solo la forma; el color ya estaba
dragon_fuego:		; una llamarada cada dos pasadas
	ld hl,0ee99h		;a040   ; dragon_cuenta: pasadas del dragon
	inc (hl)			;a043
	ld a,(hl)			;a044
	cp 002h		;a045   ; avanza una de cada dos pasadas
	ret nz			;a047
	ld (hl),000h		;a048
	ld hl,0a396h		;a04a   ; -> DATA_llama_dragon | dibujo de la llama: 4 casillas de ancho por 2 de alto
	ld d,012h		;a04d   ; siempre en la fila 0x12
	ld a,(bc)			;a04f
	dec a			;a050   ; segun la fase, la llama sale en x = 0x80, 0x60, 0x40, 0x20 y 0
	jr z,dragon_fase_1		;a051
	dec a			;a053
	jr z,dragon_fase_2		;a054
	dec a			;a056
	jr z,dragon_fase_3		;a057
	dec a			;a059
	jr z,dragon_fase_4		;a05a
	ld e,000h		;a05c   ; fase 5: la llama llega al borde izquierdo
	xor a			;a05e
	ld (bc),a			;a05f   ; y el dragon vuelve a la espera
	jr dragon_pinta_llama		;a060
dragon_fase_1:
	ld a,002h		;a062
	ld (bc),a			;a064
	ld e,080h		;a065   ; la llama, en x = 0x80
	jr dragon_pinta_llama		;a067
dragon_fase_2:
	ld a,003h		;a069
	ld (bc),a			;a06b
	ld e,060h		;a06c   ; la llama, en x = 0x60
	jr dragon_pinta_llama		;a06e
dragon_fase_3:
	ld a,004h		;a070
	ld (bc),a			;a072
	ld e,040h		;a073   ; la llama, en x = 0x40
	jr dragon_pinta_llama		;a075
dragon_fase_4:
	ld a,005h		;a077
	ld (bc),a			;a079
	ld e,020h		;a07a   ; la llama, en x = 0x20
dragon_pinta_llama:		; la dibuja, la colorea y mira si alcanza
	push de			;a07c
	call pinta_bloque		;a07d   ; la forma de la llama
	pop de			;a080
	push de			;a081
	ld hl,02000h		;a082   ; de tabla de formas a tabla de colores
	add hl,de			;a085
	ld bc,00020h		;a086   ; 4 casillas
	ld a,002h		;a089   ; dos filas
dragon_color_llama:
	ex af,af'			;a08b
	push bc			;a08c
	push hl			;a08d
	ld a,080h		;a08e   ; rojo sobre transparente
	call 00056h		;a090   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;a093
	pop bc			;a094
	inc h			;a095   ; la fila de abajo
	ex af,af'			;a096
	dec a			;a097
	jr nz,dragon_color_llama		;a098
	pop de			;a09a
	ld a,(0ee45h)		;a09b   ; pers_x: x del personaje
	ld l,a			;a09e   ; HL = x del personaje
	ld h,000h		;a09f
	ld d,h			;a0a1   ; DE = x de la llama (se tira la fila)
	rst 20h			;a0a2   ; compara las dos
	jr c,dragon_sigue		;a0a3   ; a la izquierda de la llama no pasa nada
	ld a,(0ee83h)		;a0a5   ; colisiones: 1 = lo matan los enemigos y las trampas
	cp 000h		;a0a8   ; con las colisiones quitadas, tampoco
	jr z,dragon_reposo		;a0aa
	ld a,001h		;a0ac   ; a la derecha de la llama se muere, a cualquier altura
	ld (0ee5dh),a		;a0ae   ; muerto: 1 = lo ha matado algo
	jr dragon_reposo		;a0b1
dragon_sigue:
	ld a,(0ee98h)		;a0b3   ; dragon_fase: 0 espera; 1 a 5, llamaradas
	cp 000h		;a0b6   ; quedan llamaradas
	ret nz			;a0b8   ; sigue en la proxima pasada
dragon_reposo:		; vuelve a esperar 158 pasadas
	xor a			;a0b9
	ld (0ee98h),a		;a0ba   ; dragon_fase: 0 espera; 1 a 5, llamaradas
	ld (0ee99h),a		;a0bd   ; dragon_cuenta: pasadas del dragon
	ret			;a0c0
sonido_paso:		; el paso del caballero o el salto corto de la rana
	ld a,(0eec2h)		;a0c1   ; num_sala: sala actual
	cp 01ch		;a0c4   ; en las salas 0x1C y 0x1D suena la musica
	ret z			;a0c6   ; y no se tocan sus canales
	cp 01dh		;a0c7
	ret z			;a0c9
	ld hl,0a0e8h		;a0ca   ; -> DATA_psg_paso | registros del paso del caballero
	ld a,(0ee44h)		;a0cd   ; es_rana: 1 = es rana
	dec a			;a0d0
	jr nz,escribe_psg_2_a_13		;a0d1   ; si no: es rana
	ld hl,0a0f3h		;a0d3   ; -> DATA_psg_paso_rana | registros del paso de la rana
escribe_psg_2_a_13:		; HL = once valores: registros 2-7 y 9-13 del PSG (el 8 no se toca)
	ld a,002h		;a0d6   ; primer registro
escribe_psg_bucle:
	ld e,(hl)			;a0d8   ; valor del registro A
	call 00093h		;a0d9   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;a0dc
	inc a			;a0dd   ; siguiente registro
	cp 008h		;a0de   ; el volumen del canal A se salta
	jr nz,escribe_psg_fin		;a0e0
	inc a			;a0e2
escribe_psg_fin:
	cp 00eh		;a0e3   ; hasta el 13, la forma de la envolvente
	jr nz,escribe_psg_bucle		;a0e5
	ret			;a0e7

; ----------------------------------------------------------------------
; DATOS psg_paso: Registros 2 a 7 y 9 a 13 del PSG para el paso del caballero.
;   El mezclador, 0xCE, deja ruido en los canales B y C, con envolvente
;   0xa0e8..0xa0f3  (11 bytes)
DATA_psg_paso:
	defb 043h,000h,086h,000h,0c8h,0ceh,010h,010h,064h,001h,009h	; a0e8  C.......d..

; ----------------------------------------------------------------------
; DATOS psg_paso_rana: Lo mismo para la rana
;   0xa0f3..0xa0fe  (11 bytes)
DATA_psg_paso_rana:
	defb 05ah,000h,0b3h,000h,032h,0ceh,010h,010h,028h,001h,009h	; a0f3  Z...2...(..

; ======================================================================
; CODIGO 0xa0fe..0xa396  (664 bytes)
; ======================================================================


destello:		; suena el golpe y el borde pasa por los quince colores
	call sonido_muerte		;a0fe   ; el sonido va antes que los colores
	ld b,00fh		;a101   ; del blanco al negro
destello_bucle:
	push bc			;a103
	ld hl,0f3ebh		;a104   ; BDRCLR, el color del borde
	ld (hl),b			;a107   ; un color por cuadro
	call 00062h		;a108   ; BIOS CHGCLR - Changes the screen colors
	halt			;a10b   ; espera al siguiente cuadro
	pop bc			;a10c
	djnz destello_bucle		;a10d
	ret			;a10f
pinta_bloque:		; HL = ancho en bytes, filas y datos; DE = direccion de la VRAM
	ld b,000h		;a110   ; BC = ancho en bytes (8 por casilla)
	ld c,(hl)			;a112
	inc hl			;a113
	ld a,(hl)			;a114   ; numero de filas de casillas
	inc hl			;a115
pinta_filas:		; A filas de BC bytes desde HL a la VRAM DE
	ex af,af'			;a116   ; guarda la cuenta de filas
	push hl			;a117
	push bc			;a118
	push de			;a119
	call 0005ch		;a11a   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;a11d
	pop bc			;a11e
	pop hl			;a11f
	inc d			;a120   ; la fila siguiente esta 256 bytes mas alla
	add hl,bc			;a121   ; y sus datos, a continuacion
	ex af,af'			;a122
	dec a			;a123
	jr nz,pinta_filas		;a124
	ret			;a126

; ----------------------------------------------------------------------
; ===== El muro movil de la sala 0x14: una franja de 19 casillas por 8 filas que va y viene punto a punto =====
; ----------------------------------------------------------------------
prepara_muro:		; copia a RAM el dibujo que se va a mover y lo pinta de amarillo
	ld hl,0e700h		;a127   ; la copia de trabajo
	ld bc,005dch		;a12a   ; 1500 bytes a cero
borra_copia_muro:
	ld (hl),000h		;a12d
	inc hl			;a12f
	dec bc			;a130
	ld a,c			;a131
	or b			;a132
	jr nz,borra_copia_muro		;a133
	xor a			;a135
	ld (0ee9ah),a		;a136   ; empieza yendo a la derecha
	ld (0ee9bh),a		;a139   ; desde la posicion 0
	ld hl,00f58h		;a13c   ; el dibujo que ha pintado la sala: fila 0x0F, x 0x58
	ld de,0e700h		;a13f
	ld bc,00098h		;a142   ; 19 casillas de ancho
	ld a,008h		;a145   ; 8 filas
lee_muro:
	ex af,af'			;a147
	push hl			;a148
	push bc			;a149
	push de			;a14a
	call 00059h		;a14b   ; BIOS LDIRMV - Block transfers to memory from VRAM
	pop de			;a14e
	pop bc			;a14f
	ex de,hl			;a150
	add hl,bc			;a151   ; la copia va seguida, sin huecos
	ex de,hl			;a152
	pop hl			;a153
	inc h			;a154   ; la fila siguiente de la pantalla
	ex af,af'			;a155
	dec a			;a156
	jr nz,lee_muro		;a157
	ld hl,02f58h		;a159   ; los colores de esa misma zona
	ld bc,00098h		;a15c
	ld a,008h		;a15f
colorea_muro:
	ex af,af'			;a161
	push bc			;a162
	push hl			;a163
	ld a,0a0h		;a164   ; amarillo sobre transparente: el color que mata
	call 00056h		;a166   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;a169
	pop bc			;a16a
	inc h			;a16b
	ex af,af'			;a16c
	dec a			;a16d
	jr nz,colorea_muro		;a16e
vuelca_muro:		; de la copia en RAM a la pantalla
	ld hl,0e700h		;a170
	ld de,00f58h		;a173
	ld bc,00098h		;a176
	ld a,008h		;a179
	jp pinta_filas		;a17b   ; A filas de BC bytes desde HL a la VRAM DE
mueve_muro:		; si toca la cabeza se muere; si no, corre un punto
	ld a,(0ee45h)		;a17e   ; pers_x: x del personaje
	add a,008h		;a181   ; el centro del personaje
	ld c,a			;a183
	ld a,(0ee46h)		;a184   ; pers_y: y del personaje
	ld e,a			;a187
	ld b,000h		;a188
	ld d,b			;a18a
	call 00111h		;a18b   ; BIOS MAPXY - Places cursor at current cursor address | MAPXYC deja en HL la direccion de la VRAM de ese punto
	call 0004ah		;a18e   ; BIOS RDVRM - Reads the content of VRAM | los ocho puntos de esa casilla
	cp 000h		;a191   ; vacia: no toca nada
	jr z,corre_muro_derecha		;a193
	ld a,h			;a195
	add a,020h		;a196   ; su color esta 0x2000 mas arriba
	ld h,a			;a198
	call 0004ah		;a199   ; BIOS RDVRM - Reads the content of VRAM
	cp 0a0h		;a19c   ; solo cuenta lo amarillo
	jr nz,corre_muro_derecha		;a19e
	ld a,001h		;a1a0   ; el muro aplasta al personaje
	ld (0ee5dh),a		;a1a2   ; muerto: 1 = lo ha matado algo
	ret			;a1a5
corre_muro_derecha:
	ld a,(0ee9ah)		;a1a6   ; muro_vuelve: 1 = el muro va a la izquierda
	dec a			;a1a9
	jr z,corre_muro_izquierda		;a1aa   ; si el muro va a la izquierda
	ld de,00008h		;a1ac   ; de una casilla a la de su derecha
	ld hl,0e700h		;a1af
	ld a,008h		;a1b2   ; ocho filas
	ex af,af'			;a1b4
	or a			;a1b5   ; acarreo a cero para el primer bit
	ex af,af'			;a1b6
muro_d_fila:
	push af			;a1b7
	push hl			;a1b8
	ld a,008h		;a1b9   ; ocho lineas por fila
muro_d_linea:
	push af			;a1bb
	push hl			;a1bc
	or a			;a1bd   ; no entra nada por la izquierda
	ld b,013h		;a1be   ; 19 casillas
muro_d_casilla:
	rr (hl)		;a1c0   ; corre un punto y pasa el sobrante a la siguiente
	ex af,af'			;a1c2   ; el acarreo se guarda para que el add no lo pise
	add hl,de			;a1c3
	ex af,af'			;a1c4
	djnz muro_d_casilla		;a1c5
	pop hl			;a1c7
	inc hl			;a1c8
	pop af			;a1c9
	dec a			;a1ca
	jr nz,muro_d_linea		;a1cb
	pop hl			;a1cd
	ld bc,00098h		;a1ce
	add hl,bc			;a1d1   ; la fila siguiente de la copia
	pop af			;a1d2
	dec a			;a1d3
	jr nz,muro_d_fila		;a1d4
	call vuelca_muro		;a1d6   ; y a la pantalla
	ld a,(0ee9bh)		;a1d9   ; muro_donde: puntos que ha corrido el muro
	inc a			;a1dc
	ld (0ee9bh),a		;a1dd   ; muro_donde: puntos que ha corrido el muro
	cp 090h		;a1e0   ; 144 pasos a la derecha
	ret nz			;a1e2
	ld a,001h		;a1e3
	ld (0ee9ah),a		;a1e5   ; y toca volver
	ret			;a1e8
corre_muro_izquierda:		; igual, de derecha a izquierda
	ld de,00008h		;a1e9
	ld hl,0e700h		;a1ec   ; empieza por la casilla 0 de la fila y sigue, hacia atras, por el final de la fila anterior
	ld a,009h		;a1ef   ; nueve filas
	ex af,af'			;a1f1
	or a			;a1f2
	ex af,af'			;a1f3
muro_i_fila:
	push af			;a1f4
	push hl			;a1f5
	ld a,008h		;a1f6
muro_i_linea:
	push af			;a1f8
	push hl			;a1f9
	or a			;a1fa
	ld b,013h		;a1fb   ; 19 casillas
muro_i_casilla:
	rl (hl)		;a1fd   ; corre un punto a la izquierda
	ex af,af'			;a1ff
	sbc hl,de		;a200   ; y pasa a la casilla anterior
	ex af,af'			;a202
	djnz muro_i_casilla		;a203
	pop hl			;a205
	inc hl			;a206
	pop af			;a207
	dec a			;a208
	jr nz,muro_i_linea		;a209
	pop hl			;a20b
	ld bc,00098h		;a20c
	add hl,bc			;a20f   ; la fila siguiente
	pop af			;a210
	dec a			;a211
	jr nz,muro_i_fila		;a212
	call vuelca_muro		;a214   ; de la copia en RAM a la pantalla
	ld a,(0ee9bh)		;a217   ; muro_donde: puntos que ha corrido el muro
	dec a			;a21a
	ld (0ee9bh),a		;a21b   ; muro_donde: puntos que ha corrido el muro
	cp 008h		;a21e   ; hasta la posicion 8
	ret nz			;a220
	xor a			;a221
	ld (0ee9ah),a		;a222   ; y otra vez a la derecha
	ret			;a225

; ----------------------------------------------------------------------
; ===== Las escaleras de las salas 0x18 y 0x1A: bajan en diagonal, de arriba a la izquierda a abajo a la derecha =====
; ----------------------------------------------------------------------
escalera:		; lo sube a la escalera, lo mueve por ella o lo baja
	ld de,0ee43h		;a226   ; DE = hacia donde mira
	ld bc,0ee45h		;a229   ; BC = x
	ld hl,0ee46h		;a22c   ; HL = y
	ld a,(0ee85h)		;a22f   ; en_escalera: 1 = va por la escalera
	dec a			;a232   ; ya va por la escalera
	jr z,escalera_colgado		;a233   ; si va por la escalera
	ld a,(0eec2h)		;a235   ; num_sala: sala actual
	cp 01ah		;a238   ; la escalera de la sala 0x1A esta en otro sitio
	jr z,escalera_sala_1a		;a23a
	ld a,(hl)			;a23c   ; sala 0x18
	cp 077h		;a23d   ; abajo: y = 0x77
	jr z,escalera_18_abajo		;a23f
	cp 017h		;a241   ; arriba: y = 0x17
	ret nz			;a243
	ld a,(bc)			;a244
	cp 078h		;a245   ; y x = 0x78
	ret nz			;a247
escalera_desde_arriba:
	ld a,(de)			;a248
	cp 000h		;a249   ; arriba solo se entra mirando a la derecha
	ret nz			;a24b
	jr escalera_dibujos_der		;a24c
escalera_sala_1a:
	ld a,(hl)			;a24e
	cp 087h		;a24f   ; abajo: y = 0x87
	jr z,escalera_1a_abajo		;a251
	cp 02fh		;a253   ; arriba: y = 0x2F
	ret nz			;a255
	ld a,(bc)			;a256
	cp 078h		;a257   ; con x = 0x78
	ret nz			;a259
	jr escalera_desde_arriba		;a25a
escalera_1a_abajo:
	ld a,(bc)			;a25c
	cp 0d0h		;a25d   ; abajo la x es 0xD0
	ret nz			;a25f
	jr escalera_desde_abajo		;a260
escalera_18_abajo:
	ld a,(bc)			;a262
	cp 0d8h		;a263   ; abajo la x es 0xD8
	ret nz			;a265
escalera_desde_abajo:
	ld a,(de)			;a266
	dec a			;a267   ; abajo solo se entra mirando a la izquierda
	ret nz			;a268
escalera_dibujos_izq:
	ld hl,049c0h		;a269   ; -> DATA_spr_escalera_izq | dibujos de la escalera, mirando a la izquierda
	jr escalera_engancha		;a26c
escalera_dibujos_der:
	ld hl,044e0h		;a26e   ; -> DATA_spr_escalera_der | dibujos de la escalera, mirando a la derecha
escalera_engancha:
	ld a,001h		;a271
	ld (0ee9dh),a		;a273   ; escalera_cuenta: pasos con la misma postura en la escalera
	ld (0ee85h),a		;a276   ; desde ahora manda la escalera
	ld bc,00100h		;a279   ; ocho sprites de 16x16
	ld de,03800h		;a27c   ; encima de los del caballero andando
	call 0005ch		;a27f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,0d1h		;a282   ; el tercer sprite del cuerpo sobra: fuera de la pantalla
	jr escalera_tercer_sprite		;a284
escalera_colgado:		; mira si ha llegado a un extremo
	ld a,(0eec2h)		;a286   ; num_sala: sala actual
	cp 01ah		;a289
	jr z,escalera_1a_extremos		;a28b
	ld a,(de)			;a28d
	dec a			;a28e
	jr z,escalera_18_arriba		;a28f
	ld a,(hl)			;a291
	cp 076h		;a292   ; bajando: hasta y = 0x76
	jp m,escalera_mando		;a294   ; por la escalera solo valen derecha e izquierda
	ld a,(bc)			;a297
	cp 0d7h		;a298   ; y x = 0xD7
	jp m,escalera_mando		;a29a   ; por la escalera solo valen derecha e izquierda
escalera_suelta_der:
	ld hl,04100h		;a29d   ; -> DATA_spr_caballero_der | otra vez los dibujos andando a la derecha
	jr escalera_suelta		;a2a0
escalera_1a_extremos:
	ld a,(de)			;a2a2
	dec a			;a2a3
	jr z,escalera_1a_arriba		;a2a4
	ld a,(hl)			;a2a6
	cp 086h		;a2a7   ; bajando: hasta y = 0x86
	jp m,escalera_mando		;a2a9   ; por la escalera solo valen derecha e izquierda
	ld a,(bc)			;a2ac
	cp 0cfh		;a2ad   ; y x = 0xCF
	jp m,escalera_mando		;a2af   ; por la escalera solo valen derecha e izquierda
	jr escalera_suelta_der		;a2b2
escalera_18_arriba:
	ld a,(hl)			;a2b4
	cp 018h		;a2b5   ; subiendo: hasta y = 0x18
	jp p,escalera_mando		;a2b7   ; por la escalera solo valen derecha e izquierda
	ld a,(bc)			;a2ba
	cp 079h		;a2bb   ; y x = 0x79
	jp p,escalera_mando		;a2bd   ; por la escalera solo valen derecha e izquierda
	jr escalera_suelta_izq		;a2c0
escalera_1a_arriba:
	ld a,(hl)			;a2c2
	cp 030h		;a2c3   ; subiendo: hasta y = 0x30
	jp p,escalera_mando		;a2c5   ; por la escalera solo valen derecha e izquierda
	ld a,(bc)			;a2c8
	cp 079h		;a2c9   ; y x = 0x79
	jp p,escalera_mando		;a2cb   ; por la escalera solo valen derecha e izquierda
escalera_suelta_izq:
	ld hl,045e0h		;a2ce   ; -> DATA_spr_caballero_izq | otra vez los dibujos andando a la izquierda
escalera_suelta:
	ld de,03800h		;a2d1
	ld bc,003e0h		;a2d4   ; los 31 sprites del caballero
	xor a			;a2d7   ; ya no va por la escalera
	ld (0ee85h),a		;a2d8   ; en_escalera: 1 = va por la escalera
	call 0005ch		;a2db   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,(0ee46h)		;a2de   ; pers_y: y del personaje
	add a,020h		;a2e1   ; el tercer sprite vuelve a su sitio
escalera_tercer_sprite:
	ld hl,01b28h		;a2e3   ; atributos del sprite 10
	call 0004dh		;a2e6   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;a2e9
	ld a,(0ee45h)		;a2ea   ; pers_x: x del personaje
	call 0004dh		;a2ed   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,0ee51h		;a2f0   ; pers_dibujo: postura del personaje
	jp escalera_postura_0		;a2f3
escalera_mando:		; por la escalera solo valen derecha e izquierda
	ld a,(0ee42h)		;a2f6   ; mando: 0 cursores, 1 joystick, 3 demostracion
	call 000d5h		;a2f9   ; BIOS GTSTCK - Returns the joystick status | direccion del mando
	cp 003h		;a2fc   ; derecha: baja
	jr z,escalera_baja		;a2fe
	cp 007h		;a300   ; izquierda: sube
	ret nz			;a302   ; cualquier otra cosa: quieto
	ld a,(0ee43h)		;a303   ; mira_izq: 1 = mira a la izquierda
	cp 000h		;a306   ; venia mirando a la derecha: se da la vuelta
	call z,escalera_gira_izq		;a308
	call escalera_anima		;a30b   ; cambia de dibujo cada dos pasos
	ld a,(0ee45h)		;a30e   ; pers_x: x del personaje
	dec a			;a311   ; un punto a la izquierda
	ld (0ee45h),a		;a312   ; pers_x: x del personaje
	call escalera_pon_x		;a315   ; la x a los dos sprites
	ld a,(0ee46h)		;a318   ; pers_y: y del personaje
	dec a			;a31b   ; y uno hacia arriba
	ld (0ee46h),a		;a31c   ; pers_y: y del personaje
	jp escalera_pon_y		;a31f   ; la y, el segundo 16 puntos mas abajo
escalera_baja:
	ld a,(0ee43h)		;a322   ; mira_izq: 1 = mira a la izquierda
	dec a			;a325   ; venia mirando a la izquierda: se da la vuelta
	call z,escalera_gira_der		;a326   ; si mira a la izquierda
	call escalera_anima		;a329   ; cambia de dibujo cada dos pasos
	ld a,(0ee45h)		;a32c   ; pers_x: x del personaje
	inc a			;a32f   ; un punto a la derecha
	ld (0ee45h),a		;a330   ; pers_x: x del personaje
	call escalera_pon_x		;a333   ; la x a los dos sprites
	ld a,(0ee46h)		;a336   ; pers_y: y del personaje
	inc a			;a339   ; y uno hacia abajo
	ld (0ee46h),a		;a33a   ; pers_y: y del personaje
	jp escalera_pon_y		;a33d   ; la y, el segundo 16 puntos mas abajo
escalera_gira_izq:
	ld a,001h		;a340
	ld (0ee43h),a		;a342   ; mira_izq: 1 = mira a la izquierda
	jp escalera_dibujos_izq		;a345
escalera_gira_der:
	xor a			;a348
	ld (0ee43h),a		;a349   ; mira_izq: 1 = mira a la izquierda
	jp escalera_dibujos_der		;a34c
escalera_pon_x:		; la x a los dos sprites
	ld hl,01b21h		;a34f   ; sprite 8
	call 0004dh		;a352   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,01b25h		;a355   ; sprite 9
	jp 0004dh		;a358   ; BIOS WRTVRM - Writes data in VRAM
escalera_pon_y:		; la y, el segundo 16 puntos mas abajo
	ld hl,01b20h		;a35b   ; atributos del sprite 8 (y)
	call 0004dh		;a35e   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,01b24h		;a361   ; atributos del sprite 9 (y)
	add a,010h		;a364
	jp 0004dh		;a366   ; BIOS WRTVRM - Writes data in VRAM
escalera_anima:		; cambia de dibujo cada dos pasos
	ld hl,0ee9dh		;a369   ; escalera_cuenta: pasos con la misma postura en la escalera
	inc (hl)			;a36c
	ld a,(hl)			;a36d
	cp 002h		;a36e
	ret nz			;a370
	ld (hl),000h		;a371
	ld hl,0ee51h		;a373   ; pers_dibujo: postura del personaje
	ld a,(hl)			;a376
	cp 008h		;a377   ; dos posturas: 0 y 8
	jp p,escalera_postura_0		;a379
	add a,008h		;a37c
	jr escalera_pon_dibujo		;a37e
escalera_postura_0:
	push hl			;a380
	call sonido_paso		;a381   ; suena como un paso
	pop hl			;a384
	xor a			;a385
escalera_pon_dibujo:
	ld (hl),a			;a386
	ld hl,01b22h		;a387   ; numero de dibujo del sprite 8
	ld de,00004h		;a38a
	call 0004dh		;a38d   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;a390
	add a,004h		;a391   ; el cuerpo es el dibujo siguiente
	jp 0004dh		;a393   ; BIOS WRTVRM - Writes data in VRAM

; ----------------------------------------------------------------------
; DATOS llama_dragon: La llamarada: 32 bytes de ancho (4 casillas) por 2 filas
;   0xa396..0xa3d8  (66 bytes)
DATA_llama_dragon:
	defb 020h,002h	; a396
	defb 000h,000h,000h,000h,000h,000h,003h,01fh	; a398  ........
	defb 000h,000h,000h,000h,000h,001h,03fh,083h	; a3a0  ......?.
	defb 000h,000h,000h,01eh,07fh,0ffh,0e0h,080h	; a3a8  ........
	defb 000h,000h,000h,000h,0c0h,0f0h,0fch,00eh	; a3b0  ........
	defb 0ffh,03fh,00fh,003h,000h,000h,000h,000h	; a3b8  .?......
	defb 0f0h,0feh,0ffh,030h,000h,000h,000h,000h	; a3c0  ...0....
	defb 00ch,070h,083h,07fh,001h,000h,000h,000h	; a3c8  .p......
	defb 003h,070h,0feh,0f8h,0f0h,000h,000h,000h	; a3d0  .p......

; ======================================================================
; CODIGO 0xa3d8..0xa646  (622 bytes)
; ======================================================================


sonido_muerte:		; barrido hacia el grave en dos canales
	ld hl,0a9cdh		;a3d8   ; -> DATA_psg_muerte | registros de partida
	call escribe_psg_2_a_13		;a3db   ; HL = once valores: registros 2-7 y 9-13 del PSG (el 8 no se toca)
	ld c,014h		;a3de   ; lo que se suma a los periodos
sonido_muerte_paso:
	ld hl,0a9cdh		;a3e0   ; -> DATA_psg_muerte
	ld a,0ffh		;a3e3   ; espera entre pasos
sonido_muerte_espera:
	dec a			;a3e5
	jr nz,sonido_muerte_espera		;a3e6
	ld a,(hl)			;a3e8
	add a,c			;a3e9   ; periodo del canal B
	ld e,a			;a3ea
	ld a,002h		;a3eb   ; registro 2
	call 00093h		;a3ed   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;a3f0
	inc hl			;a3f1
	ld a,(hl)			;a3f2
	add a,c			;a3f3   ; periodo del canal C
	ld e,a			;a3f4
	ld a,004h		;a3f5   ; registro 4
	call 00093h		;a3f7   ; BIOS WRTPSG - Writes data to PSG-register
	inc c			;a3fa   ; cada vez mas grave
	ld a,c			;a3fb
	cp 064h		;a3fc   ; 80 pasos
	jr nz,sonido_muerte_paso		;a3fe
	ret			;a400

; ----------------------------------------------------------------------
; ===== Pantallas de texto =====
; ----------------------------------------------------------------------
pantalla_vidas:		; "VIDAS:" y las que quedan, y espera una tecla
	ld hl,01b00h		;a401   ; atributos del sprite 0 (y)
	ld a,0d0h		;a404   ; y = 0xD0 en el primer sprite apaga todos
	call 0004dh		;a406   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,00b60h		;a409   ; fila 0x0B, x 0x60
	ld (0ee86h),hl		;a40c   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a40f   ; texto_principio: donde empezo el renglon
	ld a,0a1h		;a412   ; mitad de arriba en amarillo
	ld (0ee8ah),a		;a414   ; texto_color_1: color de la mitad de arriba
	ld a,021h		;a417   ; mitad de abajo en verde
	ld (0ee8bh),a		;a419   ; texto_color_2: color de la mitad de abajo
	ld hl,0a651h		;a41c   ; -> DATA_txt_vidas | el texto VIDAS:
	ld (0ee8ch),hl		;a41f   ; texto_letras: las letras del renglon
	call escribe_texto		;a422   ; HL = letras acabadas en 0xFF
	ld a,(0ee84h)		;a425   ; vidas: vidas que quedan
	add a,01ch		;a428   ; de numero de vidas a letra: el 0 es la 0x1C
	call busca_letra		;a42a   ; su dibujo
	ld de,00b98h		;a42d   ; detras del texto
	ld (0ee86h),de		;a430   ; texto_donde: por donde va el texto en la VRAM
	call pinta_letra		;a434   ; mitad de arriba, mitad de abajo y avanza una casilla
espera_tecla:		; vacia el teclado y espera una pulsacion
	call 00156h		;a437   ; BIOS KILBUF - Clears keyboard buffer
	jp 0009fh		;a43a   ; BIOS CHGET - One character input (waiting)
titulo:		; menu de mando y creditos; sin tecla en unos 15 segundos, demostracion
	ld hl,00358h		;a43d   ; fila 3, x 0x58
	ld (0ee86h),hl		;a440   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a443   ; texto_principio: donde empezo el renglon
	ld a,021h		;a446   ; verde
	ld (0ee8ah),a		;a448   ; texto_color_1: color de la mitad de arriba
	ld a,091h		;a44b   ; rojo claro
	ld (0ee8bh),a		;a44d   ; texto_color_2: color de la mitad de abajo
	ld hl,0a6e7h		;a450   ; -> DATA_txt_cursores | 1:CURSORES
	ld (0ee8ch),hl		;a453   ; texto_letras: las letras del renglon
	call escribe_texto		;a456   ; HL = letras acabadas en 0xFF
	ld hl,00758h		;a459   ; fila 7, x 0x58
	ld (0ee86h),hl		;a45c   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a45f   ; texto_principio: donde empezo el renglon
	ld a,041h		;a462   ; azul
	ld (0ee8ah),a		;a464   ; texto_color_1: color de la mitad de arriba
	ld a,0a1h		;a467   ; amarillo
	ld (0ee8bh),a		;a469   ; texto_color_2: color de la mitad de abajo
	ld hl,0a6f2h		;a46c   ; -> DATA_txt_joystick | 2:JOYSTICK
	ld (0ee8ch),hl		;a46f   ; texto_letras: las letras del renglon
	call escribe_texto		;a472   ; HL = letras acabadas en 0xFF
	ld hl,00c20h		;a475   ; fila 0x0C, x 0x20
	ld (0ee86h),hl		;a478   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a47b   ; texto_principio: donde empezo el renglon
	ld a,0c1h		;a47e   ; verde oscuro
	ld (0ee8ah),a		;a480   ; texto_color_1: color de la mitad de arriba
	ld a,0d1h		;a483   ; magenta
	ld (0ee8bh),a		;a485   ; texto_color_2: color de la mitad de abajo
	ld hl,0a6fdh		;a488   ; -> DATA_txt_version | VERSION MSX REALIZADA POR:
	ld (0ee8ch),hl		;a48b   ; texto_letras: las letras del renglon
	call escribe_texto		;a48e   ; HL = letras acabadas en 0xFF
	ld hl,01010h		;a491   ; fila 0x10, x 0x10
	ld (0ee86h),hl		;a494   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a497   ; texto_principio: donde empezo el renglon
	ld a,0b1h		;a49a   ; amarillo claro
	ld (0ee8ah),a		;a49c   ; texto_color_1: color de la mitad de arriba
	ld a,021h		;a49f   ; verde
	ld (0ee8bh),a		;a4a1   ; texto_color_2: color de la mitad de abajo
	ld hl,0a718h		;a4a4   ; -> DATA_txt_autores | ELIAS CAMINA Y GERVASIO MARCOS
	ld (0ee8ch),hl		;a4a7   ; texto_letras: las letras del renglon
	call escribe_texto		;a4aa   ; HL = letras acabadas en 0xFF
	ld hl,01530h		;a4ad   ; fila 0x15, x 0x30
	ld (0ee86h),hl		;a4b0   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a4b3   ; texto_principio: donde empezo el renglon
	ld a,091h		;a4b6
	ld (0ee8ah),a		;a4b8   ; texto_color_1: color de la mitad de arriba
	ld a,0a1h		;a4bb
	ld (0ee8bh),a		;a4bd   ; texto_color_2: color de la mitad de abajo
	ld hl,0a737h		;a4c0   ; -> DATA_txt_dinamic | (C) DINAMIC SOFT 1986
	ld (0ee8ch),hl		;a4c3   ; texto_letras: las letras del renglon
	call escribe_texto		;a4c6   ; HL = letras acabadas en 0xFF
	ld b,0ffh		;a4c9   ; 255 vueltas de tres cuadros
titulo_espera:
	xor a			;a4cb   ; fila 0 del teclado
	call 00141h		;a4cc   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;a4cf   ; tecla 1
	jr z,titulo_cursores		;a4d1
	bit 2,a		;a4d3   ; tecla 2
	jr z,titulo_joystick		;a4d5
	halt			;a4d7
	halt			;a4d8
	halt			;a4d9
	djnz titulo_espera		;a4da
	ld a,003h		;a4dc   ; nadie toca nada: demostracion
	jr titulo_mando		;a4de
titulo_cursores:
	xor a			;a4e0
	jr titulo_mando		;a4e1
titulo_joystick:
	ld a,001h		;a4e3
titulo_mando:
	ld (0ee42h),a		;a4e5   ; mando: 0 cursores, 1 joystick, 3 demostracion
	ret			;a4e8
mensaje_de_sala:		; el texto de cada objeto, o el del final
	ld a,(0eec2h)		;a4e9   ; num_sala: sala actual
	cp 01eh		;a4ec   ; la sala del final
	jr nz,mensaje_de_objeto		;a4ee
	ld hl,00f18h		;a4f0   ; fila 0x0F, x 0x18
	ld (0ee86h),hl		;a4f3   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a4f6   ; texto_principio: donde empezo el renglon
	ld a,021h		;a4f9
	ld (0ee8ah),a		;a4fb   ; texto_color_1: color de la mitad de arriba
	ld a,0a1h		;a4fe
	ld (0ee8bh),a		;a500   ; texto_color_2: color de la mitad de abajo
	ld hl,0a6b4h		;a503   ; -> DATA_txt_final_1 | NO TEMAS JOHNY SOLO HA SIDO
	ld (0ee8ch),hl		;a506   ; texto_letras: las letras del renglon
	call escribe_texto		;a509   ; HL = letras acabadas en 0xFF
	ld hl,01228h		;a50c   ; fila 0x12, x 0x28
	ld (0ee86h),hl		;a50f   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a512   ; texto_principio: donde empezo el renglon
	ld a,071h		;a515   ; cian
	ld (0ee8ah),a		;a517   ; texto_color_1: color de la mitad de arriba
	ld a,081h		;a51a   ; rojo
	ld (0ee8bh),a		;a51c   ; texto_color_2: color de la mitad de abajo
	ld hl,0a6d0h		;a51f   ; -> DATA_txt_final_2 | UNA HORRIBLE PESADILLA
	ld (0ee8ch),hl		;a522   ; texto_letras: las letras del renglon
	call escribe_texto		;a525   ; HL = letras acabadas en 0xFF
	jp espera_tecla		;a528   ; vacia el teclado y espera una pulsacion
mensaje_de_objeto:		; cada mundo guarda su objeto en una sala
	cp 001h		;a52b   ; mundo 1
	jr z,mensaje_fuego		;a52d
	cp 008h		;a52f   ; mundo 2
	jr z,mensaje_espejo		;a531
	cp 00eh		;a533   ; mundo 3
	jr z,mensaje_elixir		;a535
	cp 015h		;a537   ; mundo 4
	jr z,mensaje_voz		;a539
	ret			;a53b
mensaje_fuego:
	ld hl,00b28h		;a53c   ; fila 0x0B, x 0x28
	ld (0ee86h),hl		;a53f   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a542   ; texto_principio: donde empezo el renglon
	ld a,021h		;a545
	ld (0ee8ah),a		;a547   ; texto_color_1: color de la mitad de arriba
	ld a,0a1h		;a54a
	ld (0ee8bh),a		;a54c   ; texto_color_2: color de la mitad de abajo
	ld hl,0a65ah		;a54f   ; -> DATA_txt_fuego | EL FUEGO QUE NO QUEMA
	ld (0ee8ch),hl		;a552   ; texto_letras: las letras del renglon
	call escribe_texto		;a555   ; HL = letras acabadas en 0xFF
	ret			;a558
mensaje_espejo:
	ld hl,00b18h		;a559   ; fila 0x0B, x 0x18
	ld (0ee86h),hl		;a55c   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a55f   ; texto_principio: donde empezo el renglon
	ld a,0d1h		;a562
	ld (0ee8ah),a		;a564   ; texto_color_1: color de la mitad de arriba
	ld a,0b1h		;a567
	ld (0ee8bh),a		;a569   ; texto_color_2: color de la mitad de abajo
	ld hl,0a670h		;a56c   ; -> DATA_txt_espejo | EL ESPEJO DE LA SABIDURIA
	ld (0ee8ch),hl		;a56f   ; texto_letras: las letras del renglon
	call escribe_texto		;a572   ; HL = letras acabadas en 0xFF
	ret			;a575
mensaje_elixir:
	ld hl,00b30h		;a576   ; fila 0x0B, x 0x30
	ld (0ee86h),hl		;a579   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a57c   ; texto_principio: donde empezo el renglon
	ld a,091h		;a57f
	ld (0ee8ah),a		;a581   ; texto_color_1: color de la mitad de arriba
	ld a,021h		;a584
	ld (0ee8bh),a		;a586   ; texto_color_2: color de la mitad de abajo
	ld hl,0a68ah		;a589   ; -> DATA_txt_elixir | EL ELIXIR DE LA VIDA
	ld (0ee8ch),hl		;a58c   ; texto_letras: las letras del renglon
	call escribe_texto		;a58f   ; HL = letras acabadas en 0xFF
	ret			;a592
mensaje_voz:
	ld hl,00b30h		;a593   ; fila 0x0B, x 0x30
	ld (0ee86h),hl		;a596   ; texto_donde: por donde va el texto en la VRAM
	ld (0ee88h),hl		;a599   ; texto_principio: donde empezo el renglon
	ld a,021h		;a59c
	ld (0ee8ah),a		;a59e   ; texto_color_1: color de la mitad de arriba
	ld a,091h		;a5a1
	ld (0ee8bh),a		;a5a3   ; texto_color_2: color de la mitad de abajo
	ld hl,0a69fh		;a5a6   ; -> DATA_txt_voz | LA VOZ DE OTRO MUNDO
	ld (0ee8ch),hl		;a5a9   ; texto_letras: las letras del renglon
	call escribe_texto		;a5ac   ; HL = letras acabadas en 0xFF
	ret			;a5af
escribe_texto:		; HL = letras acabadas en 0xFF
	ld a,(hl)			;a5b0
	cp 0ffh		;a5b1   ; fin del texto: queda darle color
	jr z,colorea_texto		;a5b3
	push hl			;a5b5
	call busca_letra		;a5b6   ; A = letra (1 = A); deja en HL sus 16 bytes
	call pinta_letra		;a5b9   ; mitad de arriba, mitad de abajo y avanza una casilla
	pop hl			;a5bc
	inc hl			;a5bd
	jr escribe_texto		;a5be
busca_letra:		; A = letra (1 = A); deja en HL sus 16 bytes
	ld hl,0a74dh		;a5c0   ; -> DATA_letras | principio del juego de letras
	dec a			;a5c3   ; la 1 es la primera
	ret z			;a5c4
	ld b,a			;a5c5
	ld de,00010h		;a5c6   ; 16 bytes por letra: 8x16 puntos
busca_letra_suma:
	add hl,de			;a5c9
	djnz busca_letra_suma		;a5ca
	ret			;a5cc
pinta_letra:		; mitad de arriba, mitad de abajo y avanza una casilla
	ld bc,00008h		;a5cd
	ld de,(0ee86h)		;a5d0   ; texto_donde: por donde va el texto en la VRAM
	push hl			;a5d4
	push bc			;a5d5
	push de			;a5d6
	call 0005ch		;a5d7   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;a5da
	inc d			;a5db   ; la mitad de abajo va en la fila siguiente
	pop bc			;a5dc
	pop hl			;a5dd
	add hl,bc			;a5de
	call 0005ch		;a5df   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,(0ee86h)		;a5e2   ; texto_donde: por donde va el texto en la VRAM
	ld bc,00008h		;a5e5
	add hl,bc			;a5e8   ; la letra siguiente, 8 puntos a la derecha
	ld (0ee86h),hl		;a5e9   ; texto_donde: por donde va el texto en la VRAM
	ret			;a5ec
colorea_texto:		; cuenta las letras y pinta dos filas de color
	ld hl,(0ee8ch)		;a5ed   ; texto_letras: las letras del renglon
	ld b,000h		;a5f0
cuenta_letras:
	inc b			;a5f2
	ld a,(hl)			;a5f3
	inc hl			;a5f4
	cp 0ffh		;a5f5
	jr nz,cuenta_letras		;a5f7
	dec b			;a5f9   ; sin el 0xFF
	ld a,b			;a5fa
	sla a		;a5fb   ; por 8 bytes de color cada letra
	sla a		;a5fd
	sla a		;a5ff
	ld b,000h		;a601
	ld c,a			;a603
	ld hl,(0ee88h)		;a604   ; texto_principio: donde empezo el renglon
	ld de,02000h		;a607
	add hl,de			;a60a
	ld a,(0ee8ah)		;a60b   ; texto_color_1: color de la mitad de arriba
	push hl			;a60e
	push bc			;a60f
	call 00056h		;a610   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;a613
	pop hl			;a614
	inc h			;a615   ; la fila de abajo
	ld a,(0ee8bh)		;a616   ; texto_color_2: color de la mitad de abajo
	jp 00056h		;a619   ; BIOS FILVRM - Fills VRAM with value
sonido_espada:		; barrido rapido al sacar y al guardar la espada
	ld hl,0a646h		;a61c   ; -> DATA_psg_espada | registros de partida
	call escribe_psg_2_a_13		;a61f   ; HL = once valores: registros 2-7 y 9-13 del PSG (el 8 no se toca)
	ld c,000h		;a622
sonido_espada_paso:
	ld hl,0a646h		;a624   ; -> DATA_psg_espada
	ld b,014h		;a627   ; espera entre pasos
sonido_espada_espera:
	push af			;a629   ; solo gasta tiempo
	pop af			;a62a
	djnz sonido_espada_espera		;a62b
	ld a,(hl)			;a62d
	add a,c			;a62e   ; periodo del canal B
	ld e,a			;a62f
	ld a,002h		;a630
	call 00093h		;a632   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;a635
	inc hl			;a636
	ld a,(hl)			;a637
	add a,c			;a638   ; periodo del canal C
	ld e,a			;a639
	ld a,004h		;a63a
	call 00093h		;a63c   ; BIOS WRTPSG - Writes data to PSG-register
	inc c			;a63f
	ld a,c			;a640
	cp 064h		;a641   ; 100 pasos
	jr nz,sonido_espada_paso		;a643
	ret			;a645

; ----------------------------------------------------------------------
; DATOS psg_espada: Registros 2 a 7 y 9 a 13 para sonido_espada
;   0xa646..0xa651  (11 bytes)
DATA_psg_espada:
	defb 014h,000h,000h,000h,014h,0f8h,010h,010h,00ah,003h,009h	; a646  ...........

; ----------------------------------------------------------------------
; DATOS txt_vidas: "VIDAS:" y dos espacios. En los textos la A es 1, el
;   espacio 0x1B, el 0 es 0x1C y acaban en 0xFF
;   0xa651..0xa65a  (9 bytes)
DATA_txt_vidas:
	defb 016h,009h,004h,001h,013h,01ah,01bh,01bh,0ffh	; a651  .........

; ----------------------------------------------------------------------
; DATOS txt_fuego: "EL FUEGO QUE NO QUEMA"
;   0xa65a..0xa670  (22 bytes)
DATA_txt_fuego:
	defb 005h,00ch,01bh,006h,015h,005h,007h,00fh,01bh,011h,015h,005h,01bh,00eh,00fh,01bh,011h,015h,005h,00dh,001h,0ffh	; a65a  ......................

; ----------------------------------------------------------------------
; DATOS txt_espejo: "EL ESPEJO DE LA SABIDURIA"
;   0xa670..0xa68a  (26 bytes)
DATA_txt_espejo:
	defb 005h,00ch,01bh,005h,013h,010h,005h,00ah,00fh,01bh,004h,005h,01bh,00ch,001h,01bh,013h,001h,002h,009h,004h,015h,012h,009h,001h,0ffh	; a670  ..........................

; ----------------------------------------------------------------------
; DATOS txt_elixir: "EL ELIXIR DE LA VIDA"
;   0xa68a..0xa69f  (21 bytes)
DATA_txt_elixir:
	defb 005h,00ch,01bh,005h,00ch,009h,017h,009h,012h,01bh,004h,005h,01bh,00ch,001h,01bh,016h,009h,004h,001h,0ffh	; a68a  .....................

; ----------------------------------------------------------------------
; DATOS txt_voz: "LA VOZ DE OTRO MUNDO"
;   0xa69f..0xa6b4  (21 bytes)
DATA_txt_voz:
	defb 00ch,001h,01bh,016h,00fh,019h,01bh,004h,005h,01bh,00fh,014h,012h,00fh,01bh,00dh,015h,00eh,004h,00fh,0ffh	; a69f  .....................

; ----------------------------------------------------------------------
; DATOS txt_final_1: "NO TEMAS JOHNY SOLO HA SIDO"
;   0xa6b4..0xa6d0  (28 bytes)
DATA_txt_final_1:
	defb 00eh,00fh,01bh,014h,005h,00dh,001h,013h,01bh,00ah,00fh,008h,00eh,018h,01bh,013h,00fh,00ch,00fh,01bh,008h,001h,01bh,013h,009h,004h,00fh,0ffh	; a6b4  ............................

; ----------------------------------------------------------------------
; DATOS txt_final_2: "UNA HORRIBLE PESADILLA"
;   0xa6d0..0xa6e7  (23 bytes)
DATA_txt_final_2:
	defb 015h,00eh,001h,01bh,008h,00fh,012h,012h,009h,002h,00ch,005h,01bh,010h,005h,013h,001h,004h,009h,00ch,00ch,001h,0ffh	; a6d0  .......................

; ----------------------------------------------------------------------
; DATOS txt_cursores: "1:CURSORES"
;   0xa6e7..0xa6f2  (11 bytes)
DATA_txt_cursores:
	defb 01dh,01ah,003h,015h,012h,013h,00fh,012h,005h,013h,0ffh	; a6e7  ...........

; ----------------------------------------------------------------------
; DATOS txt_joystick: "2:JOYSTICK"
;   0xa6f2..0xa6fd  (11 bytes)
DATA_txt_joystick:
	defb 01eh,01ah,00ah,00fh,018h,013h,014h,009h,003h,00bh,0ffh	; a6f2  ...........

; ----------------------------------------------------------------------
; DATOS txt_version: "VERSION MSX REALIZADA POR:"
;   0xa6fd..0xa718  (27 bytes)
DATA_txt_version:
	defb 016h,005h,012h,013h,009h,00fh,00eh,01bh,00dh,013h,017h,01bh,012h,005h,001h,00ch,009h,019h,001h,004h,001h,01bh,010h,00fh,012h,01ah,0ffh	; a6fd  ...........................

; ----------------------------------------------------------------------
; DATOS txt_autores: "ELIAS CAMINA Y GERVASIO MARCOS"
;   0xa718..0xa737  (31 bytes)
DATA_txt_autores:
	defb 005h,00ch,009h,001h,013h,01bh,003h,001h,00dh,009h,00eh,001h,01bh,018h,01bh,007h,005h,012h,016h,001h,013h,009h,00fh,01bh,00dh,001h,012h,003h,00fh,013h,0ffh	; a718  ...............................

; ----------------------------------------------------------------------
; DATOS txt_dinamic: "(C) DINAMIC SOFT 1986"
;   0xa737..0xa74d  (22 bytes)
DATA_txt_dinamic:
	defb 027h,003h,028h,01bh,004h,009h,00eh,001h,00dh,009h,003h,01bh,013h,00fh,006h,014h,01bh,01dh,025h,024h,022h,0ffh	; a737  '.(...............%$".

; ----------------------------------------------------------------------
; DATOS letras: Cuarenta letras de 8x16 puntos: de la A a la Z sin la W, dos
;   puntos, espacio, 0-9, la W y los parentesis
;   0xa74d..0xa9cd  (640 bytes)
DATA_letras:
	defb 000h,000h,010h,028h,044h,044h,082h,082h,0feh,082h,082h,082h,082h,000h,000h,000h	; a74d  ...(DD..........
	defb 000h,000h,0f8h,044h,042h,042h,044h,078h,044h,042h,042h,044h,0f8h,000h,000h,000h	; a75d  ...DBBDxDBBD....
	defb 000h,000h,038h,044h,082h,080h,080h,080h,080h,080h,082h,044h,038h,000h,000h,000h	; a76d  ..8D.......D8...
	defb 000h,000h,0f8h,044h,042h,042h,042h,042h,042h,042h,042h,044h,0f8h,000h,000h,000h	; a77d  ...DBBBBBBBD....
	defb 000h,000h,0feh,042h,040h,040h,040h,078h,040h,040h,040h,042h,0feh,000h,000h,000h	; a78d  ...B@@@x@@@B....
	defb 000h,000h,0feh,042h,040h,040h,040h,078h,040h,040h,040h,040h,0e0h,000h,000h,000h	; a79d  ...B@@@x@@@@....
	defb 000h,000h,038h,044h,082h,080h,080h,080h,08eh,082h,082h,044h,038h,000h,000h,000h	; a7ad  ..8D.......D8...
	defb 000h,000h,042h,042h,042h,042h,042h,07eh,042h,042h,042h,042h,042h,000h,000h,000h	; a7bd  ..BBBBB~BBBBB...
	defb 000h,000h,038h,010h,010h,010h,010h,010h,010h,010h,010h,010h,038h,000h,000h,000h	; a7cd  ..8.........8...
	defb 000h,000h,00eh,004h,004h,004h,004h,004h,004h,084h,084h,048h,030h,000h,000h,000h	; a7dd  ...........H0...
	defb 000h,000h,084h,084h,088h,090h,0a0h,0c0h,0a0h,090h,088h,084h,084h,000h,000h,000h	; a7ed  ................
	defb 000h,000h,080h,080h,080h,080h,080h,080h,080h,080h,080h,084h,0feh,000h,000h,000h	; a7fd  ................
	defb 000h,000h,082h,0c6h,0aah,0aah,092h,092h,082h,082h,082h,082h,082h,000h,000h,000h	; a80d  ................
	defb 000h,000h,084h,084h,0c4h,0a4h,0a4h,094h,094h,08ch,084h,084h,084h,000h,000h,000h	; a81d  ................
	defb 000h,000h,038h,044h,082h,082h,082h,082h,082h,082h,082h,044h,038h,000h,000h,000h	; a82d  ..8D.......D8...
	defb 000h,000h,0f8h,044h,042h,042h,044h,078h,040h,040h,040h,040h,0e0h,000h,000h,000h	; a83d  ...DBBDx@@@@....
	defb 000h,000h,038h,044h,082h,082h,082h,082h,082h,082h,09ah,044h,03ah,000h,000h,000h	; a84d  ..8D.......D:...
	defb 000h,000h,0f8h,044h,042h,042h,044h,078h,060h,050h,048h,044h,0e2h,000h,000h,000h	; a85d  ...DBBDx`PHD....
	defb 000h,000h,038h,044h,082h,080h,040h,038h,004h,002h,082h,044h,038h,000h,000h,000h	; a86d  ..8D..@8...D8...
	defb 000h,000h,0feh,010h,010h,010h,010h,010h,010h,010h,010h,010h,038h,000h,000h,000h	; a87d  ............8...
	defb 000h,000h,082h,082h,082h,082h,082h,082h,082h,082h,082h,044h,038h,000h,000h,000h	; a88d  ...........D8...
	defb 000h,000h,082h,082h,082h,082h,082h,082h,044h,044h,044h,028h,010h,000h,000h,000h	; a89d  ........DDD(....
	defb 000h,000h,082h,082h,044h,028h,010h,010h,010h,028h,044h,082h,082h,000h,000h,000h	; a8ad  ....D(...(D.....
	defb 000h,000h,082h,082h,082h,042h,042h,028h,010h,010h,010h,010h,038h,000h,000h,000h	; a8bd  .....BB(....8...
	defb 000h,000h,0feh,082h,002h,004h,008h,010h,020h,040h,080h,082h,0feh,000h,000h,000h	; a8cd  ........ @......
	defb 000h,000h,000h,000h,004h,000h,000h,000h,000h,000h,004h,000h,000h,000h,000h,000h	; a8dd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8ed  ................
	defb 000h,000h,038h,044h,082h,082h,082h,082h,082h,082h,082h,044h,038h,000h,000h,000h	; a8fd  ..8D.......D8...
	defb 000h,000h,008h,018h,028h,008h,008h,008h,008h,008h,008h,008h,01ch,000h,000h,000h	; a90d  ....(...........
	defb 000h,000h,038h,044h,082h,082h,042h,004h,008h,010h,020h,042h,0feh,000h,000h,000h	; a91d  ..8D..B... B....
	defb 000h,000h,038h,044h,082h,002h,004h,018h,004h,002h,082h,044h,038h,000h,000h,000h	; a92d  ..8D.......D8...
	defb 000h,000h,004h,00ch,014h,024h,044h,084h,0feh,004h,004h,004h,00eh,000h,000h,000h	; a93d  .....$D.........
	defb 000h,000h,0feh,080h,080h,080h,0b8h,0c4h,002h,002h,002h,084h,078h,000h,000h,000h	; a94d  ............x...
	defb 000h,000h,038h,044h,082h,080h,080h,0b8h,0c4h,082h,082h,044h,038h,000h,000h,000h	; a95d  ..8D.......D8...
	defb 000h,000h,0feh,082h,004h,004h,008h,008h,010h,010h,020h,020h,020h,000h,000h,000h	; a96d  ..........   ...
	defb 000h,000h,038h,044h,082h,082h,044h,038h,044h,082h,082h,044h,038h,000h,000h,000h	; a97d  ..8D..D8D..D8...
	defb 000h,000h,038h,044h,082h,082h,046h,03ah,002h,002h,002h,044h,038h,000h,000h,000h	; a98d  ..8D..F:...D8...
	defb 000h,000h,082h,082h,082h,082h,082h,082h,044h,054h,054h,054h,02eh,000h,000h,000h	; a99d  ........DTTT....
	defb 000h,000h,00ch,010h,020h,040h,080h,080h,080h,040h,020h,010h,00ch,000h,000h,000h	; a9ad  .... @...@ .....
	defb 000h,000h,030h,008h,004h,002h,001h,001h,001h,002h,004h,008h,030h,000h,000h,000h	; a9bd  ..0.........0...

; ----------------------------------------------------------------------
; DATOS psg_muerte: Registros 2 a 7 y 9 a 13 para sonido_muerte
;   0xa9cd..0xa9d8  (11 bytes)
DATA_psg_muerte:
	defb 050h,003h,000h,000h,001h,0e8h,010h,014h,00ah,009h,000h	; a9cd  P..........

; ----------------------------------------------------------------------
; DATOS resto_A9D8: Restos: parejas 07 xx que crecen, y ceros. No las lee nada
;   de lo trazado
;   0xa9d8..0xaa00  (40 bytes)
DATA_resto_A9D8:
	defb 007h,033h,007h,03ah,007h,03eh,007h,05ah,007h,05dh,007h,065h,007h,076h,007h,07bh	; a9d8  .3.:.>.Z.].e.v.{
	defb 007h,082h,007h,08fh,007h,092h,007h,09eh,007h,0a8h,007h,0adh,007h,0b1h,007h,0b4h	; a9e8  ................
	defb 007h,0b7h,007h,0bdh,007h,0c1h,007h,0c7h	; a9f8  ........

; ----------------------------------------------------------------------
; DATOS variables_musica: Punteros de las tres voces, lo que le queda a cada
;   nota, los tres volumenes, el sentido de la tecla M y el divisor
;   0xaa00..0xaa0e  (14 bytes)
DATA_variables_musica:
	defw 00000h,00000h,00000h	; aa00
	defb 000h,000h,000h	; aa06
	defb 00fh,00fh,00fh	; aa09
	defb 001h	; aa0c
	defb 002h	; aa0d

; ======================================================================
; CODIGO 0xaa0e..0xabcf  (449 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La musica: tres voces de (periodo, duracion), colgadas de la interrupcion =====
; ----------------------------------------------------------------------
arranca_musica:		; pone las tres voces al principio y engancha musica_int
	ld hl,0ac00h		;aa0e   ; -> DATA_mus_a | voz A
	ld (0aa00h),hl		;aa11   ; mus_voz_a: por donde va la voz A
	ld hl,0aca0h		;aa14   ; -> DATA_mus_b | voz B
	ld (0aa02h),hl		;aa17   ; mus_voz_b: por donde va la voz B
	ld hl,0ad40h		;aa1a   ; -> DATA_mus_c | voz C
	ld (0aa04h),hl		;aa1d   ; mus_voz_c: por donde va la voz C
	ld a,001h		;aa20   ; que las tres lean nota en la primera pasada
	ld (0aa06h),a		;aa22   ; mus_dura_a: lo que le queda a la nota de la voz A
	ld (0aa07h),a		;aa25   ; mus_dura_b: lo que le queda a la nota de la voz B
	ld (0aa08h),a		;aa28   ; mus_dura_c: lo que le queda a la nota de la voz C
	call 00090h		;aa2b   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | calla el PSG
	ld hl,musica_int		;aa2e   ; la rutina que toca
	ld a,l			;aa31
	ld (0fda0h),a		;aa32
	ld a,h			;aa35
	ld (0fda1h),a		;aa36
	ld a,0c3h		;aa39   ; un jp en H.TIMI: 50 o 60 veces por segundo
	ld (0fd9fh),a		;aa3b
	ret			;aa3e
tecla_volumen:		; la M sube y baja el volumen entre 1 y 15
	ld a,004h		;aa3f   ; fila 4 del teclado
	call 00141h		;aa41   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;aa44   ; la M
	ret nz			;aa46
	ld a,(0aa0ch)		;aa47   ; mus_baja: 1 = la tecla M va bajando el volumen
	dec a			;aa4a   ; 1 = bajando
	jr z,volumen_resta		;aa4b   ; si la tecla M va bajando el volumen
	ld a,(0aa09h)		;aa4d   ; mus_vol_a: volumen de la voz A
	inc a			;aa50
	cp 010h		;aa51   ; mas de 15 no
	jr z,volumen_baja		;aa53
pon_volumen:		; los tres canales a la vez
	ld (0aa09h),a		;aa55   ; mus_vol_a: volumen de la voz A
	ld (0aa0ah),a		;aa58   ; mus_vol_b: volumen de la voz B
	ld (0aa0bh),a		;aa5b   ; mus_vol_c: volumen de la voz C
	ret			;aa5e
volumen_baja:		; llego arriba: desde ahora baja
	ld a,001h		;aa5f
	ld (0aa0ch),a		;aa61   ; mus_baja: 1 = la tecla M va bajando el volumen
	ret			;aa64
volumen_resta:
	ld a,(0aa09h)		;aa65   ; mus_vol_a: volumen de la voz A
	dec a			;aa68
	jr nz,pon_volumen		;aa69   ; el cero no se guarda: el minimo es 1
	xor a			;aa6b   ; desde ahora sube
	ld (0aa0ch),a		;aa6c   ; mus_baja: 1 = la tecla M va bajando el volumen
	ret			;aa6f
musica_int:		; gancho H.TIMI: una pasada cada dos cuadros
	ld a,(0aa0dh)		;aa70   ; mus_divisor: cuadros que faltan para la pasada de musica
	dec a			;aa73
	ld (0aa0dh),a		;aa74   ; mus_divisor: cuadros que faltan para la pasada de musica
	ret nz			;aa77
	ld a,002h		;aa78   ; divisor: dos cuadros por paso de musica
	ld (0aa0dh),a		;aa7a   ; mus_divisor: cuadros que faltan para la pasada de musica
	call tecla_volumen		;aa7d   ; la M sube y baja el volumen entre 1 y 15
	ld a,(0aa06h)		;aa80   ; mus_dura_a: lo que le queda a la nota de la voz A
	dec a			;aa83
	ld (0aa06h),a		;aa84   ; mus_dura_a: lo que le queda a la nota de la voz A
	or a			;aa87   ; sigue la nota de la voz A
	jr nz,musica_voz_b		;aa88
	ld a,007h		;aa8a   ; registro 7, el mezclador
	call 00096h		;aa8c   ; BIOS RDPSG - Reads value from PSG-register
	or 001h		;aa8f   ; calla el canal A mientras cambia el tono
	ld e,a			;aa91
	ld a,007h		;aa92
	call 00093h		;aa94   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,(0aa00h)		;aa97   ; mus_voz_a: por donde va la voz A
	ld e,(hl)			;aa9a   ; periodo, parte baja
	xor a			;aa9b
	call 00093h		;aa9c   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;aa9f
	ld a,(hl)			;aaa0
	cp 0ffh		;aaa1   ; 0xFF en la parte alta: fin de la pieza
	jp z,arranca_musica		;aaa3   ; y vuelta a empezar las tres voces
	ld e,a			;aaa6
	ld a,001h		;aaa7   ; periodo, parte alta
	call 00093h		;aaa9   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;aaac
	ld a,(hl)			;aaad
	ld (0aa06h),a		;aaae   ; duracion de la nota
	ld a,(0aa09h)		;aab1   ; mus_vol_a: volumen de la voz A
	ld e,a			;aab4
	ld a,008h		;aab5   ; volumen del canal A
	call 00093h		;aab7   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,007h		;aaba
	call 00096h		;aabc   ; BIOS RDPSG - Reads value from PSG-register
	and 0feh		;aabf   ; y vuelve a abrirlo
	ld e,a			;aac1
	ld a,007h		;aac2
	call 00093h		;aac4   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;aac7
	ld (0aa00h),hl		;aac8   ; mus_voz_a: por donde va la voz A
musica_voz_b:
	ld a,(0aa07h)		;aacb   ; mus_dura_b: lo que le queda a la nota de la voz B
	dec a			;aace
	ld (0aa07h),a		;aacf   ; mus_dura_b: lo que le queda a la nota de la voz B
	or a			;aad2   ; sigue la nota de la voz B
	jr nz,musica_voz_c		;aad3
	ld a,007h		;aad5
	call 00096h		;aad7   ; BIOS RDPSG - Reads value from PSG-register
	or 002h		;aada   ; calla el canal B
	ld e,a			;aadc
	ld a,007h		;aadd
	call 00093h		;aadf   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,(0aa02h)		;aae2   ; mus_voz_b: por donde va la voz B
	ld e,(hl)			;aae5
	ld a,002h		;aae6   ; periodo, parte baja
	call 00093h		;aae8   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;aaeb
	ld e,(hl)			;aaec
	ld a,003h		;aaed   ; periodo, parte alta
	call 00093h		;aaef   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0aa0ah)		;aaf2   ; mus_vol_b: volumen de la voz B
	ld e,a			;aaf5
	ld a,009h		;aaf6   ; volumen del canal B
	call 00093h		;aaf8   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,007h		;aafb
	call 00096h		;aafd   ; BIOS RDPSG - Reads value from PSG-register
	and 0fdh		;ab00
	ld e,a			;ab02
	ld a,007h		;ab03
	call 00093h		;ab05   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;ab08
	ld a,(hl)			;ab09
	ld (0aa07h),a		;ab0a   ; duracion
	inc hl			;ab0d
	ld (0aa02h),hl		;ab0e   ; mus_voz_b: por donde va la voz B
musica_voz_c:
	ld a,(0aa08h)		;ab11   ; mus_dura_c: lo que le queda a la nota de la voz C
	dec a			;ab14
	ld (0aa08h),a		;ab15   ; mus_dura_c: lo que le queda a la nota de la voz C
	or a			;ab18   ; sigue la nota de la voz C
	jr nz,musica_fin		;ab19
	ld a,007h		;ab1b
	call 00096h		;ab1d   ; BIOS RDPSG - Reads value from PSG-register
	or 004h		;ab20   ; calla el canal C
	ld e,a			;ab22
	ld a,007h		;ab23
	call 00093h		;ab25   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,(0aa04h)		;ab28   ; mus_voz_c: por donde va la voz C
	ld e,(hl)			;ab2b
	ld a,004h		;ab2c   ; periodo, parte baja
	call 00093h		;ab2e   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;ab31
	ld e,(hl)			;ab32
	ld a,005h		;ab33   ; periodo, parte alta
	call 00093h		;ab35   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;ab38
	ld a,(hl)			;ab39
	ld (0aa08h),a		;ab3a   ; duracion
	ld a,(0aa0bh)		;ab3d   ; mus_vol_c: volumen de la voz C
	ld e,a			;ab40
	ld a,00ah		;ab41   ; volumen del canal C
	call 00093h		;ab43   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,007h		;ab46
	call 00096h		;ab48   ; BIOS RDPSG - Reads value from PSG-register
	and 0fbh		;ab4b
	ld e,a			;ab4d
	ld a,007h		;ab4e
	call 00093h		;ab50   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;ab53
	ld (0aa04h),hl		;ab54   ; mus_voz_c: por donde va la voz C
musica_fin:
	ret			;ab57

; ----------------------------------------------------------------------
; ===== Otra version de lo mismo, de una sola voz. Nada de la cinta la llama =====
; ----------------------------------------------------------------------
arranca_musica_1voz:		; sin llamadas: solo se vuelve a llamar a si misma al acabar
	ld hl,0ac00h		;ab58   ; -> DATA_mus_a | la voz A de la misma pieza
	ld (0aa00h),hl		;ab5b   ; mus_voz_a: por donde va la voz A
	ld a,001h		;ab5e
	ld (0aa06h),a		;ab60   ; mus_dura_a: lo que le queda a la nota de la voz A
	ld hl,musica_1voz_int		;ab63
	ld a,l			;ab66
	ld (0fda0h),a		;ab67
	ld a,h			;ab6a
	ld (0fda1h),a		;ab6b
	ld a,0c3h		;ab6e
	ld (0fd9fh),a		;ab70
	ret			;ab73
musica_1voz_int:		; el gancho de arranca_musica_1voz
	ld a,(0aa0dh)		;ab74   ; mus_divisor: cuadros que faltan para la pasada de musica
	dec a			;ab77
	ld (0aa0dh),a		;ab78   ; mus_divisor: cuadros que faltan para la pasada de musica
	ret nz			;ab7b
	ld a,002h		;ab7c   ; el mismo divisor
	ld (0aa0dh),a		;ab7e   ; mus_divisor: cuadros que faltan para la pasada de musica
	call tecla_volumen		;ab81   ; la M sube y baja el volumen entre 1 y 15
	ld a,(0aa06h)		;ab84   ; mus_dura_a: lo que le queda a la nota de la voz A
	dec a			;ab87
	ld (0aa06h),a		;ab88   ; mus_dura_a: lo que le queda a la nota de la voz A
	or a			;ab8b
	ret nz			;ab8c
	ld a,007h		;ab8d
	call 00096h		;ab8f   ; BIOS RDPSG - Reads value from PSG-register
	or 001h		;ab92   ; calla el canal A
	ld e,a			;ab94
	ld a,007h		;ab95
	call 00093h		;ab97   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,(0aa00h)		;ab9a   ; mus_voz_a: por donde va la voz A
	ld e,(hl)			;ab9d   ; periodo
	xor a			;ab9e
	call 00093h		;ab9f   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;aba2
	ld a,(hl)			;aba3
	cp 0ffh		;aba4   ; fin
	jp z,arranca_musica_1voz		;aba6   ; repite
	ld e,a			;aba9
	ld a,001h		;abaa
	call 00093h		;abac   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;abaf
	ld a,(hl)			;abb0
	ld (0aa06h),a		;abb1   ; duracion
	ld a,(0aa09h)		;abb4   ; mus_vol_a: volumen de la voz A
	ld e,a			;abb7
	ld a,008h		;abb8
	call 00093h		;abba   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,007h		;abbd
	call 00096h		;abbf   ; BIOS RDPSG - Reads value from PSG-register
	and 0feh		;abc2   ; abre el canal A
	ld e,a			;abc4
	ld a,007h		;abc5
	call 00093h		;abc7   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;abca
	ld (0aa00h),hl		;abcb   ; mus_voz_a: por donde va la voz A
	ret			;abce

; ----------------------------------------------------------------------
; DATOS resto_ABCF: Restos de otro programa: instrucciones sueltas que llaman
;   a direcciones que aqui son musica o relleno
;   0xabcf..0xac00  (49 bytes)
DATA_resto_ABCF:
	defb 093h,000h,0dah,0bbh,0adh,0cdh,0bbh,0adh,0e5h,0f5h,0cdh,0bbh,0adh,04fh,0f1h,0ebh	; abcf  .............O..
	defb 0e1h,007h,007h,007h,007h,0b1h,04fh,0fdh,0e1h,0cdh,0dbh,0aeh,047h,028h,001h,0ebh	; abdf  ......O.....G(..
	defb 07dh,007h,007h,007h,007h,0b3h,0fdh,0e9h,08ch,0adh,082h,0b0h,02bh,0b0h,0eeh,0b0h	; abef  }...........+...
	defb 0fbh	; abff

; ----------------------------------------------------------------------
; DATOS mus_a: La voz A: tres bytes por nota (periodo bajo, periodo alto y
;   duracion). Un 0xFF en la parte alta acaba la pieza para las tres voces
;   0xac00..0xaca0  (160 bytes)
DATA_mus_a:
	defb 0a9h,000h,008h,000h,000h,008h,0a9h,000h,008h,08eh,000h,008h,000h,000h,008h,08eh,000h,008h,097h,000h,006h,0a9h,000h,002h	; ac00  ........................
	defb 0beh,000h,008h,097h,000h,008h,0a9h,000h,008h,000h,000h,010h,08eh,000h,008h,000h,000h,008h,08eh,000h,008h,071h,000h,008h	; ac18  .....................q..
	defb 000h,000h,008h,071h,000h,008h,064h,000h,006h,071h,000h,002h,07fh,000h,008h,064h,000h,008h,071h,000h,008h,000h,000h,008h	; ac30  ...q..d..q.....d..q.....
	defb 071h,000h,008h,000h,000h,010h,054h,000h,006h,000h,000h,002h,054h,000h,008h,000h,000h,008h,054h,000h,008h,05fh,000h,008h	; ac48  q.....T.....T.....T.._..
	defb 000h,000h,008h,071h,000h,006h,000h,000h,002h,071h,000h,008h,07fh,000h,008h,08eh,000h,008h,097h,000h,008h,0beh,000h,010h	; ac60  ...q.....q..............
	defb 0a9h,000h,010h,071h,000h,008h,097h,000h,010h,08eh,000h,008h,097h,000h,008h,0a9h,000h,008h,0beh,000h,008h,0a9h,000h,018h	; ac78  ...q....................
	defb 000h,000h,018h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ac90  ................

; ----------------------------------------------------------------------
; DATOS mus_b: La voz B, igual. No se mira el final: acaba con la voz A
;   0xaca0..0xad40  (160 bytes)
DATA_mus_b:
	defb 053h,001h,008h,0e2h,000h,008h,053h,001h,008h,053h,001h,008h,0e2h,000h,008h,053h,001h,008h,07ch,001h,008h,0feh,000h,008h	; aca0  S.....S..S.....S..|.....
	defb 02eh,001h,008h,053h,001h,008h,053h,001h,008h,02eh,001h,008h,01dh,001h,008h,07ch,001h,008h,0e2h,000h,008h,053h,001h,008h	; acb8  ...S..S........|.....S..
	defb 0e2h,000h,008h,053h,001h,008h,053h,001h,008h,0feh,000h,008h,093h,001h,008h,053h,001h,008h,0e2h,000h,008h,000h,000h,010h	; acd0  ...S..S........S........
	defb 0e2h,000h,008h,053h,001h,008h,01dh,001h,008h,053h,001h,008h,02eh,001h,008h,01dh,001h,008h,07ch,001h,008h,0e2h,000h,008h	; ace8  ...S.....S........|.....
	defb 01dh,001h,008h,0e2h,000h,008h,07ch,001h,008h,07ch,001h,008h,02eh,001h,008h,07ch,001h,008h,0e2h,000h,008h,053h,001h,008h	; ad00  ......|..|.....|.....S..
	defb 0e2h,000h,008h,07ch,001h,008h,02eh,001h,008h,000h,000h,010h,07ch,001h,008h,0feh,000h,008h,07ch,001h,008h,053h,001h,008h	; ad18  ...|........|.....|..S..
	defb 0e2h,000h,008h,053h,001h,008h,0c4h,001h,008h,0c4h,001h,008h,000h,000h,008h,0ffh	; ad30  ...S............

; ----------------------------------------------------------------------
; DATOS mus_c: La voz C, igual
;   0xad40..0xae20  (224 bytes)
DATA_mus_c:
	defb 0a6h,002h,008h,047h,000h,004h,04bh,000h,004h,047h,000h,008h,0a6h,002h,008h,047h,000h,004h,04bh,000h,004h,047h,000h,008h	; ad40  ...G..K..G.....G..K..G..
	defb 0f9h,002h,008h,04bh,000h,004h,054h,000h,004h,04bh,000h,008h,047h,000h,004h,03fh,000h,004h,047h,000h,004h,04bh,000h,004h	; ad58  ...K..T..K..G..?..G..K..
	defb 047h,000h,008h,03ah,002h,008h,000h,000h,004h,0f9h,002h,004h,0f9h,002h,008h,0a6h,002h,008h,000h,000h,010h,000h,000h,018h	; ad70  G..:....................
	defb 0a6h,002h,008h,000h,000h,004h,089h,003h,004h,089h,003h,008h,0a6h,002h,008h,000h,000h,004h,089h,003h,004h,089h,003h,008h	; ad88  ........................
	defb 000h,000h,008h,0a6h,002h,008h,05ch,002h,008h,03ah,002h,010h,000h,000h,008h,047h,000h,008h,04bh,000h,008h,054h,000h,008h	; ada0  ......\..:.....G..K..T..
	defb 04bh,000h,008h,05fh,000h,010h,000h,000h,018h,0f9h,002h,008h,000h,000h,004h,0f8h,003h,004h,0f8h,003h,008h,0f9h,002h,008h	; adb8  K.._....................
	defb 000h,000h,004h,0fch,001h,004h,0fch,001h,008h,0a9h,000h,008h,08eh,000h,008h,071h,000h,008h,097h,000h,008h,071h,000h,008h	; add0  ...............q.....q..
	defb 000h,000h,008h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ade8  ........................
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae00  ........................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae18  ........

; ----------------------------------------------------------------------
; DATOS relleno_AE20: Relleno: tramos de 00 y de FF
;   0xae20..0xb000  (480 bytes)
DATA_relleno_AE20:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae20  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae70  ................
	defb 0e6h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae80  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ae90  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aea0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; aeb0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aec0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aed0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aee0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aef0  ................
	defb 0ceh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af00  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af10  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af20  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af70  ................
	defb 0c3h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af80  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; af90  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; afa0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; afb0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afc0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afe0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aff0  ................

; ======================================================================
; CODIGO 0xb000..0xb040  (64 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== Tabla de saltos del motor de salas =====
; ----------------------------------------------------------------------
salto_carga_sala:		; entrada de carga_sala
	jp carga_sala		;b000   ; carga y dibuja la sala actual
salto_espada_da:		; entrada de espada_da
	jp espada_da		;b003   ; esta la punta de la espada encima del enemigo
salto_coloca_enemigos:		; entrada de coloca_enemigos
	jp coloca_enemigos		;b006   ; de la lista de la sala a la tabla de sprites
salto_pon_y:		; entrada de pon_y_enemigo
	jp pon_y_enemigo		;b009   ; A = y; C = sprites: dos a la misma altura y dos 16 mas abajo
salto_pon_x:		; entrada de pon_x_enemigo
	jp pon_x_enemigo		;b00c   ; A = x; C = sprites: en damero, 16 puntos entre columnas
salto_sonido_salto:		; entrada de sonido_salto
	jp sonido_salto		;b00f   ; carga el tono del salto
salto_tono_salto:		; entrada de tono_salto
	jp tono_salto		;b012   ; sube o baja 3 el periodo en cada paso del salto
salto_coge_objeto:		; entrada de coge_objeto
	jp coge_objeto		;b015   ; toca el objeto de este mundo?
salto_repone_objetos:		; entrada de repone_objetos
	jp repone_objetos		;b018   ; al empezar partida, los cuatro en su sitio
salto_sube_burbuja:		; entrada de sube_burbuja
	jp sube_burbuja		;b01b   ; salas 4 y 0x10: una burbuja sale del agua cada 40 pasadas
salto_final:		; entrada de final_telefono
	jp final_telefono		;b01e   ; sala 0x1E: suena el telefono junto a la cama
salto_ensena_sprites:		; entrada de ensena_sprites
	jp ensena_sprites		;b021   ; quita el 0xD0 que los apagaba
salto_pinta_filas:		; entrada de pinta_filas_2
	jp pinta_filas_2		;b024   ; como pinta_filas: A filas de BC bytes
salto_carga_sala_a:		; carga la sala que venga en A
	jp carga_sala_a		;b027   ; A = numero de sala
carga_sala:		; carga y dibuja la sala actual
	ld a,(0eec2h)		;b02a   ; num_sala: sala actual
carga_sala_a:		; A = numero de sala
	ld ix,0b040h		;b02d   ; -> DATA_tabla_salas | tabla de descripciones de sala
	ld de,0eec3h		;b031   ; donde se copia
	dec a			;b034   ; la sala 1 es la primera
	jr z,dibuja_sala		;b035
	ld b,a			;b037
busca_sala:
	inc ix		;b038
	inc ix		;b03a
	djnz busca_sala		;b03c
	jr dibuja_sala		;b03e

; ----------------------------------------------------------------------
; DATOS tabla_salas: Donde esta la descripcion de cada una de las 31 salas
;   0xb040..0xb07e  (62 bytes)
DATA_tabla_salas:
	defw 07e00h	; b040  -> DATA_sala_01
	defw 07f30h	; b042  -> DATA_sala_02
	defw 0805ch	; b044  -> DATA_sala_03
	defw 080ach	; b046  -> DATA_sala_04
	defw 081e0h	; b048  -> DATA_sala_05
	defw 082fch	; b04a  -> DATA_sala_06
	defw 08a70h	; b04c  -> DATA_sala_07
	defw 08b1ch	; b04e  -> DATA_sala_08
	defw 08bbch	; b050  -> DATA_sala_09
	defw 08cb0h	; b052  -> DATA_sala_0A
	defw 08d60h	; b054  -> DATA_sala_0B
	defw 08dfch	; b056  -> DATA_sala_0C
	defw 08ec0h	; b058  -> DATA_sala_0D
	defw 08f9ch	; b05a  -> DATA_sala_0E
	defw 090f0h	; b05c  -> DATA_sala_0F
	defw 09144h	; b05e  -> DATA_sala_10
	defw 09288h	; b060  -> DATA_sala_11
	defw 092dch	; b062  -> DATA_sala_12
	defw 09424h	; b064  -> DATA_sala_13
	defw 094d8h	; b066  -> DATA_sala_14
	defw 095c0h	; b068  -> DATA_sala_15
	defw 096bch	; b06a  -> DATA_sala_16
	defw 09750h	; b06c  -> DATA_sala_17
	defw 09824h	; b06e  -> DATA_sala_18
	defw 09908h	; b070  -> DATA_sala_19
	defw 099c8h	; b072  -> DATA_sala_1A
	defw 09ad4h	; b074  -> DATA_sala_1B
	defw 09b30h	; b076  -> DATA_sala_1C
	defw 09c30h	; b078  -> DATA_sala_1D
	defw 09cfch	; b07a  -> DATA_sala_1E
	defw 09d98h	; b07c  -> DATA_sala_1F

; ======================================================================
; CODIGO 0xb07e..0xb348  (714 bytes)
; ======================================================================


dibuja_sala:		; copia la descripcion y pinta sus bloques
	ld bc,00163h		;b07e   ; 355 bytes: mas que la descripcion mas larga
	ld h,(ix+001h)		;b081
	ld l,(ix+000h)		;b084
	ldir		;b087
	ld hl,02000h		;b089   ; tabla de colores
	ld bc,01800h		;b08c
	ld a,010h		;b08f   ; negro sobre transparente: no se ve como se dibuja
	call 00056h		;b091   ; BIOS FILVRM - Fills VRAM with value
	ld hl,00000h		;b094   ; tabla de formas
	ld bc,01800h		;b097
	xor a			;b09a
	call 00056h		;b09b   ; BIOS FILVRM - Fills VRAM with value
	ld ix,0eec5h		;b09e   ; primer bloque de la lista
	ld b,(ix-002h)		;b0a2   ; cuantos bloques llevan forma
dibuja_formas:		; 8 bytes por bloque: dibujo, VRAM, paso, repeticiones y color
	push bc			;b0a5
	ld h,(ix+000h)		;b0a6   ; direccion del dibujo, primero el byte alto
	ld l,(ix+001h)		;b0a9
	ld d,(ix+002h)		;b0ac   ; donde va en la VRAM
	ld e,(ix+003h)		;b0af
	ld b,000h		;b0b2
	ld a,(hl)			;b0b4   ; ancho en bytes
	ld c,a			;b0b5
	ld (0eec0h),a		;b0b6   ; bloque_ancho: ancho del bloque, en bytes
	inc hl			;b0b9
	ld a,(hl)			;b0ba
	inc hl			;b0bb
	ld (0eec1h),a		;b0bc   ; alto en filas de casillas
	ld a,(ix+006h)		;b0bf   ; cuantas veces se repite
	call pinta_repetido		;b0c2   ; un bloque A veces, sumando el paso cada vez
	ld bc,00008h		;b0c5
	add ix,bc		;b0c8
	pop bc			;b0ca
	djnz dibuja_formas		;b0cb
	push ix		;b0cd   ; detras de la lista van los sprites
	ld ix,0eec5h		;b0cf
	ld b,(ix-001h)		;b0d3   ; cuantos bloques llevan color
dibuja_colores:		; la misma lista otra vez, ahora la tabla de colores
	push bc			;b0d6
	ld h,(ix+000h)		;b0d7
	ld l,(ix+001h)		;b0da
	ld b,000h		;b0dd
	ld c,(hl)			;b0df
	inc hl			;b0e0
	ld a,(hl)			;b0e1
	ld (0eec1h),a		;b0e2   ; bloque_filas: filas del bloque
	ld a,(ix+002h)		;b0e5
	ld l,(ix+003h)		;b0e8
	add a,020h		;b0eb   ; de formas a colores: 0x2000 mas arriba
	ld h,a			;b0ed
	ld d,(ix+004h)		;b0ee   ; paso entre repeticiones
	ld e,(ix+005h)		;b0f1
	ld a,(ix+006h)		;b0f4
	call colorea_repetido		;b0f7   ; el color de un bloque, A veces
	ld bc,00008h		;b0fa
	add ix,bc		;b0fd
	pop bc			;b0ff
	djnz dibuja_colores		;b100
	pop ix		;b102
	ld a,(04022h)		;b104   ; en las pantallas de texto no hay sprites
	dec a			;b107
	ret z			;b108   ; si la pantalla que se pinta es de texto
	ld h,(ix+000h)		;b109   ; los 16 bytes de atributos de la sala
	ld l,(ix+001h)		;b10c
	ld de,01b20h		;b10f   ; sprite 8 en adelante
	ld b,004h		;b112   ; cuatro grupos de cuatro
pon_atributos:
	push bc			;b114
	push hl			;b115
	push de			;b116
	ld bc,00004h		;b117
	call 0005ch		;b11a   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;b11d
	pop hl			;b11e
	ex de,hl			;b11f
	ld bc,00010h		;b120   ; 16 bytes: van a los sprites 8, 12, 16 y 20
	add hl,bc			;b123
	ex de,hl			;b124
	ld bc,00004h		;b125
	add hl,bc			;b128
	pop bc			;b129
	djnz pon_atributos		;b12a
	ld de,03800h		;b12c   ; tabla de dibujos de sprite
	ld a,(ix+002h)		;b12f   ; cuantos trozos de dibujos trae la sala
	ld bc,00003h		;b132
	add ix,bc		;b135
	ld b,a			;b137
carga_sprites:		; uno detras de otro
	push bc			;b138
	push de			;b139
	ld h,(ix+000h)		;b13a
	ld l,(ix+001h)		;b13d
	ld c,(ix+002h)		;b140   ; largo del trozo
	ld b,(ix+003h)		;b143
	push bc			;b146
	call 0005ch		;b147   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;b14a
	pop hl			;b14b
	add hl,bc			;b14c   ; el siguiente, a continuacion
	ex de,hl			;b14d
	ld bc,00004h		;b14e
	add ix,bc		;b151
	pop bc			;b153
	djnz carga_sprites		;b154
	ld h,(ix+000h)		;b156   ; los enemigos de la sala
	ld l,(ix+001h)		;b159
	ld de,04dc0h		;b15c   ; -> DATA_zona_enemigos | a su sitio de trabajo
	ld b,000h		;b15f
	ld c,(ix+002h)		;b161
	ldir		;b164
	ld b,004h		;b166
	ld c,0b8h		;b168   ; salas 4 y 0x10: cuatro sprites transparentes a la altura del agua, que esconden la burbuja hasta que sale
	ld hl,01b04h		;b16a   ; atributos del sprite 1 (y)
	ld a,(0eec2h)		;b16d   ; num_sala: sala actual
	cp 004h		;b170
	jr z,esconde_sprites		;b172
	cp 010h		;b174
	jr z,esconde_sprites		;b176
	ld c,0d1h		;b178   ; en las demas, fuera de la pantalla
esconde_sprites:
	ld a,c			;b17a
	ld de,00004h		;b17b
	add hl,de			;b17e
	call 0004dh		;b17f   ; BIOS WRTVRM - Writes data in VRAM
	djnz esconde_sprites		;b182
	call coloca_enemigos		;b184   ; de la lista de la sala a la tabla de sprites
	ld b,004h		;b187
	ld hl,01b07h		;b189   ; atributos del sprite 1 (color)
apaga_color_sprites:		; los sprites 2 a 5, transparentes: con cuatro en la misma linea, el VDP no pinta los siguientes
	ld a,000h		;b18c
	ld de,00004h		;b18e
	add hl,de			;b191
	call 0004dh		;b192   ; BIOS WRTVRM - Writes data in VRAM
	djnz apaga_color_sprites		;b195
	ret			;b197
pinta_repetido:		; un bloque A veces, sumando el paso cada vez
	push af			;b198
	push hl			;b199
	push bc			;b19a
	push de			;b19b
	ld a,(0eec1h)		;b19c   ; bloque_filas: filas del bloque
	call pinta_filas_2		;b19f   ; como pinta_filas: A filas de BC bytes
	pop de			;b1a2
	ld h,(ix+004h)		;b1a3   ; paso en la VRAM
	ld l,(ix+005h)		;b1a6
	add hl,de			;b1a9
	ex de,hl			;b1aa
	pop bc			;b1ab
	pop hl			;b1ac
	pop af			;b1ad
	dec a			;b1ae
	jr nz,pinta_repetido		;b1af
	ret			;b1b1
pinta_filas_2:		; como pinta_filas: A filas de BC bytes
	ex af,af'			;b1b2
	push hl			;b1b3
	push bc			;b1b4
	push de			;b1b5
	call 0005ch		;b1b6   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;b1b9
	inc d			;b1ba   ; fila siguiente
	pop bc			;b1bb
	pop hl			;b1bc
	add hl,bc			;b1bd
	ex af,af'			;b1be
	dec a			;b1bf
	jr nz,pinta_filas_2		;b1c0
	ret			;b1c2
colorea_repetido:		; el color de un bloque, A veces
	push af			;b1c3
	push hl			;b1c4
	push de			;b1c5
	ld a,(0eec1h)		;b1c6   ; bloque_filas: filas del bloque
	push bc			;b1c9
	call colorea_filas		;b1ca   ; todas las casillas del bloque con el mismo color
	pop bc			;b1cd
	pop de			;b1ce
	pop hl			;b1cf
	add hl,de			;b1d0
	pop af			;b1d1
	dec a			;b1d2
	jr nz,colorea_repetido		;b1d3
	ret			;b1d5
colorea_filas:		; todas las casillas del bloque con el mismo color
	ex af,af'			;b1d6
	push hl			;b1d7
	ld a,(ix+007h)		;b1d8   ; el color
	push bc			;b1db
	call 00056h		;b1dc   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;b1df
	pop hl			;b1e0
	inc h			;b1e1   ; fila siguiente
	ex af,af'			;b1e2
	dec a			;b1e3
	jr nz,colorea_filas		;b1e4
	ret			;b1e6
espada_da:		; esta la punta de la espada encima del enemigo
	ld a,(0eec2h)		;b1e7   ; num_sala: sala actual
	cp 00dh		;b1ea   ; en la sala 0x0D no se mira
	ret z			;b1ec   ; y espada_acierta se queda como estaba de la sala anterior
	cp 014h		;b1ed   ; ni en la 0x14
	ret z			;b1ef
	xor a			;b1f0
	ld (0ee64h),a		;b1f1   ; espada_acierta: 1 = la espada toca al enemigo
	call 0004ah		;b1f4   ; BIOS RDVRM - Reads the content of VRAM
	ld b,a			;b1f7   ; B = y del enemigo
	inc hl			;b1f8
	call 0004ah		;b1f9   ; BIOS RDVRM - Reads the content of VRAM
	ld c,a			;b1fc   ; C = x del enemigo
	ld hl,01b2ch		;b1fd   ; sprite 11, la espada
	call 0004ah		;b200   ; BIOS RDVRM - Reads the content of VRAM
	sub 00ah		;b203   ; desde 10 puntos por encima
	cp b			;b205
	ret p			;b206
	add a,01ah		;b207   ; hasta 16 por debajo: lo que anda por el mismo suelo queda 32 mas abajo y no lo alcanza
	cp b			;b209
	ret m			;b20a
	ld hl,01b2dh		;b20b   ; atributos del sprite 11 (x)
	call 0004ah		;b20e   ; BIOS RDVRM - Reads the content of VRAM
	ld d,a			;b211   ; D = x de la espada
	ld a,(0ee43h)		;b212   ; mira_izq: 1 = mira a la izquierda
	dec a			;b215
	jr z,espada_da_izq		;b216   ; si mira a la izquierda
	ld a,d			;b218
	add a,00eh		;b219   ; mirando a la derecha: de 14 por delante
	cp c			;b21b
	ret m			;b21c
	sub 014h		;b21d   ; a 6 por detras
	cp c			;b21f
	ret p			;b220
	jr espada_acierta_si		;b221
espada_da_izq:
	ld a,d			;b223
	cp c			;b224
	ret m			;b225
	sub 014h		;b226   ; mirando a la izquierda: hasta 20 por delante
	cp c			;b228
	ret p			;b229
espada_acierta_si:
	ld a,001h		;b22a
	ld (0ee64h),a		;b22c   ; espada_acierta: 1 = la espada toca al enemigo
	ret			;b22f
coloca_enemigos:		; de la lista de la sala a la tabla de sprites
	ld ix,04dc1h		;b230   ; primer enemigo
	ld a,(ix-001h)		;b234   ; cuantos hay
	ld hl,01b30h		;b237   ; sprite 12
	ld de,00004h		;b23a
coloca_enemigo:
	push af			;b23d
	push hl			;b23e
	call 0004ah		;b23f   ; BIOS RDVRM - Reads the content of VRAM
	ld c,(ix+00bh)		;b242   ; de cuantos sprites es: 1, 2 o 4
	push bc			;b245
	call pon_y_enemigo		;b246   ; la y a todos
	pop bc			;b249
	pop hl			;b24a
	inc hl			;b24b
	call 0004ah		;b24c   ; BIOS RDVRM - Reads the content of VRAM
	push bc			;b24f
	push hl			;b250
	call pon_x_enemigo		;b251   ; la x
	pop hl			;b254
	pop bc			;b255
	inc hl			;b256
	inc hl			;b257
	call 0004ah		;b258   ; BIOS RDVRM - Reads the content of VRAM
	push hl			;b25b
	call pon_color_enemigo		;b25c   ; el color, el mismo en todos
	pop hl			;b25f
	ld bc,0000dh		;b260   ; 13 bytes por enemigo
	add hl,bc			;b263
	add ix,bc		;b264
	pop af			;b266
	dec a			;b267
	jr nz,coloca_enemigo		;b268
	ret			;b26a
pon_color_enemigo:
	ld de,00004h		;b26b
	ld b,c			;b26e
pon_color_bucle:
	call 0004dh		;b26f   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;b272
	djnz pon_color_bucle		;b273
	ret			;b275
pon_y_enemigo:		; A = y; C = sprites: dos a la misma altura y dos 16 mas abajo
	call 0004dh		;b276   ; BIOS WRTVRM - Writes data in VRAM
	dec c			;b279
	ret z			;b27a   ; de un sprite
	add hl,de			;b27b
	call 0004dh		;b27c   ; BIOS WRTVRM - Writes data in VRAM
	dec c			;b27f
	ret z			;b280   ; de dos
	add a,010h		;b281
	add hl,de			;b283
	call 0004dh		;b284   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;b287
	jp 0004dh		;b288   ; BIOS WRTVRM - Writes data in VRAM
pon_x_enemigo:		; A = x; C = sprites: en damero, 16 puntos entre columnas
	call 0004dh		;b28b   ; BIOS WRTVRM - Writes data in VRAM
	dec c			;b28e
	ret z			;b28f
	add hl,de			;b290
	add a,010h		;b291
	call 0004dh		;b293   ; BIOS WRTVRM - Writes data in VRAM
	dec c			;b296
	ret z			;b297
	add hl,de			;b298
	sub 010h		;b299
	call 0004dh		;b29b   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;b29e
	add a,010h		;b29f
	jp 0004dh		;b2a1   ; BIOS WRTVRM - Writes data in VRAM
sonido_salto:		; carga el tono del salto
	ld a,(0eec2h)		;b2a4   ; num_sala: sala actual
	cp 01ch		;b2a7   ; con musica no hay efectos
	ret z			;b2a9
	cp 01dh		;b2aa
	ret z			;b2ac
	ld hl,0b348h		;b2ad   ; -> DATA_psg_salto | doce valores: registros 2 a 13
	ld a,002h		;b2b0
sonido_salto_bucle:
	ld e,(hl)			;b2b2
	call 00093h		;b2b3   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;b2b6
	inc a			;b2b7
	cp 00eh		;b2b8
	jr nz,sonido_salto_bucle		;b2ba
	ret			;b2bc
tono_salto:		; sube o baja 3 el periodo en cada paso del salto
	ld a,(0eec2h)		;b2bd   ; num_sala: sala actual
	cp 01ch		;b2c0
	ret z			;b2c2
	cp 01dh		;b2c3
	ret z			;b2c5
	ld a,007h		;b2c6
	call 00096h		;b2c8   ; BIOS RDPSG - Reads value from PSG-register
	or 012h		;b2cb   ; calla el canal B
	ld e,a			;b2cd
	ld a,007h		;b2ce
	call 00093h		;b2d0   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,002h		;b2d3   ; lee el periodo del canal B
	call 00096h		;b2d5   ; BIOS RDPSG - Reads value from PSG-register
	ld a,l			;b2d8   ; FALLO: el BIOS devuelve el dato en A y habia que guardarlo en L (ld l,a). L es aun la parte baja de salto_tabla
	ld a,003h		;b2d9
	call 00096h		;b2db   ; BIOS RDPSG - Reads value from PSG-register
	ld h,a			;b2de
	ld c,003h		;b2df
	ld b,000h		;b2e1
	ld a,(0ee54h)		;b2e3   ; tono_grave: 1 = bajando: el tono se hace grave
	dec a			;b2e6   ; cayendo
	jr z,tono_b_grave		;b2e7   ; si bajando: el tono se hace grave
	sbc hl,bc		;b2e9   ; subiendo: mas agudo
	jr tono_b_pon		;b2eb
tono_b_grave:
	add hl,bc			;b2ed
tono_b_pon:
	ld a,002h		;b2ee
	ld e,l			;b2f0
	call 00093h		;b2f1   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,003h		;b2f4
	ld e,h			;b2f6
	call 00093h		;b2f7   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,007h		;b2fa
	call 00096h		;b2fc   ; BIOS RDPSG - Reads value from PSG-register
	and 0fdh		;b2ff
	ld e,a			;b301
	ld a,007h		;b302
	call 00093h		;b304   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,007h		;b307
	call 00096h		;b309   ; BIOS RDPSG - Reads value from PSG-register
	or 004h		;b30c   ; ahora el canal C
	ld e,a			;b30e
	ld a,007h		;b30f
	call 00093h		;b311   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,004h		;b314
	call 00096h		;b316   ; BIOS RDPSG - Reads value from PSG-register
	ld l,a			;b319
	ld a,005h		;b31a
	call 00096h		;b31c   ; BIOS RDPSG - Reads value from PSG-register
	ld h,a			;b31f
	ld c,003h		;b320
	ld b,000h		;b322
	ld a,(0ee54h)		;b324   ; tono_grave: 1 = bajando: el tono se hace grave
	dec a			;b327
	jr z,tono_c_grave		;b328   ; si bajando: el tono se hace grave
	sbc hl,bc		;b32a
	jr tono_c_pon		;b32c
tono_c_grave:
	add hl,bc			;b32e
tono_c_pon:
	ld a,004h		;b32f
	ld e,l			;b331
	call 00093h		;b332   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,005h		;b335
	ld e,h			;b337
	call 00093h		;b338   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,007h		;b33b
	call 00096h		;b33d   ; BIOS RDPSG - Reads value from PSG-register
	and 0fbh		;b340
	ld e,a			;b342
	ld a,007h		;b343
	jp 00093h		;b345   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; DATOS psg_salto: Registros 2 a 13 del PSG al empezar un salto o una caida
;   0xb348..0xb354  (12 bytes)
DATA_psg_salto:
	defb 032h,001h,0fah,000h,000h,0f9h,000h,010h,010h,01eh,001h,008h	; b348  2...........

; ======================================================================
; CODIGO 0xb354..0xb450  (252 bytes)
; ======================================================================


coge_objeto:		; toca el objeto de este mundo?
	ld a,(0eec2h)		;b354   ; num_sala: sala actual
	cp 001h		;b357   ; mundo 1: el fuego
	jr z,objeto_fuego		;b359
	cp 008h		;b35b   ; mundo 2: el espejo
	jr z,objeto_espejo		;b35d
	cp 00eh		;b35f   ; mundo 3: el elixir
	jr z,objeto_elixir		;b361
	cp 015h		;b363   ; mundo 4: la voz
	jr z,objeto_voz		;b365
	ret			;b367
objeto_fuego:
	ld a,0f1h		;b368   ; el color con que esta pintado
	ld b,a			;b36a
	ld hl,04005h		;b36b   ; su ficha: 0 = no lo tiene
	ld iy,07e79h		;b36e   ; el byte de color del objeto en la descripcion de la sala 1
	jr objeto_tocado		;b372
objeto_espejo:
	ld a,070h		;b374
	ld b,a			;b376
	ld hl,04006h		;b377   ; ficha_espejo: objeto del mundo 2: 0 sin coger, 1 cogido, 2 usado
	ld iy,08badh		;b37a   ; color del espejo en la sala 8
	jr objeto_tocado		;b37e
objeto_elixir:
	ld a,0f1h		;b380
	ld b,a			;b382
	ld hl,04007h		;b383   ; ficha_elixir: objeto del mundo 3: 0 sin coger, 1 cogido, 2 usado
	ld iy,090b5h		;b386   ; color del elixir en la sala 0x0E
	jr objeto_tocado		;b38a
objeto_voz:
	ld a,061h		;b38c
	ld b,a			;b38e
	ld hl,04008h		;b38f   ; ficha_voz: objeto del mundo 4: 0 sin coger, 1 cogido, 2 usado
	ld iy,09651h		;b392   ; color del objeto de la sala 0x15
	jr objeto_tocado		;b396
objeto_tocado:		; se reconoce por el color que hay bajo el personaje
	ld a,(0ee6dh)		;b398   ; color_pisado: color de la ultima casilla que se ha mirado
	cp b			;b39b   ; lo ultimo que piso
	jr z,objeto_cogido		;b39c
	ld a,(0ee6eh)		;b39e   ; color_lado: color de la ultima casilla que se ha mirado de lado
	cp b			;b3a1   ; o lo ultimo que toco de lado
	ret nz			;b3a2
objeto_cogido:
	ld a,(hl)			;b3a3
	cp 000h		;b3a4   ; ya lo tenia
	ret nz			;b3a6
	inc (hl)			;b3a7   ; lo tiene
	xor a			;b3a8
	ld (iy+000h),a		;b3a9   ; se borra de la sala: color 0
	inc a			;b3ac
	ld (04022h),a		;b3ad   ; pantalla de texto
	call salto_destello		;b3b0   ; destello
	ld a,01fh		;b3b3   ; la sala 31 es el marco de los mensajes
	call carga_sala_a		;b3b5   ; A = numero de sala
	call ensena_mensaje		;b3b8   ; sin sprites, el texto, y espera una tecla
	call carga_sala		;b3bb   ; y vuelve a pintar la sala, ya sin el objeto
	xor a			;b3be
	ld (04022h),a		;b3bf   ; sin_sprites: 1 = la pantalla que se pinta es de texto
ensena_sprites:		; quita el 0xD0 que los apagaba
	ld hl,01b00h		;b3c2   ; atributos del sprite 0 (y)
	ld a,0d1h		;b3c5
	jp 0004dh		;b3c7   ; BIOS WRTVRM - Writes data in VRAM
ensena_mensaje:		; sin sprites, el texto, y espera una tecla
	ld hl,01b00h		;b3ca   ; atributos del sprite 0 (y)
	ld a,0d0h		;b3cd
	call 0004dh		;b3cf   ; BIOS WRTVRM - Writes data in VRAM
	call salto_mensaje		;b3d2   ; mensaje_de_sala
	call 00156h		;b3d5   ; BIOS KILBUF - Clears keyboard buffer
	jp 0009fh		;b3d8   ; BIOS CHGET - One character input (waiting)
repone_objetos:		; al empezar partida, los cuatro en su sitio
	ld b,004h		;b3db
	ld hl,04005h		;b3dd   ; ficha_fuego: objeto del mundo 1: 0 sin coger, 1 cogido, 2 usado
borra_fichas:
	ld (hl),000h		;b3e0
	inc hl			;b3e2
	djnz borra_fichas		;b3e3
	ld hl,07e79h		;b3e5   ; y con su color
	ld (hl),0f1h		;b3e8
	ld hl,08badh		;b3ea
	ld (hl),070h		;b3ed
	ld hl,090b5h		;b3ef
	ld (hl),0f1h		;b3f2
	ld hl,09651h		;b3f4
	ld (hl),061h		;b3f7
	ret			;b3f9
final_telefono:		; sala 0x1E: suena el telefono junto a la cama
	ld hl,02640h		;b3fa   ; color de las tres filas del RING
	ld a,061h		;b3fd
	ld b,003h		;b3ff
final_color:
	push bc			;b401
	ld bc,00018h		;b402
	push hl			;b405
	push af			;b406
	call 00056h		;b407   ; BIOS FILVRM - Fills VRAM with value
	pop af			;b40a
	sub 020h		;b40b   ; cada fila, de otro color
	pop hl			;b40d
	inc h			;b40e
	pop bc			;b40f
	djnz final_color		;b410
	ld b,004h		;b412   ; cuatro timbrazos
final_timbrazo:
	push bc			;b414
	ld b,003h		;b415   ; tres letreros en escalera
	ld de,00840h		;b417   ; de abajo arriba
final_ring:
	push bc			;b41a
	ld hl,0b470h		;b41b   ; -> DATA_dib_ring | RING, en 3 casillas
	ld bc,00018h		;b41e
	call borra_ring		;b421   ; borra el de debajo
	push de			;b424
	call 0005ch		;b425   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call timbre		;b428   ; suena
	pop de			;b42b
	dec d			;b42c   ; una fila mas arriba
	pop bc			;b42d
	djnz final_ring		;b42e
	ld bc,00018h		;b430
	call borra_ring		;b433   ; borra el ultimo
	ld b,011h		;b436   ; pausa entre timbrazos
	call espera_cuadros		;b438   ; B cuadros
	pop bc			;b43b
	djnz final_timbrazo		;b43c
	call arranca_musica		;b43e   ; y empieza la musica
	ld hl,078eah		;b441   ; -> DATA_ojos_abiertos | Johny abre los ojos
	ld de,00a70h		;b444
	ld b,000h		;b447
	ld c,(hl)			;b449
	inc hl			;b44a
	ld a,(hl)			;b44b
	inc hl			;b44c
	jp pinta_filas_2		;b44d   ; como pinta_filas: A filas de BC bytes

; ----------------------------------------------------------------------
; DATOS ret_suelto: Un ret detras de un jp: no se llega
;   0xb450..0xb451  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; b450

; ======================================================================
; CODIGO 0xb451..0xb470  (31 bytes)
; ======================================================================


borra_ring:
	push de			;b451
	push hl			;b452
	push bc			;b453
	ld a,000h		;b454
	inc d			;b456   ; la fila de abajo
	ex de,hl			;b457
	call 00056h		;b458   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;b45b
	pop hl			;b45c
	pop de			;b45d
	ret			;b45e
timbre:		; cinco pitidos y una pausa
	ld b,005h		;b45f
L_B461:
	push bc			;b461
	call 000c0h		;b462   ; BIOS BEEP - Generates beep | el pitido del BIOS
	halt			;b465
	halt			;b466
	pop bc			;b467
	djnz L_B461		;b468
	ld b,001h		;b46a
espera_cuadros:		; B cuadros
	halt			;b46c
	djnz espera_cuadros		;b46d
	ret			;b46f

; ----------------------------------------------------------------------
; DATOS dib_ring: El letrero RING: tres casillas
;   0xb470..0xb488  (24 bytes)
DATA_dib_ring:
	defb 000h,071h,049h,049h,071h,051h,049h,049h	; b470  .qIIqQII
	defb 000h,022h,032h,02ah,02ah,026h,022h,022h	; b478  ."2**&""
	defb 000h,038h,044h,040h,05ch,044h,044h,038h	; b480  .8D@\DD8

; ======================================================================
; CODIGO 0xb488..0xb524  (156 bytes)
; ======================================================================


sube_burbuja:		; salas 4 y 0x10: una burbuja sale del agua cada 40 pasadas
	ld a,(0eec2h)		;b488   ; num_sala: sala actual
	cp 004h		;b48b
	jr z,L_B492		;b48d
	cp 010h		;b48f
	ret nz			;b491
L_B492:
	ld hl,0b525h		;b492   ; 1 = subiendo
	ld a,(hl)			;b495
	dec a			;b496
	jr z,burbuja_parpadea		;b497
	dec hl			;b499
	inc (hl)			;b49a   ; espera
	ld a,(hl)			;b49b
	cp 028h		;b49c   ; 40 pasadas
	ret nz			;b49e
	ld (hl),000h		;b49f
	inc hl			;b4a1
	ld (hl),001h		;b4a2   ; y se suelta
	call burbuja_nueva		;b4a4   ; sus cuatro bytes de atributos
burbuja_parpadea:		; cada tres pasadas cambia de dibujo
	ld hl,0b524h		;b4a7   ; -> DATA_variables_burbuja | burbuja_cuenta: pasadas de la burbuja
	inc (hl)			;b4aa
	ld a,(hl)			;b4ab
	cp 003h		;b4ac
	jr nz,burbuja_sube		;b4ae
	ld (hl),000h		;b4b0
	ld hl,01b52h		;b4b2   ; dibujo del sprite 20
	call 0004ah		;b4b5   ; BIOS RDVRM - Reads the content of VRAM
	ld b,a			;b4b8
	ld a,(0eec2h)		;b4b9   ; num_sala: sala actual
	cp 004h		;b4bc
	jr z,burbuja_dibujo_4		;b4be
	ld a,b			;b4c0
	cp 0d8h		;b4c1   ; sala 0x10: entre 0xCC y 0xD8
	jr nz,burbuja_otro_dibujo		;b4c3
	ld a,0cch		;b4c5
	jr burbuja_pon_dibujo		;b4c7
burbuja_dibujo_4:
	ld a,b			;b4c9
	cp 098h		;b4ca   ; sala 4: entre 0x8C y 0x98
	jr nz,burbuja_otro_dibujo		;b4cc
	ld a,08ch		;b4ce
	jr burbuja_pon_dibujo		;b4d0
burbuja_otro_dibujo:
	add a,004h		;b4d2
burbuja_pon_dibujo:
	call 0004dh		;b4d4   ; BIOS WRTVRM - Writes data in VRAM
burbuja_sube:		; sale por debajo de la pantalla, 0xD1, y sube
	ld hl,01b50h		;b4d7   ; atributos del sprite 20 (y)
	call 0004ah		;b4da   ; BIOS RDVRM - Reads the content of VRAM
	dec a			;b4dd   ; un punto hacia arriba
	cp 03ch		;b4de   ; arriba del todo
	jr nz,burbuja_choca		;b4e0
	xor a			;b4e2   ; a esperar otra vez
	ld (0b525h),a		;b4e3   ; burbuja_sube: 1 = la burbuja va subiendo
	ld a,0d1h		;b4e6   ; fuera de la pantalla
burbuja_choca:		; compara con el personaje
	call 0004dh		;b4e8   ; BIOS WRTVRM - Writes data in VRAM
	ld b,a			;b4eb   ; B = su y
	inc hl			;b4ec
	call 0004ah		;b4ed   ; BIOS RDVRM - Reads the content of VRAM
	ld c,a			;b4f0   ; C = su x
	ld a,(0ee45h)		;b4f1   ; pers_x: x del personaje
	ld d,000h		;b4f4
	ld h,d			;b4f6
	ld l,a			;b4f7
	ld e,014h		;b4f8
	sbc hl,de		;b4fa
	ret m			;b4fc
	add a,010h		;b4fd
	ld h,d			;b4ff
	ld l,a			;b500
	ld e,c			;b501
	sbc hl,de		;b502
	ret m			;b504
	sub 020h		;b505
	ld h,d			;b507
	ld l,a			;b508
	sbc hl,de		;b509
	ret p			;b50b
	ld a,(0ee46h)		;b50c   ; pers_y: y del personaje
	add a,024h		;b50f
	ld h,d			;b511
	ld l,a			;b512
	ld e,b			;b513
	sbc hl,de		;b514
	ret m			;b516
	sub 034h		;b517
	ld h,d			;b519
	ld l,a			;b51a
	sbc hl,de		;b51b
	ret p			;b51d
	ld a,001h		;b51e   ; lo ha tocado
	ld (0ee5dh),a		;b520   ; muerto: 1 = lo ha matado algo
	ret			;b523

; ----------------------------------------------------------------------
; DATOS variables_burbuja: Pasadas de espera de la burbuja, y si va subiendo
;   0xb524..0xb526  (2 bytes)
DATA_variables_burbuja:
	defb 000h,000h	; b524

; ======================================================================
; CODIGO 0xb526..0xb53c  (22 bytes)
; ======================================================================


burbuja_nueva:		; sus cuatro bytes de atributos
	ld hl,0b53ch		;b526   ; -> DATA_burbuja_sala_4 | los de la sala 4
	ld a,(0eec2h)		;b529   ; num_sala: sala actual
	cp 004h		;b52c
	jr z,burbuja_pon		;b52e
	ld hl,0b540h		;b530   ; -> DATA_burbuja_sala_10 | los de la sala 0x10
burbuja_pon:
	ld de,01b50h		;b533   ; sprite 20
	ld bc,00004h		;b536
	jp 0005ch		;b539   ; BIOS LDIRVM - Block transfers to VRAM from memory

; ----------------------------------------------------------------------
; DATOS burbuja_sala_4: Atributos con que sale la burbuja de la sala 4: y, x,
;   dibujo, color
;   0xb53c..0xb540  (4 bytes)
DATA_burbuja_sala_4:
	defb 0d1h,0b8h,08ch,007h	; b53c

; ----------------------------------------------------------------------
; DATOS burbuja_sala_10: Los de la sala 0x10, y doce ceros
;   0xb540..0xb550  (16 bytes)
DATA_burbuja_sala_10:
	defb 0d1h,050h,0cch,007h	; b540
	defb 000h,000h,000h,000h	; b544
	defb 000h,000h,000h,000h	; b548
	defb 000h,000h,000h,000h	; b54c

; ======================================================================
; CODIGO 0xb550..0xbfc4  (2676 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== La partida =====
; ----------------------------------------------------------------------
empieza:		; desde el cargador: menu, y partida o demostracion
	ld a,001h		;b550
	ld (0eec2h),a		;b552   ; se empieza en la sala 1
	ld (0ee83h),a		;b555   ; colisiones puestas
	ld (0ee7ch),a		;b558   ; sala recien estrenada
	ld a,00ah		;b55b   ; diez vidas
	ld (0ee84h),a		;b55d   ; vidas: vidas que quedan
	call salto_titulo		;b560   ; titulo
	xor a			;b563
	ld (0ee44h),a		;b564   ; se empieza de caballero
	ld (04022h),a		;b567   ; sin_sprites: 1 = la pantalla que se pinta es de texto
	ld (0400ah),a		;b56a   ; musica_puesta: 1 = la musica ya esta sonando
	call salto_repone_objetos		;b56d   ; los cuatro objetos, a su sitio
	ld a,(0ee42h)		;b570   ; mando: 0 cursores, 1 joystick, 3 demostracion
	cp 003h		;b573   ; nadie eligio mando
	jp z,demostracion		;b575   ; 40 pasadas de cada sala
	ld a,0c9h		;b578   ; un ret en H.TIMI: quita la musica
	ld (0fd9fh),a		;b57a
	call 00090h		;b57d   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | y calla el PSG
entra_en_sala:		; bucle de salas: se vuelve aqui al cambiar de sala y al morir
	ld a,007h		;b580   ; resto de una prueba: lee la fila 7
	call 00141h		;b582   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 3,a		;b585   ; el tabulador, y no hace nada con el
	nop			;b587   ; donde iba el salto quedan tres nop
	nop			;b588
	nop			;b589
	call 00069h		;b58a   ; BIOS CLRSPR - Initialises all sprites
	ld hl,01b00h		;b58d   ; atributos del sprite 0 (y)
	ld a,0d0h		;b590   ; sprites apagados mientras se dibuja
	call 0004dh		;b592   ; BIOS WRTVRM - Writes data in VRAM
	ld a,00ah		;b595   ; altura de la cabeza en las salas normales
	ld (0400bh),a		;b597   ; alto_cabeza: distancia de la y a la cabeza: 0x0A, o 3
	ld a,031h		;b59a   ; altura de los pies en las salas normales
	ld (04004h),a		;b59c   ; alto_pies: distancia de la y del caballero a sus pies: 0x31, o 0x30
	call salto_carga_sala		;b59f   ; carga_sala
	call carga_salidas		;b5a2   ; salidas y animacion de la sala
	ld a,(0eec2h)		;b5a5   ; num_sala: sala actual
	push af			;b5a8
	call ajusta_alturas		;b5a9   ; ajusta cabeza y pies en algunas salas
	pop af			;b5ac
	push af			;b5ad
	cp 014h		;b5ae
	call z,salto_prepara_muro		;b5b0   ; el muro de la sala 0x14
	pop af			;b5b3
	push af			;b5b4
	cp 01eh		;b5b5
	jp z,sala_final		;b5b7   ; el final
	pop af			;b5ba
	cp 01ch		;b5bb   ; de la sala 0x1C en adelante hay musica
	jp m,sala_sin_musica		;b5bd
	call musica_si_hace_falta		;b5c0   ; solo la arranca si no sonaba ya
	jr prepara_sala		;b5c3
sala_sin_musica:
	ld a,0c9h		;b5c5   ; un ret en H.TIMI
	ld (0fd9fh),a		;b5c7
	call 00090h		;b5ca   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	xor a			;b5cd
	ld (0400ah),a		;b5ce   ; musica_puesta: 1 = la musica ya esta sonando
prepara_sala:
	xor a			;b5d1   ; sin enemigos en marcha, sin escalera, sin espada
	ld (04020h),a		;b5d2   ; paso_1: el primer enemigo de paso va cruzando
	ld (04021h),a		;b5d5   ; paso_2: el segundo enemigo de paso va cruzando
	ld (0ee85h),a		;b5d8   ; en_escalera: 1 = va por la escalera
	ld (0ee63h),a		;b5db   ; espada: 0 guardada, 1 saliendo, 2 fuera, 3 volviendo
	ld (0ee61h),a		;b5de   ; boton: 0xFF = boton apretado
	ld (0ee98h),a		;b5e1   ; dragon_fase: 0 espera; 1 a 5, llamaradas
	ld (0ee99h),a		;b5e4   ; dragon_cuenta: pasadas del dragon
	ld (0ee60h),a		;b5e7   ; vaiven: 1 = los cuadros del enemigo van hacia atras
	ld a,(0ee7ch)		;b5ea   ; sala_nueva: 1 = entra en la sala por primera vez
	cp 000h		;b5ed   ; se vuelve tras morir
	jp z,reanuda_sala		;b5ef   ; se reanuda como se entro
	call estrena_sala		;b5f2   ; el caballero, donde diga la sala
tras_la_sala:		; por que se ha salido del bucle
	ld a,006h		;b5f5   ; fila 6 del teclado
	call 00141h		;b5f7   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 5,a		;b5fa   ; F1
	ret z			;b5fc   ; al cargador: pantalla de carga y menu
	ld a,(0ee50h)		;b5fd   ; cambia: 1 = ha salido de la sala
	dec a			;b600   ; ha cambiado de sala
	jp z,entra_en_sala		;b601   ; bucle de salas: se vuelve aqui al cambiar de sala y al morir
	ld a,(0ee84h)		;b604   ; vidas: vidas que quedan
	cp 000h		;b607   ; sin vidas no hay letrero: vuelve al cargador
	ret z			;b609
	jp entra_en_sala		;b60a   ; bucle de salas: se vuelve aqui al cambiar de sala y al morir
estrena_sala:		; el caballero, donde diga la sala
	ld b,01ah		;b60d   ; 26 variables a cero
	call borra_variables		;b60f   ; B variables desde mira_izq
	ld hl,01b20h		;b612   ; la y que traen los atributos de la sala
	call 0004ah		;b615   ; BIOS RDVRM - Reads the content of VRAM
	ld (0ee46h),a		;b618   ; pers_y: y del personaje
	call pon_y_caballero		;b61b   ; cabeza arriba; torso y piernas, 16 y 32 puntos mas abajo
	inc hl			;b61e   ; su x
	call 0004ah		;b61f   ; BIOS RDVRM - Reads the content of VRAM
	ld (0ee45h),a		;b622   ; pers_x: x del personaje
	call pon_x_caballero		;b625   ; los tres sprites en la misma x
	inc hl			;b628   ; su dibujo
	call 0004ah		;b629   ; BIOS RDVRM - Reads the content of VRAM
	ld (0ee51h),a		;b62c   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;b62f   ; cabeza, torso y piernas: tres dibujos seguidos
	xor a			;b632   ; ya esta estrenada
	ld (0ee7ch),a		;b633   ; sala_nueva: 1 = entra en la sala por primera vez
	call guarda_estado		;b636   ; guarda el estado para cuando muera
pinta_personaje:		; caballero o rana, con sus dibujos cargados
	call prueba_suelo		;b639   ; hay suelo debajo?
	ld a,(0ee44h)		;b63c   ; es_rana: 1 = es rana
	dec a			;b63f
	jr nz,pinta_caballero		;b640   ; si no: es rana
	call pinta_rana		;b642   ; carga sus dibujos y sus cuatro sprites
	jr ensena_y_juega		;b645
pinta_caballero:
	ld hl,01b20h		;b647   ; atributos del sprite 8 (y)
	ld a,(0ee46h)		;b64a   ; pers_y: y del personaje
	call pon_y_caballero		;b64d   ; cabeza arriba; torso y piernas, 16 y 32 puntos mas abajo
	inc hl			;b650
	ld a,(0ee45h)		;b651   ; pers_x: x del personaje
	call pon_x_caballero		;b654   ; los tres sprites en la misma x
	inc hl			;b657
	ld a,(0ee51h)		;b658   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;b65b   ; cabeza, torso y piernas: tres dibujos seguidos
	ld hl,045e0h		;b65e   ; -> DATA_spr_caballero_izq | dibujos mirando a la izquierda
	ld a,(0ee43h)		;b661   ; mira_izq: 1 = mira a la izquierda
	dec a			;b664
	jr z,carga_caballero		;b665   ; si mira a la izquierda
	ld hl,04100h		;b667   ; -> DATA_spr_caballero_der | dibujos mirando a la derecha
carga_caballero:
	call carga_dibujos		;b66a   ; HL = los 31 sprites del caballero mirando a un lado
ensena_y_juega:
	call salto_ensena_sprites		;b66d   ; ensena_sprites

; ----------------------------------------------------------------------
; ===== El bucle de juego: una pasada =====
; ----------------------------------------------------------------------
bucle:		; mando, enemigos, peligros, objetos, salidas y movimiento
	ld a,008h		;b670   ; resto de otra prueba: lee la fila 8
	call 00141h		;b672   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 3,a		;b675   ; SUPR, y tampoco hace nada
	nop			;b677
	xor a			;b678
	ld (0ee50h),a		;b679   ; cambia: 1 = ha salido de la sala
	ld (0ee62h),a		;b67c   ; suelo_corre: 1 = corre el suelo, no el personaje
	ld (0ee5dh),a		;b67f   ; muerto: 1 = lo ha matado algo
	ld a,(07db8h)		;b682   ; suelo_hierba: pagina de la VRAM de la fila de hierba; 0 = el suelo no corre
	cp 000h		;b685   ; esta sala no tiene suelo que corra
	jr z,enemigos_y_peligros		;b687
	ld a,(0ee45h)		;b689   ; pers_x: x del personaje
	cp 078h		;b68c   ; la x del centro de la pantalla
	jr z,centro_clavado		;b68e
	push af			;b690
	ld a,(0ee43h)		;b691   ; mira_izq: 1 = mira a la izquierda
	dec a			;b694
	jr z,centro_izq		;b695   ; si mira a la izquierda
	pop af			;b697
	inc a			;b698   ; si llega a 0x77 andando a la derecha, se redondea
	cp 078h		;b699
	jr nz,enemigos_y_peligros		;b69b
	jr centro_clavado		;b69d
centro_izq:
	pop af			;b69f
	dec a			;b6a0   ; lo mismo desde el otro lado
	cp 078h		;b6a1
	jr nz,enemigos_y_peligros		;b6a3
centro_clavado:		; en el centro el personaje se queda quieto y corre el suelo
	ld (0ee45h),a		;b6a5   ; pers_x: x del personaje
	ld a,001h		;b6a8
	ld (0ee62h),a		;b6aa   ; suelo_corre: 1 = corre el suelo, no el personaje
enemigos_y_peligros:
	call lee_mando		;b6ad   ; que pide el mando
	call mueve_enemigos		;b6b0   ; enemigos de ida y vuelta
	call enemigos_de_paso		;b6b3   ; enemigos de las salas de suelo movil
	call enemigos_de_paso		;b6b6   ; dos veces: van al doble de paso
	call anima_fondo		;b6b9   ; plantas y luces animadas
	call salto_sube_burbuja		;b6bc   ; la burbuja
	call toca_agua		;b6bf   ; el agua
	ld a,(0eec2h)		;b6c2   ; num_sala: sala actual
	cp 012h		;b6c5
	call z,salto_dragon		;b6c7   ; dragon (sala 0x12)
	ld a,(0eec2h)		;b6ca   ; num_sala: sala actual
	cp 014h		;b6cd
	call z,salto_muro		;b6cf   ; mueve_muro (sala 0x14)
	jr mira_muerte		;b6d2
tecla_colisiones:		; el jr de antes la salta: una tecla quitaba las colisiones y otra las ponia
	call 00141h		;b6d4   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	ld b,001h		;b6d7   ; 1 = con colisiones
	bit 0,a		;b6d9   ; la primera tecla (su fila ya no se sabe: la carga la pisa el jr)
	jr z,L_B6E8		;b6db
	ld a,004h		;b6dd   ; fila 4
	call 00141h		;b6df   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	ld b,000h		;b6e2   ; 0 = sin colisiones
	bit 3,a		;b6e4   ; la N
	jr nz,mira_muerte		;b6e6   ; sin tecla, nada cambia
L_B6E8:
	ld a,b			;b6e8
	ld (0ee83h),a		;b6e9   ; colisiones: 1 = lo matan los enemigos y las trampas
mira_muerte:
	ld a,(0ee5dh)		;b6ec   ; muerto: 1 = lo ha matado algo
	dec a			;b6ef   ; lo ha tocado algo
	jr nz,sigue_vivo		;b6f0   ; si no: lo ha matado algo
	ld a,(0ee84h)		;b6f2   ; vidas: vidas que quedan
	dec a			;b6f5   ; una vida menos
	ld (0ee84h),a		;b6f6   ; vidas: vidas que quedan
	call salto_sonido_muerte		;b6f9   ; suena
	ld a,(0eec2h)		;b6fc   ; num_sala: sala actual
	cp 01ch		;b6ff
	call p,00090h		;b701   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | en las salas con musica, ademas, la calla
	ld a,001h		;b704
	ld (04022h),a		;b706   ; sin_sprites: 1 = la pantalla que se pinta es de texto
	ld a,01fh		;b709   ; el marco de los mensajes
	call salto_carga_sala_a		;b70b   ; carga la sala que venga en A
	xor a			;b70e
	ld (04022h),a		;b70f   ; sin_sprites: 1 = la pantalla que se pinta es de texto
	jp salto_pantalla_vidas		;b712   ; VIDAS: y las que quedan
sigue_vivo:
	call iguala_ritmo		;b715   ; espera para que el ritmo no cambie
	call toca_altar		;b718   ; toca el altar?
	call salto_coge_objeto		;b71b   ; toca el objeto?
	ld a,006h		;b71e
	call 00141h		;b720   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 5,a		;b723   ; F1 abandona la partida
	ret z			;b725
	ld a,(0ee55h)		;b726   ; cambia_mundo: 1 = un altar lo ha llevado a otro mundo
	dec a			;b729   ; acaba de pasar de mundo
	ret z			;b72a   ; si un altar lo ha llevado a otro mundo
	call mira_salidas		;b72b   ; se ha salido por un borde?
	ld a,(0ee50h)		;b72e   ; cambia: 1 = ha salido de la sala
	dec a			;b731
	ret z			;b732   ; si ha salido de la sala
	ld a,(0ee85h)		;b733   ; en_escalera: 1 = va por la escalera
	dec a			;b736   ; va por la escalera
	jr z,sigue_escalera		;b737   ; si va por la escalera
	ld a,(0eec2h)		;b739   ; num_sala: sala actual
	cp 018h		;b73c
	call z,salto_escalera		;b73e   ; escalera (salas 0x18 y 0x1A)
	cp 01ah		;b741
	call z,salto_escalera		;b743   ; escalera (salas 0x18 y 0x1A)
	ld a,(0ee85h)		;b746   ; en_escalera: 1 = va por la escalera
	dec a			;b749   ; ha subido a la escalera en esta pasada
	jp z,bucle		;b74a   ; mando, enemigos, peligros, objetos, salidas y movimiento
	call prueba_suelo		;b74d   ; en_el_aire = 1 si no hay nada bajo los pies
	ld a,(0ee5fh)		;b750   ; en_el_aire: 1 = no hay suelo bajo los pies
	dec a			;b753   ; no hay suelo
	call z,cae		;b754   ; cae
	ld a,(0ee44h)		;b757   ; es_rana: 1 = es rana
	dec a			;b75a   ; de rana, la espada no existe
	jp z,rana_se_mueve		;b75b   ; si es rana
	ld a,(0ee63h)		;b75e   ; espada: 0 guardada, 1 saliendo, 2 fuera, 3 volviendo
	dec a			;b761   ; sacando la espada
	jr z,espada_1		;b762
	dec a			;b764   ; con la espada fuera
	jr z,espada_2_y_3		;b765
	dec a			;b767   ; guardandola
	jr z,espada_2_y_3		;b768
	ld a,(0ee61h)		;b76a   ; boton: 0xFF = boton apretado
	cp 0ffh		;b76d   ; boton pulsado
	call z,saca_espada		;b76f   ; apunta hacia donde miraba y cambia de postura
	jr caballero_se_mueve		;b772
espada_1:
	call espada_sale		;b774   ; 0x30, 0x3C y 0x48
	jr caballero_se_mueve		;b777
espada_2_y_3:
	call espera_boton		;b779   ; con el boton apretado la espada sigue fuera
caballero_se_mueve:
	ld a,(0ee52h)		;b77c   ; anda_der: 1 = anda a la derecha
	dec a			;b77f
	call z,anda_derecha		;b780   ; a la derecha
	ld a,(0ee53h)		;b783   ; anda_izq: 1 = anda a la izquierda
	dec a			;b786
	call z,anda_izquierda		;b787   ; a la izquierda
	ld a,(0ee4fh)		;b78a   ; saltando: 1 = salta
	dec a			;b78d
	call z,salta		;b78e   ; salto
	jp bucle		;b791   ; mando, enemigos, peligros, objetos, salidas y movimiento
sigue_escalera:
	call salto_escalera		;b794   ; escalera (salas 0x18 y 0x1A)
	jp bucle		;b797   ; mando, enemigos, peligros, objetos, salidas y movimiento
rana_se_mueve:
	ld a,(0ee52h)		;b79a   ; anda_der: 1 = anda a la derecha
	dec a			;b79d
	call z,rana_derecha		;b79e   ; a la derecha
	ld a,(0ee53h)		;b7a1   ; anda_izq: 1 = anda a la izquierda
	dec a			;b7a4
	call z,rana_izquierda		;b7a5   ; a la izquierda
	ld a,(0ee4fh)		;b7a8   ; saltando: 1 = salta
	dec a			;b7ab
	call z,salta_rana		;b7ac   ; salto
	jp bucle		;b7af   ; mando, enemigos, peligros, objetos, salidas y movimiento
siguiente_sala:		; la demostracion pasa a la sala de al lado
	ld hl,0eec2h		;b7b2   ; num_sala: sala actual
	inc (hl)			;b7b5
	ld a,00ah		;b7b6
	ld (0ee84h),a		;b7b8   ; vidas: vidas que quedan
	ld a,001h		;b7bb
	ld (0ee7ch),a		;b7bd   ; sala_nueva: 1 = entra en la sala por primera vez
	ret			;b7c0
musica_si_hace_falta:		; solo la arranca si no sonaba ya
	ld a,(0400ah)		;b7c1   ; musica_puesta: 1 = la musica ya esta sonando
	dec a			;b7c4
	ret z			;b7c5   ; si la musica ya esta sonando
	ld a,001h		;b7c6
	ld (0400ah),a		;b7c8   ; musica_puesta: 1 = la musica ya esta sonando
	jp arranca_musica		;b7cb   ; pone las tres voces al principio y engancha musica_int
ajusta_alturas:		; A = sala. Donde se busca el techo y el suelo
	cp 007h		;b7ce   ; salas de techo bajo: la cabeza se mira mas arriba
	jr z,ajusta_cabeza		;b7d0
	cp 008h		;b7d2
	jr z,ajusta_cabeza		;b7d4
	cp 00dh		;b7d6
	jr z,ajusta_cabeza		;b7d8
	cp 00eh		;b7da
	jr z,ajusta_cabeza		;b7dc
	cp 017h		;b7de
	jr z,ajusta_cabeza		;b7e0
	cp 018h		;b7e2
	jr z,ajusta_cabeza		;b7e4
	cp 013h		;b7e6
	jr z,ajusta_pies		;b7e8
	cp 014h		;b7ea
	ret nz			;b7ec
ajusta_pies:
	ld a,030h		;b7ed   ; en las salas 0x13 y 0x14 los pies van un punto mas arriba
	ld (04004h),a		;b7ef   ; alto_pies: distancia de la y del caballero a sus pies: 0x31, o 0x30
ajusta_cabeza:
	ld a,003h		;b7f2
	ld (0400bh),a		;b7f4   ; alto_cabeza: distancia de la y a la cabeza: 0x0A, o 3
	ret			;b7f7
vuelve_rana:		; el altar de Merlin, sala 2
	call salto_destello		;b7f8   ; destello
	ld a,001h		;b7fb
	ld (0ee44h),a		;b7fd   ; es_rana: 1 = es rana
	ld a,(0ee46h)		;b800   ; pers_y: y del personaje
	add a,016h		;b803   ; la rana mide la mitad: se baja para que toque suelo
	ld (0ee46h),a		;b805   ; pers_y: y del personaje
	ld a,(0ee43h)		;b808   ; mira_izq: 1 = mira a la izquierda
	dec a			;b80b
	jr z,rana_mira_izq		;b80c   ; si mira a la izquierda
	xor a			;b80e   ; dibujo mirando a la derecha
	jr rana_pon_dibujo		;b80f
rana_mira_izq:
	ld a,030h		;b811   ; dibujo mirando a la izquierda
rana_pon_dibujo:
	ld (0ee51h),a		;b813   ; pers_dibujo: postura del personaje
pinta_rana:		; carga sus dibujos y sus cuatro sprites
	ld de,03800h		;b816
	ld hl,04ac0h		;b819   ; -> DATA_spr_rana | 24 sprites de 16x16: seis posturas de cuatro
	ld bc,00300h		;b81c
	call 0005ch		;b81f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,(0ee46h)		;b822   ; pers_y: y del personaje
	call pon_y_rana		;b825   ; dos filas de 16 puntos
	ld a,(0ee45h)		;b828   ; pers_x: x del personaje
	call pon_x_rana		;b82b   ; dos columnas de 16 puntos
	call pon_dibujo_rana		;b82e   ; cuatro dibujos seguidos
	ld hl,01b23h		;b831   ; el color de los cuatro sprites
	ld b,004h		;b834
	ld a,002h		;b836   ; verde
	ld de,00004h		;b838
rana_color:
	call 0004dh		;b83b   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;b83e
	djnz rana_color		;b83f
	ret			;b841
sala_final:		; dos segundos, el telefono, la musica y el mensaje
	ld a,0c9h		;b842
	ld (0fd9fh),a		;b844
	call 00090h		;b847   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	ld b,078h		;b84a   ; 120 cuadros
final_espera:
	halt			;b84c
	djnz final_espera		;b84d
	call salto_final		;b84f   ; final_telefono
	jp salto_mensaje		;b852   ; mensaje_de_sala
borra_variables:		; B variables desde mira_izq
	ld hl,0ee43h		;b855   ; mira_izq: 1 = mira a la izquierda
borra_variables_bucle:
	ld (hl),000h		;b858
	inc hl			;b85a
	djnz borra_variables_bucle		;b85b
	ret			;b85d

; ----------------------------------------------------------------------
; ===== La demostracion: ensena las salas una detras de otra, sin personaje =====
; ----------------------------------------------------------------------
demostracion:		; 40 pasadas de cada sala
	call 00069h		;b85e   ; BIOS CLRSPR - Initialises all sprites
	ld a,0d0h		;b861
	ld hl,01b00h		;b863   ; atributos del sprite 0 (y)
	call 0004dh		;b866   ; BIOS WRTVRM - Writes data in VRAM
	ld b,024h		;b869   ; 36 variables a cero
	call borra_variables		;b86b   ; B variables desde mira_izq
	call salto_carga_sala		;b86e   ; carga_sala
	call carga_salidas		;b871   ; copia a su sitio la ficha de la sala
	ld hl,01b20h		;b874   ; atributos del sprite 8 (y)
	ld de,00004h		;b877
	ld a,0d1h		;b87a   ; los tres sprites del caballero, fuera
	ld b,003h		;b87c
demo_sin_caballero:
	call 0004dh		;b87e   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;b881
	djnz demo_sin_caballero		;b882
	call salto_ensena_sprites		;b884   ; ensena_sprites
	ld a,(0eec2h)		;b887   ; num_sala: sala actual
	cp 014h		;b88a
	call z,salto_prepara_muro		;b88c   ; prepara_muro
	ld b,028h		;b88f   ; 40 pasadas
demo_pasada:
	ld a,006h		;b891
	call 00141h		;b893   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 5,a		;b896   ; F1 la corta
	ret z			;b898
	push bc			;b899
	call mueve_enemigos		;b89a   ; en las salas de suelo fijo, todos
	call anima_fondo		;b89d   ; plantas, antorchas y velas: hasta dos por sala
	call salto_sube_burbuja		;b8a0   ; sube_burbuja
	ld a,(0eec2h)		;b8a3   ; num_sala: sala actual
	cp 014h		;b8a6
	call z,salto_muro		;b8a8   ; mueve_muro (sala 0x14)
	call iguala_ritmo		;b8ab   ; el mismo ritmo que jugando
	pop bc			;b8ae
	djnz demo_pasada		;b8af
	call siguiente_sala		;b8b1   ; a la sala siguiente
	ld a,(0eec2h)		;b8b4   ; num_sala: sala actual
	cp 01eh		;b8b7   ; no ensena la del final
	ret z			;b8b9
	jr demostracion		;b8ba
toca_agua:		; el color 0x40, azul oscuro, mata al caballero pero no a la rana
	ld a,(0ee6dh)		;b8bc   ; color_pisado: color de la ultima casilla que se ha mirado
	cp 040h		;b8bf   ; el ultimo color pisado
	ret nz			;b8c1
	ld a,(0ee44h)		;b8c2   ; es_rana: 1 = es rana
	dec a			;b8c5
	ret z			;b8c6   ; si es rana
	ld a,(0ee46h)		;b8c7   ; solo con y por debajo de 0x8A
	ld h,000h		;b8ca
	ld l,a			;b8cc
	ld bc,0008ah		;b8cd
	sbc hl,bc		;b8d0
	ret m			;b8d2
	ld a,001h		;b8d3
	ld (0ee5dh),a		;b8d5   ; muerto: 1 = lo ha matado algo
	ret			;b8d8

; ----------------------------------------------------------------------
; ===== El mando =====
; ----------------------------------------------------------------------
lee_mando:		; direccion y boton
	ld a,(0ee85h)		;b8d9   ; en_escalera: 1 = va por la escalera
	dec a			;b8dc   ; por la escalera manda otra rutina
	ret z			;b8dd   ; si va por la escalera
	ld a,(0ee4fh)		;b8de   ; saltando: 1 = salta
	dec a			;b8e1   ; en el aire no se cambia de idea
	ret z			;b8e2   ; si salta
	ld a,(0ee5fh)		;b8e3   ; en_el_aire: 1 = no hay suelo bajo los pies
	dec a			;b8e6   ; cayendo tampoco
	ret z			;b8e7   ; si no hay suelo bajo los pies
	ld a,(0ee42h)		;b8e8   ; mando: 0 cursores, 1 joystick, 3 demostracion
	call 000d8h		;b8eb   ; BIOS GTTRIG - Returns current trigger status | el boton: 0xFF pulsado
	ld (0ee61h),a		;b8ee   ; boton: 0xFF = boton apretado
	cp 0ffh		;b8f1
	jr z,mando_nada		;b8f3
	ld a,(0ee63h)		;b8f5   ; espada: 0 guardada, 1 saliendo, 2 fuera, 3 volviendo
	dec a			;b8f8   ; con la espada a medias no se anda
	jr z,mando_nada		;b8f9
	dec a			;b8fb   ; a medio paso no se atiende
	jr z,mando_nada		;b8fc
	dec a			;b8fe
	jr z,mando_nada		;b8ff
	ld a,(0ee52h)		;b901   ; anda_der: 1 = anda a la derecha
	dec a			;b904
	ret z			;b905   ; si anda a la derecha
	ld a,(0ee53h)		;b906   ; anda_izq: 1 = anda a la izquierda
	dec a			;b909
	ret z			;b90a   ; si anda a la izquierda
	ld a,(0ee42h)		;b90b   ; mando: 0 cursores, 1 joystick, 3 demostracion
	call 000d5h		;b90e   ; BIOS GTSTCK - Returns the joystick status | direccion: 1 arriba, 3 derecha, 7 izquierda
	cp 001h		;b911   ; arriba salta
	jr nz,mando_direccion		;b913
	ld a,001h		;b915
	ld (0ee4fh),a		;b917   ; saltando: 1 = salta
	ret			;b91a
mando_nada:
	xor a			;b91b   ; quieto
	ld (0ee52h),a		;b91c   ; anda_der: 1 = anda a la derecha
	ld (0ee53h),a		;b91f   ; anda_izq: 1 = anda a la izquierda
	ld (0ee4fh),a		;b922   ; saltando: 1 = salta
	ret			;b925
mando_direccion:
	ld b,a			;b926
	ld a,(0ee44h)		;b927   ; es_rana: 1 = es rana
	dec a			;b92a
	jr z,mando_rana		;b92b   ; si es rana
	ld a,b			;b92d
	cp 003h		;b92e
	jr z,mando_derecha		;b930
	cp 007h		;b932
	jr nz,mando_espera		;b934
	ld a,001h		;b936
	ld (0ee53h),a		;b938   ; anda_izq: 1 = anda a la izquierda
	ld a,(0ee43h)		;b93b   ; mira_izq: 1 = mira a la izquierda
	dec a			;b93e
	ret z			;b93f   ; si mira a la izquierda
	ld a,001h		;b940
	ld (0ee43h),a		;b942   ; se da la vuelta
	ld hl,045e0h		;b945   ; -> DATA_spr_caballero_izq
	jr carga_dibujos		;b948
mando_derecha:
	ld a,001h		;b94a
	ld (0ee52h),a		;b94c   ; anda_der: 1 = anda a la derecha
	ld a,(0ee43h)		;b94f   ; mira_izq: 1 = mira a la izquierda
	cp 000h		;b952
	ret z			;b954
	xor a			;b955
	ld (0ee43h),a		;b956   ; mira_izq: 1 = mira a la izquierda
	ld hl,04100h		;b959   ; -> DATA_spr_caballero_der
carga_dibujos:		; HL = los 31 sprites del caballero mirando a un lado
	ld de,03800h		;b95c
	ld bc,003e0h		;b95f
	jp 0005ch		;b962   ; BIOS LDIRVM - Block transfers to VRAM from memory
mando_espera:		; sin direccion: la pasada dura lo mismo
	ld a,0c8h		;b965
	jp espera_a		;b967   ; A por diez vueltas
mando_rana:
	ld a,b			;b96a
	cp 003h		;b96b
	jr z,mando_rana_der		;b96d
	cp 007h		;b96f
	jr nz,mando_espera		;b971
	ld a,030h		;b973   ; dibujos 0x30 a 0x5C: mirando a la izquierda
	ld (0ee51h),a		;b975   ; pers_dibujo: postura del personaje
	ld a,001h		;b978
	ld (0ee53h),a		;b97a   ; anda_izq: 1 = anda a la izquierda
	ld (0ee43h),a		;b97d   ; mira_izq: 1 = mira a la izquierda
	ret			;b980
mando_rana_der:
	xor a			;b981   ; dibujos 0 a 0x2C: mirando a la derecha
	ld (0ee51h),a		;b982   ; pers_dibujo: postura del personaje
	ld (0ee43h),a		;b985   ; mira_izq: 1 = mira a la izquierda
	inc a			;b988
	ld (0ee52h),a		;b989   ; anda_der: 1 = anda a la derecha
	ret			;b98c

; ----------------------------------------------------------------------
; ===== Andar =====
; ----------------------------------------------------------------------
anda_derecha:		; un punto por pasada, o corre el suelo si esta en el centro
	ld de,0ee45h		;b98d   ; pers_x: x del personaje
	ld a,(0ee62h)		;b990   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;b993
	jr nz,anda_derecha_x		;b994   ; si no: corre el suelo, no el personaje
	push de			;b996
	call corre_suelo_izq		;b997   ; el personaje anda a la derecha: cinco filas corren un punto a la izquierda
	pop de			;b99a
	ld a,(0ee62h)		;b99b   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;b99e   ; sigue corriendo el suelo
	jr z,anda_derecha_fin		;b99f   ; si corre el suelo, no el personaje
anda_derecha_x:
	ld a,(0ee6ah)		;b9a1   ; pared_der: 1 = pared a la derecha
	dec a			;b9a4   ; hay pared
	jr z,anda_derecha_pared		;b9a5   ; si pared a la derecha
	ld a,(de)			;b9a7
	inc a			;b9a8   ; un punto
	ld (de),a			;b9a9
	call pon_x_caballero		;b9aa   ; los tres sprites en la misma x
anda_derecha_fin:
	call anima_paso		;b9ad   ; cambia de postura cada dos pasadas
	call sigue_andando		;b9b0   ; cada dos pasadas mira si se ha soltado la direccion
	call pon_dibujo_caballero		;b9b3   ; cabeza, torso y piernas: tres dibujos seguidos
	jp prueba_derecha		;b9b6   ; prepara la prueba de la pasada siguiente
anda_derecha_pared:
	xor a			;b9b9
	ld (0ee6ah),a		;b9ba   ; pared_der: 1 = pared a la derecha
	jr anda_derecha_fin		;b9bd
anima_paso:		; cambia de postura cada dos pasadas
	ld hl,0ee56h		;b9bf   ; cuenta_postura: pasadas con la misma postura
	inc (hl)			;b9c2
	ld a,(hl)			;b9c3
	cp 002h		;b9c4
	ret nz			;b9c6
	ld (hl),000h		;b9c7
	ld hl,0ee51h		;b9c9   ; pers_dibujo: postura del personaje
	ld a,(hl)			;b9cc
	cp 024h		;b9cd   ; cuatro posturas: 0, 0x0C, 0x18 y 0x24
	jr z,anima_paso_0		;b9cf
	add a,00ch		;b9d1   ; tres sprites por postura
	ld (hl),a			;b9d3
	ret			;b9d4
anima_paso_0:		; al volver a la primera, suena
	ld (hl),000h		;b9d5
	jp salto_sonido_paso		;b9d7   ; sonido_paso
sigue_andando:		; cada dos pasadas mira si se ha soltado la direccion
	ld hl,0ee57h		;b9da   ; cuenta_mando: pasadas desde que miro el mando
	inc (hl)			;b9dd
	ld a,(hl)			;b9de
	cp 002h		;b9df
	ret nz			;b9e1
	ld (hl),000h		;b9e2
	ld a,(0ee5fh)		;b9e4   ; en_el_aire: 1 = no hay suelo bajo los pies
	dec a			;b9e7   ; sin suelo se para
	jr z,para_de_andar		;b9e8   ; si no hay suelo bajo los pies
	ld a,(0ee42h)		;b9ea   ; mando: 0 cursores, 1 joystick, 3 demostracion
	exx			;b9ed
	call 000d5h		;b9ee   ; BIOS GTSTCK - Returns the joystick status
	exx			;b9f1
	cp 003h		;b9f2
	jr z,sigue_derecha		;b9f4
	cp 007h		;b9f6
	jr z,sigue_izquierda		;b9f8
para_de_andar:
	xor a			;b9fa
	ld (0ee52h),a		;b9fb   ; anda_der: 1 = anda a la derecha
	ld (0ee53h),a		;b9fe   ; anda_izq: 1 = anda a la izquierda
	ld (0ee5ah),a		;ba01   ; cayendo: 1 = cae sin haber saltado
	ret			;ba04
sigue_derecha:
	ld a,(0ee52h)		;ba05   ; anda_der: 1 = anda a la derecha
	dec a			;ba08
	jr nz,para_de_andar		;ba09   ; si no: anda a la derecha
	ret			;ba0b
sigue_izquierda:
	ld a,(0ee53h)		;ba0c   ; anda_izq: 1 = anda a la izquierda
	dec a			;ba0f
	jr nz,para_de_andar		;ba10   ; si no: anda a la izquierda
	ret			;ba12
anda_izquierda:
	ld de,0ee45h		;ba13   ; pers_x: x del personaje
	ld a,(0ee62h)		;ba16   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;ba19
	jr nz,anda_izquierda_x		;ba1a   ; si no: corre el suelo, no el personaje
	push de			;ba1c
	call corre_suelo_der		;ba1d   ; lo mismo andando a la izquierda
	pop de			;ba20
	ld a,(0ee62h)		;ba21   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;ba24
	jr z,anda_izquierda_fin		;ba25   ; si corre el suelo, no el personaje
anda_izquierda_x:
	ld a,(0ee5eh)		;ba27   ; pared_izq: 1 = pared a la izquierda
	dec a			;ba2a   ; hay pared
	jr z,anda_izquierda_pared		;ba2b   ; si pared a la izquierda
	ld a,(de)			;ba2d
	dec a			;ba2e   ; un punto
	ld (de),a			;ba2f
	call pon_x_caballero		;ba30   ; los tres sprites en la misma x
anda_izquierda_fin:
	call anima_paso		;ba33   ; cambia de postura cada dos pasadas
	call sigue_andando		;ba36   ; cada dos pasadas mira si se ha soltado la direccion
	call pon_dibujo_caballero		;ba39   ; cabeza, torso y piernas: tres dibujos seguidos
	jp prueba_izquierda		;ba3c
anda_izquierda_pared:
	xor a			;ba3f
	ld (0ee5eh),a		;ba40   ; pared_izq: 1 = pared a la izquierda
	jr anda_izquierda_fin		;ba43
pon_dibujo_caballero:		; cabeza, torso y piernas: tres dibujos seguidos
	exx			;ba45   ; no toca los registros de quien llama
	ld a,(0ee51h)		;ba46   ; pers_dibujo: postura del personaje
	ld hl,01b22h		;ba49   ; atributos del sprite 8 (dibujo)
	ld de,00004h		;ba4c
	call 0004dh		;ba4f   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;ba52
	add a,004h		;ba53
	call 0004dh		;ba55   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;ba58
	add a,004h		;ba59
	call 0004dh		;ba5b   ; BIOS WRTVRM - Writes data in VRAM
	exx			;ba5e
	ret			;ba5f
pon_x_caballero:		; los tres sprites en la misma x
	exx			;ba60
	ld de,00004h		;ba61
	ld hl,01b21h		;ba64   ; atributos del sprite 8 (x)
	call 0004dh		;ba67   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;ba6a
	add a,000h		;ba6b   ; resto: no suma nada
	call 0004dh		;ba6d   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;ba70
	add a,000h		;ba71
	call 0004dh		;ba73   ; BIOS WRTVRM - Writes data in VRAM
	exx			;ba76
	ret			;ba77
pon_y_caballero:		; cabeza arriba; torso y piernas, 16 y 32 puntos mas abajo
	exx			;ba78
	ld de,00004h		;ba79
	ld hl,01b20h		;ba7c   ; atributos del sprite 8 (y)
	call 0004dh		;ba7f   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;ba82
	add a,010h		;ba83
	call 0004dh		;ba85   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;ba88
	add a,010h		;ba89
	call 0004dh		;ba8b   ; BIOS WRTVRM - Writes data in VRAM
	exx			;ba8e
	ret			;ba8f

; ----------------------------------------------------------------------
; ===== El suelo que corre en las salas 3, 6, 0x0F, 0x11 y 0x1B =====
; ----------------------------------------------------------------------
corre_suelo_izq:		; el personaje anda a la derecha: cinco filas corren un punto a la izquierda
	ld a,(07db9h)		;ba90   ; suelo_tierra: pagina de la VRAM de las cuatro filas de suelo
	ld h,a			;ba93   ; pagina de la VRAM con el dibujo del suelo
	ld l,000h		;ba94
	ld (0ee68h),hl		;ba96   ; corre_vram: su sitio en la VRAM
	ld de,0e600h		;ba99   ; -> DATA_carga_sobra | copia en RAM
	ld (0ee66h),de		;ba9c   ; corre_ram: copia en RAM de lo que corre
	ld bc,00400h		;baa0   ; cuatro filas
	ld (0ee76h),bc		;baa3   ; corre_bytes: bytes que ocupa lo que corre
	ld a,004h		;baa7
	ld (0ee78h),a		;baa9   ; corre_filas: filas que corren
	call lee_suelo		;baac   ; la lee solo la primera vez
	call rota_izquierda		;baaf   ; la corre
	call devuelve_suelo		;bab2   ; y la devuelve
	ld a,(07db8h)		;bab5   ; suelo_hierba: pagina de la VRAM de la fila de hierba; 0 = el suelo no corre
	ld h,a			;bab8   ; y otra fila mas, la hierba
	ld l,000h		;bab9
	ld (0ee68h),hl		;babb   ; corre_vram: su sitio en la VRAM
	ld de,0ea00h		;babe
	ld (0ee66h),de		;bac1   ; corre_ram: copia en RAM de lo que corre
	ld bc,00100h		;bac5
	ld (0ee76h),bc		;bac8   ; corre_bytes: bytes que ocupa lo que corre
	ld a,001h		;bacc
	ld (0ee78h),a		;bace   ; corre_filas: filas que corren
	call lee_hierba		;bad1
	call rota_izquierda		;bad4   ; da la vuelta: lo que sale por un lado entra por el otro
	jp devuelve_suelo		;bad7
lee_suelo:		; la copia ya esta hecha si tiene_suelo vale 1
	ld a,(0ee49h)		;bada   ; tiene_suelo: 1 = el suelo ya esta copiado en RAM
	dec a			;badd
	ret z			;bade   ; si el suelo ya esta copiado en RAM
	ld a,001h		;badf
	ld (0ee49h),a		;bae1   ; tiene_suelo: 1 = el suelo ya esta copiado en RAM
	jp 00059h		;bae4   ; BIOS LDIRMV - Block transfers to memory from VRAM
lee_hierba:
	ld a,(0ee4ah)		;bae7   ; tiene_hierba: 1 = la hierba ya esta copiada en RAM
	dec a			;baea
	ret z			;baeb   ; si la hierba ya esta copiada en RAM
	ld a,001h		;baec
	ld (0ee4ah),a		;baee   ; tiene_hierba: 1 = la hierba ya esta copiada en RAM
	jp 00059h		;baf1   ; BIOS LDIRMV - Block transfers to memory from VRAM
rota_izquierda:		; da la vuelta: lo que sale por un lado entra por el otro
	ld de,00008h		;baf4
	ld hl,(0ee66h)		;baf7   ; corre_ram: copia en RAM de lo que corre
	ld a,(0ee78h)		;bafa   ; corre_filas: filas que corren
	ex af,af'			;bafd
	or a			;bafe
	ex af,af'			;baff
rota_izq_fila:
	push af			;bb00
	push hl			;bb01
	ld a,008h		;bb02   ; ocho lineas por fila
rota_izq_linea:
	push af			;bb04
	push hl			;bb05
	ld a,(hl)			;bb06
	ld bc,000f8h		;bb07   ; la ultima casilla de la fila
	add hl,bc			;bb0a
	sla a		;bb0b   ; el bit que sale por la izquierda entra por la derecha
	ld b,020h		;bb0d   ; 32 casillas
rota_izq_casilla:
	rl (hl)		;bb0f
	ex af,af'			;bb11
	sbc hl,de		;bb12
	ex af,af'			;bb14
	djnz rota_izq_casilla		;bb15
	pop hl			;bb17
	inc hl			;bb18
	pop af			;bb19
	dec a			;bb1a
	jr nz,rota_izq_linea		;bb1b
	pop hl			;bb1d
	inc h			;bb1e   ; fila siguiente
	pop af			;bb1f
	dec a			;bb20
	jr nz,rota_izq_fila		;bb21
	ld a,(0ee59h)		;bb23   ; suelo_corrido: puntos que ha corrido el suelo
	dec a			;bb26   ; cuantos puntos lleva corridos
	ld (0ee59h),a		;bb27   ; suelo_corrido: puntos que ha corrido el suelo
	cp 000h		;bb2a   ; una vuelta completa
rota_fin:
	ret nz			;bb2c
	xor a			;bb2d   ; la sala vuelve a estar como al principio: se puede salir del centro
	ld (0ee49h),a		;bb2e   ; tiene_suelo: 1 = el suelo ya esta copiado en RAM
	ld (0ee4ah),a		;bb31   ; tiene_hierba: 1 = la hierba ya esta copiada en RAM
	ld (0ee62h),a		;bb34   ; suelo_corre: 1 = corre el suelo, no el personaje
	ret			;bb37
devuelve_suelo:
	ld hl,(0ee66h)		;bb38   ; corre_ram: copia en RAM de lo que corre
	ld de,(0ee68h)		;bb3b   ; corre_vram: su sitio en la VRAM
	ld bc,(0ee76h)		;bb3f   ; corre_bytes: bytes que ocupa lo que corre
	jp 0005ch		;bb43   ; BIOS LDIRVM - Block transfers to VRAM from memory
corre_suelo_der:		; lo mismo andando a la izquierda
	ld a,(07db9h)		;bb46   ; suelo_tierra: pagina de la VRAM de las cuatro filas de suelo
	ld h,a			;bb49
	ld l,000h		;bb4a
	ld (0ee68h),hl		;bb4c   ; corre_vram: su sitio en la VRAM
	ld de,0e600h		;bb4f   ; -> DATA_carga_sobra
	ld (0ee66h),de		;bb52   ; corre_ram: copia en RAM de lo que corre
	ld bc,00400h		;bb56   ; cuatro filas
	ld (0ee76h),bc		;bb59   ; corre_bytes: bytes que ocupa lo que corre
	ld a,004h		;bb5d
	ld (0ee78h),a		;bb5f   ; corre_filas: filas que corren
	call lee_suelo		;bb62   ; la copia ya esta hecha si tiene_suelo vale 1
	call rota_derecha		;bb65
	call devuelve_suelo		;bb68
	ld a,(07db8h)		;bb6b   ; suelo_hierba: pagina de la VRAM de la fila de hierba; 0 = el suelo no corre
	ld h,a			;bb6e
	ld l,000h		;bb6f
	ld (0ee68h),hl		;bb71   ; corre_vram: su sitio en la VRAM
	ld de,0ea00h		;bb74   ; la hierba
	ld (0ee66h),de		;bb77   ; corre_ram: copia en RAM de lo que corre
	ld bc,00100h		;bb7b
	ld (0ee76h),bc		;bb7e   ; corre_bytes: bytes que ocupa lo que corre
	ld a,001h		;bb82
	ld (0ee78h),a		;bb84   ; corre_filas: filas que corren
	call lee_hierba		;bb87
	call rota_derecha		;bb8a
	jp devuelve_suelo		;bb8d
rota_derecha:
	ld de,00008h		;bb90
	ld hl,(0ee66h)		;bb93   ; corre_ram: copia en RAM de lo que corre
	ld a,(0ee78h)		;bb96   ; corre_filas: filas que corren
rota_der_fila:
	ex af,af'			;bb99
	or a			;bb9a
	ex af,af'			;bb9b
	push af			;bb9c
	push hl			;bb9d
	ld a,008h		;bb9e
rota_der_linea:
	ex af,af'			;bba0
	push hl			;bba1
	ld bc,000f8h		;bba2   ; la ultima casilla
	add hl,bc			;bba5
	ld a,(hl)			;bba6
	pop hl			;bba7
	push hl			;bba8
	srl a		;bba9   ; su bit de la derecha entra por la izquierda
	ld b,020h		;bbab
rota_der_casilla:
	rr (hl)		;bbad
	ex af,af'			;bbaf
	add hl,de			;bbb0
	ex af,af'			;bbb1
	djnz rota_der_casilla		;bbb2
	pop hl			;bbb4
	inc hl			;bbb5
	ex af,af'			;bbb6
	dec a			;bbb7
	jr nz,rota_der_linea		;bbb8
	pop hl			;bbba
	inc h			;bbbb
	pop af			;bbbc
	dec a			;bbbd
	jr nz,rota_der_fila		;bbbe
	ld a,(0ee59h)		;bbc0   ; suelo_corrido: puntos que ha corrido el suelo
	inc a			;bbc3
	ld (0ee59h),a		;bbc4   ; suelo_corrido: puntos que ha corrido el suelo
	cp 0fah		;bbc7   ; al llegar a 250 puntos se acaba
	jp rota_fin		;bbc9

; ----------------------------------------------------------------------
; ===== La espada =====
; ----------------------------------------------------------------------
saca_espada:		; apunta hacia donde miraba y cambia de postura
	ld a,001h		;bbcc
	ld (0ee63h),a		;bbce   ; espada: 0 guardada, 1 saliendo, 2 fuera, 3 volviendo
	ld a,(0ee43h)		;bbd1   ; mira_izq: 1 = mira a la izquierda
	ld (0ee8eh),a		;bbd4   ; espada_lado: hacia donde miraba al sacar la espada
	ld a,030h		;bbd7   ; primera postura con la espada
	ld (0ee51h),a		;bbd9   ; pers_dibujo: postura del personaje
	jp pon_dibujo_caballero		;bbdc   ; cabeza, torso y piernas: tres dibujos seguidos
espada_sale:		; 0x30, 0x3C y 0x48
	ld a,(0ee51h)		;bbdf   ; pers_dibujo: postura del personaje
	cp 048h		;bbe2   ; ya esta fuera
	jr z,espada_fuera		;bbe4
	add a,00ch		;bbe6
	ld (0ee51h),a		;bbe8   ; pers_dibujo: postura del personaje
	cp 03ch		;bbeb   ; a la mitad suena y se ve la hoja
	call z,ensena_hoja		;bbed   ; el sprite 11, delante del caballero
	cp 048h		;bbf0   ; al final la hoja se esconde
	call z,esconde_hoja		;bbf2
	jp pon_dibujo_caballero		;bbf5   ; cabeza, torso y piernas: tres dibujos seguidos
espada_fuera:
	ld a,002h		;bbf8
	ld (0ee63h),a		;bbfa   ; espada: 0 guardada, 1 saliendo, 2 fuera, 3 volviendo
	ret			;bbfd
ensena_hoja:		; el sprite 11, delante del caballero
	call salto_sonido_espada		;bbfe   ; sonido_espada
	ld hl,01b2ch		;bc01   ; atributos del sprite 11 (y)
	ld a,(0ee46h)		;bc04   ; pers_y: y del personaje
	add a,007h		;bc07   ; a la altura del brazo
	call 0004dh		;bc09   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;bc0c
	ld a,(0ee45h)		;bc0d   ; pers_x: x del personaje
	push af			;bc10
	ld a,(0ee8eh)		;bc11   ; espada_lado: hacia donde miraba al sacar la espada
	dec a			;bc14
	jr z,hoja_izq		;bc15
	pop af			;bc17
	add a,010h		;bc18   ; a la derecha del cuerpo
	jr hoja_pon		;bc1a
hoja_izq:
	pop af			;bc1c
	sub 010h		;bc1d   ; o a la izquierda
hoja_pon:
	call 0004dh		;bc1f   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;bc22
	ld a,078h		;bc23   ; dibujo 0x78: la hoja
	call 0004dh		;bc25   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;bc28
	ld a,00fh		;bc29   ; blanca
	jp 0004dh		;bc2b   ; BIOS WRTVRM - Writes data in VRAM
espera_boton:		; con el boton apretado la espada sigue fuera
	ld a,(0ee63h)		;bc2e   ; espada: 0 guardada, 1 saliendo, 2 fuera, 3 volviendo
	cp 003h		;bc31
	jr z,espada_vuelve		;bc33
	ld a,(0ee61h)		;bc35   ; boton: 0xFF = boton apretado
	cp 0ffh		;bc38
	ret z			;bc3a
	ld a,003h		;bc3b
	ld (0ee63h),a		;bc3d   ; espada: 0 guardada, 1 saliendo, 2 fuera, 3 volviendo
espada_vuelve:
	ld a,(0ee51h)		;bc40   ; pers_dibujo: postura del personaje
	cp 030h		;bc43
	jr z,espada_guardada		;bc45
	sub 00ch		;bc47
	ld (0ee51h),a		;bc49   ; pers_dibujo: postura del personaje
	cp 03ch		;bc4c   ; al guardarla vuelve a verse la hoja: tambien da
	call z,ensena_hoja		;bc4e   ; el sprite 11, delante del caballero
	cp 030h		;bc51
	call z,esconde_hoja		;bc53
	jp pon_dibujo_caballero		;bc56   ; cabeza, torso y piernas: tres dibujos seguidos
espada_guardada:
	ld a,018h		;bc59   ; postura de estar de pie
	ld (0ee51h),a		;bc5b   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;bc5e   ; cabeza, torso y piernas: tres dibujos seguidos
	xor a			;bc61
	ld (0ee63h),a		;bc62   ; espada: 0 guardada, 1 saliendo, 2 fuera, 3 volviendo
	ret			;bc65
esconde_hoja:
	ld hl,01b2ch		;bc66   ; atributos del sprite 11 (y)
	ld a,0d1h		;bc69   ; fuera de la pantalla
	jp 0004dh		;bc6b   ; BIOS WRTVRM - Writes data in VRAM

; ----------------------------------------------------------------------
; ===== El salto =====
; ----------------------------------------------------------------------
empieza_salto:		; 40 pasos sacados de una tabla
	ld a,001h		;bc6e
	ld (0ee4bh),a		;bc70   ; en_el_salto: 1 = ha despegado
	ld (0ee58h),a		;bc73   ; salto_en_marcha: 1 = en pleno salto
	ld (0ee5bh),a		;bc76   ; cuenta_agachado: pasadas agachado antes o despues del salto
	call salto_sonido_salto		;bc79   ; suena
	ld hl,0bfdbh		;bc7c   ; -> DATA_salto_caballero | la tabla del caballero
	ld a,(0ee44h)		;bc7f   ; es_rana: 1 = es rana
	dec a			;bc82
	jr nz,empieza_salto_2		;bc83   ; si no: es rana
	ld hl,0c02bh		;bc85   ; -> DATA_salto_rana | la de la rana
empieza_salto_2:
	ld (0ee47h),hl		;bc88   ; salto_tabla: por donde va la tabla del salto
	ld a,028h		;bc8b   ; 40 pasos
	ld (0ee4ch),a		;bc8d   ; salto_queda: pasos que le quedan al salto
	ret			;bc90
paso_de_salto:		; C = avance en x, B = subida en y; vuelve con M si sube
	ld (0ee4ch),a		;bc91   ; un paso menos
	call prueba_derecha		;bc94   ; pared a la derecha
	call prueba_izquierda		;bc97   ; pared a la izquierda
	call prueba_techo		;bc9a   ; techo
	ld hl,(0ee47h)		;bc9d   ; salto_tabla: por donde va la tabla del salto
	ld c,(hl)			;bca0
	inc hl			;bca1
	ld b,(hl)			;bca2
	inc hl			;bca3
	ld (0ee47h),hl		;bca4   ; salto_tabla: por donde va la tabla del salto
	push bc			;bca7
	call salto_tono_salto		;bca8   ; el tono sigue al salto
	pop bc			;bcab
	xor a			;bcac   ; subiendo, mientras no se diga otra cosa
	ld (0ee54h),a		;bcad   ; tono_grave: 1 = bajando: el tono se hace grave
	cp b			;bcb0
	ret			;bcb1
salta:		; tres fases: agacharse, volar y caer de pie
	ld a,(0ee4bh)		;bcb2   ; en_el_salto: 1 = ha despegado
	dec a			;bcb5   ; ya esta en el aire
	jr z,salta_en_el_aire		;bcb6   ; si ha despegado
	ld a,054h		;bcb8   ; postura de agacharse
	ld (0ee51h),a		;bcba   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;bcbd   ; cabeza, torso y piernas: tres dibujos seguidos
	ld a,(0ee5bh)		;bcc0   ; cuenta_agachado: pasadas agachado antes o despues del salto
	inc a			;bcc3
	ld (0ee5bh),a		;bcc4   ; cuenta_agachado: pasadas agachado antes o despues del salto
	cp 004h		;bcc7   ; cuatro pasadas agachado
	jr nz,salta_espera		;bcc9
	ld a,060h		;bccb   ; postura de despegue
	ld (0ee51h),a		;bccd   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;bcd0   ; cabeza, torso y piernas: tres dibujos seguidos
	call empieza_salto		;bcd3   ; 40 pasos sacados de una tabla
salta_en_el_aire:
	ld a,(0ee4ch)		;bcd6   ; salto_queda: pasos que le quedan al salto
	cp 003h		;bcd9   ; en los tres ultimos pasos
	call z,alarga_caida		;bcdb   ; alarga la caida hasta que haya suelo
	ld a,(0ee4ch)		;bcde   ; salto_queda: pasos que le quedan al salto
	dec a			;bce1   ; ultimo paso
	jr nz,salta_avanza		;bce2
	xor a			;bce4
	ld (0ee58h),a		;bce5   ; salto_en_marcha: 1 = en pleno salto
	ld a,054h		;bce8   ; agachado otra vez
	ld (0ee51h),a		;bcea   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;bced   ; cabeza, torso y piernas: tres dibujos seguidos
	ld a,(0ee5bh)		;bcf0   ; cuenta_agachado: pasadas agachado antes o despues del salto
	inc a			;bcf3
	ld (0ee5bh),a		;bcf4   ; cuenta_agachado: pasadas agachado antes o despues del salto
	cp 004h		;bcf7   ; cuatro pasadas
	jr nz,salta_espera		;bcf9
	call acaba_salto		;bcfb
	ld a,018h		;bcfe   ; de pie
	ld (0ee51h),a		;bd00   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;bd03   ; cabeza, torso y piernas: tres dibujos seguidos
ajusta_a_casilla:		; deja los pies justo encima de la fila
	ld a,(0ee46h)		;bd06   ; pers_y: y del personaje
	sub 004h		;bd09
	or 007h		;bd0b
	ld (0ee46h),a		;bd0d   ; pers_y: y del personaje
	jp pon_y_caballero		;bd10   ; cabeza arriba; torso y piernas, 16 y 32 puntos mas abajo
salta_espera:
	ld a,0c8h		;bd13
	jp espera_a		;bd15   ; A por diez vueltas
salta_avanza:
	call paso_de_salto		;bd18   ; C = avance en x, B = subida en y; vuelve con M si sube
	call p,busca_suelo_saltando		;bd1b   ; al bajar busca el suelo
	ld a,(0ee43h)		;bd1e   ; mira_izq: 1 = mira a la izquierda
	dec a			;bd21
	jr nz,salta_der		;bd22   ; si no: mira a la izquierda
	ld a,(0ee6ch)		;bd24   ; techo: 1 = techo encima
	dec a			;bd27   ; choca con el techo
	jr z,salta_izq_techo		;bd28   ; si techo encima
	ld a,(0ee5eh)		;bd2a   ; pared_izq: 1 = pared a la izquierda
	dec a			;bd2d   ; pared a la izquierda
	jr z,salta_izq_pared		;bd2e   ; si pared a la izquierda
salta_izq:
	ld a,(0ee46h)		;bd30   ; pers_y: y del personaje
	sub b			;bd33
	ld (0ee46h),a		;bd34   ; pers_y: y del personaje
	call pon_y_caballero		;bd37   ; cabeza arriba; torso y piernas, 16 y 32 puntos mas abajo
	ld a,(0ee62h)		;bd3a   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;bd3d
	jr nz,salta_izq_x		;bd3e   ; si no: corre el suelo, no el personaje
	push bc			;bd40
	call corre_suelo_der		;bd41   ; en el centro corre el suelo en vez del personaje
	pop bc			;bd44
	ld a,(0ee62h)		;bd45   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;bd48
	ret z			;bd49   ; si corre el suelo, no el personaje
salta_izq_x:
	ld a,(0ee45h)		;bd4a   ; pers_x: x del personaje
	sub c			;bd4d
	ld (0ee45h),a		;bd4e   ; pers_x: x del personaje
	jp pon_x_caballero		;bd51   ; los tres sprites en la misma x
salta_corta:		; techo y pared a la vez: se acaba el salto
	ld a,001h		;bd54
	ld (0ee4ch),a		;bd56   ; salto_queda: pasos que le quedan al salto
acaba_salto:
	xor a			;bd59
	ld (0ee4bh),a		;bd5a   ; en_el_salto: 1 = ha despegado
	ld (0ee4fh),a		;bd5d   ; saltando: 1 = salta
	ld (0ee5bh),a		;bd60   ; cuenta_agachado: pasadas agachado antes o despues del salto
	ld (0ee5ch),a		;bd63   ; sin_postura_caer: 1 = no cambia de postura al caer
	ld (0ee58h),a		;bd66   ; salto_en_marcha: 1 = en pleno salto
	ret			;bd69
salta_izq_techo:
	ld a,(0ee5eh)		;bd6a   ; pared_izq: 1 = pared a la izquierda
	dec a			;bd6d
	jr z,salta_corta		;bd6e   ; si pared a la izquierda
	xor a			;bd70
	cp b			;bd71   ; si sube, se queda a la misma altura
	jp p,salta_izq		;bd72
	ld b,a			;bd75
	jr salta_izq		;bd76
salta_izq_pared:
	ld a,(0ee6ch)		;bd78   ; techo: 1 = techo encima
	dec a			;bd7b
	jr z,salta_corta		;bd7c   ; si techo encima
	ld c,000h		;bd7e   ; sin avanzar
	jr salta_izq		;bd80
salta_der:
	ld a,(0ee6ch)		;bd82   ; techo: 1 = techo encima
	dec a			;bd85   ; techo
	jr z,salta_der_techo		;bd86   ; si techo encima
	ld a,(0ee6ah)		;bd88   ; pared_der: 1 = pared a la derecha
	dec a			;bd8b   ; pared a la derecha
	jr z,salta_der_pared		;bd8c   ; si pared a la derecha
salta_der_mueve:
	ld a,(0ee46h)		;bd8e   ; pers_y: y del personaje
	sub b			;bd91
	ld (0ee46h),a		;bd92   ; pers_y: y del personaje
	call pon_y_caballero		;bd95   ; cabeza arriba; torso y piernas, 16 y 32 puntos mas abajo
	ld a,(0ee62h)		;bd98   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;bd9b
	jr nz,salta_der_x		;bd9c   ; si no: corre el suelo, no el personaje
	push bc			;bd9e
	call corre_suelo_izq		;bd9f   ; el personaje anda a la derecha: cinco filas corren un punto a la izquierda
	pop bc			;bda2
	ld a,(0ee62h)		;bda3   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;bda6
	ret z			;bda7   ; si corre el suelo, no el personaje
salta_der_x:
	ld a,(0ee45h)		;bda8   ; pers_x: x del personaje
	add a,c			;bdab
	ld (0ee45h),a		;bdac   ; pers_x: x del personaje
	jp pon_x_caballero		;bdaf   ; los tres sprites en la misma x
salta_der_techo:
	ld a,(0ee6ah)		;bdb2   ; pared_der: 1 = pared a la derecha
	dec a			;bdb5
	jr z,salta_corta		;bdb6   ; si pared a la derecha
	xor a			;bdb8
	cp b			;bdb9
	jp p,salta_der_mueve		;bdba
	ld b,000h		;bdbd
	jr salta_der_mueve		;bdbf
salta_der_pared:
	ld a,(0ee6ch)		;bdc1   ; techo: 1 = techo encima
	dec a			;bdc4
	jp z,salta_corta		;bdc5   ; techo y pared a la vez: se acaba el salto
	ld c,000h		;bdc8
	jr salta_der_mueve		;bdca
busca_suelo_saltando:
	push bc			;bdcc
	call prueba_suelo		;bdcd   ; en_el_aire = 1 si no hay nada bajo los pies
	pop bc			;bdd0
	ld a,001h		;bdd1
	ld (0ee54h),a		;bdd3   ; tono_grave: 1 = bajando: el tono se hace grave
	ld a,(0ee5ch)		;bdd6   ; sin_postura_caer: 1 = no cambia de postura al caer
	dec a			;bdd9
	jr z,suelo_saltando		;bdda   ; si no cambia de postura al caer
	ld a,06ch		;bddc   ; postura de caer
	ld (0ee51h),a		;bdde   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;bde1   ; cabeza, torso y piernas: tres dibujos seguidos
suelo_saltando:
	ld a,(0ee5fh)		;bde4   ; en_el_aire: 1 = no hay suelo bajo los pies
	dec a			;bde7   ; sigue en el aire
	ret z			;bde8   ; si no hay suelo bajo los pies
	ld a,001h		;bde9   ; al suelo: el paso siguiente es el ultimo
	ld (0ee4ch),a		;bdeb   ; salto_queda: pasos que le quedan al salto
	call ajusta_a_casilla		;bdee   ; deja los pies justo encima de la fila
	jp aterriza		;bdf1
alarga_caida:		; vuelve cinco pasos atras en la tabla
	ld hl,(0ee47h)		;bdf4   ; salto_tabla: por donde va la tabla del salto
	ld a,l			;bdf7
	sub 00ah		;bdf8   ; diez bytes, cinco parejas
	ld l,a			;bdfa
	ld (0ee47h),hl		;bdfb   ; salto_tabla: por donde va la tabla del salto
	ld a,008h		;bdfe
	ld (0ee4ch),a		;be00   ; salto_queda: pasos que le quedan al salto
	ret			;be03

; ----------------------------------------------------------------------
; ===== Choques con el fondo: se mira el color de los puntos de la pantalla. Papel 0 no estorba =====
; ----------------------------------------------------------------------
prueba_izquierda:
	ld a,(0ee62h)		;be04   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;be07   ; con el suelo corriendo no hace falta
	ret z			;be08   ; si corre el suelo, no el personaje
	ld a,(0ee45h)		;be09   ; pers_x: x del personaje
	sub 002h		;be0c   ; dos puntos a la izquierda del cuerpo
	ld c,a			;be0e
	ld a,(0ee44h)		;be0f   ; es_rana: 1 = es rana
	dec a			;be12
	jr z,prueba_izq_rana		;be13   ; si es rana
	ld a,(0ee46h)		;be15   ; pers_y: y del personaje
	add a,02eh		;be18   ; el caballero, desde y + 11 hasta y + 46
	ld (0ee4eh),a		;be1a   ; prueba_hasta: ultimo punto que se mira
	sub 023h		;be1d
	jr prueba_izq_empieza		;be1f
prueba_izq_rana:
	ld a,(0ee46h)		;be21   ; pers_y: y del personaje
	add a,016h		;be24   ; la rana, 22 puntos
	ld (0ee4eh),a		;be26   ; prueba_hasta: ultimo punto que se mira
	sub 016h		;be29
prueba_izq_empieza:
	ld e,a			;be2b
	xor a			;be2c
	ld (0ee5eh),a		;be2d   ; pared_izq: 1 = pared a la izquierda
prueba_izq_punto:
	inc e			;be30   ; de tres en tres puntos
	inc e			;be31
	inc e			;be32
	ld a,(0ee4eh)		;be33   ; prueba_hasta: ultimo punto que se mira
	cp e			;be36   ; hasta los pies
	ret m			;be37
	call color_del_punto		;be38   ; A = color de la casilla en x = C, y = E; lo apunta en color_pisado
	ld (0ee6eh),a		;be3b   ; color_lado: color de la ultima casilla que se ha mirado de lado
	and 00fh		;be3e   ; el papel de la casilla
	cp 000h		;be40
	jr z,prueba_izq_punto		;be42
	ld a,001h		;be44   ; hay pared
	ld (0ee5eh),a		;be46   ; pared_izq: 1 = pared a la izquierda
	ret			;be49
prueba_derecha:
	ld a,(0ee62h)		;be4a   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;be4d
	ret z			;be4e   ; si corre el suelo, no el personaje
	ld a,(0ee45h)		;be4f   ; pers_x: x del personaje
	add a,012h		;be52   ; 18 puntos a la derecha: el ancho del cuerpo
	ld c,a			;be54
	ld a,(0ee44h)		;be55   ; es_rana: 1 = es rana
	dec a			;be58
	jr z,prueba_der_rana		;be59   ; si es rana
	ld a,(0ee46h)		;be5b   ; pers_y: y del personaje
	add a,02eh		;be5e
	ld (0ee4eh),a		;be60   ; prueba_hasta: ultimo punto que se mira
	sub 023h		;be63
	jr prueba_der_empieza		;be65
prueba_der_rana:
	ld a,(0ee46h)		;be67   ; pers_y: y del personaje
	add a,016h		;be6a
	ld (0ee4eh),a		;be6c   ; prueba_hasta: ultimo punto que se mira
	ld a,c			;be6f
	add a,010h		;be70   ; la rana es 16 puntos mas ancha
	ld c,a			;be72
	ld a,(0ee4eh)		;be73   ; prueba_hasta: ultimo punto que se mira
	sub 016h		;be76
prueba_der_empieza:
	ld e,a			;be78
	xor a			;be79
	ld (0ee6ah),a		;be7a   ; pared_der: 1 = pared a la derecha
prueba_der_punto:
	inc e			;be7d
	inc e			;be7e
	inc e			;be7f
	ld a,(0ee4eh)		;be80   ; prueba_hasta: ultimo punto que se mira
	cp e			;be83
	ret m			;be84
	call color_del_punto		;be85   ; A = color de la casilla en x = C, y = E; lo apunta en color_pisado
	ld (0ee6eh),a		;be88   ; color_lado: color de la ultima casilla que se ha mirado de lado
	and 00fh		;be8b
	cp 000h		;be8d
	jr z,prueba_der_punto		;be8f
	ld a,001h		;be91
	ld (0ee6ah),a		;be93   ; pared_der: 1 = pared a la derecha
	ret			;be96
prueba_suelo:		; en_el_aire = 1 si no hay nada bajo los pies
	ld hl,04004h		;be97   ; altura de los pies
	ld a,(0ee45h)		;be9a   ; pers_x: x del personaje
	add a,002h		;be9d
	ld c,a			;be9f
	ld a,(0ee44h)		;bea0   ; es_rana: 1 = es rana
	dec a			;bea3
	jr z,prueba_suelo_rana		;bea4   ; si es rana
	ld a,(0ee46h)		;bea6   ; pers_y: y del personaje
	add a,(hl)			;bea9
	jr prueba_suelo_empieza		;beaa
prueba_suelo_rana:
	ld a,(0ee46h)		;beac   ; pers_y: y del personaje
	add a,019h		;beaf   ; los pies de la rana, 25 puntos mas abajo
prueba_suelo_empieza:
	ld e,a			;beb1
	ld a,c			;beb2
	add a,00eh		;beb3   ; entre x + 2 y x + 16
	ld (0ee4eh),a		;beb5   ; prueba_hasta: ultimo punto que se mira
	ld a,001h		;beb8
	ld (0ee5fh),a		;beba   ; en_el_aire: 1 = no hay suelo bajo los pies
prueba_suelo_punto:
	inc c			;bebd   ; de dos en dos puntos
	inc c			;bebe
	ld a,(0ee4eh)		;bebf   ; prueba_hasta: ultimo punto que se mira
	cp c			;bec2
	ret m			;bec3
	call color_del_punto		;bec4   ; A = color de la casilla en x = C, y = E; lo apunta en color_pisado
	and 00fh		;bec7   ; papel 0: se cae por ahi
	cp 000h		;bec9
	jr z,prueba_suelo_punto		;becb
	xor a			;becd   ; hay suelo
	ld (0ee5fh),a		;bece   ; en_el_aire: 1 = no hay suelo bajo los pies
	ret			;bed1
prueba_techo:
	ld hl,0400bh		;bed2   ; altura de la cabeza
	ld a,(0ee45h)		;bed5   ; pers_x: x del personaje
	ld c,a			;bed8
	ld a,(0ee46h)		;bed9   ; pers_y: y del personaje
	add a,(hl)			;bedc
	ld e,a			;bedd
	ld a,(0ee44h)		;bede   ; es_rana: 1 = es rana
	dec a			;bee1
	jr nz,prueba_techo_empieza		;bee2   ; si no: es rana
	ld a,e			;bee4
	sub (hl)			;bee5   ; la rana, desde su y
	ld e,a			;bee6
prueba_techo_empieza:
	ld a,c			;bee7
	add a,010h		;bee8   ; los 16 puntos de ancho
	ld (0ee4eh),a		;beea   ; prueba_hasta: ultimo punto que se mira
	xor a			;beed
	ld (0ee6ch),a		;beee   ; techo: 1 = techo encima
prueba_techo_punto:
	inc c			;bef1
	inc c			;bef2
	ld a,(0ee4eh)		;bef3   ; prueba_hasta: ultimo punto que se mira
	cp c			;bef6
	ret m			;bef7
	call color_del_punto		;bef8   ; A = color de la casilla en x = C, y = E; lo apunta en color_pisado
	and 00fh		;befb
	cp 000h		;befd
	jr z,prueba_techo_punto		;beff
	ld a,001h		;bf01
	ld (0ee6ch),a		;bf03   ; techo: 1 = techo encima
	ret			;bf06
color_del_punto:		; A = color de la casilla en x = C, y = E; lo apunta en color_pisado
	ld h,e			;bf07
	srl h		;bf08   ; la fila de casillas es la parte alta de la direccion
	srl h		;bf0a
	srl h		;bf0c
	ld a,e			;bf0e
	and 007h		;bf0f   ; la linea dentro de la casilla
	ld l,a			;bf11
	ld a,c			;bf12
	and 0f8h		;bf13   ; la columna, por ocho bytes
	add a,l			;bf15
	di			;bf16
	out (099h),a		;bf17   ; parte baja de la direccion
	ld a,h			;bf19
	add a,020h		;bf1a   ; en la tabla de colores
	and 03fh		;bf1c   ; para leer
	out (099h),a		;bf1e
	ex (sp),hl			;bf20   ; dos esperas para el VDP
	ex (sp),hl			;bf21
	in a,(098h)		;bf22
	ei			;bf24
	ld (0ee6dh),a		;bf25   ; color_pisado: color de la ultima casilla que se ha mirado
	ret			;bf28

; ----------------------------------------------------------------------
; ===== Caer sin haber saltado =====
; ----------------------------------------------------------------------
cae:		; tres puntos por pasada
	ld a,(0ee4fh)		;bf29   ; saltando: 1 = salta
	dec a			;bf2c   ; saltando manda el salto
	ret z			;bf2d   ; si salta
	xor a			;bf2e
	ld (0ee52h),a		;bf2f   ; anda_der: 1 = anda a la derecha
	ld (0ee53h),a		;bf32   ; anda_izq: 1 = anda a la izquierda
	ld a,(0ee5ah)		;bf35   ; cayendo: 1 = cae sin haber saltado
	dec a			;bf38   ; ya venia cayendo
	jr z,cae_baja		;bf39   ; si cae sin haber saltado
	ld a,001h		;bf3b
	ld (0ee5ah),a		;bf3d   ; cayendo: 1 = cae sin haber saltado
	ld (0ee54h),a		;bf40   ; el tono, hacia el grave
	call salto_sonido_salto		;bf43   ; sonido_salto
	ld a,(0ee44h)		;bf46   ; es_rana: 1 = es rana
	dec a			;bf49
	jr nz,cae_caballero		;bf4a   ; si no: es rana
	ld b,010h		;bf4c   ; la rana encogida
	ld c,040h		;bf4e
	call postura_rana		;bf50   ; B = dibujo a la derecha, C = a la izquierda
	jr cae_baja		;bf53
cae_caballero:
	ld a,06ch		;bf55   ; postura de caer
	ld (0ee51h),a		;bf57   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;bf5a   ; cabeza, torso y piernas: tres dibujos seguidos
cae_baja:
	call salto_tono_salto		;bf5d   ; tono_salto
	ld a,(0ee46h)		;bf60   ; pers_y: y del personaje
	add a,003h		;bf63
	ld (0ee46h),a		;bf65   ; pers_y: y del personaje
	call prueba_suelo		;bf68   ; en_el_aire = 1 si no hay nada bajo los pies
	ld a,(0ee5fh)		;bf6b   ; en_el_aire: 1 = no hay suelo bajo los pies
	dec a			;bf6e
	jr z,cae_pinta		;bf6f   ; si no hay suelo bajo los pies
	ld a,(0ee46h)		;bf71   ; pers_y: y del personaje
	sub 002h		;bf74   ; ha tocado suelo: sube dos de los tres
	ld (0ee46h),a		;bf76   ; pers_y: y del personaje
cae_pinta:
	ld a,(0ee46h)		;bf79   ; pers_y: y del personaje
	push af			;bf7c
	ld a,(0ee44h)		;bf7d   ; es_rana: 1 = es rana
	dec a			;bf80
	jr z,cae_pinta_rana		;bf81   ; si es rana
	pop af			;bf83
	call pon_y_caballero		;bf84   ; cabeza arriba; torso y piernas, 16 y 32 puntos mas abajo
	jr cae_llega		;bf87
cae_pinta_rana:
	pop af			;bf89
	call pon_y_rana		;bf8a   ; dos filas de 16 puntos
cae_llega:
	call prueba_suelo		;bf8d   ; en_el_aire = 1 si no hay nada bajo los pies
	ld a,(0ee5fh)		;bf90   ; en_el_aire: 1 = no hay suelo bajo los pies
	dec a			;bf93
	call nz,aterriza		;bf94   ; si no: no hay suelo bajo los pies
	ret			;bf97
aterriza:
	xor a			;bf98
	ld (0ee5ah),a		;bf99   ; cayendo: 1 = cae sin haber saltado
	ld a,(0ee44h)		;bf9c   ; es_rana: 1 = es rana
	dec a			;bf9f
	jr z,aterriza_rana		;bfa0   ; si es rana
	ld a,018h		;bfa2   ; postura de pie
	ld (0ee51h),a		;bfa4   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;bfa7   ; cabeza, torso y piernas: tres dibujos seguidos
	jr aterriza_silencio		;bfaa
aterriza_rana:
	ld b,000h		;bfac
	ld c,030h		;bfae
	call postura_rana		;bfb0   ; B = dibujo a la derecha, C = a la izquierda
aterriza_silencio:		; corta el sonido de caer
	ld a,(0eec2h)		;bfb3   ; num_sala: sala actual
	cp 01ch		;bfb6   ; con musica no se toca el PSG
	ret z			;bfb8
	cp 01dh		;bfb9
	ret z			;bfbb
	ld hl,0bfc4h		;bfbc   ; -> DATA_psg_aterriza | registros 2 a 13; el ultimo se lee ya de la instruccion siguiente
	ld a,002h		;bfbf
	jp escribe_psg		;bfc1   ; HL = registros 2 a 13, sin el 8

; ----------------------------------------------------------------------
; DATOS psg_aterriza: Registros 2 a 7 y 9 a 12 al llegar al suelo. escribe_psg
;   pide uno mas, el 13, y lee el primer byte de espera_a (0xF5)
;   0xbfc4..0xbfce  (10 bytes)
DATA_psg_aterriza:
	defb 000h,000h,000h,000h,000h,0feh,000h,000h,001h,009h	; bfc4  ..........

; ======================================================================
; CODIGO 0xbfce..0xbfdb  (13 bytes)
; ======================================================================


espera_a:		; A por diez vueltas
	push af			;bfce
espera_a_fuera:
	push af			;bfcf
	ld a,00ah		;bfd0
espera_a_dentro:
	dec a			;bfd2
	jr nz,espera_a_dentro		;bfd3
	pop af			;bfd5
	dec a			;bfd6
	jr nz,espera_a_fuera		;bfd7
	pop af			;bfd9
	ret			;bfda

; ----------------------------------------------------------------------
; DATOS salto_caballero: Las 40 parejas del salto del caballero: avance y
;   subida (con signo)
;   0xbfdb..0xc02b  (80 bytes)
DATA_salto_caballero:
	defb 002h,002h	; bfdb
	defb 002h,002h	; bfdd
	defb 002h,002h	; bfdf
	defb 002h,002h	; bfe1
	defb 002h,004h	; bfe3
	defb 002h,004h	; bfe5
	defb 002h,004h	; bfe7
	defb 002h,004h	; bfe9
	defb 002h,004h	; bfeb
	defb 002h,004h	; bfed
	defb 002h,002h	; bfef
	defb 002h,002h	; bff1
	defb 002h,002h	; bff3
	defb 002h,002h	; bff5
	defb 002h,002h	; bff7
	defb 002h,000h	; bff9
	defb 002h,000h	; bffb
	defb 002h,000h	; bffd
	defb 002h,000h	; bfff
	defb 002h,000h	; c001
	defb 002h,000h	; c003
	defb 002h,000h	; c005
	defb 002h,000h	; c007
	defb 002h,000h	; c009
	defb 002h,0fch	; c00b
	defb 002h,0fch	; c00d
	defb 002h,0fch	; c00f
	defb 002h,0fch	; c011
	defb 002h,0fch	; c013
	defb 002h,0fch	; c015
	defb 002h,0feh	; c017
	defb 002h,0feh	; c019
	defb 002h,0feh	; c01b
	defb 002h,0feh	; c01d
	defb 002h,0feh	; c01f
	defb 002h,0feh	; c021
	defb 002h,0feh	; c023
	defb 002h,0feh	; c025
	defb 002h,0feh	; c027
	defb 002h,0feh	; c029

; ----------------------------------------------------------------------
; DATOS salto_rana: Las de la rana: 42 parejas
;   0xc02b..0xc07f  (84 bytes)
DATA_salto_rana:
	defb 002h,004h	; c02b
	defb 002h,004h	; c02d
	defb 002h,004h	; c02f
	defb 002h,004h	; c031
	defb 002h,004h	; c033
	defb 002h,004h	; c035
	defb 002h,004h	; c037
	defb 002h,004h	; c039
	defb 002h,004h	; c03b
	defb 002h,002h	; c03d
	defb 002h,002h	; c03f
	defb 002h,002h	; c041
	defb 002h,002h	; c043
	defb 002h,002h	; c045
	defb 002h,002h	; c047
	defb 002h,002h	; c049
	defb 002h,000h	; c04b
	defb 002h,000h	; c04d
	defb 002h,000h	; c04f
	defb 002h,000h	; c051
	defb 002h,000h	; c053
	defb 002h,000h	; c055
	defb 002h,000h	; c057
	defb 002h,000h	; c059
	defb 002h,000h	; c05b
	defb 002h,000h	; c05d
	defb 002h,000h	; c05f
	defb 002h,0feh	; c061
	defb 002h,0feh	; c063
	defb 002h,0feh	; c065
	defb 002h,0feh	; c067
	defb 002h,0feh	; c069
	defb 002h,0feh	; c06b
	defb 002h,0fch	; c06d
	defb 002h,0fch	; c06f
	defb 002h,0fch	; c071
	defb 002h,0fch	; c073
	defb 002h,0fch	; c075
	defb 002h,0fch	; c077
	defb 002h,0fch	; c079
	defb 002h,0fch	; c07b
	defb 002h,0fch	; c07d

; ======================================================================
; CODIGO 0xc07f..0xc52a  (1195 bytes)
; ======================================================================


carga_salidas:		; copia a su sitio la ficha de la sala
	ld hl,08540h		;c07f   ; -> DATA_salidas | diez bytes por sala
	ld de,0000ah		;c082
	ld b,01eh		;c085   ; 30 salas
	ld a,(0eec2h)		;c087   ; num_sala: sala actual
busca_salidas:
	dec a			;c08a
	jr z,copia_salidas		;c08b
	add hl,de			;c08d
	djnz busca_salidas		;c08e
copia_salidas:
	ld de,07db3h		;c090   ; -> DATA_zona_salidas | sala_izq: sala a la izquierda
	ld bc,0000ah		;c093
	ldir		;c096
	ld a,(07dbah)		;c098   ; anima_cuantos: dibujos animados de la sala: 0, 1 o 2
	cp 000h		;c09b   ; sin animacion
	ret z			;c09d
	ld a,(07dbbh)		;c09e   ; anima_cuadros: cuadros del primero: 2 o 4
	ld h,a			;c0a1   ; su direccion, primero el byte alto
	ld a,(07dbch)		;c0a2   ; anima_donde: donde va en la VRAM el primero
	ld l,a			;c0a5
	ld de,07dbah		;c0a6   ; anima_cuantos: dibujos animados de la sala: 0, 1 o 2
	ld bc,00011h		;c0a9   ; 17 bytes, aunque la ficha sea mas corta
	ldir		;c0ac
	ret			;c0ae

; ----------------------------------------------------------------------
; ===== La rana =====
; ----------------------------------------------------------------------
rana_derecha:		; como anda_derecha
	ld de,0ee45h		;c0af   ; pers_x: x del personaje
	ld a,(0ee62h)		;c0b2   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c0b5
	jr nz,rana_derecha_x		;c0b6   ; si no: corre el suelo, no el personaje
	push de			;c0b8
	call corre_suelo_izq		;c0b9   ; el personaje anda a la derecha: cinco filas corren un punto a la izquierda
	pop de			;c0bc
	ld a,(0ee62h)		;c0bd   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c0c0
	jr z,rana_derecha_fin		;c0c1   ; si corre el suelo, no el personaje
rana_derecha_x:
	ld a,(0ee6ah)		;c0c3   ; pared_der: 1 = pared a la derecha
	dec a			;c0c6   ; pared
	jr z,rana_derecha_pared		;c0c7   ; si pared a la derecha
	ld a,(de)			;c0c9
	inc a			;c0ca
	ld (de),a			;c0cb
	call pon_x_rana		;c0cc   ; dos columnas de 16 puntos
rana_derecha_fin:
	call anima_rana		;c0cf   ; dos posturas a cada lado
	call pon_dibujo_rana		;c0d2   ; cuatro dibujos seguidos
	call rana_sigue_andando		;c0d5   ; como sigue_andando
	jp prueba_derecha		;c0d8
rana_derecha_pared:
	xor a			;c0db
	ld (0ee6ah),a		;c0dc   ; pared_der: 1 = pared a la derecha
	jr rana_derecha_fin		;c0df
anima_rana:		; dos posturas a cada lado
	ld hl,0ee56h		;c0e1   ; cuenta_postura: pasadas con la misma postura
	inc (hl)			;c0e4
	ld a,(hl)			;c0e5
	cp 002h		;c0e6
	ret nz			;c0e8
	ld (hl),000h		;c0e9
	ld hl,0ee51h		;c0eb   ; pers_dibujo: postura del personaje
	ld a,(0ee43h)		;c0ee   ; mira_izq: 1 = mira a la izquierda
	dec a			;c0f1
	jr z,anima_rana_izq		;c0f2   ; si mira a la izquierda
	ld a,(hl)			;c0f4
	cp 010h		;c0f5
	jr z,anima_rana_der_0		;c0f7
	ld (hl),010h		;c0f9   ; encogida
	ret			;c0fb
anima_rana_der_0:
	ld (hl),000h		;c0fc
	jp salto_sonido_paso		;c0fe   ; sonido_paso
anima_rana_izq:
	ld a,(hl)			;c101
	cp 040h		;c102
	jr z,anima_rana_izq_0		;c104
	ld (hl),040h		;c106
	ret			;c108
anima_rana_izq_0:
	ld (hl),030h		;c109
	jp salto_sonido_paso		;c10b   ; sonido_paso
rana_sigue_andando:		; como sigue_andando
	ld hl,0ee57h		;c10e   ; cuenta_mando: pasadas desde que miro el mando
	inc (hl)			;c111
	ld a,(hl)			;c112
	cp 002h		;c113
	ret nz			;c115
	ld (hl),000h		;c116
	ld a,(0ee5fh)		;c118   ; en_el_aire: 1 = no hay suelo bajo los pies
	dec a			;c11b
	jr z,rana_para		;c11c   ; si no hay suelo bajo los pies
	ld a,(0ee42h)		;c11e   ; mando: 0 cursores, 1 joystick, 3 demostracion
	exx			;c121
	call 000d5h		;c122   ; BIOS GTSTCK - Returns the joystick status
	exx			;c125
	cp 003h		;c126
	jr z,rana_sigue_der		;c128
	cp 007h		;c12a
	jr z,rana_sigue_izq		;c12c
rana_para:
	call para_de_andar		;c12e
	ld b,000h		;c131
	ld c,030h		;c133
	jp postura_rana		;c135   ; B = dibujo a la derecha, C = a la izquierda
rana_sigue_der:
	ld a,(0ee52h)		;c138   ; anda_der: 1 = anda a la derecha
	dec a			;c13b
	jr nz,rana_para		;c13c   ; si no: anda a la derecha
	ret			;c13e
rana_sigue_izq:
	ld a,(0ee53h)		;c13f   ; anda_izq: 1 = anda a la izquierda
	dec a			;c142
	jr nz,rana_para		;c143   ; si no: anda a la izquierda
	ret			;c145
rana_izquierda:
	ld de,0ee45h		;c146   ; pers_x: x del personaje
	ld a,(0ee62h)		;c149   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c14c
	jr nz,rana_izquierda_x		;c14d   ; si no: corre el suelo, no el personaje
	push de			;c14f
	call corre_suelo_der		;c150   ; lo mismo andando a la izquierda
	pop de			;c153
	ld a,(0ee62h)		;c154   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c157
	jr z,rana_izquierda_fin		;c158   ; si corre el suelo, no el personaje
rana_izquierda_x:
	ld a,(0ee5eh)		;c15a   ; pared_izq: 1 = pared a la izquierda
	dec a			;c15d   ; pared
	jr z,rana_izquierda_pared		;c15e   ; si pared a la izquierda
	ld a,(de)			;c160
	dec a			;c161
	ld (de),a			;c162
	call pon_x_rana		;c163   ; dos columnas de 16 puntos
rana_izquierda_fin:
	call anima_rana		;c166   ; dos posturas a cada lado
	call pon_dibujo_rana		;c169   ; cuatro dibujos seguidos
	call rana_sigue_andando		;c16c   ; como sigue_andando
	jp prueba_izquierda		;c16f
rana_izquierda_pared:
	xor a			;c172
	ld (0ee5eh),a		;c173   ; pared_izq: 1 = pared a la izquierda
	jr rana_izquierda_fin		;c176
pon_dibujo_rana:		; cuatro dibujos seguidos
	ld hl,01b22h		;c178   ; atributos del sprite 8 (dibujo)
	ld de,00004h		;c17b
	ld b,004h		;c17e
	ld a,(0ee51h)		;c180   ; pers_dibujo: postura del personaje
pon_dibujo_rana_bucle:
	call 0004dh		;c183   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;c186
	add a,004h		;c187
	djnz pon_dibujo_rana_bucle		;c189
	ret			;c18b
pon_x_rana:		; dos columnas de 16 puntos
	ld hl,01b21h		;c18c   ; atributos del sprite 8 (x)
	ld de,00004h		;c18f
	call 0004dh		;c192   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;c195
	add a,010h		;c196
	call 0004dh		;c198   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;c19b
	sub 010h		;c19c
	call 0004dh		;c19e   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;c1a1
	add a,010h		;c1a2
	call 0004dh		;c1a4   ; BIOS WRTVRM - Writes data in VRAM
	ret			;c1a7
pon_y_rana:		; dos filas de 16 puntos
	ld hl,01b20h		;c1a8   ; atributos del sprite 8 (y)
	ld de,00004h		;c1ab
	call 0004dh		;c1ae   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;c1b1
	add a,000h		;c1b2
	call 0004dh		;c1b4   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;c1b7
	add a,010h		;c1b8
	call 0004dh		;c1ba   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;c1bd
	add a,000h		;c1be
	call 0004dh		;c1c0   ; BIOS WRTVRM - Writes data in VRAM
	ret			;c1c3

; ----------------------------------------------------------------------
; ===== Dibujos de fondo que se mueven =====
; ----------------------------------------------------------------------
anima_fondo:		; plantas, antorchas y velas: hasta dos por sala
	ld a,(07dbah)		;c1c4   ; anima_cuantos: dibujos animados de la sala: 0, 1 o 2
	cp 000h		;c1c7   ; esta sala no tiene
	ret z			;c1c9
	dec a			;c1ca
	jr z,anima_primero		;c1cb
	call anima_segundo		;c1cd   ; el segundo dibujo
anima_primero:
	ld hl,07dc3h		;c1d0   ; anima_cuenta: pasadas del primero
	inc (hl)			;c1d3
	ld a,(hl)			;c1d4
	cp 003h		;c1d5   ; cada tres pasadas
	ret nz			;c1d7
	ld bc,07dc2h		;c1d8   ; por que cuadro va
	ld (hl),000h		;c1db
	ld de,(07dbch)		;c1dd   ; anima_donde: donde va en la VRAM el primero
	ld a,(07dbbh)		;c1e1   ; anima_cuadros: cuadros del primero: 2 o 4
	cp 004h		;c1e4   ; de cuatro cuadros
	jr z,anima_de_cuatro		;c1e6
	ld a,(bc)			;c1e8
	dec a			;c1e9
	jr z,anima_cuadro_b		;c1ea
	ld hl,(07dbeh)		;c1ec   ; anima_dib_a: primer cuadro
	ld a,001h		;c1ef
	ld (bc),a			;c1f1
	jr anima_va		;c1f2
anima_cuadro_b:
	ld hl,(07dc0h)		;c1f4   ; anima_dib_b: segundo cuadro
	ld a,002h		;c1f7
	ld (bc),a			;c1f9
anima_va:
	jp pinta_cuadro		;c1fa   ; HL = dibujo, DE = donde; antes mira si toca al personaje
anima_de_cuatro:
	ld a,(bc)			;c1fd
	dec a			;c1fe
	jr z,anima_4_b		;c1ff
	dec a			;c201
	jr z,anima_4_c		;c202
	dec a			;c204
	jr z,anima_4_d		;c205
	ld hl,(07dbeh)		;c207   ; anima_dib_a: primer cuadro
	ld a,001h		;c20a
	ld (bc),a			;c20c
	jr anima_4_va		;c20d
anima_4_b:
	ld hl,(07dc0h)		;c20f   ; anima_dib_b: segundo cuadro
	ld a,002h		;c212
	ld (bc),a			;c214
	jr anima_4_va		;c215
anima_4_c:
	ld hl,(07dc4h)		;c217   ; anima_dib_c: tercer cuadro, o el segundo del otro dibujo
	ld a,003h		;c21a
	ld (bc),a			;c21c
	jr anima_4_va		;c21d
anima_4_d:
	ld hl,(07dc6h)		;c21f   ; anima_dib_d: cuarto cuadro, o el primero del otro dibujo
	ld a,004h		;c222
	ld (bc),a			;c224
anima_4_va:
	jp pinta_cuadro		;c225   ; HL = dibujo, DE = donde; antes mira si toca al personaje
anima_segundo:		; cada dos pasadas
	ld hl,07dcbh		;c228   ; anima_cuenta_2: pasadas del segundo
	inc (hl)			;c22b
	ld a,(hl)			;c22c
	cp 002h		;c22d
	ret nz			;c22f
	ld (hl),000h		;c230
	ld de,(07dc8h)		;c232   ; anima_donde_2: donde va en la VRAM el segundo
	ld bc,07dcah		;c236   ; anima_cual_2: cuadro puesto del segundo
	ld a,(bc)			;c239
	dec a			;c23a
	jr z,anima_segundo_b		;c23b
	ld hl,(07dc6h)		;c23d   ; anima_dib_d: cuarto cuadro, o el primero del otro dibujo
	ld a,001h		;c240
	ld (bc),a			;c242
	jr pinta_cuadro		;c243
anima_segundo_b:
	ld hl,(07dc4h)		;c245   ; anima_dib_c: tercer cuadro, o el segundo del otro dibujo
	ld a,002h		;c248
	ld (bc),a			;c24a
pinta_cuadro:		; HL = dibujo, DE = donde; antes mira si toca al personaje
	ld b,000h		;c24b
	ld c,(hl)			;c24d
	inc hl			;c24e
	ld a,(hl)			;c24f
	inc hl			;c250
	call toca_dibujo		;c251   ; el dibujo animado mata: D = fila, E = x, A = filas, C = ancho
	jp salto_pinta_filas		;c254   ; pinta_filas_2

; ----------------------------------------------------------------------
; ===== Los enemigos =====
; ----------------------------------------------------------------------
mueve_enemigos:		; en las salas de suelo fijo, todos
	ld ix,04dc1h		;c257
	ld a,(07db8h)		;c25b   ; suelo_hierba: pagina de la VRAM de la fila de hierba; 0 = el suelo no corre
	cp 000h		;c25e   ; en las de suelo movil los lleva enemigos_de_paso
	ret nz			;c260
	ld a,(ix-001h)		;c261   ; cuantos hay
mueve_enemigo:
	push af			;c264
	push ix		;c265
	call pasos_enemigo		;c267   ; tantos pasos por pasada como su velocidad
	pop ix		;c26a
	ld a,(0ee5dh)		;c26c   ; muerto: 1 = lo ha matado algo
	dec a			;c26f   ; si uno lo ha tocado, no sigue
	jr nz,siguiente_enemigo		;c270   ; si no: lo ha matado algo
	pop af			;c272
	ret			;c273
siguiente_enemigo:
	pop af			;c274
	dec a			;c275
	ret z			;c276
	ld de,0000dh		;c277   ; 13 bytes por enemigo
	add ix,de		;c27a
	jr mueve_enemigo		;c27c
pasos_enemigo:		; tantos pasos por pasada como su velocidad
	ld b,(ix+00ch)		;c27e
pasos_enemigo_bucle:
	push bc			;c281
	call paso_enemigo		;c282   ; anima, choca y mueve un punto
	pop bc			;c285
	djnz pasos_enemigo_bucle		;c286
	ret			;c288
paso_enemigo:		; anima, choca y mueve un punto
	inc (ix+002h)		;c289   ; pasadas desde el ultimo cambio de dibujo
	ld a,(ix+002h)		;c28c
	cp (ix+00ah)		;c28f   ; su ritmo
	jr nz,choca_enemigo		;c292
	ld (ix+002h),000h		;c294
	ld a,(ix+004h)		;c298
	cp (ix+009h)		;c29b   ; mismos dibujos a los dos lados
	jr z,anima_vaiven		;c29e
	ld a,(ix+003h)		;c2a0
	cp (ix+008h)		;c2a3   ; ultimo cuadro
	jr z,anima_primer_cuadro		;c2a6
	inc (ix+003h)		;c2a8
	jr choca_enemigo		;c2ab
anima_vaiven:		; adelante y atras por los cuadros
	ld a,(0ee60h)		;c2ad   ; vaiven: 1 = los cuadros del enemigo van hacia atras
	dec a			;c2b0
	jr nz,anima_vaiven_sube		;c2b1   ; si no: los cuadros del enemigo van hacia atras
	dec (ix+003h)		;c2b3
	ld a,(ix+003h)		;c2b6
	dec a			;c2b9
	jr nz,choca_enemigo		;c2ba
	xor a			;c2bc
	ld (0ee60h),a		;c2bd   ; vaiven: 1 = los cuadros del enemigo van hacia atras
	jr choca_enemigo		;c2c0
anima_vaiven_sube:
	inc (ix+003h)		;c2c2
	ld a,(ix+003h)		;c2c5
	cp (ix+008h)		;c2c8
	jr nz,choca_enemigo		;c2cb
	ld a,001h		;c2cd
	ld (0ee60h),a		;c2cf   ; vaiven: 1 = los cuadros del enemigo van hacia atras
	jr choca_enemigo		;c2d2
anima_primer_cuadro:
	ld (ix+003h),001h		;c2d4
choca_enemigo:
	call atributos_enemigo		;c2d8   ; HL = atributos de su primer sprite
	push hl			;c2db
	call toca_personaje		;c2dc   ; toca al personaje?
	pop hl			;c2df
	ld a,(0ee44h)		;c2e0   ; es_rana: 1 = es rana
	dec a			;c2e3   ; la rana no lleva espada
	jr z,dibuja_enemigo		;c2e4   ; si es rana
	call 0004ah		;c2e6   ; BIOS RDVRM - Reads the content of VRAM
	cp 0d1h		;c2e9   ; ya estaba muerto
	ret z			;c2eb
	push hl			;c2ec
	call salto_espada_da		;c2ed   ; le da la espada?
	pop hl			;c2f0
	ld a,(0ee64h)		;c2f1   ; espada_acierta: 1 = la espada toca al enemigo
	dec a			;c2f4
	jr nz,dibuja_enemigo		;c2f5   ; si no: la espada toca al enemigo
quita_enemigo:		; sus sprites, fuera de la pantalla hasta que se vuelva a entrar
	ld b,(ix+00bh)		;c2f7
	ld de,00004h		;c2fa
	ld a,0d1h		;c2fd
quita_enemigo_bucle:
	call 0004dh		;c2ff   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;c302
	djnz quita_enemigo_bucle		;c303
	ret			;c305
dibuja_enemigo:		; dibujo = base + (cuadro - 1) x 4 por sprite
	ld b,(ix+003h)		;c306
	ld a,(ix+004h)		;c309
	dec b			;c30c
	jr z,enemigo_mueve		;c30d
	ld c,(ix+00bh)		;c30f
	ld d,004h		;c312   ; de un sprite
	dec c			;c314
	jr z,enemigo_cuadro		;c315
	ld d,008h		;c317   ; de dos
	dec c			;c319
	jr z,enemigo_cuadro		;c31a
	ld d,010h		;c31c   ; de cuatro
enemigo_cuadro:
	add a,d			;c31e
	djnz enemigo_cuadro		;c31f
enemigo_mueve:
	push hl			;c321
	inc hl			;c322
	inc hl			;c323
	call pon_dibujo_enemigo		;c324   ; C sprites con dibujos seguidos
	pop hl			;c327
	ld a,(ix+001h)		;c328
	cp 002h		;c32b   ; en diagonal
	jp z,enemigo_diagonal		;c32d   ; rebota en un rectangulo; cuatro sentidos
	ld a,(ix+000h)		;c330
	dec a			;c333   ; va hacia el maximo o vuelve?
	jr z,enemigo_vuelve		;c334
	ld a,(ix+001h)		;c336
	dec a			;c339   ; eje 0: x; eje 1: y, que ninguna sala usa
	jr z,enemigo_suma		;c33a
	inc hl			;c33c
enemigo_suma:
	call 0004ah		;c33d   ; BIOS RDVRM - Reads the content of VRAM
	cp (ix+006h)		;c340   ; su maximo
	jr z,enemigo_da_vuelta		;c343
	inc a			;c345
	jp enemigo_pon		;c346   ; en x o en y
enemigo_da_vuelta:
	ld (ix+000h),001h		;c349
	jr cambia_dibujos		;c34d
enemigo_vuelve:
	ld a,(ix+001h)		;c34f
	dec a			;c352
	jr z,enemigo_resta		;c353
	inc hl			;c355
enemigo_resta:
	call 0004ah		;c356   ; BIOS RDVRM - Reads the content of VRAM
	cp (ix+007h)		;c359   ; su minimo
	jr z,enemigo_da_vuelta_2		;c35c
	dec a			;c35e
	jp enemigo_pon		;c35f   ; en x o en y
enemigo_da_vuelta_2:
	ld (ix+000h),000h		;c362
cambia_dibujos:		; cada sentido tiene los suyos: se intercambian
	ld a,(ix+009h)		;c366
	ld c,(ix+004h)		;c369
	ld (ix+009h),c		;c36c
	ld (ix+004h),a		;c36f
	ret			;c372
enemigo_pon:		; en x o en y
	ld c,(ix+00bh)		;c373
	ld de,00004h		;c376
	ld b,(ix+001h)		;c379
	dec b			;c37c
	jp nz,salto_pon_x		;c37d   ; pon_x_enemigo
pon_dibujo_enemigo:		; C sprites con dibujos seguidos
	ld c,(ix+00bh)		;c380
	ld de,00004h		;c383
	call 0004dh		;c386   ; BIOS WRTVRM - Writes data in VRAM
	dec c			;c389
	ret z			;c38a
	add hl,de			;c38b
	add a,004h		;c38c
	call 0004dh		;c38e   ; BIOS WRTVRM - Writes data in VRAM
	dec c			;c391
	ret z			;c392
	add hl,de			;c393
	add a,004h		;c394
	call 0004dh		;c396   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;c399
	add a,004h		;c39a
	jp 0004dh		;c39c   ; BIOS WRTVRM - Writes data in VRAM
cambia_dibujos_diagonal:		; carga los dibujos del otro lado encima
	ld a,(07db7h)		;c39f   ; cambia_dibujos: 1 = el enemigo en diagonal cambia de dibujos al girar
	dec a			;c3a2
	jr nz,cambia_dibujos_diag_2		;c3a3   ; si no: el enemigo en diagonal cambia de dibujos al girar
	ld de,03be0h		;c3a5   ; detras de los del caballero
	ld bc,00280h		;c3a8
	jp 0005ch		;c3ab   ; BIOS LDIRVM - Block transfers to VRAM from memory
cambia_dibujos_diag_2:
	ld a,(ix+00fh)		;c3ae
	add a,002h		;c3b1   ; si el sentido nuevo es el contrario del que traia, no cambia
	cp (ix+000h)		;c3b3
	ret z			;c3b6
	sub 004h		;c3b7
	cp (ix+000h)		;c3b9
	ret z			;c3bc
	jp cambia_dibujos		;c3bd   ; cada sentido tiene los suyos: se intercambian
enemigo_diagonal:		; rebota en un rectangulo; cuatro sentidos
	call 0004ah		;c3c0   ; BIOS RDVRM - Reads the content of VRAM
	ld b,a			;c3c3
	inc hl			;c3c4
	call 0004ah		;c3c5   ; BIOS RDVRM - Reads the content of VRAM
	ld c,a			;c3c8
	ld de,00004h		;c3c9
	ld a,(ix+000h)		;c3cc
	ld (ix+00fh),a		;c3cf
	dec a			;c3d2   ; 1: arriba y a la derecha
	jr z,diagonal_1		;c3d3
	dec a			;c3d5   ; 2: arriba y a la izquierda
	jr z,diagonal_2		;c3d6
	dec a			;c3d8   ; 3: abajo y a la derecha
	jr z,diagonal_3		;c3d9
	inc b			;c3db   ; 0 o 4: abajo y a la izquierda
	dec c			;c3dc
	ld a,b			;c3dd
	cp (ix+00eh)		;c3de   ; borde de abajo
	jr z,diagonal_pon_2		;c3e1
	ld a,c			;c3e3
	cp (ix+007h)		;c3e4   ; borde izquierdo
	jr z,diagonal_pon_3		;c3e7
	jr diagonal_mueve		;c3e9
diagonal_3:
	inc b			;c3eb
	inc c			;c3ec
	ld a,b			;c3ed
	cp (ix+00eh)		;c3ee
	jr z,diagonal_pon_1		;c3f1
	ld a,c			;c3f3
	cp (ix+006h)		;c3f4   ; borde derecho
	jr z,diagonal_pon_4		;c3f7
	jr diagonal_mueve		;c3f9
diagonal_1:
	dec b			;c3fb
	inc c			;c3fc
	ld a,b			;c3fd
	cp (ix+00dh)		;c3fe   ; borde de arriba
	jr z,diagonal_pon_3		;c401
	ld a,c			;c403
	cp (ix+006h)		;c404
	jr z,diagonal_pon_2		;c407
	jr diagonal_mueve		;c409
diagonal_2:
	dec b			;c40b
	dec c			;c40c
	ld a,b			;c40d
	cp (ix+00dh)		;c40e
	jr z,diagonal_pon_4		;c411
	ld a,c			;c413
	cp (ix+007h)		;c414
	jr z,diagonal_pon_1		;c417
	jr diagonal_mueve		;c419
diagonal_pon_3:
	ld (ix+000h),003h		;c41b
	ld hl,05640h		;c41f   ; -> DATA_spr_volador_der | dibujos volando a la derecha
	jp cambia_dibujos_diagonal		;c422   ; carga los dibujos del otro lado encima
diagonal_pon_4:
	ld (ix+000h),004h		;c425
	ld hl,053c0h		;c429   ; -> DATA_spr_volador_izq | dibujos volando a la izquierda
	jp cambia_dibujos_diagonal		;c42c   ; carga los dibujos del otro lado encima
diagonal_pon_1:
	ld (ix+000h),001h		;c42f
	ld hl,05640h		;c433   ; -> DATA_spr_volador_der
	jp cambia_dibujos_diagonal		;c436   ; carga los dibujos del otro lado encima
diagonal_pon_2:
	ld (ix+000h),002h		;c439
	ld hl,053c0h		;c43d   ; -> DATA_spr_volador_izq
	jp cambia_dibujos_diagonal		;c440   ; carga los dibujos del otro lado encima
diagonal_mueve:
	ld a,c			;c443
	ld c,(ix+00bh)		;c444
	push hl			;c447
	call salto_pon_x		;c448   ; pon_x_enemigo
	pop hl			;c44b
	ld a,b			;c44c
	ld c,(ix+00bh)		;c44d
	dec hl			;c450
	jp salto_pon_y		;c451   ; pon_y_enemigo
iguala_ritmo:		; si el personaje no se mueve, gasta el tiempo que ahorra
	ld a,(0ee62h)		;c454   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c457
	jr nz,iguala_ritmo_2		;c458   ; si no: corre el suelo, no el personaje
	ld a,(0ee52h)		;c45a   ; anda_der: 1 = anda a la derecha
	dec a			;c45d
	ret z			;c45e   ; si anda a la derecha
	ld a,(0ee53h)		;c45f   ; anda_izq: 1 = anda a la izquierda
	dec a			;c462
	ret z			;c463   ; si anda a la izquierda
	ld a,(0ee58h)		;c464   ; salto_en_marcha: 1 = en pleno salto
	dec a			;c467
	ret z			;c468   ; si en pleno salto
iguala_ritmo_2:
	ld a,(0eec2h)		;c469   ; num_sala: sala actual
	cp 014h		;c46c   ; en la sala 0x14 el muro ya gasta bastante
	ret z			;c46e
	ld b,018h		;c46f   ; 24 vueltas de 130
iguala_fuera:
	push bc			;c471
	ld a,082h		;c472
iguala_dentro:
	push af			;c474
	pop af			;c475
	dec a			;c476
	jr nz,iguala_dentro		;c477
	pop bc			;c479
	djnz iguala_fuera		;c47a
	ret			;c47c

; ----------------------------------------------------------------------
; ===== El salto de la rana =====
; ----------------------------------------------------------------------
salta_rana:		; las mismas tres fases que salta
	ld a,(0ee4bh)		;c47d   ; en_el_salto: 1 = ha despegado
	dec a			;c480
	jr z,salta_rana_aire		;c481   ; si ha despegado
	ld b,010h		;c483   ; dibujos a la derecha
	ld c,040h		;c485   ; y a la izquierda
	call postura_rana		;c487   ; B = dibujo a la derecha, C = a la izquierda
	ld a,(0ee5bh)		;c48a   ; cuenta_agachado: pasadas agachado antes o despues del salto
	inc a			;c48d
	ld (0ee5bh),a		;c48e   ; cuenta_agachado: pasadas agachado antes o despues del salto
	cp 004h		;c491   ; cuatro pasadas encogida
	jr nz,salta_rana_espera		;c493
	ld b,020h		;c495   ; estirada
	ld c,050h		;c497
	call postura_rana		;c499   ; B = dibujo a la derecha, C = a la izquierda
	call empieza_salto		;c49c   ; 40 pasos sacados de una tabla
salta_rana_aire:
	ld a,(0ee4ch)		;c49f   ; salto_queda: pasos que le quedan al salto
	cp 003h		;c4a2
	call z,alarga_caida		;c4a4   ; vuelve cinco pasos atras en la tabla
	ld a,(0ee4ch)		;c4a7   ; salto_queda: pasos que le quedan al salto
	dec a			;c4aa
	jr nz,salta_rana_avanza		;c4ab
	xor a			;c4ad
	ld (0ee58h),a		;c4ae   ; salto_en_marcha: 1 = en pleno salto
	ld b,010h		;c4b1
	ld c,040h		;c4b3
	call postura_rana		;c4b5   ; B = dibujo a la derecha, C = a la izquierda
	ld a,(0ee5bh)		;c4b8   ; cuenta_agachado: pasadas agachado antes o despues del salto
	inc a			;c4bb
	ld (0ee5bh),a		;c4bc   ; cuenta_agachado: pasadas agachado antes o despues del salto
	cp 004h		;c4bf
	jr nz,salta_rana_espera		;c4c1
	call acaba_salto		;c4c3
	ld b,000h		;c4c6
	ld c,030h		;c4c8
postura_rana:		; B = dibujo a la derecha, C = a la izquierda
	ld a,(0ee43h)		;c4ca   ; mira_izq: 1 = mira a la izquierda
	dec a			;c4cd
	jr z,postura_rana_izq		;c4ce   ; si mira a la izquierda
	ld a,b			;c4d0
	jr postura_rana_pon		;c4d1
postura_rana_izq:
	ld a,c			;c4d3
postura_rana_pon:
	ld (0ee51h),a		;c4d4   ; pers_dibujo: postura del personaje
	ld c,000h		;c4d7
	call pon_dibujo_rana		;c4d9   ; cuatro dibujos seguidos
ajusta_rana_a_casilla:
	ld a,(0ee46h)		;c4dc   ; pers_y: y del personaje
	sub 004h		;c4df
	or 007h		;c4e1
	ld (0ee46h),a		;c4e3   ; pers_y: y del personaje
	jp pon_y_rana		;c4e6   ; dos filas de 16 puntos
salta_rana_espera:
	ld a,0c8h		;c4e9
	jp espera_a		;c4eb   ; A por diez vueltas
salta_rana_avanza:
	call paso_de_salto		;c4ee   ; C = avance en x, B = subida en y; vuelve con M si sube
	call p,busca_suelo_rana		;c4f1   ; al bajar busca el suelo
	ld a,(0ee43h)		;c4f4   ; mira_izq: 1 = mira a la izquierda
	dec a			;c4f7
	jr nz,rana_salta_der		;c4f8   ; si no: mira a la izquierda
	ld a,(0ee6ch)		;c4fa   ; techo: 1 = techo encima
	dec a			;c4fd   ; techo
	jr z,rana_izq_techo		;c4fe   ; si techo encima
	ld a,(0ee5eh)		;c500   ; pared_izq: 1 = pared a la izquierda
	dec a			;c503   ; pared a la izquierda
	jr z,rana_izq_pared		;c504   ; si pared a la izquierda
rana_salta_izq:
	ld a,(0ee46h)		;c506   ; pers_y: y del personaje
	sub b			;c509
	ld (0ee46h),a		;c50a   ; pers_y: y del personaje
	call pon_y_rana		;c50d   ; dos filas de 16 puntos
	ld a,(0ee62h)		;c510   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c513
	jr nz,rana_salta_izq_x		;c514   ; si no: corre el suelo, no el personaje
	push bc			;c516
	call corre_suelo_der		;c517   ; lo mismo andando a la izquierda
	pop bc			;c51a
	ld a,(0ee62h)		;c51b   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c51e
	ret z			;c51f   ; si corre el suelo, no el personaje
rana_salta_izq_x:
	ld a,(0ee45h)		;c520   ; pers_x: x del personaje
	sub c			;c523
	ld (0ee45h),a		;c524   ; pers_x: x del personaje
	jp pon_x_rana		;c527   ; dos columnas de 16 puntos

; ----------------------------------------------------------------------
; DATOS ret_suelto_2: Un ret detras de un jp: no se llega
;   0xc52a..0xc52b  (1 bytes)
DATA_ret_suelto_2:
	defb 0c9h	; c52a

; ======================================================================
; CODIGO 0xc52b..0xc85d  (818 bytes)
; ======================================================================


rana_izq_techo:
	ld a,(0ee5eh)		;c52b   ; pared_izq: 1 = pared a la izquierda
	dec a			;c52e
	jp z,salta_corta		;c52f   ; techo y pared a la vez: se acaba el salto
	xor a			;c532
	cp b			;c533
	jp p,rana_salta_izq		;c534
	ld b,000h		;c537
	jr rana_salta_izq		;c539
rana_izq_pared:
	ld a,(0ee6ch)		;c53b   ; techo: 1 = techo encima
	dec a			;c53e
	jp z,salta_corta		;c53f   ; techo y pared a la vez: se acaba el salto
	ld c,000h		;c542
	jr rana_salta_izq		;c544
rana_salta_der:
	ld a,(0ee6ch)		;c546   ; techo: 1 = techo encima
	dec a			;c549   ; techo
	jr z,rana_der_techo		;c54a   ; si techo encima
	ld a,(0ee6ah)		;c54c   ; pared_der: 1 = pared a la derecha
	dec a			;c54f   ; pared a la derecha
	jr z,rana_der_pared		;c550   ; si pared a la derecha
rana_salta_der_mueve:
	ld a,(0ee46h)		;c552   ; pers_y: y del personaje
	sub b			;c555
	ld (0ee46h),a		;c556   ; pers_y: y del personaje
	call pon_y_rana		;c559   ; dos filas de 16 puntos
	ld a,(0ee62h)		;c55c   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c55f
	jr nz,rana_salta_der_x		;c560   ; si no: corre el suelo, no el personaje
	push bc			;c562
	call corre_suelo_izq		;c563   ; el personaje anda a la derecha: cinco filas corren un punto a la izquierda
	pop bc			;c566
	ld a,(0ee62h)		;c567   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c56a
	ret z			;c56b   ; si corre el suelo, no el personaje
rana_salta_der_x:
	ld a,(0ee45h)		;c56c   ; pers_x: x del personaje
	add a,c			;c56f
	ld (0ee45h),a		;c570   ; pers_x: x del personaje
	jp pon_x_rana		;c573   ; dos columnas de 16 puntos
rana_der_techo:
	ld a,(0ee6ah)		;c576   ; pared_der: 1 = pared a la derecha
	dec a			;c579
	jp z,salta_corta		;c57a   ; techo y pared a la vez: se acaba el salto
	xor a			;c57d
	cp b			;c57e
	jp p,rana_salta_der_mueve		;c57f
	ld b,000h		;c582
	jr rana_salta_der_mueve		;c584
rana_der_pared:
	ld a,(0ee6ch)		;c586   ; techo: 1 = techo encima
	dec a			;c589
	jp z,salta_corta		;c58a   ; techo y pared a la vez: se acaba el salto
	ld c,000h		;c58d
	jr rana_salta_der_mueve		;c58f
busca_suelo_rana:
	push bc			;c591
	call prueba_suelo		;c592   ; en_el_aire = 1 si no hay nada bajo los pies
	pop bc			;c595
	ld a,001h		;c596
	ld (0ee54h),a		;c598   ; tono_grave: 1 = bajando: el tono se hace grave
	ld a,(0ee5fh)		;c59b   ; en_el_aire: 1 = no hay suelo bajo los pies
	dec a			;c59e   ; sigue en el aire
	ret z			;c59f   ; si no hay suelo bajo los pies
	ld a,001h		;c5a0
	ld (0ee4ch),a		;c5a2   ; salto_queda: pasos que le quedan al salto
	call ajusta_rana_a_casilla		;c5a5
	jp aterriza		;c5a8

; ----------------------------------------------------------------------
; ===== Los enemigos de las salas de suelo movil: cruzan la pantalla de uno en uno =====
; ----------------------------------------------------------------------
enemigos_de_paso:		; cual sale lo decide el reloj del MSX
	ld a,(04020h)		;c5ab   ; paso_1: el primer enemigo de paso va cruzando
	dec a			;c5ae   ; el primero va cruzando
	jr z,lleva_primero		;c5af
	ld a,(04021h)		;c5b1   ; paso_2: el segundo enemigo de paso va cruzando
	dec a			;c5b4   ; el segundo va cruzando
	jr z,lleva_segundo		;c5b5
	ld a,(0ee62h)		;c5b7   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c5ba   ; solo mientras corre el suelo
	ret nz			;c5bb   ; si no: corre el suelo, no el personaje
	ld a,(0fc9eh)		;c5bc   ; JIFFY, parte baja: sube uno por cuadro
	cp 064h		;c5bf   ; hasta 99, el primero
	jp m,suelta_primero		;c5c1
	cp 0c8h		;c5c4   ; de 100 a 199, el segundo
	jp m,suelta_segundo		;c5c6
	ret			;c5c9
suelta_primero:
	ld a,(0ee62h)		;c5ca   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c5cd
	ret nz			;c5ce   ; si no: corre el suelo, no el personaje
	ld ix,04dc1h		;c5cf
	ld a,001h		;c5d3
	ld (04020h),a		;c5d5   ; paso_1: el primer enemigo de paso va cruzando
	call atributos_enemigo		;c5d8   ; CALATR: HL = atributos del sprite (IX+5)
	ld a,(ix+00ch)		;c5db   ; en estas salas, su y
	ld c,(ix+00bh)		;c5de
	ld de,00004h		;c5e1
	jp salto_pon_y		;c5e4   ; pon_y_enemigo
lleva_primero:
	ld ix,04dc1h		;c5e7
	call paso_enemigo		;c5eb   ; anima, choca y mueve un punto
	call atributos_enemigo		;c5ee   ; CALATR: HL = atributos del sprite (IX+5)
	inc hl			;c5f1
	call 0004ah		;c5f2   ; BIOS RDVRM - Reads the content of VRAM
	ld b,a			;c5f5
	ld a,(ix+000h)		;c5f6
	dec a			;c5f9
	jr z,lleva_primero_izq		;c5fa
	ld a,b			;c5fc
	cp 0dch		;c5fd   ; le falta poco para salir: suelta al otro
	jr z,suelta_segundo		;c5ff
	cp 0f0h		;c601   ; ha salido por la derecha
	jr z,quita_primero		;c603
	jr lleva_segundo		;c605
lleva_primero_izq:
	ld a,b			;c607
	cp 014h		;c608
	jr z,suelta_segundo		;c60a
	cp 002h		;c60c   ; ha salido por la izquierda
	jr z,quita_primero		;c60e
	jr lleva_segundo		;c610
suelta_segundo:
	ld a,(0ee62h)		;c612   ; suelo_corre: 1 = corre el suelo, no el personaje
	dec a			;c615
	ret nz			;c616   ; si no: corre el suelo, no el personaje
	ld ix,04dceh		;c617
	ld a,001h		;c61b
	ld (04021h),a		;c61d   ; paso_2: el segundo enemigo de paso va cruzando
	call atributos_enemigo		;c620   ; CALATR: HL = atributos del sprite (IX+5)
	ld a,(ix+00ch)		;c623
	ld c,(ix+00bh)		;c626
	ld de,00004h		;c629
	jp salto_pon_y		;c62c   ; pon_y_enemigo
lleva_segundo:
	ld ix,04dceh		;c62f
	ld a,(04021h)		;c633   ; paso_2: el segundo enemigo de paso va cruzando
	dec a			;c636
	ret nz			;c637
	call paso_enemigo		;c638   ; anima, choca y mueve un punto
	call atributos_enemigo		;c63b   ; CALATR: HL = atributos del sprite (IX+5)
	inc hl			;c63e
	call 0004ah		;c63f   ; BIOS RDVRM - Reads the content of VRAM
	ld b,a			;c642
	ld a,(ix+000h)		;c643
	dec a			;c646
	jr z,lleva_segundo_izq		;c647
	ld a,b			;c649
	cp 0dch		;c64a
	jp z,suelta_primero		;c64c
	cp 0f0h		;c64f
	jr z,quita_segundo		;c651
	ret			;c653
lleva_segundo_izq:
	ld a,b			;c654
	cp 014h		;c655
	jp z,suelta_primero		;c657
	cp 002h		;c65a
	jr z,quita_segundo		;c65c
	ret			;c65e
quita_primero:
	dec hl			;c65f
	xor a			;c660
	ld (04020h),a		;c661   ; paso_1: el primer enemigo de paso va cruzando
	jp quita_enemigo		;c664   ; sus sprites, fuera de la pantalla hasta que se vuelva a entrar
quita_segundo:
	dec hl			;c667
	xor a			;c668
	ld (04021h),a		;c669   ; paso_2: el segundo enemigo de paso va cruzando
	jp quita_enemigo		;c66c   ; sus sprites, fuera de la pantalla hasta que se vuelva a entrar
atributos_enemigo:		; CALATR: HL = atributos del sprite (IX+5)
	ld a,(ix+005h)		;c66f
	jp 00087h		;c672   ; BIOS CALATR - Returns the address of the sprite attribute table

; ----------------------------------------------------------------------
; ===== Salir de la sala =====
; ----------------------------------------------------------------------
mira_salidas:		; por cada borde, a la sala que diga la ficha
	ld a,(0ee45h)		;c675   ; pers_x: x del personaje
	ld bc,000edh		;c678   ; borde derecho del caballero
	ld h,000h		;c67b
	ld l,a			;c67d
	ld a,(0ee44h)		;c67e   ; es_rana: 1 = es rana
	dec a			;c681
	jr nz,mira_borde_der		;c682   ; si no: es rana
	ld bc,000ddh		;c684   ; y de la rana
mira_borde_der:
	push hl			;c687
	pop de			;c688
	sbc hl,bc		;c689
	jp p,sale_derecha		;c68b
	push de			;c68e
	pop hl			;c68f
	ld bc,00003h		;c690   ; borde izquierdo
	sbc hl,bc		;c693
	jp m,sale_izquierda		;c695
	ld a,(0ee46h)		;c698   ; pers_y: y del personaje
	ld bc,00002h		;c69b   ; borde de arriba
	ld h,000h		;c69e
	ld l,a			;c6a0
	push hl			;c6a1
	pop de			;c6a2
	sbc hl,bc		;c6a3
	jp m,sale_arriba		;c6a5   ; si la y paso de 3 a 0xFF en un paso de salto, aqui no es menor que 2 y sale por abajo
	ld bc,0008ch		;c6a8   ; borde de abajo del caballero
	ld a,(0ee44h)		;c6ab   ; es_rana: 1 = es rana
	dec a			;c6ae
	jr nz,mira_borde_abajo		;c6af   ; si no: es rana
	ld bc,000a5h		;c6b1   ; y de la rana
mira_borde_abajo:
	push de			;c6b4
	pop hl			;c6b5
	sbc hl,bc		;c6b6
	jp p,sale_abajo		;c6b8
	ret			;c6bb
sale_izquierda:
	ld b,0ebh		;c6bc   ; entra en la otra por la derecha
	ld a,(0ee44h)		;c6be   ; es_rana: 1 = es rana
	dec a			;c6c1
	jr nz,sale_izquierda_2		;c6c2   ; si no: es rana
	ld b,0dch		;c6c4
sale_izquierda_2:
	ld a,b			;c6c6
	ld (0ee45h),a		;c6c7   ; pers_x: x del personaje
	ld a,(07db3h)		;c6ca   ; sala_izq: sala a la izquierda
	jr cambia_sala		;c6cd
sale_arriba:
	ld a,089h		;c6cf   ; entra en la otra por abajo
	ld (0ee46h),a		;c6d1   ; pers_y: y del personaje
	ld a,(07db5h)		;c6d4   ; sala_arriba: sala de arriba
	jr cambia_sala		;c6d7
sale_derecha:
	ld a,005h		;c6d9   ; entra por la izquierda
	ld (0ee45h),a		;c6db   ; pers_x: x del personaje
	ld a,(07db4h)		;c6de   ; sala_der: sala a la derecha
	jr cambia_sala		;c6e1
sale_abajo:
	ld a,005h		;c6e3   ; entra por arriba
	ld (0ee46h),a		;c6e5   ; pers_y: y del personaje
	ld a,(07db6h)		;c6e8   ; sala_abajo: sala de abajo
cambia_sala:
	ld (0eec2h),a		;c6eb   ; num_sala: sala actual
	call guarda_estado		;c6ee   ; guarda como entra, por si muere
	ld a,001h		;c6f1
	ld (0ee50h),a		;c6f3   ; cambia: 1 = ha salido de la sala
	ret			;c6f6
toca_personaje:		; HL = atributos del enemigo
	ld a,(0ee83h)		;c6f7   ; colisiones: 1 = lo matan los enemigos y las trampas
	dec a			;c6fa   ; sin colisiones no hay nada que mirar
	ret nz			;c6fb   ; si no: lo matan los enemigos y las trampas
	call 0004ah		;c6fc   ; BIOS RDVRM - Reads the content of VRAM
	ld b,a			;c6ff   ; B = y del enemigo
	inc hl			;c700
	call 0004ah		;c701   ; BIOS RDVRM - Reads the content of VRAM
	ld c,a			;c704   ; C = su x
	ld a,(0ee44h)		;c705   ; es_rana: 1 = es rana
	dec a			;c708
	jr z,toca_rana		;c709   ; si es rana
	ld a,(0ee45h)		;c70b   ; pers_x: x del personaje
	sub 00eh		;c70e   ; de 14 por la izquierda
	cp c			;c710
	ret p			;c711
	add a,01ah		;c712   ; a 12 por la derecha
	cp c			;c714
	ret m			;c715
	ld a,(0ee46h)		;c716   ; pers_y: y del personaje
	sub 00eh		;c719   ; de 14 por encima
	cp b			;c71b
	ret p			;c71c
	add a,036h		;c71d   ; a 40 por debajo
	cp b			;c71f
	ret m			;c720
	jr toca_si		;c721
toca_rana:
	ld a,(0ee45h)		;c723   ; pers_x: x del personaje
	sub 014h		;c726   ; la rana: de 20 por la izquierda a 22 por la derecha
	cp c			;c728
	ret p			;c729
	add a,02ah		;c72a
	cp c			;c72c
	ret m			;c72d
	ld a,(0ee46h)		;c72e   ; pers_y: y del personaje
	sub 014h		;c731   ; y lo mismo en vertical
	cp b			;c733
	ret p			;c734
	add a,02ah		;c735
	cp b			;c737
	ret m			;c738
toca_si:
	ld a,001h		;c739
	ld (0ee5dh),a		;c73b   ; muerto: 1 = lo ha matado algo
	ret			;c73e
guarda_estado:		; 25 variables y los registros 2 a 13 del PSG
	ld hl,0ee43h		;c73f   ; mira_izq: 1 = mira a la izquierda
	ld de,0ed80h		;c742   ; estado_guardado: copia de las 25 variables al entrar en la sala
	ld bc,00019h		;c745
	ldir		;c748
	ld hl,0edbdh		;c74a   ; psg_guardado: copia de los registros del PSG al entrar en la sala
	ld a,002h		;c74d   ; desde el registro 2
	ld b,a			;c74f
guarda_psg:
	call 00096h		;c750   ; BIOS RDPSG - Reads value from PSG-register
	ld (hl),a			;c753
guarda_psg_sig:
	inc hl			;c754
	inc b			;c755
	ld a,b			;c756
	cp 008h		;c757   ; el volumen del canal A no
	jr z,guarda_psg_sig		;c759
	cp 00eh		;c75b
	jr nz,guarda_psg		;c75d
	ret			;c75f
repone_psg:
	ld hl,0edbdh		;c760   ; psg_guardado: copia de los registros del PSG al entrar en la sala
	ld a,002h		;c763
escribe_psg:		; HL = registros 2 a 13, sin el 8
	ld e,(hl)			;c765
	call 00093h		;c766   ; BIOS WRTPSG - Writes data to PSG-register
escribe_psg_sig:
	inc hl			;c769
	inc a			;c76a
	cp 008h		;c76b
	jr z,escribe_psg_sig		;c76d
	cp 00eh		;c76f
	jr nz,escribe_psg		;c771
	ret			;c773
reanuda_sala:		; tras morir: tal como se entro en la sala
	ld hl,0ed80h		;c774   ; estado_guardado: copia de las 25 variables al entrar en la sala
	ld de,0ee43h		;c777   ; mira_izq: 1 = mira a la izquierda
	ld bc,00019h		;c77a
	ldir		;c77d
	xor a			;c77f
	ld (0ee63h),a		;c780   ; espada: 0 guardada, 1 saliendo, 2 fuera, 3 volviendo
	ld (0ee61h),a		;c783   ; boton: 0xFF = boton apretado
	ld (0ee5dh),a		;c786   ; muerto: 1 = lo ha matado algo
	ld a,(0ee46h)		;c789   ; pers_y: y del personaje
	ld hl,01b20h		;c78c   ; atributos del sprite 8 (y)
	call pon_y_caballero		;c78f   ; cabeza arriba; torso y piernas, 16 y 32 puntos mas abajo
	inc hl			;c792
	ld a,(0ee45h)		;c793   ; pers_x: x del personaje
	call pon_x_caballero		;c796   ; los tres sprites en la misma x
	inc hl			;c799
	ld a,(0ee51h)		;c79a   ; pers_dibujo: postura del personaje
	call pon_dibujo_caballero		;c79d   ; cabeza, torso y piernas: tres dibujos seguidos
	ld a,(0ee4fh)		;c7a0   ; saltando: 1 = salta
	dec a			;c7a3   ; si entro saltando
	jr z,reanuda_sonido		;c7a4   ; si salta
	ld a,(0ee5ah)		;c7a6   ; cayendo: 1 = cae sin haber saltado
	dec a			;c7a9   ; o cayendo
	jr nz,reanuda_juego		;c7aa   ; si no: cae sin haber saltado
reanuda_sonido:
	call repone_psg		;c7ac   ; recupera tambien su sonido
reanuda_juego:
	call pinta_personaje		;c7af   ; caballero o rana, con sus dibujos cargados
	jp tras_la_sala		;c7b2   ; por que se ha salido del bucle
toca_dibujo:		; el dibujo animado mata: D = fila, E = x, A = filas, C = ancho
	push hl			;c7b5
	push bc			;c7b6
	push de			;c7b7
	push af			;c7b8
	ld b,a			;c7b9
	ld a,(0ee83h)		;c7ba   ; colisiones: 1 = lo matan los enemigos y las trampas
	dec a			;c7bd
	jr nz,toca_dibujo_no		;c7be   ; si no: lo matan los enemigos y las trampas
	sla b		;c7c0   ; alto en puntos
	sla b		;c7c2
	sla b		;c7c4
	ld hl,0ee46h		;c7c6   ; pers_y: y del personaje
	sla d		;c7c9   ; su y en puntos
	sla d		;c7cb
	sla d		;c7cd
	ld a,(0ee44h)		;c7cf   ; es_rana: 1 = es rana
	dec a			;c7d2
	jr z,toca_dibujo_rana		;c7d3   ; si es rana
	ld a,(hl)			;c7d5
	sub b			;c7d6
	cp d			;c7d7
	jp p,toca_dibujo_no		;c7d8
	ld a,(hl)			;c7db
	add a,02ch		;c7dc   ; alto del caballero
	cp d			;c7de
	jp m,toca_dibujo_no		;c7df
	dec hl			;c7e2   ; ahora la x
	ld a,(hl)			;c7e3
	add a,00ch		;c7e4   ; su ancho
	jr toca_dibujo_x		;c7e6
toca_dibujo_rana:
	ld a,(hl)			;c7e8
	sub b			;c7e9
	cp d			;c7ea
	jp p,toca_dibujo_no		;c7eb
	ld a,(hl)			;c7ee
	add a,018h		;c7ef   ; alto de la rana
	cp d			;c7f1
	jp m,toca_dibujo_no		;c7f2
	dec hl			;c7f5
	ld a,(hl)			;c7f6
	add a,016h		;c7f7   ; y su ancho
toca_dibujo_x:
	cp e			;c7f9
	jp m,toca_dibujo_no		;c7fa
	ld a,(hl)			;c7fd
	add a,004h		;c7fe
	sub c			;c800
	cp e			;c801
	jp p,toca_dibujo_no		;c802
	ld a,001h		;c805
	ld (0ee5dh),a		;c807   ; muerto: 1 = lo ha matado algo
toca_dibujo_no:
	pop af			;c80a
	pop de			;c80b
	pop bc			;c80c
	pop hl			;c80d
	ret			;c80e

; ----------------------------------------------------------------------
; ===== Los altares: el color 0x41 =====
; ----------------------------------------------------------------------
toca_altar:		; con el objeto del mundo cogido, pasa al siguiente
	ld a,(0ee6dh)		;c80f   ; color_pisado: color de la ultima casilla que se ha mirado
	cp 041h		;c812   ; el color de los altares
	ret nz			;c814
	ld a,(0eec2h)		;c815   ; num_sala: sala actual
	cp 002h		;c818   ; Merlin
	jr z,altar_merlin		;c81a
	cp 00ah		;c81c   ; Neptuno
	jr z,altar_neptuno		;c81e
	cp 012h		;c820   ; el dragon
	jr z,altar_dragon		;c822
	ld hl,04008h		;c824   ; queda el rey: pide la voz
	ld a,01eh		;c827   ; y lleva a la sala del final
	jr altar_paga		;c829
altar_merlin:
	ld hl,04005h		;c82b   ; ficha_fuego: objeto del mundo 1: 0 sin coger, 1 cogido, 2 usado
	ld a,(hl)			;c82e
	dec a			;c82f   ; sin el fuego no hace nada
	ret nz			;c830
	ld a,(0ee44h)		;c831   ; es_rana: 1 = es rana
	dec a			;c834   ; ya es rana
	ret z			;c835   ; si es rana
	jp vuelve_rana		;c836   ; el altar de Merlin, sala 2
altar_neptuno:
	ld hl,04006h		;c839   ; pide el espejo
	ld a,00dh		;c83c   ; y lleva a la primera sala del mundo 3
	jr altar_paga		;c83e
altar_dragon:
	ld hl,04007h		;c840   ; pide el elixir
	ld a,013h		;c843   ; y lleva a la primera sala del mundo 4
altar_paga:
	ld b,a			;c845
	ld a,(hl)			;c846
	dec a			;c847   ; no lo tiene
	ret nz			;c848
	inc (hl)			;c849   ; el objeto queda gastado: 2
	ld a,b			;c84a
	ld (0eec2h),a		;c84b   ; num_sala: sala actual
	ld a,001h		;c84e
	ld (0ee50h),a		;c850   ; cambia: 1 = ha salido de la sala
	ld (0ee55h),a		;c853   ; cambia_mundo: 1 = un altar lo ha llevado a otro mundo
	ld (0ee7ch),a		;c856   ; sala por estrenar
	ld (0ee44h),a		;c859   ; da igual: estrena_sala lo vuelve a poner a 0 y entra de caballero
	ret			;c85c

; ----------------------------------------------------------------------
; DATOS resto_C85D: Cuatro bytes de sobra al final del fichero: 00 F3 CD 25
;   0xc85d..0xc861  (4 bytes)
DATA_resto_C85D:
	defb 000h,0f3h,0cdh,025h	; c85d
