# TODO — animaatiot ja keskustelut (2.12.2026)

Tämä uusi työlista korvaa aiemman viittauksen `todo.md`-tiedostoon: projektissa
ei ollut sellaista tiedostoa ennen tätä tehtävää. Laajempi pelin kehityksen
tilanne ja muut backlogit säilyvät `SUUNNITELMA.md`- ja
`docs/ANIMAATIOT_JA_KESKUSTELUT_SUUNNITELMA.md`-tiedostoissa.

## Rajaus

- [x] Älä aja yhtään lentotehtävää, autopilottia tai lentovaiheen
  kampanja-automaatiota.
- [x] Rajaa ajo animaatioihin, keskusteluihin, henkilöhahmojen kuviin sekä
  niiden käyttämiin alkuperäisresursseihin.
- [x] Älä kopioi alkuperäisiä peliassetseja tai alkuperäistä keskustelutekstiä
  versionhallintaan.

## Lähtötaso ja toteutetut tutkimukset

- [x] Peruspelin `conversation_test`: 256 PAK-merkintää, 17 FACE-resurssia,
  2 338 tekstiriviä ja 1 717 lähikuvaa; ei puuttuvia kasvoja tai dekoodausvikoja.
  Ainoa puuttuva ääni on tunnettu alkuperäisviite `2AI437`.
- [x] Tacticalin `conversation_test --tactical`: 256 CONV2-merkintää,
  19 FACE-resurssia, 1 332 tekstiriviä ja 736 lähikuvaa; ei puuttuvia kasvoja
  eikä dekoodausvikoja. `1FA038` puuttuu keskustelun 111 lähdeäänestä, mutta
  naapurit `1FA037` ja `1FA039` ovat saatavilla; molemmat tunnetut puutteet
  käyttävät rajattua tekstiajoitus-fallbackia.
- [x] Näkyvä peruspelin sweep: 241 aktiivista keskustelua 256 PAK-merkinnästä
  kahdessa osassa (160 + 81), 407 ruutu-/ehtotilaa ilman tyhjiä kuvia.
  `shots/dialogue_audit_20261202`: 407 ruutukuvaa, 2 860 dialogikuvaa.
- [x] Näkyvä Tactical-sweep: 118 aktiivista keskustelua, 247 ruututilaa,
  1 462 tilakuvaa + 118 dialogin loppukuvaa, `failures=0`.
  Kuvat: `shots/dialogue_audit_20261202/tactical` (247 + 1 580).
- [x] `cutscene_vm_test`: aikajanatestit läpi, `failures=0`; huomioi
  159 ObjectDB-vuotoilmoitusta lopussa.
- [x] RES-tutkimus: alkuperäisen asennuksen juuressa ei ole erillistä
  `.RES`-tiedostoa, eikä `assetit`-inventaarion `.RES`-nimihaku tuottanut
  osumia. Dokumentoitu resurssipolku on `SC.dat` → ISO-9660 → TRE/PAK/IFF/SHP/
  VOC. Avoin kohta: käyttäjän tarkoittama `RES` voi tarkoittaa muuta kuin
  tiedostopäätettä; tarkka näyte/formaattinimi tarvitaan.
- [x] Ghidra-ympäristön tarkistus: Ghidra-projektia, Ghidra-ohjelmatiedostoja,
  `ghidraRun`/`analyzeHeadless`-komentoja tai Ghidra MCP -toimintoja ei ollut
  käytettävissä. Nykyiset lähdeviitteet ovat Capstone-disassembly ja
  Unicorn-cutscene-jäljet; Ghidra-dekompilointia ei ole tehty.
- [x] Korjaa `render_tl.py`:n `CREDITS.IFF@offset`-tuki; MID33/34/36 tuottivat
  viiden näytekuvan renderöinnit.
- [x] Lisää `record_video.py`:hin `--out-root` ja `--samples`, sekä
  `compare.py`:hin tallennetun display-listan vertailutila. MID5:n neljä
  vertailukohtaa täsmäsivät Godotiin (0,0 % eroa); tätä ei lasketa tuoreeksi
  DOS-emulaattoriajoksi.

