## One-off probe: chunk inventory + DYNM hex dump for aircraft/weapon objects.
## Run: Godot --headless --path game --script res://tools/dynm_probe.gd [-- --dir=...]
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if String(a).begins_with("--dir="):
			sc.mount(String(a).substr(6))
	if not sc.is_mounted():
		sc.auto_mount()
	var files := [
		"OBJECTS/F-16DES.IFF", "OBJECTS/F-22DES.IFF", "OBJECTS/MIG29DES.IFF",
		"OBJECTS/SWINDERM.IFF", "OBJECTS/SWINDERJ.IFF", "OBJECTS/AMRAAM.IFF",
		"OBJECTS/AGM-65D.IFF", "OBJECTS/MK82.IFF", "OBJECTS/MK20.IFF",
	]
	for f in files:
		var m = sc.model(f)
		if m == null:
			print("PROBE %s: model null" % f)
			continue
		var ids := []
		for c in m.object_chunks:
			ids.append(c.id)
			for k in c.children:
				ids.append("  " + k.id)
				for g in k.children:
					ids.append("    " + g.id)
		print("PROBE %s chunks=%s" % [f, str(ids)])
		var dynm_form2 = _find_dynm(m.object_chunks)
		for form in ["FORM:DYNM"]:
			var d = dynm_form2.get("DYNM") if dynm_form2 != null else null
			if d != null:
				var hexs: String = m.buffer.slice(d.off, d.off + mini(d.size, 96)).hex_encode()
				var floats := []
				for k in mini(d.size / 4, 16):
					floats.append(snappedf(m.buffer.decode_float(d.off + k * 4), 0.001))
				var u16s := []
				for k in mini(d.size / 2, 24):
					u16s.append(m.buffer.decode_u16(d.off + k * 2))
				print("  DYNM under %s size=%d hex=%s" % [form, d.size, hexs])
				print("    f32: %s" % str(floats))
				print("    u16: %s" % str(u16s))
		var dynm_form = dynm_form2
		if dynm_form != null:
			for kid in dynm_form.keys():
				var k = dynm_form[kid]
				if k.id == "DYNM":
					continue
				var kk := []
				for j in mini(k.size / 2, 20):
					kk.append(m.buffer.decode_u16(k.off + j * 2))
				var ff := []
				for j in mini(k.size / 4, 10):
					ff.append(snappedf(m.buffer.decode_float(k.off + j * 4), 0.001))
				print("  chunk %s size=%d u16=%s f32=%s hex=%s" % [k.id, k.size, str(kk), str(ff), m.buffer.slice(k.off, k.off + k.size).hex_encode()])
				if k.id == "JDYN":
					var u32s := []
					for j in mini(k.size / 4, 18):
						u32s.append(m.buffer.decode_u32(k.off + j * 4))
					print("    JDYN u32le: %s" % str(u32s))
	quit(0)


func _find_dynm(nodes: Array):
	for c in nodes:
		if c.id == "FORM:DYNM":
			var out := {}
			for k in c.children:
				out[k.id] = k
			return out
		var r = _find_dynm(c.children)
		if r != null:
			return r
	return null
