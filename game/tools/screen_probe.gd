## One-off probe: FORE sprite inventory of loadout screens (15 base, 32 tactical).
## Run: Godot --headless --path game --script res://tools/screen_probe.gd [-- --dir=...]
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if String(a).begins_with("--dir="):
			sc.mount(String(a).substr(6))
	if not sc.is_mounted():
		sc.auto_mount()
	var Art = load("res://scripts/core/art.gd")
	var Iff = load("res://scripts/formats/iff.gd")
	for pair in [["base", 15], ["tactical", 32]]:
		Art.set_active(pair[0])
		var gf = Art.gameflow()
		var s: Dictionary = gf.screens.get(int(pair[1]), {})
		var opt_file := "GAMEFLOW/OPTIONS.IFF" if pair[0] == "base" else "GAMEFLOW/OPTIONS2.IFF"
		var buf: PackedByteArray = sc.read(opt_file)
		var nodes = Iff.parse(buf)
		var root = Iff.find(nodes, ["FORM:OPTS"])
		for scn in Iff.find_all(root.children, "FORM:SCEN"):
			var sinfo = Iff.find(scn.children, ["INFO"])
			if sinfo == null or buf[sinfo.off] != int(pair[1]):
				continue
			var child_ids := []
			for c in scn.children:
				child_ids.append(c.id)
			print("PROBE %s screen %d SCEN children=%s" % [pair[0], int(pair[1]), str(child_ids)])
			var extr = Iff.find(scn.children, ["FORM:EXTR"])
			if extr != null:
				var pairs := []
				for k in extr.children:
					if k.id == "SHAP" and k.size >= 2:
						pairs.append("%d->%d" % [buf[k.off], buf[k.off + 1]])
				print("  EXTR SHAP pairs: %s" % str(pairs))
		print("PROBE set=%s screen=%d back_shapes=%s fore_pal=%s sprites=%d" % [pair[0], int(pair[1]), str(s.get("back_shapes", [])), str(s.get("fore_pal")), (s.get("sprites", []) as Array).size()])
		for sp in s.get("sprites", []):
			print("  sprite id=%d shape=%d label=%s rect=%s seq=%s" % [int(sp.id), int(sp.shape), String(sp.label), str(sp.rect), str(sp.sequence)])
	quit(0)
