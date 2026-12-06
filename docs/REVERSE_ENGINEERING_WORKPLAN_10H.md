# Strike Commander — 10h Käänteismallinnus ja 1:1 Godot-portti Työsuunnitelma

## Yhteenveto

Tämä suunnitelma pohjautuu olemassa olevaan reverse-engineering-työhön (`docs/TIEDOSTOFORMAATIT.md`, `docs/DEKOMPILU/*.asm`, `docs/PROG_VM.md`, `docs/GAMEFLOW_VM.md`) ja Godot-portin nykyiseen tilaan (`docs/GODOT_PORT_PLAN.md`). Peli on jo laajalti portattu (M1 saavutettu 8.11.2026), joten tämä suunnitelma keskittyy **puuttuviin 1:1 -ominaisuuksiin** ja **laadunvarmistukseen**.

---

## Kohderyhmä

- 10 tuntia itsenäistä työtä (esim. 2×5h tai 3×3h + 1h)
- Tavoite: saada portti lähemmäksi "feature complete" -tilaa alkuperäiseen verrattuna
- Kaikki työt toteutetaan olemassa olevien skriptien (`game/scripts/`) ja testien (`game/tests/`) kautta

---

## Työvaiheet

### VAIHE 1: Tehtävädata (MISN) ja PROG-VM -kattavuuden varmistus (2h)

**Tavoite:** Varmistaa, että kaikki 52 tehtävää latautuu ja niiden PROG-skriptit ajautuvat ilman virheitä.

| Tehtävä | Kuvaus | Validointi |
|---------|--------|------------|
| 1.1 | Suorita `prog_analyze.gd` kaikille tehtäville ja tallenna analyysi `tmp/prog_analysis.txt` | Ei tuntemattomia opkoodeja; kaikki lohkot lueteltu |
| 1.2 | Vertaa `prog_analyze.gd`:n tulosta `docs/PROG_VM.md`:n opkoodiluetteloon; merkkaa puuttuvat | Luettelo kattava |
| 1.3 | Testaa `all_missions_test.gd` headless-tilassa | 52/52 tehtävää OK, 0 skriptivirhettä |
| 1.4 | Lisää puuttuvat opkoodit `mission_vm.gd`:hen (erityisesti `0x91` vm_remove, `0x93/0x98` kyselyt) | Testit menivät läpi |

**Tiedostot:** `game/tools/prog_analyze.gd`, `game/scripts/game/mission_vm.gd`, `game/tests/all_missions_test.gd`

---

### VAIHE 2: Keskustelut ja animaatiot (CONV.PAK, MIDGAMES) (2h)

**Tavoite:** 1:1 keskustelujen toisto, puhe-sync, valintakohtaukset ja MID-cutscene-ajot.

| Tehtävä | Kuvaus | Validointi |
|---------|--------|------------|
| 2.1 | Lue `GAMEFLOW/CONV.PAK` rakenne `sc_conversation.gd`:llä; varmista `Conv.parse()` kantaa kaikki opkoodit (0x01–0x11) | `conversation_test.gd` 0 vikaa |
| 2.2 | Tactical Operations `CONV2.PAK` tuki `conversation_player.gd`:ssä (jo osittain tehty) | TO-keskustelut toimivat |
| 2.3 | MIDGAMES IFF:t (MID1–MID36): tarkista `cutscene_vm.gd`:n JSON-aikajonot vastaavat alkuperäistä | `cutscene_vm_test.gd` 30/31 match; MID1 trace-laajennus |
| 2.4 | Puhemappaus `INTEL/SPEECH.PAK` → VOC-clip: `voc.gd` + `sc_conversation.gd` | Radioviestit soivat oikein |

**Tiedostot:** `game/scripts/formats/sc_conversation.gd`, `game/scripts/ui/conversation_player.gd`, `game/scripts/ui/cutscene_vm.gd`, `data/cutscenes/mid*.json`

---

### VAIHE 3: Ohjaamo (COCKPIT) - 1:1 alkuperäisestä datasta (2.5h)

**Tavoite:** Alkuperäisen `F16-CKPT.IFF` / `F22-CKPT.IFF` `FORM:CKPT` -rakenteen täysi tuki ilman ulkoisia malleja.

