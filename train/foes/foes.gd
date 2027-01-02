extends Node
## All that comes at the train. The host thinks (think), everybody shows (pose). Numbers: data/foes.json. How one of them looks: foes/looks.gd, the boss foes/boss_look.gd, how they go to pieces foes/ends.gd. foes/tools/sheet.tscn shows them on a clean field.
##   setup(game)   all: [Foe]   get_(id)   alive() how many that count for the wave   clear()
##   spawn(kind, side "l" "r" "back" "front" "air", gold) -> Foe            host
##   hurt(id, harm, shove, states, who, how)   host: somebody hit it; how: "shot" "swat" "bolt" "burst" "burn" "bat" "tunnel" "gulp"
##   think(dt) host     pose(dt) all     pack() -> Array   see(older, newer, share) what the host says, on the guests
##   throws [{id how a b t flight foe}] forks, eggs, straw on their way: land where b says; landed(throw) is decided by game/host/me      throw_(args) show one    bat_(id)
##   marks() -> [[place, radius, 0..1 how soon, colour kind 0 harm 1 good], ...]   rings on the ground, to be drawn by fx
## ACTS: what travels; append only. "wind" is the sign before a blow, always; f.t its seconds, f.aim the place it will hit
const ACTS := ["come", "run", "wind", "blow", "back", "leap", "aboard", "gnaw", "stun", "open", "leave"]
const STATES := ["burning", "sticky", "chilled", "frozen", "stunned", "driven"]
const Deck := preload("res://core/deck.gd")
const WIDE := {"bumpkin": 0.62, "burr": 0.52, "stilter": 0.85, "pufferhen": 0.8, "lightfinger": 0.8, "gatecrasher": 1.05, "bale": 1.3, "bellwether": 0.85, "wirewalker": 0.75, "signal": 0.8}
class Foe:
	var id := 0; var kind := ""; var no := 0; var def := {}; var p := Vector3.ZERO; var v := Vector3.ZERO; var act := "come"; var t := 0.0; var hp := 1.0; var life := 1.0; var st := {}; var side := 1; var gold := false
	var aim := Vector3.ZERO; var boss := false; var size := 1.0; var dummy := false
	var x := 0.0; var pause := 0.0; var age := 0.0; var n := 0; var took := 0; var way: Array = []; var part := 0; var who := ""       # host only
	var soft := 0.0; var soft_t := 0.0; var dead := false; var flash := 0.0; var sq := 0.0; var sqv := 0.0; var turn := 0.0; var push := Vector3.ZERO; var pushv := Vector3.ZERO; var gone := 0.0; var was := Vector3.ZERO; var vel := Vector3.ZERO; var run := 0.0; var shown := false; var ended := false; var how := ""; var dir := Vector3.ZERO      # for the eyes only
	func at() -> Vector3: return p + push
	func has(s: String) -> bool: return st.get(s, 0.0) > 0.0
	func shut() -> bool: return def.has("shield") and act not in ["wind", "blow", "open", "stun"] and not has("frozen")
	func aboard() -> bool: return act in ["aboard", "gnaw"] or (kind == "burr" and act == "stun" and absf(p.z) < 2.0)
	func r() -> float: return 2.4 if boss else float(WIDE.get(kind, 0.6)) * (1.3 if gold else 1.0) * (1.1 if side == -1 and not aboard() else 1.0)      # as wide as the eye sees it
var game: Node
var data: RefCounted
var all: Array[Foe] = []
var throws: Array[Dictionary] = []
var _by := {}
var _next := 1
var looks: RefCounted
func setup(g: Node) -> void: game = g; data = g.data; looks = preload("res://foes/looks.gd").new(); looks.setup(g)
func get_(id: int) -> Foe: return _by.get(id)
func alive() -> int: return all.reduce(func(a: int, f: Foe) -> int: return a + (0 if f.dead or f.kind in ["bale", "signal"] else 1), 0)
func clear() -> void: all.clear(); _by.clear(); throws.clear()
func _add(id: int, no: int, gold: bool) -> Foe:
	var f := Foe.new(); f.id = id; f.no = no; f.gold = gold; f.boss = no >= 100; f.kind = "signal" if no == 99 else data.id("bosses", no - 100) if f.boss else data.id("foes", no)
	f.def = SIGNAL if no == 99 else data.d.foes.bosses[f.kind] if f.boss else data.foe(f.kind); f.size = float(f.def.size) * (float(data.d.foes.gold.size) if gold else 1.0); all.append(f); _by[id] = f; return f
