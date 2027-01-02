extends Node
## THE LEFT LUGGAGE, under the stairs that go up to nothing (data/ruin.json). A flat piece of ground of its own at x + 400, same world, same change log: five rooms in still black water, walls that bow down towards the eye, a floor as thin as a mirror.
##   for country:  height_at(x, z)  walk_at(x, z)  things_of(chunk): order and length never change
##   for all:      room(p) -> "foot" "lefts" "coats" "counter" "fifth" ""    hides(p) -> somebody standing still here is behind wet coats    wet(p) -> water under the feet (the boards along the wall are dry)
##   did(verb, thing) from folk.did: enter (stair:opened, way_up)  ring (counter)  light_coat (coat_rail)
##   host: shelves are filled and opened, a returned ticket brings the wick, gifts come back to the shelf, fires burn twice as fast. Facts: r:filled, r:gifts [[item no, n], ..], r:brought
const M := preload("res://core/mesh.gd")
const World := preload("res://core/world.gd")
const Parts := preload("res://people/parts.gd")
const X := 400.0
const DRY := [[28.9, 23.0, 1.0, 13.4], [30.4, 20.0, 3.2, 1.0], [38.0, 23.3, 11.6, 1.0], [32.7, 16.2, 1.0, 14.6], [43.3, 23.0, 1.0, 1.0]]      # boards without water: middle x z, width, depth
const TINT := Color(1.55, 1.42, 1.30)                            # the brown of it comes through the blue air
var game: Node
var pic: Node
var rooms: Array = []                                           # [id, Rect2]
var _doors: Array = [["foot", "lefts", Rect2(7.9, 14.8, 2.2, 2.4)], ["lefts", "coats", Rect2(19.9, 17.8, 2.2, 2.4)], ["coats", "counter", Rect2(29.9, 18.8, 2.2, 2.4)], ["fifth", "counter", Rect2(38.8, 6.9, 2.4, 1.2)]]
var _all: Array = []                                            # things_of: [kind, x, z, turn, size]
var _mods := {}                                                 # mesh -> [[Transform3D, number, inward (Vector2) or null, room, up 0..1], ...]
var _nodes := {}                                                # mesh -> [instance, its picture in the water]
var _twins := {}                                                # kind of a thing -> its picture in the water
var _flip := {}
var _floor: MeshInstance3D
var _hats: Array = []
var _rip: Array = []                                            # rings in the water: [x, z, age, how strong]
var _steps := {}
var _torch := 0.0
var _slow := 0.0
var _slower := 0.0
var _in := false
var _stale := true
var _beat := -1
var _awake := false
var _burn := {}
var _told := {}

func setup(g: Node) -> void:
	game = g; pic = g.picture if g.people.pic else null; _in = false; _torch = 0.0; _rip.clear(); _steps.clear(); _stale = true; _awake = false; _burn.clear(); _told.clear(); _plan(); if "below" in g.country: g.country.below = self
	if g.ruin != self: return
	var d: RefCounted = g.data; d.thing("stair:opened")["do"] = [_v("enter", 1.0)]; d.thing("stair:opened").solid = 0.9; d.thing("stair:opened").name = "Way Down"; d.thing("way_up").name = "Way Up"; d.thing("way_up")["do"] = [_v("enter", 1.0, "Go up")]
	d.thing("coat_rail")["burns"] = {"secs": 20, "catch": 0.5, "spread": 3.5, "to": "burnt"}; d.thing("coat_rail:burnt").tall = 2.0; d.thing("counter")["do"] = [_v("ring", 0.5)]
	if not g.world.changed.is_connected(_changed): g.world.changed.connect(_changed)
func _v(verb: String, secs: float, word := "") -> Dictionary: return ({"word": word} if word != "" else {}).merged({"verb": verb, "tool": "", "time": secs, "strikes": 0, "gives": [], "left": "="})
func _plan() -> void:
	if rooms: return
	for r: Dictionary in game.data.ruin.rooms: rooms.append([r.id, Rect2(r.rect[0], r.rect[1], r.rect[2], r.rect[3])])
	var turn := {"way_up": [PI / 2], "counter": [0.0], "shelf": [-PI / 2, -PI / 2], "hook_five": [0.0], "luggage_case": [0.5, -0.7, 2.6, -2.3, 2.9], "coat_rail": [0.06, -0.05, 0.10, -0.04, 0.05]}; var n := {}
	for r: Dictionary in game.data.ruin.rooms: for h: Array in r.has: var k: String = h[0]; var i: int = n.get(k, 0); n[k] = i + 1; var z: float = h[2] if k != "hook_five" else r.rect[1] + 0.12; _all.append([k, X + float(h[1]), z, float(turn[k][i % turn[k].size()]), 1.0])

