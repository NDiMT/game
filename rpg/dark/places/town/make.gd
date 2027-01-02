extends RefCounted
## Everything one sees of Low Vesper, as meshes for dark/world.gdshader. Runs only in bake.gd: make(room) -> {meshes: {name: [body arrays, small things arrays]}, more: {...}} -> town.bin; town.gd sets it up.
## Places are written in tiles of the map of places/town.gd (tx to the right, ty down, fractions allowed), sizes in metres. A face of a wall is a frame: x to the right for who stands before it, y up, z out to him;
## 0 is the face one bumps into. Kinds of the shader: 0 blocks 2 flags 4 plain by surface, with warm light: 11 blocks 12 moulding 13 flags 15 plain, 6 lime plaster 7 tiles 8 cobbles 9 panes 10 water.
## Light: a lit window and a lantern of the second row are not lamps; what they give is worked out here for each corner (_warm) and stands in CUSTOM0.w. The real ones stand in `lamps`.
const Room := preload("res://world/room.gd")
const Shape := preload("res://dark/nave/shape.gd")
const Build := preload("res://dark/rooms/build.gd")
const T := 1.5
const FACE := 0.3
const OUT := {"s": Vector3(0, 0, 1), "n": Vector3(0, 0, -1), "e": Vector3(1, 0, 0), "w": Vector3(-1, 0, 0)}
const WOOD := 9; const DARK := 12; const IRON := 2; const GOLD := 4; const MOSS := 10; const CLOTH := 6; const STONE := 0
var r: Dictionary
class Stone extends Shape:                                       # as dark/nave/shape.gd, but CUSTOM0.w is a light and not a hole
	var lit := 0.0
	func gone(_p: Vector3) -> float: return lit
var s: Stone                                                    # walls, roofs, beams
var d: Stone                                                    # what is too small to be seen from afar
var g_: Stone                                                    # every pane of the town in one: what shines is never made coarser
var rng := RandomNumberGenerator.new()
var parts := {}                                                 # name -> [Shape, Shape]
var glow: Array = []                                            # [place, way out or ZERO, strength, reach]: worked into the corners
var lamps: Array = []                                           # {p c s r sh f, flame}: real ones
var flames: Array = []                                          # as in dark/rooms/view.gd
var smoke: Array = []                                           # mouths of chimneys
var moon: Array = []                                            # boxes that keep the light of the sky out: [middle, size]
var things: Array = []                                          # [mesh of dark/things, place, yaw, scale]
var warm_panes := 0

static func P(tx: float, ty: float, y := 0.0) -> Vector3: return Vector3((Room.MARGIN + tx) * T, y, (Room.MARGIN + ty) * T)
func ground(tx: float, ty: float) -> float: var p := P(tx, ty); return Room.height(r, p.x, p.z)
## the face of the rock that ends at the line through tx, ty; its left end as one stands before it
static func F(tx: float, ty: float, dir: String, y := 0.0, out := FACE) -> Transform3D:
	var n: Vector3 = OUT[dir]; return Transform3D(Basis(Vector3.UP.cross(n), Vector3.UP, n), P(tx, ty, y) + n * out)
static func at(f: Transform3D, x: float, y: float, z: float, turn := 0.0) -> Transform3D: return Transform3D(f.basis * Basis(Vector3.UP, turn), f * Vector3(x, y, z))

# ------------------------------------------------------------------ strokes
func part(n: String) -> void:
	if not parts.has(n): parts[n] = [Stone.new(), Stone.new()]
	if g_ == null: g_ = Stone.new(); parts.panes = [g_, Stone.new()]
	s = parts[n][0]; d = parts[n][1]
func use(q: Shape, kind: int, id := 0, ao := 1.0) -> void: q.kind = kind; q.id = id; q.ao = ao
## a rectangle in the plane z of a frame, cut into pieces of about `cut` metres
func rect(q: Shape, f: Transform3D, x0: float, y0: float, x1: float, y1: float, z := 0.0, cut := 9.0, up := false, uv := Vector2.INF) -> void:
	var e := f.basis.x * (x1 - x0); var g := f.basis.y * (y1 - y0); var o := f * Vector3(x0, y0, z); var a := uv if uv != Vector2.INF else Vector2(x0 + f.origin.x + f.origin.z, y0 + f.origin.y)
	if up: q.flat(o, g, e, f.basis.z, maxi(1, ceili((y1 - y0) / cut)), maxi(1, ceili((x1 - x0) / cut)), Vector2(a.y, a.x))      # the grain runs along x
	else: q.flat(o, e, g, f.basis.z, maxi(1, ceili((x1 - x0) / cut)), maxi(1, ceili((y1 - y0) / cut)), a)
