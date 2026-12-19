# Headless-auditointi 2026-12-11 – PROG/GAMEFLOW/REQU/SPOT

Tämä on headless-reverse-engineering -kierros: kaikki mittaukset tehtiin
ilman DOSBox-ajoa, portin omilla parserilla (`sc_mission.gd`,
`sc_gameflow.gd`, `mission_vm.gd`, `campaign.gd`) pelaajan omasta
asennusdatasta sekä paikallisesta `STRIKE.EXE`-disassemblydumpista
(`docs/DEKOMPILU/STRIKE.EXE.asm`, ei versionhallinnassa) ja
libRealSpace-rekonstruktiosta (`tools/librealspace/`).

Työkalu ja sen koko tulosraportti:

```
Godot --headless --path game --script res://tools/headless_audit.gd
  -- --dir=C:/AI_Projektit/SC-REFORGED
-> tmp/headless_audit/audit.md   (AUDIT ... -yhteenvetorivit lokiin)
```

Regressiotestit: `game/tests/prog_coverage_test.gd`,
`game/tests/gameflow_coverage_test.gd` (mukana `Aja_Testit.ps1`-listalla).

Luokittelu (kuten muissakin asiakirjoissa): TODISTE / HAVAINTO / TULKINTA /
HYPOTEESI / OLETUS / OPEN / SPECIFIKAATIO. **Tämä dokumentti mittaa portin
puolen; DOS-käyttäytyminen on OPEN, ellei lähde erikseen mainita.**
PASS-tasoista 1:1-pariteettia ei väitetä missään alla olevassa kohdassa.

## 1. PROG-opkoodikattavuus (TODISTE datasta + koodista)

Union `sc.missions()` (77 pelattavaa) + kaikki `MISSIONS/*.IFF` =
**81 tiedostoa, 8978 käskyä**. Jokainen datassa esiintyvä opkoodi on nyt
käsitelty `mission_vm.gd`:ssä luokittain:

| Luokka | Käskyjä | Eri opkoodeja |
|---|---:|---:|
| match (core) | 6623 | 44 |
| match (action dispatch) | 1536 | 16 |
| match (vm_global: 94/99/c0/d0/b6–b9/be) | 446 | 8 |
| `09` extra-arg -merkki | 243 | 1 |
| `a6` route-data (parseri lukee, VM no-op) | 118 | 1 |
| `35`/`38` no-op (jaettu hyppytaulukon exit `0xe5d`) | 12 | 2 |
| **Yhteensä** | **8978** | **72** |

**Tuntemattomia opkoodeja: 0** (`prog_coverage_test` valvoo tätä; aiemmin
VM ohitti tuntemattomat äänettömästi).

### Uudet löydökset tällä kierroksella

- **`0x15` (1×, MISN-15A blokki 1)**: hyppytaulukon kohde on oma
  käsittelijä `0x54c57` (segmentti `0x548a0` + taulukon arvo `0x03b7`;
  kalibroitu naapureilla `0x10`→`0x54ba6`, `0x11`→`0x54bac`).
  Käsittelijä: `eax = ACC` (merkkilaajennettu), `edx = arg+1`,
  `eax *= edx`, `idiv 0x8000`, tallennus ACC:hen.
  Siis **`ACC = ACC * (arg+1) / 32768`** (fixed-point-skaalaus, katkaisten
  kohti nollaa). Toteutettu VM:iin, testattu molemmilla etumerkeillä.
  Varmuus: **V** (suoraan käsittelijästä).
- **`0x35` (6×) ja `0x38` (6×, vain BASIC.IFF)**: taulukon arvo on
  `0x0e5d` – sama jaettu exit/no-op-kohde kuin `0xa6`:lla ja 118
  varaamattomalla opkoodilla. Alkuperäinen ei tee näille mitään.
  Toteutettu eksplisiittisinä no-op-haaroina. Varmuus: **V**.
- `docs/tehtavat/*` on generoitu uudelleen korjatulla OPEN_OPS-listalla
  (`mission_docs.gd`): auki ovat enää isäntäsemantiikat `a9`/`bf`
  (lennetään SPOTiin kuten `a5`, ero alkuperäisessä avoin) ja `b3`–`b5`
  (vain targetin valmistelu, `b5` esiintyy 3×, `b3` 1× datassa).
  Aiempi lista sisälsi toteutettuja opkoodeja (`24/25/2f/97`).

## 2. GAMEFLOW-efektit ja `0x15`/`0x21`-ristiriita (korjattu bugi)

Efektijakauma (stage- + sprite-efektit):

| Setti | Vaiheita | Efektejä | Tuntemattomia |
|---|---:|---:|---:|
| base (GAMEFLOW.IFF) | 49 | 2258 | 0 |
| tactical (GAMEFLO2.IFF) | 28 | 1535 | 0 |

