extends RefCounted
## Skin, eyes, hair and beard of a living human, laid together from dark/people/people.bin (made by bake/people.py, bake/hair.py).
##   look = {body 0 man 1 woman, face 0..7, mix [another face, 0..1], skin 0..7, age 0..1, hair name or "", haircol 0..8, beard 0..7 (0 none 1 shaved yesterday 2 stubble 3 short 4 long 5 at the chin 6 moustache 7 side whiskers), scar (bits: 1 brow, 2 mouth, 4 burn on the jaw, 8 cheek), eyes 0..6}: what is missing is 0
##   body(look, bare) -> ArrayMesh in one draw; bare: which skin shows besides head and hands: "collar" "feet"        dress(material, look)       eyes_at(look) -> [left, right] before any bone
const Look := preload("res://dark/look.gd")
const AWAY := 0.045                                             # the coarse one from about seven metres
const PARTS := {"head": "0", "mouth": "2", "eyes": "x", "collar": "1", "hands": "3", "feet": "4"}
const TONES := [Vector3(0.66, 0.455, 0.355), Vector3(0.54, 0.345, 0.250), Vector3(0.43, 0.262, 0.165), Vector3(0.315, 0.180, 0.102), Vector3(0.205, 0.112, 0.064), Vector3(0.132, 0.068, 0.041), Vector3(0.080, 0.041, 0.027), Vector3(0.63, 0.425, 0.330)]
const HUES := [[0.70, 0.405, 0.9], [0.68, 0.395, 0.8], [0.67, 0.385, 0.6], [0.66, 0.38, 0.45], [0.64, 0.38, 0.35], [0.63, 0.40, 0.25], [0.64, 0.43, 0.2], [0.68, 0.40, 1.1]]      # green and blue against red in full light, and how one blushes
const LOCKS := [Vector3(0.012, 0.011, 0.011), Vector3(0.032, 0.0245, 0.0165), Vector3(0.078, 0.054, 0.033), Vector3(0.165, 0.112, 0.062), Vector3(0.36, 0.265, 0.155), Vector3(0.235, 0.078, 0.026), Vector3(0.20, 0.20, 0.198), Vector3(0.48, 0.485, 0.482), Vector3(0.115, 0.036, 0.020)]
const IRIS := [Vector3(0.060, 0.026, 0.010), Vector3(0.13, 0.062, 0.020), Vector3(0.12, 0.10, 0.035), Vector3(0.055, 0.115, 0.060), Vector3(0.050, 0.115, 0.185), Vector3(0.13, 0.165, 0.185), Vector3(0.24, 0.13, 0.02)]
const FLAGS := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
static var _h := {}
static var _b := PackedByteArray()
static var _kept := {}
static var _skin: Texture2DArray
static var _face: ImageTexture

static func head() -> Dictionary:
	if _h.is_empty():
		var b := FileAccess.get_file_as_bytes("res://dark/people/people.bin").decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP); var n := b.decode_u32(0); _h = JSON.parse_string(b.slice(4, 4 + n).get_string_from_utf8()); _b = b.slice(4 + n)
	return _h
static func _raw(name: String) -> PackedByteArray: var t: Array = head().table[name]; return _b.slice(int(t[0]), int(t[0]) + int(t[1]))
static func _typed(name: String, type: int, size: int) -> Variant:      # floats as they lie in the file become places without a loop
	if not _kept.has(name): var r := _raw(name); var h := PackedByteArray(); h.resize(8); h.encode_u32(0, type); h.encode_u32(4, r.size() / size); h.append_array(r); _kept[name] = bytes_to_var(h)
	return _kept[name]
static func places(name: String) -> PackedVector3Array: return _typed(name, TYPE_PACKED_VECTOR3_ARRAY, 12)
static func _slope(name: String) -> PackedVector3Array:         # shoulders fall: under the edge of a shirt the skin steps back, or it comes through the cloth
	if not _kept.has(name + "~"):
		var v := places(name).duplicate()
		for i in range(int(head().heads), v.size()):
			var p := v[i]; var x := absf(p.x); if p.y < 1.30 or x > 0.22: continue
			var k := smoothstep(0.066, 0.115, x); p.y -= 0.052 * k; p.z = lerpf(p.z, -0.012 + (p.z + 0.012) * 0.80, maxf(k, 0.0)); v[i] = p
		_kept[name + "~"] = v
	return _kept[name + "~"]
