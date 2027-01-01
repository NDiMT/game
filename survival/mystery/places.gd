extends RefCounted
## The places: cots, house, Signal, somebody's camp, and the four things that ring.
const M := preload("res://core/mesh.gd")
const PARTS := ["lens", "crank", "wick", "plank", "resin"]
const MOST := [1, 1, 1, 2, 3]
const NOTES := {"tally": 0, "stair": 1, "spoon": 2, "teacup": 3}      # four notes; the fifth nobody has
var m: Node
var game: Node
var world: RefCounted
var cots: Array = []                                            # [place, turn, thing or null]
var sig := {}                                                   # {"p", "turn", "t"}
var camp := {}
var _rang := {}                                                 # note -> clock (host)
var _ringing: Array = []
var _knocks := 0                                                # on the chain (host)
var _knock_t := 0.0
var _knock_by := ""
var _lit := false
var _flame := 0.0
var _dream := -1.0
var _dreamt := {}
var _slow := 0.0
var _seat := Vector3.ZERO

func setup(m_: Node) -> void:
	m = m_; game = m.game; world = m.world; cots = []; var pl: Dictionary = game.country.places
	for i in 5: var q: Array = pl.get("cot%d" % (i + 1), []); if q: cots.append([q[0], q[1], world.at(q[0], 0.6, "cot")])
	sig = _place("signal"); camp = _place("late_camp")
	_lit = false; _dream = -1.0; verbs(); raise(); _slow = 0.0
func _place(k: String) -> Dictionary:
	var q: Array = game.country.places.get(k, []); if q.is_empty(): return {}
	var t: Object = world.at(q[0], 1.5, k); return {"p": t.p if t else q[0], "turn": t.turn if t else q[1], "t": t}
func _verb(kind: String, v: Dictionary) -> void:                 # one more thing one can do, or the same in another way
	var d: Array = game.data.thing(kind)["do"]; for i in range(d.size() - 1, -1, -1): if d[i].verb == v.verb: d.remove_at(i)
	if not v.get("off", false): d.append({"tool": "", "time": 0.5, "strikes": 0, "gives": [], "left": "="}.merged(v, true))
func verbs() -> void:
	var full := whole()
	_verb("signal", {"verb": "fit", "time": 0.8, "off": full}); _verb("signal", {"verb": "light", "time": 2.5, "only": ["night"], "off": not full})
	for k: String in ["tally", "stair", "spoon", "teacup", "teacup:emptied", "house:opened"]: _verb(k, {"verb": "knock", "time": 0.5})
	_verb("late_camp", {"verb": "take", "time": 1.0, "off": not _lit}); _verb("late_camp", {"verb": "look", "time": 0.6})
func parts() -> Array: return m.fact("sig", [0, 0, 0, 0, 0])
func whole() -> bool: var p := parts(); return range(5).all(func(i: int) -> bool: return int(p[i]) >= MOST[i])
func learnt(k: String, _v: Variant) -> void:
	if k == "m:sig": verbs()
	if k == "m:lens": game.later(0.05, raise)
func raise() -> void:                                            # the glass lies on the pillow, not in the stone
	var t: Object = world.get_(int(m.fact("lens", -1))) if m.fact("lens") != null else null
	if t and t.kind == "lens" and cots.size() == 5 and t.p.distance_to(cots[4][0]) < 2.0: var y: float = game.country.height_at(t.p.x, t.p.z) + 0.72; if absf(t.p.y - y) > 0.01: t.p.y = y; game.country.show_(t)

# ------------------------------------------------------------------ the host
func part(_d: int, p: String) -> void:
	if p == "dusk": world.tell("m:warm", game.time.day(world.clock))