**Bugi (TODISTE datasta)**: portti tulkitsi tavun `0x15` desimaali-21:n
all-of-ryhmäotsakkeen veroisena (`if op == 0x15 or op == 0x21`). Datassa
`0x15` esiintyy 6 kertaa, aina muodossa
`[00 conv] [15 0] [07 flag] [0d stage] [06 flag2] [1f] [01…]`
(vaiheet 9 ja 28, scene 1) – kyseessä on "viimeinen vastaus ei" -ehto,
jolla on täsmäävä `1f`-päättely. All-of-argumentti 0 olisi merkityksetön.
libRealSpace vahvistaa numeroinnin: `EFECT_OPT_MISS_REJECTED = 21`
(desimaali) ja `EFECT_OPT_OR_GROUP = 33` (desimaali = tavu `0x21`, jota
ei esiinny kummankaan setin datassa).

Vaikutus ennen korjausta: ehdon ohitus ei koskaan lauennut, joten
`[07 flag]` ajettiin aina (myös "kyllä"-vastauksella). Korjaus:
all-of-haara vain `0x21`:lle; `0x15` menee normaalisti
`_condition()`-polkuun (`not answer`). `gameflow_coverage_test` lukitsee
käyttäytymisen molempiin suuntiin. Huom: libRealSpace ei toteuta
OR_GROUPia lainkaan ("ei ole 'tai'"); koska `0x21` ei esiinny datassa,
portin all-of-tulkinta on käytännössä merkityksetön – kiista jää
dokumentoiduksi, ei ratkaistuksi.

### Tactical-lisäopkoodit 2a/2c/2d (TULKINTA libRealSpace-lähteestä)

libRealSpace `TOGameflow` (TOPTTST1-tulkki) määrittelee desimaalit
42/44/45. Portti toteuttaa nyt:

| Tavu | Desimaali | Semantiikka (libRealSpace) | Portti |
|---|---|---|---|
| `0x2b` | 43 | WEAPON_LOADOUT_ALT (F-22-kuorma) | oli jo ✓ |
| `0x2c` | 44 | RESTORE_PILOT n: pilottitilanne = 1 (käännepäri `0x1b` REMOVE_PILOTille) | **lisätty** (2×, arg 6) |
| `0x2d` | 45 | SHOW_KILL_MARKS_ALT: tappoerikseen jos pelaaja pudotti jotain | **lisätty** tappotauluhaaraksi kuten `0x1a`; alkuperäisen alt-kohtauksen visuaali **OPEN** |
| `0x2a` | 42 | base: IF_LOADED_FLAG aina epätosi; tactical: IF_RESULT_7 = STAT-sana 7 ≠ 0 | tactical: `20`-ehto asettaa `result7` kun onnistuminen + lippu 88; base pysyy aina epätotenä |

Konteksti vahvistaa `0x2d`:n: taktinen kuvio on kauttaaltaan
`[09 88] [1a] [1e] [2d] [1f] [24]`, eli `1a`/`2d` ovat toistensa
else-parit. `0x2c`:n kontekstit ovat vaiheen aloitus ja keskustelun
jälkeinen `[00 46] [06 70] [2c 6]`.

**Avoinna jääneet ristiriidat** (ei muutettu, ei näyttöä kumpi on oikein):
- `0x25`: portti = edellisen lennon rekisteri 2 ≠ 0 (OPTTEST-purku);
  libRealSpace = viimeksi lennetyn tehtävän onnistuminen. Käyttökertoja
  7 + 6, mutta kumpikaan lähde ei ole tässä todisteena toista vahvempi.
- `0x23`: portti = aina epätosi; libRealSpace = `planes_lost ≠ 0`.
  Käyttökertoja 0 kummassakaan setissä – merkityksetön datassa.

## 3. SCEN-duplikaattien aiheuttama sprite-häviö (korjattu parseribugi)

Raaka FORM-läpikäynti vs. portin parseri:

- base: SCEN 189, SPRT 848, REQU-pareja 460 – täsmäävät.
- tactical: SCEN 148, SPRT 589, REQU-pareja 297; portti sai vain 571
  spriteä. Vaiheindeksi 19 toistaa SCEN-tunnisteet 11, 13, 14, 107, 135.
  Neljä toistoa on identtinen; scene 11:n toinen muoto on aidon osajoukon
  ([13,14,6] vs. ensimmäisen [13,14,3,18,6]).

Sanakirjatallennus (viimeinen muoto voittaa) pudotti hiljaa spritet 3
(keskustelu 0) ja 18 (kuljetus-toimintosarja) tactical-vaiheen 19
scene 11:stä. Korjaus `sc_gameflow.gd`:ssä: saman tunnisteen SCEN-muodot
yhdistetään sprite-id:n mukaan, ensimmäinen esiintymä voittaa.
Tulos: 573 spriteä (589 muotoa − 16 toistoesiintymää), REQU-pareja 297.
DOS:n oma duplikaattikäsittely on **OPEN** (viimeinen-voittaa on yhä
mahdollinen alkuperäisessä); yhdistäminen valittiin, koska tiedoston
sisällön hiljainen pudottaminen on huonompi lähtökohta ja identtiset
toistot viittaavat koostamisartefaktiin, ei tahdottuun ylikirjoitukseen.

