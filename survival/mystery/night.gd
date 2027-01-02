extends RefCounted
## What happens at night, out of the world's clock: every glass works it out for itself, nothing is sent but where things come down (facts m:sink, m:small, m:anchor).
##   count    every night at 45 s, 22 s long      sinking   the first night from the second on, 30 s      anchor   the Signal is lit at night, 75 s, once; afterwards the chain hangs there for good
const M := preload("res://core/mesh.gd")
const COUNT := 45.0
const WORDS := ["one.", "two.", "three.", "four."]
const COLD := Color(0.42, 0.80, 1.0)
const SKY := 38.0                                                # m, where the shining ceiling lies
const SMALL := ["flint", "salt", "cord", "plank", "hide"]
var m: Node
var game: Node
var world: RefCounted
var turn := 0.0                                                 # of the crank, while the lamp turns
var bright := 0.0                                               # 0..1 the Signal shines
var title := -1.0                                               # s since the last line stood there
var _prev := {}                                                 # timeline -> where it was a frame ago
var _glint: Array = []                                          # lights that run down the chain
var _visits: Array = []                                         # [place, seconds, age]: a hand that only looks
var _cam := 0.0                                                 # 0..1 how much of the picture is mine
var _cam_is: Array = []
var _stick := 0.0
var _slow := 0.0
var _taut := 0.0
var _fire := [Vector3.ZERO, false]
var _fire_t := 0.0
var _asked := 0

func setup(m_: Node) -> void: m = m_; game = m.game; world = m.world; _prev = {}; _glint = []; _visits = []; _cam = 0.0; _cam_is = []; turn = 0.0; bright = 0.0; title = -1.0; _slow = 0.0; _fire_t = 0.0
## Has this timeline just passed b? Who comes late does not hear what is over
func _at(k: String, s: float, b: float) -> bool: var was: float = _prev.get(k, s); return was < b and s >= b and s - was < 2.0
static func ease_(x: float) -> float: x = clampf(x, 0.0, 1.0); return x * x * (3.0 - 2.0 * x)
func running() -> float: var a: Variant = m.fact("anchor"); var s: float = world.clock - float(a[0]) if a != null else 1e9; return s if s < 78.0 else -1.0      # seconds into the last scene, or -1

# ------------------------------------------------------------------ the host: where and when
func light(t: Object) -> void:
	var d: int = m.day()
	if m.fact("anchor") != null: m.tell("beam", world.clock); return
	if d < 3: m.say("sputter", []); return
	var ids: Array = m.living(); var d0: Vector3 = t.p - (game.players[ids[0]].p if ids else t.p - Vector3(0, 0, 1)); var way := atan2(d0.z, d0.x) - 0.25; var p: Vector3 = t.p
	var tall: Array = world.near(t.p, 30.0, func(o: Object) -> bool: return float(o.def.tall) * o.size > 1.8 and o != t).map(func(o: Object) -> Vector2: return Vector2(o.p.x, o.p.z)); var least := INF; var eye := Vector2(t.p.x, t.p.z) - Vector2(cos(way), sin(way)) * 9.0
	for k in 24:                                               # behind it, seen from who lights it, on nobody's head, and no tree in between
		var q: Vector3 = m.spot(t.p, 15.0, 21.0, 4.0, way + 0.25 * k * (1 if k % 2 else -1)); var q2 := Vector2(q.x, q.z)
		if not ids.all(func(i: String) -> bool: return game.players[i].p.distance_to(q) > 9.0) or absf(q.y - t.p.y) >= 3.5: continue
		var bad := 0.04 * k; for o: Vector2 in tall: if Geometry2D.get_closest_point_to_segment(o, eye, q2).distance_to(o) < 3.0: bad += 1.0
		if bad < least: least = bad; p = q
	var f: Array = m.fire(); var far: Vector3 = f[0] - t.p; var home: bool = f[1] and far.length() < 70.0; var seat := Vector3.ZERO
	for k in 12:                                               # by the fire, and not behind anybody's back
		seat = m.spot(f[0], 1.6, 2.6, 0.4) if home else m.spot(t.p, 4.0, 6.0, 0.5)
		if ids.all(func(i: String) -> bool: return game.players[i].p.distance_to(seat) > 1.7): break
	m.tell("anchor", [world.clock, p.x, p.z, seat.x, seat.z])
