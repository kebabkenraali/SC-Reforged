# MISN-4B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-4B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `QUEBEC`
- GAMEFLOW-tehtävänumero: 8
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 20, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 16
- PROG-lohkoja: 27, kohtauksia: 8

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -20.7 / 26.2 |
| 2 | 2 | 37.0 / -21.7 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 37.2 / -22.6 | 9.1 |
| . | 37.2 / -22.6 | 15.2 |
| Enemy Base | -20.7 / 26.2 | 4.6 |
| . | -20.7 / 32.3 | 8.8 |
| . | -20.7 / 20.1 | 4.6 |
| . | -14.6 / 26.2 | 2.7 |
| . | -26.8 / 26.2 | 1.5 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 29 | HANGAR3 | 0 | maakohde / rakenne |
| 30 | TOWA24 | 0 | maakohde / rakenne |
| 31 | OILA8 | 0 | maakohde / rakenne |
| 32 | OILA8 | 0 | maakohde / rakenne |
| 33 | OILA8 | 0 | maakohde / rakenne |
| 34 | OILA8 | 0 | maakohde / rakenne |
| 35 | OILA8 | 0 | maakohde / rakenne |
| 36 | OILA8 | 0 | maakohde / rakenne |
| 37 | RWYEXT27 | 0 | maakohde / rakenne |
| 28 | RWYEXT18 | 0 | maakohde / rakenne |
| 27 | STRIBASE | 0 | maakohde / rakenne |
| 1 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 2 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 3 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 4 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 5 | MIG29GRA | 1 | vihollinen |
| 6 | MIG29GRA | 1 | vihollinen |
| 7 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 8 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 9 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 10 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 11 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 12 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 13 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 14 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 15 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 16 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 17 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 18 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 19 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 20 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 22 | 40MMAA | 0 | maakohde / rakenne |
| 23 | 40MMAA | 0 | maakohde / rakenne |
| 24 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 25 | 40MMAA | 0 | maakohde / rakenne (herää myöhemmin) |
| 26 | RDRSTL2 | 0 | maakohde / rakenne |
| 21 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x24, 0x2F, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
