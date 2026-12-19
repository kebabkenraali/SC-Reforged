# MISN-14A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-14A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `TURKEY`
- GAMEFLOW-tehtävänumero: 39
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 8, liittolaiskoneita: 3, kuljetuksia: 0, maakohteita/rakenteita: 12
- PROG-lohkoja: 12, kohtauksia: 7

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | 45.7 / 6.1 |
| 2 | 7 | 45.7 / 33.5 |
| 3 | 5 | 34.0 / 28.8 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 30.5 / -43.9 | 6.1 |
| IRS Base | 34.7 / 28.7 | 6.1 |
| Nav 1 | 45.7 / 6.1 | 3.0 |
| Nav 2 | 45.7 / 33.5 | 3.0 |
| . | 45.7 / 22.9 | 7.6 |
| . | 30.5 / 1.5 | 9.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 19 | RWYEXT18 | 0 | maakohde / rakenne |
| 12 | WCB78 | 0 | maakohde / rakenne |
| 13 | HANGB22 | 0 | maakohde / rakenne |
| 14 | HANGB22 | 0 | maakohde / rakenne |
| 15 | HANGB22 | 0 | maakohde / rakenne |
| 16 | HANGB22 | 0 | maakohde / rakenne |
| 17 | TOWB24 | 0 | maakohde / rakenne |
| 18 | RDRSTL2 | 0 | maakohde / rakenne |
| 20 | RWYEXT27 | 0 | maakohde / rakenne |
| 21 | 40MMAA | 0 | maakohde / rakenne |
| 22 | 40MMAA | 0 | maakohde / rakenne |
| 23 | 40MMAA | 0 | maakohde / rakenne |
| 0 | MIG29GRA | 0 | liittolainen |
| 11 | F-16DES | 0 | pelaaja |
| 3 | F-15 | 0 | liittolainen |
| 4 | F-15 | 0 | liittolainen |
| 5 | F-15 | 1 | vihollinen |
| 6 | F-15 | 1 | vihollinen |
| 7 | F-15 | 1 | vihollinen |
| 8 | F-15 | 1 | vihollinen |
| 9 | F-15 | 1 | vihollinen |
| 10 | F-15 | 1 | vihollinen |
| 1 | MIG29GRA | 1 | vihollinen |
| 2 | MIG29GRA | 1 | vihollinen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
