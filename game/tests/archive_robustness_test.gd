## Malformed TRE/PAK archives must be rejected safely: no crash, no guessed
## content. Covers truncated tables, unaligned headers, overflowing and
## decreasing offsets, plus a valid synthetic archive as the control.
extends SceneTree

const Tre = preload("res://scripts/formats/tre_archive.gd")
const Pak = preload("res://scripts/formats/pak_archive.gd")

var failures := 0


## Minimal stand-in for the byte source TRE.index() reads from.
class BytesSource:
	var data: PackedByteArray

	func _init(d: PackedByteArray) -> void:
		data = d

	func read(off: int, n: int) -> PackedByteArray:
		return data.slice(off, mini(off + n, data.size()))


func _initialize() -> void:
	await process_frame
	# --- PAK -----------------------------------------------------------------
	_check("empty PAK rejected", Pak.entries(PackedByteArray()).is_empty())
	_check("short PAK rejected", Pak.entries(PackedByteArray([1, 2, 3])).is_empty())
	var bad_first := PackedByteArray()
	bad_first.resize(16)
	bad_first.encode_u32(4, 4)   # table starts inside the header
	_check("PAK table start < 8 rejected", Pak.entries(bad_first).is_empty() and Pak.flags(bad_first).is_empty())
	var past_end := PackedByteArray()
	past_end.resize(16)
	past_end.encode_u32(4, 999)  # table start past the buffer
	_check("PAK table start past the end rejected", Pak.entries(past_end).is_empty())
	# 9 is not a multiple of 4: the last u32 would be read past the buffer.
	var unaligned := PackedByteArray()
	unaligned.resize(10)
	unaligned.encode_u32(4, 9)
	_check("unaligned PAK table end rejected without overreading", Pak.entries(unaligned).is_empty())
	var decreasing := PackedByteArray()
	decreasing.resize(24)
	decreasing.encode_u32(0, 24)
	decreasing.encode_u32(4, 20)
	decreasing.encode_u32(8, 12)   # second offset goes backwards
	_check("PAK with decreasing offsets rejected", Pak.entries(decreasing).is_empty())
	var overflow := PackedByteArray()
	overflow.resize(20)
	overflow.encode_u32(4, 12)
	overflow.encode_u32(8, 999)    # entry offset past the end
	_check("PAK entry offset past the end rejected", Pak.entries(overflow).is_empty())
	var good := PackedByteArray()
	good.resize(18)
	good.encode_u32(0, 18)
	good.encode_u32(4, 12)
	good.encode_u32(8, 16)
	for i in range(12, 16):
		good[i] = 0x41
	good[16] = 0x42
	good[17] = 0x43
	var entries := Pak.entries(good)
	_check("valid PAK lists both entries",
		entries.size() == 2 and entries[0] == PackedByteArray([0x41, 0x41, 0x41, 0x41])
		and entries[1] == PackedByteArray([0x42, 0x43]))
	_check("valid PAK flags read", Pak.flags(good).size() == 2)

	# --- TRE -----------------------------------------------------------------
	_check("empty TRE rejected", Tre.index(BytesSource.new(PackedByteArray())).is_empty())
	var zero_count := PackedByteArray()
	zero_count.resize(8)
	_check("TRE with zero entries rejected", Tre.index(BytesSource.new(zero_count)).is_empty())
	var huge := PackedByteArray()
	huge.resize(8)
	huge.encode_u32(0, 200000)
	_check("TRE with an absurd entry count rejected", Tre.index(BytesSource.new(huge)).is_empty())
	var truncated := PackedByteArray()
	truncated.resize(8 + 74)     # claims 2 entries, holds 1
	truncated.encode_u32(0, 2)
	_check("truncated TRE directory rejected", Tre.index(BytesSource.new(truncated)).is_empty())
	var valid := PackedByteArray()
	valid.resize(8)
	valid.encode_u32(0, 1)
	var entry := PackedByteArray()
	entry.resize(74)
	entry[0] = 0xE0
	var name := "..\\..\\DATA\\OBJECTS\\F-16DES.IFF".to_ascii_buffer()
	for i in name.size():
		entry[1 + i] = name[i]
	entry.encode_u32(66, 82)
	entry.encode_u32(70, 100)
	valid.append_array(entry)
	var index: Dictionary = Tre.index(BytesSource.new(valid))
	_check("valid TRE indexes the normalized name", index.has("OBJECTS/F-16DES.IFF"))
	if index.has("OBJECTS/F-16DES.IFF"):
		_check("TRE entry keeps offset and size",
			int(index["OBJECTS/F-16DES.IFF"][1]) == 82 and int(index["OBJECTS/F-16DES.IFF"][2]) == 100)

	print("archive_robustness_test failures=%d" % failures)
	quit(failures)


func _check(name: String, ok: bool) -> void:
	print("%s %s" % ["PASS" if ok else "FAIL", name])
	if not ok:
		failures += 1