static func flat(name: String) -> PackedVector2Array: return _typed(name, TYPE_PACKED_VECTOR2_ARRAY, 8)
static func whole(name: String) -> PackedInt32Array: return _raw(name).to_int32_array()
static func bones() -> Array: return head().bones

static func sex(look: Dictionary) -> String: return "woman" if int(look.get("body", 0)) == 1 else "man"
static func _add(v: PackedVector3Array, d: PackedVector3Array, k: float) -> void:
	if absf(k) < 0.004: return
	for i in d.size(): v[i] += d[i] * k
static func shape(look: Dictionary) -> PackedVector3Array:
	var g := sex(look); var v := _slope(g).duplicate(); var m: Array = look.get("mix", [0, 0.0]); var k := float(m[1]); _add(v, places("%s_%d" % [g, clampi(int(look.get("face", 0)), 0, 7)]), 1.0 - k); _add(v, places("%s_%d" % [g, clampi(int(m[0]), 0, 7)]), k)
	_add(v, places(g + "_age"), float(look.get("age", 0.0))); var fs: Vector2 = look.get("fists", Vector2.ONE * float(look.get("fist", 0.0))); if look.has("fist") and float(look.fist) == 0.0: fs = Vector2.ZERO
	if fs.x == fs.y: _add(v, places(g + "_fist"), fs.x)
	else: var fd := places(g + "_fist"); for i in range(int(head().heads), v.size()): v[i] += fd[i] * (fs.x if v[i].x < 0.0 else fs.y)
	var h := hash([int(look.get("face", 0)), g, int(look.get("body", 0)), 7]); var a := ((h & 255) / 127.5 - 1.0) * 0.030; var b := (((h >> 8) & 255) / 127.5 - 1.0) * 0.10      # nobody is the same on both sides: the eyes not quite level, the nose a little aside
	for i in int(head().heads): var p := v[i]; if p.y > 1.56: p.y += p.x * a; p.x += maxf(0.0, p.z - 0.105) * b; v[i] = p
	if look.get("cap", false): for i in int(head().heads): var p := v[i]; if p.y > 1.735: v[i] = Vector3(0, 1.70, 0.02) + (p - Vector3(0, 1.70, 0.02)) * lerpf(1.0, 0.86, clampf((p.y - 1.735) / 0.03, 0.0, 1.0))      # under a hat the crown is drawn in, or tall skulls come through
	return v
static func normals(v: PackedVector3Array, ix: PackedInt32Array, pairs: PackedInt32Array) -> PackedVector3Array:
	var n := PackedVector3Array(); n.resize(v.size())
	for t in range(0, ix.size(), 3):
		var a := ix[t]; var b := ix[t + 1]; var c := ix[t + 2]; var p := v[a]; var m := (v[c] - p).cross(v[b] - p); n[a] += m; n[b] += m; n[c] += m
	for i in range(0, pairs.size(), 2): var s := n[pairs[i]] + n[pairs[i + 1]]; n[pairs[i]] = s; n[pairs[i + 1]] = s
	for i in n.size(): n[i] = n[i].normalized()
	return n

static func _throat(v: PackedVector3Array, t: PackedInt32Array, wide: float) -> PackedInt32Array:      # of the shoulders only what a neckline can show
	var o := PackedInt32Array(); var low := 1.60 - wide * 1.45
	for i in range(0, t.size(), 3):
		var ok := true; for k in 3: var p := v[t[i + k]]; if absf(p.x) > wide or p.y < low or p.z < 0.0 and (absf(p.x) > 0.060 or p.y < 1.500): ok = false
		if ok: o.append_array([t[i], t[i + 1], t[i + 2]])
	return o
static func _cuffs(v: PackedVector3Array, t: PackedInt32Array) -> PackedInt32Array:      # under a long sleeve no arm
	var o := PackedInt32Array(); for i in range(0, t.size(), 3): if v[t[i]].y < 1.0 and v[t[i + 1]].y < 1.0 and v[t[i + 2]].y < 1.0: o.append_array([t[i], t[i + 1], t[i + 2]])
	return o
