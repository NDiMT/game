extends Node3D
## The bones of somebody who has just died, falling: made by hero.gd, frees itself.
const Mats := preload("res://art/mats.gd")
const Rig := preload("res://art/rig.gd")
var _rig: RefCounted
var _mat: ShaderMaterial
var _t := 0.0
func take(hero: Node3D, cls: String, seat: int) -> void:
	_mat = Mats.flesh(Mats.WHO.player + seat); _rig = Rig.new("hero_" + cls, _mat); var m := MeshInstance3D.new(); m.mesh = _rig.mesh; m.material_override = _mat; m.custom_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 5, 8)); add_child(m)
	_rig._rr = hero._rig._rr.duplicate(); _rig._r = hero._rig._r.duplicate(); _rig._s = hero._rig._s.duplicate(); _rig._ss = hero._rig._ss.duplicate(); for b in ["head", "jaw"]: _rig._s[_rig.names[b]] = Vector3.ONE * 0.001
	_rig.pose(0.0, 0.0); _rig.part_with(Vector3(0, 0.3, -0.2), 1.5)
func _process(dt: float) -> void:
	_t += dt; _rig.fall(minf(dt, 0.04), 0.1); _mat.set_shader_parameter("die", clampf((_t - 1.6) / 1.0, 0.0, 1.0))
	if _t > 2.6: queue_free()