const TONIGHT := ["hush", "beat", "count_1", "count_2", "count_3", "count_4", "count_5", "breath", "bubble", "bubble_pop", "groan", "land_soft", "land_wood", "land_heavy"]
const THE_END := ["lamp", "score_end", "ceiling", "chain_far", "chain_near", "anchor_lands", "chain_taut", "knock_chain", "knock_soft", "score_title", "sputter"]
func part(d: int, p: String) -> void:
	if p == "dawn":
		var id: Variant = m.fact("caseid")
		if id != null and m.fact("case") == "shut":
			var t: Object = world.get_(int(id)); var open: bool = t == null or t.kind != "suitcase"; var at: Variant = m.fact("sink")
			if t: world.remove(t)
			m.tell("case", "gone_open" if open else "gone_shut"); if at != null: m.tell("drag", [at[7], at[8]])
func think(_dt: float) -> void:
	_slow -= _dt; if _slow > 0.0: return
	_slow = 0.5; var c: float = world.clock; var d: int = m.day(); var a := running()
	if m.part() == "night" and a < 0.0:
		var s: float = game.time.into(c); var night: float = game.time.at(d, "night")
		if d >= 2 and m.fact("sink") == null and s > 15.0 and s < 34.0:
			var f: Vector3 = m.fire()[0]; var row := [night + 35.0, f.x, f.z]
			for q: Array in [[3.0, 5.0], [4.0, 7.0], [25.0, 33.0], [6.0, 9.0]]: var p: Vector3 = m.spot(f, q[0], q[1], 0.5); row.append_array([p.x, p.z])
			m.tell("sink", row)
		var k: Variant = m.fact("sink"); var l: Variant = m.fact("small")
		if k != null and float(k[0]) < night and s > 15.0 and s < 34.0 and (l == null or float(l[0]) < night): var f: Vector3 = m.fire()[0]; var p: Vector3 = m.spot(f, 4.0, 9.0, 0.5); m.tell("small", [night + 36.0, SMALL[m.rng.randi() % SMALL.size()], p.x, p.z])
	var k: Variant = m.fact("sink")
	if k != null and m.fact("case") == null and c - float(k[0]) > 20.4:
		if m.day() == game.time.day(float(k[0])): m.tell("caseid", world.put("suitcase", m.land(k[7], k[8]), 0.7).id); m.tell("case", "shut")
	var l: Variant = m.fact("small")
	if l != null and m.fact("smalldone") != l[0] and c - float(l[0]) > 6.0: m.tell("smalldone", l[0]); world.put(str(l[1]), m.land(l[2], l[3]), 1.0, {"s": [1, 0.0, 0.0]})
	var q: Variant = m.fact("anchor")
	if q != null:
		var s: float = c - float(q[0]); if s > 37.5 and m.fact("anchorid") == null: m.tell("anchorid", world.put("anchor", m.land(q[1], q[2]), 0.5).id)
		if s > 62.0 and m.fact("up") == null: m.tell("up", true)
func seen(what: String, _a: Array) -> void:
	if what == "sputter": _prev.sputter = 0.0; _spark = 0.001; m.sound("sputter", m.places.sig.p)
var _spark := 0.0

# ------------------------------------------------------------------ everybody
func lights() -> Array:
	var o := []
	if bright > 0.02 and m.places.sig: o.append([m.places.sig.p + Vector3(0, 1.6, 0), 15.0 * bright])
	var k: Variant = m.fact("sink")
	if k != null:
		var s: float = world.clock - float(k[0]); if s > 0.0 and s < 4.6: o.append([m.land(k[1] + 1.8, k[2]) + Vector3(0, 0.8 + s * s * 0.7, 0), 6.0])
		if s > 15.0 and m.fact("case") in [null, "shut"] and m.part() == "night": o.append([m.land(k[7], k[8]) + Vector3(0, 0.6, 0), 2.4])
	var a: Variant = m.fact("anchor")
	if a != null: var s: float = world.clock - float(a[0]); if s > 52.0 and s < 110.0: o.append([m.land(a[3], a[4]) + Vector3(0, 0.9, 0), 3.0])
	return o
