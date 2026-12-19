# RE-suunnitelma: kattavampi disassemblaatio (2026-12-16)

Tavoite: saada VROOMM-overlayiden koodi näkyviin, jotta avoimet kohdat (+0x88 waypoint-saapuminen,
REQU-käsittelijät, MissionResult/CampaignNode) voidaan ratkaista todistein.

Lähtötilanne: MZ-kuva on disassemblattu osittain (docs/PROG_VM.md, GAMEFLOW_VM.md,
CUTSCENE_VM.md, HEADLESS_AUDIT). Overlay-koodi (Borland C++ VROOMM) puuttuu: managerin
segmenttitaulukko on auki, stub-segmentti-ID 0xab1 ei mappaudu tiedostoparagrafeihin.
Työkalut: Capstone (Python), Unicorn (cutscene-jäljitys), DOSBox-X debuggeri.

## Vaiheet prioriteettijärjestyksessä

### 1. Overlay-dumppi DOSBox-X:n muistista (käynnissä)
- Aja peliä DOSBox-X:ssä (normaali versio, ei SCCD:tä).
- Etsi ajonaikainen overlay-segmentti: esim. breakpoint +0x88-kutsupolulla tai skannaa
  muisti merkkijonolla "Runtime overlay error" (VROOMM-managerin sijainti).
- `MEMDUMPBIN` 64 KiB kerrallaan overlay-alueelta -> `tmp/dos_oracle/overlay_seg_N.bin`,
  ja kirjaa CS:IP-osoitteet, joissa overlay-koodi suorittaa.
- Syöte seuraavalle vaiheelle: oikea kuva + oikea kanta.

### 2. VROOMM-managerin rakenteiden purku tiedostosta
- STRIKE.EXE:n overlay-alue alkaa ~0x58bd0 (HEADLESS_AUDIT §15:n mukaan).
- Parsii stub-taulukon (5-tavuiset merkinnät) ja segmenttitaulukon; tavoite:
  stub-segmentti-ID -> overlay-moduuli -> tiedostoparagraph.
- Ristiintarkista vaiheen 1 muistidumpin kanssa: täsmääkö segmentin sisältö johonkin
  tiedostoalueeseen (byte-vertailu) - se antaa mappauksen suoraan.

### 3. Stub -> overlay -kartta ja nimeäminen
- Jokainen `lcall`-stub osoittaa overlay-moduuliin; yhdistä kutsukohdat MZ-kuvasta.
- Nimeä overlayt käyttötarkoituksensa mukaan (esim. "navigation/waypoint", "REQU").
- Tallenna symbolikartta `docs/RE_SYMBOL_MAP.md` -muotoon (offset -> nimi -> todiste).

### 4. Emulointi (Unicorn)
- Laajenna cutscene-jäljityksen menetelmä STRIKE.EXE:n overlay-kutsuihin: aja MZ-kuvaa,
  jäljitä stub-kutsu, ja emuloi overlay-dumppi samassa kontekstissa.
- Edut: toistettava, ei DOSBox-ikkunoita, nopea kokeilla eri skenaarioilla.

### 5. Ghidra-headless
- Lataa MZ-kuva LE-loaderilla ja overlayt käsin oikeille segmenteille.
- Määrittele tietotyypit dokumenteista: PART 62 B, mission struct (+0x34 PART,
  +0x74 TEAM, +0x84 TEAM-lkm), 85 B:n alkio (+0x31 camp, +0x1b id).
- Tuota symbolit ja xrefit vaiheen 3 karttaan.

### 6. Vertailu libRealSpaceen
- Yhteisön toteutus auttaa nimeämisessä ja rakennekuvauksissa; merkitse aina
  "libRealSpace (ei alkuperäinen)".

## Todistekäytäntö
- Jokainen väite: tiedosto+offset tai ajonaikainen CS:IP + kaappaus.
- Luokittelu: REVERSED / INFERRED / OPEN.
- Kirjoitukset vain tmp/-hakemistoihin; alkuperäisdataa ei muokata.

## Binääri-inventaario (Phase 1, 2026-12-16)
Lähde: C:\Gog games\Strike Commander (vain luku). SHA-256:

