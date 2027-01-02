extends Node3D
## The bones and the armour of somebody who has just died, falling where he stood. Made by dark/heroes/hero.gd, frees itself. The skull is not among them: it goes its own way.
const Rig := preload("res://dark/hands/rig.gd")
const Look := preload("res://dark/heroes/looks.gd")
const LAST := 3.0
var mat: ShaderMaterial
var _rig: RefCounted
var _t := 0.0
func take(hero: Node3D, cls: String, _seat: int) -> void:
	mat = Look.material(cls); _rig = Rig.new("heroes/" + cls, mat); var m := MeshInstance3D.new(); m.mesh = _rig.mesh; m.material_override = mat; m.mesh = hero._mesh.mesh; if not hero.worn.is_empty(): load("res://dark/heroes/armour.gd").dress(mat, hero.worn, Look.DYE[cls][0])
	m.custom_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 5, 8)); add_child(m)
	_rig.take(hero.rig); var gone := Vector3.ONE * 0.001; for b: String in ["head", "jaw", "plume", "plume2"]: if _rig.has(b): var i: int = _rig.names[b]; _rig._all[i] = _rig._all[i].scaled_local(gone); _rig._ss[i] = gone
	_rig.part_with(Vector3(0, 0.1, -0.25), 0.95, ["jaw", "plume", "plume2", "cape2", "cape3", "skf", "skf2", "robb2", "hang2", "footr", "footl"])
func _process(dt: float) -> void: step(minf(dt, 0.04))
func step(dt: float) -> void:
	_t += dt; _rig.fall(dt, 0.09); mat.set_shader_parameter("die", clampf((_t - 1.9) / 1.0, 0.0, 1.0))
	if _t > LAST: queue_free()
