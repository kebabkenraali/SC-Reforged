# Strike Commander DOS → Godot Reverse Engineering Analysis

**Date:** 2026-12-01  
**Scope:** Complete analysis of how DOS game structures map to Godot remake implementations

---

## Executive Summary

The Godot remake reads **all assets on-demand from the original DOS installation** (`SC.dat`, `LILTRE.TRE`, `VOCLIST.TRE`, `TOBIGTRE.TRE`, `TOVOCLST.TRE`, `GAMEFLOW/GAMEFLOW.IFF`, etc.). No original game data is copied into the repo. The `SCData` autoload provides a unified virtual filesystem over the CD image and loose TRE/PAK/IFF files.

This document maps every DOS game subsystem to its Godot equivalent with code references.

---

## 1. Aircraft Cockpit Implementation

### 1.1 DOS Cockpit Data Structure

**Source Files (from `SC.dat`):**
| Cockpit File | OBJS (3D Model) | Model File |
|--------------|-----------------|------------|
| `OBJECTS/F16-CKPT.IFF` | `F16PITXP` | `OBJECTS/F16PITXP.IFF` (26 surfaces) |
| `OBJECTS/F22-CKPT.IFF` | `F22PIT` | `OBJECTS/F22PIT.IFF` (26 surfaces) |
| `OBJECTS/F22BCKPT.IFF` | `F22PIT` | `OBJECTS/F22PIT.IFF` (TO version) |

**Original Engine (libRealSpace):**
- `SCJetVirtualCockpit.cpp` → `f16Layout()` table defines instrument positions
- Eye point: `eye_y = 3` units above aircraft origin
- HUD quad: `x = 5.8..6.0` ahead, `y = 2.0..-0.8`
- MFDs: `x = 6.1..6.2` ahead, `y = -2.5..-4.4`
- Cockpit drawn with `adjustment = (0, -eye_y, 0)`

### 1.2 Godot Cockpit Pipeline

**Loading:** `flight_scene.gd:_setup_cockpit_model()` (line ~3525)
```gdscript
var path: String = COCKPIT_MODELS.get(key, "")  # key = aircraft name (e.g. "F-16DES")
# Falls back to OBJECTS/%s-CKPT.IFF or OBJECTS/%sCKPT.IFF
# Reads OBJS field from FORM:CKPT, loads that model via SCData.model()
```

**Four Cockpit Modes (set via `--cockpit` arg):**
| Mode | Implementation | Description |
|------|----------------|-------------|
| `original` | `cockpit_instruments.gd` | Live 3D gauges inside 3D pit mesh |
| `3d` | `f16_3d_cockpit.gd` | Pure 3D geometry rebuilt from scratch |
| `photo` | `f16_photo_cockpit.gd` | Flat F-16 photo texture on plane |
| `none` | — | HUD-only, no cockpit |

**Camera Rig:** `camera_rig.gd` manages cockpit model attachment:
- `cockpit_model`: 3D pit mesh (from `F16PITXP.IFF`)
- `cockpit_shell`: photo-mode plane (for flat photo cockpit)
- `cockpit_instruments`: live gauge Node3D (child of pit)
- `pilot_node`: procedural leg meshes

**Eye Point Calibration** (`VIRTUAL_COCKPIT.md`):
- Camera default: `(x=0.5, y=0.46, z=0.50)` of pit mesh AABB
- Mouse look sensitivity: `0.20°/px` (was `0.03`, now 6.7× faster)

### 1.3 Manual-Described Cockpit Instruments vs. Implementation

