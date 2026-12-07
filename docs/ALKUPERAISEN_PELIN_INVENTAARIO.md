# Alkuperäisen pelin kartoitus – pala palalta

Tämä dokumentti käy läpi alkuperäisen Strike Commander -asennuksen sisällön
järjestelmä kerrallaan: mitä dataa missäkin on, mikä formaatti, miten remake
lukee sen ja **mistä purettu kopio löytyy kehityksen eri vaiheissa**.

**Sääntö:** alkuperäistä dataa (`SC.dat`, TRE/PAK/IFF) ei muokata eikä
commitoida. Purku tehdään paikalliseen `assetit/`-kansioon (gitignored, vain
README versioidaan) ja tutkimusvedokset `alkuperainen_purku/`-kansioon
(gitignored). Tämä dokumentti sisältää vain metatietoja: tiedostonimiä,
määriä ja formaatteja – ei alkuperäistä sisältöä.

## Kokonaisluvut (tarkistettu 6.12.2026)

| | |
|---|---|
| Lähde | `C:\AI_Projektit\SC-REFORGED` (pelaajan oma asennus) |
| CD-kuva | `SC.dat`, 197 502 144 B (2352 tavun raakasektorit) |
| CD-kuvan ISO-tiedostot | 70 |
| Asennuskansion resursseja | 4 (`ARENA.PAK`, `CLOUD_SAVES/MAURITAN.PAK`, `F1.DAT`, `LILTRE.TRE`) |
| TRE-arkistoja | 5, yhteensä 4 590 nimettyä alkiota |
| PAK-arkistoja | 777 (sisältää sisäkkäiset), 40 124 alkiota |
| LZW-purettuja PAK-alkioita | 18 554 / 18 554 (0 epäonnistui) |
| Purettuja tiedostoja | 63 342 tiedostoa, 403 313 090 B |

Manifesti: `assetit/INVENTORY.tsv` (polku, koko, SHA-256, tyyppi, rooli, lähde)
ja `assetit/SCAN_SUMMARY.json`.

## Arkistokerros

```
SC.dat (2352 B sektorit, ISO-9660 alkaa +16)
 └─ CD-juuri
     ├─ 18 alue-PAKia (maasto & harjoitukset)
     ├─ BIGTRE.TRE / TOBIGTRE.TRE     (peruspeli / Tactical Ops)
     ├─ LILTRE.TRE                   (kiintolevyn yliajo)
     ├─ VOCLIST.TRE / TOVOCLST.TRE   (puhe)
     ├─ STRIKE.EXE / OPTTEST.EXE / TOPTTST1.EXE / MENU.EXE
     └─ DOCS/ (PDF-manuaalit)
```

### CD-juuren arkistot

| Tiedosto | Koko | Sisältö |
|---|---:|---|
| `VOCLIST.TRE` | 62,9 MB | 2 301 puhe-/ääni-alkiota (`F:<nimi>.VOC`) |
| `TOVOCLST.TRE` | 28,3 MB | 1 133 Tactical Operations -puhealkiota |
| `BIGTRE.TRE` | 24,6 MB | 545 alkiota: `OBJECTS`, `MISSIONS`, `MIDGAMES`, `FONTS`, `GAMEFLOW`, `PALETTE`, `COCKPITS`, `INTEL`, `FLIC` |
| `TOBIGTRE.TRE` | 14,4 MB | 584 alkiota: samat hakemistot Tacticalille |
| `LILTRE.TRE` | 8,0 MB | 27 alkiota: `SOUND`-äänet ja `TXM` |
| `ALASKA.PAK` … `TURKEY.PAK` | ~0,5 MB / kpl | 18 kpl: maastoalueet + `ARENA.PAK` (harjoitukset) |

Alue-PAKit: `ALASKA, ANDMAL1, ANDMAL2, ARENA, CANYON, EGYPT, EUROPE, HAWAII,
IRELAND, MAURITAN, NICARAGA, QUEBEC, RHODEI, SANFRAN, SIBERIA, SOAFRICA,
SYRIA, TURKEY`.

### CD-juuren ohjelmat ja muut tiedostot

