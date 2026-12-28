extends Node3D
## THE DROWNED NAVE. Looks along -z towards the great window. x = +-4.2 the walls of the nave, piers at +-4.6, aisles out to +-8.2; bays of 5 m from z = 5.5 to -14.5; the window at z = -16.5.
const Shape := preload("res://dark/nave/shape.gd")
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const A := 4.2                                                  # half the nave
const SPRING := 8.0
const TOP := 4.6                                                # rise of the vault
const PIERS := [3.0, -2.0, -7.0, -12.0]
const END := -16.5
const STEP := -10.2                                              # where the steps to the choir begin
const BACK := 8.0
var light: Light
var cast: Array = []                                            # boxes for the shadows
var cast_moon: Array = []                                       # and those only the moon needs
var stone: ShaderMaterial
var bars: Array = []                                            # of the great window
var tris := 0
var fires: Array = []

static func arch(x: float, half: float, rise: float) -> float:   # height of a pointed arch over its springing
	var r := (half * half + rise * rise) / (2.0 * half); var q := absf(x) + r - half; return sqrt(maxf(r * r - q * q, 0.0))
static func arch_path(half: float, rise: float, seg: int) -> Array: # points and outward directions, from -half to half
	var r := (half * half + rise * rise) / (2.0 * half); var top := acos(clampf((r - half) / r, -1, 1)); var o := []
	for i in seg + 1: var a := top * i / seg; o.append([Vector2(r - half - r * cos(a), r * sin(a)), Vector2(-cos(a), sin(a))])
	for i in range(seg - 1, -1, -1): var a := top * i / seg; o.append([Vector2(-(r - half - r * cos(a)), r * sin(a)), Vector2(cos(a), sin(a))])
	return o
func block(at: Vector3, size: Vector3, turn := 0.0) -> void: cast.append(Transform3D(Basis(Vector3.UP, turn).scaled_local(size), at))
func beam(a: Vector3, b: Vector3, w: float, d := 0.0) -> void:
	var y := b - a; var l := y.length(); y /= l; var x := y.cross(Vector3.BACK).normalized(); if x.length() < 0.5: x = Vector3.RIGHT
	cast_moon.append(Transform3D(Basis(x * w, y * (l + w * 0.5), x.cross(y) * (d if d > 0.0 else w)), (a + b) * 0.5))
func show_shape(s: Shape, name_: String) -> void:
	var m := MeshInstance3D.new(); m.mesh = s.mesh(); m.name = name_; m.material_override = stone; add_child(m); tris += s.ix.size() / 3
func fresh() -> Shape: var s := Shape.new(); s.holes = [[Vector3(1.9, 11.2, -7.6), 3.3, 3.4], [Vector3(4.6, 9.8, -9.0), 2.2, 2.4], [Vector3(-2.6, 12.0, -13.0), 1.3, 2.0]]; s.rng.seed = 5; return s

func build(l: Light) -> void:
	light = l; stone = Look.shader("world")
	_floor(); _arcade(); _vault(); _aisles(); _end()
	var d := preload("res://dark/nave/dress.gd").new(); add_child(d); d.build(light, cast, stone); fires = d.fires
	light.solid(cast, cast_moon)

func _floor() -> void:
	var s := fresh(); s.kind = 2; s.holes = []
	s.flat(Vector3(-8.2, 0, STEP), Vector3(16.4, 0, 0), Vector3(0, 0, BACK - STEP), Vector3.UP, 1, 1, Vector2(-8.2, STEP))
	for i in 3: var z := STEP - i * 0.42; var y := 0.17 * (i + 1); s.kind = 1; s.id = 0; s.flat(Vector3(-A, y - 0.17, z), Vector3(A * 2, 0, 0), Vector3(0, 0.15, 0), Vector3.BACK); s.flat(Vector3(-A, y - 0.02, z), Vector3(A * 2, 0, 0), Vector3(0, 0.02, -0.02), Vector3(0, 0.7, 0.7)); s.flat(Vector3(-A, y, z - 0.02), Vector3(A * 2, 0, 0), Vector3(0, 0, -0.4), Vector3.UP)
	s.kind = 2; s.flat(Vector3(-A, 0.51, END), Vector3(A * 2, 0, 0), Vector3(0, 0, STEP - 0.84 - END), Vector3.UP, 1, 1, Vector2(-A, END)); s.flat(Vector3(-8.2, 0.0, END), Vector3(4.0, 0, 0), Vector3(0, 0, STEP - END), Vector3.UP, 1, 1, Vector2(-8.2, END)); s.flat(Vector3(A, 0.0, END), Vector3(4.0, 0, 0), Vector3(0, 0, STEP - END), Vector3.UP, 1, 1, Vector2(A, END))
	show_shape(s, "Floor"); block(Vector3(0, -0.3, -6), Vector3(18, 0.5, 30))

