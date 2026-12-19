# MISN-E4 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-E4.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `NICARAGA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 2, liittolaiskoneita: 12, kuljetuksia: 0, maakohteita/rakenteita: 13
- PROG-lohkoja: 13, kohtauksia: 4

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 5 | 30.5 / 12.2 |
| 2 | 2 | -2.6 / -45.2 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -2.6 / -46.8 | 9.1 |
| Yacht
 Location | 30.5 / 12.2 | 6.1 |
| . | 6.1 / -30.5 | 3.0 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 2 | RWYEXT18 | 0 | maakohde / rakenne |
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 3 | HANGAR3 | 0 | maakohde / rakenne |
| 4 | HANGB22 | 0 | maakohde / rakenne |
| 5 | MILD30 | 0 | maakohde / rakenne |
| 6 | MILB20 | 0 | maakohde / rakenne |
| 7 | MILA10 | 0 | liittolainen |
| 8 | RDRSTL2 | 0 | maakohde / rakenne |
| 0 | F-16DES | 0 | pelaaja |
| 17 | F-16DES | 0 | liittolainen |
| 9 | F-18 | 1 | vihollinen |
| 10 | F-18 | 1 | vihollinen |
| 11 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 12 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 13 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 14 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 15 | F-18 | 0 | liittolainen |
| 16 | F-18 | 0 | liittolainen |
| 18 | f-4 | 0 | liittolainen (herää myöhemmin) |
| 19 | f-4 | 0 | liittolainen (herää myöhemmin) |
| 20 | f-4 | 0 | liittolainen (herää myöhemmin) |
| 21 | f-4 | 0 | liittolainen (herää myöhemmin) |
| 22 | hydro | 0 | maakohde / rakenne |
| 23 | BOATX | 0 | maakohde / rakenne |
| 24 | BOATX | 0 | maakohde / rakenne |
| 25 | destroys | 0 | maakohde / rakenne |
| 26 | oiltankr | 0 | maakohde / rakenne |
| 27 | oiltankr | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
