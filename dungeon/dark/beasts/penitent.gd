extends "res://dark/beasts/giant.gd"
## THE PENITENT (kind "boulder"). A giant under the stones he has been given to carry: seven plates that turn on an axle between two millstones on his shoulders. Standing they lie on his back like the leaves of a fan;
## when he curls up they run round and close into a ball of 1.7 m.
## how: "roll" = he straightens, looks, drops into himself and shuts; the ball rocks back once and goes. strike lasts as long as it rolls; it turns exactly as far as it gets. after: opens, dizzy.
##      "drop" or "" = rises to his whole height, both hands over the hood, and falls on them.
## state "open": on his knees, the plates fallen apart, the raw back between them. asleep he is a stone.
const C := Vector3(0, 0.85, 0)                                 # the middle of the ball in the mesh
const AXLE := Vector3(0, 0.12, -0.20)                          # the axle, seen from the joint of the chest
const BALL := 0.848                                            # what the ball rolls on
const EYES := Color(1.0, 0.55, 0.20)
var _fold := 0.0                                               # 0 he stands .. 1 a ball
var _spin := 0.0
var _slide := 0.0                                              # metres the ball has rocked away from where he is
var _spread := 0.0                                             # the plates further apart (sore) or closer
var _jolt := 0.0
var _dizzy := 0.0
var _gait := 0.0
var _at := Vector3.INF
var _went := 0.0                                               # metres ahead since the last step
var _kk := 0.0
var _was_ := ""
var _off: Array = []                                           # when he dies: [middle, basis, speed, turning] of each plate
func beats(m: String) -> Array: return [0.95, 1.2] if m == "roll" else [0.8, 0.2]
func _build(_id: int) -> void:
	skin(); tints({0: Vector3(1.40, 2.00, 3.00), 2: Vector3(0.50, 0.52, 0.60), 3: Vector3(0.50, 0.40, 0.38), 5: Vector3(0.9, 0.85, 0.8), 6: Vector3(0.85, 0.72, 0.50), 7: Vector3(1.1, 1.0, 0.85), 8: Vector3(0.66, 0.75, 0.90), 10: Vector3(0.75, 0.95, 0.8), 12: Vector3(0.5, 0.45, 0.4), 14: Vector3(1.0, 0.42, 0.14)})
	mat.set_shader_parameter("dead", 1.0); mat.set_shader_parameter("grey", 0.25); mat.set_shader_parameter("rim", 1.2); mat.set_shader_parameter("dark_density", 56.0); mat.set_shader_parameter("flayed", 1.0); mat.set_shader_parameter("slabs", 23)
	model("penitent", AABB(Vector3(-2.6, -0.4, -2.6), Vector3(5.2, 4.2, 5.4))); tall = 2.45; last = 4.4; beat = [0.95, 1.2]
	solid = [["hub", C - Vector3(0.1, 0, 0), C + Vector3(0.1, 0, 0), 0.64], ["hub", C - Vector3(0, 0.1, 0), C + Vector3(0, 0.1, 0), 0.64], ["hub", C - Vector3(0, 0, 0.1), C + Vector3(0, 0, 0.1), 0.64], ["head", Vector3(0, 1.62, 0.6), Vector3(0, 1.85, 0.55), 0.26], ["hips", Vector3(0, 0.7, -0.17), Vector3(0, 1.1, -0.2), 0.32]]
	for s: String in ["r", "l"]:
		for q: String in ["arm%s1", "arm%s2", "leg%s1", "leg%s2"]: var b := q % s; var n: int = rig.names[b]; solid.append([b, rig.joint[n], rig.tip[n], 0.11])
		var h: int = rig.names["hand" + s]; solid.append(["hand" + s, rig.joint[h], rig.joint[h] + Vector3(0, -0.36, 0), 0.10])
	hang("head", "head", Vector3(0, 0.12, 0.2)); hang("mouth", "jaw", Vector3(0, -0.05, 0.12)); hang("hand", "handr", Vector3(0, -0.3, 0.0)); hang("shell", "hub", Vector3.ZERO)
	for b in [["rgf", 0.08], ["rgb", 0.06], ["drr", 0.01], ["drl", 0.01]]: rig.loose(b[0], b[1], 0.03, 0.05)
	_fold = 0.0