func _arcade() -> void:
	var core := [[Vector2.ZERO, 0.50]]
	for i in 4: core.append([Vector2.from_angle(i * PI / 2) * 0.46, 0.20]); core.append([Vector2.from_angle(PI / 4 + i * PI / 2) * 0.47, 0.115])
	var pier := Shape.bundle(core, 36); var trio := [[Vector2(0, 0), 0.10], [Vector2(0.12, 0), 0.15], [Vector2(0.06, 0.17), 0.09], [Vector2(0.06, -0.17), 0.09]]
	var hood := Shape.faces([Vector2(0.55, 0.24), Vector2(0.55, 0.12), Vector2(0.45, 0.08), Vector2(0.45, 0.0), Vector2(0.33, 0.0), Vector2(0.30, -0.05), Vector2(0.27, -0.12), Vector2(0.20, -0.14), Vector2(0.15, -0.09), Vector2(0.11, -0.09), Vector2(0.06, -0.17), Vector2(-0.06, -0.17), Vector2(-0.11, -0.09), Vector2(-0.15, -0.09), Vector2(-0.20, -0.14), Vector2(-0.27, -0.12), Vector2(-0.30, -0.05), Vector2(-0.33, 0.0), Vector2(-0.45, 0.0), Vector2(-0.45, 0.08), Vector2(-0.55, 0.12), Vector2(-0.55, 0.24)])
	var steps := []; for i in 41: steps.append(-2.5 + i * 0.125)
	for i in PIERS.size() + 1:
		var s := fresh(); var z: float = PIERS[i] if i < PIERS.size() else 0.0
		for sx: float in [-1.0, 1.0]:
			if i == PIERS.size(): continue
			var at := Vector3(4.6 * sx, 0, z)
			s.kind = 1; s.id = 0
			s.lathe(at, [[0.98, 0.0], [0.98, 0.26], [0.92, 0.32], [0.86, 0.32], [0.86, 0.56], [0.80, 0.62], [0.84, 0.68], [0.82, 0.74], [0.72, 0.78], [0.76, 0.84], [0.70, 0.90], [0.60, 0.92]], 8, PI / 8)
			s.sweep(pier, [[at + Vector3.UP * 0.86, Vector3.RIGHT, Vector3.BACK], [at + Vector3.UP * 3.9, Vector3.RIGHT, Vector3.BACK]])
			s.lathe(at, [[0.62, 2.28], [0.75, 2.31], [0.77, 2.36], [0.75, 2.41], [0.62, 2.44]], 16)
			s.lathe(at, [[0.60, 3.72], [0.72, 3.75], [0.72, 3.80], [0.62, 3.83], [0.64, 3.95], [0.72, 4.10], [0.88, 4.22]], 16); s.lathe(at, [[0.92, 4.20], [1.0, 4.26], [1.0, 4.36], [0.94, 4.42], [0.4, 4.42]], 8, PI / 8)
			for j in 16:                                               # leaves of the capital, a few broken off
				if s.rng.randf() < 0.16: continue
				var an := TAU * j / 16; var d := Vector3(cos(an), 0, sin(an)); var up := 0.0 if j % 2 else 0.13; s.kind = 4
				s.box(at + d * (0.74 + up * 0.5) + Vector3.UP * (4.02 + up), Basis(Vector3(-d.z, 0, d.x) * 0.075, (Vector3.UP + d * 0.5).normalized() * 0.11, d * 0.045), 0.03); s.box(at + d * (0.83 + up * 0.5) + Vector3.UP * (4.10 + up), Basis(Vector3(-d.z, 0, d.x) * 0.06, (Vector3.UP * 0.4 + d).normalized() * 0.05, d.lerp(Vector3.UP, 0.7).normalized() * 0.045), 0.03)
			s.kind = 1
			var face := Vector3(A * sx, 0, z); var X := Vector3(-sx, 0, 0); var tr := Shape.bundle(trio, 22, -PI / 2, PI / 2)   # the shafts that carry the vault
			s.sweep(tr, [[face + Vector3.UP * 4.5, X, Vector3.BACK], [face + Vector3.UP * 7.7, X, Vector3.BACK]])
			for y: float in [4.5, 6.9, 7.72]: s.lathe(face + X * 0.05 + Vector3.UP * y, [[0.2, 0.0], [0.32, 0.05], [0.33, 0.10], [0.30 if y < 7.0 else 0.42, 0.18], [0.30 if y < 7.0 else 0.44, 0.27], [0.1, 0.30]], 10)
			block(at + Vector3.UP * 2.2, Vector3(0.95, 4.4, 0.95)); block(at + Vector3.UP * 2.2, Vector3(0.95, 4.4, 0.95), PI / 4); block(at + Vector3.UP * 0.4, Vector3(1.7, 0.8, 1.7)); block(at + Vector3.UP * 4.2, Vector3(1.7, 0.4, 1.7))
		# the wall over the arches of the bay between this pier and the next; walls and arch of the two sides
		var zm := z - 2.5 if i < PIERS.size() else 5.5
		if zm < END + 1.0: zm = 0.0
		for sx: float in [-1.0, 1.0]:
			if zm == 0.0: continue
			var o := Vector3(A * sx, 0, zm); s.kind = 0; s.id = 0
			var lo := func(x: float) -> float: return 4.42 + arch(x, 1.95, 2.35) if absf(x) < 1.95 else 4.42
			var hi := func(x: float) -> float: return SPRING + arch(x, 2.5, TOP) + 0.12
			var win := func(x: float) -> float: return 10.0 + arch(x, 0.7, 1.05)
			s.strip(o, Vector3.BACK, steps, lo, func(_x): return 8.35, Vector3(-sx, 0, 0), 3)
			var a1 := []; var a2 := []; var w1 := []
			for i2 in 17: a1.append(-2.5 + i2 * 0.1125); a2.append(0.7 + i2 * 0.1125)
			for i2 in 15: w1.append(-0.7 + i2 * 0.1)
			s.strip(o, Vector3.BACK, a1, func(_x): return 8.35, hi, Vector3(-sx, 0, 0), 3); s.strip(o, Vector3.BACK, a2, func(_x): return 8.35, hi, Vector3(-sx, 0, 0), 3); s.strip(o, Vector3.BACK, w1, win, hi, Vector3(-sx, 0, 0), 1)
			s.strip(o + Vector3(sx * 0.8, 0, 0), Vector3.BACK, steps, lo, func(_x): return 7.4, Vector3(sx, 0, 0), 2)
			s.kind = 1; var p := []
			p.append([Vector3(o.x + sx * 0.4, 4.42, zm - 1.95), Vector3.RIGHT, Vector3.FORWARD]); for q: Array in arch_path(1.95, 2.35, 9): p.append([Vector3(o.x + sx * 0.4, 4.42 + q[0].y, zm + q[0].x), Vector3.RIGHT, Vector3(0, q[1].y, q[1].x)])
			s.sweep(hood, p)
			var jam := Shape.faces([Vector2(0.7, 0.0), Vector2(0.24, 0.0), Vector2(0.20, -0.05), Vector2(0.14, -0.05), Vector2(0.10, 0.0), Vector2(0.02, 0.0), Vector2(-0.07, 0.05), Vector2(-0.07, 0.12), Vector2(0.0, 0.16)])
			var wp := [[Vector3(o.x, 8.35, zm - 0.7), Vector3(sx, 0, 0), Vector3.FORWARD]]; for q: Array in arch_path(0.7, 1.05, 5): wp.append([Vector3(o.x, 10.0 + q[0].y, zm + q[0].x), Vector3(sx, 0, 0), Vector3(0, q[1].y, q[1].x)])
			wp.append([Vector3(o.x, 8.35, zm + 0.7), Vector3(sx, 0, 0), Vector3.BACK]); s.sweep(jam, wp)
			s.kind = 4; s.box(Vector3(o.x + sx * 0.35, 9.4, zm), Basis(Vector3.RIGHT * 0.07, Vector3.UP * 1.6, Vector3.BACK * 0.05), 0.03); s.box(Vector3(o.x + sx * 0.35, 8.3, zm), Basis(Vector3.RIGHT * 0.42, Vector3.UP * 0.07, Vector3.BACK * 0.8), 0.03)
			s.kind = 1; var str := Shape.faces([Vector2(0.0, -0.10), Vector2(0.08, -0.06), Vector2(0.14, 0.02), Vector2(0.14, 0.07), Vector2(0.0, 0.12)]); s.sweep(str, [[Vector3(o.x, 7.35, zm - 2.35), Vector3(-sx, 0, 0), Vector3.UP], [Vector3(o.x, 7.35, zm + 2.35), Vector3(-sx, 0, 0), Vector3.UP]])
			block(Vector3(o.x + sx * 0.4, 7.4, zm), Vector3(0.7, 1.4, 5.0)); block(Vector3(o.x + sx * 0.4, 5.6, zm - 2.0), Vector3(0.7, 2.4, 1.0)); block(Vector3(o.x + sx * 0.4, 5.6, zm + 2.0), Vector3(0.7, 2.4, 1.0)); block(Vector3(o.x + sx * 0.4, 6.35, zm - 1.35), Vector3(0.6, 1.1, 0.9)); block(Vector3(o.x + sx * 0.4, 6.35, zm + 1.35), Vector3(0.6, 1.1, 0.9))
			for e: float in [-1.6, 1.6]: block(Vector3(o.x + sx * 0.4, 9.6, zm + e), Vector3(0.7, 3.2, 1.8))
		show_shape(s, "Bay%d" % i)

