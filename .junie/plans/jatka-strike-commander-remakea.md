---
sessionId: session-261126-164210-1ptr
---

# Requirements

### Tavoite
Jatkaa Strike Commander Reforgedin kesken olevaa Godot-remakea kohti pelattavaa koko kampanjaa ja mahdollisimman tarkkaa alkuperäisen pelin sisältö- ja toimintopariteettia.

### Laajuus ja hyväksymisperiaatteet
- Käsittele alkuperäisen asennuksen dataa vain pelaajan koneelta ajonaikaisesti. Älä kopioi alkuperäisiä kuvia, ääniä, tehtävätiedostoja tai muuta pelisisältöä lähdekoodiin tai jakeluun.
- Tavoittele alkuperäisiä GAMEFLOW- ja PROG-ehtoja, tehtävävirtaa, keskusteluja, ääniä, musiikkia, välianimaatioita ja tehtävien tuloksia. Älä pakota tehtäviä onnistuneiksi autopilotin tai kampanjatilan läpäisemiseksi.
- Säilytä moderni lentonäkymä ja nykyiset cockpit-vaihtoehdot; lennon renderöintiä tai mittareita ei rajata alkuperäiseen 320×200-resoluutioon. Alkuperäisten ruutujen ja kohtausten mittasuhteet säilyvät niissä, missä ne kuuluvat sisältöön.
- Painopiste on flat/headless-kehityksessä. VR:ään ei lisätä uusia ominaisuuksia tässä työssä.

### Rajauksen lähtötilanne
Uusimman sisältöpariteettiauditoinnin mukaan 77 pelattavaa tehtävätiedostoa latautuu ja 74 kampanjatehtävän ketju täyttää rakenteellisen testin. Kaikkien 74 autopilottiajoista 17 ei vielä tuota debrief-tulosta; tämä on lentologiikan kattavuusaukko, ei peruste ohittaa tehtävän omia ehtoja.

# Technical Design

### Nykyinen rakenne
Peli lukee alkuperäisasennuksen virtuaalisen tiedostojärjestelmän kautta. GAMEFLOW-tulkki ja `Campaign` hoitavat tukikohta- ja kampanjatilaa; PROG:n `MissionVM` kutsuu `FlightScene`-isäntärajapintaa, jonka kautta tehtävälogiikka vaikuttaa koneisiin ja maailmaan. Lennon `campaign_report()` kulkee takaisin `Campaign.apply_report()`-käsittelyyn ja ohjaa seuraavaa vaihetta. Tämä on nykyinen perusrakenne, jota jatketaan.

F-16:lle on jo alkuperäiseen dataan perustuva ohjaamo sekä valinnaiset kuva- ja uudelleenrakennetut 3D-ohjaamot. Vastaavasti 256 keskustelun puhetoisto ja useat välianimaatioiden aikajanat on jo testattu. Näitä ei rakenneta uudelleen. Uusin avoin sisältöaukko on Tactical Operationsin MID5:n alkuperäinen kesto-, panorointi- ja zoomitussekvenssi; kuvat ja paletit toimivat jo.

```mermaid
graph LR
  A[Player game install] --> B[SCData format readers]
  B --> C[Campaign GAMEFLOW]
  C --> D[Base UI conversations cutscenes]
  C --> E[MissionVM PROG]
  E --> F[FlightScene host]
  F --> G[Aircraft autopilot cockpit]
  G --> H[Campaign report]
  H --> C
```

### Arkkitehtuurivalinta
Valittu ratkaisu on korjata yhteistä lentototeutusta ja käyttää alkuperäisiä tehtäväskriptejä onnistumisen auktoriteettina. Säilytä `MissionVM`–`FlightScene`-rajapinta; älä lisää tehtäväkohtaisia ohituspolkuja tai laajaa autopilotin uudelleenkirjoitusta ilman alkuperäisestä toiminnasta saatua näyttöä.

