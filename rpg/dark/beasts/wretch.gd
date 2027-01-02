extends "res://dark/beasts/horde.gd"
## THE WRETCH (bats). One of a swarm. Asleep (sleep, hang) it is a wrapped thing under the vault, head down, a mesh of its own; awake it flaps, and before it dives it stands in the air, wings up, feet drawn in, mouth open. It comes feet first and bites after.
## The game carries it and says how high (fly). The origin is under its feet, its middle .45 higher; hanging, its feet are .9 above the origin.
var _hang_n: MeshInstance3D; var _hang_f: MeshInstance3D
var _rig2: RefCounted
var _open := 1.0                                                 # 0 wrapped .. 1 awake
var _asleep := false
var _phase := 0.0
var _fall := 0.0
var _drop := 0.0
func _build(id: int) -> void:
	var t: float = [1.0, 0.82, 1.12][id % 3]
	paint([Vector3(0.018, 0.020, 0.036), Vector3(0.056, 0.060, 0.088), Vector3(0.130, 0.148, 0.190), Vector3(0.255, 0.292, 0.345), Vector3(0.430, 0.480, 0.530)], Vector3(t, t, t))
	tints({12: Vector3(0.5, 0.5, 0.55), 14: Vector3(1.0, 0.55, 0.25)}); put("cloth2", Vector3(0.42, 0.36, 0.40)); put("rim", 1.5); put("thin_", Vector3(0.14, 0.009, 0.030)); put("veins", 0.6)
	var room := AABB(Vector3(-1.5, -0.8, -1.5), Vector3(3.0, 2.8, 3.0)); model("wretch_hang", room); _rig2 = rig; _hang_n = _near; _hang_f = _far; model("wretch", room); tall = 0.95; last = 1.5; beat = [0.55, 0.5]; fly = 1.25; _phase = seed_ * TAU
	solid = [["chest", Vector3(0, 0.45, -0.02), Vector3(0, 0.62, 0), 0.075], ["head", Vector3(0, 0.76, 0.06), Vector3(0, 0.80, 0.09), 0.075]]
	for b: String in ["lw1", "lw2", "rw1", "rw2"]: var n: int = rig.names[b]; solid.append([b, rig.joint[n], rig.tip[n], 0.07])
	for b: String in ["lw4", "rw4"]: var n: int = rig.names[b]; solid.append([b, rig.joint[n], rig.tip[n], 0.13])
	hang("head", "head", Vector3(0, 0.2, 0.05)); hang("mouth", "head", Vector3(0, 0.0, 0.16)); anchors["hand"] = anchors.mouth
## one beat: a = where in it, wide = how far, lift = added height, back = swept back (+) or forward (-), fold = drawn in 0..1
func _wings(a: float, wide: float, lift := 0.0, back := 0.0, fold := 0.0) -> void:
	var u := sin(a); var v := sin(a - 0.9); var w := sin(a - 1.7)
	for q: Array in [["l", 1.0], ["r", -1.0]]:
		var d: float = q[1]; var s: String = q[0]
		rig.turn(s + "w1", Vector3(0, (back + 0.30 * cos(a) * wide + 0.5 * fold) * d, (lift + 0.72 * u * wide - 0.55 * fold) * d)); rig.turn(s + "w2", Vector3(0, (back * 0.8 + 0.9 * fold) * d, (0.42 * v * wide - 0.12 + 0.95 * fold) * d))
		rig.turn(s + "w3", Vector3(0, (back * 0.5 + 0.5 * fold) * d, (0.40 * w * wide - 1.05 * fold) * d)); rig.turn(s + "w4", Vector3(0.12 * v * wide, (back * 0.4 - 0.15 * cos(a) * wide) * d, (0.32 * w * wide + 0.55 * fold) * d))
func _legs(up: float, kick := 0.0, sway := 0.0) -> void:
	for q: Array in [["ll", 1.0], ["rl", -1.0]]: rig.turn(str(q[0]) + "1", Vector3(-up + sway * float(q[1]), 0, 0.05 * float(q[1]))); rig.turn(str(q[0]) + "2", Vector3(1.1 * up - kick, 0, 0))