func _vault() -> void:
	var rib := Shape.faces([Vector2(0.17, 0.1), Vector2(0.17, -0.10), Vector2(0.11, -0.16), Vector2(0.09, -0.24), Vector2(0.04, -0.30), Vector2(-0.04, -0.30), Vector2(-0.09, -0.24), Vector2(-0.11, -0.16), Vector2(-0.17, -0.10), Vector2(-0.17, 0.1)])
	var hgt := func(x: float, z: float) -> float: return SPRING + maxf(arch(x, A, TOP), arch(z * A / 2.5, A, TOP))
	for i in 5:
		var s := fresh(); var z0: float = 5.5 - 5.0 * i; var n := 11; s.kind = 3; s.id = 0; s.ao = 0.85
		for jx in n * 2:
			for jz in n * 2:
				var x0 := -1.0 + float(jx) / n; var zz := -1.0 + float(jz) / n; var d := 1.0 / n; var flip := (jx < n) == (jz < n)
				var q := [Vector2(x0, zz), Vector2(x0 + d, zz), Vector2(x0 + d, zz + d), Vector2(x0, zz + d)]
				for tr: Array in ([[0, 1, 2], [0, 2, 3]] if flip else [[0, 1, 3], [1, 2, 3]]):
					var m: Vector2 = (q[tr[0]] + q[tr[1]] + q[tr[2]]) / 3.0; var across := absf(m.x) < absf(m.y); var ids := []        # across: this piece hangs between the ribs over the nave
					for k: int in tr:
						var c: Vector2 = q[k]; var P := Vector3(c.x * A, 0, z0 + c.y * 2.5); var h := 0.0; var nn: Vector3; var u: Vector2
						h = arch((c.x if across else c.y) * A, A, TOP)
						P.y = SPRING + h
						var e := 0.004
						if absf(m.x) >= absf(m.y): var dh := (arch((c.y + e) * A, A, TOP) - arch((c.y - e) * A, A, TOP)) / (2 * e * 2.5); nn = Vector3(0, -1, clampf(dh, -6, 6)).normalized(); u = Vector2(P.x, P.y * 0.8 + absf(c.y) * 1.2); ids.append(s.vert(P, nn, Vector3.RIGHT, signf(nn.cross(Vector3.RIGHT).y + 0.0001), u))
						else: var dh := (arch((c.x + e) * A, A, TOP) - arch((c.x - e) * A, A, TOP)) / (2 * e * A); nn = Vector3(clampf(dh, -6, 6), -1, 0).normalized(); u = Vector2(P.z, P.y * 0.8 + absf(c.x) * 2.2); ids.append(s.vert(P, nn, Vector3.BACK, signf(nn.cross(Vector3.BACK).y + 0.0001), u))
					s.tri(ids[0], ids[1], ids[2])
		s.kind = 1; s.ao = 1.0
		for dd: float in [-1.0, 1.0]:                                     # the two ribs that cross
			var p := []; var wide := Vector3(-2.5 * dd, 0, A).normalized()
			for k in 25: var x := -1.0 + k / 12.0; p.append([Vector3(x * A, SPRING + arch(x * A, A, TOP) + 0.05, z0 + x * 2.5 * dd), wide, Vector3.UP])
			s.sweep(rib, p)
		var p2 := []                                                      # the arch over the piers
		for q: Array in arch_path(A, TOP, 12): p2.append([Vector3(q[0].x, SPRING + q[0].y + 0.06, z0 - 2.5), Vector3.BACK, Vector3(q[1].x, q[1].y, 0)])
		var fat := []; for f: Array in rib: fat.append([f[0] * 1.5, f[1]])
		s.sweep(fat, p2)
		s.lathe(Vector3(0, SPRING + TOP - 0.42, z0), [[0.02, -0.06], [0.16, -0.05], [0.24, 0.04], [0.20, 0.12], [0.30, 0.2], [0.30, 0.34]], 10)
		show_shape(s, "Vault%d" % i)
	for i in 5:                                                         # roof for the moon
		var z0: float = 5.5 - 5.0 * i
		if i in [2]: continue
		for sx: float in [-1.0, 1.0]: beam(Vector3(sx * A, 8.6, z0), Vector3(0, 13.4, z0), 5.0, 0.25); 

