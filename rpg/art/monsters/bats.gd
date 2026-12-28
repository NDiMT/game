extends "res://art/monsters/base.gd"
## BATS: one of them for each monster, fat and grey or pale and mostly ears. The origin is under its feet, its middle 0.45 m higher; the game carries it through the air
## and says how high it is (fly, metres), so that its shadow stays on the floor. Sleeps hanging from nothing in particular.
var fly := 1.25
var _low := 0.0
func _build(id: int) -> void:
	var pale := id % 2 == 1
	model("bat_pale" if pale else "bat_fat", Vector3(1.2, 1.2, 1.2)); tall = 0.95; shadow(0.4); last = 0.8; mat.set_shader_parameter("thin", 1.0)
	hang("head", "body", Vector3(0, 0.4, 0)); hang("mouth", "jaw", Vector3(0, 0, 0.12)); anchors["hand"] = anchors.mouth
func _flap(phase: float, wide := 1.0, lift := 0.0, back := 0.0) -> void:
	var a := sin(phase); var b := sin(phase - 1.0)
	for s in [["l", 1.0], ["r", -1.0]]:
		rig.turn("wing" + s[0], Vector3(0, (0.15 * cos(phase) + back) * s[1], (lift + 0.75 * a * wide) * s[1])); rig.turn("tip" + s[0], Vector3(0, back * 1.2 * s[1], (0.55 * b * wide - 0.1) * s[1]))
func _act(n: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock * (1.0 + 0.25 * seed_); var a := 0.0; var speed := 40.0; var p := Vector3(0, 0.45, 0); var tilt := Vector3.ZERO
	match n:
		"sleep":                                                          # upside down, wrapped in its own wings; one ear listens
			speed = 8.0; tilt = Vector3(0.06 * sin(t), 0, PI); p.y = 0.62; _flap(0.0, 0.0, -1.0, 0.55); r.turn("tipl", Vector3(0, 1.0, -0.7)); r.turn("tipr", Vector3(0, -1.0, 0.7))
			r.turn("earl", Vector3(0, 0, -0.35 * maxf(0, sin(t * 3.0)) * maxf(0, sin(t * 0.7)))); r.size("body", Vector3.ONE * (1.0 + 0.03 * sin(t * 2.0)))
		"idle", "walk":
			var f := t * (17.0 if n == "walk" else 14.0); _flap(f); p.y += -0.07 * sin(f - 0.6) + 0.06 * sin(t * 1.7); p.x = 0.06 * sin(t * 2.3)
			tilt = Vector3(0.4 if n == "walk" else 0.08, 0.1 * sin(t * 1.3), 0.12 * sin(t * 2.3)); r.turn("jaw", Vector3(0.15 + 0.2 * maxf(0, sin(t * 3.1)), 0, 0)); r.turn("earl", Vector3(-0.2, 0, 0.1 * sin(f))); r.turn("earr", Vector3(-0.2, 0, -0.1 * sin(f)))
		"wind":                                                          # rises, spreads as wide as it can, shrieks
			a = k; var q := smoothstep(0.0, 0.5, k); _flap(t * 34.0, 0.16, 0.5 * q, -0.5 * q); p.y += 0.3 * q; tilt = Vector3(-0.55 * q, 0, 0.05 * sin(t * 50.0)); r.turn("jaw", Vector3(0.75 * q, 0, 0)); r.size("body", Vector3.ONE * (1.0 + 0.18 * q))
			r.turn("earl", Vector3(-0.6 * q, 0, -0.3 * q)); r.turn("earr", Vector3(-0.6 * q, 0, 0.3 * q))
		"strike":                                                        # an arrow with teeth
			a = 1.0; _flap(0.0, 0.0, -0.25, 1.05); r.turn("tipl", Vector3(0, 0.5, 0)); r.turn("tipr", Vector3(0, -0.5, 0)); tilt = Vector3(0.95 - 1.1 * k, 0, 1.4 * sin(PI * k) * (1.0 if seed_ > 0.5 else -1.0)); r.turn("jaw", Vector3(0.8, 0, 0)); r.turn("earl", Vector3(-1.0, 0, 0)); r.turn("earr", Vector3(-1.0, 0, 0))
		"after": _flap(t * 26.0, 1.15); p.y += -0.12 * (1.0 - k); tilt = Vector3(-0.35 * (1.0 - k), 0, 0)
		"rise": _flap(t * 30.0, 1.0); p.y += 1.6 * pow(1.0 - k, 2.0); tilt = Vector3(0, TAU * (1.0 - k), 0); r.size("body", Vector3.ONE * (0.2 + 0.8 * k)); a = 0.5 * (1.0 - k)
		"stun": _flap(t * 9.0, 0.5, -0.3); tilt = Vector3(0.3 * sin(t * 8.0), t * 5.0, 0.4); p.y -= 0.15
	r.shift("body", p); r.turn("body", tilt); r.size("body", Vector3.ONE * 1.2)                                  # a little more than life, to be seen from afar
	if n == "sleep" or n == "strike" or n == "rise" or n == "stun": r.settle("body")
	r.pose(dt, speed); angry(a)
	if _shadow: _shadow.position.y = 0.03 - fly
func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("wingl", Vector3(0, 0, 1.0)); rig.kick("wingr", Vector3(0, 0, -1.0))
func _dying(k: float) -> void:                                          # wings up, down it goes like a wet glove
	var r := rig; r.rest(); _flap(k * 50.0, 0.12, 1.1); r.turn("body", Vector3(1.2 * k, 9.0 * k, 0.6)); var d := get_process_delta_time(); _low += d
	r.shift("body", Vector3(0, maxf(0.45 - 6.0 * _low * _low, 0.12 - fly), 0)); r.settle("body"); r.pose(d, 40.0); mat.set_shader_parameter("die", bump(k, 0.55, 1.0)); angry(0.0)
