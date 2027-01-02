extends Node
## The train and what lies on it, drawn. Meshes: train/make/*.py (train.py engine and wagons, arms.py guns and ammunition, cars.py what stands and lies about, trinkets.py), look at one: train/tools/show.gd.
##   setup(game) prepare() pose(dt)
##   kick(gun number, k) it has fired     loaded(gun number) set down or whacked (that a load goes in, it sees by itself)     hit(place) the hull was hit     angle(gun number) where it points now     spare_kick 0..1
##   gun(number, transform, angle) draws one, also the carried one      ammo_mesh(n, small) y -.5 to .5      goods(kind "gun" "ammo" "trinket" "wagon" "mend" "coins", n, transform, colour) draws one thing of any kind, foot at 0, about 1 high
##   nod(trinket id) it jumps on its line: it has just worked      lean(place) -> Transform3D how the wagon under this place leans now: put it before whatever stands there
## Where things are: game.deck (core/deck.gd); what is there: game.S guns cars holes stock shelf stands hooks spare boiler hull.
## A gun's numbers (_g): back m along the barrel, sq squashed (+ short and fat), fired s since, load [ammo, s since, from where], side which cup holds the load that is fired now, droop 0..1 empty
const Mesh_ := preload("res://core/mesh.gd")
const Fig := preload("res://picture/fig.gd")
const BIG := 1.3                                                 # guns are toys: larger than true
const FLY := 0.20                                                # s from the hands until the door shuts
const AWAY := Transform3D(Basis(), Vector3(0, -300, 0))
const AMMO := "train/mesh/ammo_"
var game: Node
var pic: Node
var spare_kick := 0.0
var _g := {}
var _jolt := Vector3.ZERO                                       # the whole train gives way, and its speed
var _joltv := Vector3.ZERO
var _tilt: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]      # of each wagon: radians, and how fast
var _wheel := 0.0
var _steam_t := 0.0
var _heat := 0.0
var _was := {"shots": 0, "shelf": -1, "holes": [], "cars": [], "hens": {}, "loot": 0, "stock": []}
var _nods := {}                                                 # number of the trinket -> [turn, its speed, hop, its speed, shine]
var _fresh := {}                                                # number of the trinket -> [s since it was won, from where]
var _patches: Array = []                                        # [place, turn, s]: what was mended shows it
var _gone: Array = []                                           # wagons that roll away: [kind, x, s]
var _eng := Fig.new(0.0, 1.0, 1.0)
var _hen := Fig.new(0.3, 0.5, 1.0)
var _lamp := Fig.new(0.1, 0.5, 1.0)
func setup(g: Node) -> void: game = g; pic = g.pic; g.happened.connect(_heard)
func _gun(i: int) -> Dictionary:
	if not _g.has(i): _g[i] = {"a": 0.0, "back": 0.0, "backv": 0.0, "sq": 0.0, "sqv": 0.0, "m": -9, "fig": Fig.new(0.1, 0.6, 1.0), "fired": 9.0, "load": [], "n": 0, "side": 0, "droop": 0.0, "open": 0.0, "left": -1, "whiff": 0.0, "pop": 0.0}
	return _g[i]
func kick(i: int, k: float) -> void:
	var q := _gun(i); q.back = -0.20 * k; q.backv = -1.6 * k; q.sq = 0.24; q.sqv = 2.0; q.fired = 0.0; q.pop = 1.0; var m: int = game.S.guns[i][1]
	if m < 0: return
	var d := Vector3(cos(q.a), 0, sin(q.a)); _joltv -= d * 0.9 * k; var c: int = game.deck.mounts.get(game.data.id("mounts", m), game.deck.mounts.tail).car; for n in _tilt.size(): _tilt[n].y -= d.z * k * (0.72 if n == c else 0.20)
	if i == game.me.at: game.stop(0.034)                         # the shot stands in the picture for two frames: that is its weight
func loaded(i: int) -> void: var q := _gun(i); if game.S.guns[i][2].size() <= q.n: q.sqv += 5.0; q.backv -= 1.2
func hit(p: Vector3) -> void:
	_joltv.z -= signf(p.z) * 1.4; var c: int = game.deck.car_at(p.x); for n in _tilt.size(): _tilt[n].y += signf(p.z) * (0.5 if n == c else 0.12)
func angle(i: int) -> float: return _gun(i).a
func lean(p: Vector3) -> Transform3D: return _on(game.deck.car_at(p.x))
func _on(c: int) -> Transform3D: var b := Basis(Vector3.RIGHT, _tilt[clampi(c, 0, 3)].x); var q := Vector3(0, 0.55, 0); return Transform3D(b, q - b * q + _jolt + Vector3(0, 0.02 * sin(game.dist * 2.1 + c) * minf(game.speed / 12.0, 1.0), 0))
func ammo_mesh(n: int, small := false) -> ArrayMesh: return Mesh_.get_(AMMO + game.data.id("ammo", n) + ("_low" if small or pic.tier == 2 else ""))
func _m(k: String) -> ArrayMesh: return Mesh_.get_("train/mesh/" + k)
func prepare() -> bool:
	for n: String in ["engine", "larder", "hatstand", "flat_canteen", "flat_henhouse", "top_canteen", "top_henhouse", "gun", "gun_wide", "gun_low", "gun_wide_low", "mount", "shell", "toolbox", "piano", "bun", "hen", "henegg", "hole0", "hole1", "patch", "balloon", "plate", "cog", "loot", "lid", "line2", "up_iron", "up_copper", "up_chute", "lamp"]: _m(n)
	for k: String in game.data.ids.ammo: Mesh_.get_(AMMO + k); Mesh_.get_(AMMO + k + "_low")
	for k: String in game.data.ids.trinkets: _m("tk_" + k)
	_g.clear(); return true
