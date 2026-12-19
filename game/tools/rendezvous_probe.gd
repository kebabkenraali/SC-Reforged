## One-off probe: MISN-1A part scripts (player/wingman/C-130) decoded.
## Run: Godot --headless --path game --script res://tools/rendezvous_probe.gd [-- --dir=...]
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if String(a).begins_with("--dir="):
			sc.mount(String(a).substr(6))
	if not sc.is_mounted():
		sc.auto_mount()
	var m = sc.mission("MISSIONS/MISN-1A.IFF")
	print("PROBE spots:")
	for i in m.spots.size():
		var s: Vector3 = m.spots[i]
		print("  spot %d: (%.0f, %.0f, %.0f)" % [i, s.x, s.y, s.z])
	for pi in m.parts.size():
		var p = m.parts[pi]
		if int(p.id) not in [0, 1, 8]:
			continue
		print("PROBE part idx=%d id=%d model=%s leader=%d side=%d slots=%s" % [pi, p.id, p.model, p.leader, p.side, str(p.slots)])
		for slot in [1, 3]:
			var bi: int = p.slots[slot]
			if bi < 0 or bi >= m.blocks.size():
				continue
			var names := ["start", "ai", "destroyed", "route"]
			print("  slot %s (block %d):" % [names[slot], bi])
			for ins in m.blocks[bi]:
				var op: int = int(ins[0])
				var arg: int = int(ins[1])
				var extra := ""
				if op in [0xa2, 0xa3, 0xa4, 0xa5, 0xa9, 0xac, 0xbf, 0xb4] and arg < m.spots.size():
					extra = " spot=(%.0f,%.0f,%.0f)" % [m.spots[arg].x, m.spots[arg].y, m.spots[arg].z]
				elif op in [0xa7, 0xa8, 0xaa, 0xb1, 0xb3, 0xb5]:
					extra = " partidx=%d" % m.part_index(arg)
				print("    %02x %d%s" % [op, arg, extra])
	quit(0)
