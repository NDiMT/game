extends RefCounted
## Falling and what comes of it (data/defeat.json). Two halves: what happens to ME (me.defeat), and what the HOST decides (host.defeat).
##   me:     fall(by)  lying(dt)  outcome(o, x, z, gone)   held  {} or {"by": "heap" | "herd", "left": n}: I am stuck and the big button works me loose
##   host:   fell(who, by, p)   lifted(who)   chooses the first row that fits, moves the clock when nobody else is up, prepares the place (sleepers in the Larder, a heap one stage higher, a cracked Cot, a fire on the height)
## Order: 1 somebody lifts me (bare hands 5 s, longer each time that day; salts 3 s)   2 alone: salts in my own pocket, once   3 an outcome, a few seconds of dark with one sentence.
const Pack := preload("res://net/pack.gd")
var game: Node
var me: RefCounted
var host: RefCounted
var held := {}
var _hold := 0.0
var _blown := -99.0
func setup(g: Node, m: RefCounted, h: RefCounted) -> void: game = g; me = m; host = h; held = {}
func D() -> Dictionary: return game.data.defeat

# ------------------------------------------------------------------ me
func alone() -> bool: return not game.players.keys().any(func(k: String) -> bool: return k != game.link.me and not game.players[k].dead)
## Last One Off: once a day one does not fall yet
func stands() -> bool:
	if not me.has("last_off"): return false
	var day: int = game.time.day(game.world.clock); if int(me.counts.get("last_off_day", 0)) == day: return false
	me.counts.last_off_day = day; me.lasts.last_off = float(me.skill("stands", 6)); me.meters.health = 1.0; me.snd("last_off|shout", me.p); game.eye.shake = 1.0; me.fx.ring(me.p, 2.4, "catch", 0.5, 0.2); game.event("last_off"); return true
func fall(by: String) -> void:
	me.dead = true; me.meters.health = 0.0; me.lies = false; me.placing = {}; me.stop(); me.use_stop(); held = {}; game.sound.play("die"); var d: Dictionary = D().get("down", {}); var a := alone(); _hold = 0.0; me.fx.mark(null)
	me.down = {"t": float(d.get("alone", {}).get("secs", 4)) if a else float(d.get("friends", {}).get("secs", 60)), "by": by, "p": me.p, "salts": a and me.pockets.count("salts") > 0}; me.remark("down")
func lying(dt: float) -> void:
	var down: Dictionary = me.down; if down.is_empty(): return
	if me.p.distance_to(down.p) > 20.0: me.p = down.p + (me.p - down.p).limit_length(20.0); me.p.y = game.country.height_at(me.p.x, me.p.z)
	down.t -= dt; if alone() and down.t > 4.0: down.t = 4.0        # the friend who could have lifted me has gone
	if down.salts and down.t < 2.0:
		me.pockets.take("salts", 1); me.fx.ring(me.p, 3.0, "push", 0.4, 0.2)
		for b: Object in game.creatures.near(me.p, 3.0): var d: Vector3 = (b.p - me.p).normalized(); game.ask(["beast", b.id, 0.0, d.x, d.z, 99.0, 1.0, "fists", "", me.p.x, me.p.z, 3.0, ""])
		me.up(30.0, me.meters.hunger, me.meters.mind); return
	if not game.input.held("act"): down.free = true; _hold = 0.0   # a thumb still on the button from before does not count
	elif down.has("free") and game.players.size() > 1:
		_hold += dt; if _hold > 1.0: down.t = 0.0                  # let go: one second
	me.target = _absent(); if me.target and game.input.pressed("act"): _haunt(me.target)
	if down.t <= 0.0: game.ask(["fell", down.by, down.p.x, down.p.z, me.pockets.on("pack") != ""]); me.down = {}; me.target = {}
func _absent() -> Dictionary:                                    # what pale hands can still do: blow on a fire, knock
	if game.players.size() < 2: return {}
	for t: Object in game.world.near(me.p, 2.6):
		if t.def.has("light") and game.world.fuel(t) > 0.0 and game.world.clock - _blown > 20.0: return {"t": t, "verb": "blow", "word": "Blow", "icon": t.def.get("base", t.kind)}
	for t: Object in game.world.near(me.p, 2.0): if float(t.def.solid) > 0.0: return {"t": t, "verb": "rap", "word": "Knock", "icon": t.def.get("base", t.kind)}
	return {}