# ------------------------------------------------------------------ what happens on it
func _heard(w: String, a: Variant) -> void:
	if pic == null: return
	match w:
		"kill": for k: String in ["doorbell", "copper_wire", "bellows"]: nod(k)
		"bolt": nod("copper_wire")
		"did": match str(a):
			"mend": nod("glue_pot")
			"bat": nod("tennis_racket")
			"load": nod("big_apron"); nod("peppermint")
			"coal": nod("hot_mitts"); nod("tea_cosy")
		"coins": nod("piggy_bank")
		"phase": if a in ["home", "map"]: _patches.clear()
func nod(id: String) -> void: var n: int = game.data.no("trinkets", id); if game.S.has(id): var q: Array = _nods.get_or_add(n, [0.0, 0.0, 0.0, 0.0, 0.0]); q[1] += 9.0 * (1.0 if randf() < 0.5 else -1.0); q[3] = 3.4; q[4] = 1.0
func _watch(dt: float) -> void:                                  # what has changed since the last picture
	var S: RefCounted = game.S; var ids: Dictionary = game.data.ids
	if S.shots > _was.shots and S.shots - _was.shots < 9:
		for q: Array in S.shelf: for d: Dictionary in game.data.trinket(ids.trinkets[q[0]]).get("does", []): if d.when == "shot" and (d.has("every") and S.shots % maxi(2, int(d.every) - (1 if q[1] else 0)) == 0 or d.has("per_coins") and S.coins > 9): nod(ids.trinkets[q[0]]); break
	_was.shots = S.shots
	if _was.shelf >= 0 and S.shelf.size() > _was.shelf and S.shelf.size() - _was.shelf < 3: for i in range(_was.shelf, S.shelf.size()): _fresh[S.shelf[i][0]] = [0.0, game.me.p + Vector3(0, 2.2, 0)]
	_was.shelf = S.shelf.size(); for n: int in _fresh.keys(): _fresh[n][0] += dt; if _fresh[n][0] > 0.8: _fresh.erase(n); nod(ids.trinkets[n]); game.fx.flash(_hook(maxi(0, S.shelf.size() - 1)) - Vector3(0, 0.3, 0), Color("#ffe066"), 1.8, 0.3, 1)
	for h: Array in _was.holes: if not S.holes.any(func(x: Array) -> bool: return x[0] == h[0]) and S.phase == "fight" and game.deck.tail() < h[1]: _patches.append([Vector3(h[1], 1.2, h[2]), h[0] * 1.3, 0.0]); if _patches.size() > 10: _patches.pop_front()
	_was.holes = S.holes.duplicate(); for q: Array in _patches: q[2] += dt
	var l: Array = game.deck.cars.map(func(c: Dictionary) -> Array: return [c.kind, c.mid]); if l.size() < _was.cars.size() and S.phase == "fight": for c: Array in _was.cars.slice(l.size()): _gone.append([c[0], c[1], 0.0])
	_was.cars = l
func _spring(dt: float) -> void:
	_joltv += (-_jolt * 260.0 - _joltv * 17.0) * dt; _jolt += _joltv * dt
	for i in _tilt.size():
		var broken: float = 0.05 if i >= 2 and i < game.S.cars.size() and game.S.cars[i][1] >= float(game.data.d.rules.wagon.broken_at) else 0.0; var q := _tilt[i]; q.y += (-(q.x - broken) * 210.0 - q.y * 11.0) * dt; q.x += q.y * dt; _tilt[i] = q
	for q: Array in _nods.values(): q[1] += (-q[0] * 150.0 - q[1] * 5.0) * dt; q[0] += q[1] * dt; q[3] -= 16.0 * dt; q[2] = maxf(0.0, q[2] + q[3] * dt); q[4] = maxf(0.0, q[4] - dt * 1.8)
# ------------------------------------------------------------------ a picture
func pose(dt: float) -> void:
	if pic == null: return
	var S: RefCounted = game.S; var d: RefCounted = game.deck; var t: float = pic.t; var left := minf(dt, 0.06); while left > 0.0: _spring(minf(left, 0.0167)); left -= 0.0167
	_watch(dt); _wheel += game.speed * dt / 0.56; var heat: String = S.heat(); _heat = move_toward(_heat, {"cold": 0.0, "warm": 0.33, "hot": 0.66, "red": 1.0}[heat], dt); var go: float = clampf(game.speed / 12.0, 0.0, 1.4); var chug := sin(_wheel * 2.0) * minf(go, 1.0)
	for i: int in d.cars.size():
		var c: Dictionary = d.cars[i]; var on := _on(i); if c.kind == "engine": _engine(on, c.mid, t, chug, heat)
		else: _car(c.kind, on * Transform3D(Fig.R(0, 0, 0.25 * sin(game.dist * 0.9 + c.mid)) if go > 0.1 else Basis(), Vector3(c.mid, 0, 0)), i)
		if i: pic.draw(_m("plate"), Transform3D(Basis(Vector3.RIGHT, (_tilt[i].x + _tilt[i - 1].x) * 0.5), Vector3(c.x1 + 0.35, 0, 0) + _jolt))
	for i in range(_gone.size() - 1, -1, -1):
		var q: Array = _gone[i]; q[2] += dt; var a: float = q[2]; if a > 0.5: _gone.remove_at(i); continue
		_car(q[0], Transform3D(Fig.R(a * 30.0, a * 26.0, a * 22.0), Vector3(q[1] - a * (3.0 + game.speed * 0.5) - a * a * 8.0, 0.8 * sin(a * 6.0) * a, 0)), -1)
	_guns(dt, t); _larder(t); _line(dt, t); _things(t); _smoke(dt, t, go, heat); _hurt(t)
	spare_kick = maxf(0.0, spare_kick - dt * 6.0)               # his own look: crew/spare.gd
