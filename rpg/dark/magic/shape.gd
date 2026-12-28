extends RefCounted
## Parts that shots, zones and flashes share: a mark on the floor (floor.gdshader), light that stands along a line (rise.gdshader).
const Look := preload("res://dark/look.gd")
const FLOOR := {"warn": 0, "ring": 1, "circle": 2, "fire": 3, "frost": 4, "trap": 5, "snare": 5, "volley": 6, "smoke": 7, "light": 8, "cone": 10, "line": 11, "nova": 12, "slam": 13, "heal": 14}
static var _box := {}
static func mark(kind: String, r: float) -> MeshInstance3D:
	var big := Vector3(r * 2.0 + 0.1, 1.3, r * 2.0 + 0.1); var mid := Vector2.ZERO
	if kind == "line": big = Vector3(1.75, 1.3, r + 0.15); mid = Vector2(0, -r * 0.5)
	if kind == "cone": big = Vector3(r * 1.72, 1.3, r + 0.15); mid = Vector2(0, -r * 0.5)
	if kind == "ring": big += Vector3(0.6, 0, 0.6)
	var b := BoxMesh.new(); b.size = big; var m := Look.shader("magic/floor"); m.render_priority = 3; m.set_shader_parameter("kind", FLOOR[kind]); m.set_shader_parameter("r", r); m.set_shader_parameter("mid", mid); m.set_shader_parameter("seed", randf() * 40.0)
	var n := MeshInstance3D.new(); n.mesh = b; n.material_override = m; n.position = Vector3(mid.x, 0, mid.y); return n
static func outline(kind: String, r: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	if kind == "line": return PackedVector2Array([Vector2(-0.8, 0), Vector2(-0.8, -r), Vector2(0.8, -r), Vector2(0.8, 0), Vector2(-0.8, 0)])
	if kind == "cone":
		o.append(Vector2.ZERO)
		for i in 15: var a := -1.0 + 2.0 * i / 14.0; o.append(Vector2(sin(a), -cos(a)) * r)
		o.append(Vector2.ZERO); return o
	for i in 37: o.append(Vector2.from_angle(i * TAU / 36.0) * r)
	return o
static func rise(kind: int, o: PackedVector2Array, high: float) -> MeshInstance3D:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var l := 0.0
	for i in o.size() - 1:
		var a := o[i]; var b := o[i + 1]; var d := a.distance_to(b)
		for q: Array in [[a, 0, l], [b, 0, l + d], [b, 1, l + d], [a, 0, l], [b, 1, l + d], [a, 1, l]]: v.append(Vector3(q[0].x, q[1], q[0].y)); u.append(Vector2(q[2], q[1]))
		l += d
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var s := Look.shader("magic/rise"); s.render_priority = 6; s.set_shader_parameter("kind", kind); s.set_shader_parameter("high", high); s.set_shader_parameter("seed", randf() * 9.0); var n := MeshInstance3D.new(); n.mesh = m; n.material_override = s; n.extra_cull_margin = 3.0; return n
static func core(kind: int, r: float, len: float) -> MeshInstance3D:
	var q := QuadMesh.new(); var m := Look.shader("magic/core"); m.render_priority = 8; for k: Array in [["kind", kind], ["r", r], ["len", len], ["seed", randf()]]: m.set_shader_parameter(k[0], k[1])
	var n := MeshInstance3D.new(); n.mesh = q; n.material_override = m; n.custom_aabb = AABB(Vector3.ONE * -(r * 4.0 + len), Vector3.ONE * (r * 8.0 + len * 2.0)); return n
static func body(id: String, dye := Color(0.42, 0.035, 0.035)) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = preload("res://dark/arms/mesh.gd").mesh(id); m.material_override = Look.shader("things/thing"); m.material_override.set_shader_parameter("dark_density", 80.0); m.material_override.set_shader_parameter("dye", dye); m.material_override.set_shader_parameter("moss", 0.0); return m