func tick(dt: float) -> void:
	var c: float = world.clock; var a := running(); var falls := {}; var light_ := PackedFloat32Array(); var bub := PackedFloat32Array(); var rings := PackedFloat32Array(); var halos := PackedFloat32Array()
	_fire_t -= dt
	if _fire_t < 0.0:
		_fire_t = 1.0
		if a < 0.0: _fire = m.fire()
		if _asked != m.day() and game.sound.has_method("want"): _asked = m.day(); game.sound.want(TONIGHT); if _asked >= 3: game.sound.want(THE_END)      # made long before they are needed, also for who comes late
	# ---- the count
	var night: bool = m.part() == "night"; var s: float = game.time.into(c) - (COUNT if m.fact("sink") == null or game.time.day(float(m.fact("sink")[0])) != m.day() else 72.0) if night and a < 0.0 and (m.fact("anchor") == null or c - float(m.fact("anchor")[0]) > 130.0) else -1.0
	if s >= 0.0 and s < 24.0: light_.append_array(_count(s))
	else: _prev.erase("count")
	# ---- what sinks
	var k: Variant = m.fact("sink")
	if k != null and m.part() == "night" and c - float(k[0]) < 130.0: _sink(c - float(k[0]), k, falls, bub, rings, halos)
	else: _prev.erase("sink")
	var l: Variant = m.fact("small")
	if l != null and c - float(l[0]) < 6.2 and c > float(l[0]): _fall(falls, "face/mesh/i_" + str(l[1]), m.land(l[2], l[3]), c - float(l[0]), 0.0, 6.0, 1.3, halos); if _at("small", c - float(l[0]), 5.8): m.sound("land_soft", m.land(l[2], l[3]))
	if l != null: _prev.small = c - float(l[0])
	# ---- the Signal
	_signal(dt, a, light_, rings, halos)
	for v: Array in _visits: v[2] += dt; var e := ease_(v[2] / 1.5) * (1.0 - ease_((v[2] - v[1] + 1.5) / 1.5)); for i in 5: light_.append_array(_tip(v[0], i, lerpf(9.0, 4.0, ease_(v[2] / 2.5)), e, 0.0))
	_visits = _visits.filter(func(v: Array) -> bool: return v[2] < v[1])
	for n: String in _had: if not falls.has(n): m.put(n, n, PackedFloat32Array())
	for n: String in falls: m.put(n, n, falls[n]); _had[n] = true
	m.put("tips", "grid", light_, "veil"); m.put("bubble", "ball", bub, "veil"); m.put("waves", "wide", rings, "veil"); m.put("wet", "quad", halos, "spark")
var _had := {}
func visit(p: Vector3, secs: float) -> void: _visits.append([p, secs, 0.0])
func glint() -> void: _glint.append(0.0); m.ripple = maxf(m.ripple, 0.4)