# ------------------------------------------------------------------ the wagons
func _engine(on: Transform3D, mid: float, t: float, chug: float, heat: String) -> void:
	var f := _eng; var Z := Vector3.BACK; var S: RefCounted = game.S; var k: float = S.hull / maxf(S.full, 1.0) if S.phase not in ["home", "over"] else 1.0; f.bone(1, Transform3D(Basis(Z, -_wheel), Vector3(1.05, 0.56, 0.62))); f.bone(2, Transform3D(Basis(Z, -_wheel), Vector3(-0.85, 0.56, 0.62))); f.bone(3, Transform3D(Basis(Z, -_wheel * 1.8), Vector3(-2.9, 0.44, 0.62)))
	var move: float = minf(1.0, game.speed * 0.1); var sad := 1.0 if k < 0.25 else 0.0; f.p(4, Vector3(1.05 + cos(-_wheel) * 0.24, 0.56 + sin(-_wheel) * 0.24, 0.62)); var sw := sin(t * 5.1) * 7.0 * move; f.bone(5, Transform3D(Fig.R(sw, -64, -14 + sw * 0.4 - 24.0 * sad), Vector3(2.50, 2.50 - 0.12 * sad, 0.42))); f.bone(6, Transform3D(Fig.R(0, 0, sin(t * 7.0) * 26.0 * move), Vector3(1.05, 3.85, 0.55)))
	f.bone(7, AWAY if k < 0.5 else Transform3D()); var red: float = 0.022 * sin(t * 34.0) + 0.03 if heat == "red" else 0.008 * sin(t * 4.0) * _heat
	var x := on * Transform3D(Fig.R(0, 0, 0.5 * chug) * Basis.from_scale(Vector3(1.0, 1.0 + red, 1.0 + red)), Vector3(mid, 0.025 * chug, 0)); pic.figure(_m("engine"), f, x, Color.WHITE.lerp(Color(1.0, 0.80, 0.72), clampf((_heat - 0.66) * 3.0, 0.0, 1.0)))
	if k < 0.5:                                                 # one eye hangs out of her face on its spring
		var p := Vector3(4.55 + 0.05 * sin(t * 6.0), 0.55 + 0.10 * sin(t * 9.0) * move, 1.45); _lamp.p(0, Vector3(4.12, 1.12, 1.15)); _lamp.p(2, Vector3(4.75, 1.15, 1.35)); _lamp.bone(1, Transform3D(Fig.R(20.0 * sin(t * 7.0) * move, 0, -38), p)); pic.figure(_m("lamp"), _lamp, x)
	if sad > 0.0 and fmod(t, 0.5) < 0.25: for i in 2: var a := fmod(t * 1.9 + i * 0.5, 1.0); pic.draw(Mesh_.get_("fx/mesh/drop"), pic.bill(x * Vector3(2.5 - 0.5 * i + (0.7 - 1.4 * i) * a, 3.2 + 0.7 * a - 1.6 * a * a, 0.9), 0.4, 0.4 - 0.8 * i), Color.WHITE, Color.BLACK, false)
	for q: Array in [["hull_1", "up_iron"], ["hull_2", "up_copper"], ["coal_1", "up_chute"]]: if S.unlocked(q[0]): pic.draw(_m(q[1]), x)
	if S.has("tea_cosy"): var n: Array = _nods.get(game.data.no("trinkets", "tea_cosy"), [0.0, 0, 0.0]); pic.draw(_m("tk_tea_cosy"), x * Transform3D(Fig.R(0, 20, 5.0 * sin(t * 3.0) * move + 20.0 * n[0]) * 1.45, Vector3(0.55, 4.25 + n[2] * 0.4, 0)))
func _car(k: String, x: Transform3D, c: int, colour := Color.WHITE) -> void:      # its middle at x = 0, deck at 1.2
	match k:
		"turret": pic.draw(_m("hatstand"), x, colour)
		"canteen", "henhouse":
			pic.draw(_m("flat_" + k), x, colour); pic.draw(_m("top_" + k), x * Transform3D(Basis(), Vector3(0, 1.2, 0)), colour); var S: RefCounted = game.S; var q: Array = S.cars[c] if c >= 0 and c < S.cars.size() else [0, 0.0, 0.0, 1]; var def: Dictionary = game.data.d.train.wagons[k].does; var ripe: float = clampf(q[2] / float(def.get("bun_every", def.get("load_every", 9.0))), 0.0, 1.0); var t: float = pic.t
			if k == "canteen":
				for i in 3: var s: float = 1.0 if i < q[3] else 0.25 + 0.65 * ripe if i == q[3] else 0.0; if s > 0.0: pic.draw(_m("bun"), x * Transform3D(Fig.sq(1.0 + (0.06 * sin(t * 6.0 + i) if s == 1.0 else 0.0)) * (1.3 * s), Vector3(-0.05 + i * 0.36 if i else -0.42, 2.28, 0.22 - 0.3 * (i % 2))), colour if s == 1.0 else colour * Color(1.0, 0.92, 0.80))
			else: _hens(x, q, ripe, t, colour)
		_: pic.draw(_m("larder"), x, colour); if game.S.unlocked("shelf_1") and c >= 0: pic.draw(_m("line2"), x)