func _act(s: String, k: float, dt: float) -> void:
	var sleeping := s == "sleep" or s == "hang"
	if sleeping: _open = maxf(0.0, _open - dt * 3.0)
	else: _open = 1.0 if s == "rise" else minf(1.0, _open + dt * 3.6)
	var wrapped := _open <= 0.0 or (sleeping and _open < 0.4); _asleep = wrapped
	if wrapped: _hanging(dt); return
	var r := rig; r.rest(); var t := clock * (1.0 + 0.2 * seed_); var a := 0.0; var speed := 40.0; var p := Vector3.ZERO; var tilt := Vector3.ZERO; var jaw := -0.10
	match s:
		"idle", "walk", "sleep", "hang", "open":
			var go := s == "walk"; _phase += dt * (15.0 if go else 12.5); var f := _phase; _wings(f, 1.0, 0.10, 0.05); p = Vector3(0.05 * sin(t * 2.3), -0.075 * sin(f - 0.7) + 0.05 * sin(t * 1.7), 0); tilt = Vector3(0.62 if go else 0.18, 0.10 * sin(t * 1.3), 0.12 * sin(t * 2.3)); _legs(-0.35 if go else 0.25, 0.0, 0.18 * sin(t * 3.0))
			r.turn("head", Vector3(-0.55 if go else -0.12, 0.25 * sin(t * 1.1), 0.18 * sin(t * 1.7))); r.turn("chest", Vector3(0.05 * sin(f - 1.0), 0, 0)); jaw = 0.10 + 0.12 * sin(t * 3.1)
		"wind":
			a = k; var u := smoothstep(0.0, 0.5, k); var e := smoothstep(0.55, 1.0, k); _phase += dt * lerpf(14.0, 40.0, u); _wings(_phase, lerpf(1.0, 0.08, u), 0.85 * u + 0.10 * e, 0.10 * u + 0.12 * e, -0.22 * u); p = Vector3(0, 0.22 * u + 0.05 * e, -0.14 * u); tilt = Vector3(-0.42 * u - 0.10 * e, 0, 0.03 * sin(t * 60.0) * e)
			_legs(1.15 * u, 0.2 * u); r.turn("chest", Vector3(-0.18 * u, 0, 0)); r.turn("head", Vector3(0.22 * u, 0, 0.08 * sin(t * 50.0) * u)); jaw = lerpf(0.0, 0.46, u)
		"strike":
			a = 1.0; var u := smoothstep(0.0, 0.22, k); var bite := smoothstep(0.42, 0.62, k); var side := 0.35 * (1.0 if seed_ > 0.5 else -1.0) * sin(PI * k); _wings(0.0, 0.0, lerpf(0.75, 0.35, bite), lerpf(0.85, 0.55, bite), 0.25 * u); tilt = Vector3(lerpf(-0.95, 0.75, bite), 0, side); p = Vector3(0, 0.05 - 0.08 * bite, 0.10 * u)
			_legs(lerpf(0.85, -0.5, bite), lerpf(0.75, 0.0, bite)); r.turn("chest", Vector3(0.15 * (1.0 - bite), 0, 0)); r.turn("head", Vector3(lerpf(0.75, -0.75, bite), 0, 0)); jaw = lerpf(0.5, -0.20, smoothstep(0.58, 0.70, k))
		"after": _phase += dt * 24.0; var u := 1.0 - k; _wings(_phase, 1.15, 0.15 * u, 0.0); p = Vector3(0, -0.12 * u, 0); tilt = Vector3(-0.35 * u, 0, 0.2 * u * sin(t * 12.0)); _legs(0.4 * u); r.turn("head", Vector3(0.1, 0, 0.3 * u * sin(t * 14.0)))
		"rise": _phase += dt * 20.0; var u := smoothstep(0.0, 0.8, k); _wings(_phase, u, -0.2 * (1.0 - u), 0.2 * (1.0 - u), 1.0 - u); p = Vector3(0, 1.3 * pow(1.0 - k, 2.0), 0); tilt = Vector3(0, TAU * (1.0 - u), 0); _legs(0.9 * (1.0 - u)); jaw = 0.3 * u; put("die", 0.6 * (1.0 - smoothstep(0.0, 0.35, k)))
		"stun": _phase += dt * 9.0; _wings(_phase, 0.45, -0.35, 0.2, 0.2); tilt = Vector3(0.3 * sin(t * 8.0), t * 4.0, 0.35); p.y = -0.18; _legs(-0.1, 0.0, 0.4 * sin(t * 7.0)); r.turn("head", Vector3(0.5, 0.4 * sin(t * 9.0), 0.4)); jaw = 0.25
	if _open < 1.0:                                                 # it lets go of the vault, turns over and opens
		var c := 1.0 - _open; tilt.x += PI * c; p.y += 0.12 * c; r.rest(); _wings(_phase, 0.4 * _open, 0.0, 0.1, c); _legs(-0.1); speed = 60.0; jaw = 0.4 * _open
	r.shift("root", p); r.turn("root", tilt); r.turn("jaw", Vector3(jaw, 0, 0.05)); _show(false); r.pose(dt, speed); angry(a)
