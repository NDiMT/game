extends MeshInstance3D
## GUARD on the shield itself: five slits in the upper rim that burn one after the other. One that goes out flares, spits sparks and dies red; with all five lit the whole rim is on fire. Child of dark/hands/arm.gd ("shield"); show_(n) with n 0..5 every frame. Seen from both sides: by the one who carries it and by his friends.
const N := 5
const STEP := 0.27                                              # rad from one to the next
const IN := 0.250
const OUT := 0.306
var _n := -1
var _lit := [0.0, 0.0, 0.0, 0.0, 0.0]
var _fresh := [0.0, 0.0, 0.0, 0.0, 0.0]
var _ash := [0.0, 0.0, 0.0, 0.0, 0.0]                         # 1 = has gone out just now
var _full := 0.0
var _t := 0.0
var _was := []
func setup(near: bool) -> void:
	mesh = ImmediateMesh.new(); var m := ShaderMaterial.new(); m.shader = load("res://dark/look.gd").reads("hands/notch"); m.set_shader_parameter("near", 1.0 if near else 0.0); material_override = m; custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2)); show_(0, 1.0)
func burning() -> float: return _lit.reduce(func(a, b): return a + b, 0.0) / N
func show_(n: int, dt: float) -> void:
	for i in N:
		if i < n and _n >= 0 and i >= _n: _fresh[i] = 1.0
		if i >= n and i < _n: _ash[i] = 1.0
		_ash[i] = maxf(0.0, _ash[i] - dt * 1.5)
		_lit[i] = move_toward(_lit[i], 1.0 if i < n else 0.0, dt * (14.0 if i < n else 4.0)); _fresh[i] = maxf(0.0, _fresh[i] - dt * 3.0)
	_n = n; _t += dt; _full = move_toward(_full, 1.0 if n == N else 0.0, dt * (5.0 if n == N else 9.0)); var now_ := _lit + _fresh + _ash
	if now_ == _was and _full <= 0.0: return
	_was = now_; var im: ImmediateMesh = mesh; im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in N:
		var a := (i - 2) * STEP + 0.2; var big: float = 1.0 + 0.5 * _fresh[i] + 0.12 * _lit[i] + 0.7 * maxf(0.0, _ash[i] * 3.0 - 2.0); var out := Vector3(-sin(a), cos(a), 0); var side := Vector3(cos(a), sin(a), 0) * 0.0105 * big; var c := Color(_lit[i], _fresh[i], 0, _ash[i])
		var i0 := out * IN; var o0 := out * (OUT + 0.030 * (big - 1.0)); var f := Vector3(0, 0, -0.054); var b := Vector3(0, 0, 0.010 + 0.006 * _lit[i])
		for w: Vector3 in [f, b]: _quad(im, i0 - side * 0.55 + w * 0.8, i0 + side * 0.55 + w * 0.8, o0 + side + w, o0 - side + w, c, 0.0, 1.0)
		_quad(im, i0 - side * 0.55 + b * 0.8, i0 - side * 0.55 + f * 0.8, o0 - side + f, o0 - side + b, c, 0.0, 1.0); _quad(im, i0 + side * 0.55 + f * 0.8, i0 + side * 0.55 + b * 0.8, o0 + side + b, o0 + side + f, c, 0.0, 1.0)
		_quad(im, o0 - side + b, o0 + side + b, o0 + side + f, o0 - side + f, c, 0.9, 1.0)
		if _ash[i] > 0.0:                                                   # what it spits: down and to the sides
			for k in 4:
				var u: float = 1.0 - _ash[i]; var q := out * (OUT + 0.02) + Vector3(cos(a), sin(a), 0) * ((k - 1.5) * 0.22 * u) + out * (0.09 + 0.07 * fposmod(k * 0.62 + i * 0.37, 1.0)) * u - Vector3(0, 0.40 * u * u, 0); var h := 0.0065 * (1.0 - u)
				for z: float in [-0.058, 0.02]: var o := Vector3(0, 0, z); _quad(im, q + Vector3(-h, -h, 0) + o, q + Vector3(h, -h, 0) + o, q + Vector3(h, h, 0) + o, q + Vector3(-h, h, 0) + o, Color(1, 1 - u, 0, 0), 0.3, 0.7)
	if _full > 0.0:                                                      # all five: flames along the rim
		for i in 21:
			var a := (i - 10) * 0.146 + 0.2; var out := Vector3(-sin(a), cos(a), 0); var up_ := (out + Vector3.UP * 0.9).normalized(); var side := Vector3(cos(a), sin(a), 0) * (0.026 + 0.008 * sin(i * 1.9)); var h := (0.064 + 0.030 * sin(_t * 9.0 + i * 2.3) + 0.022 * sin(_t * 17.0 + i * 4.1)) * _full + 0.012; var foot := out * (OUT - 0.012)
			for z: float in [-0.056, 0.014]: var o := Vector3(0, 0, z); _quad(im, foot - side + o, foot + side + o, foot + up_ * h + side + o, foot + up_ * h - side + o, Color(_full, fposmod(i * 0.37, 1.0), 1.0), 0.0, 1.0)
	im.surface_end()
func _quad(im: ImmediateMesh, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, v0: float, v1: float) -> void:
	for q: Array in [[a, 0.0, v0], [b, 1.0, v0], [c, 1.0, v1], [a, 0.0, v0], [c, 1.0, v1], [d, 0.0, v1]]: im.surface_set_color(col); im.surface_set_uv(Vector2(q[1], q[2])); im.surface_add_vertex(q[0])
