extends Node
## The train and what lies on it: stand-ins of FRAME. The TRAIN builder replaces this folder and keeps:  setup(game) prepare() pose(dt)
##   kick(gun number, k) it has fired     loaded(gun number) something was put in, set down or whacked     hit(place) the hull was hit     angle(gun number) where it points now     gun(number, transform, angle) draws one      ammo_mesh(n)   spare_kick 0..1
## Where things are: game.deck (core/deck.gd); what is there: game.S guns cars holes stock shelf stands hooks spare boiler hull.
const Mesh_ := preload("res://core/mesh.gd")
var game: Node
var pic: Node
var spare_kick := 0.0
var _g := {}                                                    # gun -> {a angle, back, backv, sq, sqv, up, upv}
var _cars := {}                                                 # kind@x -> node
var _jolt := Vector2.ZERO                                       # the whole train gives way: z and its speed
var _wheel := 0.0
var _puff := 0.0
var _spare_a := -PI / 2
func setup(g: Node) -> void: game = g; pic = g.pic
func _gun(i: int) -> Dictionary: return _g.get_or_add(i, {"a": 0.0, "back": 0.0, "backv": 0.0, "sq": 0.0, "sqv": 0.0, "m": -9})
func kick(i: int, k: float) -> void: var q := _gun(i); q.back = -0.42 * k; q.backv = -6.0 * k; q.sqv += 15.0 * k; if game.S.guns[i][1] >= 0: _jolt.y -= sin(q.a) * 1.1 * k
func loaded(i: int) -> void: var q := _gun(i); q.sqv -= 9.0; q.backv -= 1.6
func hit(p: Vector3) -> void: _jolt.y += -signf(p.z) * 1.4
func angle(i: int) -> float: return _gun(i).a
func ammo_mesh(n: int) -> ArrayMesh:
	var k: String = game.data.id("ammo", n); var c: String = str(game.data.ammo(k).colour); var key := "ammo_" + k; if Mesh_._all.has(key): return Mesh_.of(key, [])
	match k:
		"doorknob": return Mesh_.of(key, [["ball", Vector3(0, 0.15, 0), Vector3.ZERO, 0.8, c, {"code": 2, "polish": 0.8}], ["rod", Vector3(0, -0.5, 0), Vector3.ZERO, Vector3(0.36, 0.4, 0.36), c, {"code": 2, "polish": 0.8}], ["disc", Vector3(0, -0.56, 0), Vector3.ZERO, Vector3(0.66, 0.1, 0.66), c, {"code": 2, "polish": 0.8}]])
		"hotcoal": return Mesh_.of(key, [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(0.9, 0.8, 0.9), c, {"code": 4}], ["box", Vector3(0, 0.1, 0), Vector3(30, 40, 20), 0.62, "3a2428"]])
		"jam": return Mesh_.of(key, [["rod", Vector3(0, -0.45, 0), Vector3.ZERO, Vector3(0.85, 0.75, 0.85), c, {"polish": 0.9}], ["disc", Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(0.8, 0.2, 0.8), "fff4df"]])
		"icepudding": return Mesh_.of(key, [["cone", Vector3(0, -0.45, 0), Vector3.ZERO, Vector3(1.1, 1.1, 1.1), c, {"code": 3, "polish": 0.9, "through": 0.7}]])
		"thunderjar": return Mesh_.of(key, [["rod", Vector3(0, -0.45, 0), Vector3.ZERO, Vector3(0.8, 0.8, 0.8), "4a5a8a", {"polish": 0.9}], ["ball", Vector3(0, 0.0, 0), Vector3.ZERO, 0.66, c, {"code": 4}], ["disc", Vector3(0, 0.36, 0), Vector3.ZERO, Vector3(0.7, 0.14, 0.7), "aab4be", {"code": 2}]])
	return Mesh_.of(key, [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.75, 1.0), c], ["ball", Vector3(0, 0.35, 0), Vector3.ZERO, 0.2, "fff4df"]])
