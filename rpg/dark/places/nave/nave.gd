extends Node3D
## What stands in the nave besides the letters of its map (places/nave.gd): twelve pews, a carpet, Agnes the bell in her blankets, the winch on the gallery with its rail, a stand of candles by the door, scratches on the door. And the fall of the bell (scene "bell_falls").
const Room := preload("res://world/room.gd")
const Shape := preload("res://dark/nave/shape.gd")
const T := 1.5
const U := Vector3.UP
const IRON := 2; const RUST := 3; const GOLD := 4; const CLOTH := 6; const WOOD := 9; const WAX := 11
const PEWS := [17.35, 18.55, 19.75, 20.95, 22.15, 23.35]        # the back of each row, in tiles
const BELL := Vector2(12.0, 14.0); const WINCH := Vector2(2.0, 10.78)
const FACE := 0.062                                               # m from the middle of the leaf of the great door to its face
const DROP := 1.9                                               # s the chain runs before the floor gives way
static var now: Node3D
var world: Node
var view: Node3D
var agnes := Node3D.new(); var plug := Node3D.new(); var drum := Node3D.new(); var brake := Node3D.new(); var wedge := [null, null]
var bits: MultiMeshInstance3D
var _bits := []                                                  # [place, speed, turn, basis]
var _t := -1.0                                                   # s since the brake was let go
var _turned := 0.0
var _eye := Vector3.ZERO; var _aim := Vector3.ZERO; var _held := 0.0
var _slide := 0.0                                               # s since he took the chain
var deep: MultiMeshInstance3D                                       # the stars under the floor
var _glow := -1
var _down := false

static func P(tx: float, ty: float, y := 0.0) -> Vector3: return Vector3((Room.MARGIN + tx) * T, y, (Room.MARGIN + ty) * T)
static func jobs(v: Node3D, _room: Dictionary) -> Array:
	var me: Node3D = load("res://dark/places/nave/nave.gd").new(); me.name = "Nave"; me.view = v; v.add_child(me); v.set_meta("nave", me); v._jobs.push_front(me._early)
	return [me._pews.bind(0, 0), me._pews.bind(0, 2), me._pews.bind(0, 4), me._pews.bind(1, 0), me._pews.bind(1, 2), me._pews.bind(1, 4), me._carpet, me._bell, me._blankets.bind(0), me._blankets.bind(1), me._blankets.bind(2), me._plug, me._edge.bind(8), me._edge.bind(9), me._bits_, me._stars, me._rail.bind(0), me._rail.bind(6), me._winch, me._drum, me._wedges, me._stand, me._chain, me._marks]      # each a piece of 4 ms at most
static func ready(w: Node) -> void:
	if w.bare:
		if w.tale.test("flag:bell_down"): open(w)
		return
	now = w.view._d.get_meta("nave"); now.world = w
	for i in 2: now.wedge[i].visible = not w.tale.test("flag:wedge_" + ["l", "r"][i])
	if w.tale.test("flag:bell_down"): now._gone()
static func open(w: Node) -> void:                                # the hole is a hole for whoever walks
	for q: Array in w.solid._tall.duplicate(): if q[0].has_point(Vector2(P(BELL.x, BELL.y).x, P(BELL.x, BELL.y).z)): w.solid._tall.erase(q)
func _put(s: Shape, name_: String, to: Node = null) -> MeshInstance3D: return view.build.shape(s, name_, to if to else self)

