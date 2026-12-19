# Uusi F-16-ohjaamo — kuvapohjainen ja kokonaan uusi 3D

Toteutettu 25.11.2026. Tavoite: korvata kökkö flat-ohjaamo paremmalla F-16-paneelilla,
jossa mittarit ovat oikeissa paikoissa ja pohjana on oikea ohjaamokuva.

## Mitä tehtiin

1. **Alkuperäisen pelin 3D-ohjaamon leivonta:** `game/tools/render_f16_pit.gd`
   lukee pelaajan `OBJECTS/F16PITXP.IFF`:n ja renderöi sen silmäpisteestä
   (0, 3, 0) PNG:hen `shots/f16_pit_baked.png` (1600×900). Kuva on paikallinen
   referenssi; peli ei käytä sitä.
2. **Taustakuva:** korkearesoluutioinen F-16A -etupaneelikuva (1280×857,
   CC BY 2.0, Valder137) kopioitu `game/textures/f16_cockpit_bg.jpg`.
   Krediitti `docs/CREDITS.md`:ssa. Aiempi 360×342 PD-kuva jäi vain vertailuksi.
3. **Mittarit oikeille paikoille:** `tools/make_f16_cockpit.py` sijoittaa
   `shots/instruments/`-leikkaukset (jotka on renderöity alkuperäisestä
   pelidataista `tools/render_cockpit_parts.gd`:llä) taustakuvaan:
   HUD ylös, taiteilijahorizontti keskelle, nopeus vasemmalle, korkeus
   oikealle, aseet vasempaan MFD:hen, tutka oikeaan MFD:hen ja COMM alas.
4. **Lopputulos:** `shots/f16_cockpit_v2.png` (1600×900). Kuvan voi avata
   vertailuksi; se on selvästi parempi lähtökohta kuin aiempi yksinkertainen
   flat-näkymä.

Komennot:

```powershell
python tools\make_f16_cockpit.py
# Godot (ikkunallinen):
& tools\godot\Godot_v4.7.2-stable_win64.exe --path game --script res://tools/render_f16_pit.gd
```

## Lisenssit

- Taustakuva: US Air Force / Wikimedia Commons, **public domain**. Krediitti
  ja lähde `docs/CREDITS.md`:ssa.
- Mittarit: johdettu pelaajan omasta asennuksesta, eivät tallennu projektiin.
- Yhdistelmäkuva on siksi vain paikallinen (`shots/` on gitignored) eikä
  kuulu jaettavaan demoon.

## Pelin integraatio 25.11.

Uusi ohjaamo on nyt valittavissa komennolla `--cockpit=photo` (muu arvo tai
puuttuva lippu = alkuperäinen 3D-ohjaamo). `main.gd` välittää asetuksen
`FlightScene.cockpit_style`:lle; `flight_scene.gd` lisää F-16:lle public domain
-kuvatason ja piilottaa alkuperäisen 3D-pit-mallin.

**Kuvapohjainen 3D-malli:** `game/scripts/game/f16_photo_cockpit.gd` rakentaa
public domain -kuvasta viisi paneelia: koko näkymän peittävä etutaso sekä
kulmikkaat vasen/oikea sivukonsoli, jotka antavat parallaksia kun päätä
käännetään. Etutaso piirtyy ennen live-mittareita, joten mittarit pysyvät
oikeissa kohdissa. Tämä on nyt "erillinen 3D-malli" kuvien pohjalta.

**Valinta:** komentorivillipun `--cockpit=photo` lisäksi asetuksissa on
`video/cockpit_style` (0 = alkuperäinen 3D, 1 = F-16-kuvaohjaamo), ja
`settings_menu.gd`:n Graphics-välilehdessä on "Cockpit" -valinta.

**Live-mittarit kuvatasolla:** `cockpit_instruments.gd`:ssä on nyt `photo_style`,
joka projektoi alkuperäiset `LAYOUT`-avaimet (FORM:CKPT / libRealSpace)
kuvatason koordinaatteihin. Mittarit, tekstit, tutka-blipat ja
taiteilijahorizontti ovat edelleen eläviä 3D-elementtejä; niiden koko ja sijainti
sovitetaan valokuvaan `PHOTO`-taulukon avulla. `flight_scene.gd` asettaa kuvatason
sisältämään koko näkymän (82×46.2, z = −33) ja piirtää sen ennen mittareita
(`render_priority = -10`).

Pelinsisäinen todiste: `shots/f16_cockpit_priority.png` (1600×900). Yläosa on
nyt puhdas tumma paneeli — valkoinen pyörre oli maailman pilviä, jotka
piirtyivät ohjaamon tasojen päälle. Korjaus: ohjaamon tasoille annettiin
render-priority 100–120 ja live-mittareille 200 (`f16_photo_cockpit.gd`,
`cockpit_instruments.gd`). Mittarit lasketaan `PHOTO_GAIN`-kertoimilla suoraan
alkuperäisistä `LAYOUT`-koordinaateista. Kertoimien lähde on nyt mitattu
`tools/derive_photo_gain.py`:llä suoraan `OBJECTS/F16-CKPT.IFF`:n
`FORM:INST/FORM:ALTI` ja `FORM:AIRS` -quadeista (320×200: ALTI 177,180;
AIRS 142.5,180; mitattu sivusuunta-asteikka −0.11719), ei enää pelkistä
silmämääräisistä luvuista.
Vanhemmat
vaiheet: `f16_cockpit_ingame.png` (kuva ilman mittareita),
`f16_cockpit_ingame_final.png` (paikallinen yhdistelmäkuva). Ajettu:

