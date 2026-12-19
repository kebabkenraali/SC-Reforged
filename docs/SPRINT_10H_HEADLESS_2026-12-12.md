# 10 tunnin headless-sprintti 2026-12-12

Kaikki työ tehdään headless-tilassa (ei DOSBox-istuntoa). Saavutettavuus-
järjestys: ensin näkyvät pelivirhe-korjaukset, sitten dekoodaus,
lopuksi dokumentointi ja täysi testisarja. Jos jokin kohta ylittää
aikansa, se viedään loppuun ja ylitys dokumentoidaan § toteutuslokiin.

## Tuntijako ja hyväksymisehdot

| Tunti | Työ | Hyväksymisehto |
|---|---|---|
| 0:00–0:30 | Suunnitelma (tämä asiakirja) + lähtötilan varmistus (git status, testien kantaviiva) | asiakirja tehty, työpuun tila tiedossa |
| 0:30–3:00 | **Latausruudun asepiirto**: EXTR-parseri (`sc_gameflow` screens.extr), F-16-pylonitaulukko libRealSpace:n mukaan, ase-spritejen piirtäminen lentokonekuvaan `_loadout`-tilan mukaan, F-22 screen 32 -tausta | `loadout_test` vihreä sis. piirto-osoituksen (drawn counter > 0 presetillä, 0 tyhjänä); preset-ketju toimii |
| 3:00–4:00 | **Kohtaamisreitin analyysi (MISN-1A)**: pelaajan reittilohko, C-130:n ai-lohko, siipimiehen formation-kytkentä (datasta + headless-lennon lokista) | kirjallinen vastaus käyttäjän kysymykseen: mikä on tarkoituksellista (data) ja mikä portin transienttia (formation lag); ei koodimuutosta ellei bugi löydy |
| 4:00–5:30 | **REQU-overlay-mappausyritys 2**: Borland stub-merkintöjen formaatti (5 tavua) OPTTEST.EXE:ssä, segmentti-ID `0xab1` → moduuli, tarkistusfunktioiden `ab1:332/ab1:4f4` purku | joko vertailuoperaattori ratkaistu (TODISTE binaarista) tai mappaus dokumentoitu niin tarkasti, että seuraava askel on triviaali |
| 5:30–7:00 | **HUD-tutkan linjaus**: näytön tutka (`hud.gd _radar`) samaan 360°-tietoisuuteen cockpit-scopen kanssa (tai dokumentoitu ero), jos toteutus on pieni | `hud_layout_test`/`cockpit_systems_test` vihreät |
| 7:00–8:30 | **DYNM-tulosten auditointi**: mitatut kentät `headless_audit.gd`:hen toistettavassa muodossa (massa/polttoaine/THRS/MISS-taulukko) | audit.md sisältää DYNM-osion; ei lentomallimuutosta |
| 8:30–9:30 | **Cockpit-asettelun varmistus**: radar-kohdistus (APPROVED_LAYOUT vs CKPT-rect), stores/status-paikat photo-tilassa – mittaus fixturella, korjaus vain jos kohdistusvirhe on mitattavissa | mittaustulokset kirjattu; mahdollinen korjaus testattu |
| 9:30–10:00 | **Dokumentointi + täysi sarja**: HEADLESS_AUDIT§18, KPI, todo, `dokumentaatio.txt` rebuild, `git diff --check`, koko `Aja_Testit.ps1 -Taydet 0` | 0 vikaa; dokumentaatio ajan tasalla |

## Rajaus

- Ei DOSBox-ajoa, ei committia, ei alkuperäisen datan kopiointia repoon.
- Lentomallin (JDYN) täysi integraatio on rajattu pois (§ DYNM-päätös
  HEADLESS_AUDIT §14); DYNM-osio on mittaus- ja dokumentointityötä.
- Visuaalisten kohdistusten (radar-paikka, MFD-laatikot) korjaus vain
  mitattavan virheen perusteella; käyttäjän Num5-kalibrointi säilyy.

## Toteutusloki

- 0:00–0:30 Suunnitelma tehty (tämä asiakirja); työpuun tila: edellisten
  kierrosten muutokset commitoimatta (status ~174).
- 0:30–3:00 Asepiirto toteutettu: EXTR-parseri, F-16-pylonitaulukko,
  overlay-piirto lataustilan mukaan, F-22 screen 32 -tausta.
  `loadout_test` vihreä (drawn counter -osoitus).
- 3:00–4:00 Kohtaamisanalyysi (MISN-1A): pelaajan reittilohko
  a5(3)→a5(7)→a5(8)→a5(2)→a2(2); C-130 ai a5(7)→a2(7) suoraan
  määränpäähän (spawn scene-aktivoinnissa); siipimies: tyhjä ai-lohko +
  leader=pelaaja (pelkkä formation-seuranta). Johtopäätös: C-130:n eri
  suunta on datan mukainen tarkoitus; siipimiehen näkyvä ero ohjautuu
  formation-viiveestä käännöksissä/jälkeen­lähdössä, ei reittikirjoituksesta.
  Headless-lento onnistui (success, seed 12345).
- 4:00–5:30 REQU-overlay: stub-taulukko parsittu (29 stubia);
  `ab1:332`-thunk-operandi löytyy stubista `0x517b0`, mutta moduuli
  `0xcf450` on listankäsittelijä, ei RAQU-tarkistin → segmentti-ID-
  mappaus ratkaisematta. Dokumentoidaan tarkka seuraava askel
  (HEADLESS_AUDIT §15). Aikaa käytetty rajatusti, vaikutus ≤3 spriteä.
