; Hammer Head para MSX1 (64 KB) - conversion de la version de ZX Spectrum 48K.
; Hammer Head (c) 1992 Zigurat Software. Desarrollo: Postum Soft; programa: Hernan Castillo Brian.
; Capa MSX (codigo propio, araubi, con Claude, 2026): pantalla SCREEN 2, teclado y joystick,
; sonido por el PSG. El juego del Spectrum se queda en 5B00h-FFFFh tal cual, con parches en los
; pocos sitios que tocan la pantalla, el teclado o el altavoz. Licencia del codigo propio: CC BY-NC-SA 4.0.
; Ensamblar: sjasmplus msx.asm  -> hh_msx.bin (imagen 4000h-FFFFh)

	DEVICE NOSLOT64K

	org 5B00h
	incbin "hammerhead.bin"		; imagen del juego de Spectrum, 5B00h-FFFFh (la saca herramientas/extrae.py)

VDPD	equ 98h
VDPC	equ 99h
PSGA	equ 0A0h
PSGW	equ 0A1h
PSGR	equ 0A2h
PPIB	equ 0A9h
PPIC	equ 0AAh

ENTRADA_JUEGO	equ 7232h		; tras el borrado de pantalla del original (7224h)
TECLAS_SPEC	equ 87EBh		; byte de mandos del juego: b0 der, b1 izq, b2 abajo, b3 arriba, b4 fuego

;------------------------------------------------------------------------------------------
; Parches sobre el codigo del Spectrum (mismo tamano o menos, el resto con NOP o saltos)
;------------------------------------------------------------------------------------------
	org 7242h
	nop				; columna 31 de atributos a 0: ya lo esta en VRAM (INICIO)

	org 8031h
	jp RELLENA_ATRIB		; relleno de atributos (31 casillas por fila, E filas)

	org 811Fh
	; Bucle de casillas de 8107h, reescrito: el original comparaba IX con (8545h) restando
	; con SBC HL,BC entre PUSH y POP (unos 120 ciclos por casilla); aqui, con dos CP.
	push bc
	ld a,(8545h)
	cp ixl
	jr nz,.fondo
	ld a,(8546h)
	cp ixh
	jr nz,.fondo
	ld l,(ix+0)			; casilla con figuras: como el original (HL sin el bit 0)
	ld h,(ix+1)
	res 0,l
	push ix				; BC = (8545h), lo usa 81A1h (lo guarda en 83AEh)
	pop bc
	jp 81A1h
.fondo:	ld l,(ix+0)			; casilla de fondo: sin los bits 0 y 2
	ld h,(ix+1)
	ld a,l
	and 0FAh
	ld l,a
	call CELDA_FONDO
	jp 815Ch
	ASSERT $ <= 815Ch

	org 837Fh
	call CELDA_COMP			; casilla compuesta (fondo + figuras)
	jp 83A1h

	org 8732h
	jp PITIDO			; sonido del altavoz

	org 8749h
	jp REDEFINE			; opcion REDEFINE

	org 87ECh
	jp LEE_MANDOS			; teclado

	org 8824h
	jp LEE_MANDOS			; joystick Kempston -> mismos mandos

	org 8930h
	jp BARRA			; barra de energia

	org 895Ah
	jp GLIFO			; letra o cifra de 8x8

	org 896Ah
	jp ATRIB			; un atributo

;------------------------------------------------------------------------------------------
; Capa MSX en 4000h (la antigua memoria de pantalla del Spectrum: el juego nunca la lee)
;------------------------------------------------------------------------------------------
	org 4000h
INICIO:
	di
	ld sp,6500h
	; VDP en SCREEN 2: patrones 0000h, colores 2000h, nombres 1800h, sprites 1B00h/3800h
	ld hl,REGS_VDP
	ld bc,0800h
.r:	ld a,(hl)
	out (VDPC),a
	ld a,c
	or 80h
	out (VDPC),a
	inc hl
	inc c
	djnz .r
	; patrones a 0
	ld hl,0000h
	ld bc,1800h
	xor a
	call LLENA_VRAM
	; colores: atributo 0 (negro sobre negro)
	ld hl,2000h
	ld bc,1800h
	ld a,11h
	call LLENA_VRAM
	; tabla de nombres 0..255 tres veces
	ld hl,1800h
	call DIR_ESCRITURA
	ld b,3
