extends Node3D
## What the beasts of the dark look share. Same calls as art/monsters/base.gd: setup(id, size) set_state(name, k) hurt(dir) die(), anchors, tall, how.
## A kind overrides _build, _act(state, k, dt), _dying(k). Step it by hand with step(dt) after set_process(false).
const Model := preload("res://dark/beasts/mesh.gd")
const Rig := preload("res://dark/beasts/rig.gd")
const Light := preload("res://dark/light.gd")
const AWAY := 9.0                                              # metres from which the coarse mesh is enough
var mat: ShaderMaterial
var rig: RefCounted
var anchors := {}
var tall := 1.5
var how := ""
var beat := [1.1, 0.42]                                        # seconds a wind-up and a blow were drawn for
var solid: Array = []                                         # [bone, from, to, radius] at rest: what throws its shadow, see capsules()
var last := 2.2
var clock := 0.0
var seed_ := 0.0
var _near: MeshInstance3D
var _far: MeshInstance3D
var _hurt := 0.0
var _die := -1.0
var _state := "idle"
var _k := 0.0
var _angry := 0.0

func setup(id: int, size := 1.0) -> void:
	Light.begin(); seed_ = fmod(id * 0.6180339, 1.0); clock = seed_ * 7.0; scale = Vector3.ONE * size
	mat = ShaderMaterial.new(); mat.shader = load("res://dark/look.gd").reads("beasts/beast"); mat.set_shader_parameter("dark_density", 64.0); tints({}); _build(id); tall *= size
func tints(t: Dictionary) -> void:
	var a := PackedVector3Array(); a.resize(15); a.fill(Vector3.ONE)
	for k in t: a[k] = t[k]
	mat.set_shader_parameter("tint", a)
func _build(_id: int) -> void: pass
func model(name_: String, box: AABB) -> RefCounted:
	var m := Model.model(name_); var mats: Array[ShaderMaterial] = [mat]; rig = Rig.new(m.bones, mats)
	_near = MeshInstance3D.new(); _near.mesh = m.near; _far = MeshInstance3D.new(); _far.mesh = m.far; _far.visible = false
	for x in [_near, _far]: x.material_override = mat; x.custom_aabb = box; add_child(x)
	return rig
func hang(name_: String, bone: String, place: Vector3) -> Node3D:
	var x := Node3D.new(); add_child(x); rig.hang(bone, x, place); anchors[name_] = x; return x
func set_state(name_: String, k: float) -> void:
	_state = name_; _k = k; var r := rise(name_, k)
	if r != _raised: _raised = r; mat.set_shader_parameter("raised", r)
var _raised := 0.0
static func rise(name_: String, k: float) -> float: return k if name_ == "wind" else maxf(0.0, 1.0 - k * 1.6) if name_ == "strike" else 0.0      # how far a blow is raised: the edge of light round the figure glows with it (surface.gdshaderinc)
func hurt(_dir := Vector3.ZERO) -> void: _hurt = 1.0
func edge(who: Object, hilt: Node3D, point: Node3D, col := Color(1.6, 1.7, 1.8)) -> void: if is_inside_tree(): get_tree().call_group("fx", "arc", who, hilt.global_position, point.global_position, col)      # the light the blow leaves in the air, each frame of it
func die() -> void: _die = 0.0
const CHIEFS := ["", "armoured", "splitting", "thieving", "loud"]
func mark(bits: int) -> void: mat.set_shader_parameter("marks", bits & 15)       # 1 burns 2 slow 4 frozen 8 rot
func rule(name_: String) -> void: mat.set_shader_parameter("chief", maxi(0, CHIEFS.find(name_)))
func angry(v: float) -> void: _angry = v
func _act(_s: String, _q: float, _dt: float) -> void: pass
func _dying(k: float) -> void: mat.set_shader_parameter("die", k)
func _process(dt: float) -> void: step(dt)
var dt_ := 0.016                                               # the last step, for _dying
func step(dt: float) -> void:
	dt_ = dt
	clock += dt; rig.frame = global_transform if is_inside_tree() else transform
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam: var far := cam.global_position.distance_to(global_position) > AWAY; _far.visible = far; _near.visible = not far
	if _hurt > 0.0: _hurt = maxf(0.0, _hurt - dt * 5.0); mat.set_shader_parameter("hurt", _hurt)
	mat.set_shader_parameter("angry", _angry)
	if _die >= 0.0:
		_die += dt / last
		if _die >= 1.0: queue_free(); return
		_dying(_die)
	else: _act(_state, _k, dt)

## for light.bodies: capsules in the world
func capsules() -> Array:
	var out := []; var g := global_transform
	if _die > 0.85: return out
	for c: Array in solid: var i: int = rig.names[c[0]]; var t: Transform3D = g * rig.all[i]; var j: Vector3 = rig.joint[i]; out.append([t * ((c[1] as Vector3) - j), t * ((c[2] as Vector3) - j), float(c[3]) * scale.x])
	return out

# ------------------------------------------------------------------ poses between keys
## keys: [[k, {"bone": Vector3 turned, "+bone": Vector3 shifted, "@name": Vector3 for the kind itself}], ...] in order of k. Softly through all of them.
static func between(k: float, keys: Array) -> Dictionary:
	var i := 0
	while i < keys.size() - 2 and k > keys[i + 1][0]: i += 1
	var a: Array = keys[i]; var b: Array = keys[mini(i + 1, keys.size() - 1)]; var ease_: float = a[2] if a.size() > 2 else 0.0
	var f := clampf((k - a[0]) / maxf(b[0] - a[0], 0.0001), 0.0, 1.0)
	f = pow(f, ease_) if ease_ > 0.0 else f * f * (3.0 - 2.0 * f)                          # a third entry: how it speeds up (2, 3) or slows down (.5) from this key on
	var out := {}
	for n in a[1]: out[n] = (a[1][n] as Vector3).lerp(b[1].get(n, Vector3.ZERO), f)
	for n in b[1]: if not out.has(n): out[n] = (b[1][n] as Vector3) * f
	return out
func apply(p: Dictionary, w := 1.0) -> void:
	for n: String in p:
		if n[0] == "+": rig.shift(n.substr(1), p[n] * w)
		elif n[0] != "@": rig.turn(n, p[n] * w)
