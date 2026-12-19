# MISN-BW – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-BW.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `SOAFRICA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 0, liittolaiskoneita: 14, kuljetuksia: 0, maakohteita/rakenteita: 16
- PROG-lohkoja: 14, kohtauksia: 7

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -9.1 / 6.1 |
| 2 | 5 | 36.6 / 12.2 |
| 3 | 4 | 17.7 / -45.7 |
| 4 | 2 | -41.3 / -39.4 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -41.3 / -41.0 | 6.1 |
| NAV 1 | -9.1 / 6.1 | 7.6 |
| Armored Column | 36.6 / 12.2 | 7.6 |
| NAV 2 | 17.7 / -45.7 | 7.6 |
| . | 25.0 / -21.3 | 7.6 |
| . | 3.0 / -9.1 | 7.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 2 | RWYEXT18 | 0 | maakohde / rakenne |
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 3 | TOWB24 | 0 | maakohde / rakenne |
| 4 | HANGB22 | 0 | maakohde / rakenne |
| 5 | RADARSIT | 0 | maakohde / rakenne |
| 0 | F-16DES | 0 | pelaaja |
| 6 | A-10 | 0 | liittolainen |
| 7 | A-10 | 0 | liittolainen |
| 8 | MIG29 | 0 | liittolainen |
| 9 | MIG29 | 0 | liittolainen |
| 10 | MIG29 | 0 | liittolainen |
| 11 | MIG29 | 0 | liittolainen |
| 12 | MIG29 | 0 | liittolainen (herää myöhemmin) |
| 13 | MIG29 | 0 | liittolainen (herää myöhemmin) |
| 14 | MIG29 | 0 | liittolainen |
| 15 | MIG29 | 0 | liittolainen |
| 16 | MIG29 | 0 | liittolainen (herää myöhemmin) |
| 17 | MIG29 | 0 | liittolainen (herää myöhemmin) |
| 18 | MIG29 | 0 | liittolainen (herää myöhemmin) |
| 19 | MIG29 | 0 | liittolainen (herää myöhemmin) |
| 20 | T-72 | 0 | maakohde / rakenne |
| 21 | T-72 | 0 | maakohde / rakenne |
| 22 | T-72 | 0 | maakohde / rakenne |
| 23 | T-72 | 0 | maakohde / rakenne |
| 24 | T-72 | 0 | maakohde / rakenne |
| 25 | T-72 | 0 | maakohde / rakenne |
| 26 | T-72 | 0 | maakohde / rakenne |
| 27 | JEEP | 0 | maakohde / rakenne |
| 28 | JEEP | 0 | maakohde / rakenne |
| 29 | TRUCK | 0 | maakohde / rakenne |
| 30 | TRUCK | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