| Tehtävä | Kuvaus | Validointi |
|---------|--------|------------|
| 3.1 | **ARTP-chunk dekooderi**: Kirjoita `artp_decoder.gd` joka lukee `FORM:CKPT` → `ARTP` binääridata (verteksit, kolmio, materiaalit) | `F16PITXP.IFF` latautuu ilman `realspace_model.gd`:tä |
| 3.2 | **VTMP / EJEC / GUNF**: Tulkitset chunkit; istuimen heittosekvenssi ja tykkinäkymä | Animaatiot toimivat |
| 3.3 | **GHUD / CHUD**: HUD-lasi quadin geometria ja materiaali `FORM:CKPT`:sta | HUD-lasi sijainti `libRealSpace::f16Layout()` -arvoilla |
| 3.4 | **MONI / MFDS / COMM**: 2D-MFD-näytöt SHP-kuvina + hotspot-alueet | MFD-näytöt piirretään oikeilla paikoilla |
| 3.5 | Integroi `_setup_cockpit_model()` käyttämään ARTP-mallia `realspace_model.gd`:n sijaan kun se on valmis | `cockpit_test.gd` 24/24 konetta OK |

**Tiedostot:** `game/scripts/formats/artp_decoder.gd` (UUSI), `game/scripts/game/flight_scene.gd` (`_setup_cockpit_model`), `game/scripts/game/cockpit_instruments.gd`

---

### VAIHE 4: Kampanja-järjestelmä (GAMEFLOW.IFF) -_effects_ 1:1 (1.5h)

**Tavoite:** Kaikki GAMEFLOW effect-opkoodit toimivat kuten alkuperäisessä.

| Tehtävä | Kuvaus | Validointi |
|---------|--------|------------|
| 4.1 | Toteuta puuttuvat effect-opkoodit `campaign.gd:run()`:ssa: `0x13` kill board, `0x17` weapon catalog, `0x19` ledger, `0x1a` mission text, `0x1b`/`0x1d`/`0x22`/`0x24`/`0x26` teksti-effectit | `base_screen.gd` näyttää oikeat näytöt |
| 4.2 | Lentokoneiden osto välitehtävien välissä (`LOAD` + kauppa-logic) | Kampanja etenee ostojen kanssa |
| 4.3 | Transport-efekti `0x12` valikoiman ratkaisu (effect-12 arvot 9, 11–39, 43–46) | `cutscene_vm_test.gd` ei raportoi unresolved |

**Tiedostot:** `game/scripts/game/campaign.gd`, `game/scripts/ui/base_screen.gd`, `game/scripts/ui/cutscene_vm.gd`

---

### VAIHE 5: Ääni ja puhe - VOCLIST.TRE mapping (1h)

**Tavoite:** Alkuperäiset VOC-clipit kytketty radioviesteihin ja keskusteluihin.

| Tehtävä | Kuvaus | Validointi |
|---------|--------|------------|
| 5.1 | `VOCLIST.TRE` indeksin lukeminen `voc.gd`:llä; kartoita `SPCH`-pankki → VOC-entry | 2301 VOC:a luettavissa |
| 5.2 | `INTEL/SPEECH.PAK` sisäkkäinen PAK: viestin ID → VOC-clip | Radioviestit soivat ilman placeholderia |
| 5.3 | Pelaajan radiovalikko (`ASKS`) → oikeat vastausclipit | Valintakohtaukset toimivat |

**Tiedostot:** `game/scripts/core/voc.gd`, `game/scripts/formats/sc_conversation.gd`

---

### VAIHE 6: Loppukarsinta ja testaaminen (1h)

**Tavoite:** Kaikki testit läpi, demo-build toimii.

| Tehtävä | Kuvaus | Validointi |
|---------|--------|------------|
| 6.1 | Suorita koko testisווiitti: `Aja_Testit.ps1 -Taydet 1` | 31/31 yksikkötestiä OK |
| 6.2 | Täysi MISN-1A autopilotilla: `Aja_Testit.ps1 --auto=campaign --autopilot` | `result=success`, hull 100% |
| 6.3 | Demo-build: `Rakenna_Buildit.ps1` → `dist/demo` käynnistyy | Ei virheilmoituksia |

---

## Suoritettavat komentorivikomennot (kopioi suoraan PowerShelliin)

