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

## Oracle- ja esitystyökalut (`tools/`)

| Työkalu | Käyttö |
|---------|--------|
| `oracle_walk.ps1` | Ajaa tehtäviä N kertaa, kerää spawns.json, vertaa baselineen tai tallentaa ensimmäisen (`-Missions "MISN-1A,MISN-1C" -Repeats 2 -Seed 12345 -Data ...`). Yhteenveto `tmp\oracle\walk_summary.json`. |
| `oracle_artifacts.py` | Logista artefaktiksi: `spawns` (SPWN-rivit → JSON) tai `campaign` (tallennus → JSON). |
| `compare_oracle.py` | Vertaa baseline ↔ kandidaatti toleransseilla (spawn ±1 s / ±10 m, kampanja 0). Exit 0 = PASS. |
| `save_diff.py` | Kahden SCB1.22-tallennuksen aluepohjainen vertailu (u16/u32-tulkinnat + CSV) Save Matrix -keräykseen. |
| `save_candidate_finder.py` | Etsii tallennuspareista kenttäkandidaatit. |
| `make_gif.py` | PNG-kehyssarja → liikkuva GIF esityksiin (`--fps`, `--scale`, `--max`). |
| `port_capture.ps1` | Ikkunakaappaus sarjana PNG-ruutuja + manifest.json (vaatii näkyvän ikkunan). |
| `make_pptx.py` | Johtoryhmäesitys (11 diaa) datasta: `--walk tmp\oracle\walk_summary.json --verify "..." --out esitys\...pptx`. |
| `rebuild_dokumentaatio.py` | Kokoaa kaikki dokumentit `dokumentaatio.txt`-nidokseksi (`tmp\dokumentaatio.NEW.txt` → kopioi itse). |
| `tmp\dbx\tools\dbx_control.py` | DOSBox-X-debuggerin ohjaus: `ping`, `break`, `exec "<komento>"`, `batch ...` ja `serve`-jono (`tmp\dbx\queue\*.cmd` → `.out`). |
| `tmp\dbx\tools\sendkeys_force.py` | Näppäinsyöttö DOSBox-X-ikkunaan (pakotettu fokus ennen jokaista näppäintä). Vaatii tuoreen `tmp\dbx\dosbox.pid`. |
| `tmp\dbx\tools\mouse_click.py` | Hiiriklikkaus DOSBox-X-ikkunaan: pelin 320×200-koordinaateilla tai ikkunasuhteella (`--frac`). |
| `game\tools\dump_mission.gd` | Tehtävätiedoston (tai kaikkien `MISSIONS/*.IFF`) raakadumpaus: `--in=... --out=...` tai `--outdir=...`. |
| `game\tools\headless_audit.gd` | PROG/GAMEFLOW/REQU/SPOT-headless-auditointi parserien kautta: `-- --dir=...` → `tmp\headless_audit\audit.md` + AUDIT-rivit. Regressio: `prog_coverage_test`, `gameflow_coverage_test`. |
| `game\tools\adl_probe.gd` | .ADL-musiikkitiedostojen entry/header-probe (PAK-entryt, XMIDI-sekvenssimäärät, timbre-puutteet). |
| `game\tools\photo_layout_probe.gd` | Photo-ohjaamon asetteluprobe: tulostaa jokaisen moduulin reiän ja live-tason projisoidut ruutukoordinaatit (ero 0,0 = täsmää). |

### Automaattinen läpipeluu + huonekaappaukset

Ikkunallinen (ei `--headless` - kaappaus vaatii oikean renderöijän) kampanja-ajo,
joka kuvaa jokaisen huoneen PNG:ksi ja lopettaa itsensä, kun kampanja on ohi:

```powershell
& tools\godot\Godot_v4.7.2-stable_win64.exe --path game --auto=campaign `
  --campaign_auto --autopilot --demo --speed=4 `
  --shot_stages="C:/AI_Projektit/strike commander/tmp/lapipeluu" `
  --dir="C:/Gog games/Strike Commander"