```powershell
& tools\godot\Godot_v4.7.2-stable_win64.exe --path game --auto=flight `
  --mission=MISSIONS/MISN-1A.IFF --cam=1 --cockpit=photo `
  --no_enemies --god --dir="C:/AI_Projektit/SC-REFORGED" `
  --frames=600 --shot="shots/f16_cockpit_shell_final.png"
```

Kuvassa näkyy koko ohjaamo: HUD, nopeus/korkeus, taiteilijahorizontti,
aseikkuna vasemmalla ja tutka oikealla. Regressiot: `Aja_Testit.ps1 -Taydet 0`
→ 32 yksikkötestiä OK, 0 vikaa.

**Huomio jakelusta:** `game/textures/f16_cockpit_bg.jpg` on public domain
-kuva ja voidaan jakaa. Mittarit luetaan edelleen pelaajan omasta asennuksesta
ajonaikaisesti, joten mitään alkuperäisestä pelistä johdettua ei paketoida.
Paikallinen yhdistelmäkuva `shots/f16_cockpit_v2.png` on vain kehitysreferenssi.

### Photo-ohjaamo: fyysisesti upotetut mittarit 18.12.2026

Aiemmin kuvapohjainen paneeli piirrettiin yhtenä kuvana ja live-mittarit lätkäistiin
sen PÄÄLLE. Nyt paneelissa on aidot läpinäkyvät reiät ja mittarit ovat rei'ityksen
TAKANA, jolloin ne näyttävät fyysisesti upotetuilta kojelaudasta:

- `tools/gen_f16_panel.py` tuottaa RGBA-paneelin (1600×900), jossa on täsmälleen
  `cockpit_instruments.gd`:n `PHOTO`-rectien kokoiset läpinäkyvät aukot ja niiden
  ympärillä opaakit kehysreunukset.
- `cockpit_instruments.gd`: photo-tilassa mittaritasot sijoitetaan
  `PHOTO_RECESS_DEPTH` (0,8) yksikköä paneelin taakse ja piirtoprioriteetilla 60
  (paneeli 100), joten ne näkyvät vain reikien läpi. Sijainti ja koko
  kompensoidaan syvyyssuhteen mukaan, jotta mittari täyttää aukkonsa tarkasti
  katselupisteestä katsottuna (projektio kutistaisi muuten kohti ruudun keskustaa).
- Jokainen moduuli säilyttää framebufferinsa kuvasuhteen (mittarit/MFD/tutka 1:1,
  ICP 3.2:1, ANN 4:1) - aiemmin esim. 512×512-MFD venytettiin 18×14,7:ään.
- HUD-lasi saa photo-tilassa prioriteetin 110, joten se piirtyy paneelin päälle
  (aiemmin HUD katosi paneelin taakse kokonaan).
- Photo-tilassa instrumenttieditori ei sovella `user://settings.cfg`:hen
  tallennettua vapaata asettelua - reiät määrittelevät paikat.

Visuaaliset varmistukset: `tmp/3d_ohjaamo/ohjaamo_kuva_v7.png` (photo).

## Kokonaan uusi 3D-ohjaamo (`--cockpit=3d`) — visuaalisesti varmennettu 30.11.2026

`game/scripts/game/f16_3d_cockpit.gd` rakentaa F-16-ohjaamon puhtaasta
3D-geometriasta ilman arkistoverkkoa. Silmäpiste on origo ja lentokoneen eteen
on paikallinen `−Z`. Rakenne: etupaneeli, suojakilpi, sivukonsolit, lattia,
kuomun kaari, ohjauspari ja polvitaulut. Alkuperäinen `F16PITXP.IFF`
piilotetaan tässä tilassa (`rig.cockpit_model = null`).

**Elävät instrumentit** renderöidään viiteen `SubViewport`-pohjaiseen näyttöön:

| Näyttö | Sisältö |
|--------|---------|
| MFD vasen | 20 km:n ilmatutka ja kontaktit |
| MFD oikea | navigointi (`NAV / STEER`), suunta ja waypoint-tiedot |
| ADI | taivaan/maan pallo, pitch-ladder ja kiinteä lentokonesymboli |
| Alempi vasen sivukonsoli | `STORES / ARMAMENT` -lista ja jäljellä olevat määrät |
| HUD | `hud.gd` framebufferissa, lentokoneeseen kiinnitettynä; cockpit-fonttia kasvatetaan 20 % |