## It counts by touch: one round light with the lines of a fingertip comes out of the dark, stops beside each of us, and goes on to a place where nobody sits
func _count(s: float) -> PackedFloat32Array:
	m.hush = maxf(m.hush, smoothstep(0.0, 1.5, s) * (1.0 - smoothstep(17.5, 22.0, s)))
	var ids: Array = m.living().slice(0, 4); var n := ids.size(); var f: Vector3 = _fire[0]; var h := float(hash([world.seed_, m.day()]) & 255) / 255.0 * TAU; var at := [f + Vector3(cos(h), 0, sin(h)) * 14.0]
	for id: String in ids: var p: Vector3 = game.players[id].p; var d := (p - f); d.y = 0.0; d = d.normalized() if d.length() > 0.4 else Vector3(cos(h), 0, sin(h)); at.append(p + d * 1.15)
	var e: Vector3 = f + Vector3(cos(h + 2.4), 0, sin(h + 2.4)) * 2.4; at.append(e)
	if _at("count", s, 0.05): m.sound("hush")
	if _at("count", s, 2.0): m.sound("beat"); game.eye.shake = maxf(game.eye.shake, 0.25); m.ripple = 0.25
	for i in n:
		if _at("count", s, 4.0 + 2.0 * i): var p: Vector3 = at[i + 1]; m.sound("count_%d" % (i + 1), p); m.glass.word(WORDS[i], p); if ids[i] == game.link.me: game.eye.shake = maxf(game.eye.shake, 0.12)
	if _at("count", s, 12.0): m.sound("breath")
	if _at("count", s, 16.0): m.sound("count_5", e); m.glass.word("five?", e, 4.5); game.me.meters.mind -= 6.0
	if _at("count", s, 20.5): game.me.remark("count")
	_prev.count = s
	# where the light is now
	var k := 0; var x := 0.0
	for i in n: if s > 2.6 + 2.0 * i: k = i; x = ease_((s - 2.6 - 2.0 * i) / 1.35)
	if s > 12.6: k = n; x = ease_((s - 12.6) / 2.6)
	var from: Vector3 = at[k]; var to: Vector3 = at[k + 1]; if from.distance_to(to) > 26.0: from = to + (from - to).normalized() * 11.0
	var q := from.lerp(to, x); var wait := sin(s * 2.2) * 0.06 if s > 14.0 else 0.0; var press := exp(-pow((s - 4.0 - 2.0 * k) * 3.0, 2.0)) if k < n else 0.0
	var on := smoothstep(1.6, 3.2, s) * (1.0 - smoothstep(18.5, 20.5, s)); if q.distance_to(game.me.p) > 45.0: return PackedFloat32Array()
	return m.flat(q, 1.55 * (1.0 + wait + 0.22 * press), COLD, on * (1.0 + 0.9 * press), h, 3.0, h)
func _tip(p: Vector3, i: int, r: float, strong: float, face: float) -> PackedFloat32Array:      # five fingertips of light round a place, as a hand lies
	var a: float = face + [-1.25, -0.42, 0.0, 0.40, 0.80][i]; var q: float = r + [1.6, 0.25, 0.0, 0.3, 1.1][i]; return m.flat(p + Vector3(cos(a), 0, sin(a)) * q, [1.9, 1.7, 1.8, 1.65, 1.4][i], COLD, strong, i * 0.37, 3.0, -a)

func _fall(o: Dictionary, mesh: String, p: Vector3, s: float, from: float, to: float, size: float, halos: PackedFloat32Array, upright := true) -> void:      # nothing falls here: it sinks
	if s < from or not M.has(mesh if mesh.contains("/") else "mystery/mesh/" + mesh): return
	var x := clampf((s - from) / (to - from), 0.0, 1.0); var h := 15.0 * pow(1.0 - x, 1.35); var w := minf(1.0, h / 4.0); var t := s * 0.9
	var b := Basis.from_euler(Vector3(0.9 * sin(t) * w, s * 0.55 * (w + 0.0) + 0.8, 0.7 * cos(t * 0.8) * w)); if not upright: b = b * Basis(Vector3.RIGHT, PI * 0.5)
	var q := p + Vector3(sin(t * 0.9) * 1.3 * w, h + (0.05 if not upright else 0.0), cos(t * 0.7) * 1.1 * w)
	if not o.has(mesh): o[mesh] = PackedFloat32Array()
	o[mesh].append_array(M.one(Transform3D(b.scaled(Vector3.ONE * size), q), Color.WHITE, Color(0.3, 0.10 * w, 0, 0))); if x < 1.0: halos.append_array(m.halo(q + Vector3(0, 0.3, 0), 1.5, COLD, 0.35, s)); for i in 3: halos.append_array(M.one(m.at(q + Vector3(sin(i * 2.1 + s) * 0.3, 0.6 + 0.5 * i + fmod(s, 0.5), cos(i * 1.7 + s) * 0.3), 0.05 + 0.02 * i), Color(0.8, 1, 1), Color(1, i * 0.3, 0.8, 0)))
