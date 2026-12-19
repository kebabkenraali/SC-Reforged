# MISN-CZ – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-CZ.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `SIBERIA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 6, liittolaiskoneita: 2, kuljetuksia: 3, maakohteita/rakenteita: 10
- PROG-lohkoja: 10, kohtauksia: 4

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 7 | 42.7 / 21.3 |
| 2 | 3 | -18.5 / 33.0 |
| 3 | 2 | -19.4 / 33.0 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -20.6 / 33.0 | 6.1 |
| . | -15.4 / -22.4 | 6.1 |
| Intercept | 42.7 / 21.3 | 6.1 |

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
| 10 | MILA10 | 0 | liittolainen |
| 11 | TOWA24 | 0 | maakohde / rakenne |
| 12 | DRUMD24 | 0 | maakohde / rakenne |
| 0 | F-16DES | 0 | pelaaja |
| 16 | F-18 | 1 | vihollinen |
| 17 | F-18 | 1 | vihollinen |
| 18 | F-4 | 1 | vihollinen (herää myöhemmin) |
| 19 | F-4 | 1 | vihollinen (herää myöhemmin) |
| 20 | F-4 | 1 | vihollinen (herää myöhemmin) |
| 21 | F-4 | 1 | vihollinen (herää myöhemmin) |
| 13 | C130GRN | 1 | kuljetuskone / saatettava |
| 14 | C130GRN | 1 | kuljetuskone / saatettava |
| 15 | C130GRN | 1 | kuljetuskone / saatettava |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
