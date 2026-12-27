extends RefCounted
## Parts the encounters share: a baked piece (dark/events/mesh), a chain that hangs between two places.
const Look := preload("res://dark/look.gd")
const Mesh_ := preload("res://dark/arms/mesh.gd")
static func body(id: String, density := 64.0, moss := 0.25) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = Mesh_.mesh("events/" + id); m.material_override = Look.shader("things/thing"); m.material_override.set_shader_parameter("dark_density", density); m.material_override.set_shader_parameter("moss", moss); return m
## A chain of n links; hang(node, a, b, slack) lays it from a to b (in the space of its parent), slack = how far it hangs through, never under the floor
static func chain(n: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Mesh_.mesh("events/link"); mm.instance_count = n
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.material_override = Look.shader("things/thing"); m.material_override.set_shader_parameter("moss", 0.0); m.custom_aabb = AABB(Vector3(-2, -0.2, -2), Vector3(4, 3, 4)); return m
static func hang(m: MultiMeshInstance3D, a: Vector3, b: Vector3, slack: float, floor_ := 0.02) -> void:
	var n: int = m.multimesh.instance_count; var was := a
	for i in n:
		var u := (i + 1.0) / n; var p := a.lerp(b, u) - Vector3.UP * 4.0 * u * (1.0 - u) * slack; p.y = maxf(p.y, floor_)
		var y := (p - was).normalized() if p.distance_to(was) > 0.001 else Vector3.UP; var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
		var g := Basis(x, y, x.cross(y)); m.multimesh.set_instance_transform(i, Transform3D(g * Basis(Vector3.UP, PI * 0.5 * (i % 2)) * Basis.from_scale(Vector3(1.5, clampf(p.distance_to(was) / 0.115, 0.7, 1.7), 1.5)), (p + was) * 0.5)); was = p
