extends "res://dark/beasts/giant.gd"
## THE LANTERN SAINT (kind "watcher"). An empty habit under an iron cage; in the cage a burning eye. Glides just over the floor, the hem dragging.
## how: "" the eye: it bows over its hands and the light goes small, then it rears up, the bound hands far above the cage, and the light is white; the blow is a nod.
##      "sweep": the doors of the cage spring open, it coils itself up to its right, a thread of light shows where the blade begins; then it turns through, from beam_from to beam_to (degrees, + is its left).
## state "open": the doors hang, the eye has slid out in front of them, dim and red: there it can be hurt.
## For the game: lamp_at() lamp_color lamp_power lamp_reach (giant.gd), anchors.eye, beam_yaw = where the blade points now (degrees from ahead), beam = 0 none .. 1 full.
const WARM := Color(1.0, 0.47, 0.13)
const PALE := Color(1.0, 0.62, 0.27)
const COLD := Color(0.55, 0.80, 1.0)
const SORE := Color(1.0, 0.20, 0.10)
const PALM := Vector3(0, 1.40, 0.345)
var beam_from := -26.0
var beam_to := 26.0
var beam_yaw := 0.0
var beam := 0.0
var _socket: Node3D
var _ball: MeshInstance3D
var _em: ShaderMaterial
var _fm: ShaderMaterial
var _bm: ShaderMaterial
var _blade: MeshInstance3D
var _gaze := Vector2.ZERO                                      # where the eye looks: down, left (radians)
var _goal := Vector2.ZERO
var _next := 0.0
var _slip := 0.0                                               # how far the eye has slid out of the cage
var _heat := 0.0                                               # 0 warm .. 1 cold
var _slit := 0.3
var _doors := 0.0
var _sore := 0.0
var _flame := 1.0
var _out := false
var _cage := Transform3D()
var _cv := Vector3.ZERO
var _cw := Vector3.ZERO

func _build(_id: int) -> void:
	skin(); tints({2: Vector3(0.50, 0.55, 0.66), 3: Vector3(0.52, 0.44, 0.42), 4: Vector3(1.75, 1.42, 0.80), 5: Vector3(0.09, 0.86, 1.62), 6: Vector3(1.75, 2.45, 3.6), 8: Vector3(1.75, 1.78, 1.80), 13: Vector3(2.2, 1.9, 1.5), 11: Vector3(0.42, 0.40, 0.36), 12: Vector3(0.4, 0.4, 0.4)})
	mat.set_shader_parameter("silk", 1.0); mat.set_shader_parameter("dead", 1.0); mat.set_shader_parameter("grey", 0.15); mat.set_shader_parameter("rim", 1.3)
	model("saint", AABB(Vector3(-2.4, -0.4, -2.6), Vector3(4.8, 4.4, 5.2))); tall = 2.4; last = 3.4; beat = [1.05, 0.30]
	solid = [["hips", Vector3(0, 0.25, -0.05), Vector3(0, 0.75, 0), 0.32], ["spine", Vector3(0, 0.8, 0), Vector3(0, 1.35, 0), 0.24], ["chest", Vector3(0, 1.4, 0), Vector3(0, 1.65, 0), 0.24], ["cage", Vector3(0, 1.88, 0.03), Vector3(0, 1.90, 0.03), 0.12], ["hands", Vector3(0, 1.42, 0.35), Vector3(0, 1.75, 0.38), 0.06], ["tr1", Vector3(0, 0.12, -0.5), Vector3(0, 0.05, -1.0), 0.16]]
	for q: String in ["armr1", "armr2", "arml1", "arml2"]: var n: int = rig.names[q]; solid.append([q, rig.joint[n], rig.tip[n], 0.09])
	for i in 6: var a := i * TAU / 6.0 + 0.5; solid.append(["cage", Vector3(sin(a) * 0.19, 1.95, 0.03 + cos(a) * 0.19), Vector3(sin(a) * 0.13, 2.3, 0.03 + cos(a) * 0.13), 0.014])
	hang("head", "cage", Vector3(0, 0.26, 0)); hang("hand", "hands", Vector3(0, 0.3, 0.02)); _socket = hang("eye", "cage", Vector3(0, 0.255, 0.012)); anchors["mouth"] = _socket
	_ball = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.098; s.height = 0.196; s.radial_segments = 14; s.rings = 7; _ball.mesh = s; _em = ShaderMaterial.new(); _em.shader = load("res://dark/look.gd").reads("beasts/saint_eye"); _ball.material_override = _em; _socket.add_child(_ball)
	var f := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.72, 0.72); f.mesh = q; _fm = ShaderMaterial.new(); _fm.shader = load("res://dark/look.gd").reads("beasts/saint_fire"); f.material_override = _fm; _socket.add_child(f)
	_blade = MeshInstance3D.new(); _blade.mesh = _ribbon(); _blade.custom_aabb = AABB(Vector3(-1, -1, 0), Vector3(2, 2, 12)); _bm = ShaderMaterial.new(); _bm.shader = load("res://dark/look.gd").reads("beasts/saint_beam"); _blade.material_override = _bm; _blade.visible = false; add_child(_blade)
	for b in [["skf", 0.10], ["skb", 0.06], ["skl", 0.12], ["skr", 0.12], ["slvr", 0.05], ["slvl", 0.05], ["vf", 0.16], ["vb", 0.12], ["str", 0.02], ["stl", 0.02], ["belr", 0.10], ["bell", 0.10]]: rig.loose(b[0], b[1], 0.03, 0.03)
	for b in ["tr1", "tr2"]: rig.loose(b, 0.0, 0.22, 0.03)
	_light(0.0)