func _gun_mesh(k: String) -> ArrayMesh:                          # the barrel along +x, turning about 0
	if k == "widemouth": return Mesh_.of("gun_wide", [["rod", Vector3(-0.55, 0.62, 0), Vector3(0, 0, -90), Vector3(0.66, 0.9, 0.66), "b8742e", {"code": 2, "polish": 0.7}], ["rod", Vector3(1.05, 0.62, 0), Vector3(0, 0, 90), Vector3(1.15, 0.85, 1.15), "d08a3a", {"code": 2, "polish": 0.8}], ["disc", Vector3(1.02, 0.62, 0), Vector3(0, 0, -90), Vector3(0.95, 0.06, 0.95), "2a1a1e"]])
	return Mesh_.of("gun_long", [["ball", Vector3(-0.42, 0.6, 0), Vector3.ZERO, Vector3(0.74, 0.7, 0.74), "d9a441", {"code": 2, "polish": 0.8}], ["rod", Vector3(-0.3, 0.6, 0), Vector3(0, 0, -90), Vector3(0.56, 1.35, 0.56), "e0ae4c", {"code": 2, "polish": 0.8}], ["disc", Vector3(0.95, 0.6, 0), Vector3(0, 0, -90), Vector3(0.66, 0.2, 0.66), "c48a2e", {"code": 2, "polish": 0.8}], ["disc", Vector3(1.13, 0.6, 0), Vector3(0, 0, -90), Vector3(0.44, 0.04, 0.44), "2a1a1e"], ["disc", Vector3(0.2, 0.6, 0), Vector3(0, 0, -90), Vector3(0.58, 0.12, 0.58), "b8443a"]])