func think(dt: float) -> void:
	_slow -= dt
	if _knocks > 0:
		_knock_t -= dt; if _knock_t < 0.0: m.say("chain", [_knocks]); _knocks = 0
	if _slow > 0.0: return
	_slow = 1.0
	if cots.size() == 5 and m.fact("lens") == null and world.known(world.chunk_at(cots[4][0].x, cots[4][0].z)):
		var c: Array = cots[4]; var q: Vector3 = c[0] + Basis(Vector3.UP, c[1]) * Vector3(0.0, 0, -0.9); m.tell("lens", world.put("lens", m.land(q.x, q.z), 0.4, {"s": [1, 0.0, 0.0]}).id)
func did(who: String, verb: String, t: Object) -> bool:
	var b: String = t.def.get("base", t.kind)
	match verb:
		"knock":
			if b == "anchor": _knocks += 1; _knock_t = 2.2; _knock_by = who; m.say("knock", [t.p.x, t.p.z, 0, b]); return true
			if b == "house": m.say("knock", [t.p.x, t.p.z, 0 if t.kind == "house:opened" else maxi(1, m.living().size()) + 1, b]); return true
			if NOTES.has(b): m.say("ring", [NOTES[b], t.p.x, t.p.z]); _ring(NOTES[b], t.p); return true
			m.say("knock", [t.p.x, t.p.z, 0, b]); return true
		"lie": m.to(who, "dream", [t.id]); return true
		"look": if b == "late_camp": m.to(who, "drawing", ["signal"]); return true
		"take": if b == "late_camp": _soup(who, t); return true
		"fit": m.to(who, "want", [t.id]); return true
		"light": if b == "signal" and whole() and m.part() == "night": m.night.light(t); return true
	return false
func heard(who: String, a: Array) -> bool:
	if not a[0] is String or a[0] != "m:put" or a.size() < 3: return false
	var i := PARTS.find(str(a[2])); var p := parts().duplicate(); if i < 0: return true
	if int(p[i]) >= MOST[i]: game.host.back(who, [[PARTS[i], 1, 0.0, 0.0]]); return true      # a friend was faster
	p[i] = int(p[i]) + 1; m.tell("sig", p); m.say("fitted", [i, p[i], who]); return true
func _soup(who: String, t: Object) -> void:
	if not _lit: return
	var had: Dictionary = m.fact("soup", {}).duplicate(); var d: int = m.day(); var k: String = game.players[who].token if game.players[who].token != "" else who
	if had.get(k, 0) == d: m.to(who, "empty", []); return
	had[k] = d; m.tell("soup", had); m.to(who, "soup", [])
	if m.fact("camp") == null:
		m.tell("camp", d); var l: Array = [["salts", 1, 0.0, 0.0], ["resin", 2, 0.0, 0.0], ["cord", 1, 0.0, 0.0]]; game.host.back(who, l); var a: Vector3 = game.players[who].p - t.p; m.tell("went", [a.x, a.z])
## Four notes of one tune lie about in the country; who rings all four within four minutes is answered, once
func _ring(n: int, p: Vector3) -> void:
	_rang[n] = world.clock; if m.fact("tune") != null or not range(4).all(func(i: int) -> bool: return world.clock - float(_rang.get(i, -1e9)) < 240.0): return
	m.tell("tune", true); m.say("tune", [p.x, p.z]); var q: Vector3 = m.spot(p, 3.0, 5.0, 0.6); game.later(9.0, func() -> void: if game.world == world: world.put("salts", q, 0.0, {"s": [2, 0.0, 0.0]}); m.sound("drop", q))