| Tiedosto | Koko (B) | SHA-256 |
|---|---:|---|
| STRIKE.EXE | 745920 | 883270cd0038fe571376202233b8abf5efb77889e27f4f0caf97dfab7e529cb5 |
| OPTTEST.EXE | 875408 | e8c47cfea7cd280b24d9bdb5c5be66e92447da5a3f7082cf8e6dbb4524eaa1f1 |
| TOPTTST1.EXE | 837248 | 98ec6747a80837e0efb8084cabb86f97076816caebb1903d9da14e15cb308034 |
| MENU.EXE | 165728 | 85147ef71c14a41a38222065859bfa44a4c19c66cf51a89c94da0a9a5a942a29 |
| SCCD.EXE | 9232 | 5dbfe18c528f51b9b1b0c989c1578cb297ba56c64038be7ca9d903dd88e93d01 |
| MKTERR.EXE | 47584 | 08fc4c1777b37e062062a3d1ddeb25540f74e3d60cf14c096654e672f78c8fdc |
| INSTALL.EXE | 101264 | 97a5b10f1fc898481764a5d6e444b0d363d579c6f2dcbd3f41a702d79b219e25 |

Datakontit (ISO/TRE/PAK) inventoidaan erikseen; niitä ei muokata koskaan.

## Ensimmäiset havainnot (2026-12-16, staattinen)

- [VERIFIED] MZ-kuva: 500 640 B (0x7A3A0); tiedosto 745 920 B -> hännässä 245 280 B overlay-aluetta.
- [VERIFIED] Overlay-alue alkaa 0x7A3A0 otsakkeella `FBOV 10 be 03 00 80 11 07 00 79 01 00 00`
  (sama magic löytyy myös OPTTEST.EXE:stä ja TOPTTST1.EXE:stä, yksi esiintymä per tiedosto).
  Ensimmäinen modulo-koodi alkaa 0x7A3B0 prologuella `55 8b ec 83 ec 02` - otsake on siis 16 B.
- [VERIFIED] Stubitaulukko MZ-kuvassa ~0x71D60 alkaen: 5-tavuisia `cd 3f xx xx 00` -merkintöjä
  (esim. 0x71D80 `cd 3f c0 13`, 0x71D85 `cd 3f 7b 13`, 0x71D8A `cd 3f 36 13`...). Operandit
  pienenevät tasan 0x45 (69) joka askeleella - viittaa 69-tavuisiin taulukkomerkintöihin, joiden
  kanta on taulukon lopussa.
- [OPEN] `FBOV`-otsakkeen kenttien merkitys (10 be 03 00 80 11 07 00 79 01 00 00) ja moduulien
  rajat/järjestys. Seuraava: DOSBox-X:n muistidumpin yhdistäminen tähän (vertaa segmentin sisältöä
  häntäalueen tavuihin -> mappaus stub-ID -> tiedosto-offset).
- [VERIFIED] DGROUP = 0x6C4C linkkiaikaisena (käynnistyskoodi `mov dx,0x6c4c; mov ds,dx`, file 0x8200);
  REA:n lineaariavaruudessa se on 0x7C4C0, koska "Borland C++ - Copyright 1991" -merkkijono on
  DGROUP:0x04:ssä (REA vahvisti xrefit 0x3e4bd ja 0x7ae15).
- [VERIFIED] Stubitaulukon operandit (0x13c0, 0x137b, 0x1336 ... 0x04ab) osoittavat DGROUP-datan
  sekaan (merkkijonoja, taulukoita) - eivät 69-tavun deskriptorien alkuihin. Pelkkä 0x45-askel ei
  siis riitä mappaukseen.
- [OBSERVANCE] REA/Ghidra 12.2 avasi STRIKE.EXE:n (dos-mz, x86, load_segment 0x1000; linear =
  file + 0x7E00). VROOMM-managerin ympärillä on `int 3Fh`-kutsuja sisältävää koodia, jonka
  pseudokoodi on epäluotettavaa (self-modifying-tyylinen) - käsittele vain assemblynä.
