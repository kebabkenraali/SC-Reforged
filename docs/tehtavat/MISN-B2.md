# MISN-B2 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-B2.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `SOAFRICA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 0, liittolaiskoneita: 5, kuljetuksia: 0, maakohteita/rakenteita: 5
- PROG-lohkoja: 12, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 9 | 8.5 / -27.4 |
| 2 | 10 | 16.5 / 28.7 |
| 3 | 2 | -41.3 / -39.4 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -41.3 / -41.0 | 6.1 |
| Rendesvous | 8.5 / -27.4 | 6.1 |
| Jackal Base | 16.5 / 28.7 | 6.1 |
| . | -33.4 / 15.1 | 6.1 |
| . | 23.0 / 22.4 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 8 | RWYEXT18 | 0 | maakohde / rakenne |
| 7 | STRIBASE | 0 | maakohde / rakenne |
| 9 | TOWB24 | 0 | maakohde / rakenne |
| 10 | HANGB22 | 0 | maakohde / rakenne |
| 11 | RADARSIT | 0 | maakohde / rakenne |
| 6 | F-16des | 0 | pelaaja |
| 12 | F-16des | 0 | liittolainen |
| 13 | MIG29 | 0 | liittolainen |
| 14 | MIG29 | 0 | liittolainen |
| 15 | MIG29 | 0 | liittolainen (herää myöhemmin) |
| 16 | MIG29 | 0 | liittolainen (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
