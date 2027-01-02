extends RefCounted
## Spittle Junction, and every platform on the way. The depot grows: what has been bought stands in its place behind the train, what has not is a grey shape there; three offers (game.S.stands "unlock", play/run.gd) lie in front in large, on lit carpets; a lantern burns for each thing bought.
## The stops: Madame Lint's stall (shop), the Brothers Rivet (shed), four strangers. Goods lie there by train.gd, prices are written by the face. Each place stays where it was until it is far behind.
##   setup(game) begin() tick(dt) -> lamps [[place, reach, colour], ..]
const Mesh_ := preload("res://core/mesh.gd")
const Run := preload("res://play/run.gd")
const GREY := Color(0.34, 0.28, 0.52)
const LAMP := Color(1.0, 0.70, 0.34)
const MINE := ["unlock", "crew", "go", "express", "sign", "shed"]
const HOUSES := [["shed", -10.2, -6.6, 0.10, 0.94], ["rack", -6.2, -5.4, 0.06, 1.0], ["cupboard", -3.2, -5.9, 0.05, 0.86], ["kiosk", 0.2, -5.9, 0.0, 0.95], ["engshed", 5.2, -7.8, -0.04, 0.88], ["siding", 14.6, -5.4, 0.0, 1.0]]
const WHERE := {                                                # unlock: what it looks like, where it stands at home (x, y, z), turn, size
	"start_kit": ["g_lunch", -11.9, 0.05, -5.95, 0.2, 0.70], "ammo_icepudding": ["g_ice", -8.7, 0.05, -6.0, 0.1, 0.76], "ammo_jam": ["g_jam", -11.4, 1.14, -7.0, 0.1, 0.74], "ammo_thunderjar": ["g_thunder", -9.3, 1.14, -7.15, 0.1, 0.74],
	"gun_widemouth": ["gun", -6.2, 0.95, -4.95, 0.1, 1.0], "trinkets_warm": ["drawer_warm", -3.2, 0.28, -5.55, 0.05, 0.86], "trinkets_cold": ["drawer_cold", -3.2, 1.12, -5.55, 0.05, 0.86], "trinkets_rich": ["drawer_rich", -3.2, 1.96, -5.55, 0.05, 0.86],
	"shelf_1": ["g_line", 2.3, 0.0, -4.5, 0.1, 1.0], "shop_1": ["g_ticket", 0.2, 0.0, 0.0, 0.0, 1.0], "coal_1": ["g_chute", 9.9, 0.0, -5.6, -0.1, 1.15], "helper_1": ["g_bowtie", 2.4, 0.0, -5.9, 0.1, 1.0], "hull_1": ["g_plates", 8.2, 0.0, -4.7, -0.15, 1.0], "hull_2": ["g_belly", 7.0, 0.0, -6.0, -0.1, 1.0],
	"wagon_canteen": ["canteen", 13.0, 0.0, -5.4, 0.0, 0.62], "wagon_henhouse": ["henhouse", 17.0, 0.0, -5.4, 0.0, 0.62]}
var game: Node
var pic: Node
var folk := preload("res://land/folk.gd").new()
var _l: Array = []                                              # places [metre, "home" "shop" "shed" "cow" .., stands]
var _new := {}                                                  # unlock -> seconds since it was bought
var _had := []
var _stood := {}                                                # unlock -> where it lay for sale, seen from the middle of the platform
const FLY := 0.75                                              # how long it flies from there to its place
var _off := {}                                                  # stand -> seconds since it lies there
func setup(g: Node) -> void: game = g; pic = g.pic; folk.setup(g)
func m(n: String) -> ArrayMesh: return Mesh_.get_("land/mesh/" + n)
func begin() -> void:
	for q: Array in HOUSES: m(q[0])
	for u: String in WHERE: if Mesh_.has("land/mesh/" + WHERE[u][0]): m(WHERE[u][0])
	for n: String in ["platform", "shutter", "lantern_on", "lantern_off", "lamppost", "rope", "rug", "mirror", "lever", "leverarm", "bell", "sign", "bench", "stall", "workshop", "bunting"]: m(n)
	folk.begin()
func at(n: String, x: float, y: float, z: float, turn := 0.0, k := 1.0, c := Color.WHITE, casts := true) -> void:
	if absf(x) < 30.0: pic.draw(m(n), Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * k), Vector3(x, y, z)), c, Color(0, 0, 0, 0), casts)
