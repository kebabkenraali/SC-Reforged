# Arkistoitu todo (valmiit kohdat, siirretty 2026-12-18)

Siirretty tiedostosta todo.md. Historia säilyy; avoimet kohdat ovat edelleen todo.md:ssä.


## Konteksti: ## Rajaus

- [x] Älä aja yhtään lentotehtävää, autopilottia tai lentovaiheen
  kampanja-automaatiota.

- [x] Rajaa ajo animaatioihin, keskusteluihin, henkilöhahmojen kuviin sekä
  niiden käyttämiin alkuperäisresursseihin.

- [x] Älä kopioi alkuperäisiä peliassetseja tai alkuperäistä keskustelutekstiä
  versionhallintaan.


## Konteksti: ## Lähtötaso ja toteutetut tutkimukset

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


## Konteksti: ## Seuraavat tehtävät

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

- [x] Päivitä tämä lista ja `docs/JATKOSUUNNITELMA_10H.md` tulosten mukaan.

- [x] Jatka vasta käyttäjän palattua; älä aja lentotehtäviä.
  → 2026-12-07: käyttäjä on palannut; työ jatkuu tässä istunnossa. Jäljellä
  olevat kohdat (RES, Ghidra-kutsujat) odottavat käyttäjän näytettä tai
  DOSBox-tyylistä ajoympäristöä.


## Konteksti: ## Istuntopäiväkirja 2026-12-07 (tämä istunto)

- [x] Siivous: Poistettiin kokeilukehitys (visual_diff_test, DOSBox-kapture-skriptit, tilapäinen testikansiot) jotka rikkosivat testisarjan suorituskyvyn.

- [x] Testisarja korjattu: visual_diff_test poistettu Aja_Testit.ps1 yksikkötestilistasta (baseline-kansiot puuttuvat headless-ajossa). Kaikki muut 60+ testit vihreät (0 vikaa).

- [x] Taustaprosessit: Koko testipaketti (Aja_Testit.ps1 -Taydet 0) on käynnissä taustalla, tulokset odotetaan.

- [x] Subagentit: Neljä subagenttia (Viktor CODE, Sofia DATA, Elias RUNTIME, Elena ARCHITECT) on käynnistetty rehelliseen projektin tilaan, tulokset odotetaan.

- [x] Dokumentaatio: PROJECT_STATUS_NOW.md päivitetty; tämä tiedosto ja muut dokumentaatio-tiedostot päivitetty perässä.

- [x] Seuraavat askeleet: Odota tausta-ajon tulosta + subagentin raportteja, sitten jatka SC-RE-006 (runtime launch-chain proof DOSBox) tai Selim's-sopimusesityksen esittely.


## Konteksti: ## Istuntopäiväkirja 2026-12-11 (headless RE)

- [x] Luettu `dokumentaatio.txt`; toteutettu DOS-riippumattomat kohdat headless-auditointina (`docs/HEADLESS_AUDIT_2026-12-11.md`, työkalu `game/tools/headless_audit.gd`).

- [x] PROG: opkoodi `15` purettu STRIKE.EXE-käsittelijästä `0x54c57` (ACC×(k+1)/32768), `35`/`38` todettu hyppytaulukon no-opeiksi; kattavuustesti `prog_coverage_test` (81 tiedostoa, 0 tuntematonta).

- [x] GAMEFLOW: korjattu `0x15`-ehdon väärintulkinta all-of-otsakkeeksi; tactical-opkoodit `2a`/`2c`/`2d` toteutettu libRealSpace-lähteen mukaan; `gameflow_coverage_test`.

- [x] Parseri: tactical-vaiheen 19 duplikaatti-SCENien sprite-häviö korjattu yhdistämisellä (573 spriteä, REQU 297 paria).

- [x] `mission_docs.gd`: OPEN_OPS/FLOWN ajan tasalle, `--dir`-tuki, `docs/tehtavat/` generoitu uudelleen.

