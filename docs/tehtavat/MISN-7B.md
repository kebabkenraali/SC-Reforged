# MISN-7B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-7B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `SANFRAN`
- GAMEFLOW-tehtävänumero: 19
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 5
- Viholliskoneita: 2, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 18
- PROG-lohkoja: 10, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 4 | 29.0 / -27.4 |
| 2 | 5 | 7.6 / -18.0 |
| 3 | 3 | -23.5 / -26.2 |
| 4 | 6 | 7.0 / -42.7 |
| 5 | 2 | 43.5 / -45.9 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 45.1 / -45.7 | 6.1 |
| Tanker Two | -24.4 / -25.6 | 4.6 |
| NAV 1 | 29.0 / -27.4 | 3.0 |
| NAV 2 | 6.7 / -18.3 | 3.0 |
| NAV 3 | 7.0 / -42.7 | 3.0 |
| . | 0.0 / 0.0 | 0.0 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 7 | RWYEXT27 | 0 | maakohde / rakenne |
| 6 | STRIBASE | 0 | maakohde / rakenne |
| 2 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 1 | DESTROYS | 0 | maakohde / rakenne |
| 3 | BOATX | 0 | maakohde / rakenne |
| 4 | BOATX | 0 | maakohde / rakenne |
| 5 | OILTANKR | 0 | maakohde / rakenne |
| 13 | SFTA16 | 0 | maakohde / rakenne |
| 8 | RWYEXT18 | 0 | maakohde / rakenne |
| 9 | RWYEXT18 | 0 | maakohde / rakenne |
| 10 | RWYEXT18 | 0 | maakohde / rakenne |
| 11 | F-15 | 1 | vihollinen |
| 12 | F-15 | 1 | vihollinen |
| 14 | SFGGA | 0 | maakohde / rakenne |
| 15 | SFGGB | 0 | maakohde / rakenne |
| 16 | SFGGC | 0 | maakohde / rakenne |
| 17 | SFGGD | 0 | maakohde / rakenne |
| 18 | SFGGA | 0 | maakohde / rakenne |
| 19 | SFGGB | 0 | maakohde / rakenne |
| 20 | SFGGC | 0 | maakohde / rakenne |
| 21 | SFGGD | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
