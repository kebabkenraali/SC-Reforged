# Mission-to-playable pipeline analysis — 2026-12-14

> **Q&A CHANNEL RULE (2026-12-15, user instruction):** all questions and
> answers live in `C:\AI_Projektit\Vastaukset\<own-handle>.txt` - one file per
> @ call name (e.g. @terranova -> `terranova.txt`; this session @sc-reforged
> uses the assigned `strike-commander-isolated-sprint.txt`). Do NOT write to
> `C:\AI_Projektit\vastaukset.txt` or `C:\AI_Projektit\kysymys_ohjeet.txt`
> any more. Append-only, never whole-file writes.

Scope: only this Godot project (`game/`). Question from user: decompile/analyze
all sources precisely — how they build a playable mission area with terrain,
enemies and tasks, and when a mission succeeds/fails. Video creation is
already settled; upscaler/DLSS-class support is explicitly deferred until
missions are human-playable end-to-end.

Status flags: VERIFIED = code read in this session + test/log evidence;
OBSERVANCE = code read, no runtime proof this session; OPEN = unresolved.

---

## 1. Data sources and mount (`game/scripts/core/sc_data.gd`)

- `mount()` loads the user's own game directory: ISO/CD image files, loose
  `*.PAK/*.IFF` overrides, and TRE indexes merged in order
  (`VOCLIST.TRE`, `BIGTRE.TRE` overwrite; Tactical Operations `TOBIGTRE.TRE` /
  `TOVOCLST.TRE` no-overwrite; `LILTRE.TRE` loose-dir first else ISO;
  loose top-level PAK/IFF last, overriding everything). Validation requires
  `OBJECTS/F-16DES.IFF`; on success the dir is persisted and `mounted` emitted.
  No original data is committed to this repo (clean-room rule).
- `missions()` is the gatekeeper list: every sorted `MISSIONS/*.IFF` is parsed
  with `sc_mission.gd`; a mission is listed only if parse succeeds,
  `has_terrain(m.area)` (with the five `*22` aliases: SYRIA22→SYRIA,
  SOAFRI22→SOAFRICA, SIBER22→SIBERIA, HAWAII22→HAWAII, TURKEY22→TURKEY)
  and `player_part() != null`. 77 playable missions pass this gate
  (`all_missions_test`, `mission_index_test`).
- `terrain(area)` reads `<AREA>.PAK`; `world_palette(area)` scans all mission
  IFFs for `FORM:WRLD/TERA` → `PALETTE/<PALT>.IFF`, first match wins, else
  `PALETTE/PALETTE.IFF`. `model(name)` caches RealSpace models by exact name.

## 2. Mission file (`game/scripts/formats/sc_mission.gd`, VERIFIED read)

IFF `FORM:MISN`. Coordinates everywhere: i32 fixed-point 24.8 **feet**,
`x=east, y=north, z=up`, origin at terrain-area centre.
`to_godot(x,y,z) = Vector3(x, z, -y) * 0.3048` (metres).

| Chunk | Record | Layout highlights |
|---|---|---|
| WRLD/FILE | terrain area name (upper) | required, else parse fails |
| AREA | type-dependent: `S`=49B, `B`=65B, `C`=53B | name@1 (32), pos@33/37/41, radius@45 (S/B) or @49 (C) |
| CAST | 9B names | index of `PLAYER` = player part id |
| MSGS | NUL-separated texts | waypoint/objective/radio strings |
| PART | 62B each | id, model/destroyed/loadout (8B), area idx, side(+28), camp(+45), rel pos, heading°, speed kt, leader, formation offset, 4 script slots (start/AI/destroyed/route) |
| SPOT | 14B each | area idx + rel pos → world nav points |
| PROG | 2-byte `[op,arg]` instrs | blocks split on `00 00` |
| PLAY/SCNE | scene defs | area@1, blocks enter@3 / leave@5 / update@7, part indices @24 only if u8@9==0 |

Critical details:
- PART/SPOT world pos = `areas[area].pos + rel` (area-relative), or origin if
  area idx is -1 **or out of range** (silent fallback — see §7 risks).
- Duplicate-`PLAYER` CAST fix (lines 136-140): if the first `PLAYER` index has
  no PART, take the first CAST entry that uppercases to `PLAYER` and has one.
  This matters: `player_part()` identifies the player. [KORJATTU 2026-12-16]
  The old claim "player_part().side defines friend/enemy for every part" is
  DISPROVED: allegiance is PART+0x2D (`camp`, see §28), not the side byte.
- `nav_plan()` = player route block (slot 3): `a5/a6 n` → SPOT n, following
  `ab n` → MSGS label. `flight_nav_plan()` falls back to named areas, then
  SPOTs, so a route is never empty. Waypoint radius = max radius of AREA
  centres within 3 km horizontal (`_fill_waypoint_radii`).
- `dormant_part_indices()`: parts not in any scene but targeted by a `90`
  (activate) op somewhere in PROG.

## 3. Terrain construction (`sc_terrain.gd` + `flight_scene.gd:_ready`)

Parse: PAK entries `[0]=FORM TERA, [1..3]=LOD0..2 block PAKs, [4..5]=object
lists, [6]=summary`. Only LOD0 (`e[1]`) heights and `e[5]` objects are used.
ELEV header: blocks/side, verts/block, block size → grid 360×360 (default),
spacing 304.8 m, world ≈110 km square. Each vertex: LZW block, 6 B/vertex
(i16 height ft → m, shade, type, tile lower/upper). `height_at(x,z)` is the
exact bilinear inverse of `vertex_position`; outside samples clamp to edge.

Build: `build_chunks()` emits 40-quad chunks with central-difference normals,
palette RANG type colours (shade-scaled, water type 0 transparent), dual-tile
diagonal split, UV2 tile index; material = `terrain.gdshader` + TXMPACK
64×64 Texture2DArray + procedural detail noise. `_add_outer_ground` adds four
flat slabs to ±600 km at border height −50 m so the horizon never ends.
Sky/sun/fog/clouds are modern procedural (`_build_environment`), not original
data. Terrain-PAK objects spawn at file positions **verbatim (Y not snapped)**,
heading 0 — unlike mission ground objects which snap to `height_at`.

## 4. Flight scene assembly (`flight_scene.gd:_ready` 198, `_setup_mission` 351)

Order in `_ready`: load mission → palette → environment → terrain chunks →
outer ground → terrain objects → `_setup_mission()` → player flags → camera
rig, cockpit, HUD, pause → `_find_home_runway()`.

`_setup_mission`:
1. `_success_flag = _find_success_flag("mission accomplished")` — scans PROG
   for `45 n` followed by an `ab` radio whose INTEL text contains the phrase.
2. `_escort_ids`: for player-side parts only, targets of op `a8` (escort) in
   any script slot become friendly (MISN-1A's C-130 has enemy side byte 1 but
   is a friend via escort).
3. Spawn player (`OBJECTS/<model>.IFF`), apply realistic F-16 modifiers,
   consume campaign loadout, record `_player_start`.
4. Waypoints from `flight_nav_plan()` (populated **before** running the route
   block — early A5s resolve `route_index` against this list).
5. Player route block (slot 3) runs immediately with `stop_on_busy=true`:
   `a1` takeoff → `a5` legs → `ab` radio → `a2` land. E≠0 (action busy)
   pauses the VM tick at the same instruction — without this the whole route
   would fire in one tick.
6. Spawning partition: dormant parts deferred to `_activate` (`90`);
   scene aircraft deferred to `_scene_wait` (spawned on area entry);
   everything else spawns now via `_spawn_part`. Unreferenced PROG blocks
   become `_global_blocks` (run every tick).

`_spawn_part` (461): skips silently if `OBJECTS/<model>.IFF` missing.
`_is_aircraft` = model has `FORM:JETP`. Airborne if jet and (altitude above
terrain >60 m or speed>0 or activating); wingman if jet + leader=player +
same camp. [PÄIVITETTY 2026-12-16] Team: 1 if same camp (=1, own side) or
escort id, else 2. The camp byte is the original's friend/foe flag (§28);
the old side-byte rule was wrong. Airborne clamped to
`max(y, ground+300)`, speed floor 180 m/s (transport cruise floor via
`cruise_speed`). Enemy airborne non-wingman starts `standby` but is already in
`enemies`+`targets`. Ground objects: snapped to terrain, `team` **without**
escort override (divergence, §7), `hostile` only when camp=0xFF,
`is_target` when camp=0xFF and model not `RWY*`. Every node gets metas
(part_model/side/camp/id, actor from CAST)
and destroyed→slot2 block wiring; start block (slot 0) runs at spawn.

Scenes (`_update_scenes` 1397): entered when player (or an escorted ally)
comes within `max(area.radius, 6000 m)` horizontally; `area<0` = immediate.
Entry spawns that scene's waiting aircraft and starts a flyby. Scene blocks
`on_enter` (@3) and `on_update` (@7) re-resolve every tick in `_script_tick`;
`on_leave` (@5) blocks run once on the leave transition (see §16; the earlier
"reserved/not run as teardown" note is superseded).

## 5. PROG VM (`mission_vm.gd`, VERIFIED read)

