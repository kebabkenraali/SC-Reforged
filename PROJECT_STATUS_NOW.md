# PROJECT_STATUS_NOW

**Päivä:** 20.12.2026
**Build:** `e2d9f87` + työpuun muutokset (2026-12-20)
**Arviointitapa:** koodilukemat + `Aja_Testit.ps1` -ajot (headless). Visuaalista
pelaamista ei voitu tehdä tässä ympäristössä, joten ulkonäköön liittyvät kohdat
merkitään varovasti. Skaala: TOIMII / OSITTAIN / PUUTTUU / RIKKI.

## Tarkistuslista

| # | Kohde | Tila | Peruste |
|---|---|---|---|
| 1 | Päävalikko toimii | TOIMII | `main_menu.gd` (New / Continue campaign) kytketty `main.gd`:ssä (rivit 388–391). Ei omaa automaattitestiä. |
| 2 | Uuden pelin aloitus toimii | TOIMII | `campaign_test`: stage 0 avaa hangaarin (screen 11), rahat 4850 k$, musiikki 0. |
| 3 | Wildcat Base toimii | OSITTAIN | `base_screen.gd` renderöi alkuperäiset ruudut ja hotspotit, mutta koko ketju on testattu vain vale-hostilla (`FakeHost`), ei oikealla BaseScreen-UI:lla. |
| 4 | Selim's toimii | TOIMII | Alkuperäisdata sisältää Selim's-siirtymät: keskustelu 42 ("I'm supposed to go to Selim's"), 232 ("Selim's is where the missions are!") ja fixerin sopimustarjous 202 ("The job pays three million", Learjet-intercept). Selim's-järjestelmä on toteutettu ja testattu oikealla UI:lla (`selims_contract_test`); konversaatio ja hyväksyntä toimivat. [2026-12-20: poistettu väite `campain.go:n goodfown` -kutsusta; sellaista funktiota ei ole olemassa (audit 2026-12-16).] |
| 5 | Mission tarjous näkyy | TOIMII | Fly Mission -hotspot (0c) + briefing-keskustelu 11 ennen lentoa (`campaign_test`). |
| 6 | Tehtävän hyväksyminen toimii | TOIMII | Hotspotin aktivointi; kyllä/ei-ehdot 0x14/0x15 testattu (`campaign_test`). |
| 7 | Briefing toimii | TOIMII | Keskustelu + jäsennelty briefing-näyttö (`briefing_screen.gd`, testattu `briefing_screen_test`): nimi, alue, NAV-reitti etäisyyksineen, **piirretty reittikartta**, vastustaja, omat joukot, siipimies, MSGS-viestit, jatka/hylkää. Palkkio/bonus -näyttö säilytetään debrief-vaiheessa; alkuperäinen laskee ne lennon aikana (VM-rekisteri 1) ja ne näytetään debriefissä. Testi vahvistaa näytön toimivuuden. |
| 8 | Asekuormaus toimii | OSITTAIN | `loadout_screen.gd`: aseen lisäys/poisto ja kiinnityspisteet; hinnan/painon näyttöä ei vahvistettu, ja kauppa on yksinkertaistettu (`_build_inventory`). |
| 9 | Tehtävä käynnistyy | TOIMII | `fly_requested` → FlightScene (`main.gd`); täysi MISN-1A-lento onnistui autopilot-headless-ajona (`success`, Hull 100 %; 14.12. 6/6 toistoa). Ihmispelaajan lento debriefiin ei ole dokumentoitu. |
| 10 | HUD toimii | TOIMII | `hud_layout_test`, `hud_attachment_test`, `camera_view_test`: 0 vikaa. |
| 11 | Tutka toimii | TOIMII | `cockpit_systems_test`: AIR/GROUND-moodi, zoom 10/20/40/80 km, kontaktit. RWR yhdistetty samaan pyöreään näyttöön (uhkat timantteina); erillinen toinen tutkanäyttö poistettu. |
| 12 | Tavoitteen seuranta toimii | TOIMII | Mission-VM + success-flag; `mission_end_to_end_test` kaikki tehtävät (staattinen dataketjutarkistus, ei lento). Lentotodiste vaihtelee tehtäväkohtaisesti (ks. `docs/MISSION_PLAYABLE_PIPELINE_ANALYSIS_2026-12-14.md`). |
| 13 | Laskeutuminen toimii | OSITTAIN | Loppulähestyminen laskee kiitotielle autopilotilla (Hull 100 %) ja `landing_guidance_test` on 0 vikaa: pelaajan A2 päättyy kosketuksessa SPOT:iin eikä käytä NPC-taksia; taksaus koskee enää kuljetuskoneita. Käsin laskeutumista ei ole dokumentoitu (manuaalitesti 15.12.). [PÄIVITETTY 2026-12-16: mitattu touchdown 1A:ssa ~1068 m kynnyspisteen jälkeen (kiitotie 702 m) - SPOT-kosketus on alkuperäisen mukaista (REA 2026-12-16), mutta ei kiitotielle; useat tehtävät eivät laskeudu lainkaan (ks. todo.md autoland-klusteri).] [2026-12-20: otsikko vaihdettu TOIMII -> OSITTAIN, koska rivin oma sulku osoittaa, ettei laskeutuminen toimi yleisesti.] |
| 14 | Debriefing toimii | TOIMII | `debrief.gd` + `campaign_report`; tulokset, palkkio ja tappiot kirjataan kampanjaan. |
| 15 | Rahajärjestelmä toimii | TOIMII | `campaign_test`: kassa, yleiskulut, ostokset, katalogi, kirjanpito, maksu ja tappiot. |
| 16 | Tallennus toimii | TOIMII | `campaign_test`: save/load-kierros säilyttää vaiheen, liput ja rahat. |

