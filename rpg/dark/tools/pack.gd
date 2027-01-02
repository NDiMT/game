extends SceneTree
## Every mesh of dark/*/mesh/*.json, read by its own reader, written down plainly for tools/mesh.mjs:   godot --headless --path . -s dark/tools/pack.gd -- out=<file>
## u32 length, then JSON [{file (the reader), var (its static cache), key (what lies there), part ("" the mesh itself, else "near" "far"), bones?, n corners, at (place in the rest), two (CUSTOM1 too), lists [[m, edge or 0]]}], then for each: places 3 f32, normals 3 f32, CUSTOM0 4 bytes, CUSTOM1 4 bytes, indices u32
const READERS := {"beasts/mesh.gd": "_kept", "king/base.gd": "_read", "hands/mesh.gd": "_mesh", "arms/mesh.gd": "_mesh"}
var list := []; var data := PackedByteArray()
func _index(b: PackedByteArray, wide: bool) -> PackedInt32Array:
	var ix := PackedInt32Array(); ix.resize(b.size() / (4 if wide else 2))
	for i in ix.size(): ix[i] = b.decode_u32(i * 4) if wide else b.decode_u16(i * 2)
	return ix
func add(file: String, key: String, part: String, m: ArrayMesh, bones: Variant = null) -> void:
	var a := m.surface_get_arrays(0); var s: Dictionary = m.get("_surfaces")[0]; var l: Array = s.get("lods", []); var n: int = s.vertex_count
	var o := {"file": file, "var": READERS[file], "key": key, "part": part, "n": n, "at": data.size(), "two": a[Mesh.ARRAY_CUSTOM1] != null, "lists": [[a[Mesh.ARRAY_INDEX].size(), 0.0]]}
	if bones != null: o.bones = bones
	data.append_array((a[Mesh.ARRAY_VERTEX] as PackedVector3Array).to_byte_array()); data.append_array((a[Mesh.ARRAY_NORMAL] as PackedVector3Array).to_byte_array()); data.append_array(a[Mesh.ARRAY_CUSTOM0])
	if o.two: data.append_array(a[Mesh.ARRAY_CUSTOM1])
	data.append_array((a[Mesh.ARRAY_INDEX] as PackedInt32Array).to_byte_array())
	for i in range(0, l.size(), 2): var ix := _index(l[i + 1], n > 65535); o.lists.append([ix.size(), l[i]]); data.append_array(ix.to_byte_array())      # length of an edge, indices, ...
	list.append(o)
func _init() -> void:
	var out := "res://dark/pack.raw"
	for a in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.substr(4)
	var kit: GDScript = load("res://dark/rooms/kit.gd"); kit.baked(""); print("KIT old" if kit._bin.is_empty() else "KIT fits")
	for dir in DirAccess.get_directories_at("res://dark"):
		if dir in ["nave", "rooms"] or not DirAccess.dir_exists_absolute("res://dark/%s/mesh" % dir): continue
		for f in DirAccess.get_files_at("res://dark/%s/mesh" % dir):
			if not f.ends_with(".json"): continue
			var n := f.get_basename(); var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://dark/%s/mesh/%s" % [dir, f]))
			if j.has("near"):
				var r := "king/base.gd" if dir == "king" else "beasts/mesh.gd"; var m: Dictionary = load("res://dark/" + r).call("read" if dir == "king" else "model", n)
				add(r, n, "near", m.near, m.bones); add(r, n, "far", m.far)
			elif j.has("levels"): for k in mini(1 if n.left(2) in ["a_", "g_", "c_"] else 2, j.levels.size()): add("hands/mesh.gd", "%s/%s#%d" % [dir, n, k], "", load("res://dark/hands/mesh.gd").mesh(dir + "/" + n, k))
			else: add("arms/mesh.gd", dir + "/" + n, "", load("res://dark/arms/mesh.gd").mesh(dir + "/" + n))
	add("arms/mesh.gd", "arms/hand#low", "", load("res://dark/arms/mesh.gd").coarse("arms/hand"))      # the knight's hand on the low tier
	var head := JSON.stringify(list).to_utf8_buffer(); var w := FileAccess.open(out, FileAccess.WRITE); w.store_32(head.size()); w.store_buffer(head); w.store_buffer(data); w.close(); print("RAW ", list.size(), " meshes, ", data.size() / 1024, " KB"); quit()
