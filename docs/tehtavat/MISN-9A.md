# MISN-9A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-9A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `EUROPE`
- GAMEFLOW-tehtävänumero: 26
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 5
- Viholliskoneita: 4, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 10
- PROG-lohkoja: 17, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 0.0 / -9.1 |
| 2 | 4 | 24.4 / 0.0 |
| 3 | 5 | 40.5 / 5.5 |
| 4 | 6 | 0.0 / -27.4 |
| 5 | 2 | -30.3 / -29.7 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -30.5 / -31.4 | 6.1 |
| Nav 1 | 0.0 / -9.1 | 6.1 |
| Nav 2 | 24.4 / 0.0 | 6.1 |
| Nav 3 | 0.0 / -27.4 | 6.1 |
| Bridge | 40.5 / 5.5 | 4.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 14 | BRIGC10 | 0 | maakohde / rakenne |
| 13 | STRIBASE | 0 | maakohde / rakenne |
| 3 | TORNCG | 1 | vihollinen |
| 4 | TORNCG | 1 | vihollinen |
| 5 | TORNCG | 1 | vihollinen (herää myöhemmin) |
| 6 | TORNCG | 1 | vihollinen (herää myöhemmin) |
| 9 | ZSU-23 | 0 | maakohde / rakenne |
| 10 | ZSU-23 | 0 | maakohde / rakenne |
| 11 | ZSU-23 | 0 | maakohde / rakenne |
| 12 | ZSU-23 | 0 | maakohde / rakenne |
| 7 | ABRAMS-G | 0 | maakohde / rakenne |
| 8 | ABRAMS-G | 0 | maakohde / rakenne |
| 1 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 15 | CASTLE10 | 0 | maakohde / rakenne |
| 2 | RWYEXT18 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x2F, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
