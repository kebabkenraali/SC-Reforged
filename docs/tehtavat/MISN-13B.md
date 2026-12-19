# MISN-13B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-13B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `ANDMAL2`
- GAMEFLOW-tehtävänumero: 38
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 12, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 10
- PROG-lohkoja: 20, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 9 | -43.3 / -8.5 |
| 2 | 2 | -36.1 / 35.5 |
| 3 | 5 | 0.8 / 34.9 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -36.0 / 37.2 | 6.1 |
| Strike Base | -36.0 / 37.2 | 6.1 |
| . | -33.5 / 28.0 | 15.2 |
| Target | -43.3 / -8.5 | 9.1 |
| Emergency Landing | 0.8 / 36.4 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 23 | RWYEXT18 | 0 | maakohde / rakenne |
| 21 | RWYEXT18 | 0 | maakohde / rakenne |
| 22 | RWYEXT18 | 0 | maakohde / rakenne |
| 20 | STRIBASE | 0 | maakohde / rakenne |
| 9 | MIRAGE | 1 | vihollinen |
| 10 | MIRAGE | 1 | vihollinen |
| 11 | MIRAGE | 1 | vihollinen (herää myöhemmin) |
| 12 | MIRAGE | 1 | vihollinen (herää myöhemmin) |
| 19 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 1 | MIG29 | 1 | vihollinen |
| 2 | MIG29 | 1 | vihollinen |
| 3 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 4 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 5 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 6 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 7 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 8 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 17 | MOBSAMLN | 0 | maakohde / rakenne |
| 18 | MOBSAMLN | 0 | maakohde / rakenne (herää myöhemmin) |
| 13 | ZSU-23 | 0 | maakohde / rakenne |
| 14 | ZSU-23 | 0 | maakohde / rakenne |
| 15 | ZSU-23 | 0 | maakohde / rakenne (herää myöhemmin) |
| 16 | ZSU-23 | 0 | maakohde / rakenne (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
