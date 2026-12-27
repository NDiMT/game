extends Node3D
## What a blow throws into the air in the dark look: sparks and drops (lines one art pixel wide), chips, dust. Two draws, nothing on the graphics card remembers.
##   fx.sparks(at, way, n, speed, colour, life)   fx.drops(at, n)   fx.chips(at, way, n, colour)   fx.dust(at, n, size, colour)   fx.flash(at, colour, strength, seconds)   fx.step(dt)
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const FIRE := Color(3.4, 1.7, 0.5)
const MOST := 220
const PUFFS := 70
var light: Light
var rng := RandomNumberGenerator.new()
var floor_ := func(_p: Vector3) -> float: return 0.0          # how high the ground is
var _s: Array = []                                              # sparks and chips: [p, v, life, all, colour, kind]   kind 0 spark 1 drop
var _d: Array = []                                              # [p, v, life, all, size, colour, seed, solid]
var _sm: MultiMesh
var _dm: MultiMesh
var _lamp := 0
var _fl := [0.0, 1.0, 0.0]

func setup(l: Light, art: Vector2) -> void:
	light = l; rng.seed = 5; var q := QuadMesh.new(); _sm = _many(q, "spark", MOST, 11); _dm = _many(q, "puff", PUFFS, 9); size(art); _lamp = light.lamp(Vector3(0, -50, 0), Color(1, 0.7, 0.4), 0.0, 7.0, false, 0.0, false)
func size(art: Vector2) -> void: (get_child(0) as MultiMeshInstance3D).material_override.set_shader_parameter("art", art)
func _many(mesh: Mesh, sh: String, n: int, order: int) -> MultiMesh:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_custom_data = true; m.mesh = mesh; m.instance_count = n; m.visible_instance_count = 0
	var x := MultiMeshInstance3D.new(); x.multimesh = m; x.material_override = Look.shader(sh); x.material_override.render_priority = order; x.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); add_child(x); return m

func _r(w := 1.0) -> Vector3: return Vector3(rng.randfn(), rng.randfn(), rng.randfn()) * 0.5 * w
func sparks(at: Vector3, way: Vector3, n: int, speed := 5.0, c := FIRE, life := 0.55, wide := 0.6) -> void:
	for i in n:
		if _s.size() >= MOST: return
		var l := life * rng.randf_range(0.35, 1.0); _s.append([at + _r(0.03), (way + _r(wide)) * speed * rng.randf_range(0.25, 1.0), l, l, c, 0])
func drops(at: Vector3, n: int, speed := 2.6) -> void:
	for i in n:
		if _s.size() >= MOST: return
		var a := rng.randf() * TAU; var l := rng.randf_range(0.3, 0.6); _s.append([at + Vector3(cos(a), 0, sin(a)) * 0.2 * rng.randf(), Vector3(cos(a) * rng.randf_range(0.3, 1.2), rng.randf_range(0.6, 1.2) * speed, sin(a) * rng.randf_range(0.3, 1.2)), l, l, Color(0.30, 0.42, 0.55) * 1.4, 1])
func dust(at: Vector3, n: int, big := 0.4, c := Color(0.20, 0.21, 0.23), speed := 0.8, wide := 0.25) -> void:
	for i in n:
		if _d.size() >= PUFFS: _d.pop_front()
		var l := rng.randf_range(0.7, 1.5); _d.append([at + _r(wide) * Vector3(1, 0.4, 1), (_r(1.0) + Vector3(0, 0.25, 0)) * speed, l, l, big * rng.randf_range(0.6, 1.2), c, rng.randf(), 0.0])
func chips(at: Vector3, way: Vector3, n: int, c := Color(0.05, 0.045, 0.045), speed := 3.0) -> void:
	for i in n:
		if _d.size() >= PUFFS: _d.pop_front()
		var l := rng.randf_range(0.6, 1.3); _d.append([at + _r(0.12), (way + _r(0.8) + Vector3(0, 0.35, 0)) * speed * rng.randf_range(0.3, 1.0), l, l, rng.randf_range(0.02, 0.055), c, rng.randf(), 1.0])
func flash(at: Vector3, c: Color, strength: float, secs: float) -> void: _fl = [secs, secs, strength]; light.move(_lamp, at); light.lamps[_lamp].c = c

func step(dt: float) -> void:
	_fl[0] = maxf(0.0, _fl[0] - dt); var u: float = _fl[0] / _fl[1]; light.power(_lamp, _fl[2] * u * u)
	if u <= 0.0: light.move(_lamp, Vector3(0, -50, 0))
	var k := 0
	for s: Array in _s:
		s[1] += Vector3(0, -9.0 * dt, 0); s[1] *= 1.0 - (1.2 if s[5] == 0 else 0.2) * dt; s[0] += s[1] * dt; s[2] -= dt; var y: float = floor_.call(s[0])
		if s[0].y < y + 0.01 and s[1].y < 0.0:
			if s[5] == 1: s[2] = 0.0
			else: s[0].y = y + 0.01; s[1] = Vector3(s[1].x * 0.6, -s[1].y * 0.35, s[1].z * 0.6)
	_s = _s.filter(func(s): return s[2] > 0.0)
	for s: Array in _s:
		var f: float = s[2] / s[3]; var tail: Vector3 = s[1] * (0.034 if s[5] == 0 else 0.020) * minf(1.0, f * 1.6); var c: Color = s[4]
		if s[5] == 0: c = Color(c.r * (0.35 + 0.9 * f), c.g * (0.10 + 0.95 * f * f), c.b * (0.05 + f * f * f))
		_sm.set_instance_transform(k, Transform3D(Basis(tail, Vector3(0, 0.001, 0), Vector3(0, 0, 0.001)), s[0])); _sm.set_instance_custom_data(k, c); k += 1
	_sm.visible_instance_count = k; k = 0
	for s: Array in _d:
		if s[7] > 0.5: s[1] += Vector3(0, -9.0 * dt, 0); var y: float = floor_.call(s[0]); if s[0].y < y + 0.03 and s[1].y < 0.0: s[1] = Vector3(s[1].x * 0.4, -s[1].y * 0.25, s[1].z * 0.4); s[0].y = y + 0.03
		else: s[1] *= 1.0 - 2.6 * dt
		s[0] += s[1] * dt; s[2] -= dt
	_d = _d.filter(func(s): return s[2] > 0.0)
	for s: Array in _d:
		var f: float = s[2] / s[3]; var w: float = s[4] * (1.0 if s[7] > 0.5 else 0.45 + 1.0 * sqrt(1.0 - f)); var c: Color = s[5]
		_dm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * w).rotated(Vector3.UP, 0.0), s[0])); c.a = (1.0 + s[6] * 0.98) if s[7] > 0.5 else f; _dm.set_instance_custom_data(k, Color(c.r, c.g, c.b, c.a)); k += 1
	_dm.visible_instance_count = k
