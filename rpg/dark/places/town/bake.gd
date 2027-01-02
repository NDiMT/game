extends SceneTree
## Makes dark/places/town/town.bin from plan.gd and make.gd. After a change there or in the map of places/town.gd:   tools/gd.sh 110 -s dark/places/town/bake.gd      (tests/town_test.gd says when it is old)
const Place := preload("res://rpg/place.gd")
const Pack := preload("res://dark/pack.gd")
const Town := preload("res://dark/places/town/town.gd")
const FILE := "res://dark/places/town/town.bin"
static func key() -> int: return hash(FileAccess.get_file_as_string("res://dark/places/town/make.gd") + FileAccess.get_file_as_string("res://dark/places/town/plan.gd") + str(Place.of("town").d.map))
const STEPS := [0.16, 0.70, 1.80, 4.0, 12.0]
func lods(a: Array) -> Dictionary:                              # coarser lists of triangles for afar, made by the engine: each material by itself, or a corner between two would become a third one
	var by := {}; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]; var o := {}
	for i in range(0, ix.size(), 3):
		var k := c[ix[i] * 4] * 256 + c[ix[i]* 4 + 2]
		if not by.has(k): by[k] = []
		by[k].append(i)
	var lists := {}
	for k: int in by:
		var q := PackedInt32Array(); for i: int in by[k]: q.append_array(ix.slice(i, i + 3))
		var b := a.duplicate(); b[Mesh.ARRAY_INDEX] = q; var m := ImporterMesh.new(); m.add_surface(Mesh.PRIMITIVE_TRIANGLES, b, [], {}, null, "", Pack.FLAGS); m.generate_lods(25.0, 60.0, []); lists[k] = [[0.0, q]]
		for i in m.get_surface_lod_count(0): lists[k].append([m.get_surface_lod_size(0, i), m.get_surface_lod_indices(0, i)])
	var was := ix.size()
	for e: float in STEPS:
		var q := PackedInt32Array()
		for k: int in lists:
			var best: PackedInt32Array = lists[k][0][1]
			for l: Array in lists[k]: if l[0] <= e: best = l[1]
			q.append_array(best)
		if q.size() < was * 0.85 and q.size() > 0: o[e] = q; was = q.size()
	return o
func _init() -> void:
	var t := Time.get_ticks_msec(); var m: RefCounted = load("res://dark/places/town/plan.gd").new(); var o: Dictionary = m.make(Place.of("town").room()); var l := {}; var all := 0
	for n: String in o.meshes:
		var two := []
		for a: Array in o.meshes[n]: two.append(Pack.surface(a, lods(a) if n != "panes" and two.is_empty() else {}) if a else {}); all += a[Mesh.ARRAY_INDEX].size() / 3 if a else 0
		l[n] = two; print("%-10s %6d %6d" % [n, o.meshes[n][0][Mesh.ARRAY_INDEX].size() / 3 if o.meshes[n][0] else 0, o.meshes[n][1][Mesh.ARRAY_INDEX].size() / 3 if o.meshes[n][1] else 0])
	var size := Town.keep(key(), l, o.more); print("TOWN %d triangles, %d KB, %d lamps, %d lit panes, %d ms" % [all, size / 1024, o.more.lamps.size(), m.warm_panes, Time.get_ticks_msec() - t]); quit()