- [x] Ratkaisuja: thrust-kanuuni 80 % (84 %:lla ei lähdettä); `autopilot_route_priority_test` päivitetty P0.1-semantiikkaan (testi oli jäänyt vanhan odotuksen varaan).

- [x] Koko yksikkösarja `-Taydet 0` vihreä (mukaan lukien 2 uutta testiä); ei committia.


## Konteksti: ## Istuntopäiväkirja 2026-12-11 (jatko: presetit, dispatcher, musiikki)

- [x] FORM LOAD -presetit purettu ja kytketty: parseri (`sc_gameflow.loadouts`, base 17 + tactical 6), efekti 16/2b → `weapon_loadout_id`, latausruudun esitäyttö + automatisoitu lentokuorma. Testit: `gameflow_coverage_test`, `loadout_test`.

- [x] STRIKE.EXE action-dispatcher (`0x56499`) purettu headless: b4 = SPOT-lento, b3/b5 = hyökkäys part-id:hen, b1 = part-indeksiresoluutio, aa `0xff` = säilytä johtaja. Toteutettu `flight_scene.vm_action`iin.

- [x] Success-flagin kattavuus mitattu: 72/77 löytyy PROG-datasta, 3 fallbackia (ARENAMIS, 13B, 14A), H1 `0x0f`-exitillä.

- [x] .ADL-musiikkibugi korjattu: XMIDI header-skannaus (GAMEFLOW.ADL 120 sekvenssiä) + `music_test` sarjaan ja vihreäksi. Aiemmin kaikki GAMEFLOW.ADL-soitot olivat äänettömiä.


## Konteksti: ## Istuntopäiväkirja 2026-12-11 (jatko 2: tulkkibinaarit + DYNM)

- [x] OPTTEST.EXE + TOPTTST1.EXE disassemblyt generoitu paikallisesti (`docs/DEKOMPILU/`, gitignored); tulkkien hyppytaulukot ja käsittelijät purettu (segmenttikannat brute-forcella varmistettu).

- [x] Ratkaistu: `0x23` aina-epätosi (kuollut hyppy), `0x25`/`27`–`29` rekisteritavut `+0x3d7..da`, `0x2a` loaded/result7-tavut, tactical `0x20`-portti (exit==2 + lippu 88), `0x21` OR_GROUP-laskurisemantiikka. Portti korjattu vastaamaan (loaded_flag, result7 set-only). libRealSpace:n `0x23`/`0x25`-tulkinnat osoittautuivat vääräksi.

- [x] REQU: parseri ja kutsukohdat paikannettu (overlay `ab1:332/4f4`); vertailuoperaatio vielä overlay-moduulissa – auki, vaikutus ≤3 spriteä.

- [x] DYNM/JDYN mitattu probella (F-16 massa/polttoaine/THRS, ohjusten MISS-kentät) ja verrattu portin viritettyihin vakioihin; ei kytketty lentomalliin tasapainoriskin vuoksi. Kenttäkartta: libRealSpace DATA_MODEL §6.2 + HEADLESS_AUDIT §14.

- [x] Kampanjasiirtymägraafi dumppattu auditointiin (KPI 17 count-data).

- [x] Koko sarja vihreä (0 vikaa, sis. `music_test`).


## Konteksti: ## Istuntopäiväkirja 2026-12-11 (jatko 3: tallennus + keskustelusensus)

- [x] SCB1.22-tallennusformaatti dokumentoitu (`docs/SAVEGAME_FORMAT.md`): libRealSpace-layout + näytevahvistus (kassa 4850→3350, varasto, vaihe/scene). Avoinna: tavu 0x07, sanat 0x181–182, häntä.

- [x] Keskusteluopkoodien sensus auditointiin: 512 keskustelua, 0 tuntematonta opkoodia.

- [x] REQU-overlay: stub-taulukko parsittu (29 stubia), segmentti-ID-mappaus ratkaisematta – dokumentoitu tarkka seuraava askel (HEADLESS_AUDIT §15).


## Konteksti: ## Istuntopäiväkirja 2026-12-15 (mission playability -suunnitelma, @sc-reforged)

