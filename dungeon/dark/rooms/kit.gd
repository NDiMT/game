extends RefCounted
## The stones that repeat in every room: mesh(name) -> ArrayMesh for dark/world.gdshader, made once and kept. Frame of a wall piece: x along the wall -1.5..1.5, y up from the floor there, z into the room, 0 = the face one bumps into.
## Below 0.95 m nothing goes back or stands out more than a hand's breadth; recesses, windows and shafts are above it (what one sees is what one bumps into).
## Walls of 3.6 m:  plain  crack  blind  niche  tomb  shelf  window  drain  hearth  bones      over them: up (0.9)  tri (2.7)  great arches: rib / vault come from build.gd because they depend on the room
## door (opening 1.72 x 2.75)   passage (6 m, frame of the door: z outwards)   pier (3.6, 0.84 square)   shaft (0.9 of the shafts over it)   corbel   base capital column (12 m)   win0..win2 (great windows, 6.2 x 9.45 over the sill)
const Shape := preload("res://dark/nave/shape.gd")
const R := Vector3.RIGHT; const U := Vector3.UP; const F := Vector3.BACK      # F: out of the wall
const H := 3.6
const STRING := [Vector2(0.0, -0.10), Vector2(0.07, -0.06), Vector2(0.12, 0.02), Vector2(0.12, 0.07), Vector2(0.0, 0.12)]
const JAMB := [Vector2(0.24, 0.0), Vector2(0.20, -0.05), Vector2(0.14, -0.05), Vector2(0.10, 0.0), Vector2(0.0, 0.0), Vector2(-0.07, 0.06), Vector2(-0.07, 0.13), Vector2(0.0, 0.17)]
const STRING2 := [Vector2(0.0, -0.10), Vector2(0.12, 0.03), Vector2(0.0, 0.12)]
const JAMB2 := [Vector2(0.20, -0.04), Vector2(0.0, 0.0), Vector2(-0.07, 0.10), Vector2(0.0, 0.17)]
## name' is its coarse twin for what stands farther off (cull.gd): no bevels, half the bends, thin things left out
const FAR := ["blind", "bowl", "capital", "clere", "column", "corbel", "crack", "door", "drain", "hearth", "links", "niche", "pier", "ring", "shelf", "shelf_burnt", "stump", "tomb", "torch", "tri", "tri_eye", "window", "base", "grave", "grave_b", "grave_c", "cross", "fence", "tree", "fount", "tuft", "column6"]
var far := false
const PIECES := ["apse", "band", "base", "blind", "bones", "boss", "bowl", "bracket", "capital", "clere", "column", "corbel", "crack", "door", "drain", "hearth", "hook", "links", "links_far", "niche", "passage", "pier", "plain", "ring", "rod", "shaft", "shelf_burnt", "stump", "tomb", "torch", "tri", "tri_eye", "up", "win0", "win1", "win2", "window", "grave", "grave_b", "grave_c", "cross", "fence", "tree", "fount", "tuft", "plinth", "finial", "cope", "column6", "veil"]
const Pack := preload("res://dark/pack.gd")
static var _kept := {}
static var fresh := false                                       # make everything new (bake.gd)
static var _bin: Variant
static func key() -> int:                                       # changes when what makes the meshes changes
	var h := 1
	for f: String in ["rooms/kit.gd", "nave/shape.gd", "rooms/vault.gd"]: h = hash([h, FileAccess.get_file_as_string("res://dark/" + f)])
	return h
static func baked(name: String) -> ArrayMesh:                   # from kit.bin, or null
	if _bin == null:
		_bin = {} if fresh else Pack.open("res://dark/rooms/kit.bin")
		if _bin and _bin.key != key(): print("dark/rooms/kit.bin is older than what makes it: run dark/rooms/bake.gd"); _bin = {}
		if _bin: bars = _bin.more
	return Pack.mesh(_bin.meshes[name]) if _bin and _bin.meshes.has(name) else null
static func has(name: String) -> bool: return _kept.has(name)
static func mesh(name: String) -> ArrayMesh:
	if _kept.has(name): return _kept[name]
	var m := baked(name)
	if m == null: var k: RefCounted = load("res://dark/rooms/kit.gd").new(); k.s = Shape.new(); k.s.name = name; var own := name.trim_suffix("'"); k.far = own != name; k.s.rng.seed = hash(own); k.rng.seed = hash(own) + 1; k.call("_" + own); m = k.s.mesh()
	_kept[name] = m; return m
var s: Shape
var rng := RandomNumberGenerator.new()

static func arch(x: float, half: float, rise: float) -> float: var r := (half * half + rise * rise) / (2.0 * half); var q := absf(x) + r - half; return sqrt(maxf(r * r - q * q, 0.0))
static func arch_path(half: float, rise: float, seg: int) -> Array:
	var r := (half * half + rise * rise) / (2.0 * half); var top := acos(clampf((r - half) / r, -1, 1)); var o := []
	for i in seg + 1: var a := top * i / seg; o.append([Vector2(r - half - r * cos(a), r * sin(a)), Vector2(-cos(a), sin(a))])
	for i in range(seg - 1, -1, -1): var a := top * i / seg; o.append([Vector2(-(r - half - r * cos(a)), r * sin(a)), Vector2(cos(a), sin(a))])
	return o
static func span(a: float, b: float, n: int) -> Array: return range(n + 1).map(func(i): return lerpf(a, b, float(i) / n))
func face(a: float, b: float, lo: float, hi: float, z := 0.0, ny := 1) -> void: s.strip(F * z, R, [a, b], func(_x): return lo, func(_x): return hi, F, ny)
func foot() -> void:                                            # the plinth: darker where it meets the floor
	s.kind = 0; s.id = 0; var o := s.ao
	for q: Array in [[0.0, 0.12, 0.42, 0.62], [0.12, 0.45, 0.62, 0.86], [0.45, 0.82, 0.86, 1.0]]:
		var i := s.v.size(); s.flat(Vector3(-1.5, q[0], 0), R * 3.0, U * (q[1] - q[0]), F, 1, 1, Vector2(48.5, q[0]))
		for j in 4: s.c[(i + j) * 4 + 1] = int(255.0 * (q[2] if j < 2 else q[3]))
	s.ao = o
func string(y: float, k := 1.0, a := -1.5, b := 1.5) -> void: s.kind = 1; s.id = 0; s.sweep(Shape.faces((STRING2 if far else STRING).map(func(q): return q * k)), [[Vector3(a, y, 0), F, U], [Vector3(b, y, 0), F, U]])
## an opening with a pointed head: half width, foot, where the arch begins, its rise, how deep; back: close it behind
func recess(x: float, w: float, y0: float, sp: float, rise: float, deep: float, back := true, ao := 0.6, seg := 5, slim := false) -> void:
	if far: seg = maxi(2, (seg + 1) / 2)
	s.kind = 1; s.id = 0; var j := [Vector2(deep, 0.0)]
	for q: Vector2 in ([Vector2(0.06, 0.0), Vector2(-0.05, 0.05), Vector2(-0.05, 0.13)] if slim and not far else [Vector2(0.0, 0.0), Vector2(-0.05, 0.13)] if slim else JAMB2 if far else JAMB): if q.x < deep: j.append(q)
	var p := [[Vector3(x - w, y0, 0), -F, -R]]
	for q: Array in arch_path(w, rise, seg): p.append([Vector3(x + q[0].x, sp + q[0].y, 0), -F, Vector3(q[1].x, q[1].y, 0)])
	p.append([Vector3(x + w, y0, 0), -F, R]); s.ao = 0.85; s.sweep(Shape.faces(j), p); s.ao = ao
	s.kind = 0; s.flat(Vector3(x - w, y0, -deep), R * w * 2.0, F * deep, U, 1, 1)
	if back: s.strip(Vector3(x, 0, -deep), R, span(-w, w, seg * 2), func(_x): return y0, func(q): return sp + arch(q, w, rise), F, 1)
	s.ao = 1.0
