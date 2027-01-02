extends RefCounted
## What only the host decides: what becomes of things, what falls out of them, fires that spread, snares, who wakes when. Everybody asks with  game.ask([verb, ...])  (alone it is the same way, without a line) and hears back:
##   "got" [stacks, x, z]  into your pockets, from there      "no" [why]      "back" [needs]  a building that did not fit      "wake" [x, z, health, hunger, mind]     "bite" [kind, harm, x, z, beast, shove]    "fell" [outcome, x, z, seconds the clock has jumped]    "pack" [stack, its stacks]
## Asks:  hit [id, verb, strength, dx, dz]   do [id, verb]   drop [stack, x, z]   build [thing, x, z, turn, recipe]   feed [id, item, factor]   plant [id, item]   in [id, stack]   out [id, place]   beast stagger open gift mark: creatures.gd heard()   hush [x, z, metres, secs, heard] all near ones stop   turn [metres, secs] they all mean me   blow [id] an absent one blows on a fire   fell [by, x, z, pack on]   lost [to, stacks, x, z]   pack [stack, stacks, x, z]   me [token, record]   wake [who, with salts]   heal [who, health]   give [who, stack]   sleep []
## Nothing here trusts a guest further than a friend would: distance and state are looked at, amounts are clamped.
const Pack := preload("res://net/pack.gd")
const Body := preload("res://play/body.gd")
var game: Node
var world: RefCounted
var rng := RandomNumberGenerator.new()
var _slow := 0.0
var _part := ""
var defeat: RefCounted:
	get: return game.me.defeat
var _traps := 0.0
func setup(g: Node) -> void: game = g; world = g.world; rng.randomize(); _part = game.time.part(world.clock)
func gives(table: Array) -> Array:                              # [[item, least, most, chance]] -> stacks
	var o := []; for g: Array in table: if rng.randf() <= float(g[3]): var n := rng.randi_range(int(g[1]), int(g[2])); if n > 0: o.append(game.pockets_rule.fresh(g[0], n, world.clock))
	return o
func scatter(table: Array, p: Vector3, dx: float, dz: float) -> void:     # it lies about, one piece each, away from the striker
	for s: Array in gives(table): for i in int(s[1]): lay([s[0], 1, s[2], s[3]], p + Vector3(dx, 0, dz) * (0.9 + 0.5 * i) + Vector3(rng.randf() - 0.5, 0, rng.randf() - 0.5) * 1.3, {"verb": "out", "x": p.x, "z": p.z})
func lay(s: Array, p: Vector3, how := {}) -> void:
	p = world.slide(p, 0.2)                                     # never inside something solid
	for k in 6: if not game.country.walk_at(p.x, p.z): p = p.lerp(game.country.start() if p.x < 200.0 else game.me.p, 0.06)
	world.put(s[0], p, rng.randf() * TAU, {"s": [s[1], s[2], s[3]]}, how)
