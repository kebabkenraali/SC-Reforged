# Strike Commander Reforged: tilannekatsaus ja suunnitelma

Päivitetty 24.11.2026 illalla, ennen käyttäjän koneen uudelleenkäynnistystä. Perustuu projektin ohjetiedostoihin, koodin läpikäyntiin ja 24.11. ajettuihin testeihin. Tämä tiedosto korvaa aiemmat jatkosuunnitelmat (`AI_INSTRUCTIONS.md`:n eri osiot, `README.md`:n "Next steps", `docs/GODOT_PORT_PLAN.md`:n avoimet kohdat) siltä osin kuin ne ovat ristiriidassa tämän kanssa. Uusin käyttäjän ohje (24.11.) on kirjattu vaiheeseen 7. VR-työ on käyttäjän pyynnöstä **siirretty myöhempään**; kehitys jatkuu flat/headless-polulla.

## 1. Mitä yritetään tehdä

Epävirallinen moderni moottori alkuperäiselle Strike Commanderille (1993) Godot 4.7.2:lla (GDScript). Kaikki sisältö luetaan ajon aikana pelaajan omasta asennuksesta; projektissa ei jaeta alkuperäistä dataa. Lopputavoite on koko kampanja pelattavana alusta loppuun.

Välitavoitteet tärkeysjärjestyksessä:

1. **M1:** ensimmäinen tehtävä MISN-1A lentää autopilotilla alusta loppuun ja laskeutuu toistettavasti (headless, exit 0). **Saavutettu 17.11.2026.**
2. **Tehtävämääritykset:** alustava määritys jokaisesta `MISSIONS/*.IFF`-tehtävästä. Pohjatyö tehty (PROG/GAMEFLOW-tulkki), yksittäiset määritykset puuttuvat.
3. **Kampanja:** kaikki tehtävät ja tarinavaiheet läpi, myös Tactical Operations -lisäosa.
4. **Ohjaamo ja pelimekaniikat:** 24.11. annettu käyttäjän suunnitelma (vaihe 7): aseikkuna, kohde-/pommiseuranta, tapahtumaikkuna ja kaksi pelimoodia.
5. **Puuttuvat alkuperäisominaisuudet** ja julkaisukelpoinen demo.

## 2. Todennettu tila 24.11.2026

Projekti on **git-repo**. Viimeinen commit ja samalla GitHubiin pushattu tila on `ea193c4` (VR-ohjaamo, Tactical Operations, seurantaikkunat, pelimoodit). Sen jälkeinen työ on **commitoimatta**: 12 riviä `git status`:ssa (vaiheen 3 tehtävämääritykset, vaiheen 4 autopilottilinjaus, economy_test, kampanja-automatiikka, review-korjaus ja dokumentit). Yksi istunto kerrallaan saa muokata `game/`-kansiota. Kaikki omat taustaprosessit on pysäytetty ennen uudelleenkäynnistystä; käyttäjän omia Godot-prosesseja ei koskettu.

Data: `C:/AI_Projektit/SC-REFORGED` (erillinen tutkimuslinja, ei kuulu tähän projektiin; vain datalähde).

