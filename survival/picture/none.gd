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