## a box in a frame. sides: which faces, f front l left r right t top b bottom k back. The grain lies along its longest side
func box(q: Shape, f: Transform3D, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, sides := "flrtb", cut := 9.0) -> void:
	var w := x1 - x0; var h := y1 - y0; var t := z1 - z0; var o := f.origin; var b := f.basis; var u := Vector2(o.x * 1.3 + x0 * 3.7, o.y + y0 * 2.1 + o.z)
	var put := func(p: Vector3, e: Vector3, g: Vector3, n: Vector3, le: float, lg: float) -> void:
		var a: Vector3 = f * p; e = b * e; g = b * g
		if q.kind in [4, 15] and le > lg: q.flat(a, g, e, b * n, maxi(1, ceili(lg / cut)), maxi(1, ceili(le / cut)), u)
		else: q.flat(a, e, g, b * n, maxi(1, ceili(le / cut)), maxi(1, ceili(lg / cut)), u)
	if "f" in sides: put.call(Vector3(x0, y0, z1), Vector3(w, 0, 0), Vector3(0, h, 0), Vector3(0, 0, 1), w, h)
	if "k" in sides: put.call(Vector3(x0, y0, z0), Vector3(w, 0, 0), Vector3(0, h, 0), Vector3(0, 0, -1), w, h)
	if "l" in sides: put.call(Vector3(x0, y0, z0), Vector3(0, 0, t), Vector3(0, h, 0), Vector3(-1, 0, 0), t, h)
	if "r" in sides: put.call(Vector3(x1, y0, z0), Vector3(0, 0, t), Vector3(0, h, 0), Vector3(1, 0, 0), t, h)
	if "t" in sides: put.call(Vector3(x0, y1, z0), Vector3(w, 0, 0), Vector3(0, 0, t), Vector3(0, 1, 0), w, t)
	if "b" in sides: put.call(Vector3(x0, y0, z0), Vector3(w, 0, 0), Vector3(0, 0, t), Vector3(0, -1, 0), w, t)
## a beam from a to b (places in the frame, in its plane), wide and out of the wall
func beam(q: Shape, f: Transform3D, a: Vector2, b: Vector2, wide: float, out: float, z := 0.0, sides := "flr") -> void:
	var y := b - a; var l := y.length(); y /= l; var x := Vector2(y.y, -y.x); var g := Transform3D(f.basis * Basis(Vector3(x.x, x.y, 0), Vector3(y.x, y.y, 0), Vector3(0, 0, 1)), f * Vector3(a.x, a.y, z)); box(q, g, -wide * 0.5, 0, 0, wide * 0.5, l, out, sides)
func tri(q: Shape, f: Transform3D, a: Vector2, b: Vector2, c: Vector2, z := 0.0) -> void:
	var tt := f.basis.x; var nn := f.basis.z; var side := signf(nn.cross(tt).dot(f.basis.y)); var i := []; for p: Vector2 in [a, b, c, (a + b) * 0.5, (b + c) * 0.5, (c + a) * 0.5]: i.append(q.vert(f * Vector3(p.x, p.y, z), nn, tt, side, Vector2(p.x + f.origin.x + f.origin.z, p.y + f.origin.y)))
	for t: Array in [[0, 3, 5], [3, 1, 4], [5, 4, 2], [3, 4, 5]]: q.tri(i[t[0]], i[t[1]], i[t[2]])

# ------------------------------------------------------------------ parts of a house
## a window: middle of its foot x, y; size; how: lit 0..1, shut (shutters), box (flowers), cross
func window(f: Transform3D, x: float, y: float, w: float, h: float, lit: float, o := {}) -> void:
	var z: float = o.get("z", 0.0); var a := x - w * 0.5; var b := x + w * 0.5; var seed_ := rng.randf()
	use(g_, 9, int(o.get("lead", rng.randi() % 2)), seed_); g_.lit = lit; rect(g_, f, a, y, b, y + h, z + 0.02, 9.0, false, Vector2(-w * 0.5, 0.0))
	if lit > 0.02: glow.append([f * Vector3(x, y + h * 0.45, z + 0.30), f.basis.z, lit * w * h * 1.25, 4.2]); warm_panes += 1
	use(s, 4, DARK); var t := 0.09
	box(s, f, a - t, y - t, z, a, y + h + t, z + 0.09, "flr"); box(s, f, b, y - t, z, b + t, y + h + t, z + 0.09, "flr"); box(s, f, a - t, y + h, z, b + t, y + h + t, z + 0.11, "ftb"); use(s, 15, WOOD); box(s, f, a - t - 0.05, y - t, z, b + t + 0.05, y, z + 0.17, "flrtb")
	use(d, 4, DARK); box(d, f, x - 0.028, y, z + 0.02, x + 0.028, y + h, z + 0.07, "flr"); if h > 0.9: box(d, f, a, y + h * 0.62 - 0.025, z + 0.02, b, y + h * 0.62 + 0.025, z + 0.065, "ftb")
	if o.get("shut", 0) > 0:
		use(s, 6, o.shut); var sw := w * 0.5
		for q: Array in [[a - t - sw - 0.02, 0.05], [b + t + 0.02, 0.03]]:
			box(s, f, q[0], y - 0.03, z + 0.01, q[0] + sw, y + h + 0.03, z + 0.05 + q[1] * 0.4, "flrtb"); use(d, 6, o.shut, 0.7); for k: float in [0.14, 0.80]: box(d, f, q[0] + 0.03, y + h * k, z + 0.05, q[0] + sw - 0.03, y + h * k + 0.08, z + 0.09, "ftb"); use(s, 6, o.shut)
	if o.get("box", false): use(d, 4, WOOD); box(d, f, a - 0.02, y - t - 0.20, z + 0.02, b + 0.02, y - t + 0.02, z + 0.26, "flrb"); use(d, 4, MOSS); for k in 7: var q := a + (k + 0.5) / 7.0 * w; var g := 0.06 + rng.randf() * 0.10; box(d, at(f, q, y - t - 0.02, z + 0.15, rng.randf()), -g * 0.8, 0, -g * 0.8, g * 0.8, g * 1.5, g * 0.8, "flrt")
