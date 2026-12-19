# Savegame Oracle -protokolla

Kuinka SCB1.22-tallennukset (597 B, tunniste `SCB1.22`) muutetaan
todennetuiksi kentiksi. Täydentää: `docs/SAVE_MATRIX.md`,
`docs/ORACLE_TESTING_PROTOCOL.md`.

## Oracle-asetelma

| Oraakkeli | Lähde | Rooli |
|-----------|-------|-------|
| A | GOG DOSBox 0.74 – pelaajan tekemät tallennukset | Kultainen referenssi |
| B | DOSBox-X + debugger – PART-taulu ja kenttäkirjoitukset | Instrumentointi |
| C | Godot-portin tallennus (`user://settings.cfg`, kampanjasave) | Vertailtava |

Sääntö: sama kuin muualla – ilman DOS-referenssiä tila on enintään PARTIAL.

## Neljä vaihetta

### 1. Capture
- Kerää skenaariot S00–S05 (3 toistoa kustakin) DOS-pelistä.
- Jokainen tallennus: `save_N.bin` + `metadata.yaml` (yksi muuttuja kerrallaan).
- Säilytä `oracle_saves/`-hakemistossa; ei koskaan alkuperäistä pelidataa repoon.

### 2. Diff
```
python tools/save_diff.py A.bin B.bin --csv pair.csv
```
- Muutosalueet offset/size/old/new + u16/u32-tulkinnat.
- Yhdistä kaikkien parien tulokset `save_diff_matrix.csv`:hen.

### 3. Candidate
```
python tools/save_candidate_finder.py S00 S01 S02 S03 S04 S05 --out campaign_candidates.csv
```
- Offsetit, jotka muuttuvat useassa siirtymässä, ovat vahvoja kenttäehdokkaita.
- Luokitus: OBSERVED → HYPOTHESIS → VERIFIED → (DISPROVEN).
- VERIFIED vaatii: kenttä muuttuu juuri tunnetusta syystä juuri odotetusti
  vähintään kahdessa riippumattomassa skenaariossa.

### 4. Watchpoint (DOS)
```
EXEC BPLM <linear address> W
```
- Kirjaa: vanha arvo, uusi arvo, EIP, kutsuja, skenaario.
- Tavoitekentät: MissionResult, CampaignNode, NextMission.
- Tulos `part_watchpoints.csv`:hen.

## Hyväksymisportit

| Portti | Ehto |
|--------|------|
| Captured | ≥ 18 tallennusta (6 skenaariota × 3) |
| Diffed | Jokaisesta skenaariosta muuttuneet offsetit |
| Candidate | ≥ 1 MissionResult- ja 1 CurrentMission-kandidaatti |
| Verified | ≥ 1 kenttä VERIFIED-tilassa |
| Oracle | Yksi kenttä todennettu DOS-ajosta, ei oletuksista |

## Raportointi johtoryhmälle

```
Save Matrix ......... COMPLETE | IN PROGRESS (<n>/18)
MissionResult ....... VERIFIED | HYPOTHESIS | UNKNOWN
CurrentMission ...... VERIFIED | HYPOTHESIS | UNKNOWN
CampaignNode ........ VERIFIED | HYPOTHESIS | UNKNOWN
PART writer ......... IDENTIFIED | UNKNOWN
Campaign snapshot ... GENERATED | PENDING
```

## Reunaehdot

- Tallennukset ovat käyttäjän oman pelin dataa – ei versioida repossa.
- Watchpoint-ajot vaativat DOSBox-X:n, jossa on debuggerituki ja peli käynnissä.
- Kenttien nimet eivät ole oletuksia: jokainen kenttä saa nimensä vasta
  todisteesta (diff + watchpoint), ei nimiehdotuksesta.