| Manual Item (SC_MANUAL pp. 32–39, VIRTUAL_COCKPIT.md) | Godot Implementation | Status |
|------------------------------------------------------|----------------------|--------|
| **HUD:** Speed tape left (10 kt), Mach + throttle below | `hud.gd` `_draw()` | ✅ Done |
| **HUD:** Altitude tape right (100 ft), MSL line + `>` AGL caret | `hud.gd` | ✅ Done |
| **HUD:** Heading tape bottom, fixed arrow + waypoint `V` | `hud.gd` | ✅ Done |
| **HUD:** G-force (current/max) top-left | `hud.gd` | ✅ Done |
| **HUD:** GEAR/FLAPS/BRAKE top-right | `hud.gd` | ✅ Done |
| **HUD:** Weapons + counts bottom-left, `IN RNG` below | `hud.gd` | ✅ Done |
| **HUD:** R (range), C (closure), D (dist to waypoint) right | `hud.gd` | ✅ Done |
| **HUD:** Pitch ladder + velocity vector center | `hud.gd` | ✅ Done |
| **HUD:** FUEL / STALL / PULL UP / MISSILE WARNING center | `hud.gd` | ✅ Done |
| **HUD:** CCRP pipper/bars for bombing | `ccrp_overlay.gd` | ✅ Done |
| **MFD Left:** Air-to-air radar (20 km), contacts red/blue | `cockpit_instruments.gd` MFD_L | ✅ Done |
| **MFD Right:** Weapons inventory | `cockpit_instruments.gd` MFD_R | ✅ Done |
| **MFD Modes:** DGFT, SRM, MRM, STRF, I-R, CCIP, CCRP | Partial in HUD | ⚠️ Partial |
| **TWI/RAW Scope:** Passive RWR left of HUD | `hud.gd` TWI panel | ✅ Done |
| **Mach number + throttle reading** | Missing | ❌ TODO |
| **Invisible cockpit toggle** (`--cam=2`) | `CameraRig.Mode.NoCockpit` | ✅ Done |

### 1.4 HUD Framebuffer Architecture

`cockpit_instruments.gd:attach_hud()` creates a `SubViewport` (1600×900) → `ViewportTexture` → `QuadMesh` on HUD quad in cockpit coordinates (libRealSpace position: 5.9 units ahead, x -1.22..+1.35, y +2.0..-0.8). In VR, HUD renders to `OpenXRCompositionLayerQuad` for distortion-corrected text.

**Tests:** `hud_layout_test.gd`, `hud_attachment_test.gd`, `f16_3d_cockpit_test.gd`

---

## 2. Mission Waypoints

### 2.1 DOS Waypoint Data Structure

**Mission File:** `MISSIONS/MISN-*.IFF` → `FORM:MISN`

**Key Chunks:**
| Chunk | Content |
|-------|---------|
| `SPOT` | Navigation points: `n × 14 bytes` = `i16 area, i32 x, y, z` (24.8 fixed-point feet, relative to AREA) |
| `PART` slot[3] | Player's route PROG block index (executable: A1 takeoff, A5 fly legs, A2 land) |
| `PROG` | Bytecode: `a5/a6 n` = waypoint at SPOT n, `ab n` = MSGS text for waypoint/radio |
| `MSGS` | Zero-separated waypoint/objective texts |

**Coordinate System:** `i32 24.8 fixed-point feet` (x=east, y=north, z=up, origin=terrain center). Godot: `(x, z, -y) * 0.3048` → meters.

### 2.2 Godot Waypoint Pipeline

**Parsing:** `sc_mission.gd:_parse()` → `spots[]` array (line 142–148)

**Player Route Extraction:** `sc_mission.gd:nav_plan()` (line 207–217)
```gdscript
for ins in block(p.slots[3]):  # player's route block
    if (ins[0] == 0xa5 or ins[0] == 0xa6) and ins[1] < spots.size():
        out.append({"pos": spots[ins[1]], "label": ""})
    elif ins[0] == 0xab and not out.is_empty() and out[-1].label == "":
        out[-1].label = messages[ins[1]]  # MSGS text for this waypoint
```

**Gameplay Route (with radii):** `sc_mission.gd:flight_nav_plan()` (line 227–250)
- Calls `nav_plan()` then `_fill_waypoint_radii()` 
- Radius = largest AREA radius within 3 km horizontal of waypoint
- Fallback: named scenario areas → blank areas → raw SPOTs

