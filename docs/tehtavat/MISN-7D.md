# MISN-7D – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-7D.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `SANFRAN`
- GAMEFLOW-tehtävänumero: 21
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 3, liittolaiskoneita: 7, kuljetuksia: 0, maakohteita/rakenteita: 12
- PROG-lohkoja: 19, kohtauksia: 7

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | -9.1 / 0.0 |
| 2 | 5 | -7.8 / 46.1 |
| 3 | 8 | 0.0 / 41.8 |
| 4 | 2 | 43.5 / -45.9 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 45.1 / -45.7 | 6.1 |
| NAV 1 | -9.1 / 0.0 | 3.0 |
| Target | 0.0 / 41.8 | 3.0 |
| . | -7.6 / 39.6 | 1.2 |
| Runway | -7.6 / 47.2 | 1.2 |
| . | 9.1 / 25.6 | 12.2 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 24 | RWYEXT18 | 0 | maakohde / rakenne |
| 23 | RWYEXT27 | 0 | maakohde / rakenne |
| 22 | STRIBASE | 0 | maakohde / rakenne |
| 0 | FAC14 | 0 | maakohde / rakenne |
| 1 | MILD30 | 0 | maakohde / rakenne |
| 2 | REFA10 | 0 | liittolainen |
| 3 | DRUMC24 | 0 | maakohde / rakenne |
| 13 | F-16DES | 0 | pelaaja |
| 4 | F-16DES | 0 | liittolainen |
| 7 | F-15 | 1 | vihollinen |
| 8 | F-15 | 1 | vihollinen |
| 9 | F-15 | 0 | liittolainen |
| 10 | F-15 | 0 | liittolainen |
| 14 | 40MMAA | 0 | maakohde / rakenne |
| 15 | 40MMAA | 0 | maakohde / rakenne |
| 16 | 40MMAA | 0 | maakohde / rakenne |
| 17 | 40MMAA | 0 | maakohde / rakenne |
| 5 | F-15 | 0 | liittolainen |
| 6 | F-15 | 0 | liittolainen |
| 11 | F-15 | 0 | liittolainen |
| 12 | F-15 | 1 | vihollinen |
| 20 | ZSU-23 | 0 | maakohde / rakenne |
| 21 | ZSU-23 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
