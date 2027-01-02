extends RefCounted
## Meshes, one layout for all of them, so that one shader can draw everything (the layout of looks/ember, which the player chose):
##   COLOR  rgb = square root of the colour, a = how much light goes through (leaf 0.7, wax 0.3, stone 0)      NORMAL
##   UV     x = occlusion 0..1, y = polish 0..1        UV2   x = how far it gives in the wind (m), y = code + 8 * bone: code 0 wax, 1 ceramic, 2 metal, 3 ice, 4 shines by itself, 6 flame
## get_("country/mesh/stones")       reads res://country/mesh/stones.bin (tools/bake/sdf.mjs writes them) -> ArrayMesh; get_(name, 1) its coarse twin for shadows and for far away
## of(key, parts)                    puts one together out of plain bodies, once: part [body, place, turn in degrees, size, "colour", {through, polish, give, code, dark}]; body "ball" "lump" (a coarse ball) "blade" (a leaf, 2 triangles) "rod" (height 1, foot at 0) "cone" "box" "disc"
const LAYOUT := "u32 levels, [u32 corners, u32 indices] each; then per level: places f32x3, normals f32x3, uv f32x2, uv2 f32x2, colour u8x4, indices u32"
static var _all := {}
static func get_(n: String, level := 0) -> ArrayMesh:
	if not _all.has(n): _all[n] = _read(n)
	return _all[n][mini(level, _all[n].size() - 1)]
static func has(n: String) -> bool: return _all.has(n) or FileAccess.file_exists("res://%s.bin" % n)
static func _read(n: String) -> Array:
	var b := FileAccess.get_file_as_bytes("res://%s.bin" % n); if b.is_empty(): push_error("no mesh " + n); return [ArrayMesh.new()]
	var k := b.decode_u32(0); var at := 4 + 8 * k; var o := []
	for i in k:
		var v := b.decode_u32(4 + 8 * i); var m := b.decode_u32(8 + 8 * i); var q := []; q.resize(Mesh.ARRAY_MAX); var take := [at]
		var cut := func(bytes: int) -> PackedByteArray: take[0] += bytes; return b.slice(take[0] - bytes, take[0])
		q[Mesh.ARRAY_VERTEX] = cut.call(v * 12).to_vector3_array(); q[Mesh.ARRAY_NORMAL] = cut.call(v * 12).to_vector3_array(); q[Mesh.ARRAY_TEX_UV] = cut.call(v * 8).to_vector2_array(); q[Mesh.ARRAY_TEX_UV2] = cut.call(v * 8).to_vector2_array()
		var im := Image.create_from_data(v, 1, false, Image.FORMAT_RGBA8, cut.call(v * 4)) if v <= 16384 else null      # the engine turns bytes into colours, not a loop here
		if im: im.convert(Image.FORMAT_RGBAF); q[Mesh.ARRAY_COLOR] = im.get_data().to_color_array()
		q[Mesh.ARRAY_INDEX] = cut.call(m * 4).to_int32_array(); at = take[0]; var a := ArrayMesh.new(); a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q); o.append(a)
	return o

static func of(key: String, parts: Array) -> ArrayMesh:
	if _all.has(key): return _all[key][0]
	var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	for p: Array in parts:
		var a := _body(p[0]); var x := Transform3D(Basis.from_euler(p[2] * (PI / 180.0)).scaled_local(p[3] if p[3] is Vector3 else Vector3.ONE * p[3]), p[1]); var nx := x.basis.inverse().transposed(); var o: Dictionary = p[5] if p.size() > 5 else {}; var at := v.size(); var l := Color(p[4]).srgb_to_linear(); var col := Color(sqrt(l.r), sqrt(l.g), sqrt(l.b), o.get("through", 0.15))
		for i in a[0].size():
			var q: Vector3 = a[0][i]; v.append(x * q); n.append((nx * a[1][i]).normalized()); uv.append(Vector2(lerpf(1.0 - o.get("dark", 0.45), 1.0, clampf(q.y + 0.5 if p[0] in ["ball", "box"] else q.y, 0.0, 1.0)), o.get("polish", 0.3))); uv2.append(Vector2(float(o.get("give", 0.0)) * clampf(q.y, 0.0, 1.0), o.get("code", 0))); c.append(col)
		for i: int in a[2]: ix.append(at + i)
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = v; r[Mesh.ARRAY_NORMAL] = n; r[Mesh.ARRAY_TEX_UV] = uv; r[Mesh.ARRAY_TEX_UV2] = uv2; r[Mesh.ARRAY_COLOR] = c; r[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); _all[key] = [m]; return m
static var _bodies := {}
static func _body(k: String) -> Array:
	if _bodies.has(k): return _bodies[k]
	var m: PrimitiveMesh; var up := 0.0
	match k:
		"ball": var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 12; s.rings = 6; m = s
		"lump": var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 8; s.rings = 3; m = s              # smoke: 48 triangles
		"blade": _bodies[k] = [PackedVector3Array([Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(0.05, 1, 0), Vector3(0.5, 0, 0), Vector3(-0.5, 0, 0), Vector3(0.05, 1, 0)]), PackedVector3Array([Vector3(0, 0.6, 0.8), Vector3(0, 0.6, 0.8), Vector3(0, 0.6, 0.8), Vector3(0, 0.6, 0.8), Vector3(0, 0.6, 0.8), Vector3(0, 0.6, 0.8)]), PackedInt32Array([0, 2, 1, 3, 5, 4])]; return _bodies[k]      # a leaf: 2 triangles
		"box": var s := BoxMesh.new(); s.size = Vector3.ONE; m = s
		"disc": var s := CylinderMesh.new(); s.top_radius = 0.5; s.bottom_radius = 0.5; s.height = 1.0; s.radial_segments = 12; s.rings = 0; m = s; up = 0.5
		_: var s := CylinderMesh.new(); s.top_radius = 0.36 if k == "rod" else 0.02; s.bottom_radius = 0.5; s.height = 1.0; s.radial_segments = 8; s.rings = 0; m = s; up = 0.5
	var a := m.get_mesh_arrays(); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	if up > 0.0: for i in v.size(): v[i].y += up
	_bodies[k] = [v, a[Mesh.ARRAY_NORMAL], a[Mesh.ARRAY_INDEX]]; return _bodies[k]
## 20 numbers of a MultiMesh for one copy: all of them use colours AND custom data (with only one of the two WebGL makes rubbish)
static func one(x: Transform3D, c := Color.WHITE, k := Color(0, 0, 0, 0)) -> PackedFloat32Array:
	var b := x.basis; var o := x.origin; return PackedFloat32Array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, c.r, c.g, c.b, c.a, k.r, k.g, k.b, k.a])
static func many(m: Mesh, buf: PackedFloat32Array) -> MultiMesh:
	var q := MultiMesh.new(); q.transform_format = MultiMesh.TRANSFORM_3D; q.use_colors = true; q.use_custom_data = true; q.mesh = m; q.instance_count = buf.size() / 20; if buf: q.buffer = buf
	return q
