# Kehityskohteet valmiille Strike Commander Reforged -projektille (arvio 2026-12-16)

Skaala 1-10: 10 = valmis ja todistettu, 1 = tuskin aloitettu.
"Arvio" = tämänhetkinen edistymä todisteiden perusteella (ei toiveita).

| # | Kehityskohde | Skaala | Arvio | Perustelu / todiste |
|---|---|---:|---:|---|
| 1 | **Puoli-luokittelu (ystävä/vihollinen)** | 1-10 | 6 | RE todisti 2026-12-16: puoli on PART+0x2D (1 = oma, 0xFF = vihollinen, 0 = muu), TEAM = osaindeksilista. `camp` käytössä koko koodissa; koko yksikkösarja 60/61 OK (1 ennestään oleva laskuvika). Camp-baseline 74 tehtävää: 17/56/1 - lasku selittyy aitojen vihollisten nyt ampuessa. camp=0:n merkitys OPEN. |
| 2 | **Tehtävien läpipeluukelpoisuus (PROG-VM + skriptit)** | 1-10 | 6 | Baseline camp-luokittelulla 17/74 success, 56 failed, 1 NO_RESULT. Skriptitason epäonnistujat luokiteltu (BW, E2, E3, 1C, 5B, 5BB, 11A); loput kuolemat taistelussa tai jahtauksissa. |
| 3 | **Lentomalli (DYNM/JDYN, fysiikka)** | 1-10 | 6 | DYNM/JDYN kytketty (aircraft.gd), determinismi korjattu ja todistettu 1A:lla (1x ja 10x). Ei yhtään DOS-vs-port-mittausta; "tuned, not exact". |
| 4 | **Laskeutuminen** | 1-10 | 5 | Autopilotti laskeutuu usein; SPOT-aim todistettu alkuperäiseksi (REA). Touchdown 1067 m / 702 m kiitotiestä johtuu datasta; klusterin kuolemat ilmataistelusta. 3-siemen luvut toistuvat. |
| 5 | **Taistelu-AI (SAM/ohjukset, jahtauksen lopetus)** | 1-10 | 4 | 38 tehtävää kuolee ilmataisteluohjuksiin (88 osumaa); väistö vs. hyväksytty letaalisuus on käyttäjäpäätös. Jahtaus voi jatkua loputtomasti (6D, E2 s=1234). |
| 6 | **Ohjaamo ja instrumentit** | 1-10 | 6 | F-16/F-22 alkuperäisistä tiedostoista, yksikkötestit vihreät, käyttäjän visuaalinen hyväksyntä. Ei DOS-vertailua; sijoittelu FOV/data-johdettu, ei 1:1. |
| 7 | **HUD** | 1-10 | 6 | Layout/attachment/camera-testit vihreät. Ei DOS-HUD-vertailua; "0 vikaa" vain yksikkötasolla. |
| 8 | **DOS-pariteettiverifiointi (oracle)** | 1-10 | 3 | MISN-1A lentää alkuperäisessä pelissä (GOG DOSBox 0.74) ja kuvasarjat tallennettu. P0-matriisi: 0 PASS. Kysymykset 3a/3b/3c OPEN (HUD ei luettavissa). [2026-12-20: DOSBox-X-debuggeri saatiin LENTOTILAAN - SCCD:n juurisyy oli VCPI-kutsu DE09 (ei tuettu) ja patch 0x1B9B ohittaa sen; debuggerilla vahvistettu DGROUP DS=75E1 ja [0x322F]=0x000A. Ks. docs/re/DOSBOX_X_DEBUGGER_SESSION_2026-12-19.md. HUD:n NAV-rivi luettu lennossa (`000 HOME`), mutta 3a = saapumisehto (AUDITOINTI-2026-12-16) on yhä OPEN; HUD-kaappaukset glyph-tasolla yhä puuttuvat.] |
| 9 | **Äänet ja musiikki** | 1-10 | 7 | Music-adlib-polku + music_test vihreä; ääniefektit alkuperäisistä PAK/VOC-tiedostoista. Ei DOS-äänen A/B-vertailua. |
| 10 | **Kampanja, briefing/debrief, tallennus** | 1-10 | 6 | campaign_test, save/load ja debrief vihreät yksikkötesteissä; palkkio reg1-ketju toimii portissa, mutta alkuperäisen reg1-luku on OPEN. |

## Yhteenveto