# ------------------------------------------------------------------ the ground, for everybody
func height_at(_x: float, _z: float) -> float: return 0.0
func walk_at(x: float, z: float) -> bool:
	x -= X; var p := Vector2(x, z); var ok := false
	for r: Array in rooms: if r[1].grow(-0.34).has_point(p): ok = true; break
	if not ok: for d: Array in _doors: if (d[2].grow_individual(0.4, -0.3, 0.4, -0.3) if d[0] != "fifth" else d[2].grow_individual(-0.3, 0.4, -0.3, 0.4)).has_point(p): ok = true; break
	if not ok: return false
	if x < 1.95 and absf(z - 16.0) < 1.2: return false               # the steps
	if absf(x - 38.0) < 2.25 and absf(z - 11.0) < 0.65: return false # the counter
	if x > 42.45 and (absf(z - 14.0) < 1.7 or absf(z - 20.0) < 1.7): return false
	return true
func things_of(c: int) -> Array:
	if _all.is_empty() and game: _plan()
	return _all.filter(func(w: Array) -> bool: return World.chunk_at(w[1], w[2]) == c)
func room(p: Vector3) -> String:
	var q := Vector2(p.x - X, p.z); if p.x < 200.0: return ""
	for r: Array in rooms: if r[1].grow(0.6).has_point(q): return r[0]
	return ""
func hides(p: Vector3) -> bool: return p.x > 200.0 and game.world.near(p, 1.9, func(t: Object) -> bool: return t.kind == "coat_rail" and not t.d.has("b") and _by(t, p)).size() > 0
func _by(t: Object, p: Vector3) -> bool: var d: Vector3 = (p - t.p).rotated(Vector3.UP, -t.turn); return absf(d.x) < 1.7 and absf(d.z) < 1.0
func wet(p: Vector3) -> bool: return p.x > 200.0 and not DRY.any(func(q: Array) -> bool: return absf(p.x - X - q[0]) < q[2] * 0.5 + 0.1 and absf(p.z - q[1]) < q[3] * 0.5 + 0.1)
func lights() -> Array:
	var o := []; if game.me.p.x < 200.0 and not game.is_host(): return o
	for id: int in _burn: var t: Object = game.world.get_(id); if t and t.d.has("b"): var k := clampf((float(t.d.end[0]) - game.world.clock) / 20.0, 0.0, 1.0); o.append([t.p + Vector3.UP * 1.3, 8.0 * smoothstep(0.0, 0.25, k) * (0.6 + 0.4 * smoothstep(1.0, 0.85, k))])
	return o
func _changed(t: Object, _was: String, how: Dictionary) -> void:
	if t.p.x < 200.0: if t.kind == "stair:opened" and how.get("verb", "") == "dig": game.sound.play("dig_through", t.p); game.later(1.2, func() -> void: if game.me.p.distance_to(t.p) < 14.0: game.say("It goes on downwards.")
	)
	if t.p.x < 200.0: return
	_stale = true; if t.d.has("b"): _burn[t.id] = true
	elif _burn.has(t.id): _burn.erase(t.id)
func awake() -> bool:                                            # the one who sorts is up, and not yet content
	if game.world.fact("f:attendant") != null: return false
	for b: Object in game.creatures.all.values(): if b.kind == "attendant": return b.act not in ["sleep", "bow"]
	return false

# ------------------------------------------------------------------ doors, bell, fire
func did(verb: String, t: Object) -> bool:
	if t == null: return false
	match verb:
		"enter":
			if t.kind == "stair:opened": go(true, t); return true
			if t.kind == "way_up": go(false, t); return true
		"ring": if t.def.get("base", "") == "counter": game.link.tell("m", ["ruin", "bell", t.p.x, t.p.z]); game.ask(["ring", 0]); return true
		"light_coat": if t.kind == "coat_rail": game.ask(["light_coat", t.id]); return true
	return false
