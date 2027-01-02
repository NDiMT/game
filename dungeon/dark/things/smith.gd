extends Node3D
## The dead smith at his anvil (game/events/forge.gd puts him there). Looks along +z; the top of his anvil is at (0, 0.955, 1.0) in his own space. He works by himself:
##   seven blows, then to the fire with the bar until it glows, then back.      look_at_eye(place, how much 0..1) stops his hammer and lifts his head      act("nod", 1) a bargain is a bargain
##   struck: signal of each blow, at the moment the iron is met      breath 0..1 how hard the bellows blow now      hot 0..1 the iron      home / fire: where he stands for either, set before he is in the tree
signal struck(place: Vector3, strong: float)
const Look := preload("res://dark/look.gd")
const Rig := preload("res://dark/arms/rig.gd")
const Mesh_ := preload("res://dark/arms/mesh.gd")
const BLOWS := 7
const BEAT := 1.28                                              # s from blow to blow
const FIRE := 6.4                                               # s with his back to us
var home := Transform3D(); var fire := Transform3D()
var breath := 0.0; var hot := 1.0
var _rig: RefCounted; var _bar: MeshInstance3D; var _ember: ShaderMaterial
var _t := 0.0; var _work := 0.0; var _did := -1; var _stop := 0.0; var _want := 0.0; var _eye := Vector3(0, 1.6, 5); var _nod := -1.0; var _goes := 0.0; var _jar := 0.0

func _init() -> void:
	var mat := Look.shader("arms/body"); mat.set_shader_parameter("dark_density", 72.0); mat.set_shader_parameter("dye", Color(0.10, 0.075, 0.06)); mat.set_shader_parameter("rim", 1.5); _rig = Rig.new("things/smith", mat)
	var m := MeshInstance3D.new(); m.mesh = _rig.mesh; m.material_override = mat; m.custom_aabb = AABB(Vector3(-1.4, -0.2, -1.4), Vector3(2.8, 3.3, 3.0)); add_child(m)
	_bar = MeshInstance3D.new(); _bar.mesh = Mesh_.mesh("things/smith_bar"); _ember = Look.shader("things/thing"); _bar.material_override = _ember; add_child(_bar)
	_rig.hang("fal", _bar, Vector3(0.02, 0.977, 1.0) - _rig.joint[_rig.names["fal"]]); add_to_group("dark_bodies"); step(0.0)
func look_at_eye(p: Vector3, k: float) -> void: _eye = p; _want = k
func act(n: String, k: float) -> void: if n == "nod" and k > 0.0: _nod = 0.0
func iron() -> Vector3: return _bar.global_transform * Vector3(-0.1, 0.05, 0)
func capsules() -> Array: var g := global_transform; return [[g * Vector3(0, 0.3, 0), g * Vector3(0, 1.15, 0.02), 0.30], [g * Vector3(0, 1.35, 0), g * Vector3(0, 1.68, -0.02), 0.29], [g * Vector3(0, 2.02, 0.12), g * Vector3(0, 2.2, 0.10), 0.15], [_rig_at("far"), g * Vector3(-0.42, 1.80, 0.04), 0.09]]
func _rig_at(b: String) -> Vector3: return global_transform * (_rig.at(b).origin as Vector3)
func _process(dt: float) -> void: step(dt)
static func _up(x: float) -> float:                               # the hammer through one beat: 0 = on the iron, 1 = high; it goes up slowly, waits, falls
	if x < 0.16: return 0.05 * sin(x / 0.16 * PI)                     # it springs back a little
	if x < 0.66: return smoothstep(0.16, 0.66, x)
	if x < 0.84: return 1.0 + 0.03 * sin((x - 0.66) / 0.18 * PI)
	return 1.0 - pow((x - 0.84) / 0.16, 2.0)
