# MISN-12A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-12A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `TURKEY`
- GAMEFLOW-tehtävänumero: 35
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 11, liittolaiskoneita: 1, kuljetuksia: 1, maakohteita/rakenteita: 9
- PROG-lohkoja: 13, kohtauksia: 7

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -15.2 / -6.1 |
| 2 | 5 | -31.1 / 30.5 |
| 3 | 4 | 15.2 / 6.1 |
| 4 | 2 | 30.3 / -43.1 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Wildcat Base | 30.5 / -43.9 | 6.1 |
| NAV 1 | -15.2 / -6.1 | 6.1 |
| . | 0.0 / 0.0 | 7.6 |
| NAV 2 | 15.2 / 6.1 | 6.1 |
| . | -24.4 / 18.3 | 7.6 |
| TWP Base | -31.1 / 30.5 | 3.0 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 15 | RWYEXT27 | 0 | maakohde / rakenne |
| 14 | RWYEXT18 | 0 | maakohde / rakenne |
| 16 | WCB78 | 0 | maakohde / rakenne |
| 17 | HANGB22 | 0 | maakohde / rakenne |
| 18 | HANGB22 | 0 | maakohde / rakenne |
| 19 | HANGB22 | 0 | maakohde / rakenne |
| 20 | HANGB22 | 0 | maakohde / rakenne |
| 21 | TOWB24 | 0 | maakohde / rakenne |
| 22 | RDRSTL2 | 0 | maakohde / rakenne |
| 13 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 12 | LEARJET | 1 | kuljetuskone / saatettava (herää myöhemmin) |
| 1 | SU27 | 1 | vihollinen (herää myöhemmin) |
| 2 | SU27 | 1 | vihollinen (herää myöhemmin) |
| 3 | SU27 | 1 | vihollinen |
| 4 | SU27 | 1 | vihollinen |
| 5 | SU27 | 1 | vihollinen |
| 6 | SU27 | 1 | vihollinen |
| 7 | SU27 | 1 | vihollinen |
| 8 | SU27 | 1 | vihollinen |
| 9 | MIG29 | 1 | vihollinen |
| 10 | MIG29 | 1 | vihollinen |
| 11 | MIG29 | 1 | vihollinen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