## 4. REQU-parien semantiikka (OPEN, nyt täsmällisesti rajattuna)

Jakaumat yhdistämiskorjauksen jälkeen (yhteensä 757 paria, arvo > 1
yhteensä 30 – vastaa aiempaa P0.3-dumppausta):

- base: `{0: 276, 1: 158, 2: 14, 3: 11, 9: 1}` (460 paria, 848 spriteä)
- tactical: `{0: 148, 1: 145, 3: 4}` (297 paria, 573 spriteä)

- Kaikkien value>1-parien liput asetetaan jossain vaiheessa efektillä
  `06` samassa setissä (ei koskaan asettamattomia lippuja).
- Bool-luku (`bool(lippu) == bool(arvo)`, portin nykyinen) vs.
  tavu-yhtäsuuruus (`lippu == arvo`): eroavat sprite-määrä on
  base-setissä **3** tilanteessa "kaikki liput asetettu" ja **0**
  tilanteessa "ei lippuja asetettu"; tactical-setissä 0 molemmissa.
- `>=`-luku eroaisi boolista vain arvoilla > 1 kun lippu on 1.

Johtopäätös: semantiikkaero koskee korkeintaan kolmea base-spriteä, eikä
yksikään value>1-sprite ole pysyvästi saavuttamaton millään kolmesta
lukutavasta. Alkuperäisen vertailun ratkaisee vasta OPTTEST.EXE:n
REQU-käsittelijän purku tai DOS-ajo – **OPEN**, portin bool-luku säilyy.

## 5. SPOT/AREA-sädemittaus (portin puoli mitattu, DOS OPEN)

- AREA-säteet (77 tehtävän datasta): n=386, min 3 m, **mediaani 6096 m**,
  maks 30 480 m; säteitä < 6000 m on 109.
- Reittipisteitä 285. Portin `_update_nav`-säde
  `max(6000, wp.radius)` eroaa waypointin omasta säteestä **79 pisteessä**
  (summaero suurimmillaan MISN-7D: 10 685 m, seuraavina MISN-E2/7B:
  10 284 m). Aktiivisen A5:n `min(säde, 1500)` eroaa waypointin säteestä
  kaikissa 285 pisteessä (yhtään ≤ 1500 m sädettä ei ole).
- Scene-sisäänkäynnin säde on koodissa sama lattia
  `max(area.radius, 6000)`; aiempi kommentti "uses the original AREA
  radius" oli ristiriidassa koodin kanssa ja on korjattu.

DOS:n oma AREA-sisäänkäynnin ehto on edelleen **OPEN**; yllä oleva on
mitattu portti-vs-data-ero, ei DOS-vs-portti-ero. Mediaani 6096 m selittää
6 km lattian alkuperän (useimmat AREA:t ovat jo ~6 km).

## 6. Muut ratkaistut ristiriidat

- **Thrust 80 % vs 84 %**: kanoninen luku on **80 %** (ja drag 120 %).
  Perusteet: manuaali ("Realistic Flight … vähentää työntövoimaa 20 %",
  `docs/ORIGINAL_MANUAL_COCKPIT.md`) ja toteutus
  (`flight_scene.gd`: `thrust_mil *= 0.8`, `drag_scale = 1.2`).
  84 % -luku esiintyy vain auditointiraporteissa toisiinsa viitaten,
  ilman ensisijaista lähdettä – väite poistetaan, ei kahden luvun
  rinnakkaiseloa. DOS-runtime-mittaus jää silti oman keräyksensä varaan.
- **Keskustelun auto-vastaus**: portin headless/demo-automaatti
  alternoi kyllä/ei saman keskustelun uusintakäynneillä
  (`conversation_player.gd`, `_answer_tries`). Tämä on portin
  testiharness-ominaisuus, ei väite DOS-käyttäytymisestä; aiempi
  "aina 0 vs. alternointi" -ristiriita koski raporttien kuvauksia,
  koodi on alternoiva.
- **`autopilot_route_priority_test`**: testi odotti reitin päättymisen
  luovuttavan laskeutumiselle maakohteiden ollessa vielä elossa. P0.1:n
  MISN-1C-instrumentointi (ks. `flight_scene.gd` `_autopilot`-kommentit)
  osoitti tämän laskeutuneen incompleteksi 0 maalitapolla, joten testi
  päivitettiin P0.1-semantiikkaan (maahyökkäys jatkuu; luovutus vain kun
  kohteita ei ole). Vika oli työpuussa jo ennen tätä kierrosta
  (testitiedosto HEAD-versiossa, `flight_scene.gd` työpuumuutos).

## 7. Mitä jää auki (DOS-riippuvaiset, muuttumattomia)

- PART-taulun osoite ja watchpoint-ajot (`docs/PART_TABLE.md`).
- Save Matrix ja kenttäsemantiikka (`docs/SAVE_MATRIX.md`).
- MissionResult/CampaignNode/NextMission-DOS-snapshot
  (`docs/SPRINT_1_DOS_REFERENCE.md` T4).