func step(dt: float) -> void:
	_t += dt; var r := _rig; r.rest(); var b := sin(_t * 1.1)
	# he stops only when the hammer lies on the iron, and not with his back to us
	var all := BLOWS * BEAT; var at_fire := _work > all; var x := fposmod(_work, BEAT) / BEAT; var still := _want > 0.5 and not at_fire and x < 0.12
	_stop = move_toward(_stop, 1.0 if still else 0.0, dt * 1.6)
	if not still: _work += dt; x = fposmod(_work, BEAT) / BEAT; at_fire = _work > all
	if _work >= all + FIRE: _work = 0.0; _did = -1; at_fire = false; x = 0.0
	var up := 0.0 if at_fire or still else _up(x); var n := int(_work / BEAT)
	if not at_fire and n != _did and n > 0 and x < 0.3:
		_jar = 1.0; hot = maxf(0.22, hot - 0.10); struck.emit(iron(), 1.0)
	if not at_fire: _did = n
	_jar = maxf(0.0, _jar - dt * 5.0)
	# to the fire and back
	var f := _work - all; var g := smoothstep(0.0, 1.25, f) * (1.0 - smoothstep(FIRE - 1.3, FIRE - 0.1, f)) if at_fire else 0.0; _goes = g
	breath = smoothstep(1.2, 1.8, f) * (1.0 - smoothstep(FIRE - 1.9, FIRE - 1.4, f)) * (0.55 + 0.45 * sin((f - 1.2) * TAU / 1.05)) if at_fire else 0.10 + 0.10 * sin(_t * 1.3)
	if at_fire: hot = move_toward(hot, 1.0, dt * 0.35 * smoothstep(1.2, 2.0, f))
	transform = Transform3D(Basis(Vector3.UP, lerp_angle(home.basis.get_euler().y, fire.basis.get_euler().y, g)), home.origin.lerp(fire.origin, g) + Vector3.UP * 0.035 * absf(sin(g * TAU)))
	_ember.set_shader_parameter("heat", 0.12 + 1.5 * hot * hot + 0.7 * _jar)
	# the body
	var s := smoothstep(0.0, 1.0, _stop); var busy := (1.0 - s) * (1.0 - g)
	r.turn("chest", Vector3(0.10 - 0.20 * up + 0.05 * _jar + 0.015 * b - 0.08 * s, -0.22 * up + 0.04, 0.05 * up)); r.shift("hips", Vector3(0, 0.012 * b * (1.0 - up) - 0.02 * _jar, 0)); r.turn("hips", Vector3(0, -0.07 * up, 0.02 * sin(_t * 0.4)))
	r.turn("uar", Vector3(-1.45 * up - 0.10 + 0.10 * s, 0.10 * up, -0.16 * up)); r.turn("far", Vector3(0.22 * (1.0 - up) - 0.95 * up, 0.0, 0.10 * up))
	r.turn("ual", Vector3(-0.10 + 0.20 * up - 0.04 * _jar, 0, 0)); r.turn("fal", Vector3(0.02 - 0.02 * up, 0, 0))
	if g > 0.0: r.turn("ual", Vector3(-0.22 * g, -0.12 * g, 0)); r.turn("fal", Vector3(0.10 * g + 0.04 * g * sin(_t * 1.7), 0, 0)); r.turn("uar", Vector3(0.62 * g, 0, -0.10 * g)); r.turn("far", Vector3(0.85 * g, 0, 0)); r.turn("chest", Vector3(0.12 * g, 0, 0))      # the hammer hangs, the bar goes in
	r.turn("apron", Vector3(-0.03 - 0.05 * up + 0.02 * sin(_t * 1.9), 0, 0.02 * b))
	# the head: on his work, or on whoever has come
	var e := to_local(_eye) if is_inside_tree() else Vector3(0, 1.6, 5); var yaw := clampf(atan2(e.x, maxf(e.z, 0.1)), -1.05, 1.05); var pitch := clampf(atan2(2.1 - e.y, Vector2(e.x, e.z).length()), -0.25, 0.5)
	r.turn("head", Vector3(lerpf(0.40 - 0.12 * up + 0.10 * _jar, pitch - 0.10, s), lerpf(-0.06 + 0.20 * up, yaw, s), 0.07 * s + 0.02 * b)); r.turn("chest", Vector3(0, 0.22 * yaw * s, 0))
	if _nod >= 0.0:
		_nod += dt; r.turn("head", Vector3(0.34 * sin(clampf(_nod / 0.9, 0.0, 1.0) * PI) , 0, 0)); r.turn("chest", Vector3(0.06 * sin(clampf(_nod / 0.9, 0.0, 1.0) * PI), 0, 0))
		if _nod > 1.1: _nod = -1.0
	r.pose(dt, 0.0 if dt == 0.0 else (60.0 if x > 0.84 or x < 0.1 else 26.0) if busy > 0.6 and up < 0.98 else 9.0)
