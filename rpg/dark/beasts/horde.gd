extends "res://dark/beasts/base.gd"
## What the horde (bloat, crawler, wretch, robber) adds to base.gd: its own skin (horde.gdshader), marks, elite rules, a second pose of the same body (model2), a body that leans away from a blow.
const FIVE := [Vector3(0.040, 0.034, 0.050), Vector3(0.110, 0.098, 0.105), Vector3(0.185, 0.200, 0.165), Vector3(0.315, 0.335, 0.270), Vector3(0.470, 0.475, 0.385)]
const CHIEF := {"armoured": Vector3(0.32, 0.46, 0.62), "splitting": Vector3(0.62, 0.08, 0.05), "thieving": Vector3(0.75, 0.48, 0.12), "loud": Vector3(0.42, 0.26, 0.66)}
var fly := 0.0
var _marks := 0
var _rule := ""

func setup(id: int, size := 1.0) -> void:
	Light.begin(); seed_ = fmod(id * 0.6180339, 1.0); clock = seed_ * 7.0; scale = Vector3.ONE * size
	mat = ShaderMaterial.new(); mat.shader = load("res://dark/look.gd").reads("beasts/horde"); mat.set_shader_parameter("dark_density", 64.0); tints({}); paint(FIVE); _build(id); tall *= size
func tints(t: Dictionary) -> void:
	var a := PackedVector3Array(); a.resize(16); a.fill(Vector3.ONE)
	for k in t: a[k] = t[k]
	mat.set_shader_parameter("tint", a)
func paint(c: Array, tone := Vector3.ONE) -> void:
	var a := PackedVector3Array(); for v: Vector3 in c: a.append(v * tone)
	mat.set_shader_parameter("skin", a)
func put(name_: String, v: Variant) -> void: mat.set_shader_parameter(name_, v)
func mark(bits: int) -> void:                                    # 1 burns 2 slow 4 frozen 8 rot 16 held (32, an eye over it, belongs to who draws signs)
	if bits == _marks: return
	_marks = bits; put("marks", bits & 31)
func rule(name_: String) -> void:
	_rule = name_; put("chief", CHIEF.get(name_, Vector3.ZERO)); put("sewn", 1.0 if name_ == "splitting" else 0.0)
func die() -> void: super(); mark(0); put("chief", Vector3.ZERO)
func swell(b: String, v: float) -> void: rig.size(b, Vector3.ONE * v)
static func bump(k: float, a: float, b: float) -> float: return smoothstep(a, b, k)
