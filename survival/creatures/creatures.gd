extends Node
## STAND-IN of FRAME, for CREATURES to fill. The host thinks, everybody shows. The calls stay; what is behind them is theirs. (Two kinds live here so that there is something to chase and something to fear: hopkins, skulks.)
##   setup(game)    all: id -> Beast {id, kind, p, yaw, speed, life, act, t}    near(p, r) -> [Beast]    foes(p, r) -> those of them that mean somebody here: they open the fight buttons
##   host:  think(dt)    spawn(kind, p) -> Beast    struck(id, harm, who, dx, dz, shove, edge)  shove against poise: enough of it and he staggers; edge 1..0 how much of his hide counts    stagger(id, secs)    state(from: Vector3, bytes) -> Variant for the line (absolute, may be lost; the nearest first)    save() -> Variant, load_(x)  (it lies in the world's facts under "beasts")
##   guests: take(older, newer, f)    the two states around now and how far between them (link.around)
##   everybody:  pose(dt)    flinch(id, dx, dz) at once when somebody here hits it, before the host has answered
## A bite: when a beast's blow would land, think() says  game.bite(who, beast, harm, shove)  to the one it means; HIS machine decides whether it reached him (play/me.gd)
const M := preload("res://core/mesh.gd")
class Beast extends RefCounted:
	var id := 0
	var kind := ""
	var p := Vector3.ZERO
	var yaw := 0.0
	var speed := 0.0
	var life := 1.0
	var act := ""                                               # "" "wind" "bite" "hurt" "die" "eat"
	var t := 0.0
	var goal: Variant = null
	var home := Vector3.ZERO
	var prey := ""
	var wait := 0.0
	var jolt := Vector3.ZERO
	var hop := 0.0
	var poise := 0.0                                            # shove taken in the last seconds
	var stun := 0.0
	var open := 0.0                                             # seconds in which he takes more: somebody stepped out of his blow
	var cross := ""                                             # whom he minds for having been struck
const ACTS := ["", "wind", "bite", "hurt", "die", "eat"]
var game: Node
var all := {}
var _n := 0
var _slow := 0.0
var _node: MultiMeshInstance3D
func setup(g: Node) -> void:
	game = g; all.clear(); _n = 0
	if _node == null and g.people.pic: _node = g.picture.put(M.of("figure", []), PackedFloat32Array(), "thing", true)
func near(p: Vector3, r: float) -> Array: return all.values().filter(func(b: Beast) -> bool: return b.act != "die" and b.p.distance_squared_to(p) < r * r)
func foes(p: Vector3, r: float) -> Array:                       # who means somebody here and can come at him: not the grazing ones, not a skulk that walks round the firelight
	var sit: bool = game.light_at(p) > 0.05 and game.time.part(game.world.clock) != "day"
	return near(p, r).filter(func(b: Beast) -> bool: return b.act in ["wind", "bite"] or b.cross != "" or b.kind == "attendant" or b.kind == "skulk" and not (sit and game.light_at(b.p) < 0.35))
func stagger(id: int, secs := 0.0) -> void:
	var b: Beast = all.get(id); if b and b.act != "die": b.act = "hurt"; b.t = 0.0; b.poise = 0.0; b.stun = secs if secs > 0.0 else float(game.data.beast(b.kind).get("stagger", 1.0))
func spawn(kind: String, p: Vector3) -> Beast: _n += 1; var b := Beast.new(); b.id = _n; b.kind = kind; b.p = p; b.home = p; b.life = float(game.data.beast(kind).life); all[_n] = b; return b
func struck(id: int, harm: float, who: String, dx: float, dz: float, shove := 0.0, edge := 1.0) -> void:
	var b: Beast = all.get(id); if b == null or b.act == "die": return
	var d: Dictionary = game.data.beast(b.kind); var takes := (1.0 - float(d.get("hide", 0.0)) * edge) * (1.4 if b.stun > 0.0 and b.act == "hurt" or b.open > 0.0 else 1.0); b.life -= harm * takes; if game.args.has("info"): print("STRUCK %s %d by %s: %.0f x %.2f, shove %.0f, life left %.0f" % [b.kind, id, who, harm, takes, shove, b.life])
	b.prey = who if b.kind == "skulk" else b.prey; if b.kind != "hopkin": b.cross = who
	b.p += Vector3(dx, 0, dz) * 0.3; b.poise += shove
	if b.poise >= float(d.get("poise", 10)): stagger(id)
	elif b.act in ["", "eat"]: b.act = "hurt"; b.t = 0.0; b.stun = 0.25
	if b.life <= 0.0: b.act = "die"; for g: Array in game.data.beast(b.kind).get("drops", []): game.host.scatter([g], b.p, 0.0, 0.0)
