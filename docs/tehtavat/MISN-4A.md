# MISN-4A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-4A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `QUEBEC`
- GAMEFLOW-tehtävänumero: 7
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 6, liittolaiskoneita: 5, kuljetuksia: 0, maakohteita/rakenteita: 11
- PROG-lohkoja: 20, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 4 | 0.0 / -6.1 |
| 2 | 3 | -2.4 / 25.0 |
| 3 | 4 | 0.0 / -6.1 |
| 4 | 2 | 37.0 / -21.7 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 37.2 / -22.6 | 9.1 |
| Intercept Zone | -2.4 / 25.0 | 6.1 |
| Nav 1 | 0.0 / -6.1 | 6.1 |
| Restricted | 21.3 / 9.1 | 12.2 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 13 | RWYEXT18 | 0 | maakohde / rakenne |
| 12 | STRIBASE | 0 | maakohde / rakenne |
| 2 | SU27 | 1 | vihollinen |
| 3 | SU27 | 1 | vihollinen |
| 4 | SU27 | 1 | vihollinen (herää myöhemmin) |
| 5 | SU27 | 1 | vihollinen (herää myöhemmin) |
| 6 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 7 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 8 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 9 | SU27 | 0 | liittolainen (herää myöhemmin) |
| 10 | SU27 | 1 | vihollinen (herää myöhemmin) |
| 11 | SU27 | 1 | vihollinen (herää myöhemmin) |
| 1 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 14 | MOBSAMLN | 0 | maakohde / rakenne |
| 15 | MOBSAMLN | 0 | maakohde / rakenne |
| 16 | MOBSAMLN | 0 | maakohde / rakenne |
| 17 | MOBSAMLN | 0 | maakohde / rakenne |
| 18 | 40MMAA | 0 | maakohde / rakenne |
| 19 | 40MMAA | 0 | maakohde / rakenne |
| 20 | 40MMAA | 0 | maakohde / rakenne |
| 21 | 40MMAA | 0 | maakohde / rakenne |
| 22 | RDRSTL2 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
