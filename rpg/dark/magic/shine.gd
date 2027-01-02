extends MeshInstance3D
## The cone of light of the lantern, one's own and a friend's:   aim(from, dir, far, half its angle, colour, seconds) as often as one likes; when nobody aims it any more it goes out and frees itself.
const Look := preload("res://dark/look.gd")
var _hold := 0.0
var _a := 0.0
var _m: ShaderMaterial
func _init() -> void:
	var q := ArrayMesh.new(); var a := []; a.resize(Mesh.ARRAY_MAX); var v := PackedVector3Array(); var u := PackedVector2Array(); var n := 6
	for i in n:                                                     # in slices, so that the picture on it stays straight
		var y := float(i) / n; var z := float(i + 1) / n
		for p: Vector2 in [Vector2(0, y), Vector2(1, y), Vector2(1, z), Vector2(0, y), Vector2(1, z), Vector2(0, z)]: v.append(Vector3(p.x, p.y, 0)); u.append(p)
	a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); mesh = q
	_m = Look.shader("magic/shine"); _m.render_priority = 7; material_override = _m; custom_aabb = AABB(Vector3.ONE * -9.0, Vector3.ONE * 18.0)
func aim(from: Vector3, dir: Vector3, far: float, half: float, hue: Color, hold := 0.2) -> void:
	_hold = hold; global_transform = Transform3D(Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT), from)
	_m.set_shader_parameter("far", far); _m.set_shader_parameter("wide", far * tan(deg_to_rad(half))); _m.set_shader_parameter("tint", Vector3(hue.r, hue.g, hue.b))
func follow(from: Vector3, dir: Vector3) -> void: global_transform = Transform3D(Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT), from)
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_hold -= dt; _a = move_toward(_a, 1.0 if _hold > 0.0 else 0.0, dt * 6.0); _m.set_shader_parameter("a", _a)
	if _hold <= 0.0 and _a <= 0.0: queue_free()
