extends Node3D
## Your coffin, of boards, open to be looked at from inside: x to the right of whoever lies in it, y up, -z to his feet; the origin lies on the ground under its middle. The lid hangs on its left edge.
##   lid(a, slip)  a radians up, slip 0..1 from the edge down to the ground on its left        glow(x)  how bright the candles stand behind the cracks
const Shape := preload("res://dark/nave/shape.gd")
const U := Vector3.UP
const FLOOR := 0.10                                              # it stands on planks
const HIGH := 0.43
const LINE := [[1.02, 0.225], [0.56, 0.355], [-1.02, 0.20]]      # z, half as wide as there: head, shoulders, feet
const EDGE := -0.355
class Boards extends Shape:                                       # 15 and 11 are kinds of dark/world.gdshader that bring their own warm light: here what falls through the cracks
	var cracks: Array = []                                         # [from, to, how strong]
	var all := -1.0
	func gone(p: Vector3) -> float:
		if all >= 0.0: return all
		var o := 0.0; for c: Array in cracks: o = maxf(o, float(c[2]) * exp(-p.distance_to(Geometry3D.get_closest_point_to_segment(p, c[0], c[1])) / 0.085))
		return o
var top := Node3D.new()
var mat: ShaderMaterial
var _cracks: MeshInstance3D

static func half(z: float) -> float:
	for i in 2: if z <= LINE[i][0] and z >= LINE[i + 1][0]: return remap(z, LINE[i][0], LINE[i + 1][0], LINE[i][1], LINE[i + 1][1])
	return 0.0
func setup(stone: ShaderMaterial) -> void:
	mat = stone.duplicate(); mat.set_shader_parameter("mossy", -1.0); glow(0.0)
	var s := Boards.new(); s.kind = 15; s.id = 9; s.cracks = [[Vector3(0.355, HIGH + FLOOR, 0.56), Vector3(0.20, HIGH + FLOOR, -1.02), 0.50], [Vector3(0.355, HIGH + FLOOR, 0.56), Vector3(0.225, HIGH + FLOOR, 1.02), 0.42]]
	var pts := []; for p: Array in LINE: pts.append(Vector2(p[1], p[0]))
	for i in range(2, -1, -1): pts.append(Vector2(-LINE[i][1], LINE[i][0]))
	for i in 6:                                                      # the sides, inside and out, two boards high
		var a: Vector2 = pts[i]; var c: Vector2 = pts[(i + 1) % 6]; var d := Vector3(c.x - a.x, 0, c.y - a.y); var nn := Vector3(-d.z, 0, d.x).normalized(); var m := Vector3((a.x + c.x) * 0.5, 0, (a.y + c.y) * 0.5 - 0.1); if nn.dot(m) > 0.0: nn = -nn
		var o := Vector3(a.x, FLOOR, a.y); var cut := maxi(1, int(d.length() / 0.13))
		for k in 2: s.ao = [0.55, 0.8][k]; s.flat(o + U * (HIGH * 0.5 * k + (0.004 if k else 0.0)), d, U * (HIGH * 0.5 - 0.004), nn, cut, 2, Vector2(i * 3.1, k * 0.7))
		s.ao = 0.9; s.flat(o - nn * 0.022 - U * 0.02, d, U * (HIGH + 0.02), -nn, 1, 1, Vector2(i * 1.7, 0.3)); s.flat(o + U * HIGH - nn * 0.022, d, nn * 0.022, U, 1, 1, Vector2(i, 0.9))
	s.ao = 0.4; for i in 2: for q: float in [-1.0, 1.0]: _piece(s, -1.0 if q < 0 else 0.0, 0.0 if q < 0 else 1.0, LINE[i][0], LINE[i + 1][0], FLOOR + 0.004, 1.0, 1)
	var m0 := MeshInstance3D.new(); m0.mesh = s.mesh(); m0.material_override = mat; add_child(m0)
	top.position = Vector3(EDGE, FLOOR + HIGH, 0); add_child(top); var l := Boards.new(); l.kind = 15; l.id = 9; var gaps := [-0.118, 0.112]
	for x: float in gaps: l.cracks.append([Vector3(x - EDGE, 0, 0.9), Vector3(x - EDGE, 0, -0.9), 0.48 if x > 0 else 0.30])
	l.cracks.append([Vector3(0.355 - EDGE, 0, 0.56), Vector3(0.20 - EDGE, 0, -1.02), 0.55]); l.cracks.append([Vector3(0.355 - EDGE, 0, 0.56), Vector3(0.225 - EDGE, 0, 1.02), 0.45])
	for b: Array in [[-0.6, gaps[0] - 0.0016], [gaps[0] + 0.0016, gaps[1] - 0.0022], [gaps[1] + 0.0022, 0.6]]:       # three boards, a finger thick, and two that hold them together
		for i in 2: for k in 8:
			var z0 := lerpf(LINE[i][0], LINE[i + 1][0], k / 8.0); var z1 := lerpf(LINE[i][0], LINE[i + 1][0], (k + 1) / 8.0); l.ao = 0.75; _slice(l, b[0], b[1], z0, z1, 0.0, -1.0); l.ao = 1.0; _slice(l, b[0], b[1], z0, z1, 0.022, 1.0)
	for z: float in [0.74, -0.70]: l.ao = 0.7; l.box(Vector3(-EDGE, -0.010, z), Basis.from_scale(Vector3(half(z) - 0.03, 0.011, 0.045)), 0.004)
	for i in 6: var a: Vector2 = pts[i]; var c: Vector2 = pts[(i + 1) % 6]; var d := Vector3(c.x - a.x, 0, c.y - a.y); var nn := Vector3(d.z, 0, -d.x).normalized(); var m := Vector3(a.x + c.x, 0, a.y + c.y); nn *= signf(nn.dot(m)); l.flat(Vector3(a.x - EDGE, 0, a.y), d, U * 0.022, nn)
	var m1 := MeshInstance3D.new(); m1.mesh = l.mesh(); m1.material_override = mat; top.add_child(m1)
	var c := Boards.new(); c.kind = 15; c.id = 11; c.all = 1.0; var rng := RandomNumberGenerator.new(); rng.seed = 3
	for x: float in gaps:                                             # light in the cracks: it breaks off where a board swells
		var z := -0.95; while z < 0.95: var z1 := minf(0.95, z + rng.randf_range(0.10, 0.42)); var wide := (0.0018 if x > 0 else 0.0011) * rng.randf_range(0.6, 1.3); c.flat(Vector3(x - EDGE - wide, 0.001, z), Vector3.RIGHT * wide * 2.0, Vector3.BACK * (z1 - z), -U); z = z1 + rng.randf_range(0.0, 0.10)
	for i in 2: var p0 := Vector3(LINE[i][1] - EDGE - 0.002, -0.0035, LINE[i][0]); var p1 := Vector3(LINE[i + 1][1] - EDGE - 0.002, -0.0035, LINE[i + 1][0]); c.flat(p0, p1 - p0, U * 0.0034, Vector3.LEFT)
	_cracks = MeshInstance3D.new(); _cracks.mesh = c.mesh(); _cracks.material_override = mat; top.add_child(_cracks)