static func _ribbon() -> ArrayMesh:
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var n := 16
	for i in n + 1: v.append(Vector3(-1, 0, float(i) / n)); v.append(Vector3(1, 0, float(i) / n))
	for i in n: for o: int in [0, 1, 2, 1, 3, 2]: ix.append(i * 2 + o)
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

func lamp_at() -> Vector3: return _socket.global_transform * (_ball.position + Vector3(0, 0.30, 0.17))      # a little before it, or its own shoulders would burn white
func _light(dt: float) -> void:                                   # eye, flame, blade and lamp say the same
	var c := WARM.lerp(PALE, clampf(_heat * 3.0, 0, 1)).lerp(COLD, smoothstep(0.33, 0.85, _heat)).lerp(SORE, _sore); lamp_color = c; var v := Vector3(c.r, c.g, c.b); var bright := clampf(lamp_power / 5.5, 0.10, 2.6)
	_em.set_shader_parameter("col", v); _em.set_shader_parameter("power", 0.75 + 0.75 * minf(bright, 1.6)); _em.set_shader_parameter("slit", _slit); _em.set_shader_parameter("sore", _sore)
	_fm.set_shader_parameter("col", v); _fm.set_shader_parameter("power", 0.5 + 0.6 * minf(bright, 1.8)); _fm.set_shader_parameter("flame", _flame)
	var look_ := _ball.global_basis.z if _ball.is_inside_tree() else Vector3.BACK; var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	var at_us := 0.0
	if cam: at_us = clampf(look_.normalized().dot((cam.global_position - _socket.global_position).normalized()), 0.0, 1.0)
	_fm.set_shader_parameter("glare", clampf((bright - 0.9) * 0.8, 0.0, 1.0) * smoothstep(0.80, 0.99, at_us))
	_blade.visible = beam > 0.0
	if beam > 0.0: _blade.position = _socket.position + _socket.basis * _ball.position; _blade.basis = Basis(Vector3.UP, deg_to_rad(beam_yaw)) * Basis(Vector3.RIGHT, 0.09); _bm.set_shader_parameter("power", beam); _bm.set_shader_parameter("col", v)
	for m in [_em, _fm, _bm]: m.set_shader_parameter("shape", mat.get_shader_parameter("shape") if mat.get_shader_parameter("shape") != null else 0.0)

