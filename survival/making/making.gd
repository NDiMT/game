extends Node
## What hands make: recipes, the pot, the farm bed, chests, mending. The sums are in making/rules.gd; here they meet the world. The host answers in heard(); everybody makes for himself.
##   make(id) -> bool      can(id) -> "" "missing" "bench"      shown(recipe) -> bool is it in the list      lit -> [ids] that could be made now, kept fresh      young -> [ids] of them that I have never made, for the face to hold out
##   can_mend(stack) -> {} or {item: n}      mend("slot", i) / mend("worn", place) -> bool (a bench within 4 m)
##   asks it answers:  in [id, stack, place]   out [id, place, n]   ins [id, [stacks]]   plant [bed, item]   feed [bed, muck]   cook, take, pick of pot and bed stay with play/host.gd
const Rules := preload("res://making/rules.gd")
const Pack := preload("res://net/pack.gd")
var game: Node
var lit: Array = []
var young: Array = []
var _seen := -1
var _bench := false
var _had := 0
func setup(g: Node) -> void: game = g; _seen = -1; lit = []; young = []; if not game.happened.is_connected(_event): game.happened.connect(_event)
func tick(_dt: float) -> void:
	if game.state != "play" or game.me == null: return
	var P: RefCounted = game.me.pockets; if P.changed == _seen and game.me.bench == _bench and game.me.known.size() == _had: return
	_seen = P.changed; _bench = game.me.bench; _had = game.me.known.size(); lit = []; young = []
	for r: Dictionary in game.data.recipes: if shown(r) and can(r.id) == "": lit.append(r.id); if not game.me.known.has("made:" + r.id): young.append(r.id)
func _event(what: String, arg: Variant) -> void:
	if what == "made" and arg is String and game.me: for r: Dictionary in game.data.recipes: if r.makes == arg: game.me.known["made:" + r.id] = true
# ------------------------------------------------------------------ recipes
func shown(r: Dictionary) -> bool: return game.me.shown(r)
func can(id: String) -> String: var r: Dictionary = game.data.recipe(id); return Rules.can(r, game.me.pockets, r.at == "" or game.me.known.has(id) or game.me.bench_near())
func make(id: String) -> bool:
	var me: RefCounted = game.me; var r: Dictionary = game.data.recipe(id)
	if me.dead or r.is_empty() or can(id) != "": game.sound.play("no"); return false
	if r.get("builds", false): me.placing = {"kind": r.makes, "recipe": id, "p": me.p + Vector3(sin(me.yaw), 0, cos(me.yaw)) * 1.8, "turn": game.eye.yaw, "ok": false}; me.stop(); return true
	for k: String in r.needs: me.pockets.take(k, int(r.needs[k]))
	var secs := float(r.time) * float(me.skill("make_time", 1.0)); me._show("craft", secs, null); game.sound.play("craft"); var d: Dictionary = game.data.item(r.makes)
	game.later(minf(0.5, secs * 0.5), func() -> void:
		me.gain([me.pockets.fresh(r.makes, int(r.n), game.world.clock)]); game.event("made", r.makes); var w: String = d.get("slot", "")
		if w == "" or me.pockets.worn[w] != null or (w == "off" and game.data.item(me.pockets.hand()).get("two", false)): return
		for i in me.pockets.slots.size():                          # what belongs on a free place of the body goes there at once
			if me.pockets.slots[i] and me.pockets.slots[i][0] == r.makes: me.pockets.put_on(i); for q: Array in me.pockets.fit(): me._lay(q)
			if me.pockets.worn[w] != null: break)
	return true
# ------------------------------------------------------------------ mending
func can_mend(s: Variant) -> Dictionary: return Rules.mend(s, game.data) if game.me.bench_near() else {}
func mend(where: String, i: Variant) -> bool:
	var me: RefCounted = game.me; var P: RefCounted = me.pockets; var s: Variant = P.worn.get(i) if where == "worn" else P.slots[i]; var c := can_mend(s)
	if me.dead or c.is_empty() or not P.has(c): game.sound.play("no"); return false
	for k: String in c: P.take(k, int(c[k]))
	var q := Rules.mended(s, game.data); if where == "worn": P.worn[i] = q
	else: P.slots[i] = q
	P.changed += 1; me._show("craft", 1.0, null); game.sound.play("craft"); game.event("mended", s[0]); return true
