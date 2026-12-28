extends "res://art/monsters/base.gd"
## IT: a cairn of tablets with a mouth, wearing your skulls and your crown, and two hands bigger than you that pull it along.
## how: "bite" "stomp" "spit" "leap" "swallow" "hand" (one hand comes down). rage 0..1: more teeth, less patience.
const M := 1.75
var rage := 0.0
var _hands := []                                                # [{node, rig, side, p, r, curl}, ...] left (+x), right
var _gone := false
var _open := 1.0
var _drag := 0.0
var _soft := 0.0                                                # 0..1 the soft place shows (stunned with its mouth open)
func opened(k: float) -> void: _soft = bump(k, 0.0, 0.1) * (1.0 - bump(k, 0.85, 1.0))
func _build(_id: int) -> void:
	model("it", Vector3(4.0, 7.0, 4.0)); mat.set_shader_parameter("chief", 1.7); mat.set_shader_parameter("angry", 0.45); tall = 4.3; last = 4.2; shadow(2.6)
	hang("head", "top", Vector3(0, 1.9, 0)); hang("mouth", "head", Vector3(0, 0.1, 0.75))
	for s in [1.0, -1.0]:
		var n := Node3D.new(); n.scale = Vector3(s, 1, 1); body.add_child(n); var mt: ShaderMaterial = Mats.flesh(int(mat.get_shader_parameter("who"))); var r := Rig.new("it_hand", mt)
		var m := MeshInstance3D.new(); m.mesh = r.mesh; m.material_override = mt; m.custom_aabb = AABB(Vector3(-3, -3, -5), Vector3(6, 6, 8)); n.add_child(m)
		_hands.append({"n": n, "rig": r, "mat": mt, "s": s, "p": Vector3(1.75 * s, 0.25, 1.5), "r": Vector3.ZERO, "c": 0.2})
	anchors["hand"] = _hands[1].n
func _mouth(open: float, wide := 1.0) -> void: _open = open; rig.shift("lipu", Vector3(0, (open - 1.0) * 0.4, 0)); rig.shift("lipd", Vector3(0, (1.0 - open) * 0.4, 0)); rig.size("lipu", Vector3(wide, 1, 1)); rig.size("lipd", Vector3(wide, 1, 1))
func _hand(i: int, p: Vector3, r: Vector3, curl: float, dt: float, speed: float) -> void:     # p for the left one (+x), the right one is its mirror
	var h: Dictionary = _hands[i]; var f := 1.0 - exp(-dt * speed); h.p = h.p.lerp(Vector3(p.x * h.s, p.y, p.z), f); h.r = h.r.lerp(r, f); h.c = lerpf(h.c, curl, f)
	var n: Node3D = h.n; n.position = h.p; n.basis = Basis.from_euler(Vector3(h.r.x, h.r.y * h.s, h.r.z * h.s)) * Basis.from_scale(Vector3(h.s, 1, 1))
	var g: RefCounted = h.rig; g.rest()
	for j in 4: var tap: float = 0.22 * maxf(0.0, sin(clock * 7.0 - j * 0.9)) * h.get("tap", 0.0); g.turn("f%da" % j, Vector3(h.c * 0.9 - tap, 0, (j - 1.5) * 0.02)); g.turn("f%db" % j, Vector3(h.c * 1.3, 0, 0))
	g.turn("thumb", Vector3(h.c * 0.6, h.c * 0.7, 0))
	var elbow: Vector3 = n.transform.affine_inverse() * (Vector3(1.15 * h.s, 1.7, 0.1) + rig.at("mid").origin - Vector3(0, 0.55 * M, 0)); var d := elbow - Vector3(0, 0, -0.07); var l := d.length()     # the forearm reaches back into the cloak, however far that is
	g.turn("fore", Vector3(asin(clampf(d.y / l, -1, 1)), atan2(-d.x, -d.z), 0)); g.size("fore", Vector3(1, 1, l / 1.27)); g.settle("fore"); g._ss[g.names.fore] = Vector3(1, 1, l / 1.27); g.pose(dt, 0.0)

