# Alkuperäisten peliresurssien inventaario ja reverse engineering

## Tavoite ja rajaus

Alkuperäisen Strike Commanderin GOG-asennus skannattiin paikallisesta lähteestä
`C:\Gog games\Strike Commander`. Pelisisältö purettiin testejä ja assettien
tutkimista varten hakemistoon `assetit/`. Alkuperäistä `SC.dat`-levykuvaa ei
kopioitu eikä lähdeasennusta muutettu. `assetit/README.md` ja juuren
`.gitignore` merkitsevät kaiken muun kuin README-tiedoston paikalliseksi:
aineistoa ei saa commitoida, julkaista, paketoida tai jakaa.

Skannaaja `tools/asset_audit.py` käy läpi ISO-9660-kuvan, TRE- ja PAK-arkistot
sekä tunnistaa PAK-alkioiden LZW-pakkauksen. Se ei yritä arvata nimettömien
PAK-alkioiden semantiikkaa; tällaiset alkiot säilyvät numeroituina ja
manifestissa näkyy niiden sisältötyyppi silloin, kun tunniste löytyy.

## Mitä purettiin

Lopullinen skannaus: 70 tiedostoa CD-kuvan ISO-tiedostojärjestelmästä ja 4
asennuskansion peliresurssia. GOG:n `unins*`-asennuksenhallintatiedostot jätettiin
pois. Pelisisällön purku tuotti 63 342 tiedostoa, yhteensä 403 313 090 tavua.
CD-kuva oli 197 502 144 tavua (2352 tavun raakasektoreita); sitä ei kirjoitettu
`assetit/`-kansioon.

| Arkisto | TRE-alkioita | Rooli |
|---|---:|---|
| `BIGTRE.TRE` | 545 | Peruspelin `OBJECTS`, `MISSIONS`, `PALETTE`, `GAMEFLOW`, `MIDGAMES`, `INTEL` ja `FONTS`. |
| `LILTRE.TRE` | 27 | Kiintolevyasennuksen pieni yliajoarkisto; mm. ohjaamo- ja tekstuurisisältöä. |
| `TOBIGTRE.TRE` | 584 | Tactical Operations -lisäosan arkisto; sen uudet nimikkeet lisätään peruspelin sisältöön. |
| `TOVOCLST.TRE` | 1 133 | Tactical Operations -lisäosan puhe- ja muut nimikkeet. Pelin lataaja tarvitsee sitä lisäosan keskustelupuheisiin. |
| `VOCLIST.TRE` | 2 301 | Peruspelin puhe- ja äänitiedostot. |

Yhteensä löydettiin ja purettiin **5 TRE-arkistoa / 4 590 nimettyä alkiota** sekä
**777 PAK-arkistoa / 40 124 alkiota** (PAK-laskenta sisältää tunnistetut sisäkkäiset
arkistot). PAK-alkioiden `0x20`-LZW-pakkaus purettiin 18 554 kertaa ja jokaisen
tulosteen pituus vastasi alkion ilmoittamaa pituutta; epäonnistuneita yrityksiä
oli 0. Raaka PAK-alkio säilytetään puretun version rinnalla.

IFF-lomakkeiden tunnistetuista tyypeistä löytyi muun muassa `FORM:REAL` (544),
`FORM:MISN` (84), `FORM:PROF` (207), `FORM:WRLD` (34), `FORM:WEAP` (84) ja
`FORM:CKPT` (5). Luvut ovat manifestin tiedostopolkujen määriä, eivät
deduplikoitujen lähdetiedostojen määriä: sama assetti voi esiintyä useamman
arkiston raakasisällössä ja purettuna.

### Hakemistorakenne ja manifesti

* `assetit/extracted/cd/` sisältää kaikki CD-kuvan ISO-tiedostot alkuperäisine
  CD-polkuineen.
* `assetit/extracted/installed/` sisältää neljä asennuskansion peliresurssia,
  myös `cloud_saves/MAURITAN.PAK`-arkiston.
* `assetit/extracted/tre/` sisältää TRE-alkiot arkistolähteen, alkion indeksin
  ja normalisoidun tiedostonimen mukaan.
