# MISN-G3 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-G3.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `NICARAGA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 0, liittolaiskoneita: 8, kuljetuksia: 0, maakohteita/rakenteita: 30
- PROG-lohkoja: 15, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 15.2 / 15.2 |
| 2 | 4 | 41.3 / 26.3 |
| 3 | 9 | 24.4 / 30.5 |
| 4 | 2 | -2.6 / -45.2 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -2.6 / -46.8 | 7.6 |
| Nav 1 | 15.2 / 15.2 | 6.1 |
| Landing Site | 41.3 / 26.3 | 4.6 |
| Vehicles | 24.4 / 30.5 | 3.0 |
| . | 7.6 / -21.3 | 7.6 |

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
| 9 | F-16DES | 0 | liittolainen |
| 10 | RWYEXT18 | 0 | maakohde / rakenne |
| 11 | F-4 | 0 | liittolainen |
| 12 | F-4 | 0 | liittolainen |
| 13 | F-16GRAY | 0 | liittolainen |
| 14 | F-16GRAY | 0 | liittolainen |
| 15 | F-16GRAY | 0 | liittolainen (herää myöhemmin) |
| 16 | F-16GRAY | 0 | liittolainen (herää myöhemmin) |
| 17 | HANGAR3 | 0 | maakohde / rakenne |
| 20 | RDRSTL2 | 0 | maakohde / rakenne |
| 21 | TOWB24 | 0 | maakohde / rakenne |
| 38 | T-72 | 0 | maakohde / rakenne |
| 37 | T-72 | 0 | maakohde / rakenne |
| 38 | T-72 | 0 | maakohde / rakenne |
| 37 | T-72 | 0 | maakohde / rakenne |
| 36 | T-72 | 0 | maakohde / rakenne |
| 35 | T-72 | 0 | maakohde / rakenne |
| 34 | BMP-2 | 0 | maakohde / rakenne |
| 33 | BMP-2 | 0 | maakohde / rakenne |
| 25 | jeep | 0 | maakohde / rakenne |
| 24 | jeep | 0 | maakohde / rakenne |
| 23 | jeep | 0 | maakohde / rakenne |
| 22 | jeep | 0 | maakohde / rakenne |
| 28 | truck | 0 | maakohde / rakenne |
| 27 | truck | 0 | maakohde / rakenne |
| 26 | truck | 0 | maakohde / rakenne |
| 32 | BMP-2 | 0 | maakohde / rakenne |
| 31 | BMP-2 | 0 | maakohde / rakenne |
| 30 | T-72 | 0 | maakohde / rakenne |
| 29 | T-72 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