func _sink(s: float, k: Array, falls: Dictionary, bub: PackedFloat32Array, rings: PackedFloat32Array, halos: PackedFloat32Array) -> void:
	if s < 0.0: return
	var f: Vector3 = m.land(k[1] + 1.8, k[2]); var near: bool = m.near_me(f) < 60.0
	if s < 4.5: var g := ease_(s / 1.2); bub.append_array(M.one(m.at(f + Vector3(0.5 * sin(s * 1.6), 0.5 + 0.62 * s * s, 0.35 * cos(s * 1.3)), 0.25 + 0.95 * g), Color(0.75, 0.95, 1.0), Color(0, 1.0, 0, 0)))
	elif s < 8.0: rings.append_array(m.flat(f, 46.0, Color(0.6, 0.9, 1.0), 0.9, (s - 4.5) / 3.5, 4.0))
	if near:
		if _at("sink", s, 0.05): m.sound("bubble", f)
		if _at("sink", s, 4.5): m.sound("bubble_pop", f); m.ripple = 1.0
		if _at("sink", s, 10.0): m.sound("land_soft", m.land(k[3], k[4]))
		if _at("sink", s, 11.0): game.me.remark("sinking")
		if _at("sink", s, 15.0): m.sound("land_wood", m.land(k[5], k[6]))
		if _at("sink", s, 20.5): m.sound("land_heavy", m.land(k[7], k[8]))
		if _at("sink", s, 27.0): m.sound("land_soft", m.land(k[9], k[10]))
		if _at("sink", s, 26.0): m.sound("groan"); game.me.meters.mind -= 3.0; m.ripple = 0.4
	_prev.sink = s
	_fall(falls, "spoon", m.land(k[3], k[4]), s, 5.0, 10.0, 0.075, halos, false); _fall(falls, "chair", m.land(k[5], k[6]), s, 9.0, 15.0, 1.0, halos); if m.fact("case") == null: _fall(falls, "suitcase", m.land(k[7], k[8]), s, 14.0, 20.5, 1.0, halos)
	_fall(falls, "shoe", m.land(k[9], k[10]), s, 22.0, 27.0, 1.2, halos); if s > 20.0 and m.fact("case") in [null, "shut"]: halos.append_array(m.halo(m.land(k[7], k[8]) + Vector3(0, 0.5, 0), 1.3, COLD, 0.45 + 0.15 * sin(s * 2.0)))