| Testi / ajo | Tulos 24.11. |
|---|---|
| `Aja_Testit.ps1 -Taydet 1` (32 yksikkötestiä) | kaikki `failures=0`, 0 skriptivirhettä |
| `--approach` | `result=incomplete, Landed at base`, runko 100 % (tehtävän kohteet ovat tekemättä, oikea tulos) |
| Täysi MISN-1A `m1_1` | `result=success, Landed at base`, runko 100 % |
| Täysi MISN-1A `--mode=arcade` | `result=success`, runko 100 %, 0 skriptivirhettä (ikkunat ja asemekaniikat aktiivisina) |
| Täysi MISN-1B | 3/3 `result=success`, runko 100 %, 0 skriptivirhettä (CCIP-linjaus) |
| Kampanja-automatiikka | `--campaign_auto` eteni vaiheista 0→1→2 ja toisessa ajossa vaiheeseen 4 / ruutuun 6; täyttä loppua ei ehditty ajaa ennen boottia |
| `shader_test` uudelleenajo yksin | `failures=0` — aiempi `JUMI` johtui samanaikaisesta kampanja-ajosta, ei koodista |
| M1:n hyväksymisajo 17.11. (`-Taydet 5`) | 5/5 success |
| `cockpit_test` / `cockpit_mission_sweep` | 24/24 konetta, 77/77 tehtävää ohjaamonäkymässä |
| `vr_test`, `shader_test`, `hud_attachment_test`, `cutscene_audio_test`, `librealspace_parity_test` | 0 vikaa |
| `visual_sweep --tactical` | 15 ruutua + 118 keskustelua, 0 tyhjää kuvaa |

Headless-lokeissa näkyy `XR_ERROR_GRAPHICS_DEVICE_INVALID` ja OpenXR RID -vuotoja:XR alustuu myös headlessissä, mutta ne eivät vaikuta testituloksiin. Tällä koneella OpenXR Simulator on käytössä; oikea headset ei streamaa.

## 3. Mikä toimii, mikä ei

**Toimii (testein todennettu):** datalukijat (ISO, TRE, PAK, IFF, LZW, paletit, mallit, maastot, tehtävät), lentomalli ja nousu, PROG- ja GAMEFLOW-virtuaalikoneet, kampanjan haarautuminen ja tallennus, keskustelut puheineen, välianimaatioiden aikajanat, äänet, radio, kohtausten aktivointi, reitti- ja taisteluautopilotti, laskeutuminen täydestä lennosta, 77 tehtävän lataus ja parsinta, Tactical Operations -kampanjaohjaus, virtuaalinen ohjaamo alkuperäisdatasta, 3D-mittarit, HUD kiinnitettynä lentokoneeseen, VR (OpenXR) simulaattorilla, neljä kameranäkymää.

**Ei toimi / auki:**

- MISN-1A ja MISN-1B lennetty alusta loppuun (5/5 + 3/3). Muut tehtävät: baseline `results.csv` 9 `success`, 20 `incomplete`, 3 `failed`, 45 `NO_RESULT` (300 s wall-clock) ennen CCIP-korjausta; MISN-1C on edelleen auki.
- `TOPTTST1.EXE`:n tarkka cutscene-aikajana puuttuu; emulaattori ajautuu dataan. Käytössä fallback (8 kuvaa / 10 ääntä / 16 tekstiä).
- Tuntemattomat opkoodit: `09`, `b5`, `b6`, `b8`, `b9`, `02 04`, parametrit `21/24/25/2f`; parity-testi listaa `[21, 36, 43, 47, 181, 190]`. Opkoodi `97` on ratkaistu: etäisyys SPOTiin, 1000 ft (`docs/PROG_VM.md`, `README.md`).
- GAMEFLOW:n effect-12-arvot 9, 11–39, 43–46 ja MID1:n täysi jäljitys.
- Vaiheen 7 ominaisuudet (kohde-/pommiseuranta, tapahtumaikkuna, pelimoodit) on toteutettu ja testattu, mutta VR-versio on jäädytetty myöhempään.
- `demo/`-paketti on vanhentunut; `tools/make_demo.py` kaipaa päivityksen.
- F16DES.glb:n lisenssi RATKAISTU 24.11.: malli pysyy arkistossa eikä sisälly jakeluun; README ja porttisuunnitelma korjattu.

## 4. Ohjeiden ristiriidat ja rakenteelliset ongelmat

