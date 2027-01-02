extends RefCounted
## One moment of a fight in the final look, staged in the game's own measures (data/train.json: x = 0 is the coupling behind the engine, deck 1.2, z = +1.9 the near edge) and seen from the game's camera.
## The train stands, the land runs to -x. Bodies move smoothly; drawn bangs and smoke change 12 times a second.
enum {HIP, CHEST, HEAD, HL, HR, FL, FR, EL, ER, KL, KR, JAW, HAT, TOOL, NECK, SCE, SCM, TAIL, SL, SR, LL, LR}
const V := 13.0          # metres a second
const DECK := 1.21
const ENG := 4.35
const SHOT := 1.0        # the gun goes off at this second
const GUNP := Vector3(-1.5, 1.21, 1.5)
const HITAT := Vector3(1.9, .62, 5.3)
const PIMX := -4.95
const GASP := Vector3(-7.05, 1.21, .95)
const SWAT := Vector3(-8.5, 2.35, 2.75)
const BIGP := Vector3(-5.6, .7, -7.9)
var k; var host: Node3D; var night := false
var engine; var guns := []; var helper; var oona; var pim; var gask; var riders := []; var third; var burst; var climb; var swat; var big
var track: MultiMesh; var bangs := []; var force: MultiMesh; var swoosh: MultiMesh; var spark: MultiMesh; var streak: MultiMesh; var drops: MultiMesh
var sky: ShaderMaterial; var land := []      # [MultiMesh, [[x, y, z, size, turn], ...], length after which it comes again]
var air: MultiMesh; var pb := PackedFloat32Array()
static func R(x: float, y: float, z: float) -> Basis: return Basis.from_euler(Vector3(deg_to_rad(x), deg_to_rad(y), deg_to_rad(z)))
static func X(b: Basis, p: Vector3) -> Transform3D: return Transform3D(b, p)
static func sq(y: float) -> Basis: return Basis.from_scale(Vector3(1.0 / sqrt(y), y, 1.0 / sqrt(y)))
static func bump(t: float, a: float, b: float) -> float: return sin(clampf((t - a) / (b - a), 0, 1) * PI)
static func rnd(i: float) -> float: return fposmod(sin(i * 127.1 + 11.7) * 43758.5453, 1.0)
func glob(n: String, v) -> void: RenderingServer.global_shader_parameter_set(n, v)
const DAY := {sun = Vector3(-.46, .58, .62), lit = Vector3(1.08, .99, .80), shd = Vector3(.56, .48, .78), haze = Vector3(1.0, .80, .62), haze2 = Vector3(.58, .42, .68), air = Vector4(24, 62, .62, 0), ink = Vector3(.105, .05, .165),
	c0 = "#ffe49a", c1 = "#ffc877", c2 = "#fb9d6e", c3 = "#e2738a", d0 = "#2f1c52", d1 = "#4b2c70", d2 = "#87478a", sunc = "#fff6cc", disc = Vector4(.60, .075, .036, 1.0), smoke = "#ffe9cc", gulp = "#4f3080"}
const NIGHT := {sun = Vector3(.30, .80, .52), lit = Vector3(.50, .67, .99), shd = Vector3(.27, .32, .66), haze = Vector3(.27, .45, .66), haze2 = Vector3(.19, .17, .42), air = Vector4(24, 62, .66, 0), ink = Vector3(.055, .035, .13),
	c0 = "#62a6bd", c1 = "#4583ab", c2 = "#3c5f9c", c3 = "#37427f", d0 = "#1d1846", d1 = "#2c2760", d2 = "#45408c", sunc = "#f2f6df", disc = Vector4(.62, .05, .030, 1.0), smoke = "#9fb4e0", gulp = "#37308a"}
static func col3(h: String) -> Vector3: var c := Color(h); return Vector3(c.r, c.g, c.b)
func light() -> void:
	var m: Dictionary = NIGHT if night else DAY; glob("g_sun", (m.sun as Vector3).normalized()); for q in ["lit", "shd", "haze", "haze2", "air", "ink"]: glob("g_" + q, m[q])
	for q in ["c0", "c1", "c2", "c3", "d0", "d1", "d2", "sunc"]: sky.set_shader_parameter(q, col3(m[q]))
	sky.set_shader_parameter("sun", m.disc); sky.set_shader_parameter("mouth", Vector2(.0, .0)); sky.set_shader_parameter("storm", 0.0)
	glob("g_box", Vector4(-2.5, 1.5, .5, 15.0)); glob("g_roll", Vector4(-7.5, .050, 0, 0))
	glob("g_lampc0", Vector3(1.0, .52, .16)); glob("g_lampc1", Vector3(1.0, .80, .38)); glob("g_lampc2", Vector3(1.0, .74, .36)); glob("g_lampc3", Vector3(1.0, .86, .46))
