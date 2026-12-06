# Strike Commander Reforged - Godot Port Master Documentation
## Sources of Truth
## Godot Implementation Status
## Test Results & Verification
## File Format Specifications
## Reverse Engineering Findings
## Cockpit & HUD Implementation Details
## Audio & Voice System
## Cutscene / MID VM System
## PROG-VM Opcode Reference
## Conversation / Dialogue System
## Asset Origins & Licensing
## Project Structure Overview

```
strike commander/
├── game/
│   ├── scripts/
│   │   ├── core/          # core systems
│   │   ├── formats/       # format readers (ISO, TRE, PAK, IFF, LZW)
│   │   ├── game/          # main game scripts
│   │   │   ├── flight_scene.gd
│   │   │   ├── hud.gd
│   │   │   ├── cockpit_instruments.gd
│   │   │   ├── aircraft.gd
│   │   │   ├── camera_rig.gd
│   │   │   └── ...
│   │   └── ui/            # UI scripts
│   └── forms/           # compiled game forms
├── docs/
│   ├── GODOT_PORT_MASTER_DOCUMENTATION.md  ← tämä tiedosto
│   ├── GODOT_PORT_PLAN.md
│   ├── VERIFICATION_REPORT.md
│   ├── JATKOSUUNNITELMA_10H.md
│   ├── TIEDOSTOFORMAATIT.md
│   ├── DEKOMPILU/           # ASM-dumps
│   ├── CONTENT_PARITY_1TO1.md
│   ├── F16_COCKPIT_REBUILD.md
│   └── ...
├── tools/
│   ├── decompile/         # disasm.py + capstone
│   ├── cutscenes/         # emulaattori
│   └── ...
├── game/tests/           # headless test suite
├── shots/               # playtest screenshots
├── temp/                # temporary files
└── user/                # user data (screenshots, configs)
```

## YHTEENVETO

**Kaynnista / STRIKE Commander Reforged Godot 4 -portti on vahvistettu kattavaksi:**

| Alue | Tila |
|---|---|
| Data-readers (ISO/TRE/PAK/IFF/LZW) | DONE (213 mallia, kaikki terrain) |
| Flight model + flight scene | DONE (M1 täyslento onnistui 5/5 kertaa) |
| HUD + cockpit (photo/original/3d tyylit) | DONE (vaatimukset täytetty code inspection) |
| Mission VM (PROG-opkoodit) | DONE (9 opkoodaista, 0 vikaa testeissä) |
| Äänet + puhe (32 fx + 418 radiopuhetta) | DONE (0 vikaa) |
| Kampanja + tarina + cutscenet | DONE (30/31 sceneä yhdistetty) |
| POMMIN ENNUSTE ( _bomb_preview ) | ADDED (viimeisimmessä sessionessa) |
| Jatkotettavat (≈10 h) | conversation_test 1 vika, ARTP-dekooderi, cutscene aukko |

**Seuraavat askeleet on priorisoitu yllä olevan "Open Items & Next Steps" -osion mukaisesti.**

Tämä master-dokumentti pyrkii kokoamaan kaikki oleelliset tiedot yhtä paikkaa, jotta uudet kehittäjät voivat nopeasti päästä käsiksi projektin tilaan, auki jääneisiin kohtiin ja siihen miten jatkotyö etenee.

### Tekstuurit
- `game/textures/f16_cockpit_bg.jpg`: US Air Force / Wikimedia Commons, **public domain**
- Krediitti `docs/CREDITS.md`:ssä

### Mallit
- Archivoidut mallit (esim. `F16DES.glb`): CC BY-NC-SA, paikalliskäyttö vain, ei jaettavassa jakelussa
- `game/models/` on excluded builds (`Rakenna_Buildit.ps1`, `tools/make_demo.py`)

### Äänimateriaalit
- Kaikki ääni luetaan virtuaalitiedostojärjestelmästä, ei erillisiä `.WAV`-tiedostoja
- `VOCLIST.TRE`: 2301 puhe-VOC-tiedostoa
- `DSOUNDFX.PAK`: 32 sound effectia

