extends "res://dark/beasts/base.gd"
## THE EXECUTIONER. Stands beside the stone it has set down; drags it behind when it walks; lifts it over its head with the whole body and lets it fall. how: "" the blow; "forms" = writs fall (the left hand rises); "next" = calls.
const G := Vector3(-0.95, 1.10, 0.45)                           # the grip in the mesh
const FIST := Vector3(0.0, -0.125, 0.0)
var _gait := 0.0
var _tip := 0.0                                                  # 0..1 how far the upright stone has been laid back for the walk
var trail := 0.10                                               # which way the dragged stone lies behind him
var _breath: MeshInstance3D
var _bm: ShaderMaterial
var _elbow := {"r": Vector3(-0.7, 1.6, -0.1), "l": Vector3(0.7, 1.6, -0.1)}
func _build(_id: int) -> void:
	tints({2: Vector3(0.36, 0.56, 1.00), 3: Vector3(0.28, 0.40, 0.66), 4: Vector3(0.9, 0.8, 0.6), 5: Vector3(0.13, 0.26, 0.80), 6: Vector3(1.05, 0.085, 0.13), 7: Vector3(1.2, 1.2, 1.15), 8: Vector3(1.65, 1.70, 1.80), 11: Vector3(0.52, 0.53, 0.54), 0: Vector3(0.95, 0.97, 1.0), 9: Vector3(0.50, 0.46, 0.46), 12: Vector3(0.5, 0.5, 0.5)}); mat.set_shader_parameter("dead", 1.0); mat.set_shader_parameter("grey", 0.85); mat.set_shader_parameter("rim", 1.7); mat.set_shader_parameter("seal", Vector3(G.x, 2.72, G.z + 0.113))
	mat.set_shader_parameter("face", Vector4(0, 2.50, 0.32, 0.26))
	model("executioner", AABB(Vector3(-3.0, -0.3, -3.2), Vector3(6.0, 5.4, 6.8))); tall = 2.9; last = 4.2; beat = [1.7, 0.9]
	solid = [["hips", Vector3(0, 0.35, 0), Vector3(0, 1.3, 0), 0.36], ["chest", Vector3(0, 1.55, -0.05), Vector3(0, 2.2, -0.15), 0.42], ["chest", Vector3(-0.45, 2.3, -0.05), Vector3(0.45, 2.25, -0.05), 0.28], ["head", Vector3(0, 2.4, 0.25), Vector3(0, 2.55, 0.3), 0.13], ["cape2", Vector3(-0.2, 1.4, -0.52), Vector3(-0.2, 0.5, -0.62), 0.22], ["cape2", Vector3(0.2, 1.4, -0.52), Vector3(0.2, 0.5, -0.62), 0.22], ["seal", G + Vector3(0, -0.8, 0), G + Vector3(0, 1.1, 0), 0.045]]
	for x: float in [-0.29, 0.0, 0.29]: solid.append(["seal", Vector3(G.x + x, 2.35, G.z), Vector3(G.x + x, 3.2, G.z), 0.15])
	for q: String in ["armr1", "armr2", "arml1", "arml2"]: var n: int = rig.names[q]; solid.append([q, rig.joint[n], rig.tip[n], 0.09])
	hang("head", "head", Vector3(0, 0.25, 0.05)); hang("mouth", "jaw", Vector3(0, -0.02, 0.18)); hang("hand", "seal", Vector3(0, 1.6, 0)); hang("edge0", "seal", Vector3(0, 1.25, 0)); hang("edge1", "seal", Vector3(0, 2.15, 0))
	for b in [["skf", 0.10], ["skb", 0.05], ["skl", 0.12], ["skr", 0.12], ["cape1", 0.05], ["cape2", 0.012], ["keys", 0.0], ["strips", 0.006]]: rig.loose(b[0], b[1], 0.03 if b[0] != "keys" else 0.010, 0.05)
	_breath = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.80, 0.80); _breath.mesh = q; _bm = ShaderMaterial.new(); _bm.shader = load("res://dark/look.gd").reads("beasts/breath"); _breath.material_override = _bm; add_child(_breath); rig.hang("jaw", _breath, Vector3(0, 0.0, 0.34))