## the wall face from y0 to y1 with such openings left out: [[x, w, foot, spring, rise], ...] from left to right
func holed(list: Array, y0 := 0.82, y1 := H) -> void:
	s.kind = 0; s.id = 0; s.ao = 1.0; var at := -1.5
	for q: Array in list:
		var a: float = q[0] - q[1]; var b: float = q[0] + q[1]
		if a > at + 0.01: face(at, a, y0, y1)
		if q[2] > y0 + 0.01: face(a, b, y0, q[2])
		s.strip(R * q[0], R, span(-q[1], q[1], 6 if far else 10), func(x): return q[3] + arch(x, q[1], q[4]), func(_x): return y1, F, 1); at = b
	if at < 1.49: face(at, 1.5, y0, y1)
func bx(x: float, y: float, z: float, w: float, h: float, d: float, id := -1, bev := 0.02, turn := 0.0) -> void:
	if id >= 0: s.kind = 4; s.id = id
	s.box(Vector3(x, y, z), Basis(U, turn).scaled_local(Vector3(w, h, d) * 0.5), 0.0 if far else bev)
func brick(x: float, y: float, z: float, w: float, h: float, d: float, id: int, turn := 0.0) -> void:      # cheap: front, top and sides only
	s.kind = 4; s.id = id; var b := Basis(U, turn); var o := Vector3(x, y, z) ; var e := b.x * w; var f := U * h; var g := b.z * d; var c := o - e * 0.5 + g * 0.5; var off := Vector2(rng.randf() * 9.0, rng.randf() * 9.0)
	s.flat(c, e, f, b.z, 1, 1, off)
	if far: return
	s.flat(c + f, e, -g, U, 1, 1, off); s.flat(c - g, g, f, -b.x, 1, 1, off); s.flat(c + e - g, g, f, b.x, 1, 1, off)
func book(x: float, y: float, z: float, w: float, h: float, id: int) -> void:      # its back is painted by the shader (kind 5), so that it is a book from close by too
	var a := clampi(roundi((w - 0.03) / 0.006), 0, 15); var b := clampi(roundi((h - 0.22) / 0.016), 0, 15); w = 0.03 + a * 0.006; h = 0.22 + b * 0.016; brick(x, y, z, w, h, 0.26, id)
	for i in range(s.v.size() - (4 if far else 16), s.v.size() - (0 if far else 12)): s.c[i * 4] = 5; s.c[i * 4 + 3] = a + b * 16; s.uv[i] = Vector2(-w * 0.5 if s.v[i].x < x else w * 0.5, 0.0 if s.v[i].y < y + 0.01 else h)
func colonnette(x: float, z: float, y0: float, y1: float, r := 0.05) -> void:
	s.kind = 1; s.id = 0
	if far: s.lathe(Vector3(x, 0, z), [[r * 1.9, y0], [r, y0 + 0.14], [r, y1 - 0.15], [r * 1.9, y1]], 4); return
	s.lathe(Vector3(x, 0, z), [[r * 1.9, y0], [r * 1.9, y0 + 0.06], [r * 1.2, y0 + 0.13], [r, y0 + 0.16], [r, y1 - 0.2], [r * 1.5, y1 - 0.17], [r * 1.1, y1 - 0.13], [r * 1.9, y1 - 0.02], [r * 1.9, y1]], 7)

# ------------------------------------------------------------------ walls
func _plain() -> void: foot(); face(-1.5, 1.5, 0.82, H); string(0.9, 0.8); string(3.45)
func _veil() -> void: far = true; foot(); face(-1.5, 1.5, 0.82, H); string(3.45)      # a bare wall that takes the place of a rich one from afar (cull.gd)
func _crack() -> void:                                         # stones have fallen out, rubble core behind
	foot(); s.kind = 0; s.holes = [[Vector3(0.35, 2.2, 0), 0.62, 0.8], [Vector3(-0.2, 1.65, 0), 0.40, 0.6]]
	var nx := 6 if far else 10; var ny := 4 if far else 7; var dx := 3.0 / nx; var dy := 2.779 / ny
	for j in ny: for i in nx: s.flat(Vector3(-1.5 + i * dx, 0.82 + j * dy, 0), R * dx, U * dy, F, 1, 1, Vector2(48.5 + i * dx, 0.82 + j * dy))
	s.holes = []; s.kind = 4; s.id = 0; s.ao = 0.45; s.flat(Vector3(-1.2, 0.9, -0.34), R * 2.6, U * 2.5, F)
	for i in (14 if far else 26): bx(rng.randf_range(-0.9, 1.2), rng.randf_range(1.0, 3.0), -0.30, rng.randf_range(0.15, 0.42), rng.randf_range(0.12, 0.3), 0.3, 0, 0.04, rng.randf_range(-0.4, 0.4))
	s.ao = 1.0; string(0.9, 0.8); string(3.45)
func _blind() -> void:                                         # two lancets with a shaft between them
	var l := []; for x: float in [-0.64, 0.64]: l.append([x, 0.46, 1.06, 2.35, 0.72])
	foot(); holed(l)
	for q: Array in l: recess(q[0], q[1], q[2], q[3], q[4], 0.36, true, 0.62)
	string(0.95, 0.9); string(3.45)
	for x: float in [-1.13, -0.03, 0.03, 1.13]: colonnette(x, 0.0 if absf(x) > 0.5 else 0.03, 1.06, 2.42, 0.045)
	s.kind = 4; s.id = 0; bx(0, 2.95, -0.02, 0.34, 0.34, 0.10, 0, 0.05, 0.0)
func _sill(w: float, y: float) -> void: bx(0, y - 0.06, 0.02, w, 0.12, 0.16, 0, 0.03)
func _niche() -> void:                                         # somebody stands in it (dress.gd puts him there: foot of the statue at y 1.12, z -0.42)
	foot(); holed([[0.0, 0.62, 1.0, 2.62, 0.74]]); recess(0.0, 0.62, 1.0, 2.62, 0.74, 0.95, true, 0.5, 7); string(3.45); _sill(1.5, 1.0); bx(0, 1.06, -0.42, 0.9, 0.12, 0.8, 0, 0.03)
	for x: float in [-0.76, 0.76]: colonnette(x, 0.02, 1.0, 2.68, 0.055)
func _tomb() -> void:                                          # a wide low arch over a stone coffin set into the wall (top of its lid at y 1.0)
	foot(); holed([[0.0, 1.05, 0.98, 1.75, 0.95]]); recess(0.0, 1.05, 0.98, 1.75, 0.95, 0.80, true, 0.5, 8); string(3.45); s.kind = 4; bx(0, 0.93, 0.0, 2.3, 0.14, 0.16, 0, 0.03)
	for i in 5: bx(-0.88 + i * 0.44, 0.5, 0.02, 0.30, 0.52, 0.06, 0, 0.03)