## the wall of one storey: plaster between timbers. bays: a letter each: w a window, W one lit, x cross braces, / \ a brace, - a rail, . nothing, s an unlit one with shut shutters
func storey(f: Transform3D, w: float, y: float, h: float, bays: String, o := {}) -> void:
	var z: float = o.get("z", 0.0); var n := bays.length(); var bw := w / maxi(n, 1); var wash: int = o.get("wash", 0); var tim: int = o.get("timber", WOOD)
	use(s, 6, wash); rect(s, f, 0, y, w, y + h, z, 0.8)
	if o.get("frame", true):
		use(s, 15, tim); box(s, f, 0, y, z, w, y + 0.20, z + 0.07, "ftb", 1.2); box(s, f, 0, y + h - 0.17, z, w, y + h, z + 0.07, "ftb", 1.2)
		for i in n + 1: var x := clampf(i * bw, 0.09, w - 0.09); box(s, f, x - 0.09, y + 0.2, z, x + 0.09, y + h - 0.17, z + 0.06, "flr", 1.2)
	var foot: float = o.get("sill", h * 0.36)
	for i in n:
		var c := bays[i]; var a := i * bw + 0.09; var b := (i + 1) * bw - 0.09; var lo := Vector2(0, y + 0.2); var up := y + h - 0.17
		if c in "wWs":
			var ww := minf(b - a - 0.24, float(o.get("wide", 0.95))); var x := (a + b) * 0.5; var hh := minf(up - y - foot - 0.12, float(o.get("tall", 1.15))); var sh := int(o.get("shut", 0)) if bw - ww > 0.75 and rng.randf() < 0.75 else 0
			window(f, x, y + foot, ww, hh, rng.randf_range(0.62, 1.0) if c == "W" else 0.0, {"z": z, "shut": sh, "box": rng.randf() < 0.35 and y > 1.0})
			if o.get("frame", true): use(s, 15, tim); box(s, f, a, y + foot - 0.24, z, b, y + foot - 0.10, z + 0.055, "ftb")
			if c == "W" and o.get("frame", true) and foot > 0.8: beam(s, f, Vector2(a, y + 0.2), Vector2(x, y + foot - 0.2), 0.12, 0.045, z); beam(s, f, Vector2(b, y + 0.2), Vector2(x, y + foot - 0.2), 0.12, 0.045, z)
		elif o.get("frame", true):
			use(s, 15, tim)
			if c in "x/": beam(s, f, Vector2(a, lo.y), Vector2(b, up), 0.14, 0.05, z)
			if c in "x\\": beam(s, f, Vector2(b, lo.y), Vector2(a, up), 0.14, 0.045, z)
			if c == "-": box(s, f, a, y + h * 0.5 - 0.07, z, b, y + h * 0.5 + 0.07, z + 0.05, "ftb")
## a ground floor of stone, door in it perhaps
func base(f: Transform3D, w: float, h: float, o := {}) -> void:
	use(s, 11); s.ao = 0.9; rect(s, f, 0, 0, w, h, 0.0, 0.9); use(s, 12); box(s, f, -0.01, 0, 0, w + 0.01, 0.42, 0.07, "ft", 1.0)
	for q: Array in o.get("win", []): window(f, q[0], 1.05, q[2] if q.size() > 2 else 0.95, 1.15, q[1], {"lead": 1, "shut": o.get("shut", 0)})
	if o.has("door"): door(f, o.door, o)