# ------------------------------------------------------------------ before the lists of the others are drawn: wax and light
func _early() -> void:
	var b: RefCounted = view.build; var rng := RandomNumberGenerator.new(); rng.seed = 3
	for i in 9:                                                      # somebody has put candles round the bell
		var a := TAU * i / 9.0 + 0.2; if sin(a) < -0.75: continue
		var p := P(BELL.x, BELL.y) + Vector3(cos(a), 0, sin(a)) * rng.randf_range(2.15, 2.5); b.dress.wax(Transform3D(Basis(U, rng.randf() * TAU), p), rng.randf_range(0.5, 0.75)); if i % 2 == 0: view.light.lamp(p + U * 0.75 + (p - P(BELL.x, BELL.y)) * 0.12, Color(1.0, 0.58, 0.24), 4.5, 5.5, false, 0.5, false)
	for k in PEWS.size():                                            # and at the end of every second pew, along the way
		if k % 2 == 0: for x: float in [10.52, 13.02]: var p := P(x, PEWS[k] - 0.05); b.dress.wax(Transform3D(Basis(U, rng.randf() * TAU), p), rng.randf_range(0.35, 0.5)); if (k / 2 + int(x > 12.0)) % 2 == 0: b.dress.candle(p + Vector3(0.15 * signf(12.0 - x), 0.55, 0), 2.0, 4.4)
	var st := P(8.4, 26.4)
	for j in 3: for i in 4 + j: b.dress.wax(Transform3D(Basis(U, rng.randf() * TAU), st + Vector3(-0.36 + 0.72 * i / (3.0 + j), 0.62 + 0.2 * j, 0.16 - 0.16 * j)), rng.randf_range(0.16, 0.26))
	view.light.lamp(st + Vector3(0.1, 1.55, 0.3), Color(1.0, 0.58, 0.24), 5.0, 6.5, false, 0.5, false)
	view.light.lamp(P(BELL.x, BELL.y - 0.6, 6.4), Color(0.45, 0.66, 1.0), 9.0, 9.0, false, 0.0)      # the moon that comes down on her
	view.light.lamp(P(BELL.x + 0.8, BELL.y + 2.6, 2.7), Color(1.0, 0.62, 0.30), 7.0, 6.5, false, 0.4, false)      # and what one sees her by from the door
	view.light.lamp(P(WINCH.x + 0.6, WINCH.y + 1.4, 3.9), Color(1.0, 0.56, 0.24), 5.5, 6.5, false, 0.5)      # a lamp somebody left on the gallery: one sees from below that there is something
	_glow = view.light.lamp(P(BELL.x, BELL.y, -1.6), Color(0.40, 0.64, 1.0), 0.0, 7.0, false, 0.2)
	b.block(P(BELL.x, BELL.y, 1.1), Vector3(2.0, 2.2, 2.0), 0.5)

# ------------------------------------------------------------------ wood
func _pews(side: int, from: int) -> void:
	var s := Shape.new(); s.rng.seed = 7 + side + from * 5; s.kind = 4; s.id = WOOD; var x0: float = [8.55, 13.05][side]; var w: float = [1.95, 2.45][side] * T; var back := Vector3(0, 0.96, 0.13).normalized()
	for k in [from, from + 1]:
		var o := P(x0, PEWS[k]) + Vector3(w * 0.5, 0, 0.24); var lean := 0.02 * s.rng.randf_range(-1.0, 1.0); var b := Basis(U, lean)
		s.ao = 0.8; s.box(o + b * Vector3(0, 0.44, -0.06), b * Basis.from_scale(Vector3(w * 0.5 - 0.05, 0.025, 0.22)), 0.012)      # seat
		s.ao = 0.95; var tilt := b * Basis(Vector3.RIGHT, 0.13); s.box(o + b * Vector3(0, 0.74, 0.21), tilt * Basis.from_scale(Vector3(w * 0.5 - 0.05, 0.13, 0.018)), 0.01); s.box(o + b * Vector3(0, 0.98, 0.245), tilt * Basis.from_scale(Vector3(w * 0.5 - 0.04, 0.035, 0.035)), 0.012)
		s.ao = 0.45; s.box(o + b * Vector3(0, 0.24, 0.10), b * Basis.from_scale(Vector3(w * 0.5 - 0.08, 0.17, 0.015)), 0.0)
		for q: float in [-1.0, 1.0]:                                   # cheeks with a round top
			s.ao = 0.9; var e := o + b * Vector3(q * (w * 0.5 - 0.02), 0, 0.03); s.box(e + U * 0.33, b * Basis.from_scale(Vector3(0.032, 0.33, 0.27)), 0.012); s.box(e + b * Vector3(0, 0.84, 0.16), b * Basis.from_scale(Vector3(0.030, 0.20, 0.10)), 0.02); s.box(e + b * Vector3(0, 1.07, 0.18), b * Basis(Vector3.RIGHT, PI / 4) * Basis.from_scale(Vector3(0.034, 0.075, 0.075)), 0.012)
	_put(s, "Pews%d%d" % [side, from])
