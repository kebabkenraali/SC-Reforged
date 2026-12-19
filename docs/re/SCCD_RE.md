# SCCD.EXE - Reverse Engineering (sessio aloitettu 2026-12-07)

## Tavoite
Ymmärtää alkuperäisen `SCCD.EXE`-käynnistimen rooli ja ketjutus (SCCD -> INSTALL/MENU/STRIKE/OPTTEST/MKTERR) sekä määrittää, mitä siitä pitää mallintaa Godot-porttiin.

## Lähde / rajat
- Binääri: `C:\AI_Projektit\SC-REFORGED\SCCD.EXE` (9232 tavua, GOG SC CD-ROM Edition).
- Vain luku -analyysi + runtime-havainnointi. Ei alkuperäisdatan muokkausta.
- Tämä on **käyttäytymisanalyysi** porttia varten, ei binäärikoodin kopio.

## Staattinen perusfakta (MZ-headeri)
- Koko: 9232 B
- MZ: pages=19, header_paragraphs=32, header_size=512
- Entry: CS:IP = 0184:0000, SS:SP = 0106:0100
- Reloc table offset: 62, overlays: 0

Tulkitseminen: pieni DOS MZ EXE, ei overlayja EXE:n sisällä; viittaa erilliseen `jemm.ovl`-tiedostoon.

## Merkkijonot / string-xref-kartta (staattinen)

### Ketjutus / ohjelmat
| Merkkijono | Todennäköinen merkitys |
|---|---|
| `strike.exe` | Pelaa/lentää (pääpeli) |
| `menu.exe` | Päävalikko |
| `opttest.exe` | Options/sound/setup test |
| `toptst1.exe` / `toptf`, `tst1f`, `cto1f` | Tactical/options-testivariantteja (nimi katkeilee binäärissä) |
| `mkterr.exe` | Terrain/map build/setup |
| `jemm.ovl` | Origin EMS/JEMM overlay-driveri (ladattava) |
| `sc.cfg` | Pääkonfiguraatio |
| `Fugitive sc.cfg ...` | Komentorivi-/cfg-käyttöjälkiä (spawn/parametrit) |

### Käynnistysvalinnat / käyttö
| Merkkijono | Merkitys |
|---|---|
| `$Usage: { SCCD } [switches]` | CLI-käyttö |
| `-f : move the page frame from E000h to D000h.` | EMS page frame -sääntö |
| `-z : do not create UMB at B000h.` | UMB-sääntö |
| `-g : run SC directly` | Suoraan Strike Commanderiin |
| `-gt : run TAC-OPS directly` | Suoraan Tactical Operationsiin |

### Ympäristötarkistukset (DOS/EMS/JEMM)
SCCD on selvästi Origin EMS Driver / JEMM-loaderi ("ORIGIN EMS Driver(tm) (Blue productions, 1992.)", "version 4.36").
Tarkistaa mm.:
- 8086/80286 hylätään, vaatii 80386+
- JEMM overlay löytyy / versio yhteensopiva loaderiin
- XMS/EMS/DOS-muisti riittävä
- 21st address line päälle
- VCPI-yhteensopivuus, EMS-funktiokutsut vastaavat
- FILES=25
- ei verkkiajuria protected mode -vaihdossa
- sarjaportin konfiguraatio muuttunut asennuksen jälkeen (varoitus)

Nämä ovat DOS-ajan laitteisto/muistivaatimuksia; **ei integroida 1:1 Godot-porttiin**.

## Ristiinviittaukset muihin binääreihin (staattinen)

### INSTALL.EXE (101264 B)
Sisältää viitteet: `sccd.exe/sccd.dat/sc.cfg`, `opttest.exe`, `toptst1.exe`, `mkterr.exe`, `menu.exe`, `strike.exe`, `install.exe`.
Tekstit: "Install Strike Commander", "Type SCCD to play Strike CD", "INSTALL -a".
=> INSTALL on asennus/konfigurointi-entry; osaa liittyä samaan ketjuun.

