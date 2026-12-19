# MISN-3C – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 2026-12-11. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-3C.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `ANDMAL1`
- GAMEFLOW-tehtävänumero: 6
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 4, liittolaiskoneita: 5, kuljetuksia: 0, maakohteita/rakenteita: 10
- PROG-lohkoja: 17, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -18.3 / -24.4 |
| 2 | 5 | -15.2 / -9.1 |
| 3 | 4 | -6.1 / -30.5 |
| 4 | 2 | -11.1 / -46.8 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -11.0 / -48.5 | 6.1 |
| Nav 1 | -18.3 / -24.4 | 6.1 |
| Nav 2 | -6.1 / -30.5 | 6.1 |
| Nuclear Stockpile | -15.2 / -9.1 | 4.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 0 | STRIBASE | 0 | maakohde / rakenne |
| 1 | RWYEXT18 | 0 | maakohde / rakenne |
| 10 | 40MMAA | 0 | maakohde / rakenne |
| 11 | 40MMAA | 0 | maakohde / rakenne |
| 3 | MIG29 | 0 | liittolainen (herää myöhemmin) |
| 4 | MIG29 | 0 | liittolainen (herää myöhemmin) |
| 9 | F-16DES | 0 | pelaaja |
| 2 | F-16DES | 0 | liittolainen |
| 12 | DOME28 | 0 | maakohde / rakenne |
| 13 | NUC28 | 0 | maakohde / rakenne |
| 14 | NUC28 | 0 | maakohde / rakenne |
| 15 | REFA10 | 0 | liittolainen |
| 16 | REFA10 | 0 | liittolainen |
| 17 | REFE10 | 0 | maakohde / rakenne |
| 18 | REFE10 | 0 | maakohde / rakenne |
| 19 | REFE10 | 0 | maakohde / rakenne |
| 5 | MIG21 | 1 | vihollinen |
| 6 | MIG21 | 1 | vihollinen |
| 7 | MIG21 | 1 | vihollinen (herää myöhemmin) |
| 8 | MIG21 | 1 | vihollinen (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: ei tiedossa
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
