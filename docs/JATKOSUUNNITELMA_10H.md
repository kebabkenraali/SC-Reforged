# Strike Commander Reforged — jatkosuunnitelma (10 h + jatkuva)

## Uusin työrajaus ja seuraavat 10 tuntia — 2.12.2026

Tämän työn ensisijainen ohje korvaa tämän dokumentin aiemman lentopainotteisen
10 tunnin etenemisjärjestyksen. **Yhtään lentotehtävää, autopilottiajoa tai
kampanjan lentovaihetta ei käynnistetä.** Työ rajataan keskusteluihin,
henkilökuviin, puheen/animaation toistoon, cutsceneihin ja niiden
resurssitutkimukseen. Koko tehtäväkohtainen tarkistuslista on juuren
`todo.md`-tiedostossa. Alkuperäisestä pelistä tai GOG-asennuksesta ei kopioida
aineistoa versionhallintaan.

### Todennettu lähtötila

- `conversation_test.gd`: 256 keskustelua, 17 kasvotunnistetta, 2 338
  tekstiriviä ja 1 717 lähikuvaa; `failures=0`. Yksi alkuperäisasennuksesta
  puuttuva `2AI437`-ääniviite on tunnettu ja whitelistattu.
- `cutscene_vm_test.gd`: tallennetut MID-, EST- ja TRANS-aikajanat läpäisivät
  (`failures=0`); Godot ilmoitti lopuksi 159 vapauttamatta jääneestä
  ObjectDB-instanssista. Testi on headless eikä visuaalinen hyväksyntä.
- `game/tests/visual_sweep.gd` käy läpi kaikki valitun peliversion huoneet ja
  keskustelut, mutta ottaa keskusteluruudusta kuvan vain kun `n % 10 == 0`.
  Siten kaikkien keskustelujen suoritus ei vielä todista kaikkien henkilökuvien
  tai ilmeiden visuaalista eheyttä.
- RES-tarkistus: paikallisen GOG-asennuksen juuressa ei näy erillistä
  `.RES`-tiedostoa, eikä `assetit`-inventaarion `.RES`-nimihaku tuottanut
  osumia. Dokumentoidut alkuperäisresurssit ovat `SC.dat`-ISO-kuvassa sekä
  `TRE`-, `PAK`-, `IFF`-, `SHP`- ja `VOC`-sisällöissä. Jos `RES` tarkoittaa
  tässä muuta kuin erillistä `.RES`-formaattia, sen tarkka tunniste tai
  esimerkkitiedosto tarvitaan ennen formaattiväitteitä.
- Ghidra-tarkistus: projektista ei löytynyt Ghidra-projektia tai Ghidra-nimisiä
  aineistoja, `ghidraRun`/`analyzeHeadless` eivät ole PATHissa eikä tässä
  työkalunäkymässä ole Ghidra MCP -toimintoja. Nykyinen dokumentoitu
  käänteismallinnus käyttää Capstone-disassemblyä ja Unicorn-jälkiä; Ghidra-
  dekompilointitulosta ei ole tehty tässä työssä.

### 10 tunnin toteutuslista

| Aika | Tehtävä | Hyväksymisehto |
|---:|---|---|
| 0,5 h | Rajauksen, testilähtötilan ja olemassa olevien TODO-kohtien kirjaus. | TODO ja tämä suunnitelma ovat yhtäpitäviä; yhtään lentokomentoa ei ajeta. |
| 0,75 h | RES-/resurssitutkimus: asennusmanifesti, `SC.dat`-ISO, TRE/PAK-indeksit ja formaattidokumentaatio. | Dokumentoidaan tunnistetut säiliöt, puuttuvat `.RES`-osumat ja avoin tunniste-epäselvyys ilman alkuperäisresurssien kopiointia. |
| 1,25 h | Ghidra-tutkimuksen toteutettavuus ja keskustelu-/kuvankäsittelyrutiinien jäljitys. | Jos Ghidra löytyy, importataan alkuperäisbinääri erilliseen tutkimusprojektiin ja kirjataan osoitteet/lähteet; muussa tapauksessa merkitään este ja käytetään vain dokumentoituja Capstone-/Unicorn-lähteitä, ei väitetä Ghidra-analyysiä. |
| 2 h | Visuaaliajurin laajennus ja peruspeli: jokaisen huoneen sekä jokaisen henkilöä/valintaa näyttävän dialogitilan kuvaus. | 256 keskustelua käsitelty, näkyvät hahmot ja kuvat tallennettu sekä blank/virhe laskettu. |
| 2 h | Tactical Operations: sen huoneiden ja kaikkien CONV2-keskustelujen vastaava kuvaus. | Kaikki löytyvät keskustelut käsitelty, kuvat tallennettu ja tyhjät/puuttuvat henkilöt merkitty. |
| 1,5 h | MID-/EST-/TRANS-animaatioiden visuaalinen näytekuvaus ja kuvasarjojen vertailu. | Jokaisesta käytetystä aikajanasta alku-, keskikohta- ja loppukuva; yhtään lentotehtävää ei käynnistetä. |
| 1,5 h | Kuvien silmämääräinen triage, puuttuvien kasvojen/kerrosten/palettien korjaus ja kohdistetut regressiotestit. | Jokainen löytynyt virhe jäljitettävissä testiin tai kuvakaappaukseen; ei olemassa olevien testien heikennyksiä. |
| 0,5 h | Tulokset, rajaukset ja jatkotehtävät TODOon sekä raporttiin. | Kuvat polkuineen, testitulokset ja avoimet kohdat kirjattu; lentotestit jätetty ajamatta. |