func _hands(up_: Vector3, turn := Vector3.ZERO) -> void: rig.shift("hands", up_); rig.turn("hands", turn)
func _arms(out := 0.0) -> void:
	for s in [["armr", -1.0], ["arml", 1.0]]: rig.grab(s[0] + "1", s[0] + "2", Vector3(0.045 * float(s[1]), 1.40, 0.34), "hands", Vector3(0.045 * float(s[1]), 1.39, 0.325), Vector3(1.1 * float(s[1]), -0.55 + out, -0.35))
func _see(dt: float, wide: float, quick := 1.0) -> void:         # it never rests: jumps from one thing to the next
	_next -= dt * quick
	if _next <= 0.0: _next = randf_range(0.35, 1.7); _goal = Vector2(randf_range(-0.35, 0.55), randf_range(-1.0, 1.0)) * wide if randf() < 0.75 else Vector2.ZERO

func _act(s: String, k: float, dt: float) -> void:
	var r: RefCounted = rig; r.rest(); var t := clock; var speed := 7.0; var br := sin(t * 0.9); var sw := sin(t * 0.6 + 1.0); var hover := 0.035 + 0.02 * br; var p := {}
	var heat := 0.22; var power := 4.5 * (1.0 + 0.10 * sin(floorf(t * 12.0) * 1.7) + 0.07 * sin(floorf(t * 12.0) * 2.9)); var slit := 0.35; var doors := 0.0; var slip := 0.0; var sore := 0.0; var flame := 0.8; var b := 0.0; var gz := 9.0
	var sway := {"hips": Vector3(0.01 * br, 0.03 * sw, 0.012 * sw), "spine": Vector3(0.02, 0.02 * sw, 0.015 * sw), "chest": Vector3(0.03 + 0.012 * br, 0, 0.01 * sw), "cage": Vector3(0.05, 0.10 * sw, 0.03 * br)}
	match s:
		"sleep": # it prays: bent over its hands, the light low and warm
			var n := sin(t * 0.7); p = {"spine": Vector3(0.14, 0, 0.02 * n), "chest": Vector3(0.24 + 0.02 * n, 0, 0), "cage": Vector3(0.52 + 0.03 * n, 0.04 * n, 0.06), "nimb": Vector3(0.06, 0, 0), "+hands": Vector3(0, 0.03, -0.02), "hands": Vector3(-0.10, 0, 0)}; hover = 0.01 + 0.008 * n
			heat = 0.0; power *= 0.42; slit = 0.05; flame = 0.35; _goal = Vector2(0.35, 0.1 * n); speed = 4.0
		"idle": p = sway; _see(dt, 1.0)
		"walk": # it does not step: it leans and is there
			var g := t * 1.5; p = {"hips": Vector3(0.10, 0.05 * sin(g), 0.045 * sin(g)), "spine": Vector3(0.04, 0, -0.02 * sin(g - 0.5)), "chest": Vector3(-0.03, 0.04 * sin(g - 0.7), -0.03 * sin(g - 0.8)), "cage": Vector3(-0.06 + 0.02 * sin(g * 2.0), -0.06 * sin(g - 0.6), 0.03 * sin(g - 1.2))}; hover = 0.075 + 0.03 * sin(g * 1.3); _see(dt, 0.45)
		"wind":
			_goal = Vector2.ZERO; gz = 16.0; speed = 15.0
			if how == "sweep": p = _coil(k, t); heat = 0.22 + 0.7 * up(k, 0.15, 0.7); power = lerpf(4.0, 6.0, up(k, 0.2, 0.95)); doors = up(k, 0.12, 0.30); slit = 0.35 - 0.3 * up(k, 0.2, 0.6); flame = 0.8 + 0.6 * k; b = 0.0 if k < 0.28 else 0.10 + 0.14 * up(k, 0.3, 0.95); beam_yaw = beam_from
			else:
				p = _rear(k, t); var low := up(k, 0.0, 0.28) * (1.0 - up(k, 0.30, 0.52)); heat = 0.22 * (1.0 - low) + 0.78 * up(k, 0.34, 0.74); power = 6.0 * (1.0 - 0.75 * low) + 3.0 * up(k, 0.34, 0.95) + (1.0 * sin(t * 47.0) if k > 0.8 else 0.0); slit = lerpf(0.35, 0.04, low) + 0.55 * up(k, 0.4, 0.95); flame = 0.8 - 0.65 * low + 0.9 * up(k, 0.4, 0.9); _goal = Vector2(0.62 * up(k, 0.4, 0.7) * (1.0 - up(k, 0.9, 1.0)), 0)
		"strike":
			speed = 40.0; heat = 1.0; _goal = Vector2.ZERO; gz = 40.0
			if how == "sweep": var q := smoothstep(0.0, 1.0, k); p = _turn(k); beam_yaw = lerpf(beam_from, beam_to, q); b = 1.0; doors = 1.0; power = 9.0; slit = 0.9; flame = 1.5
			else: p = _nod(k); power = 11.0 - 6.0 * k; slit = 0.95 - 0.7 * k; flame = 1.7 - 1.2 * k
		"after":
			var q := 1.0 - up(k, 0.15, 0.95); speed = 7.0; heat = 0.22 + 0.5 * q; power *= 0.45 + 0.4 * k; flame = 0.25 + 0.5 * k; slit = 0.2; p = _turn(1.0) if how == "sweep" else _nod(1.0); doors = q if how == "sweep" else 0.0
			for n in p: p[n] = (p[n] as Vector3) * q
			for n in sway: p[n] = (p.get(n, Vector3.ZERO) as Vector3) + (sway[n] as Vector3) * (1.0 - q)
			_goal = Vector2(0.3 * q, 0.5 * sin(k * 9.0) * q)
		"rise": # the cloth is drawn up out of the floor by its cage
			var q := up(k, 0.0, 0.85); var over := sin(PI * up(k, 0.55, 1.0)) * 0.10; hover += over; p = {"+hips": Vector3(0, -1.75 * pow(1.0 - q, 1.6), 0), "chest": Vector3(0.45 * (1.0 - q), 0, 0), "cage": Vector3(-0.7 * (1.0 - q) - over, 0.6 * (1.0 - q), 0), "hips": Vector3(0, 1.3 * (1.0 - q), 0)}; r.size("hips", Vector3(1.0 + 0.25 * (1.0 - q), 1, 1.0 + 0.25 * (1.0 - q))); speed = 30.0; heat = 0.22 * q; power *= q; _goal = Vector2.ZERO
			for i: int in r._loose: r._loose[i].new = k < 0.5; r._loose[i].floor = -9.0 if k < 0.5 else 0.03          # below the floor nothing swings
		"stun":
			var w := 1.0 - 0.4 * k; p = {"hips": Vector3(0.10 * sin(t * 5.0), 0.2 * sin(t * 3.1), 0.13 * sin(t * 5.6)) * w, "spine": Vector3(-0.16, 0, 0.10 * sin(t * 5.6 - 0.7)), "chest": Vector3(-0.12, 0, 0.12 * sin(t * 5.6 - 1.2)), "cage": Vector3(0.35 * sin(t * 7.0), 0.4 * sin(t * 5.0), 0.45 * sin(t * 6.3)) * w, "+hands": Vector3(0, -0.16, 0.05), "hands": Vector3(0.5, 0, 0.2 * sin(t * 5.6))}
			_goal = Vector2(0.9 * sin(t * 13.0), 0.9 * cos(t * 11.0)); gz = 30.0; power = 3.0 + 3.0 * absf(sin(t * 21.0)); heat = 0.3; flame = 0.4; speed = 12.0
		"open": # the doors hang, the eye has slid out: soft, sore, looking at the floor
			var q := up(k, 0.0, 0.12) * (1.0 - up(k, 0.86, 1.0)); doors = q * 1.12; slip = q; sore = q; heat = 0.0; power = lerpf(6.0, 4.0 + 1.6 * sin(t * 9.0), q); flame = 0.25; slit = 0.8; speed = 11.0; _goal = Vector2(0.5, 0.35 * sin(t * 2.1)); var pant := sin(t * 5.0)
			p = {"+hips": Vector3(0, -0.12, 0), "spine": Vector3(0.24 + 0.02 * pant, 0, 0.05), "chest": Vector3(0.30 + 0.03 * pant, 0.08, 0.05), "cage": Vector3(0.24 + 0.03 * pant, 0.10, 0.16), "nimb": Vector3(0.1, 0, 0.12), "+hands": Vector3(0.02, -0.30, 0.02), "hands": Vector3(0.75, 0, 0)}
			for n in p: p[n] = (p[n] as Vector3) * q
	apply(p); r.shift("hips", Vector3(0, hover - fly * 0.86, 0)); _arms(0.9 * up(float((p.get("+hands", Vector3.ZERO) as Vector3).y), 0.2, 0.9))
	var f := 1.0 - exp(-dt * 16.0); _doors = lerpf(_doors, doors, 1.0 - exp(-dt * (26.0 if doors > _doors else 9.0))); _slip = lerpf(_slip, slip, f); _heat = lerpf(_heat, heat, f); lamp_power = lerpf(lamp_power, power, f); _slit = lerpf(_slit, slit, f); _sore = lerpf(_sore, sore, f); _flame = lerpf(_flame, flame, f); beam = b
	_gaze = _gaze.lerp(_goal, 1.0 - exp(-dt * gz * 1.8)); var hangs := 0.10 * sin(t * 3.0) * _doors
	r.turn("doorr", Vector3(0, -2.15 * _doors + hangs, 0)); r.turn("doorl", Vector3(0, 2.05 * _doors + hangs, 0))
	r.pose(dt, speed); position_ball(); _light(dt); angry(0.0)