## a strip of things that comes round again after `long` metres, runs at `f` of our speed
func strip(n: String, l: Array, long: float, casts := false, f := 1.0) -> void: var mm: MultiMesh = k.put(n, l.size(), k.still, k.cast_still if casts else null); land.append([mm, l, long, f])
func build(kit, h: Node3D, dark: bool) -> void:
	k = kit; host = h; night = dark; var I := Transform3D()
	var q := QuadMesh.new(); q.size = Vector2(1, 1); var sn := MeshInstance3D.new(); sn.mesh = q; sky = ShaderMaterial.new(); sky.shader = preload("res://shade/sky.gdshader"); sky.set_shader_parameter("wash", k.wash); sky.render_priority = -100; sn.material_override = sky; sn.custom_aabb = AABB(Vector3(-500, -500, -500), Vector3(1000, 1000, 1000)); k.root.add_child(sn)
	light()
	k.put("ground", 1, k.still); track = k.put("track", 4, k.still)
	k.place(k.put("larder", 1, k.still, k.cast_still), 0, X(R(0, 0, 0), Vector3(-3.85, 0, 0))); k.place(k.put("hatstand", 1, k.still, k.cast_still), 0, X(R(0, 0, .3), Vector3(-11.05, 0, 0)))
	var c := [[], []]; var rng := RandomNumberGenerator.new(); rng.seed = 7
	for row in 3:                                                # the golden wall: three rows, closer the further
		var z: float = [-9.9, -11.3, -12.9][row]; var d: float = [3.4, 3.0, 2.8][row]; var x := -26.0
		while x < 30.0:
			if row > 0 or rng.randf() < .55: c[rng.randi() % 2].append([x + rng.randf_range(-.5, .5), -.25, z + rng.randf_range(-.4, .4), rng.randf_range(.85, 1.1), 0.0])
			x += d
	for v in 2: strip("corn%d" % v, c[v], 56.0)
	var tu := []; for i in 54: var z := rng.randf_range(2.9, 9.5) if i % 3 else rng.randf_range(-8.5, -2.9); tu.append([rng.randf_range(-22, 22), -.22, z, rng.randf_range(.7, 1.3), 0.0])
	strip("tuft", tu, 44.0)
	strip("rock", [[-9.5, -.3, -6.6, .8, 0], [13.0, -.3, 7.9, .9, 0]], 52.0, true); strip("hay", [[9.5, -.2, -6.4, 1.05, 0], [11.6, -.2, -7.4, 1.0, 0], [-14.5, -.2, 8.4, 1.1, 0]], 52.0, true)
	strip("pole", [[-13.0, -.2, -5.4, 1.0, 0], [3.5, -.2, -5.4, 1.0, 0], [20.0, -.2, -5.4, 1.0, 0]], 49.5, true)
	strip("barn", [[9.5, .2, -16.0, .85, 0], [-31.0, .2, -16.5, .8, 0]], 84.0, false, 1.0); strip("tree", [[5.2, .2, -15.6, .95, 0], [-13.0, .2, -15.8, 1.0, 0], [15.5, .2, -15.4, .8, 0]], 84.0, false, 1.0); strip("hill", [[-24, 7.0, -24.0, .8, 0], [24.0, 7.0, -24.0, .8, 0]], 96.0, false, .25)
	engine = Kit_Fig("engine"); guns = [Kit_Fig("gun"), Kit_Fig("gun"), Kit_Fig("gun")]; helper = Kit_Fig("helper")
	oona = Kit_Fig("oona"); pim = Kit_Fig("pim"); gask = Kit_Fig("gaskell"); riders = [Kit_Fig("bumpkin"), Kit_Fig("bumpkin")]; burst = Kit_Fig("burst"); third = Kit_Fig("bumpkin"); climb = Kit_Fig("burr"); swat = Kit_Fig("burr"); big = Kit_Fig("luncher")
	for v in 3: bangs.append(k.put("bang%d" % v, 3, k.still))
	force = k.put("force", 3, k.still); swoosh = k.put("swoosh", 1, k.still); spark = k.put("spark", 40, k.still); streak = k.put("streak", 160 if night else 40, k.still); drops = k.put("drop", 12, k.still); air = k.airy()
func puff(p: Vector3, s: float, kind: int, c: Color, seed_ := 0.0, age := 0.0, turn := 0.0) -> void: pb.append_array(PackedFloat32Array([s, 0, 0, p.x, 0, s, 0, p.y, 0, 0, s, p.z, c.r, c.g, c.b, 1.0, kind, seed_, age, turn]))
func dab(p: Vector3, along: Vector3, w: float, c: Color, seed_ := 0.0, kind := 3) -> void: pb.append_array(PackedFloat32Array([along.x, 0, 0, p.x, along.y, w, 0, p.y, along.z, 0, 1, p.z, c.r, c.g, c.b, 1.0, kind, seed_, 0, 0]))
static func out(x: float) -> float: x = clampf(x, 0, 1); return 1 - (1 - x) * (1 - x) * (1 - x)
func Kit_Fig(n: String): return k.Fig.new(k, n, 1.0 if n in ["oona", "pim", "gaskell"] else .85, .45 if n in ["oona", "pim", "gaskell"] else 0.0 if n in ["engine", "gun"] else .2)
func hide(mm: MultiMesh, i: int) -> void: mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -300, 0)))
## turned to the eye, z towards it, roll in degrees
func bill(p: Vector3, s: float, roll := 0.0) -> Transform3D:
	var c: Camera3D = host.cam; var b := c.global_transform.basis; return Transform3D(b * Basis(Vector3(0, 0, 1), deg_to_rad(roll)) * Basis.from_scale(Vector3.ONE * s), p)
