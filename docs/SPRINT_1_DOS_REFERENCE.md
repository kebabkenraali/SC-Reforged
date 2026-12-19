# Sprintti 1: DOS-referenssin laajennus – tila

Tavoite: poistaa kolme suurinta epävarmuutta (MissionResult, CampaignNode,
NextMission) ja luoda ensimmäinen Savegame Oracle -aineisto.
Hyväksymisperuste: kaikki löydökset perustuvat DOS-ajoon, watchpointiin tai
save-diffiin – eivät oletuksiin.

Tila 2026-12-11: DOS-ajotodisteet odottavat DOSBox-X-istuntoa; kaikki
DOS:sta riippumaton osa on tehty.

## Tehtävät

| Tehtävä | Tila | Tuotos |
|---------|------|--------|
| T1.1 Save-skenaariot määritelty | DONE | `docs/SAVE_MATRIX.md` (S00–S05, metadata, hyväksymisrajat) |
| T1.2 Savejen keräys (≥18) | BLOCKED | `oracle_saves/` – 0/18; vaatii DOS-pelaamista |
| T1.3 Save Diff | PARTIAL | `tmp/save_matrix/save_diff_matrix.csv` – 1 pari (GENSAVE vs TMPSAV), 3 aluetta |
| T2.1 Candidate Finder | PARTIAL | `tmp/save_matrix/campaign_candidates.csv` – 12 ehdokasta |
| T2.2 Candidate Review | BLOCKED | tarvitsee lisää tallennuksia luokitteluun |
| T3.1 PART-taulun paikannus | BLOCKED | `docs/PART_TABLE.md` – avoin, resepti dokumentoitu |
| T3.2 Watchpoint-ajot | BLOCKED | `tmp/save_matrix/part_watchpoints.csv` – otsikot valmiina, 0 riviä |
| T4.1 Transition Matrix | BLOCKED | `tmp/save_matrix/campaign_transition_candidates.csv` – otsikot valmiina |
| T4.2 DOS Snapshot | BLOCKED | vaatii DOS-ajon |
| T5.1 Savegame Oracle -protokolla | DONE | `docs/SAVEGAME_ORACLE_PROTOCOL.md` |
| T5.2 Baseline Manifest | DONE | `oracle_baselines/baseline_manifest.json` (74 tehtävää, seed 12345, HEAD e0dcd01) |

## P0-hyväksymiskriteerit

| # | Kriteeri | Tila |
|---|----------|------|
| A | Vähintään yksi save-kenttä VERIFIED | AVOIN |
| B | MissionResult tai CurrentMission löydetty ja dokumentoitu | AVOIN (0x189 = raha? HYPOTEESI) |
| C | PART-watchpoint osuu todelliseen kirjoitukseen | AVOIN |
| D | Ensimmäinen DOS-pohjainen campaign_snapshot.json | AVOIN |
| E | Kaikki löydökset DOS-ajosta/watchpointista/save-diffistä | NOUDATETAAN |

## Uudet KPI:t (lisätty KPI_ACCEPTANCE-taulukkoon)

- KPI 16 Mission runtime parity – NOT MEASURED
- KPI 17 Campaign transition parity – NOT MEASURED
- KPI 18 Savegame parity (Save Matrix) – NOT MEASURED

## Mitä seuraavaksi tarvitaan

1. DOSBox-X käyntiin (`tmp\dbx\sc-x.conf`, autoexec `SCCD.EXE -g`).
2. Breakpoint-ajo tehtävän latauksen aikana → PART-taulu (T3.1).
3. Tallennusten keräys Save Matrixiin (T1.2) – pelin omista tallennusvalikoista.
