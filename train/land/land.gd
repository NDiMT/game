extends Node
## The land that flies past: stand-ins of FRAME. The LAND builder replaces this folder and keeps:  setup(game) prepare() tick(dt)   tunnel 0..1 how dark it is
## Things beside the line come round again every 120 m (picture/way.gdshaderinc LAP; material "land"); what belongs to one place of the line (tunnel mouth, beam, platform) is drawn at x = its metre - game.dist. What is ahead: game.S.feat [which, from m, to m, side]; bend: a curve.
const Mesh_ := preload("res://core/mesh.gd")
var game: Node
var pic: Node
var tunnel := 0.0
var bend := 0.0
var _day := 0.0
var _hour := 8.0
var _cut := Vector4.ZERO
func setup(g: Node) -> void: game = g; pic = g.pic
func prepare() -> bool:
	if pic == null: return true
	var v := PackedVector3Array(); var n := PackedVector3Array(); var ix := PackedInt32Array(); var zs: Array[float] = []; var z := -46.0
	while z <= 26.0: zs.append(z); z += 0.55 if absf(z) < 7.0 and absf(z) > 4.0 else 1.5
	var w := 92; for a in zs: for i in w: v.append(Vector3(-46.0 + i, 0, a)); n.append(Vector3.UP)
	for j in zs.size() - 1: for i in w - 1: var k := j * w + i; ix.append_array([k, k + 1, k + w, k + 1, k + w + 1, k + w])
	var l := []; l.resize(Mesh.ARRAY_MAX); l[Mesh.ARRAY_VERTEX] = v; l[Mesh.ARRAY_NORMAL] = n; l[Mesh.ARRAY_INDEX] = ix; var c := PackedColorArray(); c.resize(v.size()); c.fill(Color.WHITE); l[Mesh.ARRAY_COLOR] = c; var uv := PackedVector2Array(); uv.resize(v.size()); l[Mesh.ARRAY_TEX_UV] = uv; l[Mesh.ARRAY_TEX_UV2] = uv
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l); pic.put(m, Mesh_.one(Transform3D()), "ground")
	var rng := RandomNumberGenerator.new(); rng.seed = 5; var many := func(mesh: Mesh, count: int, at: Callable, casts: bool) -> void:
		var b := PackedFloat32Array(); for i in count: var q: Array = at.call(i); b.append_array(Mesh_.one(Transform3D(Basis(Vector3.UP, q[1]).scaled(Vector3.ONE * q[2]), q[0]), q[3] if q.size() > 3 else Color.WHITE, Color(rng.randf(), 0, 0, 0)))
		pic.put(mesh, b, "land", casts)
	many.call(Mesh_.of("l_tie", [["box", Vector3(0, 0.05, 0), Vector3.ZERO, Vector3(0.3, 0.14, 3.0), "7a5a44"]]), 120, func(i: int) -> Array: return [Vector3(-60.0 + i, 0, 0), 0.0, 1.0], false)
	pic.put(Mesh_.of("l_rail", [["box", Vector3(0, 0.17, 0.95), Vector3.ZERO, Vector3(100, 0.12, 0.12), "b8c0c8", {"code": 2, "polish": 0.8}], ["box", Vector3(0, 0.17, -0.95), Vector3.ZERO, Vector3(100, 0.12, 0.12), "b8c0c8", {"code": 2, "polish": 0.8}]]), Mesh_.one(Transform3D()), "thing")
	many.call(Mesh_.of("l_corn", [["blade", Vector3.ZERO, Vector3.ZERO, Vector3(0.42, 1.7, 0.5), "9ab83a", {"give": 0.25, "through": 0.6}], ["blade", Vector3(0.2, 0, 0.1), Vector3(0, 70, -18), Vector3(0.4, 1.4, 0.4), "c8b83a", {"give": 0.22, "through": 0.6}], ["blade", Vector3(-0.1, 0, 0.1), Vector3(0, -50, 20), Vector3(0.36, 1.3, 0.4), "86a838", {"give": 0.22, "through": 0.6}], ["blade", Vector3(0, 1.1, 0.06), Vector3.ZERO, Vector3(0.22, 0.6, 0.2), "ffd24a", {"give": 0.2}]]), 460, func(_i: int) -> Array: var s := -1.0 if rng.randf() < 0.72 else 1.0; return [Vector3(rng.randf_range(-60, 60), 0, s * rng.randf_range(12.6, 24.0 if s < 0.0 else 17.0)), rng.randf() * TAU, rng.randf_range(0.8, 1.3)], false)
	many.call(Mesh_.of("l_tree", [["rod", Vector3.ZERO, Vector3.ZERO, Vector3(0.5, 2.0, 0.5), "7a5038"], ["ball", Vector3(0, 2.9, 0), Vector3.ZERO, Vector3(2.8, 2.4, 2.8), "5f9a3a", {"give": 0.2, "through": 0.6}], ["ball", Vector3(0.7, 3.7, 0.3), Vector3.ZERO, Vector3(1.9, 1.7, 1.9), "7ab84a", {"give": 0.25, "through": 0.6}]]), 26, func(_i: int) -> Array: return [Vector3(rng.randf_range(-60, 60), 0, -rng.randf_range(13.0, 34.0)), rng.randf() * TAU, rng.randf_range(0.8, 1.5)], true)
	many.call(Mesh_.of("l_grass", [["blade", Vector3.ZERO, Vector3(0, 10, 8), Vector3(0.16, 0.5, 0.16), "8ab84a", {"give": 0.2, "through": 0.7}], ["blade", Vector3(0.14, 0, 0.06), Vector3(0, 60, -16), Vector3(0.14, 0.4, 0.14), "b0c84a", {"give": 0.2, "through": 0.7}], ["blade", Vector3(-0.12, 0, 0.1), Vector3(12, -50, 20), Vector3(0.14, 0.36, 0.14), "78a43a", {"give": 0.2, "through": 0.7}]]), 420, func(_i: int) -> Array: var s := -1.0 if rng.randf() < 0.6 else 1.0; return [Vector3(rng.randf_range(-60, 60), 0, s * rng.randf_range(2.9, 12.0)), rng.randf() * TAU, rng.randf_range(0.7, 1.4)], false)
	many.call(Mesh_.of("l_pole", [["rod", Vector3.ZERO, Vector3.ZERO, Vector3(0.24, 5.0, 0.24), "7a5a44"], ["box", Vector3(0, 4.6, 0), Vector3.ZERO, Vector3(0.14, 0.14, 1.4), "7a5a44"]]), 12, func(i: int) -> Array: return [Vector3(-60.0 + i * 10.0, 0, -8.1), 0.0, 1.0], true)
	pic.put(Mesh_.of("l_wire", [["box", Vector3(0, 4.66, -8.1), Vector3.ZERO, Vector3(100, 0.04, 0.04), "3a3038"]]), Mesh_.one(Transform3D()), "thing")
	for k: String in ["portal", "beam", "barn", "plat", "trestle"]: _mesh(k)
	return true