### Toteutustila ennen taukoa

- Peruspelin `conversation_test` läpäisi: 256 PAK-merkintää, 2 338 tekstiriviä,
  1 717 lähikuvaa, 17 kasvotunnistetta; vain tunnettu `2AI437`-lähdepuute.
- Näkyvä peruspelin sweep käsitteli kaikki 241 aktiivista keskustelua kahdessa
  ajossa (ensimmäinen 160, jatko 81) ja 407 ruutu-/ehdotilaa; tyhjiä ruutuja ei
  ollut. Jatkoajon 813 dialogitilakuvaa tallentuivat ilman kaappausvirheitä
  (`game/tmp/dialogue_sweep_resume_base_20261202.log`).
- Tactical Operationsin testi läpäisi: 256 CONV2-Pak-merkintää, 1 332
  tekstiriviä, 736 lähikuvaa ja 19 kasvotunnistetta. Näkyvä sweep käsitteli
  118 aktiivista keskustelua, 247 ruututilaa ja 1 462 dialogitilakuvaa;
  `failures=0` (`game/tmp/dialogue_sweep_full_tactical_20261202.log`).
- Peruspelin kuvakansiossa `shots/dialogue_audit_20261202` on 407
  huonekuvaa ja 2 860 dialogikuvaa. Kaikkia yksittäisiä kuvia ei ole vielä
  katsottu silmämääräisesti läpi, joten tämä on sweepin kattavuus, ei koko
  aineiston visuaalinen hyväksyntä.
- Tacticalin ainoa puuttuva keskusteluääni on `1FA038` (dialogi 111); samassa
  indeksissä `1FA037` ja `1FA039` löytyvät. `2AI437` ja `1FA038` käyttävät
  alkuperäisdataan rajattua tekstiajoituksen fallbackia; muut puuttuvat äänet
  tai dekoodausvirheet ovat yhä testivirheitä.
- `cutscene_vm_test` läpäisi, mutta lopuksi jäi 159 ObjectDB-instanssin varoitus.
  `record_video.py` renderöi MID33/34/36-aikajanoista viiden kuvan näytteet;
  `render_tl.py` tukee nyt `CREDITS.IFF@offset`-kehysviitteitä. `compare.py`
  vertasi MID5:n neljää kohtaa tallennettuun display-listaan: ero 0,0 %.
  Tämä ei ole uusi Unicorn-emulaattoriajo; laajempaa kaikkien aikajanojen
  vertailua ei ole vahvistettu.
- `.RES`-tiedostoa ei löytynyt inventaariosta; Ghidra ei ole asennettu eikä
  MCP-toiminto ole käytettävissä. Näistä ei tehty binäärimuutoksia.
- Käyttäjä pyysi pysäyttämään työn. Yhtään lentotehtävää ei käynnistetty tässä
  animaatio-/keskustelutyössä; sovellusta tai testejä ei pidä jatkaa ennen kuin
  käyttäjä palaa tehtävään.

Tämä suunnitelma kokoaa yhteen (1) alkuperäisen pelin reverse engineer -työn,
(2) sen, mitä on jo tuotu Godot-remakeen, ja (3) konkreettiset seuraavat askeleet.
Kaikki löydökset on varmistettu lähdekoodista, testeistä ja alkuperäisen pelin
tiedostoista `C:\Gog games\Strike Commander`.

---

## 1. Alkuperäinen peli — kartoitettu lähde (tarkistettu tässä työjaksossa)

