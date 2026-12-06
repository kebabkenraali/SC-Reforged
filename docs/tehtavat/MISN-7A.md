# MISN-7A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-7A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `SANFRAN`
- GAMEFLOW-tehtävänumero: 18
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 5, liittolaiskoneita: 2, kuljetuksia: 0, maakohteita/rakenteita: 26
- PROG-lohkoja: 19, kohtauksia: 7

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 8.8 / -19.8 |
| 2 | 5 | 15.8 / -9.1 |
| 3 | 4 | 30.5 / -24.4 |
| 4 | 2 | 43.5 / -45.9 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 45.1 / -45.7 | 6.1 |
| NAV 1 | 7.6 / -21.0 | 4.6 |
| Tanker | 15.8 / -9.1 | 4.6 |
| . | 15.2 / -30.5 | 6.1 |
| NAV 2 | 30.5 / -24.4 | 4.6 |
| . | 0.0 / 0.0 | 0.0 |
| . | 6.7 / -18.3 | 3.0 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 18 | RWYEXT27 | 0 | maakohde / rakenne |
| 17 | STRIBASE | 0 | maakohde / rakenne |
| 7 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 1 | F-15 | 1 | vihollinen |
| 2 | F-15 | 1 | vihollinen |
| 3 | F-15 | 1 | vihollinen (herää myöhemmin) |
| 4 | F-15 | 0 | liittolainen (herää myöhemmin) |
| 5 | F-15 | 1 | vihollinen |
| 6 | F-15 | 1 | vihollinen |
| 8 | 40MMAA | 0 | maakohde / rakenne |
| 9 | 40MMAA | 0 | maakohde / rakenne |
| 10 | 40MMAA | 0 | maakohde / rakenne |
| 11 | 40MMAA | 0 | maakohde / rakenne |
| 12 | STASAMLN | 0 | maakohde / rakenne |
| 14 | MILB20 | 0 | maakohde / rakenne |
| 13 | STASAMLN | 0 | maakohde / rakenne |
| 16 | SFTA16 | 0 | maakohde / rakenne |
| 15 | OILTANKR | 0 | maakohde / rakenne |
| 22 | BOATX | 0 | maakohde / rakenne |
| 23 | BOATX | 0 | maakohde / rakenne |
| 24 | BOATX | 0 | maakohde / rakenne |
| 25 | BOATX | 0 | maakohde / rakenne |
| 19 | RWYEXT18 | 0 | maakohde / rakenne |
| 20 | RWYEXT18 | 0 | maakohde / rakenne |
| 21 | RWYEXT18 | 0 | maakohde / rakenne |
| 26 | SFGGA | 0 | maakohde / rakenne |
| 27 | SFGGB | 0 | maakohde / rakenne |
| 28 | SFGGC | 0 | maakohde / rakenne |
| 29 | SFGGD | 0 | maakohde / rakenne |
| 30 | SFGGA | 0 | maakohde / rakenne |
| 31 | SFGGB | 0 | maakohde / rakenne |
| 32 | SFGGC | 0 | maakohde / rakenne |
| 33 | SFGGD | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x25, 0x2F, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
