# PROJECT_STATUS_NOW

**Päivä:** 6.12.2026
**Build:** lähdeversio `ea193c4` + työpuun muutokset (ei commitoitu)
**Arviointitapa:** koodilukemat + `Aja_Testit.ps1` -ajot (headless). Visuaalista
pelaamista ei voitu tehdä tässä ympäristössä, joten ulkonäköön liittyvät kohdat
merkitään varovasti. Skaala: TOIMII / OSITTAIN / PUUTTUU / RIKKI.

## Tarkistuslista

| # | Kohde | Tila | Peruste |
|---|---|---|---|
| 1 | Päävalikko toimii | TOIMII | `main_menu.gd` (New / Continue campaign) kytketty `main.gd`:ssä (rivit 388–391). Ei omaa automaattitestiä. |
| 2 | Uuden pelin aloitus toimii | TOIMII | `campaign_test`: stage 0 avaa hangaarin (screen 11), rahat 4850 k$, musiikki 0. |
| 3 | Wildcat Base toimii | OSITTAIN | `base_screen.gd` renderöi alkuperäiset ruudut ja hotspotit, mutta koko ketju on testattu vain vale-hostilla (`FakeHost`), ei oikealla BaseScreen-UI:lla. |
| 4 | Selim's toimii | OSITTAIN | Alkuperäisdata sisältää Selim's-siirtymät: keskustelu 42 ("I'm supposed to go to Selim's"), 232 ("Selim's is where the missions are!") ja fixerin sopimustarjous 202 ("The job pays three million", Learjet-intercept). Ei omaa Selim's-järjestelmää; esitystä ei varmistettu pelissä. |
| 5 | Mission tarjous näkyy | TOIMII | Fly Mission -hotspot (0c) + briefing-keskustelu 11 ennen lentoa (`campaign_test`). |
| 6 | Tehtävän hyväksyminen toimii | TOIMII | Hotspotin aktivointi; kyllä/ei-ehdot 0x14/0x15 testattu (`campaign_test`). |
| 7 | Briefing toimii | OSITTAIN | Keskustelu + jäsennelty briefing-näyttö (`briefing_screen.gd`, testattu `briefing_screen_test`): nimi, alue, NAV-reitti etäisyyksineen, **piirretty reittikartta**, vastustaja, omat joukot, siipimies, MSGS-viestit, jatka/hylkää. Palkkio/bonus puuttuvat, koska alkuperäinen laskee ne vasta lennon aikana (VM-rekisteri 1) ja ne näytetään debriefissä. |
| 8 | Asekuormaus toimii | OSITTAIN | `loadout_screen.gd`: aseen lisäys/poisto ja kiinnityspisteet; hinnan/painon näyttöä ei vahvistettu, ja kauppa on yksinkertaistettu (`_build_inventory`). |
| 9 | Tehtävä käynnistyy | TOIMII | `fly_requested` → FlightScene (`main.gd`); täysi MISN-1A-lento onnistui (`success`, Hull 100 %). |
| 10 | HUD toimii | TOIMII | `hud_layout_test`, `hud_attachment_test`, `camera_view_test`: 0 vikaa. |
| 11 | Tutka toimii | TOIMII | `cockpit_systems_test`: AIR/GROUND-moodi, zoom 10/20/40/80 km, kontaktit. RWR yhdistetty samaan pyöreään näyttöön (uhkat timantteina); erillinen toinen tutkanäyttö poistettu. |
| 12 | Tavoitteen seuranta toimii | TOIMII | Mission-VM + success-flag; `mission_end_to_end_test` kaikki tehtävät. |
| 13 | Laskeutuminen toimii | TOIMII | Loppulähestyminen laskee kiitotielle (Hull 100 %) ja `landing_guidance_test` on nyt 0 vikaa: pelaajan A2 päättyy kosketuksessa SPOT:iin eikä käytä NPC-taksia; taksaus koskee enää kuljetuskoneita. |
| 14 | Debriefing toimii | TOIMII | `debrief.gd` + `campaign_report`; tulokset, palkkio ja tappiot kirjataan kampanjaan. |
| 15 | Rahajärjestelmä toimii | TOIMII | `campaign_test`: kassa, yleiskulut, ostokset, katalogi, kirjanpito, maksu ja tappiot. |
| 16 | Tallennus toimii | TOIMII | `campaign_test`: save/load-kierros säilyttää vaiheen, liput ja rahat. |

## Tunnetut avoimet viat (koko testisarja)

**Ei yhtään.** Koko yksikkösarja + loppulähestyminen + täysi MISN-1A-lento menevät läpi
(0 vikaa). Aiemmat viat korjattiin:
- `landing_guidance_test`: pelaajan A2 päättyy kosketuksessa SPOT:iin, NPC-taksaus vain kuljetuksille.
- `autopilot_route_priority_test` / `autopilot_pullup_test`: `_nearest_live_ground_target`
  lukitsi suoraan `target.model_name`-kenttään, mikä kaatui kohteilla, joilla kenttää ei ole;
  nyt turvallinen `get()`-tarkistus.

## Portin tila

EPIC 0 / T0.1 on valmis (tämä tiedosto). EPIC 1:n osia on jo toteutettu:
briefing-näyttö (`briefing_screen.gd`, testattu) ja pelaajan laskeutumisketju on korjattu.
Seuraava avoin kohta: **Selim'sin sopimusesityksen esitys ja hyväksynnän varmistus oikealla UI:lla**.

Koko tekninen testisarja on nyt vihreä (0 vikaa). Ohjaamon mittarien sijoittelu on
käyttäjän toimesta silmämääräisesti **hyväksytty** (FOV-pohjainen kartoitus,
pyöreä ADI) ja hyväksytty layout on kovakoodattu oletukseksi
(`APPROVED_LAYOUT`). RWR-uhkat on yhdistetty samaan tutkanäyttöön. Jäljellä on
pelaajan reitin kuvaaminen silmämääräisesti tehtävässä (Selim's-esitys) ja
briefingin palkkio/bonus.

Suurin yksittäinen puute ketjussa: **Selim'sin sopimusesityksen esitys** (kohdat 3–4:
fixerin tarjous on alkuperäisessä keskustelussa 202, mutta esitystä ei ole varmistettu
oikealla UI:lla) sekä **briefingin palkkio/bonus/kartta** (kohta 7 – palkkio lasketaan
vasta lennon aikana, joten se näkyy debriefissä). Jäsennelty briefing-näyttö on nyt
toteutettu ja testattu (`briefing_screen_test`).