func _mesh(k: String) -> ArrayMesh:
	match k:
		"portal": return Mesh_.of("l_portal", [["box", Vector3(0, 2.6, 5.6), Vector3.ZERO, Vector3(1.0, 5.2, 1.6), "8a8490"], ["box", Vector3(0, 2.6, -5.6), Vector3.ZERO, Vector3(1.0, 5.2, 1.6), "8a8490"], ["box", Vector3(0, 5.5, 0), Vector3.ZERO, Vector3(1.0, 1.2, 12.6), "9a94a0"]])
		"beam": return Mesh_.of("l_beam", [["box", Vector3(0, 2.35, 0), Vector3.ZERO, Vector3(0.34, 0.34, 8.4), "e8382e"], ["box", Vector3(0, 2.35, 1.4), Vector3.ZERO, Vector3(0.36, 0.36, 1.2), "fff4df"], ["box", Vector3(0, 2.35, -1.4), Vector3.ZERO, Vector3(0.36, 0.36, 1.2), "fff4df"], ["rod", Vector3(0, 0, 4.1), Vector3.ZERO, Vector3(0.3, 2.6, 0.3), "7a5a44"], ["rod", Vector3(0, 0, -4.1), Vector3.ZERO, Vector3(0.3, 2.6, 0.3), "7a5a44"]])
		"plat": return Mesh_.of("l_plat", [["box", Vector3(0, 0.58, 4.5), Vector3.ZERO, Vector3(19.4, 1.16, 5.0), "a87a4a", {"dark": 0.6}], ["box", Vector3(0, 1.17, 4.5), Vector3.ZERO, Vector3(19.0, 0.05, 4.8), "d0a468", {"dark": 0.0}], ["box", Vector3(0, 1.2, 2.1), Vector3.ZERO, Vector3(19.0, 0.03, 0.16), "fff4df", {"dark": 0.0}]])
		"barn": return Mesh_.of("l_barn", [["box", Vector3(0, 1.8, 0), Vector3.ZERO, Vector3(7, 3.6, 4), "b8382e"], ["box", Vector3(0, 3.9, 1.1), Vector3(38, 0, 0), Vector3(7.6, 0.24, 3.2), "4a3a48"], ["box", Vector3(0, 3.9, -1.1), Vector3(-38, 0, 0), Vector3(7.6, 0.24, 3.2), "4a3a48"], ["box", Vector3(0, 1.3, 2.05), Vector3.ZERO, Vector3(2.4, 2.6, 0.1), "fff4df"]])
	return Mesh_.of("l_trestle", [["box", Vector3(0, -0.25, 0), Vector3.ZERO, Vector3(2.0, 0.3, 3.6), "9a6a44"], ["rod", Vector3(0, -9.0, 1.5), Vector3(8, 0, 0), Vector3(0.4, 9.0, 0.4), "7a5038"], ["rod", Vector3(0, -9.0, -1.5), Vector3(-8, 0, 0), Vector3(0.4, 9.0, 0.4), "7a5038"], ["box", Vector3(0, -4.0, 0), Vector3(0, 0, 0), Vector3(0.24, 0.24, 4.2), "7a5038"]])