func door(f: Transform3D, x: float, o := {}) -> void:
	var w := 0.52; var h := 2.02; use(s, 11, 0, 1.0)
	for q: float in [-1.0, 1.0]: box(s, f, x + (w if q > 0 else -w - 0.24), 0, 0, x + (w + 0.24 if q > 0 else -w), h, 0.13, "flr")
	box(s, f, x - w - 0.30, h, 0, x + w + 0.30, h + 0.30, 0.17, "flrtb"); use(s, 12); box(s, f, x - w - 0.25, 0, 0, x + w + 0.25, 0.13, 0.42, "flrt")
	use(s, 15, WOOD, 0.75); for i in 5: var a := x - w + i * w * 0.4; box(s, f, a, 0.12, 0.0, a + w * 0.4 - 0.012, h, 0.045 + 0.012 * (i % 2), "flr", 1.0)
	use(d, 4, IRON); for y: float in [0.45, 1.62]: box(d, f, x - w, y, 0.04, x + w * 0.75, y + 0.055, 0.085, "ftb")
	box(d, f, x + w * 0.62, 1.0, 0.05, x + w * 0.80, 1.12, 0.12, "flrtb")
	if o.get("fan", 0.0) > 0.0: window(f, x, h + 0.36, 0.8, 0.30, o.fan, {"lead": 1})
	if o.has("coat"): use(d, 6, 2); box(d, f, x + 0.86, 1.02, 0.03, x + 1.12, 1.50, 0.13, "flrb"); box(d, f, x + 0.80, 1.18, 0.05, x + 0.87, 1.46, 0.12, "flb"); box(d, f, x + 1.11, 1.18, 0.05, x + 1.18, 1.46, 0.12, "frb"); use(d, 4, IRON); box(d, f, x + 0.96, 1.50, 0, x + 1.02, 1.56, 0.14, "flrt")
## one plane of a roof: from the eave corner o along e, up the slope g; it sags a little in the middle, as old ones do
func slope(o: Vector3, e: Vector3, g: Vector3, id: int, sag := 0.10) -> void:
	var n := e.cross(g).normalized(); if n.y < 0: n = -n
	use(s, 7, id); var tt := e.normalized(); var side := signf(n.cross(tt).dot(g)); var nu := maxi(2, ceili(e.length() / 1.6)); var nv := 3; var b := s.v.size(); var off := rng.randi() % 40
	for j in nv + 1: for i in nu + 1:
		var x := float(i) / nu; var y := float(j) / nv; s.vert(o + e * x + g * y - Vector3.UP * sag * sin(x * PI) * (0.35 + 0.65 * y), n, tt, side, Vector2(e.length() * x + off, g.length() * y), 1.0 if j else 0.85)
	for j in nv: for i in nu: var a := b + j * (nu + 1) + i; s.tri(a, a + 1, a + nu + 2); s.tri(a, a + nu + 2, a + nu + 1)
	use(s, 15, DARK, 0.6)                                          # its edge, and what one sees of it from below
	s.flat(o, e, -n * 0.10, -g.normalized(), maxi(1, nu / 2), 1); s.flat(o - n * 0.10, e, g * 0.35, -n, maxi(1, nu / 2), 1)
	for q: Vector3 in [o, o + e]: var out := tt if q != o else -tt; s.flat(q, g, -n * 0.16, out, 2, 1)
func chimney(p: Vector3, h: float, w := 0.62, smokes := true) -> void:
	var f := Transform3D(Basis(), p); use(s, 11); box(s, f, -w * 0.5, 0, -w * 0.4, w * 0.5, h, w * 0.4, "flrk", 1.0); use(s, 12); box(s, f, -w * 0.5 - 0.08, h - 0.05, -w * 0.4 - 0.08, w * 0.5 + 0.08, h + 0.10, w * 0.4 + 0.08, "flrktb")
	use(s, 7, 1); for q: float in ([-0.16, 0.16] if w > 0.7 else [0.0]): s.lathe(p + Vector3(q, h + 0.1, 0), [[0.12, 0.0], [0.10, 0.32], [0.13, 0.36], [0.09, 0.40]], 7)
	if smokes: smoke.append(p + Vector3(0, h + 0.55, 0))