func _carpet() -> void:                                             # worn, with a ragged edge and holes where the stone looks through
	var s := Shape.new(); s.kind = 4; s.id = CLOTH; s.rng.seed = 5; var z0 := 27.2; var z1 := 16.2; var n := 44; var w := 9; var f := s.v.size(); var bare := {}
	for i in n + 1:
		var k := float(i) / n; var c := P(lerpf(11.0, 11.8, smoothstep(0.0, 0.8, k)), lerpf(z0, z1, k)); var l := -0.92 + s.rng.randf_range(-0.05, 0.05); var r := 0.92 + s.rng.randf_range(-0.05, 0.05)
		for j in w + 1: var x := lerpf(l, r, float(j) / w); s.vert(c + Vector3(x, 0.012 + 0.012 * sin(k * 60.0 + x * 5.0) * s.rng.randf(), s.rng.randf_range(-0.03, 0.03)), Vector3(0.12 * sin(k * 60.0 + x * 5.0), 1, 0.1 * cos(k * 43.0)).normalized(), Vector3.RIGHT, 1.0, Vector2(x, k * 16.5), 0.5 if j in [1, w - 1] else 0.82)
	for q in 13: var i := s.rng.randi() % n; var j := s.rng.randi() % w; bare[i * w + j] = true; if s.rng.randf() < 0.6: bare[mini(i + 1, n - 1) * w + j] = true
	for i in n: for j in w: if not bare.has(i * w + j): var q := f + i * (w + 1) + j; s.tri(q, q + 1, q + w + 2); s.tri(q, q + w + 2, q + w + 1)
	_put(s, "Carpet")

# ------------------------------------------------------------------ Agnes
func _bell() -> void:
	agnes.position = P(BELL.x, BELL.y, 0.06); agnes.rotation = Vector3(0.035, 0.4, -0.05); add_child(agnes); var s := Shape.new(); s.kind = 4; s.id = GOLD; s.rng.seed = 2
	s.ao = 0.9; s.lathe(Vector3.ZERO, [[1.16, 0.0], [1.30, 0.05], [1.31, 0.13], [1.24, 0.24], [1.22, 0.27], [1.24, 0.30], [1.20, 0.34], [1.05, 0.62], [0.93, 0.95], [0.86, 1.30], [0.83, 1.55], [0.85, 1.58], [0.85, 1.63], [0.82, 1.66], [0.76, 1.84], [0.62, 1.97], [0.34, 2.05], [0.0, 2.07]], 28)
	for i in 6: var a := TAU * i / 6.0; var d := Vector3(cos(a), 0, sin(a)); s.box(d * 0.24 + U * 2.20, Basis(U, -a) * Basis(Vector3(0, 0, 1), 0.35) * Basis.from_scale(Vector3(0.045, 0.17, 0.06)), 0.02)      # the crown she hangs by
	s.box(U * 2.38, Basis.from_scale(Vector3(0.26, 0.07, 0.10)), 0.03); s.id = IRON
	for i in 4: s.box(U * (2.50 + i * 0.13), Basis(U, PI * 0.5 * (i % 2)) * Basis.from_scale(Vector3(0.09, 0.085, 0.028)), 0.012)
	_put(s, "Agnes", agnes)
func _blankets(which: int) -> void:                                           # eleven of them, tied on with washing line: the town was fond of her
	var s := Shape.new(); s.kind = 4; s.id = CLOTH; s.rng.seed = 9
	for l: Array in [[[0.0, 2.6, 0.42, 1.72, 0.055], [2.3, 5.0, 0.66, 1.86, 0.075], [4.6, 6.7, 0.36, 1.60, 0.06]][which]]:
		var n := 22; var m := 8; var f := s.v.size(); var pts := []
		for j in m + 1:
			for i in n + 1:
				var a := lerpf(l[0], l[1], float(i) / n); var k := float(j) / m; var y: float = lerpf(l[3], l[2] + 0.07 * sin(a * 5.0 + l[0]) + 0.05 * sin(a * 11.0), k); var r: float = _wide(y) + l[4] + (0.03 + 0.05 * k) * absf(sin(a * 6.5 + l[1])) + 0.04 * k * k; pts.append(Vector3(cos(a) * r, y, sin(a) * r))
		for j in m + 1: for i in n + 1:
			var at := j * (n + 1) + i; var du: Vector3 = pts[at + (1 if i < n else 0)] - pts[at - (1 if i > 0 else 0)]; var dv: Vector3 = pts[at + (n + 1 if j < m else 0)] - pts[at - (n + 1 if j > 0 else 0)]; var nn := du.cross(dv).normalized(); if nn.dot(Vector3(pts[at].x, 0.2, pts[at].z)) < 0.0: nn = -nn
			s.vert(pts[at], nn, du.normalized(), 1.0, Vector2(i * 0.12, j * 0.16), 0.6 + 0.4 * (1.0 - float(j) / m))
		for j in m: for i in n: var q := f + j * (n + 1) + i; s.tri(q, q + 1, q + n + 2); s.tri(q, q + n + 2, q + n + 1)
	s.id = WOOD                                                     # the line
	for y: float in [0.86, 1.34] if which == 2 else []:
		var ring := []; for i in 25: var a := TAU * i / 24.0; var r := _wide(y) + 0.125 + 0.012 * sin(a * 6.0); ring.append([Vector3(cos(a) * r, y + 0.03 * sin(a * 3.0), sin(a) * r), Vector3(cos(a), 0, sin(a)), U])
		s.sweep(Shape.faces([Vector2(-0.018, -0.018), Vector2(-0.018, 0.018), Vector2(0.018, 0.018), Vector2(0.018, -0.018)]), ring)
	_put(s, "Blankets%d" % which, agnes)