static func swung(theta: float, yaw := 0.0, roll := 0.0) -> Basis: return Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, roll) * Basis(Vector3.RIGHT, deg_to_rad(90.0 - theta))    # theta: 0 ahead, 90 up, 180 behind, 200 dragging; the carved face leads
func _seal(place: Vector3, b: Basis, right := 0.0, left := INF, sgn := 1.0) -> void:    # place of the grip; right, left: metres along the haft where the hands are (INF: this hand is free)
	rig.hold("seal", Transform3D(b, place)); var d := b.y
	_fist("r", place + d * right, d * sgn); if left != INF: _fist("l", place + d * left, d)
func _fist(s: String, p: Vector3, axis: Vector3) -> void:
	var e: Vector3 = _elbow[s]; var fd := (p - e).normalized(); var y := -(fd - axis * fd.dot(axis)); y = y.normalized() if y.length() > 0.05 else Vector3.UP; var x := y.cross(axis).normalized(); var b := Basis(x, y, axis)
	rig.reach("arm%s1" % s, "arm%s2" % s, "hand" + s, p - b * FIST, Vector3(-1.0 if s == "r" else 1.0, -0.35, -0.7), b)
func _feet(l: Vector3, r: Vector3, pl := 0.0, pr := 0.0) -> void:
	for q in [["l", l, pl, 1.0], ["r", r, pr, -1.0]]:
		var b := Basis(Vector3.UP, 0.16 * float(q[3])) * Basis(Vector3.RIGHT, q[2]); var ball := Vector3(0, -0.13, 0.16); var home := Vector3(0.25 * float(q[3]), 0.13, -0.05)
		rig.reach("leg%s1" % q[0], "leg%s2" % q[0], "foot" + str(q[0]), home + ball + (q[1] as Vector3) - b * ball, Vector3(0.25 * float(q[3]), 0, 1), b)

func _act(s: String, k: float, dt: float) -> void:
	if s != "walk": _tip = 0.0
	var r := rig; r.rest(); var t := clock; var a := 0.0; var speed := 9.0; var br := sin(t * 1.9)
	r.turn("chest", Vector3(0.012 * br, 0, 0)); r.shift("padr", Vector3(0, 0.010 * br, 0)); r.shift("padl", Vector3(0, 0.008 * br, 0)); r.turn("jaw", Vector3(0.05 + 0.05 * maxf(0.0, sin(t * 1.9 - 1.0)), 0, 0))
	match s:
		"sleep", "idle", "open":
			var q := sin(t * 0.55); r.shift("hips", Vector3(-0.05 + 0.02 * q, -0.07, 0)); r.turn("hips", Vector3(0.02, 0.05, 0.02)); r.turn("spine", Vector3(0.12, 0.02 * q, 0.03)); r.turn("chest", Vector3(0.17, 0.03 * q, 0.02))
			r.turn("neck", Vector3(0.02, 0, 0)); r.turn("head", Vector3(-0.08 + 0.03 * sin(t * 0.8), 0.28 * sin(t * 0.42), 0.09 * sin(t * 0.31)))                      # listens, it cannot see
			r.turn("arml1", Vector3(-0.10 + 0.02 * br, 0, -0.03)); r.turn("arml2", Vector3(-0.22, 0, 0)); r.turn("fingl", Vector3(0, 0, 0.35 + 0.12 * sin(t * 0.9)))
			_seal(Vector3(-0.98, 2.17, 0.46), Basis(Vector3.UP, 0.10) * Basis(Vector3.BACK, PI - 0.035), 0.42, INF, -1.0); _feet(Vector3(0.04, 0, 0.10), Vector3(-0.06, 0, -0.06))
		"rise": _rise(k); speed = 9.0
		"walk": _walk(dt); speed = lerpf(6.0, 16.0, _tip)
		"wind":
			a = k; speed = 13.0;
			if how in ["forms", "next"]: _word(k, 0.0, t)
			else: _wind(k, t)
		"strike":
			a = 1.0; speed = 42.0;
			if how in ["forms", "next"]: _word(1.0, smoothstep(0.0, 0.45, k), t)
			else: _blow(k)
		"after":
			a = 1.0 - k; speed = 6.0;
			if how in ["forms", "next"]: _word(1.0 - smoothstep(0.35, 1.0, k), 1.0, t)
			else: _blow(1.0)
		"stun":
			r.shift("hips", Vector3(0.05 * sin(t * 2.6), -0.16, -0.05)); r.turn("spine", Vector3(0.22, 0.1 * sin(t * 2.6), 0.06 * sin(t * 2.6 + 0.6))); r.turn("chest", Vector3(0.18, 0, 0)); r.turn("head", Vector3(0.35, 0.3 * sin(t * 2.6 - 0.6), 0.2 * sin(t * 2.6)))
			r.turn("arml1", Vector3(-0.35, 0, -0.1)); r.turn("arml2", Vector3(-0.3, 0, 0)); _seal(Vector3(-0.95, 2.10, 0.62), Basis(Vector3.UP, 0.1) * Basis(Vector3.RIGHT, 0.14) * Basis(Vector3.BACK, PI), 0.55, INF, -1.0); _feet(Vector3(0.10, 0, 0.14), Vector3(-0.10, 0, -0.10))
		"hurt":                                                    # it hardly gives: the head goes round, the plates jump
			speed = 24.0; r.shift("hips", Vector3(0.05, -0.09, -0.06)); r.turn("spine", Vector3(0.02, 0.10, -0.05)); r.turn("chest", Vector3(0.02, 0.12, -0.06)); r.turn("head", Vector3(-0.05, 0.40, -0.28)); r.turn("jaw", Vector3(0.22, 0, 0)); r.turn("arml1", Vector3(0.18, 0, 0.16)); r.turn("arml2", Vector3(-0.35, 0, 0)); r.turn("padl", Vector3(0, 0, 0.10))
			_seal(Vector3(-0.98, 2.15, 0.44), Basis(Vector3.UP, 0.10) * Basis(Vector3.BACK, PI - 0.035), 0.42, INF, -1.0); _feet(Vector3(0.06, 0, -0.10), Vector3(-0.06, 0, 0.0))
		_: _seal(Vector3(-0.98, 2.17, 0.46), Basis(Vector3.BACK, PI), 0.42, INF, -1.0); _feet(Vector3.ZERO, Vector3.ZERO)
	r.pose(dt, speed); angry(a); if not how in ["forms", "next"] and (s == "wind" and k > 0.97 or s == "strike" and k < 0.7): edge(self, anchors.edge0, anchors.edge1)
	_elbow.r = r.at("armr2").origin; _elbow.l = r.at("arml2").origin
	_bm.set_shader_parameter("phase", fmod(t * 0.302 + 0.12, 1.0)); _bm.set_shader_parameter("force", 1.0 + a * 0.6)