func _foot_mesh() -> ArrayMesh: return Mesh_.of("gun_foot", [["disc", Vector3(0, 0, 0), Vector3.ZERO, Vector3(0.95, 0.14, 0.95), "5a4a4e"], ["box", Vector3(0, 0.32, 0.3), Vector3.ZERO, Vector3(0.4, 0.5, 0.12), "8a5a3a"], ["box", Vector3(0, 0.32, -0.3), Vector3.ZERO, Vector3(0.4, 0.5, 0.12), "8a5a3a"]])
func _mount_mesh() -> ArrayMesh: return Mesh_.of("mount", [["disc", Vector3(0, 0, 0), Vector3.ZERO, Vector3(0.9, 0.05, 0.9), "d8c49a"], ["disc", Vector3(0, 0.02, 0), Vector3.ZERO, Vector3(0.6, 0.05, 0.6), "7a5a44"]])
func _wheel_mesh() -> ArrayMesh: return Mesh_.of("wheel", [["disc", Vector3(0, 0, 0), Vector3(90, 0, 0), Vector3(1, 0.14, 1), "c8392e"], ["disc", Vector3(0, 0, 0.03), Vector3(90, 0, 0), Vector3(0.76, 0.15, 0.76), "3a3038"], ["box", Vector3(0, 0, 0.1), Vector3.ZERO, Vector3(0.8, 0.12, 0.1), "e8d9b0"], ["box", Vector3(0, 0, 0.1), Vector3.ZERO, Vector3(0.12, 0.8, 0.1), "e8d9b0"]])
func _car_mesh(k: String, l: float) -> ArrayMesh:                # its middle at x = 0, deck at 1.2
	var h: float = l * 0.5; var p: Array = [["box", Vector3(0, 0.98, 0), Vector3.ZERO, Vector3(l, 0.42, 3.8), {"engine": "b8382e", "larder": "3f78a8", "turret": "a8382e", "canteen": "e8b43a", "henhouse": "5a8a4a"}.get(k, "8a6a4a"), {"dark": 0.5}], ["box", Vector3(0, 0.66, 0), Vector3.ZERO, Vector3(l - 0.5, 0.3, 2.2), "3a3038"]]
	var n := roundi(l / 0.62); for i in n: p.append(["box", Vector3(-h + (i + 0.5) * l / n, 1.19, 0), Vector3.ZERO, Vector3(l / n - 0.05, 0.035, 3.72), "c89a62" if i % 2 else "bd8f58", {"dark": 0.0, "polish": 0.1}])
	for s: float in [1.0, -1.0]: p.append(["box", Vector3(0, 1.3, 1.86 * s), Vector3.ZERO, Vector3(l, 0.2, 0.1), "f0e2c0"])
	match k:
		"engine":
			p.append_array([["rod", Vector3(-1.45, 2.05, 0), Vector3(0, 0, -90), Vector3(1.5, 0.3, 1.5), "3a3038"], ["disc", Vector3(-1.4, 2.0, 0), Vector3(0, 0, -90), Vector3(1.6, 3.7, 1.6), "c8392e", {"polish": 0.6}], ["disc", Vector3(-0.2, 2.0, 0), Vector3(0, 0, -90), Vector3(1.68, 0.5, 1.68), "e0ae4c", {"code": 2, "polish": 0.8}], ["disc", Vector3(2.28, 2.0, 0), Vector3(0, 0, -90), Vector3(1.3, 0.12, 1.3), "3a3038"], ["rod", Vector3(1.5, 2.7, 0), Vector3.ZERO, Vector3(0.6, 0.9, 0.6), "3a3038"], ["cone", Vector3(1.5, 4.25, 0), Vector3(180, 0, 0), Vector3(1.0, 0.9, 1.0), "3a3038"], ["ball", Vector3(0.3, 2.85, 0), Vector3.ZERO, Vector3(0.7, 0.6, 0.7), "e0ae4c", {"code": 2, "polish": 0.8}], ["box", Vector3(-1.75, 1.8, 0), Vector3.ZERO, Vector3(0.6, 1.2, 1.2), "4a3a40"], ["box", Vector3(-2.07, 1.72, 0), Vector3.ZERO, Vector3(0.06, 0.5, 0.7), "ff9a3a", {"code": 4}], ["cone", Vector3(3.95, 0.2, 0), Vector3(0, 0, -62), Vector3(1.3, 1.2, 3.2), "f0e2c0"], ["ball", Vector3(-3.0, 1.45, -1.3), Vector3.ZERO, Vector3(1.0, 0.6, 0.9), "2a2430"], ["ball", Vector3(-2.8, 1.5, -1.0), Vector3.ZERO, Vector3(0.5, 0.4, 0.5), "3a3440"]])
			for s: float in [1.0, -1.0]: p.append_array([["ball", Vector3(4.0, 1.75, 0.95 * s), Vector3.ZERO, 0.5, "fff0b0", {"code": 4}], ["rod", Vector3(-3.8, 1.2, 1.7 * s), Vector3.ZERO, Vector3(0.14, 1.7, 0.14), "f0e2c0"]])
		"larder": p.append_array([["box", Vector3(0.25, 1.5, 0), Vector3.ZERO, Vector3(3.0, 0.62, 0.7), "8a5a3a"], ["box", Vector3(0.25, 1.83, 0), Vector3.ZERO, Vector3(3.1, 0.06, 0.8), "b07a44"], ["rod", Vector3(3.2, 1.2, 1.2), Vector3.ZERO, Vector3(0.1, 1.9, 0.1), "f0e2c0"], ["rod", Vector3(3.2, 1.2, -1.2), Vector3.ZERO, Vector3(0.1, 1.9, 0.1), "f0e2c0"], ["box", Vector3(3.2, 3.02, 0), Vector3.ZERO, Vector3(0.05, 0.05, 2.5), "f0e2c0"]])
		"turret": p.append_array([["disc", Vector3(0, 1.2, 0), Vector3.ZERO, Vector3(2.6, 0.42, 2.6), "c8392e"], ["disc", Vector3(0, 1.6, 0), Vector3.ZERO, Vector3(2.3, 0.1, 2.3), "f0e2c0"]])
		"canteen": p.append_array([["box", Vector3(0, 1.7, 0), Vector3.ZERO, Vector3(1.4, 1.0, 1.0), "4a4048"], ["rod", Vector3(0.4, 2.1, 0), Vector3.ZERO, Vector3(0.24, 1.1, 0.24), "3a3038"], ["box", Vector3(0, 2.24, 0), Vector3.ZERO, Vector3(1.5, 0.08, 1.1), "aab4be", {"code": 2}]])
		"henhouse": p.append_array([["box", Vector3(0, 1.5, 0), Vector3.ZERO, Vector3(1.6, 0.6, 1.0), "c8a24a"], ["ball", Vector3(0, 2.25, 0), Vector3.ZERO, Vector3(1.5, 1.3, 1.2), "fff4e0"], ["ball", Vector3(0.6, 2.95, 0), Vector3.ZERO, 0.6, "fff4e0"], ["cone", Vector3(0.85, 2.95, 0), Vector3(0, 0, -90), Vector3(0.2, 0.3, 0.2), "f6b73c"], ["ball", Vector3(0.6, 3.3, 0), Vector3.ZERO, Vector3(0.4, 0.3, 0.12), "e8553a"]])
	return Mesh_.of("car_" + k, p)