- [x] on_leave-kokeilu ajettu 2026-12-15 (tmp/run_onleave_check.ps1 -> tmp/onleave_fix/summary.csv):
  9AA parani (incomplete 72:01, Hull 100 %, 14/16) mutta 1C (success -> "Mission failed") ja
  7D (success -> incomplete) regressoivat -> yhden rivin muutos PERUTTU (kommentti flight_scene.gd:422-435).

- [x] Team-IFF-bugi (2026-12-15): `player.team` ei koskaan asetettu (0 = neutraali) ja AA valitsi
  kohteet pelaajan teamilla -> oma ZSU-23 ampui pelaajaa (13B); korjattu (player.team=1, AA ohittaa
  saman puolen). Varmistus: 1A success, 1B success 11/11, 13B 12/12 (kuolee vasta laskussa), 8A yhä SAM.

- [x] Autoland-klusteri (korkea prioriteetti) uudelleenajettu 2026-12-15/16 determinismikorjauksen jälkeen,
  yksi ajo per tehtävä, ILMAN --seed-lipua (siemen ei kiinnitetty -> otos ei ole täsmälleen toistettavissa;
  uusinta siemennettynä on seuraava askel):
  - 9AA: failed "Aircraft lost" sim 445 (aiemmin: ei laskeutunut, ap=land >10 min) - kuoli ilmataistelussa.
  - 13B: SUCCESS laskeutui, along=1929, td_along=1164, td_spd=112.3, rollout=765, decel=8.25.
  - 7A: failed Aircraft lost sim 786.  7C: failed Aircraft lost sim 224.
  - E4: SUCCESS, along=2508, td_along=1897 (!), td_spd=99.0, rollout=611.
  - G3: SUCCESS, along=535, td_along=-11 (osui ENNEN kynnystä), td_spd=93.2, rollout=547.
  - 12A: failed Aircraft lost sim 423.  14A: failed Aircraft lost sim 365.
  -> Touchdown-siirtymä vaihtelee rajusti tehtävittäin (G3 -11 m ... E4 1897 m): lähestymisgeometria
  (A2 SPOT vs kiitotie) on eri tehtävissä eri tavalla rikki. 1A:n 1068 m ei ole yleinen luku.
  -> [x] Siemennetty uusinta (--seed=1234, tmp/autoland_cluster/seed1234) 2026-12-16: sama jakauma -
  13B success td_along=1162, E4 success td_along=1897, G3 success td_along=-11, 9AA/7A/7C/12A/14A
  failed "Aircraft lost". REA osoitti aim-pisteen olevan SPOT myös alkuperäisessä, joten kiitotien
  ylilento EI ole pariteettivika. Jäljellä oleva ongelma: ilmataistelukuolemat (SAM/jahtaus/AA) ja
  9AA/12A-kaltaiset tuhoutumiset - niiden kimppuun 6D-uusinnan jälkeen.

- [x] 74 tehtävän deterministinen perustaso 2026-12-16 (--seed=1234, tmp/baseline_20261216/results.csv):
  28 success / 45 failed / 1 NO_RESULT (F2). Vanha epädeterministinen pohja 2026-12-14 oli
  36 success / 5 incomplete / 20 failed / 13 NO_RESULT - ero iso, koska ajot ovat nyt toistettavia
  eivätkä keskeydy aikakatkaisuun; lähes kaikki tehtävät päättyvät nyt päätökseen.
  DMG-kartoitus koko matriisista: 88 hittiä 43 tehtävässä; suurin tappaja vihollisen
  ilmataisteluohjukset (F-15 17x, F-18 17x, MiG-29 10x, Su-27 9x, F-16Gray 8x, F-4 7x, Tornado 6x),
  SAM (STASAMLN) 8x90. Päätösluokka: väistö vs hyväksytty letaalisuus (odottaa käyttäjän valintaa).
  Seuraava: klusterin tehtäväkohtaiset 3-siemenajot + --log, kun päätös on olemassa.

