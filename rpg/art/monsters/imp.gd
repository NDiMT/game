extends "res://art/monsters/base.gd"
## IMP. Creeps, snatches, runs. loot(0..1) fills the sack; how = "flee": runs with the sack in both arms and does not look back.
var _full := 0.0
var _seen := 0.0
var _gone := false
func _build(_id: int) -> void:
	model("imp", Vector3(1.3, 1.7, 1.3)); tall = 1.4; shadow(0.5); last = 1.4
	hang("head", "head", Vector3(0, 0.45, 0)); hang("mouth", "jaw", Vector3(0, -0.03, 0.2)); hang("hand", "hand", Vector3(0, 0.02, 0.12))
func loot(v: float) -> void: _full = v
func _legs(l: float, r_: float, bl := 0.0, br := 0.0) -> void:
	rig.turn("legl1", Vector3(-l, 0, 0)); rig.turn("legl2", Vector3(bl, 0, 0)); rig.turn("legr1", Vector3(-r_, 0, 0)); rig.turn("legr2", Vector3(br, 0, 0))
func _act(n: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock; var a := 0.0; var speed := 16.0; var y := 0.012 * sin(t * 2.1); _seen = move_toward(_seen, _full, dt * 2.0)
	r.size("sack", Vector3.ONE * (0.82 + 0.42 * _seen)); r.turn("earl", Vector3(0, 0, 0.12 * maxf(0, sin(t * 2.3)))); r.turn("earr", Vector3(0, 0, -0.12 * maxf(0, sin(t * 1.9 + 1.0))))
	match n:
		"sleep":                                                          # sits on the floor and counts what it has, on its fingers
			speed = 9.0; y = -0.2; _legs(0.75, 0.75, -0.2, -0.2); var c := t * 2.4; r.turn("chest", Vector3(0.12, 0, 0)); r.turn("armr1", Vector3(-0.45, 0.35, 0)); r.turn("armr2", Vector3(-0.5, 0.5, 0)); r.turn("hand", Vector3(-0.5 + 0.35 * absf(sin(c)), 0, 0.5 * sin(c * 0.5)))
			r.turn("head", Vector3(0.28 + 0.06 * sin(c * 2.0), -0.3, 0.1 * sin(c * 0.5))); r.turn("jaw", Vector3(0.12 * absf(sin(c)), 0, 0))
		"idle":
			r.turn("head", Vector3(0, 0.45 * sin(t * 0.9), 0.12 * sin(t * 0.8))); r.turn("hand", Vector3(0.3 * sin(t * 5.0), 0, 0)); r.turn("armr1", Vector3(-0.2, 0, 0.1 * sin(t * 1.3))); r.turn("chest", Vector3(0.1, 0.1 * sin(t * 0.9), 0)); _legs(0.05, -0.1)
		"walk":
			var g := t * (15.0 if how == "flee" else 12.0); var s := sin(g); var c := cos(g); speed = 40.0; y = 0.07 * absf(c) - 0.02
			_legs(0.85 * s, -0.85 * s, 0.9 * maxf(0, c), 0.9 * maxf(0, -c)); r.turn("chest", Vector3(0.32, 0.18 * s, 0)); r.turn("head", Vector3(-0.3, -0.18 * s, 0.1 * c)); r.turn("sack", Vector3(0.12 * absf(c), 0, 0.14 * s)); r.turn("jaw", Vector3(0.1 + 0.1 * absf(s), 0, 0))
			r.turn("armr1", Vector3(-0.3 - 0.5 * s, 0, -0.2)); r.turn("earl", Vector3(0, 0.6, 0)); r.turn("earr", Vector3(0, -0.6, 0))
			if how == "flee": r.turn("armr1", Vector3(-1.0, 0, -1.3)); r.turn("armr2", Vector3(-0.8, 0, 0)); r.turn("head", Vector3(-0.1, 0.5 * sin(t * 2.0), 0))
		"wind":                                                          # low, the taking hand drawn back and opened wide
			a = k; var q := smoothstep(0.0, 0.4, k); y = -0.14 * q; _legs(0.35 * q, 0.35 * q, 0.1, 0.1); r.turn("chest", Vector3(0.25 * q, -0.55 * q, 0)); r.turn("head", Vector3(-0.3 * q, 0.5 * q, 0.15 * sin(t * 30.0) * k)); r.turn("jaw", Vector3(0.45 * q, 0, 0))
			r.turn("armr1", Vector3(0.9 * q, 0, -0.7 * q)); r.turn("armr2", Vector3(-0.9 * q, 0, 0)); r.turn("hand", Vector3(-0.9 * q, 0, 0)); r.size("hand", Vector3.ONE * (1.0 + 0.5 * q)); r.turn("earl", Vector3(0, -0.3 * q, 0.5 * q)); r.turn("earr", Vector3(0, 0.3 * q, -0.5 * q))
		"strike":
			a = 1.0; speed = 45.0; y = 0.1 * sin(PI * k); _legs(-0.8, 0.9, 0.6, 0.0); r.turn("chest", Vector3(0.35, 0.6, 0)); r.turn("head", Vector3(-0.3, -0.5, 0)); r.turn("jaw", Vector3(0.6, 0, 0)); r.turn("armr1", Vector3(-1.1, 0.45, 0)); r.turn("armr2", Vector3(0.55, 0, 0)); r.turn("hand", Vector3(1.1 * k, 0, 0)); r.size("hand", Vector3.ONE * 1.5)
		"after": var q := 1.0 - k; r.turn("chest", Vector3(0.1, -0.3 * q, 0)); r.turn("armr1", Vector3(-0.6 * q, 0, -0.6 * q)); r.turn("armr2", Vector3(-1.2 * q, 0, 0)); r.turn("head", Vector3(0.1 * sin(k * 30.0) * q, 0.3 * q, 0)); r.turn("jaw", Vector3(0.25 * absf(sin(k * 20.0)), 0, 0))
		"rise": speed = 40.0; a = 0.5 * (1.0 - k); y = -1.0 * pow(1.0 - k, 2.0) + 0.35 * sin(PI * k); r.turn("hips", Vector3(0, 6.0 * (1.0 - k), 0)); _legs(0.8 * (1.0 - k), 0.8 * (1.0 - k)); r.turn("armr1", Vector3(-1.5 * (1.0 - k), 0, 0))
		"stun": r.turn("head", Vector3(0.25 * sin(t * 9.0), 0.3 * cos(t * 9.0), 0)); r.turn("chest", Vector3(-0.1, 0, 0.15 * sin(t * 6.0))); r.turn("armr1", Vector3(0.6, 0, 0)); r.turn("jaw", Vector3(0.5, 0, 0)); y = -0.05
	r.shift("hips", Vector3(0, y, 0)); r.pose(dt, speed); angry(a)
func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("chest", Vector3(-0.4, 0.3, 0)); rig.kick("head", Vector3(-0.5, 0, 0.4))
func _dying(k: float) -> void:                                          # the sack keeps going, the rest follows
	if not _gone: _gone = true; angry(0.0); rig.part_with(Vector3(0, 0.7, -0.6), 1.5, ["hips", "chest", "head", "sack", "hand", "legl2", "legr2"])
	rig.fall(get_process_delta_time()); mat.set_shader_parameter("die", bump(k, 0.6, 1.0))
