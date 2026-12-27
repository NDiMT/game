extends Node3D
## What is left of a friend: skull and jaw, and a piece of what he wore, so that one sees who it was. Origin on the ground under it, looks along +z. Same calls as art/skull.gd: setup(seat) bite()
##   setup(seat, cls): with the class it wears that class's rest; without it (as the game calls it now) the classes go by seat
const Rig := preload("res://dark/hands/rig.gd")
const Look := preload("res://dark/heroes/looks.gd")
const CLASSES := ["knight", "ranger", "mage", "cleric"]
var mat: ShaderMaterial
var cls := "knight"
var rig: RefCounted
var _bite := 0.0
var _t := 0.0
func setup(seat: int, cls_ := "") -> void:
	for c in get_children(): c.queue_free()
	cls = cls_ if cls_ in CLASSES else CLASSES[posmod(seat, 4)]; mat = Look.material(cls); mat.set_shader_parameter("dark_density", 96.0); rig = Rig.new("heroes/skull", mat); var m := MeshInstance3D.new(); m.mesh = rig.mesh; m.material_override = mat; m.custom_aabb = AABB(Vector3(-0.5, -0.1, -0.5), Vector3(1, 0.9, 1)); add_child(m); _pose()
func dress(cls_: String) -> void: if cls_ != cls: setup(0, cls_)
func bite() -> void: _bite = 1.0
func _pose() -> void:
	rig.rest(); for c: String in CLASSES: if c != cls: rig.size(c, Vector3.ONE * 0.0001)
	rig.turn("jaw", Vector3(0.05 + 0.03 * maxf(0.0, sin(_t * 1.3)) + 0.60 * sin(PI * _bite), 0, 0)); rig.turn("skull", Vector3(-0.22 * sin(PI * _bite), 0, 0)); rig.pose(0.0, 0.0)
func _host() -> void:                                            # game/other.gd says only the seat; it knows itself what he was
	var h := get_parent()
	for i in 3:
		if h == null: return
		if "cls" in h and h.cls is String and h.cls in CLASSES: dress(h.cls); return
		h = h.get_parent()
func _notification(what: int) -> void: if what == NOTIFICATION_VISIBILITY_CHANGED and is_inside_tree() and rig and is_visible_in_tree(): _host()
func _process(dt: float) -> void: _t += dt; _bite = maxf(0.0, _bite - dt * 3.5); _pose()