### MENU.EXE (165728 B)
Viitteet: `Strike Commander...`, `tomenu`, `sc.cfg`, `strike`, sound card / joystick -virheet.
=> MENU on pelin valikkokuori; käynnistää/ohjaa STRIKEen.

### STRIKE.EXE (745920 B)
Viitteet: `strike.exe`, `sc.cfg`, virheilmoitukset, "Type SC to run Strike Commander".
=> Varsinainen peli/flight-ohjelma.

## Runtime-havainnot (GOG DOSBox 0.74-2.1)
Conf: `dosboxSC_single.conf` (mount C game dir + overlay, imgmount D SC.dat, `c:` + `sccd.exe`).

Havaittu ohjelmansiirtymä (window title Program):
1. `DOSBOX`
2. `INSTALL`
3. `MENU`
4. `OPTTEST`
5. exited

Tulkinta:
- GOG-entrypoint on `sccd.exe`.
- Ketju päätyi MENU:un ja myöhemmin OPTTESTiin tässä ajossa (ympäristö/tila vaikutti).
- SCCD:n täsmällinen dispatch-luokka (mitä se laukaisee millä ehdolla) vaatii dynaamisen jäljityksen (debugger/trace) tai syvemmän disassemblyn.

## DOSBox-X havainto
- Sama layout DOSBox-X:ssä: SCCD jäi `SCCD`-otsikkoon eikä edennyt (~4 min) => yhteensopivuus/ympäristöero (mahd. EMS/JEMM/VCPI-käsittely). GOG DOSBox 0.74 on todisteajoihin luotettavampi.
- **2026-12-19 [OBSERVED]**: juurisyy vahvistettu debuggerilla - DOSBox-X ei tue VCPI-kutsua
  `DE09` (`ERROR MISC: EMS:VCPI Call de09 not supported`). Patch `0x1B9B: 74 38 -> EB 38`
  (je -> jmp onnistumispolkuun `0x1BD5`) ohittaa tarkistuksen ja SCCD etenee MENU:hun myös
  DOSBox-X:ssä. Yksityiskohdat: `docs/re/DOSBOX_X_DEBUGGER_SESSION_2026-12-19.md`.

## Mitä tämä tarkoittaa portille

### SCCD:n rooli (alkuperäinen)
- DOS/EMS-loaderi + launcher/dispatcher.
- Varmistaa muistin/ajuriympäristön.
- Valitsee käynnistyskohteen (suora SC, TAC-OPS, menu/install/opttest/mkterr polut).

### Portin vastine (ei 1:1 binääriportti)
Portissa SCCD:n DOS-muistiosuus korvataan modernilla alustalla. Mallinnettava käyttäytyminen:
- Käynnistyspäätös: uusi peli / jatka / tactical / suora lento(testit) / data puuttuu.
- Data-asennuksen tarkistus (SCData mount / SC.dat / tarvittavat tiedostot) = moderni vastine INSTALL-tarkistuksille.
- Konfigin lataus/tallennus (`user://settings.cfg`, jo olemassa) = moderni vastine `sc.cfg`-roolille.
- Menu-entry = Godot MainMenu / BaseScreen (jo olemassa).
- `-g` / `-gt` semantiikka = suora peli / tactical (jo osin olemassa `--tactical`, `--auto=...`).

### Ei mallinneta
- JEMM/VCPI/EMS/XMS/UMB/21st address line -kikkailu.
- DOS FILES=25 / CONFIG.SYS -ohjeet.
- Sarjaportin DOS-tarkistus.

## Avoimet kysymykset (seuraava RE-askel)
1. Mitä SCCD tekee ensimmäiseksi GOG-ajossa ennen INSTALL/MENU: lukee `sc.cfg`? tarkistaa tiedostot? argumentit?
2. Mikä ehto johtaa `INSTALL` vs `MENU` vs `STRIKE` vs `OPTTEST`?
3. Missä kohtaa `-g` / `-gt` ohittaa valikon?
4. Käynnistääkö SCCD INSTALLin vai onko INSTALL erillinen GOG-polku? (GOG conf kutsuu SCCD:tä; title näytti INSTALLin.)
5. MENU->STRIKE ketju: mikä valinta/menu-item laukaisee STRIKE.EXE:n ja millä parametreilla?

