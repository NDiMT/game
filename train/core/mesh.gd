extends RefCounted
## Meshes, one layout for all of them, so that one shader (picture/toon.gdshader) can draw everything. Made by picture/make/lib.py, read here:
##   i32 corners, indices, solid (so many of the indices are paint; behind them come ink hulls and drawn lines, which throw no shadow), then place f32x3, normal f32x3, uv f32x2 (metres on the skin: hatching runs across u), uv2 f32x2 (kind, black), colour f32x4 (as painted; alpha of ink = half its width), bones u8x4 (a, b, how far from a to b, knee + 1), indices u32
##   kind: 0 paint 1 metal 2 never in shade (eyes, glow) 3 ink (also the hull) 4 smoke 6 ground.     black 0..1: how much it lies in the dark
## get_("train/mesh/gun")      reads res://train/mesh/gun.bin once -> ArrayMesh; its meta "solid" is the same without ink, for the sun's picture; "t" its triangles
## of(key, parts)              puts one together out of plain bodies, once, and draws its ink line round each: for what is small, far or not yet modelled. part [body, place, turn in degrees, size, "colour", {code, ink, black}]
##                             body "ball" "lump" (a coarse ball) "blade" (a leaf, 2 triangles) "rod" (height 1, foot at 0) "cone" "box" "disc"; code 0 paint 2 metal 4 shines; ink 1 = the usual line, 0 none. Nothing under .12 m gets a line
const INK := Color("#1d0f2b")
const FLAT := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
static var _all := {}
static func get_(n: String) -> ArrayMesh:
	if not _all.has(n): _all[n] = _read(n)
	return _all[n]
static func has(n: String) -> bool: return _all.has(n) or FileAccess.file_exists("res://%s.bin" % n)
static func _read(n: String) -> ArrayMesh:
	var b := FileAccess.get_file_as_bytes("res://%s.bin" % n); if b.is_empty(): push_error("no mesh " + n); return ArrayMesh.new()
	var v := b.decode_s32(0); var m := b.decode_s32(4); var s := b.decode_s32(8); var at := [12]; var a := []; a.resize(Mesh.ARRAY_MAX); var cut := func(k: int) -> PackedByteArray: at[0] += k; return b.slice(at[0] - k, at[0])
	a[Mesh.ARRAY_VERTEX] = cut.call(v * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = cut.call(v * 12).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = cut.call(v * 8).to_vector2_array(); a[Mesh.ARRAY_TEX_UV2] = cut.call(v * 8).to_vector2_array()
	a[Mesh.ARRAY_COLOR] = cut.call(v * 16).to_color_array(); a[Mesh.ARRAY_CUSTOM0] = cut.call(v * 4); a[Mesh.ARRAY_INDEX] = cut.call(m * 4).to_int32_array(); return _make(a, s, FLAT)
static func _make(a: Array, solid: int, flags: int) -> ArrayMesh:
	var o := ArrayMesh.new(); var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, flags); o.set_meta("t", ix.size() / 3)
	if solid > 0 and solid < ix.size(): a[Mesh.ARRAY_INDEX] = ix.slice(0, solid); var q := ArrayMesh.new(); q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, flags); o.set_meta("solid", q)
	return o