# ------------------------------------------------------------------ everybody
func seen(what: String, a: Array) -> bool:
	match what:
		"knock":
			var p: Vector3 = m.land(float(a[0]), float(a[1])); m.sound("knock_iron" if a.size() > 3 and a[3] == "anchor" else "knock", p)
			for i in int(a[2]): game.later(1.3 + i * 0.55 + (0.5 if i == int(a[2]) - 1 else 0.0), func() -> void: m.sound("knock_back", p); if m.near_me(p) < 12.0: game.eye.shake = 0.12)
		"ring": _rung(int(a[0]), m.land(float(a[1]), float(a[2])))
		"tune": var p: Vector3 = m.land(float(a[0]), float(a[1])); game.later(2.5, func() -> void: m.sound("tune_answer", p); m.night.visit(p, 7.0))
		"chain": _chain(int(a[0]))
		"drawing": m.glass.draw_(str(a[0])); m.sound("page")
		"want": _want(int(a[0]))
		"fitted": var t: Object = sig.get("t"); if t: m.sound("fit", t.p); game.country.pop(t.p + Basis(Vector3.UP, t.turn) * Vector3([-0.5, 0.0, 0.5, 0.9, -0.9][int(a[0])], 1.4, 1.2), 6, "ffd890"); if whole(): game.later(0.6, func() -> void: m.sound("signal_wakes", t.p); m.ripple = 0.5)
		"soup": game.me.meters.hunger = minf(game.me.most("hunger"), game.me.meters.hunger + 30.0); m.sound("eat", game.me.p); game.me.fig.act("eat", 1.0); game.event("ate")
		"empty": m.sound("no")
		"dream": _lie(world.get_(int(a[0])))
		_: return false
	return true
func _rung(n: int, p: Vector3) -> void: m.sound("tune_%d" % n, p); _ringing.append([p, 0.0]); m.ripple = maxf(m.ripple, 0.35)
func _chain(n: int) -> void:                                     # the same number of knocks, from far above, and the last one a little late
	var a: Variant = m.fact("anchor"); if a == null: return
	var p: Vector3 = m.land(float(a[1]), float(a[2])); if m.fact("up") == null: return
	var l: int = 4 if n == 5 else mini(n, 9)
	for i in l: game.later(1.0 + i * 0.85, func() -> void: m.sound("knock_chain", p); m.night.glint())
	if n == 5: game.later(1.0 + 4 * 0.85 + 2.6, func() -> void: m.sound("knock_soft", game.me.p - Vector3(sin(game.me.yaw), 0, cos(game.me.yaw)) * 2.5); m.ripple = 0.5; game.me.remark("count"))      # the fifth does not come from above. It is just behind you
func _want(id: int) -> void:                                     # the host has nothing against it: what of it do I have?
	var t: Object = world.get_(id); if t == null: return
	var p := parts(); var n := 0
	for i in 5: for k in range(int(p[i]), MOST[i]): if game.me.pockets.count(PARTS[i]) > 0:
		game.me.pockets.take(PARTS[i], 1); game.country.fly(PARTS[i], game.me.fig.hand(), func() -> Vector3: return t.p + Basis(Vector3.UP, t.turn) * Vector3(0, 1.5, 1.2), Callable(), n * 0.25); game.later(0.35 + n * 0.25, game.ask.bind(["m:put", id, PARTS[i]])); n += 1
	if n == 0: m.glass.draw_("missing"); m.sound("no"); game.me.remark("signal")
var _bed := Vector3.ZERO
func _lie(t: Object) -> void:
	if t == null: return
	var i := -1; for k in cots.size(): if cots[k][0].distance_to(t.p) < 0.5: i = k
	if i == 4: m.sound("cold", t.p); game.picture.mind = 0.6; m.ripple = 0.6; game.me.remark("cot"); game.me.fig.hurt(0.3, 0.0); return      # it is nobody's. One gets up at once
	game.me.lies = true; _bed = t.p; game.me.p = t.p; game.me.yaw = t.turn; _dream = 0.0; if i == ["odile", "barnaby", "tuva", "lucian"].find(game.me.who): game.later(7.5, game.me.remark.bind("cot"))