func _rise(k: float) -> void:                                    # 0: on one knee before the light, the stone holds him up. 1: he stands
	var up := smoothstep(0.34, 0.92, k); var a := 1.0 - up; var st := smoothstep(0.12, 0.40, k); var hd := 1.0 - smoothstep(0.55, 1.0, k); var heave := sin(PI * up)
	apply({"+hips": Vector3(-0.05 * up, lerpf(-0.07, -0.62, a), 0.08 * a + 0.10 * heave), "hips": Vector3(0.05 + 0.10 * heave, 0.05, 0.02), "spine": Vector3(0.12 + 0.16 * a + 0.16 * heave, 0, 0.03), "chest": Vector3(0.17 + 0.16 * a, 0, 0.02), "neck": Vector3(0.20 * hd, 0, 0), "head": Vector3(lerpf(-0.10, 0.48, hd), 0.10 * hd, 0.12 * hd), "arml1": Vector3(-0.10 - 0.42 * a, 0, -0.06), "arml2": Vector3(-0.22 - 0.55 * a, 0, 0)})
	_seal(Vector3(-0.98, 2.17, 0.50), Basis(Vector3.UP, 0.10) * Basis(Vector3.RIGHT, 0.05 * a) * Basis(Vector3.BACK, PI - 0.035), lerpf(0.42, 0.95, a), INF, -1.0)
	rig.reach("legl1", "legl2", "footl", Vector3(0.27, 0.13 + 0.14 * sin(PI * st), lerpf(-0.42, 0.34, st) * (1.0 - up) + 0.05 * up), Vector3(0.3, 0.0, 1), Basis(Vector3.UP, 0.16) * Basis(Vector3.RIGHT, 1.1 * (1.0 - st)))
	rig.reach("legr1", "legr2", "footr", Vector3(-0.31, 0.13, lerpf(-0.11, -0.55, a)), Vector3(-0.3, -0.2, 1), Basis(Vector3.UP, -0.16) * Basis(Vector3.RIGHT, 1.2 * a))

