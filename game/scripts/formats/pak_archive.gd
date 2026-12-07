## Origin PAK container: u32 total size followed by u32 entry offsets whose top
## byte holds flags (0xE0 = plain, 0x20 = nested/compressed payload).
extends RefCounted


## Validated entry offsets plus the end of the buffer. Empty when the header
## is malformed: truncated table, offset past the end or offsets out of order.
## Every u32 is only read when all four bytes are inside the buffer.
static func _offsets(buf: PackedByteArray) -> PackedInt32Array:
	var out := PackedInt32Array()
	if buf.size() < 8:
		return out
	var first := buf.decode_u32(4) & 0xFFFFFF
	# The offset table is a run of u32s, so its end must be 4-byte aligned.
	if first < 8 or first > buf.size() or first % 4 != 0:
		return out
	var i := 4
	while i + 4 <= first:
		var off := buf.decode_u32(i) & 0xFFFFFF
		if off > buf.size():
			return PackedInt32Array()
		if out.size() > 0 and off < out[out.size() - 1]:
			return PackedInt32Array()
		out.append(off)
		i += 4
	out.append(buf.size())
	return out


static func entries(buf: PackedByteArray) -> Array[PackedByteArray]:
	var out: Array[PackedByteArray] = []
	var offs := _offsets(buf)
	for k in offs.size() - 1:
		out.append(buf.slice(offs[k], offs[k + 1]))
	return out


## Top-byte flags of each entry (0x20 = LZW packed, 0xE0 = stored as is).
static func flags(buf: PackedByteArray) -> PackedByteArray:
	var out := PackedByteArray()
	var offs := _offsets(buf)
	for k in offs.size() - 1:
		out.append(buf.decode_u32(4 + k * 4) >> 24)
	return out
