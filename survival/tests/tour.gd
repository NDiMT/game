extends Node
## tools/shot.sh res://tests/tour.tscn 844x390 seed=5 tier=middle out=/tmp/x stops="start@11,cots@19.4,rand20@11,12/-30@22/fire"    the land and its light without the game: a picture of every stop (<out>_0.png ..) and what it costs. rand20: twenty places anywhere on dry ground, only counted
## a stop: place or x/z, @hour, then /fire (a camp fire and a torch there) /behind (him behind a tree) /burn (the nearest trees burn) /hoof (all stages side by side) /far=21 /yaw=1.5
const M := preload("res://core/mesh.gd")
var args := {}
var D: RefCounted
var C: Node
var P: Node
var W: RefCounted
var K: RefCounted
var todo: Array = []
var n := 0
func _ready() -> void:
	for a: String in OS.get_cmdline_user_args(): args[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	D = load("res://core/data.gd").new(); P = load("res://picture/picture.gd").new(); add_child(P); args.shot = "1"; P.setup(args); C = load("res://country/country.gd").new(); add_child(C)
	var s := int(args.get("seed", "5")); C.setup(s, D, P); var t := Time.get_ticks_msec(); var w := 0
	while true:
		if Time.get_ticks_msec() - t > 9000: print("STUCK ", C._step, " ", C._row, " ", C._todo.size(), " ", C._todo.slice(-2)); break
		var u := Time.get_ticks_usec(); var st: int = C._step; var end: bool = C.build(); var ms := (Time.get_ticks_usec() - u) / 1000; w = maxi(w, ms); if ms > 6: print("slice ", st, " ", ms, " ms")
		if end: break
	print("BUILT ms ", Time.get_ticks_msec() - t, " worst ", w)
	W = load("res://core/world.gd").new(); K = load("res://core/clock.gd").new(); K.setup(D.day, s); W.setup(D, K, C); W.seed_ = s; C.world = W; W.clock = 60.0; W.changed.connect(func(o: Object, _w: String, _h: Dictionary) -> void: C.show_(o))
	for q: String in str(args.get("stops", "start@11")).split(","):
		var h := float(q.get_slice("@", 1).get_slice("/", 0)) if q.contains("@") else 11.0; var k := q.get_slice("@", 0); var o := q.get_slice("@", 1).split("/").slice(1)
		if k.begins_with("rand"):
			var r := RandomNumberGenerator.new(); r.seed = s; var c := 0
			while c < int(k.substr(4)):
				var at := Vector2(r.randf_range(-90, 90), r.randf_range(-90, 90)); if C.land_at(at.x, at.y) != "": todo.append([at, h, o, false]); c += 1
		elif C.places.has(k): todo.append([Vector2(C.places[k][0].x, C.places[k][0].z + 3.0), h, o, true])
		elif k.begins_with("pond"): var po: Array = C.ponds[int(k.substr(4))]; todo.append([Vector2(po[0], po[1] + po[2] + 1.0), h, o, true])
		else: todo.append([Vector2(float(k.get_slice("/", 0).get_slice(":", 0)), float(k.get_slice(":", 1))), h, o, true])
	_run()
func _run() -> void:
	var most := [0, 0, 0, 0]; var sum := 0
	for q: Array in todo:
		var at := Vector3(q[0].x, C.height_at(q[0].x, q[0].y), q[0].y); var far := 17.0; var yaw := 0.0; var l := []; var walls := []; W.clock = K.at_hour(60.0, q[1])
		for o: String in q[2]:
			if o.begins_with("far="): far = float(o.substr(4))
			elif o.begins_with("yaw="): yaw = float(o.substr(4))
			elif o == "fire":
				W.put("campfire", at + Vector3(1.6, 0, -1.0), 0.0, {"f": 150.0}); l = [[at + Vector3(1.6, 0.7, -1.0), 9.0], [at + Vector3(-4.0, 1.6, 2.0), 5.5]]
				for t: Object in W.near(at, 12.0): if t.def.solid > 0.0 and not t.def.has("light"): walls.append([Vector2(t.p.x, t.p.z), t.def.solid * t.size, t.p.y + t.def.tall * t.size])
			elif o == "behind":                                  # behind the next tall thing: can one still see him
				var b: Object = null; for t: Object in W.near(at, 25.0): if t.def.tall > 4.0 and t.def.tall < 9.0 and (b == null or t.p.distance_to(at) < b.p.distance_to(at)): b = t
				at = b.p + Vector3(0.3, 0, -1.7); at.y = C.height_at(at.x, at.z); P.put(M.of("him", [["rod", Vector3.ZERO, Vector3.ZERO, Vector3(0.7, 1.3, 0.7), "5040a0"], ["ball", Vector3(0, 1.45, 0), Vector3.ZERO, 0.6, "f4c8a0"]]), M.one(Transform3D(Basis(), at)), "thing", true)
			elif o == "burn":
				for t: Object in W.near(at, 7.0): if t.def.has("burns"): t.d = {"b": 1}; C.show_(t)
			elif o == "stages":
				var i := 0; for k: String in ["tuliptree:sprout", "tuliptree:young", "tuliptree:grown", "tuliptree:old", "tuliptree:stump", "tuliptree:burnt", "wrackpine:sprout", "wrackpine:young", "wrackpine:grown", "wrackpine:old", "wrackpine:stump", "wrackpine:burnt", "berry_bush", "berry_bush:picked", "sapling", "sapling:picked", "grass_tuft", "grass_tuft:picked", "flower", "flint_bit", "stone_bit", "root_top", "mushroom_ring", "mushroom_ring:picked", "boulder", "salt_crust", "clinker_heap:one", "clinker_heap:two", "clinker_heap:three", "filch_hoard", "filch_hoard:emptied"]:
					var p := at + (Vector3(-11 + (i % 6) * 4.4, 0, -9 + i / 6 * 5.0) if i < 12 else Vector3(-9 + ((i - 12) % 10) * 2.0, 0, 1.5 + (i - 12) / 10 * 2.4)); p.y = C.height_at(p.x, p.z); W.put(k, p, 0.0, {}); i += 1
		P.fade = 0.0; var big := "0"
		for f in (6 if q[3] else 4):
			for g in 60: var h: Vector3 = at + Vector3.UP * 0.7; P.see(h, yaw, deg_to_rad(47.0), far, 38.0); C.around(at, 0.05); if C.full(): break
			P.day(W.clock, K); P.fires(l, walls); P.tick(0.05); await get_tree().process_frame; await RenderingServer.frame_post_draw
		var s: Dictionary = P.stats(); most = [maxi(most[0], s.triangles), maxi(most[1], s.draws), maxi(most[2], s.sun_triangles), maxi(most[3], s.sun_draws)]; sum += s.triangles
		if q[3]: P.picture().save_png("%s_%d.png" % [args.get("out", "/tmp/tour"), n])
		print(n, " ", q[0].snapped(Vector2.ONE), " ", C.land_at(q[0].x, q[0].y), " @", q[1], "  tri ", s.triangles, " draws ", s.draws, " sun ", s.sun_triangles, "/", s.sun_draws, "   ", _weight()); n += 1
	print("MOST tri ", most[0], " draws ", most[1], " sun ", most[2], "/", most[3], "  mean tri ", sum / maxi(1, todo.size())); get_tree().quit()
func _weight() -> String:
	var l := []; for k: String in C._keys: var m: MultiMesh = C._keys[k].node.multimesh; l.append([m.instance_count * M_(m), k, m.instance_count])
	for k: String in C._green: var m: MultiMesh = C._green[k].multimesh; l.append([m.instance_count * M_(m), k, m.instance_count])
	var all := 0; for m: Node in P.world.get_children(): if m is MultiMeshInstance3D and m.visible and m.layers == 1 and m.multimesh.mesh is ArrayMesh: all += m.multimesh.instance_count * M_(m.multimesh)
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); return "(%d) " % all + ", ".join(l.slice(0, 7).map(func(a: Array) -> String: return "%s %dk x%d" % [a[1], a[0] / 1000, a[2]]))
func M_(m: MultiMesh) -> int: return m.mesh.surface_get_array_index_len(0) / 3 if m.mesh and m.mesh.get_surface_count() else 0
