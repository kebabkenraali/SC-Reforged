# MISN-11X – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-11X.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `SANFRAN`
- GAMEFLOW-tehtävänumero: 46
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 5
- Viholliskoneita: 9, liittolaiskoneita: 0, kuljetuksia: 0, maakohteita/rakenteita: 15
- PROG-lohkoja: 18, kohtauksia: 8

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | 18.3 / -12.2 |
| 2 | 7 | 15.2 / -39.6 |
| 3 | 8 | 45.1 / -45.7 |
| 4 | 9 | 41.1 / -15.2 |
| 5 | 2 | 22.7 / -0.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 22.6 / 1.2 | 6.1 |
| NAV 1 | 18.3 / -12.2 | 6.1 |
| NAV 2 | 15.2 / -39.6 | 6.1 |
| . | 39.6 / -42.7 | 12.2 |
| Enemy Base | 45.1 / -45.7 | 6.1 |
| NAV 3 | 41.1 / -15.2 | 6.1 |
| .Bad Place to Be | 29.0 / -21.3 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 19 | F-16DES | 0 | pelaaja |
| 23 | RWYEXT18 | 0 | maakohde / rakenne |
| 20 | STRIBASE | 0 | maakohde / rakenne |
| 0 | F-15 | 1 | vihollinen |
| 25 | MILB20 | 0 | maakohde / rakenne |
| 21 | HANGB22 | 0 | maakohde / rakenne |
| 22 | HANGB22 | 0 | maakohde / rakenne |
| 1 | F-18 | 1 | vihollinen |
| 2 | F-18 | 1 | vihollinen |
| 24 | RWYEXT27 | 0 | maakohde / rakenne |
| 9 | 40MMAA | 0 | maakohde / rakenne |
| 10 | 40MMAA | 0 | maakohde / rakenne |
| 11 | 40MMAA | 0 | maakohde / rakenne |
| 12 | 40MMAA | 0 | maakohde / rakenne |
| 13 | 40MMAA | 0 | maakohde / rakenne |
| 14 | 40MMAA | 0 | maakohde / rakenne |
| 17 | SPARTGUN | 0 | maakohde / rakenne |
| 18 | SPARTGUN | 0 | maakohde / rakenne |
| 15 | STASAMLN | 0 | maakohde / rakenne |
| 3 | F-18 | 1 | vihollinen |
| 4 | F-18 | 1 | vihollinen |
| 5 | F-18 | 1 | vihollinen |
| 6 | F-18 | 1 | vihollinen |
| 7 | F-18 | 1 | vihollinen |
| 8 | F-18 | 1 | vihollinen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x24, 0x2F, 0xA9, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