const SIGNAL := {"name": "Signal", "how": "signal", "life": 1, "size": 1.6, "pace": 0, "sign": 0, "coins": [0, 0], "lane": "mid"}
func _drop(f: Foe) -> void: _end(f); all.erase(f); _by.erase(f.id)
func _end(f: Foe) -> void: if f.dead and not f.ended: f.ended = true; if looks.has_method("end"): looks.end(f, f.dir, f.how)
# ------------------------------------------------------------------ places
func lane(n: String) -> float: return float(data.d.train.lanes.get(n, {"tail": 3.5, "track": 0.0, "wire": 6.2, "air": 0.0}.get(n, 5.0)))
func out(f: Foe) -> Vector3: return Vector3(0, 0, f.side) if absi(f.side) == 1 else Vector3(-1, 0, 0) if f.side == 0 else Vector3(1, 0, 0)      # side -1 l, 1 r, 0 behind, 2 ahead, 3 above
func edge(f: Foe, x: float) -> Vector3:
	var d: RefCounted = game.deck
	if f.side == 0: return Vector3(d.tail(), 0, clampf(x, -1.5, 1.5))
	if f.side == 2: return Vector3(d.nose(), 0, 0)
	return Vector3(x, 0, 0.0 if f.side == 3 else f.side * Deck.HALF)
const TALL := {"stilter": 1.5, "bellwether": 1.4}                 # so much nearer on the far side, or the upper edge of the picture cuts off his hat
func far(f: Foe) -> float:
	if f.boss: return 5.6 if f.side > 0 else 6.2 if f.side == 2 else 4.6      # from the edge to her middle; on the near side she would hide the train
	if f.def.get("lane", "") == "wire": return 2.7 if f.side == -1 else 3.8
	return lane(str(f.def.get("lane", ""))) - (float(TALL.get(f.kind, 0.0)) if f.side == -1 else 0.5 if f.side == 1 else 0.0)
func high(f: Foe) -> float: return (1.5 if f.side == -1 else 0.6) if f.def.get("lane", "") == "wire" else Deck.Y + minf(lane("air"), 2.4) if f.side == 3 else 0.0      # what it stands or flies on
# ------------------------------------------------------------------ the host's head
func spawn(kind: String, side: String, gold := false) -> Foe:
	var S: RefCounted = game.S; var n: int = game.count(); var sc: Dictionary = data.d.rules.scale; var no: int = 99 if kind == "signal" else 100 + data.no("bosses", kind) if data.d.foes.bosses.has(kind) else data.no("foes", kind)
	var f := _add(game.host.id(), no, gold); var rng: RandomNumberGenerator = game.host.rng; f.side = {"l": -1, "r": 1, "back": 0, "front": 2, "air": 3}.get(side if not f.boss else str(f.def.parts[0].side), 1)
	if f.def.get("lane", "") == "track" and not f.boss: f.side = 2
	var k: float = (1.0 + float(sc.life_per_column) * game.host.column()) * data.by(sc.boss_life if f.boss else sc.life, n) * (float(data.d.foes.gold.life) if gold else 1.0) * (float(data.d.fights.hard.life) if S.fight and S.fight[3] else 1.0)
	f.life = float(f.def.life) * k; f.hp = f.life; f.x = _slot(f); f.pause = rng.randf_range(0.6, 2.2) + (0.8 if f.boss else 0.0)
	var d: RefCounted = game.deck; var l := far(f); var e := edge(f, f.x)
	match f.side:
		0: f.p = Vector3(d.tail() - 24.0, 0, e.z * 2.0)
		2: f.p = Vector3(d.nose() + 46.0, 0, 0)
		3: f.p = Vector3(d.tail() - 16.0, high(f) + 1.0, rng.randf_range(-1, 4))
		_: f.p = Vector3(d.tail() - 15.0 if rng.randf() < 0.6 else f.x - 8.0, 0, f.side * (Deck.HALF + l + 9.0))
	if f.def.get("lane", "") == "wire": f.p.y = high(f); f.p.z = f.side * (Deck.HALF + l); f.p.x = d.tail() - 15.0
	if kind == "signal": f.p = Vector3(d.nose() + 15.0, 0, f.side * (Deck.HALF + 4.2))
	return f
