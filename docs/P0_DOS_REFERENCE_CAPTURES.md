# P0 - DOS-referenssikaappaukset (avainpolut)

Date: 2026-12-07

## Tarkoitus
Kerätä alkuperäisen DOS-pelin referenssi samoista avainpoluista, joihin porttia verrataan (P0 "1:1 truth").

## Capture-ympäristö (todettu)
- GOG-asennus: `C:\AI_Projektit\SC-REFORGED`
- DOSBox 0.74-2.1 (GOG): `C:\AI_Projektit\SC-REFORGED\DOSBOX\DOSBox.exe` (toimii ketjuun)
- DOSBox-X: `tools/dosbox-x/bin/x64/Release/dosbox-x.exe` (SCCD jumitti tässä asetuksessa)
- Conf (GOG): `dosboxSC.conf` + `dosboxSC_single.conf` (mount C game, overlay cloud_saves, imgmount D SC.dat, run sccd.exe)

## Tallennuspaikat
- Lokit/otsikot: `C:\tmp\sc_*.txt`
- Screenshotit: `C:\tmp\sc_*.png` (myöhemmin kopioidaan repo-docs/evidence-kansioon, jos halutaan)

## Matriisi

| Polku | Tila | Evidence | Puuttuu |
|---|---|---|---|
| Boot (SCCD/INSTALL/MENU/OPTTEST/STRIKE) | PARTIAL | GOG DOSBox: MENU->OPTTEST->STRIKE havaittu (00:15:03/00:16:44/00:20:49), screenshots `sc_gog3_0/20/69.png`, log `sc_gog3_titles.txt`. SCCD RE static+Ghidra. | Visuaalinen capture SCCD/INSTALL-ruuduista; selitys miksi joskus INSTALL->DOSBOX. |
| MISN-1A (brief->fly->debrief) | TODO | - | DOS-video/screenshot-sarja + tulos (voitot/tappiot/maksu/radiot). |
| Selim's contract (tarjous/hyväksyntä) | TODO | - | DOS-kaappaus conversation/valinta + kampanjaseuraus. |
| Carrier/escort (yksi tehtävä) | TODO | - | Valitse tehtävä ID (esim. MISN-10x/14A tms. tarkistettava) + DOS-kaappaus. |
| Debrief (onnistunut/epäonnistunut) | TODO | - | DOS-kaappaus debrief-kentistä/maksusta/palautumisesta. |

## Seuraavat capturet (suositusjärjestys)
1. **MISN-1A**: uusi kampanja -> MISN-1A brief -> lennä -> debrief. Tallenna näppäinvälein screenshot + koko sessio video.
2. **Selim's contract**: etene kampanjassa kohtaan jossa Selim tarjoaa; kaappaa valinta ja seuraus.
3. **Debrief fail/success**: yksi onnistunut, yksi epäonnistunut (abort/kuolema).
4. **Carrier/escort**: valitse yksi edustava tehtävä datasta (carrier/escort-tyyppi).

## Capture-komento (pohja)
- Käytä GOG DOSBox 0.74 + `dosboxSC_single.conf`-tyyliä, overlay temp-kansioon.
- Ota screenshotit DOSBoxin omalla capturella (`captures=`) tai PowerShell-ruutukaappauksella.
- Kirjaa aina: mission, polku, mitä tehtiin, lopputulos, screenshot-tiedostot.