func _walk(dt: float) -> void:                                   # 0.62 m a step, the right leg pulls the stone after it
	var r := rig; _gait = fmod(_gait + dt * 0.62, 1.0); var g := _gait * TAU; var pull := maxf(0.0, sin(g + 0.5))
	r.shift("hips", Vector3(-0.055 * sin(g), -0.10 - 0.035 * cos(g * 2.0 + 0.5), 0.05 * pull)); r.turn("hips", Vector3(0.05, 0.13 * cos(g), 0.05 * sin(g))); r.turn("spine", Vector3(0.13 + 0.04 * pull, -0.08 * cos(g - 0.3), -0.03 * sin(g))); r.turn("chest", Vector3(0.14 + 0.05 * pull, 0.10 - 0.16 * cos(g - 0.5), -0.05 * sin(g - 0.3)))
	r.turn("neck", Vector3(-0.02, 0, 0)); r.turn("head", Vector3(-0.12 - 0.05 * pull, 0.10 * cos(g - 0.9), 0.07 * sin(g - 0.6))); r.turn("padr", Vector3(0, 0, 0.05 * sin(g * 2.0 - 1.0))); r.turn("padl", Vector3(0, 0, -0.05 * sin(g * 2.0 - 1.2)))
	r.turn("arml1", Vector3(-0.10 + 0.24 * cos(g - 0.4), 0, -0.02)); r.turn("arml2", Vector3(-0.28 - 0.10 * cos(g - 0.8), 0, 0)); r.turn("fingl", Vector3(0, 0, 0.30))
	var p := []
	for q in [0.0, 0.5]:
		var f := fposmod(_gait + float(q), 1.0); var L := 0.36; var o := Vector3.ZERO; var tilt := 0.0
		if f < 0.62: var u := f / 0.62; o.z = lerpf(L, -L, u); tilt = lerpf(-0.22, 0.0, minf(u * 7.0, 1.0)) + 0.75 * pow(maxf(0.0, u - 0.7) / 0.3, 1.6)
		else: var u := (f - 0.62) / 0.38; var e := u * u * (3.0 - 2.0 * u); o.z = lerpf(-L, L, e); o.y = 0.13 * sin(PI * u); tilt = lerpf(0.75, -0.22, u)
		p.append([o, tilt])
	_feet(p[0][0], p[1][0], p[0][1], p[1][1])
	var jerk := 0.05 * sin(g + 0.4); var gr := Vector3(-0.66 - 0.055 * sin(g), 1.02 - 0.02 * cos(g * 2.0), -0.18 + 0.07 * cos(g + 0.4)); var low := (gr.y - 0.15 - 0.012 * absf(sin(g * 4.0))) / 2.18
	_tip = minf(1.0, _tip + dt / 0.9); var e := smoothstep(0.0, 1.0, _tip); var b := swung(180.0 + rad_to_deg(asin(low)), trail + jerk, 0.03 * sin(g * 3.0))
	if e < 1.0: b = Basis((Basis(Vector3.UP, 0.10) * Basis(Vector3.BACK, PI - 0.035)).get_rotation_quaternion().slerp(b.get_rotation_quaternion(), e)); gr = Vector3(-0.98, 2.17, 0.50).lerp(gr, e)
	_seal(gr, b, 0.42 * (1.0 - e), INF, -1.0)