static func body(look: Dictionary, bare: Array = ["collar"], hands := true, wide := 0.115, long := false) -> ArrayMesh:
	var v := shape(look); var ix := PackedInt32Array(); var far := PackedInt32Array()
	for p: String in ["head", "mouth", "eyes"] + (["hands"] if hands else []) + bare: var nr := whole("near_" + PARTS[p]); var fr := whole("far_" + PARTS[p]); ix.append_array(_throat(v, nr, wide) if p == "collar" else _cuffs(v, nr) if p == "hands" and long else nr); far.append_array(_cuffs(v, fr) if p == "hands" and long else fr)
	var n := v.size(); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = normals(v, ix, whole("pairs")); a[Mesh.ARRAY_TEX_UV] = flat("uv")
	if not _kept.has("uv2"):
		var w := _raw("w"); var u := PackedVector2Array(); u.resize(n); var heads := int(head().heads)
		for i in n: u[i] = Vector2(w[i] / 255.0, float(i) if i < heads else -1.0)
		_kept["uv2"] = u; var c := PackedByteArray(); c.resize(n * 4); _kept["c1"] = c; _kept["c0"] = _raw("c0")
	a[Mesh.ARRAY_TEX_UV2] = _kept.uv2; a[Mesh.ARRAY_CUSTOM0] = _kept.c0; a[Mesh.ARRAY_CUSTOM1] = _kept.c1; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {AWAY: far}, FLAGS); m.set_meta("eyes", [v[int(head().eyes[0])], v[int(head().eyes[1])]]); return m

static func hand(look: Dictionary) -> ArrayMesh:                # the right hand and arm alone, for one's own eyes (dark/hands/living.gd)
	var v := shape(look); var t := whole("near_3"); var all := normals(v, t, whole("pairs")); var uv := flat("uv"); var w := _raw("w"); var c := _raw("c0"); var to := {}; var ix := PackedInt32Array(); var p := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); var c0 := PackedByteArray()
	for i in range(0, t.size(), 3):
		if v[t[i]].x > 0.0: continue
		for k in 3:
			var j := t[i + k]; if not to.has(j): to[j] = p.size(); p.append(v[j]); n.append(all[j]); u.append(uv[j]); u2.append(Vector2(w[j] / 255.0, -1.0)); c0.append_array(c.slice(j * 4, j * 4 + 4))
			ix.append(to[j])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = p; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_TEX_UV2] = u2; a[Mesh.ARRAY_CUSTOM0] = c0; var c1 := PackedByteArray(); c1.resize(p.size() * 4); a[Mesh.ARRAY_CUSTOM1] = c1; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, FLAGS); return m

# ------------------------------------------------------------------ hair: a mesh of its own on the same material, so that a helmet can cover it
static var _hh := {}
static var _hb := PackedByteArray()
static var _pics := {}
static func hairs() -> Dictionary:
	if _hh.is_empty():
		var b := FileAccess.get_file_as_bytes("res://dark/people/hair.bin").decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP); var n := b.decode_u32(0); _hh = JSON.parse_string(b.slice(4, 4 + n).get_string_from_utf8()); _hb = b.slice(4 + n)
	return _hh
static func _cut(t: Array) -> PackedByteArray: return _hb.slice(int(t[0]), int(t[0]) + int(t[1]))
static func picture(name: String) -> ImageTexture:
	var t: Array = hairs()[name].pic; var at := int(t[0])             # all styles share one
	if not _pics.has(at): var i := Image.new(); i.load_webp_from_buffer(_cut(t)); i.convert(Image.FORMAT_RGBA8); i.generate_mipmaps(); _pics[at] = ImageTexture.create_from_image(i)
	return _pics[at]