## a whole house. f: left foot of its front. o: up [height of ground floor, next, ..], jut [0, out of the wall, ..], front [bays by storey from the first], left right back the same for its sides,
## gable (to the street), pitch, wash, tile, base "stone" or "wood", door, win, shut, stack [x, z] of the chimney
func house(f: Transform3D, w: float, depth: float, o: Dictionary) -> float:
	var up: Array = o.up; var jut: Array = o.get("jut", []); var y: float = up[0]; var z := 0.0; var wash: int = o.get("wash", 0); var how := {"wash": wash, "shut": o.get("shut", 0), "timber": o.get("timber", WOOD), "frame": o.get("frame", true)}
	if not o.get("open", false): base(f, w, y, o)
	var sl: float = o.get("left_in", 0.0); var sr: float = o.get("right_in", 0.0)
	_side(f, w, depth, 0.0, y, 0.0, "stone", o, 0, how)
	for i in range(1, up.size()):
		var j: float = jut[i] if i < jut.size() else 0.0; var h: float = up[i]
		if j > 0.0:
			use(s, 15, DARK, 0.35); s.flat(f * Vector3(0, y, z), f.basis.x * w, f.basis.z * j, -f.basis.y, 3, 1)
			use(s, 15, WOOD, 0.8); var n := roundi(w / 0.55); for k in n + 1: var x := lerpf(0.10, w - 0.10, float(k) / n); box(d, f, x - 0.07, y - 0.15, z - 0.02, x + 0.07, y + 0.01, z + j + 0.05, "flrb") if k % 3 else box(s, f, x - 0.08, y - 0.16, z - 0.02, x + 0.08, y + 0.01, z + j + 0.06, "flrb")
			use(d, 15, WOOD, 0.8); for k: float in [0.12, w * 0.5, w - 0.12]: _knee(f, k, y - 0.14, z, j)
		z += j; var g := at(f, 0, 0, z); storey(g, w, y, h, o.front[i - 1], how); _side(f, w, depth, y, h, z, "", o, i, how); y += h
	return _roof(f, w, depth, y, z, o)
func _knee(f: Transform3D, x: float, y: float, z: float, j: float) -> void:      # a bracket under what juts out
	use(s, 15, WOOD, 0.8); var g := Transform3D(f.basis * Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), f * Vector3(x + 0.05, y, z)); beam(s, g, Vector2(0.02, -0.62), Vector2(j, -0.02), 0.11, 0.10, 0.0, "flrk")
func _side(f: Transform3D, w: float, depth: float, y: float, h: float, z: float, mat: String, o: Dictionary, i: int, how: Dictionary) -> void:
	for q: Array in [["left", Transform3D(Basis(-f.basis.z, f.basis.y, -f.basis.x), f * Vector3(0, 0, -depth)), depth + z], ["right", Transform3D(Basis(f.basis.z, f.basis.y, f.basis.x), f * Vector3(w, 0, z)), depth + z], ["back", Transform3D(Basis(-f.basis.x, f.basis.y, -f.basis.z), f * Vector3(w, 0, -depth)), w]]:
		var g: Transform3D = q[1]; if q[0] == "left": g.basis = Basis(f.basis.z, f.basis.y, -f.basis.x)
		if q[0] == "right": g.basis = Basis(-f.basis.z, f.basis.y, f.basis.x)
		if o.get("no", "").contains(q[0]): continue
		var bays: Variant = o.get(q[0]); if bays is Array and i > 0 and bays.size() >= i: storey(g, q[2], y, h, bays[i - 1], how)
		elif bays is Array and i == 0: base(g, q[2], h, {"win": o.get(q[0] + "_win", [])})
		else: use(s, 11 if mat == "stone" else 6, how.wash if mat == "" else 0, 0.9); rect(s, g, 0, y, q[2], y + h, 0.0, 1.6)
