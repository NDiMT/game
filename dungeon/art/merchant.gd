extends Node3D
## The merchant behind his table (art/prop.gd puts him there). Looks along +z. act("lift", 0..1): somebody is near; act("used", 1): a bargain.
const Mats := preload("res://art/mats.gd")
const Rig := preload("res://art/rig.gd")
var _rig: RefCounted
var _t := 0.0
var _near := 0.0
var _want := 0.0
var _joy := 0.0
func _init() -> void:
	var mat := Mats.flesh(Mats.WHO.thing + 39); mat.set_shader_parameter("thin", 0.5); _rig = Rig.new("merchant", mat)
	var m := MeshInstance3D.new(); m.mesh = _rig.mesh; m.material_override = mat; m.custom_aabb = AABB(Vector3(-1.2, -0.2, -1.2), Vector3(2.4, 3.2, 2.4)); add_child(m)
func act(name_: String, k: float) -> void:
	if name_ == "lift": _want = k
	elif name_ == "used" and k > 0.0: _joy = 1.0
func _process(dt: float) -> void:
	_t += dt; _near = move_toward(_near, _want, dt * 2.0); _joy = maxf(0.0, _joy - dt * 0.8); var r := _rig; r.rest(); var t := _t; var n := smoothstep(0.0, 1.0, _near); var peck := maxf(0.0, sin(t * 0.8)) * maxf(0.0, sin(t * 7.0)) * (1.0 - n)
	r.turn("body", Vector3(0.10 + 0.16 * n + 0.02 * sin(t * 1.6), 0.10 * sin(t * 0.6) * (1.0 - n), 0.03 * sin(t * 0.9)))
	r.turn("head", Vector3(0.12 * (1.0 - n) - 0.22 * n + 0.3 * peck, 0.35 * sin(t * 0.6) * (1.0 - n) + 0.12 * sin(t * 1.1), 0.22 * n * sin(t * 1.3) + 0.05 * sin(t * 0.7)))       # birds look with one eye, then with the other
	r.turn("jaw", Vector3(0.05 + 0.35 * n * maxf(0.0, sin(t * 9.0)) * maxf(0.0, sin(t * 1.7)) + 0.5 * _joy, 0, 0)); r.turn("pack", Vector3(0.03 * sin(t * 1.6 - 0.6), 0, 0.05 * sin(t * 0.9 - 0.5))); r.turn("lamp", Vector3(0.12 * sin(t * 1.9), 0, 0.2 * sin(t * 1.4)))
	var rub := sin(t * (3.0 + 5.0 * _joy)); var up := -0.75 - 1.4 * sin(PI * minf(1.0, _joy))
	r.turn("armr1", Vector3(0.12, 0, 0.55)); r.turn("armr2", Vector3(-0.55 + 0.10 * rub, 0.35, 0.35)); r.turn("arml1", Vector3(0.12 + (up + 0.75), 0, -0.55)); r.turn("arml2", Vector3(-0.55 - 0.10 * rub, -0.35, -0.35)); r.pose(dt, 12.0)
