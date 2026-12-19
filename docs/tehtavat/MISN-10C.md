# MISN-10C – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-10C.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `RHODEI`
- GAMEFLOW-tehtävänumero: 30
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 4, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 12
- PROG-lohkoja: 12, kohtauksia: 4

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 13.4 / -38.7 |
| 2 | 2 | -39.2 / 43.2 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -39.3 / 44.8 | 6.1 |
| Target | 13.4 / -38.7 | 4.6 |
| . | 4.6 / -12.2 | 9.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 17 | RWYEXT18 | 0 | maakohde / rakenne |
| 13 | MILC20 | 0 | maakohde / rakenne |
| 14 | MILC20 | 0 | maakohde / rakenne |
| 15 | HANGB22 | 0 | maakohde / rakenne |
| 16 | BARN22 | 0 | maakohde / rakenne |
| 12 | STRIBASE | 0 | maakohde / rakenne |
| 1 | F-15 | 1 | vihollinen |
| 2 | F-15 | 1 | vihollinen |
| 3 | A-10 | 1 | vihollinen (herää myöhemmin) |
| 4 | A-10 | 1 | vihollinen (herää myöhemmin) |
| 5 | ABRAMS-G | 0 | maakohde / rakenne |
| 6 | ABRAMS-G | 0 | maakohde / rakenne |
| 7 | ABRAMS-G | 0 | maakohde / rakenne |
| 8 | ABRAMS-G | 0 | maakohde / rakenne |
| 10 | ZSU-23 | 0 | maakohde / rakenne |
| 11 | ZSU-23 | 0 | maakohde / rakenne |
| 9 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
