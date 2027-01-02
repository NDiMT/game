extends "res://dark/hollow/base.gd"
## THE HOLLOW: a dead soldier, sword and shield, the common enemy of a corridor. He shuffles and forgets; then he remembers, all at once.
## how = "" the lunge (point first, far too far) | "chop" (from above, both feet leaving the ground)
var _twitch := 0.0; var _next := 1.3; var _tw := Vector3.ZERO; var _seen := 0.0
func _build(_id: int) -> void:
	tall = 1.72; last = 2.2; model("hollow/hollow"); mat.set_shader_parameter("dye", Color(0.62, 0.20, 0.25)); hang("head", "head", Vector3(0, 0.14, 0.05)); hang("hand", "handr", Vector3(0, -0.08, 0.75)); hang("hilt", "handr", Vector3(0, -0.08, 0.30)); hang("point", "handr", Vector3(0, -0.08, 0.86)); hang("mouth", "head", Vector3(0, 0.05, 0.12))
	solid = [["head", Vector3(0, 1.58, 0.04), Vector3(0, 1.72, 0.02), 0.15], ["chest", Vector3(0, 1.12, 0), Vector3(0, 1.40, 0), 0.18], ["hips", Vector3(0, 0.62, 0), Vector3(0, 0.98, 0), 0.17], ["armr", Vector3(-0.205, 1.42, 0), Vector3(-0.285, 1.15, -0.045), 0.065], ["forer", Vector3(-0.285, 1.15, -0.045), Vector3(-0.285, 0.9, 0.062), 0.055],
		["handr", Vector3(-0.285, 0.88, 0.12), Vector3(-0.285, 0.80, 0.95), 0.022], ["arml", Vector3(0.215, 1.355, 0), Vector3(0.315, 1.06, -0.07), 0.06], ["forel", Vector3(0.36, 1.0, 0.0), Vector3(0.36, 0.66, 0.05), 0.15], ["legr", Vector3(-0.098, 0.93, 0), Vector3(-0.118, 0.505, 0.03), 0.075], ["shinr", Vector3(-0.118, 0.505, 0.03), Vector3(-0.118, 0.06, 0), 0.06], ["legl", Vector3(0.098, 0.93, 0), Vector3(0.118, 0.505, 0.03), 0.075], ["shinl", Vector3(0.118, 0.505, 0.03), Vector3(0.118, 0.06, 0), 0.06]]
	body.scale *= 1.0 + 0.05 * (seed_ - 0.5)

func _stand(k: float) -> void:                                   # tired: bent, the head to one side, the sword's point near the floor, the dead arm hanging
	var b := sin(clock * 1.3 + seed_ * 6.0); var b2 := sin(clock * 0.7 + 1.0)
	rig.shift("hips", Vector3(0.02 * b2 * k, -0.035, 0)); rig.turn("hips", Vector3(0.10, 0.06 * b2 * k, -0.035))
	rig.turn("chest", Vector3(0.24 + 0.022 * b * k, -0.10, 0.07 + 0.02 * b2 * k)); rig.turn("head", Vector3(-0.30 + 0.03 * b, 0.10, 0.13) + _tw * k)
	rig.turn("armr", Vector3(-0.02 + 0.02 * b, 0.0, -0.12)); rig.turn("forer", Vector3(-0.42 + 0.03 * b, 0.1, 0.0)); rig.turn("handr", Vector3(0.98, -0.12, 0.05))
	rig.turn("arml", Vector3(-0.20 + 0.04 * b2, 0.10, 0.10)); rig.turn("forel", Vector3(0.30, 0.55, 0.06 + 0.05 * b2))
	rig.turn("legr", Vector3(-0.17, 0.10, -0.03)); rig.turn("shinr", Vector3(0.22, 0, 0)); rig.turn("legl", Vector3(-0.07, -0.16, 0.05)); rig.turn("shinl", Vector3(0.16, 0, 0))
	_cloth(0.0)
func _cloth(back: float) -> void:                                 # back: how fast he goes
	var a := clock * 2.1 + seed_ * 9.0; rig.turn("coatf", Vector3(-0.16 + 0.03 * sin(a) + back * 0.10, 0, 0)); rig.turn("coatf2", Vector3(0.06 + 0.06 * sin(a - 0.9) + back * 0.35, 0, 0.03 * sin(a * 0.7)))
	rig.turn("coatb", Vector3(-0.20 + 0.03 * sin(a + 1.0) + back * 0.12, 0, 0)); rig.turn("coatb2", Vector3(0.05 + 0.07 * sin(a + 0.1) + back * 0.30, 0, 0.04 * sin(a * 0.8)))