func _aisles() -> void:
	var s := fresh(); s.holes = []; var str := Shape.faces([Vector2(0.0, -0.10), Vector2(0.08, -0.06), Vector2(0.14, 0.02), Vector2(0.14, 0.07), Vector2(0.0, 0.12)])
	for sx: float in [-1.0, 1.0]:
		for i in 5:
			var zm := 5.5 - 5.0 * i; var o := Vector3(8.2 * sx, 0, zm); var N := Vector3(-sx, 0, 0); s.kind = 0; s.id = 0; var w := 0.55; var open := i != 4
			var a1 := [-2.5, -w]; var a2 := [w, 2.5]; var w1 := []; for k in 9: w1.append(-w + k * w / 4)
			if open:
				s.strip(o, Vector3.BACK, a1, func(_x): return 0.0, func(_x): return 5.7, N); s.strip(o, Vector3.BACK, a2, func(_x): return 0.0, func(_x): return 5.7, N); s.strip(o, Vector3.BACK, w1, func(_x): return 0.0, func(_x): return 2.1, N, 1); s.strip(o, Vector3.BACK, w1, func(x): return 3.9 + arch(x, w, 0.95), func(_x): return 5.7, N, 1)
				s.kind = 1; var jam := Shape.faces([Vector2(0.8, 0.0), Vector2(0.26, 0.0), Vector2(0.22, -0.05), Vector2(0.16, -0.05), Vector2(0.12, 0.0), Vector2(0.0, 0.0), Vector2(-0.09, 0.08), Vector2(-0.09, 0.16), Vector2(-0.02, 0.2)])
				var wp := [[Vector3(o.x, 2.1, zm - w), Vector3(sx, 0, 0), Vector3.FORWARD]]; for q: Array in arch_path(w, 0.95, 5): wp.append([Vector3(o.x, 3.9 + q[0].y, zm + q[0].x), Vector3(sx, 0, 0), Vector3(0, q[1].y, q[1].x)])
				wp.append([Vector3(o.x, 2.1, zm + w), Vector3(sx, 0, 0), Vector3.BACK]); s.sweep(jam, wp); s.kind = 4; s.id = 2; s.box(Vector3(o.x + sx * 0.4, 3.4, zm), Basis(Vector3.RIGHT * 0.02, Vector3.UP * 1.45, Vector3.BACK * 0.02), 0.01); s.id = 0
				for y in 4: s.id = 2; s.box(Vector3(o.x + sx * 0.4, 2.5 + y * 0.6, zm), Basis(Vector3.RIGHT * 0.015, Vector3.UP * 0.02, Vector3.BACK * w), 0.01); s.id = 0
				s.box(Vector3(o.x + sx * 0.25, 2.06, zm), Basis(Vector3.RIGHT * 0.42, Vector3.UP * 0.08, Vector3.BACK * 0.72), 0.03)
			else: s.strip(o, Vector3.BACK, [-2.5, 2.5], func(_x): return 0.0, func(_x): return 5.7, N)
			s.kind = 1; s.sweep(str, [[o + Vector3(0, 1.55, -2.5), N, Vector3.UP], [o + Vector3(0, 1.55, 2.5), N, Vector3.UP]]); s.sweep(str, [[o + Vector3(0, 0.3, -2.5), N * 1.6, Vector3.UP * 1.6], [o + Vector3(0, 0.3, 2.5), N * 1.6, Vector3.UP * 1.6]])
			var tr := Shape.bundle([[Vector2(0.0, 0), 0.10], [Vector2(0.10, 0), 0.13], [Vector2(0.05, 0.15), 0.08], [Vector2(0.05, -0.15), 0.08]], 14, -PI / 2, PI / 2); var pz := Vector3(o.x, 0, zm - 2.5); s.sweep(tr, [[pz, N, Vector3.BACK], [pz + Vector3.UP * 4.2, N, Vector3.BACK]]); s.lathe(pz + Vector3.UP * 4.1, [[0.2, 0.0], [0.3, 0.06], [0.42, 0.25], [0.42, 0.35], [0.1, 0.36]], 10); s.lathe(pz, [[0.42, 0.0], [0.42, 0.3], [0.34, 0.36], [0.3, 0.5], [0.2, 0.55]], 8, PI / 8)
			var ar := []; for q: Array in arch_path(1.6, 1.3, 8): ar.append([Vector3(sx * (6.6 + q[0].x), 4.4 + q[0].y * 0.96, zm - 2.5), Vector3.BACK, Vector3(q[1].x * sx, q[1].y, 0)])
			s.sweep(Shape.faces([Vector2(0.2, 0.25), Vector2(0.2, -0.05), Vector2(0.1, -0.16), Vector2(-0.1, -0.16), Vector2(-0.2, -0.05), Vector2(-0.2, 0.25)]), ar)
			block(o + Vector3(sx * 0.3, 1.0, 0), Vector3(0.5, 2.0, 5)); block(o + Vector3(sx * 0.3, 5.4, 0), Vector3(0.5, 1.2, 5)); for e: float in [-1.55, 1.55]: block(o + Vector3(sx * 0.3, 3.4, e), Vector3(0.5, 3.0, 1.95))
		s.kind = 3; s.ao = 0.7; s.flat(Vector3(5.0 * sx, 5.7, END), Vector3(3.2 * sx, 0, 0), Vector3(0, 0, BACK - END), Vector3.DOWN); s.ao = 0.55; s.kind = 0; s.flat(Vector3(5.02 * sx, 5.6, END), Vector3(0, 0, BACK - END), Vector3.UP * 2.0, Vector3(-sx, 0, 0)); s.ao = 1.0      # closes the heads of the arches over the aisle
		block(Vector3(6.6 * sx, 6.1, -6.5), Vector3(3.6, 0.3, 30)); s.kind = 0; s.flat(Vector3(4.2 * sx, 0, END), Vector3(4.0 * sx, 0, 0), Vector3.UP * 5.8, Vector3.BACK); block(Vector3(6.4 * sx, 3, END - 0.3), Vector3(4.4, 6, 0.5))
	s.flat(Vector3(-8.2, 0, BACK), Vector3(16.4, 0, 0), Vector3.UP * 13, Vector3.FORWARD)
	show_shape(s, "Aisles")