func _kind(S: RefCounted) -> String:
	if S.phase == "home" or not S.run: return "home"
	var n: Dictionary = Run.map_(game.data, S.run[0])[S.run[1]]; return str(n.get("enc", "cow")) if n.kind == "stranger" else str(n.kind)
func tick(dt: float) -> Array:
	var S: RefCounted = game.S; var d: float = game.dist; var here: bool = S.phase in ["home", "stop"]
	if here:
		if S.phase == "home": _l = _l.filter(func(q: Array) -> bool: return q[0] == S.plat)
		var k := _kind(S); _l = _l.filter(func(q: Array) -> bool: return q[0] != S.plat or q[1] == k)
		if _l.is_empty() or _l[-1][0] != S.plat: _l.append([S.plat, k, []])
		if S.stands or S.phase == "stop": _l[-1][2] = S.stands.duplicate(true)
	_l = _l.filter(func(q: Array) -> bool: return absf(q[0] - d) < 64.0); var lamps := []
	for q: Array in _l: _place(q, q[0] - d, dt, lamps)
	return lamps
func _place(q: Array, p: float, dt: float, lamps: Array) -> void:
	var t: float = pic.t; at("platform", p, 0, 0); var me: Vector3 = game.me.p; if q[1] == "home": _home(p, dt, t, lamps, me)
	else: _stop(q, p, dt, t, lamps, me)
	for s: Array in q[2]: if s[1] in MINE: _stand(s, p, dt, t, q[1])
# ------------------------------------------------------------------ home
func thing(u: String, x: Transform3D, c := Color.WHITE, casts := true) -> void:
	if absf(x.origin.x) > 30.0: return
	var w: Array = WHERE[u]
	match w[0]:
		"gun": game.train.goods("gun", game.data.no("guns", "widemouth"), x * Transform3D(Basis.from_scale(Vector3.ONE * 1.25), Vector3.ZERO), c)
		"canteen", "henhouse": game.train.goods("wagon", game.data.no("wagons", w[0]), x * Transform3D(Basis.from_scale(Vector3.ONE * 4.17), Vector3.ZERO), c)
		_: pic.draw(m(w[0]) if casts else m(w[0]).get_meta("solid", m(w[0])), x, c, Color(0, 0, 0, 0), casts)      # the grey shapes without their ink: half the triangles, and they stay behind
