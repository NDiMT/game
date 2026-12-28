extends Node3D
## One place that does something for a while, or a warning; see spells.gd zone(). age(k) 0..1 through its life (a warning: k = 1 is the blow), reach(r) for "ring", gone().
const Shape := preload("res://dark/magic/shape.gd")
const Shot := preload("res://dark/magic/shot.gd")
const Glow := preload("res://dark/things/glow.gd")
const Prop := preload("res://dark/things/prop.gd")
#              lamp: colour, strength, reach, height
const LAMP := {"trap": [Color(1.0, 0.72, 0.32), 1.5, 3.4, 0.55], "snare": [Color(1.0, 0.72, 0.32), 3.0, 4.0, 0.7], "circle": [Color(1.0, 0.82, 0.42), 2.4, 5.5, 0.9], "fire": [Color(1.0, 0.42, 0.11), 7.0, 7.0, 0.8], "light": [Color(1.0, 0.80, 0.45), 8.0, 9.0, 1.5], "frost": [Color(0.35, 0.65, 1.0), 2.2, 5.0, 0.7], "warn": [Color(1.0, 0.26, 0.05), 0.0, 5.0, 0.35], "cone": [Color(1.0, 0.26, 0.05), 0.0, 5.0, 0.35], "line": [Color(1.0, 0.26, 0.05), 0.0, 5.0, 0.35], "ring": [Color(1.0, 0.30, 0.07), 3.0, 8.0, 2.0]}
var _kind := ""
var _r := 1.0
var _k := 0.0
var _t := 0.0
var _mark: MeshInstance3D
var _rise: MeshInstance3D
var _parts: Array[Node3D] = []
var _fires: MultiMeshInstance3D
var _rain: MultiMeshInstance3D
var _fx: Node
var _leave := 0.0
var _out := -1.0
var _lamp := 0
var _light: Node
var _danger := false

func lie(kind: String, r: float) -> void:
	_kind = kind; _r = r; _danger = kind in ["warn", "cone", "line"]; var big := maxf(r, 0.6) if kind in ["trap", "snare"] else r
	if Shape.FLOOR.has(kind): _mark = Shape.mark(kind, big); add_child(_mark)
	match kind:
		"warn", "cone", "line": _rise = Shape.rise(0, Shape.outline(kind, r - 0.03 if kind == "warn" else r), 0.3)
		"ring": _rise = Shape.rise(3, Shape.outline(kind, 1.0), 0.85)
		"circle": _rise = Shape.rise(1, Shape.outline(kind, r - 0.07), 1.0)
		"frost": _rise = Shape.rise(2, Shape.outline(kind, r * 0.96), 0.9); var i := MeshInstance3D.new(); i.mesh = preload("res://dark/arms/mesh.gd").mesh("magic/ice"); i.material_override = Shape.Look.shader("magic/ice"); i.scale = Vector3(r, 1.0, r); add_child(i); _parts.append(i)
		"trap", "snare": _parts.assign(Shot.jaws()); _parts[0].scale = Vector3.ONE * maxf(1.0, big / 0.62 * 0.85); add_child(_parts[0]); for x in _parts[0].find_children("*", "MeshInstance3D", true, false): x.material_override.set_shader_parameter("bright", 3.2)
		"decoy": var d := Shape.body("magic/decoy", Color(0.34, 0.40, 0.33)); add_child(d); _parts.append(d)
		"volley": _arrows(26)
		"fire": _burn(clampi(int(r * r * 7.0), 12, 34))
		"light": var c := Shape.core(3, 0.15, 0.0); c.position.y = 1.35; add_child(c); _parts.append(c)
	if _rise: add_child(_rise)
func _burn(n: int) -> void:
	var w: Array = []
	for i in n: var a := i * 2.39996; var l := _r * 0.90 * sqrt((i + 0.5) / n); var s := (0.75 + 0.6 * fmod(i * 0.618, 1.0)) * (1.15 - 0.45 * l / _r); w.append([Vector3(cos(a) * l, 0, sin(a) * l), 0.42 * s, 0.80 * s, 17.0 + i % 3, 0.0])
	_fires = Prop.flames(w); add_child(_fires)
