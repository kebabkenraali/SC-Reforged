# MISN-5BB – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-5BB.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `EGYPT`
- GAMEFLOW-tehtävänumero: 12
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 6, liittolaiskoneita: 3, kuljetuksia: 0, maakohteita/rakenteita: 42
- PROG-lohkoja: 23, kohtauksia: 3

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 29.3 / 31.4 |
| 2 | 2 | 20.0 / 22.8 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 20.1 / 24.4 | 4.6 |
| Giza | 29.3 / 31.4 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 21 | RWYEXT18 | 0 | maakohde / rakenne |
| 20 | STRIBASE | 0 | maakohde / rakenne |
| 0 | SPHINX55 | 0 | maakohde / rakenne |
| 1 | PYRAMID4 | 0 | maakohde / rakenne |
| 2 | PYRAMID4 | 0 | maakohde / rakenne |
| 3 | PYRAMID4 | 0 | maakohde / rakenne |
| 4 | F-16DES | 0 | pelaaja |
| 5 | F-16DES | 0 | liittolainen |
| 6 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 7 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 8 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 9 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 10 | MIRAGE | 1 | vihollinen |
| 11 | MIRAGE | 1 | vihollinen |
| 12 | MIRAGE | 0 | liittolainen |
| 13 | MIRAGE | 0 | liittolainen |
| 14 | T-72 | 0 | maakohde / rakenne (herää myöhemmin) |
| 15 | T-72 | 0 | maakohde / rakenne (herää myöhemmin) |
| 16 | T-72 | 0 | maakohde / rakenne (herää myöhemmin) |
| 17 | T-72 | 0 | maakohde / rakenne (herää myöhemmin) |
| 18 | ZSU-23 | 0 | maakohde / rakenne (herää myöhemmin) |
| 19 | ZSU-23 | 0 | maakohde / rakenne (herää myöhemmin) |
| 22 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 23 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 24 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 25 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 26 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 27 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 28 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 29 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 30 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 31 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 32 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 33 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 34 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 35 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 36 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 37 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 38 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 39 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 40 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 41 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 42 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 43 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 44 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 45 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 46 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 47 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 48 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 49 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 50 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |
| 51 | TANKGUN1 | 0 | maakohde / rakenne (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x2F, 0xA9, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