func _hanging(dt: float) -> void:
	var r := _rig2; var t := clock * 0.9 + seed_ * 9.0; r.rest(); var sw := 0.045 * sin(t * 0.9) + 0.02 * sin(t * 2.1); var br := sin(t * 1.5); var start := maxf(0.0, sin(t * 0.37) - 0.93) * 12.0
	r.turn("top", Vector3(0.03 * sin(t * 0.7), 0.25 * sin(t * 0.31), sw)); r.turn("mid", Vector3(0.02 * br, 0, sw * 0.6)); r.size("mid", Vector3(1.0 + 0.022 * br, 1.0, 1.0 + 0.022 * br)); r.turn("head", Vector3(0.05 * br, 0.5 * sin(t * 0.43) * minf(1.0, start), 0.10 * sin(t * 0.6) + 0.05 * start * sin(t * 40.0)))
	_show(true); r.pose(dt, 8.0); angry(0.0)
func _show(wrapped: bool) -> void:
	var far := _far.visible if _far.visible != _near.visible else false
	_hang_n.visible = wrapped and not far; _hang_f.visible = wrapped and far
	if wrapped: _near.visible = false; _far.visible = false
func capsules() -> Array:
	if not _asleep: return super()
	var g := global_transform * (_rig2.all[1] as Transform3D); var j: Vector3 = _rig2.joint[1]; var at_ := func(y: float) -> Vector3: return g * (Vector3(0, y, 0) - j)
	return [[at_.call(0.25), at_.call(0.45), 0.15 * scale.x], [at_.call(0.45), at_.call(0.78), 0.07 * scale.x], [at_.call(0.06), at_.call(0.16), 0.08 * scale.x]]
func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("lw1", Vector3(0, 0, 0.9)); rig.kick("rw1", Vector3(0, 0, -0.9)); rig.kick("head", Vector3(-0.6, 0.3, 0.3)); _open = 1.0
func _dying(k: float) -> void:                                   # the wings stop; it comes down like a wet coat and lies on them
	if _asleep: _asleep = false; _open = 1.0
	var r := rig; r.rest(); _fall += dt_; _drop = minf(fly, _drop + 9.0 * _fall * dt_); var down := 1.0 if _drop >= fly - 0.01 else 0.0; var u := smoothstep(0.0, 0.25, k)
	_wings(0.0, 0.0, lerpf(1.0 * (1.0 - down), 0.15, down), lerpf(0.4, -0.1, down), 0.15); r.shift("root", Vector3(0, -_drop - 0.30 * down, 0)); r.turn("root", Vector3(lerpf(0.6 * u, 1.45, down), 2.2 * minf(_fall, 0.45), 0.25)); _legs(0.2, 0.0, 0.3); r.turn("head", Vector3(-0.35, 0.5 * down, 0.4)); r.turn("jaw", Vector3(0.35, 0, 0)); _show(false)
	r.pose(dt_, 26.0); put("die", smoothstep(0.55, 1.0, k)); angry(0.0)