func _arrows(n: int) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = preload("res://dark/arms/mesh.gd").mesh("magic/arrow"); mm.instance_count = n; _rain = MultiMeshInstance3D.new(); _rain.multimesh = mm; var one := Shape.body("magic/arrow", Color(0.5, 0.06, 0.05)); _rain.material_override = one.material_override; one.free(); _rain.custom_aabb = AABB(Vector3(-_r - 1, -0.5, -_r - 1), Vector3(_r * 2 + 2, 9, _r * 2 + 2)); add_child(_rain)
func _enter_tree() -> void:
	_fx = get_tree().get_first_node_in_group("fx"); _light = Glow.of(self)
	if LAMP.has(_kind) and _lamp == 0: var l: Array = LAMP[_kind]; _lamp = Glow.lamp(_light, _at(), l[0], 0.0 if _danger else l[1] * 0.1, l[2], 0.5, _kind in ["fire", "light"])
func _at() -> Vector3: var h: float = LAMP[_kind][3]; return global_transform * Vector3(0, h, -_r * 0.5 if _kind in ["cone", "line"] else 0.0)
func _exit_tree() -> void: Glow.remove(_light, _lamp); _lamp = 0
func age(k: float) -> void: _k = k
func reach(r: float) -> void: _k = r / _r; if _rise: _rise.scale = Vector3(maxf(r, 0.05), 1.0 - 0.6 * smoothstep(0.7, 1.0, _k), maxf(r, 0.05)); _rise.material_override.set_shader_parameter("along", r)
func gone() -> void:
	if _out >= 0.0: return
	_out = 0.0
	if _fx and is_instance_valid(_fx) and is_inside_tree():
		if _kind == "frost": _fx.throw("ice", global_position + Vector3.UP * 0.35, 22, Vector3.UP * 1.8, 2.6, 0.06, 0.9); _fx.throw("dust", global_position + Vector3.UP * 0.2, 4, Vector3.ZERO, 0.8, 0.5, 0.9)
		if _kind == "decoy": _fx.throw("splinter", global_position + Vector3.UP * 0.9, 18, Vector3.UP * 2.0, 3.0, 0.05, 1.0); _fx.throw("dust", global_position + Vector3.UP * 0.7, 6, Vector3.UP * 0.4, 0.8, 0.5, 1.0)
		if _kind == "fire": var own: Node = _fx.n if "n" in _fx and _fx.n else _fx; own.mark(global_position, _r * 0.9, 6.0, "scorch")
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_t += dt
	if _out >= 0.0: _out += dt; if _out > 0.3: queue_free(); return
	var there := smoothstep(0.0, 0.14, _t) * (1.0 - clampf(_out * 4.0, 0.0, 1.0) if _out >= 0.0 else 1.0); var pop := there * (1.0 + 0.30 * sin(PI * clampf(_t / 0.25, 0.0, 1.0)))
	if _mark: _mark.material_override.set_shader_parameter("k", _k); _mark.material_override.set_shader_parameter("a", there)
	if _rise: _rise.material_override.set_shader_parameter("a", there * (1.0 - smoothstep(0.75, 1.0, _k) if _kind == "ring" else 1.0))
	if _lamp:
		var l: Array = LAMP[_kind]; Glow.move(_light, _lamp, _at()); Glow.power(_light, _lamp, there * (2.0 + 4.6 * _k * _k + (2.4 if _k > 0.9 else 0.0)) if _danger else there * l[1] * (1.0 - _k * 0.7 if _kind == "ring" else 1.0))
	match _kind:
		"warn", "cone", "line": _rise.material_override.set_shader_parameter("high", 0.16 + 0.22 * _k + (0.30 if _k > 0.9 else 0.0)); _rise.material_override.set_shader_parameter("heat", 0.80 + 0.35 * _k)
		"frost": var m := smoothstep(0.0, 0.16, _t); _parts[0].scale.y = maxf(0.01, m * (1.0 + 0.18 * sin(PI * clampf(_t / 0.3, 0.0, 1.0)))); _parts[0].material_override.set_shader_parameter("a", 1.0 - smoothstep(0.8, 1.0, _k) * 0.6 if _out < 0.0 else there * 0.5)
		"trap": _jaws(0.0)
		"snare": _jaws(1.22 * smoothstep(0.0, 0.09, _t) - 0.10 * absf(sin(_t * 17.0)) * maxf(0.0, 1.0 - _t))
		"decoy": _parts[0].rotation = Vector3(-1.4 * (1.0 - smoothstep(0.0, 0.16, _t)), 0, 0.05 * sin(_t * 9.0) * maxf(0.0, 1.0 - _t) + 0.012 * sin(_t * 1.7))
		"light": _parts[0].position.y = 1.35 + 0.06 * sin(_t * 2.0); _parts[0].material_override.set_shader_parameter("a", there)
		"volley":
			var mm := _rain.multimesh; var n := mm.instance_count
			for i in n:
				var u := fposmod(_t * 1.6 + i * 0.618, 1.0); var c := floorf(_t * 1.6 + i * 0.618); var a := (i + c * 7.0) * 2.4; var l := _r * 0.95 * sqrt(fposmod(i * 0.377 + c * 0.531, 1.0)); var y := maxf(0.26, (1.0 - u * 2.6) * 8.0)
				mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(-1.38, a * 0.1, 0)).scaled(Vector3.ONE * (1.25 if u < 0.92 else 0.001)), Vector3(cos(a) * l, y, sin(a) * l)))
	if _fires: _fires.scale = Vector3(1, maxf(0.01, pop * (1.0 - 0.7 * smoothstep(0.75, 1.0, _k))), 1); _fires.visible = there > 0.2
	if _fx and is_instance_valid(_fx) and _out < 0.0:
		_leave -= dt
		if _leave <= 0.0:
			var a := randf() * TAU; var at := global_position + Vector3(cos(a), 0, sin(a)) * _r * sqrt(randf())
			match _kind:
				"fire": _leave = 0.06; _fx.throw("ember", at + Vector3.UP * 0.3, 1, Vector3.UP * 1.6, 0.4, 0.02, 1.1); if randf() < 0.3: _fx.throw("ash", at + Vector3.UP * 0.9, 1, Vector3.UP * 0.7, 0.2, 0.5, 1.3)
				"smoke": _leave = 0.04; _fx.throw("smoke" if randf() < 0.75 else "ash", at + Vector3.UP * randf_range(0.1, 1.2), 1, Vector3.UP * 0.25, 0.3, 1.25, 1.9)
				"circle": _leave = 0.09; _fx.throw("life", at + Vector3.UP * 0.1, 1, Vector3.UP * 0.9, 0.05, 0.03, 1.5)
				"light": _leave = 0.12; _fx.throw("life", global_position + Vector3.UP * 1.35, 1, Vector3.ZERO, 0.6, 0.02, 0.8)
				"frost": _leave = 0.10; _fx.throw("cold", at + Vector3.UP * 0.5, 1, Vector3.ZERO, 0.4, 0.015, 0.9)
				"volley": _leave = 0.06; _fx.throw("dust", at + Vector3.UP * 0.05, 1, Vector3.UP * 0.4, 0.3, 0.2, 0.45); _fx.throw("spark", at + Vector3.UP * 0.08, 2, Vector3.UP * 1.2, 0.8, 0.01, 0.25)
				"warn", "cone", "line":
					_leave = 0.10 - 0.06 * _k; var o := Vector3(randf_range(-0.7, 0.7), 0.1, -randf() * _r) if _kind == "line" else Vector3(sin(a) * 0.8, 0.1, -absf(cos(a))) * _r * sqrt(randf()) if _kind == "cone" else to_local(at) + Vector3.UP * 0.1
					_fx.throw("ember", global_transform * o, 1, Vector3.UP * (0.8 + 1.6 * _k), 0.2, 0.014, 0.8)
				"ring": _leave = 0.02; var q := global_position + Vector3(cos(a), 0, sin(a)) * _r * _k; _fx.throw("stone", q, 1, Vector3.UP * 2.6, 0.9, 0.05, 0.8); if randf() < 0.4: _fx.throw("dust", q + Vector3.UP * 0.1, 1, Vector3.UP * 0.5, 0.3, 0.45, 0.8)
				_: _leave = 9.0
func _jaws(shut: float) -> void: _parts[1].rotation.x = -shut; _parts[2].rotation.x = shut