## a flat wedge along d, seen from the eye
func wedge(p: Vector3, d: Vector3, l: float, w: float) -> Transform3D:
	var e: Vector3 = (host.cam.global_position - p).normalized(); var x := d.normalized(); var y := e.cross(x).normalized(); return Transform3D(Basis(x * l, y * w, x.cross(y)), p)
func pose(t: float) -> void:
	var t12 := floorf(t * 12.0 + .001) / 12.0; var chug := sin(t * V / .8); pb.clear()
	glob("g_time", t); glob("g_hand", floorf(t * 6.0)); glob("g_dist", t * V)
	for i in 4: track.set_instance_transform(i, X(Basis(), Vector3(-36 + i * 18 - fposmod(t * V, 18.0), 0, 0)))
	for q: Array in land:
		for i in q[1].size(): var l: Array = q[1][i]; var h: float = q[2] * .5; k.place(q[0], i, X(Basis.from_scale(Vector3.ONE * l[3]), Vector3(fposmod(l[0] - (t - 1.1) * V * q[3] + h, q[2]) - h, l[1], l[2])))
	_engine(t, chug); _guns(t); _oona(t); _pim(t); _gask(t); _riders(t, t12); _small(t); _big(t); _smoke(t12); _air(t, t12)
	air.instance_count = pb.size() / 20; air.buffer = pb
func _engine(t: float, chug: float) -> void:
	var at := Vector3(ENG, .025 * chug, 0); engine.at(X(R(0, 0, .5 * chug), at)); var a := -t * V / .56
	engine.bone(1, X(Basis(Vector3(0, 0, 1), a), Vector3(1.05, .56, .62))); engine.bone(2, X(Basis(Vector3(0, 0, 1), a), Vector3(-.85, .56, .62))); engine.bone(3, X(Basis(Vector3(0, 0, 1), a * 1.8), Vector3(-2.9, .44, .62)))
	var c := Vector3(cos(a) * .24, sin(a) * .24 + .56, .62); engine.p(4, Vector3(1.05, 0, 0) + c)
	var sw := sin(t * 5.1) * 7.0; engine.bone(5, X(R(sw, -64, -14 + sw * .4), Vector3(2.50, 2.50, .42))); engine.bone(6, X(R(0, 0, sin(t * 7.0) * 26), Vector3(1.05, 3.85, .55))); engine.send()
	var fl := .9 + .1 * sin(floorf(t * 12.0) * 2.4)
	glob("g_lamp0", Vector4(ENG - 2.2, 1.95, .9, (3.6 if night else 2.6) * fl)); glob("g_lamp1", Vector4(ENG + 5.6, 1.6, 1.2, 6.0 if night else 0.0)); glob("g_lamp2", Vector4(-7.3, 2.1, 1.6, 5.2 if night else 0.0))
	var f := 1.0 - clampf((t - SHOT) / .30, 0, 1) if t >= SHOT else 0.0; var m := muzzle(); if t - SHOT > .05: m = HITAT + Vector3(0, .6, .2)
	glob("g_lamp3", Vector4(m.x, m.y + .3, m.z, (6.0 if night else 3.6) * sqrt(f)) if f > 0.0 or not night else Vector4(-.55, 2.1, 1.7, 4.2))
func aim() -> float: return -atan2(HITAT.z - GUNP.z, HITAT.x - GUNP.x)
func muzzle() -> Vector3: return GUNP + Vector3(0, 1.04, 0) + Basis(Vector3.UP, aim()) * Vector3(1.55, .08, 0)
func _guns(t: float) -> void:
	var r := t - SHOT; var kick := 0.0
	if r >= 0.0: kick = exp(-r * 5.0) * minf(r / .03, 1.0)
	var g = guns[0]; g.at(X(R(0, 0, 0), GUNP) * X(Basis.from_scale(Vector3.ONE * 1.22), Vector3.ZERO)); g.bone(0, Transform3D()); g.bone(1, X(Basis(Vector3.UP, aim()) * R(0, 0, kick * 7), Basis(Vector3.UP, aim()) * Vector3(-.10 * kick, 0, 0)))
	var b: Basis = Basis(Vector3.UP, aim()) * R(0, 0, 3 + kick * 17); g.bone(2, X(b * Basis.from_scale(Vector3(1.0 - .16 * kick, 1.0 + .10 * kick, 1.0 + .10 * kick)), Vector3(0, .80 + kick * .05, 0) + b * Vector3(-.52 * kick, 0, 0))); g.bone(3, X(Basis(Vector3.UP, aim()) * Basis(Vector3(0, 0, 1), t * 2), Basis(Vector3.UP, aim()) * Vector3(-.02, .50, .46))); g.send()
	g = guns[1]; g.at(X(Basis.from_scale(Vector3.ONE * 1.15), Vector3(-1.5, DECK, -1.5))); var y := Basis(Vector3.UP, deg_to_rad(62 + 4 * sin(t * 1.3))); g.bone(1, X(y, Vector3.ZERO)); g.bone(2, X(y * R(0, 0, 14), Vector3(0, .80, 0))); g.bone(3, X(y, y * Vector3(-.02, .5, .46))); g.send()
	g = guns[2]; g.at(X(Basis.from_scale(Vector3.ONE * 1.25), Vector3(-11.05, 1.69, 0))); y = Basis(Vector3.UP, deg_to_rad(-48 + 4 * sin(t * 1.1))); g.bone(1, X(y, Vector3.ZERO)); g.bone(2, X(y * R(0, 0, 8), Vector3(0, .80, 0))); g.bone(3, X(y, y * Vector3(-.02, .5, .46))); g.send()
	helper.at(X(Basis.from_scale(Vector3.ONE * 1.25), Vector3(-9.0, DECK, -1.35))); helper.bone(1, X(R(0, -24 + 8 * sin(t * 2), 6), Vector3(0, .62, 0))); helper.bone(2, X(R(0, -24 + 8 * sin(t * 2), 6) * R(t * 260, 0, 0), Vector3(0, .80, 0) + R(0, -24, 0) * Vector3(-.38, 0, 0))); helper.send()