- REQU-vertailusemantiikka, `0x25`/`0x23`-ristiriidat, SHOW_KILL_MARKS_ALT
  -kohtauksen visuaali, `a9`/`bf`:n ero `a5`:ään entiteettimetodissa
  (b-sarja purettu, §10), SPOT/AREA-sisäänkäynnin DOS-ehto.
- §9–§12 lisäsivät: FORM LOAD -presettien DOS-runtime-vahvistus,
  success-polun DOS-ehto (portin puoli mitattu 72/77, §11),
  .ADL-sekvenssinumeroinnin TULKINTA (§12).

## 8. Ajetut testit tällä kierroksella

- Uudet: `prog_coverage_test` (7 tarkistusta), `gameflow_coverage_test`
  (18 tarkistusta) – vihreät.
- Vaikutusalue: `campaign_test`, `campaign_state_test`,
  `tactical_flow_test`, `tactical_ops_test`, `prog_ops_test`, `vm_test`,
  `vm_resume_test`, `mission_test`, `selims_contract_test`,
  `mechanic_branch_test` – 10/10 vihreät.
- Koko yksikkösarja `-Taydet 0` + loppulähestyminen: vihreä sen jälkeen,
  kun ennalta ollut `autopilot_route_priority_test`-ristiriita (§6)
  ratkaistiin.
- `requ_dump_test` (ei sarjassa): base 460 paria / tactical 297 paria
  parserin kautta – vastaa raakaläpikäyntiä.

## 9. Jatko samana päivänä: FORM LOAD -presetit (TODISTE datasta)

GAMEFLOW:n `FORM LOAD` sisältää presetit id-muodossa
`u8 id + (ase, määrä) u8 -parit` (aseindeksit campaignin WEAPONS-
järjestyksessä). Parseri lisätty (`sc_gameflow.loadouts`):

- base: id:t 0–16 (id 0 on tyhjä preset; efekti `16` käyttää id:eitä
  1–16 lukuun ottamatta 7:ää). Esim. preset 4 =
  SWINDERJ×2, MK20×12, MK82×12.
- tactical: id:t 0–5 (preset 0 = SWINDERM×2 + AMRAAM×2); `2b`-argumentti
  on aina 0, `16`-argumentit 1–5. Kaikilla käytetyillä argumenteilla on
  preset (varmistettu `gameflow_coverage_test`:ssä).

Toteutusketju: efekti `16`/`2b` asettaa `campaign.weapon_loadout_id`
(tallennetaan saveen); latausruutu esitäyttää presetin varasto- ja
parirajoitteisena (`loadout_screen._apply_preset`, yhä vapaasti
muokattavissa); automatisoitu (headless) `choose_loadout` käyttää samaa
presettiä `campaign.preset_loadout()`:n kautta lentokuormana. Aiemmin
ruutu alkoi aina tyhjästä ja automatisoidut lennot käyttivät koneen
JETP-oletuskuormaa – ero alkuperäiseen, jossa preset esitäytetään.
Asemakapasiteettia ei sovelleta presetissä (portin jaettu-asema-malli on
karkeampi kuin alkuperäisen per-ase asema-alueet; presetit kuten
12+12 pommia ylittäisivät sen) – kapasiteetti rajoittaa yhä
manuaalilatausta. DOS-runtime-vahvistus jää avoimeksi.

## 10. Jatko: action-dispatcherin b-sarja (TODISTE käsittelijöistä)

STRIKE.EXE:n action-dispatcher `0x56499` ja sen 31 sanan taulukko
`0x56a0e` (segmentti `0x548a0`) purettu headless disassemblysta
(capstone-täydennys sweepin aukkoihin + `docs/DEKOMPILU/STRIKE.EXE.asm`):

- Yhteinen rakenne: käsittelijät hakevat kohdevektorin ja lopettavat
  entiteetin virtuaalikutsuun `+0x88` (op, kohdevektori, kohde-entiteetti).
  SPOT-kohde: `sub_56fe0(arg, mission+0x1e)` (16 tavun SPOT-tietueet).
  Entiteettikohde: `sub_56d61(arg, mission+0x34)` etsii 85-tavuisten
  PART-tietueiden kentän `+0x1b` (part-id) ja palauttaa tietueen;
  positio `sub_56c22`:sta.
- `b4`: SPOT-haku kuten `a9` → portti lentää SPOTiin (datassa 0×).
- `b3`/`b5`: entiteetti-id-resoluutio + position seuranta = rakenteeltaan
  `a7`. Portti hyökkää nyt id:hen (ennen: päättyi heti). Data: `b5`
  MISN-1A arg0, MISN-1B arg255 (resolvoimaton → heti valmis, kuten
  alkuperäisessä), MISN-1C arg2; `b3` BASIC arg0.
- `b1`: argumentti on part-taulukon **indeksi** (taulukko mission+0x26),
  ei part-id – portti resolvoi nyt indeksin kautta (MISN-6X ainoa `b1`:
  indeksi 1 = part-id 4, kun taas id 1 on eri osa).