func _small(k: String) -> ArrayMesh:
	match k:
		"crate": return Mesh_.of("t_crate", [["box", Vector3(0, 0.26, 0), Vector3.ZERO, Vector3(0.8, 0.52, 0.7), "b98a4e"], ["box", Vector3(0, 0.44, 0), Vector3.ZERO, Vector3(0.86, 0.09, 0.76), "e0b070"], ["box", Vector3(0, 0.1, 0), Vector3.ZERO, Vector3(0.86, 0.09, 0.76), "e0b070"]])
		"hole": return Mesh_.of("t_hole", [["disc", Vector3(0, 0, 0), Vector3.ZERO, Vector3(0.95, 0.04, 0.8), "1c1420"], ["box", Vector3(0.36, 0.1, 0.2), Vector3(20, 30, 35), Vector3(0.5, 0.06, 0.16), "d8a868"], ["box", Vector3(-0.38, 0.1, -0.1), Vector3(-15, 80, 30), Vector3(0.5, 0.06, 0.16), "d8a868"], ["box", Vector3(0.05, 0.12, -0.36), Vector3(35, 10, 0), Vector3(0.16, 0.06, 0.46), "c08a50"]])
		"balloon": return Mesh_.of("t_balloon", [["ball", Vector3(0, 2.6, 0), Vector3.ZERO, Vector3(1.3, 1.5, 1.3), "e8553a", {"polish": 0.6, "through": 0.4}], ["rod", Vector3(0, 0.5, 0), Vector3.ZERO, Vector3(0.04, 1.4, 0.04), "f0e2c0"]])
		"tag": return Mesh_.of("t_tag", [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(0.44, 0.5, 0.3), "ffffff", {"polish": 0.7}], ["disc", Vector3(0, 0.25, 0), Vector3.ZERO, Vector3(0.12, 0.14, 0.12), "ffe08a"]])
		"gear": return Mesh_.of("t_gear", [["disc", Vector3(0, -0.06, 0), Vector3.ZERO, Vector3(0.7, 0.16, 0.7), "c8a24a", {"code": 2, "polish": 0.7}], ["box", Vector3.ZERO, Vector3.ZERO, Vector3(0.95, 0.15, 0.2), "c8a24a", {"code": 2}], ["box", Vector3.ZERO, Vector3(0, 60, 0), Vector3(0.95, 0.15, 0.2), "c8a24a", {"code": 2}], ["box", Vector3.ZERO, Vector3(0, 120, 0), Vector3(0.95, 0.15, 0.2), "c8a24a", {"code": 2}]])
		"sign": return Mesh_.of("t_sign", [["rod", Vector3.ZERO, Vector3.ZERO, Vector3(0.12, 1.1, 0.12), "7a5a44"], ["box", Vector3(0, 1.15, 0), Vector3(-12, 0, 0), Vector3(1.3, 0.62, 0.1), "f0e2c0"]])
		"lever": return Mesh_.of("t_lever", [["box", Vector3(0, 0.12, 0), Vector3.ZERO, Vector3(0.5, 0.24, 0.5), "5a4a4e"], ["rod", Vector3(0, 0.2, 0), Vector3(0, 0, 18), Vector3(0.1, 1.1, 0.1), "aab4be", {"code": 2}], ["ball", Vector3(-0.34, 1.26, 0), Vector3.ZERO, 0.32, "e8382e", {"polish": 0.8}]])
		"mirror": return Mesh_.of("t_mirror", [["box", Vector3(0, 0.9, 0), Vector3.ZERO, Vector3(0.9, 1.8, 0.14), "8a5a3a"], ["box", Vector3(0, 0.95, 0.05), Vector3.ZERO, Vector3(0.7, 1.5, 0.1), "a8d8e8", {"polish": 1.0}]])
	return Mesh_.of("t_spare", [["rod", Vector3(0, 0, 0), Vector3.ZERO, Vector3(0.6, 0.7, 0.6), "6a7a8a", {"code": 2, "polish": 0.5}], ["ball", Vector3(0, 0.86, 0), Vector3.ZERO, 0.52, "8a9aaa", {"code": 2, "polish": 0.5}], ["rod", Vector3(0.1, 0.84, 0), Vector3(0, 0, -90), Vector3(0.2, 0.9, 0.2), "3a3038"], ["ball", Vector3(0.18, 1.0, 0.13), Vector3.ZERO, 0.14, "ffe08a", {"code": 4}], ["ball", Vector3(0.18, 1.0, -0.13), Vector3.ZERO, 0.14, "ffe08a", {"code": 4}], ["disc", Vector3(0, 1.08, 0), Vector3.ZERO, Vector3(0.44, 0.2, 0.44), "3a3038"]])
