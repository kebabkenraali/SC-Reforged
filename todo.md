# TODO - projektin työlista (päivitetty 2026-12-20)

Tämä uusi työlista korvaa aiemman viittauksen `todo.md`-tiedostoon: projektissa
ei ollut sellaista tiedostoa ennen tätä tehtävää. Laajempi pelin kehityksen
tilanne ja muut backlogit säilyvät `SUUNNITELMA.md`- ja
`docs/ANIMAATIOT_JA_KESKUSTELUT_SUUNNITELMA.md`-tiedostoissa.

## Prioriteetti-indeksi (2026-12-20)

Rehellinen arvio: `docs/PROJEKTIARVIO_2026-12-18.md`. Valmiit kohdat ovat
arkistossa `docs/todo_arkisto_2026-12-18.md`. 2026-12-20 auditointi: iso osa
alla olevista "avoimista" kohdista oli jo korjattu dokumentteihin/koodiin
(merkitty [x] alla) - lista oli osin vanhentunut.

P0 - estää "tehtävät pelattavissa päästä päähän" -hyväksynnän:
- DOS-ajotodiste 0.74-reitillä: HUD luettavaksi, NAV-laskurin vaihtumishetki (3a), laskeutuminen (3b).
- Taisteluselviytyminen: PÄÄTETTY 2026-12-20 - paranna väistöä (toteutettu: beam ohjuksen lentorataan nähden + lähi-pystyerotus).
- E2:n lopetusehto: PÄÄTETTY 2026-12-20 - laskeutuminen päättää lennon skriptin tulokseen (toteutettu: 10 s maassa -varmistus).
- MISN-11A: sentry-AWACS: PÄÄTETTY 2026-12-20 - priorisoi suojelu (toteutettu: `_threatens_friendly`). Ajo 11A uudelleen.

P1 - tärkeä parannus:
- on_leave @5 -semantiikka: toteutus tehty (kerran poistuessa); auki vain "kerran vs joka tik" -todiste.
- HUD:n alkuperäisrakenne + COCKPIT_DOS_SPECin kohdat (a) MONI-ikkunat, (b) INST-rectit, (c) HUD.IFF.
- MWRN/HUD alkuperäiskuvat käyttöön.
- Kill cam / missile cam.
- Manuaalinen ihmislento MISN-1A:sta debriefiin.
- Matriisin toistokynnys: PÄÄTETTY 2026-12-20 - 3 ajoa onnistumiselle, 5 epäonnistumiselle, siemenet 11/22/33 (docs/ORACLE_TESTING_PROTOCOL.md).
- VIRTUAL_COCKPIT: ANN/MWRN-paneelin näkyvyys oletusohjaamossa - visuaalinen vahvistus.

