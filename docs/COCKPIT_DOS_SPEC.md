# COCKPIT_DOS_SPEC - original Strike Commander (DOS) cockpit, HUD, animation and waypoint behaviour

Date: 2026-12-18. Author: reverse-engineering pass over the user's own GOG binaries and data
(STRIKE.EXE 745 920 B, F16-CKPT.IFF / F22-CKPT.IFF / HUD.IFF from BIGTRE.TRE). Original game data is
read-only; nothing in this repository or in the game installation was modified.

Classification (per the project's evidence convention):

- **REVERSED** - read directly from code or data at the cited address; no interpretation beyond the
  instruction itself.
- **INFERRED** - derived from reversed facts by arithmetic/consistency; the derivation is stated.
- **OPEN** - not proven. Section 11 says exactly which evidence would close it.

Address conventions:

- **file offset** - byte offset in `C:\Gog games\Strike Commander\STRIKE.EXE`.
- **MZ linear** (REA coordinates) = file offset + `0x7E00` (MZ header `e_cparhdr=0x820`, image loaded
  at linear `0x10000`). REA's `STRIKE.EXE` session uses `load_segment 0x1000`.
- **blob offset** - offset inside the VROOMM overlay code area, which starts at file `0x7A3B0`
  (`FBOV` header at `0x7A3A0`, 16 B). `file = blob + 0x7A3B0`.
- **DGROUP** - runtime `DS=0x7C4C`; in the file, `DGROUP:0 = file 0x746C0` (Borland copyright string
  at `DGROUP:4` = file `0x746C4`). Data references are given as `DGROUP:xxxx (file 0xNNNNN)`.

Tooling: project data parsed with the same IFF/TRE rules as `game/scripts/formats/iff.gd`,
`tre_archive.gd`, `sc_shape.gd`, `lzw.gd`; overlay code disassembled with Capstone 5.0.7 (x86-16);
MZ image cross-checked with the REA MCP session (`dos-mz`, Ghidra 12.2). Scratch scripts and dumps
are in `tmp/cockpit_re_20261218/`.

---

## 1. Program and data inventory

| Item | Size | Evidence |
|---|---:|---|
| STRIKE.EXE | 745 920 B | MZ image 500 640 B (`0x7A3A0`), overlay tail from `0x7A3A0` |
| Overlay `FBOV` header | 16 B | file `0x7A3A0`: `46 42 4f 56 10 be 03 00 80 11 07 00 79 01 00 00` - magic, `0x3BE10` = overlay size, then `0x71180`, `0x179` (meaning OPEN) |
| Overlay code area | 245 264 B | file `0x7A3B0`.. (first module prologue `55 8b ec 83 ec 02`); the overlay tail holds descending u16 tables (e.g. `... 9b 03 7e 03 13 03 f6 02 fb 01 ... 25 00 fb 06 a2 06 ...`) - likely a per-module entry-offset directory (INFERRED, OPEN) |
| F16-CKPT.IFF | 182 316 B | BIGTRE entry `OBJECTS/F16-CKPT.IFF` (flag 1, offset 1710909) |
| F22-CKPT.IFF | 172 946 B | BIGTRE entry `OBJECTS/F22-CKPT.IFF` (flag 1, offset 1972315) |
| HUD.IFF | 7 218 B | BIGTRE entry `OBJECTS/HUD.IFF` (flag 1, offset 1965097) |
| F16PITXP.IFF / F22PIT.IFF | 52 786 / 57 932 B | BIGTRE entries; named by `FORM:REAL/OBJS` inside each CKPT |

**VROOMM stub format (REVERSED).** A stub is 5 bytes: `CD 3F <u16 offset> <u8 module>`. Module 0 is
the first overlay module and starts at the blob start, so for module-0 stubs
`blob offset = stub offset`. Example: stub table at file `0x71D80`:
`cd 3f c0 13 00` -> module 0, offset `0x13C0`, and a function prologue exists at blob `0x13C0`
(previously verified in `docs/RE_DISASSEMBLY_PLAN.md`). This mapping is **REVERSED** for module 0;
offsets to other modules cannot be statically mapped yet (OPEN).

**Vtables are far-pointer tables (REVERSED).** The MZ relocation table (`e_lfarlc=0x3E`, 7524
entries) contains relocations for the segment word of every pointer in the tables at
`DGROUP:0x758` (file `0x74E18`, relocs e.g. file `0x74E1A` slot +2) and `DGROUP:0x2DC`
(file `0x7499C`, relocs e.g. file `0x7499E` slot +2). Target addresses below are computed as
`file = 0x8200 + segment*16 + offset` (relocated segment = stored segment + load segment `0x1000`).

---

## 2. FORM:CKPT container - per-aircraft element table

Both CKPT files have the same chunk order; only the payloads listed as DIFF differ
(byte comparison of every chunk in `tmp/cockpit_re_20261218/compare.py` output).

| Element | F-16 | F-22 | Purpose (evidence status) | Evidence |
|---|---|---|---|---|
| INFO | 147 B | 147 B | 2-byte prefix `05 04` + 5 records x 29 B; read by cockpit init | blob `0x13A8B`-`0x13AE6`; byte diffs at 0x17,0x18,0x1B,0x1F,0x3C |
| ARTP | 65 993 B | 58 094 B | 2D cockpit art; decoded only when a queried value >= `0x1E8480` | blob `0x13AF1`-`0x13C40` |
| VTMP | 3 827 B | 3 359 B | stored to cockpit `+0x129` by `lcall 0x3C0:0xA96` | blob `0x13C42`-`0x13C64` |
| EJEC | 88 041 B | 85 751 B | ejection sequence art; read from the CKPT handle on ejection | blob `0x7AC8` (push `EJEC`), `0x9E74` |
| GUNF | 4 724 B | 6 285 B | stored to cockpit `+0x208` | blob `0x13C68`-`0x13C8A` |
| GHUD | 6 067 B | 7 895 B | HUD glass art; stored to cockpit `+0x212`; F-16 = 2 frames 102x200, F-22 = 2 frames 320x200 | blob `0x13C8E`-`0x13CB0`; LZ frame decode |
| FORM:REAL | 44 B | 44 B | 3D pit model container | blob `0x13CB2`-`0x13D93` |
| REAL/INFO | 20 B | 20 B (identical) | 3 dwords + 4 words -> cockpit `+0x175..+0x187` | blob `0x13CDF`-`0x13D37` |
| REAL/OBJS | `F16PITXP` | `F22PIT` | pit model name loaded via `lcall 0x2B0:0x7F9` | blob `0x13D3D`-`0x13D8B` |
| FORM:CHUD | 16 B (FILE `HUD`) | same | points to shared HUD.IFF | blob `0x13D94`+; HUD init blob `0x150C6` |
| FORM:MONI | 7 392 B | 7 502 B | 2D MFD system; INFO/SPOT/SHAP byte-identical, MFDS payloads differ | MONI ctor blob `0x1A4BC` |
| MONI/INFO | 15 B | 15 B (identical) | 3 bytes palette/colour + 6 words geometry | blob `0x1A4E7`-`0x1A563` |
| MONI/SPOT | 10 B | 10 B (identical) | two 5-byte records: `4C 00 00 69 00`, `52 CD 00 69 00` | blob `0x1A5F0`-`0x1A67C` |
| MONI/SHAP | 2 636 B | same | LZ, 1 frame 115x95 (MFD bezel/screen) | `tmp/.../shapes2.py` |
| MFDS/COMM | INFO 6 B | same | text area, no SHAP | MONI ctor blob `0x1A6A0`-`0x1A6CF` |
| MFDS/AARD | INFO 13 B + SHAP 749 | same | page renderer stub `0x840:0x20` | blob `0x1A6D0`-`0x1A6FF` |
| MFDS/AGRD | INFO 15 B + SHAP 229 | same | page renderer stub `0x840:0x25` | blob `0x1A700`-`0x1A72F` |
| MFDS/WEAP | INFO 90 B + SHAP 1231 | INFO 58 B + SHAP 1231 | page renderer stub `0x860:0x20` | blob `0x1A730`-`0x1A75F` |
| MFDS/DAMG | INFO 102 B + SHAP 1973 | INFO 102 B + SHAP 2116 | page renderer stub `0x860:0x25`; INFO holds ASCII system names | blob `0x1A760`-`0x1A78F` |
| MFDS/GCAM | INFO 20 B + SHAP 99 | same | page renderer stub `0x7E0:0x2F` | blob `0x1A790`-`0x1A7BF` |
| FORM:INST | 5 898 B | 3 686 B | 2D instruments; F-22 has no ALTI/AIRS | INST setup blob `0x14900`-`0x14C13` |
| INST/RAWS | INFO 38 B, SHAP SYMB/ZOOM/NORM | INFO 38 B, SHAP SYMB/ZOOM/NORM | radar scope | renderer stub `0x850:0x20` @ blob `0x149E2` |
| INST/ALTI | INFO 12 B, SHAP 828 | - | altitude dial | renderer stub `0x808:0x20` @ blob `0x14A8C` |
| INST/AIRS | INFO 12 B, SHAP 809 | - | speed dial | renderer stub `0x808:0x20` @ blob `0x14B36` |
| INST/MWRN | INFO 20 B, SHAP 1148 | INFO 20 B, SHAP 1105 | warning panel | renderer stub `0x858:0x20` @ blob `0x14BEC` |
| FADE | 46 B | 46 B (identical) | fade rectangles/timings -> cockpit `+0x1BF..+0x1F0` | blob `0x13ED3`-`0x140DF` |

Element-level draw table (screen positions are provable only for MONI windows and INST rects; "drawn when" is REVERSED only where a call site exists):

| element | source chunk | screen position (provable) | drawn when | evidence address |
|---|---|---|---|---|
| 3D pit | `FORM:REAL/OBJS` | 3D (camera-dependent) | per cockpit update when `[+0x21E]!=0`; first in order | file `0x16277`-`0x16290` |
| INST instruments | `FORM:INST` | RAWS (84,112)-(119,143) F-16 / (139,104)-(181,135) F-22; ALTI (161,166)-(193,194); AIRS (125,166)-(160,194); MWRN (46,140)-(91,155) and (82,100)-(111,109) | per cockpit update when `[+0x21E]!=0`; second in order | file `0x16297`; INFO above |
| MONI MFD windows | `FORM:MONI` (INFO+SPOT+SHAP) | left outer (0,105)-(114,199) inner (17,121)-(96,186); right outer (205,105)-(319,199) inner (222,121)-(301,186) | per cockpit update when `[+0x21E]!=0`; third in order | file `0x162A3`; blob `0x1A2E5`-`0x1A37D` |
| MFD pages | `FORM:MFDS/*` | inside the MFD inner rect (assignment OPEN) | with MONI (page selection OPEN) | blob `0x1A6A0`-`0x1A7BF` |
| HUD | `FORM:CHUD/FILE -> HUD.IFF` | element tables in 6.3 (absolute interpretation OPEN) | separate HUD object; draw call not proven | blob `0x150C6`; `0x14F5B` |
| GHUD glass | `GHUD` | F-16 102x200 strip, F-22 320x200 full screen (frame origin from shape) | used by HUD code (`[+0x217]` flag) | blob `0x14374`; shape decode |
| ARTP 2D art | `ARTP` | OPEN | decoded only when memory query >= `0x1E8480` | blob `0x13B12` |
| VTMP / GUNF | `VTMP`, `GUNF` | OPEN | OPEN | blob `0x13C42`, `0x13C68` |
| EJEC | `EJEC` | OPEN | on ejection sequence | blob `0x7AC8` |
| FADE | `FADE` | fade rects/timings | OPEN | blob `0x13ED5`-`0x140DF` |

`FORM:CKPT/INFO` is the only CKPT chunk whose F-16/F-22 difference is not a payload size: the same
147 B with 5 differing bytes. Records 1 and 2 are swapped between aircraft (`0x1F` vs `0x3C`), and
record 0 words 10/11/13 differ (F-16 `0x07E0, 7, ...` vs F-22 `0x0958, 9, ...`). Semantics OPEN.
---

## 3. Cockpit construction (Q1)

### 3.1 Init sequence (REVERSED)

Function `blob 0x13A13` (file `0x8DDC3`), `retf` at blob `0x140DF`. Arguments: `[bp+6]` = cockpit
object, `[bp+8]` = word stored at cockpit `+0x1E` (meaning OPEN), `[bp+0xA]` = CKPT IFF handle.

Order in which the chunks are opened (tag push immediates in the disassembly):

1. `int 15h` with `AX=1209h, BX=5650h, CX=0`, then `[0x140D]=1` (blob `0x13A1F`-`0x13A2B`).
   Semantics of the int 15 call OPEN (runtime/overlay hook; repeated in every object ctor).
2. call `0x13880` (cockpit base constructor) - blob `0x13A31`.
3. `CKPT` (blob `0x13A61`) - mandatory; error `0x7001` if missing.
4. `INFO` (blob `0x13A84`) - reads u16 count and u8, allocates `count*29` bytes, reads the records
   into cockpit `+0x133`; count -> `+0x123`, the u8 -> `+0x13F`.
5. `ARTP` (blob `0x13AF3`) - see 3.2.
6. `VTMP` (blob `0x13C42`) - if present, `lcall 0x3C0:0xA96(handle, 3, &cockpit+0x129)`.
7. `GUNF` (blob `0x13C68`) - same call into `+0x208`.
8. `GHUD` (blob `0x13C8E`) - same call into `+0x212`.
9. `REAL` (blob `0x13CB4`, opened with `lcall 0x640:0x2AB`): `INFO` (3 dwords + 4 words ->
   `+0x175/+0x179/+0x17D`, `+0x181/+0x183/+0x185/+0x187`), `OBJS` (model name string ->
   `lcall 0x2B0:0x7F9`, object -> `+0x173`), then `lcall 0x640:0x81E` closes the form.
10. `MONI` (blob `0x13E73`, opened with `0x2AB`): constructor `lcall 0x838:0x70(&cockpit+0x2C,
    cockpit, &cockpit+0x220)`; the returned MONI object is stored at cockpit `+0x20` (blob `0x13E48`).
11. `INST` (blob `0x13EA4`, opened with `0x2AB`): constructor `lcall 0x800:0x2F(&cockpit+0x26,
    cockpit, &cockpit+0x220)`.
12. `FADE` (blob `0x13ED5`): 46 bytes decoded into `+0x1BF .. +0x1F0` (blob `0x13EF6`-`0x140DF`).

The cockpit IFF handle object is embedded at cockpit `+0x220` (vtable `DGROUP:0x2F4`,
file `0x749B4`; closed with `lcall 0x640:0x9E` at blob `0x142EC` in the destructor).

### 3.2 ARTP - when the 2D art is decoded

`blob 0x13AF1`-`0x13C3B`:

- `lcall 0x450:0x7B8` returns a dword; it is compared with `0x1E8480` (2 000 000) at blob `0x13B12`.
- **If the value < `0x1E8480`** (blob `0x13C12`): decode through `lcall 0x650:0xC2(handle,
  [handle+0x65], [handle+0x76], 0)` and store the result at `+0x141`; error `0x7003` if 0.
- **If the value >= `0x1E8480`** (blob `0x13B1D`): the same decode, then an allocation
  (`lcall 0:0x166A`) into `+0x127`, then a loop over `[+0x123]` (INFO record count) entries that
  builds per-record descriptors from the shape.

INFERRED: the queried dword is available memory and 2 MB decides between the low- and high-memory
ARTP path. The identity of `0x450:0x7B8` is not proven (module not mapped) - OPEN.

The destructor (blob `0x142D5`) frees `+0x127` with `lcall 0:0x11E6` and `+0x133` with
`lcall 0:0x3D1`, so both are owned allocations.

### 3.3 VTMP / GUNF / GHUD

All three are read by the same helper `lcall 0x3C0:0xA96(handle, 3, destination)` into 3 words each
(`+0x129`, `+0x208`, `+0x212`). The helper is also used to read HUD shape descriptors
(`lcall 0x3C0:0xA96(chunk, 3, &desc)` in the MONI SHAP read, blob `0x1A590`). Destructor frees each
handle-conditionally (`+0x212` at blob `0x14374`, `+0x208` at `0x143B4`, `+0x129` at `0x14434`).
What each payload draws is in an unmapped overlay (OPEN); GHUD is the HUD glass art
(REVERSED sizes above).

### 3.4 The 3D pit

`FORM:REAL/OBJS` names `F16PITXP` or `F22PIT`; `lcall 0x2B0:0x7F9` builds the object stored at
`+0x173` (blob `0x13D81`). Two sub-objects are then registered with `lcall 0x810:0x6B` index 0 and 1
and stored at `+0x24` and `+0x22` (blob `0x13E5B`-`0x13E6E`). INFERRED: two renderables of the pit
model (semantics OPEN).

**There is no aircraft-type branch in the cockpit init, and no "photo vs 3D" switch.** The original
always builds the 3D pit from `FORM:REAL/OBJS` and the 2D overlays (MONI, INST, HUD) on top. The
port's `photo`/`3d` cockpit styles are port-side inventions; only the composite original path is
REVERSED.

### 3.5 Per-frame method order (REVERSED call order, INFERRED meaning)

Cockpit vtable `DGROUP:0x780` (file `0x74E40`); method `+4` = `0x0DF1:0x00E6` = file `0x161F6`.
That method, when `[cockpit+0x21E] != 0` (byte test at file `0x16269`):

1. calls `0x12C0:0x494` with the REAL sub-object `[+0x24]` (if `[+0x140] != 0`) else `[+0x22]`
   (file `0x16277`-`0x16290`);
2. `lcall 0xF9A:0x8D(&cockpit+0x26)` - INST (file `0x16297`);
3. `lcall 0x1563:0x31E(&cockpit+0x2C)` - MONI (file `0x162A3`);
4. `lcall [ [cockpit+0xF5] + 0xC ]` - another sub-object (file `0x162B3`).

Whether this is draw or update is not proven from the call alone (OPEN), but the order
REAL -> INST -> MONI is REVERSED.

### 3.6 MONI vs MFDS vs INST vs CHUD/GHUD at runtime

- **MONI** (`FORM:MONI`) is the 2D multi-function-display system: palette bytes, geometry, bezel
  shapes, two MFD windows and the MFDS page objects (section 4).
- **MFDS** is a child form inside MONI; it is not a separate runtime object - each page
  (COMM/AARD/AGRD/WEAP/DAMG/GCAM) becomes a page object owned by MONI (`[MONI+0xB2...]`, max 8,
  blob `0x1A4BC`).
- **INST** (`FORM:INST`) is the 2D instrument set (RAWS/ALTI/AIRS/MWRN) owned by the cockpit at
  `+0x26` (section 5).
- **CHUD** in the CKPT is only `FILE "HUD"`; the actual HUD is a separate object built by
  `0x14F5B` from HUD.IFF (section 6). **GHUD** is a HUD-glass shape bank stored in the cockpit at
  `+0x212`.
---

## 4. MONI and the MFDS pages (REVERSED unless marked)

MONI constructor `blob 0x1A4BC` (file `0x9486C`), called from the cockpit init via stub
`0x838:0x70`.

- `[0xDC2]` = MONI object (blob `0x1A4CA`).
- `INFO`: three bytes -> `+0xC6..+0xC8`; six words -> local `[bp-2..-0xC]` (blob `0x1A4E7`-`0x1A563`).
- `SHAP`: one 3-word shape descriptor is read with `lcall 0x3C0:0xA96(handle, 3, &desc)` and
  registered with `lcall 0x4B0:0x3EC` (blob `0x1A590`-`0x1A5B4`). Decoded MONI SHAP = one 115x95 frame.
- `SPOT`: `[handle+0x72] / 5` records (dword size divided by 5 at blob `0x1A608`); each 5-byte record is read into `[bp-0x12]` (u8) and
  `[bp-0x11]` (u32), then a window object is built at `MONI+0x20 + n*0x48` for up to 2 records
  (blob `0x1A5F0`-`0x1A67C`). Records: `4C 00 00 69 00` and `52 CD 00 69 00`.
  INFERRED: the record is `u8 id + u16 x + u16 y` = `('L', 0, 105)` and `('R', 205, 105)`; the u8 is
  stored at window `+0x38` and the x/y are the window origin (see next).
- `MFDS`: for each page found, a page object is created by its own overlay stub and stored through
  `0x1A48D` into `MONI+0xB2 + n*2` with count `MONI+0xC2` (max 8, blob `0x1A48D`-`0x1A4BA`):
  `COMM -> 0x7F8:0x20`, `AARD -> 0x840:0x20`, `AGRD -> 0x840:0x25`,
  `WEAP -> 0x860:0x20`, `DAMG -> 0x860:0x25`, `GCAM -> 0x7E0:0x2F`
  (blob `0x1A6A0`-`0x1A7BF`).
- Page geometry: page init `0x1A251` receives (page, cockpit, MONI, u8 id, u32 spot, INFO words).
  `0x1A2E5` stores the first rect: `+0x1F=x, +0x21=y, +0x23=x+w-1, +0x25=y+h-1` and copies it to
  `+0x2D..+0x33`; `0x1A37E` adds an inset rect `+0x3B..+0x41` (blob `0x1A2E5`-`0x1A37D`).
  With MONI INFO `[0x73,0x5F,0x11,0x10,0x50,0x42]`:

  | window | id | outer rect (incl.) | inner rect (incl.) |
  |---|---|---|---|
  | left MFD | 'L' (0x4C) | (0,105)-(114,199) | (17,121)-(96,186) |
  | right MFD | 'R' (0x52) | (205,105)-(319,199) | (222,121)-(301,186) |

  INFERRED: outer = bezel/screen, inner = drawable area; the arithmetic fits exactly inside the
  320x200 screen (205+115 = 320, 105+95 = 200). Which MFDS page is shown in which window at runtime
  is OPEN (selection code is in an unmapped overlay).
- `MONI INFO` words are REVERSED as used: `[0]=w, [1]=h, [2]=inset x, [3]=inset y, [4]=inset w,
  [5]=inset h` (from the two rect computations).

COMM has INFO only (6 B: `2e ff 52 04 00 01`) and no SHAP - REVERSED it is a text area.
DAMG INFO (102 B) embeds ASCII system names `RWING, LWING, GUN, AILERON, ELEVATOR, ENGINE, RUDDER,
RADAR, RADIO, FLAPS, LANDGEAR1` - REVERSED from the bytes; the record layout around them is OPEN.
WEAP INFO is 90 B (F-16) vs 58 B (F-22) - both consist of repeated small coordinate pairs
(REVERSED from the hex dump, `tmp/cockpit_re_20261218/shapes.py` output); exact field meaning OPEN.

---

## 5. INST instruments

INST setup `blob 0x14900`-`0x14C13` (file `0x8ECB0`). For each instrument found it allocates an
object (size `0x70` RAWS, `0x3B` ALTI/AIRS, `0x58` MWRN), installs a vtable word, reads `INFO` and
`SHAP`, registers the renderer stub, and then calls the common registration helper `0x14C14`.

| Instrument | Object size | Renderer stub | Evidence |
|---|---:|---|---|
| RAWS | 0x70 | `lcall 0x850:0x20` | blob `0x14941`, `0x149E2` |
| ALTI | 0x3B | `lcall 0x808:0x20` | blob `0x14A2C`, `0x14A8C` |
| AIRS | 0x3B | `lcall 0x808:0x20` | blob `0x14AD6`, `0x14B36` |
| MWRN | 0x58 | `lcall 0x858:0x20` | blob `0x14B80`, `0x14BEC` |

Generic instrument base initializer `0x14DF0` (called by those modules) reads `INFO` as 6 words:
`+0x22/+0x24/+0x26/+0x28` = first rect, then `+0x2A/+0x2C` = centre, then `SHAP` into `+0x2E`
(blob `0x14DF0`-`0x14EB6`). For ALTI this consumes `[161,166,193,194,177,179]` exactly.

INST INFO values (u16 words) and decoded SHAP frame sizes:

| Instrument | F-16 INFO | F-16 frames | F-22 INFO | F-22 frames |
|---|---|---|---|---|
| RAWS | `0a 00 0a 00 30 00 9a 00 68 00 c7 00 4e 00 b1 00 12 00 03 00 54 00 70 00 77 00 8f 00 67 00 7f 00 0d 00 02 00 2f 23` | SYMB 36 frames (small glyphs), ZOOM 57x46, NORM 36x32 | `14 00 0a 00 81 00 8f 00 c0 00 bf 00 a0 00 a7 00 18 00 08 00 8b 00 68 00 b5 00 87 00 a0 00 77 00 10 00 06 00 2f 23` | SYMB 36 frames (byte-identical to F-16), ZOOM 64x49, NORM 43x32 |
| ALTI | `a1 00 a6 00 c1 00 c2 00 b1 00 b3 00` | 33x29, 3x11, 3x7 | absent | - |
| AIRS | `7d 00 a6 00 a0 00 c2 00 8f 00 b3 00` | 36x29, 3x13 | absent | - |
| MWRN | `2e 00 8c 00 5b 00 9b 00 52 00 64 00 6f 00 6d 00 03 00 00 00` | 46x16, 27x15, 45x15, 30x10, 17x10, 29x8 | same INFO | same 6 frame sizes, different pixel payload (LZ 1105 vs 1148 B) |

RAWS INFO (REVERSED positions): words 10/11 = x,y (F-16 84,112; F-22 139,104) and words 12/13 give
the opposite corner (F-16 119,143; F-22 181,135) - exactly NORM size (36x32 / 43x32) added to x,y.
Words 0-9, 14-18 are OPEN (word 18 = `0x232F` in both).
ALTI/AIRS INFO: `[x1,y1,x2,y2,cx,cy]` inclusive; frame 0 matches the rect exactly
(ALTI 33x29, AIRS 36x29; centres 177,179 / 143,179).
MWRN INFO: two rects `(46,140)-(91,155)` = 46x16 = frame 0 and `(82,100)-(111,109)` = 30x10 = frame 3,
then `3, 0`. INFERRED: 3 frames per panel; frame-to-warning mapping OPEN.

---

## 6. HUD (Q2)

### 6.1 HUD.IFF structure (REVERSED)

`FORM:REAL > FORM:CHUD > FORM:LARG + FORM:SMAL`. Both layouts contain the same 17 sprite elements
(`HINF, ASPD, ALTI, LADD, HEAD, COLL, STAL, FUEL, LCOS, TARG, MISD, CIRC, CROS, CCIP, CCRP, STRF,
TTAG`) plus, inside `TTAG`, the text/number elements. In the CKPT both aircraft point at this same
file (`FORM:CHUD/FILE = "HUD"`), so **the HUD element tables are identical for F-16 and F-22**;
only LARG vs SMAL differs at runtime.

### 6.2 LARG vs SMAL selection (REVERSED)

HUD object ctor `0x14F5B` (blob, file `0x8F30B`) calls HUD init `0x150C6` with a byte flag
(`blob 0x14FC8`-`0x14FD2`). In `0x150C6`: `cmp byte ptr [bp+8], 0` -> if 0 push `LARG` else push
`SMAL` (blob `0x15165`-`0x15188`). The caller of `0x14F5B` is a VROOMM stub, so what sets the flag
is OPEN.

### 6.3 Element tables

LARG (`FORM:LARG`; INFO words hexadecimal, frames from LZ shape decode):

| element | INFO | frames |
|---|---|---|
| HINF | `df 00 a0 00 3e 00 db ff c8 ff 25 00 36 00` + `HUDFONT` | - |
| ASPD | `c3 ff e8 ff d2 ff 15 00 ce ff e8 ff d4 ff f7 ff 32 00 02 00 0f 00 0a 00 ff ff ef ff ff ff fe ff ff ff 0d 00 ff ff 1c 00 ff ff 2b 00` | 5x58 |
| ALTI | `2c 00 e8 ff 42 00 15 00 2c 00 e8 ff 2a 00 f7 ff f4 01 02 00 0f 00 64 00 06 00 ef ff 06 00 fe ff 06 00 0d 00 06 00 1c 00 06 00 2b 00` | 5x58 |
| LADD | (none) - `VECT` INFO empty, SHAP 113; `LADD` INFO `18 00 06 00 0b 00 03 00 0a 00 09 00 01 00 04 00` | - |
| HEAD | `e2 ff 38 00 1e 00 46 00 e6 ff 3d 00 00 00 3b 00 0a 00 01 00 1a 00 0a 00 00 00 04 00 1a 00 04 00 34 00 04 00 4e 00 04 00` | 79x3 |
| COLL | (none) | 55x35 |
| STAL | (none) | 39x10 |
| FUEL | (none) | 31x10 |
| LCOS | `00 00 f9 ff ac 0d 00 00 4a 0e 00 00` | 21x21, 5x5, 7x6, 8x8, 8x14, 8x15, 8x12, 12x15, 15x15, 14x15, 15x15, 15x15, 15x15 |
| TARG | `07 00 07 00 06 00 06 00` | 13x13, 13x13, 11x11 |
| MISD | `8c 00 19 00 05 00 05 00` | 9x9 |
| CIRC | `19 00 05 00` | - |
| CROS | `8c 00` | 13x13 |
| CCIP | (none) | 9x9 |
| CCRP | `03 00` | 13x13 |
| STRF | (none) | 9x9 |
| TTAG | (container) | - |

SMAL (`FORM:SMAL`):

| element | INFO | frames |
|---|---|---|
| HINF | `df 00 a0 00 2e 00 e6 ff d9 ff 1a 00 25 00` + `SHUDFONT` | - |
| ASPD | `d5 ff ef ff df ff 0f 00 dd ff ef ff e1 ff fa ff 32 00 02 00 0a 00 0a 00 ff ff f5 ff ff ff ff ff ff ff 09 00 ff ff 13 00 ff ff 1d 00` | 3x41 |
| ALTI | `1e 00 ef ff 2f 00 0f 00 1e 00 ef ff 1c 00 fa ff f4 01 02 00 0a 00 64 00 04 00 f5 ff 04 00 ff ff 04 00 09 00 04 00 13 00 04 00 1d 00` | 3x41 |
| LADD | (none) | - |
| HEAD | `ea ff 27 00 16 00 31 00 ed ff 2b 00 00 00 29 00 0a 00 01 00 0c 00 0a 00 06 00 03 00 12 00 03 00 1e 00 03 00 2a 00 03 00` | 37x2 |
| COLL | (none) | 41x26 |
| STAL | (none) | 29x7 |
| FUEL | (none) | 23x7 |
| LCOS | `00 00 fc ff ac 0d 00 00 4a 0e 00 00` | 13x13, 3x3, 5x4, 5x5, 5x7, 5x9, 5x9, 7x9, 9x9, 9x9, 9x9, 9x9, 9x9 |
| TARG | `03 00 03 00 03 00 03 00` | 9x9, 9x9, 7x7 |
| MISD | `64 00 12 00 04 00 04 00` | 5x5 |
| CIRC | `12 00 03 00` | - |
| CROS | `64 00` | 9x9 |
| CCIP | (none) | 7x7 |
| CCRP | `02 00` | 11x11 |
| STRF | (none) | 7x7 |
| TTAG | (container) | - |

TTAG text elements (6-byte records `u16, i16, i16`):

| element | LARG | SMAL |
|---|---|---|
| CLSR | `07 00 1e 00 32 00` | `07 00 15 00 23 00` |
| TARG | `06 00 1e 00 2c 00` | `06 00 15 00 1e 00` |
| NUMW | `0c 00 c4 ff 31 00` | `0c 00 d6 ff 22 00` |
| HUDM | `04 00 c4 ff 2b 00` | `04 00 d6 ff 1d 00` |
| IRNG | `06 00 c4 ff 25 00` | (absent) |
| GFRC | `04 00 c4 ff da ff` | `04 00 d6 ff e4 ff` |
| MAXG | `04 00 c4 ff e0 ff` | `04 00 d6 ff e9 ff` |
| MACH | `05 00 c4 ff 19 00` | `05 00 d6 ff 11 00` |
| WAYP | `05 00 27 00 1f 00` | `05 00 1b 00 16 00` |
| RALT | `07 00 27 00 19 00` | `07 00 1b 00 11 00` |
| LNDG | `05 00 29 00 d0 ff` | `05 00 1e 00 dd ff` |
| FLAP | `06 00 29 00 d6 ff` | `06 00 1e 00 e2 ff` |
| SPDB | `06 00 29 00 dc ff` | `06 00 1e 00 e7 ff` |
| THRO | `06 00 c4 ff 1f 00` | `06 00 d6 ff 16 00` |
| CALA | `01 00 d4 ff f1 ff` | `01 00 e1 ff f5 ff` |

HYPOTHESIS for the 6-byte records: `[width/limit][x][y]` text placement relative to a HUD
reference; the negative x values cluster left of centre and the pairs differ consistently between
LARG and SMAL. Not proven - the reader is in an unmapped overlay.

### 6.4 Which code reads the HUD elements (REVERSED)

`0x150C6` opens each element with `lcall 0x640:0x2AB` and hands it to a per-element renderer stub:

| element | renderer stub | call site (blob) |
|---|---|---|
| VECT | `0x818:0x4D` | `0x15223` |
| LADD | `0x830:0x25` | `0x15274` |
| ALTI | `0x818:0x52` | `0x152CD` |
| ASPD | `0x818:0x57` | `0x1531A` |
| HEAD | `0x818:0x48` | `0x15367` |
| COLL | `0x818:0x5C` | `0x153B4` |
| STAL | `0x818:0x61` | `0x15401` |
| FUEL | `0x818:0x66` | `0x1544E` |
| LCOS | `0x820:0x7A` | `0x1549B` |
| TARG | `0x820:0x75` | `0x154E8` |
| MISD | `0x820:0x7F` | `0x15535` |
| CIRC | `0x820:0x84` | `0x15582` |
| CROS | `0x820:0x9D` | `0x155CF` |
| CCIP | `0x820:0x89` | `0x1561C` |
| CCRP | `0x820:0x93` | `0x15669` |
| STRF | `0x820:0xA2` | `0x156B6` |
| TTAG | in `0x150C6` itself -> `0x159C2` count, `0x15B6D` create | `0x15709`, `0x1571C` |

Presence counters: `0x15754` counts LADD/VECT/ALTI/ASPD/HEAD/COLL/STAL/FUEL into `+0x1D`,
LCOS/TARG/MISD/CIRC/CROS/CCIP/CCRP/STRF into `+0x1F`, and TTAG into `+0x21`; totals into
`+0x1B/+0x27/+0x29` (blob `0x15754`-`0x159C1`). `TTAG` children are counted by `0x159C2` and each
present one is allocated (0x1B bytes) and initialised via `lcall 0xE0:0x88` with vtable words
`0xA80`/`0x968` (blob `0x15B6D`-`0x16259`).

HINF: when present, `0x1625A` is called (blob `0x151A5`-`0x151B1`); its INFO ends with the font
name `HUDFONT` (LARG) or `SHUDFONT` (SMAL), and those SHP files exist in BIGTRE
(`FONTS/HUDFONT.SHP`, `FONTS/SHUDFONT.SHP`) - REVERSED string, INFERRED font load.
---

## 7. Flight/mission animations (Q3)

### 7.1 SCNE records (REVERSED)

The only `SCNE` tag in STRIKE.EXE is at blob `0x39329` (file `0xB36D9`), inside the overlay
mission/PLAY code. Record size is `0x27` (39) bytes - the code multiplies the count by `0x27`
(blob `0x393CA`).

Reader `0x392F5` (file `0xB36A5`):

- Walks the PLAY stream, collects up to `0x20` chunk tags equal to `SCNE` (dword at `[handle+0x6D]`
  compared at blob `0x39325`), remembers each chunk's stream offset (`[handle+0x65]`) in a local
  array, allocates `count * 0x27` bytes (`lcall 0:0x166A`, blob `0x3939A`) and parses each record
  into `[dest + i*0x27]` with `0x39105` (blob `0x393D4`).

Record parser `0x39105` (file `0xB34B5`) - one `SCNE` record into a runtime struct:

| record offset | size | runtime field | stored via | evidence (blob) |
|---|---:|---|---|---|
| +0 | u8 | `+0x00` | direct | `0x3912A` |
| +1 | u16 | `+0x04` (far ptr) | `lcall 0x3D0:0x271A` (AREA id resolver) | `0x39133` |
| +3 | u16 | `+0x08` (far ptr) | `lcall 0x3D0:0x1013` (PROG block) | `0x3914B` |
| +5 | u16 | `+0x0C` (far ptr) | `lcall 0x3D0:0x1013` | `0x39163` |
| +7 | u16 | `+0x10` (far ptr) | `lcall 0x3D0:0x1013` | `0x3917B` |
| +9 | u8 | `+0x18` | direct | `0x39193` |
| +10 | u16 | `+0x19` | direct | `0x39199` |
| +12 | u32 | `+0x1B` | direct | `0x3919F` |
| +16 | u32 | `+0x1F` | direct | `0x391A7` |
| +20 | u32 | `+0x23` | direct | `0x391AF` |
| +24 | u16[n] | `+0x14` = n, `+0x16` = array | `n = (chunkSize - 0x18) >> 1`, alloc 2n, read | `0x391B7`-`0x391EF` |

This confirms the port's existing reading (`docs/MISSION_PLAYABLE_PIPELINE_ANALYSIS_2026-12-14.md`
line 55): area@1, enter@3, leave@5, update@7, parts@24. The port currently uses only the first
three block pointers; the binary also stores a fourth block (+7) at runtime `+0x10`, and three
u32 fields (+12/+16/+20) whose meanings are OPEN.