func _shelf(burnt := false) -> void:                           # books in the wall, some on chains
	foot(); s.kind = 0; face(-1.5, -1.12, 0.82, H); face(1.12, 1.5, 0.82, H); face(-1.12, 1.12, 3.2, H); face(-1.12, 1.12, 0.82, 0.96); s.ao = 0.4; face(-1.12, 1.12, 0.96, 3.2, -0.42); s.ao = 1.0
	for x: float in [-1.12, 0.0, 1.12]: bx(x, 2.08, -0.2, 0.09, 2.3, 0.44, 9, 0.015)
	for y: float in [0.96, 1.52, 2.08, 2.64, 3.2]: bx(0, y, -0.2, 2.24, 0.06, 0.46, 9, 0.012)
	for k in 4:
		for half in 2:
			var x := -1.06 + half * 1.12; var end := x + 0.98; var y := 0.99 + k * 0.56; s.ao = 0.75
			while x < end:
				var w := rng.randf_range(0.045, 0.11); var h := rng.randf_range(0.28, 0.46); var q := rng.randf()
				if q < (0.34 if burnt else 0.10): x += rng.randf_range(0.10, 0.4); continue
				if q > 0.94 and x + 0.4 < end: for j in 3: brick(x + 0.2, y + j * 0.07, -0.2, 0.34, 0.065, 0.26, 5 if j % 2 else 6, rng.randf_range(-0.2, 0.2)); 
				if q > 0.94 and x + 0.4 < end: x += 0.42; continue
				book(x + w * 0.5, y, -0.20 + rng.randf_range(-0.03, 0.05), w, h, [5, 5, 6, 9, 5][rng.randi() % 5]); x += w + 0.006
	s.ao = 1.0; string(3.45); s.kind = 4
	if far: return
	for i in 7: bx(-1.0 + i * 0.33, 0.93, 0.03, 0.02, 0.10, 0.02, 2, 0.004)
	bx(0, 0.98, 0.04, 2.2, 0.025, 0.025, 2, 0.006)
func _shelf_burnt() -> void: _shelf(true)
func _window() -> void:                                        # a barred lancet, the night behind it
	foot(); holed([[0.0, 0.42, 1.55, 2.65, 0.62]]); recess(0.0, 0.42, 1.55, 2.65, 0.62, 0.8, false, 0.9, 6); string(1.12, 0.9); string(3.45); _sill(1.1, 1.55)
	for x: float in [-0.2, 0.0, 0.2]: bx(x, 2.4, -0.45, 0.03, 1.75, 0.03, 2, 0.006)
	for y: float in [1.9, 2.45]: bx(0, y, -0.45, 0.86, 0.035, 0.035, 2, 0.006)
func _drain() -> void:                                         # a round mouth with a bronze grille; water has run out of it for a long time
	foot(); s.kind = 0; var c := Vector3(0, 2.1, 0); var r := 0.62
	face(-1.5, -r, 0.82, H); face(r, 1.5, 0.82, H); s.strip(U * 2.1, R, span(-r, r, 8 if far else 14), func(x): return sqrt(maxf(r * r - x * x, 0.0)), func(_x): return H - 2.1, F, 1); s.strip(Vector3.ZERO, R, span(-r, r, 8 if far else 14), func(_x): return 0.82, func(x): return 2.1 - sqrt(maxf(r * r - x * x, 0.0)), F, 1)
	s.kind = 1; var p := []; for i in (11 if far else 21): var a := TAU * i / (10 if far else 20); var d := Vector3(cos(a), sin(a), 0); p.append([c + d * r, -F, d])
	s.sweep(Shape.faces([Vector2(1.0, 0.0), Vector2(0.10, 0.0), Vector2(0.0, 0.02), Vector2(-0.10, 0.07), Vector2(-0.10, 0.20), Vector2(0.0, 0.24)]), p); s.kind = 4; s.id = 0; s.ao = 0.2; s.flat(c + Vector3(-r, -r, -1.0), R * r * 2, U * r * 2, F); s.ao = 1.0
	for i in 5: var x := -0.44 + i * 0.22; var h := sqrt(r * r - x * x); bx(x, 2.1, -0.10, 0.05, h * 2.0, 0.05, 4, 0.012)
	for y: float in [-0.25, 0.2]: bx(0, 2.1 + y, -0.10, sqrt(r * r - y * y) * 2.0, 0.05, 0.05, 4, 0.012)
	string(3.45)
func _hearth() -> void:                                        # a fire in the wall: iron basket at y 1.1, z -0.35
	foot(); holed([[0.0, 0.78, 0.98, 1.95, 0.88]]); recess(0.0, 0.78, 0.98, 1.95, 0.88, 0.85, true, 0.75, 8); string(3.45); _sill(1.9, 0.98)
	s.kind = 4; s.id = 2; for i in 9: if not far or i % 2 == 0: bx(-0.48 + i * 0.12, 1.17, -0.12, 0.025, 0.34, 0.025, 2, 0.005)
	bx(0, 1.31, -0.12, 1.02, 0.03, 0.035, 2, 0.006); bx(0, 1.05, -0.12, 1.02, 0.03, 0.035, 2, 0.006); s.kind = 4
	for i in 16: bx(rng.randf_range(-0.45, 0.45), 1.05 + rng.randf() * 0.12, rng.randf_range(-0.6, -0.2), 0.2, 0.09, 0.12, 13 if i % 3 else 9, 0.02, rng.randf() * 3.0)
func _bones() -> void:                                         # an ossuary: skulls behind bars (dress.gd lays them)
	foot(); s.kind = 0; face(-1.5, -1.0, 0.82, H); face(1.0, 1.5, 0.82, H); face(-1.0, 1.0, 0.82, 1.0); face(-1.0, 1.0, 2.7, H); s.ao = 0.35; face(-1.0, 1.0, 1.0, 2.7, -0.55); s.ao = 0.7; s.kind = 1
	s.flat(Vector3(-1.0, 1.0, -0.55), F * 0.55, U * 1.7, R); s.flat(Vector3(1.0, 1.0, -0.55), F * 0.55, U * 1.7, -R); s.flat(Vector3(-1.0, 1.0, -0.55), R * 2.0, F * 0.55, U); s.flat(Vector3(-1.0, 2.7, -0.55), R * 2.0, F * 0.55, -U); s.ao = 1.0
	bx(0, 1.85, -0.25, 2.0, 0.09, 0.5, 0, 0.02); bx(0, 0.95, 0.01, 2.2, 0.12, 0.12, 0, 0.03); bx(0, 2.74, 0.01, 2.2, 0.12, 0.12, 0, 0.03)
	for i in 5: bx(-0.8 + i * 0.4, 1.85, -0.02, 0.028, 1.75, 0.028, 2, 0.005)
	string(3.45)
func _up() -> void: s.kind = 0; face(-1.5, 1.5, 0.0, 0.9)                 # 0.9 m of nothing but blocks
func _tri() -> void:                                           # a gallery of three small arches over the wall, 2.7 m, dark behind
	var l := []; for x: float in [-0.92, 0.0, 0.92]: l.append([x, 0.36, 0.42, 1.35, 0.55])
	holed(l, 0.0, 2.7)
	for q: Array in l: recess(q[0], q[1], q[2], q[3], q[4], 0.7, true, 0.38, 3, true)
	string(0.36, 0.9); string(2.58)
	for x: float in [-1.30, -0.46, 0.46, 1.30]: s.kind = 1; s.lathe(Vector3(x, 0, 0.02), [[0.08, 0.42], [0.05, 0.52], [0.05, 1.28], [0.095, 1.42]], 3 if far else 5)