var _gone_at := -9.0
func go(down: bool, t: Object) -> void:
	if absf(game.world.clock - _gone_at) < 0.6: return          # on the way already
	_gone_at = game.world.clock
	var line := ""; if down and not game.me.counts.get("below", 0): line = "Eleven steps up to nothing. Nineteen down to this."
	game.sound.play("step", t.p);
	game.dark(1.0 if line == "" else 2.2, func() -> void:
		var a := randf() * 0.8 - 0.4; var p: Vector3 = game.on_land(X + 2.9, 16.0 + a)
		if not down:
			var s: Object = _stair(); var q: Vector3 = s.p if s else game.country.start(); p = game.on_land(q.x, q.z)
			for i in 12: var e := PI / 2 + i * PI / 6.0; var c: Vector3 = q + Vector3(cos(e), 0, sin(e)) * 2.3; if game.country.walk_at(c.x, c.z) and game.world.room(c, 0.35): p = game.on_land(c.x, c.z); break
		game.input.clear(); game.me.stop(); game.me.p = p; game.me.yaw = PI / 2 if down else 0.0; game.me.v = Vector3.ZERO; game.eye.jump(p)
		if down: game.me.counts["below"] = int(game.me.counts.get("below", 0)) + 1; game.event("ruin", "down"); game.sound.play("drip", null)
		else: game.event("ruin", "up")
		game.later(1.4, func() -> void: if down and room(game.me.p) != "": game.me.remark("ruin")), line)
func _stair() -> Object: return game.world.at(Vector3.ZERO, 150.0, "stair")
func heard(who: String, a: Array) -> bool:
	if a.is_empty() or not a[0] is String: return false
	if a[0] == "light_coat":
		var t: Object = game.world.get_(int(a[1])) if a.size() > 1 and a[1] is int else null
		if t and t.kind == "coat_rail" and not t.d.has("b") and t.p.distance_to(game.players[who].p) < 5.0: game.host.burn(t); if game.creatures.has_method("noise"): game.creatures.noise(t.p, 9.0, who)
		return true
	if a[0] in ["do", "in", "out"] and a.size() > 1 and a[1] is int:
		var t: Object = game.world.get_(a[1]); if t and t.p.x > 200.0 and t.def.get("base", "") in ["shelf", "hook_five"]:
			if awake(): if a[0] == "in": game.host.back(who, [game.host.stack(a[2])])
			if awake(): game.host.say(who, "no", ["Not while it is looking. It has no eyes, and it is looking."]); return true
			if t.def.get("base", "") == "shelf" and game.world.fact("f:attendant") == null and a[0] == "out" and game.creatures.has_method("noise"): game.creatures.noise(t.p, 12.0, who)      # a hand on a shelf
	return false
func seen(word: String, a: Array) -> bool:
	if word == "gift" and a.size() > 2 and game.is_host(): var l: Array = game.world.fact("r:gifts", []).duplicate(); l.append([game.data.no(str(a[2])), 1]); game.world.tell("r:gifts", l); return false
	if word == "attendant": if a and a[0] == "awake": _beat = -1
	if word != "ruin": return false
	match str(a[0]):
		"bell": var p := Vector3(float(a[1]), 1.3, float(a[2])); game.sound.play("bell", p); _rip.append([p.x, p.z + 0.9, 0.0, 2.2]); if game.me.get("fx"): game.me.fx.ring(Vector3(p.x, 1.25, p.z), 1.2, "sound", 0.6, 0.1)
		"brought": game.say("It brings you the fifth thing, in both hands. There are two hands left over, folded.")
	return true