### 7.2 SCNE part matching / activation check (REVERSED condition, OPEN meaning)

`0x3921D` (file `0xB35CD`): for each part id in the SCNE part array (`+0x14/+0x16`), resolve the
PART element with `lcall 0x3D0:0x242B`, compare `es:[bx+0x31]` with the byte argument `[bp+8]`
(blob `0x3925D`-`0x39264`), then test bits of `es:[bx+0x39]` (blob `0x39266`-`0x392B5`):

- if bit0 set: part counts only when bit1 is set;
- if bit0 clear: part counts only when bit1 and bit2 are clear.

Returns the count. `PART element +0x31` is the allegiance/camp byte (`camp`: 1 own, 0xFF enemy,
0 other - `MISSION_PLAYABLE_PIPELINE_ANALYSIS` section 28), so the SCNE matching is by camp, and
`[bx+0x39]` is a status bitfield. The meaning of the bits and the caller of `0x3921D` are OPEN.

### 7.3 Cameras (REVERSED tag dispatch)

`CAMRW` at blob `0x1EDEE` inside function `0x1ED9E` (file `0x9914E`). It walks a `FORM:CAMR`
camera list and assigns a runtime type code per entry tag (blob `0x1EE05`-`0x1EFC6`):

| tag | type code | evidence (blob) |
|---|---:|---|
| CAMR (default) | 0x14 | `0x1EE0C`, `0x1EF77` |
| ATCH (attach) | 1 | `0x1EE2C` |
| CHAS (chase) | 3 | `0x1EE48` |
| STRT | (string copied to camera object +6) | `0x1EE64`-`0x1EE88` |
| CKPT | 4 | `0x1EE8B`-`0x1EEBB` |
| CONT | 6 | `0x1EEBE` |
| ROTA | 8 | `0x1EEDA` |
| TARG | 9 | `0x1EEF5` |
| COMP | 0x13 | `0x1EF10` |
| VICT | 7 | `0x1EF2B` |
| WEAP | 0xB | `0x1EF46` |

