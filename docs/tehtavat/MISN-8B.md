# MISN-8B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-8B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `CANYON`
- GAMEFLOW-tehtävänumero: 23
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 5
- Viholliskoneita: 2, liittolaiskoneita: 4, kuljetuksia: 0, maakohteita/rakenteita: 27
- PROG-lohkoja: 20, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | -17.1 / -22.9 |
| 2 | 7 | -2.4 / 1.2 |
| 3 | 8 | 10.4 / 15.8 |
| 4 | 9 | 9.8 / 5.5 |
| 5 | 2 | -38.3 / 38.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -39.0 / 38.4 | 9.1 |
| Enemy Base | 9.8 / 5.5 | 4.0 |
| Zone 1 | -17.1 / -22.9 | 14.0 |
| Zone 2 | -2.4 / 1.2 | 7.3 |
| Zone 3 | 10.4 / 15.8 | 12.2 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 27 | RWYEXT18 | 0 | maakohde / rakenne |
| 28 | HANGB22 | 0 | maakohde / rakenne |
| 29 | HANGB22 | 0 | maakohde / rakenne |
| 30 | MILA10 | 0 | liittolainen |
| 31 | TOWA24 | 0 | maakohde / rakenne |
| 32 | OILA8 | 0 | maakohde / rakenne |
| 33 | RDRSTL2 | 0 | maakohde / rakenne |
| 26 | RWYEXT27 | 0 | maakohde / rakenne |
| 25 | STRIBASE | 0 | maakohde / rakenne |
| 6 | RDRSTL2 | 0 | maakohde / rakenne |
| 7 | RDRSTL2 | 0 | maakohde / rakenne |
| 8 | RDRSTL2 | 0 | maakohde / rakenne |
| 9 | RDRSTL2 | 0 | maakohde / rakenne |
| 10 | RDRSTL2 | 0 | maakohde / rakenne |
| 11 | RDRSTL2 | 0 | maakohde / rakenne |
| 1 | F-16GRAY | 0 | liittolainen |
| 2 | F-16GRAY | 0 | liittolainen |
| 3 | F-18 | 1 | vihollinen |
| 4 | F-18 | 1 | vihollinen |
| 12 | STASAMLN | 0 | maakohde / rakenne |
| 13 | STASAMLN | 0 | maakohde / rakenne |
| 14 | STASAMLN | 0 | maakohde / rakenne |
| 15 | STASAMLN | 0 | maakohde / rakenne |
| 16 | STASAMLN | 0 | maakohde / rakenne |
| 17 | STASAMLN | 0 | maakohde / rakenne |
| 18 | STASAMLN | 0 | maakohde / rakenne |
| 19 | STASAMLN | 0 | maakohde / rakenne |
| 20 | STASAMLN | 0 | maakohde / rakenne |
| 21 | STASAMLN | 0 | maakohde / rakenne |
| 22 | STASAMLN | 0 | maakohde / rakenne |
| 23 | STASAMLN | 0 | maakohde / rakenne |
| 24 | STASAMLN | 0 | maakohde / rakenne |
| 5 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0xA9, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
