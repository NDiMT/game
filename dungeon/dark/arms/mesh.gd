extends RefCounted
## Meshes of dark/arms/bake/bake.mjs. CUSTOM0 = material*16, occlusion, bones, weight; CUSTOM1 = edge (.5 flat, 1 sharp, 0 groove), paint (grime on purpose).
static var _json := {}
static var _mesh := {}
static func json(path: String) -> Dictionary:                  # "arms/hand" = dark/arms/mesh/hand.json
	if not _json.has(path):
		var s := path.split("/"); var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://dark/%s/mesh/%s.json" % [s[0], s[1]]))
		if j == null: push_error("no mesh " + path); return {}
		_json[path] = j
	return _json[path]
static func bones(path: String) -> Array: return json(path).get("bones", [])
static func mesh(path: String) -> ArrayMesh:
	if _mesh.has(path): return _mesh[path]
	var p: Dictionary = json(path).parts.all; var a := _part(p); var lods := {}
	if p.has("f"):
		var f := _part(p.f); var ix: PackedInt32Array = f[Mesh.ARRAY_INDEX]; var n := int(p.n)
		for i in ix.size(): ix[i] += n
		lods[float(p.f.e)] = ix
		for k: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1]: var all: Variant = a[k]; all.append_array(f[k]); a[k] = all
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	_mesh[path] = m
	return m
## The same with its coarse triangles alone, for what is so near that the engine would always take the fine ones (one's own hands on the low tier)
static func coarse(path: String) -> ArrayMesh:
	var key := path + "#low"
	if _mesh.has(key): return _mesh[key]
	var m := mesh(path); var s: Dictionary = (m.get("_surfaces")[0] as Dictionary).duplicate(); var l: Array = s.get("lods", [])
	if l.is_empty(): _mesh[key] = _melt(m, 0.013); return _mesh[key]
	var ix: PackedByteArray = l[1]; s.index_data = ix; s.index_count = ix.size() / (4 if int(s.vertex_count) > 65535 else 2); s.erase("lods"); m = ArrayMesh.new(); m.set("_surfaces", [s]); _mesh[key] = m; return m
static func _melt(m: ArrayMesh, cell: float) -> ArrayMesh:         # corners that lie so close together and look the same way become one; packed for the page (dark/tools/pack.gd), reckoned here only in the project folder
	var a := m.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var k: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var at := {}; var to := PackedInt32Array(); to.resize(v.size()); var o := PackedInt32Array()
	for i in v.size(): var q := Vector3i((v[i] / cell).floor()) * 2 + Vector3i(int(k[i].x + k[i].y * 0.7 + k[i].z * 0.4 > 0.0), 0, 0); to[i] = at.get_or_add(q, i)
	for i in range(0, ix.size(), 3): var x := to[ix[i]]; var y := to[ix[i + 1]]; var z := to[ix[i + 2]]; if x != y and y != z and z != x: o.append(x); o.append(y); o.append(z)
	a[Mesh.ARRAY_INDEX] = o; var r := ArrayMesh.new(); r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT); return r
static func _part(p: Dictionary) -> Array:
	var n := int(p.n); var m := int(p.t) * 3; var b := Marshalls.base64_to_raw(p.d).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	var a := []; a.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array(); v.resize(n); var k := PackedVector3Array(); k.resize(n); var c := PackedByteArray(); c.resize(n * 4); var e := PackedByteArray(); e.resize(n * 4); var ix := PackedInt32Array(); ix.resize(m)
	var x := 0; var y := 0; var z := 0; var n2 := n * 2; var n4 := n * 4; var at := n * 6; var ac := n * 9
	for i in n:
		x += b.decode_s16(i * 2); y += b.decode_s16(n2 + i * 2); z += b.decode_s16(n4 + i * 2)
		v[i] = Vector3(x, y, z) / 8192.0
		k[i] = Vector3(b.decode_s8(at + i), b.decode_s8(at + n + i), b.decode_s8(at + n2 + i)) * 0.007874
		c[i * 4] = b[ac + i]; c[i * 4 + 1] = b[ac + n + i]; c[i * 4 + 2] = b[ac + n4 + i]; c[i * 4 + 3] = b[ac + n4 + n + i]
		e[i * 4] = b[ac + n2 + i]; e[i * 4 + 1] = b[ac + n2 + n + i]
	var top := 0; var q := n * 15
	for i in m:
		var d := b.decode_u16(q + i * 2); ix[i] = top - d
		if d == 0: top += 1
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = k; a[Mesh.ARRAY_CUSTOM0] = c; a[Mesh.ARRAY_CUSTOM1] = e; a[Mesh.ARRAY_INDEX] = ix
	return a
