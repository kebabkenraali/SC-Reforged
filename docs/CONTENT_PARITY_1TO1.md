# Sisältöpariteetti 1:1 — auditointi ja korjaukset (26.11.2026)

Tavoite: kaikki välianikaatiot, cutscenet, keskustelut, briefingit, debriefit,
lentoonlähtö, paluu tukikohtaan ja huoltomiehen kehu/toru -haarat, sekä jokainen
yksittäinen tehtävä, vastaavat alkuperää mahdollisimman tarkasti.

## Korjatut poikkeamat

| Kohde | Ennen | Nyt | Todiste |
|-------|-------|-----|---------|
| SCNE `@5` (on_leaving) | jäsennettiin vain `@3`/`@7`, `@5` ajettiin globaalina lohkona | `@3` activated, `@5` leaving, `@7` update; kaikki merkitään käytetyiksi | `sc_mission.gd`, `content_parity_test`: 12/12 sceneä |
| `TOVOCLST.TRE` | ei mountattu → 658 lisäosan VOC:ia puuttui | mountattu; `F:1AI020.VOC` ja `F:1AI201.VOC` löytyvät | `sc_data.gd`, testi PASS |
| Keskustelut lisäosassa | aina `CONV.PAK` → väärät tekstit ja äänet | `Art.active_set == "tactical"` → `CONV2.PAK` | `conversation_player.gd`, `shots/tactical_conv_5.png` |
| Keskustelujen 16-bittiset hypyt | vain alabitti (`r[pos+1]`) | `decode_u16` + ohitus tuntemattoman opkoodin kohdalla | `sc_conversation.gd`, testi PASS |
| `CONV_SELECT_WING` (`0E`) | merkitty vain "briefing marker" | wingman-valinta kuten `0F`/`11` | `conversation_player.gd` |
| Huoltomiehen kehu/toru | aina keskustelu 252 | `planes_lost_last >= 2` → 253, muuten 252 | `campaign.gd`, testi PASS |
| PROG `0F` SET_EXIT_CODE | tallennettiin vain globaaliin sanakirjaan | 1 = success, muu = failure → `vm_end()` | `flight_scene.gd`, `content_parity_test` |
| GAMEFLOW `11` | tallensi uudelleen | `load_saved()` + hangar | `campaign.gd`, testi PASS |
| `misn2op` `WPNS`/`DIED`/`SCOR` | jätetty huomiotta | `campaign_report()` → `apply_report()` | `content_parity_test` 3 PASS |
| Tehtävädocsit | F-4 luokiteltu maakohteeksi; `09`/`21` "avoimia" | F-4 lisätty JETS; `09`/`21` poistettu avoimista; 78 docia regeneroitu | `mission_docs.gd`, MISN-C4 nyt 4 viholliskonetta |
| Cutscene-loki | jokainen leikkaus tulosti `number=1` | tulostaa oikean tiedostonimen | `cutscene_vm.gd` |
| Pelaajan reittilohko | `slots[3]` oli vain dataa; VM ei ajanut sitä | `A1`/`A5`/`AB`/`A2` ajetaan VM:ssä, `E != 0` pysäyttää tikin vain pelaajalla | `flight_scene.gd`, `mission_vm.gd` (`stop_on_busy`) |
| Onnistuminen | englannin "mission accomplished" -teksti ajonaikaisesti | `0F`-exit ja skriptilippu tunnistetaan; radio-teksti jätettiin lopulta ajonaikaiseksi, koska sen poistaminen rikkoi MISN-1A:n täyden lennon | `flight_scene.gd` |
| `09 x` | ohitettiin | `A2`/`A4` ottavat SPOTin lisäargumentista (dekompiloitu `arg_8`) | `flight_scene.gd` |
| Waypoint-säde | kiinteä 6 km | AREA-säde, pohja 6 km (`maxf(6000, wp.radius)`); 1,5 km on KATTO vain A5-tilanteessa (`flight_scene.gd:1459-1466`) - ei lattia. [KORJATTU 2026-12-16] | `flight_scene.gd` |
| `B6`–`B9` | `sc_bits` ilman vaikutusta | B6/B7 = tutkanäkyvyys, B8/B9 = tiimi 1/2 | `flight_scene.gd`, `cockpit_instruments.gd`, `f16_3d_cockpit.gd` |
| PROG `94`/`99` | sanakirjastubi | dekompiloidun `sub_524EB` mukainen osan tuhoaminen | `mission_vm.gd:host.vm_destroy`, `flight_scene.gd:vm_destroy` |
| PROG `B3`–`B5` | hyväksytty mutta ei vaikutusta | expression-taulun merkinnän ratkaisu `vm_prepare_action` | `mission_vm.gd`, `flight_scene.gd`, `prog_ops_test` |
| PROG `C0`/`D0`/`BE` | sanakirjastubit | C0 = äänimerkki, D0 = globaali tavu, BE = toiminnon esikäsittely | `flight_scene.gd:vm_global`, `prog_ops_test` |
| `misn2op +0xF8` | approksimaatio | raportin kenttä ohjaa suoraan huoltomiehen 252/253-haaraa | `campaign_report()`, `campaign.gd`, `mechanic_branch_test` |
| A1/A2 | kiinteät remake-animaatiot | pelaajan PROG-reittilohko ohjaa lentoonlähtöä ja laskeutumista | `flight_scene.gd:_script_autopilot`, MISN-1A success |
| Tactical: hotspottien autoaktivointi | tapahtui ennen ensimmäisen näytön rakentamista (`hotspots=0`) → jumiin | odottaa näyttöä | `base_screen.gd`, `shots/tactical_auto2.png` |
| Tactical: `Fly Mission` | efekti `43` (WEAPON_LOADOUT_ALT) ja `12` (tehtävän valinta) olivat toteuttamatta → ei lentoa | molemmat toteutettu; `Flight scene ready` ja `shots/tactical_fly_fixed.png` | `campaign.gd`, `tactical_flow_test` |
| Tactical: teltan navigointi | "Go outside" / "Mission Pool" olivat koristeiden alapuolella prioriteetissa → ikuinen kierto | navigointi ennen koristeita | `base_screen.gd`, `tactical_flow_test` |
| Tactical MID5-välivideo | sileysheuristiikka valitsi aina lähes mustan paletin → kuva näytti mustalta/punaisten viivojen sotkulta | arkiston oma paletti liitetään kuvaan järjestyksessä (kuva *k* ↔ paletti *k*); `TO1MID1.PAK` on `S,P,S,P,S,P,...`, perusarkistoissa kaikki kuvat ensin ja sitten paletit | `sc_midgame.gd`, `shots/mid5_chosen_0.png`, `tactical_flow_test` |
| PROG `A9`/`BF`, `B1`/`B2` | hyväksytty mutta ei vaikutusta | `A9`/`BF` = lento SPOTiin (`sub_5305A`), `B1`/`B2` = muodostelmaan liittyminen/irtautuminen | `mission_vm.gd`, `flight_scene.gd`, `content_parity_test` |
| GAMEFLOW `26 n` | ei toteutettu | ohjaa `play_music(arg)` kuten efekti 18 | `campaign.gd`, `content_parity_test` |
| Onnistuminen | radio-teksti | skriptilippu (MISN-1A: 12), rekisteri 0 ja `0F`; radio-teksti vain varalla, jos lippua ei löydy | `flight_scene.gd`, `content_parity_test` |