static func _wide(y: float) -> float: return lerpf(1.18, 0.98, clampf((y - 0.3) / 0.6, 0.0, 1.0)) if y < 0.9 else lerpf(0.98, 0.85, clampf((y - 0.9) / 0.6, 0.0, 1.0)) if y < 1.5 else lerpf(0.85, 0.66, clampf((y - 1.5) / 0.45, 0.0, 1.0))
func _plug() -> void:                                               # the paving over the hole: sunk, cracked, tilted; one sees that it is not going to last. Round it what stays when it has gone
	var s := Shape.new(); s.kind = 0; s.id = 0; s.rng.seed = 4; var m := P(BELL.x, BELL.y); var rng := s.rng; add_child(plug)
	for x in 5: for z in 5:
		var at := m + Vector3((x - 2) * 0.64, 0, (z - 2) * 0.64); var in_ := clampf(1.0 - Vector2(x - 2, z - 2).length() / 2.6, 0.0, 1.0); var b := Basis.from_euler(Vector3(rng.randf_range(-0.05, 0.05) + 0.05 * (z - 2) * -0.4, rng.randf_range(-0.03, 0.03), 0.02 * (x - 2)))
		s.ao = 0.8; s.kind = 4; s.box(at - U * (0.05 + 0.05 * in_), b * Basis.from_scale(Vector3(0.305, 0.07, 0.305)), 0.02)
	_put(s, "Plug", plug)
func _edge(seed_: int) -> void:
	var m := P(BELL.x, BELL.y); var s := Shape.new(); s.kind = 4; s.id = 0; s.rng.seed = seed_
	for i in 17:                                                     # broken edge
		var side := i % 4; var k := s.rng.randf_range(-1.0, 1.0) * 1.62; var o := s.rng.randf_range(1.42, 1.62); var at: Vector3 = m + [Vector3(o, 0, k), Vector3(-o, 0, k), Vector3(k, 0, o), Vector3(k, 0, -o)][side]
		s.box(at + U * s.rng.randf_range(-0.05, 0.02), Basis.from_euler(Vector3(s.rng.randf_range(-0.3, 0.3), s.rng.randf() * 3.0, s.rng.randf_range(-0.3, 0.3))) * Basis.from_scale(Vector3(s.rng.randf_range(0.10, 0.30), 0.06, s.rng.randf_range(0.08, 0.22))), 0.018)
	_put(s, "Edge%d" % seed_)
func _stars() -> void:                                              # far below, in black water: what the whole chapter is about. Sparks that hang (dark/magic/line.gdshader)
	var m := P(BELL.x, BELL.y); var rng := RandomNumberGenerator.new(); rng.seed = 12; var l := []; var q := QuadMesh.new()
	for i in 420:
		var y := rng.randf_range(-9.5, -4.2); var a := rng.randf() * TAU; var r := sqrt(rng.randf()) * 1.75; var big := pow(rng.randf(), 5.0); var c := Color(0.55, 0.75, 1.15).lerp(Color(1.3, 0.95, 0.6), float(rng.randf() < 0.14)) * (0.35 + 4.0 * big)
		l.append([Transform3D(Basis(Vector3.RIGHT * 0.0001, Vector3(0, 0.004 + 0.022 * big, 0), Vector3(0, 0, 0.001)), m + Vector3(cos(a) * r, y, sin(a) * r)), Color(c.r, c.g, c.b, 1.0)])
	deep = view.many(q, load("res://dark/look.gd").shader("magic/line"), l, true, self); deep.name = "Deep"; deep.custom_aabb = AABB(m - Vector3(12, 18, 12), Vector3(24, 18, 24)); deep.visible = false
