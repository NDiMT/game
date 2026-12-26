extends Node3D
## One place that does something for a while; see spells.gd zone().
const Mats := preload("res://art/mats.gd")
const Files := preload("res://core/files.gd")
const Spell := preload("res://art/spell.gd")
const FLOOR := {"warn": 0, "ring": 1, "circle": 2, "fire": 3, "smoke": 8, "frost": 4, "snare": 5, "trap": 5, "volley": 6, "light": 2, "decoy": 9, "cone": 10, "line": 11}
var _kind := ""
var _r := 1.0
var _k := 0.0
var _t := 0.0
var _m: ShaderMaterial
var _parts: Array[Node3D] = []
var _many: MultiMeshInstance3D
var _fx: Node
var _leave := 0.0
var _out := -1.0
var _lamp := 0
var _light: Node
const LIGHT := {"circle": 1.3, "fire": 2.2, "light": 2.4, "frost": 0.7}

func lie(kind: String, r: float) -> void:
	_kind = kind; _r = r; var n := MeshInstance3D.new(); var q := PlaneMesh.new(); var big := maxf(r, 0.5) if kind != "trap" and kind != "snare" else maxf(r, 0.7); q.size = Vector2(big, big) * 2.0; n.mesh = q; _m = Mats.shader("spellfloor"); _m.set_shader_parameter("kind", FLOOR.get(kind, 2)); _m.set_shader_parameter("r", big); n.material_override = _m; n.position.y = 0.035; add_child(n)
	match kind:
		"frost": var i := Spell.body("shots/ice"); i.scale = Vector3(r, 1.25, r); add_child(i); _parts.append(i)
		"trap", "snare":
			var c := Node3D.new(); add_child(c); _parts.append(c); for s in [1.0, -1.0]: var j := Spell.body("shots/jaw", 240); j.scale = Vector3(1.25, 1.25, 1.25 * s); c.add_child(j)
			c.add_child(Spell.body("shots/plate", 240))
		"decoy": var c := Spell.body("shots/card"); c.scale = Vector3.ONE * 0.95; add_child(c); _parts.append(c)
		"volley": _rain(26, "shots/arrow")
		"fire": _flames(clampi(int(r * r * 5.0), 8, 26), 0.24)
		"circle": _shaft(r, 1.5); _flames(6, 0.09, 0.94)
		"light": _shaft(0.5, 4.0); var g := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.16; s.height = 0.32; s.radial_segments = 12; s.rings = 8; g.mesh = s; g.material_override = Mats.shader("glow"); g.position.y = 1.25; add_child(g); _parts.append(g)
func _shaft(r: float, h: float) -> void:                          # light that stands on the floor
	var m := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = r * 0.97; c.bottom_radius = r * 0.97; c.height = h; c.radial_segments = 28; c.rings = 1; c.cap_top = false; c.cap_bottom = false; m.mesh = c; m.position.y = h * 0.5; m.material_override = Mats.shader("shaft"); add_child(m); _parts.append(m)
func _flames(n: int, size: float, at := -1.0) -> void:
	var q := QuadMesh.new(); q.size = Vector2(2, 2); _many = MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = n; _many.multimesh = mm; _many.material_override = Mats.plain("flame"); _many.custom_aabb = AABB(Vector3(-_r - 1, -0.5, -_r - 1), Vector3(_r * 2 + 2, 3, _r * 2 + 2)); add_child(_many)
	for i in n:
		var a := i * 2.39996 if at < 0.0 else i * TAU / n; var l := _r * (0.92 * sqrt((i + 0.5) / n) if at < 0.0 else at); var s := size * (0.65 + 0.7 * fmod(i * 0.618, 1.0)) if at < 0.0 else size
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(cos(a) * l, s * 1.1, sin(a) * l))); mm.set_instance_custom_data(i, Color(s, i * 1.7, 1.0, 0))
func _rain(n: int, mesh: String) -> void:
	_many = MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Files.mesh(mesh); mm.instance_count = n; _many.multimesh = mm; _many.material_override = Mats.world(240); _many.custom_aabb = AABB(Vector3(-_r - 1, -0.5, -_r - 1), Vector3(_r * 2 + 2, 8, _r * 2 + 2)); add_child(_many)
func _enter_tree() -> void:
	_fx = get_tree().get_first_node_in_group("fx"); var up: Node = get_parent()
	if LIGHT.has(_kind) and up and "play" in up and up.play and up.play.get("view"): _light = up.play.view.light; _lamp = _light.add(global_position + Vector3.UP * 0.7, LIGHT[_kind], 0.0)