func say(who: String, what: String, args: Array) -> void: game.link.tell(what, args, who)
func heard(who: String, a: Array) -> void:
	if a.is_empty() or not game.players.has(who): return
	var pl: Dictionary = game.players[who]; var verb := Pack.text(a[0]); var t: Object = world.get_(Pack.whole(a[1], -1)) if a.size() > 1 and a[1] is int else null
	match verb:
		"hit":
			if t == null or t.p.distance_to(pl.p) > 5.0: return
			var v := _verb(t, Pack.text(a[2])); if v.is_empty() or v.strikes == 0: return
			var dx := Pack.num(a[4]); var dz := Pack.num(a[5]); var how := {"who": who, "verb": v.verb, "dx": dx, "dz": dz}; var life: float = t.life - clampf(Pack.num(a[3]), 0.1, 3.0)
			if life > 0.01: world.alter(t, {"life": life}, how); _stir(t.p, v.verb, who); return
			var p: Vector3 = t.p; how.end = true; var size: float = t.size; become(t, v, how)
			var left: Object = world.get_(t.id); var wall: float = float(left.def.solid) * left.size if left and not left.gone else 0.0
			if wall > 0.5: p = pl.p; dx = -dx * 0.3; dz = -dz * 0.3        # it still stands there (house, stairs): what comes out of it falls before the feet of who opened it, never into the wall
			scatter(v.gives, p, dx * (1.6 if t.def.get("falls", false) or size > 1.1 else 0.7), dz * (1.6 if size > 1.1 else 0.7)); _stir(p, v.verb, who)
		"do":
			if t == null or t.p.distance_to(pl.p) > 5.0: if t == null: say(who, "no", [""])
			if t == null: return
			var v := _verb(t, Pack.text(a[2])); if v.is_empty(): return
			if t.kind == "pack_down" and v.verb == "wear": game.link.tell("pack", [t.d.get("k"), t.d.get("bag", [])], who); world.remove(t, {"who": who, "verb": "take"}); return
			if t.def.get("base", "") == "plank_set" and v.verb == "set": world.alter(t, {"d": {"up": 1, "by": who, "u": t.d.get("u", 8.0), "tw": t.d.get("tw", 0)}}, {"who": who, "verb": "build"}); return
			if t.kind in ["plank_set", "snare_set"] and v.verb == "take": back(who, [[{"plank_set": "rude_plank", "snare_set": "snare"}[t.kind], 1, float(t.d.get("u", 0.0)), 0.0]]); world.remove(t, {"who": who, "verb": "take"}); return
			if t.kind == "ring_laid" and v.verb == "take": var in_: Array = t.d.get("in", []).map(func(n: Variant) -> Array: return game.pockets_rule.fresh(game.data.kind(int(n)), 1, world.clock)); world.remove(t, {"who": who, "verb": "take"}); if in_: back(who, in_); return
			if t.def.get("lies", false): var s: Array = t.d.get("s", [1, 0.0, 0.0]); say(who, "got", [[[game.data.no(t.kind), s[0], s[1], s[2]]], t.p.x, t.p.z]); world.remove(t, {"who": who, "verb": "take"}); return
			var g := gives(v.gives)
			if t.d.has("bag"): for s: Variant in t.d.bag: if s is Array and s.size() == 4: g.append([game.data.kind(s[0]), s[1], s[2], s[3]])
			if t.kind == "pot:ready": g = [game.pockets_rule.fresh(t.d.get("dish", "slop"), 1, world.clock)]; world.alter(t, {"kind": "pot", "d": {}}, {"who": who, "verb": "take"})
			elif t.kind == "farm_bed:ripe": var c: String = t.d.get("g", "berries"); g = [game.pockets_rule.fresh(c, int(t.def.get("grows_", {}).get(c, [0, 3])[1]), world.clock)]; world.alter(t, {"kind": "farm_bed", "d": {"muck": maxi(0, int(t.d.get("muck", 0)) - 1)}}, {"who": who, "verb": "pick"})
			elif t.kind == "snare_set:caught": g = [game.pockets_rule.fresh("scrap", 2, world.clock), game.pockets_rule.fresh("snare", 1, world.clock)]; world.remove(t, {"who": who, "verb": "take"})
			elif v.left != "=": become(t, v, {"who": who, "verb": v.verb})
			elif g.is_empty(): if not game.mystery.did(who, v.verb, t): say(who, "no", [""])
			if g: say(who, "got", [g.map(func(s: Array) -> Array: return [game.data.no(s[0]), s[1], s[2], s[3]]), t.p.x, t.p.z])
		"drop": var s := stack(a[1]); if s: lay(s, game.on_land(Pack.num(a[2]), Pack.num(a[3])), {"who": who, "verb": "drop"})
		"build":
			var k := Pack.text(a[1]); var p: Vector3 = game.on_land(Pack.num(a[2]), Pack.num(a[3])); if not game.data.things.has(k) or game.data.things[k].get("from", "") != "built": return
			if not fits(k, p) or p.distance_to(pl.p) > 7.0: say(who, "back", [Pack.text(a[5])]); return
			if k == "ring_laid": for t_: Object in world.things.values().filter(func(o: Object) -> bool: return o.kind == "ring_laid" and o.d.get("o", "") == pl.token and o.d.get("in", []).is_empty()): world.remove(t_, {"who": who, "verb": "take"})      # one empty ring each, not a field of them
			world.put(k, p, Pack.num(a[4]), {"o": pl.token} if k == "ring_laid" else {}, {"who": who, "verb": "build"})
		"feed":
			if t == null or not t.def.has("fire") and t.def.get("base", "") != "farm_bed": return
			var i := Pack.text(a[2])
			if t.def.has("fire"): var f: Dictionary = t.def.fire; var n: float = (float(f.resin_gives) if f.has("resin_gives") else float(game.data.item(i).get("fuel", 0)) * float(f.gain)) * clampf(Pack.num(a[3], 1.0), 0.5, 2.0); world.alter(t, {"kind": t.def.base, "when": world.clock, "d": {"f": minf(float(f.most), world.fuel(t) + n)}}, {"who": who, "verb": "feed"})
			else: var d: Dictionary = t.d.duplicate(); d.muck = 3; world.alter(t, {"d": d}, {"who": who, "verb": "feed"})
		"plant":
			var i := Pack.text(a[2])
			if t and t.kind == "farm_bed" and t.def.grows_.has(i): var secs := float(t.def.grows_[i][0]) * (1.0 if int(t.d.get("muck", 0)) > 0 else float(t.def.muck.without)); world.alter(t, {"kind": "farm_bed:growing", "d": {"g": i, "muck": t.d.get("muck", 0), "end": [world.clock + secs, "farm_bed:ripe"]}}, {"who": who, "verb": "plant"})
			else: back(who, [[i, 1, 0.0, 0.0]])
		"sow": var k: String = game.data.item(Pack.text(a[1])).get("plant", game.data.item(Pack.text(a[1])).get("places", "")); var p: Vector3 = game.on_land(Pack.num(a[2]), Pack.num(a[3])); if k != "" and fits(k, p):
			var d := {}; if k in ["plank_set", "snare_set"]: d = {"up": 1, "by": who, "u": Pack.num(a[5]) if a.size() > 5 else 0.0, "tw": Pack.whole(a[6]) if a.size() > 6 else 0}
			world.put(k + (":sprout" if game.data.things[k].has("stages") else ""), p, Pack.num(a[4]) if d else rng.randf() * TAU, d, {"who": who, "verb": "plant"})
		"in": var s := stack(a[2]); if s: _in(who, t, s)
		"out": if t: _out(who, t, Pack.whole(a[2]))
		"beast": var l := [Pack.whole(a[1]), clampf(Pack.num(a[2]), 0.0, 400.0), who, Pack.num(a[3]), Pack.num(a[4]), Pack.num(a[5]), Pack.num(a[6], 1.0)]; game.creatures.struck(l[0], l[1], l[2], l[3], l[4], l[5], l[6])
		"stagger": game.creatures.stagger(Pack.whole(a[1]), clampf(Pack.num(a[5]), 0.0, 5.0) if a.size() > 5 else 0.0)
		"open": var b: Object = game.creatures.all.get(Pack.whole(a[1], -1)); if b: b.open = float(game.data.arms.get("fight", {}).get("miss_open", 1.0))
		"hush": hush(game.on_land(Pack.num(a[1]), Pack.num(a[2])), clampf(Pack.num(a[3]), 0.0, 20.0), clampf(Pack.num(a[4]), 0.0, 3.0), clampf(Pack.num(a[5]), 0.0, 60.0), who)
		"turn":
			for b: Object in game.creatures.near(pl.p, clampf(Pack.num(a[1]), 0.0, 20.0)): if game.data.beast(b.kind).get("role", "") not in ["herd", "uncanny", "small"]: b.prey = who; b.cross = who
		"blow": if t and t.p.distance_to(pl.p) < 5.0 and pl.dead and world.fuel(t) > 0.0: world.alter(t, {"when": world.clock, "d": {"f": minf(float(t.def.fire.most), world.fuel(t) + 6.0)}}, {"who": who, "verb": "feed"})
		"bag": if Pack.list(a[1]): world.put("dropped_bag", game.on_land(Pack.num(a[2]), Pack.num(a[3])), 0.0, {"bag": a[1]}, {"who": who, "verb": "drop"})
		"fell": defeat.fell(who, Pack.text(a[1]), game.on_land(Pack.num(a[2]), Pack.num(a[3])))
		"lost": var q: Vector3 = defeat.hiding(Pack.text(a[1]), Pack.num(a[3]), Pack.num(a[4])); world.put("dropped_bag", q, 0.0, {"bag": a[2], "to": Pack.text(a[1])}, {"who": who, "verb": "drop"})
		"pack": if stack(a[1]): world.put("pack_down", game.on_land(Pack.num(a[3]), Pack.num(a[4])), rng.randf() * TAU, {"k": a[1], "bag": a[2]}, {"who": who, "verb": "drop"})
		"fact": var k := Pack.text(a[1], 40); if k.begins_with("f:") or k.begins_with("e:") or k.begins_with("owes:"): world.tell(k, a[2])
		"me": world.tell("p:" + Pack.text(a[1], 24), a[2])
		"heal", "wake", "give":
			var to := Pack.text(a[1]); if not game.players.has(to) or verb == "wake" and not game.players[to].dead: return
			if verb == "wake" and Pack.whole(a[2]) == 0: defeat.lifted(to)
			say(to, {"heal": "healed", "wake": "wake", "give": "got"}[verb], [Pack.num(a[2]), who] if verb == "heal" else ([pl.p.x, pl.p.z, 50.0, 40.0, 50.0] if Pack.whole(a[2]) else [pl.p.x, pl.p.z, 15.0, 10.0, 10.0]) if verb == "wake" else [[a[2]], pl.p.x, pl.p.z, who])
		"myst": if t: game.mystery.did(who, Pack.text(a[2]), t)