- [VERIFIED 2026-12-16] **Stubien operandit osoittavat overlay-funktioihin.** Esim. stubitaulukko
  0x71D80 alkaen: `cd 3f c0 13 00` -> offset 0x13C0, `cd 3f 7b 13 00` -> 0x137B, ... ja prologit
  `55 8b ec` löytyvät täsmälleen näistä blobbin osoitteista. 20 peräkkäisen stubin kohteet:
  0x13c0, 0x137b, 0x1336, 0x12f1, 0x1288, 0x1231, 0x11ec, 0x11a7, 0x1150, 0x110b, 0x10c6, 0x1081,
  0x103c, 0x00aa, 0x068f, 0x0a51, 0x09e7, 0x0c07, 0x0c15, 0x0e8e.
  [INFERRED] Koska operandi on 16-bittinen, se on **offset ladatun overlay-segmentin sisällä**
  (max 64 KiB), ei koko blobbin tiedosto-offset. Ensimmäisen taulukon arvot osuvat moduuliin 0,
  joka alkaa blob+0x0:sta; muiden moduulien kohdalla tarvitaan moduulin lataussegmentti.
- [VERIFIED 2026-12-16] **MISN2OP-kirjoittaja löydetty overlaystä:** funktio blob 0x3783D kirjoittaa
  debrief-tiedoston chunkit INVN, INFO, STAT, JETS, KILL, EXIT, DIED, SCOR (sama formaatti kuin
  docs/OP2MISN_FORMAT.md). Tämä on tehtävän päätöskirjaus - EXIT-arvon lähteet ovat seuraava
  tutkimuskohde (kutsujat).
- [OPEN] MISN2OP-kirjoittajan (0x3783D) suoria kutsujia ei löydy blobista eikä sen offset esiinny
  osoitintaulukossa (ainoa 0x783D-sana tiedostossa @0x425D on osa muuta taulukkoa) -> kutsut
  kulkevat todennäköisesti overlay-stubin tai epäsuoran osoittimen kautta, mikä vaatii
  moduulikohtaisen lataussegmentin tai ajonaikaisen todisteen.
- [VERIFIED] **EXIT-arvon lähde:** MISN2OP-funktiossa `push 'EXIT'` ... `mov al,[0x3701]` ->
  kirjoitetaan EXIT-chunkiin (blob 0x37B47). Globaali `DGROUP:0x3701` on tehtävän tuloskoodi:
  kirjoittajia on 10 (arvot 0-6, esim. `c6 06 01 37 XX` @0x57807=0, @0x7DBDE=1, @0x9DB4F=4,
  @0x9DB5C=6, @0xB2099=5). Yksi kirjoittaja on MISN2OP-funktion sisällä @blob 0x382E:
  `if es:[bx+0xa] == [0x5092] -> exit=1 else es:[bx+0xd]++`.
- [OPEN] `DGROUP:0x5092` määrittää exit=1-ehdon: 232 viittausta, alustetaan nollaksi
  (file 0x2D8E6), mutta identiteetti on todistamatta. Seuraava askel: selvittää mikä olio
  0x5092 on (esim. pelaajan osa-id) ja siten tulkita exit-koodit.
- [VERIFIED] **Pelin pääsilmukka = FUN_5c6a_2f5c, file 0x577FC (linear 0x5F5FC).** Se nollaa
  `[0x3701]`:n ja asettaa: 2 = normaalilopetus (toinen haara), 3 = virhe-/hylkäyslasku
  (viestit 0x79ED/0x509E), 6 = JATKA (silmukka uudelleen, ladataan "FUSELAGE"-merkkijonolla
  seuraava vaihe). EXIT-koodin 1 asettaa MISN2OP-läheinen callback (es:[bx+0xa]==[0x5092]).
  Tämä antaa kehyksen tehtävän päätökselle: E2:n kaltainen "ei lopu" tarkoittaa, ettei mikään
  haara aseta koodia 2/3/6:ta.
- [VERIFIED] **Tehtävän päätöskäsittelijä overlayissä:** blob-funktio 0x23100-0x23970. Se nollaa
  kolme lippua ([bp-4], [bp-6], [bp-8]), rekisteröi kolme käsittelijämerkintää (koodit 3, 5, 7,
  callback 0x1569, kentät di+0x2a/0x2c/0x2e) ja päättää lopuksi:
  `[bp-8]!=0 -> exit=4`; `[bp-4]!=0 -> exit=6` (jatka); `[bp-6]!=0 ja arg in (0,3) -> exit=1`.
  Eli exit-koodi 1 = onnistunut paluu vain tietyllä tehtävätilalla, 6 = uusi kierros.
- [OPEN] Callback 0x1569 on moduulisuhteinen offset (ei blob-offset): blob 0x1569 on eri koodia
  (ei lue di+0x2a/0x2e-kenttiä), joten sen paikantaminen staattisesti vaatii moduulin lataussegmentin
  - sama ajonaikainen dumppi kuin stub-mappaus. Todistettu negatiivinen tulos, ei oletus.