**Mission Setup:** `flight_scene.gd:_setup_mission()` (line 370–387)
```gdscript
# Player's route block executes FIRST (line 377–378)
if start.slots[3] >= 0:
    _run_block(start.slots[3], _player_key, true)
# THEN waypoints populated from flight_nav_plan() (line 380–387)
for wp in mission.flight_nav_plan():
    waypoints.append({"name": wp_name, "pos": wp.pos, "radius": radius})
```

⚠️ **BUG (High):** Player route block runs *before* `waypoints` array is populated → first `a5` gets `route_index = -1`. See `CODE_REVIEW_REPORT.md`.

### 2.3 Waypoint Navigation Logic

**Navigation Index:** `nav_index` tracks current waypoint (0-based)

**Arrival Detection:** `_update_nav()` (line 1275+)
```gdscript
if waypoints.is_empty() or nav_index >= waypoints.size() or player.on_ground: return
var wp = waypoints[nav_index]
if player.global_position.distance_to(wp.pos) < wp.radius:  # default 6 km
    _say("Waypoint %s" % wp.name, 4.0)
    nav_index += 1
```

**Route Action Gating** (line 1118–1195):
- `_actions[key]["route_index"]` set when `vm_action` for `a5` starts
- `_update_nav()` only advances past waypoint if `act.route_index == nav_index`
- Ensures scripted legs complete before advancing

**Autopilot Waypoint Follow:** `_autopilot_waypoint()` (line 2485–2515)
- Steers to `waypoints[nav_index].pos`
- Lead turn anticipation when `dist_h < turn_anticipation`

### 2.4 Manual Waypoint Functions vs. Implementation

| Manual Function | DOS Implementation | Godot Implementation | Status |
|-----------------|-------------------|---------------------|--------|
| Waypoint display on HUD (D, R, C) | HUD bottom-right | `hud.gd` `_draw()` | ✅ |
| Waypoint `V` on heading tape | HUD bottom | `hud.gd` | ✅ |
| Waypoint radio calls (`ab` opcode) | PROG `ab n` → MSGS[n] | `vm_message()` → `radio_call()` | ✅ |
| Waypoint arrival triggers scene blocks | PROG `a5` + scene `on_enter` | `_update_nav()` + `_scene_entered` | ✅ |
| Fast travel / waypoint jump | Original: time compression | `--fasttravel` / `--approachjump` | ✅ |

---

## 3. Win/Loss Conditions

### 3.1 DOS Win/Loss Architecture

**Mission Script (PROG VM):**
- Register 0 (`14 0`) = mission success flag (1 = accomplished, 0 = failed)
- Register 1 = reward money
- Registers 2–5 = conditions for GAMEFLOW effects `25`, `27`–`29`
- `0f 1` = `SET_EXIT_CODE` success, `0f 0` = failure
- Radio "Mission accomplished" / "Mission failed" texts also checked

**Mission Result File:** `misn2op.iff` written by STRIKE.EXE, read by OPTTEST.EXE
| Field | Meaning |
|-------|---------|
| `EXIT` | 5 = aborted, 1 = success, other = failure |
| `WPNS` | Remaining weapons replace campaign stock 1:1 |
| `JETS` | Planes lost (total increments, 500K$ each deducted) |
| `STAT` | Registers 0–5 (0=success, 1=reward, 2–5=conditions) |
| `KILL` | Player air/ground kills |
| `DIED` | Wingmen lost (indices into pilot array) |
| `SCOR` | Score added |

**Campaign Win/Loss (GAMEFLOW):**
- `planes_lost > 16` (MAX_PLANES_LOST) → game over `0xfe` ("too many planes lost")
- `cash < 0` → game over `0xff` ("out of money")
- Effect `1d` triggers end-campaign sequence

### 3.2 Godot Win/Loss Implementation

**Mission End Detection:** `flight_scene.gd:_end_mission(reason)` (line ~2600)
```gdscript
func _end_mission(reason: String) -> void:
    mission_over = true
    var report = campaign_report(reason)
    mission_result.emit(report)
```

