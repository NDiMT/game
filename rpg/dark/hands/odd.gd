extends Node3D
## One odd thing on a legendary: an eye, a crown, a chain ... Made by dark/hands/arm.gd, hung on a bone of the weapon, drawn with the weapon's own material (its colour burns in it). setup(name, material, near, size)   pose(dt)
const Mesh_ := preload("res://dark/hands/mesh.gd")
const HANGS := ["chain", "key", "ribbon"]                       # these hang, whichever way the weapon looks
var what := "eye"
var _m := MeshInstance3D.new()
var _t := randf() * 9.0
var _d := Vector3.DOWN; var _v := Vector3.ZERO; var _last := Vector3.INF; var _size := 1.0
func setup(w: String, mat: ShaderMaterial, near: bool, size: float) -> void:
	what = w; _size = size; _m.mesh = Mesh_.mesh("hands/o_" + w, 0 if near else 1); var own: ShaderMaterial = mat.duplicate(); own.set_shader_parameter("bones", 0); _m.material_override = own; _m.custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2)); add_child(_m); _m.scale = Vector3.ONE * size
func pose(dt: float) -> void:
	_t += dt
	match what:
		"halo": _m.position.y = (0.075 + 0.006 * sin(_t * 1.7)) * _size; _m.rotation = Vector3(0.16 * sin(_t * 0.9), _t * 0.5, 0.16 * cos(_t * 0.7))
		"wings": _m.rotation.x = 0.06 * sin(_t * 2.1)
	if what in HANGS and is_inside_tree():                          # a pendulum: it swings after the hand and comes to rest
		var g := global_transform; var p := g.origin; if _last == Vector3.INF or _last.distance_to(p) > 0.5: _last = p; _d = Vector3.DOWN; _v = Vector3.ZERO
		var h := minf(dt, 0.03); _v += ((Vector3.DOWN - _d) * 60.0 - _v * 4.0) * h; _d = (_d + _v * h - (p - _last) * 3.0).normalized(); _last = p
		var y := -_d; var z := (g.basis.z - y * y.dot(g.basis.z)).normalized(); var k := g.basis.get_scale().y * _size
		if z.length() > 0.5: _m.global_transform = Transform3D(Basis(y.cross(z), y, z).scaled_local(Vector3.ONE * k), p)
