# MISN-6X – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-6X.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `ALASKA`
- GAMEFLOW-tehtävänumero: 43
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 6, liittolaiskoneita: 4, kuljetuksia: 1, maakohteita/rakenteita: 18
- PROG-lohkoja: 36, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | -37.2 / 18.9 |
| 2 | 7 | 16.5 / -37.2 |
| 3 | 2 | -40.2 / -17.9 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -40.8 / -17.7 | 6.1 |
| Tank One | -37.2 / 18.9 | 6.1 |
| . | -37.2 / 18.9 | 12.2 |
| Tank Two | 16.5 / -37.2 | 6.1 |
| . | -40.8 / -17.7 | 7.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 0 | RWYEXT27 | 0 | maakohde / rakenne |
| 4 | RWYEXT18 | 0 | maakohde / rakenne |
| 6 | TOWA24 | 0 | maakohde / rakenne |
| 5 | HANGAR3 | 0 | maakohde / rakenne |
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 2 | F-16DES | 0 | pelaaja |
| 3 | F-16DES | 0 | liittolainen |
| 17 | ABRAMS-G | 0 | maakohde / rakenne |
| 18 | ABRAMS-G | 0 | maakohde / rakenne |
| 19 | ABRAMS-G | 0 | maakohde / rakenne |
| 20 | ABRAMS-G | 0 | maakohde / rakenne |
| 21 | ABRAMS-G | 0 | maakohde / rakenne |
| 22 | ABRAMS-G | 0 | maakohde / rakenne |
| 23 | ABRAMS-G | 0 | maakohde / rakenne |
| 24 | ABRAMS-G | 0 | maakohde / rakenne |
| 9 | AWACS | 1 | kuljetuskone / saatettava |
| 10 | F-15 | 1 | vihollinen |
| 11 | F-15 | 1 | vihollinen |
| 12 | F-15 | 0 | liittolainen (herää myöhemmin) |
| 13 | F-16GRAY | 1 | vihollinen (herää myöhemmin) |
| 14 | F-16GRAY | 1 | vihollinen (herää myöhemmin) |
| 15 | F-16GRAY | 1 | vihollinen |
| 16 | F-16GRAY | 1 | vihollinen |
| 7 | A-10 | 0 | liittolainen |
| 8 | A-10 | 0 | liittolainen |
| 25 | MOBSAMLN | 0 | maakohde / rakenne |
| 26 | ZSU-23 | 0 | maakohde / rakenne |
| 27 | ZSU-23 | 0 | maakohde / rakenne |
| 28 | ZSU-23 | 0 | maakohde / rakenne |
| 29 | ZSU-23 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x24, 0x2F, 0xA9, 0xB1, 0xB2, 0xB6, 0xB8, 0xBF
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
