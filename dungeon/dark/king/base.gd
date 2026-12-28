extends "res://dark/beasts/base.gd"
## What the King, his roots and his crown share: the calls and poses of dark/beasts/base.gd, but bones up to 64, their own shader and meshes from dark/king/mesh.
const Bones := preload("res://dark/king/rig.gd")
static var _read := {}
signal heard(what: String, where: Vector3)                      # something in the picture made a noise: "step" "ribs" "slam" "crown" (it strikes the floor) "ring" (it turns on its rim) "robe" "tongue"

static func read(name_: String) -> Dictionary:                   # {bones, near, far}, kept once read
	if _read.has(name_): return _read[name_]
	var f: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://dark/king/mesh/%s.json" % name_))
	if f == null: push_error("no mesh " + name_); return {}
	_read[name_] = {"bones": f.bones, "near": Model._mesh(f.near), "far": Model._mesh(f.far)}
	return _read[name_]
static func paint(tints_: Dictionary, density := 64.0) -> ShaderMaterial:
	Light.begin(); var m := ShaderMaterial.new(); m.shader = load("res://dark/look.gd").reads("king/king"); m.set_shader_parameter("dark_density", density); var a := PackedVector3Array(); a.resize(16); a.fill(Vector3.ONE)
	for k: int in tints_: a[k] = tints_[k]
	m.set_shader_parameter("tint", a); return m
func setup(id: int, size := 1.0) -> void:
	seed_ = fmod(id * 0.6180339, 1.0); clock = seed_ * 7.0; scale = Vector3.ONE * size; mat = paint({}); _build(id); tall *= size
func tints(t: Dictionary) -> void:
	var a := PackedVector3Array(); a.resize(16); a.fill(Vector3.ONE)
	for k: int in t: a[k] = t[k]
	mat.set_shader_parameter("tint", a)
func model(name_: String, box: AABB) -> RefCounted:
	var m := read(name_); var mats: Array[ShaderMaterial] = [mat]; rig = Bones.new(m.bones, mats)
	_near = MeshInstance3D.new(); _near.mesh = m.near; _far = MeshInstance3D.new(); _far.mesh = m.far; _far.visible = false
	for x: MeshInstance3D in [_near, _far]: x.material_override = mat; x.custom_aabb = box; add_child(x)
	return rig
func angry(_v: float) -> void: pass
var _marks := Vector4()
func mark(bits: int) -> void:                                    # 1 burns, 2 slow, 4 frozen, 8 rot
	var v := Vector4(float(bits & 1), float(bits >> 1 & 1), float(bits >> 2 & 1), float(bits >> 3 & 1))
	if v != _marks: _marks = v; mat.set_shader_parameter("mark", v)
func rule(_name: String) -> void: pass
func say(what: String, at: Vector3) -> void: heard.emit(what, (global_transform if is_inside_tree() else transform) * at)