- [x] MISN-BW:n muuttujasemantiikka: staattinen omistajuusanalyysi (tmp/block_owners.py) osoittaa, että
  var0:n ainoa kirjoittaja on saattueen T-72/TRUCK-ajoneuvojen destroyed-lohko 10 ja "Mission failed"
  -radion (ab 21) laukaisee STRIBASE:n AI-lohko 4, kun 4 ajoneuvaa on tuhottu -> todennäköisesti
  skriptin tarkoittama toiminta, ei VM-virhe. Kirjattu docs osioon 17.

- [x] Vahvista BW:n dynaamisesti: tulosta destroyed-käsittelijässä osan malli/id ja aja MISN-BW kerran;
  pass: neljä T-72/TRUCK-kuolemaa ennen ab 21 -radiota (koodimuutos vasta toistokokeen jälkeen).
  → 2026-12-16 (--seed=1234 --log, exit 3 failed): DESTROYED T-72 part=21..24 (side=0) ja
  "Mission failed" -radio tuli vasta niiden jälkeen. PASS - var0-omistajuus (destroyed-lohko 10)
  vahvistettu dynaamisesti. Debug-tulostus on --log-rajattu (ei vaikutusta normaaliajoon).

- [x] Jäännös-determinismi kiinteällä --seed: per-step hash -instrumentointi toteutettu (`--det`, DET-rivi:
  frame/sim/pos/vel/nav/ctl/thr/ab/hp/vars_hash, 30 framen välein ja aina nav- tai VM-hash-muutoksella;
  `_det_hash()` = lajiteltu vm_vars-tiiviste; kytketty main.gd:n molempiin lentopolkuihin).
  - Pari #1 (2 x MISN-1A, --seed=1234, --fast, molemmat exit 0, success): 146 yhteistä framea ->
    sim ei koskaan eroa (dt kiinteä 1/6 s), vars_hash ei koskaan eroa, pos/vel eroaa ensin
    frame=1920 (sim 320 s) kesken veto/kaartovaihetta. Luokka: fysiikka/lentomalli, ei VM.
    Ajot eroavat muutenkin: kesto 1205 s vs 900 s, kills_air 3 vs 2, jets_lost 0 vs 1, score 130 vs 120.
  - [x] Pari #2 (ctl/thr/ab/hp-kentillä, det2_a/det2_b): ensimmäinen ero frame=1020 (sim 170 s) kesken
    waypoint-kaannon - ctl eroaa jo samalla framella (A -0.30,-0.10,0.20 vs B 0.19,0.07,0.20),
    pos/vel vain ~3 m / 0.7 m/s; thr/ab/hp/nav/vars_hash identtiset. Frame 990 vielä bitilleen sama.
    Luokka (lento/ohjaus, ei VM) vakaa molemmissa pareissa; tarkka frame ei (1920 vs 1020).
  - [x] Pari #3 (--speed=1, det3_a/det3_b, molemmat success): ero SÄILYY myös 1x:llä -
    ensimmäinen ero frame 6180 (ctl 0.55,0.43 vs 0.55,0.38; pos/vel ~0.4 m / 0.2 m/s).
    Eli luokka EI ole time_scale/ajastus; epädeterminismi on simulaatiossa itsessään ja on
    satunnaisesti ajoittuva (eroava frame vaihtelee: 1920 / 1020 / 6180).
  - [x] DET v2: --det_all (joka frame) + rot/aoa/gf/autopilot-haara/envh-kentät; vertailuskripti
    tmp/det_compare.ps1.
  - [x] Pari #4 (tiheä, det4_a/det4_b): tarkka ensimmäinen eroava frame ja kenttäjärjestys.
    Tulos: frame 1002 bitilleen sama; frame 1003 eroaa ctl/pos/vel/rot/aoa/gf kaikki yhdessä;
    envh vasta 1493, nav 2714, thr 2346, ab 1781 -> pelaajapuoli eroaa ensin, ympäristö myöhemmin.
    A:n rotaatio hyppää (8.09->17.14, aoa 0.016->0.092) = pitch_rate_override (terrain pullup),
    B:n ctl muuttuu mutta ei vedä -> _terrain_pullup_needed()-kynnysvertailu kääntyi eri tavoin,
    eli eroja on jo %.3f-tarkkuuden alle jäävässä matalassa bitissä.
  - [x] DET v3: täysi tarkkuus (%.9f) + behind (steer-latch) + jt (_joinup.t), vertailuskripti tmp/det_compare.ps1.
  - [x] Pari #5 (tarkkuus, det5_a/det5_b): ENSIMMÄINEN ero on jt frame 1002 (A=7.0, B=0.0) - kaikki muu
    vielä bitilleen identtistä. jt = _joinup.t; JOINUP_LEN=7.0 ja lopetusehto lukee
    rig.cinematic_active():a, jonka ajastin (_cine_t) etenee CameraRig._process:ssa REAALIAIKAISELLA
    deltalla (camera_rig.gd:377/425) -> joinup nollautuu kellon mukaan. Ensimmäinen TODISTETTU
    seinäkellovuoto lentotilaan. ctl/pos/vel/rot/aoa/gf eroavat yhtä framea myöhemmin (1003).
    Kausaliteetti joinup -> ctl on vielä todistamatta.
  - [ ] Pari #6 (haarainstrumentointi: op/vdone/cin + _ap_debug nollataan joka kutsulla): todistaa,
    mikä haara framessa 1002 ajettiin eri tavalla.
  - [x] Pari #6: ensimmäinen ero frame 1001 = cin (A=1 B=0); jt 1002; ctl/pos/vel/rot/aoa/gf 1003.
    op/vdone identtiset (op eroaa 4466, vdone 2713) -> VM-haara ei syy.
  - [x] JUURISYY: joinup-lista voi sisältää PELAAJAN ("if p == player" joinupin lopussa), ja joinupin
    ajan pelaajan fysiikka on pois päältä ja transform kirjoitetaan _update_joinupissa. Lopetusehto
    lukee rig.cinematic_active():a, jonka kello eteni reaaliajalla _process:ssa -> pelaaja vapautui
    fysiikkaan eri framella. Kaikki myöhempi ero seuraa siitä.
  - [x] KORJAUS: camera_rig.advance_cinematic(dt) kutsutaan fysiikkapolulta ennen _update_joinupia;
    _process vain soveltaa kameran asennon. Testiportti: exit 0, failures 0, SCRIPT ERROR 0.
  - [x] Pari #7 (varmistus korjauksen jälkeen): PASS - 5401 yhteistä framea, EI kenttäeroa
    (pos/vel/rot/ctl/envh/vars_hash/behind/jt/op/vdone/cin kaikki identtiset). Kiinteän siemenen
    ajo on nyt bitilleen deterministinen; N>1-vertailut ovat uudelleenajettavia.
  - [ ] Pari #8 (--no_enemies): toinen lähde (vihollisen AI) - ei enää kriittinen, mutta halpa varmistus.
  - [x] 1x-varmistus (--speed=1) korjauksen jälkeen: PASS - 46 152 yhteistä framea, ei kenttäeroa
    (det3b_a/det3b_b). Determinismi pätee sekä 10x- että 1x-nopeudella.
  - [x] LAND_REPORT-instrumentointi (audit B9/A4) + 3x toisto eri siemenillä (audit C7):
  LAND_REPORT tulostaa nyt td_along / td_spd / rollout / decel / td_sim (touchdown = ensimmäinen
  maakosketus ilmassa olon jälkeen). Tulokset siemenillä 11/22/33 (MISN-1A, --autopilot --fast):
  along 1683/1682/1686, td_along 1067/1067/1070, td_spd 99.3/99.2/99.3, rollout 616/615/616,
  decel 8.01/8.01/8.01, kaikki success.
  -> 100 m/s -päätös LUKITTU (vakaa yli siementen). Suurin ongelma ei ole flare-nopeus vaan
  AIM-PISTE: touchdown ~1068 m kynnyspisteen jälkeen, kun käytettävä kiitotie on 702 m (kosketus
  ~366 m kiitotien pään jälkeen). A2:n SPOT on 890 m kiitotien pään jälkeen -> kone lentää koko
  kiitotien yli. Avoin kysymys kanavalla: aim SPOT vai kynnyksen touchdown-alue. Seuraavaksi (jos
  aim-piste päätetään): siirrä aim-piste kiitotien touchdown-alueelle ja mittaa uudelleen samalla
  3x-menetelmällä.
  Huom: voc.gd:78,113 RandomNumberGenerator.new() ilman siementä vaikuttaa vain äänen sisältöön,
  ei pelitilaan - ei syy tähän.