func _dreams(dt: float) -> void:                                 # light from above, rocking, green; five taps on wood, the fifth is not answered
	var was := _dream; _dream += dt; var c := func(t: float) -> bool: return was < t and _dream >= t
	m.glass.green = smoothstep(0.3, 2.0, _dream) * (1.0 - smoothstep(6.8, 8.2, _dream)); m.ripple = maxf(m.ripple, 0.5 * m.glass.green)
	for k in 5: if c.call(2.0 + k * 0.85): m.sound("tap_wood", game.me.p, 0.9)
	for k in 4: if c.call(2.42 + k * 0.85): m.sound("tap_far", null, 0.6)
	if c.call(7.0): if _dreamt.get("day", 0) != m.day(): _dreamt.day = m.day(); game.me.meters.mind = minf(game.me.most("mind"), game.me.meters.mind + 5.0)
	var out: bool = _dream > 9.0 or game.me.dead or game.input.move.length() > 0.5 or _dream > 1.2 and game.input.held("act") or game.me.p.distance_to(_bed) > 1.5; game.me.lies = not out      # by day nobody can lie for long: these nine seconds are mine
	if not out and "_lay" in game.me.fig: game.me.fig._lay = clampf(_dream * 1.4, 0.0, 1.0)
	if out: _dream = -1.0; m.glass.green = 0.0; game.me.lies = false
func burning() -> bool:                                          # a fire on the height, every dusk; nobody sits there
	if camp.is_empty() or game.folk.has_method("camp_cold") and game.folk.camp_cold(): return false
	var p: String = m.part(); return p == "dusk" or p == "night" and game.time.into(world.clock) < 26.0
func lights() -> Array:
	var o := []
	if _flame > 0.01: o.append([camp.p + Vector3.UP * 1.0, 7.5 * _flame])
	var h: Object = null
	if game.country.places.has("house"): var hp: Vector3 = game.country.places.house[0]; if m.near_me(hp) < 30.0: h = world.at(hp, 1.0, "house")
	if h and h.kind == "house:opened": o.append([h.p + Basis(Vector3.UP, h.turn) * Vector3(1.4, 0.9, 1.9), 2.6])
	return o
func tick(dt: float) -> void:
	var on := burning(); if on != _lit: _lit = on; verbs()
	if camp: _flame = move_toward(_flame, 1.0 if on and not (m.part() == "night" and game.time.into(world.clock) > 18.0) else 0.45 if on else 0.0, dt * 0.25)
	if _dream >= 0.0: _dreams(dt)
	var aim: Variant = game.me.target.get("t"); var glow := 0.35 + 0.15 * sin(Time.get_ticks_msec() * 0.006)
	# the cots
	var see: bool = cots.size() == 5 and m.near_me(cots[0][0]) < 46.0
	for i in cots.size():
		var t: Variant = cots[i][2]; if t != null and t.kind == "cot:cracked": m.put("cot%d" % i, "cot%d" % (i + 1), PackedFloat32Array()); continue
		m.put("cot%d" % i, "cot%d" % (i + 1), M.one(m.at(cots[i][0] - Vector3(0, 0.04, 0), 1.0, cots[i][1]), Color.WHITE, Color(0.1 * i, glow if aim != null and aim == t else 0.0, 0, 0)) if see else PackedFloat32Array())
	_camp(aim, glow); _signal(aim, glow)
	# the four that ring: a ring of light runs over the land
	var b := PackedFloat32Array()
	for q: Array in _ringing: q[1] += dt / 2.2; if q[1] < 1.0: b.append_array(m.flat(q[0], 26.0, Color(0.5, 0.85, 1.0), 0.8, q[1], 4.0))
	_ringing = _ringing.filter(func(q: Array) -> bool: return q[1] < 1.0)
	m.put("rings", "wide", b, "veil")
