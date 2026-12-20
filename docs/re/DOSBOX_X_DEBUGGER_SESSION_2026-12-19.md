# DOSBox-X debugger -sessio 2026-12-19 (SCCD-patch + ajonaikainen data)

## Tavoite
Saada alkuperäinen Strike Commander käyntiin DOSBox-X:ssä (sisäänrakennettu debuggeri), pelata sitä ja kaapata tiloja debuggerilla Godot-portin vertailuaineistoksi.

## Todisteluokat
- **[OBSERVED]** = nähty ajonaikaisesti (debuggerin tuloste tai ruutukaappaus).
- **[REVERSED]** = johdettu binääristä (capstone/Ghidra).
- **[INFERRED]** = päätelty, vaatii vielä vahvistuksen.

## 1. SCCD-patch [OBSERVED]
DOSBox-X:ssä `SCCD.EXE` jäi otsikkoruutuun. Debuggerilla nähtiin, että `call 0x1B60`
(EMS/VCPI/JEMM-tarkistus) palaa virhekoodilla, jolloin `0x1B9B` hyppää virhepolulle
`0x1BC8` -> virheilmoitus -> `int 21h/4C` (poistu).

Patch hiekkalaatikon kopioon (`tmp/dos_oracle/game/SCCD.EXE`):

| Offset | Ennen | Jälkeen | Merkitys |
|---|---|---|---|
| `0x1B9B` | `74 38` (`je 0x1BD5`) | `EB 38` (`jmp 0x1BD5`) | pakota onnistumispolku |

Tulos: `sccd` etenee `MENU`-otsikkoon sekä DOSBox 0.74:ssä että DOSBox-X:ssä
(2024.03.01). Patch tehdään vain hiekkalaatikon kopioon, ei alkuperäisdataan.

## 2. Juurisyy: VCPI-kutsu DE09 puuttuu [OBSERVED]
DOSBox-X:n debuggerin output näytti pelin aikana:

```
ERROR MISC: EMS:VCPI Call de09 not supported
ERROR BIOS: INT15: Unknown call ax=1209
INT 21h READ warning: DX=39d8h CX=c628h exceeds 64KB, truncating to c628h
INT 21h READ warning: DX=10a1h CX=ef5fh exceeds 64KB, truncating to ef5fh
```

Tämä vahvistaa aiemman epäilyn (EMS/JEMM/VCPI-yhteensopivuus, ks. `SCCD_RE.md`
0x1A5A) ja kumoaa äänikorttiteorian: SCCD:n ongelma ei ollut ääni.
`INT15 ax=1209` liittyy myöhempään muistinhallintakyselyyn, ei käynnistyksen estoon.

## 3. Debuggerin käyttö DOSBox-X:ssä [OBSERVED]
- Avaus: **Alt + Pause**. Avaa erillisen `ConsoleWindowClass`-ikkunan "DOSBox-X Debugger".
- TÄRKEÄÄ: komentorivi **ei tyhjene** komennon jälkeen - uusi teksti liimautuu edellisen
  perään. Paina **Escape** ennen jokaista uutta komentoa.
- Murretut komennot ("Debugger command not recognized") kunnes rivi tyhjennettiin.
- Hyödyllisiä komentoja:
  - `ev ds` / `ev cs ip ds` - rekisterien arvot.
  - `d ds:322f` - asettaa data-näkymän osoitteeseen (tulostaa vahvistuksen konsoliin).
  - `memdump [seg]:[off] [len]` - kirjoittaa muistin `MEMDUMP.TXT`-tiedostoon työhakemistoon.
  - `bpm [seg]:[off]` - muistipiste (arvo muuttuu) -> pysäyttää pelin.
  - `bplist` / `bpdel [n]` - listaa / poistaa breakpointit.
  - `run` - jatka ajoa debuggerissa.
  - `help` - komentolista (sivutettu: Enter = seuraava sivu, Q = poistu).
- Konsolin tekstiä luettaessa: `tmp/dos_oracle/tools/dbg_console.py type "..."` / `shot`.

## 4. Ajonaikainen DGROUP-havainto [OBSERVED]
Debuggerin pysähtyessä lentotehtävässä (STRIKE):
- `ev ds` -> **DS = 75E1** = pelin DGROUP (vahvistettu: lähistön merkkijonot
  "Time Compression %dx", "game paused").