## Cockpit-data (2026-12-17)

- [OBSERVANCE] F16-CKPT.IFF (SC.dat/BIGTRE) FORM:INST sisältää RAWS, ALTI, AIRS ja MWRN.
  MWRN INFO (20 B) = u16 [46,140, 91,155, 82,100, 111,109, 3, 0] - kaksi suorakaide-ehdokasta
  ((46,140)-(91,155) ja (82,100)-(111,109)) + 3 + 0. Tulkinta OPEN (voi olla kaksi ruutua ja
  kehysmäärä 3); ei väitetä enempää ilman alkuperäistodistetta.
- [OBSERVANCE] INST-SHAP-pankit ovat LZ-pakattuja: ALTI/AIRS/MWRN alkavat 'LZ'-otsakkeella,
  RAWS on 'SYMB'-kääreessä ('SYMB' + koko + 'LZ'). Portin sc_shape.gd osaa PURKAA kehykset,
  mutta LZ-kääreen purkuun tarvitaan lzw.gd-polku (self.lzw.gd) - seuraava askel, jos
  alkuperäinen MWRN-paneeli halutaan ottaa käyttöön 3.
  → 2026-12-17 [VERIFIED]: LZ-kääre purettu Python-portilla (tmp\lzw_port.py, portattu lzw.gd:stä):
  'LZ' + u32 purkamaton koko + LZW-virta alkaen tavusta 6. Tarkistus kolmella pankilla:
  ALTI 1138 B (0x472), AIRS 1134 B (0x46E), MWRN 1517 B (0x5ED) - kaikki == shape-tiedoston oma
  kokokenttä. MWRN sisältää 6 kehystä: 46x16, 27x15, 45x15, 30x10, 17x10, 29x8.
  MWRN INFO:n ruudut: (46,140)-(91,155) = 45x15 ja (82,100)-(111,109) = 29x9 → kehykset
  jakautuvat 3+3 kahteen paneeliin (INFO loppusanat [3, 0]). Kehys→varoitustila -mappaus on OPEN.
  → 2026-12-17 [VERIFIED]: INFO-rakenne ratkesi vertaamalla purettujen kehysten kokoja INFO-arvoihin:
  INFO = [x1,y1,x2,y2, keskipiste_x, keskipiste_y ...] inklusiivisina. ALTI (161,166)-(193,194) =
  33x29 = kehys f0 (keskipiste 177,179); AIRS (125,166)-(160,194) = 36x29 = f0 (keskipiste 143,179);
  MWRN paneeli1 (46,140)-(91,155) = 46x16 = f0, paneeli2 (82,100)-(111,109) = 30x10 = f3,
  [3,0] = 3 kehystä/paneeli. Kehykset renderöity PNG:inä: tmp/inst_frames/*.png
  (vain harmaasävyt - alkuperäinen paletti puuttuu). Varoitustekstien tunnistus on OPEN.
- [OPEN] MWRN SHAP -kehysten semantiikka (mikä kehys = mikä varoitus) - vaatii joko LZ-purun
  + kehysten visuaalisen vertailun tai DOS-oraclen.
- [OBSERVANCE] Vertailu 2026-12-08-raporttiin: kohdat (a) F-22 MFD-sivut, (d) editoriavainten
  konelajijako ja (f) ALTI/AIRS-koordinaatit on jo korjattu koodissa (cockpit_profile.gd,
  cockpit_instrument_editor.gd:32, cockpit_instruments.gd:85-86) - raportti on siltä osin
  vanhentunut. Ohjaamotestit (cockpit_test, cockpit_systems_test, cockpit_windows_test,
  cockpit_instrument_editor_test, f16_3d_cockpit_test, hud_layout_test, hud_attachment_test)
  ovat vihreitä 2026-12-17.
- [OBSERVANCE] INST-piirtokutsut overlay-funktiosta 0x14900: RAWS -> `lcall 850:20`,
  ALTI -> `808:20`, AIRS -> `808:20`, MWRN -> `858:20` (jokaisen jälkeen yhteinen rekisteröintiapuri
  0x14C14). MWRN-renderöijä on siis stubisegmentissä 858 - kehysvalintalogiikka vaatii saman
  stubi->moduuli-mappauksen kuin muutkin overlayt. Ei arvata kehysmerkityksiä ennen sitä.
- [OBSERVANCE] F16-CKPT GHUD (6067 B) on samaa LZ-perhettä: purettuna 8662 B = 2 kehystä,
  kumpikin 102x200 (pystyliuska). Renderöity: tmp/ghud_frames/GHUD_f0-1.png. Kehykset näyttävät
  HUD-lasin reunaelementeiltä (pystyliuska + alaosa), eivät erillisiltä ase-/polttoaine-/chat-/
  tutkaikkunoilta - ne tulevat todennäköisesti muualta (HUD.IFF / MFD-data). Seuraava askel:
  tarkistaa HUD.IFF ja MONI/MFDS-kuvat samoilla työkaluilla. CHUD on vain 8-tavuinen viittaus
  ('HUD' + nollat).
- [VERIFIED] HUD.IFF (BIGTRE, 7218 B) = FORM:REAL > FORM:CHUD > FORM:LARG + FORM:SMAL, ja kummankin
  sisällä elementit HINF, ASPD, ALTI, LADD, HEAD, COLL, STAL, FUEL, LCOS, TARG, MISD, CIRC, CROS,
  CCIP, CCRP, STRF, TTAG - kukin INFO + LZ-SHAP. Esimerkkejä (LARG): FUEL 31x10, CROS 13x13,
  TARG 3 kehystä (13x13,13x13,11x11), LCOS 13 kehystä, ALTI/ASPD 5x58 (nauhat), HEAD 79x3.
  Tämä on alkuperäinen HUD-symbologia omina kuvinaan - vastaa käyttäjän havaintoa. HUDFONT.SHP /
  SHUDFONT.SHP ovat HUD-tekstifontit.
- [VERIFIED] Lippujen rekisteröinti tarkemmin: jokaiselle lipulle rakennetaan DI:hin kuvaus
  (di+0x28 = 2/4/…, di+0xe = callback 0x1569, di+0x2a = &lippu, di+0x2c = 1, di+0x2e = 3/5/7,
  di+0x24 = [bx+6]), joka annetaan kutsulle 0xa88:0xca. Exit-mappaus: koodi 5 ([bp-8]) -> exit 4;
  koodi 3 ([bp-4]) -> exit 6; koodi 7 ([bp-6]) -> exit 1 (vain tehtävätila 0/3).

- [OPEN] Mikä int 3F -handler asentaa stubit ajonaikaisesti (STRIKE.EXE ei asenna vektoria itse:
  `mov ax,0x253f` -sekvenssiä ei löydy; STRIKE_P-kopiossa "Illegal Unhandled Interrupt 3F").
- [OBSERVANCE] Overlay-blobbin merkkijonot kertovat moduulien sisällöstä (chunk-tagien
  push-immediatit): blob+0x36CDF `MISN`, +0x36E96 `AREA`, +0x36ED1 `SPOT`, +0x36FBE `PROG`,
  +0x3700E `PART`, +0x3704F `TEAM` (oma tehtäväparseri overlayissä, funktio ~0x36BF0);
  +0x13C8E `GHUDW`, +0x15132 `CHUD`, +0x15A1C/+0x15CD5 `HUDMW` (HUD); +0x1A792 `GCAMW`,
  +0x1EDEC `CAMRW` (kamerat - kill/missile cam); +0x37A6C `KILL`, +0x37B34 `EXIT`
  (tehtävän päätös); +0x227B `LAND` (laskuteline/model-chunk, funktio 0x1FD0 = objektimallin
  IFF-jäsennin, ei tehtävän laskeutuminen).
  Koko kartta tallennettu: `tmp/overlay_strings.tsv` (672 merkkijonoa, joista 338 `fh...`-chunk-tagia,
  kukin yhdistettynä sitä ympäröivän funktion alkuun; esim. `fhCKPT`/`fhGHUDW` funktiossa 0x13A13,
  `fhMISN`/`fhTEAM` funktiossa 0x36BF0).
- [OBSERVANCE] Funktio 0x36BF0 disassemblattuna lukee peräkkäin MISN-, VERS- ym. chunk-tageja
  (`push 'MISN'; lcall 0x640:0xc6`) -> overlayissä on oma tehtävätiedoston jäsennin
  (MZ-kuvassa on toinen, 0xB0FA0). Kumpi on ajonaikainen ja milloin, on OPEN.