- `aa` arg `0xff`: seuraa omistajan johtajaa (entiteetin `+0x32`-tavu);
  portti säilyttää nykyisen `formation_leader`:n. `a5`:n `09`-extra
  esiintyy datassa 155 kertaa; käsittelijä hakee myös extra-SPOTin
  position, mutta lopetus kutsuu vain kohde-SPOTilla – portin extraa
  ignoroiva malli säilyy (TULKINTA).
- Auki jää: `a9`/`bf`:n ero `a5`:ään entiteettimetodin sisällä
  (kaikki hakevat SPOT-position; `a9`/`bf` tallentavat spot-id:n
  entiteetin `+0x54`-kenttään).

## 11. Jatko: success-polun kattavuus (KPI 16, portin puoli)

`_find_success_flag`-logiikan peilimittaus kaikille 77 `sc.missions()`-
tehtävälle (`headless_audit.gd` §Success):

- flagi löytyy **72** tehtävästä (radiotekstiä käytetään vain sen
  tunnistamiseen, *mikä* flagi on; ajoaika käyttää flagin arvoa).
- **3** tehtävää jää teksti-fallbackin varaan (ARENAMIS, MISN-13B,
  MISN-14A): `_success_flag < 0`, joten runtime tarkistaa englanninkielisen
  "mission accomplished" -alkuisen radiotekstin viestin saapuessa.
- **2** tehtävässä ei ole kumpaakaan: GAUNTLET (areena) ja MISN-H1,
  joista H1 on ainoa tehtävä, jossa PROG käyttää `0x0f`-exit-opkoodia
  (portti käsittelee sen `vm_global`:ssa exit-koodina).
- Pelkkä kohteet+reitti -ehto (`_check_mission`) kattaa loput portissa;
  DOS:n oma onnistumisehto on edelleen OPEN. Testattu:
  `mission_end_to_end_test` vihreä.

## 12. Jatko: .ADL-musiikki ei soinut lainkaan (korjattu bugi)

`SOUND/GAMEFLOW.ADL` ja `SOUND/COMBAT.ADL` ovat PAK-arkistoja, joiden
entryissä on header ennen `FORM XMID` -chunkkeja. XMIDI-walker löysi
0 sekvenssiä → kaikki `Music.play(file, -1, index)` -kutsut (efektit
18/26, PROG `c0`-cue) olivat äänettömiä, ja `music_test` (ei sarjassa)
oli rikki.

- `xmidi.gd`: walkerin tyhjätuloksella skannaus-fallback
  `FORM`+`XMID`-signatuureille. GAMEFLOW.ADL: 120 sekvenssiä
  (entryjakauma 105+3+3+3+3+3), COMBAT.ADL: 48.
- `music.gd`: `entry=-1` ja ei sekvenssejä ylä­tason tiedostosta →
  PAK-entryt tasoitetaan, indeksi on tasoitettu sekvenssinumero
  (TULKINTA Miles-settinumeroinnista; efektien argumentit 0–8 ovat
  puhtaasti bankissa olevia timbrejä).
- `music_test` korjattu ja lisätty sarjaan: ainoa puute on
  sekvenssi 98:n neljä bank-65-timbreä (ei STRIKE.AD-pankissa), jota
  mikään data-argumentti ei viittaa; testi rajaa timbre-tarkistuksen
  viitattuun alueeseen (0–8) perustellusti.
- Efekti `26`: portti soittaa sen kuten `18` (GAMEFLOW.ADL-moduuli);
  libRealSpace lukee sen tune-modifierina (`SelectSet`). Numerointi­malli
  (tasoitettu sekvenssi vs. entry) jää TULKINTA-tasolle, DOS OPEN.
  Binaari vahvistaa mekanismin osittain (§13): `26` tallentaa tavun
  kenttään `+0x3db` ja kutsuu musiikkimoduulia – ei soita suoraan.

## 13. Jatko: OPTTEST/TOPTTST1-tulkkikäsittelijät (TODISTE binaarista)

Generoitiin paikalliset disassemblyt (`tools/decompile/disasm.py` →
`docs/DEKOMPILU/OPTTEST.EXE.asm`, `TOPTTST1.EXE.asm`, gitignored).
OPTTEST-tulkki `0xb916`, hyppytaulukko segmenttikannalla `0xb730`
(taulukko `0xbd47`, 43 merkintää); TOPTTST1-tulkki samalla
rakenteella (kanta `0xb7e0`, taulukko `0xbe4c`, 46 merkintää).
Capstone-täydennys käytössä sweepin aukkohdissa. Ratkaisut:

- **`0x21` OR_GROUP** (inline ennen taulukkoa): asettaa ryhmätilan +
  laskurin; ryhmän jäsenet arvioidaan myös ohitustilassa; ei-ehto-op
  ryhmässä laukaisee virheilmoituksen ("Faulty OR structure").
  Portin all-of-mekanismi vastaa rakennetta; `0x21` ei esiinny datassa.
