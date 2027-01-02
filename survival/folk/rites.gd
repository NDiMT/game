extends RefCounted
## Three things in a ring, in a place that listens, and it costs (data/rites.json). The ring is a thing of the world (ring_laid, d.in = what lies in it); play/me.gd places it and kneels, this here answers.
##   host:   heard(who, ask): in [ring, stack]  out [ring, slot]  rite [ring, waits := false] somebody has knelt long enough  word [x, z, within]      think(dt) roots hold what steps in
##   everybody:  seen("rite", [name, x, z, leader, those who knelt, extra])  tick(dt) what one sees of it   lights() who carries a borrowed fire     page() lay(slot, pocket) kneel() for the page     word_of(ring) the word it would answer, for who has done it before
##   facts:  rites = [[name, x, z, until, n], ...] what still goes on (roots)     lent = {token: until} who shines
const M := preload("res://core/mesh.gd")
const HUE := {"borrowed_light": "ffb050", "deep_roots": "8a5a48", "old_tide": "7fd0e0", "misfire": "b9b0c8"}
var game: Node
var pic: Node
var _roots: MultiMeshInstance3D
var _tide: MultiMeshInstance3D
var _glow: MultiMeshInstance3D
var _waves: Array = []                                          # [place, seconds]
var _bits: Array = []                                           # fire on its way into a chest: [from, to: Callable, t, secs, turn]
var _grown := {}                                                # root field -> seconds since it came up here
var _held := {}                                                 # host: field:beast -> [times, when]
var _me_held := {}
var _push := Vector3.ZERO
var _push_t := 0.0
var _slow := 0.0
func R() -> Dictionary: return game.data.rites
func setup(g: Node, p: Node) -> void:
	game = g; pic = p; _waves.clear(); _bits.clear(); _grown.clear(); _held.clear(); _me_held.clear(); _push_t = 0.0
	if pic == null or _roots: return
	if not pic.mats.has("tide"): var m := ShaderMaterial.new(); m.shader = load("res://folk/tide.gdshader"); pic.mats["tide"] = m
	_roots = pic.put(M.get_("folk/mesh/root_arm"), PackedFloat32Array(), "thing", true, M.get_("folk/mesh/root_arm", 1)); _tide = pic.put(wave_mesh(), PackedFloat32Array(), "tide"); _glow = pic.put(pic.quad(), PackedFloat32Array(), "spark")
func warm(p: Node) -> Array:
	if p == null: return []
	if not p.mats.has("tide"): var m := ShaderMaterial.new(); m.shader = load("res://folk/tide.gdshader"); p.mats["tide"] = m
	return [p.put(wave_mesh(), M.one(Transform3D(Basis.from_scale(Vector3.ONE * 0.1)), Color.WHITE, Color(0.5, 0, 0, 0)), "tide")]
static var _wave: ArrayMesh
static func wave_mesh() -> ArrayMesh:                            # a flat round net, closer where the crest runs; x = across 0..1, z = round 0..1 (the shader bends it)
	if _wave: return _wave
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var n := 72; var k := 15
	for i in k: for j in n + 1: v.append(Vector3(float(i) / (k - 1), 0.0, float(j) / n))
	for i in k - 1: for j in n: var a := i * (n + 1) + j; ix.append_array([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1])
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = v; r[Mesh.ARRAY_INDEX] = ix; _wave = ArrayMesh.new(); _wave.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); return _wave

# ------------------------------------------------------------------ what a place is and what three things in it do
func fire_near(p: Vector3, r: float) -> Object:
	var best: Object = null; for t: Object in game.world.lights(): if t.p.distance_to(p) < r and game.world.fuel(t) > 0.0 and (best == null or t.p.distance_to(p) < best.p.distance_to(p)): best = t
	return best
func tree_near(p: Vector3) -> Object:
	for t: Object in game.world.near(p, 3.6): if t.def.get("falls", false) and t.p.distance_to(p) - float(t.def.solid) * t.size < float(R().rites.deep_roots.within): return t
	return game.world.at(p, 3.5, "coat_rail")