func position_ball() -> void: # jumps in its cage as a coal in a pan
	_ball.position = Vector3(0.02 * sin(clock * 2.3), 0.012 * sin(clock * 3.1), 0) * (1.0 - _slip) + Vector3(0.02, -0.13, 0.235) * _slip; _ball.rotation = Vector3(_gaze.x, _gaze.y, 0); (_socket.get_child(1) as Node3D).position = _ball.position; _ball.scale = Vector3.ONE * (1.0 + 0.10 * _slip)

func _rear(k: float, t: float) -> Dictionary:
	var shake := 0.012 * sin(t * 43.0) * up(k, 0.5, 0.8) * (1.0 - up(k, 0.9, 0.97))
	return between(k, [
		[0.0, {"chest": Vector3(0.03, 0, 0), "cage": Vector3(0.05, 0, 0)}],
		[0.28, {"+hips": Vector3(0, -0.10, -0.02), "hips": Vector3(0.05, 0, 0), "spine": Vector3(0.26, 0, 0), "chest": Vector3(0.36, 0, 0), "cage": Vector3(0.50, 0, 0), "+hands": Vector3(0, 0.12, -0.06), "hands": Vector3(-0.35, 0, 0)}],
		[0.62, {"+hips": Vector3(0, 0.20, -0.06), "hips": Vector3(-0.05, 0, 0), "spine": Vector3(-0.10, 0, shake), "chest": Vector3(-0.14, 0, 0), "cage": Vector3(-0.22, 0, shake * 3.0), "nimb": Vector3(-0.10, 0, 0), "+hands": Vector3(0, 0.93, -0.16), "hands": Vector3(-0.05, 0, shake * 2.0)}],
		[0.90, {"+hips": Vector3(0, 0.27, -0.10), "hips": Vector3(-0.08, 0, 0), "spine": Vector3(-0.13, 0, shake), "chest": Vector3(-0.17, 0, 0), "cage": Vector3(-0.30, 0, shake * 3.0), "nimb": Vector3(-0.14, 0, 0), "+hands": Vector3(0, 0.96, -0.24), "hands": Vector3(-0.12, 0, shake * 2.0)}, 2.4],
		[1.0, {"+hips": Vector3(0, 0.10, 0.02), "hips": Vector3(0.03, 0, 0), "spine": Vector3(0.05, 0, 0), "chest": Vector3(0.06, 0, 0), "cage": Vector3(0.0, 0, 0), "+hands": Vector3(0, 0.66, 0.20), "hands": Vector3(0.50, 0, 0)}]])
