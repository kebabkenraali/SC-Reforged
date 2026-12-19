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

## 7. Seuraavat toimet
- [ ] Tallenna kaikki kaappaukset pysyvään `tmp/dos_oracle/`-puuhun (ei katoa sessioiden välissä).
- [ ] HUD-alaruutujen kaappaukset (W/D/C/R/T/N) DOSBox-X:ssä - todisteet puuttuivat aiemmin.
- [ ] Selvitä `[0x322F]`-kirjoittaja: toista `bpm`, kaappaa heti `ev cs ip`, vertaa koodiin.
- [ ] Kill/missile cam: lennä DOGFIGHT loppuun asti (tappo) ja kaappaa kamera.