**Campaign Report:** `flight_scene.gd:campaign_report()` (line ~3860–3920)
```gdscript
func campaign_report(reason: String) -> Dictionary:
    var regs := _vm_globals.duplicate()
    # Register 0 from SET_EXIT_CODE (0f) or radio text detection
    # Registers 2-5 from VM globals
    return {
        "ok": success,
        "regs": regs,
        "jets_lost": jets_lost,
        "mechanic_field": mechanic_field,
        "kills_air": kills_air,
        "kills_ground": kills_ground,
        "weapons": remaining_weapons,
        "wingmen_lost": wingmen_lost,  # count
        "score": score,
    }
```

**Campaign Application:** `campaign.gd:apply_report()` (line 214–250)
```gdscript
var ok: bool = int(regs.get(0, 0)) != 0 if regs.has(0) else bool(r.get("ok", false))
cash += int(regs.get(1, 0)) & 0xffff  # reward
cash -= plane_costs  # 500K per plane lost
# wingmen_lost marks pilots[1..died] as lost (status=2)
score += int(r.get("score", 0))
return 1 if ok else 2  # 1=success, 2=failure, 0=aborted
```

**GAMEFLOW Conditions:**
- `20 n` = mission n succeeded (reads `results[n] == 1`)
- `25` = last mission register 2 ≠ 0
- `27`–`29` = last mission registers 3–5 ≠ 0
- `1d` = game over check (`planes_lost > 16` or `cash < 0`)

### 3.3 Manual Win/Loss Conditions vs. Implementation

| Manual Description | DOS Trigger | Godot Implementation | Status |
|--------------------|-------------|---------------------|--------|
| Mission accomplished | PROG `0f 1` + radio text | `_vm_globals[0x0f]` or radio "mission accomplished" | ✅ |
| Mission failed | PROG `0f 0` + radio text | `_vm_globals[0x0f]` or radio "mission failed" | ✅ |
| Campaign game over (planes) | `planes_lost > 16` | `campaign.gd` effect `1d` | ✅ |
| Campaign game over (money) | `cash < 0` | `campaign.gd` effect `1d` | ✅ |
| Wingman death tracking | `misn2op.iff DIED` | `apply_report()` marks `pilots[1..died]` | ⚠️ Index assumption bug |
| Weapon stock persistence | `WPNS` replaces stock | `apply_report()` merges `weapons` dict | ✅ |
| Economy (cash/overhead/purchases) | `STAT/CHNG` in GAMEFLOW | `campaign.gd` economy functions | ✅ |

---

## 4. Mission Cutscenes

### 4.1 DOS Cutscene Architecture

**Three Cutscene Types (GAMEFLOW effects):**
| Effect | Type | Description |
|--------|------|-------------|
| `02 n` | MIDn | Mission intro/briefing video (MID1 = campaign opening) |
| `08 n` | ESTn | Establishing shot (landscape/panorama) |
| `12 n` | TRANSn | Transport animation (map movement) |

**Original Engine:** No video files. Renders 320×200 indexed SHP shapes (Wing Commander RLE), copies buffers, fills rects, swaps VGA palettes. Audio = `VOCLIST.TRE` VOC clips.

**Cutscene Scripts:** `GAMEFLOW/CONV.PAK` conversations (briefing/debrief) + `MIDGAMES/*.IFF` for MID/EST/TRANS sequences.

### 4.2 Godot Cutscene Pipeline (Two-Tier)

**Tier 1: Runtime Playback (Production)**
```
tools/cutscenes/trace_mid.py
    → Runs OPTTEST.EXE in unicorn emulator
    → Hooks MID/EST/TRANS entry points
    → Logs timestamped presentation list: draw, sdraw, copy, fill, pal, table, voice
    → Shape refs identified by SHP bytes MD5 → only archive refs stored
    → Output: game/data/cutscenes/mid1.json (844 KB), trans0.json, est0..17.json
```

**Tier 2: Godot Playback**
```
game/scripts/ui/cutscene_vm.gd
    → Reads JSON presentation list at runtime
    → Decodes SHP from player's install via sc_shape.gd
    → Keeps buffers 8-bit, converts via current palette in shader
    → Preserves palette fades & stereo rendering
```

**Cutscene Player:** `cutscene_player.gd` orchestrates MID/EST/TRANS + music.