func _roof(f: Transform3D, w: float, depth: float, y: float, z: float, o: Dictionary) -> float:
	var ov := 0.38; var id: int = o.get("tile", 0); var pitch: float = o.get("pitch", 1.15); var wash: int = o.get("wash", 0); var X := f.basis.x; var Y := Vector3.UP; var Z := f.basis.z; var top := 0.0
	if o.get("gable", true):
		var half := w * 0.5; top = half * pitch; var low := ov * pitch
		for k: float in [-1.0, 1.0]: slope(f * Vector3(half + k * (half + ov), y - low, -depth - 0.2), Z * (depth + z + 0.2 + 0.42), -X * k * (half + ov) + Y * (top + low), id)
		for g: Transform3D in [at(f, 0, 0, z), Transform3D(Basis(-X, Y, -Z), f * Vector3(w, 0, -depth))]:
			use(s, 6, wash); tri(s, g, Vector2(0, y), Vector2(w, y), Vector2(half, y + top))
			if g.origin.distance_to(f.origin) > depth * 0.8 and depth > 1.0 and not o.has("back"): continue
			use(s, 15, o.get("timber", WOOD)); beam(s, g, Vector2(half, y), Vector2(half, y + top - 0.2), 0.16, 0.06); var c := 0.45; beam(s, g, Vector2(half * c, y + top * c), Vector2(w - half * c, y + top * c), 0.15, 0.055)
			for k: float in [-1.0, 1.0]: beam(s, g, Vector2(half + k * half * 0.62, y), Vector2(half + k * half * 0.20, y + top * 0.42), 0.12, 0.045); beam(s, g, Vector2(half + k * (half + 0.36), y - 0.36 * pitch), Vector2(half, y + top + 0.05), 0.20, 0.07, 0.36, "flrk")
			if w > 4.0 and top > 2.0: window(g, half, y + top * 0.10 + 0.25, 0.72, minf(0.95, top * 0.34), o.get("attic", 0.0), {"lead": 0, "z": 0.05})
	else:
		var half := (depth + z) * 0.5; top = half * pitch; var low := ov * pitch
		for k: float in [-1.0, 1.0]: slope(f * Vector3(-0.22, y - low, z - half + k * (half + ov)), X * (w + 0.44), -Z * k * (half + ov) + Y * (top + low), id)
		for g: Array in [[Transform3D(Basis(Z, Y, -X), f * Vector3(0, 0, -depth)), "left"], [Transform3D(Basis(-Z, Y, X), f * Vector3(w, 0, z)), "right"]]: use(s, 6, wash); tri(s, g[0], Vector2(0, y), Vector2(half * 2.0, y), Vector2(half, y + top)); if o.has(g[1]): use(s, 15, WOOD); beam(s, g[0], Vector2(half, y), Vector2(half, y + top - 0.2), 0.16, 0.06); for k: float in [-1.0, 1.0]: beam(s, g[0], Vector2(half + k * (half + 0.36), y - 0.36 * pitch), Vector2(half, y + top + 0.05), 0.20, 0.07, 0.16, "flrk")
		for x: float in o.get("dormer", []): _dormer(at(f, x, y, z), pitch, o)
	use(s, 12, 0, 0.9)                                              # ridge
	if o.get("gable", true): s.box(f * Vector3(w * 0.5, y + top + 0.02, (z - depth) * 0.5 + 0.1) - Vector3.UP * 0.07, Basis(X * 0.10, Y * 0.07, Z * ((depth + z) * 0.5)), 0.0)
	else: s.box(f * Vector3(w * 0.5, y + top + 0.02, (z - depth) * 0.5) - Vector3.UP * 0.07, Basis(X * (w * 0.5), Y * 0.07, Z * 0.10), 0.0)
	for q: Array in o.get("stack", []): chimney(f * Vector3(q[0], y + top * 0.35, -q[1]), top * 0.65 + 0.9, 0.72, q.size() < 3)
	moon.append([f * Vector3(w * 0.5, y * 0.5, (z - depth) * 0.5), (f.basis * Vector3(w, y, depth + z)).abs()])
	for k in 3: var c := (k + 0.5) / 3.0; var a := 1.0 - c; moon.append([f * Vector3(w * 0.5, y + top * c, (z - depth) * 0.5), (f.basis * (Vector3(w * a, top / 3.0, depth + z) if o.get("gable", true) else Vector3(w, top / 3.0, (depth + z) * a))).abs()])
	return y + top
func _dormer(f: Transform3D, pitch: float, o: Dictionary) -> void:      # a small gable that looks out of the slope
	var w := 1.25; var h := 1.15; var y := 0.35; var g := at(f, -w * 0.5, y, -0.25); use(s, 6, o.get("wash", 0)); rect(s, g, 0, 0, w, h); tri(s, g, Vector2(0, h), Vector2(w, h), Vector2(w * 0.5, h + 0.7))
	window(g, w * 0.5, 0.22, 0.72, 0.80, o.get("attic", 0.0), {"lead": 1}); var back := (y + h + 0.7) / pitch
	for k: float in [-1.0, 1.0]: use(s, 6, o.get("wash", 0), 0.7); s.flat(f * Vector3(k * w * 0.5, y, -0.25), -f.basis.z * h / pitch, Vector3.UP * h, f.basis.x * k); slope(f * Vector3(k * (w * 0.5 + 0.18), y + h - 0.2, -0.05), -f.basis.z * back, -f.basis.x * k * (w * 0.5 + 0.18) + Vector3.UP * 0.9, o.get("tile", 0), 0.0)

# ------------------------------------------------------------------ lanterns, signs
const FIRE := Color(1.0, 0.50, 0.185)
func real(p: Vector3, strength: float, reach: float, shadow := false, c := FIRE, flick := 0.5) -> void: lamps.append({"p": p, "c": c, "s": strength, "r": reach, "sh": shadow, "f": flick})
## a lantern on an iron arm; p in the frame is where it hangs
func lantern(f: Transform3D, x: float, y: float, out: float, how := "real", strength := 7.5, reach := 9.0, shadow := false) -> void:
	use(s, 4, IRON); box(s, f, x - 0.025, y + 0.36, 0.0, x + 0.025, y + 0.41, out + 0.05, "lrtb"); var g := Transform3D(f.basis * Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), f * Vector3(x + 0.02, y, 0)); beam(d, g, Vector2(0.0, 0.05), Vector2(out * 0.7, 0.37), 0.035, 0.04, 0.0, "flrk"); box(d, f, x - 0.012, y + 0.26, out - 0.012, x + 0.012, y + 0.38, out + 0.012, "flr")
	glass(f * Vector3(x, y, out), f.basis, how, strength, reach, shadow)
