# Tallennusformaatti SCB1.22 (base 597 B, tactical 598 B)

Lähteet: libRealSpace `SCState.cpp` (Load/Save + LoadTO/SaveTO, väittää
kopioivansa OPTTEST.EXE:n `Gameflow_SaveGameFile_4DAE8` ja TOPTTST1.EXE:n
`..._5357F`-rutiinit) sekä kaksi DOSBox-istunnosta peräisin olevaa
näytettä (`GENSAVE.TMP`, `TMPSAV.TMP`, 597 B, SC-REFORGED-asennus).
Näytearvot täsmäävät dokumentoituun uuden kampanjan ekonomiaan
(GAMEFLOW_VM: kassa 4850 k$, yleiskulut 1500, varasto 44×SWINDERJ,
16×DURANDAL), mikä vahvistaa kenttien tulkinnan riippumattomasti.

Luokittelu: rakenne = TULKINTA (libRealSpace) + näytevahvistus
(TODISTE) alla mainituille kentille. DOS-yhteensopivuus portin kanssa
ei ole mitattu (KPI 18 säilyy NOT MEASURED): portin oma tallennus on
JSON (`campaign.json`), ei SCB1.22-tiedosto. Save Matrix -keräys
(`docs/SAVE_MATRIX.md`) on yhä tarpeen dynaamisille kentille.

## Base-layout (597 tavua)

| Offset | Koko | Kenttä | Portin vastaavuus |
|---|---|---|---|
| 0x00 | 7 | tunniste "SCB1.22" | – |
| 0x07 | 1 | tuntematon (GENSAVE=0xFF, TMPSAV=0x00) | – |
| 0x08 | 1 | vaihe/journal-indeksi (stage) | `stage` |
| 0x09 | 1 | valittu tehtävä (MLST-indeksi, 255=ei valintaa) | `mission` |
| 0x0A | 1 | nykyinen ruutu/scene-id | `screen` |
| 0x0B | 256 | vaaditut liput (tavu/lippu; 06 asettaa 1, 07 nollaa) | `flags` (bool) |
| 0x10B | 46 | tehtävien onnistumisliput (1/2) | `results` |
| 0x139–0x16E | – | täyttö/ei käytössä näytteissä (0x181–0x182 muuttuu tallenteiden välillä – ks. alla) | – |
| 0x16F | 9×u16le | asevarasto järjestyksessä AIM9J, AIM9M, AGM65D, DURANDAL, MK20, MK82, GBU15, LAU3, AMRAAM (parittomat offsetit 0x16F+2i, korkea tavu näytteissä 0) | `weapons` |
| 0x189 | u16le | kassa (k$, "proj_cash") | `cash` |
| 0x18D | u16le | yleiskulut per lento (k$) | `overhead` |
| 0x191 | u32le | katalogiostot yhteensä (k$) | `purchases` |
| 0x199 | u8 | pelaajan ilmatapot (viimeisin lento? killboard[0] myös) | `pilots[0][0]` |
| 0x19B | u8 | pelaajan maatapot | `pilots[0][1]` |
| 0x19D | 6×6 B | killboard[1..6]: status(+0), spare(+1), air u16(+2), ground u16(+4) | `pilots[1..6]` |
| 0x1C9 | 20 | sukunimi (NUL-terminoitu) | `names.N` |
| 0x1DD | 20 | etunimi | (portti: osa `names`) |
| 0x1F1 | 20 | kutsumerkki | `names.C` |
| 0x205 | u16le | menetetyt koneet yhteensä | `planes_lost` |
| 0x208 | 20 | siipimiehen nimi | `wingman` |
| 0x24C | u8 | tune-modifier (efekti `26`) | ei tallenneta portissa |
| 0x24D | u16le | pisteet | `score` |
| 0x24F–0x254 | 6 | häntä: näytteissä `00 01 00 00 00 00` (0x250=1) – base-kenttä avoin | – |

Näytearvot: GENSAVE (uuden pelin autosave): stage 0, scene 11 (hangaari),
kassa 4850, yleiskulut 1500, varasto [44,0,0,16,36,44,2,10,0],
killboard-esiarvot (30/6, 11/27, 12/18, 22/13, 16/17, 19/16).
TMPSAV (lennon jälkeinen temp-tallennus): stage 1, scene 20, kassa 3350
(= 4850 − 1500 yleiskulut), valittu tehtävä 255.
Nimet näytteissä ovat jäännösroskaa ("gf") – DOSBox-istunnon
nimikenttiä ei ollut alustettu pelaajan syötteellä.

Tunnistetut mutta merkitykseltään avoimet kohdat:
- `0x07`: GENSAVE=0xFF, TMPSAV=0x00. libRealSpace kirjoittaa aina 0xFF
  (Save) – TMPSAV:n 0 viittaa temp-tallennuksen eri kirjoituspolkuun
  (STRIKE-kättely). Avoin.
- `0x181–0x182`: muuttuu GENSAVE→TMPSAV. Mahdollisesti
  plane_costs tai STAT-sana – Save Matrix -keräys ratkaisee.
- `0x250` = 1 molemmissa näytteissä. Tacticalissa sama offset on
  result7-tavu (alla); basessa merkitys avoin.

## Tactical-layout (598 tavua) – erot baseen

Ensimmäiset 580 tavua (0x244) identtiset rakenteeltaan. Sen jälkeen:
- `0x244` (580): 8 hahmolippua (character flags)
- `0x24C` (588): STAT-arvot 3–6 (results[2..5], tavuina)
- `0x250` (592): STAT-arvo 7 (result7-tavu, ks. HEADLESS_AUDIT §13)
- `0x251` (593): tune-modifier
- `0x252` (594): pisteet u32le (basessa u16 `0x24D`:ssä!)

## Huomioita

- Liput ovat tavuja, jotka efektit `06`/`07` asettavat 1/0:nä
  (vahvistettu OPTTEST-käsittelijöistä) – REQU-parien arvojen 2/3/9
  merkitys ei siis voi olla "lipun tavuarvo" (ks. HEADLESS_AUDIT §4).
- Portin JSON-tallennus kattaa vastaavat kentät lukuun ottamatta
  DOS-spesifejä (tune, loaded-tavu, häntä). SCB1.22-luku/kirjoitus
  on mahdollinen jatkotyö Save Matrix -datan jälkeen, ei osa-alueen
  hyväksymisrajaa tällä hetkellä.
- libRealSpace:n Save kirjoittaa 593 tavua (0x251) – DOS-tiedosto on
  597 tavua; hännän 4 tavua jäävät heidän toteutuksessaan pois.
  Syy avoin (mahdollisesti viimeiset kentät hänen structistaan puuttuvat).
