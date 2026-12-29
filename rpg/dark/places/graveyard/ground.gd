extends RefCounted
## What the hill has besides the letters of its map (places/graveyard.gd): a low wall instead of the high ones of a room, the ground that falls away behind it, turf on the mound, the open grave with its planks and the earth beside it, eleven candles.
const Room := preload("res://world/room.gd")
const Shape := preload("res://dark/nave/shape.gd")
const T := 1.5
const U := Vector3.UP
const PIT := [Vector2i(12, 14), Vector2i(12, 15)]              # inner tiles: there is no ground, only the hole
const HOLE := Rect2(-0.50, -1.24, 1.0, 2.48)                    # round the middle of the grave
const CANDLES := [Vector2(-1.35, -0.15), Vector2(-0.95, -2.15), Vector2(1.10, -1.75), Vector2(2.35, -0.55), Vector2(0.95, 2.35), Vector2(-3.5, -3.0), Vector2(4.1, -4.3), Vector2(-3.6, 0.6), Vector2(3.4, 1.2), Vector2(-1.0, 2.3), Vector2(1.7, -5.6)]      # eleven, one each and five for luck; from the middle of the grave

static func middle(room: Dictionary) -> Vector3: var m := Vector2(Room.MARGIN + 12.5, Room.MARGIN + 15.0) * T; return Vector3(m.x, Room.height(room, m.x - 0.1, m.y - 0.1), m.y)
static func build(view: Node3D, room: Dictionary) -> Array:
	var b: RefCounted = view.build; var low := []
	for w: Dictionary in room.walls:                                  # the wall of the yard is mine: nothing hides the land
		if w.in == 0 and b.outer(w) and w.kind != "door": w.in = 1; low.append(w)
	for p: Array in room.piers: if _edge(b, p[0], p[1]) and not room.doors.any(func(d: Dictionary) -> bool: return Vector2(d.x - p[0], d.z - p[1]).length() < 1.8): p[2] = false
	for y in range(11, 21): for x in range(7, 19): var i: int = (y + Room.MARGIN) * int(room.w) + x + Room.MARGIN; if not room.ramp[i]: b._grass[i] = true
	for k in view._jobs.size():                                       # the ground leaves the hole out
		var c: Callable = view._jobs[k]; if c.get_method() == &"_floor" and int(c.get_bound_arguments()[0]) - Room.MARGIN in [14, 15]: view._jobs[k] = _round_the_hole.bind(b, room, c)
	var o := []; for i in range(0, low.size(), 9): o.append(_wall.bind(b, low.slice(i, i + 9), i))
	for side in 4: o.append(_slope.bind(b, side))
	view._jobs.push_front(_early.bind(view, room)); o.append(_grave.bind(b, middle(room))); return o
static func _round_the_hole(b: RefCounted, room: Dictionary, c: Callable) -> void:
	var was := []; for q: Vector2i in PIT: var i := (q.y + Room.MARGIN) * int(room.w) + q.x + Room.MARGIN; was.append([i, room.hgt[i]]); room.hgt[i] = Room.ROCK
	c.call(); for w: Array in was: room.hgt[w[0]] = w[1]
static func _early(view: Node3D, room: Dictionary) -> void:          # what goes into the lists of the others, before they are drawn
	var b: RefCounted = view.build; var m := middle(room); var rng := RandomNumberGenerator.new(); rng.seed = 11
	for i in CANDLES.size():
		var q: Vector2 = CANDLES[i]; var p := Vector3(m.x + q.x, 0, m.z + q.y); p.y = Room.height(room, p.x, p.z); b.dress.wax(Transform3D(Basis(U, rng.randf() * TAU), p - U * 0.02), rng.randf_range(0.42, 0.60))
		if i < 8: b.dress.candle(p + U * 0.42, 1.7, 4.2)
	for y in range(11, 21): for x in range(7, 19):
		var i: int = (y + Room.MARGIN) * int(room.w) + x + Room.MARGIN; if room.ramp[i]: continue
		for k in 2:
			var p := Vector3((x + Room.MARGIN + rng.randf()) * T, 0, (y + Room.MARGIN + rng.randf()) * T); p.y = Room.height(room, p.x, p.z)
			if absf(p.x - m.x) < 1.0 and absf(p.z - m.z) < 1.6: continue
			if rng.randf() < 0.75: b.put("tuft", Transform3D(Basis(U, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.6, 1.25)), p))
static func _edge(b: RefCounted, x: float, z: float) -> bool: var q: Rect2 = b.box; return minf(minf(absf(x - q.position.x), absf(x - q.end.x)), minf(absf(z - q.position.y), absf(z - q.end.y))) < 0.4
static func _wall(b: RefCounted, l: Array, k: int) -> void:
	var s := Shape.new(); var rng := RandomNumberGenerator.new(); rng.seed = 40 + k
	for w: Dictionary in l:
		var f: Transform3D = b.frame(w); var o := f.origin; var r := f.basis.x; var n := f.basis.z; var h: float = 0.86 + rng.randf_range(-0.05, 0.05); if rng.randf() < 0.14: h *= 0.62
		s.kind = 0; s.id = 0; s.flat(o - r * 1.5, r * 3.0, U * h, n, 1, 1, Vector2(w.x + w.z, 0)); s.flat(o - r * 1.5 - n * 0.42 - U * 2.5, r * 3.0, U * (h + 2.5), -n, 1, 1, Vector2(w.x + w.z, 0))
		for q: float in [-1.5, 1.5]: s.flat(o + r * q - n * 0.42, n * 0.42, U * h, r * signf(q), 1, 1)
		s.kind = 1; s.sweep(Shape.faces([Vector2(-0.50, -0.02), Vector2(-0.48, 0.09), Vector2(-0.21, 0.17), Vector2(0.06, 0.09), Vector2(0.08, -0.02)]), [[o - r * 1.52 + U * h, n, U], [o + r * 1.52 + U * h, n, U]])
	b.shape(s, "LowWall%d" % k)
