extends Node
## The crew: stand-ins of FRAME. The CREW builder replaces this folder and keeps:  setup(game)  prepare()  pose(dt) (draws everybody of game.players)  portrait colours(who) -> [Color, ...]
## What a player p tells: who p yaw speed act actn (another number = the act began anew) act_t held [ammo numbers] gun (carried) at (gun he aims) aim hearts off safe. yaw 0 looks to +z; act: data/ids.json acts.
const Mesh_ := preload("res://core/mesh.gd")
const BIG := 1.5                                               # they are larger than life, or a phone would not show them
var game: Node
var pic: Node
var _f := {}                                                    # id -> what the eyes keep: {actn, sq, sqv, step, lean}
func setup(g: Node) -> void: game = g; pic = g.pic
func colours(who: String) -> Array: return (game.data.who(who).colours as Array).map(func(s: String) -> Color: return Color(s))
func _c(who: String, i: int) -> String: return str(game.data.who(who).colours[i])
func _mesh(k: String, w := "") -> ArrayMesh:                     # facing +z, in metres for somebody 1.5 high
	var key := "crew_" + k + w; if Mesh_._all.has(key): return Mesh_.of(key, [])
	var p: Array = []; var a := _c(w, 0) if w else ""; var b := _c(w, 1) if w else ""; var c := _c(w, 2) if w else ""
	match k + w:
		"bodygaskell": p = [["ball", Vector3(0, 0.55, 0), Vector3.ZERO, Vector3(0.84, 0.86, 0.68), a], ["ball", Vector3(0, 0.55, 0.14), Vector3.ZERO, Vector3(0.58, 0.66, 0.5), b], ["disc", Vector3(0, 0.84, 0), Vector3.ZERO, Vector3(0.56, 0.13, 0.52), c]]
		"headgaskell": p = [["ball", Vector3(0, 0.2, 0), Vector3.ZERO, Vector3(0.58, 0.48, 0.54), b], ["ball", Vector3(0.2, 0.22, 0.04), Vector3.ZERO, Vector3(0.22, 0.44, 0.5), a], ["ball", Vector3(-0.2, 0.22, 0.04), Vector3.ZERO, Vector3(0.22, 0.44, 0.5), a], ["ball", Vector3(0, 0.13, 0.28), Vector3.ZERO, Vector3(0.2, 0.17, 0.2), "1c1420"], ["ball", Vector3(0.26, 0.42, -0.04), Vector3.ZERO, 0.17, a], ["ball", Vector3(-0.26, 0.42, -0.04), Vector3.ZERO, 0.17, a]]
		"bodyoona": p = [["ball", Vector3(0, 0.5, -0.05), Vector3.ZERO, Vector3(0.62, 0.74, 0.8), b], ["cone", Vector3(0, 0.5, -0.36), Vector3(-60, 0, 0), Vector3(0.34, 0.4, 0.3), a], ["rod", Vector3(0, 0.76, 0.14), Vector3(10, 0, 0), Vector3(0.24, 0.42, 0.24), a], ["ball", Vector3(0.14, 0.56, 0.33), Vector3.ZERO, Vector3(0.18, 0.18, 0.07), c, {"code": 2}]]
		"headoona": p = [["ball", Vector3(0, 0.36, 0.06), Vector3.ZERO, Vector3(0.38, 0.36, 0.42), a], ["cone", Vector3(0, 0.32, 0.22), Vector3(90, 0, 0), Vector3(0.24, 0.32, 0.14), c], ["disc", Vector3(0, 0.5, 0.04), Vector3.ZERO, Vector3(0.44, 0.15, 0.44), b], ["disc", Vector3(0, 0.49, 0.2), Vector3.ZERO, Vector3(0.36, 0.04, 0.3), "1c1420"]]
		"bodypim": p = [["ball", Vector3(0, 0.45, 0), Vector3.ZERO, Vector3(0.78, 0.76, 0.7), a], ["rod", Vector3(0, 0.16, 0), Vector3.ZERO, Vector3(0.76, 0.34, 0.68), b]]
		"headpim": p = [["ball", Vector3(0, 0.14, 0), Vector3.ZERO, Vector3(0.58, 0.5, 0.56), a], ["ball", Vector3(0, 0.08, 0.3), Vector3.ZERO, Vector3(0.2, 0.16, 0.18), "f0a0a8"], ["ball", Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(0.62, 0.36, 0.6), c], ["disc", Vector3(0, 0.26, 0.05), Vector3.ZERO, Vector3(0.7, 0.05, 0.7), c], ["rod", Vector3(0, 0.45, 0.12), Vector3.ZERO, Vector3(0.1, 0.14, 0.1), "fff4df"], ["ball", Vector3(0, 0.63, 0.12), Vector3.ZERO, Vector3(0.1, 0.15, 0.1), "ffd35a", {"code": 4}], ["disc", Vector3(0.13, 0.16, 0.24), Vector3(90, 0, 0), Vector3(0.24, 0.08, 0.24), b, {"polish": 0.9}], ["disc", Vector3(-0.13, 0.16, 0.24), Vector3(90, 0, 0), Vector3(0.24, 0.08, 0.24), b, {"polish": 0.9}]]
		"bodytipple": p = [["ball", Vector3(0, 0.6, 0), Vector3.ZERO, Vector3(0.8, 0.78, 0.78), a, {"code": 2, "polish": 0.7}], ["disc", Vector3(0, 0.36, 0), Vector3.ZERO, Vector3(0.72, 0.28, 0.7), b], ["ball", Vector3(0, 0.5, 0.35), Vector3.ZERO, 0.08, "ffe08a"]]
		"headtipple": p = [["disc", Vector3(0, 0.0, 0), Vector3.ZERO, Vector3(0.48, 0.1, 0.48), a, {"code": 2, "polish": 0.7}], ["ball", Vector3(0, 0.1, 0), Vector3.ZERO, Vector3(0.4, 0.2, 0.4), a, {"code": 2, "polish": 0.7}], ["ball", Vector3(0, 0.24, 0), Vector3.ZERO, 0.13, "1c1420"], ["rod", Vector3(0, -0.28, 0.3), Vector3(55, 0, 0), Vector3(0.16, 0.34, 0.16), a, {"code": 2, "polish": 0.7}]]
		"hand": p = [["ball", Vector3.ZERO, Vector3.ZERO, 0.24, "ffffff"]]
		"foot": p = [["ball", Vector3(0, 0.07, 0.05), Vector3.ZERO, Vector3(0.22, 0.17, 0.34), "ffffff"]]
		"eye": p = [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(0.15, 0.18, 0.08), "fffaf0", {"polish": 0.7}], ["ball", Vector3(0, 0.0, 0.03), Vector3.ZERO, Vector3(0.08, 0.1, 0.07), "1c1420"]]
		"shovel": p = [["rod", Vector3(0, -0.2, 0), Vector3.ZERO, Vector3(0.08, 1.15, 0.08), "a87a4a"], ["box", Vector3(0, 1.08, 0), Vector3.ZERO, Vector3(0.42, 0.44, 0.07), "aab4be", {"code": 2, "polish": 0.7}], ["box", Vector3(0, -0.2, 0), Vector3.ZERO, Vector3(0.24, 0.07, 0.07), "a87a4a"]]
		"cart": p = [["box", Vector3(0, 0.2, 0), Vector3.ZERO, Vector3(1.1, 0.16, 1.7), "b07a44"], ["rod", Vector3(0, 0.25, 0), Vector3.ZERO, Vector3(0.14, 0.6, 0.14), "5a5660"]]
		"lever": p = [["box", Vector3.ZERO, Vector3.ZERO, Vector3(0.1, 0.08, 1.5), "d8382e"]]
	return Mesh_.of(key, p)