**Music in Cutscenes:**
- MID sequences have `music` op in timeline
- EST/TRANS don't → fallback `MIDGAMES/AMUSIC.PAK` entry 2
- `cutscene_audio_test.gd` verifies music on every path

### 4.3 Conversation System (Briefing/Debrief)

**Format:** `GAMEFLOW/CONV.PAK` → one LZW-packed entry per conversation

**Opcodes (sc_conversation.gd):**
| Op | Meaning |
|----|---------|
| `00` | Wide-shot background |
| `01`/`02` | Actor in wide shot / actor speaks |
| `03` | Close-up (mood, background, pos, voice, text) |
| `04` | Same speaker continues |
| `0a` | Caption/narration |
| `0b`/`0c` | Yes/no question (jump offset) |
| `0e` | Briefing marker (links to mission) |
| `0f` | Choose wingman ($W substitution) |

**Godot Player:** `conversation_player.gd`
- Renders to `SubViewport` with original 320×200 aspect
- Mouth animation: frames 2–11 from CONVSHPS.PAK
- Eye blink: frame 12, hair: frame 1, clothes: frame 34
- Voice: `VOCLIST.TRE` → `F:<voc>.VOC` (LZW decode via LZW.gd)
- TO adds `CONV2.PAK`, `CONVSHP2.PAK`, `TOMIDVOC.PAK`

### 4.4 Manual Cutscene Functions vs. Implementation

| Manual Function | DOS Implementation | Godot Implementation | Status |
|-----------------|-------------------|---------------------|--------|
| MID briefing videos | `02 n` → OPTTEST overlay | `cutscene_vm.gd` + `midN.json` | ✅ |
| Establishing shots | `08 n` | `cutscene_vm.gd` + `estN.json` | ✅ |
| Transport animations | `12 n` | `cutscene_vm.gd` + `transN.json` | ✅ |
| Briefing conversations | `00 n` (conv) + `0e` marker | `conversation_player.gd` | ✅ |
| Debrief conversations | Post-flight `00`/`02`/`08` | Same player, auto-advance in headless | ✅ |
| Wingman selection | `0f` in conv | `conversation_player.gd` button UI | ✅ |
| Voice playback | `VOCLIST.TRE` VOC | `Voc.to_stream()` + `AudioStreamPlayer` | ✅ |
| Palette fades | VGA palette writes | Shader palette uniform + timeline `pal` ops | ✅ |

**Test Coverage:** `conversation_test.gd` (audits all CONV.PAK entries, whitelists known missing VOC `2AI437`), `cutscene_audio_test.gd`.

---

## 5. How to Read & Use DOS Data in Godot

### 5.1 SCData Virtual Filesystem

**Mount:** `SCData.auto_mount()` or `SCData.mount("C:/AI_Projektit/SC-REFORGED")`

**Key Methods:**
```gdscript
SCData.has("OBJECTS/F-16DES.IFF")           # bool
SCData.read("MISSIONS/MISN-1A.IFF")         # PackedByteArray
SCData.mission("MISSIONS/MISN-1A.IFF")      # sc_mission.gd instance
SCData.radio("PILOT")                       # {speaker, msgs{}, spch}
SCData.radio_voice("PILOT", 5)              # AudioStreamWAV or null
SCData.terrain("RHODEI")                    # sc_terrain.gd instance
SCData.model("OBJECTS/F16PITXP.IFF")        # RealSpaceModel instance
SCData.palette("PALETTE/PALETTE.IFF")       # PackedColorArray[256]
SCData.missions()                           # [{file, name, area}]
```

### 5.2 Mission Data Access Pattern

```gdscript
var mission = SCData.mission("MISSIONS/MISN-1A.IFF")
var player_part = mission.player_part()
var waypoints = mission.flight_nav_plan()      # [{pos, label, radius}]
var spots = mission.spots                      # [Vector3] all SPOTs
var cast = mission.cast                        # actor names
var messages = mission.messages                # MSGS texts
var route_block = mission.block(player_part.slots[3])  # PROG bytecode
```

