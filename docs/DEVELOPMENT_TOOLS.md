# Kehitystyökalut (asennus ja käyttö)

## Origin RLE -dekooderi (`tools/origin_rle/`)

Origin/Wing Commander/Strike Commander -RLE:n puhdas Python-toteutus:
muotokuvat (SHAPE, "line records") ja täysruutukuvat (SCREEN, code-based
RLE, skip/literal). Mukana myös kooderit, joten omia assetteja voi tehdä.

```powershell
# Paketin oma testi (ei vaadi pelidataa):
python -m tools.origin_rle.cli selftest

# Yksittäinen SHAPE-frame PNG:ksi (valinnainen raaka 768 tavun VGA-paletti):
python -m tools.origin_rle.cli shape frame.bin out.png --palette palette.raw

# 320x200 täysruutukuva:
python -m tools.origin_rle.cli screen frame.bin out.png --width 320 --height 200
```

Moduuli: `from tools.origin_rle import rle` → `decode_shape`, `encode_shape`,
`decode_screen`, `encode_screen`. Vanha `tools/cutscenes/shp.py` on edelleen
olemassa; uusi dekooderi on testattu tuottamaan identtinen tulos sen kanssa
(`shots/rle_real_154.png`, 320×200, 13 556 maalattua pikseliä).

## Originator (`tools/originator/`)

AllTinkerin Origin-data-katselin ja -exportteri (v0.3.07c, 64-bit Windows):
tukee Strike Commanderin PAK/TRE/IFF-kontteja, RLE-muotoja, paletteja,
3D-malleja, ääntä ja leikkauksia. Lataus:

```
https://www.wcnews.com/chatzone/attachments/originator-v0-3-07c-zip.14252/
```

Zip ja `Originator.exe` ovat paikallisesti `tools/originator/`-kansiossa
(gitignore, ei jaeta). Käynnistys: `tools\originator\Originator.exe`.
Vaati VC++ 64-bit runtimea: https://aka.ms/vs/17/release/vc_redist.x64.exe

## Muut käytetyt työkalut

| Työkalu | Polku | Käyttö |
|---------|-------|--------|
| Godot 4.7.2 (uusin vakaa) | `tools/godot/Godot_v4.7.2-stable_win64.exe` | peli + testit |
| Python 3.15 | `C:\Python315\python.exe` | format-työkalut |
| libRealSpace (`master 2690b2b`) | `tools/librealspace/` | referenssi: ohjaamon layout, PROG-opkoodit |
| Pillow, NumPy | pip | kuvankäsittely |
| ImageMagick 7 | `magick` | kuvien vertailu/crop |
| FFmpeg | `imageio-ffmpeg` / `C:\Program Files\Hybrid\64bit\ffmpeg.exe` | videot |
| Git | `git` | versiohallinta |

## Pelidata

Kaikki dekooderit lukevat alkuperäisen pelin `SC.dat`:n ajonaikaisesti
`SC_GAME_DIR`-ympäristömuuttujan perusteella. Mitään Origin/EA-dataa ei
tallenneta projektiin.