Kriittinen yksityiskohta: suurilla maailmakoordinaateilla (~40 000 yksikköä)
tavallinen syvyystesti leikkasi kvadit osittain pois. Kaikki mittarikvadit
käyttävät siksi `no_depth_test = true` ja `render_priority = 50`, ja alapuolen
peittävä `lower_mask` prioriteettia 5 — se piilottaa maailman, mutta mittarit
piirtyvät sen päälle. MFD:t ovat vaakasuunnassa kohdissa `x = ±4.2`; 4.4
yksikön kehykset pysyvät etupaneelin sisällä ja jättävät ADI-kehyksen vapaaksi.

**Valinta:** `--cockpit=3d` tai `video/cockpit_style = 2`
("F-16 3D rebuild" Graphics-välilehdessä). Oletus on edelleen alkuperäinen
3D-pit (`0`).

Suora ikkunallinen F-16-lento istuinnäkymästä:

```powershell
.\Kaynnista_Flat.bat --auto=flight --cockpit=3d --cam=1 --dir="C:/AI_Projektit/SC-REFORGED"
```

`--cam=1` valitsee istuinnäkymän; `C` vaihtaa kameratilaa. `--cockpit=3d`
valitsee ohjaamon mutta ei yksin vaihda takaa-ajokameraa. Ohjaamo tarkistettiin
ikkunassa 16:9 (1600×900) ja 21:9 (2560×1080); kaappaukset ovat
`tmp/f16_cockpit_step2_16x9.png` ja `tmp/f16_cockpit_step2_ultrawide.png`.
Molemmissa näytöt pysyvät erillään ja HUDin lukemat näkyvät.

Regressiot: `f16_3d_cockpit_test`, `hud_layout_test`, `cockpit_windows_test`
ja `hud_attachment_test` läpäisevät. `Aja_Testit.ps1 -Taydet 1` päättyi ilman
testivirheitä; hyväksymislento MISN-1A `result=success`.

### 3D-ohjaamon laajennus 18.12.2026

`f16_3d_cockpit.gd`:hen lisättiin DOS-version mukaiset moduulit, jotta 3D-näkymä
vastaa alkuperäistä F-16-ohjaamoa:

| Moduuli | Paikka | Sisältö |
|---------|--------|---------|
| `ALT` | alapaneeli oikea | analoginen korkeusmittari (0–50 000 ft, neula) |
| `KTS` | alapaneeli vasen | analoginen nopeusmittari (0–800 kt, neula) |
| `ICP` | oikea alakonsoli | COM/NAV/WPN/SYS -sivut, waypoint-etäisyys ja -suunta, radioteksti, wingman-valikko ja numeronäppäimistö |
| `ANN` | HUD:n yläpuoli | varoituspaneeli: MASTER CAUTION, FIRE, ENGINE, HYDRAULICS, MISSILE |

Lisäksi `AnalogDial`-kellotaulun geometria korjattiin: asteikko kiertyy nyt
ala-vasemmalta (135°) huipun kautta ala-oikealle (405°), jolloin aukko on
alhaalla kuten oikeassa mittarissa, ja kello mahtuu omaan viewporttiinsa.
`CLEAN_VIEW_INSTRUMENTS` sisältää kaikki uudet mittarit, joten ne pysyvät
näkyvissä myös clean seat -näkymässä. Testi (`f16_3d_cockpit_test`) tarkistaa
uudet solmut ja sen, että niillä on elävät framebufferit (9 SubViewportia).

## Manuaali referenssinä

Alkuperäisen pelin käyttöohje (sivut 32–39) on kirjattu omin sanoin tiedostoon
`docs/ORIGINAL_MANUAL_COCKPIT.md`. Sen perusteella meidän HUDissa on jo
nopeusnauha, korkeusnauha, suuntanauha, G-luvut, GEAR/FLAPS/BRAKE, aseet,
`IN RNG`, `R`, `C`, `D`, Mach, kaasu, FUEL/STALL ja PULL UP. Manuaalin mukaan
toteutettiin myös realistisen F-16-lennon kertoimet: työntövoima ×0,8 ja
siipivastus ×1,2 (`aircraft.gd`, `flight_scene.gd`). TWI/RAW-scope (`hud.gd`)
ja CCRP-palkit (`ccrp_overlay.gd`) on myös toteutettu.

## Mikä ei ole vielä tehty

- Kuvapohjainen 3D-kuori on yksinkertainen (etutaso + kaksi sivukonsolia);
  tarkempi mallinnus on vielä tekemättä. Uusi puhdas 3D-ohjaamo on nyt
  erillinen valinta (`--cockpit=3d`).
- Mittarien `PHOTO`-koordinaatit on kalibroitu CKPT-koordinaateista
  (`tools/derive_photo_gain.py`); hienosäätö kuvaan on vielä mahdollinen.

## Tarkistus

```
magick identify shots/f16_cockpit_v2.png  -> 1600x900
python tools/make_f16_cockpit.py          -> wrote f16_cockpit_bg.png and f16_cockpit_v2.png
```
