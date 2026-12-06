## Audits original conversations, wide-figure composition, and recorded voices.
## Run: --script res://tests/conversation_test.gd  (exit code = failure count)
extends SceneTree


func _initialize() -> void:
	await process_frame
	var sc = root.get_node("SCData")
	if not sc.is_mounted():
		sc.auto_mount()
	var Art = load("res://scripts/core/art.gd")
	var tactical: bool = OS.get_cmdline_user_args().has("--tactical")
	if tactical:
		Art.set_active("tactical")
	var gf = Art.gameflow()
	var Conv = load("res://scripts/formats/sc_conversation.gd")
	var Shape = load("res://scripts/formats/sc_shape.gd")
	var Pak = load("res://scripts/formats/pak_archive.gd")
	var Voc = load("res://scripts/formats/voc.gd")
	var conv_path := "GAMEFLOW/CONV2.PAK" if tactical else "GAMEFLOW/CONV.PAK"
	var entries: Array = Pak.entries(sc.read(conv_path))
	print("conversations: ", entries.size(), "  faces: ", gf.faces.size(), " tactical: ", tactical)
	if tactical:
		for probe in ["1FA037", "1FA038", "1FA039"]:
			print("  Tactical voice source %s: %s" % [probe, sc.has("F:%s.VOC" % probe)])
	# Known source-data gaps: base conv 99 references 2AI437; Tactical conv 111
	# references 1FA038, absent from the mounted index while 1FA037/1FA039 exist.
	# Both use the text-timing fallback; all other missing or undecodable voices
	# remain test failures.
	const KNOWN_MISSING_VOC := ["2AI437", "1FA038"]
	var failures := 0
	var lines := 0
	var closeups := 0
	var missing_voice := 0
	var bad_decode := 0
	var _checked_voc := {}
	var missing_face := {}
	var no_closeup := {}
	var FigureRenderer = load("res://scripts/ui/conversation_player.gd")
	var figure_renderer = FigureRenderer.new()
	if gf.figures.is_empty():
		print("FAIL conversation data has no wide figures")
		quit(1)
		return
	var figure_name := "virgil1" if gf.figures.has("virgil1") else String(gf.figures.keys()[0])
	var figure_palettes: Array = Art._entries(Art.archives().conv[1])
	var global_figure_palette: PackedColorArray = Art.palette("conv", [])
	if gf.figure_palette >= 0:
		global_figure_palette = Shape.apply_palette(global_figure_palette, figure_palettes[gf.figure_palette])
	var figure_frames: Array = Art.frames("conv", gf.figures.get(figure_name, -1))
	var figure_image: Image = figure_renderer._figure_image(figure_frames, Vector2i(70, 43),
		figure_renderer._figure_palette(figure_name, gf, global_figure_palette))
	var figure_lower_pixels := 0
	for y in range(128, figure_image.get_height()):
		for x in figure_image.get_width():
			if figure_image.get_pixel(x, y).a > 0.0:
				figure_lower_pixels += 1
	if figure_image.get_width() != 320 or figure_image.get_height() != 200 or figure_lower_pixels == 0:
		print("FAIL wide figure %s preserves its full-height frame" % figure_name)
		failures += 1
	var multi_frame_name := ""
	var multi_frames: Array = []
	var multi_palette: PackedColorArray = []
	var expected_figure: Image
	var base_figure: Image
	for candidate_name in gf.figures:
		var candidate_frames: Array = Art.frames("conv", gf.figures[candidate_name])
		if candidate_frames.size() <= 1:
			continue
		var candidate_palette: PackedColorArray = figure_renderer._figure_palette(candidate_name, gf,
			global_figure_palette)
		var expected_canvas: Dictionary = Art.new_canvas()
		for frame_index in [0, 1, 34]:
			if frame_index < candidate_frames.size():
				Art.blit(expected_canvas, candidate_frames[frame_index], Vector2i.ZERO)
		var expected: Image = Art.canvas_image(expected_canvas, candidate_palette)
		var base: Image = Art.layer_image(candidate_frames[0], Vector2i.ZERO, candidate_palette)
		if expected.get_data() != base.get_data():
			multi_frame_name = candidate_name
			multi_frames = candidate_frames
			multi_palette = candidate_palette
			expected_figure = expected
			base_figure = base
			break
	if multi_frame_name.is_empty():
		print("FAIL conversation data has no wide figure with a separate hair layer")
		failures += 1
	else:
		var multi_frame_image: Image = figure_renderer._figure_image(multi_frames, Vector2i.ZERO,
			multi_palette)
		if multi_frame_image.get_data() != expected_figure.get_data():
			print("FAIL wide figure does not composite its available hair overlay: ", multi_frame_name)
			failures += 1
		if multi_frame_image.get_data() == base_figure.get_data():
			print("FAIL wide figure omits its separate overlays: ", multi_frame_name)
			failures += 1
	# Existing FIGR assets only expose the hair overlay, so also supply a minimal
	# 35-frame shape to verify that frame 34 is included when the source has it.
	var shoulder_frames: Array = []
	for frame_index in 35:
		var pixel := 0
		if frame_index == 0:
			pixel = 10
		elif frame_index == 1:
			pixel = 20
		elif frame_index == 34:
			pixel = 30
		shoulder_frames.append({"w": 1, "h": 1, "origin": Vector2i.ZERO,
			"pixels": PackedByteArray([pixel]), "mask": PackedByteArray([1])})
	var expected_shoulder_canvas: Dictionary = Art.new_canvas()
	for frame_index in [0, 1, 34]:
		Art.blit(expected_shoulder_canvas, shoulder_frames[frame_index], Vector2i.ZERO)
	var expected_shoulder_image: Image = Art.canvas_image(expected_shoulder_canvas, global_figure_palette)
	var shoulder_image: Image = figure_renderer._figure_image(shoulder_frames, Vector2i.ZERO,
		global_figure_palette)
	if shoulder_image.get_data() != expected_shoulder_image.get_data():
		print("FAIL figure compositor omits the available frame 34 shoulder overlay")
		failures += 1
	if shoulder_image.get_pixel(0, 0) != global_figure_palette[30]:
		print("FAIL figure compositor does not draw the shoulder over base and hair")
		failures += 1
	var expected_figure_palette: PackedColorArray = global_figure_palette
	var figure_palette_index: int = int(gf.figure_pals.get(figure_name, -1))
	if figure_palette_index >= 0 and figure_palette_index < figure_palettes.size():
		expected_figure_palette = Shape.apply_palette(global_figure_palette, figure_palettes[figure_palette_index])
	if figure_renderer._figure_palette(figure_name, gf, global_figure_palette) != expected_figure_palette:
		print("FAIL wide figure %s uses its PFIG palette" % figure_name)
		failures += 1
	for ci in entries.size():
		var steps: Array = Conv.parse(Shape.unpack(entries[ci]))
		var speaker := ""
		var has_closeup := false
		for s in steps:
			match s.op:
				0x00, 0x01:
					has_closeup = false
				0x03:
					speaker = String(s.name)
					has_closeup = true
					closeups += 1
					if not gf.faces.has(speaker):
						missing_face[speaker] = true
				0x02:
					speaker = String(s.name)
				0x04:
					if speaker != "" and not has_closeup:
						no_closeup[speaker] = true
				0x0a:
					speaker = ""
			if s.has("voc") and String(s.voc) != "":
				lines += 1
				var voc_name := String(s.voc).to_upper()
				if not sc.has("F:%s.VOC" % voc_name):
					if KNOWN_MISSING_VOC.has(voc_name):
						print("  known original-missing voice (whitelisted) conv=%d voc=%s speaker=%s" % [ci, s.voc, speaker])
					else:
						missing_voice += 1
						if missing_voice <= 12:
							print("  no voice conv=%d voc=%s speaker=%s" % [ci, s.voc, speaker])
				elif not _checked_voc.has(voc_name):
					_checked_voc[voc_name] = true
					var stream: AudioStream = Voc.to_stream(sc.read("F:%s.VOC" % voc_name))
					if stream == null:
						bad_decode += 1
						if bad_decode <= 12:
							print("  bad decode conv=%d voc=%s speaker=%s" % [ci, s.voc, speaker])
	print("lines=%d closeups=%d missing_voice=%d bad_decode=%d" % [lines, closeups, missing_voice, bad_decode])
	print("speakers without FACE: ", missing_face.keys())
	print("continued lines without closeup: ", no_closeup.keys())
	if not missing_face.is_empty():
		failures += missing_face.size()
	if not no_closeup.is_empty():
		failures += no_closeup.size()
	failures += missing_voice + bad_decode
	print("conversation_test failures=", failures)
	figure_renderer.free()
	quit(failures)