func _haunt(e: Dictionary) -> void:
	if e.verb == "blow": _blown = game.world.clock; game.ask(["blow", e.t.id]); game.sound.play("fire", e.t.p); me.fx.dust(e.t.p + Vector3.UP * 0.4, 4)
	else: game.link.tell("m", ["knock", e.t.p.x, e.t.p.z, 0]); game.country.shake(e.t, 0.3, 0.1, 0.4)
## What an outcome does to me; the host has chosen it and says where I lie -> what goes to where "lost.to" says
func outcome(o: Dictionary, x: float, z: float, gone := 0.0) -> void:
	if not me.dead: return                                      # somebody has lifted me meanwhile
	var P: RefCounted = me.pockets; var data: RefCounted = game.data; var w: Dictionary = o.wake; me.p = game.on_land(x, z); me.creases = mini(3, me.creases + 1); var l := []
	var ours := func(f: Callable, most_ := 999) -> void:
		for i in P.slots.size():
			if P.slots[i] and most_ > 0 and f.call(P.slots[i][0]): var s: Variant = P.cut(i, most_); most_ -= int(s[1]); l.append(s)
	match str(o.id):
		"sorted":
			for s: String in ["hand", "off"]: if P.worn[s]: l.append(P.take_off(s))
		"tucked_in":                                            # one thing that shines: in the hand, on the belt or in a pocket; else half the brass
			for k: String in ["hand_lamp", "lens", "axe", "boarding_axe", "knife", "fish_knife", "hatpin", "spear"]:
				if l: break
				for s: String in ["hand", "off"]: if l.is_empty() and P.on(s) == k: l.append(P.take_off(s))
				ours.call(func(q: String) -> bool: return q == k, 1 if l.is_empty() else 0)
			if l.is_empty() and me.tags() > 1: l.append_array(P.take("tag", me.tags() / 2))
			_sort_pockets()
		"larder": ours.call(func(k: String) -> bool: return data.item(k).has("dish") or k.begins_with("roast_") or k in ["meat", "scrap"])
		"ringed": ours.call(func(q: String) -> bool: return q in ["berries", "petals", "root"])
		"built_in":
			ours.call(func(q: String) -> bool: return q == "stone", 6); var n := l.size(); ours.call(func(q: String) -> bool: return data.item(q).get("kind", "") == "tool", 1)
			if l.size() == n and P.worn.hand and data.item(P.on("hand")).get("kind", "") == "tool": l.append(P.take_off("hand"))
		"resold": if P.size() == P.own() and not me.counts.get("pack_lost", false): for i in range(0, P.slots.size(), 2): if P.slots[i]: l.append(P.cut(i))
	me.counts.erase("pack_lost")
	var to: String = str(o.lost.get("to", "")) if o.get("lost") is Dictionary else ""; if l and to not in ["", "eaten"]: game.ask(["lost", to, l.map(P._w), me.p.x, me.p.z])
	var hunger: float = me.meters.hunger + float(w.hunger) if float(w.hunger) < 0.0 else maxf(me.meters.hunger, float(w.hunger)); var mind: float = me.meters.mind + float(w.mind)
	me.up(float(w.health), hunger, maxf(mind, float(D().get("time", {}).get("mind_at_least", 25))))
	me.meters.hunger = maxf(me.meters.hunger - 0.2 * gone, minf(me.meters.hunger, 10.0))      # the time that was jumped has been lived
	match str(o.id):                                            # what it leaves
		"sorted": if not me.counts.has("numbered"): me.counts.numbered = 1; me.gain([P.fresh("tag", 1, game.world.clock)])
		"built_in": held = {"by": "heap", "left": int(o.get("held", {}).get("strikes", 6))}; if not me.counts.has("slate_once"): me.counts.slate_once = 1; me.gain([P.fresh("slate_cap", 1, game.world.clock)])
		"ringed": me.gain([P.fresh("thatch", 2, game.world.clock)]); game.event("stood_in_ring")
		"spoon_fed": game.ask(["fact", "owes:" + game.keep.token(), [str(o.owes.to), int(o.owes.tags), game.time.day(game.world.clock)]])
		"late_blanket": for s: Variant in P.slots: if s and float(s[2]) > 0.0: s[2] = maxf(s[2], P.fresh(s[0], 1, 0.0)[2] * 0.6)
	P.changed += 1; game.event("outcome", o.id)
