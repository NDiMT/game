extends RefCounted
## leaf(id): the picture of one door leaf, 1.72 x 2.72 m, origin at the middle of its foot, face to +z (its hinge is the business of the one who hangs it).   bars(): the portcullis that comes down before it
const Look := preload("res://dark/look.gd")
const Mesh_ := preload("res://dark/arms/mesh.gd")
static var _kept := {}
static func relief(name: String, grain := 56.0) -> ShaderMaterial:
	if not _kept.has(name): var m := Look.shader("things/relief"); m.set_shader_parameter("pic", ImageTexture.create_from_image(preload("res://dark/light.gd").picture("res://dark/things/tex/%s.png.bin" % name))); m.set_shader_parameter("dark_density", grain); _kept[name] = m
	return _kept[name]
static func slab(w: float, h: float, z: float, mat: Material, back: Material, edge: Material) -> Node3D:
	var o := Node3D.new(); var q := QuadMesh.new(); q.size = Vector2(w, h); q.center_offset = Vector3(0, h * 0.5, z); var a := MeshInstance3D.new(); a.mesh = q; a.material_override = mat; o.add_child(a)
	if back: var b := MeshInstance3D.new(); b.mesh = q; b.material_override = back; b.rotation.y = PI; o.add_child(b)
	if edge: var c := MeshInstance3D.new(); var x := BoxMesh.new(); x.size = Vector3(w - 0.004, h - 0.004, z * 2.0 - 0.004); c.mesh = x; c.position.y = h * 0.5; c.material_override = edge; o.add_child(c)
	return o
class Leaf extends Node3D:                                     # only the side that looks at the eye is drawn, and its edge only while it swings: one draw instead of three
	func side(eye: Vector3, swings: bool) -> void:
		var z := to_local(eye).z; get_child(0).visible = z > -0.1; get_child(1).visible = z < 0.1; get_child(2).visible = swings or absf(z) < 0.5
static func leaf(_id := 0) -> Node3D:
	if not _kept.has("wood"): var m := Look.shader("plain"); m.set_shader_parameter("id", 2.0); m.set_shader_parameter("dark_density", 56.0); _kept.wood = m
	var o := slab(1.72, 2.72, 0.055, relief("door"), relief("door_back"), _kept.wood); o.set_script(Leaf); return o
static func bars() -> Node3D:
	if not _kept.has("bars"): var m := Look.shader("things/thing"); m.set_shader_parameter("dark_density", 56.0); _kept.bars = m
	var n := MeshInstance3D.new(); n.mesh = Mesh_.mesh("things/bars"); n.material_override = _kept.bars; return n
