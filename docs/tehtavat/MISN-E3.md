# MISN-E3 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-E3.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `NICARAGA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 4, liittolaiskoneita: 7, kuljetuksia: 0, maakohteita/rakenteita: 16
- PROG-lohkoja: 12, kohtauksia: 4

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 15.2 / 15.2 |
| 2 | 2 | -2.6 / -45.2 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -2.6 / -46.8 | 9.1 |
| Settlement | -9.1 / 39.3 | 4.6 |
| Prinzapolca | 15.2 / 15.2 | 4.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 2 | RWYEXT18 | 0 | maakohde / rakenne |
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 3 | HANGAR3 | 0 | maakohde / rakenne |
| 4 | HANGB22 | 0 | maakohde / rakenne |
| 5 | MILD30 | 0 | maakohde / rakenne |
| 6 | MILB20 | 0 | maakohde / rakenne |
| 7 | MILA10 | 0 | liittolainen |
| 8 | RDRSTL2 | 0 | maakohde / rakenne |
| 9 | HANGAR3 | 0 | maakohde / rakenne |
| 10 | MILE30 | 0 | maakohde / rakenne |
| 11 | drumd24 | 0 | maakohde / rakenne |
| 12 | MILF20 | 0 | maakohde / rakenne |
| 13 | EASTA10 | 0 | liittolainen |
| 14 | MILF20 | 0 | maakohde / rakenne |
| 22 | OFFg10 | 0 | maakohde / rakenne |
| 16 | OFFb10 | 0 | maakohde / rakenne |
| 17 | OFFb10 | 0 | maakohde / rakenne |
| 15 | nbldg2 | 0 | maakohde / rakenne |
| 0 | F-16DES | 0 | pelaaja |
| 31 | F-16DES | 0 | liittolainen |
| 23 | F-18 | 1 | vihollinen |
| 24 | F-18 | 1 | vihollinen |
| 25 | F-18 | 1 | vihollinen |
| 26 | F-18 | 1 | vihollinen |
| 27 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 28 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 29 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 30 | F-18 | 0 | liittolainen (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