# ------------------------------------------------------------------ the host
func think(dt: float) -> void:
	_slow -= dt; if _slow > 0.0: return
	_slow = 1.0; var w: RefCounted = game.world; if not game.players.values().any(func(q: Dictionary) -> bool: return q.p.x > 200.0): return
	var sh: Array = _all.filter(func(q: Array) -> bool: return q[0] == "shelf").map(func(q: Array) -> Object: return w.at(Vector3(q[1], 0, q[2]), 1.0, "shelf")); var f: Variant = w.fact("f:attendant")
	var cs: String = str(w.fact("m:case")); if cs.begins_with("gone_") and w.fact("r:case") == null: w.tell("r:case", 1); w.put("suitcase" if cs == "gone_shut" else "suitcase:emptied", Vector3(X + 15.0, 0, 20.6), 0.4)      # so this is where it went; whoever left it shut finds it shut
	if w.fact("r:filled") == null and sh.size() == 2 and sh[0] and sh[1]:
		w.tell("r:filled", 1); var no := func(k: String) -> int: return game.data.no(k)
		w.alter(sh[0], {"d": {"bag": [[no.call("fish_knife"), 1, 0.0, 0.0], [no.call("tag"), 3, 0.0, 0.0]]}}); w.alter(sh[1], {"d": {"bag": [[no.call("boathook"), 1, 0.0, 0.0], [no.call("tag"), 3, 0.0, 0.0]]}})
	if f != null and not w.fact("r:gifts", []).is_empty() and sh[1]:                       # everything given lies on the shelf afterwards; a ticket stays on hook five
		var b: Array = sh[1].d.get("bag", []).duplicate(true)
		for g: Array in w.fact("r:gifts", []): var k: String = game.data.kind(int(g[0])); if k != "ticket" and k != "" and b.size() < 24: var s: Array = game.pockets_rule.fresh(k, 1, w.clock); b.append([g[0], 1, s[2], s[3]])
		w.alter(sh[1], {"d": {"bag": b}}); w.tell("r:gifts", [])
	if f == "ticket" and w.fact("r:brought") == null:
		w.tell("r:brought", 1); game.later(4.5, func() -> void:
			if game.state != "play" or not game.is_host(): return
			var h: Object = w.at(Vector3(X + 40.0, 0, 3.0), 2.5, "hook_five"); var l: Array = game.nearest(Vector3(X + 38, 0, 13)); if h == null or h.kind != "hook_five": return
			w.alter(h, {"kind": "hook_five:emptied", "d": {"t": 1}}, {"verb": "take"}); var p: Vector3 = l[1] if l and l[1].x > 200.0 else Vector3(X + 38, 0, 13); game.host.scatter([["wick", 1, 1, 1]], game.on_land(X + 38.0 + clampf(p.x - X - 38.0, -1.5, 1.5), 12.6), 0.0, 0.3); game.link.tell("m", ["ruin", "brought"]))
	for t: Object in w.lights(): if t.p.x > 200.0 and w.fuel(t) > 3.0 and int(w.clock) % 3 == 0: var d: Dictionary = t.d.duplicate(); d.f = w.fuel(t) - 3.0; w.alter(t, {"when": w.clock, "d": d}, {"verb": "ebb"})      # a fire here lasts half as long

# ------------------------------------------------------------------ what I see of it
func tick(dt: float) -> void:
	if game.args.has("below"): var q := PackedFloat64Array(Array(str(game.args.below).split(",")).map(func(s: String) -> float: return s.to_float())); game.args.erase("below"); game.me.p = game.on_land(X + q[0], q[1]); game.eye.jump(game.me.p); game.eye._y = q[2] if q.size() > 2 else 0.0      # tools: below=x,z[,yaw] starts down there
	var under: bool = game.me.p.x > 200.0; var c: float = game.world.clock
	if under != _in: _in = under; _stale = true; if pic: _build(); for k: String in _nodes: for n: Node in _nodes[k]: pic.show_(n, under)
	if not under: if _floor: _floor.visible = game.eye.at.x > 200.0
	if not under: _torch = 0.0; return
	_mine(dt, c)
	if pic == null: return
	if not _floor: _build()
	_floor.visible = true; _rings(dt, c); _stand(dt); _twin(); _hang()
func _mine(dt: float, c: float) -> void:                          # what it does to me
	var me: RefCounted = game.me; if not me.dead and not walk_at(me.p.x, me.p.z): _inside(me)
	var fire: bool = game.data.item(me.pockets.hand()).get("lights_fires", false); var d: Dictionary = game.data.thing("coat_rail"); if fire != (not d["do"].is_empty()): d["do"] = [_v("light_coat", 0.8, "Light it")] if fire else []
	if me.pockets.hand() == "torch" and not me.dead:
		_torch += dt
		if _torch > 20.0:                                        # the air drips
			_torch = 0.0; game.sound.play("torch_out", me.p); game.country.pop(me.p + Vector3.UP * 1.6, 6, "8fb8c0"); var s: Variant = me.pockets.take_off("hand"); game.say("The air drips. It goes out.")
			if s: s[2] = float(s[2]) + float(game.data.item("torch").burn_time) * 0.34; if s[2] < float(game.data.item("torch").burn_time): me.gain([s], false) if me.has_method("gain") and me.get_method_argument_count("gain") > 1 else me.gain([s])
	else: _torch = maxf(0.0, _torch - dt * 0.25)
	var r := room(me.p); var say: String = {"lefts": "ruin_shoes", "fifth": "ruin_hooks"}.get(r, ""); if say != "" and not _told.has(say): _told[say] = true; game.later(1.5, func() -> void: if room(game.me.p) == r: game.me.remark(say))
	if r == "counter" and not _told.has("counter"): _told["counter"] = true; game.later(2.0, func() -> void: me.remark("counter"))
	var shut := awake(); for k: String in ["shelf", "hook_five"]: var q: Dictionary = game.data.thing(k); if q["do"].is_empty() != shut: q["do"] = [] if shut else [_v("open", 0.8)] if k == "shelf" else [{"verb": "take", "tool": "", "time": 1.0, "strikes": 0, "gives": [["wick", 1, 1, 1]], "left": "hook_five:emptied"}]
	var per := 2.0 if shut else 4.0; var b := int(c / per)            # the ground beats; quicker when it is up
	if b != _beat: if _beat >= 0: game.sound.play("beat", Vector3(X + 38, 0, 9.6), 1.3); _rip.append([X + 38.0, 9.8, 0.0, 3.0 if shut else 2.0]); if shut and r == "counter": game.eye.shake = maxf(game.eye.shake, 0.12)
	_beat = b
	_slower -= dt; if _slower < 0.0:
		_slower = randf_range(0.5, 1.6); var l: Array = _all.filter(func(q: Array) -> bool: return q[0] == "coat_rail" and Vector2(q[1] - me.p.x, q[2] - me.p.z).length() < 16.0)
		if l: var q: Array = l[randi() % l.size()]; var at := Vector3(q[1] + randf_range(-1.2, 1.2), 0, q[2] + randf_range(-0.2, 0.2)); _rip.append([at.x, at.z, 0.0, 0.5]); game.sound.play("drip", at, 0.5)
