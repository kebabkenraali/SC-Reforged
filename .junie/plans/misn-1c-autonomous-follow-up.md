---
sessionId: session-261130-131620-16ju
---

# Requirements

### Goal
Continue the MISN-1C investigation locally within the 10-hour work window. First fix the confirmed `vm_destroy()` script error, then investigate the C-130 A2/SPOT 5 landing as a separate issue. Prefer headless runs; keep screenshots and any MP4 local.

### Scope and acceptance
- No internet access, downloads, pushes, or other remote operations. Use the local game data at `C:\AI_Projektit\SC-REFORGED` only.
- The user chose a diff audit before implementation. The current inventory is 54 modified tracked files and 150 untracked files (204 status entries total), with no staged changes; the tracked diff reports 2,012 insertions and 553 deletions. The content audit is not yet complete and the safe baseline commit boundary is unknown. Preserve all existing changes; do not edit source until the audit establishes a safe baseline under `AI_INSTRUCTIONS.md`. If no safe boundary can be established, stop before code changes and do not commit an ambiguous set.
- Acceptance target: the MISN-1C required sequence and debrief succeed in three runs without GDScript errors. If the time limit prevents this, report the last verified step and the remaining blocker.
- Run the 74-mission matrix and capture visual evidence only if time permits; distinguish complete from partial reports and do not promise every mission will pass.

# Technical Design

### Current implementation
- `game/scripts/game/flight_scene.gd::vm_destroy()` checks that the part is alive and has `damage()`, then unconditionally writes `n.god_mode = false`. `game/scripts/game/aircraft.gd` defines `god_mode`; `game/scripts/game/ground_object.gd` has `damage()` but not that property, matching the runtime error in the MISN-1C log.
- `flight_scene.gd` already has a large pre-existing diff (about 849 added lines), much of it unrelated flight logic. The repository has 54 tracked changes and 150 untracked files; names alone are not sufficient to classify these changes as safe to commit. `git diff --check` reports trailing whitespace in `game/scripts/ui/base_screen.gd` at lines 207, 213, and 229.
- `SUUNNITELMA.md` identifies the C-130 landing/mission flag as unresolved: flag 3 is not set and the action does not hand off to landing autopilot. Treat this independently from the `vm_destroy()` error.
- Existing flight reports are from different runs: `tmp/step2_matrix_final.csv` is partial (60/74: 7 success, 16 incomplete, 22 failed, 15 NO_RESULT); `tmp/all_flights_results.csv` is an older complete 74/74 run (9 success, 16 incomplete, 38 failed, 11 NO_RESULT). Preserve both.
- `Aja_Testit.ps1` is the project test runner and already registers `prog_ops_test.gd` and `mission_end_to_end_test.gd`; there is no direct `vm_destroy()` regression test. Tests use Godot `SceneTree` scripts. `game/tools/real_playtest.gd` captures visible gameplay, while headless `--shot` is unsupported. `tools/cutscenes/render_mp4.py` is for cutscenes, not gameplay frames; use the available local ffmpeg for a gameplay-frame sequence. `shots/` and `tmp/` are ignored.

### Implementation approach
- First perform a content-level audit of tracked and untracked changes, preserving the worktree. Only make a local baseline commit from a clearly reviewed, safe subset, following `AI_INSTRUCTIONS.md`; exclude original game text/data, screenshots, test output, generated artifacts, and ambiguous files. If a safe boundary cannot be established, pause before source changes rather than guess.
- Make the smallest type-safe `vm_destroy()` change: only write `god_mode` for objects that support it, while still invoking `damage()` for aircraft and ground objects. Add a focused runtime regression covering both object kinds using the existing `SceneTree` test conventions and register it in `Aja_Testit.ps1` if it is a separate test.
- Diagnose the C-130 PROG chain, SPOT 5 condition, landing/rollout completion, and flag 3 before changing autopilot behavior. Make only a log-supported fix and preserve the mission's real success requirement.
- Preserve prior reports, write each new run to a distinct `tmp/` path, and compare like-for-like mission sets. Attempt visible screenshots/video only after headless acceptance; do not use `--shot` in headless mode.

### Risks
The existing broad `flight_scene.gd` diff complicates both the safe commit boundary and attribution of regressions. The `vm_destroy()` error does not by itself explain the C-130 landing. The mission matrices are from different runs and one is incomplete, so compare only matching mission sets and reporting conventions.