func _act(n: String, k: float, dt: float) -> void:
	var r := rig; r.rest(); var t := clock * (1.0 + 0.5 * rage); var a := 0.0; var speed := 9.0; var y := 0.0; var br := sin(t * 1.4); var hs := 9.0
	var p := [Vector3(1.75, 0.22, 1.5), Vector3(1.75, 0.22, 1.5)]; var q := [Vector3(0, -0.25, 0), Vector3(0, -0.25, 0)]; var c := [0.12, 0.12]
	r.turn("mid", Vector3(0.015 * br, 0, 0.015 * sin(t * 0.8))); r.turn("top", Vector3(0.03 * br, 0, 0.05 * sin(t * 0.7))); var mouth := 0.72 + 0.1 * br; _hands[0]["tap"] = 0.0; _hands[1]["tap"] = 0.0
	match n:
		"sleep": mouth = 0.35 + 0.15 * maxf(0.0, sin(t * 0.9)); r.turn("mid", Vector3(0.16, 0, 0)); y = -0.25 + 0.05 * sin(t * 0.9); speed = 4.0; _hands[0]["tap"] = 1.0
		"idle": mouth = 0.55 + 0.22 * absf(sin(t * 5.0)) * step_(sin(t * 0.7)); _hands[0]["tap"] = 1.0; r.turn("head", Vector3(0, 0.1 * sin(t * 0.6), 0))     # it goes on talking
		"walk":                                                          # pulls itself along, hand over hand
			_drag += dt * 3.4; var s := sin(_drag); hs = 14.0; speed = 14.0
			for i in 2: var f := _drag + i * PI; var up := maxf(0.0, cos(f)); p[i] = Vector3(1.55 + 0.25 * up, 0.22 + 0.9 * up, 1.7 + 1.0 * sin(f)); q[i] = Vector3(-0.5 * up, -0.2, 0); c[i] = 0.75 - 0.6 * up if sin(f) < 0.6 else 0.2
			r.turn("foot", Vector3(0, 0.12 * s, 0.05 * s)); r.turn("mid", Vector3(0.2 + 0.05 * absf(s), 0.1 * s, -0.05 * s)); r.turn("top", Vector3(-0.1, 0, -0.08 * s)); mouth = 0.6 + 0.25 * absf(s); y = 0.08 * absf(s)
		"wind":
			a = k; var u := smoothstep(0.0, 0.5, k); var sh := 0.02 * sin(t * 45.0) * k; hs = 12.0; speed = 12.0
			match how:
				"stomp": y = 1.25 * u; r.turn("mid", Vector3(-0.2 * u, 0, sh)); mouth = 0.3; for i in 2: p[i] = Vector3(2.0, 0.22 + 3.4 * u, 1.2); q[i] = Vector3(-0.9 * u, 0, 0); c[i] = 0.9 * u
				"spit": r.turn("mid", Vector3(-0.35 * u, 0, 0)); r.turn("head", Vector3(-0.1 * u, 0, sh)); mouth = 0.25; r.size("lipu", Vector3(1.0 - 0.35 * u, 1, 1.2)); r.size("lipd", Vector3(1.0 - 0.35 * u, 1, 1.2)); r.size("mid", Vector3(1.0 + 0.14 * k, 1, 1.0 + 0.14 * k)); for i in 2: p[i] = Vector3(1.4, 1.5 * u + 0.2, 1.2); q[i] = Vector3(-1.2 * u, 0.4, 0)
				"leap": y = -0.75 * u; r.size("foot", Vector3(1.0 + 0.16 * u, 1.0 - 0.22 * u, 1.0 + 0.16 * u)); r.turn("mid", Vector3(0.2 * u, 0, sh)); mouth = 0.45; for i in 2: p[i] = Vector3(1.9, 0.2, 0.9 - 0.7 * u); c[i] = 0.55
				"swallow": mouth = 1.0 + 1.1 * u + 2.0 * sh; r.turn("mid", Vector3(0.28 * u, 0, 0)); r.shift("tongue", Vector3(0, -0.1, 0.9 * u)); for i in 2: p[i] = Vector3(1.15, 1.3 * u + 0.2, 2.0); q[i] = Vector3(-0.3, 0.7 * u, 1.2 * u); c[i] = 0.35 + 0.2 * sin(t * 9.0)
				"hand": p[1] = Vector3(1.0, 0.2 + 3.6 * u, 1.2); q[1] = Vector3(-1.0 * u, 0, 0); c[1] = 0.05; r.turn("mid", Vector3(-0.1 * u, 0.3 * u, 0)); mouth = 1.0
				_: r.turn("mid", Vector3(-0.32 * u, 0, sh)); r.shift("foot", Vector3(0, 0, -0.5 * u)); mouth = 0.8 + 1.15 * u; r.turn("head", Vector3(-0.15 * u, 0, sh)); for i in 2: p[i] = Vector3(1.9, 0.2, 1.9); c[i] = 0.7 * u
		"strike":
			a = 1.0; speed = 40.0; hs = 40.0
			match how:
				"stomp": y = -0.35 * (1.0 - smoothstep(0.3, 1.0, k)); r.size("foot", Vector3(1.2 - 0.2 * k, 0.8 + 0.2 * k, 1.2 - 0.2 * k)); mouth = 1.5; for i in 2: p[i] = Vector3(2.2, 0.2, 1.8); q[i] = Vector3(0, 0.2, 0); c[i] = 0.0
				"spit": r.turn("mid", Vector3(0.35, 0, 0)); mouth = 1.35; r.shift("tongue", Vector3(0, 0, 0.7)); for i in 2: p[i] = Vector3(1.8, 0.6, 1.2)
				"leap": y = 3.0 * sin(PI * k); r.size("foot", Vector3(0.9, 1.12, 0.9)); mouth = 1.6; r.turn("mid", Vector3(0.45 * k, 0, 0)); for i in 2: p[i] = Vector3(2.3, 2.6, 0.6 + 1.6 * k); q[i] = Vector3(-0.4 + 0.9 * k, 0, 0); c[i] = 0.3
				"swallow": mouth = 2.1 - 1.9 * k; r.turn("mid", Vector3(0.5, 0, 0)); r.shift("tongue", Vector3(0, 0, 1.0 - k)); for i in 2: p[i] = Vector3(0.7, 1.4, 2.0); q[i] = Vector3(-0.3, 0.9, 1.2); c[i] = 0.9
				"hand": p[1] = Vector3(0.6, 0.18, 3.0); q[1] = Vector3(0.05, 0.1, 0); c[1] = 0.0; r.turn("mid", Vector3(0.3, -0.25, 0))
				_: r.shift("foot", Vector3(0, 0, 0.5)); r.turn("mid", Vector3(0.55, 0, 0)); r.turn("head", Vector3(-0.2, 0, 0)); mouth = 1.95 - 1.8 * bump(k, 0.35, 0.7); for i in 2: p[i] = Vector3(1.6, 0.2, 2.2); c[i] = 0.8
		"after":
			var u := 1.0 - smoothstep(0.3, 1.0, k); mouth = lerpf(0.7, 0.3 + 0.25 * absf(sin(k * 16.0)), u); r.turn("mid", Vector3(0.3 * u, 0, 0)); r.turn("top", Vector3(0.15 * u, 0, 0)); if how == "leap": y = -0.4 * u; r.size("foot", Vector3(1.0 + 0.2 * u, 1.0 - 0.2 * u, 1.0 + 0.2 * u))
		"rise": speed = 30.0; hs = 30.0; var u := 1.0 - k; a = 0.5 * u; y = -4.6 * u * u; for i in 2: p[i] = Vector3(1.75, 0.22, 1.5 + 0.4 * u); c[i] = 0.7 * u
		"stun": r.turn("mid", Vector3(-0.1, 0.1 * sin(t * 4.0), 0.1 * sin(t * 5.0))); r.turn("top", Vector3(0.1, 0, 0.2 * sin(t * 5.0))); mouth = 1.2 + 0.7 * _soft; r.turn("mid", Vector3(0.35 * _soft, 0, 0)); r.shift("tongue", Vector3(0.1, -0.2, 0.7 + 0.5 * _soft)); for i in 2: p[i] = Vector3(2.4, 0.2, 0.7); q[i] = Vector3(0, 0.6, PI * 0.9)
	if rage > 0.0: r.turn("top", Vector3(0, 0, 0.03 * rage * sin(t * 31.0)))
	_mouth(mouth + 0.15 * rage); r.shift("foot", Vector3(0, y, 0)); r.pose(dt, speed); angry(a * 0.55); if _shadow: _shadow.scale = Vector3.ONE * clampf(1.0 - y * 0.18, 0.4, 1.3)
	for i in 2: _hand(i, p[i] + Vector3(0, (minf(y, 0.0) if n == "rise" else 0.0), 0), q[i], c[i], dt, hs); _hands[i].mat.set_shader_parameter("angry", a * 0.55)
