extends RefCounted
## Meshes as the engine keeps them itself (places in 16 bits, no loops in GDScript to read them): keep(meshes) writes, open(path) reads. A file is {key: what it was made from, meshes: {name: [surface, ...]}, more: anything}.
## Made by dark/rooms/bake.gd and dark/tools/pack.gd. Whoever reads one compares `key` with what it would make today and makes it itself when they differ: an old file is never wrong, only slow.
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

# ------------------------------------------------------------------ all figures and things at once, for the web page
## tools/web.mjs has dark/tools/pack.gd write dark/pack.bin and takes the bodies out of the .json files; fill() then lays the finished meshes where their readers look first (their static caches). In the project folder there is no
## pack.bin and everybody reads his .json, so nothing can be stale.
const FILE := "res://dark/pack.bin"
static func fill() -> void:
	var d := open(FILE); if d.is_empty(): return
	for file: String in d.meshes:                                    # reader -> {key: what lies there}
		var s: Array = d.more[file]; var to: Dictionary = load("res://dark/" + file).get(s[0])
		for k: String in d.meshes[file]:
			var x: Dictionary = d.meshes[file][k]; to[k] = mesh(x.all) if x.has("all") else {"bones": x.bones, "near": mesh(x.near), "far": mesh(x.far)}
