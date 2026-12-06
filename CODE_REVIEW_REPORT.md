# Code Review Report — Strike Commander Reforged (Uncommitted Changes)

**Repo:** `C:\AI_Projektit\strike commander`  
**Base commit:** `ea193c4` (VR cockpit, Tactical Ops, tracking windows, game modes)  
**Scope:** 54 modified files (2067 insertions / 552 deletions) + notable untracked files  
**Test run:** `Aja_Testit.ps1 -Taydet 0 -Only flight_test,vm_test,vm_resume_test,mission_end_to_end_test,mechanic_branch_test,prog_ops_test,aircraft_ground_test,landing_guidance_test,autopilot_spot_route_test,hud_layout_test,content_parity_test,camera_view_test` → **all 0 failures**

---

## Summary

| Severity | Count | Areas |
|----------|-------|-------|
| **High** | 2 | Autopilot landing handover never triggers (stale `_actions`), first `a5` gets `route_index = -1` |
| **Medium** | 4 | Aircraft ground-pin logic change, `0x26` GAMEFLOW music routed to wrong module, 3D-pit depth test disabled, `music.stop()` blocks main thread |
| **Low** | 7 | Wingmen index assumption in `apply_report`, dead `prepared_target` VM state, `sc_conversation` unknown-byte behavior change, `sc_midgame` palette/shape alignment risk, `sc_mission` behavior shift, `base_screen` hotspot logic clarified but safe, `cockpit_windows` untracked new file |

**Verified non-issues (dismissed after investigation):**
- `base_screen` visited-hotspot reset loop cannot loop forever (best_priority unchanged when nothing found)
- `player.missiles` keys match `campaign.WEAPONS` — new WPNS import is not a key mismatch
- `vm_set_register(0,2)` → `vm_end(false)` is intentional (mission-end opcode path)
- `camera_rig.sbs_mode` / `cockpit_shell` wiring is correct (new stereo/photo-cockpit plumbing)

---

## High Severity

### 1. Autopilot landing handover never executes — `_actions` entries never cleared
**File:** `game/scripts/game/flight_scene.gd` (~line 2159)  
**Scenario:** Player flies a mission with any **player route action** (opcodes `a3`, `a4`, `a5`, `a9`, `ac`, `bf` — grouped in `SPOT_ACTIONS`). After the action completes, the entry remains in `_actions` dictionary forever.

**Code path:**
```gdscript
# _autopilot() at ~2159
if not player_route_action_active:   # _actions.has(key) is always true after first a3/a4/a5/a9/ac/bf
    # ... landing logic
    return   # early return — autopilot does nothing, never lands
```

**Why it's a bug:** `_actions` is populated in `vm_action()` but **never erased** when the action finishes. The original game clears the action on completion; this codebase only sets `"done": true` but keeps the key. Once any player route action runs, `player_route_action_active` stays true permanently, the landing branch is skipped, and autopilot idles.

**Impact:** Autopilot cannot land the aircraft in any mission where the player receives a route action (which is most strike missions). MISN-1C debug run ends `result=failed`, nav stuck 2/3, `flags=[7]` — consistent with this.

**Fix:** Clear `_actions[key]` when `act["done"] == true` (in `_physics_process` or `vm_action` completion path), or change the guard to check `act.get("done", false)`.

---

### 2. First `a5` (player route) gets `route_index = -1` — arrival clamp & gating skipped
**File:** `game/scripts/game/flight_scene.gd` lines 377–380  
**Scenario:** Mission start; `_setup_mission` runs the player route block **before** `waypoints` is populated.

**Code:**
```gdscript
# line 377-378 — runs BEFORE waypoints array is filled (line 380+)
if _actions.has(0):
    var act = _actions[0]
    if act.op == 0xa5:   # player route
        act.route_index = waypoints.find(act.target)   # waypoints == [] here → -1
```

**Consequence:** The 1500 m arrival clamp (`if dist < 1500: vm_action_done(0)`) and the VM gating that waits for `route_index >= 0` never apply to the **first leg**. Player route starts at wrong waypoint index, autopilot navigation drifts.

**Fix:** Move the player route initialization to after `waypoints` is populated, or re-run the index lookup once `waypoints` is ready.

---

## Medium Severity

### 3. Aircraft ground-pin logic removed height guard — snaps to terrain at cliff/taxi edges
**File:** `game/scripts/game/aircraft.gd` line 248 (in `_ground()`)

**Old code:**
```gdscript
if on_ground and controls.x <= 0.05 and global_position.y <= h + 0.6:
    global_position.y = h
```

**New code:**
```gdscript
if on_ground and controls.x <= 0.05:
    global_position.y = h
```

**Scenario:** Aircraft is `on_ground` (gear down, low speed) but at a **terrain discontinuity** — cliff edge, runway-to-grass transition, carrier deck ramp. `global_position.y` can be several meters above the new `h` (terrain height at the new x/z). The removed guard `global_position.y <= h + 0.6` prevented snapping *down* when the aircraft was already above the new terrain height. Now it pins the aircraft to the lower terrain instantly → visible pop / physics glitch.

