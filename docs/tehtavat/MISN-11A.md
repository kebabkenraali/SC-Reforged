# MISN-11A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-11A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `SANFRAN`
- GAMEFLOW-tehtävänumero: 32
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 16, liittolaiskoneita: 1, kuljetuksia: 1, maakohteita/rakenteita: 2
- PROG-lohkoja: 12, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 7 | 24.4 / -30.5 |
| 2 | 2 | 22.7 / -0.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 22.6 / 1.2 | 6.1 |
| Sentry | 24.4 / -30.5 | 6.1 |
| . | 24.4 / -21.3 | 9.1 |
| . | 24.4 / -12.2 | 9.1 |
| . | 24.4 / -3.0 | 9.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 24 | RWYEXT18 | 0 | maakohde / rakenne |
| 23 | STRIBASE | 0 | maakohde / rakenne |
| 1 | F-18 | 1 | vihollinen |
| 2 | F-18 | 1 | vihollinen |
| 3 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 4 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 5 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 6 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 7 | F-18 | 1 | vihollinen |
| 8 | F-18 | 1 | vihollinen |
| 9 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 10 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 11 | F-18 | 1 | vihollinen |
| 12 | F-18 | 1 | vihollinen |
| 13 | F-18 | 1 | vihollinen |
| 14 | F-18 | 1 | vihollinen |
| 15 | F-18 | 1 | vihollinen |
| 16 | F-18 | 1 | vihollinen |
| 22 | F-16DES | 0 | pelaaja |
| 0 | F-15 | 0 | liittolainen |
| 17 | AWACS | 1 | kuljetuskone / saatettava |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x2F, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