# ------------------------------------------------------------------ the last scene
func _signal(dt: float, s: float, tips: PackedFloat32Array, rings: PackedFloat32Array, halos: PackedFloat32Array) -> void:
	var sig: Dictionary = m.places.sig; if sig.is_empty(): return
	var b: Variant = m.fact("beam"); var on := 0.0
	var first: Variant = m.fact("anchor"); var lit: float = world.clock - float(first[0]) if first != null else -1.0
	if lit >= 0.0 and m.part() == "night" and lit < 130.0: on = smoothstep(0.2, 2.2, lit) * (1.0 - 0.45 * smoothstep(42.0, 50.0, lit)) * smoothstep(0.0, 4.0, game.time.left(world.clock))      # it goes on shining until morning
	elif b != null and world.clock - float(b) < 40.0:
		var q: float = world.clock - float(b); on = smoothstep(0.2, 2.0, q) * (1.0 - smoothstep(34.0, 40.0, q))
		if _at("beam", q, 0.3): m.sound("lamp", sig.p)
		if _at("beam", q, 12.0) and game.is_host(): m.say("chain", [5])
	if b != null: _prev.beam = world.clock - float(b)
	if _spark > 0.0: _spark += dt; on = maxf(on, (0.35 + 0.3 * sin(_spark * 23.0)) * (1.0 - smoothstep(1.2, 2.2, _spark))); if _spark > 2.4: _spark = 0.0; game.me.remark("signal")
	bright = on; turn += dt * 2.4 * on; var see: bool = on > 0.01 and m.near_me(sig.p) < 90.0
	var x := Transform3D(Basis(Vector3.UP, sig.turn), sig.p); var eye: Vector3 = x * Vector3(0.09, 5.75, 0.0); var up := on * (smoothstep(1.0, 6.0, s) if s >= 0.0 else 1.0) if _spark <= 0.0 else 0.0
	m.put("beam", "grid", M.one(Transform3D(Basis().scaled(Vector3(6.5, (SKY - 5.0) * up, 6.5)), eye), Color(1.0, 0.50, 0.20), Color(1, 1.25 * on, 0, 0)) if see and up > 0.02 else PackedFloat32Array(), "veil")
	if see: halos.append_array(m.halo(eye, 2.6, Color(1, 0.55, 0.22), 1.6 * on)); halos.append_array(m.halo(eye, 0.9, Color(1, 0.9, 0.6), 3.0 * on))
	m.put("far_signal", "signal", M.one(x, Color.WHITE) if see and m.near_me(sig.p) > 24.0 else PackedFloat32Array())      # the country only draws it near oneself
	var found := smoothstep(5.5, 8.0, s) * (1.0 - smoothstep(66.0, 76.0, s)) if s >= 0.0 else smoothstep(0.6, 1.0, up) * 0.8
	m.put("sky", "grid", M.one(m.at(sig.p + Vector3(0, SKY, 0), 150.0), Color(0.16, 0.55, 0.72), Color(2, found, found * 0.8, 0)) if see and found > 0.01 else PackedFloat32Array(), "veil")
	var a: Variant = m.fact("anchor"); if a == null or a[0] > world.clock: _hide(); _cam = 0.0; return
	var t: float = world.clock - float(a[0]); var p: Vector3 = m.land(a[1], a[2]); _chain(dt, t, p, halos)
	if s < 0.0: _prev.erase("anchor"); title = -1.0; _stool(t, a); return
	# the hand comes to the edge of the light and does not reach. It looks up too
	var far := lerpf(25.0, 14.5, ease_((s - 11.0) / 7.0)) + 2.0 * ease_((s - 37.8) * 3.0) * (1.0 - ease_((s - 40.0) / 3.0)); var w := smoothstep(11.0, 14.0, s) * (1.0 - smoothstep(50.0, 56.0, s)); var side := atan2(p.z - sig.p.z, p.x - sig.p.x) + 1.05
	if w > 0.01 and not game.creatures.has_method("hush"): for i in 5: tips.append_array(_tip(sig.p, i, far, w * (0.9 + 0.25 * sin(s * 1.3 + i)), side))
	if s > 37.8 and s < 42.0: rings.append_array(m.flat(p, 90.0, Color(0.7, 0.85, 1.0), 1.1, (s - 37.8) / 4.2, 4.0))
	if m.near_me(sig.p) < 130.0: _hear(s, sig.p, p, a)
	_prev.anchor = s; _stool(t, a)
	# nobody is caught while this goes on
	if m.near_me(sig.p) < 130.0: game.me.dark = minf(game.me.dark, -30.0 if s > 60.0 else -1.0); game.me.mercy = maxf(game.me.mercy, 1.0)
func _hear(s: float, l: Vector3, p: Vector3, a: Array) -> void:
	m.hush = maxf(m.hush, smoothstep(10.0, 13.0, s) * (1.0 - smoothstep(60.0, 66.0, s)))
	if _at("anchor", s, 0.05): m.sound("lamp", l); game.me.lies = false; if game.creatures.has_method("hush"): game.creatures.hush(76.0, l)
	if _at("anchor", s, 0.4): m.sound("score_end")
	if _at("anchor", s, 6.0): m.sound("ceiling"); m.ripple = 1.0
	if s > 6.0 and s < 42.0: m.ripple = maxf(m.ripple, 0.55)
	if _at("anchor", s, 20.0): m.sound("chain_far")
	if _at("anchor", s, 29.0): m.sound("chain_near", p)
	if _at("anchor", s, 37.8): m.sound("anchor_lands", p); game.eye.shake = 1.0; m.ripple = 1.0; for i in 5: game.country.pop(p + Vector3(cos(i * 1.26) * 2.5, 0.4, sin(i * 1.26) * 2.5), 8, "9a7050")
	if _at("anchor", s, 42.0): m.sound("chain_taut", p)
	for i in 5: if _at("anchor", s, 48.0 + i * 0.95): m.sound("knock_chain", p); glint()
	if _at("anchor", s, 57.0): m.sound("knock_soft", m.land(a[3], a[4])); m.ripple = 0.5
	if _at("anchor", s, 78.0): game.me.remark("anchor_end")
	if _at("anchor", s, 64.0): title = 0.0; m.sound("score_title"); game.event("anchor")
	if s > 64.0: title = s - 64.0                                # also for who comes in late