func _nod(k: float) -> Dictionary:                                # all of it goes into the nod; the shot throws the cage back
	return between(k, [
		[0.0, {"+hips": Vector3(0, 0.10, 0.02), "hips": Vector3(0.03, 0, 0), "spine": Vector3(0.05, 0, 0), "chest": Vector3(0.06, 0, 0), "cage": Vector3(-0.38, 0, 0), "+hands": Vector3(0, 0.66, 0.20), "hands": Vector3(0.50, 0, 0)}, 0.5],
		[0.55, {"+hips": Vector3(0, -0.06, 0.08), "hips": Vector3(0.10, 0, 0), "spine": Vector3(0.18, 0, 0), "chest": Vector3(0.20, 0, 0), "cage": Vector3(-0.20, 0, 0), "+hands": Vector3(0, -0.18, 0.10), "hands": Vector3(0.95, 0, 0)}],
		[1.0, {"+hips": Vector3(0, -0.08, 0.06), "hips": Vector3(0.08, 0, 0), "spine": Vector3(0.20, 0, 0), "chest": Vector3(0.24, 0, 0), "cage": Vector3(0.12, 0, 0), "+hands": Vector3(0, -0.22, 0.06), "hands": Vector3(0.85, 0, 0)}]])
func _coil(k: float, t: float) -> Dictionary:
	var shake := 0.014 * sin(t * 39.0) * up(k, 0.5, 0.9)
	return between(k, [
		[0.0, {"chest": Vector3(0.03, 0, 0), "cage": Vector3(0.05, 0, 0)}],
		[0.22, {"+hips": Vector3(0, -0.06, 0), "chest": Vector3(0.06, 0.18, 0), "cage": Vector3(0.10, 0.25, 0), "+hands": Vector3(0, -0.06, 0)}],
		[0.70, {"+hips": Vector3(0.10, -0.12, -0.04), "hips": Vector3(0.0, -0.50, -0.14), "spine": Vector3(0.10, -0.30, -0.14), "chest": Vector3(0.12, -0.28, -0.14 + shake), "cage": Vector3(0.10, 0.34, 0.20), "nimb": Vector3(0, -0.1, -0.2), "+hands": Vector3(0.10, -0.20, 0.0), "hands": Vector3(0.7, 0.75, -0.3)}],
		[1.0, {"+hips": Vector3(0.12, -0.15, -0.05), "hips": Vector3(0.0, -0.60, -0.17), "spine": Vector3(0.10, -0.36, -0.16), "chest": Vector3(0.12, -0.34, -0.16 + shake), "cage": Vector3(0.08, 0.60, 0.26), "nimb": Vector3(0, -0.1, -0.25), "+hands": Vector3(0.12, -0.22, 0.0), "hands": Vector3(0.7, 0.85, -0.3)}]])