## hands and feet in the space of the body; c = turn of the chest over the hips
func body(f, hip: Transform3D, c: Basis, up: float, head: Transform3D, sh: Vector3, leg: Vector3) -> void:
	f.bone(HIP, hip); var ch := hip * X(c, Vector3(0, up * .5, 0)) * X(Basis(), Vector3(0, up * .5, 0)); f.bone(CHEST, ch); f.bone(HEAD, ch * head)
	f.bone(SL, ch * X(Basis(), sh)); f.bone(SR, ch * X(Basis(), Vector3(-sh.x, sh.y, sh.z))); f.bone(LL, hip * X(Basis(), leg)); f.bone(LR, hip * X(Basis(), Vector3(-leg.x, leg.y, leg.z)))
func _oona(t: float) -> void:
	# thrown back by the gun: body first, neck after it, cap last
	var r := t - SHOT; var q := 0.0
	if r > 0: q = minf(r / .05, 1.0) * exp(-maxf(r - .10, 0) * 3.2)
	var f = oona; var d := Basis(Vector3.UP, aim()) * Vector3(-1.42, 0, .0); f.at(X(R(0, 90 + rad_to_deg(aim()), 0) * (1.30), GUNP + Vector3(0, 0, -.10) + d))
	var hip := X(R(-16 * q, 0, 0), Vector3(0, .66 - .08 * q, -.10 - .34 * q)); body(f, hip, R(6 - 20 * q, 0, 4 * q), .24, X(R(8 * q - 6, 6, -8 * q) * 1.35, Vector3(.02, .84 - .10 * q, .10 + .10 * q)), Vector3(.27, .16, 0), Vector3(.13, -.12, 0))
	f.bone(NECK, f.t[CHEST] * X(Basis(), Vector3(0, .66, .05 - .30 * q)))
	var hd: Transform3D = f.t[HEAD]; f.bone(JAW, hd * X(R(8 + 34 * q, 0, 0), Vector3(0, -.05, .12))); f.bone(HAT, hd * X(R(-8 - 20 * q, 0, 8 * q), Vector3(0, .12 + .07 * q, -.02 - .05 * q)))
	# wings hold on to the handles of the gun
	var g := Vector3(0, .80 + .12 * q, .70 - .42 * q); f.bone(HL, X(R(100, 0, 20), g + Vector3(.20, 0, 0))); f.bone(HR, X(R(100, 0, -20), g + Vector3(-.20, 0, 0))); f.bend(EL, SL, HL, .74, Vector3(1, -.6, -.3)); f.bend(ER, SR, HR, .74, Vector3(-1, -.6, -.3))
	f.bone(FL, X(R(-8 * q, 24, 0), Vector3(.20, .05, .16))); f.bone(FR, X(R(-50 * q, -22, 0), Vector3(-.20, .05 + .30 * q, -.02 + .46 * q))); f.bend(KL, LL, FL, .62, Vector3(.3, 0, 1)); f.bend(KR, LR, FR, .62, Vector3(-.3, 0, 1))
	f.bone(TAIL, hip * X(R(-20 * q + 6 * sin(t * 20), 0, 0), Vector3(0, -.02, -.28))); f.bone(TOOL, f.t[CHEST] * X(R(10, -10, 40), Vector3(-.62 - .1 * q, -.10 + .22 * q, .22))); f.p(SCM, (f.t[CHEST].origin + f.t[TOOL].origin) * .5 + Vector3(.12, -.12, .22)); var wv := sin(t * 14) * .10; f.p(23, f.t[CHEST] * Vector3(-.34, .80 + wv, -.20)); f.p(22, f.t[CHEST] * Vector3(-1.10, 1.02 - wv * 1.6, -.62)); f.send()