.n:	xor a
.n2:	out (VDPD),a
	nop
	nop
	inc a
	jr nz,.n2
	djnz .n
	; sprites apagados
	ld hl,1B00h
	call DIR_ESCRITURA
	ld a,0D0h
	out (VDPD),a
	; PSG: tonos y ruido apagados, puerto A entrada (joystick), B salida
	ld a,7
	out (PSGA),a
	ld a,0BFh
	out (PSGW),a
	ld a,8
	out (PSGA),a
	xor a
	out (PSGW),a
	ld a,9
	out (PSGA),a
	xor a
	out (PSGW),a
	ld a,10
	out (PSGA),a
	xor a
	out (PSGW),a
	ld a,15
	out (PSGA),a
	ld a,8Fh			; puerto de joystick 1, patilla 8 a 0, LED kana apagado
	out (PSGW),a
	call BORRA_CACHE
	; pantalla encendida
	ld a,0E2h
	out (VDPC),a
	ld a,81h
	out (VDPC),a
	jp ENTRADA_JUEGO

REGS_VDP:
	db 02h,0A2h,06h,0FFh,03h,36h,07h,01h	; R1 con la pantalla apagada (bit 6 = 0)

; HL = direccion VRAM -> deja el VDP listo para escribir
DIR_ESCRITURA:
	ld a,l
	out (VDPC),a
	ld a,h
	and 3Fh
	or 40h
	out (VDPC),a
	ret

; rellena BC bytes de VRAM desde HL con A (solo con la pantalla apagada o fuera de la partida)
LLENA_VRAM:
	push af
	call DIR_ESCRITURA
	pop af
.l:	out (VDPD),a
	dec bc
	ld e,a
	ld a,b
	or c
	ld a,e
	jr nz,.l
	ret

; Direccion de pantalla del Spectrum (DE, linea 0 de la casilla) -> direccion VRAM de patrones
; VRAM = tercio*800h + casilla*8 + linea. Deja el VDP listo para escribir. Usa A y C.
VRAM_DE:
	ld a,0FFh
	ld (SIG_DE+1),a
	ld a,e
	rlca
	rlca
	rlca
	and 0F8h
	ld c,a
	ld a,d
	and 07h
	or c
	out (VDPC),a			; byte bajo: casilla*8 + linea
	ld a,e
	rlca
	rlca
	rlca
	and 07h
	ld c,a
	ld a,d
	and 18h
	or c
	or 40h
	out (VDPC),a			; byte alto: tercio*8 + fila de la casilla, modo escritura
	ret

; Casilla del area de juego: HL = 8 bytes de dibujo, DE = direccion de pantalla del Spectrum.
; Sale con HL+8 y E+1 (D sin tocar), como las 8 LDI del original con su ajuste de D.
; Casillas del area de juego (8107h). El original repinta las 31x16 casillas en cada vuelta.
; Aqui se guarda, por casilla, de donde salio su dibujo: si es la misma casilla de fondo que ya
; hay en la VRAM, no se manda (los dibujos de fondo no cambian durante la partida; comprobado
; en las 9 fases). Las casillas con figuras se mandan siempre y borran la marca.
; Entrada: HL = 8 bytes de dibujo, DE = direccion de pantalla del Spectrum (40xxh/48xxh).
; Salida: E+1 (D sin tocar), como las 8 LDI del original con su ajuste de D. Usa A, B, C.
CELDA_FONDO:
	ld a,d
	and 08h
	rrca
	rrca
	add a,CACHE/256			; tercio 0: CACHE (bajo) y +1 (alto); tercio 1: +2 y +3
	ld b,a
	ld c,e
	ld a,(bc)
	cp l
	jr nz,.nueva
	inc b
	ld a,(bc)
	cp h
	jr nz,.nueva2
	inc e				; igual que la que ya esta: no se manda
	ret
.nueva:	ld a,l
	ld (bc),a
	inc b
.nueva2:
	ld a,h
	ld (bc),a
	jr CELDA

CELDA_COMP:
	ld a,d
	and 08h
	rrca
	rrca
	add a,CACHE/256+1
	ld b,a
	ld c,e
	xor a
	ld (bc),a			; marca borrada: la proxima vez se repinta el fondo
CELDA:
	ld a,(SIG_DE)			; si es la casilla que sigue a la ultima mandada, el VDP ya apunta ahi
	cp e
	jr nz,.dir
	ld a,(SIG_DE+1)
	cp d
	jr z,.ok
.dir:	call VRAM_DE
.ok:	ld c,VDPD
	outi				; 18 + 13 = 31 ciclos entre escrituras (seguro en TMS9918/T6950A)
	jr $+2
	outi
	jr $+2
	outi
	jr $+2
	outi
	jr $+2
	outi
	jr $+2
	outi
	jr $+2
	outi
	jr $+2
	outi
	inc e
	ld (SIG_DE),de
	ret
SIG_DE:	dw 0FFFFh

; Borra la marca de la casilla DE si esta en el area de juego (lo llaman los que escriben letras)
BORRA_MARCA:
	ld a,d
	sub 40h
	cp 10h
	ret nc
	and 08h
	rrca
	rrca
	add a,CACHE/256+1
	push bc
	ld b,a
	ld c,e
	xor a
	ld (bc),a
	pop bc
	ret

