# Emulaattorit ja debuggerit – käyttösuunnitelma (2026-12-21)

Tässä dokumentissa: mitä työkaluja koneella on, miten niitä käytetään pelin
mekaniikan tutkimiseen ja toteuttamiseen, ja mitä automatisointi vaatii.
Alkuperäinen pelidata on vain luku – kaikki ajot tehdään kopiolla.

## 1. Työkalut

### DOSBox-X (asennettu, käytössä)
- `tools/dosbox-x/` (portable 2024.03.01) + sandbox `tmp/dos_oracle/`.
- Sisäänrakennettu debugger: `Alt+Pause`.
- Käytetty tässä projektissa: `memdump`, `ev` (rekisterit), `bpm` (muistipiste),
  `bplist`/`bpdel`, `run`, `heavylog` (CPU-loki, kirjoittuu vasta lopetettaessa).
- Rajoitukset: `bpm` pysähtyy epäluotettavaan paikkaan (ISR / protected-mode),
  ei tarkkaa watchpointia kirjoittavaan käskyyn.

### Bochs 3.1.devel (rakennettu MSVC:llä, debugger mukana)
- Binäärit: `tools/bochs/` (bochs.exe, bximage.exe, BIOS-ROMit). Gitignoressa.
- Rakennus (toistettavissa):
  1. `git clone https://github.com/bochs-emu/Bochs`
  2. VS 2022 Build Tools + Windows SDK (asennettuna).
  3. Git Bashissa MSVC-ympäristössä: `sh ./.conf.win64-vcpp` (generoi `config.h`:n;
     sisältää `--enable-debugger --enable-debugger-gui`).
  4. `nmake MAKE=nmake`
- Edut DOSBox-X:ään nähden:
  - tarkat watchpointit (`watch`), jotka pysähtyvät **kirjoittavaan käskyyn**,
  - askel-kohtainen suoritus (`s|step`, `p|next`), pino ja rekisterit (`r`, `sreg`, `page`),
  - magic breakpointit (`setmagicbps`),
  - komentotiedostot (`source`) → **automatisoitavissa** ilman GUI:ta.
- Käynnistys debuggerilla: `bochs.exe -q -f bochsrc -debugger` (todettu toimivaksi;
  ilman `-debugger`-lippua debuggeri ei avaudu).
- Huom: GDB-stub **ei ole tässä buildissa** (`BX_GDBSTUB 0`). Jos halutaan GDB-pohjainen
  automatisointi, lisää configureen `--enable-gdb-stub` ja rakenna uudelleen
  (huom. se poistaa handler-chaining-nopeutukset – hitaampi, mutta kelpaa debuggeriin).

### MSVC Build Tools (jo asennettu)
- VS 2022 Build Tools + `cl.exe` 14.44 + Windows SDK 10.0.26100.
- Käytetään Bochsin (ja tarvittaessa DOSBox-X:n) omaan käännökseen.

## 2. Miten emulaattoreita käytetään tässä projektissa

1. **Oracle-ajo**: annetaan alkuperäisen pelin ajaa sama tehtävä kuin portin
   testi, ja verrataan lukemia (ampumatarvikkeet, kestot, vihollismäärät).
2. **Muistitutkinta**: etsitään muuttujia (esim. `[0x322F]`) lennon aikana ja
   seurataan niiden kirjoituksia.
3. **Mekaniikan todentaminen**: esim. vahinkomalli (docs/DAMAGE_MODEL_RE.md) –
   montako osumaa kone kestää, mikä järjestelmä vaurioituu.
4. **Toteutus**: löydös siirretään porttiin ja varmistetaan headless-testillä.

## 3. Automatisoinnin suunnitelma

- Bochs + debugger-komentotiedosto (`source commands.txt`): kiinteä sekvenssi
  (esim. "aja kunnes nappia painetaan, sitten `watch 75e1:322f`, tallenna CS:IP
  ja rekisterit"). Sama kaappaus on toistettavissa ja tallennettavissa
  koneluettavana lokina.
- Bochs GDB-stub (vaatii uudelleenbuildin `--enable-gdb-stub`): `bochs --gdb`,
  jolloin gdb-skripti tai oma RSP-client voi ohjata ajoa ohjelmallisesti.
- DOSBox-X: kaappaukset ruuduista ja MEMDUMP-tiedostoista jo skriptattuja
  (`tmp/dos_oracle/tools/`).

## 4. Este: Bochs tarvitsee käynnistettävän DOS-levykuvan

Bochsille ei voi antaa pelkkää kansiota (toisin kuin DOSBoxille) – tarvitaan
käynnistettävä kuva (IO.SYS/MSDOS.SYS/COMMAND.COM + peli). Koneella ei ole
valmista DOS-levykuvaa. Vaihtoehdot:

1. **FreeDOS-kuva** (vapaa, virallinen boot-kuva) + peli asennettuna kuvaan.
2. **FAT-kuva** tehdään tyhjästä (esim. Pythonilla tai mtoolsilla) ja siihen
   kopioidaan GOG-asennus; käynnistys vaatii silti DOS-kekreen.
3. Pelkän **debuggerin** käyttö pienellä testiohjelmalla (esim. oma DOS-testi),
   ei koko peliä – nopein tapa todeta Bochsin watchpoint-toiminto.

Kun kuva on olemassa, Bochs-konfiguraatio on pieni (`bochsrc`):
`romimage`, `vgaromimage`, `ata0-master: type=disk, path=..., mode=flat`,
`boot: disk`, `display_library: win32` tai `nogui`.

## 5. Cheat- ja kehittäjäjutut pelissä

### Alkuperäinen peli (hyödynnettävissä orakkelityössä)
- **Tallennuksen muokkaus** – SCB1.22 (591 tavua, ei salausta), kentät
  dokumentoitu `tools/librealspace/doc/cheatcodes.txt`:ssä:
  - `0x000B-0x010A` 256 tehtävälippua (edellytykset/tila)
  - `0x010B-0x0138` 46 tehtävän onnistumislippu
  - `0x016F-0x017F` asevarasto (AIM-9J/M, AGM-65, Durandal, MK-20, MK-82, GBU-15, LAU-3, AIM-120)
  - `0x0189-0x018E` rahat (16-bittinen, x1000)
  - `0x0199-0x019B` ilmamaa-/maamaavoitot
  - `0x019D-0x01C4` kill board 6 siipimiehelle
  - `0x024D-0x024E` pistemäärä
  - → Tällä voi **hypätä suoraan haluttuun kampanjavaiheeseen/tehtävään**
    (esim. 11A) ja tehdä orakkeliajoja ilman koko kampanjan pelaamista.
- DosBox-X/Bochs-debuggerit itse (ylempänä).

### Portti (testikäyttöön)
- `--god` / `--godmode` / `--invincible` – pelaaja ei voi tuhoutua
- `--endless_ammo` – ohjukset/heitteet eivät lopu
- `--kill_enemies` – kaikki viholliset/maalit tuhoutuvat heti
- `--no_enemies` – ei vihollisia (testaa reittiä/skriptiä rauhassa)
- `--ap_fire`, `--auto_loadout`, `--seed=N`, `--log`, `--det`,
  `--shot_stages=DIR`, `--campaign_flight_timeout=S`
- Kaikki kirjattu `docs/DEVELOPMENT_TOOLS.md`:hen; `cheats_test` vahvistaa
  god moden ja loputtomat ammukset.
