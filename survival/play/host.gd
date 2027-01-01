extends RefCounted
## What only the host decides: what becomes of things, what falls out of them, fires that spread, snares, who wakes when. Everybody asks with  game.ask([verb, ...])  (alone it is the same way, without a line) and hears back:
##   "got" [stacks, x, z]  into your pockets, from there      "no" [why]      "back" [needs]  a building that did not fit      "wake" [x, z, health, hunger, mind]     "bite" [kind, harm, x, z, beast, shove]    "fell" [outcome, x, z, seconds the clock has jumped]    "pack" [stack, its stacks]
## Asks:  hit [id, verb, strength, dx, dz]   do [id, verb]   drop [stack, x, z]   build [thing, x, z, turn, recipe]   feed [id, item, factor]   plant [id, item]   in [id, stack]   out [id, place]   beast [id, harm, dx, dz, shove, edge]   stagger [id, shove]   open [id] he stepped out of its blow   fell [by, x, z, pack on]   lost [to, stacks, x, z]   pack [stack, stacks, x, z]   me [token, record]   wake [who, with salts]   heal [who, health]   give [who, stack]   sleep []
## Nothing here trusts a guest further than a friend would: distance and state are looked at, amounts are clamped.
const Pack := preload("res://net/pack.gd")
var game: Node
var world: RefCounted
var rng := RandomNumberGenerator.new()
var _slow := 0.0
var _part := ""
var _last := {}                                                 # who fell -> the outcome he had last
func setup(g: Node) -> void: game = g; world = g.world; rng.randomize(); _part = game.time.part(world.clock)
func gives(table: Array) -> Array:                              # [[item, least, most, chance]] -> stacks
	var o := []; for g: Array in table: if rng.randf() <= float(g[3]): var n := rng.randi_range(int(g[1]), int(g[2])); if n > 0: o.append(game.pockets_rule.fresh(g[0], n, world.clock))
	return o
func scatter(table: Array, p: Vector3, dx: float, dz: float) -> void:     # it lies about, one piece each, away from the striker
	for s: Array in gives(table): for i in int(s[1]): lay([s[0], 1, s[2], s[3]], p + Vector3(dx, 0, dz) * (0.9 + 0.5 * i) + Vector3(rng.randf() - 0.5, 0, rng.randf() - 0.5) * 1.3, {"verb": "out", "x": p.x, "z": p.z})
