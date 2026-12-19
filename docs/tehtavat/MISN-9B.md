# MISN-9B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-9B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `EUROPE`
- GAMEFLOW-tehtävänumero: 27
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 6, liittolaiskoneita: 3, kuljetuksia: 0, maakohteita/rakenteita: 23
- PROG-lohkoja: 27, kohtauksia: 4

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 4 | 0.0 / -9.1 |
| 2 | 3 | 24.4 / 0.0 |
| 3 | 2 | -30.3 / -29.7 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -30.5 / -31.4 | 6.1 |
| Nav 1 | 0.0 / -9.1 | 6.1 |
| Castle | 24.4 / 0.0 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 4 | RWYEXT18 | 0 | maakohde / rakenne |
| 32 | STRIBASE | 0 | maakohde / rakenne |
| 0 | CASTLE10 | 0 | maakohde / rakenne |
| 12 | 40MMAA | 0 | maakohde / rakenne |
| 13 | 40MMAA | 0 | maakohde / rakenne |
| 14 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 15 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 16 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 17 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 18 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 19 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 20 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 21 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 22 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 23 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 24 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 25 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 26 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 27 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 28 | RDRSTL2 | 0 | maakohde / rakenne |
| 29 | RDRSTL2 | 0 | maakohde / rakenne (herää myöhemmin) |
| 30 | RDRSTL2 | 0 | maakohde / rakenne (herää myöhemmin) |
| 31 | RDRSTL2 | 0 | maakohde / rakenne (herää myöhemmin) |
| 2 | A-10 | 0 | liittolainen (herää myöhemmin) |
| 3 | A-10 | 0 | liittolainen (herää myöhemmin) |
| 5 | TORNCG | 1 | vihollinen |
| 6 | TORNCG | 1 | vihollinen |
| 7 | TORNCG | 1 | vihollinen |
| 8 | TORNCG | 1 | vihollinen |
| 9 | TORNCG | 1 | vihollinen |
| 10 | TORNCG | 1 | vihollinen |
| 11 | F-16DES | 0 | pelaaja |
| 1 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