**Impact:** Visible terrain-snap at airfields with elevation changes, carrier ops, taxiing over runway seams. `on_ground` can no longer clear by height alone in this branch.

**Fix:** Restore a height-delta guard (e.g. `abs(global_position.y - h) < 1.0`) or only snap when `global_position.y > h` (descending onto terrain).

---

### 4. `0x26` GAMEFLOW effect routes module number through `host.play_music(arg)` — likely wrong track
**File:** `game/scripts/game/campaign.gd` lines 459–464  
**Context:** Effect `0x26` = "Sound-module setup at stage start. The original selects one of the GAMEFLOW.ADL modules (1..3 by location)."

**Code:**
```gdscript
0x26:
    if host.has_method("play_music"):
        host.play_music(arg)   # arg is 1..3 (GAMEFLOW module index)
```

**Host implementation** (`base_screen.gd:433`):
```gdscript
func play_music(n: int) -> void:
    Music.play("SOUND/GAMEFLOW.ADL", -1, n, true)   # n = module index
```

**Issue:** `Music.play(file, track, module, loop)` — the third argument is **module number inside the ADL file**, not a track number. `GAMEFLOW.ADL` contains 3 modules (1, 2, 3). This *might* be correct **if** the original `0x26` argument *is* the module index. But `0x18` (base-screen music) uses the same `play_music` and its argument is a **sequence number**, not a module index. The comment says "Route it through the same host music call as effect 18" — but 18 and 26 have different semantics in the original. High risk of playing the wrong music module at stage start.

**Verification needed:** Cross-reference original `0x26` argument values in `TO1GAMEFLOW.IFF` stage effects vs `GAMEFLOW.ADL` module layout.

**Fix:** If `0x26` arg is a module index, rename the host method (e.g. `play_gameflow_module`) to avoid confusion with `0x18`. If it's a sequence number, route to a different music file or handler.

---

### 5. 3D cockpit gauges may be occluded / z-fight — `no_depth_test = false` for non-photo mode
**File:** `game/scripts/game/cockpit_instruments.gd` (in `_mat()`)

**Code change:**
```gdscript
# Before: mat.no_depth_test = true  (for all modes)
# After:
if is_photo_mode:
    mat.no_depth_test = true
else:
    mat.no_depth_test = false   # 3D pit gauges now depth-tested against pit mesh
```

**Scenario:** In the original 3D cockpit (`cockpit_style = "original"` / `"3d"`), gauge quads are placed **inside** the pit mesh. With `no_depth_test = false`, the pit geometry can occlude the gauges (z-fight or fully hide them depending on draw order).

**Impact:** Gauges flicker or disappear in 3D cockpit view. Photo mode (`"photo"`) is unaffected (flat plane in front of camera).

**Fix:** Keep `no_depth_test = true` for gauge materials in 3D pit, or render gauges to a separate viewport (as HUD already does) and composite.

---

### 6. `music.stop()` / `_exit_tree` block main thread on `WorkerThreadPool.wait_for_task_completion`
**File:** `game/scripts/core/music.gd`

**Code:**
```gdscript
func stop() -> void:
    if _render_task_id >= 0:
        WorkerThreadPool.wait_for_task_completion(_render_task_id)  # BLOCKS
        _render_task_id = -1
    # ...

func _exit_tree() -> void:
    stop()   # called on scene change / quit — blocks main thread
```

**Scenario:** Track change or scene transition while a background render task (ADL → PCM decode) is in flight. Main thread blocks until the worker finishes. On slow decode or large ADL, this is a **frame hitch** (10–100 ms).

**Impact:** Stutter on mission start/end, base screen transitions, track changes. Noticeable in headless/CI runs where decode runs on fewer cores.

**Fix:** Make `stop()` non-blocking: signal cancellation, drop the task ID, let the worker finish asynchronously. Or use `call_deferred` to wait on the next frame if absolutely necessary.

---

## Low Severity

### 7. `campaign.apply_report` marks `pilots[1..died]` lost regardless of which wingmen died
**File:** `game/scripts/game/campaign.gd` (in `apply_report`)

**Code:**
```gdscript
for i in report.wingmen_lost:
    if i < pilots.size():
        pilots[i][2] = 1   # lost
```

**Assumption:** `report.wingmen_lost` contains **pilot array indices** (1 = wingman 1, 2 = wingman 2, ...). If the report instead contains **slot IDs** or **part IDs** from the mission, the mapping is wrong — the wrong pilot gets marked lost.

**Risk:** Low if the flight scene's `campaign_report` explicitly emits pilot indices (check `flight_scene.gd:campaign_report`). Verify the contract.

---

### 8. Dead VM state: `vm_prepare_action` / `_vm_prepared` / `act["prepared_target"]` written but never read
**File:** `game/scripts/game/mission_vm.gd` (dispatch) + `flight_scene.gd` (host)

**New code:** `mission_vm.gd` calls `host.vm_prepare_action(part, op, arg, extra)` for `B3`, `B4`, `B5` (spot actions with preparation phase). `flight_scene.gd` implements it, stores `prepared_target` in `act`, sets `_vm_prepared = true`.

