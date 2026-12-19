# MISN-B3 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-B3.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `SOAFRICA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 0, liittolaiskoneita: 11, kuljetuksia: 0, maakohteita/rakenteita: 22
- PROG-lohkoja: 16, kohtauksia: 7

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 9 | -33.4 / 15.1 |
| 2 | 2 | -41.3 / -39.4 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -41.3 / -41.0 | 6.1 |
| Jackal Base | -33.4 / 15.1 | 6.1 |
| . | -36.3 / -15.2 | 7.6 |
| . | -33.5 / -12.2 | 7.6 |
| . | 23.0 / 21.8 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 6 | F-16DES | 0 | liittolainen |
| 2 | RWYEXT18 | 0 | maakohde / rakenne |
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 3 | TOWB24 | 0 | maakohde / rakenne |
| 4 | HANGB22 | 0 | maakohde / rakenne |
| 5 | RADARSIT | 0 | maakohde / rakenne |
| 0 | F-16des | 0 | pelaaja |
| 7 | MIG21 | 0 | liittolainen |
| 8 | MIG21 | 0 | liittolainen |
| 9 | MIG21 | 0 | liittolainen (herää myöhemmin) |
| 10 | MIG21 | 0 | liittolainen (herää myöhemmin) |
| 18 | MIG29 | 0 | liittolainen |
| 19 | MIG29 | 0 | liittolainen |
| 11 | MIG29 | 0 | liittolainen |
| 12 | MIG29 | 0 | liittolainen |
| 13 | ZSU-23 | 0 | maakohde / rakenne |
| 14 | ZSU-23 | 0 | maakohde / rakenne |
| 15 | ZSU-23 | 0 | maakohde / rakenne |
| 16 | ZSU-23 | 0 | maakohde / rakenne |
| 17 | MOBSAMLN | 0 | maakohde / rakenne |
| 20 | RWYEXT18 | 0 | maakohde / rakenne |
| 21 | mila10 | 0 | liittolainen |
| 23 | HANGB22 | 0 | maakohde / rakenne |
| 24 | HANGB22 | 0 | maakohde / rakenne |
| 22 | MILA10 | 0 | liittolainen |
| 25 | TOWA24 | 0 | maakohde / rakenne |
| 33 | drumc24 | 0 | maakohde / rakenne |
| 34 | drumc24 | 0 | maakohde / rakenne |
| 32 | RDRSTL2 | 0 | maakohde / rakenne |
| 28 | 40MMAA | 0 | maakohde / rakenne |
| 29 | 40MMAA | 0 | maakohde / rakenne |
| 30 | 40MMAA | 0 | maakohde / rakenne |
| 31 | 40MMAA | 0 | maakohde / rakenne |
| 35 | RWYEXT18 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