func _hens(x: Transform3D, q: Array, ripe: float, t: float, colour: Color) -> void:      # bones: 0 body 1 head 2 3 wings 4 tail. She looks at whoever is nearest, heaves when it is nearly time, ducks in tunnels
	var w: Dictionary = _was.hens; var me: Vector3 = x.affine_inverse() * game.me.p; var turn := clampf(rad_to_deg(atan2(me.x, maxf(me.z + 0.3, 0.3))), -65.0, 65.0); w.turn = lerpf(w.get("turn", 0.0), turn, 0.12); var heave := maxf(0.0, ripe - 0.8) * 5.0
	if w.get("n", 0) < q[3]: w.laid = t
	w.n = q[3]; var laid: float = maxf(0.0, 1.0 - (t - float(w.get("laid", -9.0))) * 2.5); var low: float = game.land.tunnel if game.get("land") else 0.0; var s := 1.0 + 0.025 * sin(t * 2.4) + 0.05 * heave * sin(t * 24.0) - 0.3 * laid * cos(t * 20.0); var b := Transform3D(Fig.sq(s), Vector3(0, 0, 0)); var h := _hen
	h.bone(0, b); h.bone(1, Transform3D(Fig.R(8.0 * low + 4.0 * sin(t * 1.7), snappedf(w.turn, 9.0), 6.0 * sin(t * 0.9)) * (1.0 + 0.1 * laid), Vector3(0, (1.30 - 0.5 * low) * s + 0.25 * laid, 0.26))); for i in 2: var z := 1.0 - 2.0 * i; h.bone(2 + i, Transform3D(Fig.R(0, 0, z * (6.0 + 60.0 * laid * absf(sin(t * 26.0)))), Vector3(z * 0.66, 0.70 * s, -0.02)))
	h.bone(4, Transform3D(Fig.R(-22.0 + 10.0 * heave * sin(t * 20.0), 0, 0), Vector3(0, 0.72 * s, -0.58))); pic.figure(_m("hen"), h, x * Transform3D(Basis.from_scale(Vector3.ONE * 1.15), Vector3(0, 1.88, -0.12)), colour)
	for i: int in q[3]: pic.draw(_m("henegg"), x * Transform3D(Fig.R(14, 0, 12 - 12 * i) * 1.25, Vector3(-0.42 + 0.42 * i, 1.84, 0.50)), colour)
# ------------------------------------------------------------------ the guns
func _guns(dt: float, t: float) -> void:
	var S: RefCounted = game.S; var d: RefCounted = game.deck; var used: Array = S.used(); var holds: bool = game.me.gun >= 0; var full: bool = not game.me.held.is_empty()
	for n: String in d.mounts: if not used.has(n): var m: Dictionary = d.mounts[n]; var k := 0.5 + 0.5 * sin(t * 8.0); pic.draw(_m("mount"), _on(m.car) * Transform3D(Basis.from_scale(Vector3.ONE * (1.0 + (0.10 * k if holds else 0.0))), m.p), Color.WHITE, Color(0, 0.5 * k if holds else 0.0, 0, 0), false)
	if S.run.size() > 7 and S.run[6] > 0 and d.mounts.has("l1"): pic.draw(_m("piano"), _on(d.mounts.l1.car) * Transform3D(Fig.R(0, 0, 2.0 * sin(game.dist * 1.3)) * 1.1, d.mounts.l1.p))
	var aims := {}; for q: Dictionary in game.players.values(): if q.at >= 0: aims[q.at] = q.aim
	for i: int in S.guns.size():
		var g: Array = S.guns[i]; var s := _gun(i); _gun_moves(i, s, g, dt, full); if g[1] < 0: s.m = -1; continue
		var m: Dictionary = d.mounts.get(game.data.id("mounts", g[1]), d.mounts.tail); if s.m != g[1]: s.m = g[1]; s.a = m.mid
		if aims.has(i): s.a = lerp_angle(s.a, aims[i], 1.0 - exp(-dt * 40.0))
		gun(i, _on(m.car) * Transform3D(Basis(), m.p), s.a)
func _gun_moves(i: int, s: Dictionary, g: Array, dt: float, full: bool) -> void:
	var n: int = g[2].size(); var left := dt; while left > 0.0: var w := minf(left, 0.0167); s.backv += (-s.back * 300.0 - s.backv * 20.0) * w; s.back += s.backv * w; s.sqv += (-s.sq * 420.0 - s.sqv * 13.0) * w; s.sq += s.sqv * w; left -= w
	s.fired += dt; s.pop = maxf(0.0, s.pop - dt * 5.0)
	if n > s.n and g[1] >= 0:                                   # somebody has put a load in: it flies from his hands into the door at the back
		var from := game.mount_p(g[1]) as Vector3; var best := 2.6; var p := from + Vector3(0, 2.2, 0); for q: Dictionary in game.players.values(): var l: float = (q.p - from).length(); if l < best: best = l; p = q.p + Vector3(0, 2.5, 0)
		s.load = [g[2][-1][0], 0.0, p]; s.open = 1.0
	elif n < s.n and n == 1: s.side = 1 - s.side
	s.n = n
	if s.load:
		var was: float = s.load[1]; s.load[1] += dt
		if was < FLY and s.load[1] >= FLY: s.open = 0.0; s.sq = 0.10; s.sqv = 9.0; s.backv += 2.4; s.pop = 1.0; var d := Vector3(cos(s.a), 0, sin(s.a)); _joltv += d * 0.35; if g[1] >= 0: game.fx.clunk(game.mount_p(g[1]) + Vector3(0, 1.15, 0) - d * 1.0, d)
		if s.load[1] > 0.6: s.load = []
	var hungry: bool = n < int(game.data.gun(game.data.id("guns", g[0])).holds) and g[3] <= 0.0
	if s.load.is_empty() or s.load[1] > 0.3: s.open = lerpf(s.open, (1.0 if full and hungry else 0.35 if n == 0 else 0.0), 1.0 - exp(-dt * 14.0))
	s.droop = lerpf(s.droop, 1.0 if n == 0 and s.fired > 0.35 and s.load.is_empty() else 0.0, 1.0 - exp(-dt * (5.0 if n == 0 else 26.0))); s.want = 1.0 if full and hungry else 0.0
	if s.fired < 1.1 and g[1] >= 0: s.whiff -= dt; if s.whiff < 0.0 and s.fired > 0.18: s.whiff = 0.11; var d := Vector3(cos(s.a), 0, sin(s.a)); pic.born(game.mount_p(g[1]) + d * 1.9 + Vector3(0, 1.25, 0), d * 0.5 + Vector3(0, 1.5, 0), pic.SMOKE, 0.42 * (1.3 - s.fired), 0.7, pic.smoke, -0.6, 2.0, 0.35, randf() * 6.0, 0.2)