; Toda la cache invalida (al empezar)
BORRA_CACHE:
	ld hl,CACHE
	ld de,CACHE+1
	ld bc,03FFh
	ld (hl),0
	ldir
	ret

; Letra de 8x8 (rutina 895Ah del original): HL = dibujo, DE = pantalla. Sale con HL+8, DE+1,
; BC = 00E8h y A sin tocar. Si el dibujo esta en la ROM del Spectrum (el espacio en blanco de
; la fuente cae ahi), escribe una casilla vacia.
GLIFO:
	push af
	call BORRA_MARCA
	call VRAM_DE
	ld a,h
	cp 40h
	jr c,.blanco
	ld c,VDPD
	ld b,8
.g:	outi
	jp nz,.g
	jr .fin
.blanco:
	ld b,8
	xor a
.b:	out (VDPD),a
	inc hl
	nop
	djnz .b
.fin:
	inc de
	ld bc,00E8h
	pop af
	ret

; Barra de energia (8930h): A en 6 lineas seguidas desde HL (direccion del Spectrum)
BARRA:
	push de
	push bc
	ex de,hl
	ld b,a
	call VRAM_DE
	ld a,b
	ex de,hl
	ld b,6
.b:	out (VDPD),a
	nop
	nop
	djnz .b
	pop bc
	pop de
	ret

; Color MSX (tinta*16 + fondo) del atributo A del Spectrum -> A
CONV_ATRIB:
	push hl
	ld h,TABLA_COLOR/256
	ld l,a
	ld a,(hl)
	pop hl
	ret

; Un atributo (896Ah): A = atributo, DE = pantalla. Como el original: tercio 1 si D = 48h y si no,
; tercio 0. Conserva todos los registros.
ATRIB:
	push af
	push bc
	push de
	push hl
	ld b,a
	ld a,0FFh
	ld (SIG_DE+1),a
	ld a,b
	call CONV_ATRIB
	ld b,a
	ld a,48h
	cp d
	ld a,0
	jr nz,.t
	ld a,8
.t:	ld d,a				; D = tercio*8 (se suma 2000h abajo)
	ld a,e
	rlca
	rlca
	rlca
	ld c,a
	and 0F8h
	out (VDPC),a
	ld a,c
	and 07h
	or d
	or 60h				; 2000h + modo escritura
	out (VDPC),a
	ld a,b
	ld b,8
.c:	out (VDPD),a
	nop
	nop
	djnz .c
	pop hl
	pop de
	pop bc
	pop af
	ret

; Relleno de atributos (8031h): HL = 58xxh.., E = filas, A = atributo; 31 casillas por fila y
; salta la columna 31. Sale con HL al final, E = 0 y B = 0 como el original.
RELLENA_ATRIB:
	push af
	ld a,0FFh
	ld (SIG_DE+1),a
	ld a,l				; desde 5800h = al empezar y en cada fase: cache de casillas
	or a				; a cero (por si la fase nueva cambia los dibujos)
	jr nz,.sigue
	ld a,h
	cp 58h
	jr nz,.sigue
	push bc
	push de
	push hl
	call BORRA_CACHE
	pop hl
	pop de
	pop bc
.sigue:	pop af
	push af
	call CONV_ATRIB
	ld d,a
.fila:
	; VRAM = 2000h + (HL-5800h)*8
	push hl
	ld a,h
	sub 58h
	ld h,a
	add hl,hl
	add hl,hl
	add hl,hl
	ld a,l
	out (VDPC),a
	ld a,h
	or 60h
	out (VDPC),a
	pop hl
	ld a,d
	ld b,31*8
.c:	out (VDPD),a
	nop
	nop
	djnz .c
	ld bc,32
	add hl,bc
	ld b,0
	dec e
	jr nz,.fila
	pop af
	ret

;------------------------------------------------------------------------------------------
; Mandos: teclas definibles (por defecto cursores y espacio) + joystick 1, siempre los dos.
; Devuelve A = (87EBh) = b0 derecha, b1 izquierda, b2 abajo, b3 arriba, b4 fuego.
;------------------------------------------------------------------------------------------
LEE_MANDOS:
	push bc
	push de
	push hl
	ld hl,TECLAS
	ld de,BITS_MANDO
	ld b,5
	ld c,0
.t:	in a,(PPIC)
	and 0F0h
	or (hl)				; fila
	out (PPIC),a
	inc hl
	in a,(PPIB)
	and (hl)			; mascara
	inc hl
	jr nz,.no
	ld a,(de)
	or c
	ld c,a