func _slot(f: Foe) -> float:                                     # a place beside the train where nobody runs yet
	var d: RefCounted = game.deck; var rng: RandomNumberGenerator = game.host.rng; var best := -1.0; var o := 0.0
	for i in 7:
		var x := rng.randf_range(d.tail() + 1.2, d.nose() - 1.4) if f.side not in [0, 2] else rng.randf_range(-1.4, 1.4); var near := 99.0
		for q in all: if q != f and q.side == f.side and not q.dead: near = minf(near, absf(q.x - x))
		if f.side not in [0, 2]: near = minf(near, 6.0) * (0.35 + rng.randf()) * _worth(x) * (0.25 if f.side == -1 and x > -0.6 and x < 3.2 else 0.5 if f.side == 1 and x > d.nose() - 3.5 else 1.0)      # not behind the awning of the cab, seldom under the buttons
		if near > best: best = near; o = x
	return o
func _worth(x: float) -> float: var a: Dictionary = data.d.rules.aim_at; var c: int = game.deck.car_at(x); return float(a.engine if c == 0 else a.larder if c == 1 else a.extra)
func think(dt: float) -> void:
	var b: Dictionary = data.d.arms.states
	for f: Foe in all.duplicate():
		if f.dead: f.gone += dt; if f.gone > 0.2: _drop(f)
		if f.dead: continue
		f.age += dt; if f.dummy: f.pause = 9.0; f.act = "run"; f.t = 0.0
		if f.has("burning"): _burn(f, dt, float(b.burning.harm_per_s) * (float(b.burning.if_sticky) if f.has("sticky") else 1.0))
		if f.dead: continue
		for s: String in f.st.keys():
			f.st[s] -= dt
			if f.st[s] <= 0.0: f.st.erase(s); if s == "frozen": f.st["safe"] = float(b.frozen.then_safe_s)
		if f.has("frozen"): f.p.x -= 1.2 * dt; continue
		var pace := (float(b.sticky.pace) if f.has("sticky") else 1.0) * (float(b.chilled.pace) if f.has("chilled") else 1.0) * (1.3 if f.has("driven") else 1.0)
		f.t += dt; f.pause -= dt * (2.0 if f.has("driven") else 1.0) / (1.4 if f.has("sticky") else 1.0) / data.by(data.d.rules.scale.foe_pause, game.count())
		if f.act == "stun":
			_go(f, edge(f, f.x) + out(f) * maxf(far(f), 3.0) + _up(f), 3.0, dt); if f.t > 0.9: _act(f, "run"); f.pause = maxf(f.pause, 1.0)
			continue
		if f.act == "run" and absi(f.side) == 1 and not f.boss:          # two never run in one place: one would not see the one behind
			for q in all: if q != f and not q.dead and not q.boss and q.side == f.side and absf(q.p.x - f.p.x) < f.r() + q.r() + 0.5: f.x = clampf(f.x + (signf(f.p.x - q.p.x) if q.p.x != f.p.x else 1.0) * dt * 1.5, game.deck.tail() + 0.6, game.deck.nose() - 0.8)
		if f.boss: _boss(f, dt, pace)
		else:
			match str(f.def.get("how", "")):
				"ram", "gate": _ram(f, dt, pace)
				"gnaw": _burr(f, dt, pace)
				"bale": _bale(f, dt)
				"signal": f.p.x -= 4.2 * dt; if f.p.x < game.deck.tail() - 14.0: _drop(f)
				"steal": _thief(f, dt, pace)
				_: _range(f, dt, pace)
func _burn(f: Foe, dt: float, per_s: float) -> void:
	f.gone += dt
	if f.gone > 0.5: f.gone = 0.0; hurt(f.id, per_s * 0.5 * (2.0 if f.kind == "bale" else 1.0), Vector3.ZERO, [], "", "burn")