func stack(x: Variant) -> Array:                                 # a stack from the line: [number, n, wear, rots] -> [kind, ...]
	var q := Pack.list(x, 4); if q.is_empty(): return []
	var k: String = game.data.kind(Pack.whole(q[0])); return [k, clampi(Pack.whole(q[1]), 1, 40), Pack.num(q[2]), Pack.num(q[3])] if game.data.items.has(k) else []
func back(who: String, l: Array) -> void: say(who, "got", [l.map(func(s: Array) -> Array: return [game.data.no(s[0]), s[1], s[2], s[3]]), game.players[who].p.x, game.players[who].p.z])
func _verb(t: Object, verb: String) -> Dictionary:
	for v: Dictionary in t.def["do"]: if v.verb == verb: return v
	return {}
func become(t: Object, v: Dictionary, how: Dictionary) -> void:
	if v.left == "": world.remove(t, how)
	elif v.left != "=": world.alter(t, {"kind": v.left}, how)
func fits(k: String, p: Vector3) -> bool: var d: Dictionary = game.data.thing(k); return game.country.shore(p.x, p.z) > 1.0 and world.room(p, maxf(0.35, float(d.solid))) and not world.near(p, 1.2).any(func(t: Object) -> bool: return t.def.get("from", "") in ["built", "place"] and t.p.distance_to(p) < 0.9)
func _in(who: String, t: Object, s: Array) -> void:
	if t and t.def.get("base", "") == "pot":
		var l: Array = t.d.get("in", []).duplicate(); if t.kind != "pot" or l.size() >= 3 or not game.data.item(s[0]).has("pot"): back(who, [s]); return
		l.append(game.data.no(s[0])); if s[1] > 1: back(who, [[s[0], s[1] - 1, s[2], s[3]]])
		if l.size() < 3: world.alter(t, {"d": {"in": l}}, {"who": who, "verb": "in"}); return
		var dish: String = game.data.dish(l.map(func(n: int) -> String: return game.data.kind(n))); world.alter(t, {"kind": "pot:cooking", "d": {"dish": dish, "end": [world.clock + float(game.data.item(dish).get("time", 20)), "pot:ready"]}}, {"who": who, "verb": "cook"}); return
	if t == null or not t.def.has("holds"): back(who, [s]); return
	var b: Array = t.d.get("bag", []).duplicate(true); var n: int = s[1]; var most: int = game.pockets_rule.most(s[0]); var no: int = game.data.no(s[0])
	if s[3] > 0.0: s[3] = world.clock + (s[3] - world.clock) / 0.8                     # a chest keeps food longer
	for q: Variant in b: if q and q[0] == no and q[1] < most and n > 0 and absf(q[2] - s[2]) < 0.5: var k := mini(n, most - q[1]); q[3] = (q[3] * q[1] + s[3] * k) / (q[1] + k); q[1] += k; n -= k
	while n > 0 and (b.size() < int(t.def.holds) or b.has(null)): var k := mini(n, most); var i := b.find(null); var q := [no, k, s[2], s[3]]; n -= k; if i >= 0: b[i] = q
	else: b.append(q)
	if n > 0: back(who, [[s[0], n, s[2], s[3]]])
	world.alter(t, {"d": {"bag": b}}, {"who": who, "verb": "in"})