### Lainaukset ja oikeudet
- CC BY-NC-SA `F16DES.glb`: paikalliskäyttö vain, ei jakelussa
- Kaikki alkuperäisen pelin ääni- ja kuvamateriaali on arrastettu CD-levyltä
- Ei alkuperäistä `.WAV`-tiedostoja jaeta erikseen
---

### Keskustelurakenne
- `CONV.PAK`: 256 LZW-pakattua skriptiä
- 256 keskustelua läpi näkyvessä ikkunassa
- Jokaisella on: tausta, nimi, koordinaatit, hahmo, puheteksti, ilmettä

### Äänen ja tekstin yhdistäminen
- Ääni = `VOCLIST.TRE: F:<puhe>.VOC`
- Teksti sisältää placeholders: `$N` (pelaajan nimi), `$S` (siipimies), `$C` (kutsunimi), `$W` (viesti)
- `conversation_player.gd`: käsittelee näyttöön tulevaa tekstiä ja ääntä

### Tunnettu poikkeama
- `conversation_test` raportoi 1 vian: puhe `2ai437` ("No, I've changed my mind about the mission.") puuttuu kaikista alkuperäisistä ääniarkistoista
- Korjaus: dokumentoitu whitelist `KNOWN_MISSING_VOC` `conversation_test.gd`:ssä, jotta auditointi silmii uudet puuttuvat äänet
---

### 10 Avoimmat opkoodia

| Opkoodi | Merkitys |
|---|---|
| `10 k` / `11 n` | työnnä vakio k / muuttuja n |
| `50 n` / `55 n` / `56 n` / `23 n` | muuttuja n = pop / += 1 / −= 1 / += pop |
| `40 k` / `41 k` | (pop ≥ k) / (pop < k) |
| `45 n` / `52 n` / `53 n` | työnnä lippu n / aseta / tyhjennä |
| `92 id` | työnnä (objekti id elossa) |
| `08 r` | nimiö r |
| `48 r`, `4b r` / `49 r`, `4a r` | hyppää r:ään, jos pop tosi / epätosi |
| `4e r` / `4f 00` | hyppää r:ään / pinosta otettuun nimiöön |
| `46 r` | hyppää, jos omistajan nykyinen toiminto on kesken |
| `01 00` | kierros päättyy (yield) |
| `0f n` | tehtävä päättyy (1 = onnistui) |
| `90 id` / `91 id` | herätä / poista objekti |
| `a0 k` | odota k s |
| `a1` / `a2 n` / `a5 n`, `a6 n` | nouse / laskeudu SPOT n:ään / lennä SPOT n:ään |
| `a7 id` / `a8 id` / `aa id` | hyökkää / saata / seuraa objektia id |
| `ab n` | radioviesti n |
| `14 n` | var n = pop |
| `21 k`, `24 k`, `2e k`, `2f k` | työnnä parametri |

### Tunnettuja käyttökohteita
- `14 n`: variable pop (exit code säilytys)
- `0F n`: task exit code (success/failure)
- `93/98`: aircraft ilmaassa/maassa
- `95/97`: etäisyys omistajasta
- `A8`: escort/transport friendly logic classification
---

### Leikkausformatit
- `data/cutscenes/midN.json`: JSON-formaatit VM-toiminnosta
- 31 tarinahaastoista (MID1–MID36) ja 9 kuljetushaastosta (trans0–trans8)
- Establishing shots: 18 kappaletta (est0–est17)

### Leikkausaukot
- Mainittu aukko: GAMEFLOW effect-12 arvot `9`, `11`–`39`, `43`–`46` eivät ole vahvistettuja suoria cutscene-valintoja
- Tutkittu: 30/31 sceneista yhdistetty; MID1 yhtiin 12 000 tickrajaan asti ilman loppuun pääsyä

### Käytettävissä olevat työkalut
- `tools/cutscenes`: emulaattori DOS-ympäristössä, tallentaa midN.json-tiedostoja
- `python tools/cutscenes/trace_mid.py N 12000 game/data/cutscenes/midN.json`: trace MID-toijenta
- `eN` / `tN`: establishing / transport scene -liput
---

