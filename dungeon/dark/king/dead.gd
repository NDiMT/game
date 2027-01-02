extends "res://dark/king/base.gd"
## One of the dead out of his robe. It drags itself out from under the hem on its hands, looks up once, and is let go: then it lies. roll(way, seconds) starts it; it stays for a while and falls to dust.
var stays := 9.0
var _way := Vector3.ZERO
var _from := Vector3.ZERO
var _long := 2.0
var _t := 0.0
var _late := 0.0
var _over := 0.0                                                # half a turn on to its back while it comes, for some
func _build(id: int) -> void:
	model("dead", AABB(Vector3(-1, -0.4, -1.6), Vector3(2, 1.2, 3.0))); tall = 0.4; mat.set_shader_parameter("maw", 0.0); mat.set_shader_parameter("wick", 0.0); mat.set_shader_parameter("rim", 1.0)
	var pale := 0.9 + 0.35 * seed_; tints({8: Vector3(1.15, 1.22, 1.32) * pale, 9: Vector3(1.15, 1.2, 1.25) * pale, 5: Vector3(1.2, 1.0, 0.9), 12: Vector3(1.2, 1.2, 1.2)}); solid = [["hips", Vector3(0, 0.12, -0.9), Vector3(0, 0.14, 0.4), 0.12]]
	_over = 1.0 if id % 3 == 1 else 0.0
## from where it lies now, `way` metres over the floor, in `seconds`; `late` seconds from now
func roll(way: Vector3, seconds := 2.0, late := 0.0) -> void: _way = way; _from = position; _long = seconds; _late = late; _t = 0.0; visible = late <= 0.0
func step(dt: float) -> void:
	if _late > 0.0:
		_late -= dt; visible = _late <= 0.0
		if not visible: return
		heard.emit("robe", position)
	clock += dt; _t += dt; rig.frame = global_transform if is_inside_tree() else transform
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam: var far := cam.global_position.distance_to(global_position) > 7.0; _far.visible = far; _near.visible = not far
	var u := clampf(_t / _long, 0.0, 1.0); var pulls := 3.0; var p := u * pulls; var i := minf(floorf(p), pulls - 1.0); var f := clampf(p - i, 0.0, 1.0); var go := (i + smoothstep(0.35, 1.0, f)) / pulls             # three pulls, each shorter
	go = 1.0 - pow(1.0 - go, 1.35); position = _from + _way * go; var live := 1.0 - smoothstep(0.92, 1.15, _t / _long); var r := rig; r.rest()
	for m: float in [1.0, -1.0]:
		var s := "l" if m > 0.0 else "r"; var own := fposmod(f + (0.5 if m < 0.0 else 0.0), 1.0); var back := smoothstep(0.35, 1.0, own) - smoothstep(0.0, 0.35, own); r.turn("arm%s1" % s, Vector3(-0.35 * maxf(0.0, -back) * live, (0.55 * (0.5 + 0.5 * back) * live + 0.10 + 0.30 * seed_) * m, 0)); r.turn("arm%s2" % s, Vector3(0.10, -0.75 * (0.5 + 0.5 * back) * live * m, 0))
	var up := live * (0.35 + 0.25 * sin(_t * 5.0)) + 0.5 * exp(-pow((_t / _long - 0.98) / 0.10, 2.0)); r.turn("chest", Vector3(-0.30 * up, 0.10 * sin(p * PI) * live, 0.10 * sin(p * PI) * live)); r.turn("head", Vector3(-0.80 * up + 0.16 * (1.0 - live), 0.55 * (seed_ - 0.5) * (1.0 - live), 0.25 * sin(p * 3.0) * live)); r.turn("legs", Vector3(0, 0.16 * sin(p * PI + 1.0) * live, 0)); r.turn("shin", Vector3(0, 0.12 * sin(p * PI) * live + 0.2 * (seed_ - 0.5), 0))
	if _over > 0.0: var o := smoothstep(0.35, 0.8, u); r.turn("hips", Vector3(0, 0, PI * o)); r.shift("hips", Vector3(0, 0.05 * o + 0.10 * sin(PI * o), 0))
	r.pose(dt, 14.0); var gone := (_t - _long - stays) / 1.6; if gone > 0.0: mat.set_shader_parameter("die", gone)
	if gone >= 1.0: queue_free()
