# Strike Commander Reforged - rehellinen projektitila ja todo-ehdotus (2026-12-18)

Tämä on arvio todisteiden, ei toiveiden pohjalta. Luokittelu: VERIFIED (toistettava
todiste), DERIVED (johdettu koodista/datasta, ei DOS-vahvistettu), OPEN, BLOCKED.

## 1. Todistetusti toimiva (VERIFIED)

- Portti käynnistyy ja 74 tehtävää ajettuvat headless: 33 success / 39 failed / 2 NO_RESULT
  autopilotilla (2026-12-16b), ja camp-luokittelulla 17/56/1 (2026-12-16c) - ero selittyy
  aitojen vihollisten ampumisella, ei luokitteluvirheellä.
- Yksikkösarja 60/61 OK. Ainoa vika on ennestään oleva landing_guidance_test-ristiriita
  (300 m:n touchdown-rajoitus vs. testin 3000 m SPOT-odotus; aritmetiikka täsmää).
- Determinismi: korjattu ja todistettu bitilleen MISN-1A:lla (10x ja 1x, 0 kenttäeroa).
- Puoli-luokittelu: ystävä/vihollinen = PART+0x2D (`camp`, 1 = oma, 0xFF = vihollinen,
  0 = muu), REVERSE-engineerattu STRIKE.EXE:stä (0xB3043 -> 0x55E11) ja otettu käyttöön.
- TEAM-chunk on osaindeksilista (formaatio), ei ystävä/vihollinen-taulukko (0xB1401, 0xB16E4).
- Overlay-koodi on purettavissa suoraan tiedostosta: stubit osoittavat funktioihin;
  MISN2OP-kirjoittaja (blob 0x3783D), tehtävän päätöskäsittelijä (0x23100-0x23970) ja
  pääsilmukka (file 0x577FC) on paikannettu. Exit-koodi on DGROUP:0x3701.
- LZ-kääre ('LZ' + u32 koko + LZW tavusta 6) on ratkaistu; INST/MWRN/GHUD-kehykset puretaan.
- a2-aim-piste = SPOT on todistettu alkuperäiseksi (REA, STRIKE.EXE 0x56443-0x5645D).
- DOSBox 0.74: MISN-1A lentää alkuperäisessä pelissä; sisäinen Ctrl+F5-kaappaus toimii.

## 2. Toimii, mutta perustuu johtopäätöksiin (DERIVED - ei DOS-vahvistus)

- Lentomalli: DYNM/JDYN kytketty, mutta ei yhtään DOS-vs-port-lentoratamittausta.
- Ohjaamo ja HUD: yksikkötestit ja datajohdetut sijoittelut; ei DOS-vertailua (P0: 0 PASS).
- Laskeutuminen: SPOT-aim uskollinen, touchdown-ylilento (1A 1067 m / 702 m kiitotie) on
  datan mukaista; koneen selviytyminen ilmataistelussa on eri ongelma.
- Tehtävän lopetusehto: portin sääntö `done = mission_complete or _script_success or
  targets_left()==0`; alkuperäisen vastaava on OPEN (päätöskäsittelijä purettu osin).
- Briefingin palkkio: portti lukee VM-rekisteri 1:n debriefissä; alkuperäisen rekisteriluku
  on OPEN (GAMEFLOW_VM väittää static RE:n perusteella).

## 3. Rikki tai avoin (OPEN)

- 39 tehtävää epäonnistuu; valtaosa kuolee ilmataistelussa (88 osumaa koko baselineissa).
- MISN-E2 siemen 1234: pelaaja laskeutuu, 1 vihollinen jää eloon -> ei lopetusehtoa.
- MISN-A1: NO_RESULT (ei päätöstä).
- MISN-11A: sentry-AWACS on suojeltava, mutta tuhotaan; luokittelu nyt oikein, lopputulos ei.
- camp=0:n tarkka merkitys; neutroni-osien käsittely.
- Stubi -> moduuli -mappaus ja int 3F -handlerin asentaja (STRIKE.EXE ei asenna vektoria itse).
- KILL/EXIT-kutsujen polku: callback 0x1569 on moduulisuhteinen, ei paikannettu.
- Landing-testin ristiriita (300 m raja vs. testi).

## 4. Estetty (BLOCKED)

- DOSBox-X ei aja peliä: Origin EMS/JEMM-portti ("Please type SC") - kaikki kokeillut buildit
  2026.12.01/2026.10.01 ja konfiguraatiot epäonnistuivat.
- DOS-debuggeri lentotilassa. [2026-12-20: RATKAISTU - DOSBox-X:n debugger saatiin lentotilaan SCCD-patchilla
  (VCPI DE09 puuttuu); GOG 0.74:ssä ei ole debuggeria. Ks. docs/re/DOSBOX_X_DEBUGGER_SESSION_2026-12-19.md.]
- Käyttäjäpäätökset: jahtauksen lopetus, SAM/ilma-ammunnan väistö vs. letaalisuus,
  kanoninen tehtävämäärä, reg0/reg1-tulkinta.

## 5. Mitä todo-listalla pitäisi olla (ehdotus, priorisoituna)

P0 - suurin epävarmuus ensin:
1. DOS-ajotodiste 0.74-reitillä: HUD luettavaksi (Ctrl+F5), NAV-laskurin vaihtumishetki (3a),
   laskeutuminen (3b) - tämä on ainoa tapa muuttaa DERIVED -> VERIFIED.
   [2026-12-20: numerointi on ristiriitainen - AUDITOINTI-2026-12-16 määrittelee 3a = saapumisehto,
   3b = laskukohta, 3c = debrief-rekisterit. HUD:n NAV-rivi on nyt luettu DOS-ajosta (000 HOME).]
2. Taisteluselviytyminen: väistöpolitiikka vs. hyväksytty letaalisuus (käyttäjäpäätös).
3. E2:n lopetusehto: mitä alkuperäinen tekee, kun pelaaja laskeutuu ja maali jää eloon.
4. 11A: sentry suojeltuna vai ei - päätös + tarvittaessa AI-korjaus.
5. Landing-testin ristiriidan ratkaisu todisteella.

P1:
6. Stubi->moduuli-mappaus ajonaikaisella muistidumpilla (kun peli saadaan käyntiin).
7. MWRN/HUD alkuperäiskuvat käyttöön, kun kehys->tila-mappaus on todistettu.
8. HUD-alaruutujen alkuperäisrakenne (ase/polttoaine/chat/tutka omina kuvinaan).

P2:
9. REQU-mappaus, TEAM[0]-johtajuus, reg1-palkkio, kanoninen tehtävämäärä.

## 6. Rehellinen yhteenveto

Portti on vahvalla pohjalla: se pyörii, testit ovat vihreitä ja alkuperäisdataa luetaan
todistetusti oikein monessa kohdassa (esim. camp, PART, SPOT, PROG-VM). Suurin todistevaje
on DOS-pariteetti: P0-matriisissa on 0 PASS, eli mikään ohjaamon, HUD:n, lentomallin tai
lopetusehdon osalta ei ole vielä todistettu alkuperäisen käytöstä. Seuraava iso askel on
DOS-ajon saaminen siihen pisteeseen, että HUD ja lento voidaan mitata - juuri se työ on nyt
kesken 0.74-reitillä.