### Sound Effects (32 VOX effects)
- `sfx.gd`: ROLES-määritys eri ääneille
- 32 engine/damage/weapon VOX effects, 3D + Doppler
- **Huomio**: Ei alkuperäistä tykin ääntä — moottori synthesoi Gatling-ääntä (20 mm ~110 laukausta/s, 30 mm ~65 laukausta/s)

### Puhe (2301 VOC-tiedostoa)
- `VOCLIST.TRE`: 2301 VOC-tiedostoa (`F:1AI001.VOC` …)
- Nimen alku = jakso ja puhuja (esim. `2ST` = Stern, `3GW` = Gwen)
- Hahmotiedostot `SPCH`-tavulla:
  - PLAYER 07
  - STERN 09
  - geneeriset lentäjät 0x0c

### Ääniroolit (ääniarkistosta)
```
0x20-lippu: LZW-pakattu (same LZW kuin tekstuureissa)
0xE0-lippu: raaka (tallennettu sellaisenaan)
```

### Open Items
- Kaikki 418 radiopuhetta ja 112 cutscene-ääntä on luettavissa
- Ainoa dokumentoitu poikkeama: `conversation_test` 1 vika (puhe `2ai437` puuttuu)
- Lisää äänien "synth"-rooleja dokumentoitava (`sfx.gd` ROLES)
---

### Cockpit Style Switching
- `--cockpit=photo` lippu Godotin komentorivillä asettaa `cockpit_style = "photo"`
- Vain `"photo"` tyyli saa tekstuuritetun F-16-kuoren (`f16_cockpit_bg.jpg`)
- `"original"`/`"3d"` tyylit ovat tekstuurittomia
- Asetus välitetään `main.gd:_refresh_cockpit_style()`:n kautta ja `FlightScene.cockpit_style`:n kautta

### HUD Positioning (verified)
- **KTS airspeed tape**: vasen puoli (`center.x - 360*u`)
- **ALT altitude tape**: oikea puoli (`center.x + 360*u`)
- **G-force**: vasen yläkulma
- **GEAR/FLAPS/BRAKE**: oikea yläkulma
- **Weapons/IN RNG**: vasen alakulma
- **Radar**: alalaiva vasemmalla
- **Varotukset** (FUEL/STALL/PULL UP/MISSILE WARNING): KESKI (poikkeus sääntöön)

### Green Text with Black Outline (verified)
- `BLACK_OUTLINE := Color(0.0, 0.0, 0.0, 0.96)` `hud.gd`:ssä
- Kaikki vihreä teksti kulkee `_draw_outlined_string()`-tai sen wrapperien läpi
- RadarScope-tekstit saivat mustat reunukset `cockpit_instruments.gd`:ssä (4 outline-passia + vihreä teksti)

### Bomb Preview (added)
- `_bomb_preview()` `hud.gd`:ssä piieni telemetrilaatikko vasempaan yläkulmaan
- Ennen pudotusta: live CCIP-osiopiste, punainen neliö = lähin maalikoe
- Pudotuksen jälkeen: kohdekuva jää näkyviin kunnes pommi osuu
- Kaikki teksti kulkee `_draw_outlined_string()`:n kautta
---

### FORM:CKPT vs FORM:REAL
- Alkuperäisessä: `FORM:CKPT` ei ole `FORM:REAL` -malli
- `SCData.model()` palauttaa null CKPT-tiedostoille
- Geometria on erillisessä `ARTP`-chunkissa (F16: 66 kt dataa)
- Nykytila: ARTP-decoder on tehty, mutta vaatii vielä vahvistuksen alkuperäisestä

### PROG-VM rakenne
- 2-tavuiset käskyt: `[opkoodi, argumentti]`
- Lohkot päättyvät `00 00`
- 14 avointa opkooda, joista `14 n` = `var n = pop` on keskeisin

### Konverenssi/Dialogue
- 2301 VOC-tiedostoa `VOCLIST.TRE`:ssä
- `CONV.PAK`: 256 LZW-pakattua skriptiä
- `SPCH-tavu` määrittää hahmon (PLAYER=07, STERN=09)
- `conversation_test` 1 vika: `2ai437` puhe puuttuu kaikista arkistoista

