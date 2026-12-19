# KPI- ja hyväksymisrajat (ehdotus projektijohdolle)

Tavoite: jokaisella osa-alueella numeerinen hyväksyntäraja ja toistettava
oracle-testi mielipiteiden sijaan. Mittarit koskevat Godot-remakea verrattuna
alkuperäiseen Strike Commanderiin (DOS). Oracle-ympäristö: DOSBox-X +
MCP-debugger, GOG DOSBox 0.74 ikkunakaappaus, VRAM-luku debuggerista.
Testitasot, hyväksymisrajat ja PASS-ehdot: `docs/ORACLE_TESTING_PROTOCOL.md`.

## Mittarit, nykytila ja testit

| # | KPI | Hyväksyntä | Nykytila | Testi / todiste |
|---|-----|-----------|----------|-----------------|
| 1 | Tunnetut tiedostoformaatit | 95 %+ dokumentoitu | PARTIAL | `docs/` formaattikuvaukset (IFF/TRE/PAK/VOC/PAK/TM2/ART P), `archive_robustness_test` |
| 2 | Parser round-trip | >= 99 % binääriä vasten | PARTIAL | `mission_test`, `artp_decoder_test`, `ckpt_info_test` |
| 3 | Mission runtime | 100 % tehtävistä purettu, 0 eroa DOS:iin | PARTIAL | `mission_test`, `prog_ops_test`, `vm_test`; DOS-vertailu vasta aloitettu |
| 4 | Triggerit | 95 %+ dokumentoitu | PARTIAL | `mission_events_test`, `mission_vm.gd` (209 opkoodia), `docs/PROG_VM.md` |
| 5 | Spawn-järjestelmä | aikaero < 1 s, paikkaero < 10 m, tyyppi 100 % | PARTIAL: **koko kirjasto mitattu portista** – 74/74 tehtävää, baseline tallennettu jokaiseen; toinen kävely 73 PASS / 1 FAIL (MISN-9AA, joka korjattiin: ennen 14 vs 7 spawnia, nyt 7 = 7 samalla siemenellä). DOS-puolen taulukko OPEN (PART-data EMS:ssä/VROOMM:ssa) | `mission_test`; SPWN-instrumentointi `flight_scene._spawn_part`:ssa; `tools/oracle_walk.ps1` + `compare_oracle.py` |
| 6 | Kampanja | 100 % seuraavan tehtävän valinta | PARTIAL: verkkoläpikävely ilman lentoa päättyy; ahne + haarautuva (snapshot) -kävely kattavat yhdessä 9/49 vaihetta, Fly-vain-kävely saturoituu 3:een | `campaign_test`, `campaign_state_test`, `tactical_flow_test` |
| 7 | AI | 90 % samat päätökset | NOT MEASURED | portin AI (`aircraft.gd`), `autopilot_combat_test`; DOS-tilakonevertailu puuttuu |
| 8 | Terrain | virhe < 0.5 m | NOT MEASURED | `terrain_test`; DOS-korkeusvertailu satunnaispisteistä puuttuu |
| 9 | Objektit | 100 % ladatuista objekteista | PARTIAL | `models_test`; karttakohtainen kappalemäärävertailu puuttuu |
| 10 | Renderer | SSIM > 0.90 tai visuaalinen tarkastus | NOT MEASURED | oracle-kaappaukset nyt mahdollisia (F-16-ohjaamo tallennettu) |
| 11 | HUD | 99 % arvoista | PARTIAL | `hud_layout_test`; arvojen DOS-vertailu puuttuu |
| 12 | Audio | 100 % triggerit | PARTIAL | `audio_test`, `voice_audit`, `cutscene_audio_test` |
| 13 | FMV | 100 % videot löydetty ja toistuvat | PARTIAL | `cutscene_vm_test`, `story_test` |
| 14 | Savegame | DOS-save ↔ Godot-yhteensopivuus | NOT MEASURED | `save-systems`-toteutus; DOS-saveformaatti selvittämättä (mittaus toteutetaan KPI 18:n Save Matrixilla) |
| 15 | Oracle-kattavuus | > 95 % | IN PROGRESS: DOSBox-X debugger toimii (lentotila, VRAM-luku GDT-tempulla, GOG-ikkunakaappaus); portin puoli täysin mitattu (74 tehtävää); DOS-puolen spawn-data OPEN | `docs/ORACLE_TESTING_PROTOCOL.md`, `oracle_baselines/` |
| 16 | Mission runtime parity | MissionResult/MissionSuccess/MissionFailure/objectives/triggers/scoring todistettu DOS:aa vasten | NOT MEASURED | `docs/SPRINT_1_DOS_REFERENCE.md`; PORT VM `mission_vm.gd` |
| 17 | Campaign transition parity | Mission order, CampaignNode, NextMission, debrief-routing, unlocks | NOT MEASURED | `campaign_test`; DOS-snapshot puuttuu |
| 18 | Savegame parity (Save Matrix) | ≥ 1 kenttä VERIFIED, Save Matrix COMPLETE | NOT MEASURED | `docs/SAVE_MATRIX.md`, `docs/SAVEGAME_ORACLE_PROTOCOL.md`; 2 tallennusta, 0 VERIFIED |