## Todelliset pelitestit

- Kaikki 256 keskustelua käyty läpi näkyvässä ikkunassa: `shots/playtest/conv_000.png` … `conv_248.png`.
- MISN-1A alusta loppuun autopilotilla 1:1: `shots/playtest/report.txt` →
  `result=success`, 10:01, 3/3 maalia, runko 100 %, 0 ongelmaa.
- Debrief-UI: `shots/playtest/debrief_ui.png`.
- Lisäosan keskustelut: `shots/tactical_conv_0.png`, `_5.png`, `_12.png` —
  0 puuttuvan äänen varoitusta, 0 skriptivirhettä.
- Tactical MID5-välivideo: kuva 0 renderöityy oikealla auringonlaskupaletilla
  (`shots/mid5_chosen_0.png`, koko 19 763 tavua) sen sijaan että se olisi
  lähes musta (`shots/mid5_chosen.png`, 3 565 tavua). Vertailukuvat
  `shots/mid5_pal_0_1.png` / `_3.png` / `_5.png`.

## Testit

`Aja_Testit.ps1 -Taydet 1` → **37/37 yksikkötestiä OK** (mukaan lukien
`mechanic_branch_test`: 252/253, `prog_ops_test`: B3–B5/C0/D0/BE),
approach OK,
MISN-1A `result=success`, **0 vikaa**. Uudet testit: `content_parity_test`
(9 tarkistusta) ja `mission_end_to_end_test` (74/74 kampanjatehtävän ketjua,
3 harjoitusmallia ohitettu; tulos `tmp/mission_chain_1to1.txt`).

## Täyslentojen tallennus

Kaikille 74 kampanjatehtävälle ajettiin oikea autopilottilento
(`Aja_Kaikki_Lennot.ps1`, 24 rinnakkain, `--fast` = 10×, 700 s/tehtävä).
Lopullinen tulos (`tmp/all_flights_final.txt`): **16 success,
15 incomplete, 26 failed, 17 NO_RESULT**. Debrief-todiste on 57:llä
lennolla. Puuttuville 19:lle ajettiin toinen kierros 1000 s rajalla;
se toi yhden uuden debriefin. Jäljelle jäävät 17 eivät pääty vaikka
1000 s (10 000 sim-s) rajalla — syynä on autopilotin reitti-/taistelulogiikka,
ei ajallinen raja. Korkea `Engine.time_scale` (100) rikkoo fyysiikan,
joten 10× on suurin toimiva nopeutus.

Pelaajan reittilohkon VM-ajo ohjaa nyt myös lentoonlähtöä (A1) ja
laskeutumista (A2); MISN-1A:n täysi lento päättyy `result=success`
tällä skriptiohjauksella.

## Jäljellä olevat avoimet kohdat (rehellisesti)

- Kohteiden määrä on edelleen yksi onnistumisehdoista niissä tehtävissä,
  joissa alkuperäisessä ei ole lippua eikä `0F`-koodia.
- 17 tehtävältä puuttuu debrief autopilotin reitti-/taistelulogiikan
  vuoksi (katso yllä).
- `docs/tehtavat/` kattaa 77 pelattavaa tehtävää; tehtävät `BASIC.IFF`,
  `GAME.IFF`, `MISN-14B.IFF`, `MISN-15A.IFF` jäävät ilman docia.
- Tactical MID5:n kuvat ja paletit ovat nyt oikein, mutta alkuperäinen
  staging (kuvien kesto, pan- ja zoom-liikkeet) on vain `TOPTTST1.EXE`:ssä.
  `mid5.json`-VM-aikajana on peruspelin `MID5.PAK`:ille, joten lisäosan
  `TO1MID1.PAK`:ille käytetään edelleen `CutscenePlayer`-fallbackia
  approksimaattisella ajoituksella.