func _bits_() -> void:
	var m := P(BELL.x, BELL.y); var q := Shape.new(); q.kind = 4; q.id = 0; q.box(Vector3.ZERO, Basis.from_scale(Vector3(0.22, 0.07, 0.17)), 0.02); var l := []; for i in 40: l.append([Transform3D(Basis.IDENTITY, m - U * 40.0), Color.WHITE])
	bits = view.many(q.mesh(), view.build.stone, l, false, self); bits.custom_aabb = AABB(m - Vector3(4, 14, 4), Vector3(8, 18, 8)); bits.visible = false

# ------------------------------------------------------------------ iron: rail, winch, chain, candles, the marks
func _rail(from: int) -> void:
	var s := Shape.new(); s.kind = 4; s.id = WOOD; s.rng.seed = 6; var x := 3.92; var y := 1.8
	for i in range(from, from + 6 + int(from > 0)):                                                      # posts, and turned staves between them
		var a := P(x, 10.0 + i, y); s.box(a + U * 0.50, Basis.from_scale(Vector3(0.06, 0.52, 0.06)), 0.015)
		if i < 12: for k in 4: if s.rng.randf() < 0.9: s.box(a + Vector3(0, 0.46, (k + 1) * 0.30), Basis.from_euler(Vector3(s.rng.randf_range(-0.04, 0.04), 0.7, 0)) * Basis.from_scale(Vector3(0.022, 0.42, 0.022)), 0.0)
	var c := 13.0 + from; s.box(P(x, c, y + 0.98), Basis.from_scale(Vector3(0.075, 0.04, 3.0 * T + 0.03)), 0.015); s.box(P(x, c, y + 0.10), Basis.from_scale(Vector3(0.05, 0.035, 3.0 * T)), 0.01); _put(s, "Rail%d" % from)
func _winch() -> void:
	var s := Shape.new(); s.kind = 4; s.id = WOOD; s.rng.seed = 3; var o := P(WINCH.x, WINCH.y, 1.8)
	for q: float in [-1.0, 1.0]:
		for k: float in [-1.0, 1.0]: s.box(o + Vector3(q * 0.92, 0.55, k * 0.22), Basis(Vector3.RIGHT, -0.36 * k) * Basis.from_scale(Vector3(0.07, 0.62, 0.06)), 0.015)
		s.box(o + Vector3(q * 0.92, 0.05, 0), Basis.from_scale(Vector3(0.09, 0.05, 0.52)), 0.015)
	s.box(o + Vector3(0, 0.05, 0.40), Basis.from_scale(Vector3(0.95, 0.05, 0.06)), 0.015); _put(s, "Winch")
func _drum() -> void:
	var o := P(WINCH.x, WINCH.y, 1.8); var s: Shape; drum.position = o + U * 0.98; add_child(drum); s = Shape.new(); s.kind = 4; s.id = WOOD
	_roll(s, 0.20, -0.84, 0.84); _roll(s, 0.36, 0.60, 0.70); _roll(s, 0.36, -0.70, -0.60); s.id = IRON; for i in 8: _roll(s, 0.235, -0.52 + i * 0.13, -0.42 + i * 0.13)      # the chain on it, turn beside turn
	for q: float in [-1.0, 1.0]: s.box(Vector3(q * 1.06, 0.0, 0), Basis.from_scale(Vector3(0.10, 0.03, 0.03)), 0.0); s.box(Vector3(q * 1.14, 0.19 * q, 0), Basis.from_scale(Vector3(0.025, 0.22, 0.03)), 0.008); s.box(Vector3(q * 1.24, 0.38 * q, 0), Basis.from_scale(Vector3(0.12, 0.028, 0.028)), 0.008)
	_put(s, "Drum", drum)
