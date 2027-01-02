extends Node3D
## The hero as others see him, turning slowly, for the hero page of the pause (over.gd): he stands in the dark under the floor, with lamps of his own, and the camera goes there for as long as the page is open.
##   setup(play) leave()   at.x where his middle shall be in the picture (pixels of the interface)
const Kit := preload("res://dark/ui/kit.gd")
const DEEP := Vector3(0, -34.0, 0)
var play: Node
var at := Vector2.ZERO
var n: Node3D
var _lamps := []
var _was := Transform3D.IDENTITY; var _fov := 60.0; var _hands := true; var _t := 0.0; var _look := []; var _lift: Variant = 0.0; var _deep: Variant = Vector4.ZERO
func setup(play_: Node) -> void:
	play = play_; var look: Node = play.look; _was = look.cam.transform; _fov = look.fov; _hands = play.me.hands.is_visible(); look.world.add_child(self); position = play.me.p + DEEP
	n = preload("res://art/hero.gd").new(); add_child(n); n.setup(play.seat(play.link.me), play.cls); play.me.hands.visible = false; _t = 0.35
	for q: Array in [[Vector3(-1.5, 2.5, 2.0), Color(1.0, 0.78, 0.55), 10.0, 7.0], [Vector3(1.9, 1.3, 1.7), Color(0.62, 0.78, 1.0), 3.2, 6.0], [Vector3(1.2, 2.6, -1.7), Color(1.0, 0.55, 0.28), 9.0, 6.0], [Vector3(-1.4, 1.6, -1.6), Color(0.55, 0.72, 1.0), 6.0, 6.0]]: _lamps.append(play.view.light.lamp(position + q[0], q[1], q[2], q[3], false, 0.3, false))
	step(0.0)
func leave() -> void:
	set_process(false)
	var look: Node = play.look; play.gaze = null; look.air.set_shader_parameter("lift", _lift); look.air.set_shader_parameter("abyss", _deep); look.cam.transform = _was; look.cam.h_offset = 0.0; look.fov = _fov; if is_instance_valid(play.me.hands): play.me.hands.visible = _hands
	for id: int in _lamps: if is_instance_valid(play.view): play.view.light.remove(id)
	queue_free()
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:                                       # after play has set the camera
	play.me.hands.visible = false; _t += dt; var look: Node = play.look; var kit: RefCounted = play.me.kit; var worn: Variant = kit.get("worn"); var now := [kit.weapon.id, worn.duplicate() if worn is Dictionary else {}]
	if now != _look:
		_look = now; n.arm(kit.weapon.id); if n.has_method("wear"): n.wear(now[1], true)
	n.rotation.y = _t * 0.55; n.pose(0.0, 0.0, 0.0, dt); if n.has_method("gauge"): n.gauge(0.4)
	var low: Variant = look.air.get_shader_parameter("lift"); if low != position.y - 9.0: _lift = low; look.air.set_shader_parameter("lift", position.y - 9.0)      # no fog before his feet
	var deep: Variant = look.air.get_shader_parameter("abyss"); if deep is Vector4 and deep.w > 0.0: _deep = deep; look.air.set_shader_parameter("abyss", Vector4.ZERO)      # nor the glow of a chasm
	var a := Kit.art(look); var eye := position + Vector3(0, 1.25, 4.1); look.fov = 36.0; look.cam.fov = 36.0; var wide := 2.0 * tan(deg_to_rad(18.0)) * 4.1 * a.x / a.y; var off := (at.x / maxf(1.0, a.x) - 0.5) * wide if at.x > 0.0 else 0.0
	look.cam.global_transform = Transform3D(Basis.IDENTITY, eye + Vector3(-off, 0, 0)); look.cam.look_at(position + Vector3(-off, 0.98, 0)); play.gaze = look.cam.global_position
	if play.look.get_parent() and not play.look.get_parent().is_processing(): play.view.light.tick(dt, play.gaze)      # the game stands still: nobody else does it
