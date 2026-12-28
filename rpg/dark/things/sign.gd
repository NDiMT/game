extends Node3D
## One window over a door (signs.gd makes it) and the coloured light it lets fall on the floor before the door.
const Glow := preload("res://dark/things/glow.gd")
var mat: ShaderMaterial
var colour := Color.WHITE
var _l: Node
var _id := 0
func _ready() -> void: _l = Glow.of(self); _id = Glow.lamp(_l, global_transform * Vector3(0, 0.45, 0.8), colour, 3.4, 4.6, 0.25, false)
func shut(k: float) -> void: mat.set_shader_parameter("open_", 1.0 - k); Glow.power(_l, _id, 3.4 * (1.0 - k))
func _exit_tree() -> void: Glow.remove(_l, _id)
