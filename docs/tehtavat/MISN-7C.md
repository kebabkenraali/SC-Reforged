# MISN-7C – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-7C.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `SANFRAN`
- GAMEFLOW-tehtävänumero: 20
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 6, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 7
- PROG-lohkoja: 16, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 7.6 / -21.0 |
| 2 | 2 | 43.5 / -45.9 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 45.1 / -45.7 | 6.1 |
| Target | 7.6 / -21.0 | 1.5 |
| . | 0.0 / 0.0 | 0.0 |
| . | 18.3 / -24.4 | 3.0 |
| . | 18.3 / -24.4 | 3.0 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 9 | RWYEXT27 | 0 | maakohde / rakenne |
| 8 | STRIBASE | 0 | maakohde / rakenne |
| 7 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 16 | 40MMAA | 0 | maakohde / rakenne |
| 19 | SFTA16 | 0 | maakohde / rakenne |
| 10 | RWYEXT18 | 0 | maakohde / rakenne |
| 11 | RWYEXT18 | 0 | maakohde / rakenne |
| 12 | RWYEXT18 | 0 | maakohde / rakenne |
| 1 | F-15 | 1 | vihollinen |
| 2 | F-15 | 1 | vihollinen |
| 3 | F-15 | 1 | vihollinen |
| 4 | F-15 | 1 | vihollinen |
| 5 | F-15 | 1 | vihollinen (herää myöhemmin) |
| 6 | F-15 | 1 | vihollinen (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x2F, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
