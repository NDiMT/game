extends Node3D
## The Knight's own two hands in the dark look, a child of the camera (looks along -z). Same calls as art/hands.gd:
##   setup(cls)   arm(id)   move(speed, bob_phase, turn, fall, dt) every frame   act(name)   show_hands(on)   tip()
##   act: swing (from the right, falling)  swing2 (back from the left, rising)  heavy (from above)  shieldup shielddn block (something struck the raised shield)
##        bash throw catch leap slam dodge land hurt grow switch. The blow of a swing lands AT seconds after its act.
const Mesh_ := preload("res://dark/arms/mesh.gd")
const Rig := preload("res://dark/arms/rig.gd")
const Light := preload("res://dark/light.gd")
const AT := {"swing": 0.13, "swing2": 0.13, "heavy": 0.24, "slam": 0.12}
const LEN := {"swing": 0.52, "swing2": 0.50, "heavy": 0.78, "slam": 0.55, "bash": 0.42, "throw": 0.45, "leap": 0.75, "grow": 0.7, "block": 0.36, "switch": 0.5}
const WRIST := Vector3(0.052, -0.03, 0.086)
const ARM := Vector3(0.080, -0.225, 0.382)                     # the way the forearm was made
const DENSE := 288.0                                            # texels a metre, close to the eye
## A pose is [place of the fist, way of the blade (the bar of the shield), way of the edge (the face of the shield)]. For the left hand x counts outwards.
const REST_R := [Vector3(0.420, -0.225, -0.60), Vector3(0.05, 0.93, -0.36), Vector3(-0.30, -0.20, -0.95)]
const REST_L := [Vector3(0.575, -0.385, -0.60), Vector3(0.16, 0.96, -0.20), Vector3(0.80, 0.0, -0.60)]
const UP_L := [Vector3(0.245, -0.235, -0.57), Vector3(0.10, 0.99, 0.06), Vector3(0.10, 0.05, -1.0)]
## A cut: [share of the whole, how it gets there (<1 fast first, >1 fast last), pose]
const CUTS := {
	"swing": [[0.14, 0.6, [Vector3(0.50, 0.02, -0.44), Vector3(0.74, 0.60, 0.30), Vector3(-0.35, 0.10, -0.93)]],
		[0.25, 1.35, [Vector3(0.18, -0.205, -0.62), Vector3(0.30, 0.44, -0.85), Vector3(-0.88, -0.42, -0.25)]],
		[0.33, 0.8, [Vector3(-0.13, -0.255, -0.62), Vector3(-0.82, 0.02, -0.57), Vector3(-0.50, -0.45, 0.74)]],
		[0.52, 0.6, [Vector3(-0.21, -0.285, -0.56), Vector3(-0.93, -0.10, -0.34), Vector3(-0.20, -0.45, 0.87)]]],
	"swing2": [[0.15, 0.6, [Vector3(-0.20, -0.265, -0.52), Vector3(-0.93, 0.06, 0.10), Vector3(-0.20, -0.45, 0.87)]],
		[0.26, 1.35, [Vector3(0.10, -0.225, -0.63), Vector3(-0.26, 0.42, -0.87), Vector3(-0.90, -0.36, 0.05)]],
		[0.35, 0.8, [Vector3(0.40, -0.10, -0.58), Vector3(0.72, 0.56, -0.40), Vector3(-0.55, 0.05, -0.83)]],
		[0.50, 0.6, [Vector3(0.49, -0.07, -0.52), Vector3(0.80, 0.58, -0.06), Vector3(-0.35, 0.10, -0.93)]]],
	"heavy": [[0.22, 0.5, [Vector3(0.30, 0.13, -0.42), Vector3(0.24, 0.66, 0.70), Vector3(0.0, 0.70, -0.70)]],
		[0.31, 1.5, [Vector3(0.24, -0.03, -0.62), Vector3(0.10, 0.56, -0.82), Vector3(-0.20, -0.86, -0.46)]],
		[0.37, 0.7, [Vector3(0.11, -0.29, -0.62), Vector3(-0.14, 0.02, -0.99), Vector3(-0.22, -0.92, 0.10)]],
		[0.58, 0.4, [Vector3(0.10, -0.31, -0.60), Vector3(-0.16, -0.05, -0.98), Vector3(-0.20, -0.95, 0.10)]]]}
