# AGENTS.md — Strike Commander Reforged (Godot 4.7.2)

Tämä tiedosto ohjaa OpenCode-agenteja tässä repossa. Vain korkean signaalin, repo-spesifisiä ohjeita.

## Tärkeimmät tosiasiat

- Tämä on epävirallinen moderni moottori Origin Systemsin **Strike Commanderille (1993)**, rakennettu Godot 4.7.2:lla.
- **Peli ei sisällä alkuperäistä sisältöä.** Kaikki grafiikat, mallit, maastot ja paletit luetaan käyttäjän omasta Strike Commander CD-ROM Edition -asennuksesta (esim. GOG: `C:\Gog games\Strike Commander`, tiedostot `SC.dat` ja `LILTRE.TRE`). Alkuperäistä dataa ei koskaan commitoida eikä muokata.
- Varsinainen Godot-projekti on kansiossa `game/` (`game/project.godot`). Rootissa on vain skriptejä ja dokumentaatiota.
- Godot-binaari: `tools/godot/Godot_v4.7.2-stable_win64.exe` (kopioidaan testejä varten omaan temp-kansioon).

## Komennot

| Tarkoitus | Komento |
|-----------|---------|
| Käynnistä peli (flat) | `Kaynnista.bat` |
| Käynnistä peli (SBS) | `Kaynnista_SBS.bat` |
| Käynnistä peli (VR) | `Kaynnista_VR.bat` |
| Avaa Godot-editori | `Avaa_editori.bat` |
| Aja koko testipaketti (yksikkötestit + approach, 0 = vain yksikkötestit) | `.\Aja_Testit.ps1 -Taydet 0` |
| Aja vain valitut testit | `.\Aja_Testit.ps1 -Only cockpit_test,f16_3d_cockpit_test` |
| Aja myös hitaat testit | `.\Aja_Testit.ps1 -Hitaat` |
| Anna pelidatakansio | `.\Aja_Testit.ps1 -Data "C:/Gog games/Strike Commander"` |
| Tarkista rivinvaihtovirheet | `git diff --check` (tarkoitus: puhdas, vain LF→CRLF-varoituksia) |

Testit ovat `.gd`-tiedostoja kansiossa `game/tests/`, joita ajetaan headless-parametrilla `--script res://tests/<nimi>.gd`. Tuloslokit: `tmp/testit/`.

## Rakenne (korkealla tasolla)

- `game/scripts/core/` — Settings, SCData, Sfx, Music (autoloadit)
- `game/scripts/formats/` — Alkuperäisen datan lukijat: IFF, TRE, PAK, RealSpace-mallit, maastot, mission-tiedostot (sc_mission.gd)
- `game/scripts/game/` — Peli: flight_scene, cockpit, mission_vm, campaign, aircraft, hud, weapons
- `game/scripts/ui/` — Valikot, HUD, keskustelut, cutscene-vm, cockpit_instrument_editor
- `game/tests/` — Yksikkötestit (GDScript)
- `docs/` — Tiedostomuodot, reverse engineering, tehtävien dokumentaatio
- `tools/` — Python- ja GDScript-työkalut datan purkamiseen ja tutkimiseen

## Keskeiset arkkitehtuuripäätökset (älä rikko)

- **SCData autoload** (`game/scripts/core/sc_data.gd`) on ainoa pääsy alkuperäiseen dataan (`SC.dat` / ISO). Kaikki IFF/TRE/PAK-lukeminen menee sen kautta.
- **Mission-tiedostot** (`MISSIONS/MISN-*.IFF`) sisältävät 47 tehtävää. PROG-bytcode tulkkia on `mission_vm.gd`; voitto/häviö päätetään `flight_scene.gd` ja `campaign.gd`.
- **Ohjaamo (cockpit)**: F-16 ja F-22 käyttävät alkuperäisiä `FORM:CKPT`-tiedostoja (`F16-CKPT.IFF` → `F16PITXP.IFF`, `F22-CKPT.IFF` → `F22PIT.IFF`). Muut koneet käyttävät HUD-näkymää.
- **Cockpit-instrumenttieditori** (`game/scripts/ui/cockpit_instrument_editor.gd`): Num 5 avaa/sulkee, Num 7 hyväksyy ja tallentaa, nuoli säätelee X/Y, PgUp/PgDn Z, Tab valitsee, Shift=hieno, Ctrl=karkea, Esc peruuttaa. Tallennus `user://settings.cfg` → `[cockpit] instrument_layout`. Älä poista `adi_rotation`-poistoa (tehty aiemmin).
- **Ei commitia käyttöön** — käyttäjän laajat muokkaukset säilytetään työpuussa.

## Testaus- ja CI-kvirkit

- Testit tarkistetaan sekä exit-koodin (`0`) että `SCRIPT ERROR`-rivien (`0`) perusteella.
- `git diff --check` ei saa antaa varsinaisia virheitä (vain LF→CRLF-varoituksia hyväksyttäviä).
- `-Taydet 3` ajaa 3 rinnakkaista MISN-1A-lentoa (muutama minuutti); `-Taydet 0` jättää ne pois.
- `-ApproachOnly` ja `-Only` eivät voi olla samanaikaisesti käytössä.

## Mitä agentin ei pidä olettaa

- Ei CI-tiedostoja (`.github/` puuttuu molemmista verkoista).
- Ei `opencode.json`-ohjeita, ei pre-commit-konfiguraatiota, ei lint/format-työkaluja.
- Ei pakettien hallintaa (npm/cargo/pip) projektin sisällä — Python-työkalut ovat `tools/` alla ja käyttävät systeemin Pythonia.
- Alkuperäinen pelidata (`SC-REFORGED`) on vain luku; siihen ei tehdä muutoksia.