func _act(f: Foe, a: String) -> void: f.act = a; f.t = 0.0
func _up(f: Foe) -> Vector3: return Vector3(0, high(f), 0)
func _go(f: Foe, to: Vector3, pace: float, dt: float) -> float:   # towards it, softly; how far it still is
	var d := to - f.p; var far_ := d.length(); var want := d.limit_length(1.0) * pace * clampf(0.4 + far_ * 0.5, 0.6, 4.0); f.v = f.v.lerp(want, 1.0 - exp(-dt * 5.0)); f.p += f.v * dt; return far_
func _home(f: Foe) -> Vector3: return edge(f, f.x + sin(f.age * 0.7 + f.id) * 0.9) + out(f) * (far(f) * _squeeze(f) + sin(f.age * 1.1 + f.id * 2.0) * 0.35) + _up(f)
func _squeeze(f: Foe) -> float: return 0.42 if game.host.in_tunnel and absi(f.side) == 1 else 1.0
func _sign(f: Foe) -> float: return float(f.def.sign)
func _next_pause(f: Foe) -> void: f.pause = float(f.def.pause) * game.host.rng.randf_range(0.85, 1.2)
func _ram(f: Foe, dt: float, pace: float) -> void:
	match f.act:
		"come", "run":
			var l := _go(f, _home(f), float(f.def.pace) * pace, dt)
			if f.act == "come" and l < 1.6: _act(f, "run")
			elif f.act == "run" and f.pause <= 0.0 and _turn(f): f.aim = edge(f, game.deck.spot(f.p.x) if absi(f.side) == 1 else f.p.z); f.aim.y = Deck.Y; _act(f, "wind"); f.x = f.aim.x if absi(f.side) == 1 else f.x
		"wind":
			_go(f, Vector3(f.aim.x, 0, f.aim.z) + out(f) * (0.75 + f.size * 0.5 + (1.3 if f.def.has("shield") else 0.0)), 6.0, dt);                        # so near that a shovel over the rail reaches it
			if f.t >= _sign(f): _act(f, "blow"); f.v = -out(f) * 4.0
		"blow":
			f.v += -out(f) * 46.0 * dt; f.p += f.v * dt; if str(f.def.get("how", "")) == "gate" and f.t < 0.1: f.v = -out(f) * 3.0
			if (f.p - edge(f, f.x)).dot(out(f)) < (1.35 if f.def.has("shield") else f.size * 0.42): game.host.blow(f, str(f.def.get("how", "")), f.aim, float(f.def.harm) * _gold(f), bool(f.def.hole)); f.v = out(f) * 7.0; _next_pause(f); _act(f, "open" if f.def.has("shield") else "back")      # his gate stays open for a while, as he promised
		"back", "open":
			f.v *= exp(-3.0 * dt); f.p += f.v * dt; if f.t > 0.45: _go(f, _home(f), float(f.def.pace) * pace, dt)
			if f.t > (float(f.def.shield.open_after) if f.def.has("shield") else 0.9): _act(f, "run")
func _gold(f: Foe) -> float: return float(data.d.foes.gold.harm) if f.gold else 1.0
func _turn(f: Foe) -> bool: return all.reduce(func(a: int, q: Foe) -> int: return a + (1 if q != f and q.act == "wind" and not q.boss and q.def.get("how", "") not in ["bale", "steal"] else 0), 0) < int(data.by(data.d.rules.scale.signs_at_once, game.count()))      # never all at once: each sign can be read
func _burr(f: Foe, dt: float, pace: float) -> void:
	match f.act:
		"come", "run":
			var l := _go(f, _home(f), float(f.def.pace) * pace, dt); if f.act == "come" and l < 1.2: _act(f, "run")
			elif f.act == "run" and f.t > float(f.def.leap_after) and _aboard() < int(data.by(data.d.rules.scale.aboard_most, game.count())) and _turn(f):
				f.aim = game.deck.walk(edge(f, f.p.x if absi(f.side) == 1 else f.p.z) - out(f) * 1.0, 0.5); f.aim.y = Deck.Y; _act(f, "wind")
		"wind": _go(f, edge(f, f.aim.x if absi(f.side) == 1 else f.aim.z) + out(f) * lane("near"), 3.0, dt); if f.t >= _sign(f): _act(f, "leap"); f.v = f.p
		"leap":
			var k := minf(f.t / 0.55, 1.0); f.p = f.v.lerp(f.aim, k) + Vector3(0, 2.2 * sin(k * PI), 0); if k >= 1.0: f.p = f.aim; f.v = Vector3.ZERO; f.pause = 1.2; _act(f, "aboard"); _want(f)
		"aboard":
			var d := f.aim - f.p; d.y = 0.0; if d.length() > 0.25: f.p = game.deck.walk(f.p + d.normalized() * 2.3 * pace * dt, 0.4)
			elif f.pause <= 0.0: _act(f, "gnaw")
		"gnaw": if f.t >= _sign(f): game.host.blow(f, "gnaw", Vector3(f.p.x, Deck.Y, clampf(f.p.z, -1.6, 1.6)), float(f.def.harm), true); _next_pause(f); _act(f, "aboard"); _want(f)
