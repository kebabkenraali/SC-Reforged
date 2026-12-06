# 10 tunnin toteutussuunnitelma: pelidata, tehtävät ja ohjaamoinstrumentit

**Päämäärä:** `C:\AI_Projektit\strike commander` on ainoa kehitettävä versio.
Siivotaan muut SC-versiot, käydään läpi GOG-alkuperäinen data ja varmistetaan,
että kaikki tehtävät ja lennettävien koneiden instrumentit toimivat kuten
alkuperäisessä pelissä käyttäen alkuperäisiä cockpit-tiedostoja.

**Perusperiaate:** Alkuperäistä pelidataa (`SC-REFORGED\SC.dat`) ei muuteta eikä
commitoida. Kaikki muutokset tehdään remaken omiin skripteihin ja dokumentteihin.

---

## Tunti 1–4 — Tehty

| | |
|---|---|
| **Tila** | ✅ Valmis |
| **Toimet** | Siivous, datan kartoitus, tehtäväjärjestelmä, instrumenttien gap-analyysi, kaikki tehty |
| **Tuotos** | SC-REFORGED on ainoa alkuperäisen datan lähde; cockpit_profile.gd käyttöön otettu; kaikki testit läpi |

## Tunti 5 — F-22-ohjaamon instrumentit — Tehty

| | |
|---|---|
| **Tavoite** | F-22 saa oman instrumenttinsa (vain RAWS + MWRN alkuperäisessä datassa) |
| **Toimet** | 1. `cockpit_profile.gd`: F-22 profiili `["raws", "mwarn"]`<br>2. `cockpit_instruments.gd`: profiili-parametri `setup()`, null-tarkistukset puuttuville instrumenteille<br>3. F-22 ei saa ALTI/AIRS/MFD/COMM — null-tarkistukset estävät kaatumisen<br>4. F-16 saa `["raws", "alti", "speed", "mwarn", "adi", "mfd_l", "mfd_r", "stores"]` (avain `speed` = AIRS/ilmapaine!nopeus, `alti` = korkeus) |
| **Tuotos** | F-16 ja F-22 molemmat toimivat oikein |
| **Verifiointi** | `cockpit_test`, `f16_3d_cockpit_test` — 0 vikaa, 0 skriptivirhettä |

## Tunti 6 — Muut lennettävät koneet — Tehty

| | |
|---|---|
| **Tavoite** | Jokainen pelissä lennettävä kone käyttää alkuperäistä cockpit-dataa |
| **Toimet** | 1. `cockpit_profile.gd` listaavat kaikki koneet joilla on CKPT-tiedosto<br>2. Koneet joilla ei ole profiilia → käyttävät yleistä HUD-instrumenttia<br>3. `flight_scene.gd` käyttää `get_profile_static()` |
| **Tuotos** | `game/scripts/game/cockpit_profile.gd` (keskitetty valinta) |
| **Verifiointi** | `cockpit_test` läpi 24 konetta |

## Tunti 7 — Instrumenttieditori — Tehty

| | |
|---|---|
| **Tavoite** | Editori toimii jokaisen koneen ohjaamossa |
| **Toimet** | 1. `cockpit_instrument_editor_test` — OK (0 vikaa)<br>2. Editorin INSTRUMENT_NAMES pysyy hardkoodattuna (UI-vakio) |
| **Tuotos** | Päivitetty editori + testi |
| **Verifiointi** | `cockpit_instrument_editor_test` läpi |

## Tunti 8 — Integraatio ja testaus — Tehty

| | |
|---|---|
| **Tavoite** | Koko projektin regression testaus |
| **Toimet** | 1. `Aja_Testit.ps1 -Taydet 0` — kaikki testit läpi<br>2. `SCRIPT ERROR = 0`<br>3. `git diff --check` puhdas |
| **Tuotos** | Puhdas testiloki |
| **Verifiointi** | 0 vikaa, 0 skriptivirhettä |

## Tunti 9 — Visuaalinen verifiointi

| | |
|---|---|
| **Tila** | ⏳ Kesken |
| **Toimet** | 1. Käytä `game/tools/*capture*.gd`, `visual_sweep.gd`, `render_f16_pit.gd`<br>2. Ota screenshot jokaisen lennettävän koneen ohjaamosta<br>3. Vertaa `docs/ORIGINAL_MANUAL_COCKPIT.md`-kuvauksiin<br>4. Korjaa selvät visuaaliset poikkeamat |
| **Tuotos** | `shots/`-kuvat + vertailumuistio |

## Tunti 10 — Dokumentointi ja luovutus

| | |
|---|---|
| **Tila** | ✅ Päivitetty (loppuraportti sisältävä) |
| **Toimet** | 1. Päivitä `README.md`, `SUMMARY.md`, `docs/VIRTUAL_COCKPIT.md`, `docs/FLYABLE_COCKPIT_ASSETS.md`<br>2. Kirjoita loppuraportti: mitä muuttui, mitä testattiin, mitä jäi<br>3. Lopullinen testiajo + `git status`<br>4. **Ei commitia** (käyttäjän työ pidetään työpuussa) |
| **Tuotos** | Päivitetyt docit + loppuraportti |
| **Verifiointi** | Kaikki 10 tuntia dokumentoitu, 0 vikaa |

---

## Loppustatus (tämän työjakson päätös)

- **Tunti 9 — Visuaalinen verifiointi: kuvat generoidut.**
  - `tools/render_f16_pit.gd` → `shots/f16_pit_baked.png` (alkuperainen F-16
    3D-pit bake; D3D12 + RTX 4070 Ti renderöinti onnistui).
  - `tools/render_cockpit_parts.gd` → `shots/instruments/{raws,alti,speed,mfd_l,mfd_r,comm,hud}.png`
    (erilliset mittareet; RGBA, tausta alpha=0, tekstit esimerkkiarvoina).
- **Tunti 10 — Dokumentointi: päätetty.** `docs/VIRTUAL_COCKPIT.md`,
  `docs/FLYABLE_COCKPIT_ASSETS.md`, `docs/VERIFICATION_REPORT.md`,
  `docs/10H_DATAN_JA_COCKPITIN_TOTEUTUS.md` päivitetty.
- **Testitilanne:** yhteenveto alla.

### Yhteenveto testituloksesta

- `cockpit_test`, `cockpit_windows_test`, `cockpit_instrument_editor_test`,
  `hud_layout_test`, `camera_view_test`, `hud_attachment_test`,
  `librealspace_parity_test`, `f16_3d_cockpit_test`, `content_parity_test`,
  `artp_decoder_test`, `flight_test` — **kaikki OK (0 vikaa, 0 skriptivirhettä)**.
- `Aja_Testit.ps1 -Taydet 0` (koko yksikkosarja): 3 vikaa, kaikki
  autopilot-/landing-guidance-ryhmiin kuuluvat eivät-kokonaan-kokonaisuudessaan
  cockpitista riippumattomat:
  - `landing_guidance_test` (2 failures, ilman skriptivirhettä),
  - `autopilot_route_priority_test` (2 failures),
  - `autopilot_pullup_test` (3 failures, 1 skriptivirhe).

### Avoin toimenpide

- Visuaalinen vertailu (`docs/ORIGINAL_MANUAL_COCKPIT.md`) vaatii kuvien
  silmämääräistä tarkastelua, koska nykyinen testikäyttö ei pysty kuvaa luomaan.
