; Cargador de cinta de Hammer Head MSX (codigo propio, araubi, con Claude, 2026, CC BY-NC-SA 4.0).
; Se carga con BLOAD"CAS:",R en D000h. Pone RAM en las paginas 1 y 2 (la BIOS se queda en la 0),
; se copia a 5800h (zona libre del juego) y lee con TAPION/TAPIN de la BIOS estos bloques:
;   1) pantalla de carga: 6144 bytes de patrones y 6144 de color, directos a la VRAM
;   2) F380h-FFFFh del juego, a 4800h (no se puede cargar en su sitio: ahi estan las variables
;      de la BIOS que usa la propia lectura de la cinta)
;   3) capa MSX, 4000h-47FFh
;   4) juego, 6500h-F37Fh
; y al final copia 4800h -> F380h, para el motor y salta a 4000h.

TAPION	equ 00E1h
TAPIN	equ 00E4h
EXPTBL	equ 0FCC1h
VDPD	equ 98h
VDPC	equ 99h
PPIA	equ 0A8h
PPIC	equ 0AAh

TEMP_ALTO	equ 4800h
ALTO		equ 0F380h
LARGO_ALTO	equ 10000h-ALTO		; 0C80h
CAPA		equ 4000h
LARGO_CAPA	equ 0800h
JUEGO		equ 6500h
LARGO_JUEGO	equ ALTO-JUEGO

	org 0D000h
	output "cargador.bin"
	; cabecera de fichero BLOAD: inicio, fin, ejecucion
	dw INICIO_C, FIN_C-1, INICIO_C
INICIO_C:
	di
	; slot de la RAM de la pagina 3 (la que usa el BASIC) -> paginas 1 y 2
	in a,(PPIA)
	ld b,a
	and 0C0h			; slot primario de la pagina 3 en los bits 7-6
	ld c,a
	rrca
	rrca
	ld d,a				; ... en los bits 5-4 (pagina 2)
	rrca
	rrca
	ld e,a				; ... en los bits 3-2 (pagina 1)
	; subslot, si el slot primario esta ampliado
	ld a,c
	rlca
	rlca				; slot primario 0-3
	ld l,a
	ld h,0
	push de
	ld de,EXPTBL
	add hl,de
	pop de
	bit 7,(hl)
	jr z,.sin_sub
	ld a,(0FFFFh)			; registro de subslots (se lee invertido)
	cpl
	ld l,a
	and 0C0h			; subslot de la pagina 3 en los bits 7-6
	ld h,a
	rrca
	rrca
	or h
	ld h,a
	rrca
	rrca
	or h				; mismo subslot en las paginas 1, 2 y 3
	and 0FCh
	ld h,a
	ld a,l
	and 03h				; el de la pagina 0, como estaba
	or h
	ld (0FFFFh),a
.sin_sub:
	ld a,b
	and 0C3h			; paginas 0 y 3 como estaban
	or d
	or e
	out (PPIA),a
	; copiar la segunda parte a 5800h y seguir alli
	ld hl,PARTE2_ORIGEN
	ld de,5800h
	ld bc,PARTE2_FIN-PARTE2
	ldir
	jp 5800h

PARTE2_ORIGEN:
	phase 5800h
PARTE2:
	ld sp,5800h
	; VDP en SCREEN 2 con la imagen apagada
	ld hl,REGS
	ld bc,0800h
.r:	ld a,(hl)
	out (VDPC),a
	ld a,c
	or 80h
	out (VDPC),a
	inc hl
	inc c
	djnz .r
	; nombres 0..255 x 3, sprites fuera
	ld a,00h
	out (VDPC),a
	ld a,18h|40h
	out (VDPC),a
	ld b,3
.n:	xor a
.n2:	out (VDPD),a
	nop
	nop
	inc a
	jr nz,.n2
	djnz .n
	ld a,00h
	out (VDPC),a
	ld a,1Bh|40h
	out (VDPC),a
	ld a,0D0h
	out (VDPD),a
	; 1) pantalla de carga: patrones (0000h) y colores (2000h)
	call TAPION
	jp c,ERROR
	ld hl,0000h
	call VRAM_ESCRIBE
	ld bc,1800h
	call A_VRAM
	ld hl,2000h
	call VRAM_ESCRIBE
	ld bc,1800h
	call A_VRAM
	ld a,0E2h			; imagen encendida
	out (VDPC),a
	ld a,81h
	out (VDPC),a
	; 2) parte alta del juego a 4800h
	ld hl,TEMP_ALTO
	ld bc,LARGO_ALTO
	call BLOQUE
	; 3) capa MSX
	ld hl,CAPA
	ld bc,LARGO_CAPA
	call BLOQUE
	; 4) juego
	ld hl,JUEGO
	ld bc,LARGO_JUEGO
	call BLOQUE
	; motor parado
	in a,(PPIC)
	or 10h
	out (PPIC),a
	; ya no hace falta la BIOS: parte alta a su sitio
	di
	ld hl,TEMP_ALTO
	ld de,ALTO
	ld bc,LARGO_ALTO-1		; sin FFFFh: con la RAM en un slot ampliado es el registro de
	ldir				; subslots (el juego no usa ese byte, vale 0)
	ld sp,6500h
	jp CAPA

; lee un bloque (cabecera + BC bytes) a HL
BLOQUE:
	push hl
	push bc
	call TAPION
	pop bc
	pop hl
	jp c,ERROR
.b:	push hl
	push bc
	call TAPIN
	pop bc
	pop hl
	jp c,ERROR
	ld (hl),a
	inc hl
	dec bc
	ld a,b
	or c
	jr nz,.b
	ret

; lee BC bytes de la cinta y los manda a la VRAM (direccion ya puesta)
A_VRAM:
	push bc
	call TAPIN
	pop bc
	jp c,ERROR
	out (VDPD),a
	dec bc
	ld a,b
	or c
	jr nz,A_VRAM
	ret

VRAM_ESCRIBE:
	ld a,l
	out (VDPC),a
	ld a,h
	or 40h
	out (VDPC),a
	ret

; error de lectura: motor parado y borde rojo; hay que rebobinar y volver a cargar
ERROR:
	in a,(PPIC)
	or 10h
	out (PPIC),a
	ld a,08h
	out (VDPC),a
	ld a,87h
	out (VDPC),a
	di
	halt

REGS:	db 02h,0A2h,06h,0FFh,03h,36h,07h,01h
PARTE2_FIN:
	dephase
FIN_C:
	ASSERT PARTE2_FIN <= 5B00h