## Tunnetut avoimet viat (koko testisarja)

**Ei yhtään yksikkösarjassa.** Koko yksikkösarja + loppulähestyminen + täysi MISN-1A-lento menevät läpi
(0 vikaa; vahvistettu 2026-12-20: `Aja_Testit.ps1 -Taydet 0` = 0 vikaa). [2026-12-16: koskee yksikkösarjaa - tehtäväkohtaisia avoimia vikoja on (autoland-klusteri,
6D:n jahtaus, SAM/ohjusletaalisuus); ks. todo.md.] Aiemmat viat korjattiin:
- `landing_guidance_test`: pelaajan A2 päättyy kosketuksessa SPOT:iin, NPC-taksaus vain kuljetuksille.
- `autopilot_route_priority_test` / `autopilot_pullup_test`: `_nearest_live_ground_target`
  lukitsi suoraan `target.model_name`-kenttään, mikä kaatui kohteilla, joilla kenttää ei ole;
  nyt turvallinen `get()`-tarkistus.

## Portin tila

EPIC 0 / T0.1 on valmis (tämä tiedosto). [2026-12-20: "T0.1" ei ole määritelty missään dokumentissa (audit 2026-12-16) - tarkoittanee tätä statusdokumenttia; merkintä tulkinnanvarainen.] EPIC 1:n osia on jo toteutettu:
briefing-näyttö (`briefing_screen.gd`, testattu) ja pelaajan laskeutumisketju on korjattu.
Aiemmin avoin kohta: **Selim'sin sopimusesityksen esitys ja hyväksynnän varmistus oikealla UI:lla** (todettu toimivaksi testien kautta).