func _tri_eye() -> void:                                       # or one round eye, open to the night
	s.kind = 0; var r := 0.72; face(-1.5, -r, 0, 2.7); face(r, 1.5, 0, 2.7); s.strip(U * 1.45, R, span(-r, r, 8 if far else 14), func(x): return sqrt(maxf(r * r - x * x, 0.0)), func(_x): return 1.25, F, 1); s.strip(Vector3.ZERO, R, span(-r, r, 8 if far else 14), func(_x): return 0.0, func(x): return 1.45 - sqrt(maxf(r * r - x * x, 0.0)), F, 1)
	s.kind = 1; var p := []; for i in (11 if far else 21): var a := TAU * i / (10 if far else 20); var d := Vector3(cos(a), sin(a), 0); p.append([Vector3(0, 1.45, 0) + d * r, -F, d])
	s.sweep(Shape.faces([Vector2(0.6, 0.0), Vector2(0.2, 0.0), Vector2(0.14, -0.05), Vector2(0.08, 0.0), Vector2(0.0, 0.02), Vector2(-0.08, 0.07), Vector2(-0.08, 0.16), Vector2(0.0, 0.2)]), p)
	for k in 5: var a := TAU * k / 5 + 0.3; var q := []; for i in 9: var b := a - 1.8 + 3.6 * i / 8; var d := Vector3(cos(b), sin(b), 0); q.append([Vector3(cos(a) * 0.38, 1.45 + sin(a) * 0.38, -0.35) + d * 0.27, F, d])
	string(0.1, 0.9); string(2.58)
func _clere() -> void:                                         # 6 m wide, from the beginning of the vault up: a window in the head of a bay
	s.kind = 0; s.strip(Vector3.ZERO, R, span(-0.8, 0.8, 1), func(_x): return 0.0, func(_x): return 0.9, F, 1); s.strip(Vector3.ZERO, R, span(-0.8, 0.8, 6 if far else 10), func(x): return 3.1 + arch(x, 0.8, 1.2), func(_x): return 8.1, F, 1)
	for q: Array in [[-3.0, -0.8], [0.8, 3.0]]: face(q[0], q[1], 0.0, 8.1, 0.0, 2)
	recess(0.0, 0.8, 0.9, 3.1, 1.2, 0.8, false, 0.9, 6); bx(0, 2.5, -0.4, 0.09, 3.4, 0.12, 0, 0.03); bx(0, 0.84, 0.0, 2.0, 0.14, 0.2, 0, 0.03)
	for y: float in [1.7, 2.6]: bx(0, y, -0.4, 1.6, 0.04, 0.04, 2, 0.006)
func _bowl() -> void:                                          # of fire, on three rods; y 0 = its foot, the chain begins at 1.25
	s.kind = 4; s.id = 2; s.lathe(Vector3.ZERO, [[0.05, -0.06], [0.17, 0.0], [0.33, 0.10], [0.40, 0.24], [0.44, 0.26], [0.44, 0.31], [0.38, 0.31], [0.34, 0.23]], 7 if far else 12); s.id = 13; s.lathe(Vector3.ZERO, [[0.36, 0.26], [0.24, 0.32], [0.0, 0.36]], 6 if far else 10); s.id = 2
	for i in 8: var a := TAU * i / 8; var d := Vector3(cos(a), 0, sin(a)); s.box(d * 0.43 + U * 0.36, Basis(Vector3(-d.z, 0, d.x) * 0.025, U * 0.09, d * 0.012), 0.01)
	for i in 3: var a := TAU * i / 3; var d := Vector3(cos(a), 0, sin(a)); var x := U * 1.25 - (d * 0.43 + U * 0.28); s.box(d * 0.215 + U * 0.765, Basis(x.cross(U).normalized() * 0.014, x * 0.5, x.cross(x.cross(U)).normalized() * 0.014), 0.006)
func rod(a: Vector3, c: Vector3, w: float) -> void:              # a thin bar with three sides, for what is far up
	var y := (c - a).normalized(); var x := y.cross(R if absf(y.x) < 0.8 else F).normalized(); s.sweep(Shape.bundle([[Vector2.ZERO, w]], 3), [[a, x, x.cross(y)], [c, x, x.cross(y)]])
func _links_far() -> void:                                     # the same chain high up, where a link is three pixels
	s.kind = 4; s.id = 2
	for i in 5: var y := U * (0.13 + i * 0.26); rod(y - U * 0.095, y + U * 0.095, 0.016 if i % 2 else 0.011)
func _links() -> void:                                         # 1.3 m of chain
	s.kind = 4; s.id = 2
	for i in 9:
		var e := R if i % 2 else F; var y := U * (0.072 + i * 0.1444)
		for q: float in [-1.0, 1.0]: rod(y + e * q * 0.030 - U * 0.088, y + e * q * 0.034 + U * 0.088, 0.017)
func _hook() -> void: s.kind = 4; s.id = 3; s.sweep(Shape.bundle([[Vector2.ZERO, 0.02]], 5), range(9).map(func(i): return [Vector3(0.10 - 0.10 * cos(i * 0.5) if i > 0 else 0.0, -0.05 - 0.12 * sin(i * 0.42) - i * 0.01, 0), F, Vector3(sin(i * 0.5), cos(i * 0.5), 0)]))
func _rod() -> void: s.kind = 4; s.id = 3; bx(0, 0.02, 0, 1.45, 0.05, 0.05, 3, 0.012); bx(0, 0.02, -0.35, 0.05, 0.05, 0.7, 3, 0.01)
func _torch() -> void:                                         # the iron arm; its fire is at (0, 2.16, 0.42)
	s.kind = 4; s.id = 2; bx(0, 1.95, 0.02, 0.15, 0.40, 0.04, 2, 0.012); s.box(Vector3(0, 1.80, 0.2), Basis(R * 0.02, (U * 0.45 + F).normalized() * 0.21, (U - F * 0.45).normalized() * 0.02), 0.008)
	var c := Vector3(0, 1.9, 0.42); s.lathe(c, [[0.03, -0.14], [0.05, 0.0], [0.10, 0.14], [0.12, 0.17], [0.12, 0.21], [0.08, 0.21]], 8); s.id = 13; s.lathe(c, [[0.09, 0.18], [0.0, 0.25]], 8); s.id = 2
	for i in 5: var a := TAU * i / 5; s.box(c + Vector3(cos(a) * 0.125, 0.26, sin(a) * 0.125), Basis(Vector3(-sin(a), 0, cos(a)) * 0.014, U * 0.07, Vector3(cos(a), 0, sin(a)) * 0.008), 0.004)

# ------------------------------------------------------------------ doors
func _door() -> void:
	s.kind = 0; var w := 0.86; var h := 2.75
	for q: Array in [[-1.5, -w], [w, 1.5]]: face(q[0], q[1], 0.0, 0.5); face(q[0], q[1], 0.5, H, 0.0, 2)
	s.strip(Vector3.ZERO, R, [-w, w], func(_x): return h, func(_x): return H, F)
	s.kind = 1; var p := [[Vector3(-w, 0, 0), -F, -R], [Vector3(-w, h, 0), -F, -R + U], [Vector3(w, h, 0), -F, R + U], [Vector3(w, 0, 0), -F, R]]
	s.sweep(Shape.faces([Vector2(0.62, 0.0), Vector2(0.18, 0.0), Vector2(0.14, 0.06), Vector2(0.08, 0.04), Vector2(0.04, 0.10), Vector2(-0.05, 0.12), Vector2(-0.10, 0.20), Vector2(-0.10, 0.32), Vector2(0.0, 0.36)]), p)
	for x: float in [-1.0, 1.0]: bx(x * 1.03, 0.16, 0.04, 0.34, 0.32, 0.16, 0, 0.04); bx(x * 1.04, h + 0.28, 0.06, 0.36, 0.26, 0.24, 0, 0.05)      # feet, and the ends of the lintel
	bx(0, h + 0.62, 0.05, 2.5, 0.12, 0.26, 0, 0.04); s.kind = 1
	for y: float in [H - 0.1]: string(y)