func _home(p: float, dt: float, t: float, lamps: Array, me: Vector3) -> void:
	var S: RefCounted = game.S; for h: Array in HOUSES: at(h[0], p + h[1], -0.2, h[2], h[3], h[4])
	var n := 0; var i := 0
	for u: String in WHERE:
		var w: Array = WHERE[u]; var has: bool = S.unlocked(u); var pop := 1.0; if has: n += 1
		if has and not _had.has(u): _had.append(u); if S.t > 1.0: _new[u] = 0.0
		if not has: _had.erase(u)
		var fly := 1.0; if _new.has(u): var a: float = _new[u]; fly = minf(a / FLY, 1.0) if _stood.has(u) else 1.0; pop = 1.0 - 0.45 * exp(-(a - FLY) * 7.0) * cos((a - FLY) * 20.0) if a > FLY else 1.0
		if u == "shop_1":
			if has and fly < 1.0: has = false; pic.draw(m("g_ticket"), Transform3D(Basis(Vector3.UP, fly * 9.0), Vector3(p, 0, 0) + _arc(_stood[u], Vector3(0.2, 2.0, -4.9), fly)))
			if has: folk.draw("lint", "window", Transform3D(Basis.from_scale(Vector3.ONE * 0.86 * maxf(pop, 0.02)), Vector3(p + w[1], 0.72, w[3] - 5.0)), dt, {"see": me, "glad": 0.35})
			else: at("shutter", p + 0.2, -0.2, -5.9)
			continue
		if not has and w[0] in ["canteen", "henhouse"]: at("tarp", p + w[1], 0.0, w[3], 0.0, 0.62, Color(0.72, 0.66, 0.86), false); continue
		var y: float = w[2] - 0.2; var z: float = w[3]; if not has and w[0].begins_with("drawer"): z -= 0.30
		if fly < 1.0: thing(u, Transform3D(Basis(Vector3.UP, w[4] + TAU * fly).scaled(Vector3.ONE * lerpf(1.15, w[5], fly)), Vector3(p, 0, 0) + _arc(_stood[u], Vector3(w[1], y, z), fly)))
		else: thing(u, Transform3D(Basis(Vector3.UP, w[4]).scaled(Vector3(2.0 - pop, pop, 2.0 - pop) * w[5]), Vector3(p + w[1], y, z)), Color.WHITE if has else GREY, has)
	for u: String in _new.keys():
		var a: float = _new[u]; _new[u] = a + dt; var w: Array = WHERE[u]; if a <= FLY and a + dt > FLY: _burst(Vector3(p + w[1], w[2] + 0.5, w[3] + 0.5))
		if a > 3.0: _new.erase(u)
	# three ropes of lanterns between four posts: one burns for each thing that is there
	for k in 4: at("lamppost", p - 14.0 + 9.3 * k, -0.2, -3.5, 0.0, 1.16)
	for k in 3: pic.draw(m("rope"), Transform3D(Basis.from_scale(Vector3(9.3 / 9.0, 1, 1)), Vector3(p - 14.0 + 9.3 * k, 4.15, -3.4)), Color.WHITE, Color(0, 0, 0, 0), false)
	for k in 16:
		i = k * 5 % 16; var a := (k + 0.5) / 16.0 * 3.0; var e := a - floorf(a); var x := Transform3D(Basis(Vector3.BACK, 0.12 * sin(t * 1.5 + k)), Vector3(p - 14.0 + 9.3 * a, 4.13 - 2.8 * e * (1.0 - e), -3.38)); pic.draw(m("lantern_on" if i < n else "lantern_off"), x, Color.WHITE, Color(0, 0, 0, 0), false)
	folk.draw("dobbin", "dobbin", Transform3D(Basis(Vector3.UP, 0.45), Vector3(p - 8.6, 1.2, 3.1)), dt, {"see": me, "glad": 1.0 if _new else clampf(1.6 - 0.4 * me.distance_to(Vector3(p - 8.6, 1.2, 3.1)), 0.0, 0.7)})
	for k in 5: var a := fposmod(t * 0.16 + k / 5.0, 1.0); pic.air(Vector3(p + 2.3 + 1.2 * a, 5.9 + 2.4 * a, -8.2), 0.5 + 1.3 * a, pic.SMOKE, pic.smoke, game.land.rnd(floorf(t * 0.16 + k / 5.0) + k * 3.0), 0.2 + 0.8 * a, k)
	lamps.append_array([[Vector3(p - 1.5, 3.0, 5.0), 9.0, LAMP], [Vector3(p - 8.9, 2.2, 3.9), 4.6, LAMP], [Vector3(p + 5.0, 1.6, -5.4), 7.0, Color(1.0, 0.55, 0.22)]])
func _arc(a: Vector3, b: Vector3, k: float) -> Vector3: var e := k * k * (3.0 - 2.0 * k); return a.lerp(b, e) + Vector3(0, 1.5 * sin(k * PI), 0)
func _burst(p: Vector3) -> void:
	for i in 18: pic.born(p + Vector3(randf_range(-0.9, 0.9), randf_range(-0.3, 0.8), 0.4), Vector3(randf_range(-2.4, 2.4), randf_range(1.0, 3.4), randf_range(0.0, 1.6)), pic.SMOKE if i % 3 else pic.STAR, randf_range(0.5, 1.2), randf_range(0.5, 1.0), pic.smoke if i % 3 else Color("#ffd24a"), 2.0)
	if game.sound: game.sound.play("clank", p)
