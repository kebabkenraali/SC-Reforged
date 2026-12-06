# alkuperainen_purku/ – PAIKALLINEN, EI JAETA

Tähän kansioon tallennetaan alkuperäisestä Strike Commanderista johdettu tutkimusaineisto:
ohjelmatiedostojen purkulistaukset ja datavedokset. Aineisto auttaa pitämään remaken
yhteensopivana alkuperäisen kanssa kehityksen aikana.

**Sääntö: mitään tämän kansion sisällöstä ei commitoida, julkaista, paketoida eikä lähetetä
minnekään.** Kansio on `.gitignore`ssa (vain tämä README on versionhallinnassa), eikä
`tools/make_demo.py` kopioi sitä. GitHubiin joskus jaettava versio ei sisällä alkuperäistä
koodia eikä dataa; peli lukee kaiken pelaajan omasta asennuksesta.

Projektin dokumentteihin (`docs/PROG_VM.md`, `docs/GAMEFLOW_VM.md`) kirjataan vain omin
sanoin kirjoitetut havainnot, eivät listaukset.

## Sisällön luonti uudelleen

Sisältö syntyy omasta asennuksesta (GOG / CD), joten sen voi aina luoda uudelleen:

```powershell
python tools\decompile\pura_tulkit.py "C:\Gog games\Strike Commander"
```

(vaatii `pip install capstone`). Skripti on omaa koodia eikä sisällä alkuperäistä aineistoa.

## Työkalut (tarkistettu 21.11.2026)

Työkalut ovat projektin omissa `tools/`-kansioissa ja tarvittavat Python-paketit
ovat asennettuna. Alkuperäinen data on pelaajan omassa asennuksessa (tässä
`C:/AI_Projektit/SC-REFORGED`), ei repositorissa.

```powershell
# 1) MZ-ohjelmien purkaminen "atomeiksi" (capstone 5.0.9)
python tools\decompile\pura_tulkit.py "C:/AI_Projektit/SC-REFORGED"
#    -> STRIKE.EXE:n PROG-tulkki ja OPTTEST.EXE:n overlayt tähän kansioon

# 2) Animaatioiden tallennus DOS-emulaattorilla (unicorn 2.1.4)
$env:SC_GAME_DIR = "C:/AI_Projektit/SC-REFORGED"
python tools\cutscenes\trace_mid.py 1        # MID1:n display list -> JSON
python tools\cutscenes\subtitles.py          # tekstitykset

# 3) Grafiikoiden purku paikalliseen grafiikat/-kansioon (vain stdlib)
$env:SC_GAME_DIR = "C:/AI_Projektit/SC-REFORGED"
python tools\cutscenes\dump_grafiikat.py
#    -> paletti.png, 4 x <PAK>/NNN_FF.png, raaka/*.bin, objektit.txt

# 4) Halutun cutscenen renderöinti paikalliseksi kuvasarjaksi/sheetiksi
python tools\cutscenes\record_video.py est0 --frames 0,1000,2000,3000,4000,5000
#    -> alkuperainen_purku/videot/<nimi>/ (manifest.json, sheet.png, frame_*.png)

# 5) Tarkistus: kaikki pelidata luetaan alkuperäisistä tiedostoista
.\Aja_Testit.ps1 -Taydet 0 -Data "C:/AI_Projektit/SC-REFORGED"
```

`tools/cutscenes/sclib.py` lukee SC.dat:n suoraan, `emu.py` ajaa OPTTEST.EXE:n
unicornilla ja `shp.py` purkaa OPTSHPS/CONVSHPS-kuvat. Paketit: capstone, unicorn,
pefile, pillow, numpy. Mitään näistä tuotoksista ei saa commitoida.

## Sisältö

| Polku | Mitä |
|---|---|
| `STRIKE.EXE/prog_vm.asm` | tehtäväskriptien tulkki, käsittelijät nimetty opkoodeittain |
| `STRIKE.EXE/actions.asm` | toimintojen (`a1`–`bf`) suoritusfunktio |
| `OPTTEST.EXE/gameflow_vm.asm` | kampanjan efektitulkki, käsittelijät nimetty efekteittäin |
| `OPTTEST.EXE/overlay_segments.txt` | overlay-segmenttien sijainnit ja funktiomerkinnät |
| `OPTTEST.EXE/ovl_4b1e_*.asm` | keskustelut, tulosten (`misn2op`) luku, lennon aloitus, uusi kampanja |
| `OPTTEST.EXE/ovl_4b32_*.asm` | kirjanpitotapahtumat (`22 n`), peli ohi (`1d`), tappotaulu |
| `OPTTEST.EXE/ovl_4b36_*.asm` | aseidenlatausruutu (`16`), asekatalogi (`17`), kirjanpito (`19`) |
| `grafiikat/paletti.png` | VGA-paletti (256 väriä, 6 bittiä kanavaa kohti) |
| `grafiikat/GAMEFLOW_*/NNN_FF.png` | SHP-muotiset RLE-kuvat: PAK-entry N, frame F, läpinäkyvä tausta |
| `grafiikat/raaka/*.bin` | raa'at PAK/IFF-tiedostot vain paikallista lukemista varten |
| `grafiikat/objektit.txt` | OBJECTS-luettelo (peruspeli + Tactical Operations) |
| `videot/<nimi>/` | paikallisesti renderoidut cutscene-framet, sprite-sheet ja manifest |
| `tutkimus/` | istuntojen aikana tehdyt väliaikaiset listaukset ja vedokset |

Grafiikoiden purku 24.11.2026: 2260 PNG-frameä (OPTSHPS 906, CONVSHPS 1175,
OPTSHPS2 49, CONVSHP2 130), noin 6,9 Mt. Lähde on pelaajan oma asennus
`C:/AI_Projektit/SC-REFORGED`. Kuvat ovat vain paikallinen referenssi: remake
purkaa samat SHP-muodot itse ajonaikaisesti (`game/scripts/formats/sc_shape.gd`)
eikä käytä näitä PNG:iä pelissä.

Vanhemmat lineaariset vedokset ovat yhä kansiossa `docs/DEKOMPILU/` (sekin paikallinen).