func _wind(k: float, t: float) -> void:
	var tremble := 0.008 * sin(t * 41.0) * smoothstep(0.45, 0.8, k) * (1.0 - smoothstep(0.88, 0.95, k))
	var p := between(k, [
		[0.0, {"+hips": Vector3(0, -0.10, 0), "spine": Vector3(0.12, 0, 0), "chest": Vector3(0.14, 0, 0), "head": Vector3(-0.12, 0, 0), "@g": Vector3(-0.66, 1.02, -0.18), "@t": Vector3(203, 0.10, 0), "@l": Vector3(0.05, 0, 0.10), "@r": Vector3(-0.05, 0, -0.10), "@hand": Vector3(0, 0, 0)}],
		[0.26, {"+hips": Vector3(-0.06, -0.26, -0.04), "hips": Vector3(0.06, -0.38, 0), "spine": Vector3(0.24, -0.22, 0), "chest": Vector3(0.26, -0.34, 0.05), "neck": Vector3(-0.10, 0.18, 0), "head": Vector3(-0.22, 0.42, 0), "@g": Vector3(-0.42, 0.98, -0.02), "@t": Vector3(201, 0.24, 0), "@l": Vector3(0.10, 0, 0.32), "@r": Vector3(-0.12, 0, -0.22), "@hand": Vector3(1, 0, 0)}],
		[0.50, {"+hips": Vector3(-0.02, -0.18, -0.10), "hips": Vector3(0.0, -0.26, 0), "spine": Vector3(-0.04, -0.12, 0), "chest": Vector3(-0.06, -0.22, 0.04), "neck": Vector3(0.06, 0.10, 0), "head": Vector3(0.05, 0.25, 0), "@g": Vector3(-0.42, 2.02, 0.20), "@t": Vector3(158, 0.24, 0.10), "@l": Vector3(0.10, 0, 0.34), "@r": Vector3(-0.12, 0, -0.26), "@hand": Vector3(1, 0, 0)}],
		[0.72, {"+hips": Vector3(0, -0.06, -0.14), "hips": Vector3(-0.08, -0.10, 0), "spine": Vector3(-0.20, -0.05, 0), "chest": Vector3(-0.26, -0.08, 0), "neck": Vector3(0.20, 0, 0), "head": Vector3(0.26, 0.08, 0), "+padr": Vector3(0.04, 0.06, 0), "padr": Vector3(0, 0, -0.35), "+padl": Vector3(-0.04, 0.06, 0), "padl": Vector3(0, 0, 0.35), "@g": Vector3(-0.16, 3.02, 0.02), "@t": Vector3(99, 0.06, 0.05), "@l": Vector3(0.10, 0, 0.36), "@r": Vector3(-0.12, 0, -0.30), "@hand": Vector3(1, 0, 0)}],
		[0.90, {"+hips": Vector3(0, -0.04, -0.20), "hips": Vector3(-0.12, -0.08, 0), "spine": Vector3(-0.26, -0.04, 0), "chest": Vector3(-0.32, -0.06, 0), "neck": Vector3(0.24, 0, 0), "head": Vector3(0.30, 0.05, 0), "+padr": Vector3(0.05, 0.07, 0), "padr": Vector3(0, 0, -0.42), "+padl": Vector3(-0.05, 0.07, 0), "padl": Vector3(0, 0, 0.42), "@g": Vector3(-0.16, 3.08, -0.10), "@t": Vector3(107, 0.04, 0.03), "@l": Vector3(0.10, 0.05, 0.42), "@r": Vector3(-0.12, 0, -0.32), "@hand": Vector3(1, 0, 0)}, 2.2],
		[1.0, {"+hips": Vector3(0, -0.12, 0.08), "hips": Vector3(0.06, 0.04, 0), "spine": Vector3(0.06, 0.0, 0), "chest": Vector3(0.06, 0.0, 0), "neck": Vector3(0.05, 0, 0), "head": Vector3(0.0, 0, 0), "padr": Vector3(0, 0, -0.35), "padl": Vector3(0, 0, 0.35), "@g": Vector3(-0.05, 2.78, 0.60), "@t": Vector3(64, 0.0, 0.0), "@l": Vector3(0.10, 0.02, 0.62), "@r": Vector3(-0.12, 0, -0.32), "@hand": Vector3(1, 0, 0)}]])
	apply(p); var g: Vector3 = p["@g"]; var th: Vector3 = p["@t"]; var h: Vector3 = p["@hand"]; rig.turn("head", Vector3(tremble * 3.0, 0, tremble * 4.0))
	_seal(g + Vector3(tremble, 0, 0), swung(th.x + tremble * 60.0, th.y, th.z), 0.0, INF, -1.0 if k < 0.38 else 1.0)
	if k > 0.10:                                                 # the left hand reaches over and takes the end of the haft
		var b := swung(th.x, th.y, th.z); var end := g - b.y * lerpf(0.56, 0.24, smoothstep(0.45, 0.75, k) * (1.0 - smoothstep(0.92, 1.0, k))); var free := Vector3(0.62, 0.95, 0.32); _fist("l", free.lerp(end, smoothstep(0.10, 0.34, k)), b.y if h.x > 0.5 else Vector3.BACK)
	else: _fist("l", Vector3(0.62, 0.95, 0.32), Vector3.BACK)
	rig.turn("jaw", Vector3(0.25 * k, 0, 0)); _feet(p["@l"], p["@r"], 0.0, 0.45 * smoothstep(0.55, 1.0, k))