func _pim(t: float) -> void:
	# short legs, big shell
	var f = pim; var ph := t * 17.0 + 1.5; var x := PIMX + (t - 1.0) * 1.5; f.at(X(R(0, 62, 0) * 1.42, Vector3(x, DECK, 1.05))); var bob := absf(sin(ph)) * .10
	var hip := X(R(-10, 8 * sin(ph), 7 * cos(ph)) * sq(1.0 + .07 * sin(ph * 2)), Vector3(0, .44 + bob, 0)); body(f, hip, R(-8, 0, -4 * cos(ph)), .20, X(R(-10, -22, 6 * sin(ph)) * 1.12, Vector3(0, .36, .05)), Vector3(.33, .08, .06), Vector3(.18, -.14, 0))
	f.bone(HAT, f.t[HEAD] * X(R(-9, 0, 6 * sin(ph + 1)), Vector3(0, .15 + .05 * absf(cos(ph)), -.02))); f.bone(TAIL, f.t[HAT] * X(R(-62, 0, 0) * Basis.from_scale(Vector3.ONE * (1.1 + .25 * sin(floorf(t * 12) * 2.1))), Vector3(0, .34, .40)))
	f.bone(TOOL, f.t[CHEST] * X(R(20, 0, -24 + 5 * sin(ph)) * 1.18, Vector3(.10, .04, .56)))
	var s: Transform3D = f.t[TOOL]; f.bone(HL, s * X(R(0, 0, 90) , Vector3(.06, -.12, .20))); f.bone(HR, s * X(R(0, 0, -80), Vector3(-.06, -.30, .20))); f.bend(EL, SL, HL, .62, Vector3(1, .1, .2)); f.bend(ER, SR, HR, .62, Vector3(-1, -.2, .2))
	for i in 2:
		var a := ph + i * PI; var fo := Vector3(.16 - .32 * i, maxf(cos(a), 0) * .24 + .07, sin(a) * .50); f.bone(FL + i, X(R(-sin(a) * 40, 0, 0) * 1.25, fo)); f.bend(KL + i, LL + i, FL + i, .46, Vector3(0, .2, 1))
	f.send()
func _gask(t: float) -> void:
	# the swing: wound up on his left, through, and after it the whole badger
	var f = gask; var u := clampf((t - (SHOT - .12)) / .22, 0, 1); u = u * u * (3 - 2 * u); var back := clampf((t - SHOT - .30) / .35, 0, 1); var a := lerpf(90, -36, u) + back * 40
	f.at(X(R(0, 6, 0) * 1.22, GASP))
	var hip := X(R(6, a * .25, 0), Vector3(0, .62 - .06 * u, .04)); body(f, hip, R(12, a * .55, -6), .24, X(R(-14, -a * .55 - 14, 5) * 1.28, Vector3(0, .72, .11)), Vector3(.42, .24, .02), Vector3(.22, -.10, 0))
	f.bone(HAT, f.t[HEAD] * X(R(-20, 0, -8), Vector3(.02, .20, -.07))); f.bone(JAW, f.t[HEAD] * X(R(26, 0, 0), Vector3(0, -.15, .16)))
	# shovel: level, blade far out
	var sh := Basis(Vector3.UP, deg_to_rad(a * 1.25 - 4)) * R(74, 0, 0); var ctr := Vector3(0, .90, 0) + Basis(Vector3.UP, deg_to_rad(a * .95)) * Vector3(0, .02, .78); var tool := X(sh * Basis(Vector3.UP, PI + .9) * 1.25, ctr); f.bone(TOOL, tool)
	f.bone(HL, X(sh * R(0, 0, 0), tool * Vector3(0, .06, 0))); f.bone(HR, X(sh, tool * Vector3(0, -.40, 0))); f.bend(EL, SL, HL, .80, Vector3(1, -.5, 0)); f.bend(ER, SR, HR, .80, Vector3(-1, -.5, 0))
	f.bone(FL, X(R(0, 30, 0), Vector3(.34, .14, .30))); f.bone(FR, X(R(20, -30, 0), Vector3(-.36, .16, -.22))); f.bend(KL, LL, FL, .58, Vector3(.4, 0, 1)); f.bend(KR, LR, FR, .58, Vector3(-.4, 0, 1))
	var w := sin(t * 13) * .08; f.p(SCM, f.t[CHEST] * Vector3(-.34, .42 + w, -.20)); f.p(SCE, f.t[CHEST] * Vector3(-.78, .50 - w * 2, -.44)); f.send()
func _rider(f, t: float, p: Vector3, yaw: float, ph: float, sc := 1.0) -> void:
	var h := maxf(sin(ph), 0); var land := maxf(-sin(ph), 0); var b := R(-20 - 9 * cos(ph), 0, 5 * sin(ph * .5)) * sq(1.0 + .14 * h - .20 * land); var y := .98 + .62 * h - .16 * land
	f.at(X(R(0, yaw, 0) * sc, p)); f.bone(0, X(b, Vector3(0, y, 0))); f.bone(1, X(b * R(-16 - 12 * h, 0, 8), Vector3(0, y, 0) + b * Vector3(0, .50 + .16 * h, -.16)))
	for i in 2:
		var q := ph + i * 2.1; var fo := Vector3(.26 - .52 * i, .10 + .62 * maxf(sin(q), 0) , -cos(q) * .58); f.bone(6 + i, X(b, Vector3(0, y, 0) + b * Vector3(.24 - .48 * i, -.40, 0))); f.bone(2 + i, X(R(cos(q) * 38, 0, 0) * 1.3, fo)); f.bend(4 + i, 6 + i, 2 + i, .86, Vector3(0, .2, 1))
		f.bone(8 + i, X(b * R(0, 0, -50 + 100 * i), Vector3(0, y, 0) + b * Vector3(.86 - 1.72 * i, .20 + .22 * sin(ph * 2 + i), .24))); f.bend(10 + i, 0, 8 + i, 1.05, Vector3(0, -.5, 0))
	f.send()
