# Determinismi: radion aikataulu siirretty simulaatioaikaan (SC-P2-001)

Päiväys: 2026-12-11
Luokitus: HAVAINTO + TOTEUTUS (status: TOTEUTETTU, VARMISTUS VIELÄ AVONAINEN)

## HAVAINTO (mitattu)

- **MISN-9AA, `--seed=12345`**: toisto 1 tuotti **14** spawn-merkintää,
  toisto 2 vain **7**. Muut 73 tehtävää toistuivat kahdella ajolla
  (`oracle_walk.ps1`, 74 tehtävää × 2 toistoa).
- Lähdeaudit (`game/scripts/**/*.gd`):
  - Globaali `RandomNumberGenerator` on siemennetty `--seed`-valitsimella
    (`main.gd`) → kattaa `randf()/randi()/randf_range()`-kutsut.
  - `formats/voc.gd`: omat satunnaislukunsa **siementämättömut** – vaikuttaa
    vain ääneen, ei pelilogiikkaan (Ei korjattu, ei tarpeen).
  - **TODISTE / TULKINTA**: `_radio_pump()`, `radio_call()` ja `_radio_chatter()`
    lukivat seinäkelloa (`Time.get_ticks_msec()`). Radiotapahtumat voivat
    tahdistaa tehtäväskriptin blokkeja (jono, `hud.message`, prioriteetit),
    joten eri reaaliaika → eri haarauks → eri spawn-määrä. Tämä selittää
    9AA:n vaihtelun siemenestä huolimatta.

## TOTEUTUS (muutos `game/scripts/game/flight_scene.gd`)

Radion koko aikataulu on nyt sidottu `_sim_time`:n (fysikaalinen dt-summ),
ei seinäkelloon. Normaalilla nopeudella arvot ovat käytännössä samat
(nopeus 1.0 → sim ≈ reaaliaika), joten pelattavuus ei muutu; `--speed`/
`--fast`-ajoissa rytmi seuraa simulaatiota.

| Ennen (seinäkello) | Jälkeen (sim-aika) |
|---|---|
| `var now := Time.get_ticks_msec()` (radio_call) | `var now := _sim_time` |
| `_radio_cool[key] = now + cooldown*1000` (ms) | `_radio_cool[key] = now + cooldown` (s) |
| `_radio_free_ms` (ms) | `_radio_free_s` (s) |
| `_radio_quiet_ms` (ms) | `_radio_quiet_s` (s) |
| `60000` ms -raja `_radio_chatterissa` | `60.0` s |

Kaikki radion kutsut tehdään jo fysikaalisessa tikissä (`_process_physics`:
`_chat_timer`, `_radio_pump()`, takeoff-pakko), joten siirtymä on
turvallinen – kukaan kutsu ei enää pääse reaaliaikaiseen polkuun.

## VARMISTUS (tehty 2026-12-11)

- [x] MISN-9AA ajettu kaksi kertaa samalla siemenellä (12345) korjatulla
      koodilla: **molemmat 7 spawnia**, `compare_oracle.py` suoraan
      run1↔run2 = **PASS** (ennen korjausta: 14 vs 7).
- [x] Baseline päivitetty todistetulla artefaktilla (`oracle_baselines/MISN-9AA`).
- [x] Saniteettitestit: `cockpit_test`, `camera_view_test`, `mission_test`,
      `autopilot_combat_test` → 0 vikaa.
- [x] Koko 74 tehtävän kävely korjatulla koodilla: 73 PASS / 1 FAIL
      (FAIL = 9AA vanhaa epädeterminististä baselinea vasten, selittyy yllä).

## Liitteet

- Aikaisempi audit: `.opencode/reports/COCKPIT_TOIMINNOT_TUTKINTA_2026-12-08.md`
- Protokolla: `docs/ORACLE_TESTING_PROTOCOL.md` (PASS = DOS-mittaus + diff)
- KPI 5: `docs/KPI_ACCEPTANCE.md`