func glass(p: Vector3, b: Basis, how := "real", strength := 7.5, reach := 9.0, shadow := false) -> void:
	var g := Transform3D(b, p); use(g_, 9, 1, rng.randf()); g_.lit = 1.0
	for k in 4: var h := at(g, 0, 0, 0, k * PI / 2); rect(g_, h, -0.095, -0.13, 0.095, 0.15, 0.095, 9.0, false, Vector2(-0.095, 0.16))
	use(s, 4, IRON); s.lathe(p + Vector3.UP * 0.15, [[0.17, 0.0], [0.17, 0.025], [0.06, 0.12], [0.02, 0.17]], 4, PI / 4); s.lathe(p - Vector3.UP * 0.17, [[0.10, 0.0], [0.15, 0.04]], 4, PI / 4)
	for k in 4: var h := at(g, 0, 0, 0, k * PI / 2); box(d, h, 0.082, -0.14, 0.082, 0.112, 0.16, 0.112, "flrk")
	if how == "real": real(p, strength, reach, shadow)
	else: glow.append([p, Vector3.ZERO, strength * 0.42, reach])
var _fonts := {}
func words(q: Shape, f: Transform3D, text: String, x: float, y: float, z: float, tall: float, id := GOLD, font := "head") -> void:      # letters that stand out of a board, middle of the line at x
	if not _fonts.has(font): var ff := FontFile.new(); ff.data = FileAccess.get_file_as_bytes("res://dark/ui/fonts/%s.ttf.bin" % font); _fonts[font] = ff
	var m := TextMesh.new(); m.font = _fonts[font]; m.font_size = 64; m.pixel_size = tall / 46.0; m.depth = 0.02 if font == "head" else 0.0; m.curve_step = 14.0; m.text = text; var a := m.get_mesh_arrays(); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; use(q, 4, id); var k := q.v.size()
	for i in v.size(): q.vert(f * (v[i] + Vector3(x, y, z)), f.basis * n[i], f.basis.x if absf(n[i].x) < 0.7 else f.basis.y, 1.0, Vector2(v[i].x, v[i].y))
	for i in range(0, ix.size(), 3): if n[ix[i]].z > -0.5: q.tri(k + ix[i], k + ix[i + 1], k + ix[i + 2])
## a board that hangs out over the street: what is cut into it: candle, hammer, coffin, boot
func sign_(f: Transform3D, x: float, y: float, what: String) -> void:
	use(s, 4, IRON); box(s, f, x - 0.03, y + 0.98, 0.0, x + 0.03, y + 1.04, 1.18, "lrtbf"); for q: float in [0.36, 1.04]: box(d, f, x - 0.012, y + 0.86, q - 0.012, x + 0.012, y + 0.99, q + 0.012, "flrk")
	use(s, 4, WOOD); box(s, f, x - 0.035, y, 0.24, x + 0.035, y + 0.86, 1.14, "flrtb")
	for k: float in [-1.0, 1.0]:
		var g := Transform3D(f.basis * Basis(Vector3(0, 0, -k), Vector3(0, 1, 0), Vector3(k, 0, 0)), f * Vector3(x + k * 0.036, y + 0.43, 0.69)); use(s, 4, GOLD)
		for q: Array in [[-0.45, -0.43, 0.45, -0.39], [-0.45, 0.39, 0.45, 0.43], [-0.45, -0.39, -0.41, 0.39], [0.41, -0.39, 0.45, 0.39]]: box(d, g, q[0], q[1], 0, q[2], q[3], 0.018, "flrtb"); use(d, 4, GOLD)
		match what:
			"candle": for q: float in [-0.15, 0.13]: use(s, 4, 7); box(s, g, q - 0.05, -0.24, 0, q + 0.05, 0.04 if q < 0 else -0.05, 0.03, "flrtb"); use(s, 4, GOLD); box(s, g, q - 0.10, -0.29, 0, q + 0.10, -0.24, 0.045, "flrtb"); tri(s, g, Vector2(q - 0.045, 0.08 if q < 0 else -0.01), Vector2(q + 0.045, 0.08 if q < 0 else -0.01), Vector2(q, 0.25 if q < 0 else 0.13), 0.03)
			"hammer": use(s, 4, 7); box(s, g, -0.035, -0.28, 0, 0.035, 0.10, 0.03, "flrtb"); box(s, g, -0.21, 0.08, 0, 0.17, 0.26, 0.05, "flrtb")
			"coffin": use(s, 4, 7); rect(s, g, -0.12, -0.20, 0.12, 0.10, 0.03); tri(s, g, Vector2(-0.12, 0.10), Vector2(0.12, 0.10), Vector2(0.09, 0.27), 0.03); tri(s, g, Vector2(-0.12, 0.10), Vector2(0.09, 0.27), Vector2(-0.09, 0.27), 0.03); tri(s, g, Vector2(-0.08, -0.31), Vector2(0.08, -0.31), Vector2(0.12, -0.20), 0.03); tri(s, g, Vector2(-0.08, -0.31), Vector2(0.12, -0.20), Vector2(-0.12, -0.20), 0.03); use(d, 4, DARK); box(d, g, -0.015, -0.16, 0.03, 0.015, 0.2, 0.045, "flr"); box(d, g, -0.07, 0.06, 0.03, 0.07, 0.09, 0.045, "ftb")