func place_of(p: Vector3) -> Array:                             # every name this place answers to
	var o := []; if fire_near(p, 4.0): o.append("fire")
	if tree_near(p): o.append("tree")
	if fire_near(p, 8.0) == null: o.append("open")
	return o
func match_(three: Array, p: Vector3) -> String:                # the rite, or "" = a misfire
	var s := three.duplicate(); s.sort(); var places := place_of(p)
	for k: String in R().rites: var q: Array = R().rites[k].things.duplicate(); q.sort(); if q == s and places.has(R().rites[k].place): return k
	return ""
func misfire(three: Array, p: Vector3) -> int: var s := three.duplicate(); s.sort(); return absi(hash([s, place_of(p)])) % R().misfires.size()
func three_of(t: Object) -> Array: return t.d.get("in", []).map(func(n: Variant) -> String: return game.data.kind(int(n)))
func word_of(t: Object) -> String:
	if t == null or t.gone or t.d.get("in", []).size() < 3: return ""
	var k := match_(three_of(t), t.p); return str(R().rites[k].word) if k != "" and game.me.counts.has("rite:" + k) else ""

# ------------------------------------------------------------------ for the page
func near_ring() -> Object: return game.world.at(game.me.p, 3.2, "ring_laid")
func page() -> Dictionary:
	var t := near_ring(); if t == null: return {}
	var l := three_of(t); while l.size() < 3: l.append(null)
	var d: Dictionary = game.me.doing; return {"id": t.id, "in": l, "word": word_of(t), "secs": clampf(float(d.get("on", 0.0)) / maxf(0.1, float(d.get("secs", 1.0))), 0.0, 1.0) if d.get("verb", "") == "kneel" else 0.0}
func start(_p: Vector3) -> void: if game.me.has_method("lay_ring"): game.me.lay_ring()
func lay(slot: int, pocket: int) -> bool:
	var t := near_ring(); if t == null: return false
	if slot < t.d.get("in", []).size(): game.ask(["out", t.id, slot]); return true
	if pocket < 0 or t.d.get("in", []).size() >= 3: return false
	var s: Variant = game.me.pockets.cut(pocket, 1); if s == null: return false
	game.ask(["in", t.id, game.me.pockets._w(s)]); game.sound.play("drop", t.p); return true
func kneel() -> void:
	var t := near_ring(); if t == null or t.d.get("in", []).size() < 3: game.sound.play("no"); return
	game.me.begin({"t": t, "verb": "kneel", "word": "Kneel", "icon": "ring_laid", "v": {"time": kneel_secs(), "strikes": 0}}, true)
func kneel_secs() -> float:
	var n := 0; for k: String in game.players: if k != game.link.me and game.players[k].p.distance_to(game.me.p) < 2.6 and not game.players[k].dead and int(game.players[k].get("flags", 0)) & 256: n += 1
	return float(R().get("kneel", 6)) * pow(0.5, n)