### Tiedostot ja vastuut
- `game/scripts/game/mission_vm.gd`, `game/scripts/game/flight_scene.gd`, `game/scripts/game/aircraft.gd`: PROG-toiminnot, jaettu lentologiikka, autopilotti, ohjaamo ja lennon tulos.
- `game/scripts/game/campaign.gd`, `game/scripts/ui/base_screen.gd`: GAMEFLOW, raportista jatkuva kampanja sekä tukikohdan ja lentoonlähdön käyttöliittymä.
- `game/scripts/game/f16_photo_cockpit.gd`, `game/scripts/game/f16_3d_cockpit.gd`, `game/scripts/game/cockpit_instruments.gd`, `game/scripts/game/cockpit_windows.gd`: nykyiset modernit ohjaamotyylit ja mittarit.
- `tools/cutscenes/`, `game/scripts/formats/sc_midgame.gd`, `game/scripts/ui/cutscene_vm.gd`: alkuperäisen kohtauskäyttäytymisen jäljitys ja toisto. `game/data/cutscenes/` sisältää esityslistoja, ei alkuperäisiä kuvia tai ääniä.
- `Aja_Kaikki_Lennot.ps1`, `Aja_Testit.ps1`, `game/tests/mission_end_to_end_test.gd`, `game/tests/content_parity_test.gd`, `game/tests/cutscene_vm_test.gd`, `game/tests/f16_3d_cockpit_test.gd`: ajojen ja regressioiden todentaminen.
- `tools/make_demo.py`, `README.md`, `SUUNNITELMA.md`, `docs/CUTSCENE_VM.md`: nykytilan dokumentointi ja demo-jakelun kokoaminen.

### Riskit ja rajat
Työpuussa on jo runsaasti muokattuja ja uusia tiedostoja, joten toteutus on sovitettava olemassa olevaan työhön eikä oletettava vanhaa puhdasta lähtötilaa. Osa README:n ja suunnitelmadokumenttien tehtävä- ja kohtaustiedoista on vanhentunut. Lisäksi `mission_end_to_end_test.gd` todentaa tehtäväketjujen rakenteen, ei sitä että kaikki lennot suorittuvat autopilotilla.

# Testing

### Validointi
- Aja olemassa olevat Godot-yksikkötestit `Aja_Testit.ps1`:llä ennen ja jälkeen lentologiikan muutosten; sisällytä lähimpien muutettujen ominaisuuksien PROG-, kampanja- ja cockpit-regressiot.
- Aja kaikkien kampanjatehtävien täyslentojen matriisi oikealla alkuperäisasennuksella. Erota onnistuminen, keskeneräinen/epäonnistunut tehtävätulos, käynnistysvirhe ja debriefiin päätymätön `NO_RESULT`. Hyväksyminen perustuu odotettuun alkuperäiseen tehtäväehtoon ja siihen, ettei lento jää ilman lopputulosta — ei siihen, että kaikki tehtävät raportoivat `success`.
- Aja kampanjan automaattinen GAMEFLOW-läpimeno sekä Tactical Operationsin reitit ja varmista, että briefing, loadout, lento, debrief, tallennus ja seuraava vaihe säilyttävät tilan.
- Testaa ohjaamotyylit flat-ikkunassa tavallisella 16:9-resoluutiolla ja laajemmalla kuvasuhteella; mittarit eivät leikkaudu tai kutistu 320×200-pintaisiksi.
- Testaa Tactical MID5:n toisto ja säilytä keskustelujen, musiikin, äänen sekä leikkauskohtausten nykyiset pariteettitestit.
- Kokoa demo puhtaaseen jakeluhakemistoon ja tarkista, ettei siinä ole alkuperäisen pelin dataa ja että peli löytää tai pyytää pelaajan asennuskansion.

# Delivery Steps