- 5:30–7:00 Tutka: cockpit-scope 360° (symbolit, lukitukorostus,
  suuntamerkit, oma kone -caret) + HUD-tutka täydeksi ympyräksi.
  `cockpit_systems_test` vihreä.
- 7:00–8:30 DYNM-auditointiosio `headless_audit.gd`:hen (massat,
  THRS 150000, JDYN f1/f2, MISS-kentät). Ei lentomallimuutosta.
- 8:30–9:30 Cockpit-asettelu: mittareiden digitaaliluku dialin sisään,
  HUD-lukuboksit pois cockpit-framebufferista, oikean CRT:n teksti
  isommaksi. Radar-/MFD-paikat: käyttäjän Num5-kalibrointi (APPROVED_
  LAYOUT + tallennettu layout) säilyy; photo-tilan PHOTO-fraktiot
  vastaavat kuvakaappauksen odotusta, 3D-tilan paikat ovat
  käyttäjäkalibroituja – ei sokeaa siirtoa.
- 9:30–10:00 Dokumentointi, täysi sarja, dokumentaatio-rebuild
  (ks. istuntoraportti).
- Jatko 12.12.: Suurneuvosto kokoontui (periaatteet liitetty
  `C:\AI_Projektit\oppiminen.txt`:een). Pienin epävarmuutta poistava
  koe = REQU-segmenttimappaus: pääkuvan mappaus kalibroitu
  (delta 0x1c4, conv-prologu täsmää), VROOMM-stubisegmentin
  `0xab1` numerointi jäi avoimeksi – dokumentoitu HEADLESS_AUDIT §15.
  Neuvoston päätös: seuraava suuri epävarmuus (MissionResult /
  CampaignNode) vaatii DOS-oracle-sessiota; headless-työ ei sitä
  ratkaise. Siihen asti backlogissa: REQU-mappaus, JDYN-integraatio
  (tasapainotuksen kanssa), SHOW_KILL_MARKS_ALT-visuaali.
- Jatko 12.12. (2): F-22-latausoverlay toteutettu screen 32:n
  EXTR-spriteillä (AMRAAM varmasti tunnistettu sijainnista;
  AIM-9-variantit EXTR_ID-järjestyksessä, J/M-jako visuaalisesti
  varmentamaton – kosmeettinen). REQU-mappaus yritys 2: thunk-
  klusterit kartoitettu, segmentti-ID `0xab1` yhä avoin.
- Jatko 13.12.: DYNM-ohjusnopeus kytketty datasta (testit vihreät),
  kill-marks-kohtaukset toteutettu (1a/2d), WNGS-data dumpattu
  auditointiin, keskustelu-`0x11`-anomalia dokumentoitu.
- Jatko 13.12. (2): efekti `0x26` tallentaa tune_modifierin
  (+saveen); `demo_test` lisätty sarjaan (`--demo`-käsittelyllä) ja
  demopaketti rakennettu puhtaana (ei alkuperäisdataa, zip 92.7 MB);
  Selim's-testi ajaa nyt oikean keskustelun 202 sarjassa
  (headless `_is_auto` -korjaus conversation_playerissa).
- Jatko 13.12. (3): REQU-mappausyritys 3 – relaksoitu stub-skannaus
  (38 otsaketta): ei paragraph-osumia segmenteille
  `0xab1/0x58/0x350/0x1f8` kummallakaan deltalla; far-call-segmentit
  ovat overlay-managerin kääntämiä numeroita. Päätös: ei neljättä
  yritystä ilman DOS-watchpointia (vaikutus ≤3 spriteä).
  JDYN-työntövoima/massa jätetty edelleen kytkemättä (suhde muuttaisi
  lentomallin tasapainon; arvot dokumentoitu HEADLESS_AUDIT §14).
  [KORJATTU 2026-12-16: tämä rivi on vanhentunut - heti alla oleva 13.12.
  merkintä kertoo, että massa ja THRS kytkettiin ja kytkentä jäi voimaan.
  JDYN on siis KYTKETTY (sama kuin HEADLESS_AUDIT).]
- Jatko 13.12. (4): JDYN-koe ajettu mittauksella – massa (tyhjä +
  polttoainekapasiteetti) ja THRS-työntövoima kytketty datasta
  alkuperäismallipolulla; lento/laskeutumis/autopilotti/end-to-end
  -testit ja lähestymisajo vihreät, kytkentä jäi voimaan.
  REQU-mappauksen yritys 3 suljettu dokumentoituna umpikujana
  (DOS-watchpoint on seuraava askel, ei neljäs bil­jardiyritys).


- Jatko 13.12. (5): headless demo-kampanja paljasti MID1-vaiheen 4
  ilmataisteluseisokin (välipiste 1/2, ohjuksia jäljellä, etäisyys ei
  vähentynyt). `_autopilot()` break-off laajennettu edistymispohjaiseksi
  (120 s ilman 3 km lähenemistä) ja lisätty `autopilot_stall_breakoff_test`
  -niminen deterministinen headless-testi + kaksi tapausta
  `autopilot_combat_test`-testiin. Testit vihreät. `Aja_Testit.ps1`
  sai `-CampaignSweep`-kytkimen hitaalle oikean kampanjan integration
  -ajolle (vaihe 5, ei vaiheen 4 watchdogia).
