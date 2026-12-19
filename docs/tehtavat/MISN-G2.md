# MISN-G2 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-G2.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `NICARAGA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 0, liittolaiskoneita: 15, kuljetuksia: 0, maakohteita/rakenteita: 17
- PROG-lohkoja: 19, kohtauksia: 7

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -2.7 / -6.1 |
| 2 | 5 | -39.8 / 21.1 |
| 3 | 4 | -41.1 / -42.7 |
| 4 | 2 | -2.6 / -45.2 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -2.6 / -46.8 | 7.6 |
| Nav 1 | -2.7 / -6.1 | 7.6 |
| Rhino Base | -39.8 / 21.1 | 3.0 |
| . | -21.3 / -10.7 | 7.6 |
| . | -18.3 / 6.1 | 7.6 |
| Nav 2 | -41.1 / -42.7 | 7.6 |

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
| 0 | F-16DES | 0 | pelaaja |
| 9 | F-16DES | 0 | liittolainen |
| 10 | RWYEXT18 | 0 | maakohde / rakenne |
| 11 | F-16gray | 0 | liittolainen |
| 12 | F-16gray | 0 | liittolainen |
| 13 | F-4 | 0 | liittolainen |
| 14 | F-4 | 0 | liittolainen |
| 15 | F-4 | 0 | liittolainen (herää myöhemmin) |
| 16 | F-4 | 0 | liittolainen (herää myöhemmin) |
| 17 | F-4 | 0 | liittolainen (herää myöhemmin) |
| 18 | F-4 | 0 | liittolainen (herää myöhemmin) |
| 19 | F-4 | 0 | liittolainen |
| 20 | F-4 | 0 | liittolainen |
| 21 | F-16gray | 0 | liittolainen (herää myöhemmin) |
| 22 | F-16gray | 0 | liittolainen (herää myöhemmin) |
| 23 | HANGB22 | 0 | maakohde / rakenne |
| 24 | HANGB22 | 0 | maakohde / rakenne |
| 25 | HANGB22 | 0 | maakohde / rakenne |
| 26 | HANGB22 | 0 | maakohde / rakenne |
| 27 | MILA10 | 0 | liittolainen |
| 28 | MILC20 | 0 | maakohde / rakenne |
| 29 | RDRSTL2 | 0 | maakohde / rakenne |
| 30 | 40MMAA | 0 | maakohde / rakenne |
| 31 | 40MMAA | 0 | maakohde / rakenne |
| 32 | TOWA24 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
