# Keskustelu- ja animaatioauditoinnin tilanne — 2.12.2026

## Rajaus ja tila

Työ keskeytettiin käyttäjän pyynnöstä ja odottaa jatkoa. Tässä työssä ei
käynnistetty lentotehtäviä, autopilottia eikä kampanjan lentovaihetta. Seuraava
työ jatkuu keskusteluista, henkilökuvista ja cutscene-animaatioista.

## Keskustelut

- Peruspelin `conversation_test` tarkisti 256 PAK-merkintää, 2 338 tekstiriviä,
  1 717 lähikuvaa ja 17 kasvotunnistetta. Puuttuvia kasvoja, muita puuttuvia
  ääniä tai VOC-dekoodausvirheitä ei löytynyt; `2AI437` on tunnettu puuttuva
  alkuperäisviite.
- Näkyvän peruspelin sweepin ensimmäinen ajo päättyi 160 aktiivisen dialogin
  jälkeen. Jatkoajo ohitti nämä ja käsitteli loput 81 aktiivista keskustelua;
  yhdessä tulokset kattavat 241 aktiivista keskustelua 256 PAK-merkinnästä.
  Peruspelissä tallentui 407 ruutu-/ehtotilaa ilman tyhjiä ruutuja.
- Sweep hyväksyi valintatilassa ensimmäisen vaihtoehdon. Kielteisiä ja muita
  haarautuvia valintoja ei ole vielä toistettu, joten koko haarakattavuus puuttuu.
- Peruspelin kuvakansiossa `shots/dialogue_audit_20261202` on 407
  ruutukuvaa ja 2 860 dialogikuvaa. Kuvista ei ole vielä tehty täyttä
  manuaalista tarkastusta, joten yksittäisten hahmojen katkeamattomuutta ei
  kuitata pelkän automaattisen sweepin perusteella.
- Tactical Operationsin `conversation_test --tactical` tarkisti 256 CONV2.PAK
  -merkintää, 1 332 tekstiriviä, 736 lähikuvaa ja 19 kasvotunnistetta;
  puuttuvia kasvoja tai dekoodausvirheitä ei ollut. Näkyvä Tactical-sweep
  käsitteli 118 aktiivista keskustelua, 247 ruututilaa ja 1 462 tilakuvaa;
  tulos oli `visual_sweep failures=0`.
- `1FA038` puuttuu keskustelun 111 lähdeäänestä, vaikka viereiset `1FA037` ja
  `1FA039` löytyvät. Samoin peruspelin `2AI437` puuttuu alkuperäisdatasta.
  Molemmat ovat tarkasti rajatut lähdepuutteet ja käyttävät tekstiajoitusta;
  muut puuttuvat äänet tai dekoodausviat jäävät testeissä virheiksi.

## Cutscenet ja vertailu

- `cutscene_vm_test` läpäisi tallennettujen MID-, EST- ja TRANS-aikajanojen
  regressiotestit. Godot ilmoitti lopuksi 159 vapauttamatta jääneestä
  ObjectDB-instanssista; tämän omistajuus ei ole vielä selvitetty.
- `tools/cutscenes/render_tl.py` kaatui MID33:ssa, koska jäljitys viittasi
  IFF-tiedoston sisällä olevaan SHP-kehykseen (`CREDITS.IFF@876`). Lisätty
  `@offset`-käsittely korjasi MID33/34/36:n viiden näytekuvan renderöinnin.
- `tools/cutscenes/record_video.py` tukee nyt rajattua `--out-root`-kansiota ja
  alku-/keski-/loppupisteet kattavaa `--samples`-näytteistystä.
- `tools/cutscenes/compare.py --trace-reference` vertaa Godot-renderöintiä
  aiemmin tallennettuun display-listaan. MID5:n neljä vertailukohtaa olivat
  kaikki 0,0 % eriäviä pikseleitä. Tämä vertailu ei suorita alkuperäistä DOS-
  binääriä uudelleen; Ghidra/Unicorn-referenssivertailu on yhä tekemättä.
- MID33-, EST0- ja TRANS0-yhteenvetokuvista tarkistetut näytteet näyttivät
  näkyvät henkilöt, taustat ja kartan ehjinä. Kaikkia aikajanojen kuvia ei ole
  kuitenkaan tarkastettu käsin eikä koko aikajanajoukkoa verrattu pikselitasolla.

## RES- ja Ghidra-havainnot

