[Español](README.md) · [English](README.en.md) · **日本語**

# Hammer Head MSX

<img src="capturas/portada.png" alt="Hammer Head のパッケージ" width="250">

*Amstrad CPC ディスク版のパッケージ。作者：Ángel Luis Sánchez*

**Hammer Head**（Postum Soft / Zigurat Software、1992年）の MSX 移植版です。ZX Spectrum 版をもとに作りました。RAM 64 KB の MSX で動きます。

1992年に MSX 版が存在しましたが、現存するコピーは知られていません。この移植版は新しく作ったもので、失われた MSX 版そのものでも、その再現でもありません。

| | |
|---|---|
| ![ロード画面](capturas/01_pantalla_de_carga.png) | ![メニュー](capturas/02_menu.png) |
| ![面の開始画面](capturas/03_fase.png) | ![ゲーム画面](capturas/04_partida.png) |
| ![ゲーム画面](capturas/06_partida.png) | ![ゲーム画面](capturas/07_partida.png) |

## ダウンロード

[`releases/Hammer_Head_MSX_v1.0.zip`](releases/Hammer_Head_MSX_v1.0.zip) に CAS 形式のテープが入っています。

| ファイル | サイズ | SHA-1 |
|---|---|---|
| `Hammer Head MSX (2026)(araubi)(ES).cas` | 54384 | `8ee78f68d36fc50de4b31a2336b966fed48e7170` |

## 動作環境とロード

- RAM 64 KB の MSX1 以降
- ロードのコマンド：`BLOAD"CAS:",R`

読み込みエラーが起きると、画面の枠が赤くなり、ロードが止まります。その場合は MSX をリセットし、テープを巻き戻して、もう一度ロードしてください。

ロードには約3分かかります。openMSX のソニー HB-20P（MSX1）、フィリップス VG-8020（MSX1）、ソニー HB-F900（MSX2）で動作を確認しました。実機では確認していません。

## 操作

| 動作 | キーボード | ジョイスティック |
|---|---|---|
| 移動 | カーソルキー | ポート1 |
| 攻撃、メニューの決定 | スペース | ボタン1 |

キーボードとジョイスティックは同時に使えます。メニューの REDEFINE で5つのキーを変更できます。

面の開始時に番号が表示されます。スペースキーを押すと始まります。

## 移植の内容

プログラム本体は Spectrum 版のものです。画面、キーボード、スピーカーを使うルーチンを、新しく作った 2 KB のプログラムに置き換えました。

- **画面**：SCREEN 2。Spectrum の1マスを MSX の1マスで表示します。色は MSX のパレットのうち最も近いものです。
- **音**：PSG のチャンネル A で Spectrum のスピーカーの音を再現します。
- **速度**：原作と同じく、速度の制限はありません。変化のない背景のマスは VRAM に再送しません。

| 機種 | メインループ1回の時間 |
|---|---|
| ZX Spectrum 48K | 125～126 ms |
| MSX | 128～133 ms |

自作のエミュレータで、同じ操作のゲームを使って測定しました。各機種で600ループを3回測定しています。

### Spectrum 版との違い

- 原作は当たり判定のときに、まれにマップの外を読み、ROM のデータを使います。MSX では BIOS のデータを読むため、値が異なることがあります。

## ビルド

sjasmplus 1.24、Python 3、および自分で用意した ZX Spectrum 版のテープが必要です。このリポジトリには、原作のテープも逆アセンブル結果も含まれていません。

```
cd fuentes
python3 ../herramientas/extrae.py Hammer-Head.tzx .
python3 ../herramientas/pantalla.py pantalla.scr pantalla.bin
sjasmplus msx.asm
sjasmplus cargador.asm
python3 ../herramientas/cinta.py cargador.bin hh_msx.bin pantalla.bin HammerHead
```

できあがる `HammerHead.cas` は、配布ファイルとバイト単位で同じです。`cinta.py` は TSX 形式のテープも作ります。

| フォルダ | 内容 |
|---|---|
| `fuentes/` | `msx.asm`（MSX 用プログラムとパッチ）、`cargador.asm`（テープのローダ） |
| `herramientas/` | Spectrum 版テープの抽出、ロード画面の変換、テープ作成のツール |
| `releases/` | CAS テープ |
| `capturas/` | README 用のスクリーンショット |

## クレジット

**Hammer Head**（1992年）

- 開発：Postum Soft
- 制作：Zigurat Software
- プログラム：Hernán Castillo Brián（各データベースによる）。ゲームのエンディングには「Adaptation Castillo Gaucho」と表示されます。
- パッケージアート：Ángel Luis Sánchez

出典：[Computer Emuzone](https://computeremuzone.com/ficha/745/hammer-head), [SPA2](https://spa2.speccy.org/en/archive/listing/zigurat), [World of Spectrum](https://worldofspectrum.org/archive/software/games/hammer-head-zigurat-software), [Amstrad ESP](https://amstrad.es/doku.php?id=juegos:hammerhead), [MobyGames](https://mobygames.com/game/hammer-head), [DeVuego](https://www.devuego.es/bd/en/fgame/hammer-head)

**MSX 移植版**（2026年）

- araubi（Claude〔Anthropic〕と共同）

## ライセンスと注意

- Python のツール：MIT ライセンス（[`LICENSE`](LICENSE)）
- ドキュメント、アセンブラのソース、スクリーンショット：CC BY-NC-SA 4.0（[`LICENSE-DOCS`](LICENSE-DOCS)）
- Hammer Head のパッケージアート、プログラム、グラフィック、マップの権利は各権利者にあります。`releases/` のテープにはこれらが含まれます。このプロジェクトは権利者とは関係がなく、非営利です。
- 権利者から依頼があれば、このコンテンツを削除します。Issue を開いてください。
