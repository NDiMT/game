extends Node3D
## The place behind the title: the graveyard on the hill, the open grave, the town below and the cathedral under the sky. It is built a little at a time behind the loading page; then the eye breathes, no more.
const View := preload("res://world/view.gd")
const Room := preload("res://world/room.gd")
const Place := preload("res://rpg/place.gd")
const Night := preload("res://dark/sky/sky.gd")
const CLASSES := ["knight", "ranger", "mage", "cleric"]          # dark/ui/front.gd (Dead Party) still asks for them
const WHERE := "graveyard"
static var EYE := [14.5, 18.5, 1.3]                         # cell, cell, height over the ground
static var TO := Vector3(-0.6, 8.3, -30.0)                        # from the eye
static var one: Node3D
var look: Node
var room: Dictionary
var view: Node3D
var place: RefCounted
var up := false
var heroes := []
var who := -1
var _t := 0.0
var _fov := 56.0
static func show_in(look_: Node) -> Node3D:
	if one == null or not is_instance_valid(one): one = load("res://dark/ui/backdrop.gd").new(); one.look = look_; look_.world.add_child(one)
	return one
static func clear() -> void:
	if one and is_instance_valid(one): one.queue_free()
	one = null
func _ready() -> void:
	place = Place.of(WHERE); room = Room.make(place.spec()); view = View.new(); add_child(view); view.setup(room); view.visible = false; _fov = look.fov
	var jobs: Array = view._d._jobs; var n := maxi(0, jobs.size() - 3)
	if place.calls("build"): for j: Callable in place.code.build(view._d, room): jobs.insert(n, j); n += 1
func cast() -> void: pass
func at(_i: int) -> Rect2: return Rect2()
func _process(dt: float) -> void:
	if not up:
		look.fade = 1.0
		if view.step(30000 if look.get("under") else 7000):
			up = true; view.visible = true; view.activate(); Night.dress(view._d, true); Night.hour(view._d, "dusk"); if look.has_method("theme"): look.theme(0)
			look.fade = 1.0
		if not up: return
	_t += dt; var p: Vector3 = place.at([EYE[0], EYE[1]]); var eye := p + Vector3(sin(_t * 0.11) * 0.16, EYE[2] + sin(_t * 0.17) * 0.03, 0); look.cam.look_at_from_position(eye, eye + TO + Vector3(sin(_t * 0.07) * 0.5, 0, 0)); look.fov = 50.0; view.light.tick(dt, eye)
func _exit_tree() -> void: look.fov = _fov