Each entry is then installed with `0x1E7C5(cameraObj, type, chunkHandle)` (blob `0x1EF84`).
The `CKPT` camera additionally resolves the cockpit object (`lcall 0x7D8:0x70(handle, 0)`) and
stores `[object+0x5C]` into `DGROUP:0x1634` (blob `0x1EEA7`-`0x1EEB8`) - the global that the
ejection handler later uses to reach the CKPT file. What each camera type does per frame is in
unmapped overlays (OPEN).

### 7.4 Cutscene/animation VM chunks (REVERSED existence)

The overlay contains handlers for the WC2-style animation chunks, located by their tag strings:
`SEQU` (`0x1BA10`), `ANIM` (`0x1BBF0`), `SCRI`, `POLY`, `FLAT`, `DIST`, `TRCR`, `AFTB`, `NONE`,
`APPR`, `FILE` (`tmp/overlay_strings.tsv`). These are the cutscene VM's own chunk types, not
in-flight animation between waypoints.

### 7.5 PLAY chunk in the mission file (REVERSED dispatch, handler OPEN)

Mission parser `0x36BF0` (file `0xB0FA0`) opens `PLAY` at blob `0x370AB` and calls
`lcall 0xAF0:0xE8`. The `SCNE` reader `0x392F5` is in module 0, so the PLAY handler that calls it
is in module `0xAF0`'s module (unmapped).

