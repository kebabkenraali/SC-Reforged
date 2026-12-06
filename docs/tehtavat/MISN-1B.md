# MISN-1B – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-1B.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `MAURITAN`
- GAMEFLOW-tehtävänumero: 1
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: 3/3 24.11.

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 2, liittolaiskoneita: 1, kuljetuksia: 0, maakohteita/rakenteita: 11
- PROG-lohkoja: 15, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 6 | -15.2 / 26.8 |
| 2 | 3 | 17.1 / 36.3 |
| 3 | 7 | 6.1 / 44.2 |
| 4 | 2 | -21.5 / 38.8 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Base | -21.3 / 39.6 | 7.6 |
| Target | 17.1 / 36.3 | 4.6 |
| Nav 1 | -15.2 / 26.8 | 4.6 |
| Nav 2 | 6.1 / 44.2 | 4.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 13 | RWYEXT18 | 0 | maakohde / rakenne |
| 0 | F-16DES | 0 | pelaaja |
| 1 | F-16DES | 0 | liittolainen |
| 2 | MIRAGE | 1 | vihollinen |
| 3 | MIRAGE | 1 | vihollinen |
| 8 | RDRSTL2 | 0 | maakohde / rakenne |
| 4 | 40MMAA | 0 | maakohde / rakenne |
| 5 | 40MMAA | 0 | maakohde / rakenne |
| 6 | 40MMAA | 0 | maakohde / rakenne |
| 7 | 40MMAA | 0 | maakohde / rakenne |
| 9 | HANGB22 | 0 | maakohde / rakenne |
| 12 | HANGB22 | 0 | maakohde / rakenne |
| 10 | DRUMD24 | 0 | maakohde / rakenne |
| 11 | MILC20 | 0 | maakohde / rakenne |
| 14 | STRIBASE | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0xB5, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