1. **Git on nyt käytössä** (päivitetty 16.11., commit `2aca5e2` lähtötilasta). Vanha väite "ei versionhallintaa" ei päde. Työpuu on kuitenkin edelleen suurilta osin commitoimatta — seuraava commit on prioriteetti.
2. **`AI_INSTRUCTIONS.md` on kirjoitettu uudelleen** (lyhyt, 17.11.), ja siinä M1 on oikein "saavutettu". `README.md` ja `docs/GODOT_PORT_PLAN.md` on nyt päivitetty vastaamaan M1:n hyväksyttyä tilaa sekä nykyistä cockpit- ja lisenssitilannetta.
3. **Kolme moottorikopiota** (`tools/godot/`, `engine/`, aiemmin `demo/Godot.exe`): käynnistimet käyttävät `tools/godot/`-kopiota; `engine/` on gitignored ja poistettavissa käsin.
4. **Roskaa lähdepuussa:** kertakäyttöisiä `fix_*.py`-skriptejä, `src/main.py` (ei liity projektiin), vanha `dist/` + `dist.7z` (350 Mt, gitignored).
5. **Lisenssi — RATKAISTU 24.11.:** vanha `game/models/README.md` ei ole enää olemassa. Mallit ovat `arkisto/nykyaikaiset_mallit/`:ssa; `F16DES.glb` on CC BY-NC-SA 4.0, pysyy paikallisena eikä kuulu jakeluun. README ja `GODOT_PORT_PLAN.md` korjattu. `docs/PLAYTESTERS_GUIDE.txt`, `docs/SC_MANUAL.txt` ja `tmp/` sisältävät alkuperäistä tekstiä, eivät julkiseen repoon.
6. **Opkoodi `97` — RATKAISTU 24.11.:** `docs/PROG_VM.md` ja koodi (`flight_scene.gd`) ovat yhtä mieltä: `97 n` = etäisyys SPOTiin, yksikkö 1000 ft. README:n vanha "still open" -merkintä korjattu.

`C:\AI_Projektit\SC-REFORGED` on erillinen tutkimuslinja (alkuperäisen pelin muokkaus DOSBoxissa); tämä projekti käyttää sitä vain datalähteenä.

## 5. Suunnitelma

Vaiheet tehdään järjestyksessä; jokaisella on hyväksymisehto.

### Vaihe 0: Perusta kuntoon — TEHTY 16.11.

Git-init, `.gitignore`, yksi testiajuri `Aja_Testit.ps1`, yksi moottori (`tools/godot/`), siivous, `AI_INSTRUCTIONS.md` uudelleenkirjoitus. Hyväksyminen: puhdas `git status`, koko testisarja yhdellä komennolla. **Nykytila:** testiajuri toimii, mutta työpuu ei ole puhdas — committaa 23.–24.11. työ seuraavaksi.

### Vaihe 1: M1 takaisin — TEHTY 17.11.

`Aja_Testit.ps1 -Taydet 5`: 5/5 täyttä MISN-1A-lentoa `result=success`, runko 100 %, siipimiehet 2/2, skriptin "Mission accomplished". Korjaukset `flight_scene.gd:_autopilot_land`: kiitotien pää valitaan maaston mukaan ja lukitaan; liukupolku kynnyksen korkeudesta; 15 m ylityskorkeus; pystysäädin lentoradan kulmalle; keskilinjan seuranta ja lähestymiskartio; go-around liukupolun korkeudella; vapautus 8,5 km:ssä. Pikatoisto: `--approach=M --approach_high=M --approach_speed=M/S`.

### Vaihe 2: MISN-1A valmiiksi tehtävänä — OSITTAIN TEHTY

Tehtäväskriptin oma onnistumispolku, siipimiesten ampuminen, maastoväistö, C-130:n aktivointi ja nopeus, simulaatioaikaan perustuva debrief. Avoinna: toistettavuus (täydet lennot eivät ole identtisiä), käyttäjän käsin lentämä tarkistus, `46 r` -opkoodin tulkinta.

### Vaihe 3: Muiden tehtävien alustavat määritykset — TEHTY 24.11.

