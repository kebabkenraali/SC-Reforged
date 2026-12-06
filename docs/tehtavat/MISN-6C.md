# MISN-6C – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-6C.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `ALASKA`
- GAMEFLOW-tehtävänumero: 16
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 4, liittolaiskoneita: 3, kuljetuksia: 0, maakohteita/rakenteita: 7
- PROG-lohkoja: 13, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 4 | -39.6 / -44.2 |
| 2 | 3 | -27.4 / -48.8 |
| 3 | 5 | -21.3 / -21.3 |
| 4 | 2 | -40.2 / -17.9 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike
Base | -40.8 / -17.7 | 6.1 |
| Oil Rig | -27.4 / -48.8 | 3.0 |
| Nav 1 | -39.6 / -44.2 | 4.6 |
| Nav 2 | -21.3 / -21.3 | 4.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 3 | RWYEXT27 | 0 | maakohde / rakenne |
| 2 | STRIBASE | 0 | maakohde / rakenne |
| 4 | OILOF23 | 0 | maakohde / rakenne |
| 1 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 5 | BOATX | 0 | maakohde / rakenne |
| 6 | BOATX | 0 | maakohde / rakenne |
| 7 | BOATX | 0 | maakohde / rakenne |
| 8 | BOATX | 0 | maakohde / rakenne |
| 9 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 10 | F-18 | 0 | liittolainen (herää myöhemmin) |
| 11 | F-18 | 1 | vihollinen |
| 12 | F-18 | 1 | vihollinen |
| 13 | F-16GRAY | 1 | vihollinen |
| 14 | F-16GRAY | 1 | vihollinen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x2F, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
