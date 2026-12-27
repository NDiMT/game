extends Node3D
## The one who trades, behind his table (dark/things/prop.gd puts him there): a hood, four hands, a coin for a face. Looks along +z. act("lift", 0..1): somebody is near; act("used", 1): a bargain.
## The lower hands lie on the table and count; the upper ones weigh a flame against a skull. When somebody comes he stops weighing and bends down to look; after a bargain the flame goes up.
const Look := preload("res://dark/look.gd")
const Rig := preload("res://dark/arms/rig.gd")
const Prop := preload("res://dark/things/prop.gd")
var _rig: RefCounted
var _t := 0.0
var _near := 0.0
var _want := 0.0
var _joy := 0.0
var _flame: Node3D
func _init() -> void:
	var mat := Look.shader("arms/body"); mat.set_shader_parameter("dark_density", 72.0); mat.set_shader_parameter("dye", Color(0.11, 0.09, 0.30)); mat.set_shader_parameter("rim", 1.7); _rig = Rig.new("things/merchant", mat)
	var m := MeshInstance3D.new(); m.mesh = _rig.mesh; m.material_override = mat; m.custom_aabb = AABB(Vector3(-1.2, -0.2, -1.2), Vector3(2.4, 3.4, 2.4)); add_child(m)
	_flame = Node3D.new(); add_child(_flame); _flame.add_child(Prop.flames([[Vector3.ZERO, 0.085, 0.17, 8.0, 2.0]])); _rig.hang("panl", _flame, Vector3(0, -0.24, 0)); step(0.0)
func act(name_: String, k: float) -> void:
	if name_ == "lift": _want = k
	elif name_ == "used" and k > 0.0: _joy = 1.0
func capsules() -> Array: var g := global_transform; return [[g * Vector3(0, 0.4, 0), g * Vector3(0, 1.6, 0), 0.22], [g * Vector3(0, 1.9, 0.1), g * Vector3(0, 2.1, 0.08), 0.18], [g * Vector3(-0.4, 1.0, -0.25), g * Vector3(-0.42, 2.5, -0.25), 0.05], [g * Vector3(0.4, 1.0, -0.25), g * Vector3(0.42, 2.5, -0.25), 0.05]]
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_t += dt; _near = move_toward(_near, _want, dt * 1.2); _joy = maxf(0.0, _joy - dt * 0.6); var r := _rig; var t := _t; var n := smoothstep(0.0, 1.0, _near); r.rest(); var b := sin(t * 0.9)
	r.turn("body", Vector3(0.05 + 0.13 * n + 0.012 * b, 0.05 * sin(t * 0.31) * (1.0 - n), 0.02 * sin(t * 0.43)))
	r.turn("head", Vector3(0.12 - 0.34 * n, 0.32 * sin(t * 0.27) * (1.0 - n), 0.10 * sin(t * 0.37) + 0.22 * n * sin(t * 0.6)))      # the coin catches the candle as it turns
	r.turn("rack", Vector3(0.02 * b, 0, 0.012 * sin(t * 0.7)))
	r.turn("uar", Vector3(-0.10 - 0.02 * b - 0.35 * _joy, 0, 0)); r.turn("far", Vector3(0.05 * b, 0, 0)); r.turn("beam", Vector3(0, 0, 0.16 * sin(t * 0.8) * (1.0 - 0.7 * n) + 0.35 * _joy)); var lean := 0.16 * sin(t * 0.8) * (1.0 - 0.7 * n) + 0.35 * _joy
	for p: String in ["panr", "panl"]: r.turn(p, Vector3(0.05 * sin(t * 1.7 + (0.0 if p == "panr" else 1.3)), 0, -lean))
	r.turn("ual", Vector3(0.02 * b - 0.25 * n, 0, 0)); r.turn("fal", Vector3(-0.15 * n + 0.08 * sin(t * 1.1) * (1.0 - n), 0.25 * n, 0.10 * sin(t * 0.5)))
	var c := maxf(0.0, sin(t * 2.2)); r.turn("fbr", Vector3(-0.05 * c, 0.10 * sin(t * 1.1), 0)); r.turn("fbl", Vector3(0.0, -0.08 * sin(t * 1.1 + 0.8), 0)); r.pose(dt, 6.0)
	_flame.scale = Vector3.ONE * (1.0 + 0.15 * sin(t * 5.0) + 1.6 * _joy)