### 7.6 What is proven about "intermediate animation between waypoints"

Nothing beyond the above: SCNE records define per-area block sets (enter/leave/update + one more)
that the mission script runs; there is no separate interpolation/animation object between
waypoints in the proven path. The flight between waypoints is the entity action (+0x88, section 8)
driven by the PROG script. Whether the original inserts a cutscene camera or a scripted fly-by is
decided by script blocks and the camera list - both structures are documented above, their
runtime combination is OPEN.

---

## 8. Waypoint flights and autopilot (Q4)

Evidence in the MZ image (`file offsets`; linear = file + 0x7E00).

### 8.1 PROG action dispatcher (REVERSED)

- Dispatcher `0x56499` (linear `0x5E299`). It reads the action opcode from `[bp+0xA]`, rejects
  out-of-range values (`0xA1..0xBF`), and jumps through the word table at file `0x56A0E`
  (linear `0x5E80E`, 31 entries; index = opcode - 0xA1, `jmp word ptr cs:[bx+0x216E]` at
  `0x564FB`). Handler offset is relative to `0x548A0`.
- Caller `0x55672`-`0x55687`: pushes `[di+0xA], [di+8], [di+6], dword [di+0x12]`, calls `0x56499`,
  and stores the return value into `[di+0xE]` (file `0x55687`, linear `0x5D487`). `[di+0xE]` is
  the "action still running" flag the PROG script polls with opcodes `46`/`47` (`docs/PROG_VM.md`).