# ------------------------------------------------------------------ the host
func heard(who: String, a: Array) -> bool:
	if a.is_empty() or not a[0] is String or a[0] not in ["in", "out", "rite", "word", "kneel"]: return false
	var w: RefCounted = game.world
	if a[0] == "word": _word(who, float(a[3]) if a.size() > 3 and (a[3] is float or a[3] is int) else 20.0); return true
	var t: Object = w.get_(int(a[1])) if a.size() > 1 and a[1] is int else null; if t == null or t.kind != "ring_laid": return a[0] in ["rite", "kneel"]
	match a[0]:
		"in":
			var s: Array = game.host.stack(a[2] if a.size() > 2 else null); if s.is_empty(): return true
			var l: Array = t.d.get("in", []).duplicate(); if l.size() >= 3: game.host.back(who, [s]); return true
			l.append(game.data.no(s[0])); if s[1] > 1: game.host.back(who, [[s[0], s[1] - 1, s[2], s[3]]])
			w.alter(t, {"d": {"in": l}}, {"who": who, "verb": "in"})
		"out":
			var l: Array = t.d.get("in", []).duplicate(); var i := int(a[2]) if a.size() > 2 and a[2] is int else -1; if i < 0 or i >= l.size(): return true
			var k: String = game.data.kind(l[i]); var f: Array = game.pockets_rule.fresh(k, 1, w.clock); game.host.back(who, [[k, 1, f[2], f[3]]]); l.remove_at(i); w.alter(t, {"d": {"in": l}}, {"who": who, "verb": "lay"})
		"rite":
			if t.d.get("in", []).size() < 3 or game.players[who].p.distance_to(t.p) > 4.0: return true
			if a.size() > 2 and a[2] == true or _has_word(who):
				var mine: Array = w.near(t.p, 120.0, func(o: Object) -> bool: return o.kind == "ring_laid" and o != t and float(o.d.get("w", 0.0)) > w.clock and o.d.get("by", "") == game.players[who].token); mine.sort_custom(func(x: Object, y: Object) -> bool: return x.d.w < y.d.w); var most: int = int(game.data.skills.skills.say_word.does.rings)
				while mine.size() >= most: var o: Object = mine.pop_front(); w.alter(o, {"d": {"in": o.d.in}})
				w.alter(t, {"d": {"in": t.d.in, "w": w.clock + float(game.data.skills.skills.say_word.does.waits), "by": game.players[who].token, "k": _knelt(who, t.p)}}, {"who": who, "verb": "wait"}); game.link.tell("m", ["rite", "waits", t.p.x, t.p.z, who, [], 0]); return true
			fire(t, who, _knelt(who, t.p))
	return true
func _has_word(who: String) -> bool:
	if who == game.link.me: return game.me.skills.has("say_word")
	var r: Variant = game.world.fact("p:" + str(game.players[who].token)); return r is Array and r.size() > 9 and r[9] is Array and r[9].size() > 0 and r[9][0] is Array and r[9][0].has("say_word")
func _knelt(who: String, p: Vector3) -> Array:
	var o := [who]; for k: String in game.players: if k != who and not game.players[k].dead and game.players[k].p.distance_to(p) < 2.8: o.append(k)
	return o
func _word(who: String, within: float) -> void:
	var w: RefCounted = game.world; var p: Vector3 = game.players[who].p
	for t: Object in w.near(p, within, func(o: Object) -> bool: return o.kind == "ring_laid" and float(o.d.get("w", 0.0)) > w.clock and o.d.get("by", "") == game.players[who].token): fire(t, who, t.d.get("k", [who]))
func fire(t: Object, who: String, knelt: Array) -> void:
	var w: RefCounted = game.world; var three := three_of(t); var p: Vector3 = t.p; var k := match_(three, p); var extra: Variant = 0
	w.alter(t, {"d": {}}, {"who": who, "verb": "rite"})
	match k:
		"borrowed_light":
			var f := fire_near(p, 4.0); extra = [f.p.x, f.p.z]; w.alter(f, {"when": w.clock, "d": {"f": maxf(4.0, w.fuel(f) - 60.0)}}, {"verb": "ebb"}); var l: Dictionary = w.fact("lent", {}).duplicate()
			for q: String in l.keys(): if float(l[q]) < w.clock: l.erase(q)
			for q: String in knelt: if game.players.has(q): l[game.players[q].token] = w.clock + float(R().rites[k].does.secs)
			w.tell("lent", l)
		"deep_roots":
			var f := tree_near(p); if f: extra = [f.p.x, f.p.z]; if f.def.base == "coat_rail": w.alter(f, {"kind": "coat_rail:burnt"}, {"verb": "burn"})
			else: w.alter(f, {"kind": f.def.base + ":burnt"}, {"verb": "burn"})
			var l := _on(); l.append([k, p.x, p.z, w.clock + float(R().rites[k].does.secs), w.serial + randi() % 1000]); w.tell("rites", l)
		"old_tide": _wash(p)
		"": extra = misfire(three, p); if int(extra) == 1: w.put("wet_fish", game.on_land(p.x + 0.3, p.z + 0.2), randf() * TAU, {"s": [1, 0.0, game.pockets_rule.fresh("wet_fish", 1, w.clock)[3]]}, {"verb": "out", "x": p.x, "z": p.z})
		_: pass
	if k == "" and int(extra) == 3: game.host.back(who, three.map(func(i: String) -> Array: var f: Array = game.pockets_rule.fresh(i, 1, w.clock); return [i, 1, f[2], f[3]]))
	game.link.tell("m", ["rite", k if k != "" else "misfire", p.x, p.z, who, knelt, extra])