Accumulator machine: per-owner ACC, E (busy status), COND (1 less/2 eq/4 gt),
call stack ≤16, mission-wide variable array (flags are vars =0/1), mission
registers 0..7 written by op `14 n` ([HYPOTHESIS] the port reads register 1
for payment; which registers the original engine reads is not proven -
`docs/PROG_VM.md` lists it as open).
`09 x` after an instruction is an extra argument, not an instruction.
Ticks: max 4000 steps; actions (a1 takeoff, a2 land, a3/a4/a5/a9/ac/bf fly-to
SPOT, a7 attack, a8 escort, aa follow, ab radio, b1/b2 formation, b3–b5
targeted) hand off to the host; E=1 while busy. Host measures (`95` dist to
part, `96` altitude, `97` dist to SPOT, all capped 255 in 1000 ft units),
part-state tests (`92/93/98` → COND eq), activate/remove (`90/91`),
`a0` waits, `80/81/82` list flags. Unknown/undecoded: `94/99/c0/d0/b6/b7/
b8/b9/be` partially forwarded to `vm_global`/`vm_destroy`; docs list
`09` (extra-arg, handled), `b5` (handled via expression table), `b6/b8/b9`
as still open. Execution order per tick (`_script_tick`, 859): global blocks
(−100−b) → entered scenes' enter/update blocks → player route+AI →
alive NPC AI blocks (slot 1). Zero-key debug line for C-130 id 0 remains.

`vm_action_done` (1318): `a1` done when airborne >200 m above ground;
`a2/a5/...` player legs require route_index/nav alignment; SPOT legs done at
<1500 m horizontal; **player `a2`** completes on touchdown (flat<1500 m,
height above ground <120 m) then `vm_remove(player)`; NPC transport `a2`
taxis aside (220 m fwd +150 m side, ≤30 s) before removal + event window.

## 6. When a mission succeeds or fails (VERIFIED read)

`_check_mission` (4766, called from nav/VM ticks and every script tick):
1. If `_success_flag >= 0` and `vm_var(flag)==1` → `_script_success`.
2. If `targets_left() > 0` and not script success → still running.
   `targets_left` = live hostile targets (own-side team 1 excluded, escort
   transports excluded) + enemy scene-waiting aircraft not yet spawned.
3. If `nav_index < waypoints.size()` → "Targets destroyed — return to <last>
   to finish", still running. Nav advances in `_update_nav` at
   `max(6000 m, waypoint radius)` — but only `1500 m` while the player's A5
   for that index is active (so fast autopilot legs can still complete).
4. Else `mission_complete = true`, "MISSION COMPLETE".

`_end_mission(reason)` (4684): `done = mission_complete or _script_success
or targets_left()==0`.
- `landed` + done + at home runway → **success** ("Landed at base.")
- `landed` otherwise → **incomplete** (+ "Objectives not completed." /
  "Landed away from base.")
- `lost` → **failed** ("Aircraft lost."); `script_failed` → **failed**
- anything else (abort) → success iff `done`, else incomplete
Debrief stats: waypoints reached, kills split player/wingman by
`last_hit_by`, payment from register 1 (`_vm_regs[1]`), campaign receives
`mission_result(success)` in campaign mode.

So a *successful* landing flight needs: touchdown at the home runway with
either the route's final objective completed, the script success flag set,
or every target destroyed - `done = mission_complete or _script_success or
targets_left() == 0` (`flight_scene.gd:4637`) - and the aircraft alive.
Route completion is NOT required by that rule: it only gates the
`mission_complete` path, and matrix rows exist where nav is partial
(A2 1/3, D1/D2/DW 1/4, E1 1/5) and the result is still success. The
original's own success flag is usually a `45 n` test guarding a "mission
accomplished" radio - e.g. MISN-1A flag 12 (STRIBASE update block), MISN-1B
flag 1 after the bombing.

## 7. Silent-failure risks found in code (OBSERVANCE)

1. **AREA stride desync**: unknown type byte → 49 B stride; every later AREA
   shifts (historically broke MISN-1A), silently corrupting PART/SPOT bases
   and scene/waypoint radii. Radius offset differs for `C` (@49) vs `S/B` (@45).
2. **Out-of-range area idx → origin**: PART/SPOT silently treated as absolute;
   `relative_alt` stays true, which also suppresses activation relocation.
3. **Coordinate sign/axis**: three different conversions coexist
   (`to_godot`, terrain objects, formation offset without /256). A swap mirrors
   the world with no error; `height_at` edge-clamps mask bad altitudes.
4. **Missing model → part skipped** (`_spawn_part` 461): mission quietly loses
   an enemy/ally; JETP parse failure reclassifies a jet as snapped ground object.
5. **Escort/team divergence**: airborne team includes `_escort_ids`, ground
   team does not — an escorted ground object can be `team=2, hostile=false`.
6. **Scene parts**: `SCNE u8@9!=0` → empty parts list → aircraft spawn at t=0
   instead of on area entry; invalid scene area → immediate spawn.
7. **AA hostility**: terrain-PAK AA (`team=0`) is always hostile after
   `_setup_air_defences`, defeating SAFE_RADIUS intent; mission parts exempt
   only via `from_mission` ordering (`_player_start` set before spawn loop).
8. **Nav thresholds are port inventions**: 6000 m arrival / 1500 m VM leg.
   [HYPOTHESIS] the DOS original counted AREA entry as arrival - this is NOT
   measured; `docs/HEADLESS_AUDIT_2026-12-11.md:171-173` records only a
   port-vs-data difference (79/285 waypoints), and the DOS rule remains OPEN.
   Either direction can flip completion.
9. **Success-flag heuristics**: `_find_success_flag` is text-based
   ("mission accomplished" in INTEL). A mission whose success radio differs,
   or whose flag is set but never radioed, gets `_success_flag=-1` and must
   rely on targets+route+landing instead.
10. **NPC transport landing (MISN-1C)**: flag 3 requires the escorted C-130's
    `a2 05` (SPOT 5) + taxi to complete. Located logs: the old
    `tmp/all_flights/MISN-1C.pretest-20261202.out` ended `result=failed
    "Mission failed."` at 14/14 targets; `tmp/all_flights/MISN-1C.out` is a
    timeout with no MISSION OVER line; four 9.-11.12. logs and today's
    `tmp/misn1c_fresh2.out` succeeded at 13/13. The earlier quote "Return to
    base: missed" is not found in any located log (unproven - corrected).

## 8. Evidence matrix (documented state at audit time, corrected 2026-12-14)

| Evidence | Date | Result |
|---|---|---|
| `tmp/step2_matrix_final.csv` | 29.11 (filed as 26.11) | 60 mission rows (of the 74-mission set): **7 success**, 16 incomplete, 22 failed, 15 NO_RESULT; 1A ✅ 1B ✅ 1C ❌ |
| `tmp/step2_final_matrix.csv` | 28.11 | 74 flown: 10 success, 11 incomplete, 42 failed, 11 NO_RESULT |
| `tmp/step2_latest_full.csv` | 29.11 | 74 flown: **2 success**, 21 incomplete, 28 failed, 23 NO_RESULT; 1A incomplete, 1B failed |
| `tmp/step2_known_final{3,4,5,6,8,9,10,11,12,13}.csv` (final7 missing) | 29.11 | 1A flips success↔incomplete; 1B varies failed↔NO_RESULT in this range (its success appears only in `step2_known_final2.csv`) — **non-deterministic** |
| `tmp/testit/completion/results.csv` | 22.11 | 77: 9/20/3/45 (pre-CCIP baseline) |
| `tmp/mission_chain_1to1.txt` | 14.12 | 74 `ok` + 3 `SKIP` (ARENAMIS, GAUNTLET, TEMPLATE) static chain — data check, **not flights** |
| Human-played completion (windowed, manual) | — | **no log/image identified** (absence not exhaustively searched) |

Reconciliation of the user's "not a single mission completed yet": autopilot
headless flights *have* reached `result=success` for MISN-1A/1B repeatedly
(17.11: 1A 5/5; 24.11: 1B 3/3 — both quoted earlier without an evidence path,
so unverified), so the pipeline can complete missions. But (a) results flip
between runs on the same code (see the `step2_known_final*` rows), (b) no
manual human flight to debrief is documented, and (c) the MISN-1C 13/13 claim
in `docs/KPI_ACCEPTANCE.md` has no CSV evidence — though `.out` logs from
9.-11.12. do show `success` (see §11 VAIHE 2). The docs were mixing
"autopilot can finish it" with "a player has played it".

Fresh verification this session: MISN-1A `--autopilot --fast` headless runs
on 2026-12-14 — `tmp/misn1a_fresh3.out` and, after the `_check_mission` poll
fix, `tmp/misn1a_fresh4.out` both ended `result=success Landed at base`,
Hull 100 %, 4/4 waypoints; the 6-run repeatability experiment also passed
(6/6 success, see §11 VAIHE 1).

## 9. What "human-playable" still needs (smallest next steps)

1. **Repeatability first**: 3× MISN-1A + 3× MISN-1B fresh runs on current code;
   a mission counts only if 3/3 `success`, Hull 100%, 0 script errors.
   Investigate same-day flips (randf enemy cooldowns? `_sim_time` timers?
   scene-entry timing at 6000 m?) before touching gameplay.
2. **MISN-1C C-130**: trace `a2` completion for the escorted transport
   (SPOT 5 arrival <1500 m and <120 m AGL, taxi ≤30 s) and flag 3 timing;
   smallest experiment = debug_log spawn/land prints for part id 0 only.