func _stool(t: float, a: Array) -> void:                        # the one without dust, by your own fire, still warm; until the day is over
	var p: Vector3 = m.land(a[3], a[4]); var on: bool = t > 52.0 and t < 420.0 and m.near_me(p) < 46.0; m.put("warm", "stoolc", M.one(m.at(p, 1.0, 0.6), Color.WHITE, Color(0, 0.05 * (1.0 - smoothstep(60.0, 110.0, t)), 0, 0)) if on else PackedFloat32Array())
	m.put("warmth", "quad", m.halo(p + Vector3(0, 0.55, 0), 0.9, Color(1, 0.55, 0.25), 0.42 * (1.0 - smoothstep(70.0, 130.0, t))) if on and t < 130.0 else PackedFloat32Array(), "spark")
func _hide() -> void: for n: String in ["fallen", "chain", "glints"]: m.put(n, {"fallen": "anchor", "chain": "chain", "glints": "quad"}[n], PackedFloat32Array(), "spark" if n == "glints" else "thing")
func _chain(dt: float, t: float, p: Vector3, _halos: PackedFloat32Array) -> void:
	if m.near_me(p) > 75.0 or t < 24.0: _hide(); return
	var x := clampf((t - 25.0) / 12.8, 0.0, 1.0); var h := 62.0 * pow(1.0 - x, 1.25); var tilt := 0.24; var b := Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, tilt * smoothstep(0.0, 6.0, h) * 0.6) ; var at := p + Vector3(sin(t * 0.5) * 1.6 * minf(1.0, h / 14.0), h, 0)
	m.put("fallen", "anchor", M.one(Transform3D(b, at), Color.WHITE, Color(0.2, 0.10, 0, 0)) if m.fact("anchorid") == null or t < 140.0 else PackedFloat32Array())      # longer than the thing of the world is absent: that one is only drawn near oneself
	_taut = ease_((t - 40.5) / 2.0); var top: Vector3 = Transform3D(b, at) * Vector3(0, 13.0, 0) if x < 1.0 else Transform3D(Basis(Vector3.UP, 0.5), p) * Vector3(0, 13.0, 0); var l := PackedFloat32Array(); var n := 24 if x >= 1.0 else clampi(int((SKY + 12.0 - top.y) / 1.36), 0, 34)
	for i in n:
		var y := i * 1.36; var loose := (1.0 - _taut) * sin(y * 0.12 + t * 1.1) * minf(1.0, y * 0.12) + 0.05 * sin(t * 0.8 + y * 0.1) * _taut; var g := 0.0
		for q: float in _glint: g = maxf(g, 1.0 - absf((1.0 - q) * 24.0 - i) * 0.5)
		l.append_array(M.one(Transform3D(Basis(Vector3.UP, (i % 2) * PI * 0.5 + 0.5), top + Vector3(loose * 1.4, y + 0.9, loose * 0.6)), Color.WHITE, Color(0.1 * (i % 7), maxf(0.0, g), 0, 0)))
	m.put("chain", "chain", l); var e := PackedFloat32Array()
	for i in _glint.size(): _glint[i] += dt * 1.25; var q: float = 1.0 - _glint[i]; e.append_array(m.halo(top + Vector3(0, q * 32.0 + 0.6, 0), 1.9, Color(0.75, 0.9, 1.0), 1.3, i * 0.3))
	_glint = _glint.filter(func(q: float) -> bool: return q < 1.0); m.put("glints", "quad", e, "spark")
