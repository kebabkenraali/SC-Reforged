# Strike Commander - alkuperäisaineiston kartta (ASSET_MAP)

Lähde: `assetit/`-purku GOG-asennuksesta (`tools/asset_audit.py extract`), manifesti
`assetit/INVENTORY.tsv` (63 342 riviä) ja `assetit/SCAN_SUMMARY.json`. Kaikki luvut ovat
mitattuja. Alkuperäisdataa ei muokata; tämä tiedosto vain kuvaa sen.

## 1. Kerrosrakenne

```
SC.dat (ISO-levykuva, 70 tiedostoa)
  +-- .PAK  (nimetyt hakemistopakkaukset, esim. ALASKA.PAK, ARENA.PAK)
  +-- .TRE  (BIGTRE 24.5 MB, TOBIGTRE 14.4 MB, LILTRE 8.0 MB, VOCLIST 62.9 MB, TOVOCLST 28.3 MB)
        +-- 4590 merkintää: .VOC 3435, .IFF 1001, .PAK 72, .SHP 59, .DRV 7, .ADL 3, .ROL 3,
            .PAL 2, .DAT 2, .MID 2, .FLX 1, .TBL 1, .AD 1, .MT 1
              +-- .IFF  (FORM-tyypit alla)
              +-- .PAK  (esim. FLIC.PAK -> XMID-musiikkia, tekstuurit)
```

Kaikkiaan purussa syntyi 63 342 tiedostoa / 403 MB (alkuperäinen levykuva 197.5 MB).

## 2. Tiedostopäätteet: mitä mikäkin tekee