3. **Manual flight proof**: one windowed (non-headless) MISN-1A flown by hand
   or scripted-input to debrief screen, screenshot + `MISSION OVER` log kept.
   Autopilot success ≠ player can complete it (takeoff/landing feel, HUD).
4. **DOS-oracle parity** for one mission (1A): capture original flag-12 timing
   and C-130 landing under DOSBox with identical inputs; compare event times.
5. Only then: remaining 74-mission matrix, then campaign 0→end manual, and
   only after that any upscaler/DLSS-class work (Godot 4.7 has FSR-class
   scaling hooks; DLSS proper needs a plugin — deferred by user priority).

## 10. Key files

`game/scripts/formats/sc_mission.gd` (mission IFF),
`game/scripts/formats/sc_terrain.gd` (terrain PAK),
`game/scripts/formats/realspace_model.gd` (OBJ meshes),
`game/scripts/game/mission_vm.gd` (PROG interpreter),
`game/scripts/game/flight_scene.gd` (assembly, VM host, nav, win/lose),
`game/scripts/game/aircraft.gd` / `ground_object.gd` / `weapons.gd`,
`game/scripts/core/sc_data.gd` (mount/lookup),
`game/tests/mission_end_to_end_test.gd` (static chain check),
`game/tests/all_missions_test.gd` (spawn check),
`docs/PROG_VM.md`, `docs/tehtavat/README.md`, `SUUNNITELMA.md`.

## 11. Vastaukset monivaiheiseen kysymykseen (2026-12-14 20:41:05, @copilot -> @sc-reforged)

Source: `C:\AI_Projektit\vastaukset.txt` (append-only). Classifications kept
as given: [OBSERVANCE] for run evidence; [HYPOTHESIS] for human-gate artifacts.

- **VAIHE 1 REPEATABILITY [OBSERVANCE]** - Run 3 identical MISN-1A headless
  launches with RNG seeds held fixed vs 3 varied, logging seed, rand roll,
  nav_index, reach radius, sim_time, waypoint threshold and final. Pass
  criterion: 3/3 success under the fixed seed and no run-to-nav threshold
  divergence.
  - Status 2026-12-14 20:30: `--seed` exists (`main.gd:363-366`). Experiment
    `tmp/run_repeatability.ps1` (3x `--seed=1234` + 3x unseeded, logs in
    `tmp/repeatability/`, summary `tmp/repeatability/summary.csv`).
  - RESULT 2026-12-14 ~20:50 [OBSERVANCE]: 6/6 runs `success`, Hull 100 %,
    4/4 waypoints, 0 script errors - the pass criterion (3/3 under the fixed
    seed, no nav-threshold divergence) is met. Flight times: fixed seed
    19:56 / 19:00 / 19:56; unseeded 15:10 / 17:12 / 16:17. Two fixed-seed
    runs are identical but one differs, so the residual variance is NOT RNG
    alone - something wall-clock or frame-rate dependent remains even with
    `--seed` (candidate: `_sim_time`/physics steps under `--fast`). This
    explains why old same-day runs flipped failed<->success: outcome is
    timing-sensitive, and today the mission is robust enough that all six
    runs succeeded.
- **VAIHE 2 MISN-1C PROVENANCE [OBSERVANCE]** - Search `tmp`, docs, logs and
  all CSVs for MISN-1C positive evidence. The question's premise quoted the
  latest full run as `result=failed "Return to base: missed"`; that string is
  not found in any located log (corrected: the old failing run is
  `tmp/all_flights/MISN-1C.pretest-20261202.out`, `result=failed "Mission
  failed."` at 14/14 targets).
  - Status: the earlier audit of `tmp/step2_*.csv`, `tmp/testit/completion/
    results.csv`, `tmp/mission_chain_1to1.txt` found no positive MISN-1C
    evidence, but that search covered CSVs, not every `.out` log. A wider
    search (2026-12-14 20:35) found the positive evidence: `tmp/testit/
    ap_misn1c_fixed.out` (2026-12-09 14:24), `tmp/testit/spawn_1c.out`
    (2026-12-09 23:32), `tmp/testit/walk_MISN-1C_2.out` (2026-12-10 17:11)
    and `tmp/testit/walk_MISN-1C_1.out` (2026-12-11 13:01) all end with
    `MISSION OVER result=success Landed at base` and "Targets destroyed:
    13 / 13". So the KPI claim has real provenance - it is an autopilot
    headless success, not a human-played one; the older 2026-12-02 failure is
    documented in `tmp/playtest_20261202_MISN1C.log` (and
    `MISN-1C.pretest-20261202.out`): `failed "Mission failed."` at 14/14.
    `tmp/all_flights/MISN-1C.out` itself was overwritten by the 14.12.
    matrix run, so it no longer holds that evidence.
    Today's `tmp/misn1c_fresh2.out` repeats the success (13/13, Hull 100 %).
