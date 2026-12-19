# MISN-12B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-12B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `TURKEY`
- GAMEFLOW-tehtävänumero: 36
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 1
- Viholliskoneita: 0, liittolaiskoneita: 23, kuljetuksia: 0, maakohteita/rakenteita: 10
- PROG-lohkoja: 20, kohtauksia: 2

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 2 | 30.3 / -43.1 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Wildcat Base | 30.5 / -43.9 | 15.2 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 26 | RWYEXT18 | 0 | maakohde / rakenne |
| 27 | WCB78 | 0 | maakohde / rakenne |
| 28 | HANGB22 | 0 | maakohde / rakenne |
| 29 | HANGB22 | 0 | maakohde / rakenne |
| 30 | HANGB22 | 0 | maakohde / rakenne |
| 31 | HANGB22 | 0 | maakohde / rakenne |
| 32 | TOWB24 | 0 | maakohde / rakenne |
| 33 | RDRSTL2 | 0 | maakohde / rakenne |
| 0 | F-16DES | 0 | pelaaja |
| 1 | F-16DES | 0 | liittolainen |
| 2 | F-16DES | 0 | liittolainen (herää myöhemmin) |
| 3 | F-16DES | 0 | liittolainen (herää myöhemmin) |
| 4 | F-16DES | 0 | liittolainen (herää myöhemmin) |
| 5 | F-16DES | 0 | liittolainen (herää myöhemmin) |
| 6 | F-16DES | 0 | liittolainen (herää myöhemmin) |
| 7 | F-16DES | 0 | liittolainen (herää myöhemmin) |
| 8 | F-16DES | 0 | liittolainen (herää myöhemmin) |
| 9 | F-16DES | 0 | liittolainen (herää myöhemmin) |
| 24 | 40MMAA | 0 | maakohde / rakenne |
| 25 | 40MMAA | 0 | maakohde / rakenne |
| 16 | SU27 | 0 | liittolainen |
| 17 | SU27 | 0 | liittolainen |
| 14 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 15 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 18 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 19 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 20 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 21 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 22 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 23 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 10 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 11 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 12 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 13 | SU27 | 0 | liittolainen (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
