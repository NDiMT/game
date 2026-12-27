extends MeshInstance3D
## GUARD on the shield itself: five slits in the upper rim that burn one after the other. Child of dark/hands/arm.gd ("shield"); show_(n) with n 0..5 every frame. Seen from both sides: by the one who carries it and by his friends.
const N := 5
const STEP := 0.27                                              # rad from one to the next
const IN := 0.250
const OUT := 0.306
var _n := -1
var _lit := [0.0, 0.0, 0.0, 0.0, 0.0]
var _fresh := [0.0, 0.0, 0.0, 0.0, 0.0]
var _was := []
func setup(near: bool) -> void:
	mesh = ImmediateMesh.new(); var m := ShaderMaterial.new(); m.shader = load("res://dark/hands/notch.gdshader"); m.set_shader_parameter("near", 1.0 if near else 0.0); material_override = m; custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2)); show_(0, 1.0)
func burning() -> float: return _lit.reduce(func(a, b): return a + b, 0.0) / N
func show_(n: int, dt: float) -> void:
	for i in N:
		if i < n and _n >= 0 and i >= _n: _fresh[i] = 1.0
		_lit[i] = move_toward(_lit[i], 1.0 if i < n else 0.0, dt * (14.0 if i < n else 4.0)); _fresh[i] = maxf(0.0, _fresh[i] - dt * 3.0)
	_n = n; var now_ := _lit + _fresh
	if now_ == _was: return
	_was = now_; var im: ImmediateMesh = mesh; im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in N:
		var a := (i - 2) * STEP + 0.2; var big: float = 1.0 + 0.5 * _fresh[i] + 0.12 * _lit[i]; var out := Vector3(-sin(a), cos(a), 0); var side := Vector3(cos(a), sin(a), 0) * 0.0105 * big; var c := Color(_lit[i], _fresh[i], 0)
		var i0 := out * IN; var o0 := out * (OUT + 0.030 * (big - 1.0)); var f := Vector3(0, 0, -0.054); var b := Vector3(0, 0, 0.010 + 0.006 * _lit[i])
		for w: Vector3 in [f, b]: _quad(im, i0 - side * 0.55 + w * 0.8, i0 + side * 0.55 + w * 0.8, o0 + side + w, o0 - side + w, c, 0.0, 1.0)
		_quad(im, i0 - side * 0.55 + b * 0.8, i0 - side * 0.55 + f * 0.8, o0 - side + f, o0 - side + b, c, 0.0, 1.0); _quad(im, i0 + side * 0.55 + f * 0.8, i0 + side * 0.55 + b * 0.8, o0 + side + b, o0 + side + f, c, 0.0, 1.0)
		_quad(im, o0 - side + b, o0 + side + b, o0 + side + f, o0 - side + f, c, 0.9, 1.0)
	im.surface_end()
func _quad(im: ImmediateMesh, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, v0: float, v1: float) -> void:
	for q: Array in [[a, 0.0, v0], [b, 1.0, v0], [c, 1.0, v1], [a, 0.0, v0], [c, 1.0, v1], [d, 0.0, v1]]: im.surface_set_color(col); im.surface_set_uv(Vector2(q[1], q[2])); im.surface_add_vertex(q[0])
