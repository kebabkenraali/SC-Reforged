# PART-taulu – paikannuksen tila

Status: **AVOIN** – osoitetta ei vielä tunneta. Tämä dokumentti kokoaa
todisteet, jotta paikannus on toistettavissa.

## Mitä tiedetään (todiste)

- Mission-tiedostot `MISSIONS/MISN-*.IFF` (47 tehtävää) luetaan `SCData`:n
  kautta; muoto: `docs/OP2MISN_FORMAT.md`.
- DOS-ajossa 16 MB:n lineaarinen muistiskannaus (256 × 64 KB) ei löytänyt
  konenimiä (`C130DES`, `MIG21`, `F-16DES`) eikä C-130:n ankkurikoordinaatteja
  (-13716, 1751, -13716) int16/int32/float-muodossa → data ei ole
  päämuistissa yhtenäisenä rakenteena.
- `STRIKE.EXE` sisältää EMS-keon hallintamerkkijonot (`EMS Used/Left/BigBlock`,
  `EMS heap`, `JEMM`) → vahva hypoteesi: PART-data asuu EMS-sivuilla tai
  VROOMM-overlayssa (HYPOTEESI, ei todistettu).
- `BPINT 21 3F` -breakpoint toimii: lentotilassa kaapattiin 512 tavun
  lukupuskuri (402 ei-nollaa). Mekanismi on todistettu.

## EMS-tutkinta 2026-12-11 (uusi)

Ajonaikainen EMS-tila lennon aikana (`DOS EMS` debuggerista):

```
Handle  Address   Size
     0  00110000  00060000   (384 KB)
     1  00170000  00018000   (96 KB)
     2  00188000  00020000   (128 KB)
     3  001a8000  00780000   (7.5 MB)
page frame 0x000e0000-0x000effff; EMS-ajuri: ORIGIN'S EMMXXXX0
```

Menetelmä: koska `INT 67` -mappaus ei vaikuta debuggerin kautta laukaistuna
(todettu kontrollikokeella: sivut 0 ja 1 antoivat identtisen sisällön),
kahvojen taustamuisti luettiin GDT:n vapaan NULL-deskriptorin (0x68) kautta:
`SM 18:0068 FF FF <lo> <mid> 92 00 00` → `MEMDUMPBIN 68:0 <n> <file>` →
palautus nollaksi. Näin dumpattiin koko kahva 3 (7.5 MB) ja kahvat 0-2.

**Tulos: ei osumia.** Konenimet eivät ole muistissa ASCII-merkkijonoina
eivätkä ankkurikoordinaatit int16/int32/float-muodossa yhdessäkään EMS-kahvassa.
Kahvat 0-2 ovat pääosin tyhjiä (0x55-täyte); kahva 3 sisältää VROOMM-dataa
(mm. XMIDI-musiikkia ja käynnistyksen jäänteitä).

**TULKINTA:** alkuperäinen ei säilytä PART-rakennetta koneniminä vaan
numeerisina indekseinä (malli-id, koordinaatit omassa muodossaan). Seuraava
haku kannattaa tehdä MISN-tiedoston raakabittien mukaan (tunnetut kenttäarvot,
esim. PART-recordin tavujono) – ei nimillä.

### Raakatavuvertailu 2026-12-11 (uusi)

Kaikki 113 `MISSIONS/*.IFF`-tiedostoa dumpattiin (`game/tools/dump_mission.gd
--outdir=...`, yhteensä 312 KB) ja jokaista verrattiin EMS-dumppeihin
(korkean entropian 32 tavun ikkunat, 8 ikkunaa/tiedosto):

**0 / 113 tehtävää löytyi** – tehtävätiedostojen sisältö ei ole EMS:ssä
tavutasolla (EMS sisältää VROOMM-overlay-koodia ja musiikkia). MYÖS
`C130DES`-tyyliset nimet ja C-130:n ankkurikoordinaatit puuttuvat kaikista
kahvoista.

### Tärkeä tarkennus: tehtävää ei ollut ladattu (2026-12-11)

DOSBox-X:n ikkuna oli koko EMS-tutkinnan ajan **OPTTEST-valikossa**, ei
lennossa – tehtävää ei siis ollut ladattu muistiin lainkaan. Tämä selittää
nollatulokset osaltaan. Lisäksi CAST/AREA-nimet ("PLAYER", "STERN",
"Strike Base") puuttuivat EMS:stä kokonaan → MissionScenario **ei asu
EMS:ssä**.