func _inside(me: RefCounted) -> void:                            # woken, loaded or pushed into the black water: to the nearest floor
	for r in range(1, 24): for k in 16: var q: Vector3 = me.p + Vector3(cos(k * TAU / 16.0), 0, sin(k * TAU / 16.0)) * r * 0.4; if walk_at(q.x, q.z): me.p = Vector3(q.x, 0, q.z); return
	me.p = Vector3(X + 3.0, 0, 16.0)
func _rings(dt: float, c: float) -> void:
	for k: String in game.players:
		var q: Dictionary = game.players[k]; if q.p.x < 200.0: continue
		if not _steps.has(k): _steps[k] = [q.p, 0.0]
		var s: Array = _steps[k]; if Vector2(q.p.x - s[0].x, q.p.z - s[0].z).length() < 0.72: continue
		_steps[k] = [q.p, 0.0]; if wet(q.p): _rip.append([q.p.x, q.p.z, 0.0, 0.8])
	for b: Object in game.creatures.all.values(): if b.p.x > 200.0 and b.kind == "attendant" and b.speed > 0.2: var k := "b%d" % b.id; var s: Vector3 = _steps.get(k, [b.p])[0]; if s.distance_to(b.p) > 1.2 or not _steps.has(k): _steps[k] = [b.p]; _rip.append([b.p.x, b.p.z, 0.0, 1.8])
	for q: Array in _rip: q[2] += dt
	_rip = _rip.filter(func(q: Array) -> bool: return q[2] < (3.4 if q[3] >= 2.0 else 1.7)); while _rip.size() > 10: _rip.pop_front()
	var u := PackedVector4Array(); for i in 10: u.append(Vector4(_rip[i][0], _rip[i][1], _rip[i][2], _rip[i][3]) if i < _rip.size() else Vector4.ZERO)
	var m: ShaderMaterial = pic.mats.ruin_floor; m.set_shader_parameter("rip", u); var fl := PackedVector4Array(); var l: Array = lights(); for t: Object in game.world.lights(): if t.p.x > 200.0: l.append([t.p + Vector3.UP * 0.6, game.world.reach(t)])
	for q: Array in game.shine: l.append(q)
	for k: String in game.players: var f: Variant = game.players[k].fig.flame() if game.players[k].fig else null; if f is Vector3: l.append([f, 5.5])
	for i in 4: fl.append(Vector4(l[i][0].x, l[i][0].y, l[i][0].z, l[i][1]) if i < l.size() else Vector4.ZERO)
	m.set_shader_parameter("fire", fl)

# ------------------------------------------------------------------ building
func prepare() -> bool:                                          # behind the title: everything is put together and hidden
	if game == null and get_parent() and get_parent().get("data"): game = get_parent()
	if game == null or pic == null or _floor: return true
	_plan(); _build(); _in = false; for k: String in _nodes: for n: Node in _nodes[k]: pic.show_(n, false)
	_floor.visible = false; return true