func _want(f: Foe) -> void: var rng: RandomNumberGenerator = game.host.rng; f.aim = game.deck.walk(Vector3(game.deck.spot(f.p.x + rng.randf_range(-3.5, 3.5)), Deck.Y, rng.randf_range(-1.5, 1.5)), 0.45)
func _aboard() -> int: return all.reduce(func(a: int, q: Foe) -> int: return a + (1 if q.aboard() or q.act == "leap" else 0), 0)
func _range(f: Foe, dt: float, pace: float) -> void:
	var rng: RandomNumberGenerator = game.host.rng
	match f.act:
		"come", "run":
			if str(f.def.get("how", "")) == "egg": f.x += clampf(_prey().x - f.x, -1.0, 1.0) * dt * 1.2
			var to := _home(f); if f.side == 3: to.z = 0.7 + sin(f.age * 0.5 + f.id) * 1.6       # over the heads, never so far back that one does not see her
			if f.def.get("lane", "") == "wire": to.z = f.side * (Deck.HALF + far(f))
			var l := _go(f, to, float(f.def.pace) * pace, dt); if f.act == "come" and l < 2.0: _act(f, "run")
			elif f.act == "run" and f.pause <= 0.0 and _turn(f):
				match str(f.def.get("how", "")):
					"fork": f.aim = _prey() + Vector3(rng.randf_range(-0.5, 0.5), 0, rng.randf_range(-0.4, 0.4))
					"egg": f.aim = Vector3(f.p.x, 0, clampf(f.p.z, -1.4, 1.4))
					"zap":
						var g: Array = game.S.guns.filter(func(q: Array) -> bool: return q[1] >= 0 and q[3] <= 0.0); if g.is_empty(): f.pause = 2.0; return
						f.n = game.S.guns.find(g[rng.randi() % g.size()]); f.aim = game.mount_p(game.S.guns[f.n][1])
					"bell": f.aim = f.p
				if str(f.def.get("how", "")) in ["fork", "egg"]: f.aim = game.deck.walk(f.aim, 0.5); f.aim.y = Deck.Y
				_act(f, "wind")
		"wind":
			f.v *= exp(-4.0 * dt); f.p += f.v * dt; if f.t < _sign(f): return
			match str(f.def.get("how", "")):
				"fork", "egg": game.host.throw(f, str(f.def.get("how", "")), f.aim, float(f.def.flight))
				"zap": if f.n < game.S.guns.size(): game.S.guns[f.n][3] = float(f.def.gun_out); game.say("fx", ["zap", f.id, f.aim.x, f.aim.y, f.aim.z])
				"bell": for q in all: if q != f and q.p.distance_to(f.p) < float(f.def.drives.radius): q.st["driven"] = float(f.def.drives.secs)
			if str(f.def.get("how", "")) == "bell": game.say("fx", ["bell", f.id])
			_next_pause(f); _act(f, "run")
func _prey() -> Vector3:                                         # somebody of the crew, where he will be in a moment
	var l: Array = game.crew_p(); return l[game.host.rng.randi() % l.size()] if l else Vector3(0, Deck.Y, 0)
func _bale(f: Foe, dt: float) -> void:
	var n: float = game.deck.nose(); f.p.x = n + 1.2 + 45.0 * maxf(0.0, 1.0 - f.t / float(f.def.sign)) * (1.0 if not f.has("sticky") else 1.0); f.aim = Vector3(n - 0.4, Deck.Y, 0); f.act = "wind"
	if f.t >= float(f.def.sign): game.host.blow(f, "bale", f.aim, float(f.def.harm), true); _kill(f, "", "self")
