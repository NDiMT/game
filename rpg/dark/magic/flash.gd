extends Node3D
## One flash with a shape of its own; what flies off it is thrown by spells.gd.
const Shape := preload("res://dark/magic/shape.gd")
const LIFE := {"nova": 0.55, "slam": 0.9, "heal": 0.8, "burst": 0.75, "spark": 0.16}
var _kind := ""
var _t := 0.0
var _life := 0.03
var _mark: MeshInstance3D
var _rise: MeshInstance3D
var _ball: MultiMeshInstance3D
var _size := 1.0
func go(kind: String, from: Vector3, to: Vector3, size: float) -> void:
	_kind = kind; position = from; _life = LIFE.get(kind, 0.03); _size = size
	match kind:
		"nova", "slam", "heal":
			_mark = Shape.mark(kind, size + 0.2); add_child(_mark); _rise = Shape.rise({"nova": 4, "slam": 3, "heal": 1}[kind], Shape.outline("ring", 1.0), {"nova": 0.55, "slam": 0.7, "heal": 1.6}[kind]); _rise.material_override.set_shader_parameter("along", size); add_child(_rise)
		"burst":
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = QuadMesh.new(); mm.instance_count = 7; _ball = MultiMeshInstance3D.new(); _ball.multimesh = mm; _ball.material_override = Shape.Look.shader("magic/blast"); _ball.material_override.render_priority = 9; _ball.custom_aabb = AABB(Vector3.ONE * -size * 2.0, Vector3.ONE * size * 4.0); add_child(_ball)
			for i in 7:
				var a := i * 2.4 + randf(); var s := size * (0.62 if i == 0 else randf_range(0.26, 0.44)); var p := Vector3.ZERO if i == 0 else Vector3(cos(a), randf_range(-0.2, 0.75), sin(a)) * size * 0.48
				mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), p + Vector3.UP * 0.15)); mm.set_instance_custom_data(i, Color(randf(), 0.0 if i == 0 else 0.05 * i, 0, 0))
		"spark": _bolt(to - from, size)
	step(0.0)
func _bolt(d: Vector3, size: float) -> void:                      # one crooked band and two that lose their way
	var im := ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var cam := get_viewport().get_camera_3d() if is_inside_tree() else null; var eye := cam.global_position - global_position if cam else Vector3.UP * 9.0
	for b in 3:
		var n := maxi(6, int(d.length() * 5.5)); var a := Vector3.ZERO; var stop := n if b == 0 else maxi(2, n / 2); var off := Vector3.ZERO
		for i in stop:
			if b > 0: off += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.2
			var e := d * (float(i + 1) / n) + (Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.10 if i < n - 1 or b > 0 else Vector3.ZERO) + off; var w := (e - a).cross(eye - a).normalized() * (0.075 if b == 0 else 0.035) * (0.7 + 0.3 * size)
			for v: Array in [[a - w, 0], [a + w, 1], [e + w, 1], [a - w, 0], [e + w, 1], [e - w, 0]]: im.surface_set_uv(Vector2(0, v[1])); im.surface_add_vertex(v[0])
			a = e
	im.surface_end(); _rise = MeshInstance3D.new(); _rise.mesh = im; _rise.material_override = Shape.Look.shader("magic/bolt"); _rise.material_override.render_priority = 8; _rise.custom_aabb = AABB(Vector3.ZERO, d).abs().grow(1.0); add_child(_rise)
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_t += dt; var k := clampf(_t / _life, 0.0, 1.0); var u := 1.0 - pow(1.0 - k, 2.2)
	if _mark: _mark.material_override.set_shader_parameter("k", u if _kind == "nova" else k)
	match _kind:
		"nova": var r := maxf(0.05, _size * u); _rise.scale = Vector3(r, 1.0 - k, r); _rise.material_override.set_shader_parameter("a", 1.0 - k)
		"slam": var r := maxf(0.05, _size * minf(1.0, u * 1.25)); _rise.scale = Vector3(r, 1.0 - k * 0.6, r); _rise.material_override.set_shader_parameter("heat", 1.15 - 0.95 * k); _rise.material_override.set_shader_parameter("a", 1.0 - smoothstep(0.25, 0.7, k))
		"heal": _rise.scale = Vector3(0.75, 1.0, 0.75); _rise.material_override.set_shader_parameter("a", sin(PI * minf(1.0, k * 1.1)) * 0.55)
		"burst": _ball.material_override.set_shader_parameter("k", k)
		"spark": _rise.visible = int(_t * 45.0) % 3 != 1; _rise.material_override.set_shader_parameter("a", 1.0 - k * 0.6)
	if _t >= _life: queue_free()
