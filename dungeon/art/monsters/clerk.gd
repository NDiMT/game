extends "res://art/monsters/base.gd"
## CENSOR, the elite whose kind is "clerk". how: "stamp" or "" = the stamp from above; "forms" = conducts something down onto the floor with the reading hand; "next" = calls the next one in.
var _dent := 0.0
func _build(_id: int) -> void:
	model("clerk", Vector3(1.9, 3.2, 1.9)); tall = 2.2; shadow(0.95); last = 1.6
	hang("head", "head", Vector3(0, 0.75, 0)); hang("mouth", "head", Vector3(0, 0.15, 0.35)); hang("hand", "stamp", Vector3(0, -1.1, 0))
func _act(n: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock; var a := 0.0; var speed := 12.0; var y := 0.0
	r.turn("robe", Vector3(0, 0, 0.018 * sin(t * 1.3))); r.turn("head", Vector3(0, 0, 0.02 * sin(t * 1.1)))
	match n:
		"sleep":                                                          # reads its own page, finds something, strikes it out
			speed = 7.0; var l := fmod(t * 0.35, 1.0); r.turn("head", Vector3(0.55, 0.25 - 0.4 * l, 0)); r.turn("arml1", Vector3(0.0, 0, 0)); r.turn("arml2", Vector3(0.15 - 0.3 * floorf(l * 4.0) / 4.0, -0.25 + 0.5 * fmod(l * 4.0, 1.0), 0)); r.turn("robe", Vector3(0.06, 0, 0))
			if fmod(t, 4.0) > 3.4: r.shift("stamp", Vector3(0, 0.12, 0))
		"idle": r.turn("head", Vector3(0.05, 0.3 * sin(t * 0.8), 0.05 * sin(t * 0.5))); r.turn("arml2", Vector3(-0.1, 0.2 * sin(t * 2.0), 0))
		"walk":                                                          # glides; the stamp knocks on the floor like a stick
			var s := sin(t * 5.0); speed = 20.0; y = 0.03 * absf(s); r.turn("hem", Vector3(-0.05, 0.1 * s, 0.04 * s)); r.turn("robe", Vector3(0.14, 0, -0.03 * s)); r.turn("head", Vector3(-0.08, 0.08 * s, 0)); r.turn("armr1", Vector3(-0.12 - 0.12 * s, 0, 0)); r.shift("stamp", Vector3(0, 0.17 * maxf(0.0, s), 0.1 * s)); r.turn("collar", Vector3(0.05 * s, 0, 0))
		"wind":
			a = k; var q := smoothstep(0.0, 0.45, k); var sh := 0.02 * sin(t * 50.0) * k
			match how:
				"forms": r.turn("arml1", Vector3(-1.9 * q, 0, -0.5 * q)); r.turn("arml2", Vector3(-0.8 * q, 0.6 * q, 0.35 * sin(t * 12.0) * q)); r.turn("robe", Vector3(-0.12 * q, 0, 0)); r.turn("head", Vector3(-0.3 * q, 0, sh)); r.shift("hem", Vector3(0, 0.16 * q, 0)); r.turn("collar", Vector3(-0.2 * q, 0, 0))
				"next": r.turn("head", Vector3(-0.35 * q, 0, 0)); r.shift("jaw", Vector3(0, -0.13 * q, 0)); r.turn("arml1", Vector3(-1.2 * q, -0.4 * q, -0.6 * q)); r.turn("arml2", Vector3(-0.9 * q, 0.5 * sin(t * 9.0) * q, 0)); r.turn("robe", Vector3(-0.1 * q, 0.3 * q, 0)); r.shift("stamp", Vector3(0, 0.2 * absf(sin(t * 9.0)) * q, 0))
				_: var h := Vector3(0.0, 0.0, 1.35) * q; r.turn("armr1", h); r.turn("stamp", (Basis.from_euler(h).inverse() * Basis.from_euler(Vector3(-2.75 * q + sh, 0, 0.25 * q))).get_euler()); r.shift("stamp", Vector3(-0.1, 0.1, 0.0) * q); r.turn("robe", Vector3(-0.2 * q, 0.15 * q, sh)); r.turn("head", Vector3(-0.1 * q, -0.1 * q, 0)); r.turn("collar", Vector3(-0.25 * q, 0, 0)); r.turn("arml1", Vector3(0, 0, -0.35 * q))
		"strike":
			a = 1.0; speed = 45.0
			match how:
				"forms": r.turn("arml1", Vector3(-0.5, 0, -0.3)); r.turn("arml2", Vector3(0.5, 0.2, 0)); r.turn("robe", Vector3(0.25, 0, 0)); r.turn("head", Vector3(0.3, 0, 0))
				"next": r.shift("jaw", Vector3(0, -0.13, 0)); r.turn("robe", Vector3(0.1, 0, 0)); r.turn("arml1", Vector3(-1.4, 0, 0))
				_: r.turn("armr1", Vector3(-0.55, -0.55, -0.1)); r.turn("armr2", Vector3(0.05, 0, 0)); r.turn("stamp", Vector3(0.12, 0, 0)); r.shift("stamp", Vector3(-0.25, -0.12, 0.45)); r.turn("robe", Vector3(0.42, -0.3, 0)); r.turn("head", Vector3(-0.1, 0.2, 0)); r.turn("collar", Vector3(0.3, 0, 0))
		"after":
			var q := 1.0 - smoothstep(0.25, 1.0, k)
			if how in ["", "stamp"]: r.turn("armr1", Vector3(-0.5 * q, -0.5 * q, 0)); r.shift("stamp", Vector3(-0.22, -0.1, 0.4) * q); r.turn("robe", Vector3(0.35 * q, -0.2 * q, 0)); r.turn("head", Vector3(0.1 * q, 0, 0))
			else: r.turn("head", Vector3(0.15 * q, 0, 0.1 * sin(k * 14.0) * q))
		"rise": speed = 40.0; a = 0.5 * (1.0 - k); var q := 1.0 - k; r.size("hem", Vector3(1.0 + 0.25 * q, maxf(0.04, k), 1.0 + 0.25 * q)); r.turn("hem", Vector3(0, 2.0 * q, 0))
		"stun": r.turn("robe", Vector3(-0.1, 0.1 * sin(t * 6.0), 0.12 * sin(t * 7.0))); r.turn("head", Vector3(0.2 * cos(t * 7.0), 0, 0.3 * sin(t * 7.0))); r.shift("jaw", Vector3(0, -0.06, 0)); r.turn("arml1", Vector3(0.3, 0, -0.3))
	r.shift("hem", Vector3(0, y, 0)); r.pose(dt, speed); angry(a * 0.8)
func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("robe", Vector3(-0.12, 0.12, 0)); rig.kick("head", Vector3(-0.35, 0, 0.25)); rig.kick("collar", Vector3(-0.4, 0, 0))
func _dying(k: float) -> void:                                          # there was nobody in the robe
	var r := rig; r.rest(); var q := smoothstep(0.05, 0.55, k); r.size("hem", Vector3(1.0 + 0.35 * q, 1.0 - 0.93 * q, 1.0 + 0.35 * q)); r.turn("robe", Vector3(0.7 * q, 0.5 * q, 0)); r.size("head", Vector3(1, 1.0 / (1.0 - 0.8 * q), 1)); r.shift("head", Vector3(0, 0.0, 0.5 * q)); r.turn("head", Vector3(1.0 * q, 0, 0.6 * q))
	r.turn("arml1", Vector3(-1.2 * q, 0, 0)); r.turn("stamp", Vector3(0, 0, -1.4 * q)); r.pose(get_process_delta_time(), 30.0); angry(0.0); mat.set_shader_parameter("die", bump(k, 0.6, 1.0))