func _wedges() -> void:
	var o := P(WINCH.x, WINCH.y, 1.8); var s: Shape
	for i in 2:                                                       # a wedge of oak under each side
		var w := Shape.new(); w.kind = 4; w.id = WOOD; w.box(Vector3.ZERO, Basis(Vector3.RIGHT, 0.5) * Basis.from_scale(Vector3(0.09, 0.055, 0.20)), 0.015); var n := Node3D.new(); n.position = o + Vector3([-0.65, 0.65][i], 0.60, 0.24); add_child(n); wedge[i] = n; _put(w, "Wedge", n)
	brake.position = o + Vector3(0.40, 0.42, 0.36); brake.rotation.x = 0.30; add_child(brake); s = Shape.new(); s.kind = 4; s.id = IRON; s.box(U * 0.42, Basis.from_scale(Vector3(0.03, 0.52, 0.025)), 0.008); s.id = RUST; s.box(U * 0.98, Basis.from_scale(Vector3(0.13, 0.035, 0.035)), 0.012); _put(s, "Brake", brake)
static func _roll(s: Shape, r: float, x0: float, x1: float) -> void:      # a round thing along x with two flat ends
	var c := []; for i in 13: var a := TAU * i / 12.0; c.append(Vector2(cos(a), -sin(a)) * r)
	s.sweep(Shape.faces(c), [[Vector3(x0, 0, 0), Vector3.BACK, U], [Vector3(x1, 0, 0), Vector3.BACK, U]])
	for e: float in [x0, x1]:
		var n := Vector3.RIGHT * signf(e - (x0 + x1) * 0.5); var w := s.v.size(); s.vert(Vector3(e, 0, 0), n, U, 1.0, Vector2.ZERO)
		for i in 13: var a := TAU * i / 12.0; s.vert(Vector3(e, cos(a) * r, sin(a) * r), n, U, 1.0, Vector2(cos(a), sin(a)) * r)
		for i in 12: s.tri(w, w + 1 + i, w + 2 + i)
func _chain() -> void:                                              # from her crown to the vault, over the wheel, down to the winch
	var b: RefCounted = view.build; var m := P(BELL.x, BELL.y); var top := 10.5; var l := []; var s := Shape.new(); s.kind = 4; s.id = IRON; var y := -11.0
	s.sweep(Shape.faces([Vector2(-0.05, -0.10), Vector2(0.05, -0.10), Vector2(0.05, 0.10), Vector2(-0.05, 0.10), Vector2(-0.05, -0.10)]), [[Vector3(0, 0, -0.022), Vector3.LEFT, U], [Vector3(0, 0, 0.022), Vector3.LEFT, U]])
	s.box(U * 0.10, Basis.from_scale(Vector3(0.055, 0.02, 0.026)), 0.006); s.box(U * -0.10, Basis.from_scale(Vector3(0.055, 0.02, 0.026)), 0.006); s.box(Vector3(0.05, 0, 0), Basis.from_scale(Vector3(0.018, 0.10, 0.026)), 0.006); s.box(Vector3(-0.05, 0, 0), Basis.from_scale(Vector3(0.018, 0.10, 0.026)), 0.006)
	while y < top: l.append([Transform3D(Basis(U, PI * 0.5 * (l.size() % 2)), Vector3(m.x, y, m.z)), Color.WHITE]); y += 0.165
	var a := Vector3(m.x, top, m.z); var e := P(WINCH.x, WINCH.y, 3.0); var d := e - a; var n := int(d.length() / 0.165)
	for i in n: var k := float(i) / n; var bb := Basis(Quaternion(U, -d.normalized())) * Basis(U, PI * 0.5 * (i % 2)); l.append([Transform3D(bb, a + d * k - U * sin(k * PI) * 0.7), Color.WHITE])
	var mm: MultiMeshInstance3D = view.many(s.mesh(), b.stone, l, false, self); mm.name = "Chain"
func _stand() -> void:                                              # iron, three steps of candles
	var s := Shape.new(); s.kind = 4; s.id = IRON; var o := P(8.4, 26.4)
	for j in 3:
		s.box(o + Vector3(0, 0.58 + 0.2 * j, 0.16 - 0.16 * j), Basis.from_scale(Vector3(0.44, 0.016, 0.07)), 0.006)
		for q: float in [-1.0, 1.0]: s.box(o + Vector3(q * 0.42, 0.29 + 0.1 * j, 0.16 - 0.16 * j), Basis.from_scale(Vector3(0.016, 0.29 + 0.1 * j, 0.016)), 0.0)
	s.id = CLOTH; s.box(o + Vector3(0, 0.05, 0.70), Basis(U, 0.06) * Basis.from_scale(Vector3(0.36, 0.05, 0.17)), 0.03); _put(s, "Stand")      # a cushion before it, for knees