func _out(who: String, t: Object, i: int) -> void:
	var b: Array = t.d.get("bag", []).duplicate(true); if t.kind == "pot": var l: Array = t.d.get("in", []).duplicate(); if i < l.size(): back(who, [[game.data.kind(l[i]), 1, 0.0, world.clock + 300.0]]); l.remove_at(i); world.alter(t, {"d": {"in": l}}, {"who": who, "verb": "out"})
	if i < 0 or i >= b.size() or b[i] == null: return
	var s: Array = b[i]; if s[3] > 0.0: s[3] = world.clock + (s[3] - world.clock) * 0.8
	b[i] = null; back(who, [[game.data.kind(s[0]), s[1], s[2], s[3]]]); world.alter(t, {"d": {"bag": b}}, {"who": who, "verb": "out"})
func spare(p: Vector3) -> Vector3:                                # a place beside it where one can stand
	for r: float in [0.0, 0.8, 1.4, 2.2, 3.2, 4.5]:
		for k in 8: var q := p + Vector3(cos(k * TAU / 8.0), 0, sin(k * TAU / 8.0)) * r; if game.country.walk_at(q.x, q.z) and world.slide(q, 0.35).distance_to(q) < 0.15: return game.on_land(q.x, q.z)
	return p
func hush(p: Vector3, r: float, secs: float, heard_: float, who: String) -> void:      # clapper, saucer, All Hands alone: the near ones stop for a moment, what is further off has heard it
	if game.creatures.has_method("pause"): game.creatures.pause(p, r, secs)
	else: for b: Object in game.creatures.near(p, r): game.creatures.stagger(b.id, secs)
	if heard_ > 0.0 and game.creatures.has_method("noise"): game.creatures.noise(p, heard_, who)