func _gun_at(f: RefCounted, kind: String, x: Transform3D, a: float, s: Dictionary, colour := Color.WHITE, flash := 0.0, plain := false) -> Array:      # -> [carriage, breech], where they are in the world
	var t: float = pic.t; var wide := kind == "widemouth"; var back: float = s.get("back", 0.0); var sq: float = clampf(s.get("sq", 0.0), -0.28, 0.42); var droop: float = s.get("droop", 0.0); var fired: float = s.get("fired", 9.0); var want: float = s.get("want", 0.0); var y := Basis(Vector3.UP, -a)
	var gulp := 0.0; if s.get("load", []) and s.load[1] > FLY: gulp = s.load[1] - FLY
	var beg := want * absf(sin(t * 7.0)); var rock := y * Fig.R(0, 0, -back * 26.0); var hop := Vector3(0, maxf(0.0, -back) * 0.30 + 0.03 * beg, 0); var X1 := Transform3D(rock, y * Vector3(back * 0.45, 0, 0) + hop)
	var b := y * Fig.R(0, 0, 4.0 - back * 62.0 - 7.0 * droop + 9.0 * beg); var X2 := Transform3D(b * Basis.from_scale(Vector3(1.0 - sq, 1.0 + sq * 0.6, 1.0 + sq * 0.6)), X1 * Vector3(0, 0.74 if wide else 0.80, 0) + b * Vector3(back * 0.75, 0, 0))
	var belly := 1.0 + 0.55 * exp(-fired * 16.0) + (0.50 * sin(clampf(gulp / 0.16, 0.0, 1.0) * PI) if gulp > 0.0 and gulp < 0.16 else 0.0) + 0.03 * sin(t * 5.0) * (1.0 - droop); var mouth := 1.0 + 0.75 * exp(-fired * 13.0) * cos(fired * 26.0) + (0.34 * sin(clampf((gulp - 0.10) / 0.18, 0.0, 1.0) * PI) if gulp > 0.10 and gulp < 0.28 else 0.0)
	var wob := droop * (3.0 * sin(t * 4.3) + 2.0 * sin(game.dist * 1.7)); var x4 := X2 * Transform3D(Fig.R(0, 0, (-9.0 if wide else -17.0) * droop + wob * 0.4), Vector3(0.05, 0, 0)); var p5 := 0.46 if wide else 0.60
	f.bone(0, Transform3D()); f.bone(1, X1); f.bone(2, X2); f.bone(4, x4 * Transform3D(Basis.from_scale(Vector3(1, belly, belly)), Vector3(-0.05, 0, 0))); f.bone(5, x4 * Transform3D(Fig.R(0, 0, (-16.0 if wide else -40.0) * droop + wob), Vector3(p5 - 0.05, 0, 0)) * Transform3D(Basis.from_scale(Vector3(2.0 - mouth if mouth < 1.4 else 0.6, mouth, mouth)), Vector3.ZERO) * Transform3D(Basis(), Vector3(-p5, 0, 0)))
	f.bone(3, Transform3D(y * Basis(Vector3.BACK, t * 9.0 if back < -0.01 else 0.0), y * Vector3(-0.02, 0.50, 0.62 if wide else 0.46))); f.bone(6, X2 * Transform3D(Fig.R(0, 0, -118.0 * float(s.get("open", 0.0))), Vector3(-0.72, 0.28, 0) if wide else Vector3(-0.82, 0.25, 0)))
	pic.figure(_m(("gun_wide" if wide else "gun") + ("_low" if pic.tier == 2 or plain else "")), f, x, colour, Color(0, flash, 0, 0)); return [x * X1, x * X2]