## What he does without a blow: the stone stays on its foot beside him. k 0..1 up, down 0..1 the end of it
## "forms": the open left hand goes up as high as it reaches, the stone is lifted a hand's breadth; then both come down together, like a judge's hammer, and the writs fall
## "next": the head goes back until the throat shows, the jaw drops, the left arm opens wide to the side; then it sweeps in: come
func _word(k: float, down: float, t: float) -> void:
	var u := smoothstep(0.0, 0.62, k); var e := smoothstep(0.70, 1.0, k) * (1.0 - down); var sh := 0.010 * sin(t * 43.0) * e; var lift := 0.0
	rig.shift("hips", Vector3(-0.05, -0.07 - 0.10 * u * down, 0.05 * u)); rig.turn("hips", Vector3(0.02, 0.05, 0.02))
	if how == "forms":
		var v := u * (1.0 - down); lift = 0.30 * smoothstep(0.30, 0.85, k) * (1.0 - down)
		rig.turn("spine", Vector3(0.12 - 0.26 * v + 0.16 * u * down, 0.10 * v, -0.06 * v)); rig.turn("chest", Vector3(0.17 - 0.34 * v + 0.12 * u * down, 0.16 * v, -0.10 * v)); rig.turn("neck", Vector3(0.10 * v, 0, 0)); rig.turn("head", Vector3(0.18 * v + 0.10 * u * down + sh * 3.0, 0, sh * 3.0)); rig.turn("jaw", Vector3(0.10 + 0.20 * v, 0, 0))
		_open_hand(Vector3(0.62, 0.95, 0.32).lerp(Vector3(0.74, 3.42, 0.34) + Vector3(sh, 0.10 * e, 0), v).lerp(Vector3(0.50, 1.02, 0.92), u * down), Vector3.UP.lerp(Vector3(0.1, -0.35, 1.0), 1.0 - v).normalized())
		rig.turn("padl", Vector3(0, 0, 0.45 * v)); rig.shift("padl", Vector3(-0.05, 0.08, 0) * v)
	else:
		var v := u * (1.0 - down); rig.turn("spine", Vector3(0.12 - 0.46 * v, 0.06 * v, 0)); rig.turn("chest", Vector3(0.17 - 0.52 * v + 0.10 * u * down, 0.10 * v, 0)); rig.turn("neck", Vector3(-0.42 * v, 0, 0)); rig.turn("head", Vector3(-0.62 * v + 0.10 * u * down + sh * 2.0, 0, sh * 5.0)); rig.turn("jaw", Vector3(0.10 + 0.62 * v + sh * 4.0, 0, 0))
		_open_hand(Vector3(0.62, 0.95, 0.32).lerp(Vector3(1.62, 2.10, 0.10) + Vector3(0, 0.10 * e, sh), v).lerp(Vector3(0.10, 1.62, 0.78), u * down), Vector3(1, 0.15, 0.1).lerp(Vector3(-0.8, 0.2, 0.5), u * down).normalized())
		rig.turn("padl", Vector3(0, 0, 0.30 * v)); rig.turn("padr", Vector3(0, 0, -0.30 * v))
	_seal(Vector3(-0.98, 2.17 + lift, 0.46), Basis(Vector3.UP, 0.10) * Basis(Vector3.BACK, PI - 0.035), 0.42, INF, -1.0); _feet(Vector3(0.10, 0, 0.16), Vector3(-0.10, 0, -0.10))
func _open_hand(at: Vector3, fingers: Vector3) -> void:          # the left one, empty; its fingers point that way
	rig.reach("arml1", "arml2", "handl", at, Vector3(1.0, -0.6, -0.5), Basis(Quaternion(Vector3.DOWN, fingers) if fingers.dot(Vector3.UP) < 0.99 else Quaternion(Vector3.BACK, PI))); rig.turn("fingl", Vector3(0, 0, -0.35))