| Tiedosto | Koko | Rooli |
|---|---:|---|
| `STRIKE.EXE` | 745 920 | Lentovaiheen moottori (VROOMM-overlay) |
| `OPTTEST.EXE` | 875 408 | Kampanja-/tukikohtavaihe ja keskustelut |
| `TOPTTST1.EXE` | 837 248 | Tactical Operations -vaihe |
| `MENU.EXE` | 165 728 | Kampanjamenut, UI-gadgetit |
| `INSTALL.EXE`, `INSTALLA.EXE` | 101 264 / 211 996 | Asennusohjelmat |
| `MKTERR.EXE` | 47 584 | Maaston käsittely |
| `JEMM.OVL` | 17 935 | DOS-extender |
| `F1.DAT`, `SCCD.DAT` | 16 766 / 9 232 | Pieniä pelidata-/konfiguraatiotiedostoja |
| `PSFONTS.CAT`, `ACRO*.CAT` | 671 740 / … | Fontit ja Acrobat-lukijan resurssit |
| `LICENSE.ALL` | 8 239 | Lisenssiteksti |

## Pelijärjestelmä kerrallaan

### 1. Lentokoneet, aseet ja ohjaamot – `OBJECTS/`

- Peruspeli 301 alkiota, Tactical 343.
- Muodot manifestissa: `FORM:REAL` (544 polkua), `FORM:WEAP` (84),
  `FORM:CKPT` (5), `FORM:PROF` (207, hahmoprofiilit), `FORM:JETP` (5).
- Esimerkit: `COCKPITS/NAVMAP.IFF`, `COCKPITS/PLAQUES.IFF`, lentokonemallit
  (`F-16DES.IFF` ym.), aseet, ohjaamot `F16-CKPT.IFF`, `F22-CKPT.IFF`,
  `F22BCKPT.IFF`.
- Remake lukee: `SCData.model()` → `realspace_model.gd`; ohjaamoprofiilit
  `cockpit_profile.gd`; aseet `weapons.gd`.

### 2. Tehtävät – `MISSIONS/`

- Peruspeli 72 alkiota, Tactical 44. Manifestissa `FORM:MISN` 84 polkua.
- 47 kampanjatehtävää + harjoitukset (`ARENA`, `GAUNTLET`, `TEMPLATE`).
- Tehtävätiedosto sisältää: `WRLD`/`AREA`/`PART`/`SPOT`/`MSGS`/`CAST` ja
  `PROG`-skriptiblokit.
- Remake lukee: `sc_mission.gd` → `mission_vm.gd` → `flight_scene.gd`;
  tehtäväkohtainen dokumentaatio `docs/tehtavat/`.

### 3. Maailmat ja maasto – `FORM:WRLD` + alue-PAKit

- `FORM:WRLD` 34 polkua, `FORM:TERA` 18, maastoalueet alue-PAKeissa.
- Sisältää korkeudet, maastotyypit ja siirtymätiilet.
- Remake lukee: `sc_terrain.gd` (alueen tiedostot `SCData`-virtuaalilevyltä).

### 4. Kampanja ja GAMEFLOW

- `GAMEFLOW/` 17 + 22 alkiota (`GAMEFLOW.IFF`, `GAMEFLO2.IFF`, `CONV.PAK`,
  `CONV2.PAK`, musiikki `GAMEFLOW.ADL`).
- `FORM:GAME` 3, `FORM:OPTS` 3.
- Remake lukee: `campaign.gd` (efektit, talous), `conversation_player.gd`
  (CONV), `base_screen.gd` (ruudut), `music.gd` (ADL).

### 5. Hahmot, puhe ja kampanjatekstit – `INTEL/` + VOCLIST

- `INTEL/` 89 + 120 alkiota: `FORM:PROF` -hahmoprofiilit ja puhepaketit.
- Puhe: `VOCLIST.TRE` 2 301 + `TOVOCLST.TRE` 1 133 alkioa (`F:<nimi>.VOC`,
  Creative Voice). Yhteensä 3 886 VOC-tiedostoa.
- Remake lukee: `sc_conversation.gd`, `conversation_player.gd`, `voc.gd`.

### 6. Välianimaatiot – `MIDGAMES/`, `FLIC/`

- `MIDGAMES/` 31 + 19 alkiota; `FLIC/FLIC.PAK` ja `THEFLIC.FLX`.
- `FORM:SMOK` 2, `FORM:BCKS` 3, `FORM:CRED` 3, `FORM:PLAQ` 2.
- Remake lukee: `cutscene_player.gd`, `cutscene_vm.gd` (tallennetut aikajanat
  `game/data/cutscenes/`).

### 7. Grafiikka: fontit, paletit ja kuvat

