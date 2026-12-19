## Dumps one raw file from the mounted Strike Commander data to disk.
## Usage: godot --headless --path game --script res://tools/dump_mission.gd -- \
##            --dir=C:/AI_Projektit/SC-REFORGED --in=MISSIONS/MISN-1A.IFF --out=C:/.../misn-1a.raw
##        or all missions at once:
##            --dir=... --outdir=C:/.../missions_raw
extends SceneTree


func _initialize() -> void:
	var src := ""
	var dir := ""
	var out := ""
	var outdir := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="):
			dir = a.substr(6)
		elif a.begins_with("--in="):
			src = a.substr(5)
		elif a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--outdir="):
			outdir = a.substr(9)
	if outdir == "" and (src == "" or out == ""):
		printerr("dump_mission: --in ja --out (tai --outdir) vaaditaan")
		quit(1)
		return
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		var err: String = sc.mount(dir)
		if err != "":
			printerr("dump_mission: pelidata ei aukea: ", dir, " - ", err)
			quit(1)
			return
	if outdir != "":
		DirAccess.make_dir_recursive_absolute(outdir)
		for name in sc.list("MISSIONS", "IFF"):
			var data: PackedByteArray = sc.read(name)
			if data.is_empty():
				continue
			var base: String = String(name).get_file().get_basename()
			var f := FileAccess.open(outdir.path_join(base + ".iff"), FileAccess.WRITE)
			f.store_buffer(data)
			f.close()
			print("dump_mission: ", name, " (", data.size(), " B)")
		quit(0)
		return
	var data2: PackedByteArray = sc.read(src)
	if data2.is_empty():
		printerr("dump_mission: tiedosto puuttuu: ", src)
		quit(1)
		return
	var f2 := FileAccess.open(out, FileAccess.WRITE)
	f2.store_buffer(data2)
	f2.close()
	print("dump_mission: ", src, " -> ", out, " (", data2.size(), " B)")
	quit(0)
