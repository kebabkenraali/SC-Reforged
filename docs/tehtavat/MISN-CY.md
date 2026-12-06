# MISN-CY – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-CY.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `SIBERIA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 6
- Viholliskoneita: 7, liittolaiskoneita: 4, kuljetuksia: 0, maakohteita/rakenteita: 22
- PROG-lohkoja: 25, kohtauksia: 8

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 10 | 0.0 / 12.0 |
| 2 | 11 | 15.2 / 27.4 |
| 3 | 13 | 39.3 / 27.4 |
| 4 | 12 | 24.4 / 12.2 |
| 5 | 3 | -18.5 / 33.0 |
| 6 | 2 | -19.4 / 33.0 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -20.6 / 33.0 | 6.1 |
| . | -15.4 / -22.4 | 6.1 |
| Enemy Base | 39.3 / 27.7 | 6.1 |
| Rendezvous | 0.0 / 12.2 | 6.1 |
| Nav 1 | 15.2 / 27.4 | 6.1 |
| . | 24.4 / 36.6 | 3.0 |
| Nav 2 | 24.4 / 12.2 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 2 | STRIBASE | 0 | maakohde / rakenne |
| 1 | RWYEXT27 | 0 | maakohde / rakenne |
| 3 | HANGB22 | 0 | maakohde / rakenne |
| 4 | HANGB22 | 0 | maakohde / rakenne |
| 5 | MILA10 | 0 | liittolainen |
| 6 | DRUMD24 | 0 | maakohde / rakenne |
| 7 | DRUMD24 | 0 | maakohde / rakenne |
| 8 | RWYEXT18 | 0 | maakohde / rakenne |
| 9 | HANGB22 | 0 | maakohde / rakenne |
| 10 | HANGB22 | 0 | maakohde / rakenne |
| 11 | MILA10 | 0 | liittolainen |
| 12 | MILA10 | 0 | liittolainen |
| 13 | TOWA24 | 0 | maakohde / rakenne |
| 14 | DRUMD24 | 0 | maakohde / rakenne |
| 15 | RDRSTL2 | 0 | maakohde / rakenne |
| 16 | 40MMAA | 0 | maakohde / rakenne |
| 17 | 40MMAA | 0 | maakohde / rakenne |
| 18 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 19 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 20 | RWYEXT18 | 0 | maakohde / rakenne |
| 21 | HANGB22 | 0 | maakohde / rakenne |
| 22 | MILA10 | 0 | liittolainen |
| 23 | TOWA24 | 0 | maakohde / rakenne |
| 24 | DRUMD24 | 0 | maakohde / rakenne |
| 0 | F-16DES | 0 | pelaaja |
| 25 | SU27 | 1 | vihollinen (herää myöhemmin) |
| 26 | F-16GRAY | 1 | vihollinen |
| 27 | F-16GRAY | 1 | vihollinen |
| 28 | F-16GRAY | 1 | vihollinen (herää myöhemmin) |
| 29 | F-16GRAY | 1 | vihollinen (herää myöhemmin) |
| 30 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 31 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 32 | F-117 | 1 | maakohde / rakenne (herää myöhemmin) |
| 33 | F-117 | 1 | maakohde / rakenne (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0xB6, 0xB8, 0xB9
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
