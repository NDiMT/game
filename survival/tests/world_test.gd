extends SceneTree
## tools/gd.sh 50 -s tests/world_test.gd [-- seeds=12]    the world without a window: the same seed is the same land; changes, packing, saving, parcels, healing; and each seed has what a player needs near the start
const World := preload("res://core/world.gd")
var D: RefCounted = load("res://core/data.gd").new()
var bad := 0
func say(ok: bool, t: String) -> void:
	if not ok: bad += 1
	print("ok  " if ok else "BAD ", t)
func make(seed_: int) -> RefCounted:
	var C: Node = load("res://country/country.gd").new(); C.setup(seed_, D, null)
	while not C.build(): pass
	var W: RefCounted = World.new(); var K: RefCounted = load("res://core/clock.gd").new(); K.setup(D.day, seed_); W.setup(D, K, C); W.seed_ = seed_; C.world = W; W.set_meta("c", C); return W
func things(w: RefCounted) -> Dictionary:
	var o := {}; for c in World.SIDE * World.SIDE: for t: Object in w.chunk(c): o[t.id] = [t.kind, t.p.snapped(Vector3.ONE * 0.01)]
	return o
func _init() -> void:
	var a := make(5); var b := make(5); var x := make(6); var ta := things(a)
	say(ta == things(b) and ta != things(x), "the same seed is the same land, another is another: %d things" % ta.size())
	a.writes = true
	var r := RandomNumberGenerator.new(); r.seed = 3; var ids: Array = ta.keys(); ids.sort()
	for i in 300:
		a.clock += 3.0; var t: Object = a.get_(ids[r.randi() % ids.size()]); if t == null: continue
		if r.randf() < 0.5: a.remove(t)
		elif r.randf() < 0.5: a.put("campfire", t.p + Vector3(1, 0, 0), 0.3, {})
		else: a.tell("note%d" % i, [i, "x"])
	for i in 200: a.tick(0.01)
	var t0 := Time.get_ticks_usec(); var p: PackedByteArray = a.pack(); var ms := (Time.get_ticks_usec() - t0) / 1000.0; var q: Array = World.open(p); b.load_(q); for i in 40: b.tick(0.0)
	say(things(a) == things(b) and a.sums == b.sums and b.facts.size() == a.facts.size(), "packed and opened it is the same: %d bytes, %.1f ms, %d changes" % [p.size(), ms, a.n])
	differ(things(a), things(b)); if a.sums != b.sums: print("     sums differ")
	var K: RefCounted = load("res://save/keep.gd").new(); a.name = "test"; a.id = "testworld"; K.write(a, 3, "odile"); var l: Array = K.list().filter(func(w: Dictionary) -> bool: return w.id == "testworld"); say(l.size() == 1 and l[0].day == 3, "kept and listed"); var e := make(5); e.load_(World.open(K.read("testworld"))); say(things(e) == things(a), "read again from where it was kept"); K.forget("testworld"); say(K.list().filter(func(w: Dictionary) -> bool: return w.id == "testworld").is_empty(), "forgotten")
	say(World.open("rubbish".to_utf8_buffer()).is_empty() and World.open(PackedByteArray()).is_empty() and World.open(p.slice(0, p.size() / 2)).is_empty(), "rubbish and halves are refused")
	var few := 0; var n := 12; for s: String in OS.get_cmdline_user_args(): if s.begins_with("seeds="): n = int(s.substr(6))
	for s in n:
		var w := make(100 + s); var at := Vector3(0, 0, 30); if w.get_meta("c").places.has("start"): at = w.get_meta("c").places.start[0]
		var c := {}; for t: Object in w.near(at, 45.0): c[t.def.get("base", t.kind)] = c.get(t.def.get("base", t.kind), 0) + 1
		if c.get("sapling", 0) < 3 or c.get("grass_tuft", 0) < 3 or c.get("flint_bit", 0) < 1 or c.get("berry_bush", 0) < 1 or c.get("tuliptree", 0) + c.get("wrackpine", 0) < 3: few += 1; print("     seed ", 100 + s, " is poor within 45 m: ", c)
	say(few == 0, "%d seeds: twigs, grass, flint, berries and trees within 45 m of the start" % n)
	print("WORLD bad ", bad); quit(1 if bad else 0)
func differ(a: Dictionary, b: Dictionary) -> void:
	var n := 0
	for k: int in a: if a[k] != b.get(k) and n < 5: n += 1; print("     ", k, " ", a[k], " | ", b.get(k))
	for k: int in b: if not a.has(k) and n < 8: n += 1; print("     ", k, " only there ", b[k])