- **`0x23` aina epätosi – VAHVISTETTU**: käsittelijä
  (`OPTTEST 0xbc85`, TOPTTST1 `0xbd3b`) sisältää kuolleen hyppyhaaran
  (`jne` seuraavaan käskyyn), joten ehtotulos on aina ohita.
  libRealSpace:n `opIfPlanesLost` (testaa planes_lost) on binaarin
  valossa väärä; portin "aina epätosi" on oikein. Käyttökertoja 0.
- **`0x25` = edellisen lennon rekisteri 2 – VAHVISTETTU**:
  testaa tavua campaign `+0x3d7` (tactical `+0x3d8`). Rekisteritavut:
  `+0x3d7..+0x3da` = rekisterit 2–5 (`27`=`+0x3d8`, `28`=`+0x3d9`,
  `29`=`+0x3da`). Portin `stat`-vastaavuus on oikein;
  libRealSpace:n IF_LAST_MISS_SUCCESS-tulkinta on väärä.
- **`0x2a` base** testaa ladatun tallennuksen tavua `+0x3d6`
  (asetetaan latauksessa); **tactical** testaa tavun `+0x3d7`, jonka
  `0x20`-käsittelijä (`0xbd15`) asettaa =1 kun exit-tavu `+0xf9`==2
  ja lippu 88 (`+0x156`) on asetettu. Portti toteuttaa nyt molemmat
  (base: `loaded_flag` latauksessa; tactical: `result7` vain asettuu,
  nollautuu seuraavassa raportissa).
- Muut varmistukset: `0x20` (results[arg]==1, taulukko `+0x1fd`/
  tactical `+0x1fe`), `0x15`/`0x14` (vastaustavu `+0x35b`),
  `0x16` (latausmoduuli `4b36:0034`, paluu 0 → ohita), `0x1d`
  (balanssitarkistus + stop-lippu), `0x1e`/`0x1f` (else/endif
  syvyys + ohitus), `0x26` (tavu `+0x3db` + musiikkikutsu),
  tactical `0x2c` (pilotin tila = 1, 26-tavuiset tietueet),
  tactical `0x2d` (portit: scored JA `+0xf9`!=2 → alt-kohtaus;
  portin `player_scored`-portti on approksimaatio).
- **REQU**: alkuperäinen lukee REQU-parit chunk-lukijalla
  (OPTTEST `0x11d69` alue, neljä sanaa ensin) ja delegoi
  saatavuustarkistuksen overlay-funktioille (`lcall ab1:332/4f4`
  sekä sprite-koodissa `0x59362` alueen `58:11b`-kutsu).
  Varsinainen vertailu-operaatio on overlay-moduulissa (stub `0xab1`,
  overlay-alue alkaen `0x58bd0`) – seuraava RE-askel jos halutaan;
  vaikutus rajattu aiemmin mitattuun kolmeen spriteen (§4).

## 14. Jatko: DYNM/JDYN mitatut arvot (TODISTE datasta)

`game/tools/dynm_probe.gd` dumppaa FORM:DYNM-lohkot. Kaikki kentät
24.8-fixed-pointia (LE), ellei toisin mainita. F-16DES:

- `DYNM` (massa): 8150 kg. `ATMO`-id: 358. `STBL`: 51.
- `THRS` (7 tavua): u32/256 = 150000 tasan (AF-max N 24.8-tulkinnalla,
  pyöreä suunnitteluarvo) + tavut [153, 180, 162]. MIL-osuus
  153/256 = 0.598 – portin viritettyjen arvojen suhde on sama
  (76000/127000 = 0.598), mutta absoluuttiset arvot eroavat
  (portti: MIL 76 kN / AB 127 kN; data-AF 150 kN). Ei kytketty.
- `JDYN` (73 tavua, 28 kenttää libRealSpace-layoutilla): kenttä 1
  (polttoainekapasiteetti) = 3162 kg, kenttä 2 (SFC-kerroin) = 115.
  Portin polttoainemalli on normalisoitu 0–1, ei kiloa.

Ohjukset (MISS-chunk, 20 tavua; u32:t 24.8):

| Ase | massa kg (DYNM) | MISS f0 | f1 (nopeus?) | f2 (kääntö?) | Portin nopeus/turn |
|---|---:|---:|---:|---:|---|
| SWINDERM | 85 | 20 | 900 | 150 | 650 / 0.55 rad/s |
| SWINDERJ | 85 | 15 | 800 | 147 | 600 / 0.45 |
| AMRAAM | 152 | 25 | 1155 | 200 | 900 / 0.40 |
| AGM-65D | 210 | 9 | 331 | 59 | 340 / 0.60 |