static func _slope(b: RefCounted, side: int) -> void:               # grass that goes down into the dark
	var s := Shape.new(); var q: Rect2 = b.box; var c := q.get_center(); var n: Vector3 = [Vector3.RIGHT, Vector3.BACK, Vector3.LEFT, Vector3.FORWARD][side]; var r := U.cross(n); var half: float = (q.size.y if side % 2 == 0 else q.size.x) * 0.5; var off: float = (q.size.x if side % 2 == 0 else q.size.y) * 0.5
	s.kind = 4; s.id = 10; s.ao = 0.75; var rows := [[0.35, -0.5], [4.0, -1.5], [10.0, -4.2], [19.0, -9.5], [30.0, -17.5]]; var i0 := 0
	for k in rows.size():
		var e: float = half + rows[k][0]; for j in 11: var x := lerpf(-e, e, j / 10.0); var p: Vector3 = Vector3(c.x, 0, c.y) + n * (off + rows[k][0]) + r * x + U * (rows[k][1] + 0.5 * sin(x * 0.7 + k * 2.0) * minf(1.0, k)); s.vert(p, (U * 1.0 + n * (0.25 + 0.12 * k)).normalized(), r, 1.0, Vector2(x, rows[k][0]))
		if k == 0: continue
		i0 = s.v.size() - 22; for j in 10: var a := i0 + j; s.tri(a, a + 1, a + 12); s.tri(a, a + 12, a + 11)
	b.shape(s, "Slope%d" % side)

## the grave itself: turf up to an uneven edge, four walls of earth, planks across, what was dug out on a heap at its western side
static func _grave(b: RefCounted, m: Vector3) -> void:
	var s := Shape.new(); var rng := RandomNumberGenerator.new(); rng.seed = 5; var deep := 1.7
	var o := Rect2(-T * 0.5, -T, T, T * 2.0); var h: Rect2 = HOLE; var at := func(x: float, z: float, y := 0.0) -> Vector3: return m + Vector3(x, y, z)
	var inn := []; var out := []; var n := 28
	for i in n:                                                      # two closed lines: the hole of the floor, the edge of the grave
		var a := TAU * i / n; var d := Vector2(cos(a), sin(a)); var k := minf(o.size.x * 0.5 / maxf(absf(d.x), 0.001), o.size.y * 0.5 / maxf(absf(d.y), 0.001)); out.append(d * k); var e := minf(h.size.x * 0.5 / maxf(absf(d.x), 0.001), h.size.y * 0.5 / maxf(absf(d.y), 0.001)); inn.append(d * e * rng.randf_range(0.95, 1.05))
	for i in n:
		var j := (i + 1) % n; s.kind = 4; s.id = 10; s.ao = 0.5; var f := s.v.size(); for q: Vector2 in [out[i], out[j], inn[j], inn[i]]: s.vert(at.call(q.x, q.y, 0.0 if q == out[i] or q == out[j] else 0.015), U, Vector3.RIGHT, 1.0, q)
		s.tri(f, f + 1, f + 2); s.tri(f, f + 2, f + 3)
		s.id = 5; s.ao = 0.55; var nn := -Vector3((inn[i].x + inn[j].x) / h.size.x, 0, (inn[i].y + inn[j].y) / h.size.y).normalized(); f = s.v.size()
		for q: Array in [[inn[i], 0.015, 1.0], [inn[j], 0.015, 1.0], [inn[j] * 0.97, -deep, 0.25], [inn[i] * 0.97, -deep, 0.25]]: s.vert(at.call(q[0].x, q[0].y, q[1]), nn, nn.cross(U), 1.0, Vector2(i * 0.3, q[1]), q[2])
		s.tri(f, f + 1, f + 2); s.tri(f, f + 2, f + 3)
	s.ao = 0.2; s.flat(at.call(-0.6, -1.4, -deep), Vector3.RIGHT * 1.2, Vector3.BACK * 2.8, U)
	s.ao = 1.0; s.id = 9; for z: float in [-0.62, 0.66]: s.box(at.call(0.02, z, 0.045), Basis(U, 0.03 * signf(z)) * Basis.from_scale(Vector3(0.86, 0.030, 0.11)), 0.008)
	s.id = 5; s.ao = 0.8; var heap: Vector3 = m + Vector3(-1.62, 0.0, 0.85); var rows := []
	for r in 6:
		rows.append([]); for i in 14: var a := TAU * i / 14.0; var q := r / 5.0; rows[r].append(heap + Vector3(cos(a) * 0.62 * q, 0.44 * (1.0 - q * q) + rng.randf_range(-0.03, 0.03) * (1.0 if r in [1, 2, 3, 4] else 0.0) - 0.01, sin(a) * 1.12 * q))
	for r in 5: for i in 14:
		var j := (i + 1) % 14; var f := s.v.size(); for p: Vector3 in [rows[r][i], rows[r][j], rows[r + 1][j], rows[r + 1][i]]: var d := p - heap; s.vert(p, (Vector3(d.x / 0.36, 1.6, d.z / 1.2)).normalized(), Vector3.RIGHT, 1.0, Vector2(d.x, d.z))
		s.tri(f, f + 1, f + 2); s.tri(f, f + 2, f + 3)
	b.shape(s, "Grave")