static func hair(look: Dictionary, skin: ArrayMesh) -> ArrayMesh:      # null: nothing grows there
	var name := str(look.get("hair", "")); var h := hairs(); var bd := int(look.get("beard", 0)) if sex(look) == "man" else 0; var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var u2 := PackedVector2Array(); var c0 := PackedByteArray(); var c1 := PackedByteArray(); var ix := PackedInt32Array(); var far := PackedInt32Array()
	if h.has(name) and name != "beard":
		var q: Dictionary = h[name]; var g := sex(look); var sk: Array = head().skull[g]; var a: Array = sk[0]; var b := [0.0, 0.0, 0.0, 0.0]; var m: Array = look.get("mix", [0, 0.0]); var age := float(look.get("age", 0.0))
		for i in 4: b[i] = lerpf(float(sk[1 + int(look.get("face", 0))][i]), float(sk[1 + int(m[0])][i]), float(m[1])) + (float(sk[9][i]) - float(a[i])) * age
		var wide: float = b[0] / float(a[0]); var deep: float = (b[3] - b[2]) / (float(a[3]) - float(a[2])); var z0 := (float(a[2]) + float(a[3])) * 0.5; var z1: float = (b[2] + b[3]) * 0.5; var up: float = b[1] - float(a[1]); var p := _cut(q[g]).to_float32_array(); var r := _cut(q[g + "n"]); var tf := _cut(q.tuft); var e := _cut(q.uv).to_float32_array(); var k := int(q.n)
		v.resize(k); n.resize(k); uv.resize(k); u2.resize(k); c0.resize(k * 4); c1.resize(k * 4)
		for i in k:
			var y := p[i * 3 + 1]; var t := clampf((y - 1.55) / 0.2, 0.0, 1.0); v[i] = Vector3(p[i * 3] * lerpf(1.0, wide, t), y + up * t, (p[i * 3 + 2] - z0) * lerpf(1.0, deep, t) + z0 + (z1 - z0) * t); n[i] = Vector3(r.decode_s8(i * 3), r.decode_s8(i * 3 + 1), r.decode_s8(i * 3 + 2)) * 0.007874
			uv[i] = Vector2(e[i * 2], e[i * 2 + 1]); u2[i] = Vector2(clampf((y - 1.33) / 0.2, 0.0, 1.0), -1.0); c0[i * 4] = 9; c0[i * 4 + 2] = 2; c0[i * 4 + 3] = 1; c1[i * 4] = tf[i * 2]; c1[i * 4 + 1] = tf[i * 2 + 1]
		for w in 2:
			var s := _cut(q.near if w == 0 else q.far).to_int32_array()
			if w == 0: ix = s
			else: far = s
	if bd >= 3: var one := ix.size(); _beard(bd, look, skin, v, n, uv, u2, c0, c1, ix); far.append_array(ix.slice(one + (ix.size() - one) / COATS * 2, one + (ix.size() - one) / COATS * 3)); far.append_array(ix.slice(one + (ix.size() - one) / COATS * 4, one + (ix.size() - one) / COATS * 5))
	if v.is_empty(): return null
	var l := []; l.resize(Mesh.ARRAY_MAX); l[Mesh.ARRAY_VERTEX] = v; l[Mesh.ARRAY_NORMAL] = n; l[Mesh.ARRAY_TEX_UV] = uv; l[Mesh.ARRAY_TEX_UV2] = u2; l[Mesh.ARRAY_CUSTOM0] = c0; l[Mesh.ARRAY_CUSTOM1] = c1; l[Mesh.ARRAY_INDEX] = ix; var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l, [], {AWAY: far}, FLAGS); return mesh
const COATS := 6
static func _beard(kind: int, look: Dictionary, skin: ArrayMesh, v: PackedVector3Array, n: PackedVector3Array, uv: PackedVector2Array, u2: PackedVector2Array, c0: PackedByteArray, c1: PackedByteArray, ix: PackedInt32Array) -> void:      # coats over the skin, each further out and hanging lower
	var a := skin.surface_get_arrays(0); var p: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var q: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var t: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var tri := _cut(hairs().beard.tri).to_int32_array(); var much := _cut(hairs().beard.much); var eye: Vector3 = skin.get_meta("eyes")[0]; var named := {}; var list := PackedInt32Array()
	for i in tri: if not named.has(i): named[i] = list.size(); list.append(i)
	var long: float = [0, 0, 0, 0.011, 0.020, 0.014, 0.013, 0.017][kind]; var hang: float = [0, 0, 0, 0.012, 0.085, 0.030, 0.0, 0.0][kind]
	for k in range(1, COATS + 1):
		var h := float(k) / COATS; var at := v.size()
		for i: int in list:
			var m := much[i] / 255.0; var low := clampf((eye.y - 0.062 - p[i].y) / 0.045, 0.0, 1.0); var mid := clampf(1.25 - absf(p[i].x) / 0.030, 0.0, 1.0)
			if kind == 5: m *= mid
			elif kind == 6: var x := absf(p[i].x); m = smoothstep(0.052, 0.036, x) * smoothstep(0.012, 0.004, absf(p[i].y - (eye.y - 0.052 - maxf(0.0, x - 0.014) * 0.55))) * clampf(p[i].z * 20.0 - 1.0, 0.0, 1.0)
			elif kind == 7: m = maxf(m, 0.8) * smoothstep(0.044, 0.056, absf(p[i].x)) * smoothstep(-0.092, -0.070, p[i].y - eye.y)
			var out := (q[i] * long * h + Vector3(0, -1, 0.10) * hang * h * h * low * (0.35 + 0.65 * mid)) * m; v.append(p[i] + out); n.append((q[i] * 0.8 + Vector3(0, -0.25, 0.25) * low).normalized()); uv.append(t[i]); u2.append(Vector2(1.0, float(i)))
			c0.append_array(PackedByteArray([10, 0, 2, 2])); c1.append_array(PackedByteArray([int(h * 255.0), int(m * 255.0), 0, 0]))
		for i in tri: ix.append(at + int(named[i]))