## Seuraavat toimet
- [ ] Ghidra headless/GUI: disassemble SCCD entry (CS:0184), nimeä funktiot, etsi string-xrefit `menu.exe/strike.exe/install/opttest`.
- [ ] DOSBox 0.74 debugger/trace: kaappaa exec/chain-kutsu (int 21h/4B tms.) SCCD:stä.
- [ ] Toista ajo puhtaalla overlaylla + ilman overlayta nähdäksesi INSTALL/MENU-polkujen ero.
- [ ] Kirjoita `docs/SCCD_INTEGRATION_SPEC.md` (3 viipaletta porttiin).

## Staattinen disassembly (capstone, 16-bit real mode) — 2026-12-07

### Segmentti / osoitus
- DS = ES = 0x00DA (data segment). Load image base = header (0x200).
- DS:offset -> load offset = 0x0DA0 + offset.
- Esim. DS:0x00E9 = load 0x0E89 = `opttest.exe `.

### Entry (CS:0184, file 0x1A40)
1. Tallentaa PSP/DS:n, parsii komentorivin (`call 0x20F4`, SI=0x81).
2. Ajaa perusinitin (`call 0x1960`, mm. E000h-page-frame-tarkistus + EMS-driver init `call 0x1A5A`).
3. Vapauttaa muistia (`int 21h AH=4A`).
4. Asentaa INT 24h critical error handlerin (`lcall 0:0x0991`).
5. Hyppää kauas `ljmp fs:[0]` (ketjutus suojatun tilan/ladatun ympäristön kautta) — tämä osa vaatii vielä dynaamisen vahvistuksen.

### Komentoriviparsinta (0x20F4)
| Kytkin | Vaikutus |
|---|---|
| `-f` | `cs:[0x1c0] = 0xD000` (page frame E000->D000) |
| `-z` | `cs:[0x218] = 1` (ei UMB:ia B000h:ssa) |
| `-g` / `-gt` | asettaa käynnistyslipun (ES:[0] = 0x080D; `t` haara kutsuu 0x0760 TAC-OPS-patchia), kopioi loput argut komentahännäksi (0x164) |
| `-m` | ES:[0] = 0x08C8 (eri käynnistyspolku) |
| `-o` | kopioi oman tiedostonimen bufferiin |
| `-l 1/2/3` | säätää lipun `cs:[0x8b2]` bittejä (+0x40/+0x80/+0xC0) |
| muu/`?` | tulostaa usage + exit code 1 |

### TAC-OPS patch (0x0760)
Kun `-gt` (tai exit-code-haara) valitaan, 0x0760 kirjoittaa muistiin TAC-OPS-nimet:
- `toptst1.exe` bufferiin (DS:0xE9)
- `.lst` / `cto1`-variantit muihin puskureihin

### Dispatch / DOS EXEC (0x07C8+)  (INT 21h AH=4B)
Param block = DS:0x0139, cmd tail ptr @0x13B. Nimet/tailit DS-segmentissä:

| Nimi | Offset | Merkkijono |
|---|---|---|
| menu.exe | DS:0x0101 | `menu.exe` |
| opttest.exe / toptst1.exe | DS:0x00E9 | `opttest.exe` (tai TAC-OPS patch) |
| strike.exe | DS:0x00F6 | `strike.exe` |
| mkterr.exe | DS:0x00DE | `mkterr.exe` |
| tail 0x14F | DS:0x014F | `Fugitive    sc.cfg ... #Fugitive maps.lst ...` |
| tail 0x19D | DS:0x019D | `Fugitive    sc.cfg -v -r` (+ seuraavat rivit muistissa) |
| tail 0x1B7 | DS:0x01B7 | `Fugitive    sc.cfg -v -.m` / `-v -g` |
| tail 0x1D2 | DS:0x01D2 | `Fugitive    sc.cfg -v -g` |
| tail 0x178 | DS:0x0178 | `#Fugitive maps.lst ...` (mkterr-polku) |

