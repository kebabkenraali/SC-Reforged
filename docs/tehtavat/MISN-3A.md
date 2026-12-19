# MISN-3A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-3A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `ANDMAL1`
- GAMEFLOW-tehtävänumero: 4
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 5, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 17
- PROG-lohkoja: 26, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 17.1 / 14.6 |
| 2 | 4 | -5.9 / 16.3 |
| 3 | 2 | -11.1 / -46.8 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -11.0 / -48.5 | 6.1 |
| Armored Column | -5.9 / 16.3 | 3.0 |
| .Enemy planes | -7.6 / -15.2 | 6.1 |
| Patrol | 17.1 / 14.6 | 4.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 0 | F-16DES | 0 | pelaaja |
| 1 | F-16DES | 0 | liittolainen |
| 23 | STRIBASE | 0 | maakohde / rakenne |
| 2 | RWYEXT18 | 0 | maakohde / rakenne |
| 6 | BMP-2 | 0 | maakohde / rakenne |
| 7 | BMP-2 | 0 | maakohde / rakenne |
| 8 | MOBSAMLN | 0 | maakohde / rakenne |
| 9 | T-72 | 0 | maakohde / rakenne |
| 10 | T-72 | 0 | maakohde / rakenne |
| 11 | T-72 | 0 | maakohde / rakenne |
| 12 | T-72 | 0 | maakohde / rakenne |
| 13 | T-72 | 0 | maakohde / rakenne |
| 14 | T-72 | 0 | maakohde / rakenne |
| 15 | TRUCK | 0 | maakohde / rakenne |
| 16 | TRUCK | 0 | maakohde / rakenne |
| 19 | ZSU-23 | 0 | maakohde / rakenne |
| 20 | ZSU-23 | 0 | maakohde / rakenne |
| 21 | ZSU-23 | 0 | maakohde / rakenne |
| 22 | ZSU-23 | 0 | maakohde / rakenne |
| 4 | MIG29 | 1 | vihollinen |
| 5 | MIG29 | 1 | vihollinen |
| 24 | MIG21 | 1 | vihollinen |
| 25 | MIG21 | 1 | vihollinen |
| 26 | MIG21 | 1 | vihollinen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