func _end() -> void:
	var s := fresh(); s.holes = [[Vector3(3.4, 13.2, END), 1.6, 2.0]]; s.kind = 0; s.id = 0; var W := 3.1; var SILL := 2.35; var SP := 7.3; var R := 4.3
	var hi := func(x: float) -> float: return SPRING + arch(x, A, TOP) + 0.15
	var a1 := []; var a2 := []; var w1 := []; for i in 9: a1.append(-A + (A - W) * i / 8.0); a2.append(W + (A - W) * i / 8.0)
	for i in 25: w1.append(-W + W * i / 12.0)
	var o := Vector3(0, 0, END); s.strip(o, Vector3.RIGHT, a1, func(_x): return 0.0, hi, Vector3.BACK, 4); s.strip(o, Vector3.RIGHT, a2, func(_x): return 0.0, hi, Vector3.BACK, 4); s.strip(o, Vector3.RIGHT, w1, func(_x): return 0.0, func(_x): return SILL, Vector3.BACK, 1); s.strip(o, Vector3.RIGHT, w1, func(x): return SP + arch(x, W, R), hi, Vector3.BACK, 1)
	s.kind = 1; var jam := Shape.faces([Vector2(0.95, -0.10), Vector2(0.56, -0.10), Vector2(0.52, -0.06), Vector2(0.44, -0.10), Vector2(0.38, -0.04), Vector2(0.28, 0.0), Vector2(0.24, 0.06), Vector2(0.16, 0.04), Vector2(0.10, 0.10), Vector2(0.10, 0.18), Vector2(0.0, 0.2), Vector2(-0.12, 0.26), Vector2(-0.12, 0.38), Vector2(0.0, 0.42)])
	var wp := [[Vector3(-W, SILL, END), Vector3.FORWARD, Vector3.LEFT]]; for q: Array in arch_path(W, R, 14): wp.append([Vector3(q[0].x, SP + q[0].y, END), Vector3.FORWARD, Vector3(q[1].x, q[1].y, 0)])
	wp.append([Vector3(W, SILL, END), Vector3.FORWARD, Vector3.RIGHT]); s.ao = 0.6; s.sweep(jam, wp); s.ao = 1.0
	s.sweep(Shape.faces([Vector2(-0.16, -0.22), Vector2(-0.16, -0.04), Vector2(-0.10, 0.04), Vector2(0.9, 0.22)]), [[Vector3(-W - 0.2, SILL, END), Vector3.FORWARD, Vector3.UP], [Vector3(W + 0.2, SILL, END), Vector3.FORWARD, Vector3.UP]])
	# tracery: every bar a line of points; [points, width]. What is missing has fallen out long ago
	var Z := END - 0.5; var bar := []
	var arc := func(c: Vector2, r: float, a: float, b: float, n: int) -> Array:
		var p := []
		for i in n + 1: p.append(c + Vector2.from_angle(lerpf(a, b, float(i) / n)) * r)
		return p
	var head := func(c: float, y: float, half: float, rise: float) -> Array:
		var p := []
		for q: Array in arch_path(half, rise, 6): p.append(Vector2(c, y) + q[0])
		return p
	bar.append([[Vector2(-W / 2, SILL), Vector2(-W / 2, 6.6)], 0.075]); bar.append([[Vector2(0, SILL), Vector2(0, 7.2)], 0.11]); bar.append([[Vector2(W / 2, SILL), Vector2(W / 2 + 0.02, 3.7)], 0.075]); bar.append([[Vector2(W / 2, 5.9), Vector2(W / 2, 6.6)], 0.075])
	for c: float in [-1.5, -0.5, 0.5, 1.5]:
		var h: Array = head.call(c * W / 2, 6.4, W / 4, 1.05); if c == 1.5: h = h.slice(0, 5)
		bar.append([h, 0.065])
	bar.append([head.call(-W / 2, 7.1, W / 2, 2.35), 0.10]); bar.append([head.call(W / 2, 7.1, W / 2, 2.35).slice(0, 9), 0.10])
	bar.append([arc.call(Vector2(-W / 2, 8.15), 0.52, 0, TAU, 14), 0.06]); bar.append([arc.call(Vector2(W / 2, 8.15), 0.52, 0.5, 3.9, 9), 0.06])
	bar.append([arc.call(Vector2(0, 9.95), 0.98, -0.7, 4.6, 20), 0.095])
	for i in 6:
		if i == 5: continue
		var an := TAU * i / 6 + PI / 6; var d := Vector2.from_angle(an); bar.append([arc.call(Vector2(0, 9.95) + d * 0.55, 0.34, an - 1.9, an + 1.9, 7), 0.05])
	for i in 4: var an := PI / 2 * i; bar.append([arc.call(Vector2(-W / 2, 8.15) + Vector2.from_angle(an) * 0.26, 0.2, an - 1.7, an + 1.7, 5), 0.04])
	var bp := func(w: float) -> Array: return Shape.faces([Vector2(-w * 1.9, 0.0), Vector2(-w * 1.1, w * 0.9), Vector2(w * 1.1, w * 0.9), Vector2(w * 1.9, 0.0), Vector2(w * 1.1, -w * 0.9), Vector2(-w * 1.1, -w * 0.9), Vector2(-w * 1.9, 0.0)])
	for b: Array in bar:
		var pts: Array = b[0]; var p := []; var w: float = b[1]
		for i in pts.size():
			var d: Vector2 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized(); p.append([Vector3(pts[i].x, pts[i].y, Z), Vector3.BACK, Vector3(-d.y, d.x, 0)])
			if i > 0: beam(Vector3(pts[i - 1].x, pts[i - 1].y, Z), Vector3(pts[i].x, pts[i].y, Z), w * 2.0, w * 3.0)
		s.sweep(bp.call(w), p)
	s.kind = 4; s.id = 2; for y: float in [3.5, 4.5, 5.5]: s.box(Vector3(-0.7 if y == 4.5 else 0.0, y, Z), Basis(Vector3.RIGHT * (W - 0.7 if y == 4.5 else W), Vector3.UP * 0.032, Vector3.BACK * 0.032), 0.012); beam(Vector3(-W, y, Z), Vector3(W if y != 4.5 else 1.3, y, Z), 0.04)
	show_shape(s, "Window")
	var g := MeshInstance3D.new(); var gq := QuadMesh.new(); gq.size = Vector2(W * 2, 9.45); g.mesh = gq; g.position = Vector3(0, SILL + 4.725, Z - 0.02); g.material_override = Look.shader("glass"); g.name = "Glass"; add_child(g)
	light.glass(Rect2(-W, SILL, W * 2, 9.45), Z, glass(W, SILL))
	for sx: float in [-1.0, 1.0]:
		block(Vector3(sx * 4.05, 6.5, END - 0.4), Vector3(1.6, 13, 0.8)); var last := Vector2.ZERO
		for i in 9: var x := W * (1.0 - i / 8.0); var y := SP + arch(x, W, R); block(Vector3(sx * (x + 0.1), y + 2.22, END - 0.4), Vector3(0.5, 4.0, 0.8))
	block(Vector3(0, SILL / 2, END - 0.4), Vector3(6, SILL, 0.8))

