# MISN-F2 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-F2.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `HAWAII22`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 5
- Viholliskoneita: 12, liittolaiskoneita: 7, kuljetuksia: 0, maakohteita/rakenteita: 18
- PROG-lohkoja: 18, kohtauksia: 8

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | 0.0 / -3.0 |
| 2 | 7 | -39.6 / 0.0 |
| 3 | 8 | -44.2 / 18.3 |
| 4 | 9 | 18.3 / 15.2 |
| 5 | 2 | 25.1 / -12.7 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 25.1 / -13.9 | 6.1 |
| . | -44.0 / 38.3 | 6.1 |
| Carrier | -44.2 / 18.3 | 6.1 |
| Patrol 1 | 0.0 / -3.0 | 6.1 |
| Patrol 2 | -39.6 / 0.0 | 6.1 |
| Patrol 3 | 18.3 / 15.2 | 6.1 |
| . | -15.2 / -6.1 | 3.0 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 8 | F-16DES | 0 | liittolainen |
| 6 | STRIBASE | 0 | maakohde / rakenne |
| 0 | RWYEXT18 | 0 | maakohde / rakenne |
| 1 | HANGAR3 | 0 | maakohde / rakenne |
| 2 | HANGAR3 | 0 | maakohde / rakenne |
| 5 | RDRSTL2 | 0 | maakohde / rakenne |
| 3 | DRUMD24 | 0 | maakohde / rakenne |
| 4 | DRUMD24 | 0 | maakohde / rakenne |
| 9 | RWYEXT18 | 0 | maakohde / rakenne |
| 10 | HANGB22 | 0 | maakohde / rakenne |
| 11 | HANGB22 | 0 | maakohde / rakenne |
| 12 | MILA10 | 0 | liittolainen |
| 13 | MILA10 | 0 | liittolainen |
| 14 | DRUMD24 | 0 | maakohde / rakenne |
| 15 | DRUMD24 | 0 | maakohde / rakenne |
| 16 | CARRIERW | 0 | maakohde / rakenne |
| 17 | DESTROYS | 0 | maakohde / rakenne |
| 18 | DESTROYS | 0 | maakohde / rakenne |
| 19 | DESTROYS | 0 | maakohde / rakenne |
| 20 | BOATX | 0 | maakohde / rakenne |
| 21 | BOATX | 0 | maakohde / rakenne |
| 22 | F-18 | 0 | liittolainen |
| 23 | F-18 | 0 | liittolainen |
| 7 | F-22B | 0 | pelaaja |
| 24 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 25 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 26 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 27 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 28 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 29 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 30 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 31 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 32 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 33 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 34 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 35 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 36 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 37 | F-18 | 1 | vihollinen (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
