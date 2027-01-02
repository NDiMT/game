extends Node3D
## What a figure of the dark look shares, with the calls of art/monsters/base.gd: setup(id, size), set_state(name, k), hurt(dir), die(), anchors, tall, how, mark, rule. See art/visuals.gd for what the game calls.
const Mesh_ := preload("res://dark/arms/mesh.gd")
const Frame := preload("res://dark/look.gd")
const Rig := preload("res://dark/arms/rig.gd")
const Light := preload("res://dark/light.gd")
const Beast := preload("res://dark/beasts/base.gd")
var mat: ShaderMaterial
var anchors := {}
var tall := 1.7
var how := ""
var body: Node3D
var rig: RefCounted
var last := 1.6                                                # seconds from death to nothing
var seed_ := 0.0
var clock := 0.0
var _hurt := 0.0
var _push := Vector3.ZERO
var _die := -1.0
var _state := "idle"
var _t := 0
func setup(id: int, size: float) -> void:
	Light.begin(); seed_ = fmod(id * 0.6180339, 1.0); clock = seed_ * 7.0
	mat = ShaderMaterial.new(); mat.shader = load("res://dark/look.gd").reads("arms/body"); mat.set_shader_parameter("dark_density", 64.0); mat.set_shader_parameter("calm", 0.5)
	body = Node3D.new(); body.scale = Vector3.ONE * size; add_child(body); _build(id); tall *= size
func _build(_id: int) -> void: pass
func _act(_n: String, _k: float, _dt: float) -> void: pass
func _dying(_k: float, _dt: float) -> void: pass
func model(name_: String, room := Vector3(1.9, 2.2, 1.9)) -> RefCounted:
	rig = Rig.new(name_, mat); var m := MeshInstance3D.new(); m.mesh = rig.mesh if not Frame.now or Frame.now.tier < 2 else Mesh_.coarse(name_); m.material_override = mat; m.custom_aabb = AABB(Vector3(-room.x, -0.3, -room.z), Vector3(room.x * 2, room.y + 0.3, room.z * 2)); body.add_child(m); return rig
func hang(name_: String, bone: String, place: Vector3) -> Node3D: var n := Node3D.new(); body.add_child(n); rig.hang(bone, n, place); anchors[name_] = n; return n
func set_state(name_: String, k: float) -> void:
	if _die >= 0.0: return
	var now := Time.get_ticks_usec(); var dt := clampf((now - _t) * 1e-6, 0.0, 0.05) if _t > 0 and not Engine.is_editor_hint() else 0.016
	if step_ > 0.0: dt = step_
	_t = now; _state = name_; clock += dt; _act(name_, k, dt)
	var r := Beast.rise(name_, k)
	if r != _raised: _raised = r; mat.set_shader_parameter("raised", r)
	if _hurt > 0.0: body.position = _push * _hurt * _hurt * 0.14; body.rotation = Vector3(_push.z, 0, -_push.x) * _hurt * _hurt * 0.16; mat.set_shader_parameter("hurt", _hurt * _hurt); _hurt = maxf(0.0, _hurt - dt * 5.0); if _hurt <= 0.0: mat.set_shader_parameter("hurt", 0.0)
var _raised := 0.0
var step_ := 0.0                                                # tools: a fixed step instead of the clock
func hurt(dir := Vector3.ZERO) -> void:                                 # dir: where the blow went, in the world
	_hurt = 1.0; var d := global_basis.inverse() * dir; _push = Vector3(d.x, 0, d.z).normalized() if d.length() > 0.01 else Vector3(0, 0, -1)
	if rig: rig.kick("chest", Vector3(_push.z * 0.35, randf_range(-0.3, 0.3), -_push.x * 0.35)); rig.kick("head", Vector3(_push.z * 0.7, randf_range(-0.5, 0.5), -_push.x * 0.5))
func die() -> void: if _die < 0.0: _die = 0.0
func _process(dt: float) -> void:
	if _die < 0.0: return
	if step_ > 0.0: dt = step_
	_die += dt / last; clock += dt; _dying(_die, dt)
	if _die >= 1.0: queue_free()
## for light.bodies: capsules in the world, as the beasts give them
var solid: Array = []                                         # [bone, from, to, radius] at rest
func capsules() -> Array:
	var out := []; if _die > 0.6 or rig == null: return out
	var g := body.global_transform
	for c: Array in solid: var i: int = rig.names[c[0]]; var t: Transform3D = g * (rig.at(c[0]) as Transform3D); var j: Vector3 = rig.joint[i]; out.append([t * ((c[1] as Vector3) - j), t * ((c[2] as Vector3) - j), float(c[3])])
	return out
func mark(bits: int) -> void: mat.set_shader_parameter("marks", bits & 15)        # painted by dark/beasts/marks.gdshaderinc
func rule(name_: String) -> void: mat.set_shader_parameter("chief", maxi(0, ["", "armoured", "splitting", "thieving", "loud"].find(name_)))