PROG-tulkki purettu `STRIKE.EXE`:stä (`docs/PROG_VM.md`), GAMEFLOW-tulkki `OPTTEST.EXE`:stä (`docs/GAMEFLOW_VM.md`). Uusi `game/tools/mission_docs.gd` generoi kaikista **77 pelattavasta tehtävästä** rakenteellisen määrityksen tiedostoon `docs/tehtavat/<TAG>.md` sekä kokoomataulukon `docs/tehtavat/README.md` (kampanja ja Tactical Operations erikseen). Tiivistelmät sisältävät maaston, reittipisteet ja koordinaatit, osat ja roolit, PROG-lohkojen määrän, avoimet opkoodit sekä lataus-/lentotilan; alkuperäistä vuoropuhelua ei tallenneta.

`all_missions_test.gd`: 77/77 tehtävää latautuu, `failures=0`. `prog_analyze.gd`: 113 IFF-tiedostossa mm. `0x14`=226, `0x21`=31, `0x25`=2, `0x2E`=103, `0x92`=185, `0x93`=30, `0x95`=6, `0x97`=2, `0x98`=16 esiintymää; tulos `tmp/prog_analysis2.txt` (paikallinen). Opkoodin `97` toteutus `flight_scene.gd`:ssä on etäisyys SPOTiin (1000 ft), ja README:n vanha "still open" -merkintä korjattu.

### Vaihe 4: Tehtävät lentokuntoon ja kampanja läpi — KESKEN (24.11.)

77 tehtävää latautuu (`all_missions_test failures=0`). **MISN-1A:** 5/5 17.11. + 1/1 24.11. **MISN-1B: HYVÄKSYTTY 24.11.** Kolme täyttä autopilottilentoa: 3/3 `result=success, Landed at base`, runko 100 %, 0 skriptivirhettä. Tehtävän lippu 1 asettuu (`var 2 = 15`), "Mission accomplished" tulee, kohteita tuhoutuu 9/11.

Ratkaiseva korjaus: `_autopilot_ground()` ei enää lennä suoraan maalia kohti, vaan ratkaisee CCIP:n takaisinpäin — nykyisellä nopeudella/korkeudella lasketaan pudotuspiste, josta pommi osuu maaliin, ja lentokone ohjautuu siihen. Pommi vapautetaan kun ennustettu osumapiste on ±60 m:ssä maalista. Aiemmin kone ylitti maalin ja kiersi sitä niin, että osumapiste jäi aina taakse.

Lisätty maastoturvallisuutta (kaikki testit vihreitä, MISN-1A 1/1 success):
- `_autopilot_ground()` nostaa ohjauspisteen lenkin korkeimman maaston yläpuolelle (`_clear_ground_aim`, marginaali 900 m),
- lattiamäärä on nopeudesta riippuva (`max(600, speed*2.5)`),
- pommin jälkeinen poistumalenkki ei saa olla yli 1200 m pelaajan alapuolella.

**VR ja flat:** uudet ikkunat ovat osa `cockpit_instruments.gd`:n 3D-geometriaa, joten sama koodi toimii molemmissa. Todettu kuvilla: `tmp/vr_m1b_stereo.png` (OpenXR Simulator, `session_state=FOCUSED`, 90 Hz) ja `tmp/flat_m1b.png` (tavallinen ikkuna, `--cam=1 --mode=arcade`). Molemmissa näkyvät ohjaamo, HUD, aseikkuna vasemmalla ja tutka oikealla; 0 skriptivirhettä.

**Loadout-/talouskytkentä testattu** 24.11.: uusi `game/tests/economy_test.gd` varmistaa katalogitilauksen varaston kasvun ja rahavarauksen, `_consume_loadout()`:n vähennyksen, sen ettei varasto mene negatiiviseksi, sekä sen että `campaign._pending_loadout` päätyy lentokoneen aseiksi ja kuluu lentoskenen käynnistyksessä.

