# MISN-A2 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-A2.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `SYRIA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 0, liittolaiskoneita: 6, kuljetuksia: 2, maakohteita/rakenteita: 21
- PROG-lohkoja: 21, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | 23.6 / -48.0 |
| 2 | 7 | -3.0 / -2.4 |
| 3 | 2 | 0.8 / 31.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -0.8 / 31.5 | 6.1 |
| Training Base | 23.6 / -48.0 | 4.6 |
| Intercept | -3.0 / -2.4 | 6.1 |
| . | 16.8 / -35.7 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 23 | F-16DES | 0 | liittolainen |
| 5 | RWYEXT27 | 0 | maakohde / rakenne |
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 2 | HANGB22 | 0 | maakohde / rakenne |
| 3 | HANGB22 | 0 | maakohde / rakenne |
| 4 | RDRSTL2 | 0 | maakohde / rakenne |
| 6 | drumc24 | 0 | maakohde / rakenne |
| 7 | drumc24 | 0 | maakohde / rakenne |
| 0 | F-16des | 0 | pelaaja |
| 24 | MIRAGE | 0 | liittolainen |
| 25 | MIRAGE | 0 | liittolainen |
| 26 | MIRAGE | 0 | liittolainen |
| 27 | MIRAGE | 0 | liittolainen |
| 28 | C130des | 0 | kuljetuskone / saatettava |
| 29 | C130des | 0 | kuljetuskone / saatettava |
| 13 | RWYEXT18 | 0 | maakohde / rakenne |
| 10 | MILA10 | 0 | liittolainen |
| 8 | HANGB22 | 0 | maakohde / rakenne |
| 9 | HANGB22 | 0 | maakohde / rakenne |
| 11 | TOWB24 | 0 | maakohde / rakenne |
| 12 | RDRSTL2 | 0 | maakohde / rakenne |
| 16 | TRUCK | 0 | maakohde / rakenne |
| 17 | TRUCK | 0 | maakohde / rakenne |
| 14 | JEEP | 0 | maakohde / rakenne |
| 15 | JEEP | 0 | maakohde / rakenne |
| 20 | STASAMLN | 0 | maakohde / rakenne |
| 21 | ZSU-23 | 0 | maakohde / rakenne |
| 22 | ZSU-23 | 0 | maakohde / rakenne |
| 18 | 40MMAA | 0 | maakohde / rakenne |
| 19 | 40MMAA | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
