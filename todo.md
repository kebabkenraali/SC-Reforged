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

- [ ] Tarkasta silmämääräisesti kaikki peruspelin ja Tacticalin keskustelukuvat
  pienissä erissä; kirjaa jokainen rajautunut, tyhjä tai väärän paletin hahmo.
- [ ] Tarkista vaihtoehtoiset dialogihaarat: nykyinen näkyvä sweep hyväksyy
  valintatilassa oletuksena ensimmäisen vaihtoehdon, joten kielteisiä tai muita
  vaihtoehtoisia polkuja ei ole vielä toistettu.
- [ ] Vahvista kuvista, että leveät hahmot näkyvät kokonaan kaikissa
  ruutu-/ehtotiloissa; automaattinen nollakuvaus ei todista sommittelun laatua.
- [ ] Aja `conversation_test.gd` sekä `--tactical`-tila uudelleen nykyisellä
  työpuulla ennen muutoksia, sillä testiskriptiin tehtiin viime kierroksella
  muutoksia testitulosten kirjaamisen jälkeen.
- [ ] Vertaa kaikki 40 MID-/EST-/TRANS-aikajanaa tallennettuun display-listaan
  `--trace-reference`-tilassa ja tarkasta yhteenvetokuvat; tämä on
  renderöintivertailu, ei tuore DOS-emulaattoriajo.
- [ ] Selvitä `cutscene_vm_test`in 159 ObjectDB-instanssin varoitus.
- [ ] Korjaa vain toistettavat virheet ja lisää niille regressiotestit.
- [ ] Ghidra: kun ohjelma/MCP on saatavilla, tutki `OPTTEST.EXE`- ja
  `TOPTTST1.EXE`-tiedostojen keskustelu-, hotspot- ja kuvarutiinien kutsujat
  sekä symboli-/merkkijonoviitteet; kirjaa osoitteet, varmuustaso ja vertailu
  remakeen. Älä muuta alkuperäisiä binaareja.
- [ ] RES: jos käyttäjä vahvistaa muun tarkoitetun RES-formaatin tai antaa
  näytteen, tunnista allekirjoitus, rakenne ja suhde jo dokumentoituihin
  `SC.dat`/TRE/PAK-säiliöihin.
- [ ] Päivitä tämä lista ja `docs/JATKOSUUNNITELMA_10H.md` tulosten mukaan.
- [ ] Jatka vasta käyttäjän palattua; älä aja lentotehtäviä.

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