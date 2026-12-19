# MISN-B4 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-B4.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `SOAFRICA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 0, liittolaiskoneita: 5, kuljetuksia: 0, maakohteita/rakenteita: 25
- PROG-lohkoja: 17, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 10 | 23.0 / 22.4 |
| 2 | 2 | -41.3 / -39.4 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -41.3 / -41.0 | 6.1 |
| . | -33.5 / 15.0 | 6.1 |
| Zimbabwe Base | 23.0 / 22.4 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 6 | F-16DES | 0 | liittolainen |
| 2 | RWYEXT18 | 0 | maakohde / rakenne |
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 3 | TOWB24 | 0 | maakohde / rakenne |
| 4 | HANGB22 | 0 | maakohde / rakenne |
| 5 | RADARSIT | 0 | maakohde / rakenne |
| 0 | F-16des | 0 | pelaaja |
| 11 | MIG21 | 0 | liittolainen |
| 12 | MIG21 | 0 | liittolainen |
| 13 | MIG21 | 0 | liittolainen (herää myöhemmin) |
| 14 | MIG21 | 0 | liittolainen (herää myöhemmin) |
| 7 | ZSU-23 | 0 | maakohde / rakenne |
| 8 | ZSU-23 | 0 | maakohde / rakenne |
| 9 | STASAMLN | 0 | maakohde / rakenne |
| 10 | STASAMLN | 0 | maakohde / rakenne |
| 18 | HANGB22 | 0 | maakohde / rakenne |
| 19 | HANGB22 | 0 | maakohde / rakenne |
| 20 | HANGB22 | 0 | maakohde / rakenne |
| 16 | hut10 | 0 | maakohde / rakenne |
| 21 | TOWB24 | 0 | maakohde / rakenne |
| 28 | drumc24 | 0 | maakohde / rakenne |
| 29 | drumc24 | 0 | maakohde / rakenne |
| 30 | drumc24 | 0 | maakohde / rakenne |
| 22 | RDRSTL2 | 0 | maakohde / rakenne |
| 23 | RDRSTL2 | 0 | maakohde / rakenne |
| 24 | 40MMAA | 0 | maakohde / rakenne |
| 25 | 40MMAA | 0 | maakohde / rakenne |
| 26 | 40MMAA | 0 | maakohde / rakenne |
| 27 | 40MMAA | 0 | maakohde / rakenne |
| 31 | RWYEXT18 | 0 | maakohde / rakenne |
| 32 | RWYEXT18 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