## Tässä istunnossa mitatut konkreettiset tulokset

- [TODISTE] Formaattitunnus lukuina: F-16 RAWS (84,112), ALTI (161,166), AIRS (125,166);
  F-22 RAWS (139,104). Konekohtaiset arvot luetaan nyt ajonaikaisesti datasta
  (`sc_ckpt.gd`, `ckpt_info_test`).
- [TODISTE] AI-pilotti suoritti MISN-1A:n kokonaan (success, lasku, hull 100 %)
  ja MISN-1C:n korjauksen jälkeen 13/13 (success). Aiempi 13/14-incomplete
  johtui omien maakohteiden laskemisesta tavoitteisiin - korjattu.
- [TODISTE] Ohjaamo on täysin dynaaminen komposiitti: 98 % pikseleistä
  päivittyy peräkkäisissä ruuduissa.
- [TODISTE] Determinismikorjaus (radio ja muodostuksen kiertorata pois
  seinäkellosta, `sim_time`): MISN-9AA 14 vs 7 → 7 = 7 samalla siemenellä,
  `compare_oracle` PASS. Saniteettitestit 4/4 vihreää.
- [TODISTE] Koko 74 tehtävän spawn-kirjasto mitattu ja baseline-tallennettu
  (`oracle_baselines/<tehtävä>/spawns.json`).
- [OPEN] DOSBox-X:n ikkuna näyttää lentoruudun mustana tässä ympäristössä
  (VRAM sisältää oikean kuvan) - ikkunarenderöinnin ongelma.
- [OPEN] DOS-puolen PART-taulu: data EMS-sivuilla/VROOMM-overlayssa →
  breakpoint-kaappaus (`BPINT 21 3D/3F`) seuraava askel.
- [OPEN] Savegame-formaatti SCB1.22: vain kaksi tallennusta; Save Matrix
  -keräys tarvitaan kenttäsemantiikkaan (0x189 = raha? HYPOTEESI).
- [TODISTE datasta] Headless-auditointi 2026-12-11
  (`docs/HEADLESS_AUDIT_2026-12-11.md`, työkalu
  `game/tools/headless_audit.gd`): PROG-kattavuus 81 tiedostoa / 8978
  käskyä ilman tuntemattomia opkoodeja (uudet: `15` = ACC×(k+1)/32768
  käsittelijästä `0x54c57`; `35`/`38` = no-op); GAMEFLOW-efektit
  base 2258 + tactical 1535 ilman tuntemattomia; korjattu `0x15`-ehdon
  väärintulkinta ja tactical-SCEN-duplikaattien sprite-häviö.
  DOS-pariteetti (KPI 16–18) pysyy NOT MEASURED – auditointi mittaa
  portin puolen.
- [SPECIFIKAATIO] Thrust-kanuuni ratkaistu: Realistic F-16 = thrust ×0.8,
  drag ×1.2 (manuaali −20 %/+20 %). 84 % -luvulla ei ole ensisijaista
  lähdettä; väite poistettu (ks. HEADLESS_AUDIT §6).