* `assetit/extracted/pak/` sisältää PAK-alkiot nimillä
  `entry-NNNNN-flag-XX.bin`; `-decoded.bin` on koon mukaan validoitu LZW-purku.
* `assetit/INVENTORY.tsv` kertoo jokaisesta tulostiedostosta polun, koon,
  SHA-256-tiivisteen, tunnistetun tiedostotyypin, rooliluokan ja lähdearkiston.
  `assetit/SCAN_SUMMARY.json` tallentaa lukumäärät ja tyypit.

Windowsin kielletty `:`-merkki muunnetaan vientipolussa alaviivaksi (esim.
`F:2TW016.VOC` → `F_2TW016.VOC`); alkuperäinen tavuaines on edelleen mukana
lähdearkistossa. Rooliluokat perustuvat tiedostonimeen, TRE-polkuun, IFF-tyyppiin
ja arkistolippuun. Numeroitujen PAK-alkioiden tarkka pelimerkitys ei aina selviä
ilman erillistä formaattipurkua tai visuaalista tarkastusta.

## Mitä formaattien tutkiminen kertoo

* `SC.dat` on raakamuotoinen Mode 1 -CD-kuva, 2352 tavua sektorissa; ISO 9660:n
  datasektori alkaa sektorin tavusta 16. Juuren PAK-arkistot ovat maastoalueita,
  kuten `ALASKA`, `EGYPT`, `MAURITAN` ja `SIBERIA`.
* TRE-taulussa on lukumäärä, datan alku sekä 74-tavuiset nimet, offsetit ja
  koot. Merkintöjen nimet paljastavat pelin sisältöjaon: lentokoneet ja muut
  objektit, tehtävät, kampanjan vaiheet, fontit, paletit ja puhe.
* PAK-taulun ylin tavubitti erottaa tavallisen (`0xE0`) ja pakatun/sisäkkäisen
  (`0x20`) alkion. LZW on LSB-first, koodileveys 9–12 bittiä; `0x100` nollaa
  sanakirjan ja `0x101` päättää virran.
* IFF on big-endian-tyyppinen `FORM`/`CAT `/`LIST`-säiliö. `FORM:REAL` sisältää
  lentokoneiden, aseiden ja muiden 3D-objektien geometriaa ja tekstuureja;
  `FORM:MISN` ja `FORM:WRLD` sisältävät tehtävä-/maailmadataa, ja `FORM:WEAP`
  kuvaa aseita.
* `FORM:CKPT` on ohjaamon säiliö, ei tavallinen `FORM:REAL`-malli. F-16/F-22-
  ohjaamogeometria on `ARTP`-chunkissa, jonka tarkka dekoodaus on edelleen avoin
  tehtävä (`docs/TIEDOSTOFORMAATIT.md`).
* VOC-tiedostot ovat Creative Voice -ääntä. SHP-kuvat ovat indeksoituja,
  RLE-pakattuja VGA-resursseja; alkuperäinen peli piirtää 320×200-näkymän
  paletinvaihdoilla eikä tallenna cutsceneja valmiiksi videoiksi.

## Mitä DOS-ohjelmien reverse engineeringillä on selvitetty

Nämä ohjelmakäyttäytymisen tulokset ovat projektin aiemmista analyysidokumenteista;
asset-skanneri ei disassembloi suoritettavia tiedostoja.

* `SCCD.EXE` lataa ja vaihtaa ohjelmia. `OPTTEST.EXE` hoitaa kampanjan,
  tukikohtaruudut, keskustelut ja GAMEFLOW’n; `STRIKE.EXE` ajaa lennon ja
  tehtäväskriptit. Lentoa ennen/jälkeen tila kulkee `op2misn.iff`- ja
  `misn2op.iff`-tiedostoissa.
* `STRIKE.EXE`:n 16-bittisessä x86-koodissa on VROOMM-overlayt ja 209 sanan
  hyppytaulu opkoodeille `00`–`d0`. Tehtäväskriptit ovat akkumulaattorikoneen
  kahden tavun käskyjä; 47 tehtävää käyttää 62 eri opkoodia. Toiminnot
  (`a1`–`bf`) käsittelevät lentoa, osia, SPOT-kohteita, radioliikennettä ja
  muodostelmia. Tarkat varmennetut ja päätellyt merkitykset ovat
  `docs/PROG_VM.md`:ssä.