### ✓ Step 1: Vakioi kaikkien tehtävien lentoraportointi
Yksi ajosarja tuottaa toistettavan, tehtäväkohtaisen lentotulosmatriisin käyttäjän valitsemasta alkuperäisasennuksesta.
- Päivitä `Aja_Kaikki_Lennot.ps1` käyttämään annettua `-Data`-polkua ja poista riippuvuus kovakoodatusta ulkoisesta tutkimushakemistosta.
- Tallenna kullekin tehtävälle prosessin poistumiskoodi, aikakatkaisu, löytynyt tehtävätulos ja debriefin puuttuminen erikseen.
- Säilytä tulosluokat `success`, `incomplete`, `failed` ja `NO_RESULT`, jotta lentologiikan viat erottuvat oikeista tehtävätuloksista.
- Varmista käsin valitulla tehtävällä, pienellä erällä ja koko 74 kampanjatehtävän ajolla, että raportointi vastaa lokeja.

###   Step 2: Korjaa yhteisen autopilotin lentopuutteet
Yhteinen lentologiikka tuottaa debriefin myös aiemmin jumiutuneille tehtäville rikkomatta alkuperäisiä tehtäväehtoja. Vaihe on käyttäjän 26.11.2026 prioriteettimuutoksella keskeytetty; jatka sitä Step 3:n jälkeen, sillä 60/74 tehtävän väliajo ei ole hyväksymisajo.
- Ryhmittele vakioidun raportin kaikki `NO_RESULT`-tehtävät reitti-, taistelu-, saattamis- ja paluukäyttäytymisen mukaan (lähtöauditoinnissa niitä oli 17).
- 26.11. väliajo: `tmp/step2_matrix_final.csv` sisältää 60/74 tehtävää (`success=7`, `incomplete=16`, `failed=22`, `NO_RESULT=15`; 4 autopilot/reitti, 11 landing). MISN-1A/1B onnistuivat tässä ajossa; muut 14 tehtävää jäivät ajamatta 3600 s istuntorajan vuoksi, joten tämä ei ole hyväksymisajo.
- 26.11. regressioajo nykyisellä lähdekoodilla: `MISN-1A` ja `MISN-1B` molemmat `success`, exit 0, `-Timeout 600`; raportti `tmp/step2_known_final2.csv`. Koko 74 tehtävän matriisi pitää ajaa uudelleen Step 3:n jälkeen.
- Korjaa todistettuja yhteisiä syitä `game/scripts/game/flight_scene.gd`:n reitti-, toiminto- ja laskeutumisautopilotissa sekä tarvittaessa `game/scripts/game/aircraft.gd`:n fysiikassa.
- Muuta `game/scripts/game/mission_vm.gd`:tä vain, jos alkuperäisen virtuaalikoneen toiminnasta saatu jälki osoittaa PROG-semanttiikan poikkeaman.
- Lisää regressiot edustaville korjatuille tapauksille; aja MISN-1A/MISN-1B:n tunnetut täyslennot ja koko tehtävämatriisi uudelleen. Älä merkitse tehtävää onnistuneeksi ohittamalla sen PROG-ehtoja.

### * Step 3: Sovita korkean resoluution ohjaamot lentotilaan
Alkuperäinen, kuva- ja 3D-ohjaamo toimivat moderneissa kuvasuhteissa ilman että lentonäkymä pakotetaan 320×200-resoluutioon.
- Käytä nykyisiä `f16_photo_cockpit.gd`, `f16_3d_cockpit.gd`, `cockpit_instruments.gd` ja `cockpit_windows.gd` -toteutuksia; paranna skaalausta ja sijoittelua vain kuvissa havaittujen leikkautumisten tai mittarivirheiden perusteella.
- Säilytä nykyiset cockpit-valinnat, HUD, tutka-, ase- ja tapahtumaikkunat sekä realistinen/arcade-käyttäytyminen.
- HUD-seuranta: korvaa ALT/KTS-viisarit luettavilla numeerisilla ALT- ja KTS-lukemilla ohjaamon ulkopuolisella HUD-alueella; nosta muuta HUD-sisältöä ylemmäs ja lisää musta ulkoreunus/ääriviiva taivasta vasten erottumiseksi.
- Siirrä tutkanäkymä tuulilasin yläpuoliselta lasipinnalta ohjaamon vasemmalla puolella olevaan pyöreään tutka-aukkoon; laske aselistaa alemmas.
- Lisää tai päivitä regressiot `cockpit_windows_test.gd`- ja `f16_3d_cockpit_test.gd`-testeihin, ja validoi flat-näkymän kuvakaappaukset tavallisella ja laajalla kuvasuhteella.
- Hyväksy kuvista: ALT/KTS ovat numeroina oikealla alueella, pää-HUD ei ole liian alhaalla, musta reunus säilyttää luettavuuden, aselista ei peitä muuta HUDia eikä tutka jää lasille tai kahteen paikkaan.

