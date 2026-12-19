# GAUNTLET – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/GAUNTLET.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: harjoitus-/areenaskenaario
- Maastoalue: `ARENA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 1
- Viholliskoneita: 0, liittolaiskoneita: 6, kuljetuksia: 0, maakohteita/rakenteita: 0
- PROG-lohkoja: 10, kohtauksia: 2

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 0 | -6.1 / -12.2 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Free Fire Zone | -6.1 / -12.2 | 15.2 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 0 | F-16DES | 0 | pelaaja |
| 1 | F-4 | 0 | liittolainen |
| 2 | F-4 | 0 | liittolainen |
| 3 | SU27 | 0 | liittolainen |
| 4 | SU27 | 0 | liittolainen |
| 5 | MIG29 | 0 | liittolainen |
| 6 | MIG29 | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