- `FONTS/` 23 + 24 alkiota (`AUDIOPT.SHP`, `BOARDFNT.SHP`, `CALCFONT.SHP`…);
  `FORM:FTBL` 4; SHP-tiedostoja 59.
- `PALETTE/` 5 + 5 alkiota; `FORM:PALT` 4; `F1.DAT`-paletti; LILTRE:n `TXM`.
- Remake lukee: `sc_shape.gd` (RLE + maski), `sc_palette.gd`,
  `art.gd` (arkistovalinta).

### 8. Ääni ja musiikki

- `SOUND/` 20 alkiota LILTRE:ssä (`DSOUNDFX.PAK`), VOC 3 886,
  ADL 3, MIDI 2, ROL 3.
- Remake lukee: `sfx.gd`, `music.gd`, `voc.gd`, `xmidi.gd`.

### 9. Alkuperäiset manuaalit – `DOCS/`

CD sisältää alkuperäiset PDF-manuaalit englanniksi, saksaksi ja ranskaksi:
`MANUAL.PDF`, `ADDENDUM.PDF`, `BIB.PDF`, `SUDDEN.PDF`, `TACTICAL.PDF`
(+ `CATALOG.EXE`). Projektin `docs/SC_MANUAL.txt` ja
`docs/PLAYTESTERS_GUIDE.txt` ovat paikallisia tekstivedoksia samoista
dokumenteista (gitignored).

## Ohjelmat ja niiden rakenne (Ghidra 12.2, 7.12.2026)

Analyysi ajettiin paikallisesti (Ghidra 12.2 + JDK 21, projekti
`alkuperainen_purku/ghidra_project`; tulosteet `*_overview.txt`, gitignored).
Alkuperäisiin binaareihin ei tehty muutoksia.

| Ohjelma | Funktioita | Määriteltyjä merkkijonoja |
|---|---:|---:|
| `STRIKE.EXE` (lentovaihe) | 2 562 | 213 |
| `OPTTEST.EXE` (kampanja/keskustelut) | 2 067 | 415 |
| `TOPTTST1.EXE` (Tactical Ops) | 2 054 | 421 |

Merkkijonojen rakenteesta tehdyt havainnot (nimet ovat lyhyitä teknisiä
tunnisteita, ei pelin dialogia):

- **Vauriomalli on osakohtainen**: komponentit kuten COCKPIT, ENGINE, RADAR,
  RADIO, HYDRLIC, BRAKES, LANDGEARFLAPS sekä siivet ja peräsin. Remakessa on
  toistaiseksi vain yksi kokonaisvahinko (`health`) – MFD:n vauriosivu näyttää
  siksi vain kokonaistilan.
- **Tehtävätoiminnot vastaavat remakea**: "Take off", "Landing", "Fly to
  Precise Way", "Fly to Way Point", "Fly to Way Area", "Destroy Target",
  "Defend Ally", "Defend Point", "Follow Leader" = A1/A2/A5/A6/A7/A8/AA, jotka
  `mission_vm.gd` toteuttaa.
- **Briefingillä on nimetty rakenne**: kentät Mission, Leader, Wingman,
  Objective ja Notes. Tämä tukee `briefing_screen.gd`:n suunnittelua.
- **Äänivaroitukset**: BETTY (varoitusääni), AUTOPILT, EJECT.
- **Sopimuslogiikka on ohjelmassa**: OPTTEST.EXE sisältää "Mission Briefing:
  Air Superiority / Ground Attack", **"Accept Mission"** ja
  **"Reject Mission"** – hyväksy/hylkää on siis alkuperäisen oma käsite.
- Suoria viittauksia näihin merkkijonoihin ei Ghidra löytänyt (segmentoitu
  16-bittinen koodi viittaa epäsuorasti); kutsujien jäljitys on jatkotyötä.

### Käynnistysketju (SC-RE-002)

- `HELP.TXT` (virallinen ohje): käynnistys on **"CD SC" → "SCCD"**.
- `SCCD.DAT` (9 232 B) on **MZ-DOS-ohjelma** eikä konfiguraatio; sen merkkijonoissa
  ovat `opttest.exe`, `strike.exe`, `mkterr.exe`, `menu.exe`, komentomalli
  `Fugitive    sc.cfg` sekä JEMM-muistinhallinnan viestit.
- `SC1.CFG` valitsee peruspelin TRE:t (`liltre/bigtre/voclist`) ja `SC2.CFG`
  Tacticalin (`liltre/tobigtre/tovoclst`) – ne valitsevat **datalähteen**, eivät
  käynnistettävää ohjelmaa.