| Alkuperäinen tiedosto | Koko | Rooli | Godot-vastine |
|---|---|---|---|
| `SC.dat` | 197 502 144 B | 2352 B/sektori ISO-CD-kuva: CD-juuri, PAK/TRE-arkistot | `scripts/formats/iso_image.gd`, `iso_file_source.gd` |
| `LILTRE.TRE` | 8 034 056 B | TRE-indeksi (pieni/keskisuuri data) | `scripts/formats/tre_archive.gd` |
| `ARENA.PAK` | 485 314 B | Arena-harjoitusten data | `scripts/formats/pak_archive.gd` |
| `cloud_saves/MAURITAN.PAK` | 514 955 B | Tactical Ops -maasto | `sc_terrain.gd` |
| `STRIKE.EXE` | 745 920 B | 16-bittinen Borland C++ -moottori (VROOMM-overlay) | `docs/DEKOMPILU/STRIKE.EXE.asm` (10,5 MB) |
| `MENU.EXE` | 165 728 B | Kampanjamenut, UI-gadget-kirjasto | `docs/DEKOMPILU/MENU.EXE.asm` (2,6 MB) |
| `Strike Commander - Manual.pdf` | 1,7 MB | HUD-semantiikka, aseet, ohjaamo | `docs/ORIGINAL_MANUAL_COCKPIT.md`, `ORIGINAL_DOCTRINE.md` |

**Huomio:** suoria `.WAV`-tiedostoja ei ole. Kaikki ääni on arkistoissa
(`VOCLIST.TRE`, `BIGTRE.TRE`, `DSOUNDFX.PAK`), ja ne luetaan suoraan
virtuaalitiedostojärjestelmästä — ei kopioida erillisiä tiedostoja.

### Reverse engineer -varmistus
- `docs/DEKOMPILU/` sisältää **jo valmiit** linear-sweep-purku tunnelingit
  (`tools/decompile/disasm.py` + capstone): STRIKE.EXE.asm 10,5 MB, MENU.EXE.asm 2,6 MB,
  `_strings.txt` ja `_xrefs.txt`.
- STRIKE.EXE:n identiteettitaulu (~0x70FC0) listaa RealSpace-mallin osat:
  `COCKPIT / FUSELAGELWING / ELEVATORTAIL / ENGINE / RUDDER / LANDGEARFLAPS /
  BRAKES / HYDRLIC / PLAYER / HARDPT1..8` — vastaa `realspace_model.gd`:n
  osalatausta.
- `docs/TIEDOSTOFORMAATIT.md` kuvaa binääriformaatit (ISO, TRE, PAK, IFF, LZW,
  VGA-paletit, RealSpace-mallit, maasto, RNWY/WEAP/SWPN/WDAT/PROG).
- **Rajoite:** lineaarinen purku ei ole täydellinen dekompilaatio (Borland
  overlay-EXE). Käytä `_xrefs.txt`/`_strings.txt` ankkureina, älä oleta että
  kaikki koodi on tunnistettu.

---

## 2. Godot-remaken nykytila — varmistettu testeillä

Testiajot (`Aja_Testit.ps1`) osoittavat seuraavat osa-alueet toimiviksi:

| Osa-alue | Testi | Tulos |
|---|---|---|
| Äänet (DSOUNDFX 32 ääntä, 31 dekoodattavaa) | `audio_test` | 0 vikaa |
| Radiopuhe (418 klippiä) + cutscene-äänet (112) | `voice_audit` | 0 vikaa, 0 mykkää |
| Tehtävät (47+ MISN, PROG-VM 9 opkoodia) | `mission_test`, `prog_ops_test`, `all_missions_test` | 0 vikaa |
| Kampanja + tarina + cutscenet | `campaign_test`, `story_test`, `cutscene_vm_test` | 0 vikaa |
| Ohjaamo (24 konetta) + ikkunat | `cockpit_test`, `cockpit_windows_test` | 0 vikaa |
| HUD-sijoittelu ja -kiinnitys | `hud_layout_test`, `hud_attachment_test` | 0 vikaa |
| Kamerat / 3D-ohjaamo | `camera_view_test`, `f16_3d_cockpit_test` | 0 vikaa |
| Sisältöpariteetti | `content_parity_test`, `librealspace_parity_test` | 0 vikaa |
| Taktiset operaatiot (30 tehtävää) | `tactical_ops_test` | 0 vikaa |
| Täysi MISN-1A-lento | `Aja_Testit.ps1 -Taydet 5` | 5/5 onnistui |

**Ainoa tunnettu poikkeama:** `conversation_test` raportoi 1 vian (ei
skriptivirhettä). Selvitetään erikseen — todennäköisesti reunatapaus
puheprofiilissa, ei varsinainen keskusteludatan puuttuminen.