func _on() -> Array: return game.world.fact("rites", []).filter(func(q: Variant) -> bool: return q is Array and q.size() == 5 and float(q[3]) > game.world.clock)
func _wash(p: Vector3) -> void:
	var d: Dictionary = R().rites.old_tide.does; var r := float(d.radius); var w: RefCounted = game.world
	if game.creatures.has_method("wash"): game.creatures.wash(p, r, float(d.push), float(d.shove), float(d.harm))
	else: for b: Object in game.creatures.near(p, r): var q: Vector3 = b.p - p; q.y = 0.0; q = q.normalized() if q.length() > 0.1 else Vector3.RIGHT; game.creatures.struck(b.id, float(d.harm), "", q.x, q.z, float(d.shove), 0.0); if b.act != "die": b.p = game.world.slide(b.p + q * float(d.push) * (1.0 - b.p.distance_to(p) / r * 0.5), 0.3)
	for t: Object in w.lights(): if t.p.distance_to(p) < r and w.fuel(t) > 0.0: w.alter(t, {"when": w.clock, "d": {"f": 0.05}}, {"verb": "out_"})
	for t: Object in w.near(p, r): if t.d.has("b"): var e: Dictionary = t.d.duplicate(); e.erase("b"); e.erase("end"); w.alter(t, {"d": e})
func think(dt: float) -> void:
	_slow -= dt; if _slow > 0.0: return
	_slow = 0.25; var c: float = game.world.clock; var d: Dictionary = R().rites.deep_roots.does
	for q: Array in game.world.fact("rites", []):
		if float(q[3]) < c: continue
		for b: Object in game.creatures.near(Vector3(q[1], game.country.height_at(q[1], q[2]), q[2]), float(d.radius)):
			var k := "%d:%d" % [q[4], b.id]; var h: Array = _held.get(k, [0, -99.0]); var secs := float(d.big_holds if float(game.data.beast(b.kind).get("size", 1.0)) > 1.6 else d.holds); if h[0] >= int(d.holds_each) or c < h[1] + secs + 1.0: continue
			_held[k] = [h[0] + 1, c]
			if game.creatures.has_method("hold"): game.creatures.hold(b.p, 0.1, secs)
			elif "held" in b: b.held = secs
			else: game.creatures.stagger(b.id, secs)

# ------------------------------------------------------------------ what everybody sees
func lights() -> Array:
	var o := []; var l: Variant = game.world.fact("lent") if game and game.world else null; if not l is Dictionary or l.is_empty(): return o
	for k: String in game.players: var q: Dictionary = game.players[k]; if float(l.get(q.token, 0.0)) > game.world.clock and not q.dead: o.append([q.p + Vector3.UP * 1.15, 5.0 * smoothstep(0.0, 8.0, float(l[q.token]) - game.world.clock)])
	return o