var cls := "knight"
var arm_id := ""
var weapon: Node3D                                              # carries `frame` as others expect; the sword's own node
var shield: Node3D
var glow := 0.0
var _hands: Array[Dictionary] = []
var _acts := []
var _sway := Vector2.ZERO; var _swv := Vector2.ZERO
var _kick := 0.0; var _tilt := 0.0; var _down := 0.0; var _gone := 1.0; var _jolt := 0.0
var _block := 0.0; var _up := false; var _away := false
var _t := 0.0
var _trail: MeshInstance3D; var _way := []

func setup(cls_: String) -> void:
	cls = cls_; Light.begin()
	for c in get_children(): c.queue_free()
	_hands.clear(); _acts.clear()
	for i in 2:
		var n := Node3D.new(); add_child(n); var mat := _mat(); var r: RefCounted = Rig.new("arms/hand", mat); _shape(r.mesh, mat, n)
		_hands.append({"n": n, "rig": r, "p": Vector3(0.45, -1.0, -0.55), "q": Quaternion.IDENTITY, "side": 1.0 if i == 0 else -1.0, "grip": 0.0})
	weapon = Node3D.new(); _hands[0].n.add_child(weapon); var ms := _mat(); ms.set_shader_parameter("engrave", 1); ms.set_shader_parameter("calm", 0.2); _shape(Mesh_.mesh("arms/sword"), ms, weapon)
	shield = Node3D.new(); _hands[1].n.add_child(shield); var mh := _mat(); mh.set_shader_parameter("dark_density", 288.0); _shape(Mesh_.mesh("arms/shield"), mh, shield)
	_trail = MeshInstance3D.new(); _trail.mesh = ImmediateMesh.new(); var tm := ShaderMaterial.new(); tm.shader = load("res://dark/look.gd").reads("arms/arc"); _trail.material_override = tm; _trail.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)); add_child(_trail)
func _mat() -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://dark/look.gd").reads("arms/body"); m.set_shader_parameter("near", 1.0); m.set_shader_parameter("dark_density", DENSE); return m
func _shape(mesh: Mesh, mat: Material, to: Node3D) -> void: var m := MeshInstance3D.new(); m.mesh = mesh; m.material_override = mat; m.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)); to.add_child(m)
func arm(id: String) -> void: if id != arm_id: arm_id = id; act("switch")
func tip() -> Vector3: return weapon.global_transform * Vector3(0, 0.93, 0) if weapon else global_position
func show_hands(on: bool) -> void: _down = 0.0 if on else 1.0
func busy(n: String) -> bool: return _acts.any(func(a): return a[0] == n)

func act(n: String) -> void:
	match n:
		"dodge": _kick = 1.0; _tilt = randf_range(0.6, 1.0) * (1.0 if randf() > 0.5 else -1.0)
		"land": _kick = 0.8
		"hurt": _kick = 0.7; _tilt = randf_range(-0.6, 0.6)
		"shieldup": _up = true
		"shielddn": _up = false
		"catch": _away = false; _jolt = 0.8
		"poke", "censer": act("swing")
		_:
			if not LEN.has(n): return
			if n == "block": _jolt = 1.0
			if n == "throw": _away = true
			if CUTS.has(n) or n in ["slam", "leap"]: _acts = _acts.filter(func(a): return not CUTS.has(a[0]) and not a[0] in ["slam", "leap"]); _way.clear()
			_acts.append([n, 0.0, LEN[n]])

static func face(up: Vector3, edge: Vector3) -> Quaternion:
	var y := up.normalized(); var z := (-edge - y * -edge.dot(y)).normalized(); return Basis(y.cross(z), y, z).get_rotation_quaternion()