func _sort_pockets() -> void:                                    # by size: it is a very careful hand
	var P: RefCounted = me.pockets; var l: Array = P.slots.slice(0, P.own()).filter(func(s: Variant) -> bool: return s != null); l.sort_custom(func(a: Array, b: Array) -> bool: return game.data.load_of(a[0]) > game.data.load_of(b[0]))
	for i in P.own(): P.slots[i] = l[i] if i < l.size() else null
## Stuck up to the neck: each push of the big button loosens it
func stuck() -> bool: return not held.is_empty()
func push() -> void:
	if held.is_empty(): return
	held.left -= 1; me.show_act("push|heavy|hit", 0.4, null); game.sound.play("mine", me.p); game.eye.shake = maxf(game.eye.shake, 0.45); me.fx.dust(me.p, 4); me.fx.burst(me.p + Vector3.UP * 0.5, Vector3.UP, "stone", 5)
	if held.left <= 0: held = {}; game.sound.play("break", me.p); me.fx.ring(me.p, 1.6, "push", 0.4, 0.2); game.country.pop(me.p + Vector3.UP * 0.4, 8, "8c84a4"); game.event("loose")

# ------------------------------------------------------------------ the host
var _last := {}                                                 # who fell -> the outcome he had last
## Nobody lifted him: the first outcome that fits; "resold" fits always
func fell(who: String, by: String, p: Vector3) -> void:
	var w: RefCounted = game.world; var day: int = game.time.day(w.clock); var part: String = game.time.part(w.clock); var land: String = game.country.land_at(p.x, p.z); var others: bool = game.players.keys().any(func(k: String) -> bool: return k != who and not game.players[k].dead); var under: bool = game.has_method("under") and game.under(p); var token: String = game.players[who].get("token", "")
	var last: String = str(w.fact("fell:" + token, _last.get(who, "")))
	for o: Dictionary in D().get("outcomes", []):
		if (o.get("in", "") == "ruin") != under: continue
		if day < int(o.get("from_day", 1)) or o.get("once", false) and w.fact("once:" + o.id) != null: continue
		if not (o.by.has("any") or o.by.has(by) or o.get("or_land", []).has(land)) or o.get("not_by", []).has(by) or o.has("hours") and not o.hours.has(part) or o.has("land") and not o.land.has(land): continue
		if o.has("needs") and (not game.country.places.has("eaves") or w.fact("owes:" + token) != null): continue
		if last == o.id and o.id not in ["sorted", "tucked_in", "resold"]: continue      # never the same twice running
		var at: Variant = place(str(o.where), p); if at == null: continue
		_last[who] = o.id; w.tell("fell:" + token, o.id)
		if o.get("once", false): w.tell("once:" + o.id, day)
		var until: String = str(o.get("until", "+30")); var before: float = w.clock
		if not others and (until == "dawn" or part in ["dusk", "night"]) and part != "dawn": w.clock = game.time.at(day + 1, "dawn")      # nobody wakes alone in the dark
		elif not others and until.begins_with("+"): w.clock += float(until.trim_prefix("+"))
		var wait: float = minf(float(o.wait.coop if game.players.size() > 1 else o.wait.alone), 15.0 if game.players.size() > 1 else 5.0)
		if o.id == "larder": game.later(maxf(0.8, wait - 1.0) + 0.3, _prepare.bind(str(o.id), who, p, at))      # beasts nobody is near to are put away: they come when he is there
		else: _prepare(str(o.id), who, p, at)
		host.say(who, "fell", [o.id, at.x, at.z, maxf(0.0, w.clock - before)]); return
	host.say(who, "wake", [p.x, p.z, 40.0, 20.0, 25.0])
func _prepare(id: String, _who: String, p: Vector3, at: Vector3) -> void:
	var w: RefCounted = game.world
	match id:
		"resold":                                               # his pack goes to the Sevens, or to the thief before they are awake
			var bag: Object = w.at(p, 4.0, "pack_down")
			if bag: w.put("pack_down", hiding("sevens", p.x, p.z), 0.0, bag.d.duplicate(true), {}); w.remove(bag)
		"larder":                                               # two of them lie here, full
			if game.creatures.has_method("sleepers"): game.creatures.sleepers("skulk", at, 2, 3.0)
			else:
				for i in 2: var b: Object = game.creatures.spawn("skulk", at + Vector3(cos(i * 2.6 + 0.6), 0, sin(i * 2.6 + 0.6)) * 3.4); b.set("sleep", 90.0); game.creatures.stagger(b.id, 90.0)
		"built_in":
			var h: Object = w.at(p, 60.0, "clinker_heap"); if h: var s: String = h.kind.get_slice(":", 1); if s in ["one", "two"]: w.alter(h, {"kind": "clinker_heap:" + {"one": "two", "two": "three"}[s]}, {"verb": "grow"})
		"late_blanket":
			if w.at(at, 2.5, "campfire") == null: w.put("campfire", host.spare(at + Vector3(1.4, 0, 0.6)), 0.0, {"f": 130.0}, {})
			var bag2: Object = w.at(p, 4.0, "pack_down"); if bag2: w.put("pack_down", at + Vector3(-0.9, 0, 0.3), 0.0, bag2.d.duplicate(true), {}); w.remove(bag2)
		"ringed": if game.creatures.has_method("gather"): game.creatures.gather("thatcher", at, 4.5)
