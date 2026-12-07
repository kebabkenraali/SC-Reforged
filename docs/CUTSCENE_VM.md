# Alkuperäisen pelin esityskone: intro, cutscenet, keskustelut ja lentoon paluu

Tämä on omin sanoin kirjoitettu yhteenveto siitä, miten alkuperäinen Strike Commander
(1993) rakentaa tarinavälit ja miten remake toteuttaa saman. Lähteinä on käytetty
paikalliseen `alkuperainen_purku/`-kansioon purettuja käsittelijöitä, projektin omia
tiedostomuotolukijoita ja DOS-emulaattorilla talletettuja esityslistoja. Mitään
alkuperäistä koodia tai tekstiä ei ole kopioitu tähän dokumenttiin.

## 1. Ohjelmien työnjako

- `SCCD.EXE` on lataaja ja vaihtaa ohjelmaa tarpeen mukaan.
- `OPTTEST.EXE` ajaa kampanjan: tukikohtaruudut, keskustelut, cutscenet, GAMEFLOW,
  talouden ja aseiden latauksen.
- `STRIKE.EXE` ajaa itse lennon ja tehtäväskriptin (PROG-VM).
- Lentoon siirryttäessä OPTTEST kirjoittaa `op2misn.iff`:n ja tallentaa tilansa;
  STRIKE kirjoittaa lennon jälkeen `misn2op.iff`:n (tulokset, jäljelle jääneet
  aseet, pudotukset, palkkio), jonka OPTTEST lukee ja jatkaa kampanjaa.

Lähteet: `docs/GAMEFLOW_VM.md` ( OPTTEST 0xb916 / 0xba50 ), `docs/PROG_VM.md`
( STRIKE 0x54b5e / 0x55711 ).

## 2. GAMEFLOW: mikä esitys milloinkin

Kampanjadata on `GAMEFLOW/GAMEFLOW.IFF` (lisäosalla `GAMEFLO2.IFF`). Efektit,
jotka tuottavat esityksiä:

| Efekti | Alkuperäinen | Remake |
|---|---|---|
| `00 n` | keskustelu n | `ConversationPlayer` |
| `01 n` | tukikohtaruutu n | `BaseScreen._build_screen()` |
| `02 n` | tarinavälivideo MIDn | `CutsceneVM` (`midN.json`) |
| `08 n` | maisemakuva / establishing shot n | `CutsceneVM` (`estN.json`) |
| `12 n` | kuljetusanimaatio kartalla | `CutsceneVM` (`transN.json`) |
| `16 n` | aseidenlatausruutu (ehto) | `LoadoutScreen` |
| `18 n` | musiikki | `Music` |
| `03 n` / `0e` | valitse tehtävä / lennä | `FlightScene` |
| `0d n` / `0f` | seuraava vaihe | `Campaign.enter_stage()` |

Koko kampanjan alussa pelataan MID1 (`campaign.gd:start_new()`); se on remaken
"intro". Tactical Operations aloittaa omalla vaiheellaan ilman peruspelin MID1:ä.

## 3. Cutscenet: miten kuva syntyy

Alkuperäinen ei tallenna videoita. Se piirtää 320×200 -näytölle **indeksoituja
SHP-muotoisia kuvia** (Wing Commander -tyyppinen RLE), kopioi puskureita, täyttää
suorakulmioita ja vaihtaa VGA-palettia. Äänet ovat `VOCLIST.TRE`:n VOC-leikkeitä.

Remaken tie on kahden vaiheen:

1. `tools/cutscenes/trace_mid.py` ajaa OPTTEST.EXE:n unicorn-emulaattorissa ja
   korvaa käynnistysintrun kutsun halutulla MID/EST/TRANS-funktiolla. Se kirjaa
   aikaleimalla varustetun **esityslistan**: `draw`, `sdraw`, `copy`, `fill`,
   `pal`, `table` ja `voice`. Kuvaviittaukset tunnistetaan SHP-tavujen MD5:llä,
   joten lista sisältää vain viittaukset arkistoon, ei itse kuvia.
2. `game/scripts/ui/cutscene_vm.gd` lukee listan ajonaikaisesti, purkaa SHP:t
   pelaajan omasta asennuksesta, pitää puskurit 8-bittisinä ja muuntaa ne
   näytölle nykyisen paletin kautta shaderissa. Tämä säilyttää palettihäivytykset
   ja stereokuvauksen ilman että alkuperäistä dataa tallennettaisiin projektiin.

Talletetut listat ovat `game/data/cutscenes/` (esim. `mid1.json` 844 kt,
`trans0.json` 574 kt, `est0..17`). Ne ovat omaa johdettua dataa: niissä ei ole
alkuperäistä grafiikkaa eikä repliikkejä.

### Pinnat ja ikkunarajaus

Esityslistan `surface`-operaatio antaa pinnan nimen, segmentin, perusosoitteen,
rivin pituuden ja **ikkunasuorakulmion**. Useat nimet voivat osoittaa samaan
segmenttimuistiin (esim. `screen` ja `fd2a`), jolloin ikkuna rajaa, mihin kohtaan
saa piirtää. Remake (`cutscene_vm.gd`) rajaa piirron ikkunaan, kuten alkuperäinen
tekee. Tämä varmistettiin DOS-emulaattoria vastaan:
`reference.py` 1 15807 antaa alkuperäisen ruudun, ja **emulaattori vs. remake
= 0,0 % ero**. Referenssirenderöijä `render_tl.py` ei aiemmin rajannut, mikä näytti
mid1:ssä 24 %:n eron alaosassa (rivit 152–199); rajaus lisättiin ja sen jälkeen
emulaattori vs. render_tl = 0,0 %.