func _flat(key: String, mesh: ArrayMesh) -> ArrayMesh:           # the same thing as the water shows it: upside down, inside in
	if _flip.has(key): return _flip[key]
	var o := ArrayMesh.new(); var s := mesh.surface_get_arrays(0); var t := Transform3D(Basis.from_scale(Vector3(1, -1, 1)), Vector3.ZERO); s[Mesh.ARRAY_VERTEX] = t * (s[Mesh.ARRAY_VERTEX] as PackedVector3Array); s[Mesh.ARRAY_NORMAL] = t * (s[Mesh.ARRAY_NORMAL] as PackedVector3Array); var ix: PackedInt32Array = s[Mesh.ARRAY_INDEX]; ix.reverse(); s[Mesh.ARRAY_INDEX] = ix; o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s); _flip[key] = o; return o
func _mat(p: Node) -> void:
	if p.mats.has("ruin_floor"): return
	var m := ShaderMaterial.new(); m.shader = load("res://ruin/floor.gdshader"); m.render_priority = -20; p.mats["ruin_floor"] = m; var q := PackedVector4Array(); for r: Array in rooms: var e: Rect2 = r[1]; q.append(Vector4(X + e.get_center().x, e.get_center().y, e.size.x * 0.5, e.size.y * 0.5))
	for d: Array in _doors: var e: Rect2 = d[2]; q.append(Vector4(X + e.get_center().x, e.get_center().y, e.size.x * 0.5, e.size.y * 0.5))
	m.set_shader_parameter("rooms", q)
func warm(p: Node) -> Array:
	if p == null: return []
	if game == null: game = get_parent() if get_parent() and get_parent().get("data") else game
	if game: _plan()
	_mat(p); var n := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(2, 2); n.mesh = q; n.material_override = p.mats.ruin_floor; n.custom_aabb = AABB(Vector3(-9, -9, -9), Vector3(18, 18, 18)); p.world.add_child(n); return [n]
func _build() -> void:
	if _floor: return
	_mat(pic); _floor = MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(110, 100); _floor.mesh = q; _floor.material_override = pic.mats.ruin_floor; _floor.position = Vector3(X + 22, 0, 17); pic.world.add_child(_floor)
	for r: Array in rooms: _round(r[0], r[1])
	for d: Array in _doors:
		var e: Rect2 = d[2]; var across: bool = d[0] == "fifth"; var mid := e.get_center(); var half := (e.size.x if across else e.size.y) * 0.5
		for s in [-1.0, 1.0]:                                     # the short way between two rooms
			if not across: _put("wall_plain", Vector2(mid.x, mid.y + s * half), Vector2(0, -s), d[0], (e.size.x - 0.2) / 2.0)
		for s in [-1.0, 1.0]: var at := Vector2(mid.x, mid.y + s * (e.size.y * 0.5 - 0.1)) if across else Vector2(mid.x + s * (e.size.x * 0.5 - 0.1), mid.y); _put("lintel", at, Vector2(0, 1) if across else Vector2(1, 0), d[0], 1.0, true); for j in [-1.0, 1.0]: _put("post", at + (Vector2(j * (half + 0.08), 0) if across else Vector2(0, j * (half + 0.08))), Vector2(0, 1), d[0], 1.0, true)
	var f: Rect2 = rooms[4][1]; for i in 4: _put("hook_one", Vector2(f.position.x + 1.0 + i * 0.75, f.position.y + 0.05), Vector2(0, 1), "fifth")
	for k: int in [0, 1]: _put("post", Vector2(0.0, 14.9 + k * 2.2), Vector2(1, 0), "foot", 1.0, true)
	for k: String in _mods: var b := PackedFloat32Array(); var mesh := M.get_("ruin/mesh/" + k); _nodes[k] = [pic.put(mesh, b, "thing", true, M.get_("ruin/mesh/" + k, 1)), pic.put(_flat(k, M.get_("ruin/mesh/" + k, 1 if k not in ["post", "lintel"] else 0)), b, "thing")]
	var h := PackedFloat32Array(); for i in 16: var a := i * 2.39996 + 0.7; var r := 7.0 + 3.1 * float((i * 7) % 5); var c := Vector2(22, 16) + Vector2(cos(a) * (22.0 + r), sin(a) * (14.0 + r)); var s := 0.8 + 0.25 * float((i * 5) % 7); h.append_array(M.one(Transform3D(Basis(Vector3.UP, a * 3.0).scaled(Vector3.ONE * s), Vector3(X + c.x, -0.05, c.y)), Color(0.8, 0.85, 0.95), Color(i * 0.06, 0, 0, 0)))
	_nodes["heap"] = [pic.put(M.get_("ruin/mesh/heap"), h, "thing"), pic.put(_flat("heap", M.get_("ruin/mesh/heap", 1)), h, "thing")]
	var w := PackedFloat32Array(); for q_: Array in DRY: var along: bool = q_[2] > q_[3]; var l: float = maxf(q_[2], q_[3]); var n := maxi(1, int(round(l / 2.0))); for i in n: var o := -l * 0.5 + (i + 0.5) * l / n; if l > 1.5: w.append_array(M.one(Transform3D(Basis(Vector3.UP, 0.0 if along else PI / 2) * Basis.from_scale(Vector3(l / n / 2.0 * 0.985, 1, minf(q_[2], q_[3]))), Vector3(X + q_[0] + (o if along else 0.0), 0.0, q_[1] + (0.0 if along else o))), Color(0.95, 0.95, 1.0), Color(i * 0.1, 0, 0, 0)))
	_nodes["duck"] = [pic.put(M.get_("ruin/mesh/duck"), w, "thing")]; _stale = true
