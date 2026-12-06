# MISN-4C – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-4C.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `QUEBEC`
- GAMEFLOW-tehtävänumero: 9
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 3
- Viholliskoneita: 6, liittolaiskoneita: 1, kuljetuksia: 4, maakohteita/rakenteita: 2
- PROG-lohkoja: 15, kohtauksia: 5

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | 20.4 / -6.4 |
| 2 | 7 | 6.7 / 7.9 |
| 3 | 2 | 37.0 / -21.7 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 37.2 / -22.6 | 9.1 |
| Nav 1 | 20.4 / -6.4 | 6.1 |
| Air Interdiction | 6.7 / 7.9 | 6.1 |
| . | 20.4 / -6.4 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 13 | RWYEXT18 | 0 | maakohde / rakenne |
| 12 | STRIBASE | 0 | maakohde / rakenne |
| 1 | C130GRN | 1 | kuljetuskone / saatettava |
| 2 | C130GRN | 1 | kuljetuskone / saatettava |
| 3 | C130GRN | 1 | kuljetuskone / saatettava |
| 5 | SU27 | 1 | vihollinen |
| 6 | SU27 | 1 | vihollinen |
| 7 | SU27 | 1 | vihollinen |
| 8 | SU27 | 1 | vihollinen |
| 9 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 10 | MIG29GRA | 1 | vihollinen (herää myöhemmin) |
| 11 | LEARJET | 1 | kuljetuskone / saatettava |
| 4 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x24, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