```

- `--speed=N`: `Engine.time_scale = N` (4 = nelinkertainen nopeus; `--fast` = 10).
- `--shot_stages=DIR`: yksi `NNN_<stage>_<screen|flight>.png` per huone. Huoneen
  vaihtuessa kuvataan 1 s kuluttua, jotta sisältö ehtii piirtyä.
- `--campaign_auto` ikkunallisena lopettaa ajettuaan kampanjan loppuun
  (`CAMPAIGN COMPLETE stage=... game_over=...`) ja sisältää 5 min lentokohtaisen
  watchdogin, joka pakottaa jumiutuneen lennon epäonnistumaan.
- Huom: `--shot`/`--shot_stages` ohitetaan `--headless`-ajossa (dummy-renderöijä).
- Huom: peliprosessi voi irrota PowerShell-kuoresta; tapa peli vain tarkalla
  PID:llä (`taskkill /PID <id> /T /F`), ei koskaan prosessinimellä.

### Autopilotti on testiväline (2026-12-20)

Autopilotin (`--autopilot`) tarkoitus on **todistaa, että jokainen lentotehtävä voidaan
suorittaa** ja että epäonnistumisesta haarautuvat linjat tavoittaa - ei pelata puolesta
taistelevana AI:na.

```powershell
& tools\godot\Godot_v4.7.2-stable_win64.exe --path game --headless `
  --auto=flight --mission=MISSIONS/MISN-E2.IFF --autopilot --ap_fire `
  --log --seed=22 --timeout=900 --dir="C:/Gog games/Strike Commander"
```

- `--ap_fire`: ilman tätä autopilotti EI laukaise aseita (oletus 2026-12-18 alkaen).
  Tehtävän läpäisytestissä se yleensä tarvitaan - muuten maali jää eloon ja ajo jatkuu.
- `--auto_loadout`: valitsee aseet tehtävän sisällön mukaan - ilmaherruus (vihollisia
  enemmän ilmassa): SWINDERM/AMRAAM; maahyökkäys: AGM-65D/MK82. Muut asepaikat
  säilyttävät koneen omat oletukset. Tulostaa `AUTOLOADOUT`-rivin `--log`-tilassa.
- `--speed=N` / `--timeout=S`: nopeuta ajoa / pidennä aikarajaa pitkille tehtäville.
- `--campaign_flight_timeout=S`: `campaign_auto`-ajossa pakottaa lennon epäonnistumaan
  S sekunnin jälkeen (oletus 180) - näin epäonnistumishaarat tarkastetaan nopeasti.
- Toistokynnys (docs/ORACLE_TESTING_PROTOCOL.md): 3 ajoa "toimii"-tuomioon,
  5 "rikki"-tuomioon, siemenet 11/22/33.

Determinismiajo vaatii `--seed=12345`; ilman siementä MISN-1C poikkesi 272.5 s kohdalla. Ikkunakaappaus (`port_capture.ps1`) ei toiminut tässä ympäristössä (ikkunan kahva ei saatavilla) – pelin oma `--shot` + eri `--frames`-arvot toimii ja tuottaa siistit kehykset.

## Pelidata

Kaikki dekooderit lukevat alkuperäisen pelin `SC.dat`:n ajonaikaisesti
`SC_GAME_DIR`-ympäristömuuttujan perusteella. Mitään Origin/EA-dataa ei
tallenneta projektiin.


## Session isolation (headless runs)

`Aja_Testit.ps1` uses its own engine copy and log directory per OpenCode
session by default (`%TEMP%\sc_reforged_<session-id>`). To force a dedicated
pair of paths:

```powershell
$env:SC_TEST_TEMP = "C:\Temp\sc_session_a\engine"
$env:SC_TEST_LOGS = "C:\Temp\sc_session_a\logs"
.\Aja_Testit.ps1 -Taydet 0 -Data "C:/AI_Projektit/SC-REFORGED"
```

HAVAINTO: headless runs have no window, so mouse clicks from other sessions
cannot reach them. The shared engine copy and `tmp/testit` logs were the real
collision channels; both are now isolated. For a full repository-level split,
run the session in a worktree (separate `tmp/` and `game/`). Windowed work
(DOSBox-X oracle, editor, VR) still needs a separate desktop/session or VM.