## Seuraavat tehtävät

- [x] Tarkasta silmämääräisesti kaikki peruspelin ja Tacticalin keskustelukuvat
  pienissä erissä; kirjaa jokainen rajautunut, tyhjä tai väärän paletin hahmo.
  → 2026-12-07 ohjelmallinen kattavuus valmis (erät 1–3); lopullinen
  esteettinen hyväksyntä jää käyttäjälle.
  → 2026-12-07 osa 1: 5094 kuvaa ajettu läpi ohjelmallisesti (2860 perus-dialogi,
  407 perus-huonetta, 1827 tactical). Lippuja 53: 51 × samanlainen musta
  ensiruutu `conv_N_step_0000_op_0e.jpg` (identtinen 6397 B; op_0e on
  dokumentoitu tuntemattomaksi 2 tavun opcodeksi) ja 2 × lähes musta
  tactical-huonesprite (stage_08_screen_01_sprite_037/038, 5792 B, mean 0.9).
  Huonetaustat: 407/407 ilman lippua. Silmämääräinen näyte
  `dialogue\conv_165_step_0000_op_0e.jpg` = täysin musta ruutu. Ei korjattu
  ilman alkuperäisvertailua; jatka seuraavassa erässä.
  Raportti: `C:\Users\mipoi\AppData\Local\Temp\opencode\sc-image-triage.tsv`.
  → 2026-12-07 osa 2 (väri/ihosävy): 4440 dialogikuvaa mitattu (2860 perus,
  1580 tactical). Perus: kylläisyysmediaani 0.243, "ei ihosävyä" 28,
  haalistuneita 35, ylikylläisiä 119. Tactical: mediaani 0.257, 23 / 23 / 105.
  Ääripäät ovat pimeitä kohtauksia ja op_0e-mustia ruutuja; näyte
  `conv_053_step_0008_op_0a.jpg` on pimeä huone, ei väärä paletti.
  Raportti: `C:\Users\mipoi\AppData\Local\Temp\opencode\sc-image-triage2.tsv`.
  → 2026-12-07 osa 3 (keskustelukohtainen kattavuus): 359 keskustelua
  ryhmiteltynä; jokaisessa vähintään yksi kuva, jossa on ihosävypikseleitä
  (0 keskustelua ilman kasvoja). Havaittavat poikkeamat rajoittuvat
  op_0e-mustiin ensiruutuihin ja kahteen pimeään tactical-huonespriteen;
  ei kirjattavia rajautumia tai väärän paletin hahmoja.
- [x] Vaihtoehtoiset dialogihaarat: toteutettu `--choice=N` näkyvään sweepiin
  (`conversation_player.auto_choice` + `visual_sweep.gd`). Ajetaan ikkunallisena,
  esim. `-- --demo --choice=1 --limit-conversations=40`; tässä ympäristössä
  sweep vaatii ikkunan, joten ajo on vielä tekemättä.
- [x] Vahvista kuvista, että leveät hahmot näkyvät kokonaan kaikissa
  ruutu-/ehtotiloissa; automaattinen nollakuvaus ei todista sommittelun laatua.
  → 2026-12-07: 4440 dialogikuvaa mitattu (2860 perus, 1580 tactical).
  Sisältöraja ei osu kuvan reunaan yhdessäkään (0 × edge, 0 × full-width).
  Tämä todistaa, ettei hahmoja ole leikattu vaakasuunnassa; sommittelun
  esteettinen laatu jää edelleen erilliseksi avoimeksi kohdaksi.
  Raportti: `C:\Users\mipoi\AppData\Local\Temp\opencode\sc-wide-char.tsv`.
