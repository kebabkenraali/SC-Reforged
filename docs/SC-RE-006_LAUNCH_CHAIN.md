# SC-RE-006 - Launch chain proof (SCCD -> MENU -> STRIKE)

Date: 2026-12-07

## Evidence (static)

Source: GOG/SC-REFORGED install (`C:\AI_Projektit\SC-REFORGED`).

Present executables:
- `SCCD.EXE` (9232 bytes)
- `MENU.EXE` (165728 bytes)
- `STRIKE.EXE` (745920 bytes)
- also: `MKTERR.EXE`, `OPTTEST.EXE`, `TOPTTST1.EXE`, `INSTALL.EXE`

SCCD.EXE printable strings show dispatcher/chain targets:
- `mkterr.exe`, `opttest.exe`, `strike.exe`, `menu.exe`, `jemm.ovl`, `sc.cfg`

MENU.EXE strings show it belongs to Strike Commander shell:
- `Please type SC to run Strike Commander.`
- `tomenu`, `Strike Commander was unable to find %s.`

GOG launch config (`dosboxSC_single.conf`) confirms the intended entrypoint:
- mount C ".." (game dir), mount overlay "..\cloud_saves"
- imgmount D "..\SC.dat" (ISO)
- run `sccd.exe` (then exit)

## Evidence (runtime, DOSBox 0.74-2.1 GOG) - PASS (chain observed)

Using GOG's own DOSBox (`SC-REFORGED\DOSBOX\DOSBox.exe`) with GOG-style mounts (C=SC-REFORGED + temp overlay, D=SC.dat ISO), running `sccd.exe`:

Observed window-title program transitions (automatic):
- 23:42:28 `Program: DOSBOX`
- 23:42:38 `Program: INSTALL` (launcher/setup stage)
- 23:42:53 `Program: MENU` (main menu reached)
- 23:44:14 `Program: OPTTEST` (chained from menu/flow)
- 23:45:15 process exited

Screenshots (local): `C:\tmp\sc_gog_1.png`, `C:\tmp\sc_gog_4.png`, `C:\tmp\sc_gog_8.png`, `C:\tmp\sc_gog_11.png`, `C:\tmp\sc_gog_live_0.png`.
Title logs: `C:\tmp\sc_gog_titles.txt`, `C:\tmp\sc_gog_live_titles.txt`.

This is runtime proof that the original entrypoint chains through real programs (DOSBOX -> INSTALL -> MENU -> OPTTEST) in the GOG/DOSBox environment.

## Evidence (runtime, DOSBox-X) - SCCD stuck

Same mount layout in DOSBox-X (`tools/dosbox-x/.../dosbox-x.exe`):
- `sccd.exe` started and stayed as `SCCD` title for ~4 minutes; no transition observed (user reported stuck). Screenshots: `C:\tmp\sc_chain_final.png`, `C:\tmp\sc_chain_stuck.png`, `C:\tmp\sc_chain_live_*.png`.
- Direct `strike.exe` / `menu.exe` returned to COMMAND prompt in this setup.

## Conclusion

Proven: SCCD is the entrypoint (GOG conf + strings) and runtime chain executes real program transitions in GOG DOSBox 0.74 (DOSBOX -> INSTALL -> MENU -> OPTTEST). SCCD also references STRIKE/MENU/MKTERR/OPTTEST targets.

**Full interactive chain observed (2026-12-07):** `MENU` (00:15:03) -> `OPTTEST` (00:16:44) -> `STRIKE` (00:20:49) -> exited (00:29:16) in GOG DOSBox 0.74 (PID 27544). Screenshots: `C:\tmp\sc_gog3_0.png` (MENU), `C:\tmp\sc_gog3_20.png` (OPTTEST), `C:\tmp\sc_gog3_69.png` (STRIKE), `C:\tmp\sc_gog3_ingame.png`. Title log: `C:\tmp\sc_gog3_titles.txt`.

This matches SCCD dispatch (docs/re/SCCD_RE.md): MENU exit -> OPTTEST -> STRIKE. Remaining gap: exact menu choice/exit-code mapping needs debugger trace (static exit-code branches already documented). DOSBox-X SCCD stuck (compatibility issue).