func _riders(t: float, t12: float) -> void:
	var r := t - SHOT - .02
	_rider(riders[0], t, Vector3(-4.6 + .25 * sin(t * 2), -.25, 5.0), 38, t * 8.4 + 4.5, .98); _rider(riders[1], t, Vector3(7.2 + .3 * sin(t * 1.7), -.25, 4.6), -24, t * 8.4 + 3.75, 1.02)
	# until it is hit the third one is whole (the first two take turns with a third body only for that moment)
	third.mm.get_meta("node").visible = r < 0; burst.mm.get_meta("node").visible = r >= 0
	if r < 0: _rider(third, t, HITAT + Vector3(-.2, -.83, -.2), 34, t * 8.4 + 5.6); burst.at(Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -300, 0)))
	else: third.at(Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -300, 0)))
	if r < 0: pass
	elif r > .85: burst.at(Transform3D(Basis.from_scale(Vector3.ONE * .0001), Vector3(0, -300, 0)))
	else:
		burst.at(X(R(0, 20, 0), HITAT + Vector3(0, .35, .0)))
		for i in 20:
			var d := Vector3(rnd(i) - .5, rnd(i + 40.0) * .9 - .25, rnd(i + 80.0) - .35)
			if i < 8: d = Vector3(sin(i * .785), cos(i * .785) * .9 + .15, .5)
			if i == 8: d = Vector3(-.15, 1.25, .1)
			if i == 9: d = Vector3(-1.1, .25, .5)
			if i == 10: d = Vector3(1.0, .75, .5)
			if i == 11: d = Vector3(.45, 1.15, .2)
			d = d.normalized() * (1.0 if i < 12 else 1.35); var s := 1.0 - exp(-r * 7.0); var p := d * (.70 + s * 2.5 + r * 1.1) + Vector3(-r * 2.4, -4.5 * r * r, 0); var sp := (rnd(i + 9.0) - .5) * 900 * r
			burst.bone(i, X(R(sp, i * 45 if i < 8 else 20, sp * .7 + (0 if i != 8 else -18)) * 1.12 * maxf(1.0 - maxf(r - .5, 0) * 2.0, .001), p))
		burst.send()
func _small(t: float) -> void:
	# one climbs over the rope on the far side, delighted
	var f = climb; var w := sin(t * 6.0); f.at(X(R(0, 14, 0) * 1.35, Vector3(-12.75, DECK, .95))); var b := R(8, 0, 10 * w) * sq(1.0 + .07 * w); f.bone(0, X(b, Vector3(0, .66 + .05 * w, 0))); f.bone(1, X(R(60, 0, 0), Vector3(.40, .50, .14))); f.bone(2, X(R(-20, 0, 30), Vector3(-.52, .98 + .12 * w, .10))); f.bone(3, X(R(0, 20, 0), Vector3(.22, .34, .34))); f.bone(4, X(R(30, 0, 0), Vector3(-.20, .08, -.10))); f.bend(5, 0, 1, .7, Vector3(1, -.5, 0)); f.bend(6, 0, 2, .7, Vector3(-1, .4, 0)); f.bend(7, 0, 3, .6, Vector3(1, .2, .5)); f.bend(8, 0, 4, .7, Vector3(-1, 0, 0)); f.send()
	# the other has just met the shovel
	f = swat; var r := maxf(t - SHOT + .02, 0.0); var p := SWAT + Vector3(-1.5, 2.2, 1.0) * maxf(SHOT - .02 - t, 0) * 3.0 + Vector3(-3.0 * r, 1.6 * r - 5 * r * r, 4.2 * r); f.at(X(R(0, 0, 0) * 1.35, p)); b = R(0, 6, 24 + r * 420) * Basis.from_scale(Vector3(.74 + minf(r * 2, .3), 1.2 - minf(r, .2), 1.0)); f.bone(0, X(b, Vector3.ZERO))
	for i in 4: f.bone(1 + i, X(b, b * Vector3([.56, -.60, .34, -.30][i], [.34, .22, -.56, -.50][i], [.1, .1, .1, .1][i]))); f.bend(5 + i, 0, 1 + i, .75, b * Vector3([1, -1, 1, -1][i], -.3, .3))
	f.send()
func _big(t: float) -> void:
	var f = big; var br := sin(t * 1.6); f.at(X(R(0, -6 + 1.5 * br, 2), BIGP + Vector3(0, .18 * br, 0))); f.bone(0, X(sq(1.0 + .012 * br), Vector3.ZERO)); f.bone(1, X(R(8 + 4 * br, 0, 2), Vector3(0, -2.05 - .10 * br, .15)))
	var look := Vector3(-2.6, DECK + 1.0, 1.2); var e := Vector3(.05, 1.72, 1.55); var d: Vector3 = (look - BIGP - e).normalized(); f.bone(2, X(Basis.looking_at(-d, Vector3.UP) * 1.02, e)); f.bone(3, X(R(-6 + 3 * br, -8, -9) * 1.02, e)); f.bone(13, X(R(0, 30, 0), Vector3(1.62, .95, 1.42)))
	f.p(8, Vector3(-2.55, -2.3, .3)); f.p(9, Vector3(2.55, -2.3, .3)); f.bone(4, X(R(70, 14, 14), Vector3(-2.95, -.05, 6.0))); f.p(6, Vector3(-4.3, 2.3, 3.6))
	f.bone(5, X(R(10, -20, 14), Vector3(3.7, .1, 2.4))); f.p(7, Vector3(5.2, -3.4, 1.6)); f.bone(10, X(R(4, 0, -16 + 3 * br), Vector3(3.9, .55, 2.9))); f.bone(11, X(R(0, 0, 5 * sin(t * 5)), Vector3.ZERO)); f.send()