**Headless-kampanja-ajuri toteutettu 24.11.:** `--auto=campaign --campaign_auto --autopilot --fast` ajaa tukikohtaruudut, keskustelut ja lennot ilman klikkauksia. `base_screen.gd`:n automaattivalinta ja vierailujen seuranta avain `vaihe:ruutu` (aiempi ruutukohtainen avain aiheutti umpikujan), ja `main.gd` ohittaa headless-quitin lennon jälkeen, lähettää debriefin `mission_result`-signaalin puolesta ja lopettaa vasta viimeisessä vaiheessa tai `game_over`-tilassa. Testiajo eteni vaiheesta 0 vaiheeseen 1 kahden lennon jälkeen.

Koko kampanjan ajo käynnissä: `--timeout=7200`, loki `tmp/campaign_full.out`. **MISN-1C ei ole vielä hyväksytty:** autopilot ei saa lipputa 3 (saatettavan C-130:n laskeutuminen / etäisyys)eikä luovuta laskeutumisautopilotille; tehtävä jää kiertämään. Kampanja etenee kuitenkin myös epäonnistuneesta lennosta.

Seuraavaksi: MISN-1C:n saattavan C-130:n tilan selvitys ja 3 ajon hyväksyminen.

**Ajantasainen lentomatriisi 26.11.2026:** `Aja_Kaikki_Lennot.ps1 -Batch 12 -Timeout 600` tallensi 60/74 tehtävää ennen 3600 s istuntorajaa: 7 `success`, 16 `incomplete`, 22 `failed` ja 15 `NO_RESULT` (4 reitti-/combat-tilassa, 11 landing-tilassa). MISN-1A ja MISN-1B onnistuivat tässä ajossa; loput 14 tehtävää ovat vielä ajamatta, joten lukua ei pidä käsitellä hyväksymisajona. Raportti: `tmp/step2_matrix_final.csv`.

Uusin 26.11. regressioajo nykyisellä lähdekoodilla vahvisti MISN-1A:n ja MISN-1B:n molemmat `success`-tulokseen (exit 0, `-Timeout 600`); raportti `tmp/step2_known_final2.csv`. Koko 74 tehtävän hyväksymismatriisi on edelleen kesken.

### Vaihe 5: Puuttuvat alkoperäisominaisuudet — OSITTAIN TEHTY

Tehty 18.11.: kirjanpito, tappotaulu ja asekatalogi (`office_screens.gd`). Tehty 23.–24.11.: Tactical Operations -kampanjaohjaus (`docs/TACTICAL_OPS.md`), cutscene-kuvasuhde 320×200, musiikki kaikissa poluissa, libRealSpace-pariteettitesti. Auki: DYNM-lentoparametrit, WEAP/HPTS-aseet, nimet tekstityksiin, musiikin läpikäynti.

### Vaihe 6: Julkaisu — EI ALOITETTU

F16DES-lisenssi päätetty 24.11. (arkistoitu, ei jaeta) ja README/porttisuunnitelma korjattu. Auki: `tools/make_demo.py` ajan tasalle, uusi demopaketti ja `demo_test` vihreäksi.

### Vaihe 7: Ohjaamon lisäikkunat ja pelimoodit — TOTEUTETTU 24.11.

`Aja_Testit.ps1 -Taydet 1`: 32 yksikkötestiä OK (mukaan lukien `cockpit_windows_test` ja `economy_test`), `--approach` laskeutuu, täysi MISN-1A `result=success`, runko 100 %, yhteenveto 0 vikaa. Mittarien osakuvat renderöity uudelleen. Dokumentaatio: `docs/VIRTUAL_COCKPIT.md`.

Käyttäjän 24.11. antama suunnitelma (kuva `shots/instruments/` + käyttäjän kokoama asettelukuva):