- DOSBox-X-ajo hiekkalaatikossa (kohdeohjelmat poistettu): käynnistin tulostaa
  `Error loading executable: menu.exe` → **ensimmäinen käynnistettävä ohjelma on
  `MENU.EXE`**, sama tulos SC1- ja SC2-konfiguraatioilla (3 toistoa).
- `MENU.EXE` sisältää merkkijonon `strike` sekä `sc.cfg`/`options.cfg`-viitteet;
  suoraan ajettuna se tulostaa `Please type SC to run Strike Commander.` eli
  vaatii SCCD:n käynnistämäksi. Ketju on siis **SCCD → MENU → (valikko) →
  STRIKE** (kampanjan OPTTEST-haara kulkee valikon kautta).
- Remake ei tarvitse tätä ketjua: `main.tscn` ja oma päävalikko korvaavat sen.

## Tiedostomuodot ja remaken lukijat

| Formaatti | Missä | Remaken lukija |
|---|---|---|
| ISO-9660 raakasektoreilla | `SC.dat` | `iso_image.gd`, `iso_file_source.gd` |
| TRE-arkisto | `*.TRE` | `tre_archive.gd` |
| PAK-arkisto (LZW) | `*.PAK`, sisäkkäiset | `pak_archive.gd`, `lzw.gd` |
| EA IFF-85 (FORM/LIST/CAT) | kaikki pelidata | `iff.gd` |
| SHP (RLE + maski) | kuvat, fontit | `sc_shape.gd` |
| VGA-paletti | `*.PAL`, `PALT`, `F1.DAT` | `sc_palette.gd` |
| RealSpace 3D | `FORM:REAL` | `realspace_model.gd` |
| VOC (Creative Voice) | puhe, äänet | `voc.gd` |
| ADL / MIDI | musiikki | `music.gd`, `xmidi.gd` |
| MISN (tehtävä) | `MISSIONS/` | `sc_mission.gd` |
| GAMEFLOW | `GAMEFLOW/` | `sc_gameflow.gd`, `campaign.gd` |
| CONV (keskustelu) | `CONV.PAK` | `sc_conversation.gd` |
| ARTP | ohjaamon geometria | `artp_decoder.gd` (tutkimus; ei vielä vahvistettu) |

## Missä mitäkin luetaan kehityksen eri vaiheissa

| Vaihe | Paikka |
|---|---|
| Pelin ajo | Pelaajan oma asennus (`SCData.auto_mount()`), ei koskaan projektista |
| Formaattitutkimus | `assetit/extracted/{cd,installed,tre,pak}`, `assetit/INVENTORY.tsv` |
| Ohjelmien reverse engineering | `alkuperainen_purku/` (ASM-listaukset, gitignored) |
| Kuvien referenssi | `alkuperainen_purku/grafiikat/` (PNG-vedokset, ei jaeta) |
| Cutscene-aikajanat | `game/data/cutscenes/*.json` (johdettu, ei alkuperäistä kuvaa) |
| Tehtäväkuvaukset | `docs/tehtavat/*.md` (rakenteellinen, ei dialogia) |
| Manuaalien teksti | `docs/SC_MANUAL.txt`, `docs/PLAYTESTERS_GUIDE.txt` (gitignored) |

## Uudelleenluonti

```powershell
python tools\asset_audit.py extract --source "C:/AI_Projektit/SC-REFORGED" --output assetit
```

Skripti ei kopioi `SC.dat`-levykuvaa sellaisenaan, ei muuta lähdeasennusta ja
kirjoittaa kaiken `assetit/`-kansioon, joka on `.gitignore`ssa README:tä lukuun
ottamatta.

## Tila

| | |
|---|---|
| CD-kuvan koko sisältö | **PURETTU** (`assetit/extracted/`, 6.12.2026 tarkistettu) |
| Manifesti ja tilastot | **LUOTU** (`INVENTORY.tsv`, `SCAN_SUMMARY.json`) |
| Järjestelmäkohtainen kuvaus | **LUOTU** (tämä dokumentti) |
| Numeroitujen PAK-alkioiden syvä semantiikka | **SUUNNITELTU** (vaatii formaattikohtaisen purun) |
| ARTP-ohjaamogeometrian dekoodaus | **SUUNNITELTU** (avoin, ks. `docs/TIEDOSTOFORMAATIT.md`) |