# ------------------------------------------------------------------ what one can see from where: block of 3 m -> the parts that are not wholly behind houses
func sees() -> Dictionary:
	var o := {}; var walls: Array[AABB] = []; for b: Array in moon: if b[1].x > 2.0 and b[1].z > 2.0 and b[1].y > 0.6: var a := AABB(b[0] - b[1] * 0.5, b[1]).grow(-0.35); if a.size.x > 0.1 and a.size.y > 0.1 and a.size.z > 0.1: walls.append(a)
	var dots := {}
	for n: String in parts:
		if n == "panes": continue
		var v: PackedVector3Array = parts[n][0].v; var l := PackedVector3Array(); var step := maxf(1.0, v.size() / 70.0); var i := 0.0
		while i < v.size(): l.append(v[int(i)]); i += step
		dots[n] = l
	for by in range(0, (int(r.h) - Room.MARGIN * 2) / 2): for bx in range(0, (int(r.w) - Room.MARGIN * 2) / 2):
		var m := P(bx * 2 + 1.0, by * 2 + 1.0); var eyes := PackedVector3Array()
		for q: Vector2 in [Vector2.ZERO, Vector2(-1.4, -1.4), Vector2(1.4, -1.4), Vector2(-1.4, 1.4), Vector2(1.4, 1.4)]: var h := Room.height(r, m.x + q.x, m.z + q.y); if absf(h) < 50.0: eyes.append(Vector3(m.x + q.x, h + 1.75, m.z + q.y))
		if eyes.is_empty(): continue
		var l := []
		for n: String in dots:
			var seen := false; var last := 0
			for p: Vector3 in dots[n]:
				for e: Vector3 in eyes:
					var shut := walls[last].intersects_segment(e, p) != null
					if not shut: for k in walls.size(): if walls[k].intersects_segment(e, p) != null: shut = true; last = k; break
					if not shut: seen = true; break
				if seen: break
			if seen: l.append(n)
		o[Vector2i(bx, by)] = l
	return o

# ------------------------------------------------------------------ the end: light into the corners
func finish() -> Dictionary:
	var cells := {}
	for g: Array in glow:
		var p: Vector3 = g[0]; var k: float = g[3]
		for x in range(floori((p.x - k) / 4.0), floori((p.x + k) / 4.0) + 1): for z in range(floori((p.z - k) / 4.0), floori((p.z + k) / 4.0) + 1): cells.get_or_add(Vector2i(x, z), []).append(g)
	var o := {}
	for n: String in parts:
		var l := []
		for q: Shape in parts[n]:
			if q.v.is_empty(): l.append([]); continue
			for i in q.v.size():
				var kind := q.c[i * 4]; if kind < 6 or kind == 9: continue
				var p := q.v[i]; var nn := q.n[i]; var e := 0.0
				for g: Array in cells.get(Vector2i(floori(p.x / 4.0), floori(p.z / 4.0)), []):
					var to: Vector3 = g[0] - p; var dd := to.length_squared(); var f: float = 1.0 - dd / (g[3] * g[3]); if f <= 0.0: continue
					to = to.normalized(); var a := maxf(nn.dot(to) * 0.85 + 0.15, 0.0)
					if g[1] != Vector3.ZERO: a *= clampf(0.55 - to.dot(g[1]) * 0.9, 0.12 if nn.dot(g[1]) > 0.8 else 0.0, 1.0)      # a window shines out, and a little along its own wall
					e += g[2] * f * f * a / (0.45 + dd)
				q.c[i * 4 + 3] = clampi(int(sqrt(minf(e * 0.75, 1.0)) * 255.0), 0, 255)
			var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = q.v; a[Mesh.ARRAY_NORMAL] = q.n; a[Mesh.ARRAY_TANGENT] = q.t; a[Mesh.ARRAY_TEX_UV] = q.uv; a[Mesh.ARRAY_CUSTOM0] = q.c; a[Mesh.ARRAY_INDEX] = q.ix; l.append(a)
		o[n] = l
	return o