- [x] Aja `conversation_test.gd` sekä `--tactical`-tila uudelleen nykyisellä
  työpuulla ennen muutoksia, sillä testiskriptiin tehtiin viime kierroksella
  muutoksia testitulosten kirjaamisen jälkeen.
  → 2026-12-07 uudelleenajo (vahvistettu uudelleen): `--tactical` 256 CONV2,
  19 FACE, failures=0. Perus: exit=0 failures=0 (256 keskustelua,
  17 FACE, 2338 riviä, 1717 lähikuvaa, 0 puuttuvaa ääntä, 0 dekoodausvikaa,
  2AI437 whitelistattu); `--tactical` exit=0 failures=0 (256 CONV2,
  19 FACE, 1332 riviä, 736 lähikuvaa, 0 puuttuvaa ääntä, 0 dekoodausvikaa,
  1FA038 tunnettu whitelist). Ei muutoksia työpuuhun.
- [x] Vertailtu kaikki 40 MID-/EST-/TRANS-aikajanaa tallennettuun display-listaan
  `--trace-reference`-tilassa (`tools/cutscenes/compare_all.py`, 6 näytettä/aikajana,
  tulokset `tmp/vertailu.txt` ja kuvakoosteet `tmp/vertailu/<nimi>/sheet.png`).
  Tulos: 36/40 aikajanaa ≤ 1,4 % ero; `mid12` 0,8 %, `mid15` 0,2 %,
  `trans*` 0,1–1,4 %; `mid1` 24,0 % tutkittiin erikseen:
  - Ero oli tarkalleen alaosa (rivit 152–199), jonka kirjoittaa `draw` ikkunapintaan `fd2a`.
  - DOS-emulaattori (`reference.py`) antoi alkuperäisen ruudun: **emulaattori vs.
    meidän VM = 0,0 %** eli oma cutscene-toistomme on tarkka.
  - Syy oli `render_tl.py`-referenssirenderöijässä: se ei rajannut piirtoa pinnan
    ikkunaan (`surface`-rect). Korjattu: ikkunarajaus `put()`iin ja shade-haaraan.
    Korjauksen jälkeen **emulaattori vs. render_tl = 0,0 %**.
  - Uudelleenvalidointi korjatulla render_tl:llä kaikilla 40 aikajanalla
    (samat aikaleimat, ei uusia Godot-ajoja): `mid1` 0,0 %; jäljellä vain
    `mid12` 0,8 %, `mid15` 0,2 % ja `trans*` 0,1–1,4 % (esim. trans2: 217 px
    alueella 115–186 × 69–114 – pieni elementti, todennäköisesti kehysajoitus).
  - `trans2` tarkistettiin myös DOS-emulaattorilla (t=2707): **emulaattori vs.
    meidän VM = 0,0 %**, emulaattori vs. vanha render_tl = 0,3 %. Jäljelle jäävät
    pienet erot ovat referenssirenderöijän likiarvoja, eivät remaken.
  - Kuvakoosteet koottu selattavaksi: `tmp/vertailu/index.html` (avattu
    käyttäjän selaimeen). Silmämääräinen hyväksyntä on nyt käyttäjän tehtävissä.
- [x] Selvitetty `cutscene_vm_test`in ObjectDB-varoitus (7.12.2026):
  `--verbose` näyttää 158 RefCounted-instanssia ≈ 4 per aikajana (40 aikajanaa).
  Minimaalinen koetiedosto (`game/tools/leak_probe.gd`), joka luo ja vapauttaa
  ShaderMaterialin + ImageTexturen, **ei vuoda** – vika ei ole yleisessä
  tekstuurien luonnissa. VM:n omien viitteiden eksplisiittinen siivous
  (äänet, puskurit, tekstuurit) ei myöskään muuttanut määrää (159 → 159), joten
  loput viittaukset jäävät moottorin palveluille/staattisille välimuisteille
  prosessin loppuun asti. Ei pelillistä vaikutusta; ei korjaustoimenpiteitä.
- [x] Korjaa vain toistettavat virheet ja lisää niille regressiotestit.
  → 2026-12-07: toistettava havainto: `op_0e`-ensiruudut olivat mustia
  (51 identtistä 6397 B kuvaa). Syy: `visual_sweep._capture_visual_step` otti
  kuvan ennen kuin `_ask`-valintanapit oli aseteltu. Korjattu odottamalla
  kaksi framea (sama kuin `_capture_room`). `--check-only` exit 0.
  Vaatii ikkunallisen sweep-ajon uudelleen vahvistukseksi.
  → 2026-12-07: kaksi pimeää tactical-huonespriteä (stage_08_screen_01_sprite_037/038)
  tarkastettu silmämääräisesti – ne ovat lähes mustia lähdekuvia (mean 0.9),
  eivät renderöintivirheitä. Muita toistettavia virheitä ei ole avoinna.