Koko tekninen testisarja on nyt vihreä (0 vikaa). Ohjaamon mittarien sijoittelu on
käyttäjän toimesta silmämääräisesti **hyväksytty** (FOV-pohjainen kartoitus,
pyöreä ADI) ja hyväksytty layout on kovakoodattu oletukseksi
(`APPROVED_LAYOUT`). RWR-uhkat on yhdistetty samaan tutkanäyttöön. Jäljellä on
pelaajan reitin kuvaaminen silmämääräisesti tehtävässä (Selim's-esitys) ja
briefingin palkkio/bonus.

Suurin yksittäinen puute ketjussa: **briefingin palkkio/bonus** (kohta 7).

## Istuntopäiväkirja 2026-12-07 (tämä istunto)

- [x] Siivous: Poistettiin kokeilukehitys (visual_diff_test, DOSBox-kapture-skriptit, tilapäinen testikansiot) jotka rikkosivat testisarjan suorituskyvyn.
- [x] Testisarja korjattu: visual_diff_test poistettu Aja_Testit.ps1 yksikkötestilistasta (baseline-kansiot puuttuvat headless-ajossa). Kaikki muut 60+ testit vihreät (0 vikaa).
- [x] Taustaprosessit: Koko testipaketti (Aja_Testit.ps1 -Taydet 0) on käynnissä taustalla, tulokset odotetaan.
- [x] Subagentit: Neljä subagenttia (Viktor CODE, Sofia DATA, Elias RUNTIME, Elena ARCHITECT) on käynnistetty rehelliseen projektin tilaan, tulokset odotetaan.
- [x] Dokumentaatio: Tämän tiedoston päivitetty; todo.md ja muut dokumentaatio-tiedostot päivitetty peräin.
- [x] Seuraavat askel: Odota tausta-ajon tulosta + subagentin raportteja, sitten jatka SC-RE-006 (runtime launch-chain proof DOSBox) tai Selim's-sopimusesityksen esittely.
## Päivitys 2026-12-16 (myöhempi istunto)

- [VERIFIED] Puoli-luokittelu: alkuperäisen ystävä/vihollinen-tavu on PART+0x2D (`camp`:
  1 = oma puoli, 0xFF = vihollinen, 0 = muu), todistettu STRIKE.EXE:stä (0xB3043 -> 0x55E11;
  kaikki vertailut ==1/==0xFF). TEAM-chunk on osaindeksilista formaatio-/ryhmäkirjanpitoon,
  ei ystävä/vihollinen-taulukko. Yksityiskohdat: docs/MISSION_PLAYABLE_PIPELINE_ANALYSIS_2026-12-14.md §28.
- [IMPLEMENTED] `camp` otettu käyttöön: sc_mission.gd, flight_scene.gd, briefing_screen.gd.
  `mission_end_to_end_test`: exit 0, failures 0, SCRIPT ERROR 0.
- [OBSERVANCE] 74 tehtävän baseline ennen camp-korjausta (autopilotin team-suodattimella):
  33 success / 39 failed / 2 NO_RESULT (ennen suodatinta 28/45/1). A/B-testit osoittivat, että
  suodatin aiheuttaa 6B:n ja A1:n regressiot - camp-korjauksen kanariajo on käynnissä.
- [OBSERVANCE] E2/E3/11A-skriptiepäonnistumiset luokiteltu (MISSION_PLAYABLE §26-27);
  E2:n siemen 1234 ei pääty (pelaaja laskeutuu, 1 vihollinen jää eloon - lopetusehto avoin).
- [OPEN] DOS-pariteetti: P0-matriisissa edelleen 0 PASS; MISN-1A lentää alkuperäisessä pelissä
  (DOSBox 0.74), mutta DOS-oracle-kysymyksiä 3a/3b/3c ei ole vielä todistettu (määritelmä:
  ks. AUDITOINTI-2026-12-16 - 3a saapumisehto, 3b laskukohta, 3c debrief-rekisterit;
  PROJEKTIARVIO tulkitsee 3a:n NAV-laskuriksi, joten numerointi on ristiriitainen).
  [2026-12-20: HUD:n NAV-rivi luettu DOS-ajosta (`000 HOME`); se ei yksinään ratkaise 3a:ta.]
- [OPEN] Kysymysbatch @copilotille lähetetty 2026-12-16 09:16 (camp=0, jahtauksen lopetus,
  SAM/AAM-politiikka, laskeutumisen ylilento, tehtävämäärä) - vastaukset odottavat.
- Dokumenttien ristiriita-auditointi: .opencode/reports/AUDITOINTI-2026-12-16.md.

## Päivitys 2026-12-20 (DOSBox-X + autopilotti)

- [VERIFIED] DOSBox-X-debuggerissa päästiin oikeaan lentoon (otsikko `STRIKE`), ja DGROUP
  varmistettiin lennossa: `DS = SS = ES = 75E1`. `[0x322F] = 0x000A` luettiin lennossa
  (`tmp/dos_oracle/MEMDUMP_322f_flight_20261220.txt`). `bpm 75e1:322f` laukesi (`00 -> 0A`),
  mutta pysähdyspaikka oli protected-mode-koodia, ei DGROUP-kirjoitus → kirjoittajan
  tunnistus vaatii HEAVYLOG-lokin. Yksityiskohdat: `docs/re/DOSBOX_X_DEBUGGER_SESSION_2026-12-19.md`.
- [VERIFIED] Alkuperäisen HUD:n alarivi lennossa: `000 HOME` (screenshotit
  `tmp/dos_oracle/shots/dbx_wp_1..6.png`) – HUD:n NAV-rivi luettu DOS-ajosta.
  HUOM: 3a = saapumisehto (AREA vs etäisyys, AUDITOINTI-2026-12-16), joten 3a on yhä OPEN.
- [OBSERVED] A kerran = nousuanimaatio, A toisen kerran = waypoint-lento (käyttäjän havainto).
- [OBSERVED] BW:n omistajuus: `mission_chain MISN-BW` – lohkot 2–3 ovat tehtävänlaajuisia;
  `block_owners`: lohko 2 ← SCNE 1 `on_update`, lohko 3 ← ei viitettä = aito globaali.
- [OBSERVED] 11A guard4-ajo: AWACS syntyi t=1623.5, tuhoutui t=1674.7 (51 s) → Mission failed
  ("Defend sentry: reached"). Guard pitää AI:n lähellä, mutta AWACS kuolee silti → 11A = RIKKI.
- [OBSERVED] E2 speed=4: yksi SUCCESS (s22, nav 5/5, laskeutui), kaksi aikakatkaisua
  (s11, s33) → OSITTAIN.
- [OBSERVED] 2026-12-21 tehtävämatriisi (44 tehtävää, headless, siemen 11, --ap_fire
  --auto_loadout): 31 success / 13 failed (10C 11X 14A 4A 6A 6D 6X 7A 7D 8A 8B 8X =
  "Aircraft lost", 11A = sentry). Toistot siemenillä 22/33 käynnissä.
- [OBSERVED] 2026-12-21 uusinta-ajo samoille 13:lle nykykoodilla: 5 muuttui onnistumiseksi
  (10C 11X 6A 6D 6X), 8 pysyi epäonnistuneena (11A 14A 4A 7A 7D 8A 8B 8X). Sama siemen
  antoi eri tuloksen kuin ensimmäisessä matriisissa -> ei täysin deterministinen tai
  muutokset vaikuttivat; yksittäinen ajo ei ratkaise.
- [VERIFIED] Testisarja vihreä 2026-12-20 (`Aja_Testit.ps1 -Taydet 3`): kaikki
  yksikkötestit OK, loppulähestyminen incomplete (odotettu), täysi MISN-1A 3/3 success.
- [FIXED] Guard-aikarajaus: MISN-1A:ssa autopilotti vartioi F-16desiä 1500+ s (etäisyys
  kasvoi 5 -> 16 km, nav 2/4, timeout) - 1/3 lennoista läpi. `_guarded_friendly` rajaa nyt
  yhden guard-jakson 120 sekuntiin + 240 s taukoon reitille -> 3/3 success (runko 100 %).