- Muistidump `75E1:322F 64`:
  ```
  75E1:322F   0A 00 00 00 F0 00 0A 00 00 00 00 19 00 00 5A 04
  75E1:323F   00 01 00 00 00 00 01 00 01 00 00 00 8A C6 00 01
  ...
  ```
  eli `[0x322F]` = **0x000A** tässä tilassa.

Tulkinta: `[0x322F]` ei ole tehtävävakio (sama johtopäätös kuin capstone-skannaus
`todo.md` 2026-12-19). Sen tarkka merkitys (16.16-skaala? laskuri?) on yhä **OPEN**:
arvo 0x000A ei suoraan vastaa muotoa `0x10000/jakaja`.

## 5. Muistipiste [OBSERVED] - tulkinta OPEN
`bpm 75e1:322f` + `run` pysäytti heti:

```
DEBUG: Memory breakpoint : 75E1:322F - 00 -> 0A
```

Pysähdyspaikka: `CS:IP = 2C43:025E`, joka on ajastin-ISR:ää (PIT-portit 0x40/0x43,
EOI `out 0x20`). Koodialueen dekoodaus osoittaa, ettei ISR itsessään kirjoita
`[322F]`-osoitteeseen, joten joko
1. debuggeri pysäyttää vasta kirjoituksen jälkeisellä käskyllä, tai
2. keskeytys ehti tulla väliin ennen pysäytystä.
Merkitys: **OPEN** - tarvitaan toistokoe tai tarkempi breakpoint-kohde.

## 6. Käytännön huomio: synteettinen hiiri [OBSERVED]
Synteettiset hiiriklikkaukset (mouse_event) toimivat OPTTEST:in valikoissa
(TRAINING MISSION, BACKUP) mutta eivät ACCEPT-nappiin - käyttäjän oikea klikkaus
sai sen etenemään. Jatkossa: kun klikkaus ei reagoi, pyydä käyttäjää klikkaamaan
tai kokeile näppäimistöä.

## 8. 2026-12-20 jatko: oikea lentotila DOSBox-X:ssä [OBSERVED]

- **ESC ohittaa intron**: alkuanimaatio looppaa ja käynnistyy uudelleen; ESC vie
  varmasti päävalikkoon (käyttäjän vinkki, tässä vahvistettu).
- Oikea lentotila saavutettiin DOSBox-X:ssä (ikkunan otsikko `STRIKE`, ei
  `OPTTEST`): `A` = automaattinen lentoonlähtö, `A` uudelleen = lento
  ensimmäiselle waypointille.
- **HUD-havainto**: HUD:n alarivi näytti lennon aikana `000 HOME`
  (kaappaukset `tmp/dos_oracle/shots/dbx_wp_1.png` ... `dbx_wp_6.png`).
  HUOM: tämä ei ratkaise 3a:ta – 3a on saapumisehto (AREA vs etäisyys),
  ks. AUDITOINTI-2026-12-16.
- **Rajoite**: `ACCEPT`-tyyppiset vahvistusnapit eivät ota synteettistä
  hiiriklikkausta vastaan (samat klikkaukset toimivat BACKUP/CANCEL-nappeihin);
  käyttäjän oikea klikkaus toimii. Tämä on kirjattava jokaiseen sessioon.

### Debugger-todistus lennossa (2026-12-20)

- `EV ds ss es` = **75e1 75e1 75e1** -> DGROUP on 75E1 myös tässä istunnossa
  (aiempi nollatulos 75E1:326F:ssä oli intro-tila, jossa dataa ei ollut vielä ladattu).
- `memdump 75e1:322f 16` lennossa: **`[0x322F] = 0x000A`** (tallessa:
  `tmp/dos_oracle/MEMDUMP_322f_flight_20261220.txt`).
- `bpm 75e1:322f` + `run` -> **"Memory breakpoint : 75E1:322F - 00 -> 0A"**
  (kaappaus: `tmp/dos_oracle/dbg_322f_writer_20261220.png`), pysähdys
  CS:IP = **38CB:0588**. Koodin dekoodaus (`tmp/dos_oracle/MEMDUMP_writer_38cb_570.txt`)
  osoittaa 32-bittistä protected-mode-koodia (GS/FS-ylikirjoitukset,
  `mov [di+1A/1E], ax` - pinomuuttujia), EI DGROUP-kirjoitusta -> BPM:n
  pysäytyspaikka on epäluotettava (sama kuin aiemmin ISR:ssä).