- Painotetuin puute: **#1 puoli-luokittelu** (juuri RE:ttu ja camp otettu käyttöön; kanariajo käynnissä).
- Suurin todistevaje: **#8 DOS-pariteetti** (0 PASS - mikään yllä oleva "valmis" ei ole DOS-todistettu).
- Seuraava askel tästä: kanarian tulokset -> koko baseline camp-luokittelulla -> 6B/A1/E2/E3/11A-vertailu.

## Esteet ja mitä pitää tietää, jotta pääsee eteenpäin

1. **Puoli-luokittelu (#1)** - MITÄ ESTÄÄ: camp-tavu (PART+0x2D) on nyt RE:tetty ja otettu käyttöön (1 = oma, 0xFF = vihollinen, 0 = muu), mutta arvon 0 merkitys on todistamaton: alkuperäinen seuraa vain 1/0xFF-laskureita, eikä tiedetä saako 0-osa koskaan olla maali. Lisäksi TEAM-taulukon johtajuussemantiikka on osin tulkittu. MITÄ PITÄÄ TIETÄÄ: pitääkö 0-osaa kohdella neutraalina (ei maali, ei vihollinen) vai vihollisena; vahvistus DOS-ajosta. Korjauksen jälkeen baseline-ajo tarvitaan (uusi 74 tehtävän ajo).
2. **Tehtävien läpipeluukelpoisuus (#2)** - MITÄ ESTÄÄ: 39 failed; valtaosa kuolee ilmataistelussa, ja jahtaus voi jatkua loputtomiin (6D, E2 s=1234: laskeutuu, 1 vihollinen elossa, done-ehto ei täyty). MITÄ PITÄÄ TIETÄÄ: käyttäjän päätös jahtauksen lopetuksesta ja väistöpolitiikasta; alkuperäisen lopetusehdon todistus.
3. **Lentomalli (#3)** - MITÄ ESTÄÄ: ei yhtään DOS-vs-port-mittausta; DYNM/JDYN kytketty mutta "tuned, not exact". MITÄ PITÄÄ TIETÄÄ: mikä alkuperäisen kaava on (VROOMM-overlayt) tai miten lentorata mitataan DOS:sta.
4. **Laskeutuminen (#4)** - MITÄ ESTÄÄ: SPOT-aim todistettu alkuperäiseksi, joten touchdown-ylilento on datauskollista; klusterin kuolemat ovat ilmataistelua. MITÄ PITÄÄ TIETÄÄ: hyväksytäänkö ylilento vai säädetäänkö flare-parametreja pariteetin kustannuksella.
5. **Taistelu-AI (#5)** - MITÄ ESTÄÄ: käyttäjäpäätös väistöstä vs. hyväksytystä letaalisuudesta; alkuperäisen AI ei ole purettavissa helposti (overlayt). MITÄ PITÄÄ TIETÄÄ: mikä on tavoiteltu uskollisuus - jos alkuperäinen on letaali, portin ei tarvitse olla älykkäämpi.
6. **Ohjaamo (#6)** ja 7. **HUD (#7)** - MITÄ ESTÄÄ: ei DOS-vertailua; sijoittelu on FOV/data-johdettu. MITÄ PITÄÄ TIETÄÄ: alkuperäisen INST-koordinaatit (FORM:INST:RAWS:INFO) ja paletin/gainit; DOS-kaappaus ohjaamosta luettavassa muodossa.
8. **DOS-pariteetti (#8)** - MITÄ ESTÄÄ: HUD ei ole luettavissa ikkunakaappauksista. MITÄ PITÄÄ TIETÄÄ: [2026-12-20: DOSBox-X-debuggeri toimii nyt lentotilassa (SCCD-patch + VCPI DE09 -juurisyy, ks. docs/re/DOSBOX_X_DEBUGGER_SESSION_2026-12-19.md) - seuraavaksi HUD-kaappaus suurennettuna tai debuggerilla luettu HUD-tila.]
9. **Äänet (#9)** - MITÄ ESTÄÄ: ei DOS-äänen A/B-vertailua; ADL-tulkinta osittain todistettu. MITÄ PITÄÄ TIETÄÄ: alkuperäisen soittimen taajuus/aikataulu (music_test 120 sekvenssiä on portin sisäinen).
10. **Kampanja (#10)** - MITÄ ESTÄÄ: reg1:n luku alkuperäisessä on OPEN (GAMEFLOW_VM väittää static RE:n perusteella); palkkio näytetään vasta debriefissä. MITÄ PITÄÄ TIETÄÄ: lukeeko alkuperäinen moottori reg1:n vai toisen rekisterin maksuun (todistus STRIKE.EXE:stä + DOS-debrief-kaappaus).

