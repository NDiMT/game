extends SceneTree
## tools/gd.sh 58 -s tests/armour_test.gd   every piece of armour is there, fits its room, stays cheap, goes with every class; how long putting it on takes
const A := preload("res://dark/heroes/armour.gd")
const Hero := preload("res://dark/heroes/hero.gd")
const Hands := preload("res://dark/hands/hands.gd")
var bad := 0
func no(t: String) -> void: bad += 1; print("BAD ", t)
func _init() -> void: _run.call_deferred()
func _run() -> void:
	var Gear: GDScript = load("res://game/gear.gd"); var sets: Array = A.SETS.keys(); var most := [0, 0, 0, 0]; var slow := 0.0
	for s: String in Gear.SETS: if not A.SETS.has(s): no("no look for " + s)
	for s: String in sets:
		for i in 4:
			if not FileAccess.file_exists("res://dark/heroes/mesh/a_%s_%s.json" % [s, A.SLOTS[i]]): no("no mesh %s %s" % [s, A.SLOTS[i]]); continue
			A.Mesh_.mesh("heroes/a_%s_%s" % [s, A.SLOTS[i]]); var t := Time.get_ticks_usec(); var p: Dictionary = A._piece(s, i); slow = maxf(slow, (Time.get_ticks_usec() - t) / 1000.0); most[i] = maxi(most[i], p.n)
			if p.n > A.ROOM[i]: no("%s %s: %d corners" % [s, A.SLOTS[i], p.n])
			var n: Node3D = A.piece("a:%s:%s:3:7" % [A.SLOTS[i], s]); if n == null or n.get_child_count() == 0: no("nothing lies there: " + s)
			else: n.free()
	print("corners ", most, " of ", A.ROOM, "   a piece takes at most %.1f ms" % slow)
	var tris := 0; var lay := 0.0; var g := RandomNumberGenerator.new(); g.seed = 3
	for c: String in Hero.CLASSES:
		A.Mesh_.mesh("heroes/" + c); var t0 := Time.get_ticks_usec(); A._class("heroes/" + c); print(c, ": the class itself %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
		for k in 12:
			var w := {}; for i in 4: w[A.SLOTS[i]] = "a:%s:%s:%d:%d" % [A.SLOTS[i], sets[k] if k < 6 else sets[g.randi() % 12], g.randi() % 5, g.randi() % 9999] if k < 8 or g.randf() < 0.6 else ""
			A._made.clear(); while not A.ready("heroes/" + c, w): pass
			var t := Time.get_ticks_usec(); var m: ArrayMesh = A.figure("heroes/" + c, w); lay = maxf(lay, (Time.get_ticks_usec() - t) / 1000.0); tris = maxi(tris, m.surface_get_array_index_len(0) / 3)
			var a := m.surface_get_arrays(0); var top := (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(); for x: int in a[Mesh.ARRAY_INDEX]: if x < 0 or x >= top: no("a corner that is not there"); break
			if m.get_surface_count() != 1: no("more than one draw")
	print("a whole figure at most %d triangles, laid together in at most %.1f ms" % [tris, lay]); if tris > 10500: no("a figure is too dear")
	var h := Hero.new(); root.add_child(h); h.setup(0, "mage"); h.wear({"helm": "a:helm:king:4:1", "chest": "", "hands": "a:hands:oath:2:3", "feet": ""}); A._base.clear(); A._part.clear(); A._made.clear(); var worst := 0.0; var n := 0
	while h._dress and n < 60: var t := Time.get_ticks_usec(); h.pose(0.0, 0.0, 0.0, 0.016); worst = maxf(worst, (Time.get_ticks_usec() - t) / 1000.0); n += 1
	print("put on over %d frames, the longest %.1f ms" % [n, worst]); if h._dress: no("never dressed")
	h.wear({"helm": "", "chest": "", "hands": "", "feet": ""}, true); if h._mesh.mesh != A.Mesh_.mesh("heroes/mage"): no("does not get his own clothes back")
	h.setup(0, "knight"); h.wear({"helm": "a:helm:nonsense:9", "chest": "a:chest", "hands": "", "feet": "a:feet:gold:1:2"}, true); h.free()
	for c: String in Hero.CLASSES:
		var o := Hands.new(); root.add_child(o); o.setup(c); worst = 0.0
		for s: String in sets:
			if not FileAccess.file_exists("res://dark/hands/mesh/c_%s.json" % s): no("no bracer " + s); continue
			o.wear({"hands": "a:hands:%s:2:0" % s}); n = 0; while o._dress and n < 30: var t := Time.get_ticks_usec(); o.move(0.0, 0.0, Vector2.ZERO, 0.0, 0.016); worst = maxf(worst, (Time.get_ticks_usec() - t) / 1000.0); n += 1
			if o._dress: no("gloves never on")
		o.act("swing"); for i in 20: o.move(3.0, 1.0, Vector2.ZERO, 0.0, 0.016)
		o.wear({"hands": ""}, true); if not o._hands[0].rig == o._hands[0].bare[0]: no("his own hands do not come back")
		print(c, ": gloves, the longest frame %.1f ms" % worst); o.free()
	var P: GDScript = load("res://dark/pack.gd"); var src: ArrayMesh = A.Mesh_.mesh("heroes/a_oath_helm"); var got: Array = A._lists(src, src.surface_get_array_len(0)); var arr: Array = got[0]      # as the packed page has it
	var sq: Array = A._lists(P.mesh([P.surface(arr, {0.01: got[1][1], 0.02: got[1][2]}, true)]), src.surface_get_array_len(0)); if sq[1][0].size() != got[1][0].size() or sq[1][2].size() != got[1][2].size() or sq[0][Mesh.ARRAY_CUSTOM1] != arr[Mesh.ARRAY_CUSTOM1] or (sq[0][Mesh.ARRAY_VERTEX][5] as Vector3).distance_to(arr[Mesh.ARRAY_VERTEX][5]) > 0.001: no("a packed mesh reads otherwise")
	print("%d bad" % bad); quit(bad)
