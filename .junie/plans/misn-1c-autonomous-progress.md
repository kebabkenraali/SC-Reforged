---
sessionId: session-261130-131620-16ju
---

# Vaatimukset

### Tavoite
Käytä enintään 10 tuntia projektin paikalliseen, todennettavaan edistämiseen. Ensisijainen tavoite on ratkaista MISN-1C:n virhe ja kuljetuskoneen tehtäväketju; headless-ajot ovat pääasiallinen testauskeino.

### Rajaus
- Aloita jo olemassa olevien muutosten diff-tarkastuksesta. Säilytä epäselvät muutokset koskemattomina; älä tee laajaa resetiä tai siivousta.
- Korjaa PROG-tuhoamisoperaation virhe ja selvitä MISN-1C:n `A2`-laskeutumisen valmistuminen poistumatta alkuperäisestä tehtävävaatimuksesta.
- Aja kohdennetut regressiot ja käytä jäljellä oleva aika laajempiin lentoihin/kampanjaan sekä näkyvään kuvalliseen todennukseen.
- Tallenna kuvakaappaukset, videot, lokit ja raportit paikallisesti. Ei verkkohakuja, latauksia, pushia, jakelua eikä alkuperäisen pelidatan lisäämistä versionhallintaan.
- VR-työ ja julkaisupaketin tekeminen eivät kuulu tähän 10 tunnin jaksoon.

### Hyväksymiskriteerit
- Epävarmoja nykyisiä muutoksia ei hukata; ennen uusia koodimuutoksia on turvallisesti rajattu paikallinen Git-lähtöpiste projektin omien työskentelysääntöjen mukaisesti.
- `vm_destroy()` käsittelee sekä lentokoneen että maakohteen ilman skriptivirhettä ja säilyttää tuhoamisen toiminnan.
- MISN-1C:n alkuperäinen laskeutumistoiminto, kuljetuskoneen maahan tulo ja rullaaminen säilyvät. Tavoite on kolme peräkkäistä täyttä `success`-lentoa, exit-koodi 0, pelaaja elossa eikä `SCRIPT ERROR`-rivejä.
- Headless-testien ja lentojen tulokset kirjataan uusina ajoina; vanhoja `tmp/all_flights/MISN-1C.*`-lokeja ei käsitellä nykyisen koodin todisteena.
- Näkyvästä testilennosta syntyy paikallinen kuvajono ja MP4, jos koneelta löytyy jo paikallinen `ffmpeg`; mitään tallennusohjelmaa tai riippuvuutta ei ladata verkosta.

# Tekninen suunnitelma

### Nykyinen toteutus ja löydökset
- `game/scripts/game/mission_vm.gd` reitittää PROG-opkoodit `0x94` ja `0x99` suoraan `flight_scene.gd::vm_destroy()`-metodiin.
- Nykyinen `flight_scene.gd::vm_destroy()` tarkistaa `damage()`-metodin, mutta asettaa sen jälkeen aina `god_mode`-arvon. `game/scripts/game/ground_object.gd` sisältää `damage()`-metodin mutta ei `god_mode`-ominaisuutta; `aircraft.gd` sisältää molemmat. Vanha MISN-1C-virheloki vastaa tätä tilannetta, mutta se on aiemmasta ajosta.
- Kuljetuskoneen `A2`-polku on `flight_scene.gd::vm_action()` → `aircraft.land_at` → `vm_action_done()`: SPOTin lähestyminen ja matalan korkeuden ehto, sitten `taxi_to`-rullaus, `vm_remove()` ja `A2`-toiminnon päättyminen. Tehtävän alkuperäistä `A2`-ehtoa tai lippua ei poisteta ongelman kiertämiseksi.
- `game/tests/prog_ops_test.gd` ja `mission_end_to_end_test.gd` ovat nykyisiä testimalleja; `Aja_Testit.ps1` rekisteröi ajettavat Godot-testit. `Aja_Kaikki_Lennot.ps1` tukee MISN-valintaa, debug-lokeja, jatkamista ja CSV-raporttia.
- `game/tools/real_playtest.gd` tallentaa näkyvästä lennosta PNG-kuvia viiden sekunnin välein, mutta on sidottu MISN-1A:han ja kirjoittaa `shots/playtest/`-kansioon. `tools/cutscenes/render_mp4.py` koodaa vain aikajanoista renderöidyt välianimaatiot, ei yleistä pelin kuvajonoa.
- Työpuussa on 54 muokattua seurattua tiedostoa ja 127 uutta tiedostoa; `git diff --check` ilmoitti välilyöntivirheistä `game/scripts/ui/base_screen.gd`:ssä. `SUUNNITELMA.md` ja `AI_INSTRUCTIONS.md` vaativat diffin tarkastusta, commitin ennen koodimuutoksia, pieniä autopilottimuutoksia ja paikallista testausta. Uutta commitia ei tehdä ennen kuin sen sisältö ja omistajuus on rajattu; mitään ei pushata.

