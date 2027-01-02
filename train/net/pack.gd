extends RefCounted
## Plain values to few bytes and back: null, bool, int, float (kept to 1/100), String, Array, Dictionary, PackedByteArray. Vectors: use v().
## What comes in was written by strangers: decode() never trusts a length, returns null when something is wrong; check types with num(), vec(), text(), list().

static func encode(x: Variant) -> PackedByteArray:
	var b := PackedByteArray(); _w(b, x)
	return b

static func _len(b: PackedByteArray, n: int) -> void:
	while n >= 128: b.append(n & 127 | 128); n >>= 7
	b.append(n)

static func _w(b: PackedByteArray, x: Variant) -> void:
	match typeof(x):
		TYPE_NIL: b.append(0xc0)
		TYPE_BOOL: b.append(0xc2 if x else 0xc1)
		TYPE_INT:
			if x >= 0 and x < 128: b.append(x)
			elif x >= 0: b.append(0xc4); _len(b, x)
			else: b.append(0xc3); _len(b, -x)
		TYPE_FLOAT:
			var i := roundi(clampf(x, -2e7, 2e7) * 100.0) if is_finite(x) else 0
			b.append(0xc5); _len(b, i << 1 if i >= 0 else (-i << 1) - 1)
		TYPE_STRING, TYPE_STRING_NAME:
			var s := String(x).to_utf8_buffer()
			if s.size() < 32: b.append(0xa0 + s.size())
			else: b.append(0xc8); _len(b, s.size())
			b.append_array(s)
		TYPE_PACKED_BYTE_ARRAY: b.append(0xca); _len(b, x.size()); b.append_array(x)
		TYPE_ARRAY:
			if x.size() < 16: b.append(0x80 + x.size())
			else: b.append(0xc6); _len(b, x.size())
			for y in x: _w(b, y)
		TYPE_DICTIONARY:
			if x.size() < 16: b.append(0x90 + x.size())
			else: b.append(0xc7); _len(b, x.size())
			for k in x: _w(b, k); _w(b, x[k])
		TYPE_VECTOR3: _w(b, [x.x, x.y, x.z])
		_: push_error("pack: cannot send " + type_string(typeof(x))); b.append(0xc0)

static func decode(b: PackedByteArray) -> Variant:
	var at := [0, true]
	var x: Variant = _r(b, at, 0)
	return x if at[1] else null

static func _n(b: PackedByteArray, at: Array) -> int:
	var n := 0; var s := 0
	while at[0] < b.size() and s < 49:
		var c := b[at[0]]; at[0] += 1; n |= (c & 127) << s; s += 7
		if c < 128: return n
	at[1] = false
	return 0

static func _r(b: PackedByteArray, at: Array, deep: int) -> Variant:
	if at[0] >= b.size() or deep > 8: at[1] = false
	if not at[1]: return null
	var c := b[at[0]]; at[0] += 1
	if c < 0x80: return c
	if c < 0x90: return _list(b, at, c - 0x80, deep)
	if c < 0xa0: return _dict(b, at, c - 0x90, deep)
	if c < 0xc0: return _str(b, at, c - 0xa0)
	match c:
		0xc0: return null
		0xc1: return false
		0xc2: return true
		0xc3: return -_n(b, at)
		0xc4: return _n(b, at)
		0xc5:
			var i := _n(b, at)
			return (i >> 1 if i & 1 == 0 else -((i + 1) >> 1)) * 0.01
		0xc6: return _list(b, at, _n(b, at), deep)
		0xc7: return _dict(b, at, _n(b, at), deep)
		0xc8: return _str(b, at, _n(b, at))
		0xca:
			var n := _n(b, at)
			if at[0] + n > b.size(): at[1] = false; return null
			at[0] += n
			return b.slice(at[0] - n, at[0])
	at[1] = false
	return null

static func _str(b: PackedByteArray, at: Array, n: int) -> Variant:
	if at[0] + n > b.size(): at[1] = false; return null
	at[0] += n
	return b.slice(at[0] - n, at[0]).get_string_from_utf8()
static func _list(b: PackedByteArray, at: Array, n: int, deep: int) -> Variant:
	if n > b.size() - at[0]: at[1] = false; return null
	var o := []
	for i in n: o.append(_r(b, at, deep + 1))
	return o
static func _dict(b: PackedByteArray, at: Array, n: int, deep: int) -> Variant:
	if n * 2 > b.size() - at[0]: at[1] = false; return null
	var o := {}
	for i in n:
		var k: Variant = _r(b, at, deep + 1)
		if not (k is String or k is int): at[1] = false; return null
		o[k] = _r(b, at, deep + 1)
	return o

# ------------------------------------------------------------------ reading what came in
static func num(x: Variant, or_: float = 0.0) -> float: return float(x) if x is float or x is int else or_
static func whole(x: Variant, or_ := 0) -> int: return int(x) if x is int or x is float else or_
static func text(x: Variant, most := 24) -> String: return x.left(most) if x is String else ""
static func list(x: Variant, least := 0) -> Array: return x if x is Array and x.size() >= least else []
static func dict(x: Variant) -> Dictionary: return x if x is Dictionary else {}
static func vec(x: Variant) -> Vector3: return x if x is Vector3 else Vector3(num(x[0]), num(x[1]), num(x[2])) if x is Array and x.size() >= 3 else Vector3.ZERO
static func at(l: Variant, i: int, or_: Variant = null) -> Variant: return l[i] if l is Array and i < l.size() else or_
