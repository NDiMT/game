extends "res://art/monsters/base.gd"
## SLIME. One heap on a few bones and a spring: whatever it does, the rest of it arrives a little later. slimelet = the same, small and in a hurry.
var _soft := Vector3.ONE                                        # squeeze, follows its goal like jelly
var _v := Vector3.ZERO
var _lean := Vector3.ZERO; var _lv := Vector3.ZERO              # the crown swings after the body
var _was := Vector3.ZERO
var _blink := 2.0
var _shape := Vector3.ONE
func _build(id: int) -> void:
	model("slime", Vector3(1.5, 2.4, 1.5)); tall = 1.55; last = 1.5; shadow(0.95 * body.scale.x)
	hang("head", "top", Vector3(0, 0.75, 0)); hang("mouth", "top", Vector3(0, 0.05, 0.4)); _shape = Vector3([1.0, 1.07, 0.94][id % 3], [1.0, 0.92, 1.08][id % 3], [1.0, 1.07, 0.94][id % 3])
func _face(open: float, lids: float, look: Vector3) -> void:            # open 0..1; lids 0 shut, 1 as usual, 2 wide
	rig.size("hole", Vector3(1.0 - 0.06 * open, 1.0 + 2.7 * open, 1.0 + 0.1 * open)); rig.shift("hole", Vector3(0, -0.10, 0.035) * open); rig.shift("lip", Vector3(0, -0.29, 0.06) * open); rig.shift("tooth", Vector3(0, 0.07, 0) * open)
	rig.turn("lid1", Vector3((1.0 - lids) * 1.15, 0, 0)); rig.turn("lid2", Vector3((1.0 - lids) * 1.2, 0, 0)); rig.turn("eye1", look); rig.turn("eye2", Vector3(look.x * 0.6, look.y * 1.5 + 0.15, 0))
func _act(n: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock; var goal := Vector3.ONE; var up := 0.0; var a := 0.0; var open := 0.12 + 0.1 * sin(t * 1.3); var lids := 1.0; var look := Vector3(0.12 * sin(t * 0.83), 0.35 * sin(t * 0.5), 0); var speed := 16.0
	_blink -= dt
	if _blink < 0.0: _blink = randf_range(1.5, 5.0)
	if _blink > 0.0 and _blink < 0.13: lids = 0.0
	var b := sin(t * 1.8); r.size("belly", Vector3(1.0 + 0.02 * b, 1.0 - 0.02 * b, 1.0 + 0.02 * b))
	match n:
		"sleep": var s := sin(t * 1.5); goal = Vector3(1.12 - 0.05 * s, 0.7 + 0.08 * s, 1.12 - 0.05 * s); lids = 0.0; open = 0.12 + 0.12 * s; r.turn("top", Vector3(0.12, 0, 0.12)); speed = 5.0      # it bubbles
		"idle": r.turn("top", Vector3(0, 0, 0.05 * sin(t * 1.1))); open = 0.1 + 0.25 * maxf(0.0, sin(t * 0.7))
		"walk":                                                          # in hops
			var f := fmod(t * 1.7, 1.0); up = 0.24 * sin(PI * clampf((f - 0.25) / 0.6, 0.0, 1.0)); goal = Vector3(1.16, 0.78, 1.16) if f < 0.25 or f > 0.88 else Vector3(0.9, 1.16, 0.9); r.turn("top", Vector3(0.18 if f > 0.25 and f < 0.7 else -0.1, 0, 0)); open = 0.3 if f > 0.8 else 0.1
		"wind": a = k; goal = Vector3(1.0 + 0.24 * k, 1.0 - 0.34 * k, 1.0 + 0.24 * k); goal.x += 0.03 * sin(t * 50.0) * k; lids = 1.0 + 0.7 * k; open = 0.2 + 0.8 * k; r.turn("belly", Vector3(-0.22 * k, 0, 0)); r.turn("top", Vector3(-0.2 * k, 0, 0)); look = Vector3.ZERO
		"strike": a = 1.0; goal = Vector3(0.86, 1.1, 1.3); up = 0.32 * sin(PI * k); lids = 1.7; open = 1.0 - 0.8 * bump(k, 0.6, 1.0); r.turn("belly", Vector3(0.42, 0, 0)); r.turn("top", Vector3(0.3, 0, 0)); speed = 34.0; look = Vector3.ZERO
		"after": goal = Vector3(1.22, 0.72, 1.22) if k < 0.45 else Vector3.ONE; lids = 0.6; open = 0.1
		"rise": goal = Vector3(1.3 - 0.3 * k, 0.06 + 0.94 * k, 1.3 - 0.3 * k); _soft = goal; a = 0.6 * (1.0 - k); lids = k
		"stun": goal = Vector3(1.12, 0.84 + 0.03 * sin(t * 30.0), 1.12); look = Vector3(0.6 * sin(t * 12.0), 0.6 * cos(t * 12.0), 0); open = 0.5; r.turn("top", Vector3(0, 0, 0.18 * sin(t * 6.0)))
	var h := minf(dt, 0.03); goal *= _shape
	_v += ((goal - _soft) * 260.0 - _v * 15.0) * h; _soft = (_soft + _v * h).clamp(Vector3.ONE * 0.05, Vector3.ONE * 1.7)
	var here := global_position + Vector3(0, up, 0); var pull := (here - _was) / maxf(dt, 0.004) if _was != Vector3.ZERO else Vector3.ZERO; _was = here; pull = global_basis.orthonormalized().inverse() * pull.limit_length(6.0)
	_lv += (Vector3(-pull.z * 0.09, 0, pull.x * 0.09) - _lean * 95.0 * 0.12 - _lv * 0.9) * h * 12.0; _lean = (_lean + _lv * h * 6.0).limit_length(0.7)
	r.size("foot", _soft); r.shift("foot", Vector3(0, up, 0)); r.turn("tip", _lean * 1.5 + Vector3(0, 0, 0.2 * sin(t * 2.1))); r.turn("top", _lean * 0.35); _face(open, lids, look); r.settle("foot"); r._ss[0] = _soft; r.pose(dt, speed); angry(a)
func hurt(dir := Vector3.ZERO) -> void: super(dir); _v += Vector3(3.6, -5.5, 3.6); _lv += Vector3(1.6, 0, 1.2); _blink = 0.12
func _dying(k: float) -> void:                                          # it gives up being a heap. The eyes go down last
	var r := rig; r.rest(); var q := ease(minf(1.0, k / 0.6), 0.6); r.size("foot", Vector3(1.0 + 0.65 * q, 1.0 - 0.9 * q, 1.0 + 0.65 * q)); r.size("top", Vector3(1.0 + 0.2 * q, 1.0, 1.0 + 0.3 * q)); r.shift("top", Vector3(0, -0.35 * q, 0.1 * q))
	for e in ["eye1", "eye2", "lid1", "lid2"]: r.size(e, Vector3(1.0 / (1.0 + 0.65 * q), 1.0 / (1.0 - 0.86 * q), 1.0 / (1.0 + 0.65 * q))); r.shift(e, Vector3(0, (0.5 if e.ends_with("1") else 0.2) * q, 0.3 * q))
	_face(0.9 * (1.0 - q), 1.6 - 1.6 * bump(k, 0.45, 0.6), Vector3(-0.4 * q, 0.5 * q, 0)); r.pose(get_process_delta_time(), 0.0); angry(0.0); mat.set_shader_parameter("die", bump(k, 0.62, 1.0))
