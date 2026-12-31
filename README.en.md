[Español](README.md) · **English** · [日本語](README.ja.md)

# Hammer Head MSX

<img src="capturas/portada.png" alt="Hammer Head cover" width="250">

*Cover of the Amstrad CPC disk edition. Artist: Ángel Luis Sánchez.*

An MSX conversion of **Hammer Head** (Postum Soft / Zigurat Software, 1992), made from the ZX Spectrum version. It runs on any MSX with 64 KB of RAM.

An MSX version existed in 1992, but no copy is known. This conversion is new. It is not the lost version and does not imitate it.

| | |
|---|---|
| ![Loading screen](capturas/01_pantalla_de_carga.png) | ![Menu](capturas/02_menu.png) |
| ![Level introduction](capturas/03_fase.png) | ![Game](capturas/04_partida.png) |
| ![Game](capturas/06_partida.png) | ![Game](capturas/07_partida.png) |

## Download

[`releases/Hammer_Head_MSX_v1.0.zip`](releases/Hammer_Head_MSX_v1.0.zip) contains the tape in CAS format.

| File | Size | SHA-1 |
|---|---|---|
| `Hammer Head MSX (2026)(araubi)(ES).cas` | 54384 | `8ee78f68d36fc50de4b31a2336b966fed48e7170` |

## Requirements and loading

- MSX1 or later with 64 KB of RAM.
- Load command: `BLOAD"CAS:",R`

If a read error occurs, the border becomes red and the load stops. In that case, reset the MSX, rewind the tape and load again.

The load takes about 3 minutes. Tested in openMSX with Sony HB-20P (MSX1), Philips VG-8020 (MSX1) and Sony HB-F900 (MSX2). Not tested on a real MSX.

## Controls

| Action | Keyboard | Joystick |
|---|---|---|
| Move | cursor keys | port 1 |
| Fire, and select in the menu | SPACE | button 1 |

The keyboard and the joystick work at the same time. The REDEFINE option of the menu changes the five keys.

At the start of a level, a sign shows its number. Press SPACE to continue.

## The conversion

The program is the Spectrum program. A new 2 KB layer replaces the routines that use the screen, the keyboard and the speaker.

- **Screen**: SCREEN 2. Each Spectrum cell uses one MSX cell. The colours are the nearest ones in the MSX palette.
- **Sound**: PSG channel A imitates the Spectrum speaker.
- **Speed**: the game does not limit its speed, like the original. The new layer does not send unchanged background cells to VRAM again.

| Machine | Time for one pass of the main loop |
|---|---|
| ZX Spectrum 48K | 125-126 ms |
| MSX | 128-133 ms |

Measured with the same game in a purpose-made emulator, with three games of 600 passes on each machine.

### Differences from the Spectrum

- In some cases the original reads outside the map when it checks collisions, and gets that data from the ROM. On the MSX the data comes from the BIOS and can be different. This is rare.

## Build

You need sjasmplus 1.24, Python 3 and your own copy of the ZX Spectrum tape. The repository does not contain the original tape or its disassembly.

```
cd fuentes
python3 ../herramientas/extrae.py Hammer-Head.tzx .
python3 ../herramientas/pantalla.py pantalla.scr pantalla.bin
sjasmplus msx.asm
sjasmplus cargador.asm
python3 ../herramientas/cinta.py cargador.bin hh_msx.bin pantalla.bin HammerHead
```

The file `HammerHead.cas` is identical, byte for byte, to the file in the download. `cinta.py` also makes the tape in TSX format.

| Folder | Contents |
|---|---|
| `fuentes/` | `msx.asm` (MSX layer and patches) and `cargador.asm` (tape loader) |
| `herramientas/` | Tools to extract the Spectrum tape, convert the loading screen and build the tape |
| `releases/` | CAS tape |
| `capturas/` | Screenshots for this README |

## Credits

**Hammer Head** (1992)

- Development: Postum Soft
- Production: Zigurat Software
- Program: Hernán Castillo Brián, according to the databases. The ending of the game says "Adaptation Castillo Gaucho".
- Cover art: Ángel Luis Sánchez

Sources: [Computer Emuzone](https://computeremuzone.com/ficha/745/hammer-head), [SPA2](https://spa2.speccy.org/en/archive/listing/zigurat), [World of Spectrum](https://worldofspectrum.org/archive/software/games/hammer-head-zigurat-software), [Amstrad ESP](https://amstrad.es/doku.php?id=juegos:hammerhead), [MobyGames](https://mobygames.com/game/hammer-head), [DeVuego](https://www.devuego.es/bd/en/fgame/hammer-head).

**MSX conversion** (2026)

- araubi, with Claude (Anthropic)

## License and notices

- Python tools: MIT license ([`LICENSE`](LICENSE)).
- Documentation, assembler sources and screenshots: CC BY-NC-SA 4.0 ([`LICENSE-DOCS`](LICENSE-DOCS)).
- Hammer Head, its cover, its code, its graphics and its maps belong to their owners. The tape in `releases/` contains this material. This project has no relation to them and is not for profit.
- If a rights holder asks for it, this content will be removed. To ask, open an issue.