func _act(name_: String, k: float, dt: float) -> void:
	_next -= dt; _twitch = maxf(0.0, _twitch - dt * 5.0)
	if _next <= 0.0: _next = randf_range(0.8, 3.4); _twitch = 1.0; _tw = Vector3(randf_range(-0.25, 0.2), randf_range(-0.7, 0.7), randf_range(-0.55, 0.35)) if _tw.length() < 0.2 or randf() < 0.45 else Vector3.ZERO
	var shake := Vector3(sin(clock * 61.0), sin(clock * 53.0 + 1.0), sin(clock * 71.0 + 2.0)); speed_ = 11.0; rig.rest()
	match name_:
		"walk": _walk(k)
		"wind": speed_ = 9.0 if k < 0.75 else 22.0; _wind(k, shake)
		"strike": speed_ = 60.0; _strike(k)
		"after", "rise": speed_ = 7.0; _after(k)
		"stun": speed_ = 12.0; _stun(k, shake)
		_: _stand(1.0)
	if guard > 0.0 and name_ in ["idle", "walk"]: _shield(smoothstep(0.0, 1.0, guard))
	if _twitch > 0.0 and name_ in ["idle", "walk", "sleep"]: rig.turn("head", shake * 0.10 * _twitch); rig.turn("handr", shake * 0.05 * _twitch); rig.turn("chest", Vector3(0, 0, 0.05 * shake.x * _twitch))
	rig.pose(dt, speed_)
	if is_inside_tree() and (name_ == "strike" or name_ == "wind" and k > 0.97): get_tree().call_group("fx", "arc", self, anchors.hilt.global_position, anchors.point.global_position, Color(1.6, 1.7, 1.8))
var speed_ := 11.0
var guard := 0.0                                                # 0..1, the monster sets it: the shield is up
func _shield(g: float) -> void:                                 # the dead arm is thrown across him by the shoulder; he looks over the rim, the sword waits behind it
	rig.turn("chest", Vector3(0.10, -0.38, -0.05) * g); rig.turn("head", Vector3(-0.06, 0.44, -0.10) * g); rig.shift("hips", Vector3(0, -0.07, 0) * g)
	rig.turn("arml", Vector3(-1.60, 0.0, -0.22) * g); rig.turn("forel", Vector3(-0.75, -1.35, 0.0) * g)
	rig.turn("armr", Vector3(0.45, 0.0, -0.25) * g); rig.turn("forer", Vector3(-0.85, 0, 0) * g); rig.turn("handr", Vector3(-0.35, 0, 0) * g)

func _walk(k: float) -> void:                                   # the right leg carries, the left is dragged after it
	_stand(0.6); var t := k * 1.05 + seed_; var p := fposmod(t, 1.0); var step := sin(p * TAU); var lift := maxf(0.0, sin(p * TAU)); var drag := smoothstep(0.45, 0.9, p) - smoothstep(0.0, 0.42, p)
	rig.turn("legr", Vector3(-0.42 * step - 0.05, 0, 0)); rig.turn("shinr", Vector3(0.55 * lift * (1.0 - p), 0, 0)); rig.turn("legl", Vector3(0.30 - 0.42 * (drag * 0.5 + 0.5) * 1.3, -0.12, 0.03)); rig.turn("shinl", Vector3(0.12 + 0.20 * sin(p * TAU + 2.4), 0, 0))
	rig.shift("hips", Vector3(0.035 * sin(p * TAU + 0.6), -0.030 * absf(cos(p * PI)) - 0.01, 0)); rig.turn("hips", Vector3(0.03, 0.16 * step, 0.08 * sin(p * TAU + 0.5))); rig.turn("chest", Vector3(0.06 + 0.05 * lift, -0.20 * step, -0.10 * sin(p * TAU + 0.5))); rig.turn("head", Vector3(-0.08 * lift, 0.10 * step, 0.06 * sin(p * TAU)))
	rig.turn("armr", Vector3(0.16 * step, 0, 0)); rig.turn("arml", Vector3(-0.30 * sin(p * TAU - 0.9), 0, 0.05)); rig.turn("forel", Vector3(-0.16 * sin(p * TAU - 1.5), 0.2 * step, 0)); _cloth(0.25 + 0.2 * step)