func prepare() -> bool:
	for i: int in game.data.ids.ammo.size(): ammo_mesh(i)
	for k: String in ["crate", "hole", "balloon", "tag", "gear", "sign", "lever", "mirror", ""]: _small(k)
	for k: String in game.data.d.train.wagons: var w: Dictionary = game.data.d.train.wagons[k]; _car_mesh(k, float(w.length) if w.has("length") else w.x[1] - w.x[0])
	return true
func pose(dt: float) -> void:
	if pic == null: return
	var S: RefCounted = game.S; var d: RefCounted = game.deck; var t: float = pic.t; _jolt.y += (-_jolt.x * 260.0 - _jolt.y * 16.0) * minf(dt, 0.02); _jolt.x += _jolt.y * minf(dt, 0.02); var sway := Vector3(0, 0.02 * sin(game.dist * 2.1), _jolt.x); _wheel += game.speed * dt / 0.55
	var heat: String = S.heat(); var swell := 1.0 + (0.012 * sin(t * 9.0) if heat == "red" else 0.0)
	for c: Dictionary in d.cars:
		var l: float = c.x1 - c.x0; var bob := Vector3(0, 0.018 * sin(game.dist * 1.7 + c.mid), 0) if game.speed > 1.0 else Vector3.ZERO; pic.draw(_car_mesh(c.kind, l), Transform3D(Basis.from_scale(Vector3(1, swell if c.kind == "engine" else 1.0, 1)), Vector3(c.mid, 0, 0) + sway + bob - sway * 0.0), Color.WHITE, Color.BLACK)
		var big := 0.62 if c.kind == "engine" else 0.44; var n := 4 if c.kind == "engine" else 3
		for i in n: var x: float = c.x0 + l * (i + 0.5) / n; pic.draw(_wheel_mesh(), Transform3D(Basis(Vector3.BACK, -_wheel * 0.55 / big).scaled(Vector3.ONE * big * 1.9), Vector3(x, big * 0.9, 1.55)), Color.WHITE)
	for i in range(1, d.cars.size()): pic.draw(Mesh_.of("t_plate", [["box", Vector3(0, 1.17, 0), Vector3.ZERO, Vector3(0.9, 0.06, 3.5), "8a8f98", {"code": 2}]]), Transform3D(Basis(), Vector3(d.cars[i].x1 + 0.35, 0, 0) + sway), Color.WHITE)
	var used: Array = S.used(); for n: String in d.mounts: if not used.has(n): pic.draw(_mount_mesh(), Transform3D(Basis(), d.mounts[n].p + Vector3(0, 0.02, 0)), Color(1, 1, 1) if game.me.gun < 0 else Color(0.7, 1.3, 0.7) * (1.0 + 0.2 * sin(t * 8.0)), Color.BLACK, false)
	var aims := {}; for q: Dictionary in game.players.values(): if q.at >= 0: aims[q.at] = q.aim
	for i: int in S.guns.size():
		var g: Array = S.guns[i]; var s := _gun(i); var w := minf(dt, 0.02); s.backv += (-s.back * 260.0 - s.backv * 20.0) * w; s.back += s.backv * w; s.sqv += (-s.sq * 380.0 - s.sqv * 16.0) * w; s.sq += s.sqv * w
		if g[1] < 0: s.m = -1; continue
		var m: Dictionary = d.mounts.get(game.data.id("mounts", g[1]), d.mounts.tail); if s.m != g[1]: s.m = g[1]; s.a = m.mid
		s.a = lerp_angle(s.a, aims.get(i, s.a), 1.0 - exp(-dt * 40.0)) if aims.has(i) else s.a; gun(i, Transform3D(Basis(), m.p + sway), s.a)
	for h: Array in S.holes: pic.draw(_small("hole"), Transform3D(Basis(Vector3.UP, h[0] * 1.3), Vector3(h[1], 1.215, h[2])), Color.WHITE, Color.BLACK, false)
	for i in S.stock.size():
		if S.stock[i][1] <= 0 and i > 2: continue
		var p: Vector3 = [Vector3(-2.5, 1.86, 0), Vector3(-4.7, 1.86, 0), Vector3(-3.6, 1.2, -1.5)][i]; pic.draw(_small("crate"), Transform3D(Basis(), p), Color.WHITE); for k in mini(S.stock[i][1], 4): pic.draw(ammo_mesh(S.stock[i][0]), Transform3D(Basis(Vector3.UP, k * 2.0).scaled(Vector3.ONE * 0.36), p + Vector3(-0.2 + 0.4 * (k % 2), 0.62, -0.15 + 0.3 * (k / 2))), Color.WHITE)
	for k in 4: pic.draw(ammo_mesh(0), Transform3D(Basis(Vector3.UP, k * 1.9).scaled(Vector3.ONE * 0.36), Vector3(-3.15 - k * 0.28, 2.02, 0.16 - 0.32 * (k % 2))), Color.WHITE)
	for i in S.shelf.size(): var c := Color.from_hsv(fmod(S.shelf[i][0] * 0.173, 1.0), 0.62, 0.95); pic.draw(_small("tag"), Transform3D(Basis(Vector3.BACK, 0.14 * sin(t * 2.0 + i)), Vector3(-0.65, 2.7, -1.05 + i * 0.27)), Color(sqrt(c.r), sqrt(c.g), sqrt(c.b)) if not S.shelf[i][1] else Color(1.4, 1.3, 0.8))
	_things(t); _steam(dt, heat)
	if S.spare:
		_spare_a = lerp_angle(_spare_a, S.spare[1], 1.0 - exp(-dt * 14.0)); spare_kick = maxf(0.0, spare_kick - dt * 6.0); var low: float = 0.0 if S.spare[0] > 0.0 else 0.5; pic.draw(_small(""), Transform3D(Basis(Vector3.UP, -_spare_a) * Basis(Vector3.BACK, 0.35 * spare_kick - low), d.mounts.l2.p), Color.WHITE)
	if S.hull < S.full * 0.5 and S.phase == "fight" and fmod(t, 0.3) < dt: game.fx.puff(Vector3(3.5, 1.6, 0.9), Vector3(0, 2.4, 0), Color("#4a4048"), 0.5, 1.1, 0.8)
