extends RefCounted
## Meshes of dark/hands/bake/bake.mjs, for heroes, hands and weapons. CUSTOM0 = material*16, occlusion, bone, bone; CUSTOM1 = edge (.5 flat, 1 sharp, 0 groove), paint (grime on purpose), weight of the first bone.
static var _json := {}
static var _mesh := {}
static func json(path: String) -> Dictionary:                  # "heroes/knight" = dark/heroes/mesh/knight.json
	if not _json.has(path):
		var s := path.split("/"); var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://dark/%s/mesh/%s.json" % [s[0], s[1]]))
		if j == null: push_error("no mesh " + path); return {}
		_json[path] = j
	return _json[path]
static func bones(path: String) -> Array: return json(path).get("bones", [])
## from = the finest level that is used: 0 in one's own hands, 1 for what a friend carries
static func mesh(path: String, from := 0) -> ArrayMesh:
	var key := "%s#%d" % [path, from]
	if _mesh.has(key): return _mesh[key]
	var l: Array = json(path).levels; from = mini(from, l.size() - 1); var a := _part(l[from]); var lods := {}
	for j in range(from + 1, l.size()):
		var f := _part(l[j]); var ix: PackedInt32Array = f[Mesh.ARRAY_INDEX]; var n := (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		for i in ix.size(): ix[i] += n
		lods[float(l[j].e)] = ix
		for k: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1]: var all: Variant = a[k]; all.append_array(f[k]); a[k] = all
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	_mesh[key] = m
	return m
static func triangles(path: String) -> Array: return (json(path).levels as Array).map(func(l): return int(l.t))
static func _part(p: Dictionary) -> Array:
	var n := int(p.n); var m := int(p.t) * 3; var b := Marshalls.base64_to_raw(p.d).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	var a := []; a.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array(); v.resize(n); var k := PackedVector3Array(); k.resize(n); var c := PackedByteArray(); c.resize(n * 4); var e := PackedByteArray(); e.resize(n * 4); var ix := PackedInt32Array(); ix.resize(m)
	var x := 0; var y := 0; var z := 0; var n2 := n * 2; var n4 := n * 4; var at := n * 6; var ac := n * 9
	for i in n:
		x += b.decode_s16(i * 2); y += b.decode_s16(n2 + i * 2); z += b.decode_s16(n4 + i * 2)
		v[i] = Vector3(x, y, z) / 8192.0
		k[i] = Vector3(b.decode_s8(at + i), b.decode_s8(at + n + i), b.decode_s8(at + n2 + i)) * 0.007874
		var i4 := i * 4; c[i4] = b[ac + i]; c[i4 + 1] = b[ac + n + i]; c[i4 + 2] = b[ac + n4 + i]; c[i4 + 3] = b[ac + n4 + n + i]
		e[i4] = b[ac + n2 + i]; e[i4 + 1] = b[ac + n2 + n + i]; e[i4 + 2] = b[ac + n4 + n2 + i]
	var top := 0; var q := n * 16
	for i in m:
		var d := b.decode_u16(q + i * 2); ix[i] = top - d
		if d == 0: top += 1
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = k; a[Mesh.ARRAY_CUSTOM0] = c; a[Mesh.ARRAY_CUSTOM1] = e; a[Mesh.ARRAY_INDEX] = ix
	return a