## The eye, while there is something above to look at. A push on the stick gives it back
var _was := 1.0
func _clear(a: float) -> void:                                   # the buttons and bars step aside
	if a == 1.0 and _was == 1.0: return
	_was = a; var own: Array = [m.glass._c, game.face.get("toast"), game.face.get("dark")]
	for n: Node in m.pic.hud.get_children(): if n is CanvasItem and n not in own: n.modulate.a = a
	if own[1] is CanvasItem: own[1].modulate.a *= a              # what he says waits as well: the face sets this one anew in every frame
const SHOTS := [      # until, place ("lamp" "anchor" "seat" "me"), how high over it, pitch, far
	[4.0, "", 0, 0, 0], [12.0, "lamp", 15.0, -34.0, 23.0], [20.0, "lamp", 1.5, 38.0, 27.0], [30.0, "anchor", 21.0, -30.0, 27.0], [41.5, "anchor", 7.5, -4.0, 29.0], [47.5, "anchor", 12.0, -16.0, 25.0], [54.5, "anchor", 20.0, -38.0, 27.0], [62.5, "seat", 0.9, 32.0, 9.5], [76.0, "anchor", 9.0, -5.0, 36.0]]
func look() -> void:
	var s := running(); var dt: float = m.get_process_delta_time(); var want := 0.0; var shot: Array = []
	if s >= 0.0 and m.near_me(m.places.sig.p) < 75.0 and not game.me.dead and not game.under(game.me.p):
		for q: Array in SHOTS: if shot.is_empty() and s < float(q[0]): shot = q
		want = 1.0 if shot and shot[1] != "" else 0.0
	_stick = 2.5 if game.input.move.length() > 0.5 and s < 62.0 else maxf(0.0, _stick - dt); if _stick > 0.0: want = 0.0
	_cam = move_toward(_cam, want, dt * (0.55 if want > 0.0 else 0.9)); _clear(1.0 - ease_(_cam)); if _cam <= 0.001: _cam_is = []; return
	var e: RefCounted = game.eye; var a: Variant = m.fact("anchor"); if a == null: return
	if shot and shot[1] != "":
		var p: Vector3 = {"lamp": m.places.sig.p, "anchor": m.land(a[1], a[2]), "seat": m.land(a[3], a[4])}[shot[1]]; var to := [p + Vector3(0, float(shot[2]), 0), deg_to_rad(float(shot[3])), float(shot[4])]
		if _cam_is.is_empty(): _cam_is = [e.at, e.pitch, e.far]
		if shot[1] == "seat" and _cam_is[0].distance_to(to[0]) > 45.0: _cam_is = to.duplicate()
		var f := 1.0 - exp(-dt * 1.5); _cam_is = [_cam_is[0].lerp(to[0], f), lerpf(_cam_is[1], to[1], f), lerpf(_cam_is[2], to[2], f)]
	if _cam_is.is_empty(): return
	var w := ease_(_cam); var at: Vector3 = e.at.lerp(_cam_is[0], w); var pitch: float = lerpf(e.pitch, _cam_is[1], w); var far: float = lerpf(e.far, _cam_is[2], w); var c := at + Vector3(sin(e.yaw) * cos(pitch), sin(pitch), cos(e.yaw) * cos(pitch)) * far
	if shot and shot[1] == "seat" and w > 0.9:
		for k in 8:                                            # no hill between the eye and the stool
			var free := true; for i in range(1, 9): var q: Vector3 = at.lerp(c, i / 9.0); if game.country.height_at(q.x, q.z) > q.y - 0.3: free = false
			if free: break
			pitch += 0.09; c = at + Vector3(sin(e.yaw) * cos(pitch), sin(pitch), cos(e.yaw) * cos(pitch)) * far
	var low: float = game.country.height_at(clampf(c.x, -199, 199), clampf(c.z, -199, 199)) + 1.0; if c.y < low: at.y += low - c.y
	var j: float = e.shake * 0.2; var q := Time.get_ticks_msec() * 0.001; m.pic.see(at + Vector3(sin(q * 47.0), cos(q * 53.0), 0) * j, e.yaw, pitch, far, 42.0)