func gun(i: int, x: Transform3D, a: float) -> void:
	var g: Array = game.S.guns[i]; var s := _gun(i); var k: String = game.data.id("guns", g[0]); var turn := Transform3D(x.basis * Basis(Vector3.UP, -a), x.origin); pic.draw(_foot_mesh(), turn, Color.WHITE)
	var sq := clampf(s.sq, -0.3, 0.4); var out: bool = g[3] > 0.0; var b := turn * Transform3D(Basis(Vector3.BACK, (0.30 * -s.back) - (0.35 if out else 0.0)) * Basis.from_scale(Vector3(1.0 - sq, 1.0 + sq * 0.6, 1.0 + sq * 0.6)), Vector3(s.back, 0, 0)); pic.draw(_gun_mesh(k), b, Color.WHITE if not out else Color(0.6, 0.7, 1.1))
	if out and fmod(pic.t + i, 0.35) < 0.02: game.fx.spark(x.origin + Vector3(0, 1.0, 0))
	var n := 0; var all := 0; for l: Array in g[2]: all += l[1]
	for l: Array in g[2]:                                        # what is in it: a row of it over the barrel
		for q in l[1]: pic.draw(ammo_mesh(l[0]), Transform3D(Basis(Vector3.UP, pic.t * 1.5 + n).scaled(Vector3.ONE * 0.25), x.origin + Vector3((n - (all - 1) * 0.5) * 0.3, 1.52 + 0.04 * sin(pic.t * 4.0 + n), 0)), Color.WHITE, Color.BLACK, false); n += 1