# ------------------------------------------------------------------ the host's hands
func heard(who: String, a: Array) -> bool:
	if a.size() < 3 or not a[1] is int or not a[0] in ["in", "out", "ins", "plant"]: return false
	var t: Object = game.world.get_(Pack.whole(a[1], -1)); var h: RefCounted = game.host; if not game.players.has(who): return true
	var near: bool = t != null and t.p.distance_to(game.players[who].p) < 5.5
	match a[0]:
		"in", "ins":
			var l := []; for x: Variant in (Pack.list(a[2]) if a[0] == "ins" else [a[2]]): var s: Array = h.stack(x); if s: l.append(s)
			if not near: h.back(who, l); return true
			if t.def.get("base", "") == "pot": for s: Array in l: _cook(who, t, s)
			elif t.def.has("holds") or t.d.has("bag"): _store(who, t, l, Pack.whole(a[3], -1) if a.size() > 3 else -1)
			elif t.def.get("base", "") == "farm_bed": for s: Array in l: _bed(who, t, s)
			else: h.back(who, l)
			return true
		"out":
			if not near: return true
			var i := Pack.whole(a[2]); var n := clampi(Pack.whole(a[3], 999) if a.size() > 3 else 999, 1, 999)
			if t.def.get("base", "") == "pot":
				if t.kind != "pot": return true
				var l: Array = t.d.get("in", []).duplicate(); var r: Array = t.d.get("r", []).duplicate(); while r.size() < l.size(): r.append(game.world.clock + 300.0)
				if i >= 0 and i < l.size(): h.back(who, [[game.data.kind(l[i]), 1, 0.0, r[i]]]); l.remove_at(i); r.remove_at(i); game.world.alter(t, {"d": {"in": l, "r": r}}, {"who": who, "verb": "out"})
				return true
			if not t.d.has("bag"): return true
			var o := Rules.take(t.d.bag, i, n, game.world.clock, _slow(t)); if o[1] == null: return true
			h.back(who, [[game.data.kind(o[1][0]), o[1][1], o[1][2], o[1][3]]]); var d: Dictionary = t.d.duplicate(); d.bag = o[0]
			if t.kind == "dropped_bag" and o[0].is_empty(): game.world.remove(t, {"who": who, "verb": "take"})
			else: game.world.alter(t, {"d": d}, {"who": who, "verb": "out"})
			return true
		"plant":
			if t == null or t.def.get("base", "") != "farm_bed" or not near: return false
			_bed(who, t, [Pack.text(a[2]), 1, 0.0, 0.0]); return true
	return false
func _slow(t: Object) -> float: return Rules.SLOW if t.def.get("base", "") == "chest" else 1.0
func holds(t: Object) -> int:                                  # how many places: a chest its number, a pack as many as it has on a back
	var n: Variant = t.def.get("holds", 0); if n is float or n is int: return int(n)
	var k: Variant = t.d.get("k"); return int(game.data.item(game.data.kind(k[0]) if k is Array and k.size() > 0 else "pack").get("more_slots", 12))
func _store(who: String, t: Object, l: Array, place: int) -> void:
	var b: Array = t.d.get("bag", []); var rest := []
	for s: Array in l:
		if t.kind == "pack_down" and game.data.item(s[0]).get("slot", "") == "pack": rest.append(s); continue      # no pack in a pack
		var o := Rules.put(b, maxi(holds(t), b.size()), [game.data.no(s[0]), s[1], s[2], s[3]], game.pockets_rule.most(s[0]), game.world.clock, _slow(t), place); b = o[0]; if o[1]: rest.append([s[0], o[1][1], s[2], s[3]])
	var d: Dictionary = t.d.duplicate(); d.bag = b; game.world.alter(t, {"d": d}, {"who": who, "verb": "in"}); if rest: game.host.back(who, rest)
func _cook(who: String, t: Object, s: Array) -> void:
	var l: Array = t.d.get("in", []).duplicate(); var r: Array = t.d.get("r", []).duplicate(); while r.size() < l.size(): r.append(game.world.clock + 300.0)
	if t.kind != "pot" or l.size() >= 3 or not game.data.item(s[0]).has("pot"): game.host.back(who, [s]); return
	l.append(game.data.no(s[0])); r.append(s[3]); if s[1] > 1: game.host.back(who, [[s[0], s[1] - 1, s[2], s[3]]])
	if l.size() < 3: game.world.alter(t, {"d": {"in": l, "r": r}}, {"who": who, "verb": "in"}); return
	var dish := Rules.cook(l.map(func(n: int) -> String: return game.data.kind(n)), game.data); game.world.alter(t, {"kind": "pot:cooking", "d": {"dish": dish, "end": [game.world.clock + float(game.data.item(dish).get("time", 20)), "pot:ready"]}}, {"who": who, "verb": "cook"})
func _bed(who: String, t: Object, s: Array) -> void:
	var i: String = s[0]; var rest := [s[0], s[1] - 1, s[2], s[3]]
	if game.data.item(i).get("feeds_bed", false) and int(t.d.get("muck", 0)) < int(t.def.muck.uses): var d: Dictionary = t.d.duplicate(); d.muck = int(t.def.muck.uses); game.world.alter(t, {"d": d}, {"who": who, "verb": "feed"})
	elif t.kind == "farm_bed" and Rules.grow(i, 1, t.def) > 0.0: game.world.alter(t, {"kind": "farm_bed:growing", "d": {"g": i, "muck": t.d.get("muck", 0), "end": [game.world.clock + Rules.grow(i, int(t.d.get("muck", 0)), t.def), "farm_bed:ripe"]}}, {"who": who, "verb": "plant"})
	else: rest = s
	if rest[1] > 0: game.host.back(who, [rest])