---

## 3. Ohjaamoinstrumentit ja niiden sijainti virtuaaliohjaamossa

Lähde: `cockpit_instruments.gd` `LAYOUT` (libRealSpace
`SCJetVirtualCockpit::f16Layout()` / FORM:CKPT -koordinaatit). Silmäpiste on
origossa, instrumentit ~6 yksikköä edessä.

| Instrumentti | Avain | Sijainti (x,y,z) | Koko | Tehtävä |
|---|---|---|---|---|
| RAWS / ADI (attitude indicator) | `raws` | (6.15, −1.915, −1.625) | 3.4×3.8 | Asenne, pitch/roll |
| Korkeusmittari | `alti` | (5.90, −3.535, 0.460) | 3.2×2.8 | ALT (jalat) |
| Nopeusmittari | `speed` | (5.90, −3.535, −0.460) | 3.2×2.8 | KTS |
| Vasen MFD | `mfd_l` | (6.15, −3.450, 2.075) | 6.6×6.8 | Ilmatutka (180° pyyhkäisy) |
| Oikea MFD | `mfd_r` | (6.15, −3.450, −2.075) | 6.6×6.8 | Aseet/STORES + navigointi |
| COMM-paneeli | `comm` | (6.10, −1.025, 0.0) | 13.5×0.6 | Radioviestit |
| HUD-lasi | `hud_quad` | (5.9, 3.0, 0.065) | — | CCIP, SKIPPER, varoitukset |

**Huomio sijoittelusta:** z-koordinaatti on **lateral** (positiivinen = vasen),
x on eteenpäin. `mfd_l` on siis vasemmalla (z=+2.075), `mfd_r` oikealla.
ADIn vieressä on bank-wings, pitch-viivat. HUD-tekstit (G, heading, range,
warning, in-range, closure, waypoint) ovat omia `Label3D`-olioitaan glassilla.

### Virtuaaliohjaamon tyylit
- **photo** (valokuva, `cockpit_style == "photo"`): ainoa tyyli jossa on
  **erilliset ohjaamon tekstuurit** (`f16_cockpit_bg.jpg`) + live-instrumenttien
  projektoitu kerros (`f16_photo_cockpit.gd`). Tämä on "se jossa on erikseen
  ohjaamon tekstuurit".
- **original**: alkuperäinen FORM:CKPT 3D-malli ilman valokuvaa.
- **3d**: puhdas 3D-uudelleenrakennus (`f16_3d_cockpit.gd`).

Kaikissa tyyleissä HUD on kiinnitetty lentokoneeseen (framebuffer-taso), ei
näyttöön — käännä päätä, HUD pysyy paikallaan.

---

## 4. Tässä työjaksossa toteutettu: pommituksen esikatselu

Lisätty `hud.gd`:hen **BOMB CCIP** -pieni telemetrilaatikko vasempaan
yläkulmaan (`_bomb_preview()`):

- **Ennen pudotusta**: näyttää live CCIP-osiopisteen (ampumarata), joka on
  laskettu `Bomb.predict_impact()`:lla; punainen neliö = lähin maakohde
  suhteessa osumapisteeseen (20 m/px). Tila "DROP SOLUTION".
- **Pudotuksen jälkeen**: kohdekuva **jää näkyviin** kunnes pommi osuu
  (`bombs_in_flight` → 0). Tila "TRACKING x.x s". Kun pommi räjähtää tai menee
  ohi, kuva häviää (`_last_bomb_impact = null`).
- Laatikko on vain tavallisessa HUD-näkymässä (`rig.mode == 0`), ei
  ohjaamossa — keskusta pysyy vapaana kuten alkuperäisessä manuaalissa.
- Kaikki teksti kulkee `_draw_outlined_string()`:n kautta (musta reunus).

---

## 5. Jatkotyö — priorisoidut vaiheet (10 h)

### Vaihe 1 — Selvitä `conversation_test` 1 vika (1 h)
1. Lue `tmp/testit/conversation_test.out` ja `err` kokonaan.
2. Aja testi yksin: `.\Aja_Testit.ps1 -Taydet 0 -Only conversation_test`.
3. Paikanna epäonnistunut断言 `game/tests/conversation_test.gd`:stä.
4. Korjaa tai dokumentoi hyväksyttävä poikkeama.

### Vaihe 2 — Pommin esikatselun hienosäätö + testi (1,5 h)
1. Lisää `bomb_preview_test.gd`: varmista että:
   - laatikko piirtyy vain `weapon_mode == "bomb"` ja `rig.mode == 0`;
   - `_bomb_release_time` asettuu kun `bombs_in_flight` kasvaa;
   - `_last_bomb_impact` nollautuu kun viimeinen pommi osuu.