func _passage() -> void:                                       # frame of the door: x to the right going out, z outwards 0..6; the two walls stand at x +-1.2
	s.kind = 0; s.id = 0; var hv := func(x: float) -> float: return 2.62 + arch(x, 1.2, 0.95)
	for x: float in [-1.0, 1.0]: for q: Array in [[0.0, 0.5, 0.45], [0.5, 2.7, 0.9]]: s.ao = q[2]; s.flat(Vector3(x * 1.2, q[0], 0), F * 6.0, U * (q[1] - q[0]), -R * x)
	s.ao = 0.8; s.kind = 3; var n := 10
	for i in n:
		var a := -1.2 + 2.4 * i / n; var b := a + 2.4 / n; var p := Vector3(a, hv.call(a), 0); var e: Vector3 = Vector3(b, hv.call(b), 0) - p; s.flat(p, F * 6.0, e, Vector3(e.y, -e.x, 0).normalized(), 1, 1, Vector2(0, a + 3.0))
	s.ao = 1.0; s.kind = 1; var rib := Shape.faces([Vector2(0.24, 0.1), Vector2(0.24, -0.08), Vector2(0.14, -0.16), Vector2(-0.14, -0.16), Vector2(-0.24, -0.08), Vector2(-0.24, 0.1)])
	for z: float in [0.52, 3.0, 5.48]:
		var q := [[Vector3(-1.2, 0, z), F, -R]]; for k: Array in arch_path(1.2, 0.95, 6): q.append([Vector3(k[0].x, 2.62 + k[0].y, z), F, Vector3(k[1].x, k[1].y, 0)])
		q.append([Vector3(1.2, 0, z), F, R]); s.sweep(rib, q)
		for x: float in [-1.0, 1.0]: bx(x * 1.12, 0.12, z, 0.24, 0.24, 0.62, 0, 0.03); bx(x * 1.12, 2.55, z, 0.26, 0.16, 0.62, 0, 0.03)
	for z: float in [0.3, 5.7]:                                      # the faces round the two doorways, seen from inside
		var nn := F if z < 1.0 else -F; s.kind = 0; s.id = 0
		for q: Array in [[-1.2, -0.86], [0.86, 1.2]]: s.flat(Vector3(q[0], 0, z), R * (q[1] - q[0]), U * 3.6, nn)
		s.flat(Vector3(-0.86, 2.75, z), R * 1.72, U * 0.85, nn)

# ------------------------------------------------------------------ what stands
func _pier() -> void:                                          # 0.84 square, 3.6 high, corners taken off
	s.kind = 0; s.id = 0; var a := 0.42; var c := 0.09
	for y: Array in ([[0.0, 0.5, 0.6], [0.5, 3.4, 1.0]] if far else [[0.0, 0.14, 0.5], [0.14, 0.5, 0.75], [0.5, 3.36, 1.0]]):
		s.ao = y[2]
		for k in 4: var d := Vector3(cos(k * PI / 2), 0, sin(k * PI / 2)); var e := Vector3(-d.z, 0, d.x); s.kind = 0; s.flat(d * a - e * (a - c) + U * y[0], e * (a - c) * 2.0, U * (y[1] - y[0]), d, 1, 1, Vector2(k * 2.3, y[0])); s.kind = 1; s.flat(d * a + e * (a - c) + U * y[0], (e - d) * c, U * (y[1] - y[0]), (d + e).normalized(), 1, 1, Vector2(k * 2.3, y[0]))
	s.ao = 1.0; var g := PI / 4; var w := sqrt(2.0); s.kind = 1
	if far: s.lathe(Vector3.ZERO, [[0.45 * w, 0.0], [0.45 * w, 0.24], [0.42 * w, 0.36]], 4, g); s.lathe(Vector3.ZERO, [[0.42 * w, 3.30], [0.50 * w, 3.50], [0.44 * w, 3.6]], 4, g); return
	s.lathe(Vector3.ZERO, [[0.45 * w, 0.0], [0.45 * w, 0.22], [0.43 * w, 0.28], [0.44 * w, 0.34], [0.42 * w, 0.38]], 4, g); s.lathe(Vector3.ZERO, [[0.42 * w, 3.28], [0.44 * w, 3.32], [0.43 * w, 3.37], [0.49 * w, 3.46], [0.50 * w, 3.56], [0.44 * w, 3.6], [0.05, 3.6]], 4, g)
const TRIO := [[Vector2(0, 0), 0.17], [Vector2(0.20, 0), 0.15], [Vector2(0.10, 0.22), 0.10], [Vector2(0.10, -0.22), 0.10]]
func _shaft() -> void:                                         # 0.9 m of the shafts that carry the vault; z = out of the wall, 0 = the edge of the rock's face
	s.kind = 1; var b := Shape.bundle(TRIO, 14, -PI / 2, PI / 2); s.sweep(b, [[Vector3.ZERO, F, -R], [U * 0.9, F, -R]])
func _ring() -> void: s.kind = 1; s.lathe(F * 0.06, [[0.24, 0.0], [0.33, 0.04], [0.35, 0.09], [0.33, 0.14], [0.24, 0.18]], 6 if far else 10)
func _corbel() -> void:                                        # where the shafts begin and where the ribs do
	s.kind = 1
	if far: s.lathe(F * 0.06, [[0.24, -0.42], [0.33, -0.38], [0.30, -0.32], [0.50, -0.08], [0.50, 0.04]], 6, PI / 6); return
	s.lathe(F * 0.06, [[0.24, -0.42], [0.33, -0.38], [0.30, -0.32], [0.34, -0.24], [0.46, -0.10], [0.50, -0.06], [0.50, 0.04], [0.2, 0.05]], 8, PI / 8)
	for j in 5: var an := PI * j / 4; var d := Vector3(cos(an), 0, sin(an)); s.kind = 4; s.box(F * 0.06 + d * 0.38 + U * -0.19, Basis(Vector3(-d.z, 0, d.x) * 0.06, (U + d * 0.5).normalized() * 0.11, d * 0.04), 0.0)
const CORE := [[Vector2.ZERO, 0.36], [Vector2(0.33, 0), 0.15], [Vector2(-0.33, 0), 0.15], [Vector2(0, 0.33), 0.15], [Vector2(0, -0.33), 0.15], [Vector2(0.27, 0.27), 0.085], [Vector2(-0.27, 0.27), 0.085], [Vector2(0.27, -0.27), 0.085], [Vector2(-0.27, -0.27), 0.085]]
func _base() -> void:
	s.kind = 1
	if far: s.lathe(Vector3.ZERO, [[0.62, 0.0], [0.62, 0.2], [0.56, 0.25], [0.56, 0.50], [0.42, 0.67]], 6, PI / 6); return
	s.lathe(Vector3.ZERO, [[0.62, 0.0], [0.62, 0.2], [0.58, 0.25], [0.56, 0.42], [0.58, 0.46], [0.56, 0.52], [0.50, 0.55], [0.53, 0.60], [0.50, 0.65], [0.42, 0.67]], 8, PI / 8)
