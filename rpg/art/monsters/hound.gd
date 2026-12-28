extends "res://art/monsters/base.gd"
## HOUND. Gallops; before it leaps it sinks back on its haunches with the jaw open. how: "" the leap, "bite" on the spot.
var _gone := false
func _build(_id: int) -> void:
	model("hound", Vector3(1.6, 2.0, 1.8)); tall = 1.35; shadow(0.75); last = 1.5
	hang("head", "head", Vector3(0, 0.35, 0.1)); hang("mouth", "jaw", Vector3(0, -0.05, 0.4)); anchors["hand"] = anchors.mouth

func _legs(front: float, back: float, bend_f := 0.0, bend_b := 0.0, split := 0.0) -> void:   # + = forward
	for s in [["l", 1.0], ["r", -1.0]]:
		rig.turn("f%s1" % s[0], Vector3(-front - split * s[1], 0, 0)); rig.turn("f%s2" % s[0], Vector3(bend_f, 0, 0))
		rig.turn("b%s1" % s[0], Vector3(-back + split * s[1], 0, 0)); rig.turn("b%s2" % s[0], Vector3(bend_b, 0, 0))

func _act(n: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var speed := 14.0; var a := 0.0; var y := 0.0; var t := clock; var br := sin(t * 2.3)
	match n:
		"sleep":                                                          # flat on the floor; one hind leg runs in its dream
			speed = 6.0; y = -0.5 + 0.015 * sin(t * 1.6); var run := maxf(0.0, sin(t * 0.9)) * sin(t * 17.0)
			_legs(1.35, 1.0, -0.25, -0.5); r.turn("chest", Vector3(0.12, 0.25, 0)); r.turn("neck", Vector3(0.75, 0.2, 0)); r.turn("head", Vector3(-0.35, 0.1, 0.15)); r.turn("jaw", Vector3(-0.12, 0, 0))
			r.turn("bl2", Vector3(0.35 * run, 0, 0)); r.turn("tail1", Vector3(-1.0, 0.4, 0)); r.turn("tail2", Vector3(-0.4, 0.5, 0)); r.size("chest", Vector3(1.0 + 0.03 * sin(t * 1.6), 1, 1))
		"idle":
			_legs(0.02 * br, 0.0, 0, 0, 0.12); r.turn("head", Vector3(0.05 * br, 0.35 * sin(t * 0.9), 0.12 * sin(t * 0.7))); r.turn("jaw", Vector3(0.16 + 0.1 * sin(t * 7.0), 0, 0))
			r.turn("tail1", Vector3(0, 0.3 * sin(t * 5.0), 0)); r.turn("tail2", Vector3(0, 0.4 * sin(t * 5.0 - 0.8), 0)); r.turn("neck", Vector3(0.12, 0, 0))
		"walk":
			var g := t * 13.0; var s := sin(g); var c := cos(g); speed = 30.0
			y = 0.1 * maxf(0.0, sin(g + 0.6)); r.turn("hips", Vector3(0.16 * c, 0, 0)); r.turn("chest", Vector3(-0.26 * c, 0, 0))
			for q in [["l", 0.0], ["r", 0.55]]:
				var f := sin(g + q[1]); var b := sin(g + 2.6 + q[1]); var fl := cos(g + q[1]); var bl := cos(g + 2.6 + q[1])
				r.turn("f%s1" % q[0], Vector3(-0.85 * f, 0, 0)); r.turn("f%s2" % q[0], Vector3(1.1 * maxf(0.0, fl), 0, 0))
				r.turn("b%s1" % q[0], Vector3(-0.8 * b, 0, 0)); r.turn("b%s2" % q[0], Vector3(0.8 * maxf(0.0, bl) - 0.2, 0, 0))
			r.turn("neck", Vector3(0.38 - 0.12 * c, 0, 0)); r.turn("head", Vector3(-0.32 + 0.12 * s, 0, 0)); r.turn("jaw", Vector3(0.22 + 0.12 * s, 0, 0))
			r.turn("tail1", Vector3(-0.7, 0.2 * s, 0)); r.turn("tail2", Vector3(-0.4, 0.3 * s, 0))
		"wind":
			a = k; var q := smoothstep(0.0, 0.45, k); var sh := sin(t * 55.0) * 0.03 * k
			y = -0.2 * q; r.shift("hips", Vector3(sh, 0, -0.3 * q)); r.turn("hips", Vector3(0.24 * q, 0, 0)); r.turn("chest", Vector3(0.12 * q, 0, 0))
			_legs(0.75 * q, 0.55 * q, 0.1 * q, -0.75 * q); r.turn("neck", Vector3(0.35 * q, 0, sh)); r.turn("head", Vector3(-0.75 * q, 0, sh * 2.0)); r.turn("jaw", Vector3(0.75 * k, 0, 0))
			r.turn("tail1", Vector3(0.5 * q, sin(t * 20.0) * 0.1, 0)); r.turn("tail2", Vector3(0.3, 0, 0))
		"strike":
			a = 1.0; speed = 40.0; var up := sin(PI * k)
			if how != "bite": y = 0.42 * up; r.turn("hips", Vector3(-0.38 + 0.7 * k, 0, 0)); _legs(1.25 - 0.5 * k, -1.0 + 0.6 * k, 0.1, 0.3)
			else: r.shift("hips", Vector3(0, 0, 0.25 * up)); _legs(-0.2, -0.3)
			r.turn("neck", Vector3(0.42, 0, 0)); r.turn("head", Vector3(-0.6 + 0.35 * k, 0, 0)); r.turn("jaw", Vector3(0.95 * (1.0 - bump(k, 0.4, 0.75)), 0, 0)); r.turn("tail1", Vector3(-0.6, 0, 0))
		"after":
			var q := 1.0 - k; r.turn("head", Vector3(0.35 * q, 0.9 * sin(k * 26.0) * q, 0.6 * sin(k * 26.0) * q)); r.turn("neck", Vector3(0.35 * q, 0, 0)); _legs(0.25 * q, 0.2 * q, 0, -0.3 * q, 0.15); y = -0.1 * q; r.turn("jaw", Vector3(0.2, 0, 0))
		"rise":                                                          # digs itself out, front legs first
			speed = 40.0; a = 0.6 * (1.0 - k); y = -1.25 * pow(1.0 - k, 1.6); r.turn("hips", Vector3(-0.9 * (1.0 - k), 0, 0)); _legs(0.9 * absf(sin(k * 14.0)) * (1.0 - k), 0, 0.3 * (1.0 - k)); r.turn("jaw", Vector3(0.5 * sin(PI * k), 0, 0))
		"stun":
			r.turn("hips", Vector3(0, 0, 0.12 * sin(t * 9.0))); r.turn("neck", Vector3(0.5, 0, 0)); r.turn("head", Vector3(0.2, 0, 0.5 * sin(t * 9.0))); _legs(0, 0, 0.2, -0.2, 0.35); y = -0.1
	r.shift("hips", Vector3(0, y / 0.68 * 0.68, 0)); r.pose(dt, speed); angry(a)

func hurt(dir := Vector3.ZERO) -> void:
	super(dir); rig.kick("neck", Vector3(-0.5, 0.4 if seed_ > 0.5 else -0.4, 0.3)); rig.kick("hips", Vector3(0, 0, 0.18))
func _dying(k: float) -> void:                                          # the string that held the bones is cut
	if not _gone: _gone = true; angry(0.0); rig.part_with(Vector3(0, 0.6, -0.7), 1.7, ["hips", "chest", "head", "jaw", "tail2", "fl1", "fr2", "bl1", "br1", "br2"])
	rig.fall(get_process_delta_time()); mat.set_shader_parameter("die", bump(k, 0.62, 1.0))