static func step_(x: float) -> float: return 1.0 if x > 0.0 else 0.0
func hurt(dir := Vector3.ZERO) -> void:
	super(dir); rig.kick("top", Vector3(-0.12, 0, 0.12 if randf() > 0.5 else -0.12)); rig.kick("mid", Vector3(-0.05, 0, 0))
func _process(dt: float) -> void: super(dt); for h in _hands: h.mat.set_shader_parameter("hurt", _hurt)
func _dying(k: float) -> void:                                          # it wants to say one more thing, and cannot find the words
	var dt := get_process_delta_time(); var r := rig; angry(0.0)
	if k < 0.52:
		r.rest(); var u := k / 0.52; var s := sin(u * 60.0) * u; r.turn("mid", Vector3(-0.15 * u, 0, 0.05 * s)); r.turn("top", Vector3(-0.1, 0, 0.12 * s)); _mouth(0.4 + 1.0 * absf(sin(u * 13.0)) * (1.0 - u) + 1.0 * u); r.shift("foot", Vector3(0.03 * s, -0.5 * u * u, 0)); r.size("foot", Vector3(1.0 + 0.1 * u, 1.0 - 0.15 * u, 1.0 + 0.1 * u)); r.pose(dt, 20.0)
		for i in 2: _hand(i, Vector3(1.2, 1.2 + 0.8 * u, 2.0), Vector3(-0.8, 0.3, 0.5), 0.3 + 0.4 * s, dt, 6.0); _hands[i].mat.set_shader_parameter("angry", 0.0)
	else:
		if not _gone: _gone = true; r.part_with(Vector3(0, 0.6, 0.5), 2.0); for h in _hands: h.rig.part_with(Vector3(0.3, 0.3, 0.3), 1.6)
		r.fall(dt, 0.5); for h in _hands: h.rig.fall(dt, 0.1 - h.n.position.y); h.mat.set_shader_parameter("die", bump(k, 0.75, 1.0))
		mat.set_shader_parameter("die", bump(k, 0.6, 1.0))
