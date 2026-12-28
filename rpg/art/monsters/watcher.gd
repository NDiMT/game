extends "res://art/monsters/base.gd"
## WATCHER. Reads until something moves. Before it shoots its pupil opens, black and toothed, and all the small eyes turn the same way. how: "" one shot, "sweep" = a fan from left to right.
var _blink := 2.0
func _build(_id: int) -> void:
	model("watcher", Vector3(1.4, 2.2, 1.4)); tall = 1.75; shadow(0.75); last = 1.3
	hang("head", "eye", Vector3(0, 0.9, 0)); hang("mouth", "ball", Vector3(0, 0, 0.55)); anchors["hand"] = anchors.mouth
func _lids(open: float) -> void: rig.turn("lidu", Vector3(0.62 - 1.12 * open, 0, 0)); rig.turn("lidl", Vector3(-0.42 + 1.05 * open, 0, 0))   # 0 shut, 1 as wide as it goes
func _act(n: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock; var a := 0.0; var speed := 12.0; var y := 0.0; var pupil := 0.55 + 0.05 * sin(t * 2.3); var open := 0.95; var look := Vector3.ZERO; var creep := 1.0; var stare := 0.0
	_blink -= dt
	if _blink < 0.0: _blink = randf_range(1.6, 4.5)
	if _blink > 0.0 and _blink < 0.14: open = 0.05
	match n:
		"sleep": open = 0.02 if fmod(t, 9.0) < 7.6 else 0.35; speed = 5.0; y = -0.1; r.turn("eye", Vector3(0.35 + 0.03 * sin(t * 1.2), 0, 0.12)); creep = 0.25; r.size("eye", Vector3.ONE * (1.0 + 0.02 * sin(t * 1.2)))
		"idle": var ln := fmod(t * 0.16, 1.0); look = Vector3(0.05 * sin(t * 0.5), lerpf(-0.45, 0.45, (floorf(ln * 5.0) + smoothstep(0.55, 1.0, fmod(ln * 5.0, 1.0))) / 5.0), 0)      # it reads, line after line
		"walk": creep = 3.0; y = 0.05 * sin(t * 9.0); r.turn("trunk", Vector3(0.16, 0, 0.08 * sin(t * 4.5))); r.turn("eye", Vector3(-0.12, 0, -0.1 * sin(t * 4.5)))
		"wind":
			a = k; stare = 1.0; open = 1.0 + 0.1 * k; pupil = lerpf(0.4, 1.28, k * k) + 0.05 * sin(t * 45.0) * k; r.turn("trunk", Vector3(-0.2 * k, 0, 0)); r.turn("eye", Vector3(-0.1 * k, 0, 0.02 * sin(t * 50.0) * k)); r.size("eye", Vector3.ONE * (1.0 + 0.1 * k)); speed = 20.0
			if how == "sweep": look = Vector3(0, -0.5 * k, 0); r.turn("eye", Vector3(0, -0.4 * k, 0))
		"strike": a = 1.0; stare = 1.0; speed = 45.0; open = 1.1; pupil = 1.3 - 0.7 * k; r.turn("eye", Vector3(-0.35 * (1.0 - k), 0, 0)); r.shift("eye", Vector3(0, 0, -0.16 * (1.0 - k))); r.size("ball", Vector3(1, 1, 1.0 + 0.12 * (1.0 - k)))
		"after": open = 0.35 + 0.4 * k; pupil = 0.45; look = Vector3(0.25 * (1.0 - k), 0.12 * sin(k * 30.0), 0); r.turn("eye", Vector3(0.22 * (1.0 - k), 0, 0))
		"rise": speed = 40.0; a = 0.5 * (1.0 - k); var q := 1.0 - k; r.size("trunk", Vector3(1.0 + 0.5 * q, maxf(0.05, k), 1.0 + 0.5 * q)); open = k; creep = 4.0
		"stun": open = 0.5 + 0.4 * sin(t * 13.0); look = Vector3(0.5 * sin(t * 11.0), 0.5 * cos(t * 11.0), 0); r.turn("trunk", Vector3(0, 0, 0.12 * sin(t * 6.0))); pupil = 0.35
	for i in 5:                                                         # the ones that check
		var f := Vector3(0.22 * sin(t * 1.3 + i * 2.0), 0.4 * sin(t * 0.8 + i * 4.0), 0.12 * sin(t * 1.1 + i)) * (1.0 - stare)
		if n == "sleep": f = Vector3(0.9, 0, 0.0) if i != int(t * 0.4) % 5 else Vector3(0.1, 0.5 * sin(t * 2.0), 0)                       # one of them is always on duty
		if stare > 0.0: f += Vector3(-0.25 * k, 0, 0.1 * sin(t * 40.0 + i)) if i < 4 else Vector3(-0.2, -0.3, 0)
		r.turn("s%d" % i, f); var g := t * creep * 1.5 + i * 2.4
		var out := deg_to_rad(18 + 72 * i); r.turn("r%d" % i, Vector3(sin(out), 0, -cos(out)) * -(0.10 * maxf(0.0, sin(g)) * minf(creep, 2.0) + 0.4 * a) + Vector3(0, 0.14 * cos(g), 0))
	_lids(open); r.size("pupil", Vector3(pupil, pupil, 1.0)); r.turn("ball", look); r.shift("trunk", Vector3(0, y, 0)); r.pose(dt, speed); angry(a * 0.6)
func hurt(dir := Vector3.ZERO) -> void: super(dir); _blink = 0.13; rig.kick("trunk", Vector3(-0.3, 0, 0.25)); rig.kick("ball", Vector3(0.6, 0.6, 0))
func _dying(k: float) -> void:                                          # shuts, sinks, and the eye rolls away
	var r := rig; r.rest(); var q := smoothstep(0.12, 0.6, k); _lids(1.15 - 1.15 * smoothstep(0.0, 0.25, k)); r.size("pupil", Vector3(0.3, 0.3, 1)); r.size("trunk", Vector3(1.0 + 0.45 * q, 1.0 - 0.86 * q, 1.0 + 0.45 * q))
	for i in 5: r.turn("s%d" % i, Vector3(0.6 * sin(k * 40.0 + i), 0, 0.6 * cos(k * 37.0 + i)) * (1.0 - q))
	r.turn("trunk", Vector3(0.1 * sin(k * 25.0), 2.5 * q, 0.1 * cos(k * 25.0)) * (1.0 - q)); r.pose(get_process_delta_time(), 30.0); angry(0.0); mat.set_shader_parameter("die", bump(k, 0.6, 1.0))