func flinch(id: int, dx: float, dz: float) -> void: var b: Beast = all.get(id); if b: b.jolt = Vector3(dx, 0.2, dz) * 0.4
func think(dt: float) -> void:
	_slow -= dt; var c: float = game.world.clock; var part: String = game.time.part(c)
	if _slow <= 0.0: _slow = 1.0; _population(part, c)
	for b: Beast in all.values():
		b.t += dt; b.wait -= dt; b.open -= dt; b.poise = maxf(0.0, b.poise - dt * 8.0); var d: Dictionary = game.data.beast(b.kind)
		if b.act == "die": if b.t > 1.5: all.erase(b.id)
		if b.act == "die": continue
		if b.act == "hurt": if b.t > b.stun: b.act = ""; b.stun = 0.0
		if b.act == "hurt": b.speed = 0.0; continue
		var who: Array = game.nearest(b.p); var to: Vector3 = who[1] - b.p if who else Vector3.ZERO; var far := to.length() if who else INF; var v := 0.0
		if b.kind == "skulk":
			var lit: bool = game.light_at(b.p + to.limit_length(1.2)) > 0.35
			if b.act == "wind":
				if b.t > float(d.windup): b.act = "bite"; b.t = 0.0; if who: game.bite(who[0], b, float(d.harm), float(d.get("tells", [{}])[0].get("shove", 10)))
			elif b.act == "bite":
				if b.t > 0.4: b.act = ""; b.wait = float(d.every)
			elif far < float(d.reach) and b.wait < 0.0 and not lit: b.act = "wind"; b.t = 0.0
			elif far < float(d.sight) * 1.6: b.goal = who[1] if not lit else who[1] - to.normalized().rotated(Vector3.UP, 0.5) * (far + 0.5); v = float(d.speed) * (0.8 if not lit else 0.5)
			if part == "day" or part == "dawn": b.goal = b.p - to.normalized() * 5.0; v = float(d.speed); if far > 24.0: all.erase(b.id)
		else:
			if far < float(d.get("sight", 7)) * 0.7: b.goal = b.p - to.normalized() * 6.0; v = float(d.speed)
			elif b.wait < 0.0: b.wait = 2.0 + 3.0 * randf(); b.goal = b.home + Vector3(randf() - 0.5, 0, randf() - 0.5) * float(d.get("roams", 10))
			elif b.goal is Vector3: v = float(d.walk)
		b.speed = 0.0
		if b.goal is Vector3 and v > 0.0 and b.act == "":
			var g: Vector3 = b.goal - b.p; g.y = 0.0
			if g.length() > 0.4:
				b.yaw = lerp_angle(b.yaw, atan2(g.x, g.z), minf(1.0, dt * 8.0)); var q: Vector3 = game.world.slide(b.p + g.normalized() * v * dt, 0.3); if game.country.walk_at(q.x, q.z): b.p = q; b.speed = v
				else: b.goal = null
			else: b.goal = null
		elif far < 20.0 and b.act == "wind": b.yaw = lerp_angle(b.yaw, atan2(to.x, to.z), minf(1.0, dt * 8.0))
		b.p.y = game.country.height_at(b.p.x, b.p.z)
func _population(part: String, c: float) -> void:
	for who: String in game.players:
		var p: Vector3 = game.players[who].p
		for h: Object in game.world.near(p, 26.0, func(t: Object) -> bool: return t.kind == "hopkin_hole"): if part != "night" and not all.values().any(func(b: Beast) -> bool: return b.kind == "hopkin" and b.home.distance_to(h.p) < 1.0) and c - float(h.d.get("out", -999.0)) > 400.0: spawn("hopkin", h.p)
		if part == "night" and game.time.day(c) >= 2 and game.time.into(c) > 12.0 and near(p, 45.0).filter(func(b: Beast) -> bool: return b.kind == "skulk").size() < 2: var q := p + Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * 24.0; if game.country.walk_at(q.x, q.z): spawn("skulk", q)
	for b: Beast in all.values(): if game.nearest(b.p) and game.nearest(b.p)[1].distance_to(b.p) > 60.0: all.erase(b.id)
## [[id, kind, x, z, yaw, speed, act, t], ...]
func state(from: Vector3, bytes: int) -> Variant:
	var l := all.values(); l.sort_custom(func(a: Beast, b: Beast) -> bool: return a.p.distance_squared_to(from) < b.p.distance_squared_to(from)); var o := []
	for b: Beast in l.slice(0, bytes / 24): o.append([b.id, game.data.no(b.kind), b.p.x, b.p.z, b.yaw, b.speed, ACTS.find(b.act), b.t])
	return o