static func turn_x(a: float) -> Basis: return Basis(Vector3.RIGHT, a)
func _foot(s: String, off: Vector3, pitch := 0.0, w := 1.0) -> void:
	var g := 1.0 if s == "l" else -1.0; var b := Basis(Vector3.UP, 0.14 * g) * turn_x(pitch); var ball := Vector3(0, -0.12, 0.20)
	rig.reach("leg%s1" % s, "leg%s2" % s, "foot" + s, Vector3(0.33 * g, 0.13, -0.10) + ball + off - b * ball, Vector3(0.45 * g, 0, 1), b if w > 0.5 else null, w)
func _palm(s: String, to: Vector3, b: Variant, w := 1.0, pole := Vector3(1.0, 0.25, -0.6)) -> void:
	rig.reach("arm%s1" % s, "arm%s2" % s, "hand" + s, to, pole * Vector3(1.0 if s == "l" else -1.0, 1, 1), b if w > 0.5 else null, w)
func _shell(shake := 0.0) -> void:                               # the plates, the millstones and the whole of him between his back and the ball
	var r: RefCounted = rig; var w := _fold; var ball := Transform3D(turn_x(_spin), Vector3(0, BALL + 0.018 * absf(sin(_spin * 3.5)) * float(_state == "strike"), _slide)); var br := sin(clock * 1.3)
	var big := 1.0 + _jolt * 0.04
	r.tie("hub", "chest", Transform3D(Basis(), AXLE), ball, w)
	for i in 7:
		var h := fmod(i * 0.618 + 0.2, 1.0) - 0.5; var u := clampf(w * 1.5 - 0.5 * absf(i - 3) / 3.0, 0.0, 1.0); u = u * u * (3.0 - 2.0 * u)
		var stand := deg_to_rad(lerpf(-20.0 + 25.0 * i, -48.0 + 36.0 * i, _spread) + (1.2 * br + 9.0 * _jolt * sin(i * 2.4 + 1.0)) + h * 6.0); var shut := deg_to_rad(-12.0 + 360.0 / 7.0 * i)
		var s := lerpf((1.07 - 0.034 * i) * big, 1.0 + 0.010 * (br if _state == "sleep" else 0.0) + 0.02 * _jolt, u); var tilt := Basis.from_euler(Vector3(0, h * 0.10, h * 0.13 + shake * h) * (1.0 - u) + Vector3(0, 0, 0.05 * h) * _jolt); var e := Vector3(0, 0.70, 0.38); var lift := Transform3D(turn_x((0.34 + 0.22 * h + 0.10 * _spread) * (1.0 - u)), Vector3.ZERO); lift.origin = e - lift.basis * e; var b := tilt * turn_x(-lerpf(stand, shut, u)) * Basis.from_scale(Vector3(lerpf(0.98, 1.0, u), s, s))
		r.tie("pl%d" % i, "chest", Transform3D(b, AXLE) * lift, ball * Transform3D(b, Vector3.ZERO) * lift, w)
	for b in ["drr", "drl"]: r.size(b, Vector3.ONE * (1.0 - 0.98 * up(w, 0.3, 0.8)))
	if w > 0.0:
		r.tie("hips", "", Transform3D(), ball * Transform3D(turn_x(-1.0).scaled_local(Vector3.ONE * 0.80), Vector3(0, -0.30, -0.24)), w); r.size("hips", Vector3.ONE)
		apply({"spine": Vector3(0.95, 0, 0), "chest": Vector3(0.95, 0, 0), "neck": Vector3(0.75, 0, 0), "head": Vector3(0.55, 0, 0), "legr1": Vector3(-1.9, 0.1, 0.1), "legl1": Vector3(-1.9, -0.1, -0.1), "legr2": Vector3(2.35, 0, 0), "legl2": Vector3(2.35, 0, 0), "footr": Vector3(0.5, 0, 0), "footl": Vector3(0.5, 0, 0), "armr1": Vector3(-0.6, 0, 0.75), "arml1": Vector3(-0.6, 0, -0.75), "armr2": Vector3(-1.6, 0, 0.5), "arml2": Vector3(-1.6, 0, -0.5), "handr": Vector3(-0.6, 0, 0), "handl": Vector3(-0.6, 0, 0), "fingr": Vector3(0.9, 0, 0), "fingl": Vector3(0.9, 0, 0)}, w)

