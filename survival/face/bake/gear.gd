extends SceneTree
## tools/gd.sh 50 -s face/bake/gear.gd -- out=<folder>     writes the bodies of people/gear.gd as plain triangles for gear.py: <folder>/<item>.tri = u32 corners, u32 indices, places, normals, uv, uv2, colours (float32), indices u32
const Gear := preload("res://people/gear.gd")
const L := ["axe", "pick", "spade", "torch", "spear", "boathook", "toasting_fork", "boarding_axe", "maul", "clapper", "knife", "fish_knife", "hatpin", "sling", "soup_tin", "lid", "saucer", "hand_lamp", "thatch_hat", "slate_cap", "landlord_hat", "good_hat", "thatch_coat", "jerkin", "slate_vest", "hide_gloves", "straw_slippers", "hide_boots", "slate_clogs", "left_shoes", "basket", "pack", "trunk"]
func _init() -> void:
	var out := "/tmp/gear"; for a: String in OS.get_cmdline_user_args(): if a.begins_with("out="): out = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	for k: String in L:
		var q: Dictionary = Gear.item(k); if q.is_empty(): print("NONE ", k); continue
		var m: ArrayMesh = q.mesh; var f := FileAccess.open(out + "/" + k + ".tri", FileAccess.WRITE); var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
		for s in m.get_surface_count():
			var a := m.surface_get_arrays(s); var at := v.size(); v.append_array(a[Mesh.ARRAY_VERTEX]); n.append_array(a[Mesh.ARRAY_NORMAL]); uv.append_array(a[Mesh.ARRAY_TEX_UV]); uv2.append_array(a[Mesh.ARRAY_TEX_UV2]); c.append_array(a[Mesh.ARRAY_COLOR]); for i: int in a[Mesh.ARRAY_INDEX]: ix.append(at + i)
		f.store_32(v.size()); f.store_32(ix.size()); for b: PackedByteArray in [v.to_byte_array(), n.to_byte_array(), uv.to_byte_array(), uv2.to_byte_array(), c.to_byte_array(), ix.to_byte_array()]: f.store_buffer(b)
		f.close(); print(k, " ", v.size(), " ", ix.size() / 3)
	quit()
