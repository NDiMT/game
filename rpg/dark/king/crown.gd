extends "res://dark/king/base.gd"
## The crown of the King Below: candle iron and antlers of rust. Sits on his head until he dies; then drop(): it falls, strikes the floor, turns on its rim, faster and lower, rings, and lies there. It stays when he is gone.
const RIM := 0.36                                                # the radius it turns on
var wick := 1.0
var _way := Vector3.ZERO
var _spin := Vector3.ZERO
var _mode := 0                                                  # 0 on his head, 1 falls, 2 turns on its rim, 3 lies
var _t := 0.0
var _turn := 0.0
var _tilt := 0.0
var _floor := 0.0
var stays := 60.0                                              # seconds it lies there before it goes
func _build(_id: int) -> void:
	model("crown", AABB(Vector3(-1.3, -0.6, -0.8), Vector3(2.6, 1.8, 1.6))); tall = 0.9; mat.set_shader_parameter("maw", 0.0); mat.set_shader_parameter("candle", Vector3(0, 0.36, 0)); mat.set_shader_parameter("rim", 1.0)
	tints({2: Vector3(0.85, 0.85, 0.9), 3: Vector3(1.15, 0.92, 0.8), 4: Vector3(1.25, 1.15, 1.0), 11: Vector3(1.0, 0.94, 0.84)})
func light(v: float) -> void: wick = v; mat.set_shader_parameter("wick", v)
func drop(speed: Vector3, floor_ := 0.0) -> void: _mode = 1; _t = 0.0; _way = speed; _spin = Vector3(2.6, 0.7, -1.9); _floor = floor_
func step(dt: float) -> void:
	clock += dt; var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam: var far := cam.global_position.distance_to(global_position) > AWAY; _far.visible = far; _near.visible = not far
	if _mode == 0:
		if clock < 9.0 or fmod(clock, 1.0) < dt: rig.rest(); rig.pose(dt, 0.0)
		return
	_t += dt; var t := global_transform; var s := scale.x
	match _mode:
		1:
			_way.y -= 9.8 * dt; t.origin += _way * dt; t.basis = Basis.from_euler(_spin * dt) * t.basis
			if t.origin.y < _floor + 0.20 * s and _way.y < 0.0:
				heard.emit("crown", t.origin); light(maxf(0.0, wick - 0.5))
				if _way.y < -1.6: _way = Vector3(_way.x * 0.55, -_way.y * 0.34, _way.z * 0.55); _spin = Vector3(-1.4, 2.4, 1.2); t.origin.y = _floor + 0.20 * s
				else: _mode = 2; _t = 0.0; _tilt = 0.75; var x := t.basis.y; _turn = atan2(x.x, x.z)
			global_transform = t
		2:                                                         # a coin that does not want to lie down
			var T := 2.6; var u := minf(1.0, _t / T); _tilt = 0.62 * pow(1.0 - u, 0.62); _turn += dt * minf(34.0, 4.6 / sqrt(maxf(_tilt, 0.015))); light(maxf(0.0, wick - dt * 0.9))
			var lean := Vector3(sin(_turn), 0, cos(_turn)); var goal := Basis(Vector3.UP.cross(lean).normalized(), _tilt) * Basis(Vector3.UP, 0.5 + _t * 0.5); var f := minf(1.0, _t * 7.0)
			t.basis = Basis(t.basis.orthonormalized().get_rotation_quaternion().slerp(goal.get_rotation_quaternion(), f)).scaled(Vector3.ONE * s); t.origin.y = lerpf(t.origin.y, _floor + (0.055 + RIM * sin(_tilt)) * s, f); t.origin += _way * Vector3(1, 0, 1) * dt * (1.0 - u) * 0.5; global_transform = t
			if fmod(_t, 0.16) < dt: heard.emit("ring", t.origin)
			if u >= 1.0: _mode = 3; _t = 0.0; light(0.0)
		3:
			if _t > stays: var k := (_t - stays) / 1.5; mat.set_shader_parameter("die", k); if k >= 1.0: queue_free()
	rig.rest(); rig.pose(dt, 0.0)
