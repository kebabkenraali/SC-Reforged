# MISN-G1 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-G1.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `NICARAGA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 7
- Viholliskoneita: 0, liittolaiskoneita: 12, kuljetuksia: 0, maakohteita/rakenteita: 7
- PROG-lohkoja: 13, kohtauksia: 8

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -30.5 / -27.4 |
| 2 | 4 | -30.5 / 9.1 |
| 3 | 5 | -10.7 / 27.4 |
| 4 | 6 | 10.7 / 27.4 |
| 5 | 7 | 30.5 / 9.1 |
| 6 | 8 | 30.5 / -27.4 |
| 7 | 2 | -2.6 / -45.2 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -2.6 / -46.8 | 7.6 |
| Nav 1 | -30.5 / -27.4 | 6.1 |
| Nav 2 | -30.5 / 9.1 | 6.1 |
| Nav 3 | -10.7 / 27.4 | 6.1 |
| Nav 4 | 10.7 / 27.4 | 6.1 |
| Nav 5 | 30.5 / 9.1 | 6.1 |
| Nav 6 | 30.5 / -27.4 | 6.1 |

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
| 10 | F-4 | 0 | liittolainen |
| 11 | F-4 | 0 | liittolainen |
| 12 | F-4 | 0 | liittolainen (herää myöhemmin) |
| 13 | F-4 | 0 | liittolainen (herää myöhemmin) |
| 14 | F-4 | 0 | liittolainen |
| 15 | F-4 | 0 | liittolainen |
| 16 | F-4 | 0 | liittolainen (herää myöhemmin) |
| 17 | F-4 | 0 | liittolainen (herää myöhemmin) |
| 18 | F-16gray | 0 | liittolainen |
| 19 | F-16gray | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
