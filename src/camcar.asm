; ==========================================================================
; CAMELOT WARRIORS (Dinamic) - MSX - el cargador (fichero CAMCAR)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c9da


; ----------------------------------------------------------------------
; Etiquetas que estan en otro fichero de la cinta, o en la RAM.
; ----------------------------------------------------------------------
arranca_musica:	equ 0x0aa0e
empieza:	equ 0x0b550

; ======================================================================
; CODIGO 0xc9da..0xcafb  (289 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== El cargador: pantalla de carga, RAM en la pagina 1, los dos ficheros del juego y la rueda carga - partida =====
; ----------------------------------------------------------------------
cargador:		; aqui entra BLOAD"CAS:",R
	ld sp,0f300h		;c9da   ; la pila, debajo de las variables del BASIC
	call carga_fichero		;c9dd   ; primer fichero: CABE, la pantalla de carga
	ld a,002h		;c9e0   ; SCREEN 2
	call 0005fh		;c9e2   ; BIOS CHGMOD - Switches to given screen mode
	ld hl,0f3e9h		;c9e5   ; FORCLR
	ld (hl),00fh		;c9e8   ; tinta blanca
	inc hl			;c9ea
	ld (hl),001h		;c9eb   ; fondo negro
	inc hl			;c9ed
	ld (hl),001h		;c9ee   ; borde negro
	call 00062h		;c9f0   ; BIOS CHGCLR - Changes the screen colors
	ld c,001h		;c9f3   ; registro 1 del VDP
	ld b,0e2h		;c9f5   ; pantalla puesta, interrupcion y sprites de 16x16
	call 00047h		;c9f7   ; BIOS WRTVDP - Writes data in the VDP-register
	ld c,002h		;c9fa   ; registro 2
	ld b,006h		;c9fc   ; tabla de nombres en 0x1800
	call 00047h		;c9fe   ; BIOS WRTVDP - Writes data in the VDP-register
	ld c,005h		;ca01   ; registro 5
	ld b,036h		;ca03   ; atributos de sprite en 0x1B00
	call 00047h		;ca05   ; BIOS WRTVDP - Writes data in the VDP-register
	call pinta_carga		;ca08   ; la pantalla de carga, ya colocada
	jr busca_ram		;ca0b   ; a buscar RAM
pinta_carga:		; las formas de una vez y los colores repetidos ocho veces
	ld hl,0cb00h		;ca0d   ; -> DATA_carga_formas | donde ha quedado CABE
	ld de,00000h		;ca10   ; tabla de formas
	ld bc,01800h		;ca13   ; 6144 bytes
	call 0005ch		;ca16   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,02000h		;ca19   ; tabla de colores
	ld bc,00300h		;ca1c   ; 768 casillas
	ld de,0e300h		;ca1f   ; -> DATA_carga_colores | un color por casilla
pinta_carga_color:
	push bc			;ca22   ; casillas que faltan
	ld bc,00008h		;ca23   ; las ocho lineas de la casilla, iguales
	ld a,(de)			;ca26   ; el color
	push hl			;ca27
	push de			;ca28
	push bc			;ca29
	call 00056h		;ca2a   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;ca2d
	pop de			;ca2e
	pop hl			;ca2f
	add hl,bc			;ca30   ; casilla siguiente
	inc de			;ca31
	pop bc			;ca32
	dec bc			;ca33
	ld a,c			;ca34
	or b			;ca35
	jr nz,pinta_carga_color		;ca36
	ret			;ca38
busca_ram:		; prueba RAM en 0x4000 en las ranuras primarias 1, 2 y 3
	in a,(0a8h)		;ca39   ; que ranura tiene cada pagina
	ld b,a			;ca3b   ; para volver a empezar desde aqui
	set 2,a		;ca3c   ; pagina 1 en la ranura 1
	out (0a8h),a		;ca3e
	ld hl,055aah		;ca40
	ld (04000h),hl		;ca43   ; escribe
	ld de,(04000h)		;ca46   ; y lee
	rst 20h			;ca4a   ; si coincide, es RAM
	jr z,carga_juego		;ca4b
	set 3,b		;ca4d   ; pagina 1 en la ranura 2
	ld a,b			;ca4f
	out (0a8h),a		;ca50
	ld (04000h),hl		;ca52
	ld de,(04000h)		;ca55
	rst 20h			;ca59
	jr z,carga_juego		;ca5a
	ld a,b			;ca5c
	set 2,a		;ca5d   ; pagina 1 en la ranura 3, ya sin probar
	out (0a8h),a		;ca5f
carga_juego:
	call carga_fichero		;ca61   ; CAMEL1, a 0x4100
	call carga_fichero		;ca64   ; CAMEL2, a 0xA000
	call arranca_musica		;ca67   ; la musica, con la pantalla de carga puesta
rueda:		; menu, partida y, al acabar, la pantalla de carga otra vez
	ld hl,02000h		;ca6a
	ld bc,01800h		;ca6d
	ld a,010h		;ca70   ; todo negro
	call 00056h		;ca72   ; BIOS FILVRM - Fills VRAM with value
	ld hl,00000h		;ca75
	ld bc,01800h		;ca78
	ld a,000h		;ca7b   ; y sin formas
	call 00056h		;ca7d   ; BIOS FILVRM - Fills VRAM with value
	ld sp,0f300h		;ca80   ; el juego sale con ret desde cualquier sitio: la pila, de nuevo
	call empieza		;ca83   ; menu y partida: vuelve sin vidas, con F1 o al acabar la demostracion
	call arranca_musica		;ca86   ; pone las tres voces al principio y engancha musica_int
	call 00069h		;ca89   ; BIOS CLRSPR - Initialises all sprites | quita los sprites
	call pinta_carga		;ca8c   ; las formas de una vez y los colores repetidos ocho veces
	ld b,064h		;ca8f   ; 100 vueltas de dos cuadros
rueda_espera:
	halt			;ca91
	halt			;ca92
	djnz rueda_espera		;ca93
	jr rueda		;ca95
carga_fichero:		; un fichero BIN de la cinta, sin mirar el nombre
	ld (0c9d0h),sp		;ca97   ; por si hay error
	call carga_cabecera		;ca9b   ; se salta la cabecera
	call carga_direcciones		;ca9e   ; las direcciones: HL = largo, DE = destino
carga_bytes:
	call cinta_byte		;caa1   ; un byte en A
	ld (de),a			;caa4
	inc de			;caa5
	dec hl			;caa6
	ld a,h			;caa7
	or l			;caa8
	jr nz,carga_bytes		;caa9
	jp 000e7h		;caab   ; BIOS TAPIOF - Stops reading from the tape | para la cinta
carga_cabecera:		; busca diez 0xD0 seguidos, la marca de los BIN
	ld c,0d0h		;caae
carga_marca:
	call cinta_marca		;cab0   ; espera el tono de guia
	ld b,00ah		;cab3   ; diez
carga_marca_bucle:
	call cinta_byte		;cab5   ; un byte en A
	cp c			;cab8
	jr nz,carga_marca		;cab9   ; uno distinto: vuelta a contar
	djnz carga_marca_bucle		;cabb
	ld b,006h		;cabd   ; las seis letras del nombre
carga_nombre:		; las lee y las tira
	call cinta_byte		;cabf   ; un byte en A
	djnz carga_nombre		;cac2
	jp 000e7h		;cac4   ; BIOS TAPIOF - Stops reading from the tape
carga_direcciones:		; principio, final y ejecucion
	call cinta_marca		;cac7   ; espera el tono de guia
	ld b,003h		;caca   ; tres palabras
carga_palabra:
	call cinta_byte		;cacc   ; un byte en A
	ld l,a			;cacf   ; primero el byte bajo
	call cinta_byte		;cad0   ; un byte en A
	ld h,a			;cad3
	push hl			;cad4
	djnz carga_palabra		;cad5
	pop bc			;cad7   ; la de ejecucion no se usa
	pop hl			;cad8   ; final
	pop de			;cad9   ; principio
	or a			;cada
	sbc hl,de		;cadb
	inc hl			;cadd   ; largo
	ret			;cade
cinta_marca:		; espera el tono de guia
	push bc			;cadf
	push de			;cae0
	push hl			;cae1
	call 000e1h		;cae2   ; BIOS TAPION - Reads the header block after turning the cassette motor on
	jr cinta_mira_error		;cae5
cinta_byte:		; un byte en A
	push bc			;cae7
	push de			;cae8
	push hl			;cae9
	call 000e4h		;caea   ; BIOS TAPIN - Reads data from the tape
cinta_mira_error:
	jr c,cinta_error		;caed
	pop hl			;caef
	pop de			;caf0
	pop bc			;caf1
	ret			;caf2
cinta_error:		; para la cinta y se vuelve a la llamada, como si hubiera cargado
	call 000e7h		;caf3   ; BIOS TAPIOF - Stops reading from the tape
	ld sp,(0c9d0h)		;caf6
	ret			;cafa

; ----------------------------------------------------------------------
; DATOS resto_CAFB: Cinco bytes de sobra, detras del ultimo ret
;   0xcafb..0xcb00  (5 bytes)
DATA_resto_CAFB:
	defb 000h,0d4h,079h,0d4h,0f1h	; cafb
