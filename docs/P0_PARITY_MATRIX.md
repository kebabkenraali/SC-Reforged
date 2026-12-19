# P0 Parity Matrix (47 missions x boot/menu/brief/fly/debrief/save)

Date: 2026-12-07

## Rules
- Status: `PASS` (DOS parity proven), `PARTIAL` (works but not parity-proven), `FAIL` (known wrong), `UNKNOWN` (not checked), `N/A`.
- Evidence must be noted (test name, log, screenshot, DOS capture, user acceptance).
- "47 missions" in earlier notes referred to base campaign MLST; actual mission files found: **77** (includes arena/gauntlet/template/add-on/variants). Campaign MLST base count is 47 per project notes.

## Matrix

| Mission | Boot | Menu | Brief | Fly | Debrief | Save | Evidence / Notes |
|---|---|---|---|---|---|---|---|
| MISSIONS/ARENAMIS.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/GAUNTLET.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-10A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-10B.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-10C.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-10D.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-10X.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-11A.IFF | N/A | N/A | UNKNOWN | PARTIAL | UNKNOWN | UNKNOWN | 2026-12-16: flies; script failure traced to AWACS sentry (id=17) classified as enemy (side=1) -> autopilot destroys it -> destroyed slot 7 -> var4=1 -> "Mission failed". Block refs verified 0-based (76 MISN). [KORJATTU 2026-12-16] Allegiance byte is PART+0x2D (camp), AWACS camp=1 -> now friendly (MISSION_PLAYABLE §28). Camp baseline: still failed - the enemy F-18s can shoot the sentry down ("Defend sentry"), which is a legitimate loss, not a classification bug. Not DOS-compared. |
| MISSIONS/MISN-11B.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-11C.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-11X.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-12A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-12B.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-13A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-13B.IFF | N/A | N/A | UNKNOWN | PARTIAL | UNKNOWN | UNKNOWN | Fly: landed at base, td_along 1162 m (seeded cluster 2026-12-16); not DOS-compared. |
| MISSIONS/MISN-14A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-1A.IFF | N/A | N/A | PARTIAL | PARTIAL | PARTIAL | PARTIAL | Automated campaign/autopilot runs seen; not DOS-compared; not user-accepted. 2026-12-16: deterministic fixed-seed re-runs PASS (DET pair, 0 field divergence); a2 aim = SPOT [REVERSED from STRIKE.EXE]; landing touchdown ~1068 m past threshold (SPOT-based, faithful); DOS runtime capture in progress. [2026-12-19 DOS-runtime EVIDENCE7.md] The original MISN-1A was FLOWN in DOSBox 0.74: starts parked on the runway, takes off under script control, autopilot `A`, and the HUD sub-screens open as separate images by key: W weapons, D fuel/damage, C comm/chat, R radar, T target radar, N mission map, G gear, B brakes, Y camera, F1-F4 views, 1-5 MIL throttle, = afterburner, space fires (AIM-9M 2->1). C-130 rendezvous happened (Cargo on COMM, ~20k ft). The flight ended in fuel exhaustion (\"YOU HAVE DIED\"). 3a/3b still OPEN: the NAV line stayed `000 HOME` for 35 min (it was covered by weapon info at the rendezvous). |
| MISSIONS/MISN-1B.IFF | N/A | N/A | UNKNOWN | PARTIAL | UNKNOWN | UNKNOWN | Fly: 3 seeds (11/22/33) all success with identical LAND_REPORT (along 567, td_along 47 m) 2026-12-16; not DOS-compared. |
| MISSIONS/MISN-1C.IFF | N/A | N/A | UNKNOWN | PARTIAL | PARTIAL | UNKNOWN | Landing/approach tests reference 1C; not 1:1 verified. 2026-12-16: autopilot success 3/3 seeds (1234/11/22) after the own-side target filter. Not DOS-compared. |
| MISSIONS/MISN-2A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-3A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-3B.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-3C.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-4A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-4B.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-4C.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-5A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-5B.IFF | N/A | N/A | UNKNOWN | PARTIAL | UNKNOWN | UNKNOWN | 2026-12-16: autopilot success 3/3 seeds after the own-side target filter (was "Mission failed"). Not DOS-compared. |
| MISSIONS/MISN-5BB.IFF | N/A | N/A | UNKNOWN | PARTIAL | UNKNOWN | UNKNOWN | 2026-12-16: autopilot success 3/3 seeds after the own-side target filter (was "Mission failed"). Not DOS-compared. |
| MISSIONS/MISN-5C.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-6A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-6B.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-6C.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-6D.IFF | N/A | N/A | UNKNOWN | PARTIAL | PARTIAL | UNKNOWN | 2026-12-16: deterministic (DET pair PASS); ends failed "Aircraft lost" after an endless chase (A-10 at 7.3 km, lock=false) - chase break-off policy open. |
| MISSIONS/MISN-6X.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-7A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-7B.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-7C.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-7D.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-8A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-8B.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-8C.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-8X.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-9A.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-9AA.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-9B.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-A1.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-A2.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-B1.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-B2.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-B3.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-B4.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-BW.IFF | N/A | N/A | UNKNOWN | PARTIAL | PARTIAL | UNKNOWN | 2026-12-16: flies and debriefs; "Mission failed" confirmed as script behaviour (4 x T-72 destroyed -> ab 21 radio), not a VM bug. |
| MISSIONS/MISN-C1.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-C2.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-C3.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-C4.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-CW.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-CY.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-CZ.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-D1.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-D2.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-DW.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-E1.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-E2.IFF | N/A | N/A | UNKNOWN | PARTIAL | UNKNOWN | UNKNOWN | 2026-12-16: success seeds 11/22; seed 1234 lands at base but 1 enemy stays alive -> no end condition (timeout). Not DOS-compared. |
| MISSIONS/MISN-E3.IFF | N/A | N/A | UNKNOWN | PARTIAL | UNKNOWN | UNKNOWN | 2026-12-16: autopilot success 3/3 seeds after the own-side target filter (was "Mission failed"). Not DOS-compared. |
| MISSIONS/MISN-E4.IFF | N/A | N/A | UNKNOWN | PARTIAL | UNKNOWN | UNKNOWN | Fly: landed at base, td_along 1897 m (seeded cluster 2026-12-16); not DOS-compared. |
| MISSIONS/MISN-F1.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-F2.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-F3.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-F4.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-FX.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-G1.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-G2.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/MISN-G3.IFF | N/A | N/A | UNKNOWN | PARTIAL | UNKNOWN | UNKNOWN | Fly: landed at base, td_along -11 m (on the runway; seeded cluster 2026-12-16); not DOS-compared. |
| MISSIONS/MISN-H1.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |
| MISSIONS/TEMPLATE.IFF | N/A | N/A | UNKNOWN | UNKNOWN | UNKNOWN | UNKNOWN |  |

## Boot/Menu global parity (separate from mission)

| Area | Status | Evidence |
|---|---|---|
| DOS boot chain (SCCD->INSTALL->MENU->OPTTEST->STRIKE) | PARTIAL | Observed in GOG DOSBox 0.74; SCCD RE static dispatch mapped. Port does not run SCCD/INSTALL/OPTTEST EXEs. |
| Port startup | PARTIAL | Godot MainMenu/Campaign flow works; not same as original boot experience. |
| New campaign | PARTIAL | campaign_state_test PASS; no DOS-parity capture. |
| Continue campaign | PARTIAL | save/load tests PASS; no DOS-parity capture. |
| Tactical (-gt equivalent) | PARTIAL | --tactical path exists; menu_tactical_test PASS; no DOS-parity capture. |
| Data-missing/setup (INSTALL equivalent) | UNKNOWN | SetupScreen exists; not parity-checked. |