func _thief(f: Foe, dt: float, pace: float) -> void:
	match f.act:
		"come", "run":
			var l := _go(f, _home(f), float(f.def.pace) * pace * 1.6, dt); if f.act == "come" and l < 1.0: _act(f, "run"); f.pause = 1.0
			elif f.act == "run" and f.age > float(f.def.stays) + 6.0: _act(f, "leave")
			elif f.act == "run" and f.pause <= 0.0 and f.took < int(f.def.steals_most) and game.S.coins > 0: f.aim = Vector3(game.deck.tail(), Deck.Y, 0); _act(f, "wind")
		"wind":
			_go(f, _home(f), 2.0, dt); if f.t < _sign(f): return
			var n: int = mini(int(f.def.steals), game.S.coins); game.S.coins -= n; f.took += n; game.say("fx", ["steal", f.id, n]); _next_pause(f); _act(f, "run")
		"leave": f.p.x -= 9.0 * dt; if f.p.x < game.deck.tail() - 26.0: _drop(f)
func _boss(f: Foe, dt: float, _pace: float) -> void:
	var parts: Array = f.def.parts; var k := f.hp / f.life; var d: RefCounted = game.deck
	while f.part < parts.size() - 1 and k < float(parts[f.part].until): f.part += 1; f.way = []; var w: String = parts[f.part].side; var to: int = {"l": -1, "r": 1, "front": 2}[w]; f.way = [Vector3(d.tail() - 9.0, 0, f.side * 7.0), Vector3(d.tail() - 9.0, 0, to * 7.0)] if to != 2 else [Vector3(d.nose() + 9.0, 0, f.side * 7.0)]; f.side = to; f.x = -2.5 if to == -1 else 1.0; _act(f, "come")
	var q: Dictionary = parts[f.part]
	match f.act:
		"come":
			if f.way: if _go(f, f.way[0], 3.4, dt) < 1.5: f.way.pop_front()
			if f.way: return
			if _go(f, edge(f, f.x) + out(f) * far(f), 3.4, dt) < 1.4: _act(f, "run"); f.pause = 1.2
		"run":
			if f.side != 2:
				var to := clampf(_prey().x, d.tail() + 2.2, d.nose() - 2.0); if f.side == -1 and to > -3.2: to = -3.2 if to < 3.0 else 6.4      # never behind the awning of the cab, where one would not see her
				f.x += clampf(to - f.x, -1.0, 1.0) * dt * (1.4 if absf(to - f.x) < 4.0 else 3.0)
			_go(f, edge(f, f.x) + out(f) * (far(f) + sin(f.age * 1.3) * 0.3), 2.6, dt)
			if f.pause <= 0.0: f.who = q.blows[f.n % q.blows.size()]; f.n += 1; f.aim = edge(f, f.p.x); f.aim.y = Deck.Y; f.aim -= out(f) * 0.6; f.took = {"reel": 0, "straw": 1, "spill": 2}[f.who]; _act(f, "wind")
		"wind":
			var b: Dictionary = f.def.blows[f.who]
			if f.who == "reel": _go(f, edge(f, f.aim.x) + out(f) * (far(f) + (1.3 if f.side == 1 else 0.4 if f.side == -1 else 0.0)), 3.4, dt)        # she draws back to strike, so the ring on the deck is not hidden behind her
			else: f.v *= exp(-4.0 * dt); f.p += f.v * dt
			if f.t < float(b.sign): return
			match f.who:
				"reel": _act(f, "blow"); return
				"straw": for i in int(b.shots): var p := _prey() + Vector3(game.host.rng.randf_range(-1.2, 1.2) * i, 0, 0); p = d.walk(p, 0.5); p.y = Deck.Y; game.host.throw(f, "straw", p, float(b.flight) + 0.25 * i)
				"spill": for l: Array in b.foes: for i in roundi(float(l[1]) * data.by(data.d.rules.scale.foes, game.count()) + 0.2): var c := spawn(l[0], "l" if f.side == -1 else "r"); c.p = f.p; c.act = "come"
			f.pause = float(q.pause); _act(f, "run")
		"blow":
			f.p += -out(f) * 11.0 * dt; if (f.p - edge(f, f.x)).dot(out(f)) < 2.6: game.host.blow(f, "reel", f.aim, float(f.def.blows.reel.harm), true); _act(f, "open")
		"open": if f.t > float(f.def.soft.open_after_blow): f.pause = float(q.pause); _act(f, "run")