**Problem:** Nothing **reads** `_vm_prepared` or `act["prepared_target"]`. The subsequent `vm_action` for the same opcode does not use the prepared data. B3–B5 remain no-ops despite the new docstring claiming "SPOT-position preparation as a1/a5".

**Impact:** Formation/spot maneuvers that require pre-computed positions (B3–B5) don't work. AI wingmen may fail to form up or attack from correct geometry.

**Fix:** Either consume the prepared data in the action handler, or remove the dead code if the preparation is not yet implemented.

---

### 9. `sc_conversation` unknown-byte default now advances 1 byte and emits a junk step instead of truncating
**File:** `game/scripts/formats/sc_conversation.gd` (~line 65)

**Old behavior:** Unknown opcode → stop parsing (truncate conversation).  
**New behavior:** Unknown opcode → consume 1 byte, emit step `{op: byte, raw: byte}`, continue.

**Risk:** A single corrupted byte in the middle of a conversation now produces a garbage step and **shifts all subsequent parsing** (text offsets, jump targets). Conversations after the corruption become garbage instead of stopping cleanly.

**Additional change:** `0x0b`/`0x0c` now decode a **u16 offset** (was u8). If any original conversation uses `0x0b`/`0x0c` with offsets > 255, this is correct; otherwise it over-reads.

**Fix:** Keep truncation on unknown opcode, or at minimum log a warning. Verify u16 offset change against original data (MID1 conv entries).

---

### 10. `sc_midgame` palette assignment by index — breaks if any picture entry is filtered out
**File:** `game/scripts/formats/sc_midgame.gd` (`_load()`)

**New logic:**
```gdscript
# shape[i] gets local_pals[i]  (parallel arrays)
for i in shapes.size():
    pal = local_full[i % local_full.size()]   # assumes 1:1 shape↔palette
```

**Filter conditions that can drop entries:**
- `w >= 300` (width filter)
- coverage >= 0.15 (palette heuristic)

**If any entry is filtered:** `shapes.size() != local_pals.size()` → wrong palette applied to subsequent shapes.

**Comment in code acknowledges this:** "When an entry is filtered out, later shapes reuse the previous palette (heuristic match)."

**Verification:** MID1 has 21 shapes + 21 palettes with no filtered entries (per comment). But other MID files (TO1MID1, add-on) may differ.

**Fix:** Pair shapes and palettes by original entry index, not by compacted array index. Store `(shape, palette)` tuples during parsing.

---

### 11. `sc_mission` behavior shifts (not fully analyzed — diff is large)
**File:** `game/scripts/formats/sc_mission.gd`  
**Note:** Large diff; notable changes in mission parsing, unit spawn, objective logic. Recommend a focused review pass on this file separately.

---

### 12. `base_screen` auto-hotspot priority/visited rewrite — logic clarified, no bug found
**File:** `game/scripts/ui/base_screen.gd`  
**Change:** Hotspot selection now uses explicit priority weights and a `visited` set to avoid re-selecting the same hotspot.  
**Verified:** The `while` loop cannot loop forever — `best_priority` only updates when a *higher* priority unvisited hotspot is found; if none, loop exits.

---

### 13. `cockpit_windows.gd` — new untracked file (not in diff)
**File:** `game/scripts/game/cockpit_windows.gd` (untracked)  
**Note:** Appears to be new canopy/window logic for 3D cockpit. Not reviewed in detail — flag for separate review if it's part of the intended changes.

---

## Untracked Files of Note

| Path | Note |
|------|------|
| `game/textures/f16_cockpit_bg.jpg` | 311 KB — photo cockpit background; likely intentional asset |
| `game/tmp/` | Build artifacts / temp mission chains — should be `.gitignore`d |
| `imgui.ini` | Dear ImGui config — should be `.gitignore`d |
| `docs/tehtavat/` | Finnish task notes — documentation, not code |
| `game/tools/*.gd` | Dev tools — exclude from production builds |
| `tools/originator/` | External tooling — verify not accidentally committed |

---

## Recommendations

1. **Fix the two High issues first** — they break autopilot landing and first-leg navigation in most missions.
2. **Verify `0x26` music module mapping** against original GAMEFLOW.ADL before next release.
3. **Restore `no_depth_test = true` for 3D-pit gauges** or move gauges to a viewport.
4. **Make `music.stop()` non-blocking** — use cancellation token or deferred wait.
5. **Pair shapes/palettes by entry index in `sc_midgame`** to survive filtered entries.
6. **Add `.gitignore` entries** for `game/tmp/`, `imgui.ini`, `game/textures/` (if generated).
7. **Run full test suite** (`Aja_Testit.ps1 -Taydet 0`) after each fix before committing.

---

## Test Command Reference

```powershell
# Full suite (headless, no VR)
.\Aja_Testit.ps1 -Taydet 0

# Single test
.\Aja_Testit.ps1 -Taydet 0 -Only flight_test

# With game data override
$env:SC_GAME_DIR = "C:/AI_Projektit/SC-REFORGED"
.\Aja_Testit.ps1 -Taydet 0 -Data $env:SC_GAME_DIR
```

**Godot binary:** `tools/godot/Godot_v4.7.2-stable_win64_console.exe`