const LOUD := {"chop": 12.0, "mine": 15.0, "dig": 7.0}
func _stir(p: Vector3, verb: String, who: String) -> void:       # work is heard
	if LOUD.has(verb) and game.creatures.has_method("noise"): game.creatures.noise(p, LOUD[verb] * minf(1.3, Body.loud(game, game.players[who]) / 0.35 if float(game.players[who].get("speed", 0.0)) < 0.3 else 1.0), who)
## Rude planks (things.json plank_set): who steps on one that stands gets it. d: up 1 armed, by who laid it, u uses left, tw 1 laid by a trapwright
func _planks() -> void:
	for b: Object in game.creatures.all.values():
		if b.act == "die" or b.stun > 0.0: continue
		for t: Object in world.near(b.p, 0.9, _armed): _spring(t, b.p); _snap(t, b); break
	for k: String in game.players:
		var q: Dictionary = game.players[k]; if q.dead or q.get("mercy", false) or float(q.get("speed", 0.0)) < 0.8: continue
		for t: Object in world.near(q.p, 0.45, _armed): if t.d.get("by", "") != k or world.clock - float(t.d.get("at", -9.0)) > 8.0: _spring(t, q.p, false); say(k, "bite", ["plank", float(t.def.trap.friend.harm), t.p.x, t.p.z, -1, 0.0]); break