### Päätökset ja toteutus
- Säilytä koko olemassa oleva työpuu: luokittele muutokset lähdekoodiin, dokumentaatioon, testeihin ja generoituihin/alkuperäispohjaisiin tiedostoihin. Älä käytä laajaa `reset`/poistosiivousta. Tee paikallinen lähtöpiste vain tarkastetusta ja turvallisesti rajatusta sisällöstä.
- Muuta `vm_destroy()`-logiikkaa niin, että `god_mode` poistetaan vain kohteelta, jolla kyseinen ominaisuus on, mutta `damage()` kutsutaan edelleen kaikille tukemille kohteille. Lisää regressiotesti lentokoneelle ja maakohteelle; säilytä `mission_vm.gd`-opkoodien toiminta.
- Jäljitä MISN-1C:n PROG- ja `A2`-tilaa `mission_vm.gd`:ssä, `flight_scene.gd`:ssä ja `aircraft.gd`:ssä. Lisää tarvittaessa tehtäväkohtainen testi tai debug-lokitus, joka erottaa lähestymisen, touchdown-/matalan korkeuden ehdon, rullauksen ja poistamisen. Korjaa vain todennettu syy.
- Tee näkyvän kuvakaappausajon tehtävä ja tulostuskansio valittaviksi `real_playtest.gd`:ssä. Lisää paikallinen kuvajonon MP4-koodaus jo asennetulla `ffmpeg`illä; tallenna vain `tmp/`-alueen paikalliseen todistekansioon. Jos enkooderia ei löydy, säilytä PNG-kuvat ja raportoi videon puuttumisen lataamatta mitään.

```mermaid
graph LR
  A[Visible Godot flight] --> B[real_playtest.gd]
  B --> C[Local PNG sequence]
  C --> D[Local ffmpeg]
  D --> E[Local MP4 evidence]
  F[Headless regression runs] --> G[Local logs and CSV]
```

### Riskit
- Työpuun laaja, osin käyttäjän omistama diff tekee sokkona commitoinnista tai siivoamisesta vaarallista; ensimmäinen vaihe on auditointi, ei muutosten korvaaminen.
- MISN-1C:n `A2`-valmistumisehto riippuu sekä lentokoneen sijainnista/korkeudesta että rullauksesta. Ehdon löysentäminen voi peittää reittiongelman ja rikkoa tehtävän alkuperäisen merkityksen.
- Headless-ajossa ei ole renderöijää: kuvat ja video vaativat erillisen näkyvän testiajon. Visuaalinen ajo tehdään vasta, kun headless-tulokset ovat vakaita.

# Testaus ja todisteet

### Headless-validointi
- Lisää `vm_destroy`-regressiotesti ja aja se yhdessä `prog_ops_test`- ja `content_parity_test`-testien kanssa; varmista, että maakohteen tuhoaminen ei yritä asettaa `god_mode`-ominaisuutta ja lentokoneen tuhoaminen säilyttää aiemman testikäyttäytymisen.
- Aja `mission_end_to_end_test` ja tehtävien lataustesti. Varmista, että MISN-1C:n PROG-ketjun reittipisteet, radiot, onnistumisehto ja laskeutuminen säilyvät.
- Aja MISN-1C erikseen `Aja_Kaikki_Lennot.ps1`-ajurilla, debug-lokit käytössä, kunnes saadaan kolme peräkkäistä onnistunutta täyttä lentoa tai 10 tunnin aikaraja estää sen. Kirjaa jokaisesta exit-koodi, debrief, C-130:n tila, pelaajan elossaolo ja virhelokien tulos.
- Aja MISN-1A ja MISN-1B kontrolliregressioina sekä `Aja_Testit.ps1`-testisarjan soveltuvat testit. Jatka 74 tehtävän matriisia tai kampanja-ajoa vain jäljellä olevan ajan puitteissa; erottele `success`, `incomplete`, `failed`, `NO_RESULT` ja aikakatkaisut.

### Näkyvä visuaalinen todennus
- Aja tehtävävalinnalla näkyvä `real_playtest.gd`-testi MISN-1C:lle vasta onnistuneen headless-ajon jälkeen.
- Tarkista aloitus-, reitti-/tavoite-, laskeutumis- ja debrief-kuvat sekä kuvajonon aikajärjestys; kokoa kuvat paikalliseksi MP4:ksi vain, jos paikallinen `ffmpeg` löytyy.
- Pidä kuvakaappaukset, videot ja lokit poissa lähdekoodin commitista ja jaetuista paketeista.

