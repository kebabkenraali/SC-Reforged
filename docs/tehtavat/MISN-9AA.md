# MISN-9AA – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-9AA.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `EUROPE`
- GAMEFLOW-tehtävänumero: 25
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 14, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 6
- PROG-lohkoja: 19, kohtauksia: 11

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -18.3 / 18.3 |
| 2 | 4 | 10.7 / 13.7 |
| 3 | 5 | 9.1 / -24.4 |
| 4 | 2 | -30.3 / -29.7 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -30.5 / -31.4 | 6.1 |
| . | 24.4 / 0.0 | 3.0 |
| . | 40.5 / 5.5 | 3.0 |
| Nav 1 | -18.3 / 18.3 | 6.1 |
| Nav 2 | 10.7 / 13.7 | 6.1 |
| Nav 3 | 9.1 / -24.4 | 6.1 |
| . | 0.0 / 15.2 | 6.1 |
| . | 0.0 / 0.0 | 6.1 |
| . | 10.1 / -13.7 | 6.1 |
| . | 9.4 / 0.0 | 1.5 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 20 | BRIGC10 | 0 | maakohde / rakenne |
| 19 | STRIBASE | 0 | maakohde / rakenne |
| 3 | TORNCG | 1 | vihollinen |
| 4 | TORNCG | 1 | vihollinen |
| 5 | TORNCG | 1 | vihollinen |
| 6 | TORNCG | 1 | vihollinen |
| 7 | TORNCG | 1 | vihollinen |
| 8 | TORNCG | 1 | vihollinen |
| 9 | TORNCG | 1 | vihollinen (herää myöhemmin) |
| 10 | TORNCG | 1 | vihollinen (herää myöhemmin) |
| 11 | TORNCG | 1 | vihollinen |
| 12 | TORNCG | 1 | vihollinen |
| 13 | TORNCG | 1 | vihollinen (herää myöhemmin) |
| 14 | TORNCG | 1 | vihollinen (herää myöhemmin) |
| 15 | TORNCG | 1 | vihollinen |
| 16 | TORNCG | 1 | vihollinen |
| 17 | ZSU-23 | 0 | maakohde / rakenne |
| 18 | ZSU-23 | 0 | maakohde / rakenne |
| 1 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 21 | CASTLE10 | 0 | maakohde / rakenne |
| 2 | RWYEXT18 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x2F, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