### Mitä libRealSpace-rekonstruktio kertoo (TODISTE, lähde
### `tools/librealspace/doc/decomp/DATA_MODEL.md` § mission loader)

- MissionScenario-rakenne: `si+0x09` nimi, `+0x1A` AREA, `+0x2E` CAST,
  `+0x34` **PART** (lista vaihtelevan kokoisia recordeja, alkaa
  `<u16 entity_id><char[8] type>`), `+0x3A` PLAY (SCNE-recordit 0x27 o),
  `+0x40` PROG, `+0x48` FLAG, `+0x58/5C/60/64` HOME-alue + sijainti.
- **Koordinaatit ovat fixed-point (÷256)** – ei float32! Tämä selittää
  miksi float/int32-ankkurihaut epäonnistuivat.
- SCNE-recordin pituus 0x27 tavua; PART-recordin tyypit ovat sekakirjaimisia
  (`C130des`, `F-16des`, `RWYEXT18`) – ISOILLA kirjaimilla tehdyt haut ovat
  vääriä.

**Seuraava askel:** aja tehtävä lataukseen asti (OPTTEST-valikko vaatii
hiiriklikkauksen; klikkityökalu `tmp/dbx/tools/mouse_click.py` on
rakennettu ja koordinaattimappaus on kalibroitu suuntaa-antavasti), sitten
etsi MissionScenario muistista fixed-point-arvoilla ja `PLAYER`/`STERN`-
merkkijonoilla, ja aseta watchpoint `si+0x34`-PART-listalle. Hotspot-
suorakaiteet alkuperäisruutuihin saadaan portista: `base_screen.gd`
tulostaa ne `--debug_hotspots`-lipulla (esim. `Talk to Miguel@90,116,21x21`).

### Istuntotila 2026-12-11 (uusi)

- OPTTEST-päävalikko vahvistettu: CONTINUE GAME / LOAD GAME / START NEW GAME
  / TRAINING MISSION / VIEW OBJECTS.
- **Tärkeä käyttäjän vahvistama seikka:** jos valikossa ei klikkaa mitään
  hetkeen, peli alkaa pyörittää alkuintroa uudelleen. Ennen minkään napin
  painamista on siis painettava **ESC** (pysäyttää intron) ja vasta sitten
  klikata haluttua kohtaa.
- `STRIKE.EXE Fugitive sc.cfg -v -g` suoraan DOS-kehotteesta palaa takaisin
  kehotteeseen - STRIKE tarvitsee OPTTEST-ketjun lataaman ympäristön, joten
  valikon ohitus ei onnistu pelkällä komentorivillä.
- Hiiriklikkaus OPTTEST-ruutuun toimii (`tmp/dbx/tools/mouse_click.py`,
  ikkunasuhteellinen `--frac`-tila; ruutu vaihtuu todistetusti). Valikkokohteiden
  tunnistus ruudusta vaatii OCR:ää - tesseract puuttuu, joten seuraava askel
  on pelin oman bittifontin mallinnus tekstintunnistukseen tai käsin
  kalibroitujen klikkipisteiden sarja ruutu kerrallaan (ESC ensin!).

**Seuraava hypoteesi:** PART-taulu on DOS-extenderin heapissa (>1 MB lineaarinen),
ja tehtävätiedosto on jäsennelty rakenteeksi (ei raakabufferina). Siksi
seuraava askel on tehtävän latauksen read()-aikajanan kaappaus breakpointilla
ja jäsennetyn rakenteen etsintä sen jälkeen – tai PART-taulun löytäminen
koodin kautta (PROG-VM viittaa part-tauluun, `docs/PROG_VM.md`).

## Seuraava koe (toistettava resepti)

```
# Kun tehtävä ladataan (INT 21h AH=3D avaus, AH=3F luku):
EXEC BPINT 21 3D
EXEC RUN
# breakpointin laukeamispisteessä: lue BX (kahva), AX (tila)
EXEC BPINT 21 3F
EXEC RUN
# luvun jälkeen: kaapaa puskuri DS:DX ja pituus CX
EXEC MEMDUMPBIN DS:DX CX <dump>\part_read_<n>.bin
EXEC BPDEL *
EXEC RUN
```

Kirjaa jokaisesta luvusta: tiedostokahva, pituus, sisällön hash → aikajana,
josta PART-rakenteen hetki ja sijainti löytyvät.

## Kun osoite löytyy

Kirjaa tähän: selector, lineaarinen osoite, omistava moduuli
(STRIKE.EXE / overlay / EMS-sivu) ja sen jälkeen watchpoint-ajot
(`tmp/save_matrix/part_watchpoints.csv`).
