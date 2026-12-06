# MISN-6A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-6A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `ALASKA`
- GAMEFLOW-tehtävänumero: 14
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 4, liittolaiskoneita: 3, kuljetuksia: 1, maakohteita/rakenteita: 8
- PROG-lohkoja: 27, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 5 | -12.2 / -6.1 |
| 2 | 3 | 0.6 / -11.0 |
| 3 | 2 | -40.2 / -17.9 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -40.8 / -17.7 | 6.1 |
| Alaska Strip | 0.6 / -11.0 | 5.5 |
| Intercept | -12.2 / -6.1 | 4.9 |
| . | -12.2 / -6.1 | 7.9 |
| . | -29.9 / -15.2 | 4.9 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 14 | RWYEXT27 | 0 | maakohde / rakenne |
| 13 | STRIBASE | 0 | maakohde / rakenne |
| 1 | F-15 | 1 | vihollinen |
| 2 | F-15 | 1 | vihollinen |
| 3 | F-15 | 1 | vihollinen |
| 4 | F-15 | 1 | vihollinen |
| 5 | A-10 | 0 | liittolainen (herää myöhemmin) |
| 6 | A-10 | 0 | liittolainen (herää myöhemmin) |
| 7 | ABRAMS-G | 0 | maakohde / rakenne |
| 8 | ABRAMS-G | 0 | maakohde / rakenne |
| 9 | ABRAMS-G | 0 | maakohde / rakenne |
| 10 | ABRAMS-G | 0 | maakohde / rakenne |
| 15 | ZSU-23 | 0 | maakohde / rakenne |
| 16 | ZSU-23 | 0 | maakohde / rakenne |
| 12 | AWACS | 1 | kuljetuskone / saatettava |
| 11 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x24, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
