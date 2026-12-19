# MISN-5B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-5B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `EGYPT`
- GAMEFLOW-tehtävänumero: 11
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 2, liittolaiskoneita: 7, kuljetuksia: 0, maakohteita/rakenteita: 8
- PROG-lohkoja: 12, kohtauksia: 3

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 29.3 / 31.4 |
| 2 | 2 | 20.0 / 22.8 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike
Base | 20.1 / 24.4 | 4.6 |
| Giza | 29.3 / 31.4 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 17 | RWYEXT18 | 0 | maakohde / rakenne |
| 16 | STRIBASE | 0 | maakohde / rakenne |
| 0 | SPHINX55 | 0 | maakohde / rakenne |
| 1 | PYRAMID4 | 0 | maakohde / rakenne |
| 2 | PYRAMID4 | 0 | maakohde / rakenne |
| 3 | PYRAMID4 | 0 | maakohde / rakenne |
| 4 | MIG21 | 0 | liittolainen |
| 5 | MIG21 | 0 | liittolainen |
| 6 | MIG21 | 0 | liittolainen |
| 7 | MIG21 | 0 | liittolainen (herää myöhemmin) |
| 8 | MIG21 | 1 | vihollinen (herää myöhemmin) |
| 9 | MIG21 | 1 | vihollinen (herää myöhemmin) |
| 10 | MIRAGE | 0 | liittolainen (herää myöhemmin) |
| 11 | MIRAGE | 0 | liittolainen (herää myöhemmin) |
| 14 | TU-20 | 0 | maakohde / rakenne (herää myöhemmin) |
| 15 | TU-20 | 0 | maakohde / rakenne (herää myöhemmin) |
| 12 | F-16DES | 0 | pelaaja |
| 13 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