func _armed(t: Object) -> bool: return t.kind == "plank_set" and int(t.d.get("up", 1)) > 0
func _snap(t: Object, b: Object) -> void:
	var g: Dictionary = t.def.trap; var by: String = str(t.d.get("by", "")); var k := 1.5 if int(t.d.get("tw", 0)) else 1.0; var d: Vector3 = (b.p - t.p); d.y = 0.0; d = -Vector3(sin(b.yaw), 0, cos(b.yaw)) if d.length() < 0.5 else d.normalized()
	if not game.players.has(by): by = game.nearest(b.p)[0] if game.nearest(b.p) else ""
	var a := ["beast", b.id, float(g.harm) * k, d.x, d.z, float(g.shove), 1.0, "", "", t.p.x, t.p.z, 1.2, "trap"]
	if by != "": game._asked(by, a)
func _spring(t: Object, p: Vector3, foe := true) -> void:
	var d: Dictionary = t.d.duplicate(); var q: Vector3 = p - t.p; q.y = 0.0; q = q.normalized() if q.length() > 0.05 else Vector3(0, 0, 1); d.up = 0; if int(d.get("tw", 0)) == 0: d.u = float(d.get("u", 8.0)) - 1.0
	var how := {"verb": "spring", "by": str(t.d.get("by", "")), "foe": foe, "dx": q.x, "dz": q.z}; world.alter(t, {"d": d}, how)
	if float(d.get("u", 8.0)) <= 0.0 and int(d.get("tw", 0)) == 0: world.remove(t, {"verb": "mine", "end": true})
func burn(t: Object) -> void:
	var b: Dictionary = t.def.get("burns", {}); if b.is_empty() or t.d.has("b"): return
	var d: Dictionary = t.d.duplicate(); d.b = 1; d.end = [world.clock + float(b.secs), t.def.base + ":" + b.to if b.has("to") else ""]; world.alter(t, {"d": d}, {"verb": "burn"})
func tick(dt: float) -> void:
	_slow -= dt; var part: String = game.time.part(world.clock)
	if part != _part:
		_part = part; game.mystery.part_(game.time.day(world.clock), part)
	_traps -= dt; if _traps < 0.0: _traps = 0.08; _planks()
	if _slow > 0.0: return
	_slow = 2.0
	for t: Object in world.things.values() if int(world.clock / 2.0) % 5 == 0 else []:
		if t.d.has("b"): for o: Object in world.near(t.p, float(t.def.burns.spread) * 0.6): if o != t and o.def.has("burns") and rng.randf() < float(o.def.burns.catch) * 0.5: burn(o)
		if t.def.has("light") and float(t.def.get("spread", 0.0)) > 0.0: for o: Object in world.near(t.p, float(t.def.spread) * 0.6): if o.def.has("burns") and rng.randf() < float(o.def.burns.catch) * 0.05: burn(o)
