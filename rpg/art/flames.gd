extends MultiMeshInstance3D
## Little fires that stay where they are, all in one draw. add() them, then done().
const Mats := preload("res://art/mats.gd")
var _list := []
func add(p: Vector3, size: float, strength := 1.0) -> void: _list.append([p, size, strength])
func done() -> void:
	var q := QuadMesh.new(); q.size = Vector2(2, 2)
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_custom_data = true; multimesh.mesh = q
	multimesh.instance_count = _list.size(); material_override = Mats.plain("flame")
	var box := AABB()
	for i in _list.size():
		multimesh.set_instance_transform(i, Transform3D(Basis(), _list[i][0])); multimesh.set_instance_custom_data(i, Color(_list[i][1], fmod(i * 0.37, 1.0) * 9.0, _list[i][2], 0))
		box = AABB(_list[i][0], Vector3.ZERO) if i == 0 else box.expand(_list[i][0])
	custom_aabb = box.grow(1.0)