# ------------------------------------------------------------------ being hit (host)
func hurt(id: int, harm: float, shove: Vector3, states: Array, who: String, how: String) -> void:
	var f := get_(id); if f == null or f.dead: return
	if f.kind == "signal": f.hp = 0.0; game.host.points(f); _kill(f, who, how); return
	f.hp -= harm; f.soft = maxf(0.0, f.soft - harm); var heavy := 1.0 if f.size < 1.6 else 0.35 if not f.boss else 0.0
	if how != "burn": f.v += shove * heavy * 3.0; if f.act == "wind" and f.kind == "bellwether": _next_pause(f); _act(f, "run")
	for s: String in states: _state(f, s)
	if f.act in ["wind", "come", "run", "blow", "back"] and how in ["swat", "bat"] and not f.boss and f.def.get("how", "") != "bale": _act(f, "stun"); f.v = out(f) * 9.0
	elif how == "swat" and f.aboard(): f.p = game.deck.walk(f.p, 0.3) if f.hp > 0.0 else f.p
	if f.hp <= 0.0: _kill(f, who, how)
func _state(f: Foe, s: String) -> void:
	var b: Dictionary = data.d.arms.states; var boss := f.boss
	match s:
		"burning": f.st["burning"] = 4.0
		"sticky": f.st["sticky"] = 5.0
		"chilled":
			if f.has("safe") or f.has("frozen"): return
			if f.has("chilled") and not boss: f.st.erase("chilled"); f.st["frozen"] = float(b.frozen.secs)
			else: f.st["chilled"] = 5.0
		"frozen": if not boss: f.st["frozen"] = float(b.frozen.secs)
func _kill(f: Foe, who: String, how: String) -> void:
	if f.dead: return
	f.dead = true; f.gone = 0.0; f.how = how; game.host.killed(f, who, how)
func off(f: Foe, how: String) -> void: _kill(f, "", how)
# ------------------------------------------------------------------ on the line
func pack() -> Array:
	var o := []
	for f in all:
		if f.dead: continue
		var s := 0; for i in STATES.size(): if f.has(STATES[i]): s |= 1 << i
		var w := f.act in ["wind", "leap", "gnaw", "blow"]; o.append([f.id, f.no + (1000 if f.gold else 0), f.p.x, f.p.z, f.p.y, ACTS.find(f.act), snappedf(f.t, 0.01), ceili(f.hp), ceili(f.life), s, f.side + 1, f.aim.x if w else 0, f.aim.z if w else 0, f.took if f.boss else 0])
	return o
const Pack := preload("res://net/pack.gd")
func see(a: Array, b: Array, k: float) -> void:
	var old := {}; for q: Variant in a: if q is Array and q.size() >= 14: old[q[0]] = q
	var there := {}
	for q: Variant in b:
		if not q is Array or q.size() < 14: continue
		for i in 14: if not (q[i] is int or q[i] is float): q[i] = 0
		there[q[0]] = true; var f := get_(q[0]); if f == null: f = _add(q[0], int(q[1]) % 1000, int(q[1]) >= 1000); f.p = Vector3(q[2], q[4], q[3])
		if f.dead: continue
		var w: Array = old.get(q[0], q); f.p = Vector3(lerpf(Pack.num(w[2]), q[2], k), lerpf(Pack.num(w[4]), q[4], k), lerpf(Pack.num(w[3]), q[3], k)); var act: String = ACTS[clampi(int(q[5]), 0, ACTS.size() - 1)]
		if act != f.act: f.act = act
		f.t = lerpf(Pack.num(w[6]) if w[5] == q[5] else q[6], q[6], k); f.hp = q[7]; f.life = maxf(1.0, q[8]); f.side = int(q[10]) - 1; if q[11] != 0 or q[12] != 0: f.aim = Vector3(q[11], Deck.Y, q[12])
		f.took = int(q[13])
		for i in STATES.size():
			if int(q[9]) & (1 << i): f.st[STATES[i]] = 1.0
			else: f.st.erase(STATES[i])
	for f: Foe in all.duplicate(): if not there.has(f.id) and not f.dead: f.gone += 1.0; if f.gone > 2.0 or f.dead: _drop(f)      # the word of its end comes as an event; this is only for one that was missed
