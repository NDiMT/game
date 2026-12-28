extends "res://dark/beasts/penitent.gd"
## The giant who sits on what he has been given for carrying it.  set_state("sit", seconds) he sleeps; stir 0..1 = how near he is to waking: his breath stops, his head comes up, his hands close   set_state("up", 0..1) he stands
var stir := 0.0
var jerk := 0.0                                                # a noise has gone through him
var _s := 0.0
var glow := 0.0
func _act(s: String, k: float, dt: float) -> void:
	if s not in ["sit", "up"]: super(s, k, dt); return
	var r: RefCounted = rig; r.rest(); _s = lerpf(_s, stir, minf(1.0, dt * 3.0)); jerk = maxf(0.0, jerk - dt * 1.6); var t := clock; _state = "sit"; _fold = 0.0; _spin = 0.0; _slide = 0.0; _jolt = maxf(0.0, _jolt - dt * 4.0)
	var u := 0.0 if s == "sit" else smoothstep(0.0, 0.75, k); var w := 1.0 - u; var br := sin(t * 1.15) * (1.0 - 0.75 * smoothstep(0.35, 0.8, _s)); var up_ := smoothstep(0.45, 1.0, _s); var j := sin(jerk * 20.0) * jerk
	apply({"+hips": Vector3(0, -0.42 + 0.012 * br, -0.16), "hips": Vector3(-0.05, 0, 0), "spine": Vector3(0.26 + 0.05 * br, 0, 0.03), "chest": Vector3(0.24 + 0.08 * br - 0.12 * up_, 0, 0.05 * j), "neck": Vector3(0.30 - 0.30 * up_, 0, 0), "head": Vector3(0.46 + 0.05 * br - 0.62 * up_ - 0.1 * jerk, 0.30 * sin(t * 0.9) * up_, 0.14 * (1.0 - up_) + 0.08 * j), "jaw": Vector3(0.10 + 0.22 * maxf(0.0, br), 0, 0)}, w)
	if u > 0.0: _idle(t, u)
	_palm("r", Vector3(-0.62, 0.60 + 0.015 * br, 0.42), Basis(Vector3.UP, -0.3) * turn_x(-0.55), w); _palm("l", Vector3(0.60, 0.60 + 0.015 * br, 0.46), Basis(Vector3.UP, 0.3) * turn_x(-0.55), w)
	for h: String in ["fingr", "fingl"]: r.turn(h, Vector3((0.25 + 0.75 * up_ + 0.3 * jerk) * w, 0, 0))
	var out := Vector3(0.10, 0.10, 0.62) * w; _foot("l", out, -0.15 * w); _foot("r", out * Vector3(-1, 1, 0.92), -0.10 * w); _shell(0.25 * jerk)
	r.pose(dt, 5.0); glow = move_toward(glow, 1.0 if _s > 0.72 or u > 0.0 else 0.0, dt * 2.0); angry(glow * 0.8); lamp_power = 0.0
