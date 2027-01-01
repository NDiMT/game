extends SceneTree
## tools/gd.sh 170 -s tests/seeds_test.gd -- n=50 [from=1000]    many worlds: made quickly, the same twice, every place on dry ground and reached on foot from the start, enough of everything that a kind of thing is needed for, nothing solid on a place where one wakes
const World := preload("res://core/world.gd")
const NEED := {"sapling": 12, "grass_tuft": 25, "flint_bit": 3, "berry_bush": 6, "tuliptree": 15, "boulder": 4, "root_top": 3, "flower": 5, "stone_bit": 4, "clinker_heap": 2, "hopkin_hole": 3, "mushroom_ring": 4, "salt_crust": 2, "wrackpine": 10}
var D: RefCounted = load("res://core/data.gd").new()
var bad := 0
func say(ok: bool, t: String) -> void:
	if not ok: bad += 1
	print("ok  " if ok else "BAD ", t)
const DAY1 := {"sapling": 6, "grass_tuft": 12, "flint_bit": 3, "stone_bit": 3, "berry_bush": 3, "root_top": 2, "flower": 4, "tree": 8}      # within 40 m of the start
var _bare := 0
var _shut := 0
var _all := PackedFloat32Array()                                 # every slice: a shared machine makes the one worst of them say nothing
func make(s: int) -> Array:
	var C: Node = load("res://country/country.gd").new(); C.setup(s, D, null); var worst := 0.0; var all := 0.0; var n := 0
	while true: var t := Time.get_ticks_usec(); var end: bool = C.build(); var ms := (Time.get_ticks_usec() - t) / 1000.0; _all.append(ms); worst = maxf(worst, ms); all += ms; n += 1; if end: break
	var W: RefCounted = World.new(); var K: RefCounted = load("res://core/clock.gd").new(); K.setup(D.day, s); W.setup(D, K, C); W.seed_ = s; C.world = W; return [C, W, worst, all, n]
func _init() -> void:
	var n := 50; var from := 1000; for a: String in OS.get_cmdline_user_args(): if a.begins_with("n="): n = int(a.substr(2))
	elif a.begins_with("from="): from = int(a.substr(5))
	var poor := 0; var cut := 0; var wet := 0; var stuck := 0; var differ := 0; var worst := 0.0; var all := 0.0; var chunk := 0.0; var most := 0; var least := 1 << 30; var kinds := {}
	for s in range(from, from + n):
		var q := make(s); var C: Node = q[0]; var W: RefCounted = q[1]; worst = maxf(worst, q[2]); all = maxf(all, q[3]); var c := {}; var things := 0
		for i in World.SIDE * World.SIDE: var t := Time.get_ticks_usec(); var l: Array = W.chunk(i); chunk = maxf(chunk, (Time.get_ticks_usec() - t) / 1000.0); things += l.size(); for o: Object in l: var k: String = o.def.get("base", o.kind); c[k] = c.get(k, 0) + 1
		most = maxi(most, things); least = mini(least, things); for k: String in c: kinds[k] = kinds.get(k, 0) + 1
		for k: String in NEED: if c.get(k, 0) < NEED[k]: poor += 1; print("     seed ", s, ": only ", c.get(k, 0), " ", k)
		if s % 10 == 0: var z := make(s); for i: int in [100, 119, 120, 136]: if str(z[1].chunk(i).map(func(o: Object) -> Array: return [o.id, o.kind, o.p])) != str(W.chunk(i).map(func(o: Object) -> Array: return [o.id, o.kind, o.p])): differ += 1; print("     seed ", s, " made twice differs in chunk ", i)
		if s % 10 == 0: pass
		var c0: Vector3 = C.start(); var near := {}; for o: Object in W.near(c0, 40.0): var b: String = o.def.get("base", o.kind); b = "tree" if b in ["tuliptree", "wrackpine"] else b; near[b] = near.get(b, 0) + 1
		for k: String in DAY1: if near.get(k, 0) < DAY1[k]: _bare += 1; print("     seed ", s, ": only ", near.get(k, 0), " ", k, " within 40 m")
		var seen := _flood(C, W); var lands := {}; for v: Vector2i in seen: var l: String = C.land_at(v.x, v.y); lands[l] = lands.get(l, 0) + 1
		for l: String in ["honeygrass", "tallowwood", "clatter"]: if lands.get(l, 0) < 300: _shut += 1; print("     seed ", s, ": ", l, " cannot be reached ", lands)
		for p: String in C.places:
			var v: Vector3 = C.places[p][0]; if v.x > 200.0: continue
			if C.height_at(v.x, v.z) < 0.02: wet += 1; print("     seed ", s, ": ", p, " lies in the water")
			var ok := false; for dx in range(-3, 4): for dz in range(-3, 4): ok = ok or seen.has(Vector2i(roundi(v.x) + dx, roundi(v.z) + dz))
			if not ok: cut += 1; print("     seed ", s, ": nobody can walk to ", p, " ", v.snapped(Vector3.ONE))
		for p: String in ["start", "cot1", "cot2", "cot3", "cot4"]: if C.places.has(p): var v: Vector3 = C.places[p][0] + (Vector3(0, 0, 1.0) if p != "start" else Vector3.ZERO); if W.slide(v, 0.32).distance_to(v) > 1.5: stuck += 1; print("     seed ", s, ": one wakes inside something at ", p)
		W.changed.get_connections(); C.free()
	say(differ == 0, "the same seed twice is the same"); say(poor == 0, "%d worlds: enough of everything" % n); say(_bare == 0, "the first day within 40 m of the start"); say(_shut == 0, "all three lands can be walked to"); say(wet == 0, "all places on dry ground"); say(cut == 0, "all places can be walked to from the start"); say(stuck == 0, "nobody wakes inside a stone")
	_all.sort(); var usual: float = _all[int(_all.size() * 0.99)]
	say(usual < 8.0, "99 of 100 slices of building the land take at most %.1f ms (worst %.1f, the whole %.0f ms), describing a chunk %.1f ms; %d to %d things" % [usual, worst, all, chunk, least, most])
	var rare: Array = kinds.keys().filter(func(k: String) -> bool: return kinds[k] < n); if rare: print("     not in every world: ", ", ".join(rare.map(func(k: String) -> String: return "%s %d" % [k, kinds[k]])))
	print("SEEDS bad ", bad); quit(1 if bad else 0)
func _flood(C: Node, W: RefCounted) -> Dictionary:               # metre by metre from the start, round everything solid
	var full := {}; for i in World.SIDE * World.SIDE: for t: Object in W.chunk(i): var r: float = float(t.def.get("solid", 0.0)) * t.size; if r > 0.0: for dx in range(-ceili(r + 1), ceili(r + 1) + 1): for dz in range(-ceili(r + 1), ceili(r + 1) + 1): var p := Vector2i(roundi(t.p.x) + dx, roundi(t.p.z) + dz); if Vector2(p).distance_to(Vector2(t.p.x, t.p.z)) < r + 0.3: full[p] = true
	var s: Vector3 = C.start(); var a := Vector2i(roundi(s.x), roundi(s.z)); var seen := {a: true}; var todo: Array[Vector2i] = [a]
	while todo: var p: Vector2i = todo.pop_back(); for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: var q := p + d; if not seen.has(q) and not full.has(q) and absi(q.x) < 198 and absi(q.y) < 198 and C.walk_at(q.x, q.y): seen[q] = true; todo.append(q)
	return seen
