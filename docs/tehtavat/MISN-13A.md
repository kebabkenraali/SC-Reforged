# MISN-13A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-13A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `ANDMAL2`
- GAMEFLOW-tehtävänumero: 37
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 8, liittolaiskoneita: 3, kuljetuksia: 0, maakohteita/rakenteita: 9
- PROG-lohkoja: 21, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 21.3 / 25.0 |
| 2 | 4 | 39.0 / -26.8 |
| 3 | 2 | -36.1 / 35.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -36.0 / 37.2 | 6.1 |
| Base One | 21.3 / 25.0 | 7.6 |
| Base Two | 39.0 / -26.8 | 6.1 |
| .int 1 | -18.3 / 30.5 | 9.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 16 | RWYEXT18 | 0 | maakohde / rakenne |
| 11 | HANGB22 | 0 | maakohde / rakenne |
| 12 | HANGB22 | 0 | maakohde / rakenne |
| 13 | HANGB22 | 0 | maakohde / rakenne |
| 14 | EASTA10 | 0 | liittolainen |
| 15 | EASTA10 | 0 | liittolainen |
| 10 | STRIBASE | 0 | maakohde / rakenne |
| 3 | ZSU-23 | 0 | maakohde / rakenne |
| 4 | ZSU-23 | 0 | maakohde / rakenne |
| 1 | ZSU-23 | 0 | maakohde / rakenne |
| 2 | ZSU-23 | 0 | maakohde / rakenne |
| 9 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 5 | MIG29 | 1 | vihollinen |
| 6 | MIG29 | 1 | vihollinen |
| 7 | MIG29 | 1 | vihollinen |
| 8 | MIG29 | 1 | vihollinen |
| 17 | MIRAGE | 1 | vihollinen |
| 18 | MIRAGE | 1 | vihollinen |
| 19 | MIRAGE | 1 | vihollinen (herää myöhemmin) |
| 20 | MIRAGE | 1 | vihollinen (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