### 5.3 Cutscene Data Access

```gdscript
# Runtime: JSON lists in game/data/cutscenes/
var mid1 = load("res://data/cutscenes/mid1.json")  # Array of {op, time, args...}

# Conversations:
var conv_steps = SCConversation.parse(SCData.read("GAMEFLOW/CONV.PAK")[conv_index])
# conv_steps = [{op, ...}, ...] with byte positions for jumps
```

### 5.4 Terrain & Object Models

```gdscript
var terrain = SCData.terrain("MAURITAN")  # sc_terrain.gd
terrain.height_at(x, z)  # meters

var model = SCData.model("OBJECTS/F-16DES.IFF")  # RealSpaceModel
model.build_mesh(palette, smooth)  # returns ArrayMesh
```

---

## 6. Verification Checklist: Manual-Described Functions

Based on `ORIGINAL_MANUAL_COCKPIT.md` (summary of actual Strike Commander User Manual pp. 32–39) and game mechanics docs:

### 6.1 Cockpit Instruments ✅

| Function | Implemented | Test |
|----------|-------------|------|
| HUD speed/altitude/heading tapes | ✅ | `hud_layout_test` |
| Pitch ladder + velocity vector | ✅ | `hud_layout_test` |
| G-force (current/max) | ✅ | `hud_layout_test` |
| GEAR/FLAPS/BRAKE indicators | ✅ | `hud_layout_test` |
| Weapons inventory + IN RNG | ✅ | `hud_layout_test` |
| R/C/D (range/closure/dist-to-waypoint) | ✅ | `hud_layout_test` |
| FUEL / STALL / PULL UP / MISSILE WARNING | ✅ | `hud_layout_test` |
| CCRP bombing pipper/bars | ✅ | `ccrp_overlay.gd` + tests |
| TWI/RAW scope (passive RWR) | ✅ | `hud.gd` TWI panel |
| MFD left: air radar (20 km) | ✅ | `cockpit_instruments.gd` |
| MFD right: weapons | ✅ | `cockpit_instruments.gd` |
| Mach number + throttle reading | ❌ | TODO |
| Invisible cockpit toggle | ✅ | `--cam=2` |

### 6.2 Waypoint Navigation ✅

| Function | Implemented | Test |
|----------|-------------|------|
| Waypoint display on HUD (D/R/C) | ✅ | `hud_layout_test` |
| Waypoint `V` on heading tape | ✅ | `hud_layout_test` |
| Waypoint arrival triggers scenes | ✅ | `waypoint_test`, `waypoint_approach_test` |
| Waypoint radio calls (`ab` opcode) | ✅ | `vm_test` |
| Autopilot follows waypoints | ✅ | `autopilot_spot_route_test` |
| Fast travel / waypoint jump | ✅ | `--fasttravel` |

### 6.3 Mission Win/Loss ✅

| Function | Implemented | Test |
|----------|-------------|------|
| Mission success detection (register 0) | ✅ | `vm_test` (`0f 1`) |
| Mission failure detection | ✅ | `vm_test` |
| Radio "Mission accomplished" detection | ✅ | `flight_scene.gd:vm_message()` |
| Campaign economy (cash/overhead/purchases) | ✅ | `campaign_test`, `economy_test` |
| Plane loss tracking (500K$ each) | ✅ | `apply_report()` |
| Weapon stock persistence (WPNS) | ✅ | `apply_report()` |
| Wingman death tracking | ⚠️ | Index assumption bug |
| Game over conditions (planes/money) | ✅ | `campaign.gd` effect `1d` |

### 6.4 Cutscenes & Conversations ✅

| Function | Implemented | Test |
|----------|-------------|------|
| MID briefing videos | ✅ | `cutscene_audio_test` |
| EST establishing shots | ✅ | `cutscene_audio_test` |
| TRANS transport animations | ✅ | `cutscene_audio_test` |
| Briefing conversations | ✅ | `conversation_test` |
| Debrief conversations | ✅ | `conversation_test` |
| Wingman selection dialog | ✅ | `conversation_player.gd` |
| Voice playback (VOC) | ✅ | `radio_voice()` |
| Palette fades | ✅ | `cutscene_vm.gd` shader |