### 8.2 Route opcodes

| opcode | handler | table index/value | evidence |
|---|---|---|---|
| a5 | file `0x565D2` | idx 4, `0x1D32` | table `0x56A0E`, base `0x548A0` |
| a6 | file `0x569C7` (common tail, no operation) | idx 5, `0x2127` | `0x569C7` |
| a9 | file `0x56829` | idx 8, `0x1F89` | table |
| bf | file `0x56500` | idx 30, `0x1C60` | table |

- **a5** (`0x565D2`): resolves two SPOT ids through `0x56FE0` with the mission SPOT table
  (`[0x36F2]+0x1E`): the extra argument `[bp+0xE]` first (into local `bp-0xCE`), then the main
  argument `[bp-2]` (into local `bp-0x4A`). The SPOT id is written to entity `+0x54` in the common
  tail (file `0x56861`). This is why `a5 07, 09 0b` has two SPOT operands.
- **a9** (`0x56829`): resolves only `[bp-2]` into `bp-0x4A`, then the same tail (`+0x54` write).
- **a6**: no operation - it falls through to the common tail; REVERSED (matches `docs/PROG_VM.md`
  "a6 ei toimintoa tulkissa").
- **bf** (`0x56500`): resolves one SPOT into `bp-0x4A` and jumps to the common tail.

