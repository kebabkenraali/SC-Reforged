## Dumps one terrain area's structural facts for documentation: dimensions,
## height range, terrain type counts, tile index range, textures and objects.
## Read-only research tool.
## Usage: godot --headless --path game --script res://tools/dump_terrain.gd --dir=... -- MAURITAN
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var area := "MAURITAN"
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--"):
			area = a.to_upper()
	print("areas ", sc.terrain_names().size(), ": ", ", ".join(sc.terrain_names().slice(0, 20)))
	var t = sc.terrain(area)
	if t == null:
		print("terrain ", area, " failed to load")
		quit(1)
		return
	print("=== ", area, " ===")
	print("blocks/side ", t.blocks_per_side, " verts/block ", t.verts_per_block,
		" block units ", t.block_size_units, " grid ", t.grid_size)
	print("world size m ", t.world_size(), " spacing m ", t.spacing())
	var hmin := INF
	var hmax := -INF
	for h in t.heights:
		hmin = minf(hmin, h)
		hmax = maxf(hmax, h)
	print("heights m min ", hmin, " max ", hmax, " count ", t.heights.size())
	var type_counts := {}
	for ty in t.types:
		type_counts[int(ty)] = int(type_counts.get(int(ty), 0)) + 1
	print("terrain types ", type_counts)
	var tmax := 0
	for v in t.tile_lower:
		tmax = maxi(tmax, int(v))
	for v in t.tile_upper:
		tmax = maxi(tmax, int(v))
	print("max tile index ", tmax, " textures ", t.texture_names.size())
	print("texture names ", ", ".join(t.texture_names.slice(0, 10)))
	var by_model := {}
	for o in t.objects:
		var m := String(o.model)
		by_model[m] = int(by_model.get(m, 0)) + 1
	print("objects ", t.objects.size(), " distinct models ", by_model.size())
	var names: Array = by_model.keys()
	names.sort()
	for k in names.slice(0, 12):
		print("  ", k, " x ", by_model[k])
	print("bounds check: heights==grid^2 ", t.heights.size() == t.grid_size * t.grid_size)
	print("scale: block 20000 ft = ", 20000.0 * 0.3048, " m per block (preliminary, not runtime-compared)")
	quit(0)
