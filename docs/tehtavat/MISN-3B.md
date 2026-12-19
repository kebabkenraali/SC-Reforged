# MISN-3B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-3B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `ANDMAL1`
- GAMEFLOW-tehtävänumero: 5
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 7, liittolaiskoneita: 3, kuljetuksia: 0, maakohteita/rakenteita: 3
- PROG-lohkoja: 16, kohtauksia: 4

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -6.1 / -30.5 |
| 2 | 2 | -11.1 / -46.8 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -11.0 / -48.5 | 6.1 |
| Intercept | -6.1 / -30.5 | 6.1 |
| . | 44.5 / 1.2 | 0.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 0 | F-16DES | 0 | pelaaja |
| 3 | F-16DES | 0 | liittolainen |
| 4 | STRIBASE | 0 | maakohde / rakenne |
| 5 | MIG29 | 1 | vihollinen |
| 6 | MIG29 | 1 | vihollinen |
| 7 | MIG29 | 1 | vihollinen |
| 8 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 9 | MIG29 | 1 | vihollinen (herää myöhemmin) |
| 10 | MIG21 | 0 | liittolainen (herää myöhemmin) |
| 11 | MIG21 | 0 | liittolainen (herää myöhemmin) |
| 12 | MIG21 | 1 | vihollinen (herää myöhemmin) |
| 13 | MIG21 | 1 | vihollinen (herää myöhemmin) |
| 1 | RWYEXT18 | 0 | maakohde / rakenne |
| 2 | RWYEXT18 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
