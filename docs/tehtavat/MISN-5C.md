# MISN-5C – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-5C.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `EGYPT`
- GAMEFLOW-tehtävänumero: 13
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 4, liittolaiskoneita: 4, kuljetuksia: 0, maakohteita/rakenteita: 36
- PROG-lohkoja: 25, kohtauksia: 7

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -7.6 / 3.0 |
| 2 | 5 | -29.3 / -27.4 |
| 3 | 6 | 9.1 / -9.1 |
| 4 | 2 | 20.0 / 22.8 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 20.1 / 24.4 | 4.6 |
| Libyan Fort | -29.3 / -27.4 | 4.6 |
| Nav 1 | -7.6 / 3.0 | 6.1 |
| . | -13.7 / -13.7 | 6.1 |
| Nav 2 | 9.1 / -9.1 | 6.1 |
| . | 29.3 / 31.4 | 9.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 24 | RWYEXT18 | 0 | maakohde / rakenne |
| 20 | SPHINX55 | 0 | maakohde / rakenne |
| 21 | PYRAMID4 | 0 | maakohde / rakenne |
| 22 | PYRAMID4 | 0 | maakohde / rakenne |
| 23 | PYRAMID4 | 0 | maakohde / rakenne |
| 19 | STRIBASE | 0 | maakohde / rakenne |
| 1 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 2 | MIG21 | 0 | liittolainen |
| 3 | MIG21 | 0 | liittolainen |
| 4 | MIG21 | 1 | vihollinen |
| 5 | MIG21 | 1 | vihollinen |
| 6 | MIRAGE | 1 | vihollinen |
| 7 | MIRAGE | 1 | vihollinen |
| 9 | TRUCK | 0 | maakohde / rakenne |
| 8 | ZSU-23 | 0 | maakohde / rakenne |
| 10 | TRUCK | 0 | maakohde / rakenne |
| 11 | TRUCK | 0 | maakohde / rakenne |
| 12 | TRUCK | 0 | maakohde / rakenne |
| 13 | TRUCK | 0 | maakohde / rakenne |
| 25 | MILA10 | 0 | liittolainen |
| 44 | FORT30 | 0 | maakohde / rakenne |
| 26 | FORTWB2 | 0 | maakohde / rakenne |
| 27 | FORTW2 | 0 | maakohde / rakenne |
| 28 | FORTW2 | 0 | maakohde / rakenne |
| 29 | FORTWB2 | 0 | maakohde / rakenne |
| 30 | FORTW2 | 0 | maakohde / rakenne |
| 31 | FORTW2 | 0 | maakohde / rakenne |
| 32 | FORTW2 | 0 | maakohde / rakenne |
| 33 | FORTWB2 | 0 | maakohde / rakenne |
| 34 | FORTW2 | 0 | maakohde / rakenne |
| 35 | FORTW2 | 0 | maakohde / rakenne |
| 36 | FORTW2 | 0 | maakohde / rakenne |
| 37 | FORTW2 | 0 | maakohde / rakenne |
| 38 | FORTW2 | 0 | maakohde / rakenne |
| 39 | FORTW2 | 0 | maakohde / rakenne |
| 40 | FORTT10 | 0 | maakohde / rakenne |
| 41 | FORTT10 | 0 | maakohde / rakenne |
| 42 | FORTT10 | 0 | maakohde / rakenne |
| 43 | FORTT10 | 0 | maakohde / rakenne |
| 14 | 40MMAA | 0 | maakohde / rakenne |
| 15 | 40MMAA | 0 | maakohde / rakenne |
| 16 | 40MMAA | 0 | maakohde / rakenne |
| 17 | 40MMAA | 0 | maakohde / rakenne |
| 18 | RDRSTL2 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x24, 0x2F, 0xA9, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
