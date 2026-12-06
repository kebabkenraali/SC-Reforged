# MISN-1A – tehtävämääritys

Automaattinen rakenteellinen tiivistelmä 24.11.2026. Lähde: pelaajan oman
asennuksen `MISSIONS/MISN-1A.IFF`. Ei alkuperäistä vuoropuhelua.

## Perustiedot

- Tyyppi: peruskampanja
- Maastoalue: `MAURITAN`
- GAMEFLOW-tehtävänumero: 0
- Latautuu ja jäsentyy: kyllä (`all_missions_test failures=0`)
- Lennetty alusta loppuun autopilotilla: 5/5 17.11. + 1/1 24.11.

## Tavoite ja osat (rakenteellinen)

- Reittipisteitä: 4
- Viholliskoneita: 3, liittolaiskoneita: 1, kuljetuksia: 1, maakohteita/rakenteita: 3
- PROG-lohkoja: 15, kohtauksia: 6

## Reitti ja alueet

| # | SPOT | Sijainti (km, itä / pohjoinen) |
|---:|---:|---|
| 1 | 3 | -13.7 / 13.7 |
| 2 | 7 | -2.0 / -30.1 |
| 3 | 8 | -38.7 / -16.8 |
| 4 | 2 | -21.5 / 38.8 |

| Alue | Sijainti (km) | Säde (km) |
|---|---|---|
| Strike Base | -21.3 / 39.6 | 6.1 |
| .Restricted Airspace | -12.2 / -17.4 | 15.2 |
| Cargo Destination | 0.0 / -29.6 | 1.5 |
| Nouakchott | -38.7 / -16.8 | 7.6 |
| Rendezvous | -13.7 / 13.7 | 7.6 |

## Osat ja roolit

| id | Malli | Puoli | Rooli |
|---:|---|---:|---|
| 0 | F-16des | 0 | pelaaja |
| 1 | F-16des | 0 | liittolainen |
| 8 | C130des | 1 | kuljetuskone / saatettava (herää myöhemmin) |
| 2 | STRIBASE | 0 | maakohde / rakenne |
| 5 | MIG21 | 1 | vihollinen |
| 6 | MIG21 | 1 | vihollinen |
| 7 | MIG21 | 1 | vihollinen |
| 3 | RWYEXT18 | 0 | maakohde / rakenne |
| 4 | RWYEXT18 | 0 | maakohde / rakenne |

## Tapahtumaketju, onnistuminen ja riskit

- Lopetuskoodit PROGissa: ei näy suoraan
- Avoimet/osittain avoimet opkoodit: 0xB5, 0xB6, 0xB8, 0xB9, 0x97 (dokumenttiristiriita)
- Testiriski: tarkista kohtausten aktivointi ja osien herätys, jos tehtävässä on useita lepääviä osia tai maakohteita.
