# MISN-8A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-8A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `CANYON`
- GAMEFLOW-tehtävänumero: 22
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 6, liittolaiskoneita: 6, kuljetuksia: 1, maakohteita/rakenteita: 10
- PROG-lohkoja: 19, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | -17.1 / -22.9 |
| 2 | 7 | -2.4 / 1.2 |
| 3 | 8 | 10.4 / 15.8 |
| 4 | 2 | -38.3 / 38.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -39.0 / 38.4 | 9.1 |
| Enemy Base | 9.8 / 5.5 | 4.3 |
| Zone 1 | -17.1 / -22.9 | 14.0 |
| Zone 2 | -2.4 / 1.2 | 4.9 |
| Zone 3 | 10.4 / 15.8 | 4.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 18 | RWYEXT18 | 0 | maakohde / rakenne |
| 19 | HANGB22 | 0 | maakohde / rakenne |
| 20 | HANGB22 | 0 | maakohde / rakenne |
| 21 | MILA10 | 0 | liittolainen |
| 22 | TOWA24 | 0 | maakohde / rakenne |
| 23 | RDRSTL2 | 0 | maakohde / rakenne |
| 17 | RWYEXT27 | 0 | maakohde / rakenne |
| 16 | STRIBASE | 0 | maakohde / rakenne |
| 12 | RDRSTL2 | 0 | maakohde / rakenne |
| 13 | RDRSTL2 | 0 | maakohde / rakenne |
| 14 | RDRSTL2 | 0 | maakohde / rakenne |
| 1 | F-16GRAY | 0 | liittolainen |
| 2 | F-16GRAY | 0 | liittolainen |
| 3 | F-16GRAY | 1 | vihollinen |
| 4 | F-16GRAY | 1 | vihollinen |
| 5 | F-16GRAY | 1 | vihollinen |
| 6 | F-16GRAY | 1 | vihollinen |
| 7 | F-16GRAY | 1 | vihollinen (herää myöhemmin) |
| 8 | F-16GRAY | 1 | vihollinen (herää myöhemmin) |
| 9 | F-16GRAY | 0 | liittolainen (herää myöhemmin) |
| 10 | F-16GRAY | 0 | liittolainen (herää myöhemmin) |
| 15 | AWACS | 0 | kuljetuskone / saatettava |
| 11 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0xA9, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