### 8.3 The +0x88 call (REVERSED call site, body OPEN)

Common tail file `0x569D9`-`0x56A07`:

```
if [bp-0xC] != 0: [bp-4] = es:[[bp-0xC]+0x52]
push dword [bp-8]        ; second position vector (far)
push &[bp-0x4A]         ; first position vector
push [bp-4]             ; target id/word
push di                 ; opcode (a5/a9/...)
push es:[[bp+6]+0x52]   ; world object (self)
bx = es:[[bp+6]+0x52]; bx = [bx]
lcall [bx+0x88]
```

Addresses: `lcall [bx+0x88]` at file `0x56A03` (linear `0x5E803`). The method returns a value that
becomes the action's E flag through `[di+0xE]` (section 8.1). The body of `+0x88` is in a VROOMM
overlay module (vtable entry is a stub), so the arrival/steering decision itself is OPEN - this
matches the earlier REA finding (`docs/MISSION_PLAYABLE_PIPELINE_ANALYSIS_2026-12-14.md` lines
884-890).

### 8.4 Landing action a2 (previously REVERSED, cited)

`a2` handler file `0x5663E`. The landing aim is a SPOT world point (not a runway object), and the
landing controller's done test is a distance test:
`|P - entityPos| < (|A| * max([0x322F],0x33) >> 8) * 0x14` at file `0x56443`-`0x5645D`
(previous REA evidence, `MISSION_PLAYABLE_PIPELINE_ANALYSIS` lines 840-857, 896-898).