## 4. Keskustelut

Keskustelujen skriptit ovat `GAMEFLOW/CONV.PAK`:ssa, yksi LZW-pakattu merkintä
per keskustelu. `game/scripts/formats/sc_conversation.gd` purkaa komennot:

- `00` = taustakuva,
- `01`/`02` = hahmo ryhmäkuvassa / hahmo puhuu,
- `03` = kasvokuva (moodi, tausta, sijainti, ääni, teksti),
- `04` = sama puhuja jatkaa,
- `0a` = kuvateksti,
- `0b`/`0c` = kyllä/ei-kysymys ja hyppy,
- `0e` = briefing-merkki,
- `0f` = siipimiehen valinta.

Ääniviitteet osoittavat `VOCLIST.TRE`:hen (`F:<nimi>.VOC`). Kasvot ja suun
animointi tulevat `CONVSHPS.PAK`:sta: `conversation_player.gd` käyttää suun
framejä 2–11, silmien sulkemista (12), hiuksia (1) ja vaatteita (34).
Tactical Operations lisää omat `CONV2.PAK`-, `CONVSHP2.PAK`- ja
`TOMIDVOC.PAK`-arkistonsa; `Art._pak()` yhdistää ne peruspelin päälle.

Briefing on tavallinen keskustelu, jonka `0e`-merkki osuu tehtävään; debrief
ja paluu tulevat GAMEFLOW:n seuraavasta vaiheesta (usein `00`, `02` tai `08`)
sen jälkeen kun STRIKE on kirjoittanut `misn2op.iff`:n.

## 5. Lento ja paluu

Tehtävän oma logiikka on `MISSIONS/MISN-*.IFF`:n PROG-lohkoissa. Se on
akkumulaattorikone, jonka toiminnot (`a1`–`bf`) ohjaavat osia: nouse, laskeudu
SPOTiin, lennä reittiä, saata, hyökkää, lähetä radioviesti (`ab`). Radioviesti
viittaa INTEL-hahmon MSGS-tauluun ja VOCLIST-äänteen. Tehtävän lopetuskoodi
(`0f`) kulkee `misn2op.iff`:n `STAT`-lohkossa; GAMEFLOW lukee sen ehdolla
`20 n` ja päättää seuraavan vaiheen. Näin "lento → debrief → paluu cutscene"
on sama koneisto kuin muukin kampanja.

## 6. Vaihtoehtoinen tekniikka: paikallinen videotallennus

Koska pelaajalla on alkuperäinen asennus ja aikaa, esityslistat voi myös
renderoida **valmiiksi kuvasarjaksi** paikallisesti. Tämä on teknisesti
yksinkertaisempaa ja varmempaa kuin listan toisto ajonaikaisesti:

- `tools/cutscenes/render_tl.py` ottaa `midN.json`:n ja ajankohdat, purkaa
  SHP:t projektin omilla lukijoilla ja kirjoittaa PNG-framejä.
- `tools/cutscenes/record_video.py` automatisoi koko ketjun: renderöi framet,
  kokoaa sprite-sheetin, kirjoittaa `manifest.json`:n (fps, kuva-alue,
  aikaleimat) ja voi tehdä myös animoidun GIF:n. Kokeiltu 24.11. aikajonalla
  `est0`: 6 frameä 320×200, sheet 960×400, kaikki `alkuperainen_purku/videot/`-kansiossa
  ja gitignored. `magick identify` vahvisti kuvat; `magick montage` -sheetissä
  näkyi alkuperäinen katumaisema.
- Kuvat voidaan koota sprite-sheetiksi tai animoiduksi GIF/APNG:ksi
  (ImageMagick/PIL). Godot 4 ei tue mp4:ää oletuksena; VideoStreamTheora käyttää
  `.ogv`:ä, joten mp4 vaatisi ffmpegin ja erillisen pluginin. Sprite-sheet
  toimii kaikkialla ilman koodekkia.
- Tallennus kuuluu ehdottomasti `alkuperainen_purku/videot/`-kansioon
  (gitignore), ei repositorioon eikä demopakettiin. Se on pelaajan oma
  kopio omasta pelistään, vain paikalliseen käyttöön.
- Varmuuden hinta: generaatioaika ja levytila. Yksi MID voi olla yli 100 s; kaikkien
  40 listan renderointi voi kestää pitkään, mutta se tehdään kerran.

Tämä ei korvaa omaa toteutusta: remake lukee edelleen kaiken pelaajan
asennuksesta ajonaikaisesti, ja videot olisivat vain valinnainen paikallinen
apuväline, jos käyttäjä haluaa täsmällisemmän toiston.

## 7. Tila

- Toteutettu: GAMEFLOW-, PROG- ja esityslistatulkki; 40 tallennettua aikajonaa;
  keskustelut puheineen; musiikki joka polussa; paluucutscenet.
- Auki: TOPTTST1.EXE:n tarkka aikajana (emulaattori ajautuu dataan), jotkin
  opkoodit (`a9`, `b1`–`b5`, `bf`), videotallennuksen automatisointi.
- Kaikki paikallinen purkuaineisto on `alkuperainen_purku/`:ssa eikä kuulu
  versionhallintaan.
