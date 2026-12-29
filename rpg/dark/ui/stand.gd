extends Node3D
## The hero as others see him: a living person (dark/people/person.gd) with what he wears and holds, by candle light, for the page of the bag (rpg/ui/goods.gd). He stands in the dark under the floor; the camera goes there for as long as the page is open.
##   ready_him(play) once, behind the dark, so that nothing is made when the bag is opened      enter() leave()      at.x where his middle shall be in the picture (pixels of the interface), turn how far he is turned
const Kit := preload("res://dark/ui/kit.gd")
const Person := preload("res://dark/people/person.gd")
const DEEP := Vector3(0, -34.0, 0)
var play: Node
var at := Vector2.ZERO
var turn := 0.35
var n: Node3D
var on := false
var _lamps := []
var _was := Transform3D.IDENTITY; var _fov := 60.0; var _hands := true; var _look := []; var _lift: Variant = 0.0; var _deep: Variant = Vector4.ZERO; var _light: Node; var _t := 0.0; var _tick := -1
func ready_him(play_: Node) -> void:
	play = play_; visible = false; play.look.world.add_child(self); set_process(false); n = Person.new(); add_child(n); n.set_process(false)      # after add_child: becoming ready switches it on
	var m: Dictionary = play.tale.made; var l: Dictionary = m.look.duplicate() if m.get("look") is Dictionary else {"body": m.get("body", "man")}; if not l.has("body"): l.body = m.get("body", "man")
	n.make(l, m.get("wears", "linen")); _dress()
func _held() -> Array:
	var r: RefCounted = play.rules; var o := {}
	for s: String in ["helm", "chest", "hands", "feet"]: o[s] = str(r.entry(int(r.worn[s])).get("id", ""))
	return ["" if play.me.get("fists") else str(r.held().id), o]
func _dress() -> void:
	var now := _held(); if now == _look: return
	_look = now; n.wear(now[1], true); n.arm(now[0]); n.pose(0.0, 0.01)
func enter() -> void:
	var look: Node = play.look; on = true; visible = true; _was = look.cam.transform; _fov = look.fov; _hands = play.me.hands.is_visible(); position = play.me.p + DEEP; play.me.hands.visible = false; turn = 0.35; _light = play.view.light
	for q: Array in [[Vector3(-1.5, 2.1, 1.7), Color(1.0, 0.70, 0.42), 11.0, 7.0], [Vector3(1.9, 1.5, 1.6), Color(0.60, 0.76, 1.0), 4.5, 6.0], [Vector3(1.3, 2.5, -1.6), Color(1.0, 0.55, 0.28), 11.0, 6.0], [Vector3(-1.4, 1.8, -1.6), Color(0.50, 0.68, 1.0), 9.0, 6.0]]: _lamps.append(_light.lamp(position + q[0], q[1], q[2], q[3], false, 0.25, false))
	step(0.0); set_process(true)
func leave() -> void:
	if not on: return
	on = false; n._fresh = 0; visible = false; set_process(false); var look: Node = play.look; play.gaze = null; look.air.set_shader_parameter("lift", _lift); look.air.set_shader_parameter("abyss", _deep); look.cam.transform = _was; look.cam.h_offset = 0.0; look.fov = _fov; look.cam.fov = _fov; if is_instance_valid(play.me.hands): play.me.hands.visible = _hands
	for id: int in _lamps: if is_instance_valid(_light): _light.remove(id)
	_lamps = []
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:                                       # after play has set the camera
	play.me.hands.visible = false; _t += dt; var look: Node = play.look; _dress(); n.rotation.y = turn + 0.06 * sin(_t * 0.5); n.pose(0.0, dt)
	var low: Variant = look.air.get_shader_parameter("lift"); if low != position.y - 9.0: _lift = low; look.air.set_shader_parameter("lift", position.y - 9.0)      # no fog before his feet
	var deep: Variant = look.air.get_shader_parameter("abyss"); if deep is Vector4 and deep.w > 0.0: _deep = deep; look.air.set_shader_parameter("abyss", Vector4.ZERO)      # nor the glow of a chasm
	var a := Kit.art(look); var far := 4.3; var eye := position + Vector3(0, 1.15, far); look.fov = 29.0; look.cam.fov = 29.0; var wide := 2.0 * tan(deg_to_rad(14.5)) * far * a.x / a.y; var off := (at.x / maxf(1.0, a.x) - 0.5) * wide if at.x > 0.0 else 0.0
	look.cam.global_transform = Transform3D(Basis.IDENTITY, eye + Vector3(-off, 0, 0)); look.cam.look_at(position + Vector3(-off, 0.93, 0)); play.gaze = look.cam.global_position
	if play.ticks == _tick: play.view.light.tick(dt, play.gaze)       # the game stands still: nobody else does it
	_tick = play.ticks