func _turn(k: float) -> Dictionary:
	return between(k, [
		[0.0, {"+hips": Vector3(0.10, -0.12, -0.02), "hips": Vector3(0.0, -0.50, -0.12), "spine": Vector3(0.10, -0.30, -0.12), "chest": Vector3(0.10, -0.26, -0.12), "cage": Vector3(0.05, 0.45, 0.2), "+hands": Vector3(0.10, -0.18, 0.02), "hands": Vector3(0.8, 0.7, -0.3)}],
		[0.5, {"+hips": Vector3(0.0, 0.05, 0.02), "hips": Vector3(0.0, 0.10, 0), "spine": Vector3(0.0, 0.0, 0), "chest": Vector3(0.0, -0.05, 0), "cage": Vector3(-0.05, -0.05, 0), "+hands": Vector3(0, -0.12, 0.08), "hands": Vector3(1.0, 0, 0)}],
		[1.0, {"+hips": Vector3(-0.10, -0.08, 0.0), "hips": Vector3(0.0, 0.62, 0.12), "spine": Vector3(0.08, 0.26, 0.12), "chest": Vector3(0.10, 0.24, 0.13), "cage": Vector3(0.05, -0.55, -0.16), "+hands": Vector3(-0.10, -0.16, 0.04), "hands": Vector3(0.8, -0.7, 0.3)}]])