2. Tarkista visuaalisesti (ei Godot-ajoa tässä työjaksossa) että laatikko ei
   peitä KTS/ALT-lukemia eikä keskusta.
3. Aja `hud_layout_test`, `hud_attachment_test`, `camera_view_test`.

### Vaihe 3 — ARTP-dekooderi FORM:CKPT:lle (2 h)
1. Viimeistele `game/scripts/formats/artp_decoder.gd` (runko luotu):
   - jäsennä `u32 vertex_count`, `u32 triangle_count`, vertexit (i16×3),
     kolmiot (u16 v0,v1,v2,mat,flags).
   - ryhmittele materiaalin mukaan → `SurfaceTool` → `MeshInstance3D`.
2. Vahvista rakenne `docs/DEKOMPILU/STRIKE.EXE.asm`:sta (etsi `ARTP`-merkki).
3. Kytke `flight_scene.gd:_setup_cockpit_model()`:in — käytä ARTP-mallia
   `realspace_model.gd`:n sijaan F-16/F-22 FORM:CKPT-tiedostoille.
4. Aja `cockpit_test` (24/24 konetta) ja `f16_3d_cockpit_test`.

### Vaihe 4 — Ääni- ja puhekattavuuden auditointi (1 h)
1. `audio_test` + `voice_audit` uudelleen (0 vikaa odotettu).
2. Tarkista että kaikki 418 radiopuhetta ja 112 cutscene-ääntä löytyvät.
3. Dokumentoi `DSOUNDFX`-roolit (`sfx.gd` ROLES) ja mahdolliset "synth"-äänet
   (gun, hit) — alkuperäisessä ei löytynyt erillistä gun-ääntä.

### Vaihe 5 — Cutscene-animaatioiden kattavuus (1,5 h)
1. `docs/CUTSCENE_VM.md` + `data/cutscenes/mid*.json` — tarkista MID1–MID36.
2. Tunnettu aukko: GAMEFLOW effect-12 arvot `9`, `11`–`39`, `43`–`46` eivät
   ole vielä suoria cutscene-valintoja. Jatka emulaattorikokeita
   (`tools/cutscenes`), dokumentoi jokainen onnistunut kohdistus.
3. Aja `cutscene_vm_test`, `cutscene_audio_test`, `story_test`.

### Vaihe 6 — Tehtävien ja kampanjan lopputarkistus (1,5 h)
1. `all_missions_test` (hidas, ~minuutteja) — kaikki 113 PROG-tehtävää.
2. `campaign_test`, `campaign_state_test`, `tactical_flow_test`.
3. Vahvista `docs/tehtavat/*.md` kattavuusVERTAA `MISN-*.IFF`-listaan.

### Vaihe 7 — Dokumentointi ja loppuraportti (1,5 h)
1. Päivitä `docs/VERIFICATION_REPORT.md` tämän työjakson löydöksillä.
2. Päivitä `docs/GODOT_PORT_PLAN.md` status-sarakkeet.
3. Tee yhteenveto: mitä on tuotu, mitä puuttuu, miten jatketaan.

---

## 6. Testien ajaminen

```powershell
cd "C:\AI_Projektit\strike commander"
.\Aja_Testit.ps1 -Taydet 0              # yksikkötestit + loppulahestyminen
.\Aja_Testit.ps1 -Taydet 0 -Only hud_layout_test,hud_attachment_test,camera_view_test
.\Aja_Testit.ps1 -Hitaat                # + all_missions_test, cockpit_mission_sweep
```

Pelidata luetaan suoraan `C:\Gog games\Strike Commander` -kansiosta
(`SCData.auto_mount()`), joten erillistä tiedostokopiointia ei tarvita.

---

## 7. Yhteenveto

- **Alkuperäinen peli on kartoitettu**: ISO/TRE/PAK/IFF-arkistot, 16-bittiset
  EXE:t purettu ASM:ksi, binääriformaatit dokumentoitu.
- **Godot-remake on kattava**: äänet, puhe, tehtävät, kampanja, cutscenet,
  ohjaamo (24 konetta), HUD, fysiikka ja taktiset operaatiot toimivat
  testeillä.
- **Uusi ominaisuus**: pommin esikatselulaatikko vasemmassa yläkulmassa, joka
  auttaa pommittamisessa ja säilyttää kohdekuvan osumaan asti.
- **Seuraavat askeleet** on priorisoitu yllä (vaiheet 1–7, ~10 h).