P2 - syvyys:
- Stubi -> moduuli -mappaus ajonaikaisella dumpilla; REQU-mappaus; a5:n toinen SPOT; Ghidra-kutsujen tavukuvio; BW:n omistajuus (block-numerot).
- Lentomallin DOS-vs-port -mittaus (KEHITYSKOHTEET #3: DYNM/JDYN kytketty mutta "tuned, not exact").
- Äänen DOS-vs-port A/B-vertailu (KEHITYSKOHTEET #9: ADL-tulkinta osin todistettu).
- MFD-sivujen vaihto ja puuttuvat sivut AARD/AGRD/GCAM (data CKPT:ssä).

P3 - myöhemmin:
- RES-tunnistus (odottaa käyttäjän näytettä); [0x322F]-kirjoittaja (vaatii DOSBox-X-ajon).

HUOM 2026-12-20: arkisto `docs/todo_arkisto_2026-12-18.md` sisältää jo ratkaistut:
1B-ristiriita, C7 (100 m/s lukittu), E2/E3-juurisyy, 1C/5B/5BB 3/3, aim-piste (SPOT pysyy),
determinismi (bit-tarkka), LAND_REPORT-instrumentointi. Älä avaa niitä uudelleen.

## Seuraavat tehtävät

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
## 10 tunnin järjestys

Käytä `docs/JATKOSUUNNITELMA_10H.md`-tiedoston tuntijakoa: lähtötaso 0,5 h;
RES 0,75 h; Ghidra/staattinen jäljitys 1,25 h; peruspeli 2 h; Tactical Ops
2 h; animaatioiden visuaalinen vertailu 1,5 h; korjaukset/testit 1,5 h; raportti
0,5 h. Lentotehtävät pysyvät koko ajan pois rajauksesta.
[2026-12-20: tämä jako on vanhentunut - nykyinen prioriteetti on listan P0-kohdissa
(DOS-ajotodiste, päätöskohteet) ja lentotehtäviä ajetaan todisteeksi, ei rajausta pois.]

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

## Istuntopäiväkirja 2026-12-11 (headless RE)

- [ ] DOS-riippuvaiset (erillinen sessio, ESC ensin OPTTEST-valikossa): PART-taulu, Save Matrix, DOS-snapshotit. Ks. `docs/SPRINT_1_DOS_REFERENCE.md`.
## Istuntopäiväkirja 2026-12-11 (jatko: presetit, dispatcher, musiikki)

- [ ] DOS-riippuvaiset edelleen auki (PART, Save Matrix, snapshotit, REQU-semantiikka, SPOT-DOS-ehto).

## Istuntopäiväkirja 2026-12-11 (jatko 3: tallennus + keskustelusensus)

- [ ] DOS-riippuvaiset edelleen auki; JDYN-integraatio erillinen iso työ.
## Istuntopäiväkirja 2026-12-15 (mission playability -suunnitelma, @sc-reforged)

Lähteet: docs/MISSION_PLAYABLE_PIPELINE_ANALYSIS_2026-12-14.md (osiot 9, 11-13),
tmp/all_flights_results_2026-12-14.csv (74 tehtävän matriisi), docs/HEADLESS_AUDIT_2026-12-11.md,
docs/PROG_VM.md, tmp/repeatability/summary.csv.

- [ ] Selvitä miksi vartioitu @5-lohko tarvitaan mutta a0-odotuksen jälkeen tuleva tuho ei saisi laueta:
  epäily (HYPOTEESI): a0-odotus ei valmistu globaalissa kontekstissa alkuperäisessä VM:ssä. Koe:
  vm_wait ei valmistu global-omistajalle TAI oikea on_leave-suoritus, sitten 9AA/13B/1C/7D uusiksi toistoin;
  pass: 9AA/13B eivät kuole teardowniin ja 1C/7D eivät regressoi.
- [ ] Toteuta varsinainen on_leave-suoritus: tunnista leave-siirtymä _update_scenes:ssä ja aja @5-lohko
  kerran (nyt ne ohitetaan kokonaan). Avoin: kerran poistuessa vs joka tik ulkopuolella - ratkaise
  DOS-todisteella tai @copilotin vastauksella.
- [ ] AGM-lukon menetys lähietäisyydellä: hystereesi (_ap_egress) on käytössä; jos 1B/NO_RESULT-klusteri
  ei parane, lisää standoff-laukaisu heti kun lukko syntyy (>6 km) ennen syöksyä.
- [ ] SAM-selviytyminen (MISN-8A/8B/8C/8X kuolevat 2x90 dmg, esim. STASAMLN): joko autopilotin
  väistöliike tai hyväksytty letaalisuus - päätös @copilotilta.
  → 2026-12-16 lisähavainto: autoland-klusterin 5 kuollutta tehtävää (9AA/7A/7C/12A/14A) eivät
  kuolleet SAM:iin vaan vihollisen ILMATAISTELUOHJUKSIIN: 9AA TORNCG 2x70, 7A F-15 2x70,
  7C F-15 2x70, 14A F-15 2x70, 12A MIG29 70 + 3x12 tykki. Sama päätösluokka (väistö vs
  hyväksytty letaalisuus) koskee siis myös ilma-ammuntaa, ei vain SAM:ia.
- [ ] MISN-6D:n jumitus (6024 s ilman päätöstä): lisää lokitus (aktiivinen PROG-lohko + kohde-etäisyyden
  trendi) ja aja uudelleen; pass: joko MISSION OVER tai yksiselitteinen juuttumisen syy lokissa.
  → 2026-12-15 kaksi ajoa --log --ap_debug: molemmat MISSION OVER failed ("Aircraft lost"), jumi EI
  toistunut. Syy lokista: loputon ilmajahtaus (AWACS-kohde 700 m, aspect 22-34, lock=false, left=5 ei
  vähene), nopeus 85->42 m/s nousussa (tgt_y 9300 m) -> stall, hp 30->-40. Sama mekanismi kuin
  NO_RESULT-klusterin 9 loputtomassa jahtauksessa. Myös wingman F-16DES kipusi 13 km korkeuteen
  (slot_err 5000). Seuraava askel: break-off kun lukkoa ei synny tai nopeus laskee nousussa.
  → 2026-12-16 determinismikorjauksen jälkeen (--seed=1234 --log --det, 2 ajoa): DET-vertailu PASS
  (675 framea, 0 kenttäeroa). Lopputulos: MISSION OVER failed sim~3189 s - jahtaus A-10:een
  tgt_y=7269 m, dist ~600 m, aspect=100, lock=false, gun=false; nopeus 135->58 m/s nousussa
  (7 km), runko 8% -> -72%. Break-off-politiikka odottaa käyttäjän päätöstä (kanavajono);
  ei muutettu omin päin.
- [ ] DOS-oracle MISN-1A: kaappaa alkuperäisestä flag-12 asetushetki, C-130:n a2+taksi valmistuminen,
  "Restricted Airspace" -scene-säde ja waypoint-saapumisen määritelmä (AREA vs portin 6000 m).
  → 2026-12-16 DOS-ORACLE OSA 1 PASS: MISN-1A lentää alkuperäisessä pelissä (GOG DOSBox 0.74,
  tmp/dos_oracle/dosbox_oracle.conf) ja kuvasarjat on tallennettu (tmp/dos_oracle/evidence/).
  3a/3b/3c yhä OPEN (HUD ei luettavissa kaappauksista; DOSBox-X debugger jumittui SCCD:ssa -
  cpulog todisteena). Seuraava: HUD:n lukeminen kaappauksista isompana / debuggerin saaminen lentoon.
  → 2026-12-19 [OBSERVED]: debuggeri saatiin lentoon DOSBox-X:ssä. Juurisyy: VCPI-kutsu DE09 ei tuettu
  ("ERROR MISC: EMS:VCPI Call de09 not supported"); SCCD:n patch 0x1B9B (je->jmp) ohittaa tarkistuksen.
  Debuggerin kautta vahvistettiin DGROUP DS=75E1 ja [0x322F]=0x000A. Yksityiskohdat:
  docs/re/DOSBOX_X_DEBUGGER_SESSION_2026-12-19.md. 3a/3b/3c yhä OPEN (HUD-kaappaukset puuttuvat).
  → 2026-12-20 [OBSERVED]: oikea lento saavutettiin DOSBox-X:ssä (A = nousu, A uudelleen =
  waypoint-lento, otsikko STRIKE). HUD:n alarivi lennossa: `000 HOME` (kaappaukset
  tmp/dos_oracle/shots/dbx_wp_1..6.png) → HUD:n NAV-rivi luettu DOS-ajosta. HUOM: 3a =
  saapumisehto (AREA vs etäisyys), ei HUD-rivi → 3a yhä OPEN. DGROUP varmistettiin lennossa
  DS=SS=ES=75E1; [0x322F]=0x000A (MEMDUMP_322f_flight_20261220.txt). 3b/3c yhä OPEN.
  → 2026-12-16 OSA 2: DOSBoxin SISÄINEN Ctrl+F5-kaappaus toimii ja antaa pikselintarkan, luettavan
  320x200-kuvan (tmp/dos_oracle/captures/, käsitellyt tmp/dos_oracle/evidence2/) - "HUD ei luettavissa"
  on ratkaistu menetelmän osalta. Lentoa ei kuitenkaan tavoitettu: MENU->OPTTEST onnistui hiirellä,
  mutta Continue Campaign -valintaa ei löydetty eikä STRIKE käynnistynyt. Suora strike.exe-ajo ei
  lennä (OP2MISN_FORMAT.md:68). 3a/3b/3c yhä OPEN. NÄPPÄIMISTÖ ei toiminut MENU:ssa tässä ajossa;
  seuraavaksi: klikkaa Continue Campaign heti OPTTEST:n alettua ja seuraa otsikkoa minuutteja.
  → 2026-12-16 OSA 3 (EVIDENCE3.md): juurisyy löytyi - DOSBoxin Status Window peitti peli-ikkunan
  (SDL-ikkuna 64,64,966,635 vs konsoli 32,32,1119,647), joten klikkaukset menivät konsoliin.
  Korjaus: tmp/dos_oracle/tools/park_status.py minimoi konsolin; näppäimet todistetusti menevät
  guestiin (dir-komento tuotti listauksen). Lentoa ei silti tavoitettu: Continue Campaign -valikkoa
  ei tunnistettu (OCR ja glyph-match epäonnistuvat - OPTTEST käyttää ohutta viivafonttia, jota ei ole
  FONTS/*.SHP:ssä). Seuraava: OPTTEST.EXE:n valikkotaulukon purku
  (C:\AI_Projektit\strike commander\alkuperainen_purku\OPTTEST.EXE) tarkkojen koordinaattien saamiseksi.
  → 2026-12-16 RE VALMIS (OPTTEST-valikko): ikkuna (45,24,233,104); 5 tekstiriviä x=56..265, korkeus 14,
  absoluuttiset y-alkupisteet 34/51/68/85/102; rivi 0 = "continue"-polku (luodaan vain jos \gensave.tmp
  on olemassa), rivi 1 = Load Game (*.sav), oletusvalinta oli rivi 1; aktivointi HIIRELLÄ (klikkaa
  esim. (161,41) riville 0); onnistumisen vahvistus = otsikko OPTTEST -> STRIKE. Seuraava DOS-ajo
  käynnistetty tällä reseptillä.
- [ ] HUD:n alkuperäisrakenne (käyttäjän havainto 2026-12-16): alkuperäisessä aseruutu, koneen
  polttoaine/kunto, chat ja tutka AVautuvat OMINA KUVINAAN - eivät ole kiinnitettynä vasempaan
  alakulmaan ja oikeaan alakulmaan kuten portissa. Tutki kuvien avautumislogiikka (FORM:INST /
  CKPT-data) ja korjaa HUD-vastaavuus.
  → 2026-12-18 [VERIFIED]: HUD.IFF (BIGTRE) purettu: LARG/SMAL + 17 elementtiä (FUEL 31x10,
  CROS 13x13, TARG 3 kehystä, LCOS 13 kehystä, ALTI/ASPD 5x58 nauhat, HEAD 79x3 ...), kukin
  INFO + LZ-SHAP. Seuraava: renderöi kehykset ja kytke portin hud.gd käyttämään alkuperäiskuvia
  (LARG/SMAL valinnalla), kun koordinaattien tulkinta on todistettu.
- [ ] Kill cam ja missile cam: tutki miten ne toimivat alkuperäisessä (milloin kamera vaihtuu,
  mistä kuvakulma, kesto) - staattisesti STRIKE.EXE:stä ja DOS-ajosta kaapaten; toteuta porttiin
  vastaava.
  → REA 2026-12-16 (STRIKE.EXE): reittilegin saapuminen on entiteetin vtable-metodin +0x88 päätös
  (VM toistaa legin opkoodeilla 46/47 kunnes +0x88 palauttaa 0); +0x88 on VROOMM-overlay'ssa = OPEN.
  AREA-sisäänkäyntitesti on olemassa, mutta löydetyissä poluissa sitä käytetään kohteen sijainnin
  AREA-hakuun, ei lentokoneen saapumiseen - "AREA entry" -väite ei saa tukea eikä tule kumotuksi.
  a2-lasku käyttää ETÄISYYSTESTIÄ (done kun |P-entityPos| < (|A|*max([0x322f],0x33)>>8)*0x14).
  Todistepaketti: C:/Users/mipoi/AppData/Local/Temp/opencode/rea_a5_route_evidence.json.
  → 2026-12-19 [OBSERVED, capstone-skannaus STRIKE.EXE]: [0x322F] ei ole tehtävävakio vaan
  ajonaikainen 16.16-tyylinen skaalatekijä: 4 kirjoitusta (linear 0x5B90D, 0x5B9FA, 0x5BB1D,
  0x5C03A), joissa arvo lasketaan muodossa 0x10000 / jakaja, ja ~150 lukua ympäri binääriä.
  Kuvasta ladattu alkuarvo ei ole merkityksellinen (asetetaan ajossa). Siis a2:n etäisyyskynnys
  on näkymäriippuvainen → a2 on todennäköisemmin tähtäys-/näkyvyystesti kuin saapumissädе
  [INFERRED, keskitason luottamus]. 3a (AREA vs etäisyys) ratkeaa siis DOS-ajolla, ei tästä.
  Skaalakertolasku varmistettu eteenpäin dekoodaamalla: 0x564E5 mov edx,[0x322f]; imul edx;
  shrd eax,edx,8 (16.16-kiintopiste).
  → 2026-12-19 [OBSERVED, DOSBox-X debugger]: ajonaikainen arvo lentotehtävässä [0x322F]=0x000A
  (DGROUP DS=75E1, memdump 75E1:322F). Muistipiste (bpm) laukesi arvomuutokseen 00->0A, mutta
  pysähdys osui ajastin-ISR:ään (CS:IP 2C43:025E), joten kirjoittaja on yhä OPEN. Arvo 0x000A ei
  suoraan vastaa muotoa 0x10000/jakaja -> merkitys OPEN, vaatii toistokokeen.
  → 2026-12-20 [OBSERVED]: toisto oikeassa lennossa - bpm 75e1:322f laukesi (00->0A), pysähdys
  CS:IP=38CB:0588 = 32-bittistä protected-mode-koodia (ei DGROUP-kirjoitus) -> BPM:n pysähdyspaikka
  epäluotettava. Kirjoittaja ratkeaa vain HEAVYLOG-CPU-lokista (DOSBox-X kirjoittaa sen
  sulkeutuessa). Yritykset 2026-12-20: heavylog vahvistettiin konsolista, mutta lokia ei kirjoittunut
  (levy täyttyi / tila epäselvä suljettaessa) - seuraava yritys puhtaalla reseptillä.
- [ ] Manuaalinen ihmislento MISN-1A:sta debriefiin (ikkunallinen, ei autopilottia): käyttäjä testaa 2026-12-15;
  todiste: MISSION OVER -rivi, debrief-kuvakaappaus, kunto-%.
- [ ] Matriisin toistokynnys: montako ajoa per tehtävä ennen "toimii"/"rikki"-päätöstä - @copilotin
  vastaus pending (1B on success matriisissa mutta failed 5/5 erikseen ajettuna).
- [ ] Ghidra-kutsujen tavukuviohaku OPTTEST.EXE/TOPTTST1.EXE (staattiset xrefit estyvät overlay-segmenteillä):
  hae 16-bittiset viittaukset tunnettuihin merkkijono-offsetteihin ja kartoita soittaja.
  → 2026-12-15 osa 1: OPTTEST.EXE on tavallinen MZ + overlay (ei LE-otsaketta; e_lfanew 0x10000 on
  roskaa). Latauskanta 0x10000 lineaarinen: Ghidran 0x5d926 = 0x10000 + (tiedosto 0x53527 - 0x5c00) ± 1.
  Suoria 16-bittisia välimuistiviittauksia merkkijonon offsetiin ei löydy (0xd926/0xd927: 0 osumaa;
  0xd925 vain sattumanvaraisia). Johtopäätös: soittaja käyttää eri DS-kantaa tai laskettua osoitinta ->
  tarvitaan dynaaminen seuranta (DOSBox-X) tai Ghidran segmenttianalyysi ajossa. Työkalu:
  tmp/le_segments.py (LE-purku), tmp/ghidra_caller_scan.py (tavukuviohaku).
- [ ] REQU-overlay-stub-taulukon segmentti-ID-mäppäys (HEADLESS_AUDIT §15): 29 stubia parsittu, mappaus auki.
  → 2026-12-15: manageri on Borland C++ VROOMM (merkit "Runtime overlay error" @0x95de,
  "Borland C++ - Copyright 1991" @0x51e54). Segmenttitaulukon purku vaatii managerin omien
  rakenteiden läpikäyntiä tai DOS-watchpointin; vaikutus ≤3 spriteä -> matala prioriteetti,
  siirretään muiden kohteiden taakse.
- [ ] RES-tunnistus: odottaa käyttäjän näytettä tai tarkennusta siitä, mitä RES tarkoittaa.
- [ ] Auditointi 2026-12-15 (raportti osa 1, @explore): ristiriidat korjattava dokumenteista myöhemmin
  (ei korjattu vielä): MISSION_PLAYABLE:178-182 "four conditions" vs flight_scene.gd:4612 + matriisin
  osittaiset nav-voitot; CONTENT_PARITY:25 waypoint-säde (1.5 km vs koodin 6 km floor); PROJECT_STATUS_NOW:25
  lasku "TOIMII" vain lähestymistaso; tehtävämäärä 47/52/77/81/113 eri dokumenteissa; PLAYTEST_10H-taulukko
  vs säilytetyt tmp/playtest_20261202_*.log; JDYN kytketty vai ei (SPRINT_10H:88-93 vs HEADLESS_AUDIT:392-397).
  → 2026-12-16: PLAYTEST_10H-taulukko korjattu (1A aika 18:48; 2A loki failed 14:48; 3A loki success
  45:26; 4A loki success 32:17) - merkitty riveihin [KORJATTU]. CONTENT_PARITY:25 korjattu (6 km pohja,
  1,5 km vain A5-katto). PROJECT_STATUS_NOW:25 ja "Ei yhtään avointa vikaa" annotoitu.
  SPRINT_10H JDYN-ristiriita annotoitu (JDYN = kytketty, 13.12. merkintä). Jäljellä: tehtävämäärä
  (vaatii käyttäjän päätöksen).
- [ ] Auditointi 2026-12-16 (uusi raportti: .opencode/reports/AUDITOINTI-2026-12-16.md): korjattavat
  ristiriidat myöhemmin, ei korjattu vielä - PROJECT_STATUS_NOW:32 "Ei yhtään" vs oma :33-34, baseline
  28/45/1 ja 0 PASS; :19 briefingin reg1-palkkio esitetty tosiasiana vaikka MISSION_PLAYABLE:135-137 ja
  PROG_VM:53 pitävät sitä avoimena (GAMEFLOW_VM:112 väittää static RE:n perusteella); :25 laskeutuminen
  TOIMII vs td_along 1067 m / 702 m kiitotie; :3 vanha päiväys; :13 väärät riviviitteet; :16
  "campain.go goodfown" ei ole olemassa; :42 "T0.1 valmis" ei ole määritelty missään. todo.md:ssä
  vanhentuneet: :250 JDYN, :320 6D-jumitus, :337 DET-luokitus, :401-402 1B 5/5. COCKPIT_SYSTEM.md ja
  HUD_ARCHITECTURE.md eivät ole olemassa koko repossa.
- [ ] E2 siemen 1234 ei pääty 540 s:ssä (toistaa STRIBASE #28 -chatteria) - selvitä lopetusehto.
  → 2026-12-16 --log (timeout 900): nav=5/5, pelaaja laskeutunut ja pysäköity (agl=2, ground=true),
  1 vihollinen F-18 elossa ja etääntyy (7.0 -> 7.9 km); done-ehto (mission_complete / _script_success
  / targets_left==0) ei täyty. Kysymys: pitäisikö alkuperäisen päättää tehtävä laskeutumiseen, kun
  maali jää eloon? Sama päätösluokka kuin chase break-off (käyttäjä).
  → 2026-12-20 [OBSERVED, --log s=1234, tmp/sprint_20261220/MISN-E2.out]: 900 s aikakatkaisu ilman
  MISSION OVERia. Tällä ajolla pelaaja EI laskeutunut vaan jäi loputtomaan kääntötaisteluun
  (aspect 61-66, lock=false, dist ~1.3 km, hull 100 %, nav 2/5, 4 vihollista elossa, korkeus ~6 km).
  Sama mekanismi kuin 6D/NO_RESULT-klusterin loputon jahtaus: autopilotti ei irtaudu voitottomasta
  kaartotaistelusta pysyvästi vaan palaa uudelleen. Vaatii käyttäjän päätöksen break-off-politiikasta.
- [x] Koko baselinen uusinta 2026-12-16b suodattimen kanssa: 33 success / 39 failed / 2 NO_RESULT
  (ennen 28/45/1). Parani: 1C, 5B, 5BB, BW, E3, F2, FX. Regressioi: 6B (success->failed), A1
  (success->NO_RESULT); E2 failed->NO_RESULT. A/B-testi: 6B onnistuu ilman suodatinta (tmp/ab_6B_nofilter.out)
  -> suodatin aiheuttaa 6B-regression. 6B:n maakohteet joita vanha ajo tuhosi olivat side=0
  (ABRAMS-G, ZSU-23, HANGAR3, RWYEXT18...). Kysymys: ovatko ne alkuperäisessä ystäviä vai vihollisia?
  side-byte ei ratkaise (AWACS side=1 ystävä, 6B-tankit side=0). Puolimalli on avoin ongelma.
- [x] Koko baselinen uusinta 2026-12-16c CAMP-luokittelulla: 17 success / 56 failed / 1 NO_RESULT.
  Kanaria vastasi: 1A/1B/E2 success, E3/5B/6B/11A failed, A1 NO_RESULT. Tulkinta: lasku ei ole
  luokitteluregressio - regressioajojen tappajat ovat camp=255 (esim. 13B ZSU-23 id=14 + MOBSAMLN
  id=17 ampuvat sim 19-20 s, 10B F-18 id=1, G3 F-16GRAY id=16) eli aitoja vihollisia, joita vanha
  build kohteli omina eivatka ne ampuneet. Camp-build on uskollisempi; success-luku on pelimittari,
  ei pariteettimittari. Jäljellä: taisteluselviytyminen (päätösluokka) ja 11A:n sentry.
  camp=0-osat: 132 kpl, pääosin tukikohdan lavasteita, 24:llä skriptislotti.
- [x] A1-regression A/B-testi samalla menetelmällä (suodatin pois -> aja A1) ja syyn luokittelu.
  → 2026-12-16 TEHTY: kopioidussa projektissa (C:/Windows/Temp/opencode/abgame, vain suodatin poistettu)
  A1 = success ilman suodatinta (tmp/ab_A1_nofilter.out) -> suodatin aiheuttaa myös A1:n regression,
  kuten 6B:n. Molemmat näyttävät olevan muuttunut taistelun kulku (6B:ssä kuoli F-16GRAY-ohjukseen,
  team=2), ei todistettu skriptiriippuvuus. Puolenmääritysmalli on edelleen avoin.
- [x] landing_guidance_test: 1 vika "terminal flare tracks the scripted A2 landing SPOT" - EI campista
  johtuva: TestRunway on 10 km pitkä, land_at 3000 m:ssä rajoittuu 300 m:n touchdown-rajoitukseen
  (flight_scene.gd:3258-3259, lisätty 15.12. mittausten perusteella) -> ero täsmälleen 7700 m.
  Vaatti päätöksen: kumpi on oikein, rajoitus vai testin odotus. Camp-muutoksen jälkeen 4/5
  sarjavikaa korjattu (synteettiset fixturet ilman camp-kenttää + int(null)); koko sarja ajetaan uudelleen.
  → 2026-12-20 [OBSERVED, Aja_Testit -Taydet 0]: landing_guidance_test menee nyt läpi (failures=0) -
  kohde vanhentunut, ei enää avoin.
- [x] autopilot_combat_test: 3 vikaa nopeassa sarjassa (2026-12-20) - "autopilot launches an in-range
  missile without manual lock" (missiles 0), "close-range heat seeker" (0) ja "bomb gate releases"
  (bombs=0). Syy: 18.12. muutos teki automaattisesta ampumisesta oletuksena pois (`--ap_fire`);
  testifixture ei asettanut lippua. Korjaus: `flight.ap_fire = true` testin fixtureen
  (game/tests/autopilot_combat_test.gd). Vahvistus: uusi ajo.
- [ ] @research-pelitesti 2026-12-18 (tmp/research_play_20261218/NOTES.md): flat-peli on aidosti pelattava
  päästä päähän demossa (menu -> intro -> tukikohta/keskustelut -> lento ohjaamoineen -> laskeutuminen ->
  debrief -> tallennus -> END OF DEMO), ei kaatumisia. Oikeat ongelmat: (a) lähestyminen ylittää
  kynnyksen ~1 km korkeana -> kosketus ~360 m kiitotien lopun jälkeen (--approach-tila sen sijaan
  osuu kiitotielle: threshold agl 2.5 m, td_along 43 m); (b) MISN-1A success vain 1/3 yrityksestä
  ikkunallisessa 4x-ajossa; (c) HUD:issa toistuva vihje-/radioteksi; (d) päävalikon otsikko leikkautuu.
  Testaamatta: VR/SBS, interaktiiviset valikkoklikit, G/T-tutkanäppäimet, F-22-ohjaamo, Continue, saven lataus.
- [x] AI-pilotin automaattinen ampuminen pois oletuksena (2026-12-18, käyttäjän havainto: "viholliskontaktin
  tullessa tekee pikaisen lennon ja ampuu ohjuksen automaattisesti - ei pitäisi"): uusi lippu `--ap_fire`;
  ilman sitä AI lentää ja väistää mutta ei laukaise aseita (ilmataistelu, AGM, pommi). Lisäksi standby-
  vihollinen ei enää osallistu taisteluun ennen skenaarion aktivointia (_enemy_ai). Todiste:
  mission_end_to_end_test exit0/failures0; MISN-1A s=1234 success sekä --ap_fire että ilman
  (tmp/apfire_check_20261218/). HUOM: vanhat baseline-lukemat ajettiin automaattiampumisella -
  uudet ajot eivät ole suoraan vertailukelpoisia ilman --ap_fire-lippua.
- [ ] F-16-ohjaamon kattavuus: MFD-sivut AARD/AGRD/GCAM puuttuvat (data on CKPT:ssä) ja MFD-sivujen
  vaihto puuttuu; MWRN:n alkuperäiset kehykset purettu mutta ei kytketty (proseduraalinen paneeli);
  HUD piirretään proseduraalisesti vaikka GHUD-grafiikka on purettu. (VIRTUAL_COCKPIT / COCKPIT-raportti.)
- [ ] F-16/F-22 ohjaamomallit: käyttäjä kertoi epävirallisista avoimen lähdekoodin ohjaamomalleista -
  odottaa lähdettä (URL/tiedostot); F-16 ensisijainen.
- [ ] a5:n TOINEN SPOT -operandi: alkuperäinen välittää +0x88:lle kaksi vektoriparia (extra [bp+0xE]
  ensin, sitten pääarg [bp-2]; COCKPIT_DOS_SPEC 8.2). Portti tallentaa `extra`-kentän _actions-rakenteeseen
  mutta reitittää vain `arg`-SPOTin. Semantiikka on OPEN, kunnes +0x88:n runko saadaan ajonaikaisesti -
  ei arvata. Siihen asti: älä muuta lentorataa, mutta pidä data tallessa.
- [ ] COCKPIT_DOS_SPEC (docs/COCKPIT_DOS_SPEC.md, 2026-12-18): 9 toteutusvaatimusta + 19 OPEN-kohtaa.
  Portissa jo tehty: CKPT-datalähtöisyys, 3D-kuoppa, camp-pohjainen SCNE-osittelu. Seuraavaksi toteutettava
  järjestyksessä: (a) MONI-ikkunat INFO/SPOT-datasta (115x95 @ ('L',0,105)/('R',205,105), sisäruutu
  80x66 @ (17,121)/(222,121)); (b) INST-rectit INFO-sanoista (RAWS sanat 10-13, ALTI/AIRS 0-5, MWRN
  paneelit 0-3 ja 4-7, 3 kehystä/paneeli); (c) HUD.IFF LARG/SMAL 17 sprite-elementtiä + TTAG-tekstit.
- [ ] Dokumenttien yliväitteet @research-ajon perusteella (korjaa myöhemmin): PROJECT_STATUS_NOW #13
  laskeutuminen otsikkona TOIMII vaikka rivin oma sulku kumoaa sen; "Ei yhtään avoimia vikoja"
  ristiriidassa saman tiedoston myöhempien osioiden kanssa; VIRTUAL_COCKPIT: ANN/MWRN-paneelia ei näy
  oletusohjaamossa (vain --cockpit=3d). P0-matriisi on 2026-12-07-datoitu ja aliarvioi portin toiminnallisuutta
  (ei DOS-pariteettia yhä).
- [ ] MISN-11A: viimeinen skriptitason epäonnistuja ("Mission failed" -radio) - aja --log ja seuraa
  var-ketjua kuten E2:ssa.
  → 2026-12-16: ketju todistettu: AWACS (id=17, side=1) on alkuperäisessä suojeltava sentry
  ("Defend sentry" -teksti; sen menetys ajaa destroyed-slotti 7 -> var4=1 -> STRIBASE lohko 1 ->
  "Mission failed"; vihollisen F-18 AI viittaa siihen a7:llä). Portti luokittelee sen viholliseksi
  (team=2), koska side=1 != pelaajan 0, ja autopilotti ampui sen (SLOT t=1946.2). Juuri: mikä
  alkuperäisessä ratkaisee puolen (TEAM-chunk? side-merkitys?). MISSION_PLAYABLE §27.
  → 2026-12-20 [OBSERVED, --log-ajo s=1234, tmp/sprint_20261220/MISN-11A.out]: LUOKITTELU ON NYT OIKEIN -
  SPWN t=729.0 team=1 side=1 model=AWACS (camp-pohjainen IFF, ei enää team=2). Jäljellä oleva ongelma:
  AWACS tuhoutuu t=769.5 (40 s syntymästä, SLOT destroyed part_id=17 block=7) -> var4=1 -> Mission failed.
  Autopilotti ei puolustanut sentryä: nav=0/2 ("Defend sentry: missed", "Return to base: missed").
  Tämä on AI-politiikan puute (ei luokitteluvirhe) - vaatii päätöksen kuinka aggressiivisesti
  autopilotin pitää suojella omaa sentryä.
- [x] TEAM-chunkin merkitys alkuperäisessä: portti ei lue sitä lainkaan. Arvot: 1A [1,0,2],
  E2 [0,1], E3 [18,19], 11A [18,19]. Selvitä STRIKE.EXE:stä, mihin kenttää käytetään (REA).
  → 2026-12-16 [REVERSED, osittain]: STRIKE.EXE 0xb1401 (MZ-kuvassa, ei overlay): TEAM luetaan
  mission-structiin +0x74; lukumäärä = chunkin koko / 2 (tallennetaan +0x84), max 8 (virheilmoitus
  0x9016 jos > 8). PART:n side-byte on siis todennäköisesti TEAM-taulukon indeksi, ei suora
  ystävä/vihollinen. Silti: 1A:ssa C-130 ja MiGit jakavat side=1 -> TEAM ei yksin erottele puolia;
  lopullinen ystävä/vihollinen-määritys on yhä OPEN.
- [ ] Perustason skriptitason epäonnistumiset (7: 11A 1C 5B 5BB BW E2 E3): selvitä syy --log-ajolla
  (E2/E3 ensin - ne epäonnistuvat jo ~223 s kohdalla; 1C nav 3/3 hull 35%; 5B/5BB nav 2/2; 11A nav 1/2).
  PASS = syy tunnistettu ja luokiteltu (alkuperäisen skriptin tarkoittama vs portin VM/tulkintavirhe);
  BW on jo selitetty (oman skriptin epäonnistuminen). Odottaa 1x-parin valmistumista (yksi raskas ajo).
- [x] Puuttuvat todisteartefaktit (jos tarvitaan uudelleen): tmp/repeatability, tmp/team_fix, tmp/leave_once_repeat,
  tmp/onleave_fix, tmp/testit, tmp/headless_audit, shots/ - viitattu mutta ei repossa; aja uudelleen ja tallenna.
  → 2026-12-20 [OBSERVED]: artefaktit OVAT olemassa tmp/-hakemistossa (repeatability 11, team_fix 9,
  leave_once_repeat 21, onleave_fix 7, testit 725, headless_audit 1 tiedostoa). Ne eivät ole repossa
  tarkoituksella (.gitignore: tmp/* sisältää alkuperäispelin tekstiä) - ei uudelleenajoa.
- [ ] Kysymysjono kanavalle (odottaa: batchit 7-10 vastaamatta, max 1 batch/tunti): chase break-off päätös,
  SAM-letaalisuus 8A/8B/8C, kysymysten jatko vs vastausten odotus, auditin laajuus (vain tehtäväkelpoisuus
  vai koko repon väitekanta).
- [x] Auditointi osa 2 (@research 2026-12-15) - MISSION_PLAYABLE-dokumentin korjattavat kohdat:
  → 2026-12-20 [OBSERVED, dokumentin luku]: suurin osa alla olevista oli jo korjattu dokumenttiin
  - tarkistettu: four conditions (§6, rivi 186-195), AREA entry [HYPOTHESIS] (:217), MISN-14A
  DISPROVED (:422), threshold 1a3 vs 1a8 (:683-684), @5-kommentti (flight_scene.gd:446-450),
  MISN-5B vain "Mission failed" -listassa (:403), sink cap 6.0 (:687), determinismi/identical
  runs (:377-379, :796, :877), LAND_REPORT td_along/td_spd/rollout/decel (flight_scene.gd:4833).
  Jäljellä oikeasti: C1/C2/C7 N=1 -päätösten toisto 3x ja BW:n omistajuus (block-numerot).
  - :178-182 "four conditions": reitti ei ole pakollinen kun targets_left()==0 (flight_scene.gd:4612) -> korjaa lause.
  - :202-205 "DOS original used AREA entry": merkitse [HYPOTHESIS] (HEADLESS_AUDIT:171-173 sanoo OPEN).
  - :407-408 MISN-14A "not combat": DISPROVED - 26 x DMG 6.0 -hittiä ap=land-tilassa (tmp/all_flights/MISN-14A.out).
  - :698-700 "touches down near the threshold": DISPROVED - viimeinen ilmaanäyte along=1543, agl=4 (1a8).
  - :704-707 rullausjako "matches": mitattu rullaus ~1.2 km (ei 1.6); lisää LAND_REPORTiin touchdown-piste ja
    hidastuvuus, jotta jako on mitattavissa.
  - :388-389 MISN-5B kahdesti failed-listoilla (Aircraft lost -lista on 15, ei 16).
  - :656-659 threshold-luvut ovat 1a3:sta (h=979.1) eivät 1a8:sta (h=964.3).
  - §4/§12 @5-tila vanhentunut vs §16 ja nykykoodi (flight_scene.gd:1406-1415).
  - §23 sisäiset ristiriidat: sink cap 4.5 vs 6.0; nopeustavoitteet 145/115 vs 120/95/85 - merkitse ylikirjoitetuiksi.
  - B2/B3: reg0=success/reg1=payment on portin valinta, ei todistettu alkuperäinen - merkitse [HYPOTHESIS].
  - B6 "identical runs": päätelty samasta lentoajasta; vaatii per-step hashin (P2).
  - C1/C2/C7 N=1-päätökset (on_leave revert, team-IFF-taulukko, laskeutumisen 100 m/s) - toista 3x ennen keep/revert.
  - flight_scene.gd:435-444 kommentti väittää @5-lohkojen ajautuvan globaalina, vaikka koodi lisää ne used-settiin.
  - [x] Vanhentuneet riviviittaukset dokumentissa korjattu 2026-12-16 (flight_scene.gd: _ready 198, _setup_mission 351,
    _spawn_part 461, _update_scenes 1397, _script_tick 859, vm_action_done 1318, _check_mission 4766,
    _end_mission 4684).
  - Census-luvut 113/76 ja BW:n omistajuus: [x] census ajettu 2026-12-16 kaikelle 46 MISN-tiedostolle
    (tmp/misn_raw, tulos tmp/misn_corpus_stats_20261216.txt): 54 unreferenced / 35 control ops -
    dokumentin 113/76 EI toistu, korpus määriteltava uudelleen. [ ] BW:n omistajuus: aja
    tmp/block_owners.py MISN-BW.IFF:lle kun block-numerot tiedossa.
    → 2026-12-20 [OBSERVED]: mission_chain MISN-BW - lohkot 2-3 tehtävänlaajuisia; block_owners:
    lohko 2 <- SCNE 1 on_update, lohko 3 <- ei viitettä = aito globaali (ajetaan joka tikki).

Huom: matriisin perustaso 2026-12-14: 36 success / 5 incomplete / 20 failed / 13 NO_RESULT (74 lentoa).
→ 2026-12-21 uusi headless-matriisi (44 tehtävää, 1 ajo/siemen 11, --ap_fire --auto_loadout
--timeout=900; tmp/matrix_20261221/summary.csv): **31 success / 13 failed / 0 incomplete**.
Epäonnistuneet: 10C, 11X, 14A, 4A, 6A, 6D, 6X, 7A, 7D, 8A, 8B, 8X ("Aircraft lost") ja
11A ("Mission failed", sentry). Syyt: 8A kuoli kahteen SAM-osumaan (90+90, sama hetki) -
SAM-letaalisuus on käyttäjäpäätös; 6D kuoli F-16GRAYn tykkiin (80+80) ilmataistelussa.
Läheltä piti: 3A 20 %, 3B 30 %, 7C 30 %, 13B 76 %. Toistot siemenillä 22 ja 33 käynnissä,
jotta selviää mitkä ovat pysyviä ja mitkä satunnaisia.
→ 2026-12-21 siemen 22 valmis: **26 success / 18 failed** (joista 9AA incomplete -
laskeutui, mutta tavoitteet kesken; muut "Aircraft lost" / 11A sentry).
Verrattuna siemeneen 11 (31/44) vaihtelu on suurta: esim. 14A ja 4A onnistuivat nyt,
kun 3B, 6B ja 8C epäonnistuivat. Siemen 33 ajetaan uudelleen (edellinen ajo katkesi
aikarajaan 11 tehtävän jälkeen).
→ 2026-12-21 uusinta-ajo samoille 13 epäonnistuneelle siemenellä 11 nykykoodilla
(tmp/matrix_20261221_retry_s11): **5 muuttui onnistumiseksi** (10C, 11X, 6A, 6D, 6X;
6X runko 88 %), **8 pysyi epäonnistuneena** (11A sentry, 14A, 4A, 7A, 7D, 8A, 8B, 8X -
kaikki "Aircraft lost"). Huom: sama siemen antoi aiemmassa matriisissa eri tuloksen, joten
kaikki ajo ei ole täysin determinististä tai muutokset (CM-alue) vaikuttivat - yksittäinen
ajo ei riitä päätökseen.
→ 2026-12-21 retry2 (samat 8, maamaaliammunnan jälkeen): kaikki 8 yhä failed, lentoaika
IDENTTINEN retry1:n kanssa (esim. 8A 4:10, 8B 5:20) -> ajot ovat deterministisiä samalla
koodilla+siemenellä; aiempi ero matriisiin tuli koodimuutoksista (CM-korjaus), ei sattumasta.
8A:n kuolinsyy vaihtui SAM-omuksista (90+90) F-16GRAYn ohjuksiin (80+70) CM-korjauksen
jälkeen, mutta tulos pysyi samana.

## Istuntopäiväkirja 2026-12-20 (10 h -sprint, autonominen)

Tavoite: käydä läpi todo ilman käyttäjää. Kaikki tässä osiossa tehdyt asiat on
tarkistettu ajamalla (ei pelkkiä väitteitä).

- [x] Nopea testisarja (`Aja_Testit.ps1 -Taydet 0`): 2 vikaa löytyi ja korjattiin.
  - `autopilot_combat_test` (3 vikaa): fixture ei asettanut `ap_fire`-lippua, joka
    tuli 18.12. oletuksena pois. Korjaus `flight.ap_fire = true` testiin. Vahvistettu: failures=0.
  - `hud_attachment_test` (JUMI): `alti_label` poistettiin tarkoituksella 19.12.
    (AnalogDial piirtää numerot itse alkuperäiskiekolle). Testi odotti sitä ja
    kaatui nulliin -> jumi. Korjattu: tarkistaa gauge-pinnat materialeista,
    käyttää `face_alti`-solmua labelin sijaan. Vahvistettu: failures=0.
- [x] `landing_guidance_test`: menee nykyään läpi - todo-kohta vanhentunut.
- [x] Auditointi osa 2: pääosa kohteista oli jo korjattu MISSION_PLAYABLE-dokumenttiin
  (ks. merkintä yllä).
- [x] `PROJECT_STATUS_NOW.md`: korjattu yliväitteet - päiväys/build, laskeutuminen TOIMII -> OSITTAIN,
  olematon `campain.go goodfown` poistettu, "Ei yhtään" rajattu yksikkösarjaan, T0.1 merkitty
  määrittelemättömäksi.
- [x] `dokumentaatio.txt` generoitu uudelleen (`tools/rebuild_dokumentaatio.py`): 168 lähdettä, 1,64 MB.
- [ ] MISN-11A / E2 --log-ajot käynnissä (tmp/sprint_20261220/).
  → 2026-12-20 [OBSERVED]: 11A = Mission failed (AWACS tuhoutui, sentry ei suojeltu; luokittelu nyt oikein).
  E2 = 900 s timeout (loputon kääntötaistelu). Molemmat kirjattu omiin kohtiinsa yllä.
- [x] Täysi testisarja lennoilla (`-Taydet 3`): 0 vikaa, MISN-1A 3/3 success.
- [x] Hidas sarja (`-Hitaat`): `all_missions_test` 0 vikaa. `cockpit_mission_sweep` jumittui
  (vanhentunut `FlightScene.COCKPIT_MODELS` -viittaus; mappaus siirretty cockpit_profile.gd:hen).
  Korjattu testi käyttämään `CockpitProfile.get_profile_static()`; vahvistettu 0 vikaa.
- [x] Käyttäjän päätökset 2026-12-20 ja niiden toteutus:
  1. Break-off: ÄLYKKÄÄMPI UUDELLEENLIITTYMINEN - `_autopilot`: liity takaisin vain jos nopeus > 170 m/s
     ja aspekti < 60°; muuten jatka irtautumista, ja 3 hedelmättömän yrityksen jälkeen siirry
     maakohteisiin/reitille/laskuun (`_ap_extend_count`).
  2. E2-lopetusehto: laskeutuminen päättää lennon skriptin tulokseen - 10 s maassa -varmistus
     (`_ground_time`), ei enää loputonta odotusta.
  3. Sentry-suojelu: `_threatens_friendly` priorisoi viholliset, jotka skripti käskee omien koneiden
     kimppuun (kattaa AWACSin, ei vain saattueen).
  4. SAM-letaalisuus: paranna väistöä - beam ohjuksen omaan lentorataan nähden + lähi-pystyerotus
     maaston rajoissa (60° pankkiraja säilyy).
  5. Toistokynnys: 3 ajoa onnistumiselle / 5 epäonnistumiselle, siemenet 11/22/33
     (docs/ORACLE_TESTING_PROTOCOL.md).
  Vahvistus: nopea testisarja uudelleenajossa; 11A/E2 ajetaan uudelleen päätösten jälkeen.
  → 2026-12-20 uusinta-ajot (s=1234):
  - MISN-11A-2: AWACSia EI spawnattu koko ajossa (autopilotti kulki eri reittiä), ei SLOT part_id=17 -
    suojelun toimivuutta ei voi vielä todeta. Ajo päättyi 900 s timeoutiin (nav 1/2, ei MISSION OVER).
  - MISN-11A s=22 [OBSERVED]: AWACS syntyy t=788.4 (team=1, oikein) mutta tuhoutuu t=828.4 (40 s) ->
    Mission failed ("Defend sentry: missed"). Prioriteettilisä +15 km ei auta, koska autopilotti on
    kaukana eikä reittiä seurata: sama fight-vs-route-ongelma kuin E2:ssa.
  - MISN-E2-2: yhä 900 s timeout; pelaaja ajautui jälleen kaukaiseen kääntötaisteluun. "Älykäs
    uudelleenliittyminen" koski vain lähitaistelua (<=2,5 km) - kaukainen 7 km:n jahtaus alkoi aina
    uudelleen irtautumisen jälkeen.
  → 2026-12-20 jatko: reittiprioriteetti irtautumisen jälkeen (`_ap_route_priority_until`, 120 s) -
  kaukaista vihollista (>3 km) ei valita, jos ei lähene (closure < 150 m/s). Testit: koko sarja 0 vikaa;
  E2-3 ajo: yhä 900 s timeout, lopputila TÄSMÄLLEEN sama kuin E2-2 (deterministinen; etäisyys 7038 m,
  nav 2/5, F-4 aspect 96) - muutos ei osu tähän vaiheeseen, jossa kiinniottokulma on suuri.
  Tilanne 3/5 epäonnistumista (E2, E2-2, E2-3) - toistosäännön mukaan vaaditaan 5 ennen "rikki"-tuomiota.
  → 2026-12-20 toistot siemenillä 11 ja 22: molemmat 900 s timeout (s=11: hull 64 %, nav 1/5;
  s=22: hull 100 %, nav 2/5). Yhteensä 5/5 ei-onnistunutta -> toistosäännön mukaan E2 = RIKKI.
  Yhteinen piirre kaikissa: loputon jahtaus 5-7 km:ssä, 4-5 vihollista elossa, ei MISSION OVERia.
  Tämä on autopilotin AI-politiikan raja, ei tehtävädatan bugi - vaatii isomman AI-työn.
  → 2026-12-20 reittivahti (route guard) lisätty: kaukaista (>6 km) vihollista ei jahdata, kun
  reittipiste on kesken. Ensimmäinen versio käytti pelaajan omaa sulkeutumisnopeutta -> ei
  vaikutusta (E2 s22, 11A s22: yhä timeout). Tarkennettu: ratkaisee VIHOLLISEN oma
  sulkeutumisnopeus (<100 m/s = ei tule meitä kohti -> reitti). Testit vihreät.
  → 2026-12-20 tarkennetun reittivahdin ajot (s=22): E2 = yhä timeout, TÄSMÄLLEEN sama lopputila;
  11A = yhä timeout, nav 1/2, ei AWACS-spawnia. Johtopäätös: reittivahti ei riitä - yhteinen
  juurisyy vaatii isomman AI-suunnittelun (esim. tehtävävaihetietoisuus), ei enää pieniä kikkailuja.
  E2 = RIKKI (5/5), 11A = 4/5 ei-onnistunut (tarvitaan 1 ajo lisää tuomioon).
  → 2026-12-20 KÄYTTÄJÄN TARKENNUS: autopilotti on vain testiväline, jonka pitää saada kaikki
  lentotehtävät suoritettua ja haara­tarkastettua - ei taisteleva AI. Toteutettu "mission-first"
  -suojavahti: reitin ollessa kesken vihollista jahdataan vain jos se on tehtävän maali, uhkaa
  omaa konetta tai tulee itseään kohti (<2 km / sulkeutuu). Testit vihreät; ajot käynnissä.
  [x] Kampanjan epäonnistumishaarojen tarkastus: uusi `--campaign_flight_timeout=S` (main.gd) -
  lyhentää pakotetun epäonnistumisen odotuksen 180 s:sta; `campaign_auto` etenee sen jälkeen
  epäonnistumislinjaa pitkin. Mahdollistaa haarojen läpikäynnin ilman pitkiä odotuksia.
  → 2026-12-20 mission-first -ajot: MISN-11A s=22 = AWACS syntyy t=788.4 ja tuhoutuu t=828.4
  (sama kuin ennen) -> Mission failed. 11A = 5/5 ei-onnistunut -> RIKKI toistosäännön mukaan.
  Havainto: pelaaja poistui area 1:stä (SCENE_LEAVE sim 736.8) juuri ennen AWACSin syntymää
  (t=729) - pelkkä reitin seuraaminen ei viivytä aluetta puolustamaan.
  → 2026-12-20 JUURISYY LÖYTYI: ajoissa ei ollut `--ap_fire`-lippua, joten autopilotti EI AMPUNUT
  lainkaan (18.12. tehty oletus). Loputon jahtaus selittyy sillä - se ei voinut tuhota maalia.
  Uudet ajot E2 ja 11A `--ap_fire`-lipulla käynnissä. Lisäksi tykkitaisteluun: corner speed
  (< 2,5 km: throttle 0,75 / AB vain < 165 m/s) ja irtautuminen vain kun nokka on kaukana
  (ang > 0,5 rad) - testit vihreät.
  → 2026-12-20 `--ap_fire`-ajot (s=22, speed=2, timeout 1800):
  - E2: 900 s kohdalla vihollisia enää 1 elossa (aiemmin 4-5) - autopilotti ampui ne alas;
    viimeinen F-4 lukittuna hp 20. Pitkä ajo käynnissä.
  - 11A: "Defend sentry: reached" (reitti eteni!), mutta AWACS tuhoutui t=682.2 (47 s syntymästä)
    -> Mission failed. Viholliset ehtivät tappaa sentryn nopeammin kuin autopilotti ehtii torjua.
  → 2026-12-20 E2 pitkä ajo (speed=2, 3600 s sim = 1 h peliaikaa): EI yhä MISSION OVERia - timeout.
  Lopputila: runko 30 %, 3 vihollista elossa, nav 2/5. Autopilotti tuhoaa osan mutta ei saa
  tehtävää valmiiksi edes tunnissa. E2 = RIKKI (6+ ei-onnistumista). Lisäksi ohjuslauisun
  kartio löysätty 0,35 -> 0,5 rad (hakupään hakuympyrä); testit vihreät.
  → 2026-12-20 `--auto_loadout` (tehtävän mukaan paras kuorma, muut oletukset säilyvät):
  E2 = nav 3/5 (paras tähän mennessä), runko 100 %, 1 vihollinen jäljellä, yhä timeout 3600 s.
  11A = timeout, nav 1/2, ei AWACS-spawnia. Molemmat ajossa uudelleen speed=4 / timeout 3600.
  → 2026-12-20 11A speed=4: AWACS syntyi t=1276.9 ja tuhoutui t=1308.7 (32 s) -> Mission failed.
  Toistuva kuvio: sentry kuolee 30-47 s syntymästä kaikissa ajoissa, joissa se spawnaa.
  11A = RIKKI toistosäännön mukaan (kaikki ajot ei-onnistuneita; osassa AWACSia ei edes tavoiteta).
  → 2026-12-20 lopulliset ajot nykyisellä AI:lla (ap_fire + auto_loadout + speed 4): s=11:
  AWACS t=768.1 tuhoutui t=816.8 (49 s); s=33: AWACS t=908.9 tuhoutui t=970.5 (62 s). Molemmat
  Mission failed. Vahvistus: 11A ei onnistu nykyisellä lento-AI:lla - sentry tuhoutuu aina ennen
  kuin autopilotti ehtii paikalle. Ainoa kehityssuunta: AI, joka jää puolustamaan sentryä.
  → 2026-12-20 asetutkinta (käyttäjä): pisin ohjus = AMRAAM (AIM-120) 16 km (muut: AGM-65 10,
  SA-2 9, SA-6 8, AIM-9 7). Kantama riittäisi periaatteessa, mutta pullonkaula on lukitus/paikalla
  olo, ei kantama. Tehtäväkuvaus todistaa, että 11A on PUOLUSTUSTEHTÄVÄ (radio: "defend the
  San Franciscan AWACS"; AWACS = saatettava), EI käsikirjoitettu häviö -> skriptiä ei muuteta.
  Suojeluprioriteettia laajennettu (vihollinen < 8 km omasta koneesta), mutta ajo s=22 speed=4:
  AWACS t=922.2 -> tuhoutui t=954.0 (32 s) -> Mission failed. Johtopäätös: tarvitaan escort/
  guard-käyttäytyminen (pysy saatettavan lähellä), jotta ehtii torjua - ei enää pieniä muutoksia.
  → 2026-12-20 escort/guard toteutettu (`_guarded_friendly`): uhatun oman koneen luo lennetään,
  jos etäisyys > 4 km. Ajo s=22: guard toimi (8,2 -> 6,8 km AWACSin luo), AWACS säilyi t=1490 asti
  (paras!) mutta tuhoutui silti. Syy: ilmaohjuslaukaisun kartio (0,5 rad) ei täyttynyt ajoissa.
  Löysätty guard-tilassa 0,9 rad:iin (AMRAAM on fire-and-forget, 16 km). Uusi ajo: AWACS t=885.9
  -> tuhoutui t=942.9 (57 s) -> Mission failed.
  TILANNE: 11A ei vieläkään läpäistävissä AI:lla. AWACSin elinikä vaihtelee 30-60 s (kerran 1490 s).
  Seuraava iso askel olisi AI, joka jää pysyvästi sentryn viereen (ei vain lennä sinne kerran) ja
  priorisoi sen välittömät hyökkääjät. Kaikki muutokset testattu (0 vikaa) ja committoitu.
  → 2026-12-20 guard4 (tarkennettu: vain skripti-kriittiset koneet, >1 skriptilohko): AWACS
  spawn t=1623.5, tuhoutui t=1674.7 (51 s) -> Mission failed ("Defend sentry: reached").
  Guard pitää AI:n lähellä (guard-hold-rivit), mutta vihollisia on liikaa/liian lähellä -
  AWACS kuolee silti. 11A = RIKKI (kaikki ajot).
  → 2026-12-20 guard-aikarajaus: MISN-1A:n 3 lentoa jäi jumiin guardiin (F-16des "vartiointi"
  1500+ s, etäisyys kasvoi 5 -> 16 km, nav 2/4, timeout) - 1/3 läpi. Korjaus
  `_guarded_friendly`: yksi guard-jakso enintään 120 s, sitten 240 s tauko reitille.
  Uusi ajo: 3/3 onnistui (runko 100 %), yksikkötestit 0 vikaa.
  → 2026-12-20 11A s=11 (--ap_fire --auto_loadout, timeout 1200): MISSION OVER result=failed
  "Mission failed." sim~969 s. Sentry-kohtaus 5 saapui sim 872.2, "Mission failed" ~950 ->
  AWACS eli ~80 s. Pelaaja: 5 ilmavoittoa, 27 ohjusta ammuttu, runko 100 %, polttoaine 0 %.
  "Defend sentry: reached", "Return to base: missed". 11A = RIKKI yhä.
  → 2026-12-20 E2 speed=4, timeout 3600: **SUCCESS** - MISSION OVER result=success "Landed at base."
  (nav 5/5, runko 100 %, sim ~2316 s). E2 ON siis suoritettavissa: tarvitaan --ap_fire,
  --auto_loadout ja riittävä sim-aika. Huom: sama siemen eri nopeudella (speed 2 vs 4) antoi eri
  tuloksen -> nopeus vaikuttaa ajoon (ei täysin deterministinen nopeuden yli).
  Toistot siemenillä 11 ja 33 käynnissä (3/5-sääntö: tarvitaan 3 onnistumista).
  → 2026-12-20 toistot (speed=4): s=11 = timeout 14414 s (nav 5/5, runko 100 %, ei MISSION OVERia);
  s=33 = timeout 14414 s, mutta `VMSET reg0=1` - skripti asetti onnistumisrekisterin lopussa, ja
  ajo jatkui silti (mahd. aktiivinen reittitoiminto estää laskuun siirtymisen).
  LOPPULUOKITUS E2: **OSITTAIN** - 1/3 onnistumista todistettuna (s=22), 2 ei-onnistunutta.
  Ei "toimii" (vaatii 3) eikä enää täysin "rikki" (yksi todistettu läpäisy).

- [x] 3D-ohjaamo laajennettu DOS-moduuleilla: ALT/KTS-analogimittarit, ICP/UFC-näyttö ja ANN-varoituspaneeli (`f16_3d_cockpit.gd`). `AnalogDial`-asteikko korjattu: kierto ala-vasemmalta huipun kautta ala-oikealle (aukko alhaalla) ja kello mahtuu viewporttiin. Testi kattaa uudet solmut + 9 framebufferia.
- [x] Photo-ohjaamo: paneeliin aidot läpinäkyvät reiät (`gen_f16_panel.py` RGBA) ja live-mittarit upotettu paneelin TAAKSE (priority 60 < 100, syvyyskompensointi). Face–hole-ero 0,0 px (`game/tools/photo_layout_probe.gd`). HUD-lasi prioriteetilla 110 näkyy paneelin päällä (oli piilossa, max priority 127). Instrumenttieditori ei photo-tilassa ohita rei'itystä. `StoresDisplay`-laskurit eivät enää valu viewportin ulkopuolelle (oikealle tasaus ilman leveyttä).
- [x] `all_missions_test`: liittolaisuus tarkistetaan nyt `camp`-bytestä `side`-byten sijaan (doktriini §28; uusi `part_camp`-meta). Tulos 0 vikaa (oli 20: GAUNTLET, 12B, 14A, 5BB, 5C, A2, F3, G3).
- [x] Läpipeluu ikkunallisena 4x-nopeudella (`--shot_stages`): koko MID1-kampanja läpi, huonekuvat joka vaiheesta, `CAMPAIGN COMPLETE stage=21/49 game_over=255` (rahat loppu = demokampanjan loppu). Kaikki lennot laskeutuivat (`LAND_REPORT home=true`). `MISN-1C_DEBUG`-tulva rajattu `--log`-lippuun.
- [ ] Headless-kampanjasavu (`Aja_Testit.ps1 -CampaignSweep`, MID1-demo): 2026-12-20 ajo
  keskeytyi stage 4:n lennon vahtikoiran pakotukseen (`CAMPAIGN FLIGHT TIMEOUT stage=4`);
  kampanja eteni silti stage 17 asti, mutta stage 4:n lento ei päättynyt itse
  (nav=2/2, runko 20 %, elossa, vihollisia jäljellä - autopilotti ei siirtynyt laskuun).
  Sama ilmiö myös stageilla 1 ja 2 (`forcing failed`). Ajo ei ole deterministinen
  (ei `--seed`-lippua). Guard-aikarajaus ei liity tähän (lokissa 0 guard-riviä).
  → 2026-12-20 siemennetty ajo (--seed=11 --ap_debug): sama kuvio toistui - timeoutit
  vaiheissa 0/1/2/4/6/8, vain vaihe 7 laskeutui itsestään. Juurisyy: kamppanjasavu ei
  välitä `--ap_fire`-lippua, joten autopilotti ei ammu ohjuksia lainkaan (oletus pois
  päätöksellä 2026-12-18) - MIG-21/MIRAGE-jahtausta ei voi ratkaista, ja lento jatkuu
  kunnes vahtikoira pakottaa. Korjaus: `--ap_fire` lisätty CampaignSweep-argumentteihin
  (Aja_Testit.ps1); uusi ajo käynnissä.
  → 2026-12-20 korjauksen jälkeen: **PASS** - `campaign_sweep exit=4 max_stage=18
  stage4_watchdog=0 complete=0` (0 vikaa koko sarjassa). Stage 4 läpäistiin ilman
  vahtikoiran pakotusta. `complete=0`: kampanja ei saavuttanut "CAMPAIGN COMPLETE" -riviä
  tässä ajossa (max_stage 18), mutta testin kriteeri (stage >= 5 ilman stage 4 -pakotusta)
  täyttyi.
  → 2026-12-20 toistot 2 ja 3 (sama komento): **PASS** molemmat - max_stage 18 ja 19,
  stage4_watchdog=0, 0 vikaa. Yhteensä **3/3 onnistumista** korjauksen jälkeen ->
  kampanjasavu TOIMII (protokollan toistokynnys täyttyi). `exit=4` = koko ajon
  aikakatkaisu (main.gd:907), ei lennon epäonnistuminen.
- [x] Autopilotti: kova stall-vahti jyrkälle nousulle, 90 s lukoton kääntötaistelu → 20 s irtautuminen + uudelleenliittyminen, saapuva ohjus → väistö (beam) + vastatoimet. MISN-6D: failed → **success** (aiempi kuolema sim 3189 kääntötaisteluun). Koko sarja vihreä: 61/61 + loppulahestyminen + 3/3 täyttä MISN-1A-lentoa.
- [x] A/B-varmistus: MISN-13B "Aircraft lost" toistuu myös ilman tämän päivän muutoksia → ei regressio (perustaso on vanhemmasta työpuusta).
- [x] `main.gd`: uusi `--shot_stages=DIR` (huonekuvaus: stage + base-näyttö + keskustelu + lento), ikkunallisen `--campaign_auto`-ajon lopetus kampanjan päättyessä, 5 min lentokohtainen watchdog ja juuttumispoistuma. Dokumentoitu `docs/DEVELOPMENT_TOOLS.md`:ssä.