func seen(word: String, a: Array) -> bool:
	if word != "rite": return false
	if a.size() < 6: return true
	var k := str(a[0]); var p: Vector3 = game.on_land(float(a[1]), float(a[2])); var knelt: Array = a[4] if a[4] is Array else []; var mine: bool = knelt.has(game.link.me); var near_: bool = p.distance_to(game.me.p) < 24.0; var fx: RefCounted = game.me.get("fx"); var line := ""
	if k == "waits":
		game.sound.play("rite", p, 0.6); if fx: fx.ring(p, 1.5, "sound", 1.4, 0.12)
		if a[3] == game.link.me: game.say("It lies there and listens."); return true
		return true
	if near_: game.sound.play("rite", p); if fx: fx.ring(p, 1.6, "sound", 0.5, 0.2)
	if k == "misfire":
		var m: Dictionary = R().misfires[clampi(int(a[5]), 0, R().misfires.size() - 1)]; line = m.seen; game.country.pop(p + Vector3.UP * 0.3, 7, HUE.misfire); game.sound.play("misfire", p)
		if a[3] == game.link.me: game.me.meters.mind += float(m.does.get("mind", 0))
		if m.does.has("hat_secs"): _hats_turn(p)
	else:
		var r: Dictionary = R().rites[k]; line = r.seen; game.sound.play({"borrowed_light": "rite_light", "deep_roots": "rite_roots", "old_tide": "rite_tide"}[k], p)
		if a[3] == game.link.me: for q: String in ["mind", "hunger"]: if r.costs.has(q): game.me.meters[q] = maxf(1.0, game.me.meters[q] + float(r.costs[q]))
		if mine: game.me.counts["rite:" + k] = 1; game.event("rites", k)
		match k:
			"borrowed_light":
				var f: Vector3 = game.on_land(float(a[5][0]), float(a[5][1])) + Vector3.UP * 0.5; if mine: game.me.lasts["borrowed_light"] = float(r.does.secs)
				for w: String in knelt: if game.players.has(w): for i in 26: _bits.append([f + Vector3(randf() - 0.5, randf() * 0.5, randf() - 0.5) * 0.5, w, -i * 0.045, 0.9, randf() * TAU])
				game.country.pop(f, 8, "ffb050")
			"deep_roots": game.eye.shake = maxf(game.eye.shake, 0.8 if near_ else 0.0)
			"old_tide":
				_waves.append([p, 0.0]); var d: Vector3 = game.me.p - p; d.y = 0.0; if d.length() < float(r.does.radius) and not game.me.dead: _push = (d.normalized() if d.length() > 0.2 else Vector3(sin(game.me.yaw), 0, cos(game.me.yaw))) * float(r.does.push) * (1.0 - 0.6 * d.length() / float(r.does.radius)); _push_t = 0.55
				game.eye.shake = maxf(game.eye.shake, 1.0 if near_ else 0.0)
	if near_: game.folk.words.add("rite", func() -> Vector3: return p.lerp(game.me.p, 0.45) + Vector3.UP * 0.9, line.get_slice(". ", 0).trim_suffix(".") + ".", 24.0)      # the first sentence; the rest is for the book
	return true
func _hats_turn(p: Vector3) -> void:
	for o: RefCounted in game.folk.figs.all.values(): if o.p.distance_to(p) < 10.0: o.turn += TAU
	for k: String in game.players: var q: Dictionary = game.players[k]; if q.p.distance_to(p) < 10.0: if "spin" in q.fig: q.fig.spin = 1.0
	else: game.country.pop(q.p + Vector3.UP * 1.9, 5, "f4cda0")
func tick(dt: float) -> void:
	if _push_t > 0.0:                                           # the water has one; usually laughing
		var s := minf(dt, _push_t); _push_t -= dt; var q: Vector3 = game.world.slide(game.me.p + _push * (s / 0.55), 0.32); if game.country.walk_at(q.x, q.z): game.me.p = Vector3(q.x, game.country.height_at(q.x, q.z), q.z)
	var on: Variant = game.world.fact("rites"); var c: float = game.world.clock
	if on is Array: for q: Variant in on:
		if not q is Array or q.size() != 5 or float(q[3]) < c: continue
		if Vector2(game.me.p.x - q[1], game.me.p.z - q[2]).length() < 4.5 and not _me_held.has(q[4]) and c - (float(q[3]) - 90.0) > 1.5: _me_held[q[4]] = true; game.me.fight.stun = maxf(game.me.fight.stun, 1.0); game.country.pop(game.me.p, 5, "8a5a48")
	if pic == null: return
	_draw_roots(dt, on if on is Array else [], c); _draw_tide(dt); _draw_fire(dt, c)