## The wind-up: he sinks, turns the shoulder away, the sword goes far back beside the hip with its point on you; the head stands still. Then a shudder.
func _wind(k: float, shake: Vector3) -> void:
	if how == "chop":
		var u := smoothstep(0.0, 0.8, k); _stand(1.0 - u); var last2 := smoothstep(0.78, 1.0, k); rig.turn("chest", Vector3(-0.34 - 0.10 * last2, 0.42, 0.10) * u); rig.turn("hips", Vector3(-0.10, 0.22, 0) * u); rig.turn("armr", Vector3(-2.35, 0.1, -0.42) * u); rig.turn("forer", Vector3(-0.42 - 0.25 * last2, 0, 0) * u); rig.turn("handr", Vector3(1.05, 0, 0) * u + shake * 0.03 * last2); rig.turn("arml", Vector3(-0.95, 0.1, 0.55) * u); rig.turn("forel", Vector3(-0.5, 0.3, 0) * u); rig.turn("legl", Vector3(-0.55, 0.1, 0.10) * u); rig.turn("shinl", Vector3(0.45, 0, 0) * u); rig.turn("legr", Vector3(0.28, 0, -0.10) * u); rig.turn("shinr", Vector3(0.25, 0, 0) * u); rig.turn("head", Vector3(0.45, -0.2, 0.0) * u + shake * 0.05 * u); rig.shift("hips", Vector3(0, -0.02, -0.10) * u); return
	var u := smoothstep(0.0, 0.62, k); var last_ := smoothstep(0.70, 1.0, k); _stand(1.0 - u)
	rig.shift("hips", Vector3(-0.03, -0.17 - 0.05 * last_, -0.20 - 0.08 * last_) * u); rig.turn("hips", Vector3(0.12, -0.55, 0.04) * u); rig.turn("chest", Vector3(0.26, -0.52, -0.10) * u + shake * 0.030 * last_)
	rig.turn("head", Vector3(-0.60, 0.98, -0.12) * u + shake * 0.07 * last_)
	rig.turn("armr", Vector3(0.95 + 0.2 * last_, 0.10, -0.62) * u); rig.turn("forer", Vector3(-1.25, 0.0, 0.0) * u); rig.turn("handr", Vector3(-0.70, 1.05, 0.0) * u + shake * 0.03 * last_)
	rig.turn("arml", Vector3(-0.62, 0.35, 0.25) * u); rig.turn("forel", Vector3(-0.55, 0.15, 0.1) * u)
	rig.turn("legr", Vector3(0.42, -0.10, -0.12) * u); rig.turn("shinr", Vector3(0.42, 0, 0) * u); rig.turn("legl", Vector3(-0.62, 0.40, 0.05) * u); rig.turn("shinl", Vector3(0.62, 0, 0) * u); _cloth(-0.1 * u)

