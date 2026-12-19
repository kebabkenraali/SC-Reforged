# Save Matrix – keräyssuunnitelma (SCB1.22)

Tarkoitus: kerätä kontrolloituja DOS-tallennuksia, jotta SCB1.22-kenttien
semantiikka voidaan päätellä ilman EXE:n täyttä disassemblointia.
Status: **SUUNNITELMA – keräys odottaa DOS-ajoja** (vain 2 tallennusta olemassa).

## Keräysperiaatteet

- Sama versio koko sarjassa (CD tai GOG, ei sekoiteta).
- Sama pilotti, kutsumerkki ja vaikeustaso.
- **Yksi muuttuja kerrallaan.**
- Jokaisesta tapauksesta vähintään 3 toistoa.
- Säilytetään sekä tallennus että metadata.

## Skenaariot

| ID | Tila | Alkutila → toimenpide | Odotettu ero |
|----|------|----------------------|--------------|
| S00 | Fresh campaign | Uusi ura → heti tallennus | Baseline kaikelle |
| S01 | MISN-1A start | S00 → tehtävä 1A avattu | CurrentMission |
| S02 | MISN-1A success | S01 → 1A suoritettu | MissionResult, rahat, kalusto |
| S03 | MISN-1A fail | S01 → 1A epäonnistunut | MissionResult, maine |
| S04 | Campaign advanced | S02 → seuraava tehtävä avattu | CampaignNode, NextMission |
| S05 | Alternate aircraft/loadout | S01 → eri kone/lastoutti | Kalustokentät |

## Metadata per tallennus

```
save_id:      S00..S05 (+ toisto _1.._3)
version:      SCB1.22 (597 B)
source:       CD | GOG
mission:      MISN-XX
campaign_state: ...
pilot_name:   ...
callsign:     ...
difficulty:   ...
date:         ...
notes:        ...
known_difference: vain tämä yksi muuttuja
```

## Hakemistorakenne

```
oracle_saves/          (ei commitata)
  S00_fresh_campaign/
    metadata.yaml
    save_1.bin  save_2.bin  save_3.bin
  S01_mission_start/
  S02_mission_success/
  S03_mission_fail/
  S04_campaign_advanced/
  S05_alternate_loadout/
```

Generoidut raportit (`tmp/save_matrix/`, ei commitata):

```
save_diff_matrix.csv            pair,offset_start,offset_end,size,old,new,u16,u32
campaign_candidates.csv         offset,count,values
part_watchpoints.csv            DOS-watchpoint (odottaa)
campaign_transition_candidates.csv  mission,result,next (odottaa)
```

## Nykytila (2026-12-11)

| Artefakti | Tila |
|-----------|------|
| save_diff_matrix.csv | 1 pari (GENSAVE vs TMPSAV), 3 aluetta |
| campaign_candidates.csv | 12 ehdokasoffsetia (2 tallennuksesta) |
| part_watchpoints.csv | 0 riviä – odottaa PART-taulun paikannusta |
| campaign_transition_candidates.csv | 0 riviä – odottaa DOS-snapshotia |
| oracle_saves/ | 0 tallennusta 18:sta |

Vahvin tähänastinen ehdokas: **offset 0x189** (LE u16): GENSAVE `12 F2`
= 4850 ja TMPSAV `0D 16` = 3350 – osuu tunnettuihin lukuihin (kampanjan
alkuraha 4850, overhead 1500; ero tasan 1500). Status: HYPOTEESI, kunnes
kolmas tallennus vahvistaa.
