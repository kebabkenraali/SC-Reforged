# Model conversion pipeline (.blend → .glb)

This workflow is for local experimentation with externally licensed aircraft
models only. Archived `.glb` files are not used or shipped by the project; the
game normally reads RealSpace models from the player's installation. In
particular, the archived `F16DES.glb` is CC BY-NC-SA 4.0 and must never be
included in a distributable build.

## Tooling

- **Blender 4.5 LTS** (portable, ships with the project):
  `tools/blender-4.5.15-windows-x64/blender.exe`

## Workflow

1. Find a model with a free licence (CC0/CC-BY), e.g. on OpenGameArt,
   poly.pizza, Sketchfab, BlendSwap. Record the source, author and licence in
   `arkisto/nykyaikaiset_mallit/README.md`.
2. Download the source file (.blend inside a .zip etc.).
3. Inspect object names/structure headlessly so grouping is known:

```bat
tools\blender-4.5.15-windows-x64\blender.exe --background --factory-startup ^
  -noaudio --python <inspect.py> -- <downloaded.blend>
```

4. Run the batch conversion. Per aircraft group the script:
   - joins the multi-object parts into one mesh,
   - orients the model: nose toward Blender -Y (glTF -Z = Godot forward),
     wings +X, ups +Z,
   - scales it into the RealSpace size class (e.g. F-16 length ≈ 15.1 m,
     TARGETS table in the export script),
   - recentres the origin to the bounding-box centre.

5. Keep the produced `NAME.glb` in a local-only folder under
   `arkisto/nykyaikaiset_mallit/`. For a private local test only, it may be
   temporarily copied to `game/models/`; that folder is gitignored and
   excluded from both the VR/flat and demo packaging scripts. Never copy
   `F16DES.glb` (or any other non-commercial asset) into a distributed build.
   File names match the model family: `MIG21.glb` serves `MIG21` and `MIG21EW`
   (the suffixes DES/GRAY/GRA/EW are stripped when matching).

## Conventions

- Units: metres (RealSpace AABB, e.g. F-16 length ≈ 15.1 m)
- Orientation: nose -Y (Godot forward), wings +X, origin at the model centre

## Integration

- `game/scripts/game/external_models.gd` can load a locally supplied `.glb`
  from `game/models/` at runtime (GLTFDocument) and merges every MeshInstance
  into one ArrayMesh (transforms baked, materials preserved).
- `flight_scene._spawn()` prefers (in order): local external drop-in → original
  RealSpace data → shipped procedural mesh (`aircraft_meshes.gd`, demo mode).
- The conversion scripts live under `tools/decompile`-adjacent tooling; add
  new aircraft to the TARGETS table of the export script.

## Rights

- OpenGameArt CC0 packages by Captain_Ahab_62 (adversary-aircraft,
  fighter-jets-0): free to use and redistribute; attribution appreciated.
- Original Strike Commander data is NEVER bundled — it is always read at
  runtime from the player's own installation.
- No CC BY-NC-SA model is included in source or distributed builds; the
  archived `F16DES.glb` remains local-only.