## Point first, the whole body behind it, one foot dragged through the air: he does not mean to come back from it.
func _strike(k: float) -> void:
	if how == "chop":
		var u := smoothstep(0.0, 0.35, k); rig.turn("chest", Vector3(0.80, -0.30, 0.0) * u); rig.turn("hips", Vector3(0.25, 0, 0) * u); rig.turn("head", Vector3(-0.55, 0.15, 0.1)); rig.turn("armr", Vector3(-2.3 + 1.7 * u, 0.0, 0.1)); rig.turn("forer", Vector3(-0.3, 0, 0)); rig.turn("handr", Vector3(0.35, 0, 0)); rig.turn("legr", Vector3(-0.75, 0, 0) * u); rig.turn("shinr", Vector3(0.75, 0, 0) * u); rig.turn("legl", Vector3(0.45, 0, 0) * u); rig.turn("shinl", Vector3(0.35, 0, 0) * u); rig.turn("arml", Vector3(0.6, 0, 0.5) * u); rig.shift("hips", Vector3(0, -0.12, 0.35) * u); _cloth(1.0 * u); return
	var u := 1.0 - pow(1.0 - minf(1.0, k * 2.6), 3.0); var over := smoothstep(0.35, 1.0, k)
	rig.shift("hips", Vector3(0.0, -0.20 - 0.08 * over, 0.42 + 0.16 * over) * u); rig.turn("hips", Vector3(0.42 + 0.10 * over, 0.42, 0.06) * u); rig.turn("chest", Vector3(0.42 + 0.14 * over, 0.50, 0.12) * u); rig.turn("head", Vector3(-0.98, -0.72, 0.30) * u)
	rig.turn("armr", Vector3(-2.52 - 0.10 * over, -0.50, 0.0) * u); rig.turn("forer", Vector3(-0.06, 0.0, 0.0)); rig.turn("handr", Vector3(1.72 - 0.10 * over, -0.30, 0.0) * u)
	rig.turn("arml", Vector3(1.05, 0.0, 0.62) * u); rig.turn("forel", Vector3(-0.55, 0.2, 0.3) * u)
	rig.turn("legr", Vector3(-1.38, 0.0, -0.05) * u); rig.turn("shinr", Vector3(0.92 + 0.12 * over, 0, 0) * u); rig.turn("legl", Vector3(0.42, -0.45, 0.10) * u); rig.turn("shinl", Vector3(0.24, 0, 0) * u); _cloth(1.5 * u * (1.0 - 0.6 * over))
func _after(k: float) -> void:                                  # hanging over his own sword, then dragged upright by it
	var u := 1.0 - smoothstep(0.35, 1.0, k); _stand(1.0 - u); rig.shift("hips", Vector3(0, -0.20, 0.42) * u); rig.turn("hips", Vector3(0.35, 0.25, 0) * u); rig.turn("chest", Vector3(0.55, 0.20, 0.10) * u); rig.turn("head", Vector3(0.35, -0.2, 0.3) * u); rig.turn("armr", Vector3(-0.75, 0, 0.05) * u); rig.turn("legr", Vector3(-0.95, 0, 0) * u); rig.turn("shinr", Vector3(0.75, 0, 0) * u); rig.turn("legl", Vector3(0.25, 0, 0) * u); rig.turn("shinl", Vector3(0.40, 0, 0) * u)
func _stun(k: float, shake: Vector3) -> void:                      # on one knee, the helmet almost on the floor
	var u := smoothstep(0.0, 0.18, k) * (1.0 - smoothstep(0.85, 1.0, k)); _stand(1.0 - u); rig.shift("hips", Vector3(0, -0.40, -0.05) * u); rig.turn("hips", Vector3(0.12, 0, 0) * u); rig.turn("chest", Vector3(0.45, 0.10, 0.12) * u); rig.turn("head", Vector3(0.45, 0.15, 0.35) * u + shake * 0.03 * u); rig.turn("legr", Vector3(-1.42, 0, 0) * u); rig.turn("shinr", Vector3(1.46, 0, 0) * u); rig.turn("legl", Vector3(0.10, 0, 0) * u); rig.turn("shinl", Vector3(1.45, 0, 0) * u); rig.turn("armr", Vector3(-0.35, 0, -0.1) * u); rig.turn("handr", Vector3(-0.25, 0, 0) * u)

func _dying(k: float, dt: float) -> void:                       # the knees go first, then everything he was fastened together with
	if k < 0.24:
		var u := smoothstep(0.0, 0.24, k); rig.rest(); _stand(1.0 - u); rig.shift("hips", Vector3(0, -0.44, 0.0) * u); rig.turn("chest", Vector3(-0.35, 0.2, 0.25) * u); rig.turn("head", Vector3(-0.55, 0.3, 0.3) * u); rig.turn("legr", Vector3(-0.35, 0.2, 0) * u); rig.turn("shinr", Vector3(1.75, 0, 0) * u); rig.turn("legl", Vector3(-0.30, -0.2, 0) * u); rig.turn("shinl", Vector3(1.70, 0, 0) * u); rig.turn("arml", Vector3(0.3, 0, 0.4) * u); rig.pose(dt, 14.0); return
	if not _apart: _apart = true; rig.part_with(Vector3(0, 0.1, -0.35), 0.75, ["head", "armr", "handr", "arml", "forel", "chest", "legr", "legl", "hips"])
	rig.fall(dt, 0.09); mat.set_shader_parameter("die", clampf((k - 0.55) / 0.45, 0.0, 1.0))
var _apart := false