static func _to(g: Dictionary, e: Array, u: float) -> void: g.p = (g.p as Vector3).lerp(e[0], u); g.q = (g.q as Quaternion).slerp(face(e[1], e[2]), u)
static func _cut(g: Dictionary, k: float, keys: Array) -> void:      # rest -> keys -> rest
	var p0: Vector3 = g.p; var q0: Quaternion = g.q; var t0 := 0.0; var home_p := p0; var home_q := q0
	for i in keys.size():
		var t1: float = keys[i][0]; var p1: Vector3 = keys[i][2][0]; var q1 := face(keys[i][2][1], keys[i][2][2])
		if k < t1:
			var u := pow((k - t0) / (t1 - t0), float(keys[i][1])); var pn: Vector3 = keys[mini(i + 1, keys.size() - 1)][2][0]; var pb: Vector3 = home_p if i < 2 else keys[i - 2][2][0]
			g.p = p0.cubic_interpolate(p1, pb, pn, u) if i > 0 else p0.lerp(p1, u); g.q = q0.slerp(q1, u); return
		p0 = p1; q0 = q1; t0 = t1
	var u2 := smoothstep(0.0, 1.0, (k - t0) / (1.0 - t0)); g.p = p0.lerp(home_p, u2) + Vector3(0, -0.05 * sin(PI * u2), 0); g.q = q0.slerp(home_q, u2)