func gun(i: int, x: Transform3D, a: float) -> void:
	var g: Array = game.S.guns[i]; var s := _gun(i); var out: bool = g[3] > 0.0; if out: s.droop = 1.0
	var at := _gun_at(s.fig, game.data.id("guns", g[0]), Transform3D(x.basis.scaled(Vector3.ONE * BIG), x.origin), a, s, Color.WHITE if not out else Color(0.66, 0.62, 0.80), 0.5 * exp(-s.fired * 40.0), pic.tier == 1 and i != game.me.at and i > 0)      # whole only the first one and the one I shoot with
	if out and fmod(pic.t + i, 0.35) < 0.02: game.fx.spark(x.origin + Vector3(0, 1.3, 0))
	var full: int = game.S.shots_of(i); for k: int in g[2].size():      # what is in it stands in the cups beside it and sinks with every shot
		if k == g[2].size() - 1 and s.load and s.load[1] < FLY: continue
		var side: float = 1.0 if (k + s.side) % 2 == 0 else -1.0; var up: float = -0.36 * (1.0 - float(g[2][k][1]) / maxf(full, 1)) + (0.16 * sin(s.pop * PI) if k == 0 or s.load else 0.0); pic.draw(ammo_mesh(g[2][k][0], true), at[0] * Transform3D(Fig.R(0, pic.t * 20.0, 0).scaled(Vector3.ONE * 0.52), Vector3(-0.16, 0.50 + up, side * 0.74)))
	if s.load and s.load[1] < FLY + 0.05:                        # on its way: an arc to the door, then straight in
		var t: float = s.load[1]; var k := clampf(t / (FLY * 0.72), 0.0, 1.0); var k2 := clampf((t - FLY * 0.72) / (FLY * 0.5), 0.0, 1.0); var b: Basis = (at[1] as Transform3D).basis.orthonormalized() * Fig.R(0, 0, -90); var door: Vector3 = at[1] * Vector3(-1.35, 0.02, 0); var p: Vector3 = (s.load[2] as Vector3).lerp(door, k) + Vector3(0, 0.7 * sin(k * PI), 0); p = p.lerp(at[1] * Vector3(-0.45, 0, 0), k2)
		pic.draw(ammo_mesh(s.load[0]), Transform3D(Basis(Basis().get_rotation_quaternion().slerp(b.get_rotation_quaternion(), k)) * (lerpf(1.0, 0.78, k) * (1.0 - 0.5 * k2)), p), Color.WHITE, Color(0, 0.0, 0, 0))
# ------------------------------------------------------------------ the larder: crates, the washing line
func _crate(k: int) -> Vector3: return [Vector3(-2.925, 1.44, 0), Vector3(-4.575, 1.44, 0), Vector3(-3.75, 1.35, -1.45)][k]
func _larder(t: float) -> void:
	var S: RefCounted = game.S; var on := _on(1); while _was.stock.size() < 3: _was.stock.append([-1, 0, 0.0])
	for i in 3:
		var p := _crate(i); var has: bool = i < S.stock.size(); var w: Array = _was.stock[i]; w[2] = maxf(0.0, w[2] - 0.06)
		if i == 2 and has: pic.draw(_m("loot"), on * Transform3D(Fig.R(0, 8, 0) * Basis.from_scale(Vector3(0.86, 0.70, 0.86)), Vector3(p.x, 1.2, p.z)))
		if not has:
			if i < 2 and S.phase != "home": pic.draw(_m("lid"), on * Transform3D(Fig.R(0, 0, 0), Vector3(p.x, 1.92, p.z)))
			continue
		var n: int = S.stock[i][1]; if w[0] != S.stock[i][0] or n != w[1]: w[2] = 1.0; w[0] = S.stock[i][0]; w[1] = n
		if n <= 0: continue
		var hop: float = 0.34 * sin(w[2] * PI); var near: bool = game.me.held.size() < game.me.carries() and game.me.target.get("place", -1) == i; if near: hop += 0.10 * absf(sin(t * 8.0))
		pic.draw(ammo_mesh(S.stock[i][0], pic.tier > 0), on * Transform3D(Fig.R(0, 20 + 30 * sin(t * 1.3 + i), 0) * 0.74, p + Vector3(0, 0.42 + hop, -0.10)))
		for k in mini(n - 1, 3 if pic.tier == 0 else 2): pic.draw(ammo_mesh(S.stock[i][0], true), on * Transform3D(Fig.R(14, k * 80, [12, -14, 4][k]) * 0.42, p + [Vector3(-0.15, 0.18, 0.22), Vector3(0.15, 0.20, 0.20), Vector3(0.0, 0.14, 0.30)][k]))
func _hook(i: int) -> Vector3:                                   # where the trinket hangs: eight on the long line, what is more on the second
	var up := i >= 8; var n: int = game.S.shelf.size(); var x: float = (i - (mini(n, 8) - 1) * 0.5) * 0.66 if not up else (i - 8 - (n - 9) * 0.5) * 0.7; return Vector3(-3.85 + x, (2.66 + 0.030 * x * x) if not up else 3.34 + 0.06 * x * x, -1.74)
func _line(_dt: float, t: float) -> void:
	var S: RefCounted = game.S; var on := _on(1); var go: float = minf(game.speed / 12.0, 1.0)
	for i: int in S.shelf.size():
		var n: int = S.shelf[i][0]; var q: Array = _nods.get(n, [0.0, 0.0, 0.0, 0.0, 0.0]); var id: String = game.data.id("trinkets", n); var p := _hook(i) + Vector3(0, q[2] * 0.5, 0); var size: float = 0.84 + 0.20 * q[4]; if id == "piggy_bank": size *= 1.0 + minf(S.coins, 90) * 0.005
		var b := Fig.R(0, 8.0 * sin(t * 1.1 + i * 2.0), 7.0 * sin(t * 2.3 + i) * (0.3 + go) - 8.0 * go) * Basis(Vector3.BACK, q[0]); var x := on * Transform3D(b * size, p)
		if _fresh.has(n): var k: float = clampf(_fresh[n][0] / 0.8, 0.0, 1.0); var e := k * k * (3.0 - 2.0 * k); x = Transform3D(Fig.R(0, 720.0 * e, 0) * lerpf(1.9, 0.84, e), (_fresh[n][1] as Vector3).lerp(p, e) + Vector3(0, 1.6 * sin(k * PI), 0))
		pic.draw(_m("tk_" + id), x, Color.WHITE if not S.shelf[i][1] else Color(1.12, 1.08, 0.92), Color(0, 0.10 + 0.5 * maxf(0.0, q[4] - 0.5), 0, 0), false)
		if S.shelf[i][1] and fmod(t * 0.7 + i * 0.37, 1.0) < 0.22: pic.draw(Mesh_.get_("fx/mesh/glint"), pic.bill(x * Vector3(0.18, -0.35, 0.2), 0.34 * sin(fmod(t * 0.7 + i * 0.37, 1.0) / 0.22 * PI), t, 0.4), Color.WHITE, Color.BLACK, false)