### 8.5 Autopilot vs script

The original has an autopilot key (earlier port research: `A` toggles autopilot in DOSBox). In the
binary the scripted route is executed by the entity action dispatcher above; the autopilot is the
player-side controller that flies the same entity. The exact autopilot code path and how it
chooses to follow `+0x54`/`+0x88` is OPEN (not located statically).

---

## 9. F-16 vs F-22 parity matrix

| Feature | F-16 | F-22 | Status |
|---|---|---|---|
| HUD (HUD.IFF) | shared | shared | REVERSED - identical element sets |
| HUD layout choice | LARG or SMAL at runtime | same | REVERSED selection, flag source OPEN |
| GHUD (HUD glass) | 2 frames 102x200 | 2 frames 320x200 | REVERSED sizes |
| Pit model | F16PITXP | F22PIT | REVERSED |
| MONI INFO/SPOT/SHAP | identical | identical | REVERSED byte compare |
| MFD pages | COMM/AARD/AGRD/GCAM/WEAP/DAMG | same; WEAP INFO and DAMG SHAP differ | REVERSED |
| RAWS | (84,112), NORM 36x32, ZOOM 57x46 | (139,104), NORM 43x32, ZOOM 64x49 | REVERSED |
| RAWS SYMB bank | 36 frames | byte-identical | REVERSED |
| ALTI / AIRS | present (33x29 / 36x29) | absent | REVERSED |
| MWRN | INFO same, SHAP 1148 | INFO same, SHAP 1105 (frame sizes identical) | REVERSED |
| ARTP | 65 993 B | 58 094 B | REVERSED size, content OPEN |
| VTMP | 3 827 B | 3 359 B | REVERSED size, content OPEN |
| EJEC | 88 041 B | 85 751 B | REVERSED size, content OPEN |
| GUNF | 4 724 B | 6 285 B | REVERSED size, content OPEN |
| FADE | 46 B | identical | REVERSED |
| CKPT INFO | 147 B | 147 B, 5 bytes differ | REVERSED diff, meaning OPEN |

Consequence for the remake: F-22 is not "a reduced cockpit". It has the same MFD system and the
same HUD as the F-16; it only lacks the two analog standby instruments and has different art/model
payloads.

---

## 10. Implementation spec for the Godot remake

Requirements that follow directly from the evidence above (SPECIFIKAATIO):