func move(speed: float, bob: float, turn: Vector2, fall: float, dt: float) -> void:
	_t += dt; var w := clampf(speed / 5.0, 0.0, 1.0)
	# weight: the hands trail behind the eye on a spring and swing past it a little
	var goal := (turn * 0.9 / maxf(dt, 0.004) * 0.016).limit_length(0.10); _swv += ((goal - _sway) * 190.0 - _swv * 19.0) * minf(dt, 0.03); _sway += _swv * minf(dt, 0.03)
	_kick = maxf(0.0, _kick - dt * 3.6); _jolt = maxf(0.0, _jolt - dt * 3.4); _tilt = lerpf(_tilt, 0.0, minf(1.0, dt * 7.0)); _gone = lerpf(_gone, _down, minf(1.0, dt * 12.0))
	var br := sin(_t * 1.55); var br2 := sin(_t * 1.55 - 0.7); var still := 1.0 - w
	var step := Vector3(sin(bob) * 0.020 * w, -absf(cos(bob)) * 0.022 * w, cos(bob * 2.0) * 0.006 * w)
	var r := {"p": REST_R[0], "q": face(REST_R[1], REST_R[2])}; var l := {"p": REST_L[0], "q": face(REST_L[1], REST_L[2])}
	r.p += Vector3(0.0015 * br2, 0.0055 * br, 0.0) * still + step; r.q = (r.q as Quaternion) * Quaternion.from_euler(Vector3(0.016 * br2 * still - 0.05 * absf(sin(bob)) * w, 0.03 * sin(bob) * w, 0.010 * br * still + 0.05 * sin(bob + 0.5) * w))
	l.p += Vector3(0.0, 0.0050 * br2, 0.0) * still + Vector3(-step.x * 0.8, -absf(sin(bob)) * 0.020 * w, 0.03 * sin(bob) * w); l.q = (l.q as Quaternion) * Quaternion.from_euler(Vector3(0.06 * sin(bob) * w, 0.0, 0.012 * br * still))
	_block = move_toward(_block, 1.0 if _up else 0.0, dt * (8.0 if _up else 5.0))
	if _block > 0.0:
		var u := 1.0 - pow(1.0 - _block, 3.0) if _up else smoothstep(0.0, 1.0, _block); _to(l, UP_L, u); l.p += Vector3(0, 0.0035 * br, 0) * u
		_to(r, [Vector3(0.47, -0.27, -0.52), Vector3(0.42, 0.88, 0.02), Vector3(-0.45, 0.0, -0.89)], u * 0.9)
	var fast := false; var arc := false; var grip := 0.0
	for a in _acts:
		a[1] += dt; var k: float = clampf(a[1] / a[2], 0.0, 1.0); var n: String = a[0]
		if CUTS.has(n):
			fast = true; var keys: Array = CUTS[n]; _cut(r, k, keys); arc = k > keys[0][0] + 0.02 and k < keys[2][0] + 0.03; grip = 1.0 if k < keys[2][0] else 0.0
			var u := sin(PI * clampf(k * 1.4, 0.0, 1.0)); l.p += Vector3(0.05, -0.05, 0.05) * u; l.q = (l.q as Quaternion) * Quaternion.from_euler(Vector3(0.0, 0.0, 0.12 * u))      # the shield arm goes back against the swing
			if n == "heavy" and k > keys[2][0] and a.size() == 3: a.append(1); _jolt = 0.7
		match n:
			"slam": fast = true; _cut(r, k, [[0.05, 0.6, [Vector3(0.2, 0.12, -0.44), Vector3(0.1, 0.7, 0.6), Vector3(0, 0.6, -0.8)]], [0.2, 1.2, [Vector3(0.06, -0.32, -0.68), Vector3(-0.05, -0.36, -0.92), Vector3(0, -0.92, 0.36)]], [0.6, 0.5, [Vector3(0.06, -0.34, -0.66), Vector3(-0.05, -0.42, -0.90), Vector3(0, -0.90, 0.42)]]]); arc = k > 0.06 and k < 0.24; if a.size() == 3: a.append(1); _jolt = 1.0
			"leap": _cut(r, k, [[0.35, 0.6, [Vector3(0.30, 0.10, -0.46), Vector3(0.15, 0.80, 0.55), Vector3(0, 0.5, -0.85)]], [0.85, 1.0, [Vector3(0.24, 0.16, -0.44), Vector3(0.10, 0.70, 0.70), Vector3(0, 0.6, -0.8)]]]); l.p += Vector3(0.0, 0.10, -0.05) * sin(PI * k)
			"bash": fast = true; _cut(l, k, [[0.22, 0.6, [Vector3(0.40, -0.24, -0.40), Vector3(0.20, 0.96, 0.10), Vector3(0.35, 0.0, -0.94)]], [0.42, 1.3, [Vector3(0.06, -0.12, -0.80), Vector3(0.04, 0.98, -0.12), Vector3(-0.06, 0.0, -1.0)]], [0.60, 0.7, [Vector3(0.08, -0.13, -0.76), Vector3(0.06, 0.98, -0.08), Vector3(-0.04, 0.0, -1.0)]]])
			"throw": fast = true; _cut(l, k, [[0.25, 0.6, [Vector3(0.60, -0.08, -0.40), Vector3(0.7, 0.6, 0.3), Vector3(0.7, -0.5, -0.4)]], [0.50, 1.3, [Vector3(0.0, -0.10, -0.80), Vector3(-0.4, 0.8, -0.3), Vector3(-0.5, 0.0, -0.9)]]])
			"grow": var u := 1.0 - k; r.p.y -= 0.7 * u * u; l.p.y -= 0.7 * u * u
			"switch": var u := sin(PI * k); r.p.y -= 0.55 * u
	_acts = _acts.filter(func(a): return a[1] < a[2])
	var off := Vector3(-_sway.x, -_sway.y - _kick * _kick * 0.07 - _gone * 0.8 + clampf(-fall * 0.007, -0.05, 0.06), 0.05 * _kick); var j := _jolt * _jolt; var sh := sin(_t * 74.0) * j
	for i in 2:
		var h := _hands[i]; var g: Dictionary = r if i == 0 else l; var sd: float = h.side; var fl := 1.0 - exp(-dt * (120.0 if fast else 22.0))
		h.p = (h.p as Vector3).lerp(g.p, fl); h.q = (h.q as Quaternion).slerp(g.q, fl); h.grip = lerpf(h.grip, grip if i == 0 else maxf(_block * 0.6, j), minf(1.0, dt * 18.0))
		var p: Vector3 = h.p; var q: Quaternion = h.q
		if i == 1: p += Vector3(0.012 * sh, 0.016 * sh - 0.02 * j, 0.085 * j); q = q * Quaternion.from_euler(Vector3(0.20 * j, 0.0, 0.10 * sh))
		else: p += Vector3(0, 0.010 * sh, 0.02 * j)
		if sd < 0.0: q = Quaternion(q.x, -q.y, -q.z, q.w); p.x = -p.x
		var b := Basis.from_euler(Vector3(_sway.y * 0.5, -_sway.x * 0.5, _tilt * 0.14 + _sway.x * 0.5)) * Basis(q) * Basis.from_scale(Vector3(sd, 1, 1))
		(h.n as Node3D).transform = Transform3D(b, p + off * (1.0 if i == 0 else 1.18)); _fingers(h, i, dt)
	shield.visible = not _away; weapon.visible = _gone < 0.95; _streak(dt, arc)