### Raportoitavat tulokset
Kirjaa uusiin paikallisiin raportteihin käytetyt komennot, ajomäärä ja tulokset. Älä muuta aiempia epäonnistumisrivejä onnistumisiksi; vertaa uutta MISN-1C-tulosta erikseen vanhoihin lokeihin.

# Delivery Steps

### * Step 1: Tarkasta työpuu ja rajaa turvallinen lähtöpiste
Työpuun nykyiset muutokset on luokiteltu ja tarkastettu paikallista jatkoa varten (arvio 1 h).
- Tarkasta seurattujen tiedostojen diff, uudet tiedostot, `.gitignore`-rajaukset ja `git diff --check`; selvitä erityisesti `flight_scene.gd`, testit, lokit, kuvakaappaukset ja alkuperäispohjaiset sisällöt.
- Säilytä kaikki epäselvät muutokset; älä tee resetiä tai poista tiedostoja vain siksi, että ne ovat uusia tai generoituja.
- Rajaa ja tee paikallinen checkpoint vain selvästi tunnistetusta, tarkastetusta sisällöstä ennen uutta koodimuutosta; älä pushaa mitään.

###   Step 2: Korjaa PROG-tuhoamisen kohdekohtainen ominaisuuskäsittely
`vm_destroy()` tuhoaa sekä lentokone- että maakohdeosat ilman virheellistä ominaisuusasetusta (arvio 1 h).
- Päivitä `game/scripts/game/flight_scene.gd::vm_destroy()` siten, ettei `god_mode`-arvoa aseteta `ground_object.gd`-kohteelle.
- Lisää `game/tests/vm_destroy_test.gd`, joka kattaa maakohteen ja lentokoneen tuhoamisen sekä toistuvan kutsun.
- Rekisteröi testi `Aja_Testit.ps1`:ssä ja varmista headless-ajossa myös `prog_ops_test.gd` sekä `content_parity_test.gd`.

###   Step 3: Jäljitä ja ratkaise MISN-1C:n C-130:n laskeutumisketju
MISN-1C:n alkuperäinen `A2`-laskeutumisehto ja C-130:n poistuminen valmistuvat toistettavasti ilman käsin tehtävää kiertoa (arvio 3 h).
- Jäljitä tehtävän `A2`-SPOTin suoritus `mission_vm.gd`:stä `flight_scene.gd::vm_action()`- ja `vm_action_done()`-polkuun sekä `aircraft.gd`:n `land_at`/`taxi_to`-liikkeeseen.
- Lisää tai täydennä MISN-1C-kohtainen testi/debug-tieto, joka erottaa lähestymisen, laskeutumisen, rullauksen ja `vm_remove()`-poistumisen.
- Korjaa vain ajolokeilla vahvistettu juurisyy; älä poista `A2`-vaatimusta tai muuta tehtävän onnistumislippua kiertotieksi.
- Hyväksy vaihe vasta kolmella peräkkäisellä täysajolla, joissa debrief on `success`, exit-koodi 0, pelaaja elossa eikä `SCRIPT ERROR`-rivejä.

###   Step 4: Aja headless-regressiot ja käytä jäljellä oleva aika kampanjaan
MISN-1C:n korjaus ja tärkeimmät aiemmat lentopolut on tarkistettu uusilla headless-tuloksilla (arvio 3,5 h).
- Aja `Aja_Testit.ps1` soveltuvalla täyden testisarjan valinnalla ja toista MISN-1A/MISN-1B kontrollilentoina.
- Aja dokumentoidun tehtäväjoukon lentoja `Aja_Kaikki_Lennot.ps1`-ajurilla jatkaen aiemmasta raportista, tai käytä vapautuva aika `--campaign_auto`-kampanja-ajoon; älä aja molempia yhtä aikaa.
- Rajaa rinnakkaisuus, käytä aikakatkaisua ja säilytä erilliset stdout/stderr- sekä CSV-tulokset. Raportoi `NO_RESULT` ja aikakatkaisut avoimina, älä tulkitse niitä onnistumisiksi.

###   Step 5: Tallenna paikalliset kuvakaappaukset ja lentovideo
Näkyvä MISN-1C-koelento tuottaa paikalliset kuvat sekä MP4-videon, jos paikallinen enkooderi on käytettävissä (arvio 1,5 h).
- Laajenna `game/tools/real_playtest.gd`:tä valitsemaan MISN-1C ja kirjoittamaan kuvat `tmp/`-alueen paikalliseen todistekansioon.
- Tallenna kuvat lennon keskeisistä vaiheista ja kokoa niiden PNG-jono MP4:ksi paikallisella `ffmpeg`illä; älä asenna tai lataa riippuvuuksia.
- Tarkista kuvien ja videon avattavuus sekä varmista, ettei paikallinen aineisto päädy commitiin, jakeluun tai internetiin.