### 6.5 Campaign Flow ✅

| Function | Implemented | Test |
|----------|-------------|------|
| Base screen hotspots | ✅ | `base_screen.gd` |
| Loadout screen | ✅ | `loadout_test` |
| Weapon catalog / ordering | ✅ | `economy_test` |
| Ledger / Kill board | ✅ | `campaign_test` |
| Save/Load | ✅ | `campaign_test` |
| Stage progression | ✅ | `campaign_test` |

---

## 7. Known Gaps & Bugs (from Code Review)

| Severity | Issue | File | Fix Status |
|----------|-------|------|------------|
| **High** | Autopilot landing never triggers (stale `_actions`) | `flight_scene.gd:2159` | ❌ Open |
| **High** | First `a5` gets `route_index = -1` | `flight_scene.gd:377-380` | ❌ Open |
| **Medium** | Aircraft ground-pin snaps at cliffs | `aircraft.gd:248` | ❌ Open |
| **Medium** | `0x26` GAMEFLOW music routed wrong | `campaign.gd:459` | ❌ Open |
| **Medium** | 3D-pit gauges occluded (depth test) | `cockpit_instruments.gd` | ❌ Open |
| **Medium** | `music.stop()` blocks main thread | `music.gd` | ❌ Open |
| **Low** | Wingmen index assumption in `apply_report` | `campaign.gd:242` | ❌ Open |
| **Low** | Dead `prepared_target` VM state (B3-B5) | `mission_vm.gd` + host | ❌ Open |
| **Low** | `sc_conversation` unknown-byte behavior | `sc_conversation.gd` | ❌ Open |
| **Low** | `sc_midgame` palette/shape alignment | `sc_midgame.gd` | ❌ Open |

---

## 8. Running the Game & Tests

**Requirements:** Original Strike Commander CD-ROM Edition (GOG) at `C:/AI_Projektit/SC-REFORGED` or set `$env:SC_GAME_DIR`

**Launchers:**
```powershell
# Flat demo flight
.\Kaynnista_Flat.bat --auto=flight --cockpit=3d --cam=1

# Campaign
.\Kaynnista_Flat.bat --auto=campaign

# VR (requires headset + OpenXR runtime)
.\Kaynnista_VR.bat

# Headless test suite
.\Aja_Testit.ps1 -Taydet 0 -Only flight_test,vm_test,campaign_test
```

**Key Test Files:**
- `game/tests/flight_test.gd` — full mission MISN-1A autopilot
- `game/tests/vm_test.gd` — PROG VM opcode coverage
- `game/tests/campaign_test.gd` — GAMEFLOW + economy
- `game/tests/hud_layout_test.gd` — HUD element positions
- `game/tests/cockpit_windows_test.gd` — MFD/windows/modes
- `game/tests/conversation_test.gd` — all CONV.PAK entries
- `game/tests/cutscene_audio_test.gd` — music on all cutscene paths

---

## 9. References

- `docs/VIRTUAL_COCKPIT.md` — Cockpit implementation details
- `docs/ORIGINAL_MANUAL_COCKPIT.md` — Manual instrument reference
- `docs/PROG_VM.md` — Mission script VM opcode table
- `docs/GAMEFLOW_VM.md` — Campaign effect table
- `docs/CUTSCENE_VM.md` — Cutscene pipeline
- `docs/SC_MANUAL.txt` — Original manual text (magazine format)
- `docs/CONTENT_PARITY_1TO1.md` — 1:1 parity tracking
- `docs/MISN-1A_TAPAHTUMAKETJU.md` — MISN-1A event chain
- `docs/tehtavat/MISN-1C.md` — MISN-1C structural analysis
- `CODE_REVIEW_REPORT.md` — Latest code review findings

---

*Analysis based on Godot remake source at commit `ea193c4` and DOS game data at `C:/AI_Projektit/SC-REFORGED`. All original game assets read on-demand via `SCData` autoload; no copyrighted data stored in repo.*