.no:	inc de
	djnz .t
	; joystick 1 (PSG R14): b0 arriba, b1 abajo, b2 izq, b3 der, b4 disparo A (a 0 = pulsado)
	ld a,15
	out (PSGA),a
	ld a,8Fh
	out (PSGW),a
	ld a,14
	out (PSGA),a
	in a,(PSGR)
	cpl
	ld b,a
	rra
	jr nc,.j1
	set 3,c
.j1:	rra
	jr nc,.j2
	set 2,c
.j2:	rra
	jr nc,.j3
	set 1,c
.j3:	rra
	jr nc,.j4
	set 0,c
.j4:	rra
	jr nc,.j5
	set 4,c
.j5:	ld a,c
	ld (TECLAS_SPEC),a
	pop hl
	pop de
	pop bc
	ret

; orden del original: arriba, abajo, izquierda, derecha, fuego
BITS_MANDO:
	db 08h,04h,02h,01h,10h
TECLAS:					; (fila, mascara) de la matriz del MSX
	db 8,20h			; cursor arriba
	db 8,40h			; cursor abajo
	db 8,10h			; cursor izquierda
	db 8,80h			; cursor derecha
	db 8,01h			; espacio

; REDEFINE (8749h): pide las 5 teclas con los textos del original y lee la matriz del MSX.
REDEFINE:
	push iy				; el menu lleva su posicion en IY
	ld ix,87C8h			; "UP  ","DOWN","LEFT","RIGH","FIRE" (5 bytes cada uno)
	ld iy,TECLAS
	ld b,5
.k:	push bc
	push ix
	ld de,48ACh
	call 893Ch			; texto del original
	call 89F9h			; pausa del original
.suelta:				; esperar a que no haya ninguna tecla pulsada
	call TECLA_PULSADA
	jr nz,.suelta
.espera:
	call TECLA_PULSADA
	jr z,.espera
	ld (iy+0),c
	ld (iy+1),a
	inc iy
	inc iy
	pop ix
	ld de,5
	add ix,de
	pop bc
	djnz .k
	pop iy
	call 89F9h
	xor a
	ld (882Ah),a
	jp 7C59h

; Busca una tecla pulsada en las filas 0-10: NZ si hay; C = fila, A = mascara de un solo bit
TECLA_PULSADA:
	ld c,0
.f:	in a,(PPIC)
	and 0F0h
	or c
	out (PPIC),a
	in a,(PPIB)
	cpl
	or a
	jr nz,.hay
	inc c
	ld a,c
	cp 11
	jr nz,.f
	xor a
	ret
.hay:	ld b,a				; dejar solo el bit mas bajo
	neg
	and b
	ret

;------------------------------------------------------------------------------------------
; Sonido (8732h): el altavoz del Spectrum se imita con el volumen del canal A del PSG (tonos
; apagados en el mezclador, el canal da su nivel fijo). Mismo bucle que el original, con el
; contador de espera ajustado a la espera de las M1 del MSX: C' = C - C/16 - C/32.
; IY+0 = medios periodos, IY+1 = espera.
;------------------------------------------------------------------------------------------
PITIDO:
	ld b,(iy+0)
	ld a,(iy+1)
	ld c,a
	or a
	jr nz,.c
	ld c,0E8h			; 256 * 0,906
	jr .ok
.c:	srl a
	srl a
	srl a
	srl a
	ld e,a				; C/16
	srl a				; C/32
	add a,e
	ld e,a
	ld a,c
	sub e
	jr nz,.c2
	inc a
.c2:	ld c,a
.ok:	ld a,8
	out (PSGA),a
	ld a,0Ch
.lazo:	push bc
	xor 0Ch
	out (PSGW),a
.e:	dec c
	jr nz,.e
	pop bc
	djnz .lazo
	xor a
	out (PSGW),a
	ret

;------------------------------------------------------------------------------------------
	ALIGN 256
TABLA_COLOR:				; atributo del Spectrum -> tinta*16 + fondo del TMS9918
	; colores del Spectrum (normal, brillo) -> TMS9918
	; 0 negro 1, azul 4/5, rojo 6/8, magenta 13, verde 2/3, cian 7, amarillo 10/11, blanco 14/15
	LUA ALLPASS
		local n = {1,4,6,13,2,7,10,14}
		local b = {1,5,8,13,3,7,11,15}
		for a = 0, 255 do
			local ink = a % 8
			local pap = math.floor(a / 8) % 8
			local br = math.floor(a / 64) % 2
			local t = (br == 1) and b or n
			sj.add_byte(t[ink+1] * 16 + t[pap+1])
		end
	ENDLUA
CACHE:	ds 400h			; 4 paginas: tercio 0 bajo/alto, tercio 1 bajo/alto
FIN_CAPA:
	ASSERT FIN_CAPA <= 5B00h

	SAVEBIN "hh_msx.bin",4000h,0C000h