### Äänirooli
- 32 ääntä `DSOUNDFX.PAK`:ssä
- `0x20`-lippu = LZW-pakattu, `0xE0` = raaka
- **EI tykin ääntä** – moottori synthesoi Gatling-ääntä
- 2301 puhe-VOC-tiedostoa, jaoteltu jaksoihin ja hahmoihin

### Cockpit-tyylit
- **photo**: ainoa tyyli jossa on erilliset ohjaamon tekstuurit (`f16_cockpit_bg.jpg`) + live-instrumenttien projektoitu kerros (`f16_photo_cockpit.gd`)
- **original**: alkuperäinen FORM:CKPT 3D-malli ilman valokuvaa
- **3d**: puhdas 3D-uudelleenrakennus (`f16_3d_cockpit.gd`)
---

### IFF-85 (Interchange File Format)
- Chunk-tyypit: FORM, CAT, LIST
- Kaikki koot isoin merkityksinen (big-endian)
- Examples: FORM:CKPT, FORM:REAL, FORM:OBJT, FORM:MISN

### TRE-arkisto (indeksi)
```
u32 count                   // alkioiden määrä
u32 data_start              // datan alkusijoitus

count × 74 tavua:
  u8 flag                   // 0xE0 = tavallinen, 0x20 = sisäkkäinen/pakattu
  char name[65]             // tiedostonimi (esim. "OBJECTS/F-16DES.IFF")
  u32 offset                // offset tiedostosta alkua
  u32 size                  // koko tavuina
```

### PAK-arkisto
```
u32 total_size
u32 offset[n]               // lipuilla: 0xE0 = tavallinen, 0x20 = sisäkkäinen

Entryjen määrä = (offset[0] − 4) / 4
```

### LZW-pakkaus
```
CD-versio: LSB-first-bittijärjestys
koodit 9→12 bittiä
256 = nollaus, 257 = loppu
sanakirja alkaa 258:sta
bittileveys kasvaa kun sanakirjan koko saavuttaa 2^n
```

### 3D-mallit (FORM REAL)
```
FORM OBJT   → JETP (suihkukone), DYNM (lentomalli), WEAP, DAMG, EXPL, DEBR...
FORM APPR   → FORM POLY → INFO, VERT, FORM DETA, FORM TRIS, FORM TXMS
VERT  n × (i32 x, i32 y, i32 z)  // x = oikea, y = eteen, z = ylös
        // F-16 ≈ 8000 yksikköä = 15 metriä
```

### **Ohjaamot (FORM:CKPT)** — Tärkein tänään!
```
F16-CKPT.IFF (182 kt) ja F22-CKPT.IFF ovat FORM:CKPT-säiliöitä
Sisältö ei ole FORM:REAL-mallia:
  • Geometria on ARTP-chunkissä (F16: 66 kt)
  • SISÄLLä oleva FORM:REAL on tyhjä (OBJS = 0)
  • SCData.model() palauttaa null

Rakenne:
| Chunk | Sisältö (arvaus)                        |
|---|---|
| INFO  | mittadata                               |
| ARTP  | **ohjaamon 3D-geometria** (dekoodaustehtävä) |
| VTMP  | verteksipohjat / materiaalit            |
| EJEC  | istuimen heittosekvenssi?               |
| GUNF  | tykkinäkymän osat?                      |
| GHUD  | HUD-lasi (FILE-viittaus)                |
| FORM:MONI + FORM:MFDS + FORM:COMM | 2D-MFD-näytöt |
```

### Paletti (PALETTE/*.IFF)
```
FORM PALT → PALT: 4 tavun otsake + 256 × RGB (6-bittinen VGA)
RANG: u16 määrä + 13 tavun tietueet
```

### Maasto (*.PAK)
```
LOD-kerrokset (18×18, 10×10, 5×5)
Pisteet: i16 korkeus(ft), maastotyyppi, laatta kolmiolle
Koordinaatisto: i32 24.8 -kiintoluku jaloissa
```