func hurt(dir := Vector3.ZERO) -> void:
	super(dir); var s := 1.0 if randf() < 0.5 else -1.0; rig.kick("cage", Vector3(-0.35, 0.3 * s, 0.30 * s)); rig.kick("chest", Vector3(-0.10, 0.12 * s, 0.05 * s)); rig.kick("nimb", Vector3(-0.1, 0, 0.25 * s)); _goal = Vector2(-0.6, 0.9 * s); _next = 0.3; _gaze = _goal
func _dying(k: float) -> void: # the light tears loose; what held it up is only cloth
	var r: RefCounted = rig; r.rest(); var dt := dt_; var a := up(k, 0.0, 0.10); var b := up(k, 0.13, 0.42); b = b * b * (3.0 - 2.0 * b); beam = 0.0
	apply({"spine": Vector3(-0.2 * a + 0.5 * b, 0, 0.1 * b), "chest": Vector3(-0.25 * a + 0.8 * b, 0.2 * b, 0), "cage": Vector3(-0.6 * a, 0, 0.1), "+hands": Vector3(0, 0.25 * a * (1.0 - b) - 0.25 * b, 0.05), "hands": Vector3(0.2 * a + 1.0 * b, 0, 0.3 * b), "+hips": Vector3(0, 0.08 * a - 0.80 * b, 0), "nimb": Vector3(-0.2 * a - 0.9 * b, 0, 0.3 * b)})
	r.size("hips", Vector3(1.0 + 0.45 * b, 1.0 - 0.62 * b, 1.0 + 0.45 * b)); _arms(-0.9)
	if k > 0.15: # the cage falls by itself, strikes the floor, rolls
		if not _out: _out = true; _cage = r.at("cage"); _cv = Vector3(0.15, 0.6, 0.9); _cw = Vector3(3.2, 0.6, 1.0)
		_cv.y -= 11.0 * dt; _cage.origin += _cv * dt; _cage.basis = (Basis.from_euler(_cw * dt) * _cage.basis).orthonormalized(); var low := 0.17
		if _cage.origin.y < low: _cage.origin.y = low; _cv = Vector3(_cv.x * 0.6, -_cv.y * 0.30 if _cv.y < -0.8 else 0.0, _cv.z * 0.72); _cw *= 0.62
		r.tie("cage", "hips", Transform3D(), _cage, 1.0)
	_doors = lerpf(_doors, 0.75 * up(k, 0.2, 0.3), 0.3); r.turn("doorr", Vector3(0, -2.0 * _doors, 0)); r.turn("doorl", Vector3(0, 1.6 * _doors, 0)); r.pose(dt, 16.0)
	var life := (1.0 - up(k, 0.34, 0.66)) * (0.7 + 0.3 * sin(k * 190.0)); _heat = lerpf(0.9, 0.0, up(k, 0.04, 0.3)); _sore = up(k, 0.3, 0.6) * 0.6; lamp_power = lerpf(5.0, 15.0, a * (1.0 - up(k, 0.10, 0.2))) * life; _flame = life; _slit = 0.05 + 0.9 * a * (1.0 - b); position_ball(); _light(dt); _em.set_shader_parameter("power", (0.4 + 1.8 * clampf(lamp_power / 9.0, 0, 2)) * life + 0.03); _fm.set_shader_parameter("power", life * 1.5)
	if life < 0.05: (_socket.get_child(1) as Node3D).visible = false
	mat.set_shader_parameter("die", up(k, 0.70, 1.0)); _em.set_shader_parameter("die", up(k, 0.7, 0.9)); if k > 0.88: _ball.visible = false
