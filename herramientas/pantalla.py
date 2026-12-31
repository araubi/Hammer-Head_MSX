# Pantalla de carga del Spectrum (6912 bytes) -> SCREEN 2 del MSX (6144 patrones + 6144 colores).
# Codigo propio (araubi, con Claude, 2026). MIT. Uso: python pantalla.py scr.bin salida.bin [png]
import sys
s = open(sys.argv[1], 'rb').read()
N = [1, 4, 6, 13, 2, 7, 10, 14]; B = [1, 5, 8, 13, 3, 7, 11, 15]   # misma tabla que la capa MSX
def col(a):
    t = B if a & 64 else N
    return t[a & 7] * 16 + t[(a >> 3) & 7]
pat = bytearray(6144); cl = bytearray(6144)
for y in range(192):
    for c in range(32):
        a = ((y & 0xC0) << 5) | ((y & 7) << 8) | ((y & 0x38) << 2) | c
        v = (y >> 6) * 2048 + ((y >> 3) & 7) * 256 + c * 8 + (y & 7)
        pat[v] = s[a]; cl[v] = col(s[6144 + (y >> 3) * 32 + c])
open(sys.argv[2], 'wb').write(pat + cl)
if len(sys.argv) > 3:
    from PIL import Image
    P = [(0,0,0),(0,0,0),(33,200,66),(94,220,120),(84,85,237),(125,118,252),(212,82,77),(66,235,245),(252,85,84),(255,121,120),(212,193,84),(230,206,128),(33,176,59),(201,91,186),(204,204,204),(255,255,255)]
    im = Image.new('RGB', (256, 192))
    for y in range(192):
        for x in range(256):
            v = (y >> 6) * 2048 + ((y >> 3) & 7) * 256 + (x >> 3) * 8 + (y & 7)
            b = (pat[v] >> (7 - (x & 7))) & 1
            im.putpixel((x, y), P[cl[v] >> 4] if b else P[cl[v] & 15])
    im.resize((512, 384), Image.NEAREST).save(sys.argv[3])