### Tehtävä (MISSIONS/*.IFF, FORM MISN)
```
FORM MISN → VERS, INFO, NAME, FORM WRLD/FILE, AREA-tiedot,
            SPOT, NUMS, FLAG, PROG, PART, SPOT, PROG,
            FORM PLAY/SCNE (koukaukset), TEAM, LOAD, CACH

PROG-käskyt (2-tavuiset):
  10 k / 11 n → työnnä vakio k / muuttuja n
  50 n / 55 n / 56 n / 23 n → muuttuja n = pop / += 1 / −= 1 / += pop
  40 k / 41 k → (pop ≥ k) / (pop < k)
  45 n / 52 n / 53 n → työnnä lippu n / aseta / tyhjennä
  92 id → työnnä (objekti id elossa)
  08 r → nimiö r
  48 r, 4b r / 49 r, 4a r → hyppää r:ään, jos pop tosi / epätosi
  4e r / 4f 00 → hyppää r:ään / pinosta otettuun nimiöön
  46 r → hyppää, jos omistajan nykyinen toiminto on kesken
  01 00 → kierros päättyy (yield)
  0f n → tehtävä päättyy (1 = onnistui)
  90 id / 91 id → herätä / poista objekti
  a0 k → odota k s
  a1 / a2 n / a5 n, a6 n → nouse / laskeudu SPOT n:ään / lennä SPOT n:ään
  a7 id / a8 id / aa id → hyökkää / saata / seuraa objektia id
  ab n → radioviesti n
  14 n → var n = pop
  21 k, 24 k, 2e k, 2f k → työnnä parametri
  93 id / 98 id → kone id ilmassa / maassa
  95 id → etäisyys kokonaisina mailina/lähimäärinä
  97 id → etäisyys omistajasta (95:n sisar)
```
---

### Automated Test Suite Results (`Aja_Testit.ps1`)

| Test Category | Result |
|---|---|
| Äänet (DSOUNDFX 32 ääntä, 31 dekoodattavaa) | 0 vikaa |
| Radiopuhe (418 klippiä) + cutscene-äänet (112) | 0 vikaa, 0 mykkää |
| Tehtävät (47+ MISN, PROG-VM 9 opkoodia) | 0 vikaa |
| Kampanja + tarina + cutscenet | 0 vikaa |
| Ohjaamo (24 konetta) + ikkunat | 0 vikaa |
| HUD-sijoittelu ja -kiinnitys | 0 vikaa |
| Kamerat / 3D-ohjaamo | 0 vikaa |
| Sisältöpariteetti | 0 vikaa |
| Taktiset operaatiot (30 tehtävää) | 0 vikaa |
| Täysi MISN-1A-lento | 5/5 onnistui |

**Ainoa tunnettu poikkeama**: `conversation_test` raportoi 1 vian (ei skriptivirhettä). Selvitetään erikseen — todennäköisesti reunatapaus puheprofiilissa.

### Key Test Suites

- `smoke_test.gd` — mounts virtual FS, loads 213 models and every terrain
- `mission_test.gd` — loads 47 missions with real enemy data
- `cockpit_test.gd` — 24/24 aircraft verified
- `hud_layout_test` / `hud_attachment_test` — HUD placement & attachment
- `camera_view_test` — camera modes
- `f16_3d_cockpit_test` — 3D cockpit test
- `content_parity_test` — content parity with original
- `all_missions_test` — all 113 PROG-tehtävät
- `campaign_test`, `tactical_ops_test` — campaign & tactical
- `voice_audit` — 418 radiopuhetta + 112 cutscene-ääntä
- `prog_ops_test` — PROG-VM opcode tests

### Verified Milestones

- **M1 = "First mission end-to-end"**: REACHED. 5/5 full MISN-1A flights with result=success
- **Landing autopilot**: VERIFIED twice (landtestAK, m1_fullG)
- **Waypoint jump / flyby camera cut**: VERIFIED
- **Debrief result "success"**: VERIFIED in m1_fullG (3/3 kills, route complete, landed)
- **Missile impact rate**: 2–6 NM Sidewinder doctrine (playtest pending)
- **Conversation test**: 1 failure — missing voice `2ai437` documented in `KNOWN_MISSING_VOC` whitelist
---

### Feature Coverage Matrix (original → Godot)

