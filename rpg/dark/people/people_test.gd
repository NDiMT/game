extends SceneTree
## godot --headless --path . -s dark/people/people_test.gd      every look, garment, piece of armour, weapon, mood and deed once; how long a figure takes, how many triangles
const Person := preload("res://dark/people/person.gd")
const Flesh := preload("res://dark/people/flesh.gd")
const Armour := preload("res://dark/heroes/armour.gd")
func _initialize() -> void:
	var bad := 0; var root_ := Node3D.new(); root.add_child(root_); var p := Person.new(); root_.add_child(p); var t0 := Time.get_ticks_usec(); p.make({"body": 0}, "linen"); print("first of all %.0f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	var hair: Array = Flesh.hairs().keys().filter(func(k): return k != "beard"); var worst := 0.0; var sum := 0.0; var n := 0; var most := 0
	for round_ in 2:                                                # the second time files are read already
		worst = 0.0; sum = 0.0; n = 0
		for i in 48:
			var l := {"body": i % 2, "face": i % 8, "mix": [(i * 3) % 8, 0.4 if i % 3 == 0 else 0.0], "skin": i % 8, "age": (i % 5) / 4.0, "hair": hair[i % hair.size()] if i % 7 else "", "haircol": i % 9, "beard": i % 8, "scar": i % 16, "eyes": i % 7}
			var q := Person.new(); root_.add_child(q); var t := Time.get_ticks_usec(); q.make(l, Person.CLOTHES.keys()[i % Person.CLOTHES.size()]); q.pose(0.0, 0.016); var ms := (Time.get_ticks_usec() - t) / 1000.0; worst = maxf(worst, ms); sum += ms; n += 1
			var tr := 0; for m: MeshInstance3D in [q.skin, q.hair, q._mesh]: if m.mesh: tr += m.mesh.surface_get_array_index_len(0) / 3
			most = maxi(most, tr)
			for v: Vector3 in q.skin.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]: if not v.is_finite() or absf(v.x) > 0.5 or v.y < -0.05 or v.y > 1.95: bad += 1
			q.free()
	print("a figure: %.1f ms on average, worst %.1f; most triangles near %d" % [sum / n, worst, most])
	for k: String in ["blinkl", "smile"]: assert(p.CH.has(k))
	for m: String in p.MOODS: p.mood(m); p.say(true); for i in 40: p.pose(0.0, 0.016)
	for v in p.does: if not is_finite(v) or absf(v) > 1.6: bad += 1
	p.say(false); p.look_at_point(Vector3(1, 1.7, 2)); for a: String in p.GESTURES: p.act(a); for i in 30: p.pose(0.0, 0.05)
	for s in [0.0, 1.5, 3.0, 5.0]: for i in 30: p.pose(s, 0.016)
	for w: String in ["w:sword:-:0", "w:bow:-:0", "w:wand:-:0", "w:censer:-:0", "w:greatsword:-:0"]: p.arm(w); p.act("swing"); for i in 20: p.pose(1.0, 0.016)
	p.arm("")
	for s: String in Armour.SETS: p.wear({"helm": "a:helm:%s:2" % s, "chest": "a:chest:%s:2" % s, "hands": "a:hands:%s:2" % s, "feet": "a:feet:%s:2" % s}, true); p.pose(0.0, 0.016); if p.skin.visible != Armour.SETS[s].open: bad += 1
	p.wear({}, true); p.make({"body": 1, "face": 3}, "widow"); p.pose(0.0, 0.016)
	for k in ["head", "hand_r", "hand_l", "arm"]: if not p.anchors.has(k): bad += 1
	var cast: Dictionary = load("res://people/people.gd").CAST; most = 0
	for who: String in cast:                                      # the eight: with their things, standing, walking, sitting, speaking, each to a sleep and a waking
		p.make(cast[who].look, cast[who].wears); await process_frame; p.mood("warm"); p.say(true); p.act("laugh"); for i in 20: p.pose(0.0, 0.05)
		for k: String in (cast[who].wears as Dictionary).get("with", {}): if p.thing(k) == null: bad += 1; print("without his ", k, " ", who)
		p.say(false); for i in 20: p.pose(1.4, 0.05)
		p.sit(true, 0.46); for i in 40: p.pose(0.0, 0.05)
		if p.eyes > 1.45 or p.eyes < 0.8: bad += 1; print("sits with his eyes at ", p.eyes, " ", who)
		p.sit(false); p.idle(""); for i in 40: p.pose(0.0, 0.05)
		var tr := 0; for m: MeshInstance3D in p.find_children("*", "MeshInstance3D", true, false): if m.visible and m.mesh is ArrayMesh: tr += m.mesh.surface_get_array_index_len(0) / 3
		most = maxi(most, tr)
	print("the eight with what they carry: up to %d triangles near" % most); if most > 30000: bad += 1
	var Living: GDScript = load("res://dark/hands/living.gd")
	for b in 2:                                                     # his own hands
		var t := Time.get_ticks_usec(); var h: Node3D = Living.new(); root_.add_child(h); h.setup({"body": b, "skin": 3 + b}); print("own hands %.1f ms" % ((Time.get_ticks_usec() - t) / 1000.0)); for i in 200: h.move(3.0 if i > 120 else 0.0, i * 0.1, Vector2.ZERO, true, 0.033)
		for g: Dictionary in h._h: var o: Vector3 = (g.n as Node3D).position; if not o.is_finite() or o.length() > 1.6: bad += 1
	await process_frame; if p.capsules().is_empty(): bad += 1
	print("armour without sleeves: ", Person._open.keys().filter(func(s): return Person._open[s]))
	print("PEOPLE ", "ok" if bad == 0 else "%d BAD" % bad); quit(0 if bad == 0 else 1)