func _things(t: float) -> void:
	var S: RefCounted = game.S; var ids: Dictionary = game.data.ids
	for h: Array in S.hooks:
		var p := Vector3(h[2], 0.9 + 0.12 * sin(t * 2.0 + h[0]), h[3] * 2.75); pic.draw(_small("crate"), Transform3D(Basis(Vector3.UP, 0.2 * sin(t + h[0])), p), Color.WHITE); pic.draw(_small("balloon"), Transform3D(Basis(), p), {"coins": Color(1.1, 1.3, 0.5), "ammo": Color(0.7, 0.9, 1.5)}.get(h[1], Color(1.1, 0.8, 1.1)))
	var off: float = S.plat - game.dist if S.phase in ["stop", "home"] else 0.0
	for s: Array in S.stands:
		if s[7] == 2 or (s[7] == 1 and s[1] not in ["unlock"]): continue
		var p := Vector3(s[2] + (off if s[1] != "go" else 0.0), 1.2, s[3]); var up := Vector3(0, 0.95 + 0.07 * sin(t * 2.6 + s[0]), 0); var spin := Basis(Vector3.UP, t * 1.2 + s[0])
		match s[1]:
			"go", "express": pic.draw(_small("lever"), Transform3D(Basis(Vector3.UP, 0.5), p), Color.WHITE); continue
			"crew": pic.draw(_small("mirror"), Transform3D(Basis(), p), Color.WHITE); continue
			"sign", "shed": pic.draw(_small("sign"), Transform3D(Basis(), p), Color.WHITE); continue
		var mine: bool = s[1] == "unlock" and S.unlocks.has(s[4]); pic.draw(_small("crate"), Transform3D(Basis.from_scale(Vector3.ONE * (0.9 if not mine else 0.6)), p), Color.WHITE if not mine else Color(0.6, 0.9, 0.6))
		match s[1]:
			"ammo": pic.draw(ammo_mesh(s[4]), Transform3D(spin.scaled(Vector3.ONE * 0.6), p + up), Color.WHITE)
			"trinket": var c := Color.from_hsv(fmod(s[4] * 0.173, 1.0), 0.62, 0.95); pic.draw(_small("tag"), Transform3D(spin.scaled(Vector3.ONE * 1.5), p + up), Color(sqrt(c.r), sqrt(c.g), sqrt(c.b)))
			"gun": pic.draw(_gun_mesh(ids.guns[s[4]]), Transform3D(spin.scaled(Vector3.ONE * 0.6), p + up - Vector3(0, 0.3, 0)), Color.WHITE)
			"wagon": pic.draw(_car_mesh(ids.wagons[s[4]], 6.0), Transform3D(spin.scaled(Vector3.ONE * 0.2), p + up - Vector3(0, 0.1, 0)), Color.WHITE)
			_: if not mine: pic.draw(_small("gear"), Transform3D(spin * Basis(Vector3.RIGHT, 1.2), p + up), Color.WHITE)
	for c in range(2, S.cars.size()): if S.cars[c][3] > 0 and c < game.deck.cars.size(): for k: int in S.cars[c][3]: pic.draw(Mesh_.of("t_bun", [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(0.42, 0.34, 0.42), "f6c47a"]]), Transform3D(Basis(), Vector3(game.deck.cars[c].mid - 0.25 + k * 0.5, 2.45 + 0.05 * sin(t * 5.0), 0.45)), Color.WHITE)
func _steam(dt: float, heat: String) -> void:                    # out of the chimney: quicker and whiter the hotter
	if game.speed < 0.5 and game.state == "play" and game.S.phase == "stop": return
	_puff -= dt * {"cold": 0.5, "warm": 1.0, "hot": 1.7, "red": 2.6}[heat] * clampf(game.speed / 12.0, 0.25, 1.6); if _puff > 0.0: return
	_puff = 0.17; game.fx.puff(Vector3(5.85, 4.5, 0), Vector3(randf_range(-0.4, 0.4), 4.5, randf_range(-0.5, 0.5)), {"cold": Color("#8a8490"), "warm": Color("#d8d0cc"), "hot": Color("#ffffff"), "red": Color("#ffd0b0")}[heat], 0.55, 1.5, 0.55)