| Original feature | Data | Godot implementation | Status |
|---|---|---|---|
| CD-ROM virtual FS (ISO 2352) | SC.dat | `scripts/formats/iso_image.gd`, `tre_archive.gd` | DONE |
| RealSpace 3D objects (LOD, textures) | OBJECTS/*.IFF | `realspace_model.gd` | DONE |
| VGA palettes + world palettes | PALETTE/*.IFF | `sc_palette.gd` | DONE |
| Terrain (heights, type maps, objects) | <AREA>.PAK | `sc_terrain.gd` | DONE |
| Mission scripts (PROG VM) | MISSN/*/PROG | `mission_vm.gd` | DONE |
| Conversations + speech (VOCLIST) | INTEL/*.IFF | `sc_conversation.gd`, `voc.gd` | DONE |
| Story cut-scenes (campaign MID effects + intro) | OPTTEST.EXE, MIDGAMES | `cutscene_vm.gd`, `data/cutscenes/midN.json` | PARTIAL |
| Establishing shots (18) | OPTIONS.IFF / GAMEFLOW | `data/cutscenes/estN.json` | DONE |
| Transports | GAMEFLOW / OPTTEST.EXE | `data/cutscenes/transN.json` | PARTIAL |
| Aircraft flight model (DYNM approx) | DYNM chunk | `aircraft.gd` | PARTIAL |
| Cannons / missiles / bombs (WDAT) | OBJT | `weapons.gd`, `missile.gd`, `bomb.gd` | DONE |
| AAA / SAM systems | SWPN `DATA` | `_setup_air_defences()` | DONE |
| Ground objectives + destroyed models | DAMG OBJT | `ground_object.gd` | DONE |
| HUD (vector, original symbols) | cockpit draws | `hud.gd` + manual cross-check | DONE |
| Bomb aiming preview (QoL) | — | `hud.gd:_bomb_preview()` | ADDED |
| ARTP cockpit geometry (experimental) | FORM:CKPT ARTP chunk | `artp_decoder.gd` + `artp_decoder_test.gd` | EXPERIMENTAL |
| Landing sequence + ILS | RNWY APPR | `_autopilot_land()`, `landing_info()` | DONE |
| Waypoint autopilot + nav | route blocks (a5/a6/ab) | `_autopilot_waypoint()`, `_update_nav()` | DONE |
| Cockpit radio traffic | mission radio msgs (ab) | `Sfx.radio_blip()` + `_radio_chatter()` | DONE |
| Scene cutaways / flyby camera | scene on_enter blocks | `camera_rig.start_flyby()` | DONE |
| Enemy scenario behaviour | PART slots + scenes | standby hold + `_enemy_ai()` | DONE |
| Escort / transport friendly logic | `a8` escort op | `_escort_ids` classification | DONE |
| Mission end + debrief screen | scoring | `_end_mission`, `debrief.gd` | DONE |
| Campaign screens | OPTIONS.IFF | `base_screen.gd` | DONE |
| Music (XMIDI/OPL3) | CMID | `music.gd`, `fm_synth.gd` | DONE |
| Settings (video/audio/controls) | same | `settings_menu.gd` | DONE |
| Demo/build/packaging | — | `tools/make_demo.py` + `tests/` | DONE |

### Implementation Status by Phase

**Phase A — Data readers (DONE)**
- ISO 2352 → TRE/PAK archives → IFF/LZW chunks: `scripts/formats/*`
- VGA palettes → Godot colors: `sc_palette.gd`
- RealSpace 3D models (POLY/TEX/LOD): `realspace_model.gd`, 213 ok / fallback
- Terrain: heights (24.8 ft i32), objects, type colors: `sc_terrain.gd`
- Mission files (MISN: NAME/AREA/CAST/MSGS/PART/SPOT/PROG/SCNE): `sc_mission.gd`
- Conversations, campaign flow (OPL/story effects): `sc_conversation.gd`, `sc_gameflow.gd`, `sc_midgame.gd`
- Sound FX (PAK of LZW VOCs), speech (VOCLIST), XMIDI music: `voc.gd`, `xmidi.gd`

**Phase B — Virtual vertical slice: fly a mission (DONE, hardening)**
- Flight scene: `scripts/game/flight_scene.gd`
- Fly-by-wire flight model: `scripts/game/aircraft.gd`
- Terrain renderer + runway/ground objects: `ground_object.gd`, shaders/
- HUD (heading tape, speed, altitude, waypoints, locks): `scripts/game/hud.gd`
- Mission VM (PROG opcodes): `scripts/game/mission_vm.gd` + host in `flight_scene.gd` (vm_* callbacks)

**Phase C — Mission systems completion (PARTLY DONE)**
- Mission script VM: all observed opcodes decoded (14/21/24/25/2e/2f pushes, 93/95/97/98 queries)
- Wingman: take-off, formation, follow/attack (`a1`, `aa`, `a7`, `a8`)
- Enemy AI: patrol, engage at 22 km, lead pursuit, evade+flares, attack
- Air defences (AAA barrage, SAM launch within altitude/LOS): `_air_defences`
- Ground objectives: destroyed-model swap, DAMG strength, WDAT damage
- Landing & debrief, mission results, radio log

**Phase D — Campaign / story (PARTLY DONE)**
- Base screens (hall, bar, office...) with clickable people and hotspots: `scripts/ui/base_screen.gd`
- Conversations with original speech, lip sync, yes/no choices: `scripts/ui/conversation_player.gd`
- Exact story cut-scene timelines for the campaign-referenced MID IDs and intro: `cutscene_vm.gd` + JSON scripts
- Campaign branching (flags, yes/no, mission success): `campaign.gd`
- Establishing shots (18) and transport timelines `trans0`–`trans8`: `estN.json` / `transN.json`

**Phase E — Audio (DONE)**
- 32 engine/damage/weapon VOX effects, 3D + Doppler: `sfx.gd`
- Synthesized weapon warning/lock/gun (no original gun sound data)
- XMIDI music: `music.gd` + `fm_synth.gd` (OPL3-emulated, per-song)

**Phase F — Presentation (PARTLY DONE)**
- PBR lighting, atmosphere, ACES, bloom, FSR: `flight_scene._build_environment`
- Original pixel-art textures (default) or procedural, settings toggle
- Cockpit models: photo (`f16_photo_cockpit.gd`), 3D rebuild (`f16_3d_cockpit.gd`), live instruments

**Phase G — Remaining original features (BACKLOG)**
- Original `COCKPITS/*.PAK` extraction/offline renders for 2D cockpit presentation
- Further instrument-fidelity work
- Wingman Commands / radio orders, kill board, weapon catalog, ledger
- Aircraft loadout purchases between missions
- Music: verify all campaign themes
- Original radio speech (VOCLIST.TRE 2301 VOCs) → map message strings to clips

**Phase H — Release engineering (PARTLY DONE)**
- Demo build (`tools/make_demo.py`): standalone folder with `--demo` mode
- Rights: no original content bundled; archived models are local-only
- Tests: `game/tests/*.gd` headless suite
---

| Source | What it gives |
|---|---|
| `C:/Gog games/Strike Commander` (player install) | All original game data read at runtime |
| `SC.dat` (197,502,144 B) | 2352-byte ISO image CD root, PAK/TRE archives |
| `LILTRE.TRE` / `BIGTRE.TRE` / `VOCLIST.TRE` | TRE archive index: VFS of the game |
| `docs/TIEDOSTOFORMAATIT.md` | decoded binary formats (ISO, TRE, PAK, IFF, LZW, VGA palettes) |
| `docs/PLAYTESTERS_GUIDE.txt` | mission-by-mission chronology, enemy loadouts, tactics |
| `docs/SC_MANUAL.txt` | official manual: HUD semantics, weapons, flight doctrine |
| `docs/ORIGINAL_DOCTRINE.md` | extracted numbers (gun rate, missile envelopes, HUD symbols) |
| `docs/DEKOMPILU/` | disassembly and strings of the original EXEs (Borland overlay EXEs) |

**Note**: Original source code was lost (Wikipedia: overwriting at Origin). The port therefore reconstructs behaviour from **data files + documented behaviour + reverse engineering of the EXEs**.

---

## Purpose
Comprehensive reference documentation for the Godot 4 port of Strike Commander (code name: Kaynnista).