func _column() -> void: s.kind = 1; var b := Shape.bundle(CORE.slice(0, 5) if far else CORE, 16 if far else 32); s.sweep(b, range(5).map(func(y): return [U * (0.6 + y * 4.0), R, F]))
func _column6() -> void: s.kind = 1; var b := Shape.bundle(CORE.slice(0, 5) if far else CORE, 8 if far else 24); s.sweep(b, range(2).map(func(y): return [U * (y * 6.0), R, F]))      # 6 m, for places with many
func _stump() -> void:                                         # one that has broken over the head of whoever hides behind it
	s.kind = 1; s.holes = [[Vector3(0.25, 3.9, 0.1), 0.75, 0.7]]; var b := Shape.bundle(CORE.slice(0, 5) if far else CORE, 16 if far else 32); s.sweep(b, range(7).map(func(y): return [U * (0.6 + y * 0.52), R, F])); s.holes = []; s.kind = 4; s.id = 0
	for i in 9: s.box(Vector3(rng.randf_range(-0.22, 0.22), rng.randf_range(2.95, 3.25), rng.randf_range(-0.22, 0.22)), Basis.from_euler(Vector3(rng.randf(), rng.randf() * 3.0, rng.randf())).scaled_local(Vector3.ONE * rng.randf_range(0.10, 0.2)), 0.03)
func _band() -> void: s.kind = 1; s.lathe(Vector3.ZERO, [[0.42, 0.0], [0.50, 0.03], [0.51, 0.06], [0.50, 0.09], [0.42, 0.12]], 14)
func _capital() -> void:                                       # y 0 = where the vault begins
	s.kind = 1; s.lathe(Vector3.ZERO, [[0.44, -0.72], [0.54, -0.69], [0.54, -0.64], [0.46, -0.61], [0.48, -0.48], [0.56, -0.32], [0.70, -0.2]], 8 if far else 14); s.lathe(Vector3.ZERO, [[0.72, -0.22], [0.80, -0.16], [0.80, -0.06], [0.74, 0.0], [0.36, 0.0]], 8, PI / 8)
	for j in (0 if far else 16):
		if rng.randf() < 0.14: continue
		var an := TAU * j / 16; var d := Vector3(cos(an), 0, sin(an)); var up := 0.0 if j % 2 else 0.13; s.kind = 4; s.box(d * (0.58 + up * 0.4) + U * (-0.42 + up), Basis(Vector3(-d.z, 0, d.x) * 0.065, (U + d * 0.5).normalized() * 0.11, d * 0.04), 0.03); s.box(d * (0.66 + up * 0.4) + U * (-0.34 + up), Basis(Vector3(-d.z, 0, d.x) * 0.05, (U * 0.4 + d).normalized() * 0.05, d.lerp(U, 0.7).normalized() * 0.04), 0.025)
func _boss() -> void: s.kind = 1; s.lathe(Vector3.ZERO, [[0.02, -0.40], [0.18, -0.38], [0.30, -0.26], [0.24, -0.16], [0.36, -0.06], [0.36, 0.1]], 10)
func _bracket() -> void:                                       # a shelf high on the wall for one who looks down
	s.kind = 1; s.lathe(F * 0.25, [[0.06, -1.0], [0.16, -0.92], [0.12, -0.8], [0.30, -0.5], [0.34, -0.44], [0.62, -0.14], [0.70, -0.10], [0.70, 0.0], [0.1, 0.0]], 8, PI / 8)

# ------------------------------------------------------------------ great windows; sill at y 0, middle at x 0. bars: what the moon does not pass (thin), read by build.gd
const W := 3.1
static var bars := {}                                           # name -> [[from, to, width], ...]
func bar(n: String, pts: Array, w: float, z := -0.5) -> void:
	var pr := Shape.faces([Vector2(-w * 1.9, 0.0), Vector2(-w * 1.1, w * 0.9), Vector2(w * 1.1, w * 0.9), Vector2(w * 1.9, 0.0), Vector2(w * 1.1, -w * 0.9), Vector2(-w * 1.1, -w * 0.9), Vector2(-w * 1.9, 0.0)]); var p := []
	for i in pts.size():
		var d: Vector2 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized(); p.append([Vector3(pts[i].x, pts[i].y, z), F, Vector3(-d.y, d.x, 0)])
		if i > 0: bars[n].append([pts[i - 1], pts[i], w])
	s.kind = 1; s.sweep(pr, p)
static func arc(c: Vector2, r: float, a: float, b: float, n: int) -> Array: return range(n + 1).map(func(i): return c + Vector2.from_angle(lerpf(a, b, float(i) / n)) * r)
static func head(c: float, y: float, half: float, rise: float) -> Array: return arch_path(half, rise, 6).map(func(q): return Vector2(c, y) + q[0])
func _frame(w: float, sp: float, rise: float, x := 0.0) -> void:
	s.kind = 1; var p := [[Vector3(x - w, 0, 0), -F, -R]]; for q: Array in arch_path(w, rise, 12): p.append([Vector3(x + q[0].x, sp + q[0].y, 0), -F, Vector3(q[1].x, q[1].y, 0)])
	p.append([Vector3(x + w, 0, 0), -F, R]); s.ao = 0.6
	s.sweep(Shape.faces([Vector2(0.95, -0.10), Vector2(0.56, -0.10), Vector2(0.52, -0.06), Vector2(0.44, -0.10), Vector2(0.38, -0.04), Vector2(0.28, 0.0), Vector2(0.24, 0.06), Vector2(0.16, 0.04), Vector2(0.10, 0.10), Vector2(0.10, 0.18), Vector2(0.0, 0.2), Vector2(-0.12, 0.26), Vector2(-0.12, 0.38), Vector2(0.0, 0.42)]), p); s.ao = 1.0
	s.sweep(Shape.faces([Vector2(-0.16, -0.22), Vector2(-0.16, -0.04), Vector2(-0.10, 0.04), Vector2(0.9, 0.22)]), [[Vector3(x - w - 0.2, 0, 0), -F, U], [Vector3(x + w + 0.2, 0, 0), -F, U]])
func _wallround(w: float, sp: float, rise: float) -> void:         # the stone between the arch and a square of +-(W + .42) x 9.9
	s.kind = 0; s.strip(Vector3.ZERO, R, span(-w, w, 24), func(x): return sp + arch(x, w, rise), func(_x): return 9.9, F, 1)
	for q: Array in [[-3.52, -w], [w, 3.52]]: face(q[0], q[1], 0.0, 9.9, 0.0, 3)