```powershell
# VAIHE 1
cd C:\AI_Projektit\strike commander
.\Aja_Testit.ps1 -Taydet 1                    # Perustestit
godot --headless --path game --script res://tools/prog_analyze.gd -- tmp/prog_analysis.txt
# Tarkista tmp/prog_analysis.txt tuntemattomat opkoodit

# VAIHE 2
godot --headless --path game --script res://tests/conversation_test.gd
godot --headless --path game --script res://tests/cutscene_vm_test.gd

# VAIHE 3
# Kirjoita artp_decoder.gd (ks. alla)
godot --headless --path game --script res://tests/cockpit_test.gd

# VAIHE 4
godot --headless --path game --script res://tests/campaign_test.gd

# VAIHE 5
godot --headless --path game --script res://tests/audio_test.gd

# VAIHE 6
.\Aja_Testit.ps1 -Taydet 1
.\Rakenna_Buildit.ps1
```

---

## Uuden tiedoston luonnos: `game/scripts/formats/artp_decoder.gd`

```gdscript
## ARTP-chunk dekooderi FORM:CKPT-tiedostoille (F16-CKPT.IFF, F22-CKPT.IFF)
## Lukee alkuperäisen ohjaamon 3D-geometrian ilman RealSpace-mallia.
## Viittaus: libRealSpace SCJetVirtualCockpit.cpp, docs/DEKOMPILU/STRIKE.EXE.asm

extends RefCounted

class_name ARTPDecoder

## Palauttaa MeshInstance3D-taulukon (pinnat) tai null jos epäonnistuu
static func decode(artp_bytes: PackedByteArray) -> Array[MeshInstance3D]:
    # ARTP-rakenne (arvioitu STRIKE.EXE.asm:sta ja libRealSpacesta):
    # u32 vertex_count
    # u32 triangle_count
    # vertex_count × (i16 x, i16 y, i16 z)  # koordinaatit F16-yksikössä
    # triangle_count × (u16 v0, u16 v1, u16 v2, u16 material_id, u16 flags)
    # material_id viittaa VTMP-chunkin materiaaliin
    pass  # TODO: toteuta binaarilukija

static func _read_i16(buf: PackedByteArray, offset: int) -> int:
    return int.from_bytes(buf.slice(offset, offset + 2), "little", true)

static func _read_u16(buf: PackedByteArray, offset: int) -> int:
    return int.from_bytes(buf.slice(offset, offset + 2), "little", false)

static func _read_u32(buf: PackedByteArray, offset: int) -> int:
    return int.from_bytes(buf.slice(offset, offset + 4), "little", false)
```

---

## Riskit ja mittaustapa

| Riski | Vaikutus | Lievennys |
|-------|----------|-----------|
| ARTP-dekooderi ei valmista 2.5h:ssa | Ohjaamo jää osittain puutteellinen | Aloita vaihe 3 heti; jos ei valmista, fallback `realspace_model.gd` (nykyinen toimiva) |
| VOCLIST mapping epäselvä | Puhe puuttuu | Jätä placeholder-äänet; korjaa myöhemmässä iteraatiossa |
| Effect-12 transport-valikko ei ratkea | Jotkut leikkaukset puuttuvat | Tallenna ongelmat `tmp/unresolved_effects.txt`; jatka muilla |

---

## "Definition of Done" 10h:n jälkeen

- [ ] `prog_analysis.txt` ilman tuntemattomia opkoodeja
- [ ] `conversation_test.gd` + `cutscene_vm_test.gd` 0 vikaa
- [ ] `cockpit_test.gd` 24/24 konetta OK (ARTP-malli F-16/F-22)
- [ ] `campaign_test.gd` kaikki effect-opkoodit katsottu
- [ ] `audio_test.gd` VOC-mapping toimii
- [ ] `Aja_Testit.ps1 -Taydet 1` → 31/31 OK
- [ ] `Rakenna_Buildit.ps1` → demo-build käynnistyy

---

## Seuraavat askelmat (post-10h)

1. **ARTP-dekooderin valmis** → ohjaamo 100% alkuperäisestä datasta
2. **VOCLIST mapping valmis** → täysi puhe-tuki
3. **Effect-12 ratkaistu** → kaikki leikkaukset
4. **Wingman Commands / Radio Orders** (GAMEFLOW 0x13/0x17/0x19 UI)
5. **Asetusten siirto demo-buildiin** (video/audio/controls tallentuvat)

---

*Suunnitelma luotu `docs/REVERSE_ENGINEERING_WORKPLAN_10H.md` — päivitä kun tehtävät valmiina.*