extends RefCounted
## What the line does to the train (S.feat): tunnel, bridge over a gorge, low beam, curve. Each is remembered from the moment it is announced (40 m ahead, outside the picture) until it is far behind, so nothing ever appears or goes before one's eyes.
##   setup(game)   begin()   tick(dt) -> [[place, reach, colour], ..] the lamps of the tunnel      cut  what the shader has to leave out (from, to, kind)
const Mesh_ := preload("res://core/mesh.gd")
const WARM := Color(1.0, 0.72, 0.34)
var game: Node
var pic: Node
var cut := Vector4.ZERO
var _l: Array = []                                              # [which, from, to, side]
var _ground: MultiMeshInstance3D
var _left: MultiMeshInstance3D
var _right: MultiMeshInstance3D
func setup(g: Node) -> void: game = g; pic = g.pic
func m(n: String) -> ArrayMesh: return Mesh_.get_("land/mesh/" + n)
func begin() -> void:
	for n: String in ["portal_in", "portal_out", "tunwall", "cliff_in", "cliff_out", "valley", "river", "trestle", "beam", "ducksign", "curvesign", "signal"]: m(n)
	_ground = pic.put(m("ground"), Mesh_.one(Transform3D()), "ground"); _left = pic.put(m("groundl"), Mesh_.one(Transform3D()), "ground"); _right = pic.put(m("groundr"), Mesh_.one(Transform3D()), "ground"); _gorge(false, 0.0, 0.0)
func _gorge(on: bool, x: float, e: float) -> void:              # the country is one sheet; over a gorge it is two, with a real hole between them
	_ground.visible = not on; _left.visible = on; _right.visible = on
	if on: _left.multimesh.set_instance_transform(0, Transform3D(Basis(), Vector3(x, 0, 0))); _right.multimesh.set_instance_transform(0, Transform3D(Basis(), Vector3(e, 0, 0)))
func at(n: String, x: float, y := 0.0, z := 0.0, turn := 0.0, k := 1.0, casts := true) -> void: pic.draw(m(n), Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * k), Vector3(x, y, z)), Color.WHITE, Color(0, 0, 0, 0), casts)
func clear() -> void: _l.clear(); cut = Vector4.ZERO; _gorge(false, 0.0, 0.0)
func tick(_dt: float) -> Array:
	var S: RefCounted = game.S; var d: float = game.dist
	if S.feat and not _l.any(func(q: Array) -> bool: return q[0] == S.feat[0] and absf(q[1] - S.feat[1]) < 1.0): _l.append(S.feat.duplicate())
	_l = _l.filter(func(q: Array) -> bool: return q[2] - d > -60.0 and q[1] - d < 400.0); cut = Vector4.ZERO; var over := false; var lamps := []
	for q: Array in _l:
		var k: String = game.data.id("features", q[0]); var x: float = q[1] - d; var e: float = q[2] - d
		match k:
			"tunnel":
				cut = Vector4(q[1], q[2], 5.2, 0); if x < 52.0: at("portal_in", x)
				if e < 52.0: at("portal_out", e)
				var n := maxi(1, roundi((e - x) / 8.0)); var w := (e - x) / n
				for i in n:
					var c := x + (i + 0.5) * w; if absf(c) > 30.0: continue
					pic.draw(m("tunwall"), Transform3D(Basis.from_scale(Vector3(w / 8.0, 1, 1)), Vector3(c, 0, 0)), Color.WHITE, Color(0, 0, 0, 0), false); var far := absf(c + 0.6)
					if far < 17.0: lamps.append([Vector3(c + 0.6, 2.2, -7.1), 9.5 * smoothstep(17.0, 10.0, far) * game.land.tunnel, WARM, far])
			"bridge":
				if x < 90.0 and e > -90.0: over = true; _gorge(true, x, e); cut = Vector4(q[1], q[2], -9.0, 0)
				if x < 60.0: at("cliff_in", x, 0, 0, 0, 1, false)
				if e < 60.0: at("cliff_out", e, 0, 0, 0, 1, false)
				var n := ceili((e - x) / 24.0); for i in n: var c := x + (i + 0.5) * (e - x) / n; if absf(c) < 62.0: pic.draw(m("valley"), Transform3D(Basis.from_scale(Vector3((e - x) / n / 24.0, 1, 1)), Vector3(c, 0, 0)), Color.WHITE, Color(0, 0, 0, 0), false)
				at("river", (x + e) * 0.5 - 8.0, 0, 0, 0.12, 1, false); n = floori((e - x) / 6.0); for i in n: var c := x + (i + 0.5) * (e - x) / n; if absf(c) < 30.0: pic.draw(m("trestle"), Transform3D(Basis.from_scale(Vector3((e - x) / n / 6.0, 1, 1)), Vector3(c, 0, 0)), Color.WHITE, Color(0, 0, 0, 0), false)
				for i in 7: var c := x + 12.0 + (e - x - 24.0) * (i + 0.5) / 7.0; if absf(c) < 40.0: for j in 3: pic.air(Vector3(c + j * 1.7, -8.0 + 0.5 * j, [5.0, -3.5, -9.0, 2.0, 7.0, -6.0, 0.0][i] - j * 0.6), 3.0 - 0.6 * j, pic.SMOKE, Color(pic.smoke).lerp(Color("#c9a8d8"), 0.35), game.land.rnd(i * 3 + j), 0.1, i)
			"beam":
				if absf(x) < 60.0: at("beam", x)
				for s: float in [-16.0, -30.0]: if absf(x + s) < 50.0: at("ducksign", x + s, -0.25, -8.7, 0.0, 1.0)
			"curve": for i in 6: var c := x + i * 9.0; if absf(c) < 50.0: at("curvesign", c, -0.25, -8.8, 0.0, 1.0)
	if not over and _left.visible: _gorge(false, 0.0, 0.0)
	lamps.sort_custom(func(a: Array, b: Array) -> bool: return a[3] < b[3]); return lamps.slice(0, 3)
