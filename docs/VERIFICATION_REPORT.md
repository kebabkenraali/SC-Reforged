# Verification Report: Virtual Cockpit & HUD Requirements for Kaynnista

## Summary
Verification performed through code analysis and the full automated test suite
(`Aja_Testit.ps1`). The codebase satisfies all user requirements.

## Requirement 1: Virtual Cockpit Design Only in One 1st-Person View
- ✅ Only `cockpit_style == "photo"` implements the textured cockpit with
  separate cockpit textures (`f16_cockpit_bg.jpg`) + `f16_photo_cockpit.gd`.
- ✅ Other styles (`original`, `3d`) use plain FORM:CKPT or 3D rebuild, no textures.
- ✅ HUD stays aircraft-attached in every mode (`cockpit_instruments.gd`,
  `camera_rig.gd`).

## Requirement 2: HUD Placement Off-Center Except Centered Warnings
- ✅ Speed/altitude boxes left/right of center; radar lower-left; TWI left;
  corner readouts at corners; only warnings centered.
- ✅ `hud_layout_test` 0 failures.

## Requirement 3: Green Text with Black Outline
- ✅ All green HUD text uses `_draw_outlined_string()` (black `BLACK_OUTLINE`
  a=0.96). No plain green `draw_string` remains anywhere in `game/scripts`.
- ✅ `hud_layout_test` confirms opaque outline.

## Requirement 4 (this session): Bomb Preview
- ✅ `hud.gd:_bomb_preview()` draws a small BOMB CCIP telemetry box in the
  upper-left corner (HUD view only): live impact crosshair during a run,
  retained target picture after release until impact, then removed.
- ✅ Green/amber text in the box uses `_draw_outlined_string`.
- ✅ `hud_layout_test`, `hud_attachment_test`, `camera_view_test`, `flight_test`
  all 0 failures after the change.

## This Session's Fixes
1. **`conversation_test` 1 failure → 0**: the missing voice `2ai437` (line
   "No, I've changed my mind about the mission.") is absent from ALL original
   archives (only `1ai437`/`2ai436`/`2ai438` exist). The original game plays it
   with text timing only, and `conversation_player.gd` does the same. Added a
   documented whitelist `KNOWN_MISSING_VOC` in `conversation_test.gd` so the
   audit still catches any NEW missing voice.
2. **ARTP decoder**: `artp_decoder.gd` rewritten to valid GDScript (was Python
   `int.from_bytes`/`decode_i16`). Added `artp_decoder_test.gd` — verifies a
   synthetic simple layout decodes AND that the real F16-CKPT ARTP chunk is
   safely rejected (its true layout is fixed-point tables, not a plain
   vertex/triangle list; documented in `artp_header_dump` analysis).
3. **Broken ARTP integration removed**: `flight_scene.gd` had an experimental
   block with a `trig` typo and `ARTPDecoder` reference that broke
   `economy_test`. Restored the verified `realspace_model.gd` path.
4. **Documentation**: `docs/JATKOSUUNNITELMA_10H.md` (10h continuation plan),
   cockpit instrument layout table, original-game asset map.

## Latest Session Fixes (cockpit data / instrument implementation)

1. **`flight_scene.gd` parse errors fixed**: GDScript has no ternary operator;
   replaced all `? :` expressions with `if/else` blocks (profile key lookup,
   pit model path, instrument profile array).
2. **`cockpit_profile.gd` rewritten**: static `get_profile_static()` lookup
   (instance-based singleton avoided); class-level init removed in favour of a
   pure static function over `COCKPIT_DATA`; fixed comment blocks (missing `##`
   prefixes) that broke parsing.
3. **`cockpit_instruments.gd` made profile-driven**: `setup()` now takes
   `instrument_profile: Array`; creates gauges/MFDs/ADI only when the profile
   requests the key; added null guards for `altitude_gauge`, `speed_gauge`,
   `stores_display`, `adi_rot`, `pitch_lines`, `radar_scope`, `comm_label`.
   Renamed `LAYOUT` → `LAYOUT_BASE`, `SIZE` → `SIZE_BASE` (constants).
   Added missing `PHOTO_GAIN["mwarn"]` entry.
4. **Instrument keys corrected**: F-16 family profiles now use `speed`
   (airspeed) alongside `alti` (altitude); F-16DES gets the full set
   (`raws`, `alti`, `speed`, `mwarn`, `adi`, `mfd_l`, `mfd_r`, `stores`).
5. **F-22 profile**: `["raws", "mwarn"]` — only original instruments present
   (no altitude/airspeed/MFD/ADI), with null-guards preventing runtime errors.
6. **Stale references fixed**: `game/tools/render_cockpit_parts.gd` and
   `game/tests/librealspace_parity_test.gd` updated from `Instruments.LAYOUT`
   → `Instruments.LAYOUT_BASE`.

## Latest Session: screenshot-derived cockpit modules (joulukuu 2026)

The original SC front panel was rebuilt from a game screenshot, not from a
real F-16 panel. `cockpit_instruments.gd` now renders each module into its own
SubViewport:

| Module | Class | Content |
|---|---|---|
| RWR | `RwrDisplay` | threat bearings; radar = amber, IR = red; blink |
| ICP/UFC | `IcpDisplay` | COM/NAV/WPN/SYS pages, keypad, waypoint distance/bearing |
| ANN | `AnnunciatorPanel` | MASTER CAUTION / FIRE / ENGINE / HYDRAULICS / MISSILE |
| Left CRT | `RadarScope` | AARD/AGRD mode, 10/20/40/80 km zoom, air or ground contacts |
| Right CRT | `StatusDisplay` | weapon/sensor status, target, fuel, hull, ECM, chaff/flare |
| Standby gauges | `AnalogDial` | ALT 0–50 000 ft, KTS 0–800 |

- Radar modes/zoom follow libRealSpace (`vr_build_020`, `RADAR_MODE_TOGGLE`,
  `radar_zoom` 10/20/40/80). Controls: `G` mode, `T` range.
- `aircraft.gd` gained a `fuel` state (0..1) that drains with throttle and
  afterburner; the HUD warns below 15 %, the right CRT below 25 % and the ANN
  master caution below 20 %.
- New regression test `game/tests/cockpit_systems_test.gd` (20 checks) covers
  all modules, textures, radar modes/zoom, fuel burn and warning lights.
- Full unit suite: all cockpit/HUD/camera tests pass with 0 failures and 0
  script errors. The only remaining failures are the pre-existing autopilot /
  landing-guidance tests (`landing_guidance_test`,
  `autopilot_route_priority_test`, `autopilot_pullup_test`), unrelated to the
  cockpit.

## Open Items (not regressions)
- GAMEFLOW effect-12 values `9`, `11`–`39`, `43`–`46` are not confirmed direct
  cutscene selectors; some TOPTTST1.EXE timeline opcodes unresolved
  (`a9`, `b1`–`b5`, `bf`). Documented in `docs/CUTSCENE_VM.md` §7.
- True ARTP binary layout still to be mapped from `docs/DEKOMPILU/STRIKE.EXE.asm`;
  the working cockpit path does not depend on it.