# ------------------------------------------------------------------ what lies about
func goods(kind: String, n: int, x: Transform3D, c := Color.WHITE) -> void:      # foot at 0, about 1 high and wide
	if pic == null: return
	match kind:
		"ammo": pic.draw(ammo_mesh(n), x * Transform3D(Basis(), Vector3(0, 0.5, 0)), c)
		"trinket": pic.draw(_m("tk_" + game.data.id("trinkets", n)), x * Transform3D(Basis(), Vector3(0, 1.0, 0)), c)
		"gun": var f := Fig.new(0.1, 0.6, 1.0); _gun_at(f, game.data.id("guns", n), x * Transform3D(Basis.from_scale(Vector3.ONE * 0.62), Vector3(-0.1, 0, 0)), 0.0, {}, c)
		"wagon": _car(game.data.id("wagons", n), x * Transform3D(Basis.from_scale(Vector3.ONE * 0.24), Vector3(0, 0, 0)), -1, c)
		"mend": pic.draw(_m("toolbox"), x, c)
		"coins": for i in 3: pic.draw(Mesh_.get_("fx/mesh/coin"), x * Transform3D(Fig.R(68.0 if i < 2 else 84.0, 30.0 * i, 20.0 * i) * 0.62, Vector3([-0.26, 0.26, 0.0][i], [0.3, 0.32, 0.72][i], [0.1, 0.0, 0.15][i])), c)
		_: pic.draw(_m("cog"), x * Transform3D(Basis(), Vector3(0, 0.5, 0)), c)
func _things(t: float) -> void:
	var S: RefCounted = game.S
	for h: Array in S.holes: pic.draw(_m("hole%d" % (int(h[0]) % 2)), lean(Vector3(h[1], 0, 0)) * Transform3D(Basis(Vector3.UP, h[0] * 1.3) * 1.15, Vector3(h[1], 1.215, h[2])), Color.WHITE, Color.BLACK, false)
	for q: Array in _patches: pic.draw(_m("patch"), lean(q[0]) * Transform3D(Basis(Vector3.UP, q[1]) * (1.0 + 0.5 * maxf(0.0, 1.0 - q[2] * 6.0)), q[0] + Vector3(0, maxf(0.0, 0.5 - q[2] * 4.0), 0)), Color.WHITE, Color.BLACK, false)
	for h: Array in S.hooks:                                    # a crate on a balloon, what is in it on top
		var sway := Fig.R(0, 14.0 * sin(t + h[0]), 7.0 * sin(t * 1.7 + h[0])); var x := Transform3D(sway, Vector3(h[2], 0.95 + 0.14 * sin(t * 2.0 + h[0]), h[3] * 2.75)); pic.draw(_m("loot"), x * Transform3D(Basis.from_scale(Vector3(0.9, 0.7, 0.9)), Vector3.ZERO)); pic.draw(_m("balloon"), x, {"coins": Color("#ffd23e"), "ammo": Color("#ef4a3a")}.get(h[1], Color("#ff8fb0")))
		if h[1] == "ammo": pic.draw(_m("shell"), x * Transform3D(Fig.R(0, 0, -14) * 0.9, Vector3(0, 0.75, 0)))
		else: goods(str(h[1]), 0, x * Transform3D(Basis.from_scale(Vector3.ONE * 0.8), Vector3(0, 0.30, 0)))
	if S.phase not in ["loot", "stop"]: return
	var off: float = S.plat - game.dist if S.phase == "stop" else 0.0; var no := 0
	for s: Array in S.stands:
		if s[1] not in ["trinket", "ammo", "gun", "wagon", "mend", "coins"]: continue
		no += 1; if s[7]: continue
		var near: bool = game.me.target.get("stand", []) == s; var size: float = {"ammo": 1.18, "trinket": 1.35, "gun": 0.95, "wagon": 1.1, "mend": 1.0}.get(s[1], 1.0); var p := Vector3(s[2] + off, 1.2, s[3]); var turn := Fig.R(0, 24.0 * sin(t * 1.4 + no) + (-28.0 if s[1] in ["gun", "wagon"] else 0.0), 0); var hop: float = 0.10 * absf(sin(t * 6.0)) if near else 0.04 * sin(t * 2.6 + no)
		if S.phase == "stop": goods(s[1], s[4], Transform3D(turn * (size * 0.72), p + Vector3(0, 0.55 + hop, 0))); continue
		var fall: float = clampf((S.t - 0.12 * no) / 0.42, 0.0, 1.0); var land: float = (S.t - 0.12 * no - 0.42); p.y += 11.0 * (1.0 - fall * fall); var q: float = 1.0 - 0.34 * exp(-maxf(land, 0.0) * 9.0) * cos(land * 26.0) if land > 0.0 else 1.1
		if land > 0.0 and land < 0.06 and _was.loot != s[0]: _was.loot = s[0]; game.fx.dust(p); game.eye.shake = maxf(game.eye.shake, 0.3); game.sound.play("clank", p)
		var x := Transform3D(Fig.sq(q), p); pic.draw(_m("loot"), x); if near: pic.draw(game.fx._ring_mesh, Transform3D(Basis.from_scale(Vector3(0.95, 1, 0.95)), p + Vector3(0, 0.04, 0)), Color("#ffe066"), Color.BLACK, false)
		goods(s[1], s[4], x * Transform3D(turn * size, Vector3(0, 0.40 + hop, 0)))