func lay(s: Array, p: Vector3, how := {}) -> void:
	for k in 6: if not game.country.walk_at(p.x, p.z): p = p.lerp(game.country.start(), 0.06)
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
			if life > 0.01: world.alter(t, {"life": life}, how); return
			var p: Vector3 = t.p; how.end = true; var size: float = t.size; become(t, v, how); scatter(v.gives, p, dx * (1.6 if t.def.get("falls", false) or size > 1.1 else 0.7), dz * (1.6 if size > 1.1 else 0.7)); _stir(p, v.verb, who)
		"do":
			if t == null or t.p.distance_to(pl.p) > 5.0: if t == null: say(who, "no", [""])
			if t == null: return
			var v := _verb(t, Pack.text(a[2])); if v.is_empty(): return
			if t.kind == "pack_down" and v.verb == "wear": game.link.tell("pack", [t.d.get("k"), t.d.get("bag", [])], who); world.remove(t, {"who": who, "verb": "take"}); return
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
			world.put(k, p, Pack.num(a[4]), {}, {"who": who, "verb": "build"})
		"feed":
			if t == null or not t.def.has("fire") and t.def.get("base", "") != "farm_bed": return
			var i := Pack.text(a[2])
			if t.def.has("fire"): var f: Dictionary = t.def.fire; var n: float = (float(f.resin_gives) if f.has("resin_gives") else float(game.data.item(i).get("fuel", 0)) * float(f.gain)) * clampf(Pack.num(a[3], 1.0), 0.5, 2.0); world.alter(t, {"kind": t.def.base, "when": world.clock, "d": {"f": minf(float(f.most), world.fuel(t) + n)}}, {"who": who, "verb": "feed"})
			else: var d: Dictionary = t.d.duplicate(); d.muck = 3; world.alter(t, {"d": d}, {"who": who, "verb": "feed"})
		"plant":
			var i := Pack.text(a[2])
			if t and t.kind == "farm_bed" and t.def.grows_.has(i): var secs := float(t.def.grows_[i][0]) * (1.0 if int(t.d.get("muck", 0)) > 0 else float(t.def.muck.without)); world.alter(t, {"kind": "farm_bed:growing", "d": {"g": i, "muck": t.d.get("muck", 0), "end": [world.clock + secs, "farm_bed:ripe"]}}, {"who": who, "verb": "plant"})
			else: back(who, [[i, 1, 0.0, 0.0]])
		"sow": var k: String = game.data.item(Pack.text(a[1])).get("plant", game.data.item(Pack.text(a[1])).get("places", "")); var p: Vector3 = game.on_land(Pack.num(a[2]), Pack.num(a[3])); if k != "": world.put(k + (":sprout" if game.data.things[k].has("stages") else ""), p, rng.randf() * TAU, {}, {"who": who, "verb": "plant"})
		"in": var s := stack(a[2]); if s: _in(who, t, s)
		"out": if t: _out(who, t, Pack.whole(a[2]))
		"beast": game.creatures.struck(Pack.whole(a[1]), clampf(Pack.num(a[2]), 0.0, 400.0), who, Pack.num(a[3]), Pack.num(a[4]), Pack.num(a[5]), Pack.num(a[6], 1.0))
		"stagger": game.creatures.stagger(Pack.whole(a[1]))
		"open": var b: Object = game.creatures.all.get(Pack.whole(a[1], -1)); if b: b.open = float(game.data.arms.get("fight", {}).get("miss_open", 1.0))
		"bag": if Pack.list(a[1]): world.put("dropped_bag", game.on_land(Pack.num(a[2]), Pack.num(a[3])), 0.0, {"bag": a[1]}, {"who": who, "verb": "drop"})
		"fell": _fell(who, Pack.text(a[1]), game.on_land(Pack.num(a[2]), Pack.num(a[3])))
		"lost": var q: Vector3 = hiding(Pack.text(a[1]), Pack.num(a[3]), Pack.num(a[4])); world.put("dropped_bag", q, 0.0, {"bag": a[2], "to": Pack.text(a[1])}, {"who": who, "verb": "drop"})
		"pack": if stack(a[1]): world.put("pack_down", game.on_land(Pack.num(a[3]), Pack.num(a[4])), rng.randf() * TAU, {"k": a[1], "bag": a[2]}, {"who": who, "verb": "drop"})
		"fact": var k := Pack.text(a[1], 40); if k.begins_with("f:") or k.begins_with("e:") or k.begins_with("owes:"): world.tell(k, a[2])
		"me": world.tell("p:" + Pack.text(a[1], 24), a[2])
		"heal", "wake", "give": var to := Pack.text(a[1]); if game.players.has(to): say(to, {"heal": "healed", "wake": "wake", "give": "got"}[verb], [Pack.num(a[2]), who] if verb == "heal" else ([pl.p.x, pl.p.z, 50.0, 40.0, 50.0] if Pack.whole(a[2]) else [pl.p.x, pl.p.z, 15.0, 10.0, 10.0]) if verb == "wake" else [[a[2]], pl.p.x, pl.p.z, who])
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
## Nobody lifted him: the first outcome of data/defeat.json that fits. Rows that need something not built yet are passed over; "resold" fits always.
func _fell(who: String, by: String, p: Vector3) -> void:
	var day: int = game.time.day(world.clock); var part: String = game.time.part(world.clock); var land: String = game.country.land_at(p.x, p.z); var others: bool = game.players.keys().any(func(k: String) -> bool: return k != who and not game.players[k].dead)
	for o: Dictionary in game.data.defeat.get("outcomes", []):
		if o.has("in") or day < int(o.get("from_day", 1)) or o.get("once", false) and world.fact("once:" + o.id) != null: continue
		if not (o.by.has("any") or o.by.has(by) or o.get("or_land", []).has(land)) or o.get("not_by", []).has(by) or o.has("hours") and not o.hours.has(part) or o.has("land") and not o.land.has(land): continue
		if o.has("needs") and (not game.country.places.has("eaves") or world.fact("owes:" + game.players[who].get("token", "")) != null): continue
		var at: Variant = _where(o.where, p); if at == null: continue
		if _last.get(who, "") == o.id and o.id not in ["sorted", "tucked_in", "resold"]: continue
		_last[who] = o.id
		if o.get("once", false): world.tell("once:" + o.id, day)
		var until: String = str(o.get("until", "+30")); var before: float = world.clock
		if not others and (until == "dawn" or part in ["dusk", "night"]) and part != "dawn": world.clock = game.time.at(day + 1, "dawn")      # nobody wakes alone in the dark
		elif not others and until.begins_with("+"): world.clock += float(until.trim_prefix("+"))
		if o.id == "resold": var bag: Object = world.at(p, 3.0, "pack_down"); if bag: var q := hiding("sevens", p.x, p.z); world.put("pack_down", q, 0.0, bag.d.duplicate(true), {}); world.remove(bag)
		say(who, "fell", [o.id, at.x, at.z, maxf(0.0, world.clock - before)]); return
	say(who, "wake", [p.x, p.z, 40.0, 20.0, 20.0])