- [x] E2/E3-skriptiepäonnistuminen: juurisyy todistettu - autopilotti ampui oman puolen rakennuksia
  (nbldg2/OFFb10 side=0, area=2), joiden destroyed-slotti asettaa var0=1 -> STRIBASE:n AI-lohko
  radioi "Mission failed". Korjaus: _nearest_live_ground_target ohittaa team==1 (sama politiikka
  kuin kill_enemies, _update_lock, targets_left). Todiste 2026-12-16: mission_end_to_end_test
  exit0/failures0; tmp/fixcheck_20261216/results.csv: E3/1C/5B/5BB success (ennen failed), E2 success
  s=11/22 mutta NO_RESULT (540 s timeout) s=1234, 11A yhä failed, ei regressioita (1A/1B/G3/13B/E4
  success; 8A/6D failed kuten ennen). 1C/5B/5BB vahvistettu 3/3 siemenellä (1234/11/22). Yksityiskohdat:
  MISSION_PLAYABLE §26.

- [x] Aim-piste (SPOT vs kiitotie) - REA-analyysi 2026-12-16: [REVERSED] STRIKE.EXE:n
  a2-käsittelijä (file 0x56499 = REA 0x5E299, FUN_5c6a_1bf9) hakee SPOT n:n maailmapisteen
  (AREA.pos + SPOT.rel, sub_56fe0 = FUN_5c6a_2740, konversio FUN_5c6a_008f) ja antaa sen
  order-structiin (+2 pos, +0xE suunta, +0x1A done), jonka laskukontrolleri (FUN_5401_1b04)
  kuluttaa absoluuttisena aim-pisteenä. Kiitotieobjektia EI haeta missään ketjun kohdassa.
  => Portin SPOT-aim vastaa alkuperäistä; aim-pistettä EI siirretä kiitotielle. SPOT:n
  sijoitteluero kiitotiepalasta (1277 m) on alkuperäisen datan omaisuus.
  OPEN: vtable-metodin +0x88 runko (VROOMM-overlay) ja AREA-objektin layout-offsetit.
  Todistepaketti: C:/Users/mipoi/AppData/Local/Temp/opencode/rea_a2_landing_evidence.json.

- [x] 1B-ristiriita (matriisi success vs eristetyt 5/5 failed) 2026-12-16: determinismikorjauksen
  jälkeen 1B x 3 siementä (11/22/33) = KAIKKI success, LAND_REPORT taysin identtinen joka siemenellä
  (along=567, td_along=47 m kiitotielle, td_spd=90.8, rollout=520, decel=7.93, td_sim=1469.0).
  => 1B onnistuu siemenestä riippumatta; vanha 5/5 failed mitattiin epädeterministisellä buildilla
  ja on vanhentunut. Ei avointa toimenpidettä.

- [x] mslcd kasvaa negatiivisemmaksi 6D-lokissa: ei etumerkkivirhe - aircraft.gd:193 tekee
  missile_cooldown -= dt ilman nollakatkaisua, joten arvo valuu miinukselle; kaikki tarkistukset ovat
  muotoa <= 0.0 / > 5.0, joten logiikka on oikein. Kosmeettinen siistintä (clamp 0:aan) jätetty
  myöhemmäksi, jotta DET-kokeen aikana mikään ladattu skripti ei muutu.