func _fingers(h: Dictionary, i: int, dt: float) -> void:           # they close harder in a blow, and ease one after the other at rest
	var g: RefCounted = h.rig; g.rest(); var k: float = h.grip
	for f in 4: var ease_ := (0.5 + 0.5 * sin(_t * 0.9 - f * 0.55 + i * 2.0)) * (1.0 - k); g.turn("f%d" % f, Vector3(0, -0.075 * ease_ * ease_, 0.0))
	g.turn("th", Vector3(0.0, 0.0, 0.05 * (1.0 - k) * (0.5 + 0.5 * sin(_t * 0.9 + 1.0))))
	var n: Node3D = h.n; var p := n.transform.origin; var sd: float = h.side
	var out := p.x * sd; var elbow := Vector3(sd * (0.30 + 0.55 * out), minf(-0.52, p.y - 0.18) - 0.35 * maxf(0.0, 0.25 - out), maxf(-0.16 - 0.16 * float(h.grip), p.z + 0.18))        # the arm goes back to its elbow, whatever the hand does
	var to := (n.transform.affine_inverse() * elbow - WRIST).normalized(); var from := ARM.normalized(); var a := from.angle_to(to)
	if a > 1.9: to = from.slerp(to, 1.9 / a)
	g.turn("fore", Basis(Quaternion(from, to)).get_euler()); g.pose(dt, 0.0)

func _streak(dt: float, on: bool) -> void:                      # the air a fast blade has cut
	for w in _way: w[2] += dt
	while _way and (_way[0][2] > 0.10 or _way.size() > 12): _way.pop_front()
	if on: var t: Transform3D = _hands[0].n.transform; _way.append([t * Vector3(0, 0.22, 0), t * Vector3(0, 0.945, 0), 0.0])
	var im: ImmediateMesh = _trail.mesh; im.clear_surfaces(); _trail.visible = _way.size() > 1
	if _way.size() < 2: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var n := _way.size() - 1
	for i in n:
		for j in 4:
			var a := (i + j / 4.0) / n; var b := (i + (j + 1) / 4.0) / n; var q := [_arc(i, j / 4.0, 0), _arc(i, j / 4.0, 1), _arc(i, (j + 1) / 4.0, 0), _arc(i, (j + 1) / 4.0, 1)]
			for v in [[0, a, 0.0], [1, a, 1.0], [2, b, 0.0], [2, b, 0.0], [1, a, 1.0], [3, b, 1.0]]: im.surface_set_uv(Vector2(v[1], v[2])); im.surface_add_vertex(q[v[0]])
	im.surface_end()
func _arc(i: int, k: float, e: int) -> Vector3: var n := _way.size(); return (_way[i][e] as Vector3).cubic_interpolate(_way[i + 1][e], _way[maxi(0, i - 1)][e], _way[mini(n - 1, i + 2)][e], k)