func _where(w: String, p: Vector3) -> Variant:
	if w == "cots":
		for i in range(1, 5): var c: Vector3 = game.country.places["cot%d" % i][0]; var t: Object = world.at(c, 1.0, "cot"); if t and t.kind == "cot": world.alter(t, {"kind": "cot:cracked"}, {"verb": "wake"}); return c + Vector3(0, 0, 1.0)
		return null
	if game.country.places.has(w): return game.country.places[w][0] + Vector3(1.5, 0, 1.5)
	if w.begins_with("the nearest "): var t: Object = world.at(p, 60.0, w.trim_prefix("the nearest ")); return t.p + Vector3(1.3, 0, 0) if t else null
	if w.begins_with("where you fell"): return p
	return null
func hiding(to: String, x: float, z: float) -> Vector3:          # where lost things lie until somebody is built who keeps them (folk, attendant): at the place of that name, else with the nearest thief or heap, else a walk away
	if game.country.places.has(to): return game.country.places[to][0] + Vector3(1.0, 0, 1.0)
	var p: Vector3 = game.on_land(x, z); var t: Object = world.at(p, 90.0, "clinker_heap" if to == "heap" else "filch_hoard"); if t: return t.p + Vector3(1.2, 0, 0.6)
	for k in 20: var q: Vector3 = game.on_land(x + rng.randf_range(-24, 24), z + rng.randf_range(-24, 24)); if q.distance_to(p) > 12.0 and game.country.walk_at(q.x, q.z): return q
	return p
func _stir(_p: Vector3, _verb_: String, _who: String) -> void: pass      # CREATURES: who minds the noise (clinkers, thatchers)
func burn(t: Object) -> void:
	var b: Dictionary = t.def.get("burns", {}); if b.is_empty() or t.d.has("b"): return
	var d: Dictionary = t.d.duplicate(); d.b = 1; d.end = [world.clock + float(b.secs), t.def.base + ":" + b.to if b.has("to") else ""]; world.alter(t, {"d": d}, {"verb": "burn"})
func tick(dt: float) -> void:
	_slow -= dt; var part: String = game.time.part(world.clock)
	if part != _part:
		_part = part; game.mystery.part_(game.time.day(world.clock), part)
	if _slow > 0.0: return
	_slow = 2.0
	for t: Object in world.things.values() if int(world.clock / 2.0) % 5 == 0 else []:
		if t.d.has("b"): for o: Object in world.near(t.p, float(t.def.burns.spread) * 0.6): if o != t and o.def.has("burns") and rng.randf() < float(o.def.burns.catch) * 0.5: burn(o)
		if t.def.has("light") and float(t.def.get("spread", 0.0)) > 0.0: for o: Object in world.near(t.p, float(t.def.spread) * 0.6): if o.def.has("burns") and rng.randf() < float(o.def.burns.catch) * 0.05: burn(o)
		if t.kind == "snare_set" and rng.randf() < 0.1 and world.at(t.p, 4.0, "hopkin_hole"): world.alter(t, {"kind": "snare_set:caught"}, {"verb": "caught"})