# ------------------------------------------------------------------ on the way
func _stop(q: Array, p: float, dt: float, t: float, lamps: Array, me: Vector3) -> void:
	for k in 3: at("lamppost", p - 9.0 + 9.0 * k, -0.2, -3.5, 0.0, 1.16)
	for k in 2: pic.draw(m("bunting"), Transform3D(Basis.from_scale(Vector3(1.5, 1.2, 1)), Vector3(p - 9.0 + 9.0 * k, 4.1, -3.4)), Color.WHITE, Color(0, 0, 0, 0), false)
	lamps.append([Vector3(p - 1.0, 3.2, 4.4), 8.5, LAMP]); var used: bool = q[2].any(func(s: Array) -> bool: return s[7] == 1); var see := {"see": me, "glad": 1.0 if used else 0.0}
	match str(q[1]):
		"shop": at("stall", p + 7.3, 1.2, 2.9); folk.draw("lint", "lint", Transform3D(Basis(Vector3.UP, -0.15), Vector3(p + 7.3, 1.25, 2.55)), dt, see); lamps.append([Vector3(p + 7.0, 3.6, 4.0), 5.0, LAMP])
		"shed": at("workshop", p + 7.3, 1.2, 2.9); folk.draw("rivet", "r1", Transform3D(Basis(Vector3.UP, -0.1), Vector3(p + 6.25, 1.2, 2.75)), dt, see.merged({"bang": Vector3(p + 6.5, 2.2, 3.5)})); folk.draw("rivet", "r2", Transform3D(Basis(Vector3.UP, -0.5).scaled(Vector3.ONE * 0.92), Vector3(p + 8.7, 1.2, 4.3)), dt, see.merged({"body": "rivet2"})); lamps.append([Vector3(p + 8.2, 2.0, 3.8), 5.0, Color(1.0, 0.55, 0.22)])
		"cow": folk.draw("cow", "cow", Transform3D(Basis(Vector3.UP, 0.12).scaled(Vector3.ONE * 1.22), Vector3(p + 7.5, 1.22, 3.5)), dt, see)
		"piano": folk.draw("piano", "piano", Transform3D(Basis(Vector3.UP, -0.24).scaled(Vector3.ONE * 1.28), Vector3(p + 6.9, 1.2, 3.7)), dt, see)
		"small_gulp": folk.draw("small", "small", Transform3D(Basis(Vector3.UP, -0.15).scaled(Vector3.ONE * 1.5), Vector3(p + 6.9, 1.2, 3.8)), dt, see)
		_: folk.draw("heron", "h1", Transform3D(Basis(Vector3.UP, -0.50).scaled(Vector3.ONE * 1.22), Vector3(p + 6.1, 1.2, 3.1)), dt, see); folk.draw("heron", "h2", Transform3D(Basis(Vector3.UP, -0.30).scaled(Vector3.ONE * 1.12), Vector3(p + 8.1, 1.2, 3.8)), dt, see.merged({"hat": false}))
# ------------------------------------------------------------------ what one walks up to
func _stand(s: Array, p: float, dt: float, t: float, kind: String) -> void:
	var x: float = p + s[2]; var near: bool = game.me.target.get("stand", []) == s; var hop: float = 0.14 * absf(sin(t * 6.0)) if near else 0.03 * sin(t * 2.2 + s[0]); _off[s[0]] = _off.get(s[0], 0.0) + dt if game.S.stands.any(func(z: Array) -> bool: return z[0] == s[0]) else 0.0
	match str(s[1]):
		"unlock":
			var u: String = game.data.id("unlocks", s[4]); if game.S.unlocked(u): _off.erase(s[0]); return
			_stood[u] = Vector3(s[2], 1.3, s[3])
			var a: float = _off[s[0]]; var fall := maxf(0.0, 1.0 - a * 2.4); var k := 1.0 - exp(-a * 8.0) * cos(a * 20.0); at("rug", x, 1.2, s[3], 0.0, 1.1 if near else 1.0, Color.WHITE, false)
			var size: float = {"gun": 1.05, "canteen": 0.36, "henhouse": 0.36, "g_chute": 0.66, "g_line": 0.92, "g_bowtie": 0.95}.get(WHERE[u][0], 1.05); var turn := Basis(Vector3.UP, 0.35 * sin(t * 1.1 + s[0]) + (-0.5 if WHERE[u][0] in ["gun", "canteen", "henhouse"] else 0.0)); var mesh: String = "g_ticket" if u == "shop_1" else ""
			var tr := Transform3D(turn.scaled(Vector3(1.0 / sqrt(maxf(k, 0.3)), maxf(k, 0.3), 1.0 / sqrt(maxf(k, 0.3))) * size), Vector3(x, 1.24 + hop + 9.0 * fall * fall, s[3])); if mesh: pic.draw(m(mesh), tr)
			else: thing(u, tr)
		"crew": at("mirror", x, 1.2, s[3], -0.3, 0.86)
		"express": at("lever", x, 1.2, s[3]); pic.draw(m("leverarm"), Transform3D(Basis(Vector3.BACK, -0.6 if s[5] else 0.6), Vector3(x, 1.75, s[3])))
		"go": if absf(p) < 0.5 or game.S.phase == "stop": pic.draw(m("bell"), Transform3D(Basis(Vector3.BACK, 0.05 * sin(t * 9.0) * float(near)).scaled(Vector3.ONE * 0.82), Vector3(s[2], 1.2, s[3])))
		"sign", "shed": if s[7] == 0: at("sign", x, 1.2 + hop, s[3], 0.05 * sin(t + s[0]), 1.0)
