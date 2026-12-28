extends "res://art/monsters/base.gd"
## GRAVE: one of ITs roots. A stone with a mouth; "wind" = it feeds (chews faster, glows, swells), "strike" = swallows and spits something out.
func _build(id: int) -> void:
	model("grave", Vector3(1.9, 2.4, 1.9)); tall = 1.9; last = 1.6; shadow(1.3); body.rotation.z = [0.05, -0.07, 0.03][id % 3]
	hang("head", "slab", Vector3(0, 1.7, 0)); hang("mouth", "slab", Vector3(0, 0.67, 0.3))
func _act(n: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock; var a := 0.0; var open := 0.75 + 0.3 * sin(t * 2.2); var wild := 1.0; var speed := 14.0; var chew := 0.12 * sin(t * 1.9)
	match n:
		"sleep": open = 0.4; wild = 0.4
		"wind": a = k; open = 1.05 + 0.65 * absf(sin(t * (6.0 + 6.0 * k))); wild = 1.0 + 2.0 * k; r.size("slab", Vector3(1.0 + 0.07 * k + 0.04 * absf(sin(t * 9.0)) * k, 1.0 + 0.06 * k, 1.0 + 0.15 * k)); r.turn("slab", Vector3(-0.1 * k, 0, 0.03 * sin(t * 30.0) * k))
		"strike": a = 1.0; open = 2.0; r.turn("slab", Vector3(0.22, 0, 0)); speed = 40.0
		"after": open = 0.3 + 0.4 * absf(sin(k * 14.0))
		"rise": var q := 1.0 - k; r.shift("foot", Vector3(0, -2.3 * q * q, 0)); a = 0.7 * q; r.turn("foot", Vector3(0.1 * sin(t * 40.0) * q, 0, 0.1 * cos(t * 33.0) * q)); speed = 40.0
		"stun": r.turn("slab", Vector3(0, 0, 0.12 * sin(t * 9.0))); open = 1.4
	r.shift("lipu", Vector3(chew * 0.2, (open - 1.0) * 0.2, 0)); r.shift("lipd", Vector3(-chew, (1.0 - open) * 0.2, 0))
	for i in 4:
		var q := Vector3(sin(t * 1.3 * wild + i * 1.7), 0, cos(t * 1.1 * wild + i * 2.3)); r.turn("a%d" % i, q * 0.14 * minf(wild, 1.8)); r.turn("b%d" % i, q.rotated(Vector3.UP, 1.2) * 0.32 * minf(wild, 1.8) + Vector3(0, 0, 0))
	r.pose(dt, speed); angry(a * 0.8)
func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("slab", Vector3(-0.09, 0, randf_range(-0.09, 0.09)))
func _dying(k: float) -> void:                                          # falls over backwards, which is what stones are for
	var r := rig; r.rest(); var q := ease(minf(1.0, k / 0.35), 2.6); r.turn("slab", Vector3(-1.45 * q, 0, 0.1 * q)); r.shift("slab", Vector3(0, 0.1 * q, -0.2 * q)); r.shift("lipd", Vector3(0, -0.1, 0))
	for i in 4: r.size("a%d" % i, Vector3.ONE * maxf(0.03, 1.0 - k * 1.8)); r.turn("b%d" % i, Vector3(0.6 * sin(k * 40 + i), 0, 0.6 * cos(k * 36 + i)))
	r.pose(get_process_delta_time(), 30.0); angry(0.0); mat.set_shader_parameter("die", bump(k, 0.62, 1.0))
