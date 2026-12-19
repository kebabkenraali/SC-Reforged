# MISN-A1 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-A1.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `SYRIA22`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 6
- Viholliskoneita: 0, liittolaiskoneita: 22, kuljetuksia: 0, maakohteita/rakenteita: 18
- PROG-lohkoja: 15, kohtauksia: 10

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | 39.6 / 18.3 |
| 2 | 7 | 45.7 / -22.9 |
| 3 | 8 | 23.6 / -48.0 |
| 4 | 9 | -16.8 / -32.0 |
| 5 | 10 | -21.3 / 1.5 |
| 6 | 2 | 0.8 / 31.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -0.8 / 31.5 | 6.1 |
| NAV 1 | 39.6 / 18.3 | 6.1 |
| NAV 2 | 45.7 / -22.9 | 6.1 |
| Training Base | 23.6 / -48.0 | 3.0 |
| NAV 4 | -16.8 / -32.0 | 6.1 |
| NAV 5 | -21.3 / 1.5 | 6.1 |
| . | 6.1 / 12.2 | 7.6 |
| . | -10.7 / -11.6 | 7.6 |
| . | 29.0 / -25.9 | 7.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 5 | RWYEXT27 | 0 | maakohde / rakenne |
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 2 | HANGB22 | 0 | maakohde / rakenne |
| 3 | HANGB22 | 0 | maakohde / rakenne |
| 4 | RDRSTL2 | 0 | maakohde / rakenne |
| 6 | drumc24 | 0 | maakohde / rakenne |
| 7 | drumc24 | 0 | maakohde / rakenne |
| 0 | F-22B | 0 | pelaaja |
| 8 | F-16DES | 0 | liittolainen |
| 9 | MIRAGE | 0 | liittolainen |
| 10 | MIRAGE | 0 | liittolainen |
| 11 | MIRAGE | 0 | liittolainen (herää myöhemmin) |
| 12 | MIRAGE | 0 | liittolainen (herää myöhemmin) |
| 13 | MIRAGE | 0 | liittolainen |
| 14 | MIRAGE | 0 | liittolainen |
| 15 | MIRAGE | 0 | liittolainen |
| 16 | MIRAGE | 0 | liittolainen |
| 17 | JEEP | 0 | maakohde / rakenne |
| 18 | JEEP | 0 | maakohde / rakenne |
| 19 | TRUCK | 0 | maakohde / rakenne |
| 20 | TRUCK | 0 | maakohde / rakenne |
| 41 | RWYEXT18 | 0 | maakohde / rakenne |
| 21 | MILA10 | 0 | liittolainen |
| 23 | HANGB22 | 0 | maakohde / rakenne |
| 24 | HANGB22 | 0 | maakohde / rakenne |
| 25 | TOWB24 | 0 | maakohde / rakenne |
| 26 | RDRSTL2 | 0 | maakohde / rakenne |
| 27 | 40MMAA | 0 | maakohde / rakenne |
| 28 | 40MMAA | 0 | maakohde / rakenne |
| 29 | MIRAGE | 0 | liittolainen |
| 30 | MIRAGE | 0 | liittolainen |
| 31 | MIRAGE | 0 | liittolainen (herää myöhemmin) |
| 32 | MIRAGE | 0 | liittolainen (herää myöhemmin) |
| 33 | MIRAGE | 0 | liittolainen |
| 34 | MIRAGE | 0 | liittolainen |
| 35 | MIRAGE | 0 | liittolainen (herää myöhemmin) |
| 36 | MIRAGE | 0 | liittolainen (herää myöhemmin) |
| 37 | MIRAGE | 0 | liittolainen |
| 38 | MIRAGE | 0 | liittolainen |
| 39 | MIRAGE | 0 | liittolainen (herää myöhemmin) |
| 40 | MIRAGE | 0 | liittolainen (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