func _marks() -> void:                                              # at the height of hands, from the inside, and on the leaf: they swing with it
	if not view.leaves.has(0): return
	var h: Node3D = view.leaves[0][0]; var in_: Vector3 = (h.global_transform if h.is_inside_tree() else h.transform).basis.inverse() * Vector3(0, 0, -1); var way := signf(in_.z); var f := Transform3D(Basis(U, 0.0 if way > 0.0 else PI), Vector3(0.84, 0, way * FACE))
	var s := Shape.new(); s.kind = 4; s.id = WAX; s.rng.seed = 21
	for i in 9:
		var x := s.rng.randf_range(-0.5, 0.5); var y := s.rng.randf_range(0.95, 1.65); var lean := s.rng.randf_range(-0.45, 0.45); var len_ := s.rng.randf_range(0.18, 0.46)
		for k in 4: var a := f * Vector3(x + k * 0.028 - 0.04, y, 0.0); var e: Vector3 = f.basis * Vector3(sin(lean) * len_, -cos(lean) * len_ * s.rng.randf_range(0.7, 1.0), 0); s.ao = 0.8; s.flat(a, f.basis.x * 0.009, e, f.basis.z, 1, 1)
	_put(s, "Marks", h)

# ------------------------------------------------------------------ the fall
func _gone() -> void:
	_down = true; deep.visible = true; agnes.visible = false; plug.visible = false; if bits: bits.visible = false
	open(world); view.light.power(_glow, 5.0); drum.rotation.x = 2.0; brake.rotation.x = -0.7; for w: Node3D in wedge: w.visible = false
func see(scene: String, beat: int) -> float:
	if scene != "bell_falls": return 0.0
	match beat:
		1: _t = 0.0; brake.rotation.x = -0.7; world.heard.emit("chain_run"); _eye = P(10.1, 16.3, 0.95); _aim = P(11.9, 14.0, 1.45); _held = 1.0; return DROP + 5.6
		3:
			if not world.monsters.values().any(func(m: Node) -> bool: return m.hp > 0.0 and m.kind == "hollow" and m.p.distance_to(P(11.0, 20.0)) < 11.0): world.tale.run("flag:pews_empty")
			_eye = P(10.7, 15.3, 1.9); _aim = P(11.3, 18.8, 0.95); _turned = 0.01; world.heard.emit("stir"); return 3.6
		7: _slide = 0.01; _eye = P(12.05, 15.15, 1.7); _aim = P(12.0, 13.9, -5.0); return 4.6
	return 0.0
func tick(dt: float) -> void:
	if world.talk and world.talk.id == "scratches":                    # they are on the leaf: it falls to behind him, and he stands before it
		if world._open.get(0, false): world._shut(0)
		world._knocked = 0
		var q: Vector3 = world.Room.to_door(world.Room.door(world.room, 0), world.me.p); var to: Vector3 = world.Room.from_door(world.Room.door(world.room, 0), Vector3(clampf(q.x, -0.3, 0.3), 0, minf(q.z, -1.45)))
		if q.z > -1.4: world.me.p.x = lerpf(world.me.p.x, to.x, minf(1.0, dt * 6.0)); world.me.p.z = lerpf(world.me.p.z, to.z, minf(1.0, dt * 6.0))
	for i in 2: if wedge[i].visible and world.tale.test("flag:wedge_" + ["l", "r"][i]): wedge[i].visible = false; _dust(wedge[i].global_position, 5, 0.2, 0.6)
	if (world.scene == null or world.scene.id != "bell_falls") and world.reading != "part": if _held > 0.0: _held = 0.0; _slide = 0.0; _turned = 0.0; world.close_up = true
	if _t >= 0.0: _falls(dt)
	if _turned > 0.0 and _turned < 3.0:                                # the pews turn round, one after the other
		_turned += dt; var h := P(WINCH.x, WINCH.y); var i := 0         # to him, up there with his hand on the brake
		for m: Node in world.monsters.values():
			if m.hp <= 0.0 or m.kind != "hollow" or m.p.distance_to(P(11.0, 20.0)) > 9.0: continue
			i += 1; if _turned > i * 0.33: m.yaw = lerp_angle(m.yaw, clampf(angle_difference(0.0, atan2(m.p.x - h.x, m.p.z - h.z)), -1.25, 1.25), minf(1.0, dt * 5.0))
	if _slide > 0.0: _slide += dt; var k := smoothstep(0.0, 1.0, _slide / 4.4); _eye = P(12.05, 15.15, 1.7).lerp(P(12.05, 14.95, 0.85), k); _aim = P(12.0, 13.9, -5.0).lerp(P(12.0, 14.0, -6.5), k)
	if _held > 0.0:
		var c: Camera3D = world.look.cam; c.position = _eye + (Vector3(randf() - 0.5, randf() - 0.5, 0) * 0.16 * clampf(1.0 - absf(_t - DROP - 0.4) / 1.2, 0.0, 1.0) if _t >= 0.0 else Vector3.ZERO); c.look_at_from_position(c.position, _aim if _t < DROP or _t > DROP + 3.0 or _t < 0.0 else _aim - U * 0.5); world.look.fov = 58.0 if _turned <= 0.0 else 54.0; world.me.hands.visible = false
	elif not world.me.hands.visible and world.scene == null: world.me.hands.visible = true