1. **Aseikkuna vasempaan suureen vihreään ruutuun.** Ohjukset, pommit ja tykkiammus yhtenä näkymänä `mfd_l`-paikassa. Tutka siirtyy oikealle `mfd_r`-paikalle. Korkeus/nopeus pysyvät nykyisinä numeerisina näyttöinä.
2. **Kohdeseurantaikkuna (killcam).** Ohjuksen laukaisun jälkeen ylävasemmalle taivaalle ilmestyy pieni ikkuna, joka seuraa kohdetta (oikea 3D-kamera jaettuun World3D:hen). Sama mekaniikka pommin pudotukselle: pommin/maalin seurantaikkuna. Ikkuna näkyy vain Arcade-moodissa.
3. **Tapahtumaikkuna killcamin alle.** Tärkeät tapahtumat näytetään omassa ikkunassa: esim. MISN-1A:ssa saatettavan C-130:n laskeutuminen / "Mission accomplished", sekä muut vastaavat merkittävät tapahtumat ja pommin pudotus.
4. **Kaksi pelimoodia.** `realistinen` (oletus): lyhyt ohjuslukitus, heikompi ohjautuminen, ei killcami. `arcade`: pidempi lukitusetäisyys, vahvempi ohjautuminen, seurantaikkunat päällä, enemmän ammuksia. Valinta komennorivillä ja asetuksissa.
5. **Testit:** uusi `cockpit_windows_test.gd` (ikkunoiden solmut, MFD-vaihto, moodin arvot), `hud_attachment_test` ja `cockpit_test` pysyvät vihreinä, täysi MISN-1A `result=success`.

Hyväksyminen: kuvatkaappaus ohjaamosta näyttää aseikkunan vasemmalla, tutkan oikealla, kohde-/tapahtumaikkunat ylävasemmalla; molemmat moodit toimivat; testisarja 0 vikaa.

### Vaihe 7B: F-16:n 3D-ohjaamon ja HUDin visuaalinen hyväksyntä — TOTEUTETTU (30.11.2026)

Käyttäjän prioriteettimuutoksella HUD-työ aloitettiin ennen vaihe 4:n loppuunajoa. Vaihe 2:n lentomatriisi on keskeytetty 60/74 tehtävän jälkeen; palaa siihen HUD-vaiheen jälkeen.

- Tehty: F-16 käynnistyy uudelleenrakennetulla 3D-ohjaamolla (`--cockpit=3d`); `cockpit_instruments.gd`:n radar-scope-jäsentämisvirhe korjattu.
- Tehty: 3D-ohjaamon vasen MFD näyttää tutkan, oikea navigoinnin ja aselista on alemmalla sivukonsolilla. Sivunäytöt siirrettiin `x = ±4.2` -paikoille ja niiden kehykset säädettiin niin, etteivät ne peitä keskimmäistä ADI:a.
- Tehty: cockpit-framebufferin HUD-tekstit skaalataan 20 % suuremmiksi; tavallisen ruutuhudin skaala ei muutu.
- Todennettu ikkunallisessa F-16-lennossa `--cockpit=3d --cam=1`: 16:9 1600×900 ja 21:9 2560×1080; kaappaukset `tmp/f16_cockpit_step2_16x9.png` ja `tmp/f16_cockpit_step2_ultrawide.png`. Molemmissa HUD, mittarit ja aselista ovat näkyvissä, kehykset eivät leikkaa toisiinsa eikä tutka kahdennu.
- Testit läpäisty: `hud_layout_test`, `f16_3d_cockpit_test`, `cockpit_windows_test`, `hud_attachment_test` ja `camera_view_test`; `Aja_Testit.ps1 -Taydet 1`: 0 vikaa, yksi täysi MISN-1A `success`.
- Käynnistys: `Kaynnista_Flat.bat --auto=flight --cockpit=3d --cam=1`; `C` vaihtaa kameratilaa. `--cockpit=3d` valitsee ohjaamon mutta ei yksin muuta oletuskameraa.
- Rajaus: hyväksytty tavallisella ikkunallisella näytöllä; oikean VR-headsetin visuaalista hyväksyntää ei tehty.

## 6. Työskentelysäännöt

