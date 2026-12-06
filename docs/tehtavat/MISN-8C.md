# MISN-8C – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-8C.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `CANYON`
- GAMEFLOW-tehtävänumero: 24
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 4, liittolaiskoneita: 0, kuljetuksia: 0, maakohteita/rakenteita: 6
- PROG-lohkoja: 17, kohtauksia: 4

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 16.5 / 11.3 |
| 2 | 2 | -38.3 / 38.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -39.0 / 38.4 | 9.1 |
| Depot | -3.0 / -11.0 | 6.1 |
| Insertion | 16.5 / 11.3 | 1.5 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 23 | MILD30 | 0 | maakohde / rakenne |
| 24 | HANGB22 | 0 | maakohde / rakenne |
| 25 | HANGB22 | 0 | maakohde / rakenne |
| 26 | BARN22 | 0 | maakohde / rakenne |
| 21 | RWYEXT27 | 0 | maakohde / rakenne |
| 20 | STRIBASE | 0 | maakohde / rakenne |
| 0 | F-18 | 1 | vihollinen |
| 2 | A-10 | 1 | vihollinen (herää myöhemmin) |
| 3 | A-10 | 1 | vihollinen (herää myöhemmin) |
| 1 | F-18 | 1 | vihollinen |
| 4 | F-16DES | 0 | pelaaja |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0xA9, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
