# MISN-1C – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-1C.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `MAURITAN`
- GAMEFLOW-tehtävänumero: 2
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 3, liittolaiskoneita: 4, kuljetuksia: 1, maakohteita/rakenteita: 11
- PROG-lohkoja: 12, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | -29.0 / -18.3 |
| 2 | 7 | -21.9 / -27.7 |
| 3 | 2 | -21.5 / 38.8 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -21.3 / 39.6 | 6.1 |
| Primary Objective | -21.9 / -27.7 | 4.6 |
| Intercept | -29.0 / -18.3 | 3.0 |
| .Last Intercept | -21.6 / -3.0 | 7.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 9 | RWYEXT18 | 0 | maakohde / rakenne |
| 8 | RWYEXT18 | 0 | maakohde / rakenne |
| 7 | STRIBASE | 0 | maakohde / rakenne |
| 10 | HANGB22 | 0 | maakohde / rakenne |
| 11 | HANGB22 | 0 | maakohde / rakenne |
| 12 | EASTA10 | 0 | liittolainen |
| 13 | EASTB10 | 0 | maakohde / rakenne |
| 14 | EASTA10 | 0 | liittolainen |
| 15 | GBU-15G | 0 | maakohde / rakenne (herää myöhemmin) |
| 16 | GBU-15G | 0 | maakohde / rakenne (herää myöhemmin) |
| 17 | GBU-15G | 0 | maakohde / rakenne (herää myöhemmin) |
| 18 | GBU-15G | 0 | maakohde / rakenne (herää myöhemmin) |
| 19 | GBU-15G | 0 | maakohde / rakenne (herää myöhemmin) |
| 2 | F-16DES | 0 | pelaaja |
| 1 | F-16DES | 0 | liittolainen |
| 3 | MIG21 | 1 | vihollinen |
| 4 | MIG21 | 0 | liittolainen |
| 0 | C130DES | 0 | kuljetuskone / saatettava |
| 5 | MIRAGE | 1 | vihollinen |
| 6 | MIRAGE | 1 | vihollinen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0xB5, 0xB6, 0xB8, 0xB9, 0x97 (dokumenttiristiriita)
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
