extends RefCounted
## Meshes as the engine keeps them itself (places in 16 bits, no loops in GDScript to read them): keep(meshes) writes, open(path) reads. A file is {key: what it was made from, meshes: {name: [surface, ...]}, more: anything}.
## Made by dark/rooms/bake.gd. Whoever reads one compares `key` with what it would make today and makes it itself when they differ: an old file is never wrong, only slow.
const FLAGS := Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
const FLAGS2 := FLAGS | Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
static func surface(arrays: Array, lods := {}, two := false) -> Dictionary:
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], lods, FLAGS2 if two else FLAGS); return m.get("_surfaces")[0]
static func keep(path: String, key: int, meshes: Dictionary, more: Variant = null) -> int:
	var b := var_to_bytes({"key": key, "meshes": meshes, "more": more}); var z := b.compress(FileAccess.COMPRESSION_GZIP); var f := FileAccess.open(path, FileAccess.WRITE); f.store_32(b.size()); f.store_buffer(z); f.close(); return z.size()
static func open(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var b := FileAccess.get_file_as_bytes(path); var d: Variant = bytes_to_var(b.slice(4).decompress(b.decode_u32(0), FileAccess.COMPRESSION_GZIP)); return d if d is Dictionary else {}
static func mesh(surfaces: Array) -> ArrayMesh: var m := ArrayMesh.new(); m.set("_surfaces", surfaces); return m

# ------------------------------------------------------------------ all figures and things at once, for the packages (web page, app)
## tools/pack.mjs has dark/tools/pack.gd write them down and folds them (tools/mesh.mjs); the .json files go without their bodies. web/mesh.js makes dark/pack.bin of that before the engine starts: JSON, then the bytes as the engine wants them.
## fill() lays the finished meshes where their readers look first (their static caches). In the project folder there is no pack.bin and everybody reads his .json, so nothing can be stale.
const FILE := "res://dark/pack.bin"
static func fill() -> void:
	if not FileAccess.file_exists(FILE): return
	var b := FileAccess.get_file_as_bytes(FILE); var h := b.decode_u32(0); var list: Array = JSON.parse_string(b.slice(4, 4 + h).get_string_from_utf8()); var z := 4 + h; var form := {}
	for two: bool in [false, true]:                                  # what the engine calls this layout today
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP]); a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK]); var c := PackedByteArray(); c.resize(12); a[Mesh.ARRAY_CUSTOM0] = c; a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])      # without it the layout says "no triangles list" and surface_get_arrays() gives none back: armour lay and hung there invisible on the page
		if two: a[Mesh.ARRAY_CUSTOM1] = c
		form[two] = surface(a, {}, two).format
	var take := func(at: Array, i := 0) -> PackedByteArray: return b.slice(z + int(at[i]), z + int(at[i]) + int(at[i + 1]))
	for o: Dictionary in list:
		var s := {"primitive": Mesh.PRIMITIVE_TRIANGLES, "format": form[o.a[1] >= o.n * 8], "vertex_data": take.call(o.v), "vertex_count": int(o.n), "attribute_data": take.call(o.a), "index_data": take.call(o.i), "index_count": int(o.m), "aabb": AABB(Vector3(o.box[0], o.box[1], o.box[2]), Vector3(o.box[3], o.box[4], o.box[5]))}
		var l := []; for x: Array in o.lods: l.append(float(x[0])); l.append(take.call(x, 1))
		if l: s.lods = l
		var to: Dictionary = load("res://dark/" + o.file).get(o["var"]); var m := mesh([s])
		if o.part == "": to[o.key] = m
		else:
			if not to.has(o.key): to[o.key] = {}
			to[o.key][o.part] = m
			if o.get("bones") != null: to[o.key].bones = o.bones