func _idle(t: float, amount := 1.0) -> void: # bowed under it, the hands almost on the floor; the stones breathe with him
	var r: RefCounted = rig; var br := sin(t * 1.3); var sw := sin(t * 0.55); var a := amount
	apply({"+hips": Vector3(0.03 * sw, -0.03 + 0.008 * br, 0), "hips": Vector3(0.02, 0.03 * sw, 0.02 * sw), "spine": Vector3(0.05 + 0.012 * br, 0, 0.02 * sw), "chest": Vector3(0.05 + 0.02 * br, 0.03 * sw, 0), "neck": Vector3(0.10, 0.16 * sin(t * 0.37), 0), "head": Vector3(0.06 + 0.03 * br, 0.30 * sin(t * 0.37 - 0.4), 0.10 * sin(t * 0.29)), "jaw": Vector3(0.10 + 0.08 * maxf(0.0, br), 0, 0),
		"armr1": Vector3(-0.02 + 0.03 * sin(t * 0.9), 0, 0.03), "arml1": Vector3(-0.12 + 0.03 * sin(t * 0.8 + 1.0), 0, -0.02), "armr2": Vector3(-0.08, 0, 0), "arml2": Vector3(-0.14, 0, 0), "fingr": Vector3(0.25 + 0.15 * sin(t * 0.7), 0, 0), "fingl": Vector3(0.10 + 0.12 * sin(t * 0.9 + 2.0), 0, 0)}, a)

