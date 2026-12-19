## FORM:CKPT instrument INFO fields (F16-CKPT.IFF, F22-CKPT.IFF, F22BCKPT.IFF).
##
## The CKPT tree is FORM:CKPT -> FORM:INST -> FORM:<instrument> (RAWS/ALTI/
## AIRS/MWRN) -> INFO of little-endian u16 words.
##
## x/y word index per instrument [TODISTE, ckpt_info_test]:
## - ALTI/AIRS start with the frame: words 0,1 = x,y (F-16: 161,166 / 125,166)
## - RAWS has a 10-word prefix (meaning OPEN) before x,y: words 10,11 =
##   x,y (F-16: 84,112, F-22: 139,104) and words 12,13 give the opposite
##   frame corner.
##
## The sprite size (NORM shape) is not parsed here: callers keep their
## decoded-size constants as the fallback.
extends RefCounted

const Iff = preload("res://scripts/formats/iff.gd")
const Lzw = preload("res://scripts/formats/lzw.gd")
const Shape = preload("res://scripts/formats/sc_shape.gd")

## Word index of x in each instrument's INFO (y is the next word).
const XY_WORD := {"RAWS": 10, "ALTI": 0, "AIRS": 0, "MWRN": 0}


## All u16 words of FORM:INST:<instrument>:INFO (little-endian, x86 payload).
## Returns an empty array when the instrument or chunk is missing.
static func info_words(buf: PackedByteArray, instrument: String) -> PackedInt32Array:
	var out := PackedInt32Array()
	var root := Iff.parse(buf)
	var inst = Iff.find(root, ["FORM:CKPT", "FORM:INST"])
	if inst == null:
		return out
	for child in inst.children:
		if child.id != "FORM:" + instrument.to_upper():
			continue
		for chunk in child.children:
			if chunk.id != "INFO":
				continue
			var raw: PackedByteArray = Iff.data(buf, chunk)
			for i in range(0, raw.size() - 1, 2):
				out.append(raw.decode_u16(i))
			return out
	return out


## INFO x/y for an instrument (Vector2i(-1, -1) if missing).
static func info_xy(buf: PackedByteArray, instrument: String) -> Vector2i:
	var words := info_words(buf, instrument)
	var idx: int = XY_WORD.get(instrument.to_upper(), 0)
	if words.size() < idx + 2:
		return Vector2i(-1, -1)
	return Vector2i(words[idx], words[idx + 1])


## INFO frame rectangle (x1,y1,x2,y2 inclusive -> Rect2i with size x2-x1+1).
## Verified against the decoded SHAP frame sizes: ALTI 33x29, AIRS 36x29,
## MWRN panel1 46x16, panel2 30x10 (COCKPIT_DOS_SPEC section 5).
static func info_rect(buf: PackedByteArray, instrument: String) -> Rect2i:
	var words := info_words(buf, instrument)
	var idx: int = XY_WORD.get(instrument.to_upper(), 0)
	if words.size() < idx + 4:
		return Rect2i()
	return Rect2i(words[idx], words[idx + 1],
		words[idx + 2] - words[idx] + 1, words[idx + 3] - words[idx + 1] + 1)


## Decoded SHAP frames of one FORM:INST instrument (LZ wrapper + Origin shape
## frames). Empty when the instrument or bank is missing.
static func instrument_frames(buf: PackedByteArray, instrument: String) -> Array:
	var out: Array = []
	var root := Iff.parse(buf)
	var node = Iff.find(root, ["FORM:CKPT", "FORM:INST", "FORM:" + instrument.to_upper()])
	if node == null:
		return out
	for chunk in node.children:
		if chunk.id != "SHAP":
			continue
		var raw: PackedByteArray = Iff.data(buf, chunk)
		if raw.size() > 7 and raw[0] == 0x4C and raw[1] == 0x5A:
			raw = Lzw.decode(raw, 6)
		for f in Shape.frames(raw):
			var d := Shape.decode(f)
			if not d.is_empty():
				out.append(d)
	return out


## Decoded MWRN annunciator frames from the aircraft's own SHAP bank (LZ
## wrapper + Origin shape frames). Empty when the bank is missing.
static func mwrn_frames(buf: PackedByteArray) -> Array:
	return instrument_frames(buf, "MWRN")
