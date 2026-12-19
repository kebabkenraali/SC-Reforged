# SCCD Integration Spec (Godot-portti)

Tila: luonnos 2026-12-07 (sessio käynnistetty)

## Tarkoitus
Mallintaa alkuperäisen SCCD-käynnistimen käyttäjälle näkyvä ja pelilogiikan kannalta oleellinen käynnistys/dispatch-käyttäytyminen Godot-porttiin. Tämä EI ole DOS-emulaatio eikä JEMM/EMS-loaderin kopio.

## Lähtötodisteet
- Staattinen: SCCD.EXE viittaa `strike.exe/menu.exe/opttest.exe/mkterr.exe/jemm.ovl/sc.cfg`; CLI: `-g` (SC suoraan), `-gt` (TAC-OPS suoraan), `-f/-z` EMS-asetukset. (docs/re/SCCD_RE.md)
- Runtime (GOG DOSBox 0.74): `sccd.exe` -> INSTALL -> MENU -> OPTTEST havaittu. (docs/SC-RE-006_LAUNCH_CHAIN.md)
- DOSBox-X: SCCD jumittaa samalla layoutilla (yhteensopivuusongelma), joten 0.74 on referenssi.

## Mitä integroidaan (portin semantiikka)

| Alkuperäinen SCCD/ketju | Portin vastine | Tila nyt |
|---|---|---|
| SCCD entrypoint / launcher | `game/scripts/main.gd` `_start()` + `MainMenu` | Osin |
| `-g` run SC directly | `--auto=flight` / suora lento | Osin (debug/auto) |
| `-gt` run TAC-OPS directly | `--tactical` / Tactical Operations -nappi | Osin |
| MENU.EXE valikko | `MainMenu` (New/Continue/Tactical/Settings/Quit) | Osin |
| INSTALL-tarkistukset (data/sound/setup) | SCData mount + SetupScreen + Settings | Osin |
| STRIKE.EXE käynnistys missionista | `start_flight()` / campaign fly | Osin |
| OPTTEST/MKTERR | Ei pelaajapolkuna portissa; dev/test-työkalut erikseen | Ei tavoite |

## Mitä EI integroida
- JEMM/VCPI/EMS/XMS/UMB/21st address line, FILES=25, DOS memory checks.
- DOS INSTALL.EXE:n kopiointi/asennuslevylogiikka.
- Alkuperäisten EXE:ien suoritus.

## Viipaleet (pienet, testattavat)

### Viipale 1 — Boot/dispatch -päätöspisteen selkeytys (koodi)
**Tavoite:** yksi selkeä paikka, joka kuvaa "SCCD dispatch" -päätöksen.
- Lisää kevyt `resolve_boot_action(args, has_save, data_mounted)`-tyyppinen funktio (main.gd tai pieni apuskripti).
- Kartta:
  - `--auto=flight/viewer/campaign/continue` kuten nyt
  - `--tactical` kuten nyt
  - ei dataa -> SetupScreen
  - muuten -> MainMenu
- Ei visuaalista muutosta.
- Testi: pieni unit-testi boot-päätöksille (headless).

### Viipale 2 — "Original boot parity" -käynnistysnäkymä (valinnainen, käyttäjän näkyvä)
**Tavoite:** käyttäjä näkee alkuperäisen hengen mukaisen aloituksen ennen päävalikkoa/data-valintaa.
- Vain jos RE/todiste osoittaa SCCD:n näyttävän käyttäjälle ruudun; muuten tämä jää pois.
- Toteutus: lyhyt BootScreen/alkulogo/teksti joka johtaa Setup/MainMenuun.
- Visuaali hyväksytettävä käyttäjällä.

### Viipale 3 — MENU->STRIKE-polun parity
**Tavoite:** kampanja/mission käynnistys vastaa alkuperäistä valintaketjua.
- Varmista campaign/gameflow: base -> briefing -> loadout -> fly -> debrief (jo pitkälti olemassa).
- Tarkista tactical `-gt`-vastine: Tactical Operations käynnistyy suoraan tactical-gameflowhun.
- Lisää testit vain niihin kohtiin, joissa parity puuttuu.

## Hyväksymiskriteerit
- Boot-päätös on dokumentoitu ja testattu.
- `--tactical` vastaa `-gt`-semantiikkaa (suora tactical entry).
- `--auto=flight` vastaa `-g`-tyyppistä suoraa ajoa (debug/test).
- Data puuttuu -> SetupScreen (moderni INSTALL-vastine).
- Ei regressioita: `campaign_state_test`, `menu_tactical_test`, `smoke_test`, `briefing_screen_test` vihreät.

## Avoimet riippuvuudet
- SCCD dynaaminen dispatch (miksi INSTALL vs MENU vs OPTTEST) vaatii DOSBox 0.74 debug/trace.
- MENU->STRIKE varsinainen laukaisin (mikä valinta) vaatii MENU.EXE RE:n tai interaktiivisen kaappauksen.
- Käyttäjän visuaalinen hyväksyntä mihin tahansa boot-ruutuun.

## Seuraava käytännön askel
1. Tee Viipale 1: eriytä boot-päätösfunktio + testi (ei UI-muutosta).
2. Samalla tallenna Ghidra string-xrefit SCCD.EXE:stä `docs/re/SCCD_RE.md`:ään (käsin täydennettävä Ghidra-projektista).