func _act(s: String, k: float, dt: float) -> void:
	var r: RefCounted = rig; r.rest(); var t := clock; var speed := 9.0; var a := 0.0; var fold := 0.0; var spread := 0.0; var shake := 0.0; var rolling := how == "roll"
	var here := global_position if is_inside_tree() else position; var ahead := (global_basis if is_inside_tree() else basis).z.normalized(); _went = clampf((here - _at).dot(ahead), -1.0, 1.0) / maxf(0.1, (global_basis if is_inside_tree() else basis).get_scale().x) if _at != Vector3.INF else 0.0; _at = here
	if s != _was_: _kk = 0.0; _was_ = s
	_jolt = maxf(0.0, _jolt - dt * 4.0); _dizzy = maxf(0.0, _dizzy - dt)
	var fl := Vector3.ZERO; var fr := Vector3.ZERO; var pl := 0.0; var pr := 0.0; var slide := 0.0; var quick := 6.0
	match s:
		"sleep": fold = 1.0; speed = 4.0
		"idle": _idle(t); fl = Vector3(0.02, 0, 0.12); fr = Vector3(-0.03, 0, -0.10)
		"walk":
			_gait = fposmod(_gait + (_went if absf(_went) > 0.0005 else 1.5 * dt) / 1.25, 1.0); var g := _gait * TAU; speed = 26.0; var f := []
			for q in [0.0, 0.5]:
				var x := fposmod(_gait + float(q), 1.0); var L := 0.375; var o := Vector3.ZERO; var tilt := 0.0
				if x < 0.6: var u := x / 0.6; o.z = lerpf(L, -L, u); tilt = lerpf(-0.18, 0.0, minf(u * 6.0, 1.0)) + 0.7 * pow(maxf(0.0, u - 0.72) / 0.28, 1.5)
				else: var u := (x - 0.6) / 0.4; o.z = lerpf(-L, L, u * u * (3.0 - 2.0 * u)); o.y = 0.13 * sin(PI * u); tilt = lerpf(0.7, -0.18, u)
				f.append([o, tilt])
			fl = f[0][0]; pl = f[0][1]; fr = f[1][0]; pr = f[1][1]; var hit := pow(maxf(0.0, cos(g * 2.0 - 0.6)), 6.0)                         # each step goes through all the stones
			apply({"+hips": Vector3(-0.07 * sin(g + 0.3), -0.05 - 0.05 * cos(g * 2.0 - 0.4), 0.02), "hips": Vector3(0.10, 0.12 * cos(g), 0.07 * sin(g + 0.3)), "spine": Vector3(0.08 + 0.05 * hit, -0.08 * cos(g - 0.3), -0.04 * sin(g)), "chest": Vector3(0.08 + 0.04 * hit, -0.12 * cos(g - 0.5), -0.05 * sin(g - 0.4)), "neck": Vector3(-0.05, 0.05 * cos(g), 0), "head": Vector3(-0.06 + 0.10 * hit, 0.06 * cos(g - 0.8), 0.07 * sin(g - 0.6)), "jaw": Vector3(0.12 + 0.12 * hit, 0, 0),
				"arml1": Vector3(-0.10 + 0.38 * cos(g - 0.4), 0, 0.04), "armr1": Vector3(-0.10 - 0.38 * cos(g - 0.4), 0, -0.04), "arml2": Vector3(-0.25 + 0.18 * cos(g - 1.0), 0, 0), "armr2": Vector3(-0.25 - 0.18 * cos(g - 1.0), 0, 0), "handl": Vector3(0.15 * cos(g - 1.4), 0, 0), "handr": Vector3(-0.15 * cos(g - 1.4), 0, 0), "fingr": Vector3(0.3, 0, 0), "fingl": Vector3(0.3, 0, 0)}); shake = 0.25 * hit
		"wind":
			a = k; speed = 15.0; quick = 60.0
			if rolling:
				fold = up(k, 0.24, 0.58); fold *= fold; if k > 0.56 and _kk <= 0.56: _jolt = 1.0
				var lift := up(k, 0.0, 0.18) * (1.0 - up(k, 0.22, 0.34)); slide = -0.36 * up(k, 0.60, 0.84) + 0.40 * pow(up(k, 0.84, 1.0), 2.0); shake = 0.2 * sin(t * 60.0) * up(k, 0.6, 0.7)
				if k > 0.62: slide += 0.012 * sin(t * 55.0)
				apply({"+hips": Vector3(0, 0.09 * lift - 0.12 * up(k, 0.2, 0.4), -0.05 * lift), "hips": Vector3(-0.10 * lift, 0, 0), "spine": Vector3(-0.22 * lift, 0, 0), "chest": Vector3(-0.22 * lift, 0, 0), "neck": Vector3(0.12 * lift, 0, 0), "head": Vector3(0.22 * lift, 0, 0), "jaw": Vector3(0.75 * lift, 0, 0), "armr1": Vector3(-0.35 * lift, 0, -0.75 * lift), "arml1": Vector3(-0.35 * lift, 0, 0.75 * lift), "armr2": Vector3(-0.5 * lift, 0, 0), "arml2": Vector3(-0.5 * lift, 0, 0), "fingr": Vector3(-0.35 * lift, 0, 0), "fingl": Vector3(-0.35 * lift, 0, 0)}, 1.0 - fold)
				spread = 0.5 * lift
			else: _rear(k, t); spread = 0.35 * up(k, 0.3, 0.7); fl = Vector3(0.04, 0, 0.30 * up(k, 0.15, 0.4)); fr = Vector3(-0.05, 0, -0.18 * up(k, 0.1, 0.35)); pr = 0.5 * up(k, 0.8, 1.0)
		"strike":
			a = 1.0; quick = 60.0
			if rolling:
				fold = 1.0; speed = 60.0; var dk := maxf(k - _kk, 0.0001); var left := (1.0 - k) / dk * _went / BALL; var end := roundf((_spin + left) / TAU) * TAU; _spin += _went / BALL + (end - _spin - left) * minf(1.0, dk / maxf(1.0 - _kk, dk)) if k < 1.0 else 0.0       # it stops as it lies easiest: his feet down
			else:
				if _kk == 0.0: _jolt = 1.0
				speed = 48.0; _fallen(k); fl = Vector3(0.04, 0, 0.30); fr = Vector3(-0.05, 0, -0.22); pr = 0.75; spread = 0.3
		"after":
			if rolling: # it opens; he does not know yet where he is
				quick = 30.0; fold = 1.0 - up(k, 0.08, 0.75); _dizzy = 1.5; if _kk == 0.0: _jolt = 1.0; _spin = 0.0
				_giddy(t, 1.0); spread = 0.5 * sin(PI * up(k, 0.1, 0.9)); speed = 14.0
			else:
				var q := up(k, 0.30, 0.95); speed = 9.0; _fallen(1.0, 1.0 - q); _idle(t, q); fl = Vector3(0.04, 0, lerpf(0.30, 0.12, q)); fr = Vector3(-0.05, 0, lerpf(-0.22, -0.10, q)); pr = 0.75 * (1.0 - q); spread = 0.3 * (1.0 - q)
		"rise": # the stone comes up out of the floor and stands up
			fold = 1.0 - up(k, 0.45, 0.95); quick = 60.0; speed = 16.0; _idle(t); slide = 0.0
		"stun": _idle(t, 0.4); _giddy(t, 1.0 - 0.35 * k); spread = 0.25; fl = Vector3(0.10, 0, 0.16); fr = Vector3(-0.10, 0, -0.14)
		"open": # on his knees, the plates apart, the raw back between them
			var q := up(k, 0.0, 0.12) * (1.0 - up(k, 0.88, 1.0)); var pant := sin(t * 5.5); spread = 1.15 * q; speed = 12.0; _idle(t, 1.0 - q); shake = 0.5 * q
			apply({"+hips": Vector3(0.03 * sin(t * 2.4), -0.42, -0.02), "hips": Vector3(0.10, 0.10 * sin(t * 2.4), 0.05 * sin(t * 2.4)), "spine": Vector3(0.20 + 0.04 * pant, 0, 0.05 * sin(t * 2.4 - 0.5)), "chest": Vector3(0.24 + 0.04 * pant, 0, 0.06 * sin(t * 2.4 - 0.9)), "neck": Vector3(0.2, 0, 0), "head": Vector3(0.20, 0.25 * sin(t * 2.4 - 1.2), 0.30 * sin(t * 2.4 - 1.0)), "jaw": Vector3(0.45 + 0.15 * pant, 0, 0)}, q)
			for h: String in ["r", "l"]: var g := 1.0 if h == "l" else -1.0; _palm(h, Vector3(0.80 * g, 0.16, 0.62), Basis(Vector3.UP, 0.35 * g) * turn_x(-1.45), 1.0 if q > 0.3 else 0.0)
			fl = Vector3(0.05, 0.0, -0.40) * q; fr = Vector3(-0.05, 0.0, -0.46) * q; pl = 1.3 * q; pr = 1.3 * q
	if _dizzy > 0.0 and s in ["idle", "walk"]: _giddy(t, minf(1.0, _dizzy))
	_fold = fold if s in ["wind", "strike", "after", "rise"] and absf(fold - _fold) < 0.35 else move_toward(_fold, fold, dt * 3.4); _spread = lerpf(_spread, spread, 1.0 - exp(-dt * 14.0))
	if s == "wind" or s == "rise": _spin = slide / BALL; _slide = slide
	elif s == "strike" and rolling: _slide = lerpf(0.04, 0.0, minf(1.0, k * 5.0))
	else: _slide = lerpf(_slide, 0.0, 1.0 - exp(-dt * 8.0)); if s != "after" or not rolling: _spin = wrapf(_spin, -PI, PI) * exp(-dt * 6.0)
	var held := 1.0 - _fold
	_foot("l", fl, pl, held); _foot("r", fr, pr, held); _shell(shake); _kk = k
	if s == "rise": var q := pow(1.0 - up(k, 0.0, 0.42), 1.5); _down(-1.9 * q)
	if s == "sleep": _down(-0.05)
	r.pose(dt, speed); angry(maxf(a, 0.0)); lamp_power = 0.0
