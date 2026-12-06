# MISN-11C – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-11C.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `SANFRAN`
- GAMEFLOW-tehtävänumero: 34
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: ei

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 2
- Viholliskoneita: 1, liittolaiskoneita: 4, kuljetuksia: 0, maakohteita/rakenteita: 10
- PROG-lohkoja: 15, kohtauksia: 3

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -27.4 / -39.6 |
| 2 | 2 | 22.7 / -0.5 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | 22.6 / 1.2 | 6.1 |
| Carrier | -27.4 / -39.6 | 6.1 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 11 | RWYEXT18 | 0 | maakohde / rakenne |
| 10 | STRIBASE | 0 | maakohde / rakenne |
| 1 | CARRIERW | 0 | maakohde / rakenne |
| 9 | F-16DES | 0 | pelaaja |
| 0 | F-16DES | 0 | liittolainen |
| 5 | BOATX | 0 | maakohde / rakenne |
| 6 | BOATX | 0 | maakohde / rakenne |
| 7 | BOATX | 0 | maakohde / rakenne |
| 8 | BOATX | 0 | maakohde / rakenne |
| 2 | DESTROYS | 0 | maakohde / rakenne |
| 3 | DESTROYS | 0 | maakohde / rakenne |
| 4 | DESTROYS | 0 | maakohde / rakenne |
| 12 | F-18 | 0 | liittolainen |
| 13 | F-18 | 0 | liittolainen |
| 14 | F-18 | 1 | vihollinen (herää myöhemmin) |
| 15 | F-18 | 0 | liittolainen (herää myöhemmin) |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0x2F, 0xB6, 0xB8
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