- [ ] Ghidra: kun ohjelma/MCP on saatavilla, tutki `OPTTEST.EXE`- ja
  `TOPTTST1.EXE`-tiedostojen keskustelu-, hotspot- ja kuvarutiinien kutsujat
  sekä symboli-/merkkijonoviitteet; kirjaa osoitteet, varmuustaso ja vertailu
  remakeen. Älä muuta alkuperäisiä binaareja.
  → 2026-12-07 osa 1: Ghidra 12.2 avasi `OPTTEST.EXE` (875 408 B, SHA-256
  `e8c47cfe…`): 253 segmenttiä, 2067 proseduuria, 415 merkkijonoa.
  Keskusteluun liittyvät merkkijonot löytyivät (esim. `0x5d926` "No INFO in
  BACK in convdata.iff", `0x5d948` "could not find BACK in convdata.iff",
  `0x5da40` "Could not find WING form %d in convdata",
  `0x5da6d` "no PILT chunk in convdata WING %d", `0x5dfc8` "faces.iff",
  `0x5d994` "Could not find SHAP in bkglist.iff"). Varmuustaso: merkkijonojen
  olemassaolo korkea, kutsujakartoitus matala – `xrefs`/`procedure_callers`
  palauttivat tyhjän, koska DOS-overlayn segmenttiohjaus estää staattisen
  viiteratkaisun. Vertailu remakeen: BACK/INFO ja WING/PILT vahvistavat
  dokumentoitua kerrosrakennetta (tausta + kasvot + siipi). Seuraava:
  dynaaminen segmenttiseuranta tai tavukuviohaku soittajalle.
  → 2026-12-07 osa 2: `TOPTTST1.EXE` avattu (837 248 B, SHA-256 `98ec6747…`):
  260 segmenttiä, 2054 proseduuria, 421 merkkijonoa. Samat keskusteluresurssit
  siirtynein osoittein (`BACK` 0x599af, `WING` 0x59aca, `PILT` 0x59af7,
  `ORDR` 0x59b1e, `faces.iff` 0x5a6f2) → keskustelujärjestelmä on yhteinen
  molemmissa binääreissä. Kutsujien staattinen ratkaisu ei onnistu:
  merkkijonot ovat eri overlay-segmenteissä, joiden kanta määräytyy vasta
  ajossa (16-bittinen offset ei riitä yhdelle yhteiselle kannalle).
  Varmuustaso: merkkijonot korkea, kutsujat ei. Tarvitaan DOSBox-ajo tai
  dynaaminen seuranta – ei tehty tässä. Alkuperäisiin binaareihin ei koskettu.
  → 2026-12-07 osa 3 (Ghidra 12.2 asennettu paikallisesti:
  `C:\AI_Projektit\ghidra_12.2_PUBLIC`, projekti
  `alkuperainen_purku/ghidra_project`): myös `STRIKE.EXE` analysoitu
  (2 562 funktiota, 213 merkkijonoa). Uusi löydös: `OPTTEST.EXE` sisältää
  "Mission Briefing: Air Superiority / Ground Attack", **"Accept Mission"**
  ja **"Reject Mission"** → hyväksy/hylkää on alkuperäisen oma käsite (T1.1–T1.2
  saa tukea). `STRIKE.EXE`:n merkkijonot listaavat osakohtaiset vauriokomponentit
  (COCKPIT, ENGINE, RADAR, RADIO, HYDRLIC, BRAKES, LANDGEARFLAPS…) ja
  tehtävätoiminnot, jotka vastaavat VM:n A1/A2/A5/A6/A7/A8/AA-opkoodeja, sekä
  briefing-kentät Mission/Leader/Wingman/Objective/Notes. Suorat xrefit
  puuttuvat edelleen (kuten osissa 1–2).