func _down(y: float) -> void: # the ball lower than it lies: half in the floor
	for b in rig._tied: var g: Array = rig._tied[b]; var o: Transform3D = g[2]; o.origin.y += y; g[2] = o
func _giddy(t: float, w: float) -> void: apply({"+hips": Vector3(0.10 * sin(t * 4.3), -0.05, 0.05 * cos(t * 4.3)), "hips": Vector3(0.10 * cos(t * 4.3), 0.10 * sin(t * 3.1), 0.12 * sin(t * 4.3)), "spine": Vector3(0.05, 0, 0.09 * sin(t * 4.3 - 0.6)), "chest": Vector3(0.05, 0, 0.09 * sin(t * 4.3 - 1.0)), "head": Vector3(0.25 * cos(t * 4.3 - 1.4), 0.2 * sin(t * 4.3), 0.42 * sin(t * 4.3 - 1.4)), "jaw": Vector3(0.45, 0, 0), "armr1": Vector3(0.15 * sin(t * 4.3), 0, -0.45), "arml1": Vector3(-0.15 * sin(t * 4.3), 0, 0.45), "armr2": Vector3(-0.4, 0, 0), "arml2": Vector3(-0.4, 0, 0)}, w)

func _rear(k: float, t: float) -> void: # up to his whole height, the hands over the hood
	var tremble := 0.012 * sin(t * 45.0) * up(k, 0.5, 0.75) * (1.0 - up(k, 0.84, 0.92))
	var p := between(k, [
		[0.0, {"+hips": Vector3(0, -0.03, 0), "spine": Vector3(0.05, 0, 0), "chest": Vector3(0.05, 0, 0), "head": Vector3(0.06, 0, 0), "@h": Vector3(0.74, 0.58, 0.36), "@t": Vector3(0, 0, 0)}],
		[0.20, {"+hips": Vector3(0, -0.20, -0.04), "hips": Vector3(0.10, 0, 0), "spine": Vector3(0.20, 0, 0), "chest": Vector3(0.20, 0, 0), "neck": Vector3(0.1, 0, 0), "head": Vector3(0.12, 0, 0), "@h": Vector3(0.78, 0.44, 0.10), "@t": Vector3(0.3, 0, 0)}],
		[0.58, {"+hips": Vector3(0, 0.13, -0.10), "hips": Vector3(-0.18, 0, 0), "spine": Vector3(-0.28, 0, 0), "chest": Vector3(-0.30, 0, tremble), "neck": Vector3(0.22, 0, 0), "head": Vector3(0.34, 0, tremble * 3.0), "jaw": Vector3(0.70, 0, 0), "@h": Vector3(0.50, 2.86, 0.18), "@t": Vector3(-3.35, 0, 0)}, 0.0],
		[0.86, {"+hips": Vector3(0, 0.15, -0.16), "hips": Vector3(-0.22, 0, 0), "spine": Vector3(-0.32, 0, 0), "chest": Vector3(-0.35, 0, tremble), "neck": Vector3(0.30, 0, 0), "head": Vector3(0.44, 0, tremble * 3.0), "jaw": Vector3(0.85, 0, 0), "@h": Vector3(0.46, 2.92, 0.02), "@t": Vector3(-3.60, 0, 0)}, 2.6],
		[1.0, {"+hips": Vector3(0, -0.12, 0.26), "hips": Vector3(0.30, 0, 0), "spine": Vector3(0.18, 0, 0), "chest": Vector3(0.16, 0, 0), "neck": Vector3(-0.10, 0, 0), "head": Vector3(-0.25, 0, 0), "jaw": Vector3(0.55, 0, 0), "@h": Vector3(0.58, 0.80, 1.28), "@t": Vector3(-1.95, 0, 0)}]])
	apply(p); var h: Vector3 = p["@h"]; var tn: Vector3 = p["@t"]
	for s: String in ["r", "l"]: var g := 1.0 if s == "l" else -1.0; _palm(s, h * Vector3(g, 1, 1) + Vector3(tremble, 0, 0), Basis(Vector3.UP, 0.2 * g) * turn_x(tn.x), 1.0, Vector3(1.0, 0.1, -0.3)); rig.turn("fing" + s, Vector3(-0.25 * up(k, 0.4, 0.7), 0, 0))
