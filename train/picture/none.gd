extends Node
## Stands for picture.gd where nothing is drawn (blank=1: bots, tests). Whoever draws asks game.pic: it is null then.
var hurt := 0.0
var fade := 0.0
var t := 0.0
var bend := 0.0
var tier := 2
var cam := Node3D.new()
var size := Vector2i(844, 390)
func see(_at: Vector3, _yaw: float, _pitch: float, _far: float, _fov := 38.0) -> void: pass
func day(_h: float, _g := 0.0, _d := 0.0) -> void: pass
func land(o: Dictionary) -> void: bend = o.get("bend", 0.0)
func fires(_l: Array) -> void: pass
func on_glass(_p: Vector3) -> Vector2: return Vector2.ZERO
func at_height(_p: Vector2, _y: float) -> Vector3: return Vector3.ZERO
func step(v: Vector3) -> Vector3: return v
func stats() -> Dictionary: return {}
func tick(_dt: float) -> void: pass
func run(dt: float) -> void: t += dt
func flush() -> void: pass