1. **Load the CKPT container data-driven, in the original order**
   (`INFO, ARTP?, VTMP?, GUNF?, GHUD?, REAL(INFO,OBJS), MONI, INST, FADE`). Missing optional
   chunks must not be an error; `ALTI`/`AIRS` exist only on F-16.
2. **Pit**: load `FORM:REAL/OBJS` per aircraft through the existing RealSpace model reader
   (already done in the port). Do not introduce an aircraft-specific "photo vs 3D" branch - the
   original has one composite path (3D pit + 2D overlays).
3. **MONI windows**: two MFD windows, outer 115x95 at `('L',0,105)` and `('R',205,105)`, inner
   80x66 at `(17,121)`/`(222,121)`; values come from MONI INFO/SPOT, not from hard-coded
   constants. The id byte ('L'/'R') should select the window.
4. **MFD pages**: build one page object per MFDS page present, using the page's own INFO and
   SHAP. WEAP and DAMG are per-aircraft (WEAP INFO 90 vs 58 B; DAMG SHAP differs); COMM is text
   only. Page-to-window assignment is not yet proven - keep the current behaviour until closed.
5. **INST**: RAWS rect from INFO words 10-13 (x, y, x2, y2; w/h = x2-x+1, y2-y+1); ALTI/AIRS
   rect from INFO words 0-5 only when the form exists; MWRN two panels from INFO words 0-3 and
   4-7 with 3 frames per panel. Use the aircraft's own SHAP bank.
6. **HUD**: one shared implementation for both aircraft, reading HUD.IFF LARG or SMAL. All 17
   sprite elements plus the TTAG text elements from the tables in 6.3. F-16 and F-22 must not
   branch on aircraft type.
7. **Animations**: parse SCNE records with the full 0x27-byte layout (area, enter, leave, update,
   fourth block, u8, u16, three u32, part-id array). Keep all four block pointers, not just three.
   Camera lists: support the tag types in 7.3.
8. **Waypoints**: implement `a5` with two SPOT operands, `a9`/`bf` with one, `a6` as no-op. The
   aircraft steering interface is `arrive(self, opcode, target, vec1, vec2) -> busy` - the same
   contract as `lcall [bx+0x88]` (section 8.3). Arrival is decided inside that function (OPEN in
   the original); the script repeats the leg while it returns non-zero.
9. **Allegiance**: SCNE part matching uses the camp byte (`1 own / 0xFF enemy / 0 other`), not the
   PART side byte; the port already reads `camp`.

---

## 11. OPEN items and the exact evidence that closes each

| # | OPEN item | Evidence that closes it |
|---|---|---|
| 1 | Stub -> module mapping beyond module 0; module boundaries in the blob | DOSBox-X memory dump of the loaded overlay segments while the cockpit/HUD is active; byte-match each loaded segment against the blob to get segment -> blob offset; then the stub `module` byte -> module table. The descending u16 tables at the end of the overlay (file tail of `0xFBOV` region) are the likely module directory to validate against. |
| 2 | `FBOV` header fields (`0x71180`, `0x179` at file `0x7A3A8`/`0x7A3AC`) | Same memory dump: compare with module count/total size. |
| 3 | CKPT INFO 5 x 29-byte record semantics | Map who reads cockpit `+0x133` (overlay modules) or a DOSBox-X watchpoint on the buffer. |
| 4 | RAWS INFO words 0-9, 14-18 (incl. `0x232F`) | Map module `0x850` (RAWS renderer) and disassemble its INFO consumption; or a breakpoint on RAWS draw. |
| 5 | HUD element INFO semantics (HINF 223,160; ASPD/ALTI tapes; TTAG 6-byte records) | Map stub modules `0x818`, `0x820`, `0x830`, `0xE0`; or capture the actual HUD element screen coordinates at runtime. |
| 6 | What selects LARG vs SMAL | Trace the caller of `0x14F5B` at runtime or map its stub module. |
| 7 | Which MFDS page is shown in which MFD window, and page switching | Map module `0x838` (MONI) and page modules; or observe the two MFDs in DOSBox-X. |
| 8 | MONI INFO 3 colour bytes; SPOT id byte meaning | Map module `0x838`; compare with PALETTE.IFF entries. |
| 9 | ARTP memory query (`0x450:0x7B8`) and whether ARTP is drawn over the pit | Map stub module `0x450`; runtime observation of the 2D cockpit art. |
| 10 | VTMP/GUNF/GHUD draw semantics | Map their consumer modules (lifecycle is already REVERSED) or observe at runtime. |
| 11 | EJEC ejection sequence | Finish disassembling `0x7A87` and map decoder module `0x650`. |
| 12 | SCNE status bits `[part+0x39]`, the camp argument `[bp+8]`, and the caller of `0x3921D` | Map the PLAY module `0xAF0`; or a runtime breakpoint on `0x3921D`. |
| 13 | How scene areas are entered and blocks executed per frame | Find the caller of `0x392F5` / map module `0xAF0`. |
| 14 | Camera entry runtime behaviour (`0x1E7C5`) and when entries switch | Map the camera module; or record the active camera in DOSBox-X. |
| 15 | `+0x88` body: the arrival/steering decision | Break at file `0x56A03` in DOSBox-X, read `CS:IP` after `lcall [bx+0x88]`, dump that overlay segment and match it to the blob; then disassemble. |
| 16 | Autopilot code path and its relation to `+0x54`/`+0x88` | Locate the 'A' key handler in the MZ image and trace the controller it toggles. |
| 17 | DAMG and WEAP INFO record layouts | Map page modules `0x860` and disassemble their INFO parsing. |
| 18 | `DGROUP:0x1634` object relation (camera CKPT object) | Map module `0x7D8`; it is already used by the ejection code (`0x7A87`). |
| 19 | int 15h `AX=1209h` semantics in every object ctor | Isolate with a DOSBox-X trace; it is a runtime/overlay hook, not standard BIOS. |

---

## 12. Summary of new REVERSED results in this pass

- VROOMM stub format `CD 3F <u16 offset> <u8 module>` and module-0 offset = blob offset; vtable
  tables proven far-pointer tables by MZ relocations (section 1).
- CKPT construction order and destination fields; ARTP memory-gated decode; no photo/3D branch
  (section 3).
- MONI INFO/SPOT geometry: two 115x95 MFD windows at (0,105)/(205,105) with 80x66 inner rects and
  'L'/'R' ids; MFDS page objects and their renderer stubs (section 4).
- INST object sizes and renderer stubs; decoded instrument frame sizes for both aircraft
  (section 5).
- HUD LARG/SMAL selection code, full element tables, and per-element renderer stubs (section 6).
- SCNE 0x27-byte record layout and runtime struct; SCNE camp/status matching; camera tag dispatch
  table (section 7).
- PROG action table mapping, a5/a9/a6/bf handlers, the exact `+0x88` call contract and the
  `[di+0xE]` busy-flag store (section 8).

OPEN count: 19 (section 11).