- [TODISTE datasta] FORM LOAD -presetit purettu ja kytketty
  (efekti 16/2b → latausruudun esitäyttö + automatisoitu lentokuorma;
  `gameflow_coverage_test`, `loadout_test`). Aiemmin ruutu alkoi tyhjänä.
- [TODISTE käsittelijöistä] STRIKE.EXE action-dispatcher (`0x56499`):
  b4 = SPOT-lento, b3/b5 = hyökkäys part-id:hen, b1 = muodostelmalinkki
  part-indeksin kautta, aa `0xff` = seuraa johtajaa. Toteutettu
  `flight_scene.vm_action`:iin (ks. HEADLESS_AUDIT §10).
- [HAVAINTO] Success-flagi löytyy PROG-datasta 72/77 tehtävässä;
  3 tehtävää (ARENAMIS, 13B, 14A) jää englanninkielisen radiotekstin
  fallbackin varaan, H1 käyttää `0x0f`-exitiä (HEADLESS_AUDIT §11).
  KPI 16 pysyy NOT MEASURED (DOS-vertailu puuttuu).
- [TODISTE] .ADL-musiikki korjattu: XMIDI-skannaus-fallback +
  PAK-tasoitus (GAMEFLOW.ADL 120 sekvenssiä, COMBAT.ADL 48);
  `music_test` lisätty sarjaan ja vihreä (HEADLESS_AUDIT §12).
- [TODISTE binaarista] OPTTEST/TOPTTST1-tulkkikäsittelijät purettu:
  `0x23` aina-epätosi, `0x25`/`0x27`–`0x29` rekisteritavut,
  `0x2a` loaded/result7-tavut, tactical `0x20`-portti (exit==2 +
  lippu 88 → result7), `0x21` OR_GROUP-laskuri. Portin vastaavuudet
  korjattu/kiinnitetty (HEADLESS_AUDIT §13). REQU-vertailu jää
  overlay-moduuliin paikantamatta (vaikutus ≤3 spriteä).
- [TODISTE datasta] DYNM mitattu (F-16 massa 8176 kg, polttoaine
  3162 kg, THRS/MISS-kentät) – ei kytketty lentomalliin tasapainoriskin
  vuoksi; arvot ja kenttäkartta HEADLESS_AUDIT §14:ssä.
- [HAVAINTO] Kampanjan staattinen siirtymägraafi dumppattu
  (`headless_audit.gd`, KPI 17 count-data) – DOS-järjestys OPEN.
- [TODISTE näytteistä] SCB1.22-tallennusformaatti purettu
  (`docs/SAVEGAME_FORMAT.md`): kenttäkartta base 597 B + tactical
  598 B -häntä, kassa/varasto/vaihe-scene varmistettu GENSAVE/
  TMPSAV-arvoilla. DOS-yhteensopivuus edelleen NOT MEASURED (KPI 18).
- [TODISTE datasta] Keskusteluopkoodien sensus: 512 keskustelua,
  4325 askelta, 0 tuntematonta opkoodia (`headless_audit.gd`).
- [TODISTE datasta] 10 h headless-sprintti 12.12.2026
  (`docs/SPRINT_10H_HEADLESS_2026-12-12.md`): latausruudun asepiirto
  (EXTR-overlay), kohdeikkuna lukituksille/maakohteille, tutkan
  360°-kontaktit + HUD-tutka täydeksi ympyräksi, mittaridigitaali
  dialin sisään, laskeutumiskameran seuranta + telephoto,
  chase-kameran sivusiirtymä (evä näkyviin), DYNM-auditointiosio.
  Koko sarja vihreä. REQU-overlay-mappaus jäi kesken (dokumentoitu
  seuraava askel, vaikutus ≤3 spriteä).

## Ehdotettu sprinttijärjestys

1. Mission Runtime -orakkelointi (suurin riski).
2. Savegame-formaatin reverse engineering.
3. Spawn-järjestelmän aikavertailu.
4. Kampanjan kokonaisajo ilman lentämistä (valmiuskriteeri KPI 6:lle).
5. AI-tilakoneen kartoitus.
6. Vasta sitten: ohjaamon viimeistely, partikkelit, renderer-tarkkuus.