# Testing

### Validation
- Before running `Aja_Testit.ps1 -Taydet 0`, archive its existing fixed-path logs under `tmp/testit/` to a uniquely named `tmp/` directory; the runner has no report-path option. Preserve the fresh baseline logs separately after the run.
- In a focused headless regression, confirm that destroying a ground object does not access a missing `god_mode` property and destroying an aircraft preserves the intended protection bypass.
- Run MISN-1C with `--ap_debug`; inspect the PROG/C-130 state, SPOT 5 condition, flag 3, player landing, debrief, and script-error logs. Require three complete successful runs for acceptance.
- Run the focused regression and `Aja_Testit.ps1 -Taydet 0`; expand to the full test suite and `Aja_Kaikki_Lennot.ps1` only if time permits. Compare the same mission set; timeouts and unrun flights are not successes.
- Capture visible gameplay frames only in a windowed run and assemble a local MP4 with local ffmpeg. Verify start, flight, and debrief frames plus video existence and duration; label incomplete evidence accurately.
- Update `SUUNNITELMA.md` and `docs/tehtavat/MISN-1C.md` only with verified results. Finish with `git diff --check` and a local post-change commit only after reviewing the committed content; never upload original data or test artifacts.

# Delivery Steps

### ! Step 1: Audit the worktree and establish a safe baseline
The tracked and untracked changes are classified without data loss, and source edits begin only after a safe baseline is established.
- Review the content of all 54 tracked changes and 150 untracked files; classify source, tests, tools, documentation, screenshots, generated files, and original-game-derived material.
- Preserve existing reports; treat `tmp/step2_matrix_final.csv` (60/74) and `tmp/all_flights_results.csv` (74/74) as separate runs.
- Record the existing whitespace findings and files that must not be committed. Do not stage broadly, delete, or overwrite ambiguous changes.
- `Aja_Testit.ps1` writes to fixed filenames under `tmp/testit/`; archive any existing logs to a unique `tmp/` directory before the lightweight headless baseline, then preserve the baseline output separately.
- Create a local baseline commit only from a reviewed, safe scope. If `flight_scene.gd` ownership or commit boundaries remain unclear, stop before source edits and do not guess.

### * Step 2: Fix `vm_destroy()` and add regression coverage
`vm_destroy()` safely handles aircraft and ground objects, with a headless regression proving both paths.
- Make a minimal type-safe change in `game/scripts/game/flight_scene.gd::vm_destroy()`; access `god_mode` only when supported while retaining `damage()` for both target types.
- Add focused aircraft and ground-object runtime cases following the `SceneTree` test conventions in `game/tests/`, and register the test in `Aja_Testit.ps1` if needed.
- Run the focused test and `Aja_Testit.ps1 -Taydet 0`; verify the script error is gone and aircraft protection bypass behavior is preserved.
- Keep this change isolated and commit locally only after its tests pass and the commit contents are reviewed.

###   Step 3: Diagnose and resolve the MISN-1C C-130 condition
The C-130 A2/SPOT 5 chain and MISN-1C flag/debrief either work or have a reproducible blocker isolated.
- Run MISN-1C headlessly with `--ap_debug`, tracing the player's and C-130's PROG actions separately.
- Check the SPOT 5 requirement, C-130 landing/rollout completion, flag 3, and player debrief condition before changing autopilot code.
- Make only a log-supported targeted fix and test that preserves the mission's actual success requirement.
- Repeat the mission three times into a new `tmp/` report; accept only the correct debrief with no GDScript errors.

###   Step 4: Validate regressions, mission matrix, and local visual evidence
The fixes are validated, comparable reports are preserved, and local visual evidence is captured if time permits.
- Run the full `Aja_Testit.ps1` suite and `Aja_Kaikki_Lennot.ps1` into a separate report only if time remains; compare the same mission set and never count `NO_RESULT` or unrun flights as success.
- Limit any additional fix to one clearly shared, high-impact defect; do not begin a broad autopilot refactor.
- After headless acceptance, capture visible gameplay with `game/tools/real_playtest.gd`; assemble the gameplay frames into an MP4 with local ffmpeg and verify start, flight, and debrief frames.
- Update `SUUNNITELMA.md` and `docs/tehtavat/MISN-1C.md` only with verified results; run `git diff --check` and create a reviewed local post-change commit excluding generated and original-game material.