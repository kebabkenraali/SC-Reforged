# MISN-H1 – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-H1.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: Tactical Operations -lisäosa
- Maastoalue: `IRELAND`
- GAMEFLOW-tehtävänumero: -1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 0, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 14
- PROG-lohkoja: 15, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 39.6 / 9.1 |
| 2 | 2 | -28.2 / 16.0 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -29.4 / 16.0 | 6.1 |
| Dublin | -14.9 / -5.2 | 6.1 |
| Kells | -39.9 / 38.1 | 6.1 |
| Kildare | -48.8 / -15.5 | 6.1 |
| Intercept | 39.6 / 9.1 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 0 | F-16DES | 0 | pelaaja |
| 1 | F-16DES | 0 | liittolainen |
| 2 | RWYEXT27 | 0 | maakohde / rakenne |
| 3 | HANGB22 | 0 | maakohde / rakenne |
| 4 | HANGB22 | 0 | maakohde / rakenne |
| 5 | STRIBASE | 0 | maakohde / rakenne |
| 6 | DRUMD24 | 0 | maakohde / rakenne |
| 7 | NBLDG2 | 0 | maakohde / rakenne |
| 8 | NBLDG2 | 0 | maakohde / rakenne |
| 9 | OFFG10 | 0 | maakohde / rakenne |
| 10 | B-1B | 0 | maakohde / rakenne |
| 11 | TOMAHAWK | 0 | maakohde / rakenne (herää myöhemmin) |
| 12 | TOMAHAWK | 0 | maakohde / rakenne (herää myöhemmin) |
| 13 | TOMAHAWK | 0 | maakohde / rakenne (herää myöhemmin) |
| 14 | TOMAHAWK | 0 | maakohde / rakenne (herää myöhemmin) |
| 15 | TOMAHAWK | 0 | maakohde / rakenne (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: 1
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