func _slice(s: Shape, x0: float, x1: float, z0: float, z1: float, y: float, up: float) -> void:
	var a := Vector2(maxf(x0, -half(z0)), minf(x1, half(z0))); var b := Vector2(maxf(x0, -half(z1)), minf(x1, half(z1))); if a.y <= a.x and b.y <= b.x: return
	a.y = maxf(a.x, a.y); b.y = maxf(b.x, b.y); var f := s.v.size(); var n := 3
	for j in 2: for i in n + 1: var q: Vector2 = [a, b][j]; var x := lerpf(q.x, q.y, i / float(n)); s.vert(Vector3(x - EDGE, y, [z0, z1][j]), U * up, Vector3.BACK, 1.0, Vector2([z0, z1][j], x + x0 * 3.0))
	for i in n: s.tri(f + i, f + i + 1, f + n + 2 + i); s.tri(f + i, f + n + 2 + i, f + n + 1 + i)
func _piece(s: Shape, k0: float, k1: float, z0: float, z1: float, y: float, up: float, _n: int) -> void:
	var f := s.v.size(); for z: float in [z0, z1]: for k: float in [k0, k1]: s.vert(Vector3(half(z) * k, y, z), U * up, Vector3.BACK, 1.0, Vector2(z, half(z) * k))
	s.tri(f, f + 1, f + 3); s.tri(f, f + 3, f + 2)
func glow(x: float) -> void: mat.set_shader_parameter("town", Vector3(x, 1.0, 0.0))
func lid(a: float, slip := 0.0, jolt := 0.0) -> void:
	top.rotation = Vector3(0, -0.10 * slip, a); top.position = Vector3(EDGE - 0.05 * slip, FLOOR + HIGH - jolt - (HIGH + 0.03) * slip * slip, 0.10 * slip); if _cracks: _cracks.visible = a < 0.30
