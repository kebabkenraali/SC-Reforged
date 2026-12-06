---
sessionId: session-261130-013929-f6or
---

# Tilanne ja vaatimukset

### Tavoite
Saada F-16:n uudelleenrakennettu 3D-ohjaamo (`--cockpit=3d`) luotettavasti näkyviin ja luettavaksi tavallisessa lentotilassa, todentaa se 16:9- ja ultrawide-näytöillä sekä päivittää ohjeet vastaamaan toimivaa asettelua.

### Mitä on jo tehty
- `game/scripts/game/f16_3d_cockpit.gd` rakentaa 3D-ohjaamon ja elävät ADI-, MFD-, ase- ja HUD-näkymät; `game/scripts/game/flight_scene.gd` liittää sen F-16:een.
- `game/scripts/main.gd` ja `game/scripts/ui/settings_menu.gd` tukevat alkuperäistä, valokuvapohjaista ja uudelleenrakennettua ohjaamoa. `Kaynnista_Flat.bat` pakottaa uudelleenrakennetun ohjaamon.
- `SUUNNITELMA.md` kertoo, että HUDin ALT/KTS-lukemat, tekstien reunukset, tutka/aselistan sijoittelu ja niihin liittyvät testit on jo toteutettu. `hud_layout_test`, `cockpit_windows_test` ja `f16_3d_cockpit_test` on merkitty läpäistyiksi.

### Mitä on kesken
- Automaattiset layout-testit eivät korvaa ikkunallista pelitestiä: 16:9- ja ultrawide-kuvien luettavuutta taivasta vasten ei ole vielä käsin hyväksytty.
- `docs/VIRTUAL_COCKPIT.md` ja `docs/F16_COCKPIT_REBUILD.md` kuvaavat osin vanhaa MFD-järjestystä. Uusin `f16_3d_cockpit.gd` ja `f16_3d_cockpit_test.gd` odottavat vasemmalle tutkaa, oikealle navigointia ja aselistaa alemmalle sivukonsolille.
- Ohjaamon valinta ja kameranäkymä ovat eri asioita: `Kaynnista_Flat.bat` valitsee 3D-ohjaamon, mutta kamera on oletuksena takaa-ajonäkymässä.

### Rajaus ja onnistumisehdot
- Tämä suunnitelma viimeistelee F-16:n uuden 3D-ohjaamon; arkisto- ja valokuvapohjainen ohjaamo säilyvät vaihtoehtoina. Muut konetyypit ja oikean VR-headsetin hyväksyntä eivät kuulu tähän osuuteen.
- Ohjaamo käynnistyy F-16-lennossa, mittarit ja HUD pysyvät luettavina 16:9- ja ultrawide-kuvasuhteilla, tutka ei näy kahdessa paikassa, eikä aseikkuna peitä HUDia.
- Testit ja vähintään yksi todellinen lentotila-ajo onnistuvat; dokumentaatio ja käynnistysohje vastaavat toteutusta.

# Tekninen suunnitelma

### Nykyinen rakenne
- `game/scripts/main.gd` lukee ohjaamotyylin asetuksista tai `--cockpit`-valitsimesta ja asettaa lentokameran `--cam`-arvosta. `game/scripts/game/camera_rig.gd` määrittelee kameratiloiksi takaa-ajonäkymän (`0`) ja ohjaamonäkymän (`1`); `C` vaihtaa näkymää.
- `game/scripts/game/flight_scene.gd` rakentaa F-16-ohjaamon ja välittää HUDin. `f16_3d_cockpit.gd` piirtää 3D-kuoren ja MFD:t; `hud.gd` vastaa HUDin lukemista ja reunuksista. Muut tyylit käyttävät `cockpit_instruments.gd`- ja `cockpit_windows.gd`-rakennetta.
- Nykyiset regressiot ovat `game/tests/f16_3d_cockpit_test.gd`, `hud_layout_test.gd`, `cockpit_windows_test.gd` ja `hud_attachment_test.gd`.

### Toteutuslinja
- Käytä nykyistä F-16:n 3D-rakennetta ja uusimman toteutuksen mukaista näyttöjärjestystä; älä tee uutta ohjaamoarkkitehtuuria tai muuta arkisto-/valokuvatilojen toimintaa.
- Aloita ikkunallisella lennolla, jonka kameraksi on pakotettu `--cam=1`. Jos kuvat osoittavat leikkautumista, huonoa kontrastia tai väärää sijoittelua, tee rajatut korjaukset HUD- ja 3D-ohjaamokerrokseen ja lisää vastaava regressio.
- Yhtenäistä dokumentit toteutuksen ja testien kanssa vasta, kun visuaalinen hyväksyntä on tehty.