static func pictures() -> void:
	if _skin: return
	var strip: Image = preload("res://dark/light.gd").picture("res://dark/people/skin.bin"); strip.convert(Image.FORMAT_RGBA8); var s := strip.get_width(); var all: Array[Image] = []
	for i in strip.get_height() / s: var p := strip.get_region(Rect2i(0, i * s, s, s)); p.generate_mipmaps(); all.append(p)
	_skin = Texture2DArray.new(); _skin.create_from_images(all); var b := FileAccess.get_file_as_bytes("res://dark/people/face.bin").decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	_face = ImageTexture.create_from_image(Image.create_from_data(256, b.size() / 1024, false, Image.FORMAT_RGBA8, b))
static func material() -> ShaderMaterial:
	pictures(); var m := Look.shader("people/person"); m.set_shader_parameter("skin", _skin); m.set_shader_parameter("face", _face); m.set_shader_parameter("rows", int(head().rows)); return m
static func dress(m: ShaderMaterial, look: Dictionary, mesh: ArrayMesh) -> void:
	var w := sex(look) == "woman"; var age := float(look.get("age", 0.0)); var hc: Vector3 = LOCKS[clampi(int(look.get("haircol", 1)), 0, LOCKS.size() - 1)]; var tone: Vector3 = TONES[clampi(int(look.get("skin", 0)), 0, TONES.size() - 1)]; var sc := int(look.get("scar", 0)); var bd := int(look.get("beard", 0)) if not w else 0
	m.set_shader_parameter("woman", 1.0 if w else 0.0); m.set_shader_parameter("age", age); m.set_shader_parameter("tone", tone); var hu: Array = HUES[clampi(int(look.get("skin", 0)), 0, HUES.size() - 1)]; m.set_shader_parameter("hue", Vector2(hu[0], hu[1])); m.set_shader_parameter("flush", float(look.get("flush", hu[2]))); m.set_shader_parameter("locks", hc); m.set_shader_parameter("iris", IRIS[clampi(int(look.get("eyes", 0)), 0, IRIS.size() - 1)])
	m.set_shader_parameter("updo", float(str(look.get("hair", "")) in ["tail", "braid", "bun", "sleek"])); m.set_shader_parameter("cheek", (sc >> 3) & 1); m.set_shader_parameter("marks", Vector4(sc & 1, (sc >> 1) & 1, (sc >> 2) & 1, float(look.get("shorn", {"thin": 0.32, "wisps": 0.0}.get(str(look.get("hair", "")), 1.0 if hairs().has(str(look.get("hair", ""))) else 0.0))))); m.set_shader_parameter("stubble", [0.0, 0.34, 0.75, 0.95, 0.95, 0.9, 0.12, 0.25][clampi(bd, 0, 7)]); m.set_shader_parameter("brow", float(look.get("brow", 0.50 if w else 0.66))); m.set_shader_parameter("grime", float(look.get("grime", 0.3)))
	var hn := str(look.get("hair", "")); if hairs().has(hn) and hn != "beard": m.set_shader_parameter("hairs", picture(hn))
	if mesh == null: return
	var e: Array = mesh.get_meta("eyes"); m.set_shader_parameter("eye_l", e[0]); m.set_shader_parameter("eye_r", e[1])