func _fallen(k: float, w := 1.0) -> void: # hands flat on the stone at 0.12, the load comes down after them
	var d := up(k, 0.0, 0.12) if w >= 1.0 else 1.0; var sag := up(k, 0.10, 0.7) if w >= 1.0 else 1.0
	apply({"+hips": Vector3(0, lerpf(-0.14, -0.30, d) - 0.06 * sag, 0.30), "hips": Vector3(0.42 + 0.06 * d, 0, 0), "spine": Vector3(0.24 + 0.10 * d, 0, 0), "chest": Vector3(0.18 + 0.14 * sag, 0, 0), "neck": Vector3(-0.30, 0, 0), "head": Vector3(-0.42 + 0.30 * sag, 0, 0.06 * sag), "jaw": Vector3(0.60 - 0.2 * sag, 0, 0)}, w)
	for s: String in ["r", "l"]: var g := 1.0 if s == "l" else -1.0; _palm(s, Vector3(0.60 * g, lerpf(0.30, 0.115, d), 1.20), Basis(Vector3.UP, 0.25 * g) * turn_x(-1.50), w, Vector3(1.0, 0.5, -0.3)); rig.turn("fing" + s, Vector3(0.12 * w, 0, 0))

func capsules() -> Array: # closed, its shadow is as wide as the ball
	for i in 3: solid[i][3] = lerpf(0.64, 0.80, up(_fold, 0.6, 1.0))
	return super()