### Riskit
- Työpuussa on paljon committoimattomia ja uusia tiedostoja, myös ohjaamon ja käynnistimien alueella. Muutoksia pitää rajata tarkasti, eikä nykyistä työtä saa ylikirjoittaa tai siivota laajasti.
- Vanhojen dokumenttien ja uuden 3D-ohjaamon asettelut eivät ole samat; asettelun lähteenä käytetään nykyistä koodia, viimeisintä `SUUNNITELMA.md`-merkintää ja niiden regressiotestejä.
- Headless-testit eivät näytä todellista kontrastia, ikkunan kuvasuhdetta tai HUDin luettavuutta pelimaailmaa vasten.

# Käyttö ja testaus

### Kokeile heti
PowerShellissä projektin juuressa käynnistä vapaa F-16-lento suoraan ohjaamonäkymään:
```powershell
.\Kaynnista_Flat.bat --auto=flight --cockpit=3d --cam=1
```
Jos pelidataa ei löydy automaattisesti, anna asennuspolku tai aseta `SC_GAME_DIR`:
```powershell
.\Kaynnista_Flat.bat --auto=flight --cockpit=3d --cam=1 --dir="C:/AI_Projektit/SC-REFORGED"
```
Jos peli on jo lennossa, paina `C`, kunnes näkymäksi vaihtuu ohjaamo. Tavallinen `Kaynnista_Flat.bat` näyttää muuten aluksi takaa-ajokameran, vaikka 3D-ohjaamo on valittuna.

### Hyväksyntä
- Ota ikkunallisesta lennosta vertailukuvat 16:9- ja ultrawide-kuvasuhteilla; tarkista ALT/KTS-lukemat, HUDin kontrasti, mittarien rajautuminen, tutkan yksittäinen sijainti ja aselistapaneelin sijainti.
- Aja kohdistetut ohjaamo- ja HUD-regressiot sekä projektin hyväksymisajo `Aja_Testit.ps1 -Taydet 1`; varmista myös, että F-16-lento käynnistyy ja kameranäkymä pysyy ohjaamossa.
- Päivitä kuvien ja testitulosten perusteella `docs/VIRTUAL_COCKPIT.md`, `docs/F16_COCKPIT_REBUILD.md` ja `SUUNNITELMA.md`.

# Delivery Steps

### ✓ Step 1: Todista 3D-ohjaamon käynnistys ja ota lähtökuvat
F-16:n 3D-ohjaamo näkyy käynnistetyssä ikkunallisessa lennossa ja siitä on vertailukuvat 16:9- sekä ultrawide-kuvasuhteilla.
- Käynnistä peli `Kaynnista_Flat.bat`-polusta `--auto=flight --cockpit=3d --cam=1` -valinnoilla.
- Käytä `SC_GAME_DIR`-asetusta tai anna `--dir`-polku, jos pelidata ei löydy automaattisesti.
- Tarkista, että `camera_rig.gd` näyttää ohjaamonäkymän ja `flight_scene.gd` on liittänyt F-16:n ohjaamon sekä live-instrumentit.
- Tallenna lähtökuvat `tmp/`-hakemistoon; kirjaa erikseen rajautuminen, kontrasti, HUD ja näyttöjen sijainti.

### ✓ Step 2: Korjaa kuvista todetut ohjaamon näkyvyysviat
F-16:n HUD, mittarit, tutka ja aselista ovat luettavia molemmilla kuvasuhteilla ilman päällekkäisiä tai väärin sijoittuneita näkymiä.
- Tee vain lähtökuvista perustellut muutokset `game/scripts/game/f16_3d_cockpit.gd`- ja `game/scripts/game/hud.gd`-tiedostoihin; muuta `cockpit_instruments.gd`- tai `cockpit_windows.gd`-tiedostoja vain, jos vika koskee niitä.
- Säilytä uusimman toteutuksen järjestys: tutka vasemmalla, navigointi oikealla ja aselista alemmalla sivukonsolilla.
- Lisää tai täydennä `f16_3d_cockpit_test.gd`- ja `hud_layout_test.gd`-regressioita jokaiselle löydetylle sijoittelu- tai rajautumisvirheelle.
- Toista molemmat ikkunalliset kuvasuhdetarkistukset korjausten jälkeen.

### ✓ Step 3: Varmista lentointegraatio ja yhtenäistä dokumentaatio
Ohjaamon valinta, kameranäkymä ja käyttöohjeet vastaavat testattua F-16-lentoa.
- Aja `hud_layout_test`, `f16_3d_cockpit_test`, `cockpit_windows_test` ja `hud_attachment_test` sekä hyväksymisajo `Aja_Testit.ps1 -Taydet 1`.
- Varmista pelissä, että `--cockpit=3d --cam=1` avaa F-16:n suoraan ohjaamosta ja `C` vaihtaa kameratilaa.
- Päivitä `docs/VIRTUAL_COCKPIT.md` ja `docs/F16_COCKPIT_REBUILD.md` vastaamaan testattua MFD-/aselista-asettelua sekä lisää lyhyt suora käynnistysesimerkki.
- Kirjaa tulokset ja jäljelle jäävät rajaukset `SUUNNITELMA.md`-tiedostoon; säilytä nykyiset työpuun muutokset koskemattomina.