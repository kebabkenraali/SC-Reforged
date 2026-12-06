# MISN-6B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-6B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `ALASKA`
- GAMEFLOW-tehtävänumero: 15
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 4, liittolaiskoneita: 4, kuljetuksia: 0, maakohteita/rakenteita: 18
- PROG-lohkoja: 34, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | -37.2 / 18.9 |
| 2 | 7 | 16.5 / -37.2 |
| 3 | 2 | -40.2 / -17.9 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -40.8 / -17.7 | 6.1 |
| Tank One | -37.2 / 18.9 | 4.6 |
| . | -10.7 / -10.7 | 9.1 |
| Tank Two | 16.5 / -37.2 | 6.1 |
| . | -40.8 / -17.7 | 7.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 2 | F-16DES | 0 | pelaaja |
| 3 | F-16DES | 0 | liittolainen |
| 0 | RWYEXT27 | 0 | maakohde / rakenne |
| 4 | RWYEXT18 | 0 | maakohde / rakenne |
| 6 | TOWA24 | 0 | maakohde / rakenne |
| 5 | HANGAR3 | 0 | maakohde / rakenne |
| 14 | ABRAMS-G | 0 | maakohde / rakenne |
| 15 | ABRAMS-G | 0 | maakohde / rakenne |
| 16 | ABRAMS-G | 0 | maakohde / rakenne |
| 17 | ABRAMS-G | 0 | maakohde / rakenne |
| 18 | ABRAMS-G | 0 | maakohde / rakenne |
| 19 | ABRAMS-G | 0 | maakohde / rakenne |
| 20 | ABRAMS-G | 0 | maakohde / rakenne |
| 21 | ABRAMS-G | 0 | maakohde / rakenne |
| 9 | F-15 | 1 | vihollinen |
| 10 | F-15 | 1 | vihollinen |
| 11 | F-15 | 0 | liittolainen |
| 12 | F-16GRAY | 1 | vihollinen |
| 13 | F-16GRAY | 1 | vihollinen |
| 7 | A-10 | 0 | liittolainen |
| 8 | A-10 | 0 | liittolainen |
| 22 | MOBSAMLN | 0 | maakohde / rakenne |
| 23 | ZSU-23 | 0 | maakohde / rakenne |
| 24 | ZSU-23 | 0 | maakohde / rakenne |
| 25 | ZSU-23 | 0 | maakohde / rakenne |
| 26 | ZSU-23 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x24, 0x2F, 0xA9, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
