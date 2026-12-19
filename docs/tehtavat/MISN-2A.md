# MISN-2A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-2A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `TURKEY`
- GAMEFLOW-tehtävänumero: 3
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 5, liittolaiskoneita: 0, kuljetuksia: 1, maakohteita/rakenteita: 9
- PROG-lohkoja: 8, kohtauksia: 4

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -31.1 / 30.5 |
| 2 | 2 | 30.3 / -43.1 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Wildcat Base | 30.5 / -43.9 | 6.1 |
| TWP Base | -31.1 / 30.5 | 3.0 |
| . | 0.0 / 0.0 | 15.2 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 3 | RWYEXT27 | 0 | maakohde / rakenne |
| 2 | RWYEXT18 | 0 | maakohde / rakenne |
| 4 | WCB78 | 0 | maakohde / rakenne |
| 5 | HANGB22 | 0 | maakohde / rakenne |
| 6 | HANGB22 | 0 | maakohde / rakenne |
| 7 | HANGB22 | 0 | maakohde / rakenne |
| 8 | HANGB22 | 0 | maakohde / rakenne |
| 9 | TOWB24 | 0 | maakohde / rakenne |
| 10 | RDRSTL2 | 0 | maakohde / rakenne |
| 1 | F-16DES | 0 | pelaaja |
| 11 | LEARJET | 1 | kuljetuskone / saatettava |
| 0 | F-16DES | 1 | vihollinen |
| 12 | SU27 | 1 | vihollinen |
| 13 | SU27 | 1 | vihollinen |
| 14 | MIG29 | 1 | vihollinen |
| 15 | MIG29 | 1 | vihollinen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
