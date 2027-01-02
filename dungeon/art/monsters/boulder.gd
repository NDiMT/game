extends "res://art/monsters/base.gd"
## BOULDER. how: "roll" = folds its arms and legs in and comes as a ball (strike lasts as long as it rolls); "drop" or "" = both fists from above.
var _spin := 0.0
var _gone := false
func _build(_id: int) -> void:
	model("boulder", Vector3(1.5, 2.6, 1.5)); tall = 1.65; shadow(1.0); last = 1.7
	hang("head", "head", Vector3(0, 0.5, 0)); hang("mouth", "jaw", Vector3(0, 0, 0.2)); hang("hand", "fistr", Vector3(0, -0.3, 0.1))
func _both(b: String, v: Vector3) -> void: rig.turn(b + "l", v); rig.turn(b + "r", Vector3(v.x, -v.y, -v.z))
func _fold(q: float) -> void:                                           # into a ball
	rig.turn("head", Vector3(0.9 * q, 0, 0)); rig.shift("head", Vector3(0, -0.12, -0.15) * q); rig.turn("torso", Vector3(0.45 * q, 0, 0))
	_both("arm", Vector3(-1.35 * q, -0.75 * q, 0)); _both("fist", Vector3(-1.1 * q, -0.5 * q, 0)); _both("shoulder", Vector3(0.1 * q, -0.45 * q, -0.1 * q)); _both("leg", Vector3(-1.5 * q, 0, 0)); rig.shift("legl", Vector3(0, 0.2, 0.12) * q); rig.shift("legr", Vector3(0, 0.2, 0.12) * q)
func _act(n: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock; var a := 0.0; var speed := 12.0; var y := 0.0; var rolling := how == "roll"; var br := sin(t * 1.3); var spin := 0.0
	_both("shoulder", Vector3(0, 0, 0.03 * br)); r.turn("torso", Vector3(0.02 * br, 0, 0))
	match n:
		"sleep": _fold(0.85); y = -0.22; speed = 5.0; r.turn("torso", Vector3(0, 0, 0.02 * sin(t * 1.1))); r.shift("torso", Vector3(0, 0.02 * sin(t * 1.1), 0))     # a heap of stones that breathes
		"idle": r.turn("head", Vector3(0, 0.35 * sin(t * 0.6), 0)); r.turn("jaw", Vector3(0.12 * maxf(0, sin(t * 2.0)), 0, 0)); r.turn("fistr", Vector3(0, 0, 0.1 * maxf(0, sin(t * 3.0)) - 0.05))
		"walk":
			var g := t * 6.0; var s := sin(g); y = 0.06 * absf(cos(g)); speed = 24.0; r.turn("hips", Vector3(0, 0.12 * s, 0.09 * s)); r.turn("torso", Vector3(0.14, 0.1 * s, 0)); r.turn("head", Vector3(-0.1, -0.2 * s, 0))
			r.turn("legl", Vector3(-0.6 * s, 0, 0)); r.turn("legr", Vector3(0.6 * s, 0, 0)); r.turn("arml", Vector3(0.45 * s, 0, 0.1)); r.turn("armr", Vector3(-0.45 * s, 0, -0.1)); r.turn("fistl", Vector3(-0.25 + 0.2 * s, 0, 0)); r.turn("fistr", Vector3(-0.25 - 0.2 * s, 0, 0))
		"wind":
			a = k
			if rolling: _fold(smoothstep(0.0, 0.55, k)); y = -0.25 * smoothstep(0.0, 0.5, k); spin = -0.5 * smoothstep(0.35, 1.0, k); r.shift("hips", Vector3(sin(t * 60.0) * 0.03 * k, 0, -0.35 * k))     # rocks back and trembles
			else:
				var q := ease(clampf(k * 1.5, 0, 1), 0.4); _both("shoulder", Vector3(-0.5 * q, 0, 0.55 * q)); _both("arm", Vector3(-1.75 * q, 0, 0.15 * q)); _both("fist", Vector3(-0.45 * q, 0, -0.5 * q)); r.turn("torso", Vector3(-0.25 * q, 0, 0.02 * sin(t * 45.0) * k)); r.turn("head", Vector3(-0.2 * q, 0, 0)); r.turn("jaw", Vector3(0.5 * q, 0, 0)); y = 0.06 * q
		"strike":
			a = 1.0; speed = 40.0
			if rolling: _fold(1.0); y = -0.24; _spin += dt * 15.0; spin = _spin
			else: _both("shoulder", Vector3(0.2, 0, 0)); _both("arm", Vector3(-0.75 + 0.2 * k, 0, 0)); _both("fist", Vector3(-0.1, 0, 0)); r.turn("torso", Vector3(0.6, 0, 0)); r.turn("head", Vector3(-0.35, 0, 0)); r.turn("jaw", Vector3(0.45, 0, 0)); y = -0.16
		"after":
			var q := 1.0 - smoothstep(0.2, 1.0, k); _spin = 0.0
			if rolling: _fold(q); y = -0.24 * q; r.turn("torso", Vector3(0, 0.5 * sin(k * 12.0) * q, 0.2 * sin(k * 12.0) * q))
			else: _both("arm", Vector3(-0.6 * q, 0, 0)); r.turn("torso", Vector3(0.5 * q, 0, 0)); y = -0.12 * q
		"rise": speed = 40.0; a = 0.5 * (1.0 - k); var q := 1.0 - k; _fold(q); y = -1.5 * q * q; r.turn("hips", Vector3(0, 3.0 * q, 0))
		"stun": r.turn("torso", Vector3(-0.2, 0.15 * sin(t * 5.0), 0.15 * sin(t * 7.0))); r.turn("head", Vector3(0.3, 0, 0.35 * sin(t * 7.0))); _both("arm", Vector3(0.3, 0, 0)); r.turn("jaw", Vector3(0.4, 0, 0))
	r.shift("hips", Vector3(0, y, 0)); r.turn("hips", Vector3(spin, 0, 0))
	if rolling and n == "strike": r.settle("hips")
	r.pose(dt, speed); angry(a * 0.7)
func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("torso", Vector3(-0.15, 0.1, 0)); rig.kick("head", Vector3(-0.2, 0.3, 0))
func _dying(k: float) -> void:                                          # was a wall, is a heap
	if not _gone: _gone = true; angry(0.0); rig.part_with(Vector3(0, 0.25, -0.2), 1.6)
	rig.fall(get_process_delta_time(), 0.2); mat.set_shader_parameter("die", bump(k, 0.68, 1.0))