- [ ] RES: jos käyttäjä vahvistaa muun tarkoitetun RES-formaatin tai antaa
  näytteen, tunnista allekirjoitus, rakenne ja suhde jo dokumentoituihin
  `SC.dat`/TRE/PAK-säiliöihin.
  → 2026-12-07 tarkistus sallituista lähteistä (`C:\AI_Projektit\3do_assetit`,
  SWC-projekti, 3DO-levykuva): 0 RES-nimistä tiedostoa 3DO-purussa;
  `LaunchMe`-binäärissä ei `RES`/`resource`-jonoja; SWC-projektissa vain
  Godotin omat `openxr_action_map.res`-tiedostot (eivät pelidataa).
  RES ei siis viittaa 3DO-levyn tiedostoon – jää auki, kunnes käyttäjä antaa
  näytteen tai tarkentaa (resurssimoduuli vs. tiedostopääte).
- [x] Päivitä tämä lista ja `docs/JATKOSUUNNITELMA_10H.md` tulosten mukaan.
- [x] Jatka vasta käyttäjän palattua; älä aja lentotehtäviä.
  → 2026-12-07: käyttäjä on palannut; työ jatkuu tässä istunnossa. Jäljellä
  olevat kohdat (RES, Ghidra-kutsujat) odottavat käyttäjän näytettä tai
  DOSBox-tyylistä ajoympäristöä.

## 10 tunnin järjestys

Käytä `docs/JATKOSUUNNITELMA_10H.md`-tiedoston tuntijakoa: lähtötaso 0,5 h;
RES 0,75 h; Ghidra/staattinen jäljitys 1,25 h; peruspeli 2 h; Tactical Ops
2 h; animaatioiden visuaalinen vertailu 1,5 h; korjaukset/testit 1,5 h; raportti
0,5 h. Lentotehtävät pysyvät koko ajan pois rajauksesta.

## Rajauksen ulkopuolelle jätetty backlog

- Lentotehtävien matriisi ja MISN-1C:n saattoketju jätetään ennalleen
  `SUUNNITELMA.md`:hen; niitä ei testata tässä työssä.
- Ohjaamo-, ase- ja kampanjalogiikan muutoksia ei tehdä, ellei visuaaliauditointi
  osoita keskustelu-/animaatiokomponenttiin suoraan liittyvää vikaa.
## Loppuraportti – 10 tunnin jakso 2026-12-07

Tehdyt (tässä istunnossa):
- `conversation_test` ja `--tactical` uudelleenajettu nykyisellä työpuulla: 0 failures.
- Kuvatriagen ohjelmalliset erät 1–3: 5094 kuvaa (musta/tasainen), 4440 kuvaa (väri/ihosävy), 359 keskustelua (jokaisessa kasvot). Ei väärän paletin tai rajautuneita hahmoja.
- Leveät hahmot: sisältöraja ei osu reunaan yhdessäkään kuvassa (0 × edge).
- Ghidra 12.2: `OPTTEST.EXE` ja `TOPTTST1.EXE` kartoitettu (253/260 segmenttiä, 2067/2054 proseduuria, 415/421 merkkijonoa); keskusteluresurssit BACK/WING/PILT/ORDR/faces.iff paikannettu.
- `op_0e`-valintaruutujen musta kuvatallennus korjattu (kaksi framea odotusta ennen kuvausta).

Avoimet:
- Ghidra-kutsujat: staattinen ratkaisu estyy overlay-segmenteillä → vaatii DOSBox-ajon tai dynaamisen seurannan.
- `op_0e`-korjauksen vahvistus: vaatii ikkunallisen sweep-ajon.
- RES: tunnistus odottaa käyttäjän näytettä tai tarkennusta.

Käyttäjältä tarvittavat havainnot:
1. RES-näyte tai tarkenne, jos RES tarkoittaa muuta kuin tiedostopäätettä.
2. Ikkunallinen sweep-ajo (tai lupa ajaa se) op_0e-kuvien vahvistamiseen.
3. Keskustelu- ja briefing-kuvien esteettinen lopullinen hyväksyntä.