func _put(k: String, at: Vector2, inward: Vector2, r: String, wide := 1.0, always := false) -> void:
	if not _mods.has(k): _mods[k] = []
	_mods[k].append([Transform3D(Basis(Vector3.UP, atan2(inward.x, inward.y)) * Basis.from_scale(Vector3(wide, 1, 1)), Vector3(X + at.x, 0, at.y)), float(_mods[k].size()) * 0.137, inward if not always else null, r, 1.0])
## The four walls of a room, in pieces of about two metres, with gaps where the ways are
func _round(id: String, r: Rect2) -> void:
	var gaps: Array = _doors.map(func(d: Array) -> Rect2: return d[2]); if id == "foot": gaps = gaps + [Rect2(-1.0, 14.9, 1.4, 2.2)]
	var pick := {"foot": ["wall_plain", "wall_lamp", "wall_hooks"], "lefts": ["wall_shoes", "wall_shoes", "wall_shoes"], "coats": ["wall_coats", "wall_coats", "wall_lamp", "wall_coats"], "counter": ["wall_plain", "wall_lamp", "wall_hooks", "wall_plain"], "fifth": ["wall_plain", "wall_plain", "wall_lamp", "wall_plain"]}[id] as Array; var n := 0
	for side in 4:
		var inward: Vector2 = [Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1), Vector2(1, 0)][side]; var a: Vector2 = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)][side]; var b: Vector2 = [Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position][side]; var way := (b - a).normalized(); var long := a.distance_to(b); var cuts := [0.0]
		for g: Rect2 in gaps:
			if not g.grow(0.15).intersects(Rect2(a, Vector2.ZERO).expand(b).grow(0.01)): continue
			var m := (g.get_center() - a).dot(way); var h := (absf(g.size.x * way.x) + absf(g.size.y * way.y)) * 0.5; cuts.append_array([m - h, m + h])
		cuts.append(long); cuts.sort()
		for i in range(0, cuts.size(), 2):
			var l: float = cuts[i + 1] - cuts[i]; if l < 0.3: continue
			var k := maxi(1, int(round(l / 2.0)))
			for j in k: var kind: String = pick[n % pick.size()]; n += 1; if id == "lefts" and side == 0 and j == 2: kind = "wall_gap"
			for j in k: _put(_kind(id, side, j, pick, k), a + way * (cuts[i] + (j + 0.5) * l / k), inward, id, l / k / 2.0)
		_put("post", a, Vector2(0, 1), id, 1.0, true)
func _kind(id: String, side: int, j: int, pick: Array, k: int) -> String:
	if id == "lefts": return "wall_gap" if side == 0 and j == 2 else "wall_shoes" if side != 2 else "wall_lamp" if j % 2 else "wall_hooks"
	if id == "counter" and side == 1: return "wall_plain"
	if id == "fifth" and side == 0: return "wall_plain" if j < 3 else "wall_lamp"
	return pick[(j + side) % pick.size()] if k > 1 else pick[0]
