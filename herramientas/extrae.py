# Saca de la cinta original de ZX Spectrum (.tzx o .tap) lo que hace falta para la version de MSX.
# Codigo propio (araubi, con Claude, 2026). MIT.
# Uso: python extrae.py Hammer-Head.tzx carpeta_de_salida
#   hammerhead.bin: imagen 5B00h-FFFFh, igual que la deja el cargador de la cinta
#   pantalla.scr:   pantalla de carga (6912 bytes)
import os
import sys
import hashlib

LARGO = 49132                    # bloque unico del juego, se carga en 4000h
SHA1 = '2438373f67a195fbf826d775c7068b42ca04b468'                      # hammerhead.bin de la cinta conocida

cinta = open(sys.argv[1], 'rb').read()
salida = sys.argv[2]


def bloques(d):
    """Devuelve los datos de cada bloque de un TZX (10h, 11h, 14h) o de un TAP."""
    if d[:7] != b'ZXTape!':
        p = 0
        while p + 2 <= len(d):
            n = int.from_bytes(d[p:p + 2], 'little')
            yield d[p + 2:p + 2 + n]
            p += 2 + n
        return
    p = 10
    while p < len(d):
        t = d[p]
        p += 1
        if t == 0x10:
            n = int.from_bytes(d[p + 2:p + 4], 'little'); ini = p + 4
        elif t == 0x11:
            n = int.from_bytes(d[p + 15:p + 18], 'little'); ini = p + 18
        elif t == 0x14:
            n = int.from_bytes(d[p + 7:p + 10], 'little'); ini = p + 10
        else:
            fijos = {0x12: 4, 0x20: 2, 0x22: 0, 0x24: 2, 0x25: 0, 0x2A: 4, 0x2B: 5}
            if t in fijos: p += fijos[t]
            elif t in (0x21, 0x30): p += 1 + d[p]
            elif t == 0x13: p += 1 + 2 * d[p]
            elif t == 0x32: p += 2 + int.from_bytes(d[p:p + 2], 'little')
            elif t == 0x33: p += 1 + 3 * d[p]
            else: sys.exit('Bloque TZX %02Xh sin soporte' % t)
            continue
        yield d[ini:ini + n]
        p = ini + n


for b in bloques(cinta):
    if len(b) == LARGO + 2:      # byte de tipo + datos + suma
        datos = b[1:-1]
        break
else:
    sys.exit('La cinta no tiene el bloque de %d bytes del juego' % LARGO)

mem = bytearray(0x10000)
mem[0x4000:0x4000 + LARGO] = datos
mem[0x7208:0x10000] = mem[0x71A4:0xFF9C]      # el cargador original sube el juego 64h bytes
juego = bytes(mem[0x5B00:])
if hashlib.sha1(juego).hexdigest() != SHA1:
    print('Aviso: la imagen no es la de la cinta conocida; los parches pueden no servir')
open(os.path.join(salida, 'hammerhead.bin'), 'wb').write(juego)
open(os.path.join(salida, 'pantalla.scr'), 'wb').write(datos[:6912])