func _win0() -> void:                                          # a rose over two pairs of lancets: the nave of the proof
	bars.win0 = []; _wallround(W, 4.95, 4.3); _frame(W, 4.95, 4.3); var v := func(x: float, y: float) -> Vector2: return Vector2(x, y - 2.35)
	bar("win0", [v.call(-W / 2, 2.35), v.call(-W / 2, 6.6)], 0.075); bar("win0", [v.call(0, 2.35), v.call(0, 7.2)], 0.11); bar("win0", [v.call(W / 2, 2.35), v.call(W / 2 + 0.02, 3.7)], 0.075); bar("win0", [v.call(W / 2, 5.9), v.call(W / 2, 6.6)], 0.075)
	for c: float in [-1.5, -0.5, 0.5, 1.5]: var h: Array = head(c * W / 2, 4.05, W / 4, 1.05); bar("win0", h.slice(0, 5 if c == 1.5 else 99), 0.065)
	bar("win0", head(-W / 2, 4.75, W / 2, 2.35), 0.10); bar("win0", head(W / 2, 4.75, W / 2, 2.35).slice(0, 9), 0.10)
	bar("win0", arc(Vector2(-W / 2, 5.8), 0.52, 0, TAU, 14), 0.06); bar("win0", arc(Vector2(W / 2, 5.8), 0.52, 0.5, 3.9, 9), 0.06); bar("win0", arc(Vector2(0, 7.6), 0.98, -0.7, 4.6, 20), 0.095)
	for i in 5: var an := TAU * i / 6 + PI / 6; bar("win0", arc(Vector2(0, 7.6) + Vector2.from_angle(an) * 0.55, 0.34, an - 1.9, an + 1.9, 7), 0.05)
	_iron("win0", [1.15, 2.15, 3.15], W)
func _iron(n: String, ys: Array, w: float) -> void: for y: float in ys: bx(0, y, -0.5, w * 2.0, 0.064, 0.064, 2, 0.012); bars[n].append([Vector2(-w, y), Vector2(w, y), 0.022])
func _apse() -> void:                                          # instead of a window: a deep dark place for one who looks down
	bars.apse = []; _wallround(W, 4.95, 4.3); _frame(W, 4.95, 4.3); s.kind = 0; s.ao = 0.45; s.strip(F * -1.9, R, span(-W, W, 16), func(_x): return -0.1, func(x): return 4.95 + arch(x, W, 4.3), F, 2)
	s.kind = 0; s.ao = 0.55; s.flat(Vector3(-W, 0.1, -1.9), F * 1.9, U * 4.9, R); s.flat(Vector3(W, 0.1, -1.9), F * 1.9, U * 4.9, -R); s.flat(Vector3(-W, 0.05, -1.9), R * W * 2.0, F * 1.9, U)
	s.kind = 3; var p := arch_path(W, 4.3, 7); for i in p.size() - 1: var a: Vector2 = p[i][0]; var b: Vector2 = p[i + 1][0]; var n: Vector2 = -(p[i][1] + p[i + 1][1]).normalized(); s.flat(Vector3(a.x, 4.95 + a.y, -1.9), F * 1.9, Vector3(b.x - a.x, b.y - a.y, 0), Vector3(n.x, n.y, 0), 1, 1, Vector2(0, i * 0.9))
	s.ao = 0.8; s.kind = 1; s.lathe(Vector3(0, 0.0, -0.75), [[1.3, 0.0], [1.3, 0.22], [1.2, 0.28], [1.05, 0.3], [1.05, 0.62], [1.15, 0.68], [1.15, 0.78], [0.1, 0.78]], 8, PI / 8); s.ao = 1.0
func _win1() -> void:                                          # five tall lancets that climb to the middle
	bars.win1 = []; _wallround(W, 4.95, 4.3); _frame(W, 4.95, 4.3)
	for i in 4: var x := -W + W * 2.0 * (i + 1) / 5; bar("win1", [Vector2(x, 0), Vector2(x, 5.2 + (1.3 if i in [1, 2] else 0.0))], 0.10)
	for i in 5: var x := -W + W * 2.0 * (i + 0.5) / 5; bar("win1", head(x, [4.4, 5.6, 6.7, 5.6, 4.4][i], W / 5, 1.0), 0.08)
	_iron("win1", [1.0, 2.0, 3.0, 4.0], W); bar("win1", arc(Vector2(0, 8.35), 0.36, 0, TAU, 12), 0.05)
func _win2() -> void:                                          # a wheel of twelve spokes over a row of small arches
	bars.win2 = []; _wallround(W, 4.95, 4.3); _frame(W, 4.95, 4.3); var c := Vector2(0, 5.55); bar("win2", arc(c, 2.55, 0, TAU, 32), 0.12); bar("win2", arc(c, 0.62, 0, TAU, 14), 0.09)
	for i in 12:
		var d := Vector2.from_angle(TAU * i / 12); if i in [1, 7]: bar("win2", [c + d * 1.9, c + d * 2.55], 0.05); continue
		bar("win2", [c + d * 0.62, c + d * 1.75], 0.055); var m := Vector2.from_angle(TAU * (i + 0.5) / 12); bar("win2", arc(c + m * 1.95, 0.46, m.angle() - 1.7, m.angle() + 1.7, 6), 0.05)
	bar("win2", [Vector2(-W, 2.75), Vector2(W, 2.75)], 0.09)
	for i in 5: var x := -W + W * 2.0 * (i + 1) / 6; bar("win2", [Vector2(x, 0), Vector2(x, 1.9)], 0.07)
	for i in 6: bar("win2", head(-W + W * 2.0 * (i + 0.5) / 6, 1.75, W / 6, 0.75), 0.06)
	_iron("win2", [0.9], W)

# ------------------------------------------------------------------ out of doors: what stands in a churchyard (origin at its foot)
func plate(pts: Array, z0: float, z1: float) -> void:             # a slab with this outline (counter clockwise seen from the front, bulging outwards), from z0 to z1
	for q: Array in [[z1, F], [z0, -F]]:
		var o := s.v.size(); for p: Vector2 in pts: s.vert(Vector3(p.x, p.y, q[0]), q[1], R, 1.0, p + Vector2(3.0, 0.0), 0.6 + 0.4 * minf(p.y * 2.0, 1.0))
		for i in range(1, pts.size() - 1): s.tri(o, o + i, o + i + 1)
	for i in pts.size():
		var a: Vector2 = pts[i]; var b: Vector2 = pts[(i + 1) % pts.size()]; if a.y < 0.02 and b.y < 0.02: continue
		var d := (b - a).normalized(); s.flat(Vector3(a.x, a.y, z0), F * (z1 - z0), Vector3(b.x - a.x, b.y - a.y, 0), Vector3(d.y, -d.x, 0))
func _grave() -> void:                                          # round head, on a foot
	s.kind = 4; s.id = 0; var p := [Vector2(-0.36, 0), Vector2(0.36, 0), Vector2(0.36, 0.72)]; for i in range(1, 4 if far else 8): var a := PI * i / (4 if far else 8); p.append(Vector2(cos(a) * 0.36, 0.72 + sin(a) * 0.34))
	p.append(Vector2(-0.36, 0.72)); plate(p, -0.09, 0.09); if far: return
	bx(0, 0.06, 0, 0.92, 0.14, 0.36, 0, 0.03); bx(0, 0.80, 0.09, 0.09, 0.34, 0.04, 0, 0.01); bx(0, 0.86, 0.09, 0.26, 0.08, 0.04, 0, 0.01); for y: float in [0.3, 0.4, 0.5]: bx(0, y, 0.09, 0.46, 0.025, 0.02, 0, 0.0)
func _grave_b() -> void:                                        # pointed, with shoulders
	s.kind = 4; s.id = 0; plate([Vector2(-0.30, 0), Vector2(0.30, 0), Vector2(0.30, 0.74), Vector2(0.40, 0.80), Vector2(0.38, 0.92), Vector2(0.20, 1.10), Vector2(0, 1.28), Vector2(-0.20, 1.10), Vector2(-0.38, 0.92), Vector2(-0.40, 0.80), Vector2(-0.30, 0.74)], -0.08, 0.08); if far: return
	bx(0, 0.08, 0, 0.84, 0.18, 0.34, 0, 0.03); s.kind = 4; var q := arc(Vector2(0, 0.84), 0.16, 0, TAU, 8); for i in 8: var m: Vector2 = (q[i] + q[i + 1]) * 0.5; bx(m.x, m.y, 0.08, 0.07, 0.07, 0.04, 0, 0.0)
	for y: float in [0.34, 0.46]: bx(0, y, 0.08, 0.40, 0.025, 0.02, 0, 0.0)
