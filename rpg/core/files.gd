extends RefCounted
## Everything that is read from the project at run time. Nothing here needs the editor's import step.

static var _json := {}
static var _mesh := {}
static var _font := {}

static func text(path: String) -> String:
	return FileAccess.get_file_as_string("res://" + path)

static func json(path: String) -> Variant:
	if not _json.has(path): _json[path] = JSON.parse_string(text(path))
	return _json[path]

## A baked mesh: mesh("props/urn") is part "urn" of art/mesh/props.json. Cached. null and an error when missing.
static func mesh(id: String) -> ArrayMesh:
	if _mesh.has(id): return _mesh[id]
	var s := id.split("/")
	var file: Variant = json("art/mesh/%s.json" % s[0])
	if file == null or not file.parts.has(s[1]):
		push_error("no mesh " + id); return null
	var p: Dictionary = file.parts[s[1]]
	var a := _part(p, p.has("w")); var lods := {}
	if p.has("f"):                                                    # the coarse one for far away: its corners behind those of the fine one
		var f := _part(p.f, p.has("w")); var ix: PackedInt32Array = f[Mesh.ARRAY_INDEX]; var n := int(p.n)
		for i in ix.size(): ix[i] += n
		lods[float(p.f.e)] = ix
		for k: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0]: var all: Variant = a[k]; all.append_array(f[k]); a[k] = all
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	_mesh[id] = m
	return m

## Reads all baked meshes ahead of time, so that no room and no monster has to wait for one. Give it microseconds; true when done.
static var _cold: Array = [null]
static func warm(budget: int) -> bool:
	var t := Time.get_ticks_usec()
	if _cold == [null]: _cold = Array(DirAccess.get_files_at("res://art/mesh")).filter(func(f): return f.ends_with(".json")).map(func(f): return f.trim_suffix(".json"))
	while not _cold.is_empty() and Time.get_ticks_usec() - t < budget:
		var id: String = _cold.pop_back()
		if id.contains("/"): mesh(id)
		else: for part in json("art/mesh/%s.json" % id).parts: _cold.append(id + "/" + part)
	return _cold.is_empty()

static func has_mesh(id: String) -> bool:
	var s := id.split("/")
	if not FileAccess.file_exists("res://art/mesh/%s.json" % s[0]): return false
	return json("art/mesh/%s.json" % s[0]).parts.has(s[1])

## Where the joint of a part sits in its body (bake.json "at"), so that a part can be put back in its place.
static func mesh_at(id: String) -> Vector3:
	var s := id.split("/"); var p: Dictionary = json("art/mesh/%s.json" % s[0]).parts[s[1]]
	return Vector3(p.at[0], p.at[1], p.at[2]) if p.has("at") else Vector3.ZERO

## The bones of a model: [[name, parent or -1, x, y, z of the joint], ...]. Its mesh is mesh("<name>/all").
static func bones(name: String) -> Array: return json("art/mesh/%s.json" % name).bones

## "Jacquard24" for names, "Jersey10" for the rest. Their pixels fall on ours only at these sizes: Jersey10 at 19 (or 37), Jacquard24 at 22 (small) and 43.
static func font(name: String) -> FontFile:
	if not _font.has(name):
		var f := FontFile.new()
		f.data = FileAccess.get_file_as_bytes("res://art/fonts/%s.ttf.bin" % name)
		f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		_font[name] = f
	return _font[name]

static func _part(p: Dictionary, bones: bool) -> Array: return _unpack(Marshalls.base64_to_raw(p.d).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP), int(p.n), int(p.t) * 3, bones)
static func _unpack(b: PackedByteArray, n: int, m: int, bones := false) -> Array:    # the layout is described in tools/bake/bake.mjs
	var a := []; a.resize(Mesh.ARRAY_MAX)
	var v := PackedVector3Array(); v.resize(n); var k := PackedVector3Array(); k.resize(n); var c := PackedByteArray(); c.resize(n * 4); var ix := PackedInt32Array(); ix.resize(m)
	var x := 0; var y := 0; var z := 0; var n2 := n * 2; var n4 := n * 4; var at := n * 6; var ac := n * 9
	for i in n:
		x += b.decode_s16(i * 2); y += b.decode_s16(n2 + i * 2); z += b.decode_s16(n4 + i * 2)
		v[i] = Vector3(x, y, z) * 0.0009765625
		k[i] = Vector3(b.decode_s8(at + i), b.decode_s8(at + n + i), b.decode_s8(at + n2 + i)) * 0.007874
		c[i * 4] = b[ac + i]; c[i * 4 + 1] = b[ac + n + i]
	if bones:                                                        # which bones a corner hangs on (art/rig.gd)
		for i in n: c[i * 4 + 2] = b[n * 11 + i]; c[i * 4 + 3] = b[n * 12 + i]
	var top := 0; var p := n * (13 if bones else 11)
	for i in m:
		var d := b.decode_u16(p + i * 2); ix[i] = top - d
		if d == 0: top += 1
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = k; a[Mesh.ARRAY_CUSTOM0] = c; a[Mesh.ARRAY_INDEX] = ix
	return a
