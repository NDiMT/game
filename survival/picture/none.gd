extends Node
## Stands for picture.gd where nothing is drawn (blank=1: tests, tools/day.sh). country, people, creatures and face get null instead and draw nothing.
var hurt := 0.0
var fade := 0.0
var mind := 0.0
var cam: Node3D
func see(_at: Vector3, _yaw: float, _pitch: float, _far: float, _fov := 38.0) -> void: pass
func day(_c: float, _time: RefCounted) -> void: pass
func fires(_l: Array, _w: Array) -> void: pass
func flash(_k: float) -> void: pass
func on_glass(_p: Vector3) -> Vector2: return Vector2.ZERO
func ground_ray(_p: Vector2) -> Array: return [Vector3.UP * 9, Vector3.DOWN]
func stats() -> Dictionary: return {}
func tick(_dt: float) -> void: pass
var tier := 2
func put(_m: Mesh, _b := PackedFloat32Array(), _mat := "thing", _casts := true, _coarse: Mesh = null) -> MultiMeshInstance3D: var n := MultiMeshInstance3D.new(); n.multimesh = MultiMesh.new(); add_child(n); return n
func set_buf(_n: Node, _b: PackedFloat32Array) -> void: pass
func show_(n: Node3D, on: bool) -> void: n.visible = on
func drop(n: Node) -> void: n.queue_free()
func quad() -> Mesh: return QuadMesh.new()
