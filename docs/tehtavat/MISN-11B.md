# MISN-11B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-11B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `SANFRAN`
- GAMEFLOW-tehtävänumero: 33
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 5
- Viholliskoneita: 9, liittolaiskoneita: 0, kuljetuksia: 1, maakohteita/rakenteita: 15
- PROG-lohkoja: 22, kohtauksia: 8

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 10 | 18.3 / -12.2 |
| 2 | 12 | 3.0 / -33.5 |
| 3 | 13 | 45.1 / -45.7 |
| 4 | 14 | 41.1 / -15.2 |
| 5 | 2 | 22.7 / -0.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 22.6 / 1.2 | 6.1 |
| Muster | 18.3 / -12.2 | 6.1 |
| . | 39.6 / -42.7 | 12.2 |
| L.A. Base | 45.1 / -45.7 | 6.1 |
| NAV 2 | 41.1 / -15.2 | 6.1 |
| Approach | 3.0 / -33.5 | 6.1 |
| Air Patrol | 29.0 / -21.3 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 20 | F-16DES | 0 | pelaaja |
| 25 | RWYEXT18 | 0 | maakohde / rakenne |
| 21 | STRIBASE | 0 | maakohde / rakenne |
| 3 | F-15 | 1 | vihollinen |
| 23 | HANGB22 | 0 | maakohde / rakenne |
| 24 | HANGB22 | 0 | maakohde / rakenne |
| 4 | F-18 | 1 | vihollinen |
| 5 | F-18 | 1 | vihollinen |
| 26 | RWYEXT27 | 0 | maakohde / rakenne |
| 10 | 40MMAA | 0 | maakohde / rakenne |
| 11 | 40MMAA | 0 | maakohde / rakenne |
| 12 | 40MMAA | 0 | maakohde / rakenne |
| 13 | 40MMAA | 0 | maakohde / rakenne |
| 14 | 40MMAA | 0 | maakohde / rakenne |
| 15 | 40MMAA | 0 | maakohde / rakenne |
| 18 | SPARTGUN | 0 | maakohde / rakenne |
| 19 | SPARTGUN | 0 | maakohde / rakenne |
| 16 | STASAMLN | 0 | maakohde / rakenne |
| 6 | F-18 | 1 | vihollinen |
| 7 | F-18 | 1 | vihollinen |
| 1 | F-15 | 1 | vihollinen |
| 2 | F-15 | 1 | vihollinen |
| 0 | AWACS | 1 | kuljetuskone / saatettava |
| 8 | F-18 | 1 | vihollinen |
| 9 | F-18 | 1 | vihollinen |
| 22 | MILB20 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x24, 0x2F, 0xA9, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
