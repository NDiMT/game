extends SceneTree
## Every mesh of dark/*/mesh/*.json as the engine keeps it, in one file:   godot --headless --path . -s dark/tools/pack.gd -- out=<file>      called by tools/web.mjs; what it is good for: dark/pack.gd fill()
const Pack := preload("res://dark/pack.gd")
const READERS := {"beasts/mesh.gd": "_kept", "king/base.gd": "_read", "hands/mesh.gd": "_mesh", "arms/mesh.gd": "_mesh"}
func small(m: ArrayMesh) -> Array:                             # the same with places, normals in 16 bits
	var a := m.surface_get_arrays(0); var s: Dictionary = m.get("_surfaces")[0]; var lods := {}
	var l: Array = s.get("lods", []); var wide: bool = s.vertex_count > 65535                       # length, indices, length, indices ...
	for i in range(0, l.size(), 2): var b: PackedByteArray = l[i + 1]; var ix := PackedInt32Array(); ix.resize(b.size() / (4 if wide else 2)); lods[float(l[i])] = _read(b, ix, wide)
	return [Pack.surface(a, lods, true)]
func _read(b: PackedByteArray, ix: PackedInt32Array, wide: bool) -> PackedInt32Array:
	for i in ix.size(): ix[i] = b.decode_u32(i * 4) if wide else b.decode_u16(i * 2)
	return ix
func _init() -> void:
	var out := "res://dark/pack.bin"
	for a in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.substr(4)
	var all := {}; var more := {}
	for r: String in READERS: all[r] = {}; more[r] = [READERS[r]]
	for dir in DirAccess.get_directories_at("res://dark"):
		if dir in ["nave", "rooms"] or not DirAccess.dir_exists_absolute("res://dark/%s/mesh" % dir): continue
		for f in DirAccess.get_files_at("res://dark/%s/mesh" % dir):
			if not f.ends_with(".json"): continue
			var n := f.get_basename(); var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dark/%s/mesh/%s" % [dir, f]))
			if j.has("near"):
				var r := "king/base.gd" if dir == "king" else "beasts/mesh.gd"; var m: Dictionary = load("res://dark/" + r).call("read" if dir == "king" else "model", n); all[r][n] = {"bones": m.bones, "near": small(m.near), "far": small(m.far)}
			elif j.has("levels"): for k in 2: all["hands/mesh.gd"]["%s/%s#%d" % [dir, n, k]] = {"all": small(load("res://dark/hands/mesh.gd").mesh(dir + "/" + n, k))}
			else: all["arms/mesh.gd"][dir + "/" + n] = {"all": small(load("res://dark/arms/mesh.gd").mesh(dir + "/" + n))}
	print("PACK %d KB" % (Pack.keep(out, 0, all, more) / 1024)); quit()
