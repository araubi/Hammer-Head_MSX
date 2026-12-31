**Español** · [English](README.en.md) · [日本語](README.ja.md)

# Hammer Head MSX

<img src="capturas/portada.png" alt="Portada de Hammer Head" width="250">

*Portada de la edición en disco para Amstrad CPC. Autor: Ángel Luis Sánchez.*

Conversión a MSX de **Hammer Head** (Postum Soft / Zigurat Software, 1992), hecha a partir de la versión de ZX Spectrum. Funciona en cualquier MSX con 64 KB de RAM.

En 1992 hubo una versión de MSX, pero no se conoce ninguna copia. Esta conversión es nueva: no es la versión perdida ni la imita.

| | |
|---|---|
| ![Pantalla de carga](capturas/01_pantalla_de_carga.png) | ![Menú](capturas/02_menu.png) |
| ![Presentación de fase](capturas/03_fase.png) | ![Partida](capturas/04_partida.png) |
| ![Partida](capturas/06_partida.png) | ![Partida](capturas/07_partida.png) |

## Descarga

[`releases/Hammer_Head_MSX_v1.0.zip`](releases/Hammer_Head_MSX_v1.0.zip) contiene la cinta en formato CAS.

| Fichero | Tamaño | SHA-1 |
|---|---|---|
| `Hammer Head MSX (2026)(araubi)(ES).cas` | 54384 | `8ee78f68d36fc50de4b31a2336b966fed48e7170` |

## Requisitos y carga

- MSX1 o superior con 64 KB de RAM.
- Orden de carga: `BLOAD"CAS:",R`

Si hay un error de lectura, el borde se pone rojo y la carga se detiene. En ese caso, reinicia el MSX, rebobina la cinta y repite la carga.

La carga dura unos 3 minutos. Probado en openMSX con Sony HB-20P (MSX1), Philips VG-8020 (MSX1) y Sony HB-F900 (MSX2). No se ha probado en un MSX real.

## Controles

| Acción | Teclado | Joystick |
|---|---|---|
| Mover | cursores | puerto 1 |
| Disparar y elegir en el menú | ESPACIO | botón 1 |

El teclado y el joystick funcionan a la vez. La opción REDEFINE del menú cambia las cinco teclas.

Al empezar una fase aparece un cartel con su número. Pulsa ESPACIO para continuar.

## La conversión

El programa es el del Spectrum. Una capa nueva de 2 KB sustituye las rutinas que usan la pantalla, el teclado y el altavoz.

- **Pantalla**: SCREEN 2. Cada casilla del Spectrum ocupa una casilla del MSX. Los colores son los más próximos de la paleta del MSX.
- **Sonido**: el canal A del PSG imita el altavoz del Spectrum.
- **Velocidad**: el juego no limita su velocidad, igual que el original. La capa nueva no vuelve a enviar a la VRAM las casillas de fondo que no cambian.

| Máquina | Tiempo por vuelta del bucle principal |
|---|---|
| ZX Spectrum 48K | 125-126 ms |
| MSX | 128-133 ms |

Medidas con la misma partida en un emulador propio, tres partidas de 600 vueltas en cada máquina.

### Diferencias con el Spectrum

- En algunos casos el original lee fuera del mapa al comprobar los choques, y esos datos salen de la ROM. En el MSX salen de la BIOS y pueden ser otros. Ocurre pocas veces.

## Compilar

Hace falta sjasmplus 1.24, Python 3 y una copia propia de la cinta de ZX Spectrum. El repositorio no contiene la cinta original ni su desensamblado.

```
cd fuentes
python3 ../herramientas/extrae.py Hammer-Head.tzx .
python3 ../herramientas/pantalla.py pantalla.scr pantalla.bin
sjasmplus msx.asm
sjasmplus cargador.asm
python3 ../herramientas/cinta.py cargador.bin hh_msx.bin pantalla.bin HammerHead
```

El fichero `HammerHead.cas` es igual, byte a byte, al de la descarga. `cinta.py` genera también la cinta en formato TSX.

| Carpeta | Contenido |
|---|---|
| `fuentes/` | `msx.asm` (capa MSX y parches) y `cargador.asm` (cargador de la cinta) |
| `herramientas/` | Extracción de la cinta de Spectrum, conversión de la pantalla de carga y montaje de la cinta |
| `releases/` | Cinta CAS |
| `capturas/` | Capturas de este README |

## Créditos

**Hammer Head** (1992)

- Desarrollo: Postum Soft
- Producción: Zigurat Software
- Programa: Hernán Castillo Brián, según las bases de datos. El final del juego dice «Adaptation Castillo Gaucho».
- Portada: Ángel Luis Sánchez

Fuentes: [Computer Emuzone](https://computeremuzone.com/ficha/745/hammer-head), [SPA2](https://spa2.speccy.org/en/archive/listing/zigurat), [World of Spectrum](https://worldofspectrum.org/archive/software/games/hammer-head-zigurat-software), [Amstrad ESP](https://amstrad.es/doku.php?id=juegos:hammerhead), [MobyGames](https://mobygames.com/game/hammer-head), [DeVuego](https://www.devuego.es/bd/en/fgame/hammer-head).

**Conversión a MSX** (2026)

- araubi, con Claude (Anthropic)

## Licencia y avisos

- Herramientas en Python: licencia MIT ([`LICENSE`](LICENSE)).
- Documentación, fuentes en ensamblador y capturas: CC BY-NC-SA 4.0 ([`LICENSE-DOCS`](LICENSE-DOCS)).
- Hammer Head, su portada, su código, sus gráficos y sus mapas son de sus titulares. La cinta de `releases/` contiene ese material. Este proyecto no tiene relación con ellos ni ánimo de lucro.
- Si algún titular de derechos lo pide, este contenido se retira. Para pedirlo, abre una incidencia.