func _dust(p: Vector3, n: int, big: float, wild: float) -> void: world.fx.throw("dust", p, n, U * wild * 0.45, wild, big, 1.7)
func _falls(dt: float) -> void:
	var was := _t; _t += dt; var m := P(BELL.x, BELL.y)
	if _t < DROP: drum.rotation.x += dt * (2.0 + _t * 14.0); var k := _t / DROP; agnes.rotation.z = -0.05 + 0.03 * sin(_t * 31.0) * k; agnes.position.y = 0.06 - 0.10 * k * k; if randf() < dt * 14.0: _dust(m + Vector3(randf_range(-1.6, 1.6), 0.05, randf_range(-1.6, 1.6)), 2, 0.25, 0.6)
	if was < DROP and _t >= DROP:
		world.heard.emit("crash"); plug.visible = false; bits.visible = true; _bits.clear(); open(world); view.light.power(_glow, 5.0); var rng := RandomNumberGenerator.new(); rng.seed = 5
		for i in 40: var a := rng.randf() * TAU; var r := sqrt(rng.randf()) * 1.5; _bits.append([m + Vector3(cos(a) * r, rng.randf_range(-0.1, 0.1), sin(a) * r), Vector3(cos(a) * rng.randf_range(-0.6, 1.4), rng.randf_range(0.2, 3.2), sin(a) * rng.randf_range(-0.6, 1.4)), Vector3(rng.randf(), rng.randf(), rng.randf()).normalized(), rng.randf_range(0.6, 1.5)])
		for i in 6: var a := TAU * i / 6.0; world.fx.throw("dust", m + Vector3(cos(a) * 1.5, 0.2, sin(a) * 1.5), 4, Vector3(cos(a) * 3.2, 1.6, sin(a) * 3.2), 0.7, 0.9, 1.9); world.fx.throw("dust", m + U * (0.5 + 0.5 * i), 1, U * 5.0, 0.8, 1.3, 2.6)
		world.fx.throw("stone", m + U * 0.2, 40, U * 5.5, 2.4, 0.09, 1.6); world.fx.throw("splinter", m + U * 0.2, 14, U * 5.0, 2.6, 0.07, 1.6)
	if _t >= DROP and _t < DROP + 2.4:
		var k := _t - DROP; agnes.position.y = -0.04 - 0.5 * 9.8 * k * k; agnes.rotation.z = -0.05 - 0.22 * k; if k > 1.4: agnes.visible = false
		for i in _bits.size(): var b: Array = _bits[i]; b[1].y -= 9.8 * dt; b[0] += b[1] * dt; bits.multimesh.set_instance_transform(i, Transform3D(Basis(b[2], k * 5.0 * b[3]).scaled(Vector3.ONE * b[3]), b[0]))
		if int(k * 8.0) != int((k - dt) * 8.0): _dust(m + Vector3(randf_range(-1.0, 1.0), -0.3, randf_range(-1.0, 1.0)), 2, 1.1, 2.4)
	if was < DROP + 1.9 and _t >= DROP + 1.9: world.heard.emit("splash")
	if was < DROP + 2.9 and _t >= DROP + 2.9: world.heard.emit("bell"); bits.visible = false
	if _t > DROP + 5.6: _t = -1.0; _gone()
