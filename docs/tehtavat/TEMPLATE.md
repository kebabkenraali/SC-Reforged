# TEMPLATE – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/TEMPLATE.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: harjoitus-/areenaskenaario
- Maastoalue: `ARENA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 13
- Viholliskoneita: 0, liittolaiskoneita: 0, kuljetuksia: 0, maakohteita/rakenteita: 2
- PROG-lohkoja: 5, kohtauksia: 14

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -7.9 / 20.1 |
| 2 | 4 | 17.7 / 48.5 |
| 3 | 5 | -24.1 / -36.9 |
| 4 | 6 | -34.1 / 19.5 |
| 5 | 7 | -34.1 / -4.9 |
| 6 | 8 | 10.4 / -0.6 |
| 7 | 9 | -49.4 / -20.1 |
| 8 | 10 | 3.0 / -48.8 |
| 9 | 11 | -39.0 / 30.5 |
| 10 | 12 | -1.2 / 5.8 |
| 11 | 13 | 39.6 / 32.3 |
| 12 | 14 | 26.2 / -24.4 |
| 13 | 2 | 46.2 / -43.1 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 46.3 / -43.9 | 6.1 |
| Halverston | -7.9 / 20.1 | 3.7 |
| Roberts Pass | -24.1 / -36.9 | 9.1 |
| Wipeout Rock | 17.7 / 48.5 | 7.6 |
| Mayday Canyon | -34.1 / -4.9 | 4.6 |
| Yenawine River | -34.1 / 19.5 | 1.2 |
| Biggs River | 10.4 / -0.6 | 1.2 |
| Templeman's Cut | -49.4 / -20.1 | 1.2 |
| Savage Falls | 3.0 / -48.8 | 1.2 |
| Art's Reach | -39.0 / 30.5 | 1.2 |
| Isaac Bay | -1.2 / 5.8 | 4.6 |
| Steed Zone | 39.6 / 32.3 | 4.6 |
| Lemons Crevasse | 26.2 / -24.4 | 1.2 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 0 | f-16des | 0 | pelaaja |
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 2 | RWYEXT18 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