func _camp(aim: Variant, _glow: float) -> void:
	if camp.is_empty(): return
	var see: bool = m.near_me(camp.p) < 46.0; var b := PackedFloat32Array(); var c := PackedFloat32Array(); var went: Variant = m.fact("went"); var x := Basis(Vector3.UP, camp.turn)
	if see:
		for i in 5:
			var a := 0.5 + i * TAU / 5.0; var p: Vector3 = camp.p + x * Vector3(cos(a) * 1.75, 0, sin(a) * 1.75)
			if went != null and m.day() > int(m.fact("camp", 0)):      # the next day they stand in a row and look the way you left
				var d := Vector3(float(went[0]), 0, float(went[1])).normalized(); p = camp.p + d * 2.0 + d.cross(Vector3.UP) * (i - 2) * 0.8
			if i == 4 and went != null: continue                      # the one without dust is gone: see night.gd, where it turns up again
			p = m.land(p.x, p.z); (c if i == 4 else b).append_array(M.one(m.at(p, 1.0, a), Color.WHITE, Color(0.2 * i, 0, 0, 0)))
	m.put("stools", "stoold", b); m.put("stool5", "stoolc", c)
	var f := PackedFloat32Array(); if see and _flame > 0.01: var s := Time.get_ticks_msec() * 0.001; for i in 9: f.append_array(M.one(m.at(camp.p + Vector3(0.12 * sin(i * 2.3), 0.18, 0.12 * cos(i * 1.7)), 0.16 + 0.05 * (i % 3)), Color(1, 1, 1), Color(2, i / 9.0, 1.5 * _flame, 0)))
	m.put("campsparks", "quad", f, "spark"); m.put("camphalo", "quad", m.halo(camp.p + Vector3(0, 0.5, 0), 1.5 * _flame + 0.01, Color(1, 0.5, 0.18), 1.1 * _flame) + m.halo(camp.p + Vector3(0, 0.35, 0), 0.55 * _flame + 0.01, Color(1, 0.8, 0.4), 2.2 * _flame, 0.4) if f else f, "spark")
	var fl := "country/mesh/flame"; if M.has(fl): m.put("campflame", fl, M.one(m.at(camp.p + Vector3(0, 0.12, 0), 0.95 * _flame, 0.6), Color.WHITE, Color(0.3, 0, 0, 0)) if see and _flame > 0.05 else PackedFloat32Array(), "thing", false)
func _signal(aim: Variant, glow: float) -> void:
	if sig.is_empty(): return
	var p := parts(); var x := Transform3D(Basis(Vector3.UP, sig.turn), sig.p); var see: bool = m.near_me(sig.p) < 46.0; var g := glow if aim != null and aim == sig.t else 0.0
	var plate := x * Transform3D(Basis(Vector3.RIGHT, deg_to_rad(44.0)), Vector3(0.02, 1.30, 1.10)); var none := PackedFloat32Array()
	m.put("s_lens", "siglens", M.one(plate * Transform3D(Basis(), Vector3(-0.52, 0.19, 0)), Color.WHITE, Color(0.1, g, 0, 0)) if see and p[0] else none)
	m.put("s_crank", "crank", M.one(plate * Transform3D(Basis(Vector3.UP, 0.15 + m.night.turn), Vector3(0.0, 0.12, 0)), Color.WHITE, Color(0.1, g, 0, 0)) if see and p[1] else none)
	m.put("s_wick", "wick", M.one(plate * Transform3D(Basis().scaled(Vector3.ONE * 0.95), Vector3(0.53, 0.10, 0)), Color.WHITE, Color(0.1, g, 0, 0)) if see and p[2] else none)
	var w := PackedFloat32Array(); for i in int(p[3]): w.append_array(M.one(x * Transform3D(Basis.from_euler(Vector3(0, 0.3 * i, [1.15, -1.0][i])), Vector3([0.72, -0.70][i], 2.2 + 0.5 * i, 0.66)), Color.WHITE, Color(0.3 * i, g, 0, 0)))
	if M.has("face/mesh/i_plank"): m.put("s_planks", "face/mesh/i_plank", w if see else none)
	# all in it: a small warm light waits behind the glass, every dusk and night
	var ready: bool = whole() and see and m.part() in ["dusk", "night"]; var s := 0.5 + 0.2 * sin(Time.get_ticks_msec() * 0.0021)
	m.put("s_wait", "quad", m.halo(x * Vector3(0.09, 5.75, 0.45), 1.1, Color(1, 0.62, 0.25), s * (1.0 - m.night.bright)) if ready else none, "spark")