func hurt(dir := Vector3.ZERO) -> void: super(dir); _jolt = maxf(_jolt, 0.45); rig.kick("chest", Vector3(-0.07, 0.06, 0)); rig.kick("head", Vector3(-0.18, 0.22 if randf() < 0.5 else -0.22, 0.08))
func _dying(k: float) -> void: # the chains let go; plate after plate slides from his back. He straightens, once, and looks up. Then he falls
	var r: RefCounted = rig; var dt := dt_
	if _off.is_empty(): for i in 7: _off.append(null)
	r.rest(); var t := clock; _fold = move_toward(_fold, 0.0, dt * 3.0); _spin = 0.0; _slide = 0.0; _jolt = maxf(0.0, _jolt - dt * 4.0); angry(1.0 - up(k, 0.3, 0.5)); var light_ := up(k, 0.20, 0.46); var knees := up(k, 0.50, 0.58); var fell := up(k, 0.61, 0.70); fell *= fell; knees *= knees
	apply({"+hips": Vector3(0, -0.10 * (1.0 - light_) + 0.10 * light_ - 0.62 * knees - 0.14 * fell, 0.10 * knees + 0.25 * fell), "hips": Vector3(-0.10 * light_ + 1.05 * fell, 0, 0.12 * fell), "spine": Vector3(0.25 - 0.55 * light_ + 0.45 * fell, 0, 0), "chest": Vector3(0.25 - 0.55 * light_ + 0.35 * fell, 0, 0), "neck": Vector3(0.1 - 0.4 * light_ + 0.3 * fell, 0, 0), "head": Vector3(0.3 - 0.75 * light_ + 0.35 * fell, 0.25 * fell, 0.2 * fell), "jaw": Vector3(0.5 - 0.3 * light_, 0, 0), "armr1": Vector3(0.15 * light_ - 1.2 * fell, 0, -0.20), "arml1": Vector3(0.10 * light_ - 1.5 * fell, 0, 0.25), "armr2": Vector3(-0.3, 0, 0), "arml2": Vector3(-0.2, 0, 0), "fingr": Vector3(-0.1, 0, 0), "fingl": Vector3(-0.1, 0, 0)})
	_foot("l", Vector3(0.03, 0.02 * knees, 0.05 - 0.42 * knees), 1.25 * knees, 1.0 - _fold); _foot("r", Vector3(-0.03, 0.02 * knees, -0.05 - 0.40 * knees), 1.25 * knees, 1.0 - _fold); _shell(0.6 * (1.0 - light_))
	for j in 8:
		var i := j; var from := 0.05 + 0.045 * (6 - j) if j < 7 else 0.33
		if k < from or j == 7: continue
		var name_ := "pl%d" % i
		if _off[i] == null: var g: Transform3D = r.at(name_); var out := (g.basis.y * Vector3(1, 0.3, 1)).normalized(); _off[i] = [g.origin + g.basis * Vector3(0, 0.8, 0), g.basis.orthonormalized(), out * (1.1 + 0.25 * i) + Vector3((i % 3 - 1) * 0.9, 0.5, -0.5), Vector3(-1.6, 0.4 * (i % 3 - 1), 0.8 * (i % 2) - 0.4)]; _jolt = 0.6
		var o: Array = _off[i]; var c: Vector3 = o[0]; var v: Vector3 = o[2]; var w: Vector3 = o[3]; var b: Basis = o[1]; v.y -= 12.0 * dt; c += v * dt; b = (Basis.from_euler(w * dt) * b).orthonormalized(); var low := 0.13 + 0.05 * (i % 3)
		if c.y < low: c.y = low; v = Vector3(v.x * 0.55, -v.y * 0.18 if v.y < -1.2 else 0.0, v.z * 0.55); w *= 0.5; var flat := b.y; flat = (flat if absf(flat.y) > 0.3 else Vector3(flat.x, 0.6, flat.z)).normalized(); var goal := Vector3.UP if flat.y > 0.0 else Vector3.DOWN; b = Basis(Rig._to(b.y, b.y.slerp((goal + Vector3(0.12 * sin(i * 3.0), 0, 0.1 * cos(i * 5.0))).normalized(), minf(1.0, dt * 9.0)))) * b
		_off[i] = [c, b, v, w]; r.tie(name_, "chest", Transform3D(), Transform3D(b, c - b * Vector3(0, 0.8, 0)), 1.0)
	r.pose(dt, 10.0); mat.set_shader_parameter("die", up(k, 0.76, 1.0))
