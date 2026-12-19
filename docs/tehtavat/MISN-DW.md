# MISN-DW – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-DW.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `SYRIA`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 0, liittolaiskoneita: 12, kuljetuksia: 0, maakohteita/rakenteita: 25
- PROG-lohkoja: 23, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 8 | -33.5 / 9.3 |
| 2 | 9 | -19.8 / -6.0 |
| 3 | 10 | 3.2 / -10.7 |
| 4 | 7 | 0.8 / 31.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| strike base | -0.8 / 31.5 | 6.1 |
| Training
 Facility | -6.7 / -34.1 | 3.8 |
| Nav 1 | -33.5 / 9.1 | 6.1 |
| Nav 2 | -19.8 / -6.1 | 6.1 |
| Nav 3 | 3.0 / -10.7 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 5 | RWYEXT18 | 0 | maakohde / rakenne |
| 1 | STRIBASE | 0 | maakohde / rakenne |
| 2 | HANGB22 | 0 | maakohde / rakenne |
| 3 | HANGB22 | 0 | maakohde / rakenne |
| 4 | RDRSTL2 | 0 | maakohde / rakenne |
| 6 | drumc24 | 0 | maakohde / rakenne |
| 7 | drumc24 | 0 | maakohde / rakenne |
| 31 | F-16DES | 0 | liittolainen |
| 13 | easte28 | 0 | maakohde / rakenne |
| 14 | eastb10 | 0 | maakohde / rakenne |
| 15 | eastd10 | 0 | maakohde / rakenne |
| 2 | HANGar3 | 0 | maakohde / rakenne |
| 3 | HANGb22 | 0 | maakohde / rakenne |
| 26 | BMP-2 | 0 | maakohde / rakenne |
| 27 | BMP-2 | 0 | maakohde / rakenne |
| 22 | STASAMLN | 0 | maakohde / rakenne |
| 23 | STASAMLN | 0 | maakohde / rakenne |
| 24 | T-72 | 0 | maakohde / rakenne |
| 25 | T-72 | 0 | maakohde / rakenne |
| 29 | ZSU-23 | 0 | maakohde / rakenne |
| 30 | ZSU-23 | 0 | maakohde / rakenne |
| 18 | 40MMAA | 0 | maakohde / rakenne |
| 19 | 40MMAA | 0 | maakohde / rakenne |
| 20 | 40MMAA | 0 | maakohde / rakenne |
| 21 | 40MMAA | 0 | maakohde / rakenne |
| 28 | RDRSTL2 | 0 | maakohde / rakenne |
| 8 | TORNCG | 0 | liittolainen |
| 9 | TORNCG | 0 | liittolainen |
| 10 | TORNCG | 0 | liittolainen (herää myöhemmin) |
| 11 | TORNCG | 0 | liittolainen (herää myöhemmin) |
| 12 | TORNCG | 0 | liittolainen (herää myöhemmin) |
| 0 | F-16des | 0 | pelaaja |
| 32 | TORNCG | 0 | liittolainen |
| 33 | TORNCG | 0 | liittolainen |
| 34 | TORNCG | 0 | liittolainen |
| 35 | TORNCG | 0 | liittolainen |
| 36 | TORNCG | 0 | liittolainen |
| 37 | TORNCG | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