func tick(dt: float) -> void:
	var S: RefCounted = game.S; var k := ""; var x := 99.0; var e := 99.0; if S.feat: k = game.data.id("features", S.feat[0]); x = S.feat[1] - game.dist; e = S.feat[2] - game.dist
	var d: RefCounted = game.deck; var inside := k == "tunnel" and x < 4.0 and e > -3.0; tunnel = move_toward(tunnel, 1.0 if inside else 0.0, dt * 2.5); if pic == null: return
	var b := 0.0; if k == "curve": var q := clampf((game.dist + 2.0 - S.feat[1] + 10.0) / (S.feat[2] - S.feat[1] + 20.0), 0.0, 1.0); b = -S.feat[3] * 0.0085 * sin(q * PI)
	bend = lerpf(bend, b, 1.0 - exp(-dt * 4.0)); _cut = Vector4(S.feat[1], S.feat[2], 5.2 if k == "tunnel" else -9.0, 0) if k in ["tunnel", "bridge"] else Vector4.ZERO
	pic.land({"dist": game.dist, "speed": game.speed, "bend": bend, "cut": _cut, "wind": clampf(game.speed / 16.0, 0.1, 1.0)})
	var c := 0.0; if S.run: c = float(game.host.column())
	var to := 7.4 if S.phase == "home" else 8.4 + c * 1.28; if S.fight and S.phase == "fight" and game.data.id("fights", S.fight[0]) == "in_the_gulp": to = 20.9
	_hour = lerpf(_hour, to, 1.0 - exp(-dt * 0.7)); _day -= dt; if _day < 0.0: _day = 0.05; pic.day(_hour, 0.0, tunnel)
	match k:
		"tunnel": for q: float in [x, e]: if absf(q) < 50.0: pic.draw(_mesh("portal"), Transform3D(Basis(), Vector3(q, 0, 0)), Color.WHITE)
		"beam": if absf(x) < 50.0: pic.draw(_mesh("beam"), Transform3D(Basis(), Vector3(x, 0, 0)), Color.WHITE)
		"bridge":
			var q := x
			while q < e:
				if absf(q) < 40.0: pic.draw(_mesh("trestle"), Transform3D(Basis(), Vector3(q, 0, 0)), Color.WHITE)
				q += 2.0
	if S.phase in ["home", "stop"] or absf(S.plat - game.dist) < 60.0: var p: float = S.plat - game.dist; pic.draw(_mesh("plat"), Transform3D(Basis(), Vector3(p, 0, 0)), Color.WHITE); pic.draw(_mesh("barn"), Transform3D(Basis(Vector3.UP, 0.1), Vector3(p - 3.0, 0, -9.0)), Color.WHITE)