###   Step 4: Todennna kampanjan päästä päähän -jatkuminen
GAMEFLOW jatkuu tehtävälennon jälkeen oikeaan debriefiin, tallennukseen ja seuraavaan tukikohta- tai Tactical Operations -vaiheeseen.
- Aja `--auto=campaign --campaign_auto` koko base-kampanjan sekä Tactical Operationsin ketjujen läpi, kun lentomatriisin tulokset ovat luotettavia.
- Korjaa toistettavat tilansiirto-, haara-, loadout- tai jatkovaiheen viat `campaign.gd`:ssä ja tarvittaessa `base_screen.gd`:ssä.
- Tarkista raportin, wingman-valinnan, käytettyjen aseiden, kampanjan tulosten ja tallennuksen säilyminen ennen seuraavaan GAMEFLOW-vaiheeseen siirtymistä.
- Aja `mission_end_to_end_test.gd` rakenteellisen kattavuuden tarkistukseen, mutta käsittele sitä erillään todellisista kampanja- ja lentotesteistä.

###   Step 5: Täsmennä Tactical MID5:n alkuperäinen ajoitus
Tactical Operationsin MID5 käyttää alkuperäiseen dataan perustuvaa kohtausajoitusta nykyisen likimääräisen fallbackin sijaan, jos alkuperäinen sekvenssi saadaan jäljitettyä.
- Käytä `tools/cutscenes/`-jäljitysputkea `TOPTTST1.EXE`:n kuvanvaihtojen, kestojen, panoroinnin ja zoomauksen selvittämiseen.
- Kytke löydetty metadata `sc_midgame.gd`- ja `cutscene_vm.gd`-toistoon; kuvat, puhe ja musiikki luetaan edelleen pelaajan asennuksesta.
- Lisää `cutscene_vm_test.gd`- ja `content_parity_test.gd`-tarkistukset sekä varmista, että ratkaisematta jäävä ajoitus dokumentoidaan rehellisesti fallbackiksi eikä sitä väitetä 1:1:ksi.

###   Step 6: Päivitä dokumentaatio ja demo-jakelu
Projektin julkaisuohjeet kuvaavat todellista tehtävä- ja kohtaustilannetta, ja demo toimii ilman alkuperäisten pelitiedostojen pakkaamista.
- Yhdenmukaista `README.md`, `SUUNNITELMA.md` ja `docs/CUTSCENE_VM.md` uusimman auditoinnin kanssa; korjaa ristiriitaiset tehtävämäärät ja vanhentuneet avoimien opkoodien tai kohtauskattavuuden väitteet.
- Päivitä tarvittaessa `tools/make_demo.py` ja demon ohjeet vastaamaan nykyisiä käynnistimiä ja kampanjan toimintaa.
- Tarkista generoidusta paketista, ettei siellä ole `SC.dat`-, TRE-, PAK- tai muuta alkuperäissisältöä; varmista asennuskansion valinta ja ensimmäisen tehtävän demopolku.
- Aja lopuksi yksikkö- ja sisältöpariteettitestit sekä demon pakkaus- ja käynnistyssavuskenaario.