func _blow(k: float) -> void:                                    # the stone is down at 0.14; it jumps once, the body falls after it and settles
	var d := smoothstep(0.0, 0.14, k); var hop := maxf(0.0, sin((k - 0.14) / 0.16 * PI)) * 0.07 if k > 0.14 and k < 0.30 else 0.0; var sag := smoothstep(0.14, 0.40, k); var rest_ := smoothstep(0.55, 1.0, k)
	apply({"+hips": Vector3(0, lerpf(-0.12, -0.46, d) - 0.07 * sag + 0.06 * rest_, lerpf(0.08, 0.26, d)), "hips": Vector3(lerpf(0.06, 0.34, d), 0.04, 0), "spine": Vector3(lerpf(0.06, 0.44, d) + 0.06 * sag - 0.05 * rest_, 0, 0), "chest": Vector3(lerpf(0.06, 0.36, d) + 0.08 * sag - 0.08 * rest_, 0, 0.03 * sag),
		"neck": Vector3(-0.10 * d + 0.12 * sag, 0, 0), "head": Vector3(-0.42 * d + 0.18 * sag - 0.10 * rest_, 0.12 * rest_, 0.08 * sag), "jaw": Vector3(0.30, 0, 0), "padr": Vector3(0, 0, -0.12 - 0.16 * hop * 10.0), "padl": Vector3(0, 0, 0.12 + 0.16 * hop * 10.0)})
	var g := Vector3(-0.05, lerpf(2.78, 0.42, d) + hop, lerpf(0.60, 1.10, d)); var th := lerpf(64.0, -7.4, d) + hop * 40.0
	_seal(g, swung(th, 0.0, hop * 0.8), 0.0, -0.56); _feet(Vector3(0.12, 0, 0.62), Vector3(-0.14, 0, -0.34), 0.0, 0.6)

func hurt(dir := Vector3.ZERO) -> void: super(dir); rig.kick("chest", Vector3(-0.10, 0.10, 0.03)); rig.kick("head", Vector3(-0.22, 0.2 if seed_ > 0.5 else -0.2, 0.1))
func _dying(k: float) -> void:                                   # to its knees, both hands on the stone; then forward beside it
	var r := rig; r.rest(); var dt := dt_; var a := smoothstep(0.0, 0.20, k); var b := smoothstep(0.30, 0.46, k); b *= b; angry(0.0)
	apply({"+hips": Vector3(0.10 * b, lerpf(-0.10, -0.60, a) - 0.42 * b, 0.10 * a + 0.30 * b), "hips": Vector3(0.05 * a + 1.15 * b, 0.1 * b, 0.10 * b), "spine": Vector3(0.22 * a - 0.05 * b, 0, 0), "chest": Vector3(0.25 * a - 0.10 * b, 0, 0), "neck": Vector3(0.20 * a, 0, 0), "head": Vector3(0.40 * a - 0.2 * b, 0.4 * b, 0)})
	var st := (Basis(Vector3.UP, 0.10) * Basis(Vector3.RIGHT, 0.10 * a) * Basis(Vector3.BACK, PI)).slerp(Basis(Vector3.UP, 0.35) * swung(-4.0), b)
	_seal(Vector3(-0.80, lerpf(2.15, 0.30, b), 0.62), st, lerpf(0.60 + 0.35 * a, 0.30, b), INF, -1.0)
	r.turn("arml1", Vector3(-0.5 * a - 0.8 * b, 0, -0.2 * b)); r.turn("arml2", Vector3(-0.5 * a, 0, 0))
	for q in [["l", 0.0], ["r", 0.12]]: var l := Vector3(0, 0, -0.42 * a - float(q[1])); var sg := 1.0 if q[0] == "l" else -1.0; rig.reach("leg%s1" % q[0], "leg%s2" % q[0], "foot" + str(q[0]), Vector3(0.27 * sg, 0.13 + 0.02 * a, -0.05) + l, Vector3(0.3 * sg, -0.2, 1), Basis(Vector3.RIGHT, 1.2 * a))
	r.pose(dt, 11.0); mat.set_shader_parameter("die", smoothstep(0.66, 1.0, k)); _breath.visible = k < 0.25
