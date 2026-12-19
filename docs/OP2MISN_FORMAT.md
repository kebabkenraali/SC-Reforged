# OP2MISN / MISN2OP / tallennustiedostot (alkuperäiset)

Lähde: GOG-asennuksen `cloud_saves`-overlay (alkuperäisen pelin kirjoittamat
tiedostot), purettu 2026-12-09. Kaikki arvot ovat IFF-puita (big-endian koot).

## OP2MISN.IFF (OPTTEST -> STRIKE)

`FORM:INVN`:

| Lohko | Koko | Sisältö |
|---|---|---|
| `INFO` | 8 B | tehtävän nimi, esim. `MISN-1a` |
| `WPNS` | 60 B | aseinventaario |
| `FORM:PLYR` > `FORM:WEAP` | 44 B | pelaajan kuorma: `WPNS` (20 B) + `DCOY` (4 B) |
| `NAME` | 2 B | pelaajan sukunimi |
| `SNAM` | 2 B | pelaajan etunimi |
| `CALL` | 3 B | kutsumerkki |
| `TEAM` | 0 B | tiimi |

## MISN2OP.IFF (STRIKE -> OPTTEST)

`FORM:INVN`:

| Lohko | Koko | Sisältö |
|---|---|---|
| `INFO` | 8 B | tehtävän nimi |
| `STAT` | 16 B | lopputilastot |
| `JETS` | 2 B | menetetyt koneet |
| `WPNS` | 60 B | jäljellä olevat aseet |
| `KILL` | 36 B | pudotukset: sisältää nimet (esim. `STERN`, `PLAYER`) |
| `EXIT` | 1 B | lopetuskoodi |
| `DIED` | 0 B | kuolleet |
| `SCOR` | 4 B | pisteet |

## INSTANT.IFF

Ei erillinen formaatti: se on **tavallinen `FORM:MISN`-tehtävätiedosto**
(INFO `arena`, WRLD `FILE ARENA`, AREA/SPOT/CAST/PART/PROG/TEAM,
`FORM:PLAY`-skenet ja `LOAD`). Vastaa siis `MISSIONS/ARENAMIS.IFF`-tehtävää,
jonka OPTTEST lataa "instant"-polulla.

## GENSAVE.TMP / TMPSAV.TMP

- 597 B, alkavat tunnisteella `SCB1.22` (sama tunniste kuin
  `docs/GAMEFLOW_VM.md` kuvaa OPTTESTin tilantallennukselle).
- Kahden GOG-tallennuksen tavuvertailu (2026-12-09):

| Offset | GENSAVE | TMPSAV | Tulkinta |
|---|---|---|---|
| 0x00–0x06 | `SCB1.22` | `SCB1.22` | tunniste |
| 0x07–0x0A | `FF 00 01 0B` | `00 01 FF 14` | [HYPOTEESI] kaksi 16-bittistä kenttää eri järjestyksessä (tila/askel) |
| 0x16F–0x17D | samat | samat | arvot 2C, 10, 24, 2C, 02, 0A |
| 0x181–0x187 | `FF FF FF FF` | `00 01 00 01` | [HYPOTEESI] 16-bittisiä lippuja/osoittimia |
| 0x189–0x18A | `F2 12` (0x12F2) | `16 0D` (0x0D16) | [HYPOTEESI] raha tai pisteet |
| 0x18D–0x18E | `DC 05` (0x05DC) | sama | [HYPOTEESI] luku 1500 |
| 0x19D–0x1C8 | taulukko `01 n` -pareja | sama | [HYPOTEESI] lipputaulukko / vaihetaulukko |
| 0x1C9–0x1F8 | nimi/kutsumerkki-merkkijonoja | samat | [HYPOTEESI] pelaajan nimi ja kutsumerkki (vrt. OP2MISN NAME/SNAM/CALL) |
| 0x244–0x250 | `01`-tavuja | samat | [HYPOTEESI] asetuksia tai lippuja |

- Loput tavuista ovat nollia tässä varhaisen kampanjan tallennuksessa.
- Tarkka kenttärakenne on OPEN: tarvitaan tallennuksia eri kampanjavaiheista
  (esim. paljon rahaa, eri tehtävä) ja vertailu DOS-ajon aikana muuttuviin
  muistialueisiin. Tämä on seuraava reverse engineering -kohde (KPI 14).

## Kokeellinen havainto

Kun `OP2MISN.IFF` asetettiin pelikansioon ja ajettiin
`STRIKE.EXE sc.cfg -v -g`, peli ei lähtenyt lentoon vaan päätyi MENU:hun.
Suora lento vaatii siis yhä SCCD:n käynnistyskontekstin – tai tarkemman
selvityksen siitä, mitä muuta OPTTEST kirjoittaa ennen luovutusta.