func prepare() -> bool:
	for w: String in game.data.d.crew.crew: _mesh("body", w); _mesh("head", w)
	for k: String in ["hand", "foot", "eye", "shovel", "cart", "lever"]: _mesh(k)
	return true
func _lin(c: Color) -> Color: var l := c.srgb_to_linear(); return Color(sqrt(l.r), sqrt(l.g), sqrt(l.b))
func pose(dt: float) -> void:
	if pic == null: return
	for id: String in _f.keys(): if not game.players.has(id): _f.erase(id)
	for id: String in game.players: _one(game.players[id], _f.get_or_add(id, {"actn": -1, "sq": 0.0, "sqv": 0.0, "step": 0.0, "lean": 0.0, "yaw": 0.0}), dt, id == game.link.me)
func _one(q: Dictionary, f: Dictionary, dt: float, mine: bool) -> void:
	var act: String = q.act; var t: float = q.act_t; if f.actn != q.actn: f.actn = q.actn; f.sqv += {"load": 9.0, "take": 5.0, "fire": 10.0, "swing": -7.0, "knocked": 12.0, "cheer": -8.0}.get(act, 2.0)
	f.sqv += (-f.sq * 300.0 - f.sqv * 15.0) * minf(dt, 0.02); f.sq += f.sqv * minf(dt, 0.02); f.step += dt * (q.speed * 2.6 if q.speed > 0.5 else 2.2); f.yaw = lerp_angle(f.yaw, q.yaw, 1.0 - exp(-dt * 24.0))
	if q.safe and fmod(t, 0.16) > 0.1 and act != "fall_off": return      # cannot be hurt just now: flickers
	var who: String = q.who; var col := colours(who); var tall: float = BIG * lerpf(1.0, float(game.data.who(who).tall) / 1.2, 0.7); var run: bool = q.speed > 0.6 and act in ["run", "idle", "carry", "take", "swing"]; var s := sin(f.step * 2.0); var up := absf(s) * 0.11 if run else 0.015 * sin(f.step * 1.4); var lean := 0.24 if run else 0.0; var roll := s * 0.07 if run else 0.0
	var hl := Vector3(0.44, 0.52, 0.06); var hr := Vector3(-0.44, 0.52, 0.06); var fl := Vector3(0.17, maxf(0.0, s) * 0.18 if run else 0.0, -cos(f.step * 2.0) * 0.26 if run else 0.0); var fr := Vector3(-0.17, maxf(0.0, -s) * 0.18 if run else 0.0, cos(f.step * 2.0) * 0.26 if run else 0.0); var tool := 0; var turn := 0.0; var tool_x := Transform3D()
	if run: hl.z += s * 0.26; hr.z -= s * 0.26
	if q.held or q.gun >= 0: hl = Vector3(0.34, 1.28, 0.1); hr = Vector3(-0.34, 1.28, 0.1)
	match act:
		"aim", "fire": hl = Vector3(0.28, 0.66, 0.5); hr = Vector3(-0.28, 0.66, 0.5); lean = 0.16; if act == "fire": var k := maxf(0.0, 1.0 - t / 0.22); lean -= 0.75 * k; up += 0.1 * sin(k * PI); hl.y += 0.3 * k; hr.y += 0.3 * k
		"load": var k := clampf(t / 0.2, 0.0, 1.0); hl = Vector3(0.22, 1.25 - 0.75 * k, 0.2 + 0.5 * k); hr = Vector3(-0.22, 1.25 - 0.75 * k, 0.2 + 0.5 * k); lean = 0.42 * sin(k * PI)
		"take": var k := sin(clampf(t / 0.2, 0.0, 1.0) * PI); if k > 0.01: hl = hl.lerp(Vector3(0.2, 0.4, 0.55), k); hr = hr.lerp(Vector3(-0.2, 0.4, 0.55), k); lean += 0.4 * k
		"swing": var k := clampf(t / 0.24, 0.0, 1.0); k = 1.0 - pow(1.0 - k, 3.0); turn = lerpf(1.9, -1.9, k); lean = 0.22; tool = 1; hl = Vector3(0.12, 0.62, 0.45); hr = Vector3(-0.12, 0.62, 0.4); tool_x = Transform3D(Basis(Vector3.RIGHT, 1.45), Vector3(0, 0.62, 0.35))
		"coal": var k := clampf(t / 0.34, 0.0, 1.0); turn = lerpf(1.5, 0.0, clampf(k * 1.6, 0.0, 1.0)); lean = 0.5 * sin(k * PI); tool = 1; hl = Vector3(0.1, 0.5, 0.4); hr = Vector3(-0.1, 0.5, 0.4); tool_x = Transform3D(Basis(Vector3.RIGHT, 1.35), Vector3(0, 0.5, 0.25 + 0.35 * sin(k * PI)))
		"mend": var k := absf(sin(t * 9.0)); lean = 0.55; hr = Vector3(-0.2, 0.3 + 0.7 * k, 0.5); hl = Vector3(0.24, 0.25, 0.5); up -= 0.12; tool = 1; tool_x = Transform3D(Basis(Vector3.RIGHT, 2.3 - 1.2 * k) * Basis.from_scale(Vector3.ONE * 0.7), Vector3(-0.2, 0.3 + 0.7 * k, 0.5))
		"duck": var k := 1.0 - clampf((t - 0.5) / 0.3, 0.0, 1.0); f.sq = maxf(f.sq, 0.42 * k); hl.y = 1.0; hr.y = 1.0
		"knocked": var k := maxf(0.0, 1.0 - t / 0.4); lean = -0.9 * k; up += 0.5 * sin(k * PI); hl = Vector3(0.6, 0.9, 0); hr = Vector3(-0.6, 0.9, 0)
		"fall_off": turn = t * 12.0; lean = t * 9.0; hl = Vector3(0.6, 1.0, 0); hr = Vector3(-0.6, 1.0, 0)
		"handcar": var k := sin(t * 9.0); hl = Vector3(0.2, 0.75 + 0.3 * k, 0.45); hr = Vector3(-0.2, 0.75 + 0.3 * k, 0.45); lean = 0.3 - 0.25 * k; up += 0.28
		"cheer", "wave": var k := absf(sin(t * 8.0)) if t < 1.6 else 0.0; up += 0.35 * k; hl = Vector3(0.45, 0.6 + 0.7 * k, 0.1); hr = Vector3(-0.45, 0.6 + 0.7 * k, 0.1)
		"haul": hl = Vector3(0.14, 0.6, 0.6 - 0.3 * sin(t * 9.0)); hr = Vector3(-0.14, 0.6, 0.5 + 0.3 * sin(t * 9.0)); lean = -0.25
	var sq := clampf(f.sq, -0.35, 0.5); var root := Transform3D(Basis(Vector3.UP, f.yaw), q.p + (Vector3(0, up, 0) if not act == "handcar" else Vector3(0, up, 0))); var b := root * Transform3D((Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, lean) * Basis(Vector3.BACK, roll)).scaled_local(Vector3(tall * (1.0 + sq * 0.5), tall * (1.0 - sq), tall * (1.0 + sq * 0.5))), Vector3.ZERO)
	var flash := Color(0, 0.8 if act == "knocked" and t < 0.1 else 0.0, 0, 0); var skin: Color = _lin(col[1] if who in ["gaskell"] else col[2] if who == "oona" else col[1] if who == "tipple" else col[0])
	pic.draw(_mesh("body", who), b, Color.WHITE, flash); var hy: float = {"gaskell": 0.9, "oona": 0.98, "pim": 0.76, "tipple": 0.98}[who]; var nod := 0.06 * sin(f.step * 4.0) if run else 0.0; var lid := maxf(0.0, f.sqv) * 0.004 if who == "tipple" else 0.0; var h := b * Transform3D(Basis(Vector3.RIGHT, -lean * 0.6 + nod), Vector3(0, hy + lid, 0.04)); pic.draw(_mesh("head", who), h, Color.WHITE, flash)
	if who != "pim":
		var blink := 0.12 if fmod(f.step * 0.37 + hash(who) % 7, 3.1) < 0.1 else 1.0; var e: Array = {"gaskell": [0.13, 0.27, 0.25], "oona": [0.12, 0.4, 0.22], "tipple": [0.15, -0.26, 0.37]}[who]
		for k: float in [1.0, -1.0]: pic.draw(_mesh("eye"), h * Transform3D(Basis.from_scale(Vector3(1, blink, 1)), Vector3(e[0] * k, e[1], e[2])), Color.WHITE, flash)
	for k: Vector3 in [hl, hr]: pic.draw(_mesh("hand"), b * Transform3D(Basis(), k), skin, flash)
	for k: Vector3 in [fl, fr]: pic.draw(_mesh("foot"), Transform3D(root.basis.scaled(Vector3.ONE * tall), q.p + (Vector3(0, up, 0) if act in ["handcar", "fall_off", "knocked"] else Vector3.ZERO) + root.basis * (k * tall)), _lin(col[2].darkened(0.35)) if who != "oona" else _lin(col[2]), flash)
	if tool: pic.draw(_mesh("shovel"), b * tool_x, Color.WHITE)
	elif q.at < 0 and q.gun < 0 and act != "handcar" and act != "fall_off": pic.draw(_mesh("shovel"), b * Transform3D(Basis(Vector3.BACK, 2.6) * Basis.from_scale(Vector3.ONE * 0.8), Vector3(-0.22, 0.95, -0.38)), Color.WHITE)
	var top := 1.42; for n: Variant in q.held:
		if n is int: pic.draw(game.train.ammo_mesh(n), b * Transform3D(Basis(Vector3.UP, 0.4).scaled(Vector3.ONE * 0.74 / tall), Vector3(0, top, 0.1)), Color.WHITE); top += 0.44
	if q.held and q.held[-1] is int: f.had = q.held[-1]
	if act == "load" and t < 0.17 and f.get("had", -1) >= 0 and q.held.is_empty(): var k := t / 0.17; pic.draw(game.train.ammo_mesh(f.had), b * Transform3D(Basis(Vector3.RIGHT, k * 5.0).scaled(Vector3.ONE * lerpf(0.74, 0.5, k) / tall), Vector3(0, 1.42, 0.1).lerp(Vector3(0, 0.55, 0.85), k) + Vector3(0, 0.5 * sin(k * PI), 0)), Color.WHITE)      # it goes over in an arc
	if q.gun >= 0 and q.gun < game.S.guns.size(): game.train.gun(q.gun, Transform3D(Basis(Vector3.UP, f.yaw - PI / 2), q.p + Vector3(0, 1.75 * tall, 0)), 0.0)
	if act == "handcar": pic.draw(_mesh("cart"), Transform3D(root.basis, q.p), Color.WHITE); pic.draw(_mesh("lever"), Transform3D(root.basis * Basis(Vector3.RIGHT, 0.3 * sin(t * 9.0)), q.p + Vector3(0, 0.9, 0)), Color.WHITE)
	if mine and game.count() > 1: var y: Vector3 = q.p; y.y = 1.225 if y.y > 1.0 else y.y; pic.draw(game.fx._ring_mesh, Transform3D(Basis.from_scale(Vector3(0.5, 1, 0.5)), y), Color(0.55, 0.9, 1.0), Color.BLACK, false)