func _smoke(t: float) -> void:
	var sm := Color((NIGHT if night else DAY).smoke); var r := t - SHOT; var top := Vector3(ENG + 1.38, 4.75, 0)
	for i in range(0, 13):                                       # the plume: pumped out in beats, lies down in the wind
		var ag := (i + fposmod(t * 7.0, 1.0)) / 13.0; var n := i - floori(t * 7.0); puff(top + Vector3(-9.5 * pow(ag, 1.2), 1.1 * sqrt(ag) + 1.7 * ag, -3.6 * ag) + Vector3(rnd(n), rnd(n + 9), rnd(n + 5)) * .7 * ag, .85 + 2.1 * pow(ag, .8), 0, sm.lerp(Color("#d79ab4") if not night else Color("#5a68a8"), ag * .5), rnd(n + 2), maxf(0, ag * 1.25 - .35), rnd(n) * .8 - .4)
	for i in 5: var ag := (i + fposmod(t * 9.0, 1.0)) / 5.0; puff(Vector3(ENG + 2.2 - ag * 2.4, .45 + ag * .4, 2.2 + ag * .8), .4 + ag * .7, 0, sm, rnd(i - floori(t * 9) + 50), .25 + ag * .7, 0)
	var m := muzzle(); var d := (HITAT - m).normalized()
	if r >= .02 and r < 1.1:                                     # of the gun
		for i in 5: var q := r / 1.1; var o := Vector3(rnd(i) - .5, rnd(i + 8) - .2, rnd(i + 4) - .5); puff(m + d * (.1 + 1.0 * out(q * 2) * rnd(i + 30)) + o * (.5 + 1.5 * q) + Vector3(-3.0 * q * q, q * .9, -.2), .45 + .9 * out(q * 1.6) * (.6 + .6 * rnd(i + 2)), 0, Color("#ffdcb4") if not night else sm, rnd(i + 12), q * 1.15, i * .4)
	if r >= .03 and r < .7: var q := r / .7; puff(m + d * (1.0 + 1.6 * out(q)) + Vector3(-q * 1.5, .1 + q * .6, 0), .7 + 1.5 * out(q * 1.2), 2, Color("#ffeacb"), .4, q, .4)
	var h := r - .05                                            # the hit: a star, then fire in lumps, then brown smoke
	if h >= .05 and h < .95:
		for i in 9: var q := h / .95; var e := Vector3(cos(i * 1.05 + .2), sin(i * 1.05 + .2) * .85 + .15, .3 * sin(i * 2.1)); puff(HITAT + Vector3(0, .5, -.3) + e * (.40 + 1.25 * out(q * 1.4)) * (1.0 if i < 6 else .34) + Vector3(-2.6 * q * q, q, 0), (.70 + .85 * out(q * 2)) * (.75 + .5 * rnd(i + 70)), 4 if q < .5 else 0, Color("#f2b08c") if not night else Color("#b08aa8"), rnd(i + 60), clampf(q * (.95 if q < .5 else 1.3), 0, 1), i * 1.3)
	for i in 3: var a := fposmod(t * 2.2 + i * .33, 1.0); puff(Vector3(PIMX - .4 + (t - 1.0) * 1.5 - a * .7, DECK + .12 + a * .15, 1.1 + .12 * sin(i * 3)), .5 * (1.0 - a) + .05, 0, sm, i * .3, a * .9, i)        # dust at Pim's heels
	for j in 2: for i in 3: var a := fposmod(t * 2.0 + i * .33 + j * .2, 1.0); puff(Vector3([-5.4, 7.9][j] - a * 1.6, -.05 + a * .2, [5.0, 4.5][j]), .28 + .5 * a, 0, Color("#e9cf9a") if not night else sm, i * .3 + j, .2 + a * .8, i)
	# the Gulp: weather with an appetite, a wall of it behind the last wagon
	var g := Color((NIGHT if night else DAY).gulp)
	for i in 26: var a := 1.62 - i * .125 + .03 * sin(t * 2 + i); var rr := 7.6 + 1.5 * rnd(i + 200); puff(Vector3(-25.0 + rr * sin(a + .55) * .98 - 1.0 * (i % 3), 1.0 + 2.6 * rnd(i + 220) + .2 * sin(t * 3 + i), 1.0 - rr * cos(a + .55) * 1.2), 3.6 + 2.6 * rnd(i + 210), 5, g.lerp(Color("#a04c86") if not night else Color("#5a58a8"), .10 + .55 * rnd(i + 230)), rnd(i + 240), 0, a)