func _grave_c() -> void:                                        # broken off, the rest lies before it
	s.kind = 4; s.id = 0; plate([Vector2(-0.38, 0), Vector2(0.38, 0), Vector2(0.38, 0.40), Vector2(0.16, 0.56), Vector2(-0.10, 0.50), Vector2(-0.38, 0.78)], -0.09, 0.09); if far: return
	bx(0, 0.06, 0, 0.94, 0.14, 0.36, 0, 0.03); s.box(Vector3(0.12, 0.06, 0.5), Basis(Vector3(0.34, 0.0, 0.08), Vector3(0.0, 0.05, 0.02), Vector3(-0.06, -0.02, 0.24)), 0.02)
func _cross() -> void:                                          # a tall stone cross with a ring, on three steps
	s.kind = 4; s.id = 0; bx(0, 0.10, 0, 0.62, 0.20, 0.62, 0, 0.03); bx(0, 0.28, 0, 0.44, 0.18, 0.44, 0, 0.03); bx(0, 1.05, 0, 0.17, 1.40, 0.14, 0, 0.03); bx(0, 1.42, 0, 0.74, 0.16, 0.13, 0, 0.03); if far: return
	for i in 8: var a := TAU * i / 8 + PI / 8; bx(cos(a) * 0.25, 1.42 + sin(a) * 0.25, 0, 0.10, 0.10, 0.09, 0, 0.0)
func _fence() -> void:                                          # 1.5 m of iron
	s.kind = 4; s.id = 3; var n := 5 if far else 9; for y: float in [0.28, 1.08]: bx(0, y, 0, 1.5, 0.045, 0.03, 3, 0.0)
	for i in n:
		var x := -0.72 + 1.44 * i / (n - 1); var h := 1.42 if i % 4 == 0 else 1.26; rod(Vector3(x, 0, 0), Vector3(x, h, 0), 0.020 if far else 0.014); if far: continue
		s.lathe(Vector3(x, h - 0.05, 0), [[0.012, 0.0], [0.036, 0.06], [0.0, 0.20]], 4)
	for x: float in ([] if far else [-0.75, 0.75]): bx(x, 0.72, 0, 0.055, 1.46, 0.055, 2, 0.012)
func limb(pts: Array, w: Array, sides: int) -> void:              # a branch: places and how thick there
	var p := []; var u := 0.0
	for i in pts.size():
		var t: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized(); var x := t.cross(F if absf(t.z) < 0.8 else R).normalized(); p.append([pts[i], x * w[i], t.cross(x) * w[i]]); u += 1.0
	s.sweep(Shape.bundle([[Vector2.ZERO, 1.0]], sides), p)
func grow(at: Vector3, d: Vector3, l: float, w: float, deep: int) -> void:
	var n := (3 if far else 4) if deep < 2 else 2; var p := [at]; var k := [w]; var q := at; var v := d
	for i in n: v = (v + Vector3(rng.randf_range(-0.42, 0.42), rng.randf_range(-0.22, 0.30), rng.randf_range(-0.42, 0.42))).normalized(); q += v * l / n; p.append(q); k.append(w * lerpf(1.0, 0.45, float(i + 1) / n))
	limb(p, k, (4 if far else 7) if deep == 0 else 3 if far or deep > 1 else 5)
	if deep >= 3 or far and deep >= 2: return
	for i in ([5, 3, 2][deep]):
		var a := rng.randf() * TAU; var m: Vector3 = p[clampi(n - i / 2, 1, n)]; var side := Vector3(cos(a), 0, sin(a)); grow(m, (v * 0.55 + side * rng.randf_range(0.7, 1.1) + U * rng.randf_range(-0.05, 0.5)).normalized(), l * rng.randf_range(0.5, 0.78), w * 0.42, deep + 1)
func _tree() -> void:                                           # dead for a long time
	s.kind = 4; s.id = 9; rng.seed = 41; grow(U * 0.2, U, 3.0, 0.30, 0); s.ao = 0.6
	for i in 5: var a := TAU * i / 5 + 0.3; var d := Vector3(cos(a), 0, sin(a)); limb([U * 0.75 + d * 0.12, d * 0.36 + U * 0.22, d * 0.80 - U * 0.06], [0.17, 0.12, 0.05], 3 if far else 5)
	s.ao = 1.0
func _fount() -> void:                                          # eight sided, water in it
	s.kind = 1; s.id = 0; s.lathe(Vector3.ZERO, [[1.45, 0.0], [1.45, 0.14], [1.28, 0.2], [1.25, 0.7], [1.40, 0.82], [1.40, 0.98], [1.18, 0.98], [1.12, 0.78]], 8, PI / 8); s.kind = 4; s.id = 1; s.lathe(Vector3.ZERO, [[1.16, 0.80], [0.0, 0.80]], 8, PI / 8); s.kind = 1; s.id = 0
	s.lathe(Vector3.ZERO, [[0.30, 0.7], [0.18, 1.0], [0.15, 1.7], [0.30, 1.9], [0.62, 2.02], [0.62, 2.12], [0.12, 2.1], [0.10, 2.5], [0.20, 2.62], [0.0, 2.85]], 6 if far else 8)
func _tuft() -> void:                                           # dead grass
	s.kind = 4; s.id = 10
	for i in (4 if far else 11):
		var a := rng.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var o := d * rng.randf_range(0.0, 0.16); var e := Vector3(-d.z, 0, d.x) * (0.035 if far else 0.016); var h := rng.randf_range(0.16, 0.42); var tip := o + d * h * rng.randf_range(0.2, 0.7) + U * h; var j := s.v.size()
		for q: Array in [[o - e, 0.4], [o + e, 0.4], [tip, 1.0]]: s.vert(q[0], (d + U * 0.8).normalized(), e.normalized(), 1.0, Vector2(q[0].x, q[0].y), q[1])
		s.ix.append_array([j, j + 1, j + 2, j, j + 2, j + 1])
func _plinth() -> void: s.kind = 0; s.lathe(Vector3.ZERO, [[0.86, 0.0], [0.86, 0.2], [0.70, 0.28], [0.68, 0.95], [0.82, 1.05], [0.82, 1.18], [0.0, 1.18]], 4, PI / 4)
func _finial() -> void: s.kind = 1; var g := PI / 4; s.lathe(Vector3.ZERO, [[0.68, 0.0], [0.68, 0.10], [0.55, 0.16], [0.08, 1.05]], 4, g); s.lathe(U * 1.0, [[0.05, 0.0], [0.15, 0.10], [0.12, 0.24], [0.0, 0.32]], 5)
func _cope() -> void:                                           # the top of a wall in the open: 3 m, sloping to both sides
	s.kind = 1; s.id = 0; for q: Array in [[Vector3(-1.5, 0.0, 0.10), U * 0.14, F], [Vector3(-1.5, 0.14, 0.10), Vector3(0, 0.16, -0.40), Vector3(0, 0.93, 0.37)], [Vector3(-1.5, 0.0, 0.0), F * 0.10, -U]]: s.flat(q[0], R * 3.0, q[1], q[2])