func took_over() -> void:                                        # I am the host now: what only he knew begins anew
	for f in all: f.x = f.p.x if absi(f.side) == 1 else f.p.z; f.pause = 1.5; f.gone = 0.0; if f.act in ["leap", "blow"]: _act(f, "back" if f.act == "blow" else "aboard")
	for f in all: if f.boss: var k := f.hp / f.life; while f.part < 2 and k < float(f.def.parts[f.part].until): f.part += 1
# ------------------------------------------------------------------ to be seen
func throw_(id: int, how: String, foe: int, a: Vector3, b: Vector3, secs: float) -> void: 
	var f := get_(foe); if f and how != "egg": a = f.at() + (Vector3(0, 4.2, 0) if f.boss else Vector3(0, 3.5 * (1.15 if f.side == -1 else 1.0), 0))      # out of the hand one sees
	throws.append({"id": id, "how": how, "foe": foe, "a": a, "b": b, "t": 0.0, "flight": maxf(secs, 0.2)})
func thrown(id: int) -> Dictionary:
	for q in throws: if q.id == id: return q
	return {}
static func way_of(q: Dictionary, k: float) -> Vector3: var p: Vector3 = q.a.lerp(q.b, k); p.y = lerpf(q.a.y, q.b.y, k * k) if q.how == "egg" else p.y + 1.7 * 4.0 * k * (1.0 - k); return p
func marks() -> Array:
	var o := []
	for q in throws: o.append([q.b, 0.75, clampf(0.45 + 0.55 * q.t / q.flight, 0.0, 1.0), 0])
	for f in all:
		if f.dead or f.has("frozen"): continue
		if f.act == "wind" and f.def.get("how", "") not in ["bell", "steal", "signal", "zap"]: o.append([f.aim, 2.1 if f.boss and f.took == 0 else 1.1 if f.size > 1.8 else 0.8, clampf(f.t / maxf(float(f.def.get("sign", 1.2)), 0.1), 0.0, 1.0) * (0.45 if f.def.get("how", "") in ["fork", "egg"] else 1.0), 0])
		elif f.act in ["blow", "leap"]: o.append([f.aim, 0.8, 1.0, 0])
		elif f.act == "gnaw": o.append([f.p, 0.6, clampf(f.t / 0.9, 0.0, 1.0), 0])
	return o
func hit_look(f: Foe, strong: float, dir: Vector3) -> void: f.flash = 1.0; f.dir = dir; f.sqv += 9.0 * strong; f.pushv += dir * 7.0 * strong * (0.25 if f.size > 1.8 else 1.0)
func pose(dt: float) -> void:
	for i in range(throws.size() - 1, -1, -1):
		var q := throws[i]; q.t += dt; if q.t >= q.flight: throws.remove_at(i); game.landed(q)
	for f in all:
		f.flash = maxf(0.0, f.flash - dt * 9.0); f.sqv += (-f.sq * 420.0 - f.sqv * 17.0) * minf(dt, 0.02); f.sq += f.sqv * minf(dt, 0.02); f.pushv += (-f.push * 160.0 - f.pushv * 18.0) * minf(dt, 0.02); f.push += f.pushv * minf(dt, 0.02)
		if f.soft > 0.0: f.soft_t += dt; if f.soft_t > 1.2: f.soft = 0.0; f.soft_t = 0.0; f.shown = false
		var v := (f.p - f.was) / maxf(dt, 0.001); f.was = f.p; f.vel = f.vel.lerp(v.limit_length(20.0), 0.3) if dt > 0.004 else f.vel; f.run += dt * (6.0 + v.length() * 0.4)
		if f.dead: _end(f)
		elif f.soft >= f.hp and f.soft > 0.0 and not f.boss:           # I shot it: it bursts here and now, the host's word comes later
			if not f.ended: f.ended = true; if looks.has_method("end"): looks.end(f, f.dir, "shot")
		else: f.ended = false; looks.foe(f, v, dt)
	for q in throws: looks.throw_(q)
	if looks.has_method("tick"): looks.tick(dt)                      # (the tests have a looks.gd that draws nothing)