func _exit_tree() -> void: if _lamp and is_instance_valid(_light): _light.remove(_lamp); _lamp = 0
func age(k: float) -> void: _k = k
func reach(r: float) -> void: _k = r / _r; _m.set_shader_parameter("k", _k)
func gone() -> void:
	if _out >= 0.0: return
	_out = 0.0
	if _fx and is_instance_valid(_fx):
		if _kind == "frost": _fx.throw("ice", global_position + Vector3.UP * 0.25, 10, Vector3.UP * 1.5, 2.5, 0.06, 0.7)
		if _kind == "decoy": _fx.throw("chip", global_position + Vector3.UP * 0.9, 12, Vector3.UP * 2.0, 3.0, 0.07, 0.8)

func _process(dt: float) -> void:
	_t += dt
	if _out >= 0.0: _out += dt; if _out > 0.25: queue_free(); return
	var there := smoothstep(0.0, 0.18, _t) * (1.0 - clampf(_out * 5.0, 0.0, 1.0) if _out >= 0.0 else 1.0); var pop := there * (1.0 + 0.35 * sin(PI * clampf(_t / 0.25, 0.0, 1.0)))
	if _kind != "ring": _m.set_shader_parameter("k", _k)
	_m.set_shader_parameter("a", there)
	if _lamp and is_instance_valid(_light): _light.move(_lamp, global_position + Vector3.UP * 0.7)
	match _kind:
		"frost": _parts[0].scale.y = 1.25 * pop; _parts[0].rotation.y = 0.0
		"trap": _jaws(0.0)
		"snare": _jaws(1.28 * smoothstep(0.0, 0.09, _t) - 0.12 * absf(sin(_t * 17.0)) * maxf(0.0, 1.0 - _t))
		"decoy": _parts[0].rotation = Vector3(-1.4 * (1.0 - smoothstep(0.0, 0.16, _t)), 0, 0.05 * sin(_t * 9.0) * maxf(0.0, 1.0 - _t))
		"light": _parts[1].position.y = 1.25 + 0.06 * sin(_t * 2.0); _parts[1].scale = Vector3.ONE * pop * (1.0 + 0.12 * sin(_t * 17.0)); _parts[0].material_override.set_shader_parameter("a", there)
		"circle": _parts[0].material_override.set_shader_parameter("a", there)
		"volley":
			var n := _many.multimesh.instance_count
			for i in n: var u := fposmod(_t * 1.9 + i * 0.618, 1.0); var c := floorf(_t * 1.9 + i * 0.618); var a := (i + c * 7.0) * 2.4; var l := _r * 0.95 * sqrt(fposmod(i * 0.377 + c * 0.531, 1.0)); var y := maxf(0.36, (1.0 - u * 2.2) * 7.0); _many.multimesh.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(-1.45, a, 0)).scaled(Vector3.ONE * (1.0 if u < 0.85 else 0.001)), Vector3(cos(a) * l, y, sin(a) * l)))
	if _many and _kind in ["fire", "circle"]: _many.scale = Vector3(1, maxf(0.01, pop), 1); _many.visible = there > 0.3
	if _fx and is_instance_valid(_fx) and _out < 0.0:
		_leave -= dt
		if _leave <= 0.0:
			var a := randf() * TAU; var at := global_position + Vector3(cos(a), 0, sin(a)) * _r * sqrt(randf())
			match _kind:
				"fire": _leave = 0.09; _fx.throw("ember", at + Vector3.UP * 0.2, 1, Vector3.UP * 1.3, 0.3, 0.05, 0.8)
				"smoke": _leave = 0.06; _fx.throw("dust", at + Vector3.UP * 0.2, 1, Vector3.UP * 0.5, 0.3, 0.42, 1.4); if randf() < 0.3: _fx.throw("life", at + Vector3.UP * 0.4, 1, Vector3.UP * 0.8, 0.1, 0.05, 1.0)
				"circle": _leave = 0.14; _fx.throw("life", at + Vector3.UP * 0.1, 1, Vector3.UP * 0.9, 0.05, 0.05, 1.3)
				"frost": _leave = 0.12; _fx.throw("ice", at + Vector3.UP * 0.7, 1, Vector3.ZERO, 0.4, 0.03, 0.6)
				"volley": _leave = 0.07; _fx.throw("dust", at + Vector3.UP * 0.05, 1, Vector3.UP * 0.4, 0.3, 0.12, 0.35)
				_: _leave = 9.0
func _jaws(shut: float) -> void: var c := _parts[0]; c.get_child(0).rotation.x = -shut; c.get_child(1).rotation.x = shut