func _air(t: float, t12: float) -> void:
	var r := t12 - SHOT + .002; var m0 := muzzle(); var d := (HITAT - m0).normalized(); var f := int(r * 12.0)
	for b in bangs:
		for i in 3: hide(b, i)
	for i in 3: hide(force, i)
	hide(swoosh, 0)
	if r >= 0 and f < 3:
		bangs[f % 3].set_instance_transform(0, bill(m0 + d * .35, [1.35, 1.05, .5][f], f * 40)); force.set_instance_transform(0, bill(m0 + d * .3, [1.25, 1.35, 1.4][f], f * 24 + 9))
	if r >= 0 and f < 4:
		bangs[(f + 1) % 3].set_instance_transform(1, bill(HITAT + Vector3(0, .3, .1), [1.4, 1.9, 1.4, .7][f], f * 33 + 10)); force.set_instance_transform(1, bill(HITAT + Vector3(0, .3, 0), [1.6, 2.0, 2.3, 2.5][f], f * 13))
	if r >= -.05 and r < .22: bangs[2].set_instance_transform(2, bill(SWAT + Vector3(.35, .1, .3), [.72, .62, .35][clampi(f, 0, 2)], 20 * f)) ; force.set_instance_transform(2, bill(SWAT + Vector3(.35, .1, .25), .62 + .1 * f, 30 + 11 * f))
	if r >= -.09 and r < .26: swoosh.set_instance_transform(0, X(R(0, 34, 4) * Basis(Vector3(1, 0, 0), PI * .5) * Basis.from_scale(Vector3(2.3, 2.3, -2.3)), GASP + Vector3(0, 1.15, 0)))
	# sparks where iron meets iron
	for i in 40:
		var a := fposmod(t12 * 3.1 + rnd(i), 1.0); var n := floorf(t12 * 3.1 + rnd(i)); var src := [Vector3(5.4, .05, 1.7), Vector3(3.5, .05, 1.7), Vector3(-1.4, .05, 1.3), Vector3(-6.0, .05, 1.3), Vector3(-9.2, .05, 1.3)][i % 5] as Vector3; var v := Vector3(-3.4 - 2.5 * rnd(n + i), 1.9 * rnd(n * 3 + i) + .4, 1.5 * rnd(n * 7 + i)); var p := src + v * a * .55 + Vector3(0, -2.4 * a * a * .5, 0)
		spark.set_instance_transform(i, wedge(p, v + Vector3(0, -2.4 * a, 0), .34 * (1 - a) + .06, .34 * (1 - a) + .05))
	# wind: long dry dabs over the field, nothing over the faces
	for i in 9: var a := fposmod(rnd(i) - t12 * (1.1 + .5 * rnd(i + 2)), 1.0); var far_ := i % 2 == 0; dab(Vector3(-20 + 40 * a, .3 + (3.0 if far_ else .2) * rnd(i + 31), -4.5 - 4.0 * rnd(i + 17) if far_ else 7.0 + 2.2 * rnd(i + 17)), Vector3(3.0 + 3.0 * rnd(i + 5), 0, 0), .15, Color("#fff2cf") if not night else Color("#bfe6f2"), rnd(i), 7)
	for i in 8: var a := fposmod(rnd(i + 90) - t12 * 1.9, 1.0); dab(Vector3(-18 + 36 * a, -.12, 2.9 + 4.6 * rnd(i + 8)), Vector3(4.0 + 3 * rnd(i + 1), 0, 0), .17, [Color("#e6ee9c"), Color("#7fa84a")][i % 2] if not night else Color("#5f86a8"), rnd(i), 7)
	for i in 40: if i < 40: hide(streak, i)
	dab(Vector3(ENG + 4.9 + (.9 if night else .0), 2.0, 2.0 + (.5 if night else .0)), Vector3(4.6 if night else 2.9, -.9 if night else -.6, 2.2), 2.8 if night else 1.5, Color("#ffe27a"), .3, 8)
	if night:
		for i in 120: var a := fposmod(t12 * (2.1 + rnd(i) * .6) + rnd(i + 3.0), 1.0); var v := Vector3(-.62, -1, 0); streak.set_instance_transform(40 + i, wedge(Vector3(rnd(i + 11.0) * 34 - 14, 7.0, rnd(i + 12.0) * 17 - 8) + v * a * 9, v, 1.1 + rnd(i) * .8, .026)); streak.set_instance_color(40 + i, Color(.66, .82, 1.0))
	for i in 12:          # sweat and spit
		var a := fposmod(t12 * 2.0 + rnd(i * 3.0), 1.0); var p := Vector3.ZERO; var s := .0
		if i < 5: p = Vector3(PIMX + (t - 1.0) * 1.5, DECK + 1.75, 1.05) + Vector3(-.35 - a * .7, .15 + .5 * sin(a * 3) + .1 * i, -.3 + .15 * i); s = .24 * (1 - a * .7)
		elif i < 7: p = BIGP + Vector3(.9 + .3 * i - 1.8, -1.2 - a * 2.0, 2.3); s = .30
		drops.set_instance_transform(i, bill(p, maxf(s, .0001), 60 if i < 5 else 0))