- HEAVYLOG: DOSBox-X kirjoittaa CPU-lokin vasta lopetettaessa; uutta lokia ei
  vielä ole. Vanhat `tmp/dos_oracle/LOGCPU.TXT` (16.12.) ja `LOGCPU_new.txt`
  ovat edellisistä istunnoista. Heavylog jätettiin päälle seuraavaa
  sulkemisanalyysia varten.
- → 2026-12-20 myöhemmin: heavylog kytkettiin päälle ja vahvistettiin konsolista
  ("Heavy cpu logging on."), mutta lokia ei silti kirjoittunut:
  - ensimmäisellä yrityksellä levy C täyttyi (0 GB vapaata) kesken ajon;
  - toisella yrityksellä heavylog ehti päälle, mutta konsoli ei enää ottanut
    komentoja vastaan pelin pyöriessä eikä DOSBox-X:n sulkemishetkellä
    heavylogin tila ollut varma.
  Heavylog kytkettiin lopuksi pois päältä ("Heavy cpu logging off") ennen
  hallittua sulkemista. LOGCPU.TXT ei ole syntynyt kummastakaan ajosta.
  Oikea resepti seuraavaan: keskeytä (Alt+Pause) → ESC → `heavylog` →
  varmista "Heavy cpu logging on." → anna pelin lentää hetki → sulje DOSBox-X
  koskematta heavylogin tilaan uudelleen.
- Seuraava varma keino kirjoittajan tunnistamiseen: anna pelin pyöriä
  HEAVYLOG päällä, sulje DOSBox-X, ja greppaa LOGCPU.TXT:stä DGROUP-siirtymän
  kirjoitukset.

### Waypoint-pikamatka ja flyby-kamera (portin toteutus, tarkistettu koodista)

1. Laukaisu: `F7`/`next_waypoint` tai automaattisesti `--fasttravel`/
   `--approachjump`; vain ilmassa, aktiivinen waypoint, ei vihollisia
   `TRAVEL_SAFE_M`:in sisällä (ellei hold ole vanhentunut).
2. `_spawn_at_waypoint_approach()` (flight_scene.gd:1550): pelaaja siirretään
   10 km ennen waypointia saapumissuuntaa pitkin nokka kohti sitä; siipimiehet
   samaan muodostelmaan. `nav_index` EI etene - viimeinen legi lennetään
   normaalisti, jotta alueen skripti aktivoituu alkuperäisessä järjestyksessä.
3. `approach_jump = true`; `rig.start_jump(JUMP_ANIM_S)` (4 s). Lentomallia ei
   ajeta tänä aikana (`flight_scene.gd:2513-2515`).
4. Kameran liikerata (`camera_rig.gd:_jump`): `b*(-95,15,95)` ->
   `b*(0,7,26)`; katse koneesta `b.z*60` eteenpäin; FOV = `fov*0.82` kerrottuna
   `sin(k*PI)`:llä; up-vektori blendataan maailman ylös suuntaan.
5. Erillinen `start_flyby(4 s)` (`camera_rig.gd:_flyby`): kaari keulan edestä
   vasemmalta hännän taakse (70 m sivu, 6->15 m ylös, 40->-18 m eteenpäin),
   reaaliajassa (`dt / Engine.time_scale`) - käytetään reitin käännöksessä ja
   laskeutumisen alussa.

## 9. Seuraavat toimet

- [ ] Tallenna kaikki kaappaukset pysyvään `tmp/dos_oracle/`-puuhun (ei katoa sessioiden välissä).
- [ ] HUD-alaruutujen kaappaukset (W/D/C/R/T/N) DOSBox-X:ssä - todisteet puuttuivat aiemmin.
- [ ] Selvitä `[0x322F]`-kirjoittaja: toista `bpm`, kaappaa heti `ev cs ip`, vertaa koodiin.
- [ ] Kill/missile cam: lennä DOGFIGHT loppuun asti (tappo) ja kaappaa kamera.
- [ ] Flyby-kameran vertailu DOS-versioon (samat waypoint-tilanteet molemmissa).
