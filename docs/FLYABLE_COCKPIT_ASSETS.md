# F-16 / F-22 Cockpit Assets

## Asset Inventory

### Form Files (IFF)
| Aircraft | CKPT Template | Pit Mesh | Instruments |
|---|---|---|---|
| F-16DES | OBJECTS/F16-CKPT.IFF | OBJECTS/F16PITXP.IFF | raws, alti, airs, mwarn, adi |
| F-16GRAY | OBJECTS/F16-CKPT.IFF | OBJECTS/F16PITXP.IFF | raws, alti, airs, mwarn, adi |
| F-16 | OBJECTS/F16-CKPT.IFF | OBJECTS/F16PITXP.IFF | raws, alti, airs, mwarn, adi |
| F16 | OBJECTS/F16-CKPT.IFF | OBJECTS/F16PITXP.IFF | raws, alti, airs, mwarn, adi |
| F-22 | OBJECTS/F22-CKPT.IFF | OBJECTS/F22PIT.IFF | raws, mwarn |
| F22 | OBJECTS/F22-CKPT.IFF | OBJECTS/F22PIT.IFF | raws, mwarn |
| F-22B | OBJECTS/F22BCKPT.IFF | OBJECTS/F22PIT.IFF | raws, mwarn |
| F22B | OBJECTS/F22BCKPT.IFF | OBJECTS/F22PIT.IFF | raws, mwarn |

### Layout Constants (`cockpit_instruments.gd`)
- `LAYOUT_BASE`: base positions for each instrument key
  - raws: Vector3(6.15, -1.915, -1.625)
  - alti: Vector3(5.90, -3.535, 0.460)
  - speed: Vector3(5.90, -3.535, -0.460)
  - mfd_l: Vector3(6.15, -3.450, 2.075)
  - mfd_r: Vector3(6.15, -3.450, -2.075)
  - comm: Vector3(6.10, -1.025, 0.0)
  - mwarn: Vector3(6.15, 1.500, 0.0)

- `SIZE_BASE`: per-key size multipliers
  - raws: Vector2(3.4, 3.8), alti: Vector2(3.2, 2.8), speed: Vector2(3.2, 2.8),
  - mfd_l: Vector2(6.6, 6.8), mfd_r: Vector2(6.6, 6.8), comm: Vector2(13.5, 0.6),
  - mwarn: Vector2(4.0, 1.2)

- `INSTRUMENT_SCALE`: 1.35 (scale factor for all layout positions)
- `FACE_SCALE`: 1.30 (scale factor for instrument face sizes)
- `LAYOUT_BASE`, `SIZE_BASE`, `INSTRUMENT_SCALE`, `FACE_SCALE` constants defined in `cockpit_instruments.gd`

### Photo Mode (`cockpit_profile.gd`)
- Uses same LAYOUT keys projected onto full-screen quad at PHOTO_Z = -33.0, PHOTO_W = 100.2, PHOTO_H = 56.4, PHOTO_Y = 5.0
- Calibration gains from FORM:CKPT key positions against real cockpit photo
- Live gauges placed from original coordinates using PHOTO_GAIN and PHOTO vectors

### Key Files
- `game/scripts/game/cockpit_profile.gd` — profile data loader
- `game/scripts/game/cockpit_instruments.gd` — instrument setup & display
- `game/scripts/game/f16_3d_cockpit.gd` — F-16 virtual cockpit shell
- `game/scripts/game/f16_photo_cockpit.gd` — F-16 image-built panel
- `game/scripts/game/flight_scene.gd` — flight scene with cockpit integration
- `game/tests/f16_3d_cockpit_test.gd` — F-16 3D cockpit test
- `game/tests/cockpit_test.gd` — general cockpit test (24 aircraft)
- `game/tests/cockpit_instrument_editor_test.gd` — editor test

### Data References
- Original data: `SC-REFORGED\SC.dat`, `OBJECTS/*.IFF`
- RealSpace models: `formats/realspace_model.gd`
- SCData: `root.get_node("SCData")`

---

*Generated during 10-hour plan (Tunti 7–9).*