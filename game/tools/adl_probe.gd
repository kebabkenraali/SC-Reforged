## One-off probe: dump PAK entry headers of .ADL music files.
## Run: Godot --headless --path game --script res://tools/adl_probe.gd [-- --dir=...]
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if String(a).begins_with("--dir="):
			sc.mount(String(a).substr(6))
	if not sc.is_mounted():
		sc.auto_mount()
	var Pak = load("res://scripts/formats/pak_archive.gd")
	for f in ["SOUND/GAMEFLOW.ADL", "SOUND/COMBAT.ADL", "SOUND/STRIKE.AD"]:
		var buf: PackedByteArray = sc.read(f)
		var entries: Array = Pak.entries(buf)
		print("PROBE %s bytes=%d entries=%d head=%s" % [f, buf.size(), entries.size(), buf.slice(0, 16).hex_encode()])
		for i in mini(entries.size(), 8):
			var e: PackedByteArray = entries[i]
			print("  entry %d size=%d head_ascii=%s hex=%s" % [i, e.size(),
				e.slice(0, 12).get_string_from_ascii(), e.slice(0, 24).hex_encode()])
	var XM = load("res://scripts/formats/xmidi.gd")
	var Fm = load("res://scripts/audio/fm_synth.gd")
	var bank: Dictionary = Fm.load_bank(sc.read("SOUND/STRIKE.AD"))
	var whole: Array = XM.sequences(sc.read("SOUND/GAMEFLOW.ADL"))
	print("PROBE whole-file sequences=%d" % whole.size())
	for idx in [0, 1, 2, 3, 4, 5, 6, 8]:
		if idx >= whole.size():
			continue
		var missing := []
		for tb in whole[idx].timbres:
			var k: int = (int(tb[1]) << 8) | int(tb[0])
			if not bank.has(k) and int(tb[1]) != 127:
				missing.append(k)
		print("  seq %d timbres=%d events=%d missing=%s" % [idx, whole[idx].timbres.size(), whole[idx].events.size(), str(missing)])
	for idx2 in whole.size():
		var miss2 := []
		for tb in whole[idx2].timbres:
			var k2: int = (int(tb[1]) << 8) | int(tb[0])
			if not bank.has(k2) and int(tb[1]) != 127:
				miss2.append(k2)
		if not miss2.is_empty():
			print("  seq %d MISSING %s" % [idx2, str(miss2)])
	var per_entry := []
	for e in Pak.entries(sc.read("SOUND/GAMEFLOW.ADL")):
		per_entry.append(XM.sequences(e).size())
	print("PROBE per-entry sequence counts: %s" % str(per_entry))
	quit(0)