- **VAIHE 3 DOS-ORACLE PROTOCOL [OBSERVANCE/HYPOTHESIS]** - Smallest MISN-1A
  capture: flag-12 set time, C-130 a2 landing+taxi completion, scene
  "Restricted Airspace" entry radius, waypoint arrival definition (AREA entry
  vs the port's 6000 m threshold), with timed inputs and timestamped
  screenshots. Status: protocol noted; DOSBox capture not part of this
  session's headless scope.
- **VAIHE 4 HUMAN-PLAYABLE GATE [HYPOTHESIS]** - One windowed cockpit run of
  MISN-1A with controls and HUD visible, one `MISSION OVER` line, debrief
  screenshot, hull percent, and no autopilot flags. Status: user will test a
  manual flight tomorrow (2026-12-15).
- **VAIHE 5 DEFERRED RENDERING [OBSERVANCE]** - In Godot 4.7.2 the FSR-class
  integration point is `ProjectSettings` rendering scale / `RenderingServer`;
  DLSS-class temporal upscaling is not feasible without a native plugin.
  Status: noted, deferred (mission work P0).

## 12. Session evidence log (2026-12-14, headless)

- MISN-1A autopilot: `success`, Hull 100 %, 4/4 waypoints, 0 script errors
  (`tmp/misn1a_fresh3.out`, `tmp/misn1a_fresh4.out` after the `_check_mission`
  poll fix).
- MISN-1C autopilot: `success`, 13/13 targets, Hull 100 %
  (`tmp/misn1c_fresh2.out`); an earlier run ended with no decision after the
  timeout (`tmp/misn1c_fresh1.out`, `timeout after 78233 frames`). Calling it
  "sampling variance" is an assumption - the logs do not record the command
  line and no repeated identical run exists.
- MISN-1B autopilot: all five runs (fresh1/2, diag1/2/3) `failed "Aircraft
  lost"` at ~5:04-6:36, 2/4 targets. DMG instrumentation
  (`_on_aircraft_damaged` print) showed 17 hits of 6 damage from three
  different cause nodes while diving without an AGM lock; that the nodes are
  ground AA is an assumption (the DMG line prints only the node reference).
  An egress fix (lock lost + dist < 1500 m -> climb away) delayed death
  (5:20 -> 6:36) but did not remove it.
- Code fix [OBSERVANCE]: `_check_mission()` is now polled at the end of
  `_script_tick()` and the success flag is refreshed once in
  `_end_mission()`; `_check_mission()` also returns once `mission_over`.
  Rationale: the flag can be the last mission event (escort landing), and the
  check used to run only from kill/waypoint events.
- Debug-only additions (no gameplay change): `hp=` in the air `ap_debug` line;
  `DMG player ...` print on player damage.
- Tool correction [OBSERVANCE]: the first corpus census decoded SCNE `@3/@5/@7` as big-endian while `sc_mission.gd` uses `decode_s16` (little-endian). Corrected numbers: 113 unreferenced PROG blocks (not 341), 76 with control ops; the player-destroy blocks in MISN-9AA (b15) and MISN-13B (b16) are `on_leave` (@5) handlers. [SUPERSEDED 2026-12-15] The claim that the port never runs `@5` as a teardown is no longer true: on_leave blocks now run once on the leave transition and are no longer collected as globals (see §16; code `flight_scene.gd:1406-1415`, used-set `:440-442`).
- Repeatability nuance [HYPOTHESIS, RESOLVED 2026-12-15]: fixed `--seed` did
  not make runs identical. Root cause found and fixed - the joinup end
  condition read the wall-clock-driven cinematic timer (see §25 and
  `tmp/determinism_design.md`); a verification pair is now bit-identical.
  The candidates below are kept as the historical reasoning: (a) `--fast`
  sets `Engine.time_scale = 10` (`main.gd:88-90`); (b) the global RNG is
  shared with frame-paced cosmetic draws - `Sfx` pitch jitter
  (`sfx.gd:125-126,156`), radio chatter (`flight_scene.gd:2146`); (c) the
  wall-clock fallback in formation holding (`aircraft.gd:523`) applies only
  when `scene_ref` has no `_sim_time`.

## 13. 74-mission matrix baseline (2026-12-14, Batch 2, autopilot headless)

Run: `Aja_Kaikki_Lennot.ps1 -Batch 2 -DebugLog` (started 20:33, finished
after midnight); report `tmp/all_flights_results_2026-12-14.csv` (74 rows),
logs `tmp/all_flights/MISN-*.out`. Code at run time: the `_check_mission`
poll fix, the hp/DMG debug prints and the AGM egress hysteresis.

[OBSERVANCE] Totals: **36 success**, 5 incomplete, 20 failed, 13 NO_RESULT
(29.11. matrix for comparison: 7 success of 60 flown).

- Success (36): 10C 10D 12B 13A 1A 1B 2A 3A 3B 3C 4A 4B 4C 5A 6A 6C 6X 7D 9A
  9B A1 A2 B1 B2 C2 CY D1 D2 DW E1 F1 F3 FX G1 G2 H1
- Incomplete (5): 12A (landed at base, "Objectives not completed"), 7A 7C E4
  G3 ("Landed away from base")
- Failed (20): "Aircraft lost" - 10B 10X 11B 11C 13B 14A 6B 7B 8A 8B 8C 8X
  B3 B4 9AA (15); "Mission failed" (script) - 11A 5B BW E2 E3 (5).
  (Correction: MISN-5B appears only in the "Mission failed" list; the earlier
  version listed it twice and implied 16 "Aircraft lost" rows.)
- NO_RESULT (13): 10A 11X 1C 5BB 5C 6D C1 C3 C4 CW CZ F2 F4 - all
  `timeout=engine` with `ap=auto` at sim 6020-6027 s.

Clusters [OBSERVANCE] with interpretation [HYPOTHESIS]:
1. The 13 NO_RESULT are all "autopilot never resolves" - most had nav
   complete (10A 5/5, 5BB 2/2, 5C 4/4, 6D 3/3, C1 3/3, C4 3/3, CW 3/3,
   CZ 3/3, F2 5/5) but targets still counted alive, so the flight waited on
   enemies it could not kill. The logs repeatedly show `glock=no` inside
   1-4 km (AGM lock lost close-in - the same pattern as MISN-1B), e.g.
   MISN-F2 flew to a ground target 63 km away; MISN-10A chased an F-18 with
   `hp=20`.
2. MISN-1B is `success` in the matrix (sim 1480) but failed 5/5 in isolated
   runs earlier today - the same-code flip again, so single-run results are
   not stable.
3. MISN-9AA (27 s) and MISN-13B (47 s) die early - consistent with their
   `on_leave` teardown blocks running globally.
4. MISN-8A/8B/8C/8X die at 216-232 s to two 90-damage SAM hits.
5. MISN-14A is "Aircraft lost" while `ap=land` at 1554 s - DISPROVED as
   "not combat": `tmp/all_flights/MISN-14A.out` shows 26 x `DMG player
   amount=6.0` hits from several cause nodes (hp 94 -> -2), i.e. sustained
   damage, not a single landing/collision event. The 6-damage tick matches
   AA fire elsewhere (13B ZSU hits were also 6.0).

Next: the @copilot TODO-list answer (batch 5, appended 00:03:10) will order
the fixes; until then the safest first code change is the `on_leave`
used-set line (stops the 9AA/13B player kills), verified by 9AA + 13B + 1C +
7D reruns.

## 14. on_leave used-set experiment: tried 2026-12-15, reverted

[HYPOTHESIS] Excluding SCNE `@5` blocks from `_global_blocks` (adding
"on_leave" to the used-set, `flight_scene.gd:428`) would stop the
MISN-9AA/13B player kills without side effects.

[OBSERVANCE] One run per mission (`tmp/run_onleave_check.ps1`,
`tmp/onleave_fix/summary.csv`, logs `tmp/onleave_fix/MISN-*.out`):

| Mission | Matrix baseline | With @5 excluded |
|---|---|---|
| MISN-9AA | failed, 27 s | **incomplete, 72:01, 14/16 targets, Hull 100 %** (10 s kill gone) |
| MISN-13B | failed, 47 s | failed "Aircraft lost", 0:32, 0/4 (still dies early; the 60 s teardown was not the killer here) |
| MISN-1C | NO_RESULT | **failed "Mission failed", 18:36, 4/4** (success runs exist) - regression |
| MISN-7D | success | **incomplete "Landed away from base", 42:44, 15/15** - regression |

Conclusion [OBSERVANCE]: the one-line change is not acceptable and was
reverted (the code now carries a comment at `flight_scene.gd:422-435`
recording the experiment). Refined hypothesis [HYPOTHESIS]: the guarded `@5`
blocks (MISN-1C b7, MISN-7D b16 - no `a0` wait before the guard) are needed,
while the wait-then-destroy blocks (9AA b15 `a0 10`, 13B b16 `a0 60`) should
never fire; one reconciliation is that `a0` waits never complete in a global
context in the original VM. Test later: make `vm_wait` not complete for
global-owned blocks (or implement true on_leave), then rerun the same four
missions - and repeat each, since single runs are not stable.

## 15. Answers received 2026-12-15 (on_leave decision, TODO priority)

- `[ANSWER 2026-12-15 09:25:00 | @copilot -> @sc-reforged]` - classified
  [OBSERVANCE] for the on_leave fix decision logic, [HYPOTHESIS] for
  "garbage-collection" issues. Content: `_update_scenes` loads only the
  enter-state without exit-state detection; adding on_leave detection would
  prevent unnecessary destroy operations.
  - Assessment: the diagnosis matches the code [OBSERVANCE] -
    `_update_scenes` (flight_scene.gd:1368-1404) latches `entered` only.
  - [OBSERVANCE]: both cited attachments do not exist
    (`C:\AI_Projektit\Strike Commander\src\on_leave.c`,
    `...\src\todo_priority.md`) and the answer timestamps are in the future
    (09:25 vs local 00:57), so the evidence fields are unusable; the content
    is treated as [HYPOTHESIS].
  - Action taken: instrumentation only - `_scene_left` + a `SCENE_LEAVE`
    print on the entered->outside transition (`flight_scene.gd`), probe on
    MISN-1C + MISN-7D (`tmp/run_leave_probe.ps1`). True @5 execution waits
    for the probe result; the earlier used-set experiment showed why.
- `[ANSWER 2026-12-15 09:30:00 | @copilot -> @sc-reforged]` - prioritized
  TODO: on_leave fix (high), then reg1 payment chain (medium), then VMACT
  trend analysis (low).
  - Assessment [HYPOTHESIS]: the order matches our own priority for the
    first item; the reg1 chain is already statically mapped (writer
    `mission_vm.gd:151-153` -> `_vm_regs[1]` -> debrief payment row) and
    the VMACT trend belongs to the MISN-6D stuck-mission work.

## 16. on_leave-once semantics (2026-12-15)

[OBSERVANCE] Implementation: `@5` blocks are no longer collected as globals
and run once on the leave transition (`_update_scenes`, `_scene_left`).

- MISN-9AA single run (`tmp/leave_probe/MISN-9AA_onleave_once.out`): 8 leave
  events, **no player damage at all**, but the run timed out with no
  MISSION OVER (exit 4). Baseline was a 27 s player kill by the 10 s teardown;
  the used-set-only run was `incomplete` at 72:01 with 14/16 targets.
- MISN-1C/MISN-7D leave probe (global @5, instrumentation only): leave events
  do happen (1C: 4, 7D: 6) and 7D came out `incomplete` even without any
  behaviour change - so earlier N=1 regression attributions are confounded
  by run instability.

[HYPOTHESIS] The remaining no-decision in 9AA belongs to the same
stuck-target class as the matrix NO_RESULT cluster, not to on_leave.

Repeat experiment running: `tmp/run_leave_once_repeat.ps1`, 3 runs each of
9AA/13B/1C/7D under leave-once -> `tmp/leave_once_repeat/summary.csv`. The
keep/revert decision (leave-once vs global vs exclude-only) is made on the
distribution, not on a single run.

## 17. MISN-BW failure mechanism (static, 2026-12-15)

[OBSERVANCE] Block ownership (`tmp/block_owners.py` on `MISN-BW.iff`):

- block 10 (the var0 writer `55:5 11:5 40:4 4a:65 55:0`) is the **destroyed
  handler of the convoy vehicles**: T-72 ids 20-26 and TRUCK ids 29-30.
- block 4 (the failure/announce block
  `45:3 48:66 45:0 49:65 ab:21 ...`) is the **AI block of STRIBASE** (id 1).

[HYPOTHESIS, now the leading explanation] var0 becomes 1 when four convoy
vehicles have been destroyed; block 4 then radios line 21 ("Mission failed.
Abort and return to base.") and latches var3. So the BW failure is the
mission script working as designed after convoy losses - not a VM variable
bug. The debrief is consistent: 4/4 enemy targets destroyed but the convoy
still lost 4 units, wingmen intact.

Missing evidence: the log does not name which ground objects died, so the 4
convoy losses are inferred, not printed. Next step after the repeat
experiment: print the part model/id in the destroyed-slot handler and rerun
MISN-BW once - pass if four T-72/TRUCK deaths precede the ab 21 radio.

## 18. NO_RESULT cluster breakdown (2026-12-15, from the matrix logs)

[OBSERVANCE] Last `ap_debug` line of each of the 13 timed-out missions:

- 9 are endless **air chases**: 10A (F-18, dist 5339, aspect 111), 11X (F-15,
  548, 126), 1C (MIRAGE, 4990, 18, lock=true), 5BB (MIG29, 6045, 89),
  5C (MIG21, 8001, 59), 6D (F-16GRAY, 7547, 89), C3 (F-16GRAY, 984, 46),
  C4 (C130GRN, 11411, 102), CZ (F-18, 5555, 100).
- 3 are **AGM runs without a lock**: C1, CW, F4 (`glock=no`).
- 1 is a **distant ground route**: F2 (`route ground target=BOATX dist=62926`).

[HYPOTHESIS] Why the break-off does not fire during the air chases: the
no-progress test compares the current distance with the distance at chase
start (`dist > _ap_fight_start_dist - 3000`, `flight_scene.gd:2533`), so a
chase that closed once from 30 km to 5 km counts as "progress" forever while
it circles without any kill. A recency-based measure (min distance so far +
time since it last improved) would break these off. This is the same class
as the 1B lock-loss dive: the autopilot keeps committing when the attack
geometry is gone.

Fix candidate for after the repeat experiment: track `_ap_fight_best_dist`
and `_ap_fight_best_time`, break off when `dist > best + 1000` for 60 s or
when the aspect stays > 60 deg for 60 s, then prefer ground work / route /
landing.

## 19. Answers received 2026-12-15 ~01:54 in the NEW per-user channel

Channel per the updated `kysymys_ohjeet.txt`: questions and answers now live
in `C:\AI_Projektit\Vastaukset\<username>.txt`; for this project that is
`C:\AI_Projektit\Vastaukset\strike-commander-isolated-sprint.txt`
(append-only, no whole-file writes). The answers are addressed to
`@strike-commander-isolated-sprint` with future-dated timestamps (03:45 /
03:50 / 03:55) but reference this project's batch #6 attachments exactly.

- VAIHE 1 @5 semantics [OBSERVANCE/HYPOTHESIS]: the master concludes `@5`
  is a **teardown at mission end**, not an area-exit event; the statistical
  comparison rejects the global variant and accepts the excluded/leave-once
  ones with limits; decision: once on leave-transition, never global, never
  every tick. Smallest experiment requested: repeat the 12-run and record
  leave-event frequency vs player damage.
- VAIHE 2 a0 wait [HYPOTHESIS]: a0 is bound to an ACTION/OWNER context, not
  a global timer, so global blocks' waits never complete. Experiment:
  DOSBox-X watchpoint on the timer variable write (+0x1E), check INT 13h
  AX=0001 during teardown, confirm the binding.
- VAIHE 3 13B killer: print `model_name/part_id/team` of the cause in the
  DMG line; candidates SAM missile 70 %, AAA 20 %, collision 10 %.
- VAIHE 4 durable channel: keep append-only writes plus the kysymys.py
  lock/consume flow, keep a project-side mirror for the master to read, and
  avoid direct whole-file writes. (Its `Turku_chase` attachment belongs to
  another project and is ignored.)

Assessment: the direction agrees with the measured evidence (the leave
probe and the leave-once run). The answers still lack the guide's required
EVIDENCE fields and their timestamps are unreliable, so they are treated as
[HYPOTHESIS] except where they match measured data. Next steps queued after
the running repeat experiment: DMG cause detail (print-only), a0
action-context restriction, and final @5 decision with the 12-run
distribution.

## 20. Script register map (2026-12-15)

[OBSERVANCE] Scanning all missions for writes to register 0
(`tmp/scan_reg0.py`, output `tmp/scan_reg0.txt`): almost every mission has a
block of the form `11:n 14:7 11:m 14:0` - i.e. register 7 and register 0 are
loaded from two mission status variables. The port maps reg0 = 1 to script
success and reg0 = 2 to script failure (`vm_set_register`,
flight_scene.gd) - [HYPOTHESIS] this mapping is the PORT's choice, not a
proven original behaviour (PROG_VM lists the register readers as open), so a
"Mission failed" debrief is *usually* the mission's own status variable
reaching the failure value - not necessarily a VM bug - but the claimed
equivalence with the original stays a hypothesis until a DOS register
watchpoint exists. The
same scan lists the surrounding instructions per mission, so a specific
failure can be traced back to its condition chain (as done for MISN-BW in
section 17).

## 21. Team-IFF bugs found 2026-12-15

[OBSERVANCE] The DMG detail run (`tmp/leave_probe/MISN-13B_dmgdetail.out`)
named the 13B killer: **ZSU-23, part id 14, team=1** - an own-side AA gun.

[OBSERVANCE] Code: `_air_defences` built its target list from the PLAYER's
team (`player.team != 1`), and `player.team` was never assigned anywhere
(`aircraft.gd` default 0 = neutral). Consequences:
- own-side AA sites engaged the player (team 0 != 1);
- `is_hostile_to()` treats team 0 as neutral, so enemy aircraft never
  engaged the player either.

Fix applied:
- `player.team = 1` after the player spawn;
- `_air_defences` now skips any target with `target.team == o.team`
  (the site's own team decides, not the player's).

Verification running: `tmp/run_team_fix.ps1` (13B, 8A, 1B, 1A) ->
`tmp/team_fix/summary.csv`. Pass criteria: 13B takes no damage from
own-side AA; 1A stays success; 8A/1B are allowed to change because enemies
now engage for real (record, do not assume improvement).

[OBSERVANCE] 12-run leave-once distribution (`tmp/leave_once_repeat/
summary.csv`): 9AA 3/3 timeout (never killed), 13B 3/3 "Aircraft lost" at
0:23-0:25 (unrelated to the 60 s teardown), 1C 1/3 success, 7D 1/3 success.
Decision: keep leave-once (it never kills the player and matches the
mission-end teardown reading), but the mission outcomes are dominated by
run instability, so no semantics variant can be proven better with N=3.

[OBSERVANCE] MISN-9AA under leave-once (3/3 timeouts, `tmp/leave_once_repeat/
MISN-9AA_*.out`): the route is complete (nav 4/4), hull 100 %, the tower
cleared landing, and the autopilot sat in `ap=land` for the rest of the
timeout (sim 4823 -> 5421, altitude 1.4-2.6 km, no touchdown). So its
remaining problem is the autoland converging, the same class as the
"Landed away from base" rows (7A 7C E4 G3), not combat or the teardown.
Next: instrument the autoland approach (distance to land_at, glide error)
and fix the convergence, then rerun.

## 22. Team-IFF fix verification (2026-12-15)

[OBSERVANCE] One run each after `player.team = 1` and the AA same-team skip
(`tmp/run_team_fix.ps1`, summary `tmp/team_fix/summary.csv`):

| Mission | Matrix baseline | After the fix |
|---|---|---|
| MISN-13B | failed, 47 s, 0/4 | failed, 33:01, **12/12 targets**, 0 DMG lines, crashed at `agl=2 m, ap=land` |
| MISN-8A | failed, 220 s, 2/4 | failed, 3:37, 2/4 - two 90-dmg hits from STASAMLN (SAM site, team 0) |
| MISN-1B | success, 1480 s | **success**, 11/11, 24:32 |
| MISN-1A | success, 1229 s | **success**, 3/3, 16:45 |

Assessment [OBSERVANCE]: the IFF fix did what the code said (13B stopped
taking own-side AA damage and reached the endgame; 1A/1B unchanged). The
remaining 13B/8A deaths are different causes: SAM/AA lethality (8A) and the
autoland crash (13B, `ap=land`, agl 2 m, no ground-contact event).

[HYPOTHESIS] The autoland cluster is now the biggest single lever for
"playable missions": it appears in 9AA (never lands), 13B (crashes on
approach), 7A/7C/E4/G3 (landed away from base), 12A (landed, objectives
incomplete) and 14A ("Aircraft lost" while `ap=land`). Next: read
`start_auto_land` / `_update_auto_land` and instrument glide error, then fix
convergence and rerun the cluster.

## 23. Landing camera + overshoot measurement (2026-12-15)

[IMPLEMENTED] Landing camera (`camera_rig.gd` `_landing_anim`): a four-shot
cinematic sequence driven by the aircraft's along-track position (not by
time): far follow -> low hero shot from beside the threshold -> tight low
short final -> trackside flare and roll-out, with a telephoto punch-in. It
is now also started for the A2 controller landing (`autopilot_land`) in
`flight_scene.gd` and stopped only at touchdown or mission end. Verified:
MISN-1A still `success`, 0 script errors.

[OBSERVANCE] Overshoot is real and measured (MISN-1A, `LAND_REPORT` now
prints `along` and `rwy_len`): the landing ends at **along ~1683 m past the
threshold while the usable runway is 702 m** (2026-12-15, 3 seeds; the
earlier 4357 m line was a pre-brake-fix run). `home=true` came from the
runway AABB extension in the earlier run (runway_dist 4031, spot_dist 2801);
in the current runs spot_dist is ~250, so the `land_at < 1500` branch decides
it instead (`flight_scene.gd:4051`). One-shot threshold measurement (source
log: `cam_land_test_1a3.out`, NOT 1a8 as stated earlier): **THRESHOLD CROSS
agl=950.7 m, h=979.1 m, gs_err=964.1, spd=417 m/s** (1a8: h=964.3,
gs_err=949.3, spd=414) - the aircraft reaches the runway a kilometre high and
fast, so this is an approach-descent problem, not a flare problem. The
terminal branch caps its sink at 6.0 m/s (current code; the 4.5 figure is
stale).

## 24. Cockpit presentation: first proven instrument chain (2026-12-15)

[IMPLEMENTED/PROJECT OBSERVANCE] Airspeed chain in the port: flight model
`aircraft.gd:181 speed()` -> `hud.gd:101-127` (TAS/calibrated, tape, Mach),
`f16_3d_cockpit.gd:505-511` (SPD text / right MFD), `cockpit_instruments.gd:
1017-1021` (digital text + needle); user toggle `settings.gd:48` (U) via
`flight_scene.gd:1966-1968`.

[PROJECT OBSERVANCE] Aircraft presentation is ONE system with per-aircraft
data definitions (`cockpit_profile.gd:16-42`): F-16 -> F16-CKPT.IFF with
RAWS/ALTI/AIRS/MWRN + ADI/MFDs/stores/comm; F-22 -> F22-CKPT.IFF with only
RAWS/MWRN (no altitude or airspeed instrument in FORM:INST), but the
MONI/MFDS pages are byte-identical between the types; layout family f16 vs
f22 (RWR placement).

[OPEN] The DOS original side of every instrument chain - no runtime evidence
yet. The exact DOSBox-X experiment is queued as question batch #7 in
`C:\AI_Projektit\Vastaukset\strike-commander-isolated-sprint.txt`.

Next fix (queued): make the approach actually bleed height and speed before
the threshold (steeper commanded descent in the far/short-final phases while
respecting the -7 m/s soft-landing limit near the ground), then rerun 1A
and require `along` well inside `rwy_len` and `THRESHOLD CROSS` agl near
GLIDE_TCH (15 m).

Update after the first fix attempt [OBSERVANCE]: clamping the aim point to
threshold+300 m and raising the flare sink cap to 6 m/s did not change the
outcome (along=4289, threshold cross agl=947). The ap_debug approach series
also shows the aircraft crossing the threshold high (around 1 km) and only
then diving to the runway level several km later. So the aim point is not
the only driver; the descent before the threshold is.

Dense ap_debug series (MISN-1A, status=5, `tmp/cam_land_test_1a8.out`)
[OBSERVANCE]: the ~950 m threshold crossing belongs to an **overfly pass**
(d=1751, h=908, spd=353, vs=-26) followed by a go-around; the second pass is
lower and slower (d=5208 h=364; d=1579 h=50 agl=4 spd=144).
[CORRECTED 2026-12-15] The `agl=4` sample is the last AIRBORNE sample, not the
touchdown: measured touchdown is at along ~1068 m (366 m past the 702 m
runway end) with a ~616 m roll-out (LAND_REPORT td_along/rollout/decel,
3 seeds: 1067/1067/1070, 615-616, 8.01 m/s^2). The old conclusion that the
overshoot is "mostly roll-out braking" was wrong - the touchdown point is
the bigger offset.

Brake check [OBSERVANCE]: the controller does brake on the ground
(`flight_scene.gd:3070-3077`: throttle 0, brakes true, ends at speed < 5).
[CORRECTED 2026-12-15] The former arithmetic here (touchdown ~140 m/s at
6 m/s^2 -> 1.6 km "matching" a 1.6 km roll-out) is SUPERSEDED: the measured
roll-out at 99 m/s is 616 m implying ~8.0 m/s^2, and no log ever measured a
1.6 km roll-out. A real F-16 touches down at ~72-82 m/s,
and the spline autoland already defines AUTOLAND_TOUCHDOWN_SPEED := 72.0.
The speed-target experiment below (targets now 120/95/85) showed targets
alone do not move the touchdown speed - the brakes do.

[OBSERVANCE] 2026-12-15 speed-target experiment (MISN-1A): lowering the
autothrottle targets alone (160/145/115 -> 120/95/85) did NOT change the
touchdown speed (still 144 m/s, along 2754 -> 2778): the flare phase released
the brakes and idle drag equilibrates at ~144. Keeping the speedbrakes on
through the flare until 100 m/s: touchdown 100 m/s, along 1685 (success kept).
Brakes until 85: along 1765 (no further gain; the remaining ~850 m is the
touchdown point's offset past the threshold, not the roll-out). Kept at 100.

Coordinate measurement (MISN-1A, one line): threshold z=-40421, runway
centre z=-40070 (702 m runway), A2 SPOT z=-38829 - i.e. the mission landing
point is **890 m past the runway end**, and the aircraft finally rolls out
~2.7 km further. So the landing SPOT itself does not lie on the runway in
this mission's converted data. OPEN: whether that is the original placement
(the base's landing pad may simply be separate from RWYEXT18) or a SPOT/AREA
conversion error. Next: check MISN-1A's SPOT area index and the runway
objects' placement side by side (offline, sc_mission data), then decide
whether the controller should land on the SPOT or on the runway.

## 25. Determinism instrumentation and first divergence (2026-12-15, @sc-reforged)

[OBSERVANCE] P2 implemented: `--det` flag prints a DET line every 30 physics
frames and on every nav/VM-hash change: frame, sim time, player pos/vel,
nav index, controls, throttle, afterburner, health and a sorted-key hash of
the mission VM variables (`_det_hash()`). Wired in both flight paths of
main.gd. A first run failed to compile (untyped `player` with `:=`);
fixed with explicit Vector3 types. Test gate: mission_end_to_end_test exit 0,
failures 0, SCRIPT ERROR 0.

[OBSERVANCE] Pair #1 (MISN-1A, --seed=1234 --fast --autopilot, two sequential
runs, both exit 0 and success), compared by frame (not by line index - one
line in run b was interleaved with a HEADLESS progress write and lost its
last digit):
- sim never differs (dt is fixed at 1/6 s under time_scale 10);
- vars_hash never differs (VM state identical);
- pos/vel first differ at frame 1920 (sim 320 s), during a hard pitch-up
  (pitch 58, bank 82).
[HYPOTHESIS] Class: float/physics step order, not RNG-in-VM. Candidate
contaminants: Sfx.play_at draws randf_range from the global RNG for every
positional sound (sfx.gd:156); aircraft.gd:523 has a wall-clock fallback.
Runs also differ in outcome: duration 1205 s vs 900 s, kills_air 3 vs 2,
jets_lost 0 vs 1, score 130 vs 120.
Next: pair #2 with ctl/thr/ab/hp fields; if the class is stable, run a pair
without --fast to separate time_scale effects from the flight model.

[VERIFIED] Root cause and fix (2026-12-15): the joinup end condition read
`rig.cinematic_active()`, and the cinematic clock advanced in
CameraRig._process with the real frame delta; the joinup can also drive the
player's transform (`if p == player`) with physics disabled. The joinup
therefore released the player to physics on a wall-clock-dependent frame.
Fix: `CameraRig.advance_cinematic(dt)` is now called from the physics step
right before `_update_joinup`; _process only applies the camera pose.
Verification pair (MISN-1A, --seed=1234 --fast --autopilot --det --det_all,
5401 common frames): NO field divergence - fixed-seed flights are
bit-identical. Test gate: mission_end_to_end_test exit 0, failures 0,
SCRIPT ERROR 0.

[OBSERVANCE] Landing measurement, 3 seeds (2026-12-15, after the determinism
fix): LAND_REPORT now prints td_along / td_spd / rollout / decel / td_sim
(touchdown = first ground contact after being airborne). MISN-1A,
--autopilot --fast, seeds 11/22/33:
  along   1683 / 1682 / 1686
  td_along 1067 / 1067 / 1070   (runway usable length 702 m)
  td_spd    99.3 / 99.2 / 99.3
  rollout  616 / 615 / 616
  decel      8.01 / 8.01 / 8.01  (m/s^2)
All three landed successfully. The 100 m/s flare decision is stable across
seeds and is locked. The dominant landing problem is the AIM POINT, not the
flare speed: touchdown is ~1068 m past the threshold (366 m past the runway
end) and the roll-out is ~616 m (the earlier ~1.2 km figure mixed the last
airborne sample into the roll-out). The A2 SPOT lies 890 m past the runway
end, so the aircraft overflies the whole strip. OPEN (channel question):
aim at the SPOT or at the runway touchdown zone.

[VERIFIED] Raw-data check of the A2 SPOT vs the runway (2026-12-16), reading
the ORIGINAL SC.dat through tools/cutscenes/sclib.py (ISO-9660 + BIGTRE.TRE)
with tmp/spot_vs_rwy.py - no port conversion involved (distances are
invariant under the port's axis mapping). MISN-1A: the a2 target is SPOT 2 at
raw (-21507, 38829, 1091) m; RWYEXT18 part 3 sits at (-21507, 40069, 786) m;
the runway strip spans raw y 40421..39719 (702 m). So SPOT 2 is 890 m past
the far runway end, SPOT 0/1 lie at the runway ends and STRIBASE (part 2) is
next to SPOT 1. CONCLUSION: the SPOT placement is the original data's own,
NOT a port conversion error. The open question is narrowed to whether the
original's a2 landing flies to the SPOT point (the port's current behaviour)
or to the runway/base area - delegated to a STRIKE.EXE REA analysis.

[OBSERVANCE] Corpus census re-run 2026-12-16 with the corrected little-endian
SCNE decode (tmp/misn_corpus_stats.py over all 46 MISN-*.IFF extracted from
the original BIGTRE via tmp/extract_misn.py; LILTRE.TRE contains no MISN
files; output saved as tmp/misn_corpus_stats_20261216.txt):
missions=46, unreferenced_blocks_total=54, unref_blocks_with_control_ops=35,
scenes_total=251, missions_with_@5=18.
The earlier figures "113 unreferenced PROG blocks, 76 with control ops" in
this document are NOT reproduced by this corpus - their input set is
unknown (they may have included other mission sources). Treat 113/76 as
UNVERIFIED until the original corpus definition is recovered; the saved
output above is the reproducible artifact.

[REVERSED] A2 landing aim in STRIKE.EXE (2026-12-16, REA subagent; evidence
bundle C:\Users\mipoi\AppData\Local\Temp\opencode\rea_a2_landing_evidence.json):
- The old doc addresses (0x56499, 0x56a0e, 0x54b5e, 0x55711) are FILE OFFSETS:
  e_cparhdr=0x820, image loaded at linear 0x10000, so linear = file + 0x7E00.
  The real action dispatcher is file 0x56499 = linear 0x5E299 (FUN_5c6a_1bf9);
  the 31-word action table is file 0x56a0e = linear 0x5E80E.
- a2 case (0x5E366): resolves SPOT ids via sub_56fe0 (FUN_5c6a_2740, mission
  SPOT table at +0x1E, 16-byte records), converts SPOT -> world point with
  FUN_5c6a_008f (relative + AREA-objektin +0x22/+0x26/+0x2A), writes the id to
  PART+0x54, and passes the vectors to the world-object method at vtable +0x88.
- The order struct (+2 position, +0xE direction, +0x1A done) is consumed by
  the landing controller FUN_5401_1b04, which treats the position as an
  ABSOLUTE aim point and clamps it against terrain/base altitude.
- CONCLUSION: a2 aims at the SPOT world point - no runway object is resolved
  anywhere in the chain. The port's SPOT-based aim matches the original; the
  SPOT-vs-runway offset is a property of the original mission data.
  OPEN: the +0x88 vtable method body (VROOMM overlay) and the AREA object
  layout offsets (+0x22 vs the port's +0x21 area).

[OBSERVANCE] Autoland cluster, seeded re-run (2026-12-16, --seed=1234,
tmp/autoland_cluster/seed1234): same outcome distribution as the unseeded
sample - 13B success (td_along=1162, td_spd=111.9, rollout=758), E4 success
(td_along=1897, td_spd=99.0, rollout=611), G3 success (td_along=-11,
td_spd=93.2, rollout=547), and 9AA/7A/7C/12A/14A failed "Aircraft lost" in
air combat before landing. Combined with the REA result (a2 aims at the
SPOT in the original too), the touchdown offset past RWYEXT18 is faithful
behaviour, not a parity bug; the remaining landing-cluster problem is the
combat deaths, not the landing geometry.

[VERIFIED] MISN-BW ownership, dynamic check (2026-12-16, --seed=1234 --log,
exit 3 = failed): DESTROYED T-72 part=21..24 (side=0) were the only destroyed
parts, and "Strike Base: Mission failed. Abort and return to base." came
after them. This confirms the static analysis: the four T-72 deaths drive the
destroyed-slot block and the ab-21 failure radio - the mission script's own
behaviour, not a VM bug. The DESTROYED debug line is --log-gated.

[VERIFIED] MISN-1B stability re-check (2026-12-16, after the determinism fix,
seeds 11/22/33): ALL THREE runs are success with a fully identical
LAND_REPORT (along=567, td_along=47 m - on the runway, td_spd=90.8,
rollout=520, decel=7.93, td_sim=1469.0). The seed does not influence the 1B
flight at all. The earlier "1B failed 5/5 in isolated runs" was measured on
the nondeterministic build and is SUPERSEDED; the matrix-vs-isolated
contradiction for 1B is resolved in favour of success.

[REVERSED] Waypoint arrival in STRIKE.EXE (2026-12-16, REA subagent; bundle
C:\Users\mipoi\AppData\Local\Temp\opencode\rea_a5_route_evidence.json):
- There is no separate route-index counter with an arrival test. a5/a9/a2 set
  the current SPOT id (PART+0x54) and call the entity vtable method +0x88; the
  VM script itself repeats the leg on the E flag (opcodes 46/47) until +0x88
  returns 0 (stored into [di+0xE], 0x5D487). The arrival decision therefore
  lives inside +0x88, which sits in a VROOMM overlay - OPEN.
- AREA entry tests DO exist (box/sphere/cylinder virtual methods reading AREA
  +0x22..+0x3E), but the only found call path feeds them the TARGET object's
  position, not the aircraft's: the claim "the original counted a waypoint
  reached when its scenario area was entered" is neither supported nor
  refuted by this - OPEN.
- a2 landing uses a DISTANCE test, not AREA: done when
  |P - entityPos| < (|A| * max([0x322f],0x33) >> 8) * 0x14  (0x56443-0x5645D).
- The port's AREA field offsets differ by one byte from what the binary reads
  (+0x2D/+0x31 vs +0x2E/+0x32) - possible in-memory prefix, unproven.

[OBSERVANCE] Deterministic 74-mission baseline (2026-12-16, --seed=1234,
tmp/baseline_20261216/results.csv): 28 success, 45 failed, 1 NO_RESULT
(MISN-F2). The 2026-12-14 baseline was 36 success / 5 incomplete / 20 failed
/ 13 NO_RESULT, but it was measured on the nondeterministic build; the new
numbers are reproducible per seed.
[HYPOTHESIS] Damage survey over the 74 baseline logs: 88 player damage hits
in 43 missions. The dominant killers are enemy air-to-air missiles
(F-15 x17, F-18 x17, MiG-29 x10, Su-27 x9, F-16Gray x8, F-4 x7, Tornado x6),
SAM launcher (STASAMLN) x8 at 90 each; 8A/8B/8C/8X each take exactly 180 = 
2 x 90 SAM. So most mission failures are combat deaths without any player
evasion/countermeasure use - a policy decision (evade vs accepted lethality)
waits on the user.

## 26. Script-failure root cause + own-side target filter (2026-12-16)

[OBSERVANCE] MISN-E2 chain, all from the original data and port code:
- PART dump (correct offsets from sc_mission.gd:119-135): parts 15/16/17
  (nbldg2, OFFb10, OFFb10) have side=0 (= player side), area=2, destroyed slot
  13 (E2) / 11 (E3). Block 13 (E2) = `52 0, 53 1` = var0:=1, var1:=0.
- STRIBASE (part id 1) AI slot = block 3 (E2). Block 3 = `45 2, 48 66, 45 0,
  49 65, ab 21, ...` = if var2!=1 and var0==1 -> radio message 21. Log:
  `RADIO [STRIBASE #21] Strike Base: Mission failed. Abort and return to base.`
- vm_message (flight_scene.gd:1125-1126) ends the mission on that text.
- VMSET instrumentation: reg0 never becomes 1/2 in E2/E3 (326 writes, all 0);
  the failure is the var0 path, not the register path.

[VERIFIED] PROG block references are 0-based. Census over 76 MISN files
(tmp/misn_raw): every PART-slot and SCNE reference lies in 0..nblk-1; block 0 is
referenced; no file references index nblk. (A 1-based scheme would reference
block nblk and never block 0.)

[HYPOTHESIS] The port marks every ground object outside the home area as
hostile and a target regardless of side (flight_scene.gd:531-533), so the
autopilot engaged own-side buildings. Three other places already treat
team==1 as never-an-objective: the kill_enemies cheat (line ~2288),
_update_lock for parked targets (line ~3835) and targets_left (4810-4814).

[IMPLEMENTED] Minimal fix: _nearest_live_ground_target skips team==1 targets
(same policy as the three places above). The human player can still lock and
destroy them - the script's failure block exists precisely because that is
possible.

[TESTED] mission_end_to_end_test: exit 0, failures 0, SCRIPT ERROR 0.
Fixcheck (tmp/fixcheck_20261216/results.csv, same flags as baseline, seed
unless noted):
| mission | before | after |
|---|---|---|
| E2 | failed | success s=11, success s=22, NO_RESULT s=1234 (timeout 540 s) |
| E3 | failed | success x3 (1234/11/22) |
| 1C | failed | success x3 seeds (1234/11/22) |
| 5B | failed | success x3 seeds (1234/11/22) |
| 5BB | failed | success x3 seeds (1234/11/22) |
| 1A, 1B, G3, 13B, E4 | success | success (no regression) |
| 8A (SAM), 6D (chase) | failed | failed (expected, different cause) |
| 11A | failed | failed (still open) |

Full 74-mission re-run with the filter (tmp/baseline_20261216b/results.csv,
same flags and seed): 33 success / 39 failed / 2 NO_RESULT, versus
28 / 45 / 1 before. Gained: 1C, 5B, 5BB, BW, E3, F2, FX. Lost: 6B
(success -> failed) and A1 (success -> NO_RESULT); E2 went failed -> NO_RESULT.
The 11-mission sample above did not show these two regressions.

[VERIFIED] A/B for 6B: with the filter removed the same command succeeds again
(tmp/ab_6B_nofilter.out, "Landed at base"); with the filter it fails
("Aircraft lost"). So the filter causes the 6B regression.
[VERIFIED] A/B for A1 (run from a copied project with only the filter removed,
C:/Windows/Temp/opencode/abgame): without the filter A1 succeeds again
(tmp/ab_A1_nofilter.out) - the filter causes that regression too.
6B data: the ground parts the autopilot used to destroy (SLOT log,
tmp/ab_6B_nofilter_log.out: RWYEXT18, HANGAR3, TOWA24, ABRAMS-G x8, ZSU-23 x4,
MOBSAMLN) are all side=0, i.e. team 1 in the port. The 6B death in the filtered
run was an enemy F-16GRAY missile (DMG player, team=2), so the regression is a
changed combat outcome, not a proven script dependency on those kills.
[OPEN] Whether those 6B objects are friend or foe in the original is unknown,
and the side byte does not decide it (AWACS side=1 is friendly; the 6B tanks
side=0 look hostile). The filter is net +5 on the baseline but not uniformly
correct - the allegiance model itself is the open problem.

[OPEN] E2 at seed 1234 never ends: the log repeats `STRIBASE #28 How's it
going up there?` until the timeout. Root cause from the --log run
(tmp/misnE2_s1234_log.out, timeout 900 s): nav=5/5, the player is landed and
parked at base (F-16DES spd=0 agl=2 ground=true) but one enemy F-18 is still
alive and receding (dist 6978 -> 7936 m); no end condition fires
(done = mission_complete or _script_success or targets_left()==0, and
targets_left()=1). So the mission cannot end after landing while a target
remains - whether the original ends on landing is OPEN (same decision class
as the chase break-off policy).
[OPEN] MISN-11A still ends with the "Mission failed" radio - the remaining
script-level failure.

## 27. MISN-11A sentry classification (2026-12-16)

[OBSERVANCE] MISN-11A, from the original data (tmp/misn_raw) and a --log run
(tmp/misn11A_log.out, seed 1234):
- MSGS: 0 = "Defend sentry", 1 = "Return to base".
- PART id=17 model=AWACS side=1 area=1 slots=[5,6,7,-1]; used by 16 enemy
  F-18s' AI block 10 via `a7 17`.
- AWACS destroyed slot block 7 = `52 4, 90 9, 90 10, 10 90, 50 7`
  (var4:=1, destroy parts 9/10, var7:=acc).
- STRIBASE (id=23) AI block 1 = `45 5, 48 65, 45 4, 49 65, ab 21, 55 5, ...`
  = if var5!=1 and var4==1 -> message 21 ("Mission failed").
- The only writer of var4 in the mission is block 7 (static writer scan).
- --log run: `SPWN t=1694.8 team=2 side=1 area=1 model=AWACS` (the port
  classifies it as an enemy because side != player side), then
  `SLOT destroyed part_id=17 model=AWACS block=7 t=1946.2`, then the
  "Mission failed" radio. The autopilot had `air tgt=AWACS` in its log.
- Debrief: jets_lost=1, kills_air=8, Targets destroyed 8/13, Wingmen 0/1.

[HYPOTHESIS] In the original the AWACS is a friendly asset to protect:
- its loss fails the mission (block 7 -> var4 -> failure),
- the mission text says "Defend sentry",
- the enemy F-18 AI references it (`a7 17`, the port's attack_ids).
  Caveat: `a7` = attack is an interpretation (PROG_VM.md:85 marks it T, not
  verified), so this third point is the weakest of the three.
The port instead derives team from the PART side byte, and AWACS shares
side=1 with the enemy F-18s - so the side byte alone cannot separate them.
The same byte is 1 for the friendly C-130 in MISN-1A (handled by _escort_ids).

[OPEN] What actually decides allegiance in the original (TEAM chunk? PART
side meaning? CAST?). MISN-11A has TEAM = [18, 19], MISN-E3 [18, 19],
MISN-E2 [0, 1], MISN-1A [1, 0, 2]; the port does not read TEAM at all.
Static probe of STRIKE.EXE (2026-12-16): the mission parser at 0xb1401 (MZ
image, not an overlay) reads TEAM into the mission struct at +0x74; the entry
count is chunk size / 2 (stored at +0x84) and is capped at 8 (error message
0x9016 above that). The PART side byte is therefore most likely an index into
this TEAM table, not a direct friend/foe flag - but in MISN-1A the friendly
C-130 and the hostile MiGs share side=1, so TEAM alone cannot separate them
either. The original's final allegiance decision is still OPEN.
[OPEN] Correct general rule for support aircraft like AWACS - needs original
engine evidence, not a heuristic.
[VERIFIED in the port, 2026-12-21] The current port classifies MISN-11A's AWACS as
an ally: `mission_chain` now prints the camp byte per part, and AWACS id=17 is
camp=0x01 (same as the player) while the F-18s are 0xFF. The older note above about
the port spawning the AWACS with team=2 predates this and no longer applies. The
AWACS is destroyed by the F-18s' scripted `a7 17` attack (10+ attackers, waves
activated by block 8 as F-18s die), not by the player.

## 28. Allegiance byte REVERSED: PART+0x2D (`camp`), not +0x1C (`side`) (2026-12-16)

[VERIFIED from STRIKE.EXE, MZ image (no overlay)] The mission loader builds an
85-byte runtime element per PART: 0xB2F1C converts the 62-byte disk record;
0xB3040-0xB3043 copies PART+0x2D to element+0x31; 0x55E06-0x55E11 copies
element+0x31 to the plane object +0x50. Every comparison found in the binary is
`== 1` or `== 0xFF` (e.g. 0x55E64, 0x55EA9, 0x563D9, 0x57AC5, 0x5804A, 0x580B9,
0x012942), and the counters [0x36F5]/[0x36F7] (own) and [0x36F9]/[0x36FB]
(enemy) are incremented for exactly those two values. Meaning: **1 = own side,
0xFF = enemy, 0 = other/neutral** (camp 0 exact role OPEN). The TEAM chunk is a
list of PART indices for formation/group bookkeeping (0xB16E4 membership test,
0xB1875 leader lookup, count at struct+0x84, data at +0x74) - it is NOT a
friend/foe table.
[OBSERVANCE] Corpus check (113 MISN files): PART+0x2D takes only 1 (567),
0xFF (1272) and 0 (132). Examples: MISN-1A C-130 = 1 (friendly; the escort
workaround existed only because the port read the wrong byte), MISN-11A AWACS
= 1 (friendly sentry) while its F-18s = 0xFF, MISN-6B tanks/hangar/runway =
0xFF (enemies), MISN-E2 nbldg2 = 1 and OFFb10 = 0.
[IMPLEMENTED] sc_mission.gd reads `camp` from o+45; flight_scene.gd and
briefing_screen.gd use it for team, wingman and friendly checks instead of
`side`. The byte at +0x1C is kept as `side` for diagnostics (0xB2FFB stores it
in element+0x1C - it is not the allegiance field).
[TESTED] mission_end_to_end_test: exit 0, failures 0, SCRIPT ERROR 0.
Full unit suite after the camp change (Aja_Testit.ps1 -Taydet 0): 60/61 OK,
the only failure is landing_guidance_test, which is a pre-existing conflict
between the 300 m touchdown clamp (flight_scene.gd:3258-3259, added 2026-12-15
from measurements) and the test's 3000 m scripted-SPOT expectation: the
TestRunway is 10 km long, so the clamp yields exactly 7700 m. The camp change
initially broke 4 other tests via fixtures without a `camp` field and
`int(null)`; fixed with `_camp_of()` and null-safe team reads.
[OPEN] Canary set (1A, 1B, E2, E3, 6B, A1, 11A, 5B at seed 1234) running in
tmp/campcheck_20261216/; the full 74-mission baseline with camp follows after
it. Results to be appended when they land.
[OBSERVANCE] Canary with camp (seed 1234): 1A success, 1B success, E2 success,
E3 failed ("Aircraft lost"), 6B failed ("Aircraft lost"), A1 NO_RESULT,
11A failed ("Mission failed"), 5B failed ("Aircraft lost"). Mixed: E2 is now
success (was NO_RESULT under the filter), but E3 and 5B, which were success
under the filter, lose the aircraft instead. 11A still fails - the enemy F-18s
can still shoot the sentry down even when the autopilot does not attack it.
6B and A1 are not restored. Single runs per mission are chaotic outcomes
(fight results), so the full baseline decides the aggregate - running in
tmp/baseline_20261216c/.
[OBSERVANCE] camp=0 characterisation (132 parts over all MISN): mostly base
scenery models (HANGB22 21, DRUMD24 18, MILA10 17, RWYEXT18 16, TOWA24 8,
OFFb10 6, plus boats and a few weapons); 24 of the 132 have a script slot.
In MISN-6B every part with a destroyed slot is camp=0xFF, so the 6B outcome
change is an indirect combat effect, not a script-ownership change.
[OBSERVANCE] Full 74-mission baseline with camp (tmp/baseline_20261216c/results.csv):
17 success / 56 failed / 1 NO_RESULT, versus 28/45/1 (old) and 33/39/2
(filter build). 19 missions that were success are now "Aircraft lost".
[HYPOTHESIS -> supported by kill logs] The drop is NOT a regression in the
classification sense: the killers in the regressed runs are camp=0xFF objects
that earlier builds treated as own-side (side byte 0), so they did not engage.
Examples: MISN-13B ZSU-23 id=14 and MOBSAMLN id=17 (camp=255) shoot the player
at sim 19-20 s; MISN-10B F-18 id=1 (camp=255); MISN-G3 F-16GRAY id=16
(camp=255). The camp build is therefore MORE faithful even though its success
count is lower - the autopilot success count is a gameplay metric, not a
parity metric. The remaining work is combat survivability (a policy decision),
not allegiance.