func place(w: String, p: Vector3) -> Variant:
	var P: Dictionary = game.country.places
	if w == "cots":
		for i in range(1, 5): var c: Vector3 = P["cot%d" % i][0]; var t: Object = game.world.at(c, 1.0, "cot"); if t and t.kind == "cot": game.world.alter(t, {"kind": "cot:cracked"}, {"verb": "wake"}); return c + Vector3(0, 0, 1.0)
		return P["cot1"][0] + Vector3(0, 0, 1.6)                 # all four used up: the bare stone
	if P.has(w): return host.spare(P[w][0] + Vector3(1.5, 0, 1.5))
	if w.begins_with("the nearest "): var t: Object = game.world.at(p, 60.0, w.trim_prefix("the nearest ")); return host.spare(t.p + Vector3(1.5, 0, 0)) if t else null
	if w.begins_with("the middle of the herd"):
		var l: Array = game.creatures.near(p, 60.0).filter(func(b: Object) -> bool: return b.kind == "thatcher"); if l.is_empty(): return p
		var m := Vector3.ZERO; for b: Object in l: m += b.p / l.size()
		return host.spare(m)
	if w.begins_with("foot of the stairs"): var t: Object = game.world.at(Vector3.ZERO, 150.0, "stair"); return host.spare(t.p + Vector3(0, 0, 2.2)) if t else host.spare(P.start[0])
	if w.begins_with("where you fell"): return p
	return null
func hiding(to: String, x: float, z: float) -> Vector3:          # where lost things lie until somebody takes them in (folk, attendant): at the place of that name, else with the nearest thief or heap, else a walk away
	var P: Dictionary = game.country.places; if P.has(to): return host.spare(P[to][0] + Vector3(1.0, 0, 1.0))
	if to == "shelf" and game.get("ruin") and game.data.ruin.has("rooms"): return _shelf(x, z)
	if to == "sevens" and P.has("eaves") and game.time.day(game.world.clock) >= 2: return host.spare(P.eaves[0] + Vector3(2.0, 0, 2.0))
	var p: Vector3 = game.on_land(x, z); var t: Object = game.world.at(p, 90.0, "clinker_heap" if to == "heap" else "filch_hoard"); if t: return host.spare(t.p + Vector3(1.4, 0, 0.8))
	for k in 20: var q: Vector3 = game.on_land(x + host.rng.randf_range(-24, 24), z + host.rng.randf_range(-24, 24)); if q.distance_to(p) > 12.0 and game.country.walk_at(q.x, q.z): return q
	return p
func _shelf(x: float, z: float) -> Vector3:                      # the Attendant's shelf, if it stands; else by the stairs
	for t: Object in game.world.things.values(): if t.def.get("base", t.kind) == "shelf" and not t.gone: return t.p + Vector3(0, 0, 1.2)
	var s: Object = game.world.at(Vector3.ZERO, 150.0, "stair"); return host.spare(s.p + Vector3(1.2, 0, 2.0)) if s else game.on_land(x, z)
func lifted(who: String) -> int:                                 # how often today somebody lifted him already -> counts one more
	var k: String = "lift:" + str(game.players[who].get("token", who)); var day: int = game.time.day(game.world.clock); var q: Variant = game.world.fact(k); var n: int = int(q[1]) if q is Array and q.size() == 2 and int(q[0]) == day else 0; game.world.tell(k, [day, n + 1]); return n
func lifts(who: String) -> int: var q: Variant = game.world.fact("lift:" + str(game.players[who].get("token", who))); return int(q[1]) if q is Array and q.size() == 2 and int(q[0]) == game.time.day(game.world.clock) else 0
