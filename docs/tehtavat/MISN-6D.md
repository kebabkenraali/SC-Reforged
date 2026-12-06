# MISN-6D – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-6D.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `ALASKA`
- GAMEFLOW-tehtävänumero: 17
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 9, liittolaiskoneita: 1, kuljetuksia: 1, maakohteita/rakenteita: 18
- PROG-lohkoja: 24, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 36.6 / -2.4 |
| 2 | 6 | 33.5 / 36.3 |
| 3 | 2 | -40.2 / -17.9 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -40.8 / -17.7 | 6.1 |
| Battle One | 36.6 / -2.4 | 4.6 |
| Battle One CAP | 36.6 / -2.4 | 10.7 |
| Battle Two | 33.5 / 36.3 | 4.6 |
| Battle Two CAP | 33.5 / 36.3 | 12.2 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 29 | RWYEXT27 | 0 | maakohde / rakenne |
| 28 | STRIBASE | 0 | maakohde / rakenne |
| 19 | AWACS | 1 | kuljetuskone / saatettava |
| 5 | F-16GRAY | 1 | vihollinen |
| 6 | F-16GRAY | 1 | vihollinen |
| 7 | F-16GRAY | 1 | vihollinen |
| 8 | F-16GRAY | 1 | vihollinen |
| 9 | F-16GRAY | 1 | vihollinen |
| 1 | A-10 | 1 | vihollinen |
| 2 | A-10 | 1 | vihollinen |
| 3 | A-10 | 1 | vihollinen |
| 4 | A-10 | 1 | vihollinen |
| 10 | ABRAMS-G | 0 | maakohde / rakenne |
| 11 | ABRAMS-G | 0 | maakohde / rakenne |
| 12 | ABRAMS-G | 0 | maakohde / rakenne |
| 13 | ABRAMS-G | 0 | maakohde / rakenne |
| 14 | ABRAMS-G | 0 | maakohde / rakenne |
| 15 | ABRAMS-G | 0 | maakohde / rakenne |
| 20 | T-72 | 0 | maakohde / rakenne |
| 21 | T-72 | 0 | maakohde / rakenne |
| 22 | T-72 | 0 | maakohde / rakenne |
| 23 | T-72 | 0 | maakohde / rakenne |
| 24 | T-72 | 0 | maakohde / rakenne |
| 25 | T-72 | 0 | maakohde / rakenne |
| 26 | ZSU-23 | 0 | maakohde / rakenne |
| 27 | ZSU-23 | 0 | maakohde / rakenne |
| 17 | ZSU-23 | 0 | maakohde / rakenne |
| 16 | ZSU-23 | 0 | maakohde / rakenne |
| 18 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x24, 0x25, 0x2F, 0xA9, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