static func of(key: String, parts: Array) -> ArrayMesh:
	if _all.has(key): return _all[key]
	var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var c := PackedColorArray(); var ix := PackedInt32Array(); var ink := PackedInt32Array()
	for p: Array in parts:
		var a := _body(p[0]); var size: Vector3 = p[3] if p[3] is Vector3 else Vector3.ONE * p[3]; var x := Transform3D(Basis.from_euler(p[2] * (PI / 180.0)).scaled_local(size), p[1]); var nx := x.basis.inverse().transposed(); var o: Dictionary = p[5] if p.size() > 5 else {}; var at := v.size(); var col := Color(p[4]); var code: int = {2: 1, 4: 2, 6: 2}.get(int(o.get("code", 0)), 0); var round_ := maxf(size.x, size.z) * 1.6
		for i in a[0].size(): var q: Vector3 = a[0][i]; v.append(x * q); n.append((nx * a[1][i]).normalized()); uv.append(Vector2(q.y * size.y + q.x * size.x * 0.3, (q.x + q.z) * round_)); uv2.append(Vector2(code, o.get("black", 0.0))); c.append(col)
		for i: int in a[2]: ix.append(at + i)
		if p[0] == "blade" or float(o.get("ink", 1.0)) <= 0.0 or size.length() < 0.16: continue
		at = v.size(); for i in a[3].size(): v.append(x * a[3][i]); n.append((nx * a[4][i]).normalized()); uv.append(Vector2.ZERO); uv2.append(Vector2(3, 1)); c.append(Color(INK.r, INK.g, INK.b, 0.56 * float(o.get("ink", 1.0))))
		for i: int in a[5]: ink.append(at + i)
	var r := []; r.resize(Mesh.ARRAY_MAX); var s := ix.size(); ix.append_array(ink); r[Mesh.ARRAY_VERTEX] = v; r[Mesh.ARRAY_NORMAL] = n; r[Mesh.ARRAY_TEX_UV] = uv; r[Mesh.ARRAY_TEX_UV2] = uv2; r[Mesh.ARRAY_COLOR] = c; r[Mesh.ARRAY_INDEX] = ix
	_all[key] = _make(r, s, 0) if v else ArrayMesh.new(); return _all[key]
static var _bodies := {}
static func _body(k: String) -> Array:                          # places, normals, indices; then the same skin turned inside out for its line: each corner once, with a smooth normal
	if _bodies.has(k): return _bodies[k]
	var m: PrimitiveMesh; var up := 0.0
	match k:
		"ball": var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 11; s.rings = 5; m = s
		"lump": var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 8; s.rings = 3; m = s
		"blade": var f := Vector3(0, 0.62, 0.78); _bodies[k] = [PackedVector3Array([Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(0.05, 1, 0), Vector3(0.5, 0, 0), Vector3(-0.5, 0, 0), Vector3(0.05, 1, 0)]), PackedVector3Array([f, f, f, f, f, f]), PackedInt32Array([0, 2, 1, 3, 5, 4])]; return _bodies[k]      # a leaf: 2 triangles
		"box": var s := BoxMesh.new(); s.size = Vector3.ONE; m = s
		"disc": var s := CylinderMesh.new(); s.top_radius = 0.5; s.bottom_radius = 0.5; s.height = 1.0; s.radial_segments = 11; s.rings = 0; m = s; up = 0.5
		_: var s := CylinderMesh.new(); s.top_radius = 0.36 if k == "rod" else 0.02; s.bottom_radius = 0.5; s.height = 1.0; s.radial_segments = 8; s.rings = 0; m = s; up = 0.5
	var a := m.get_mesh_arrays(); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	if up > 0.0: for i in v.size(): v[i].y += up
	var no := {}; var hv := PackedVector3Array(); var hn := PackedVector3Array(); var hi := PackedInt32Array(); var to: Array[int] = []
	for i in v.size():
		var q := Vector3i((v[i] * 200.0).round()); if not no.has(q): no[q] = hv.size(); hv.append(v[i]); hn.append(Vector3.ZERO)
		to.append(no[q]); hn[no[q]] += n[i]
	for i in hn.size(): hn[i] = hn[i].normalized()
	for i in range(0, ix.size(), 3): if to[ix[i]] != to[ix[i + 1]] and to[ix[i + 1]] != to[ix[i + 2]] and to[ix[i]] != to[ix[i + 2]]: hi.append_array([to[ix[i]], to[ix[i + 2]], to[ix[i + 1]]])
	_bodies[k] = [v, n, ix, hv, hn, hi]; return _bodies[k]
## 20 numbers of a MultiMesh for one copy: all of them use colours AND custom data (with only one of the two WebGL makes rubbish)
static func one(x: Transform3D, c := Color.WHITE, k := Color(0, 0, 0, 0)) -> PackedFloat32Array:
	var b := x.basis; var o := x.origin; return PackedFloat32Array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, c.r, c.g, c.b, c.a, k.r, k.g, k.b, k.a])
static func many(m: Mesh, buf: PackedFloat32Array) -> MultiMesh:
	var q := MultiMesh.new(); q.transform_format = MultiMesh.TRANSFORM_3D; q.use_colors = true; q.use_custom_data = true; q.mesh = m; q.instance_count = buf.size() / 20; if buf: q.buffer = buf
	return q
