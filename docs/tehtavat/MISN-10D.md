# MISN-10D – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-10D.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `RHODEI`
- GAMEFLOW-tehtävänumero: 31
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 8, liittolaiskoneita: 1, kuljetuksia: 1, maakohteita/rakenteita: 2
- PROG-lohkoja: 13, kohtauksia: 3

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 24.4 / 8.5 |
| 2 | 2 | -39.2 / 43.2 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -39.3 / 44.8 | 6.1 |
| Intercept | 24.4 / 8.5 | 12.2 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 12 | RWYEXT18 | 0 | maakohde / rakenne |
| 11 | STRIBASE | 0 | maakohde / rakenne |
| 3 | F-15 | 1 | vihollinen |
| 4 | F-15 | 1 | vihollinen |
| 5 | F-15 | 1 | vihollinen (herää myöhemmin) |
| 6 | F-15 | 1 | vihollinen (herää myöhemmin) |
| 7 | F-15 | 1 | vihollinen (herää myöhemmin) |
| 8 | F-15 | 1 | vihollinen (herää myöhemmin) |
| 9 | F-15 | 1 | vihollinen |
| 10 | F-15 | 1 | vihollinen |
| 2 | 747 | 1 | kuljetuskone / saatettava (herää myöhemmin) |
| 0 | F-16DES | 0 | pelaaja |
| 1 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0xB2, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
