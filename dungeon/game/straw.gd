extends Node3D
## The straw man in the start room: somebody to try the shield on. He swings slowly at whoever carries one and stands before him, and it never hurts. Every machine has its own.
##   setup(play, p, yaw)   tick(dt)   coming() s until his blow falls, INF = none   hit(push, n) he has been struck: push 0..2
const BESIDE := 3.3                                            # m: so near he begins
const WIND := 1.25
var play: Node
var p := Vector3.ZERO
var home := 0.0                                                # his yaw as a figure
var state := "rest"
var t := 0.0
var struck := 0                                                # blows of a sword he has had: they light notches too
var blocked := 0                                               # blows that ended on the shield, for lessons and tests
var _lean := Vector3.ZERO                                      # how far he is pushed over
var _lv := Vector3.ZERO
var _pivot: Node3D
var _arm: Node3D
var _club: Node3D

func setup(play_: Node, p_: Vector3, yaw: float) -> void:
	play = play_; p = p_; position = p; home = yaw; rotation.y = yaw
	if play.bare: return
	_pivot = Node3D.new(); add_child(_pivot)
	if not load("res://core/look.gd").dark: return
	var b: Node3D = load("res://dark/magic/shape.gd").body("magic/decoy", Color(0.46, 0.34, 0.12)); _pivot.add_child(b)
	_arm = Node3D.new(); _arm.position = Vector3(-0.42, 1.28, 0.10); _pivot.add_child(_arm); _club = load("res://dark/hands/arm.gd").new(); _arm.add_child(_club); _club.setup("w:mace:-:0", 0); _club.position = Vector3(0, 0.12, 0)
func _forward() -> Vector3: return Vector3(sin(rotation.y), 0, cos(rotation.y))
func _shield() -> bool: return play.cls == "knight" and play.me.alive() and not play.me.kit.has("secondsword")
func coming() -> float: return WIND - t if state == "wind" and p.distance_to(play.me.p) < BESIDE + 0.4 else INF

func tick(dt: float) -> void:
	t += dt; var d: Vector3 = play.me.p - p; d.y = 0; var far := d.length(); var near := far < BESIDE and _shield()
	if state != "reel" and far < 6.0: rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), minf(1.0, dt * 3.0))
	match state:
		"rest": if near and t > 1.0 and _lean.length() < 0.15: state = "wind"; t = 0.0
		"wind":
			if t >= WIND: state = "after"; t = 0.0; _falls(d, far)
		"after": if t > 0.55: state = "rest"; t = 0.0
		"reel": if t > 1.6: state = "rest"; t = 0.0
	_lv += (-_lean * 46.0 - _lv * 3.6) * minf(dt, 0.04); _lean += _lv * minf(dt, 0.04); _lean = _lean.limit_length(1.35)
	if _pivot: _pivot.rotation = Vector3(_lean.z, 0, -_lean.x) + Vector3(0, 0, 0.012 * sin(t * 1.7))
	if _arm:
		var a := 0.55                                                     # hangs forward and low
		match state:
			"wind": a = lerpf(0.55, -1.25, smoothstep(0.0, 0.55, t / WIND)) if t < WIND * 0.88 else lerpf(-1.25, 1.35, smoothstep(0.88, 1.0, t / WIND))
			"after": a = lerpf(1.35, 0.55, smoothstep(0.2, 1.0, t / 0.55))
			"reel": a = -0.9 + 0.35 * sin(t * 7.0) * maxf(0.0, 1.0 - t)
		_arm.rotation = Vector3(a, 0, 0.12); _club.pose(dt)
func _falls(d: Vector3, far: float) -> void:
	if not play.me.alive() or far > BESIDE + 0.2 or not _shield(): return
	var had: int = play.me.arts.parried
	if play.me.arts.block(p + Vector3.UP * 1.2, null, {}, 0.0):
		blocked += 1; play.me.warded = true
		if play.me.arts.parried > had: state = "reel"; t = 0.0; hit(1.1, false)
	elif not play.me.safe_now(): play.me.arts.soft = 1.0; play.me.shake(0.5); play.me.push(d.normalized() * 2.5); play.feel.emit("block", 0.5)      # it hurts nobody
func hit(push: float, mine := true) -> void:                      # from where I stand
	var d: Vector3 = p - play.me.p; d.y = 0; d = d.normalized().rotated(Vector3.UP, -rotation.y); _lv += Vector3(d.x, 0, d.z) * push * 7.0
	if mine: struck += 1; play.flash("hit", p + Vector3.UP * 1.2, p + Vector3.UP * 1.2 - _forward(), 1.0); play.feel.emit("hit", minf(1.0, 0.3 + push * 0.4))
	if push > 0.9: state = "reel"; t = 0.0