Havaittu ohjaus (disassembly):
1. **EXEC menu.exe** (tail 0x14F). Exit code AL = `int 21h/4D`.
   - AL < 10 => poistu/cleanup.
   - AL == 10 => aseta tail 0x19D, jatka opttestiin.
   - AL > 10 => `call 0x0760` (TAC-OPS patch), sitten opttest.
2. **EXEC opttest.exe** (DS:0xE9).
   - AL == 0 => STRIKE.
   - AL == 1 => poistu.
   - muu => MKTERR.
3. **EXEC strike.exe** (DS:0xF6, tail 0x1D2 `-v -g`).
   - AL == 1 => poistu.
   - muu => takaisin opttestiin (tail 0x1B7).
4. **EXEC mkterr.exe** (DS:0xDE, tail 0x178).
   - AL == 1 => poistu.
   - muu => STRIKE.
5. Erillinen entry 0x08C8: EXEC strike.exe suoraan (tail 0x14F) — sopii suoraan käynnistyspolkuun.

Huom: staattinen tulkinta; dynaaminen trace vahvistaa exit-code-semanttiikan.

### Apufunktiot
- `0x094A`: hakee child exit coden (`int 21h AH=4D`).
- `0x0991`: asentaa INT 24h handlerin (critical error).
- `0x09AF`: palauttaa INT 24h:n.
- `0x0A02`: polkuhaku/exec-retry apu (käytetään kun EXEC epäonnistuu).
- `0x1960`: ympäristön/EMS-tilan init (kutsuu 0x1A5A).
- `0x1A5A`: EMS/VCPI/JEMM-detektio ja virheilmoitukset (stringit 0x11A0+).

## Päivitetty johtopäätös
SCCD on DOS-loaderi + pieni dispatcher. Käyttäjän pelipolku on käytännössä **MENU -> (OPTTEST valinnasta) -> STRIKE/MKTERR**, TAC-OPS variantilla opttestistä toptst1. DOS-muisti/JEMM-osuutta ei portata; dispatch-semanttiikka (new/continue/tactical/direct) on se, mikä vastaa Godot-portin boot-valintoja.

## Ghidra (headless) 2026-12-07
- Projekti: `C:\tmp\ghidra_sccd_proj\SCCD_RE` (import `/SCCD.EXE`, language `x86:LE:16:Real Mode`).
- Ghidra löysi samat avainfunktiot (osoitteet Ghidran segmentoinnissa): `FUN_1000_0760` (TAC-OPS patch), `FUN_1000_0991` (INT 24h install), `FUN_1000_0a02` (exec retry/path), `entry @ 1184:0000`.
- Pysyvä nimeäminen/xref-merkintä Ghidra-projektiin on seuraava askel (GUI tai postScript rename).

## Session status (2026-12-07)
- [x] Staattinen disassembly entry+dispatch (capstone).
- [x] Ghidra headless -analyysi + osittainen nimeäminen (`PatchTacOpsNames`, `InstallInt24Handler`, `ExecRetryFind`; projekti `C:\tmp\ghidra_sccd_proj\SCCD_RE`).
- [x] Runtime-ketju vahvistettu GOG DOSBox 0.74:ssä: MENU -> OPTTEST -> STRIKE (interaktiivinen). Vastaa staattista dispatch-mallia.
- [x] Tilariippuvuus havaittu: tuore overlay/eri ajo tuotti INSTALL -> DOSBOX (ei MENU:a); aiempi ajo tuotti INSTALL -> MENU -> OPTTEST.
- [ ] DOSBox 0.74 debugger/trace: vahvista tarkat exit-code-arvot.
- [ ] Nimeä loput Ghidra-funktiot (dispatch-looppi, parser, init).