- Erillistä `.RES`-tiedostoa ei löytynyt alkuperäisasennuksen juuressa eikä
  asset-inventaariosta. Projektin dokumentoitu resurssipolku on `SC.dat`-
  ISO-kuva ja sen TRE/PAK/IFF/SHP/VOC-sisällöt. Jos `RES` tarkoittaa jotain
  muuta kuin `.RES`-tiedostopäätettä, tarvitaan käyttäjältä tarkka nimi tai
  esimerkkitiedosto.
- Ghidra-projektia, `ghidraRun`-/`analyzeHeadless`-komentoja tai Ghidra MCP
  -toimintoja ei ollut saatavilla. Nykyiset dokumentoidut käänteismallinnukset
  käyttävät Capstone-disassemblyä ja Unicorn-jälkiä. Ghidra-dekompilointia ei
  väitetä tehdyksi; alkuperäisiä binäärejä ei muutettu.

## Muutetut komponentit ja jatko

- `game/scripts/ui/conversation_player.gd`: valinnainen `visual_step_presented`
  -signaali, jota visuaaliauditointi käyttää näyttötilojen tallentamiseen.
- `game/tests/visual_sweep.gd`: huoneiden/stage-ehtojen ja kaikkien aktiivisten
  dialogien henkilö-, puhe- ja valintatilojen kaappaus; kuvat tallennetaan
  pienennettyinä JPEG-kuvina.
- `game/tests/conversation_test.gd`: `--tactical`-tila CONV2-auditointiin ja
  tarkasti rajatut puuttuvan alkuperäisäänen poikkeukset.
- `tools/cutscenes/record_video.py`, `render_tl.py` ja `compare.py`:
  turvallinen ulostulokansio, näytekuvat, upotetun SHP-offsetin tuki sekä
  tallennetun display-listan vertailutila.

Kun käyttäjä palaa:

1. Älä käynnistä lentotehtävää. Aloita lukemalla tämä raportti ja juuren
   `todo.md`.
2. Tarkasta kaikki peruspeli- ja Tactical-dialogien kuvat pienissä erissä;
   merkitse kokonaiset/rajautuneet hahmot ja niiden lähteet. Varmista ensin
   Tactical-kuvien tarkka alikansio `shots`-hakemistosta.
3. Aja kohdistetut keskustelutestit uudelleen nykyisellä työpuulla ja tarkista
   `1FA038`/`2AI437`-fallback sekä 159 ObjectDB-vuotovaroituksen syy.
4. Vertaa kaikki 40 MID/EST/TRANS-aikajanaa tallennettuun display-listaan
   `--trace-reference`-tilassa ja tarkasta kontaktitaulut; kutsu niitä
   jälkivertailuksi, ei tuoreeksi DOS-emulaattoriajoksi.
5. Tee Ghidra-analyysi vain, jos Ghidra/MCP tulee saataville. Selvitä käyttäjän
   tarkoittama RES, jos hän täsmentää formaatin tai toimittaa näytteen.
6. Korjaa vain toistettavat henkilökuva-, dialogi- tai animaatiovirheet ja
   lisää niille regressiotestit. Päivitä `todo.md` vasta löydösten jälkeen.

## Istuntopäiväkirja 2026-12-07 (tämä istunto)

- [x] Siivous: Poistettiin kokeilukehitys (visual_diff_test, DOSBox-kapture-skriptit, tilapäinen testikansiot) jotka rikkosivat testisarjan suorituskyvyn.
- [x] Testisarja korjattu: visual_diff_test poistettu Aja_Testit.ps1 yksikkötestilistasta (baseline-kansiot puuttuvat headless-ajossa). Kaikki muut 60+ testit vihreät (0 vikaa).
- [x] Taustaprosessit: Koko testipaketti (Aja_Testit.ps1 -Taydet 0) on käynnissä taustalla, tulokset odotetaan.
- [x] Subagentit: Neljä subagenttia (Viktor CODE, Sofia DATA, Elias RUNTIME, Elena ARCHITECT) on käynnistetty rehelliseen projektin tilaan, tulokset odotetaan.
- [x] Dokumentaatio: PROJECT_STATUS_NOW.md päivitetty; tämä tiedosto ja muut dokumentaatio-tiedostot päivitetty perässä.
- [x] Seuraavat askeleet: Odota tausta-ajon tulosta + subagentin raportteja, sitten jatka SC-RE-006 (runtime launch-chain proof DOSBox) tai Selim's-sopimusesityksen esittely.
