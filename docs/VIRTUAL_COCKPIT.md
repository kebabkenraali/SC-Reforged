# Virtual Cockpit Implementation

## Overview
The virtual cockpit system in Strike Commander Reforged allows players to customize their cockpit view based on aircraft type. This document describes the implementation details and verification process.

## Aircraft-Specific Profiles
Each aircraft profile defines:
- Which cockpit template file to use (F16-CKPT, F22-CKPT, etc.)
- Which instrument types are available (RAWS, ALTI, AIRS, MWRN, ADI, etc.)
- Whether a 3D pit mesh exists (F16 has F16PITXP, F22 has F22PIT)

### F-16 Profile
- Full set of instruments: RAWS, ALTI, AIRS, MWRN, ADI, MFD_L, MFD_R
- 3D pit mesh: F16PITXP.IFF

### F-22 Profile
- Limited set of instruments: RAWS, MWRN (no ALTI, no AIRS)
- 3D pit mesh: F22PIT.IFF

## Implementation Details

### Profile Loading
The cockpit profile is loaded dynamically based on aircraft display name:
```gdscript
var key := player.display_name.to_upper()
var profile = preload("res://scripts/game/cockpit_profile.gd").get_profile_static(key)
```

### Instrument Setup
The cockpit instruments system uses data-driven configuration:
- Layout positions defined in `LAYOUT_BASE`
- Instrument sizes defined in `SIZE_BASE`
- Instrument visibility controlled by profile contents
- Profile filtering ensures only relevant instruments are created

### 3D Cockpit Implementation
The 3D cockpit is built from clean geometry rather than photographic elements:
- All instruments are textured quads with proper bevels
- Positioning follows real aircraft layout (6 units ahead of eye)
- MFD positions calibrated for ±2.1 lateral placement
- Radar scope positioned at aircraft center

### Screenshot-derived SC front panel modules
The original Strike Commander cockpit (captured screenshot) is not a real
F-16 panel. `cockpit_instruments.gd` mirrors its modules, each rendered into
its own SubViewport and mapped onto a quad:

| Module | Class | Position / face | Content |
|---|---|---|---|
| Threat overlay | drawn inside `RadarScope` | merged into the round scope | incoming missiles (red diamonds) and radar emitters (amber) on their bearing |
| ICP/UFC | `IcpDisplay` | `comm` strip under the HUD | COM/NAV/WPN/SYS pages, keypad, waypoint data |
| ANN | `AnnunciatorPanel` | `mwarn` panel above HUD | MASTER CAUTION / FIRE / ENGINE / HYDRAULICS / MISSILE |
| Left CRT | `RadarScope` | round `raws` scope | AARD/AGRD mode, 10/20/40/80 km zoom, contacts |
| Right CRT | `StatusDisplay` | `mfd_r` | weapon/sensor status, target, fuel, hull, ECM, countermeasures |
| Standby gauges | `AnalogDial` | `alti` / `speed` | ALT 0–50 000 ft, KTS 0–800 |

Controls: `G` toggles radar AIR/GROUND (libRealSpace `RADAR_MODE_TOGGLE`),
`T` cycles the range 10/20/40/80 km (libRealSpace `radar_zoom`).

### Radar scope placement (from the original data)
The original game draws the RAWS scope as a 2D overlay at the coordinates in
`FORM:INST:RAWS:INFO`: **F-16 x=84 y=112**, **F-22 x=139 y=104** on a 320x200
screen, with the NORM shape size decoded from the IFF (**36x32** F-16,
**43x32** F-22). The live radar is anchored to the same normalized screen
position on the HUD plane, so it sits inside the round scope painted on the
pit at the pilot's left (F-16) or nearly centred (F-22). `tools/dump_ckpt_raws.gd`
prints these values from the player's own data.

### Armament selection
The armament screen (stores MFD) lists only carried stores and highlights the
one selected with the weapon-select key; the HUD stores line shows only that
weapon with its remaining rounds. `G`/`T` still control the radar mode/range.

### Pilot-approved layout
The layout approved by the pilot in the in-game editor (Num 5 / Num 7) on
7.12.2026 is baked in as `APPROVED_LAYOUT` in `cockpit_instruments.gd` for the
F-16 3D pit: it survives a lost `settings.cfg`, while the editor's saved layout
still overrides it at runtime. The editor now recognises every `face_*`
display (radar, ALT, KTS, MFDs, comm, ADI, MWRN) and moving one also moves its
bezel plate and value/title labels.

### Per-aircraft layout and depth order
- **F-16** uses `LAYOUT_BASE` (libRealSpace `f16Layout`); **F-22** uses
  `LAYOUT_F22` (libRealSpace `f22Layout`): its RWR is nearly centred and
  closer to the eye, and it has no ALT/KTS/COMM instruments (no labels are
  created for them either).
- The bezel backing plate is BEHIND the instrument face (further from the
  pilot, `-Z`) and has a lower render priority (120 < face 124 < labels 126),
  so the screen contents are never hidden by their own background.
- The standby ADI has its own centre-panel position (never the radar scope)
  and its horizon rotates opposite to the aircraft bank, as in the 3D pit.

Fuel is part of the aircraft state (`aircraft.gd: fuel`, 0..1): it burns with
throttle and afterburner, the HUD warns below 15 %, the right CRT below 25 %
and the ANN lights the master caution below 20 %.

## Verification Process

### Test Coverage
- **Cockpit Test**: Verifies all 24 flyable aircraft load correctly
- **Cockpit Systems Test**: RWR / ICP / ANN / status CRT / radar modes + zoom,
  fuel burn and warning lights (`game/tests/cockpit_systems_test.gd`)
- **F-16 3D Cockpit Test**: Validates 3D cockpit attachment and functionality
- **Editor Test**: Ensures instrument editor functions properly

### Validation Results
- All cockpit tests pass with zero script errors
- F-16 and F-22 cockpits both function correctly
- Instrument visibility matches profile specifications
- 3D cockpit positioning matches real aircraft layout

## Documentation
See also:
- docs/FLYABLE_COOCKPIT_ASSETS.md - Asset specifications
- docs/10H_DATAN_JA_COCKPITIN_TOTEUTUS.md - Implementation plan

## Status
✅ All cockpit tests pass
✅ F-16 3D cockpit verified
✅ F-22 cockpit verified
✅ Instrument editor functional
✅ Documentation updated