extends "res://dark/king/base.gd"
## His seat, for the room of the King. Stands on the same spot and turned the same way as the King when he sleeps (he sits 1.3 m behind his own middle, and stands before it afterwards).
## Room it takes: x -1.65..1.65, z -2.9..-0.7 behind the spot, 5.3 high: solids() for the walls of a room, shadows() boxes for light.solid, glows() its candles.
const Frame := preload("res://dark/look.gd")
func _build(_id: int) -> void:
	model("throne", AABB(Vector3(-1.8, -0.1, -3.0), Vector3(3.6, 5.8, 2.6))); tall = 5.3; mat.set_shader_parameter("seat", 1.0); mat.set_shader_parameter("maw", 0.0); mat.set_shader_parameter("wick", 0.55); mat.set_shader_parameter("candle", Vector3(0, 4.55, -2.2)); mat.set_shader_parameter("rim", 0.9); mat.set_shader_parameter("dark_density", 48.0)
	tints({0: Vector3(1.0, 1.12, 1.32), 1: Vector3(0.95, 1.08, 1.3), 2: Vector3(0.8, 0.8, 0.85), 3: Vector3(0.95, 0.8, 0.72), 6: Vector3(1.2, 0.85, 0.8), 7: Vector3(1.25, 1.2, 1.1), 11: Vector3(1.0, 0.94, 0.84)})
	rig.rest(); rig.pose(0.016, 0.0); set_process(true)
func step(dt: float) -> void:
	clock += dt; var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam: var far := cam.global_position.distance_to(global_position) > (7.0 if Frame.now and is_instance_valid(Frame.now) and Frame.now.tier == 2 else 12.0); _far.visible = far; _near.visible = not far
func glows() -> Array: var g := global_transform; return [[g * Vector3(0, 4.7, -2.1), Color(1.0, 0.54, 0.20), 11.0, 8.0], [g * Vector3(-1.3, 0.75, -0.8), Color(1.0, 0.52, 0.19), 3.0, 4.0]]
func solids() -> Array: return [AABB(Vector3(-1.65, 0, -2.9), Vector3(3.3, 1.3, 2.1)), AABB(Vector3(-1.3, 0, -2.75), Vector3(2.6, 4.4, 0.6))]        # in its own space
func shadows() -> Array:                                         # Transform3D of a unit cube each, in the world
	var out := []; for b: Array in [[Vector3(0, 0.15, -1.85), Vector3(3.2, 0.3, 1.9)], [Vector3(0, 0.6, -1.66), Vector3(1.6, 0.8, 1.2)], [Vector3(1.1, 0.7, -1.42), Vector3(0.42, 1.2, 1.3)], [Vector3(-1.1, 0.7, -1.42), Vector3(0.42, 1.2, 1.3)], [Vector3(0, 1.7, -2.46), Vector3(1.75, 2.6, 0.25)], [Vector3(0.68, 3.4, -2.52), Vector3(0.3, 1.0, 0.25)], [Vector3(-0.68, 3.4, -2.52), Vector3(0.3, 1.0, 0.25)], [Vector3(0, 4.25, -2.55), Vector3(0.7, 0.5, 0.25)], [Vector3(1.1, 1.7, -2.3), Vector3(0.32, 3.3, 0.32)], [Vector3(-1.1, 1.7, -2.3), Vector3(0.32, 3.3, 0.32)]]: out.append(global_transform * Transform3D(Basis.from_scale(b[1]), b[0]))
	return out