## Walls between me and the eye lie down until only their skirting shows
func _stand(dt: float) -> void:
	var at: Vector3 = game.me.p; var e := Vector2(sin(game.eye.yaw), cos(game.eye.yaw)); var mine := room(at); var every := _stale; var wide := 18.0 if pic.tier == 2 else 23.0
	for k: String in _mods:
		var move := every
		for m: Array in _mods[k]:
			var o: Vector3 = m[0].origin; var d := Vector2(o.x - at.x, o.z - at.z); var to := 1.0
			if m[2] != null and m[2].dot(e) < -0.25: to = 0.0
			elif d.dot(e) > 0.35 and d.length() < 13.0 and (m[2] == null or m[3] != mine): to = 0.0
			elif m[2] != null and absf(m[2].dot(e)) <= 0.3 and d.dot(e) > 2.5: to = 0.35
			if absf(m[4] - to) > 0.001: m[4] = move_toward(m[4], to, dt * 3.5) if not every else to; move = true
		if not move: continue
		var b := PackedFloat32Array(); var f := PackedFloat32Array()
		for m: Array in _mods[k]:
			var o: Vector3 = m[0].origin; var q := Vector2(o.x - at.x, o.z - at.z); if q.dot(e) > 11.0 or q.length() > wide: continue      # behind the lens, or lost in the dark
			var s: float = lerpf(0.045, 1.0, smoothstep(0.0, 1.0, m[4])); if k in ["lintel", "hook_one"] and s < 0.1: continue
			var x: Transform3D = m[0] * Transform3D(Basis.from_scale(Vector3(1, s, 1)), Vector3.ZERO); var row := M.one(x, TINT, Color(m[1], 0, 0, 0)); b.append_array(row); if s > 0.1: f.append_array(row)
		pic.set_buf(_nodes[k][0], b); pic.set_buf(_nodes[k][1], f)
	_far = at if every or _far.distance_to(at) > 5.0 else _far; if every: _stale = true
var _far := Vector3.ZERO
func _twin() -> void:                                            # the things that stand here, as the water shows them
	if not _stale and _far.distance_to(game.me.p) < 0.01 and false: return
	if not _stale: if _far.distance_to(game.me.p) > 4.0: _stale = true
	if not _stale: return
	_stale = false; var l := {}
	for w: Array in _all: var t: Object = game.world.at(Vector3(w[1], 0, w[2]), 0.6, w[0]); if t and M.has("ruin/mesh/" + str(t.kind).replace(":", "_")): var k: String = str(t.kind).replace(":", "_"); if not l.has(k): l[k] = PackedFloat32Array()
	for w: Array in _all: var t: Object = game.world.at(Vector3(w[1], 0, w[2]), 0.6, w[0]); if t: var k: String = str(t.kind).replace(":", "_"); if l.has(k): var b: PackedFloat32Array = l[k]; b.append_array(M.one(Transform3D(Basis(Vector3.UP, t.turn), t.p), TINT, Color(0.3, 0, 0, 0))); l[k] = b
	for k: String in l: if not _nodes.has("t_" + k): _nodes["t_" + k] = [pic.put(_flat("t_" + k, M.get_("ruin/mesh/" + k, 1)), l[k], "thing")]
	else: pic.set_buf(_nodes["t_" + k][0], l[k])
	for k: String in _nodes: if k.begins_with("t_") and not l.has(k.substr(2)): pic.set_buf(_nodes[k][0], PackedFloat32Array())
func _hang() -> void:                                            # under one to four a hat that looks exactly like yours, one for each
	if "Looks" not in game.country or game.me.p.distance_to(Vector3(X + 40, 0, 5)) > 22.0: return
	var l: Array = game.players.keys(); l.sort(); var now := l.slice(0, 4).map(func(k: String) -> String: return str(game.players[k].get("worn", {}).get("head", "")) + "|" + str(game.players[k].get("who", "odile"))); var e := Vector2(sin(game.eye.yaw), cos(game.eye.yaw)); var up := e.y > -0.25; var key: Array = now + [up, game.world.fact("f:attendant") == "ticket"]; if _hats and _hats[0] == key: return
	for i in range(1, _hats.size()): pic.drop(_hats[i])
	_hats = [key]; if not up: return
	var f: Rect2 = rooms[4][1]
	for i in now.size(): var h: String = now[i].get_slice("|", 0); var q: Dictionary = game.country.Looks.item(h) if h != "" else {"mesh": Parts.together("hook_" + now[i].get_slice("|", 1), [["body/" + now[i].get_slice("|", 1), 1, null]], true)[0], "size": 1.0, "tint": Color.WHITE}; _hats.append(pic.put(q.mesh, M.one(Transform3D(Basis(Vector3.RIGHT, 1.15) * Basis.from_scale(Vector3.ONE * float(q.size)), Vector3(X + f.position.x + 1.0 + i * 0.75, 1.28, f.position.y + 0.32)), q.tint, Color.BLACK), "thing"))
	if key[-1]: var q: Dictionary = game.country.Looks.item("ticket"); _hats.append(pic.put(q.mesh, M.one(Transform3D(Basis(Vector3.RIGHT, 0.2), Vector3(X + 40.0, 1.30, f.position.y + 0.42)), q.tint, Color.BLACK), "thing"))