Päätös alun perin: DYNM-arvoja ei kytetä lento-/ohjusmalliin
tasapainoriskin vuoksi. Ohjusnopeus kytkettiin myöhemmin (§18,
vihreät testit). JDYN-massa/työntövoiman koe ajettiin 13.12.:
`aircraft._apply_dynamics` lukee tyhjän massan + polttoainekapa-
siteetin (F-16: 8150+3162 kg) ja THRS-arvot (AF 150000 N, MIL-
osuus 153/256) alkuperäismallipolulla; lento-, laskeutumis-,
autopilotti- ja end-to-end-testit sekä lähestymisajo vihreitä
muutoksen jälkeen, joten kytkentä jäi voimaan. Kenttäkartta
(JDYN 28 kenttää) on dokumentoitu libRealSpace DATA_MODEL §6.2:ssa;
täysi JDYN-aerodynamiikka (noste/vastuskertoimet) jää erilliseksi
työksi – alkuperäinen malli poikkeaa rakenteeltaan portin
yksinkertaistetusta mallista. Huom: massa on staattinen bruttoarvo
(polttoaineen palaminen ei muuta portin massaa, kuten ei aiemminkaan).

## 15. Jatko: keskusteluopkoodien sensus + REQU-overlay-yritys

- **Keskustelut**: kaikki 512 keskustelua (256 base + 256 tactical,
  4325 askelta) parseutuvat portin parserilla **ilman yhtään
  tuntematonta opkoodia**. Histogramma: base 00:86, 01:184, 02:70,
  03:1717, 04:575, 0a:32, 0b:26, 0c:26, 0e:28, 0f:28; tactical samat
  plus 10:2, 11:2. Parserin +1-resynkointihaaraa ei laukaise mikään
  oikea data – kattavuus täysi shipped-datassa.
- **REQU-overlay**: OPTTEST.EXE:n stub-taulukko parsittiin
  (29 stubia, moduulit overlay-alueelta `0x58bd0`). Segmentti-ID
  `0xab1` ei kuitenkaan mapaudu suoraan tiedostoparagrapheihin eikä
  stub-järjestykseen ilmeisellä tavalla; ainoa `+0x332`-prologuosuma
  (moduuli `0xcf450`) osoittautui listankäsittelijäksi, ei
  REQU-tarkistukseksi. Tarkka seuraava askel: ratkaise Borland
  VROOMM stub-segmentti-ID → moduuli -mappaus (stub-otsakkeiden
  5-tavuiset merkinnät) ja disassembloi `ab1:332/ab1:4f4`.
  Vaikutus rajattu ≤3 spriteen (§4); ei estä muuta työtä.
  Täydennys 12.12.: pääkuvan segmenttien tiedostomappaus kalibroitu
  conv-kutsulla (`lcall 4b1e:0043` → tiedosto `seg*16+0x1c4+off`
  osuu prologuun `55 8b ec` täsmälleen). Overlay-stubisegmentti
  `0xab1` ei noudata samaa paragraph-kaavaa (kohdealueella nollia) –
  VROOMM-stubien oma segmenttinumerointi on ratkaisematta.
  Jälkitäydennys 13.12.: site A:n funktio on SCEN/SPRT-parseri
  (lukee REQU-sanoja, rekisteröi overlaylle `ab1:332/4f4`, jatkaa
  TUNE-lohkoon) – vertailu tapahtuu käyttövaiheessa overlay-
  SCScene-koodissa, ei parserissa. Yritys 3 (13.12.): relaksoitu
  stub-skannaus (38 otsaketta) ei tuota yhtään otsaketta, jonka
  paragraph-arvo (kummallakaan deltalla 0x1c0/0x1c4) olisi
  `0xab1/0x58/0x350/0x1f8` – far-call-segmentit ovat Borland
  overlay-managerin kääntämiä numeroita, eivät load-image-
  paragrapheja. Seuraava askel vaatisi managerin segmentti­
taulukon rakenteen purkamisen tai DOS-watchpointin.

## 16. Jatko: tallennusformaatti SCB1.22 purettu (TODISTE näytteistä)

Ks. `docs/SAVEGAME_FORMAT.md`. Keskeiset varmistukset:
- Kassa-offset `0x189` (u16le, k$): GENSAVE 4850, TMPSAV 3350
  (= 4850−1500 yleiskulut) – täsmää uuden kampanjan ekonomiaan.
- Asevarasto `0x16F+i*2` u16le: [44,0,0,16,36,44,2,10,0] vastaa
  GAMEFLOW_VM:n vaiheen 0 varastoa (44×SWINDERJ, 16×DURANDAL…).
- Vaihe/scene-tavut: GENSAVE stage0/scene11, TMPSAV stage1/scene20.
- Avoinna: tavu `0x07`, sanat `0x181–182`, häntä `0x24F–254`
  (0x250 = 1 molemmissa). Tactical-hännän rakenne (STAT 3–7,
  tune, score u32) libRealSpace:n mukaan, ei näytevahvistusta.

## 18. Jatko 13.12.: DYNM-kytkentä, kill-marks, WNGS ja 0x11-anomalia

