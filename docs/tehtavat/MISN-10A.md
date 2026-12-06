# MISN-10A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-10A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `RHODEI`
- GAMEFLOW-tehtävänumero: 28
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 5
- Viholliskoneita: 8, liittolaiskoneita: 2, kuljetuksia: 0, maakohteita/rakenteita: 14
- PROG-lohkoja: 15, kohtauksia: 7

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 4 | -27.4 / 13.7 |
| 2 | 5 | -15.4 / -8.4 |
| 3 | 6 | 1.8 / -8.8 |
| 4 | 7 | 14.8 / 24.6 |
| 5 | 2 | -39.2 / 43.2 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -39.3 / 44.8 | 6.1 |
| Nav 1 | -27.4 / 13.7 | 4.6 |
| Base 1 | -15.4 / -8.4 | 4.6 |
| Nav 2 | 1.8 / -8.8 | 4.6 |
| Base 2 | 14.8 / 24.6 | 4.6 |
| . | 0.0 / 32.0 | 9.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 24 | RWYEXT18 | 0 | maakohde / rakenne |
| 14 | HANGB22 | 0 | maakohde / rakenne |
| 15 | HANGB22 | 0 | maakohde / rakenne |
| 16 | HANGB22 | 0 | maakohde / rakenne |
| 17 | HANGB22 | 0 | maakohde / rakenne |
| 18 | FHOUS14 | 0 | maakohde / rakenne |
| 19 | FHOUS14 | 0 | maakohde / rakenne |
| 20 | REFA10 | 0 | liittolainen |
| 21 | DRUMB16 | 0 | maakohde / rakenne |
| 22 | RWYEXT27 | 0 | maakohde / rakenne |
| 23 | RWYEXT18 | 0 | maakohde / rakenne |
| 13 | STRIBASE | 0 | maakohde / rakenne |
| 10 | 40MMAA | 0 | maakohde / rakenne |
| 11 | 40MMAA | 0 | maakohde / rakenne |
| 12 | 40MMAA | 0 | maakohde / rakenne |
| 1 | F-18 | 1 | vihollinen |
| 2 | F-18 | 1 | vihollinen |
| 3 | F-18 | 1 | vihollinen |
| 4 | F-18 | 1 | vihollinen |
| 5 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 6 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 7 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 8 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 9 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x24, 0x2F, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