* `OPTTEST.EXE`:n GAMEFLOW-tulkki käy läpi 43 efektimerkintää (`00`–`2a`).
  Niihin kuuluvat keskustelut, tukikohtaruudut, välivideot, liput, ehdot,
  varustelu, kirjanpito ja lentoon siirtyminen. Kampanjadata kattaa 49 vaihetta;
  efektien varmuustasot ja käytöt on koottu `docs/GAMEFLOW_VM.md`:hen.
* Unicorn-emulaattorilla tuotetut cutscene-esityslistat osoittavat, miten
  OPTTEST.EXE piirtää SHP-kuvat, kopioi/tyhjentää puskureita, vaihtaa paletteja
  ja toistaa VOC-ääniä. Näistä on tehty remaken toistettavat aikajanat ilman
  alkuperäisen grafiikan tallentamista versionhallintaan (`docs/CUTSCENE_VM.md`).

## Käytetyt ja käytettävissä olevat työkalut

| Työkalu | Mitä sillä selviää |
|---|---|
| `tools/asset_audit.py` | Tämän skannauksen ISO/TRE/PAK-purku, LZW-validointi, SHA-256-manifesti ja luokittelu. Pythonin vakiokirjasto. |
| `game/scripts/formats/` | Pelin ajonaikaiset ISO-, TRE-, PAK-, LZW-, IFF-, PALT- ja REAL-lukijat; vertaa skannaustuloksia varsinaiseen käyttöön. |
| Capstone / `tools/decompile/pura_tulkit.py` | 16-bittisen DOS-koodin ja VROOMM-overlayjen disassembly sekä VM-taulujen paikantaminen. Tulosteet pysyvät `alkuperainen_purku/`-kansiossa. |
| Unicorn / `tools/cutscenes/trace_mid.py` | Alkuperäisen cutscene-käsittelijän ajo emulaatiossa; piirtotapahtumien, paletteiden ja ääniviitteiden aikajana. |
| `tools/origin_rle/`, `tools/cutscenes/shp.py` | SHAPE- ja täysruutukuvien RLE-purku PNG:ksi; yksittäisten grafiikka-assetien tarkastus. |
| Originator (`tools/originator/`) | GUI-tarkastus ja vienti PAK/TRE/IFF-, RLE-, paletti-, 3D-, ääni- ja cutscene-resursseille. Paikallinen työkalu, ei versionhallintaan. |

`docs/PROG_VM.md`, `docs/GAMEFLOW_VM.md`, `docs/CUTSCENE_VM.md`,
`docs/TIEDOSTOFORMAATIT.md` ja `docs/DEVELOPMENT_TOOLS.md` sisältävät tarkemmat
toimintakuvaukset. Tässä tehtävässä ei tehty uutta Ghidra-projektia eikä
alkuperäisten binäärien uutta disassembly-kierrosta; yllä olevat DOS-havainnot
viittaavat näihin aiempiin, dokumentoituihin Capstone-/Unicorn-analyyseihin.

## Testikäyttö ja rajat

Purkutulos sopii yksittäisten tiedostojen formaatti-, malli-, tehtävä-, ääni- ja
kuvatesteihin ilman CD-kuvan lukemista. Esimerkiksi:

```powershell
python tools\asset_audit.py extract --source "C:\Gog games\Strike Commander" --output assetit
python -m unittest tools.tests.test_asset_audit
```

Koko pelin normaali resurssilataus ei vielä käytä tätä dump-hakemistoa suoraan:
`game/scripts/core/sc_data.gd:mount()` vaatii edelleen `SC.dat`-kuvan ja rakentaa
virtuaalisen tiedostoindeksin alkuperäisistä arkistoista. Täyden peliajon ja
CD-pohjaisten integraatiotestien lähteeksi tarvitaan siis yhä alkuperäinen
asennus; tämän työn skannerin testit toimivat itsenäisesti synteettisillä
ISO/TRE/PAK-esimerkeillä.