| Pääte | Määrä | Merkitys | Portin lukija |
|---|---:|---|---|
| .VOC | 3435 | Creative Voice -ääni: radioviestit, ääniefektit | `voc.gd`, `sfx.gd` |
| .IFF | 1001 | Origin IFF -säiliö (FORM-tyypit alla) | `iff.gd` + tyyppikohtaiset |
| .PAK | 72 (+92 PAK-arkistoa) | Nimetty hakemistopakkaus (maasto, grafiikka, musiikki) | `pak.gd` |
| .SHP | 59 | Origin 2D-shape (sprite): mm. keskustelujen hahmot, HUD-fontit | `sc_shape.gd` |
| .DRV | 7 | Ääniajurit (AdLib jne.) - ei tarvita uudelleenkirjoituksessa | - |
| .ADL | 3 | AdLib-musiikkisekvenssit | `music.gd` |
| .ROL | 3 | AdLib ROL -musiikki (vanhempi formaatti) | - |
| .PAL | 2 | Väripaletit | `sc_data.gd` |
| .DAT | 2 | Data: F1.DAT (16.8 kB) ja SOUND/*.DAT | - |
| .MID | 2 | MIDI-musiikki | - |
| .FLX | 1 | FLIC-animaatio (THEFLIC.FLX, 9.0 MB intro) | `cutscene`-työkalut |
| .TBL | 1 | AIRDENS.TBL - ilmakehän tiheystaulukko | lentomalli |
| .AD / .MT | 1+1 | STRIKE.AD / STRIKE.MT - musiikkilaitteiden tunnistus | `music.gd` |

## 3. IFF FORM-tyypit: mitä mikäkin on

| FORM | Määrä | Merkitys | Todiste | Purettu portissa |
|---|---:|---|---|---|
| REAL | 544 | 3D-mallit (koneet, objektit): FORM:JETP, OBJS, TXMS... | data | Kyllä (`realspace_model.gd`) |
| PROF | 207 | Pilotti-/AI-profiilit: FORM:RADI (nimi, SPCH/MSGS-puheviestit) + FORM:_AI_ (MVRS-taulukko, GOAL, ATRB-attribuutit) | data | Ei (vain osin) |
| MISN | 84 | Tehtävätiedostot (myös Tactical Ops) | data | Kyllä (`sc_mission.gd`) |
| WEAP | 84 | Asemäärittelyt: WPNS (nimet), DCOY (harhautus) | data | Kyllä (`weapons.gd`) |
| WRLD | 34 | Maailma/maasto määrittelyt | data | Kyllä (terrain) |
| TERA | 18 | Maastolohko: VERS, INFO, FORM:BLOX (korkeus), FORM:TXMS (tekstuurit) | data (PAK) | Kyllä (terrain) |
| CKPT | 5 | Ohjaamot (INST/RAWS/ALTI/AIRS/MWRN, MONI/MFDS, GHUD/CHUD) | data | Kyllä (`cockpit_*`) |
| JETP | 5 | Koneen fysiikka-parametrit (lentomalli) | data | Osin |

JETP rakenne (F-16DES, 1448 B, nimetystä kentistä): EXPL, FUELEXP12, DEBR/GENDEB1-6, DEST, SMOK,
CHLD, GEAR0-4, GUN, JINF, DAMG, EJEC, TRGT, CTRL, PLAYPLANTOFF, LAND sekä sisäiset FORM:DYNM
(DYNM, ORDY, STBL, ATMO, GRAV, THRS, JDYN), FORM:WEAP (DCOY, WPNS, SWINDERM, AMRAAM, MK82, HPTS)
ja FORM:DAMG (FUSELAGE/RADAR/ENGINE/BRAKES/HYDRLIC/FUEL/FLAPS/AILERON/RUDDER/ELEVATOR...).
Eli JETP on koneen koko määritelmä - sama data, jota portin lentomalli lukee osittain.

| GAME | 3 | GAMEFLOW.IFF: kampanjan tehtäväskriptit (FORM:MISS) | data | Kyllä (`sc_gameflow`) |
| OPTS | 3 | OPTIONS.IFF: valikkoruudut (FORM:SCEN) | data | Osin |
| CRED | 3 | Lopputekstit (INFO, PALT, FONT, LINE) | data | Osin (cutscene) |
| VOLU | 3 | MIDGAMES.IFF: kesken tehtävän musiikki (FORM:MGxx, ADLB/MT32) | data | Osin (`music.gd`) |
| FTBL | 4 | Fade-taulut (D_HZ, FADE) - maaston värivaimennus | data | Ei |
| PALT | 4 | Maaston paletti + build-data (PALT, BLWH, SKYC, RANG, TABL, FORM:BILD) | data | Osin |
| BCKS | 3 | CONVDATA.IFF: keskustelujen taustat (FORM:BACK, INFO-nimet) | data | Kyllä (`art.gd`) |
| NMAP | 2 | NAVMAP.IFF: navigaatiokartta (FONT, TEXT, MAPS 291 kB, SHAP) | data | Osin |
| PLAQ | 2 | PLAQUES.IFF: tukikohtaruutujen laatta ja fontit | data | Osin |
| VIEW | 2 | OBJVIEW.IFF: objektikatselu (OBJS) | data | Ei |
| INTL | 2 | INTEL.IFF: tiedusteludata (VERS, NUMS) | data | Ei |
| SMOK | 2 | SMOKESET.IFF: savu-/partikkelityypit (FORM:TYPE 64 kB) | data | Osin |
| LIST | 2 | VOCLIST.IFF: puhesanasto (SIZE, LIST:f:2a) | data | Osin |
| TXMS | 1 | Tekstuurikartat (INFO, MAPS) | data | Osin |
| XDIR | 840 | PAK-merkintöjä, jotka sisältävät XMIDI-musiikkia (INFO + CAT:XMID) | data | Osin (`music.gd`) |

Lisähuomio: koneen .IFF (esim. F-16DESH.IFF) sisältää lentomallin ja vauriot:
SIGN, TRGT, CTRL, TOFF, LAND, FORM:DYNM, FORM:WEAP, FORM:DAMG.

## 4. DOS-version suoritettavat (extracted/cd/)

| Tiedosto | Koko (B) | Rooli |
|---|---:|---|
| STRIKE.EXE | 745 920 | Lentovaihe: VM, tehtävät, AI, ohjaamo, renderöinti |
| OPTTEST.EXE | 875 408 | Kampanja/tukikohta: keskustelut, GAMEFLOW, briefing, debrief |
| TOPTTST1.EXE | 837 248 | Tactical Ops -vastaava |
| MENU.EXE | 165 728 | Käynnistysvalikko |
| SCCD.DAT | 9232 | CD-käynnistin (SCCD.EXE) |
| MKTERR.EXE | 47 584 | Maaston rakennustyökalu |
| INSTALL.EXE / INSTALLA.EXE | 101 264 / 211 996 | Asennusohjelmat |
| JEMM.OVL | 17 935 | EMS-muistinhallinta (JEMM) |
| ACROREAD.EXE / ACROBAT.CAT / CATALOG.EXE | - | PDF-manuaalien lukijat (eivät pelikoodia) |

SHA-256:t pelibinääreille: ks. `docs/RE_DISASSEMBLY_PLAN.md` § Binääri-inventaario.

## 5. Mitä kannattaa purkaa seuraavaksi (prioriteetti)

1. **PROF (207 tiedostoa)** - AI-käytös (MVRS/GOAL) ja tutkaprofiilit: vaikuttaa suoraan
   vihollisen toimintaan, jota portti approksimoi.
2. **JETP + FORM:DYNM** - lentomallin alkuperäisparametrit: ainoa tie poistaa "tuned, not exact".
3. **HUD.IFF (FORM:CHUD LARG/SMAL)** - alkuperäinen HUD-symbologia (tehty 2026-12-18:
   17 elementtiä purettu, kehykset luettavissa).
4. **SMOK/PALT/FTBL/TXMS** - visuaalinen maasto ja efektit.
5. **NMAP/PLAQ/VOLU/XDIR** - kartta, tukikohta, musiikki.
6. **INTL/VIEW/BCKS** - tiedustelu, objektikatselu, keskustelutaustat.

## 6. Menetelmä

- Inventaario: `assetit/INVENTORY.tsv` + `SCAN_SUMMARY.json` (tämä analyysi).
- IFF-tyypit: `tools/cutscenes/sclib.py` (chunk-walkeri) alkuperäisdataa vasten.
- Kaikki luokitukset perustuvat todelliseen dataan; "Osin" = portissa on osittainen
  tuki, "Ei" = ei tukea vielä.