## What is left of the coloured glass: 96 x 144 squares, half of what each does to the light; .5 grey = the pane has fallen out; alpha 0 = nothing there, .5 = lead, 1 = glass.
## Ruby and deep blue, a little gold; it survives in the head of the window and in ragged corners below.
static func glass(W: float, SILL: float) -> Image:
	const GW := 96; const GH := 144
	const RUBY := [Color(1.0, 0.07, 0.05), Color(0.78, 0.03, 0.05), Color(1.0, 0.16, 0.06)]; const BLUE := [Color(0.10, 0.28, 0.92), Color(0.06, 0.38, 0.78), Color(0.11, 0.17, 0.66)]; const GOLD := Color(1.0, 0.62, 0.14); const PALE := Color(0.30, 0.44, 0.44)
	var img := Image.create_empty(GW, GH, false, Image.FORMAT_RGBA8); var n := FastNoiseLite.new(); n.seed = 4; n.frequency = 0.055; n.fractal_octaves = 2; var rng := RandomNumberGenerator.new()
	var pick := func(a: int, b: int, c: int) -> float: rng.seed = a * 7349 + b * 911 + c * 31 + 17; rng.randf(); return rng.randf()
	for j in GH:
		for i in GW:
			var x := -W + (i + 0.5) / GW * W * 2.0; var y := SILL + 9.45 * (1.0 - (j + 0.5) / GH); var c := Color(1, 1, 1); var lead := false; var cell := Vector2i.ZERO; var kind := 0
			var o := Vector2(x, y - 9.95); var r := o.length(); var s2 := Vector2(absf(x) - W / 2.0, y - 8.15); var r2 := s2.length()
			if r < 0.98:                                                 # the rose: petals of ruby, a ring of blue, gold in the middle
				var an := fposmod(o.angle() - PI / 6 + PI / 6, TAU) / TAU * 6.0; kind = 1; cell = Vector2i(int(an * 2.0), int(r * 5.0)); c = GOLD if r < 0.17 else RUBY[int(an) % 3] if r < 0.70 else BLUE[int(an * 3.0) % 3]; lead = absf(r - 0.70) < 0.035 or absf(r - 0.17) < 0.03
			elif r2 < 0.52: var an := fposmod(s2.angle(), TAU) / TAU * 8.0; kind = 2; cell = Vector2i(int(an) + (20 if x > 0 else 0), int(r2 * 6.0)); c = GOLD if r2 < 0.12 else BLUE[int(an) % 3] if r2 < 0.36 else RUBY[int(an) % 3]; lead = absf(r2 - 0.36) < 0.03
			elif y > 7.45: cell = Vector2i(floori(x / 0.34), floori(y / 0.30)); kind = 3; var q: float = pick.call(cell.x, cell.y, 3); c = BLUE[int(q * 3.0)] if q < 0.66 else RUBY[int(q * 9.0) % 3]; lead = fposmod(x, 0.34) < 0.065 or fposmod(y, 0.30) < 0.065
			else:                                                          # the lights below: a border of small ruby and blue panes round a field of pale lozenges, here and there a coloured one
				var lx := fposmod(x + W, W / 2.0) ; var e := minf(lx, W / 2.0 - lx); kind = 4
				if e < 0.24: cell = Vector2i(floori((x + W) / (W / 4.0)) + 40, floori(y / 0.36)); c = RUBY[absi(cell.y) % 3] if (cell.x + cell.y) % 2 == 0 else BLUE[absi(cell.y) % 3]; lead = absf(e - 0.24) < 0.035 or fposmod(y, 0.36) < 0.065
				else: var u := (x + y * 0.62) / 0.36; var v := (x - y * 0.62) / 0.36; cell = Vector2i(floori(u), floori(v)); var q: float = pick.call(cell.x, cell.y, 5); c = GOLD if q > 0.93 else RUBY[0] if q > 0.84 else BLUE[1] if q > 0.74 else PALE.darkened(0.25 * q); lead = fposmod(u, 1.0) < 0.16 or fposmod(v, 1.0) < 0.16
			var keep: float = 0.10 + 0.42 * smoothstep(5.2, 8.4, y) - 0.26 * smoothstep(0.1, 1.6, x) * smoothstep(9.2, 7.0, y) + 0.22 * smoothstep(2.2, 3.0, absf(x)) + 0.10 * smoothstep(3.6, 2.4, y); var die_: float = pick.call(cell.x, cell.y, kind + 8)
			var gone := n.get_noise_2d(i, j) * 0.9 + 0.5 + (die_ - 0.5) * 0.42 > keep + 0.18
			if kind == 4: var lx := fposmod(x + W, W / 2.0); var e := minf(lx, W / 2.0 - lx); gone = e > 0.10 + 0.55 * maxf(0.0, n.get_noise_2d(i * 0.4 + 200.0, j * 1.6) * 1.6 + 0.22 + (die_ - 0.5) * 0.35) * (1.0 - 0.6 * smoothstep(0.4, 2.0, x)) + 0.5 * smoothstep(6.8, 7.4, y)       # below, only what still holds to the bars
			if gone: img.set_pixel(i, j, Color(0.5, 0.5, 0.5, 0.0))
			elif lead: img.set_pixel(i, j, Color(0.02, 0.02, 0.02, 0.5))
			else: var t: float = 0.80 + 0.40 * pick.call(cell.x, cell.y, 21) - 0.10 * float((i + j) % 2); img.set_pixel(i, j, Color(c.r * t * 0.62, c.g * t * 0.62, c.b * t * 0.62, 1.0))
	return img