func _draw_roots(dt: float, on: Array, c: float) -> void:
	var b := PackedFloat32Array()
	for q: Variant in on:
		if not q is Array or q.size() != 5: continue
		var left := float(q[3]) - c; if left < -1.2 or Vector2(game.eye.at.x - q[1], game.eye.at.z - q[2]).length() > 45.0: continue
		_grown[q[4]] = _grown.get(q[4], 0.0 if left > 85.0 else 9.0) + dt; var g: float = _grown[q[4]]
		for i in 54:
			var r := 4.4 * sqrt((i + 0.6) / 54.0); var a: float = i * 2.39996 + q[4]; var x: float = q[1] + cos(a) * r; var z: float = q[2] + sin(a) * r; var h := float(hash(i * 7 + int(q[4])) & 255) / 255.0
			var up := smoothstep(0.0, 0.5, g - r * 0.16 - h * 0.2) * smoothstep(-1.0, 0.5, left - h * 0.4); if up <= 0.01: continue
			var over := 1.0 + 0.35 * sin(clampf((g - r * 0.16) * 4.0, 0.0, PI)); var w := Basis(Vector3.UP, a + h * 3.0 + 0.35 * sin(c * (0.7 + h) + i)) * Basis(Vector3.RIGHT, 0.22 * sin(c * (1.1 + h * 0.6) + i * 1.7)); var s := (0.62 + 0.75 * h) * (1.1 - 0.12 * r / 4.4)
			b.append_array(M.one(Transform3D(w * Basis.from_scale(Vector3(s * (0.5 + 0.5 * up), s * up * over, s * (0.5 + 0.5 * up))), Vector3(x, game.country.height_at(x, z) - 0.05, z)), Color(0.9 + 0.2 * h, 1, 1), Color(h, 0, 0, 0)))
	if not b.is_empty() or _roots.visible: pic.set_buf(_roots, b); pic.show_(_roots, not b.is_empty())
func _draw_tide(dt: float) -> void:
	var b := PackedFloat32Array(); for w: Array in _waves: w[1] += dt
	_waves = _waves.filter(func(w: Array) -> bool: return w[1] < 2.5)
	for w: Array in _waves: b.append_array(M.one(Transform3D(Basis(), w[0]), Color.WHITE, Color(w[1], 9.0, 0, 0)))
	if not b.is_empty() or _tide.visible: pic.set_buf(_tide, b); _tide.visible = not b.is_empty()
func _draw_fire(dt: float, c: float) -> void:
	var b := PackedFloat32Array(); var x: Vector3 = pic.cam.basis.x if pic.cam else Vector3.RIGHT
	for q: Array in _bits: q[2] += dt
	_bits = _bits.filter(func(q: Array) -> bool: return q[2] < q[3] and game.players.has(q[1]))
	for q: Array in _bits:
		if q[2] < 0.0: continue
		var k: float = smoothstep(0.0, 1.0, float(q[2]) / float(q[3])); var to: Vector3 = game.players[q[1]].p + Vector3.UP * 1.1; var p: Vector3 = q[0].lerp(to, k) + Vector3.UP * sin(k * PI) * 1.1 + Vector3(cos(q[4] + k * 6.0), 0, sin(q[4] + k * 6.0)) * 0.28 * sin(k * PI); b.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * (0.20 - 0.10 * k)), p), Color(1.0, 0.62, 0.25), Color(1, 0, 1.0, 0)))
	for l: Array in lights(): var k: float = l[1] / 5.0; var t := c * 3.0; b.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * (1.05 + 0.10 * sin(t * 2.3)) * k), l[0]), Color(1.0, 0.55, 0.20), Color(1, 0, 0.55 * k, 0))); for i in 3: var a: float = t * (0.5 + i * 0.13) + i * 2.1; b.append_array(M.one(Transform3D(Basis.from_scale(Vector3.ONE * 0.09), l[0] + Vector3(cos(a) * 0.34, 0.25 * sin(a * 1.7), sin(a) * 0.34)), Color(1.0, 0.7, 0.3), Color(1, 0, 0.9 * k, 0)))
	if not b.is_empty() or _glow.visible: pic.set_buf(_glow, b); _glow.visible = not b.is_empty()