- **DYNM-ohjusnopeus kytketty**: `Weapons.apply_dmiss` lukee MISS-kentän
  @4 (24.8 m/s) ja korvaa viritetyn nopeuden (AIM-9M 900, AIM-9J 800,
  AMRAAM 1155, AGM-65 331 m/s). Kentät @0/@8 (gain/turn-ehdokkaat)
  jätetään soveltamatta. `autopilot_combat_test` +
  `mission_end_to_end_test` vihreät muutoksen jälkeen.
- **Kill-marks-kohtaukset toteutettu**: efektit `1a` (base) ja `2d`
  (tactical) avaavat nyt `marks`-office-ruudun (tausta 143/13,
  kerros 141, scoring-sprite 142; tähti­määrät 1/5/10 portaittain
  ruuduissa (110,75)/(110,95) – libRealSpace EndMissionScene/TOK..
  KillMarksScene -muodon mukaan, taustan animaatio staattinen).
- **WNGS-data** (`headless_audit.gd` §WNGS): base 5 WING-tietuetta
  (id 0–4, PILT = parannusjärjestyspermutation 1..5), tactical 6
  (id 1–6, permutaatiot 1..6). Portti ei parsii WNGS:ää; kuluttajaa
  ei tunnistettu (siipimiesvalinta kulkee keskusteluilla `0e`).
- **Keskustelu-opkoodi `0x11` anomalia**: tactical-keskusteluissa
  5 ja 8 esiintyy `11 03 "air"` tekstin jälkeen. libRealSpace enum:
  0x11 = CHOOSE_WINGMAN_ORIGINAL (floppy-formaatin variantti).
  Portin parseri ohittaa tavun ja resynkronoituu; `conversation_test`
  vihreä. Semantiikka avoin, vaikutus rajattu 2 askeleeseen.

## 17. Jatko: kampanjasiirtymägraafi (KPI 17, portin puoli)

`headless_audit.gd` dumppaa nyt staattisen vaihegraafin
(`tmp/headless_audit/audit.md`, "Campaign stage transitions"):
vaiheittain `0d`-kohteet, `0f`-olemassaolo, lentotriggerien määrä ja
`20 n` -ehdot. Esim. base-vaihe 9 haarautuu `0d`:llä viiteen kohteeseen
(9/10/13/17/21); vaiheet 9/12/16/20 palaavat silmukalla vaiheeseen 9
(siipimiesvalinta). DOS:n siirtymäjärjestys ja lukituspolitiikka ovat
edelleen OPEN – graafi on data-pohja KPI 17:n snapshot-työlle.


## 19. Jatko 13.12.: autopilotin ilmataisteluseisokki (HAVAINTO + TESTED)

**HAVAINTO (headless demo-ajo, `--auto=campaign --campaign_auto --autopilot --demo --fast`):**
MID1-vaiheen 4 lento ei päättynyt: välipiste 1/2, `ap=auto`, pitch ±80°,
bank ±60°, korkeus 6000–9000 m yli 4000 sim-sekunnin ajan. Radioliikenne
"Bogies spotted ahead!" osoitti taistelusilmukan, joka ei edennyt. Ajo
katkaistiin ulkoisella 420 s timeoutilla; `CAMPAIGN FLIGHT TIMEOUT` ei ehtinyt
laueta, koska kampanja oli kuluttanut ~360 s ennen kyseistä lentoa.

**TODISTE (koodista):** `flight_scene._autopilot()` break-off -ehto oli
`stores == 0 and dist > 2500 and _sim_time - _ap_fight_t0 > 120`; ohjuksia
jäljellä oleva, etäisyyttä lähentämätön kääntötaistelu jäi siis ikuiseen
silmukkaan. Sama MID1-umpikuja oli jo kommentoitu kohdissa §6/§10.

**MUUTOS (TESTED):** break-off laukaistaan nyt myös silloin, kun
`stores > 0` mutta 120 s aikana ei ole saavutettu 3 km lähenemistä
(`_ap_fight_start_dist`). Aito 30 km → 5 km intercept jää voimaan.
Break-off ohjaa ensin maakohteisiin, sitten reittiin, lopuksi laskeutumiseen.

**Testit:** uusi `autopilot_stall_breakoff_test.gd` ajaa oikean
`_autopilot()`-silmukan 0.1 s askelilla (ei esiasetettua ajastinta):
break-off 120.2 s, ja lähenevä kohde säilyttää autopilotin. Lisäksi
`autopilot_combat_test.gd` sisältää kaksi tapausta (ohjuksia jäljellä /
aido läheneminen). Molemmat vihreitä; `autopilot_route_priority_test`,
`autopilot_spot_route_test`, `autopilot_pullup_test`, `flight_test` ja
`mission_end_to_end_test` vihreitä muutoksen jälkeen.

**Rajoitus:** tämä on portin käyttäytymisen korjaus (TESTED), ei DOS-pariteetti-
väite. DOS-referenssi ilmataistelun kestosta/jättämisestä puuttuu → PARTIAL.
`Aja_Testit.ps1 -CampaignSweep` on hidas headless-integraatiotesti, joka
vaatii MID1-demon etenemisen vaiheeseen 5 ilman vaiheen 4 watchdogia.
