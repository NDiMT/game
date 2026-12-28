extends "res://dark/beasts/base.gd"
## What the Lantern Saint and the Penitent share beyond base.gd: everything the fights ask of a picture (fly, mark, rule, opened), a lamp of their own, a finer rig.
const Rig2 := preload("res://dark/beasts/giant_rig.gd")
const RULES := ["", "armoured", "splitting", "thieving", "loud"]
var fly := 0.0                                                 # metres the game holds it over the floor; the figure hangs down again by itself
## Its own light, for the game to hang a lamp there: light.lamp(lamp_at(), lamp_color, lamp_power, lamp_reach), then move and power each frame. Power 0 = none.
var lamp_color := Color.BLACK
var lamp_power := 0.0
var lamp_reach := 6.0
var _notice: MeshInstance3D
var _nm: ShaderMaterial
var _seen := 0.0
func lamp_at() -> Vector3: return (anchors.get("eye", anchors.head) as Node3D).global_position

func setup(id: int, size := 1.0) -> void:
	super(id, size)
	_notice = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.42, 0.42); _notice.mesh = q; _nm = ShaderMaterial.new(); _nm.shader = load("res://dark/look.gd").reads("beasts/notice"); _notice.material_override = _nm; _notice.visible = false; add_child(_notice)
func skin() -> void: mat.shader = load("res://dark/look.gd").reads("beasts/giant")
func model(name_: String, box: AABB) -> RefCounted:
	var m := Model.model(name_); var mats: Array[ShaderMaterial] = [mat]; rig = Rig2.new(m.bones, mats)
	_near = MeshInstance3D.new(); _near.mesh = m.near; _far = MeshInstance3D.new(); _far.mesh = m.far; _far.visible = false
	for x in [_near, _far]: x.material_override = mat; x.custom_aabb = box; add_child(x)
	return rig
func mark(bits: int) -> void:                                   # 1 burns 2 slow 4 frozen 8 rot 32 has heard something
	mat.set_shader_parameter("marks", bits & 15); _notice.visible = bits & 32 > 0
	if bits & 32 == 0: _seen = 0.0
func rule(name_: String) -> void: mat.set_shader_parameter("chief", maxi(0, RULES.find(name_)))
func opened(k: float) -> void: _state = "open"; _k = k           # the game says "stun" first and then this
func loot(_k_: float) -> void: pass
func step(dt: float) -> void:
	super(dt)
	if _notice.visible: _seen += dt; _notice.position = (anchors.head as Node3D).position + Vector3(0, 0.55, 0); _nm.set_shader_parameter("age", _seen); _notice.visible = _die < 0.0
static func up(k: float, a: float, b: float) -> float: return smoothstep(a, b, k)
