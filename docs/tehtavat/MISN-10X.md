# MISN-10X – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-10X.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `RHODEI`
- GAMEFLOW-tehtävänumero: 45
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 6, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 8
- PROG-lohkoja: 15, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 1.8 / -8.8 |
| 2 | 4 | 7.3 / -41.5 |
| 3 | 5 | 34.1 / -28.0 |
| 4 | 2 | -39.2 / 43.2 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -39.3 / 44.8 | 6.1 |
| Nav 1 | 1.8 / -8.8 | 4.6 |
| . | 3.7 / -25.9 | 7.6 |
| Target One | 7.3 / -41.5 | 6.1 |
| Target Two | 34.1 / -28.0 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 15 | RWYEXT18 | 0 | maakohde / rakenne |
| 14 | STRIBASE | 0 | maakohde / rakenne |
| 7 | DESTROYS | 0 | maakohde / rakenne |
| 1 | F-18 | 1 | vihollinen |
| 2 | F-18 | 1 | vihollinen |
| 3 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 4 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 5 | F-16GRAY | 1 | vihollinen (herää myöhemmin) |
| 6 | F-16GRAY | 1 | vihollinen (herää myöhemmin) |
| 8 | DESTROYS | 0 | maakohde / rakenne |
| 10 | BOATX | 0 | maakohde / rakenne |
| 11 | BOATX | 0 | maakohde / rakenne |
| 12 | BOATX | 0 | maakohde / rakenne |
| 13 | BOATX | 0 | maakohde / rakenne |
| 9 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x2F, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