- Ei koodimuutosta ilman commitia sitä ennen ja testiajoa sen jälkeen.
- Laskeutumis- ja autopilottikoodiin vain pieniä, yksi kerrallaan todennettuja muutoksia.
- "Valmis" tarkoittaa: komento, päivämäärä ja tulos kirjattuna. Yksi onnistunut ajo ei riitä.
- Vain yksi istunto muokkaa `game/`-kansiota kerrallaan.
- Älä käytä `Stop-Process -Name Godot*`. Aja testit omalla nimellä kopioidulla moottorilla ja lopeta vain oma PID.
- Älä käytä Godotin `--quit`-lippua pääscenen ajoissa. `--shot` ei toimi `--headless`-tilassa.
- Suodata lokeista glTF/mesh-ERROR-rivit; ne ovat mallien latausvaroituksia.
- Alkuperäistä tekstiä tai dataa ei commitoida eikä paketoida.
- Mittarien osakuvat (`shots/instruments/`) renderöidään skriptillä `game/tools/render_cockpit_parts.gd` (ikkunallinen Godot, ei `--headless`).

## 7. Komennot

```powershell
$eng = "$env:TEMP\scr_engine_sc.exe"
Copy-Item "C:\AI_Projektit\strike commander\tools\godot\Godot_v4.7.2-stable_win64.exe" $eng

# Koko testisarja (32 yksikkötestiä + approach + 1 täysi MISN-1A)
& "C:\AI_Projektit\strike commander\Aja_Testit.ps1" -Taydet 1 -Data "C:/AI_Projektit/SC-REFORGED"

# Yksikkötesti (vaihda testin nimi)
& $eng --headless --path "C:/AI_Projektit/strike commander/game" --script res://tests/cockpit_test.gd

# Pelkkä loppulähestyminen (noin 10 s)
& $eng --headless --path "C:/AI_Projektit/strike commander/game" --auto=flight --mission=MISSIONS/MISN-1A.IFF --approach --fast --status=5 --ap_debug --timeout=150 --dir="C:/AI_Projektit/SC-REFORGED"

# Täysi MISN-1A (exit 0 = onnistui, 3 = epäonnistui, 4 = aikakatkaisu)
& $eng --headless --path "C:/AI_Projektit/strike commander/game" --auto=flight --mission=MISSIONS/MISN-1A.IFF --autopilot --fast --status=30 --ap_debug --timeout=540 --dir="C:/AI_Projektit/SC-REFORGED"

# Mittarien osakuvat (IKKUNALLINEN)
& "C:\AI_Projektit\strike commander\tools\godot\Godot_v4.7.2-stable_win64.exe" --path "C:/AI_Projektit/strike commander/game" --script res://tools/render_cockpit_parts.gd

# Kampanja ilman käyttäjää (flat/headless)
& $eng --headless --path "C:/AI_Projektit/strike commander/game" --auto=campaign --campaign_auto --autopilot --fast --status=300 --timeout=7200 --dir="C:/AI_Projektit/SC-REFORGED"
```

## 8. Tilanne ennen uudelleenkäynnistystä (24.11. ilta)

**Mitä oltiin tekemässä:** vaihetta 4 — kampanjan ajamista loppuun headlessissä ilman käyttäjän klikkauksia, sekä MISN-1C:n saattavan C-130:n ongelman selvitystä. VR-työ siirrettiin käyttäjän pyynnöstä myöhempään.

**Toimii:**
- MISN-1A: 5/5 + 1/1 `success`, laskeutuu, runko 100 %.
- MISN-1B: 3/3 `success` CCIP-pudotuspisteen takaisinlaskennan jälkeen; lippu 1 asettuu.
- 77 tehtävää latautuu (`all_missions_test failures=0`); 77 määritystä `docs/tehtavat/`:ssa.
- 32 yksikkötestiä, `approach`, MISN-1A-lento: 0 vikaa (yksi `shader_test`-JUMI johtui rinnakkaisesta kampanja-ajosta; yksin ajettuna `failures=0`).
- `--campaign_auto` ohittaa ruudut ja lennot automaattisesti; eteni vaiheista 0→1→2 ja toisessa ajossa vaiheeseen 4 / ruutuun 6. Jokaisen lennon 180 s watchdog pakottaa tuloksen, jos autopilot jumittuu.
- `economy_test`: katalogi → varasto → valittu ase lastuu koneeseen.
- Review-korjaus: pommin seurantaikkuna käyttää oikeaa `Bomb.predict_impact(pos, vel, drag, terrain)` -kutsua.