func take(a: Array, b: Array, f: float) -> void:
	var old := {}; for q: Variant in a: if q is Array and q.size() == 8: old[q[0]] = q
	var there := {}
	for q: Variant in b:
		if not q is Array or q.size() != 8: continue
		var x: Beast = all.get(q[0]); if x == null: x = Beast.new(); x.id = q[0]; x.kind = game.data.kind(q[1]); all[q[0]] = x
		there[q[0]] = true; var e: Array = old.get(q[0], q); x.p = Vector3(lerpf(e[2], q[2], f), 0, lerpf(e[3], q[3], f)); x.p.y = game.country.height_at(x.p.x, x.p.z); x.yaw = lerp_angle(e[4], q[4], clampf(f, 0.0, 1.0)); x.speed = q[5]; x.act = ACTS[clampi(q[6], 0, ACTS.size() - 1)]; x.t = q[7]
	for i: int in all.keys(): if not there.has(i): all.erase(i)
func save() -> Variant: return all.values().map(func(b: Beast) -> Array: return [game.data.no(b.kind), b.p.x, b.p.z, b.life])
func load_(x: Variant) -> void:
	if x is Array: for q: Variant in x: if q is Array and q.size() == 4 and game.data.kind(q[0]) != "": var b := spawn(game.data.kind(q[0]), Vector3(q[1], game.country.height_at(q[1], q[2]), q[2])); b.life = q[3]
func pose(dt: float) -> void:
	if _node == null: return
	var o := PackedFloat32Array()
	for b: Beast in all.values():
		b.jolt = b.jolt.lerp(Vector3.ZERO, minf(1.0, dt * 8.0)); b.hop += b.speed * dt; var x := Transform3D(Basis(Vector3.UP, b.yaw), b.p + b.jolt); var part := func(p: Vector3, s: Vector3, k: String, r := Vector3.ZERO) -> void: var l := Color(k).srgb_to_linear(); o.append_array(M.one(x * Transform3D(Basis.from_euler(r) * Basis.from_scale(s), p), Color(sqrt(l.r), sqrt(l.g), sqrt(l.b), 1.0)))
		var flat := clampf(b.t * 3.0, 0.0, 1.0) if b.act == "die" else 0.0; x.basis = x.basis * Basis(Vector3.FORWARD, flat * 1.5)
		if b.kind == "hopkin":
			var h := absf(sin(b.hop * 1.6)) * 0.4 if b.speed > 0.1 else 0.0
			part.call(Vector3(0, 0.34 + h, 0), Vector3(0.42, 0.46, 0.42), "c8d070"); part.call(Vector3(0, 0.58 + h, 0), Vector3(0.28, 0.32, 0.28), "b0c860"); part.call(Vector3(0, 0.10 + h * 0.6, 0), Vector3(0.14, 0.26, 0.2), "8a6a3c"); part.call(Vector3(0, 0.84 + h, -0.04), Vector3(0.1, 0.3, 0.2), "4f9a5c", Vector3(-0.4, 0, 0.3)); part.call(Vector3(0.07, 0.6 + h, 0.13), Vector3(0.05, 0.07, 0.04), "201428"); part.call(Vector3(-0.07, 0.6 + h, 0.13), Vector3(0.05, 0.07, 0.04), "201428")
		else:
			var s := 1.0; var low := 0.14 if b.act == "wind" else 0.0; var lunge := 0.5 * sin(minf(1.0, b.t / 0.4) * PI) if b.act == "bite" else -0.15 if b.act == "wind" else 0.0
			part.call(Vector3(0, 0.62 - low, lunge), Vector3(0.44, 0.44, 1.15) * s, "3c4a6c"); part.call(Vector3(0, 0.5 - low, lunge), Vector3(0.36, 0.3, 1.0), "9ab8d8"); part.call(Vector3(0, 0.72 - low, 0.72 + lunge), Vector3(0.34, 0.3, 0.6), "4a5a80", Vector3(-0.2 if b.act == "wind" else 0.1, 0, 0)); part.call(Vector3(0, 0.58 - low, 0.8 + lunge), Vector3(0.28, 0.1, 0.5), "f0e8d8"); part.call(Vector3(0, 0.66, -0.75), Vector3(0.14, 0.14, 0.7), "3c4a6c", Vector3(0.4, 0, 0))
			for e: float in [-1.0, 1.0]: part.call(Vector3(e * 0.14, 0.84 - low, 0.62 + lunge), Vector3(0.09, 0.07, 0.06), "ffe070")
			for i in 4: part.call(Vector3(-0.16 if i % 2 else 0.16, 0.26, 0.36 if i < 2 else -0.36), Vector3(0.12, 0.56, 0.14), "2c3654", Vector3(sin(b.hop * 2.4 + i * 1.6) * 0.6 if b.speed > 0.1 else 0.0, 0, 0))
	game.picture.set_buf(_node, o); game.picture.show_(_node, not o.is_empty())