func costs() -> String: return load("res://train/tools/costs.gd").new().of(game)      # do="x train.costs()": what is drawn, by name
static func rnd(i: float) -> float: return fposmod(sin(i * 127.1 + 11.7) * 43758.5453, 1.0)
func _hurt(t: float) -> void:                                    # broken wagons smoke, she too when half her hull is gone
	var S: RefCounted = game.S; if S.phase != "fight": return
	var l := []; if S.hull < S.full * 0.5: l.append([Vector3(4.0, 2.9, 0.5), 1.0 if S.hull < S.full * 0.25 else 0.7])
	for c in range(2, mini(S.cars.size(), game.deck.cars.size())): var k: float = S.cars[c][1] / float(game.data.d.rules.wagon.broken_at); if k > 0.4: l.append([Vector3(game.deck.cars[c].mid + 1.2, 1.5, 0.3), minf(k, 1.0) * 1.15])
	for i in l.size(): for j in 3: var k := t * 0.9 + j / 3.0 + i * 0.17; var a := fposmod(floorf(k * 12.0) / 12.0, 1.0); pic.air(l[i][0] + Vector3(-2.6 * a * minf(game.speed * 0.1, 1.0), 2.0 * a, 0.2 * sin(floorf(k) * 3.0)), (0.45 + 0.9 * a) * l[i][1], pic.SMOKE, Color("#6a5286"), rnd(floorf(k) + j * 5.0), maxf(0.0, a * 1.2 - 0.3), j)
func _smoke(dt: float, t: float, go: float, heat: String) -> void:      # out of the chimney in beats; it lies down in the wind; quicker and whiter the hotter. Posed anew every frame: 12 pictures a second
	_steam_t += dt * (1.6 + 3.4 * go + 2.5 * _heat); var T := floorf(_steam_t * 4.0) / 4.0; var top := Vector3(5.73, 4.75, 0) + _jolt; var s: Color = pic.smoke; var c := s.lerp({"cold": Color("#8f86b0"), "warm": s, "hot": Color("#fff8ea"), "red": Color("#ffc9a0")}[heat], 0.5); var lie := 0.15 + 0.85 * minf(go, 1.0); var n := 13 if pic.tier < 2 else 9
	for i in n: var a := (i + fposmod(T, 1.0)) / n; var k := i - floorf(T); pic.air(top + Vector3(-9.5 * pow(a, 1.2) * lie, 1.1 * sqrt(a) + 1.7 * a + 2.0 * a * (1.0 - lie), -3.6 * a) + Vector3(rnd(k), rnd(k + 9), rnd(k + 5)) * 0.7 * a, (0.85 + 2.1 * pow(a, 0.8)) * (0.72 if heat == "cold" else 1.0), pic.SMOKE, c.lerp(Color("#d79ab4") if pic.night < 0.5 else Color("#5a68a8"), a * 0.5), rnd(k + 2), maxf(0.0, a * 1.25 - 0.35), rnd(k) * 0.8 - 0.4)
	if _heat > 0.6: for i in 3: var k := t * 2.6 + i / 3.0; var a := fposmod(floorf(k * 5.0) / 5.0, 1.0); pic.air(top + Vector3(-0.9 * a * go, 0.9 * a - 0.1, 0.1), (0.9 - 0.5 * a) * (1.25 if heat == "red" else 0.8), pic.FIRE, Color("#ffb05a"), rnd(floorf(k) + i * 7.0), a * 0.5, a * 2.0 + i)      # flames in the chimney when she is hot
	if heat == "red": for i in 4: var k := t * 3.4 + i / 4.0; var a := fposmod(floorf(k * 5.0) / 5.0, 1.0); pic.air(Vector3(3.3, 3.55, 0.3) + Vector3(-0.3 - 2.0 * a, 1.5 * a, 0.5 * a + (i % 2) * 0.1), 0.35 + 0.8 * a, pic.SMOKE, Color("#ffffff"), rnd(floorf(k) + i * 3.0), 0.2 + a * 0.7, i)      # the whistle screams
	if go > 0.1:
		for i in 4: var a := (i + fposmod(T * 1.3, 1.0)) / 4.0; pic.air(Vector3(6.55 - a * 2.4, 0.45 + a * 0.4, 2.2 + a * 0.8), 0.4 + a * 0.7, pic.SMOKE, s, rnd(i - floorf(T * 1.3) + 50), 0.25 + a * 0.7)
		var q := Mesh_.get_("fx/mesh/spark"); for i in 14: var k := t * 3.1 + rnd(i); var a := fposmod(k, 1.0); var m := floorf(k); var v := Vector3(-3.4 - 2.5 * rnd(m + i), 1.9 * rnd(m * 3 + i) + 0.4, 1.5 * rnd(m * 7 + i)); pic.draw(q, pic.wedge(Vector3([5.4, 3.5, -1.4, -6.0][i % 4], 0.05, 1.7 if i % 4 < 2 else 1.3) + v * a * 0.55 - Vector3(0, 1.2 * a * a, 0), v - Vector3(0, 2.4 * a, 0), (0.34 * (1.0 - a) + 0.06) * go, 0.34 * (1.0 - a) + 0.05), Color.WHITE, Color.BLACK, false)
	pic.dab(Vector3(9.25, 2.0, 2.0), Vector3(2.9, -0.6, 2.2).lerp(Vector3(4.6, -0.9, 2.2), pic.night), 1.5 + 1.3 * maxf(pic.night, game.land.tunnel), Color("#ffe27a"), 0.3, pic.BEAM)