**Ei toimi / auki:**
- **Koko kampanjaa ei ehditty ajaa loppuun** ennen boottia; taustaprosessit pysäytettiin hallitusti.
- **MISN-1C ei läpäise:** C-130:n lippu 3 ei asetu, koska sen laskeutumistoiminto SPOT 5:lle ei valmistu meidän ajossa. Alkuperäinen skripti kyllä vaatii laskeutumisen (`a2 05`), joten vaatimusta ei pidä poistaa.
- MISN-1C:n jälkeiset tehtävät ovat lentämättä; autopilotin kykyrajoite on dokumentoitu baselineen.
- F16DES-lisenssi on ratkaistu (arkistoitu, ei jaeta); demopaketti ja README:n vanhat M1-merkinnät ovat julkaisuvaiheen auki olevia asioita.
- VR-testaus simulaattorilla on tehty, mutta oikeaa headsetiä ei ole testattu; VR-työ on nyt jäädytetty.

**Seuraavat askeleet bootin jälkeen:**
1. Commitoi 12 commitoimatonta riviä (tai tarkista diff ensin).
2. Käynnistä kampanja uudelleen: komento yllä, loki `tmp/campaign_full2.out` korvaa vanhan — tarkista `CAMPAIGN COMPLETE` ja `game_over`.
3. Selvitä MISN-1C:n C-130:n laskeutumistoiminto (`vm_action_done`, op `0xa2`, SPOT 5, taxi).
4. Päivitä `docs/tehtavat/` "lennetty"-sarake kampanjalionnistumisilla.
5. VR hommat erikseen myöhemmin.

## 9. Jatkotarkistus 30.11.2026

Työpuun sisältöauditointi on kesken: 54 seurattua tiedostoa on muutettu (51 muokattua, 3 poistettua), lisäksi Gitin ulkopuolella näkyy 150 uutta tiedostoa; staged-muutoksia ei ole. `git diff --check` ilmoitti edelleen kolmesta lopusta välilyönnistä tiedostossa `game/scripts/ui/base_screen.gd` (rivit 207, 213 ja 229). Turvallista lähtötilan commit-rajausta ei ole vielä vahvistettu, joten lähdekoodia ei ole muutettu eikä commitia tehty.

`Aja_Testit.ps1 -Taydet 0` pysäytettiin 600 sekunnin aikakatkaisussa ennen testijoukon ja loppulähestymisen valmistumista. Tulosteessa 12 testiä oli `OK` ja `conversation_test` epäonnistui: lokissa on yksi puuttuva puheviite (`2ai437`), mutta ei GDScript-virheitä. `waypoint_approach_test`-lokit jäivät tyhjiksi, joten testin lopputulosta ei tunneta. Tämä ei ole puhdas baseline-ajo eikä MISN-1C:n lentotulos.

Lokit kopioitiin ajon jälkeen kansioon `tmp/testit_capture_misn1c_timeout_20261130/`. Kiinteän polun vanhoja lokeja ei arkistoitu ennen ajoa, joten kopio sisältää sekaisin vanhoja ja osittaisen ajon tiedostoja, eikä mahdollisesti ylikirjoitettuja aiempia tuloksia voi palauttaa siitä. Seuraavaa `Aja_Testit.ps1`-ajoa ennen on tunnistettava ja arkistoitava sen käyttämät kiinteät lokit asianmukaisesti.
