# Monta la cinta MSX de Hammer Head (TSX a 2400 baudios y CAS) desde los binarios ensamblados.
# Codigo propio (araubi, con Claude, 2026). MIT.
# Uso: python cinta.py cargador.bin hh_msx.bin pantalla.bin salida_sin_extension [2400|1200]
#   hh_msx.bin: imagen 4000h-FFFFh (capa MSX + juego); pantalla.bin: 6144 patrones + 6144 colores
import sys, struct

CAS_HDR = bytes.fromhex('1fa6debacc137d74')
car, img, pan, sal = sys.argv[1:5]
BAUDIOS = int(sys.argv[5]) if len(sys.argv) > 5 else 2400
car = open(car, 'rb').read(); img = open(img, 'rb').read(); pan = open(pan, 'rb').read()
assert len(img) == 0xC000 and len(pan) == 12288
def m(a, b): return img[a - 0x4000:b - 0x4000]
bloques = [
    ('cab', b'\xd0' * 10 + b'HAMMER'),      # cabecera de fichero binario (BLOAD)
    ('dat', car),                          # cargador (inicio, fin, ejecucion + codigo)
    ('dat', pan),                          # pantalla de carga
    ('dat', m(0xF380, 0x10000)),           # parte alta del juego (a 4800h y luego a F380h)
    ('dat', m(0x4000, 0x4800)),            # capa MSX
    ('dat', m(0x6500, 0xF380)),            # juego
]

# CAS: cada bloque empieza en multiplo de 8 con la cabecera 1F A6 DE BA CC 13 7D 74
cas = bytearray()
for k, d in bloques:
    while len(cas) % 8: cas.append(0)
    cas += CAS_HDR + d
open(sal + '.cas', 'wb').write(cas)

# TSX (TZX 1.21 con bloque 4Bh, "Kansas City Standard" del MSX). Tiempos en ciclos de 3,5 MHz.
# 2400 baudios: un 0 = 1 ciclo de 2400 Hz (2 pulsos de 729), un 1 = 2 ciclos de 4800 Hz (4 de 364/365).
# Tono guia de 4800 Hz: largo 3,3 s (antes del nombre) y corto 1,7 s (antes de cada bloque de datos).
PULSO0, PULSO1 = (729, 365) if BAUDIOS == 2400 else (1458, 729)
def b4b(datos, pulsos_guia, pausa_ms):
    cuerpo = struct.pack('<HHHHHBB', pausa_ms, PULSO1, pulsos_guia, PULSO0, PULSO1, 0x24, 0x54) + datos
    return b'\x4b' + struct.pack('<I', len(cuerpo)) + cuerpo

def texto(t): t = t.encode('latin-1'); return bytes([len(t)]) + t
info = [(0x00, 'Hammer Head (MSX)'), (0x01, 'Zigurat Software'), (0x02, 'Postum Soft / Hernan Castillo Brian'),
        (0x03, '1992'), (0x04, 'Espanol'), (0x05, 'Arcade'),
        (0xFF, 'Conversion a MSX1 (64 KB) desde la version de ZX Spectrum, 2026. BLOAD"CAS:",R')]
arch = bytes([len(info)]) + b''.join(bytes([i]) + texto(t) for i, t in info)
tsx = bytearray(b'ZXTape!\x1a\x01\x15')
tsx += b'\x32' + struct.pack('<H', len(arch)) + arch
for n, (k, d) in enumerate(bloques):
    if k == 'cab':
        tsx += b4b(d, 32000 if BAUDIOS == 2400 else 16000, 1000)   # 3,3 s de tono guia
    else:
        tsx += b4b(d, 16000 if BAUDIOS == 2400 else 8000, 1500 if n < len(bloques) - 1 else 2000)   # 1,7 s
open(sal + '.tsx', 'wb').write(tsx)
seg = sum((16000 if k == 'dat' else 32000) / 9600 + len(d) * 11 / BAUDIOS + 1.5 for k, d in bloques)
print('bloques', [len(d) for k, d in bloques], 'cas', len(cas), 'tsx', len(tsx), 'duracion ~%.0f s' % seg)
