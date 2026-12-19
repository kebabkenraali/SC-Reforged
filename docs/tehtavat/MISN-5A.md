# MISN-5A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-5A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `EGYPT`
- GAMEFLOW-tehtävänumero: 10
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 2, liittolaiskoneita: 2, kuljetuksia: 0, maakohteita/rakenteita: 9
- PROG-lohkoja: 14, kohtauksia: 4

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 0.0 / -6.1 |
| 2 | 2 | 7.2 / 16.0 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Air Show | 7.3 / 17.7 | 6.1 |
| . | 29.3 / 31.4 | 6.1 |
| Intercept | 0.0 / -6.1 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 9 | SPHINX55 | 0 | maakohde / rakenne |
| 10 | PYRAMID4 | 0 | maakohde / rakenne |
| 11 | PYRAMID4 | 0 | maakohde / rakenne |
| 12 | PYRAMID4 | 0 | maakohde / rakenne |
| 8 | STRIBASE | 0 | maakohde / rakenne |
| 2 | MIG21 | 0 | liittolainen |
| 3 | MIG21 | 1 | vihollinen |
| 4 | MIG21 | 1 | vihollinen |
| 5 | TU-20 | 0 | maakohde / rakenne (herää myöhemmin) |
| 6 | TU-20 | 0 | maakohde / rakenne (herää myöhemmin) |
| 7 | TU-20 | 0 | maakohde / rakenne (herää myöhemmin) |
| 1 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 13 | RWYEXT18 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
