extends "res://dark/places/town/make.gd"
## Which house stands where: the fronts go round the open ground of the map of places/town.gd, from the graveyard gate up to the cathedral. Order as one walks.
func make(room: Dictionary) -> Dictionary:
	r = room; rng.seed = 31
	_floors(); _gate(); _street(); _bend(); _inn(); _square(); _odo(); _smithy(); _lanes(); _chapel(); _own(); _stair(); _cathedral(); _far(); _small()
	return {"meshes": finish(), "more": {"lamps": lamps, "flames": flames, "smoke": smoke, "moon": moon, "things": things, "sees": sees(), "top": ground(14.5, 1.0)}}

# ------------------------------------------------------------------ the ground
func _floors() -> void:
	var w: int = r.w; var h: int = r.h; var M := Room.MARGIN
	for y in range(M, h - M): for x in range(M, w - M):
		var g: float = r.hgt[y * w + x]; if g > 50.0 or g < -50.0: continue
		var tx := x - M; var ty := y - M; var o := Vector3(x * T, g, y * T); part("ground%d%d" % [int(tx >= 15), clampi(ty / 14, 0, 2)])
		if r.ramp[y * w + x]: _steps(tx, ty, g, int(r.ramp[y * w + x]) - 1); continue
		if g < -0.5: use(s, 10); s.flat(o + Vector3(0, 0.12, 0), Vector3(0, 0, T), Vector3(T, 0, 0), Vector3.UP, 1, 1, Vector2(o.z, o.x))
		else:
			var inside := tx < 6 and ty >= 10 and ty < 14 or tx >= 24 and ty >= 16 or tx in [6, 7] and ty in [18, 19, 20, 21]
			if tx >= 24 and ty >= 16 or tx in [6, 7] and ty in [18, 19, 20, 21]: use(s, 15, WOOD); s.flat(o, Vector3(0, 0, T), Vector3(T, 0, 0), Vector3.UP, 1, 1, Vector2(o.z, o.x))
			else: use(s, 13 if g > 0.5 or inside or tx in [14] and ty > 11 else 8); s.flat(o, Vector3(T, 0, 0), Vector3(0, 0, T), Vector3.UP, 2, 2, Vector2(o.x, o.z))
		for k in 4:                                                    # what goes down from it
			var v := Room.DIRS[k]; var q := Vector2i(tx + v.x, ty + v.y); var l := Room.height(r, (x + v.x + 0.5) * T, (y + v.y + 0.5) * T); if l > g - 0.05 or l < -50.0 or r.ramp[(y + v.y) * w + x + v.x]: continue
			var n := Vector3(v.x, 0, v.y); var f := Transform3D(Basis(Vector3.UP.cross(n), Vector3.UP, n), Vector3(o.x + T * 0.5, 0, o.z + T * 0.5) + n * T * 0.5); use(s, 11, 0, 0.85); rect(s, f, -T * 0.5, l, T * 0.5, g, 0.0, 0.9); use(s, 12); box(s, f, -T * 0.5, g - 0.14, 0.0, T * 0.5, g + 0.004, 0.07, "ftb")
func _steps(tx: int, ty: int, g: float, dir: int) -> void:
	var v := Room.DIRS[dir]; var n := Vector3(-v.x, 0, -v.y); var f := Transform3D(Basis(Vector3.UP.cross(n), Vector3.UP, n), P(tx + 0.5, ty + 0.5, g) + n * T * 0.5)
	for k in 5: use(s, 12, 0, 1.0); box(s, f, -T * 0.5, k * 0.18, -T, T * 0.5, (k + 1) * 0.18, -k * 0.3 + 0.02, "ft", 0.8)

# ------------------------------------------------------------------ the gate one comes in by, and the street
func _gate() -> void:
	part("south"); var f := F(18, 40, "n"); use(s, 11); rect(s, f, 0, 3.6, 6, 6.4, 0, 1.0); for q: Array in [[0.0, 3.0]]: rect(s, f, q[0], 0, q[1], 3.6, 0, 0.9)
	for i in 5: box(s, f, 0.1 + i * 1.25, 6.4, -0.7, 0.9 + i * 1.25, 7.2, 0.0, "flrtk")
	rect(s, F(14, 42, "s"), -6, 0, 12, 6.4, 0, 3.0); use(s, 12); box(s, f, 0, 6.2, 0, 6, 6.42, 0.14, "ftb"); moon.append([P(16, 41, 3.2), Vector3(12, 6.4, 1.6)])
	use(s, 13); s.flat(P(12, 40, 6.35), Vector3(12, 0, 0), Vector3(0, 0, 3.0), Vector3.UP)
	words(d, f, "LOW VESPER", 4.5, 4.05, 0.02, 0.32, 7); use(s, 12); box(s, f, 2.9, 3.86, 0, 5.9, 3.92, 0.10, "ftb"); box(s, f, 2.9, 4.50, 0, 5.9, 4.56, 0.10, "ftb")
	lantern(f, 2.2, 2.5, 0.45, "glow", 6.0, 6.5)
func _street() -> void:
	part("westA"); house(F(14, 40, "e"), 5.4, 6.0, {"up": [2.7, 2.5], "jut": [0, 0.45], "front": ["/WsW\\"], "gable": true, "wash": 0, "door": 1.2, "win": [[3.6, 0.9]], "shut": 3, "attic": 0.8, "tile": 0, "stack": [[1.5, 4.0]]})
	lantern(F(14, 40, "e"), 2.35, 2.45, 0.6, "real", 8.0, 9.5, true)
	house(F(14, 36.4, "e"), 4.35, 6.6, {"up": [2.6, 2.3, 2.2], "jut": [0, 0.35, 0.35], "front": ["xWWx", "W-W"], "gable": true, "wash": 1, "door": 3.2, "win": [[1.3, 0.0]], "tile": 1, "attic": 0.0, "pitch": 1.35, "stack": [[3.2, 4.4]]})
	part("westB"); house(F(14, 33.5, "e"), 5.25, 5.7, {"up": [2.8, 2.5], "jut": [0, 0.4], "front": ["WW/W"], "right": ["xWx"], "gable": false, "wash": 0, "door": 4.2, "win": [[1.0, 0.75], [2.4, 0.75]], "shut": 2, "dormer": [1.5, 3.7], "attic": 0.7, "tile": 0, "stack": [[0.6, 2.6]]})
	sign_(F(14, 33.5, "e"), 3.2, 2.9, "coffin") if false else null
	part("eastA"); house(F(18, 36, "w"), 6.0, 5.6, {"up": [2.7, 2.4], "jut": [0, 0.35], "front": ["W/W\\s"], "left": ["x-x"], "gable": false, "wash": 3, "door": 4.7, "win": [[1.4, 0.0], [2.9, 0.85]], "shut": 2, "dormer": [3.0], "attic": 0.0, "tile": 1, "stack": [[5.2, 2.8]]})
	part("eastB"); house(F(18, 30, "w"), 6.0, 5.2, {"up": [2.6, 2.3], "jut": [0, 0.4], "front": ["xW-Wx"], "right": ["xx"], "gable": true, "wash": 2, "door": 1.0, "win": [[3.0, 0.7], [4.7, 0.0]], "shut": 3, "attic": 0.9, "tile": 0, "pitch": 1.1, "stack": [[4.4, 3.6]]})
	lantern(F(18, 30, "w"), 5.3, 2.5, 0.55, "real", 7.0, 8.5)
	# the small yard between them: a wall, a gate, barrels; a tree looks over it
	part("eastB"); var y := F(20, 34, "w"); use(s, 11); rect(s, y, 0, 0, 3, 2.7, 0, 0.9); use(s, 12); box(s, y, -0.1, 2.62, -0.3, 3.1, 2.84, 0.10, "ft"); door(y, 1.5, {}); washing(P(18.3, 34.2, 4.3), P(18.3, 35.9, 4.2))
	washing(P(14.3, 31.6, 5.2), P(17.7, 32.2, 5.0))
## a line across the street with shirts on it
func washing(a: Vector3, b: Vector3) -> void:
	var y := (b - a).normalized(); var n := y.cross(Vector3.UP).normalized(); var l := a.distance_to(b); var last := a
	for i in range(1, 9): var q := a.lerp(b, i / 8.0) - Vector3.UP * sin(i / 8.0 * PI) * 0.32; use(d, 4, DARK); d.flat(last, q - last, Vector3.UP * 0.022, n); d.flat(last, q - last, Vector3.UP * 0.022, -n); last = q
	var x := 0.5
	while x < l - 1.0:
		var w := rng.randf_range(0.45, 0.75); var h := rng.randf_range(0.55, 0.95); var p := a + y * x - Vector3.UP * (sin(x / l * PI) * 0.32 + h); var id := rng.randi() % 4
		for k: float in [1.0, -1.0]: use(s, 6, [0, 0, 3, 2][id]); s.flat(p + n * 0.01 * k, y * w, Vector3.UP * h + n * 0.10, n * k, 2, 2)
		if id != 2: for k: float in [1.0, -1.0]: s.flat(p + y * (-0.16) + Vector3.UP * (h - 0.42) + n * 0.012 * k, y * (w + 0.32), Vector3.UP * 0.34, n * k)
		x += w + rng.randf_range(0.35, 0.7)

func _bend() -> void:
	part("bend"); house(F(12, 30, "e"), 4.6, 5.6, {"up": [2.6, 2.4, 2.1], "jut": [0, 0.35, 0.3], "front": ["W/W", "-WW"], "gable": true, "wash": 3, "door": 3.4, "win": [[1.4, 0.8]], "tile": 0, "attic": 0.0, "stack": [[1.0, 3.6]]})
	part("bend"); house(F(12, 24, "n"), 6.0, 4.35, {"up": [2.7, 2.5], "jut": [0, 0.4], "front": ["/WW\\"], "left": ["WsW"], "left_win": [[2.2, 0.85]], "gable": true, "wash": 1, "door": 4.5, "win": [[1.5, 0.9], [2.8, 0.9]], "shut": 3, "attic": 0.8, "tile": 1, "stack": [[4.6, 2.6]]})
	lantern(F(12, 26.9, "e"), 0.3, 2.5, 0.6, "glow", 6.5, 7.0)

# ------------------------------------------------------------------ the Second Candle: the corner under its first floor is open, there is the counter
func _inn() -> void:
	part("inn"); var w := F(16, 24, "w"); var n := F(20, 24, "n"); var so := F(16, 30, "s"); var h := 2.75
	house(so, 6.3, 8.4, {"up": [h, 2.5, 2.3], "jut": [0, 0.35, 0.3], "front": ["WWx-", "WW-x"], "left": ["WxWW/W", "sW-WxW"], "back": ["xW/W", "WxWx"], "gable": true, "wash": 0, "attic": 0.95, "tile": 0, "pitch": 1.2, "stack": [[4.8, 3.0], [4.6, 6.8]], "open": true, "no": "left,right,back" if false else "", "left_win": []})
	# ground floor: north and west as walls, the corner on posts
	base(n, 6.0, h, {"win": [[1.6, 0.8], [4.0, 0.9]]}); base(w, 6.0 - 0.2, h, {"door": 1.4, "fan": 1.0, "win": [[3.2, 1.0, 1.1], [4.8, 1.0, 1.1]]})
	var b := F(16, 28, "s"); part("inn"); use(s, 6, 0); rect(s, b, 0, 0, 3.3, h, 0, 0.7); var e := F(18, 28, "w"); rect(s, e, -0.3, 0, 3.0, h, 0, 0.7)
	use(s, 15, WOOD); box(s, b, 0.0, 0, 0, 2.7, 0.9, 0.05, "ft", 0.8); s.flat(P(16.2, 28.0, h), Vector3(2.7, 0, 0), Vector3(0, 0, 3.0), Vector3.DOWN, 3, 3)
	for i in 5: box(s, b, 0, h - 0.18, 0.35 + i * 0.55, 3.0, h, 0.47 + i * 0.55, "fbk")
	for q: Array in [[16.32, 29.72], [17.82, 29.75]]: box(s, Transform3D(Basis(), P(q[0], q[1])), -0.12, 0, -0.12, 0.12, h, 0.12, "flrk", 0.9); 
	for k in 3: box(s, b, 0.15, 1.25 + k * 0.45, 0, 2.55, 1.29 + k * 0.45, 0.24, "ftb", 0.9)      # shelves with what he has
	for k in 26: var x := 0.25 + (k % 9) * 0.27 + rng.randf() * 0.05; var y := 1.29 + (k / 9) * 0.45; use(d, 7 if k % 3 else 4, 1 if k % 3 else IRON); d.lathe(b * Vector3(x, y, 0.13), [[0.05, 0.0], [0.075, 0.06], [0.07, 0.15], [0.03, 0.20], [0.04, 0.26]] if k % 2 else [[0.08, 0.0], [0.09, 0.12], [0.06, 0.16]], 6)
	var c := Transform3D(Basis(), P(16.12, 28.0)); use(s, 15, WOOD); box(s, c, 0, 0, 2.35, 2.8, 0.98, 2.85, "flrk", 0.7); box(s, c, 0, 0, 1.8, 0.5, 0.98, 2.4, "flrk", 0.7); box(s, c, -0.08, 0.98, 2.28, 2.8, 1.05, 2.95, "flrkt", 0.7); box(s, c, -0.08, 0.98, 1.72, 0.58, 1.05, 2.3, "flrtk", 0.7)
	use(d, 4, WOOD); for x in 7: box(d, c, 0.02 + x * 0.39, 0.06, 2.85, 0.05 + x * 0.39, 0.95, 2.875, "flr")
	use(s, 4, DARK); box(s, c, 1.55, 0.14, 2.88, 2.45, 0.92, 2.92, "flrtb"); use(d, 4, WOOD); for q: Array in [[1.50, 0.10, 1.56, 0.96], [2.44, 0.10, 2.50, 0.96], [1.5, 0.92, 2.5, 0.98], [1.5, 0.08, 2.5, 0.14]]: box(d, c, q[0], q[1], 2.88, q[2], q[3], 2.945, "flrtb")
	for q: Array in [["SOUP", 0.80], ["SOUP, AGAIN", 0.62], ["CREDIT: NO", 0.40]]: words(d, at(c, 0, 0, 2.92), q[0], 2.0, q[1], 0.006, 0.095, 7, "say")
	_goods(c); sign_(so, 1.0, 3.35 - 0.3, "candle"); use(s, 15, DARK, 0.7); box(s, so, 0.1, h + 0.24, 0.30, 5.6, h + 0.78, 0.46, "flrtb"); words(d, at(so, 0, 0, 0.46), "THE SECOND CANDLE", 2.85, h + 0.51, 0.012, 0.34, 7); glow.append([so * Vector3(2.8, h + 0.55, 1.1), Vector3.ZERO, 1.6, 2.6])
	glass(P(16.9, 29.25, 2.12), Basis(), "real", 11.0, 10.0, true); lantern(w, 2.35, 2.45, 0.5, "glow", 6.0, 6.0); real(P(15.2, 28.9, 1.9), 3.6, 6.0)
	lantern(n, 2.7, 2.5, 0.5, "real", 6.5, 8.0)
func _goods(c: Transform3D) -> void:                             # on the boards: loaves, boots, a cheese, bottles, a scale is round his neck
	use(d, 4, 5); for q: Array in [[0.95, 2.62], [1.13, 2.60]]: box(d, at(c, q[0], 1.05, q[1], 0.2), -0.05, 0, -0.14, 0.05, 0.08, 0.13, "flrkt"); box(d, at(c, q[0], 1.05, q[1], 0.2), -0.05, 0.08, -0.14, 0.05, 0.30, -0.02, "flrkt")
	use(d, 4, 11); d.lathe(c * Vector3(1.65, 1.05, 2.60), [[0.17, 0.0], [0.18, 0.05], [0.17, 0.11], [0.0, 0.12]], 10)
	use(d, 4, 5); for q: Array in [[2.05, 2.55], [2.25, 2.66], [2.13, 2.72]]: d.lathe(c * Vector3(q[0], 1.05, q[1]), [[0.10, 0.0], [0.12, 0.05], [0.08, 0.10], [0.0, 0.12]], 8, q[0], 1.4)
	use(d, 4, IRON); for q: Array in [[0.14, 1.95], [0.34, 1.90], [0.20, 2.15]]: d.lathe(c * Vector3(q[0], 1.05, q[1]), [[0.05, 0.0], [0.055, 0.14], [0.02, 0.20], [0.022, 0.27]], 7)
	dress_wax(c * Vector3(0.28, 1.05, 2.05), 0.8)
func dress_wax(p: Vector3, size: float) -> void: things.append(["wax", p, rng.randf() * TAU, size])

# ------------------------------------------------------------------ the square: well, south and west fronts
func _square() -> void:
	part("well"); var m := P(13.0, 18.6); use(s, 11); s.lathe(m, [[1.16, 0.0], [1.12, 0.78]], 14); use(s, 12); s.lathe(m, [[1.22, 0.74], [1.24, 0.90], [0.80, 0.92], [0.80, 0.0]], 14); use(s, 11, 0, 0.4); s.lathe(m, [[0.80, 0.92], [0.80, -0.4]], 14); use(s, 4, 1, 0.3); s.flat(m + Vector3(-0.8, 0.12, -0.8), Vector3(1.6, 0, 0), Vector3(0, 0, 1.6), Vector3.UP)
	var f := Transform3D(Basis(Vector3.UP, 0.35), m); use(s, 15, WOOD)      # an empty bell frame over it
	for q: float in [-1.0, 1.0]: box(s, at(f, q * 1.02, 0.0, 0), -0.10, 0, -0.10, 0.10, 3.5, 0.10, "flrkt", 0.9); beam(s, f, Vector2(q * 1.02, 2.5), Vector2(q * 0.35, 3.3), 0.13, 0.13, -0.065, "flrk"); box(s, at(f, q * 1.02, 0, 0), -0.09, 0.0, -0.75, 0.09, 0.16, 0.75, "flrkt"); 
	box(s, f, -1.45, 3.3, -0.12, 1.45, 3.54, 0.12, "flrktb", 0.9); box(s, f, -0.16, 3.54, -0.16, 0.16, 3.72, 0.16, "flrkt")
	for q: float in [-1.0, 1.0]: slope(f * Vector3(-1.6, 3.62, q * 0.85), f.basis.x * 3.2, -f.basis.z * q * 0.85 + Vector3.UP * 0.62, 2, 0.04)
	use(s, 4, IRON); s.lathe(f * Vector3(0, 3.0, 0), [[0.05, 0.0], [0.05, 0.3]], 6); d.lathe(f * Vector3(0, 0.95, 0), [[0.012, 0.0], [0.012, 2.1]], 5)
	use(d, 4, WOOD); d.lathe(m + Vector3(0.7, 0.91, 0.72), [[0.13, 0.0], [0.17, 0.27], [0.14, 0.27], [0.12, 0.03], [0.0, 0.03]], 9)
	glass(f * Vector3(1.32, 2.75, 0), f.basis, "real", 11.0, 13.0); use(d, 4, IRON); box(d, f, 1.31, 2.95, -0.01, 1.33, 3.32, 0.01, "flrk")
	moon.append([m + Vector3.UP * 3.9, Vector3(3.2, 0.5, 1.6)])
	# round the well a ring of flags
	use(s, 13); s.lathe(m + Vector3.UP * 0.012, [[2.35, 0.0], [1.1, 0.012]], 18)
	part("crake"); var c := F(8, 16, "n"); house(c, 6.6, 2.9, {"up": [2.5, 1.9], "jut": [0, 0.25], "front": ["W/sW"], "left": ["W"], "gable": false, "wash": 0, "door": 4.2 - 0.6, "coat": true, "win": [[1.2, 0.85], [5.92, 0.0, 0.7]], "shut": 3, "tile": 2, "dormer": [3.3], "attic": 0.7, "pitch": 1.0, "stack": [[0.7, 1.5]]})
	house(F(3.55, 16, "n"), 5.2, 3.0, {"up": [2.4], "front": [], "gable": false, "wash": 2, "door": 1.6, "win": [[3.6, 0.6]], "tile": 2, "pitch": 1.1, "stack": [[4.2, 1.4]]})
	lantern(c, 1.95 + 0.4, 2.2, 0.5, "real", 6.0, 8.0)

# ------------------------------------------------------------------ Odo Pell: open to the square, on its roof one can sit
func _odo() -> void:
	part("odo"); var b := F(6, 22, "e"); var h := 2.6; use(s, 6, 0, 0.9); rect(s, b, 0, 0, 6, h, 0, 0.7); for g: Transform3D in [F(6, 18, "s"), F(8, 22, "n")]: rect(s, g, 0, 0, 3.0, h, 0, 0.7)
	use(s, 15, WOOD); s.flat(P(6, 18, h), Vector3(3.2, 0, 0), Vector3(0, 0, 6.0), Vector3.DOWN, 3, 5); for i in 6: box(s, F(6, 18, "s"), 0, h - 0.17, 0.2 + i * 1.0, 3.2, h, 0.33 + i * 1.0, "fbk")
	var fr := Transform3D(Basis(Vector3.UP, PI / 2), P(8, 22, 0))      # the front: posts, a beam, the shop's name
	for x: float in [0.16, 3.0, 5.84]: box(s, fr, x - 0.12, 0, -0.12, x + 0.12, h, 0.12, "flrk", 0.9); beam(s, fr, Vector2(x + (0.0 if x > 5 else 0.08), h - 0.75), Vector2(x + (-0.7 if x > 1 else 0.75), h - 0.05), 0.11, 0.10, -0.05, "flrk")
	box(s, fr, -0.1, h - 0.16, -0.15, 6.1, h + 0.12, 0.16, "flrktb", 0.9); use(s, 4, DARK); box(s, fr, 0.7, h + 0.10, 0.10, 5.3, h + 0.62, 0.22, "flrtbk"); words(d, at(fr, 0, 0, 0.22), "O. PELL   COFFINS", 3.0, h + 0.36, 0.012, 0.32, 7)
	slope(P(8, 22, h + 0.02) + Vector3(0.38, 0, 0), Vector3(0, 0, -6.0), Vector3(-3.35, 0.55, 0), 0, 0.03)      # low roof over it, up to the parapet of the flat one
	# what he works with: a desk with the book, coffins on trestles, one that leans, boards, a lantern over the desk
	var k := Transform3D(Basis(), P(6.3, 18.45)); use(s, 15, WOOD); box(s, k, 0, 0.70, 0, 0.75, 0.76, 1.25, "flrktb"); for q: Array in [[0.04, 0.04], [0.63, 0.04], [0.04, 1.13], [0.63, 1.13]]: box(s, k, q[0], 0, q[1], q[0] + 0.08, 0.7, q[1] + 0.08, "flrk")
	use(d, 4, 5); box(d, at(k, 0.36, 0.76, 0.55), -0.24, 0, -0.34, 0.24, 0.035, 0.34, "flrkt"); use(d, 6, 0); box(d, at(k, 0.36, 0.795, 0.55), -0.21, 0, -0.31, 0.21, 0.03, -0.01, "flrkt"); box(d, at(k, 0.36, 0.795, 0.55), -0.21, 0, 0.01, 0.21, 0.03, 0.31, "flrkt")
	use(d, 4, IRON); d.lathe(k * Vector3(0.12, 0.76, 1.05), [[0.05, 0], [0.05, 0.06], [0.02, 0.07]], 7)
	for q: Array in [[7.0, 21.0, 0.0]]: _lid(Transform3D(Basis(Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 1, 0)), P(q[0], q[1], 0.53) + Vector3(1.0, 0, 0)), 2.0, 0.70); use(s, 6, 0); box(s, Transform3D(Basis(Vector3.UP, 0.3), P(q[0], q[1], 0.88)), -0.25, 0, -0.2, 0.25, 0.10, 0.2, "flrkt"); use(s, 15, WOOD); for x: float in [-0.65, 0.65]: var g := Transform3D(Basis(), P(q[0], q[1]) + Vector3(x, 0, 0)); box(s, g, -0.05, 0.44, -0.42, 0.05, 0.52, 0.42, "flrktb"); for z: float in [-0.36, 0.30]: box(s, g, -0.035, 0, z, 0.035, 0.45, z + 0.07, "flrk")
	use(s, 4, WOOD); for q: Array in [[4.6, 2.05, 0.66], [5.35, 1.75, 0.55]]: _lid(Transform3D(b.basis * Basis(Vector3(1, 0, 0), -0.10), b * Vector3(q[0] - 1.6, 0.02, 0.26)), q[1], q[2])
	for i in 5: use(s, 15, WOOD); box(s, Transform3D(b.basis * Basis(Vector3(0, 0, 1), 0.05 * (i - 2)), b * Vector3(5.1 + i * 0.13, 0, 0.02 + i * 0.03)), 0, 0, 0, 0.17, 2.2 - 0.12 * i, 0.03, "flrt")
	use(d, 4, IRON); for i in 7: var x := 1.6 + i * 0.24; if i < 4: box(d, b, x + 0.6, 1.55, 0, x + 0.64, 1.95, 0.05, "flrt"); box(d, b, x + 0.55, 1.9, 0, x + 0.69, 1.98, 0.06, "flrtb")
	glass(P(7.45, 20.05, 1.98), Basis(Vector3.UP, 0.4), "real", 4.6, 9.0, true); use(d, 4, IRON); box(d, Transform3D(Basis(), P(7.45, 20.05, 2.12)), -0.012, 0, -0.012, 0.012, 0.5, 0.012, "flrk")
	dress_wax(k * Vector3(0.55, 0.76, 1.08), 0.55)
	# the roof: parapets, the chimney, slates of a hand, a box, two boards to sit on
	part("roof"); var y := ground(3, 20); use(s, 11); box(s, Transform3D(Basis(), P(5.85, 18, y)), 0, 0, 0, 0.3, 0.85, 6.0, "flrkt", 0.9); box(s, Transform3D(Basis(), P(6, 22, y)), 0, 0, 0, 3.0, 0.75, 0.2, "flrkt", 0.9); box(s, Transform3D(Basis(), P(7.86, 22, y)), 0, 0, 0, 0.22, 0.75, 1.5, "flrkt", 0.9)
	box(s, Transform3D(Basis(), P(5.6, 22.88, y)), 0, -0.4, 0, 3.6, 0.75, 0.18, "flrkt", 0.9); use(s, 12); box(s, Transform3D(Basis(), P(5.82, 18, y)), 0, 0.85, 0, 0.38, 0.95, 6.1, "flrkt")
	chimney(P(2.9, 20.7, y), 1.7, 1.05); use(s, 15, WOOD); var t := Transform3D(Basis(Vector3.UP, 0.5), P(4.1, 21.6, y)); box(s, t, -0.7, 0.36, -0.17, 0.7, 0.42, 0.17, "flrktb"); for q: float in [-0.5, 0.45]: box(s, t, q, 0, -0.15, q + 0.06, 0.36, 0.15, "flrk")
	use(d, 7, 0); for i in 11: var a := 0.4 + rng.randf() * 2.6; var g := Transform3D(Basis(Vector3.UP, rng.randf() * TAU), P(4.55 + rng.randf() * 1.0, 18.4 + rng.randf() * 3.0, y + 0.005 + 0.012 * (i % 3))); box(d, g, -0.10, 0, -0.14, 0.10, 0.012, 0.14, "flrkt")
	for i in 6: var g := Transform3D(Basis(Vector3.RIGHT, -0.28), P(5.72, 18.5 + i * 0.30, y)); use(d, 7, 0); box(d, Transform3D(Basis(Vector3.UP, PI / 2) * Basis(Vector3.RIGHT, 0.3), P(5.70, 18.5 + i * 0.32, y)), -0.10, 0, -0.03, 0.10, 0.28, 0.0, "flrkt")
	glass(P(5.55, 20.7, y + 0.18), Basis(Vector3.UP, 0.2), "real", 4.5, 7.0)
	part("odo"); house(F(2, 24, "e"), 9.0, 2.7, {"up": [y, 2.5, 2.2], "jut": [0, 0, 0.3], "front": ["-s/", "W-xWs"], "gable": false, "wash": 1, "tile": 1, "pitch": 1.1, "dormer": [4.0], "attic": 0.8, "stack": [[7.4, 1.6]]}); door(at(F(2, 24, "e"), 0, y, 0), 5.0, {"fan": 0.8})
	house(F(8, 24, "n"), 0.01, 0.01, {"up": [0.1]}) if false else 0.0
	part("south"); var sw := F(8, 23.9, "n"); lantern(sw, 0.9, 2.3, 0.4, "real", 5.0, 7.0); use(s, 11); rect(s, sw, 0, 0, 9.0, 6.2, 0.0, 1.2); use(s, 12); box(s, sw, 0, 6.2, -0.3, 9, 6.4, 0.12, "ftb")      # the high wall beside the stair
func _lid(f: Transform3D, h: float, w: float) -> void:             # a coffin, standing
	var a := w * 0.5; var l := [Vector2(-a * 0.62, 0), Vector2(a * 0.62, 0), Vector2(a, h * 0.68), Vector2(a * 0.62, h), Vector2(-a * 0.62, h), Vector2(-a, h * 0.68)]; use(s, 15, WOOD)
	for t: Array in [[0, 1, 2], [0, 2, 5], [5, 2, 3], [5, 3, 4]]: tri(s, f, l[t[0]], l[t[1]], l[t[2]], 0.34)
	for i in 6: var p: Vector2 = l[i]; var q: Vector2 = l[(i + 1) % 6]; var e := q - p; var n := f.basis * Vector3(e.y, -e.x, 0).normalized(); s.flat(f * Vector3(p.x, p.y, 0), f.basis.z * 0.34, f.basis * Vector3(e.x, e.y, 0), n, 1, 2)
	use(d, 4, IRON); box(d, f, -0.02, h * 0.35, 0.34, 0.02, h * 0.85, 0.36, "flr"); box(d, f, -0.12, h * 0.68, 0.34, 0.12, h * 0.68 + 0.04, 0.36, "ftb")

# ------------------------------------------------------------------ the east side: Marrable, the fire, the Dunns
func _smithy() -> void:
	part("east"); var f := F(20, 16, "w"); var h := 2.7
	house(f, 12.0, 4.2, {"up": [h, 1.9], "jut": [0, 0.3], "front": ["W/s-W-s/W"], "left": ["W-"], "right": ["-W"], "gable": false, "wash": 3, "tile": 1, "pitch": 1.05, "dormer": [2.2, 9.6], "attic": 0.75, "open": true, "stack": [[0.8, 2.4]]})
	base(f, 3.0, h, {"door": 0.95, "fan": 0.6}); base(at(f, 9.0, 0, 0), 3.0, h, {"door": 1.1, "fan": 0.8, "win": [[2.35, 0.7, 0.7]]})
	var b := F(22, 18, "w", 0, 0.25); use(s, 11, 0, 0.7); rect(s, b, 0, 0, 6, h, 0, 0.7); for g: Transform3D in [F(20, 18, "s"), F(22, 22, "n")]: rect(s, g, 0, 0, 3.0, h, 0, 0.7)
	use(s, 15, DARK, 0.6); s.flat(P(20, 18, h), Vector3(3, 0, 0), Vector3(0, 0, 6), Vector3.DOWN, 3, 5); for i in 6: box(s, F(20, 18, "s"), -0.2, h - 0.2, 0.2 + i * 1.0, 3, h, 0.35 + i * 1.0, "fbk")
	use(s, 15, WOOD); for x: float in [3.14, 8.86]: box(s, f, x - 0.14, 0, -0.14, x + 0.14, h, 0.14, "flrk", 0.9); beam(s, f, Vector2(x, h - 0.7), Vector2(x + (0.7 if x < 5 else -0.7), h - 0.02), 0.12, 0.1, -0.05, "flrk")
	box(s, f, 3.0, h - 0.22, -0.16, 9.0, h + 0.05, 0.16, "flrktb", 0.9)
	things.append(["smith_furnace", P(21.75, 20.0), -PI / 2, 1.55]); things.append(["smith_anvil", P(19.6, 20.1), -PI / 2, 1.0]); things.append(["smith_bellows", P(21.2, 21.5), 0.2, 0.9])
	real(P(20.9, 20.0, 1.45), 8.0, 12.5, true, Color(1.0, 0.40, 0.11), 1.0); glow.append([P(20.2, 20.0, 0.9), Vector3.ZERO, 3.2, 6.5])
	for q: Array in [[0.35, 0.75], [-0.22, 0.9], [0.05, 0.6]]: flames.append([P(21.15, 20.0 + q[0], 1.02), 0.45, q[1], rng.randf(), 24.0, 0.0])
	use(d, 4, IRON); for i in 6: var x := 0.7 + i * 0.3; box(d, F(20, 18, "s"), x, 1.35, 0, x + 0.04, 1.95, 0.05, "flrt"); if i % 2: box(d, F(20, 18, "s"), x - 0.09, 1.85, 0, x + 0.13, 1.98, 0.07, "flrtb")
	use(s, 15, WOOD); s.lathe(P(20.55, 21.35), [[0.30, 0.0], [0.36, 0.55], [0.32, 0.55], [0.30, 0.42]], 10); use(s, 10); s.lathe(P(20.55, 21.35, 0.40), [[0.32, 0.0], [0.0, 0.01]], 10)
	sign_(f, 9.0 + 0.1, 3.0, "hammer"); use(s, 15, DARK, 0.7); box(s, f, 3.9, h + 0.04, 0.38, 8.1, h + 0.50, 0.48, "flrtbk"); words(d, at(f, 0, 0, 0.48), "H. DUNN   SMITH", 6.0, h + 0.27, 0.012, 0.30, 7)
	# the bench against the warm wall
	part("east"); use(s, 15, WOOD); var k := at(f, 1.75, 0, 0); box(s, k, 0, 0.42, 0.06, 1.25, 0.47, 0.50, "flrtb", 0.6); box(s, k, 0, 0.62, 0.02, 1.25, 0.90, 0.07, "flrtb", 0.6); for x: float in [0.08, 1.08]: box(s, k, x, 0, 0.08, x + 0.09, 0.42, 0.46, "flr")
	glow.append([f * Vector3(2.4, 1.6, 0.7), Vector3.ZERO, 1.3, 3.2]); lantern(f, 2.0 - 0.2, 2.35, 0.4, "real", 4.5, 6.0)

# ------------------------------------------------------------------ west lane and its chapel, the bridge, the end by the garden
func _lanes() -> void:
	part("lanes"); var n := F(6, 14, "s"); house(n, 5.0, 5.4, {"up": [2.6, 2.3], "jut": [0, 0.35], "front": ["W-W"], "right": ["/W"], "back": ["Wx"], "gable": true, "wash": 2, "door": 3.7, "win": [[1.5, 0.8]], "shut": 3, "tile": 0, "attic": 0.9, "pitch": 1.2, "stack": [[1.2, 3.4]]})
	var g := F(9.35, 14, "s"); use(s, 11); rect(s, g, 0, 0, 4.0, 3.1, 0, 0.9); use(s, 12); box(s, g, 0, 3.02, -0.35, 4.0, 3.25, 0.1, "ftb")      # garden wall, the watch box before it
	var x := F(18, 14, "s"); use(s, 11); rect(s, x, 0, 0, 1.2, 3.1, 0, 0.9); use(s, 12); box(s, x, 0, 3.02, -0.35, 1.2, 3.25, 0.1, "ftb")
	house(F(18.75, 14, "s"), 4.6, 6.0, {"up": [2.7, 2.4, 2.0], "jut": [0, 0.35, 0.3], "front": ["/W\\", "W-W"], "left": ["Ws", "-W"], "right": ["WxW", "s-W"], "back": ["x-W", "W/s"], "gable": true, "wash": 0, "door": 1.0, "win": [[2.9, 0.85]], "tile": 1, "attic": 0.0, "stack": [[3.4, 4.4]]})
	_board(at(F(18, 14, "s"), 0.62, 0, 0))
	# the bridge: two low walls, a dark arch under it, lamps in the water
	part("bridge"); use(s, 11); for q: Array in [[13.87, "n"], [15.85, "s"]]: var f := Transform3D(Basis(), P(21.8, q[0])); box(s, f, 0, -0.9, 0, 3.6, 0.82, 0.36, "flrk", 0.8); use(s, 12); box(s, f, -0.05, 0.82, -0.05, 3.65, 0.95, 0.41, "flrkt", 0.8); use(s, 11)
	for q: Array in [[F(22, 13.86, "n", 0, 0.0), 1], [F(22, 16.1, "s", 0, 0.0), 1]]: use(s, 4, DARK, 0.05); var a: Transform3D = q[0]; var w := -1.5 if a.basis.x.x < 0 else 1.5; for i in 6: var u := absf(i - 2.5) / 3.0; box(s, a, w - 0.9 + i * 0.3, -0.78, 0.0, w - 0.6 + i * 0.3, -0.05 - u * u * 0.35, 0.01, "f")
	for q: Array in [["e", 22, 14, 6.0], ["w", 24, 10, 6.0], ["e", 22, 20, 6.0], ["w", 24, 16, 6.0]]: var f := F(q[1], q[2], q[0], 0, 0.02); use(s, 11, 0, 0.8); rect(s, f, 0, -0.9, q[3], 1.4, 0, 0.9)
	part("lanes"); var m := F(28, 14, "w"); use(s, 11); rect(s, m, 0, 0, 3, 1.15, 0, 0.8); use(s, 12); box(s, m, -0.1, 1.1, -0.4, 3.1, 1.28, 0.08, "ftlrk"); part("bridge"); _post(P(21.37, 14.32), "real", 9.0, 10.0, true)
	house(F(24, 14, "s"), 6.0, 5.0, {"up": [2.6, 2.3], "jut": [0, 0.3], "front": ["W/W-"], "left": ["Wx-"], "left_win": [[1.4, 0.8], [3.4, 0.0]], "gable": false, "wash": 1, "door": 4.6, "win": [[1.4, 0.75], [2.8, 0.75]], "shut": 2, "tile": 0, "dormer": [3.0], "attic": 0.0, "stack": [[0.8, 2.4]]})
	lantern(F(24, 14, "s"), 3.75, 2.4, 0.5, "real", 8.0, 9.5)
	part("lanes"); _arch(0.05)
func _post(p: Vector3, how: String, strength: float, reach: float, shadow := false) -> void:      # a lamp on a post, where Wenna's round begins
	use(s, 4, IRON); s.lathe(p, [[0.16, 0.0], [0.15, 0.25], [0.06, 0.32], [0.05, 2.35], [0.09, 2.4]], 8); box(s, Transform3D(Basis(), p), -0.22, 2.12, -0.02, 0.22, 2.16, 0.02, "flrktb"); glass(p + Vector3.UP * 2.62, Basis.from_scale(Vector3.ONE * 1.25), how, strength, reach, shadow)
func _board(f: Transform3D) -> void:                              # paper on wood
	use(s, 15, WOOD); box(s, f, -0.55, 1.0, 0.0, 0.55, 1.95, 0.05, "flrtb", 0.6); box(s, f, -0.65, 1.95, 0.0, 0.65, 2.02, 0.22, "flrtb"); use(d, 6, 0)
	for q: Array in [[-0.42, 1.25, 0.34, 0.52], [0.02, 1.38, 0.26, 0.36], [0.10, 1.10, 0.30, 0.22]]: rect(d, f, q[0], q[1], q[0] + q[2], q[1] + q[3], 0.055)
	for q: Array in [["NOTICE", -0.25, 1.69, 0.062], ["BY ORDER", -0.25, 1.33, 0.036], ["CAT", 0.15, 1.66, 0.06], ["NOT LOST", 0.15, 1.56, 0.036], ["JUST RUDE", 0.15, 1.46, 0.034], ["NO BELL", 0.25, 1.22, 0.045]]: words(d, at(f, 0, 0, 0.055), q[0], q[1], q[2], 0.004, q[3], DARK, "say")
	for i in 5: use(d, 4, DARK); box(d, f, -0.38, 1.58 - i * 0.045, 0.05, -0.38 + 0.18 + 0.07 * (i * 7 % 3), 1.59 - i * 0.045, 0.058, "f")
	glow.append([f * Vector3(0, 1.9, 0.6), Vector3.ZERO, 0.8, 2.2])
func _arch(tx: float) -> void:                                    # over the lane to the cloister
	var f := F(0, 16, "e"); use(s, 11); rect(s, f, 0, 3.6, 3, 5.2, 0, 1.0); use(s, 12); box(s, f, 0, 5.1, -0.4, 3, 5.35, 0.12, "ft"); lantern(f, 0.5 + tx, 2.6, 0.4, "glow", 5.0, 6.0)
	use(s, 11); rect(s, F(0, 14, "s"), 0, 0, 3.3, 5.2, 0, 0.9)
func _chapel() -> void:
	part("chapel"); var f := F(2, 14, "s", 0, 0.0); var h := 3.3; use(s, 11); var w := 6.0
	for q: Array in [[0.0, 2.25], [3.75, 6.0]]: rect(s, f, q[0], 0, q[1], h, 0, 0.8); rect(s, Transform3D(Basis(-f.basis.x, Vector3.UP, -f.basis.z), f * Vector3(6, 0, -0.36)), 6.0 - q[1], 0, 6.0 - q[0], h, 0, 0.8)
	rect(s, f, 2.25, 2.35, 3.75, h, 0, 0.8); for x: float in [2.25, 3.75]: box(s, f, x - (0.0 if x < 3 else 0.22) , 0, -0.40, x + (0.22 if x < 3 else 0.0), 2.35, 0.08, "flr", 0.9); box(s, f, 2.05, 2.30, -0.40, 3.95, 2.62, 0.12, "ftbk")
	use(s, 6, 0); for g: Transform3D in [F(2, 14, "e"), F(6, 10, "w"), F(2, 10, "s")]: rect(s, g, 0, 0, 6, h, 0, 0.7)
	for k: float in [-1.0, 1.0]: slope(P(4 + k * 2.18, 14.15, h - 0.25), Vector3(0, 0, -6.6), Vector3(-k * 3.27, 3.3, 0), 0, 0.05); use(s, 15, WOOD); s.flat(P(4 + k * 1.8, 10, h - 0.05), Vector3(0, 0, 6), Vector3(-k * 2.7, 2.75, 0), Vector3(-k, -1, 0).normalized(), 4, 4)
	use(s, 11); tri(s, f, Vector2(0, h), Vector2(6, h), Vector2(3, h + 3.05)); use(s, 6, 0); tri(s, F(2, 10, "s"), Vector2(0, h), Vector2(6, h), Vector2(3, h + 3.0)); use(s, 15, WOOD); for z: float in [1.6, 3.6]: box(s, F(2, 10, "s"), 0, h - 0.1, z, 6, h + 0.12, z + 0.2, "fkb", 0.9)
	use(s, 11); box(s, Transform3D(Basis(), P(4, 13.9, h + 2.6)), -0.45, 0, -0.45, 0.45, 1.5, 0.45, "flrk", 0.9); use(s, 7, 0); s.lathe(P(4, 13.9, h + 4.1), [[0.75, 0.0], [0.05, 1.7]], 4, PI / 4); window(f, 3.0, h + 0.7, 0.9, 1.2, 0.9, {"lead": 0})
	# the table with a candle for each house: thirty-one
	var a := F(2, 10, "s"); use(s, 11); box(s, a, 1.2, 0, 0, 4.8, 0.85, 0.55, "flr", 0.8); use(s, 12); box(s, a, 1.1, 0.85, 0, 4.9, 0.97, 0.65, "flrt", 0.8); box(s, a, 1.5, 0.97, 0, 4.5, 1.25, 0.30, "flrt", 0.8); use(s, 4, 11)
	for i in 31: var x := 1.3 + (i % 11) * 0.32 + 0.05 * (i / 11); var z: float = [0.50, 0.36, 0.14][i / 11]; var y: float = [0.97, 0.97, 1.25][i / 11]; var hh := 0.07 + rng.randf() * 0.13; use(d, 4, 11); d.lathe(a * Vector3(x, y, z), [[0.032, 0.0], [0.030, hh], [0.0, hh]], 6); flames.append([a * Vector3(x, y + hh + 0.005, z), 0.066, 0.14, rng.randf(), 7.0, 1.0])
	real(a * Vector3(3.0, 1.95, 1.75), 5.5, 8.5, false, Color(1.0, 0.58, 0.24)); glow.append([a * Vector3(3.0, 1.5, 0.9), Vector3.ZERO, 1.6, 4.5]); glow.append([f * Vector3(3.0, 1.5, 0.2), f.basis.z, 1.6, 4.5])
	use(s, 4, GOLD); s.lathe(a * Vector3(3.0, 2.35, 0.05), [[0.0, 0.0]], 3) if false else null; for i in 8: var q := Transform3D(a.basis * Basis(Vector3(0, 0, 1), i * PI / 4), a * Vector3(3.0, 2.45, 0.03)); tri(s, q, Vector2(-0.07, 0.10), Vector2(0.07, 0.10), Vector2(0, 0.52 if i % 2 == 0 else 0.34), 0.0)
	use(s, 15, WOOD); for q: Array in [[0.45, 2.6], [3.75, 2.6], [0.45, 3.7], [3.75, 3.7]]: box(s, a, q[0], 0.40, q[1], q[0] + 1.8, 0.46, q[1] + 0.32, "flrktb"); for x: float in [0.1, 1.6]: box(s, a, q[0] + x, 0, q[1] + 0.03, q[0] + x + 0.07, 0.4, q[1] + 0.28, "flrk")
	var pc := at(F(2, 14, "e"), -0.42, 0, 0); use(s, 15, WOOD); box(s, pc, 1.15, 1.0, 0, 1.85, 1.95, 0.05, "flrtb", 0.9); box(s, pc, 1.08, 1.95, 0, 1.92, 2.03, 0.10, "flrtb"); use(d, 6, 0); rect(d, pc, 1.25, 1.10, 1.75, 1.84, 0.062); use(d, 4, IRON); for i in 7: rect(d, pc, 1.32, 1.70 - i * 0.075, 1.68 - 0.09 * ((i * 5) % 3), 1.715 - i * 0.075, 0.066); use(d, 4, GOLD); rect(d, pc, 1.47, 1.75, 1.53, 1.81, 0.066)
	moon.append([P(4, 12, 2.4), Vector3(6, 4.8, 6)])

# ------------------------------------------------------------------ over the bridge: one's own house
func _own() -> void:
	part("own"); var f := F(28, 16, "n", 0, 0.0); var h := 2.55; use(s, 6, 0)
	for q: Array in [[0.0, 2.25], [3.75, 6.0]]: rect(s, f, q[0], 0, q[1], h, 0, 0.8); rect(s, Transform3D(Basis(-f.basis.x, Vector3.UP, -f.basis.z), f * Vector3(6, 0, -0.36)), 6.0 - q[1], 0, 6.0 - q[0], h, 0, 0.8)
	rect(s, f, 2.25, 2.1, 3.75, h, 0, 0.8); use(s, 15, WOOD); for x: float in [2.25, 3.55]: box(s, f, x, 0, -0.40, x + 0.20, 2.12, 0.07, "flrk", 0.9)
	box(s, f, 2.15, 2.08, -0.40, 3.85, 2.30, 0.10, "flrktb"); box(s, f, 0, 0, 0, 2.25, 0.22, 0.05, "ft"); box(s, f, 3.75, 0, 0, 6, 0.22, 0.05, "ft"); box(s, f, 0, h - 0.16, 0, 6, h, 0.06, "ftb"); for x: float in [0.0, 1.55, 4.35, 5.82]: box(s, f, x, 0.2, 0, x + 0.18, h - 0.1, 0.05, "flr")
	window(f, 0.88, 0.95, 0.8, 1.0, 0.0, {"lead": 0, "shut": 3}); window(f, 5.1, 0.95, 0.8, 1.0, 0.0, {"lead": 0, "shut": 3})
	use(s, 6, 0); for g: Transform3D in [F(24, 20, "e"), F(28, 16, "w"), F(28, 20, "n")]: rect(s, g, 0, 0, 6, h, 0, 0.7)
	use(s, 15, WOOD, 0.8); s.flat(P(24, 16, h), Vector3(6, 0, 0), Vector3(0, 0, 6), Vector3.DOWN, 4, 4); for i in 6: box(s, F(24, 16, "s", 0, 0.0), 0, h - 0.18, 0.4 + i, 6, h, 0.54 + i, "fkb", 1.0)
	storey(f, 6.0, h, 0.01, "") if false else null; _roof(f, 6.0, 6.0, h, 0.0, {"gable": false, "wash": 0, "tile": 2, "pitch": 0.95, "dormer": [3.0], "attic": 0.0, "stack": [[5.2, 3.2, 0]]})
	# a bed, a table with two chairs, a cold hearth, a shelf, a coat hook
	var b := Transform3D(Basis(), P(26.25, 18.8)); use(s, 15, WOOD); box(s, b, 0, 0.12, 0, 2.15, 0.34, 1.2, "flrkt"); box(s, b, 2.05, 0, 0, 2.15, 0.95, 1.2, "flrkt"); box(s, b, 0, 0, 0, 0.08, 0.6, 1.2, "flrkt"); use(s, 6, 0); box(s, b, 0.10, 0.34, 0.06, 2.05, 0.50, 1.14, "flrkt", 0.6); box(s, b, 1.62, 0.50, 0.25, 2.02, 0.60, 0.95, "flrkt"); use(s, 6, 2); box(s, b, 0.08, 0.36, 0.03, 1.45, 0.54, 1.17, "flrkt", 0.6)
	var t := Transform3D(Basis(Vector3.UP, 0.1), P(24.95, 16.95)); use(s, 15, WOOD); box(s, t, -0.45, 0.70, -0.35, 0.45, 0.75, 0.35, "flrktb"); for q: Array in [[-0.4, -0.3], [0.33, -0.3], [-0.4, 0.23], [0.33, 0.23]]: box(s, t, q[0], 0, q[1], q[0] + 0.07, 0.7, q[1] + 0.07, "flrk")
	dress_wax(t * Vector3(0.1, 0.75, 0.0), 0.7); use(d, 4, WOOD); d.lathe(t * Vector3(-0.2, 0.75, 0.1), [[0.05, 0], [0.10, 0.06], [0.09, 0.06], [0.0, 0.02]], 9); var hang := P(25.95, 17.75, 1.98); use(s, 4, IRON); box(s, Transform3D(Basis(), hang), -0.012, 0.30, -0.012, 0.012, 0.58, 0.012, "flrk"); glass(hang, Basis(), "real", 7.0, 9.5); lamps[-1].own = true
	var c := F(28, 17.1, "w"); use(s, 11); box(s, c, -0.75, 0, 0, -0.45, 1.3, 0.35, "flrt"); box(s, c, 0.45, 0, 0, 0.75, 1.3, 0.35, "flrt"); use(s, 12); box(s, c, -0.85, 1.3, 0, 0.85, 1.45, 0.42, "flrtb"); use(s, 11, 0, 0.2); rect(s, c, -0.45, 0, 0.45, 1.3, 0.01)
	use(s, 15, WOOD); box(s, F(28, 20, "n"), 3.4, 1.5, 0, 5.2, 1.54, 0.24, "flrtb"); use(d, 5, 1) if false else use(d, 7, 1); for i in 5: d.lathe(F(28, 20, "n") * Vector3(3.6 + i * 0.32, 1.54, 0.12), [[0.05, 0.0], [0.07, 0.08], [0.04, 0.16]], 7)
	moon.append([P(26, 18, 2.0), Vector3(6, 4.0, 6)])
	part("leaf"); var l := Transform3D(Basis(), P(25.5, 16.13) + Vector3(0.21, 0, 0)); use(s, 15, WOOD, 0.9); for i in 5: box(s, l, i * 0.216, 0.03, -0.03 - 0.006 * (i % 2), i * 0.216 + 0.206, 2.07, 0.03, "flrktb")      # its door; town.gd turns it about its left edge
	for y: float in [0.40, 1.55]: box(s, l, 0.04, y, 0.03, 1.03, y + 0.14, 0.065, "flrtb"); use(d, 4, IRON); box(d, l, 0.0, y + 0.04, -0.055, 0.85, y + 0.09, -0.03, "lrtbk"); use(s, 15, WOOD, 0.9)
	use(d, 4, IRON); for q: Array in [[-0.10, -0.03, "lrtbk"], [0.03, 0.10, "flrtb"]]: box(d, l, 0.93, 0.98, q[0], 0.99, 1.12, q[1], q[2])

# ------------------------------------------------------------------ the stair and what stands over everything
func _stair() -> void:
	part("stair"); var top := ground(14.5, 1.0)
	for q: Array in [[12, -1.0], [18, 1.0]]:                          # its walls, a step for each block, on the landing open to both sides
		for y in range(4, 14):
			if y in [10, 11]: continue
			var g := maxf(ground(14.5, y + 0.02), ground(14.5, y + 0.98)); var f := F(q[0], y + 1 if q[1] < 0 else y, "e" if q[1] < 0 else "w", 0, 0.30); use(s, 11); var b := minf(ground(14.5, y + 0.02), ground(14.5, y + 0.98)) - 0.1
			rect(s, f, 0, b, T, g + 0.85, 0, 0.8); use(s, 12); box(s, f, -0.02, g + 0.80, -0.42, T + 0.02, g + 0.97, 0.06, "flrtk", 0.8)
	for q: Array in [[10, "e", 12.0], [20, "w", 10.0]]: var f := F(q[0], q[2], q[1]); var g := ground(14.5, 10.5); use(s, 11); rect(s, f, 0, g - 0.1, 3, g + 3.2, 0, 0.8); use(s, 12); box(s, f, 0, g + 3.1, -0.4, 3, g + 3.35, 0.1, "ft")
	for q: Array in [[10, 12, 10, "s"], [18, 20, 10, "s"], [12, 10, 12, "n"], [20, 18, 12, "n"]]: var f := F(q[0], q[2], q[3]); var g := ground(14.5, 10.5); use(s, 11); rect(s, f, 0, g - 0.1, 3, g + (3.2 if q[3] == "s" else 0.9), 0, 0.8); use(s, 12); box(s, f, 0, g + (3.1 if q[3] == "s" else 0.86), -0.4, 3, g + (3.35 if q[3] == "s" else 1.02), 0.1, "ft")
	var g := ground(14.5, 10.5)
	for x: float in [11.0, 19.0]: _bowl(P(x, 10.9, g))
	for q: Array in [[8, "e"], [22, "w"]]: var f := F(q[0], 4 if q[1] == "e" else 0, q[1]); use(s, 11); rect(s, f, 0, top - 0.1, 6, top + 0.9, 0, 0.9); use(s, 12); box(s, f, 0, top + 0.86, -0.4, 6, top + 1.04, 0.08, "ftk")
	for q: Array in [[12, 8], [22, 18]]: var f := F(q[0], 4, "n"); use(s, 11); rect(s, f, 0, top - 0.1, 6, top + 0.9, 0, 0.9); use(s, 12); box(s, f, 0, top + 0.86, -0.4, 6, top + 1.04, 0.08, "ftk"); use(s, 11); rect(s, F(q[1], 4.2, "s"), 0, 0, 6, top + 1.0, 0, 2.0)
	for x: float in [11.6, 18.4]: _bowl(P(x, 3.4, top))
func _bowl(p: Vector3, how := "real") -> void:                     # fire in an iron basket on a stone foot
	use(s, 12); s.lathe(p, [[0.36, 0.0], [0.34, 0.12], [0.22, 0.18], [0.20, 0.85], [0.30, 0.95]], 8, 0.4); use(s, 4, IRON); s.lathe(p + Vector3.UP * 0.95, [[0.12, 0.0], [0.34, 0.16], [0.36, 0.30], [0.31, 0.30], [0.10, 0.08]], 9)
	flames.append([p + Vector3.UP * 1.12, 0.62, 0.86, rng.randf(), 26.0, 0.0]); flames.append([p + Vector3(0.08, 1.12, 0.04), 0.4, 0.55, rng.randf(), 18.0, 0.0])
	if how == "real": real(p + Vector3.UP * 1.65, 11.0, 11.0, false, Color(1.0, 0.47, 0.165), 1.0)
	else: glow.append([p + Vector3.UP * 1.5, Vector3.ZERO, 4.0, 8.0])
func _cathedral() -> void:                                       # nobody lights anything in it: a black shape before the stars. Fine only where one stands before it
	var y := ground(14.5, 1.0); var f := F(15, 0, "s", y); part("church"); var nave := 16.0; var gab := 7.0; var u := Vector3.UP
	use(s, 0); rect(s, f, -6, 3.6, 6, nave, 0, 4.0); for k: float in [-1.0, 1.0]: rect(s, f, minf(k * 1.5, k * 6), 0, maxf(k * 1.5, k * 6), 3.6, 0, 3.0)
	tri(s, f, Vector2(-6, nave), Vector2(6, nave), Vector2(0, nave + gab)); use(s, 1); for k: float in [-1.0, 1.0]: beam(s, f, Vector2(k * 6.3, nave - 0.35), Vector2(0, nave + gab + 0.15), 0.5, 0.35, -0.1, "flrk")
	# the portal: five arches one behind the other, a gable over them
	for i in 5: var w := 1.45 + i * 0.32; var z := 0.10 + i * 0.16; use(s, 1); _ogive(f, 0, 0, w, 2.0, 3.3 + i * 0.42, 0.24, z)
	use(s, 1); for k: float in [-1.0, 1.0]: beam(s, f, Vector2(k * 3.5, 4.6), Vector2(0, 8.6), 0.30, 0.55, 0.0, "flr")
	_rose(f, 11.2, 2.9)
	for k: float in [-1.0, 1.0]: _blind(f, k * 4.4, 6.0, 1.3, 7.0)
	for q: Array in [[-1.0, 19.5, 11.5], [1.0, 14.0, 0.0]]:            # the towers: one with its spire, one struck off
		var k: float = q[0]; var hh: float = q[1]; var g := at(f, k * 9.75, 0, 0.9); use(s, 0); rect(s, g, -3.75, -y if false else 0, 3.75, hh, 0, 4.0); for e: float in [-1.0, 1.0]: rect(s, Transform3D(Basis(Vector3(0, 0, -e), u, Vector3(e, 0, 0)), g * Vector3(e * 3.75, 0, -3.75)), -3.75, 0, 3.75, hh, 0, 4.0)
		use(s, 0); rect(s, Transform3D(Basis(Vector3(-1, 0, 0), u, Vector3(0, 0, -1)), g * Vector3(0, 0, -7.5)), -3.75, 6, 3.75, hh, 0, 6.0)
		for e: float in [-1.0, 1.0]:
			for m: Array in [[0.0, 6.0, 0.9], [6.0, 12.0, 0.65], [12.0, hh - 1.0, 0.42]]: use(s, 0); box(s, g, e * 3.45 - 0.5, m[0], 0, e * 3.45 + 0.5, m[1], m[2], "flr", 5.0); use(s, 1); box(s, g, e * 3.45 - 0.56, m[1] - 0.05, 0, e * 3.45 + 0.56, m[1] + 0.18, m[2] + 0.08, "flrt")
			_blind(g, e * 1.35, 5.2, 0.95, 4.6); if hh > 15: _blind(g, e * 1.35, 12.2, 1.05, 5.4, true)
			else: _blind(g, e * 1.35, 10.6, 0.95, 2.6, true)
		use(s, 1); for yy: float in [5.0, 11.4]: box(s, g, -3.85, yy, 0, 3.85, yy + 0.32, 0.22, "ftb")
		var c: Vector3 = g * Vector3(0, hh, -3.75)
		if q[2] > 0.0:
			use(s, 1); box(s, g, -4.0, hh - 0.1, -7.8, 4.0, hh + 0.45, 0.28, "flrktb", 9.0); use(s, 7, 0); s.lathe(c + u * 0.45, [[4.2, 0.0], [3.6, 0.8], [0.12, q[2]]], 8, PI / 8); use(s, 4, IRON); s.lathe(c + u * (q[2] + 0.3), [[0.05, 0.0], [0.05, 1.5]], 5); box(s, Transform3D(Basis(), c + u * (q[2] + 1.0)), -0.35, 0, -0.04, 0.35, 0.09, 0.04, "flrktb")
			for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]: use(s, 1); s.lathe(c + Vector3(e.x * 3.5, 0.4, e.y * 3.5), [[0.55, 0.0], [0.55, 1.5], [0.75, 1.6], [0.05, 4.2]], 4, PI / 4)
		else: use(s, 0); for i in 7: var a := -3.75 + i * 7.5 / 7.0; var up: float = [1.9, 2.8, 1.2, 0.5, 1.4, 0.7, 2.2][i]; box(s, g, a, hh - 0.2, -0.8, a + 7.5 / 7.0, hh + up, 0.0, "flrtk", 9.0); box(s, Transform3D(Basis(Vector3(0, 0, -1), u, Vector3(1, 0, 0)), g * Vector3(2.95, 0, 0)), a + 3.75, hh - 0.2, 0, a + 3.75 + 7.5 / 7.0, hh + up * 0.7, 0.8, "flrtk", 9.0)
	# the body behind it, a thin spire over the crossing, leaning stone at its sides
	part("church"); use(s, 0); for e: float in [-1.0, 1.0]:
		rect(s, Transform3D(Basis(Vector3(0, 0, -e), u, Vector3(e, 0, 0)), f * Vector3(e * 6, 0, -15)), -9, 0, 9, nave, 0, 9.0); slope(f * Vector3(e * 6.4, nave - 0.4, -5), Vector3(0, 0, -21), Vector3(-e * 6.4, gab + 0.4, 0), 0, 0.0)
		for i in 4: var z := -9.0 - i * 4.0; use(s, 0); box(s, at(f, e * 11.0, 0, z), -0.6, 0, -0.5, 0.6, 11.5, 0.5, "flrkt", 9.0); use(s, 1); s.lathe(f * Vector3(e * 11.0, 11.5, z), [[0.6, 0.0], [0.05, 3.2]], 4, PI / 4); var g := at(f, 0, 0, z); beam(s, g, Vector2(e * 11.0, 9.5), Vector2(e * 6.0, 13.6), 0.5, 0.4, -0.2, "flrk")
	use(s, 7, 0); s.lathe(f * Vector3(0, nave + gab - 1.0, -19), [[1.5, 0.0], [1.5, 2.6], [1.9, 2.8], [0.06, 13.0]], 8)
	moon.append([f * Vector3(0, 9, -8), Vector3(12, 22, 14)]); moon.append([f * Vector3(-9.75, 13, -3), Vector3(7.5, 26, 7.5)]); moon.append([f * Vector3(9.75, 7, -3), Vector3(7.5, 15, 7.5)])
	use(s, 0); rect(s, F(8, 0.0, "s"), -9.0, 0, 6, y + 0.1, -1.0, 9.0); rect(s, F(16, 0.0, "s"), 0, 0, 15, y + 0.1, -1.0, 9.0)
func _ogive(f: Transform3D, x: float, y: float, w: float, foot: float, h: float, thick: float, z: float) -> void:      # a pointed arch that stands out of the wall: two legs, two bows
	for k: float in [-1.0, 1.0]:
		box(s, f, x + (w if k > 0 else -w - thick), y, 0, x + (w + thick if k > 0 else -w), y + foot, z, "flr", 2.0); var last := Vector2(x + k * (w + thick * 0.5), y + foot)
		for i in range(1, 7): var a := i / 6.0 * 1.05; var q := Vector2(x + k * ((w + thick * 0.5) - (1.0 - cos(a)) / (1.0 - cos(1.05)) * (w + thick * 0.5)), y + foot + sin(a) / sin(1.05) * (h - foot)); beam(s, f, last, q, thick, z, 0.0, "flr"); last = q
func _blind(f: Transform3D, x: float, y: float, w: float, h: float, open := false) -> void:      # a tall window without a light
	use(s, 9, 0, 0.5 + rng.randf() * 0.4); s.lit = 0.0; rect(s, f, x - w * 0.5, y, x + w * 0.5, y + h * 0.72, 0.03, 9.0, false, Vector2(-w * 0.5, 0)); tri(s, f, Vector2(x - w * 0.5, y + h * 0.72), Vector2(x + w * 0.5, y + h * 0.72), Vector2(x, y + h), 0.03)
	if open: use(s, 4, DARK, 0.1); for i in 6: box(s, f, x - w * 0.5, y + i * h * 0.12, 0.03, x + w * 0.5, y + i * h * 0.12 + 0.06, 0.12, "ftb")
	use(s, 1); _ogive(f, x, y, w * 0.5, h * 0.66, h + 0.1, 0.16, 0.16); box(s, f, x - w * 0.5 - 0.2, y - 0.2, 0, x + w * 0.5 + 0.2, y, 0.26, "flrtb"); box(s, f, x - 0.05, y, 0.03, x + 0.05, y + h * 0.8, 0.12, "flr")
func _rose(f: Transform3D, y: float, rad: float) -> void:
	use(s, 1); for i in 20: var a := i * TAU / 20; var b := (i + 1) * TAU / 20; for q: Array in [[rad, 0.42, 0.30], [rad * 0.36, 0.2, 0.2]]: beam(s, f, Vector2(cos(a), sin(a)) * q[0] + Vector2(0, y), Vector2(cos(b), sin(b)) * q[0] + Vector2(0, y), q[1], q[2], 0.0, "flr")
	for i in 10: var a := i * TAU / 10; beam(s, f, Vector2(cos(a), sin(a)) * rad * 0.36 + Vector2(0, y), Vector2(cos(a), sin(a)) * rad + Vector2(0, y), 0.13, 0.16, 0.0, "flr")
	use(s, 9, 0, 0.77); for i in 20: var a := i * TAU / 20; var b := (i + 1) * TAU / 20; tri(s, f, Vector2(0, y), Vector2(cos(a), sin(a)) * rad + Vector2(0, y), Vector2(cos(b), sin(b)) * rad + Vector2(0, y), 0.02)

# ------------------------------------------------------------------ what lies behind the first row: plain houses with a few lights, up the slope on both sides of the church
func _far() -> void:
	var l := []
	for q: Array in [[-2, 36, 0], [2.5, 38, 0], [2, 31, 0], [6, 33, 0], [-3, 27, 0], [1.5, 27, 0], [6, 27.5, 0], [22.5, 38, 0], [27, 36, 0], [31, 39, 0], [25, 32, 0], [30, 32, 0], [22.6, 27, 0], [27, 27, 0], [33, 27, 0], [31, 23, 0], [22.8, 23, 0], [27, 23, 0], [-3, 21, 0], [-4, 16, 0], [-4, 10, 1],
		[0, 7, 1], [4.5, 7, 1], [-3, 4, 2], [1.5, 3, 2.4], [25.5, 8.6, 0.6], [30.5, 12, 0], [31, 17, 0], [30, 7, 1], [26, 4, 1.6], [31, 2, 2.4], [35, 8, 1], [36, 20, -1], [36, 32, -1], [-8, 32, -1], [-8, 24, -1], [-9, 13, 0], [-8, 5, 1.5], [36, 0, 2.5], [-7, -2, 3], [-2, -4, 3.4], [32, -5, 3.4], [37, -8, 4], [-8, -9, 4]]:
		var a: float = [0.0, PI / 2][rng.randi() % 2] + rng.randf_range(-0.2, 0.2) * float(q[0] < -1 or q[0] > 29); var w := rng.randf_range(4.6, 6.4); var dd := rng.randf_range(5.0, 7.0); var h := rng.randf_range(4.2, 6.6); part("far%d%d" % [int(q[0] > 15), int(q[1] > 16)]); _plain(Transform3D(Basis(Vector3.UP, a), P(q[0], q[1], q[2])), w, dd, h)
	# the garden behind the stair wall
	part("lanes")
func _plain(m: Transform3D, w: float, dd: float, h: float) -> void:
	var wash := rng.randi() % 5; var top := w * 0.5 * rng.randf_range(1.0, 1.3); var X := m.basis.x; var Z := m.basis.z; var id := rng.randi() % 3
	for k in 4:
		var g := m; g.basis = m.basis * Basis(Vector3.UP, k * PI / 2); var half := w * 0.5 if k % 2 == 0 else dd * 0.5; g.origin = g * Vector3(0, 0, dd * 0.5 if k % 2 == 0 else w * 0.5); use(s, 6, wash); rect(s, g, -half, -1.5, half, h, 0, 9.0)
		if k % 2 == 0: tri(s, g, Vector2(-half, h), Vector2(half, h), Vector2(0, h + top))
		for y: float in ([h - 1.7, h - 4.0] if h > 5.0 else [h - 1.7]):
			for i in 2:
				var x := (i - 0.5) * half * 1.0; var lit := rng.randf_range(0.6, 1.0) if rng.randf() < 0.42 else 0.0; use(g_, 9, 1, rng.randf()); g_.lit = lit; rect(g_, g, x - 0.4, y, x + 0.4, y + 1.05, 0.03, 9.0, false, Vector2(-0.4, 0)); use(s, 4, DARK); box(s, g, x - 0.5, y - 0.09, 0, x + 0.5, y, 0.12, "ft"); box(s, g, x - 0.03, y, 0.03, x + 0.03, y + 1.05, 0.05, "f")
	for k: float in [-1.0, 1.0]:
		var e := Z * (dd + 0.7); var o := m * Vector3(k * (w * 0.5 + 0.35), h - 0.4, -dd * 0.5 - 0.35); var g := X * -k * (w * 0.5 + 0.35) + Vector3.UP * (top + 0.4); var n := e.cross(g).normalized(); if n.y < 0: n = -n
		use(s, 7, id); s.flat(o, e, g, n, 1, 1, Vector2(rng.randi() % 40, 0)); use(s, 4, DARK, 0.4); s.flat(o - n * 0.03, e, g, -n)
	chimney(m * Vector3(w * 0.22, h + top * 0.3, dd * 0.2), top * 0.7 + 0.8, 0.6, rng.randf() < 0.35)

# ------------------------------------------------------------------ things in the way of nobody
func _small() -> void:
	part("watch"); var f := F(10.45, 14, "s"); use(s, 15, WOOD); var w := 1.15                      # Tobit's box: planks painted once, a roof, a window, the door open
	box(s, f, 0, 0, 0.0, w, 2.25, 0.10, "f", 0.7); for x: float in [0.0, w - 0.06]: box(s, f, x, 0, 0, x + 0.06, 2.25, 0.95, "flr", 0.7)
	box(s, f, -0.06, 2.0, 0.90, w + 0.06, 2.3, 1.0, "flrtbk"); s.flat(f * Vector3(0, 0.05, 0), f.basis.x * w, f.basis.z * 0.95, Vector3.UP); for k: float in [-1.0, 1.0]: slope(f * Vector3(w * 0.5 + k * (w * 0.5 + 0.16), 2.22, -0.05), f.basis.z * 1.2, -f.basis.x * k * (w * 0.5 + 0.16) + Vector3.UP * 0.62, 0, 0.0); tri(s, f, Vector2(0, 2.3), Vector2(w, 2.3), Vector2(w * 0.5, 2.85), 0.98)
	box(s, f, 0.1, 0.42, 0.10, w - 0.1, 0.47, 0.45, "ftb"); words(d, at(f, 0, 0, 1.0), "WATCH", w * 0.5, 2.15, 0.005, 0.20, 7); lantern(at(f, w + 0.05, 0, 0.5), 0.0, 1.75, 0.35, "real", 5.0, 7.0)
	part("things"); for q: Array in [[17.5, 33.6, 0.0], [17.35, 33.05, 0.4], [14.5, 24.6, 0.2], [19.4, 24 - 0.6, 0.1], [11.8, 23.5, 0.0]]: _barrel(P(q[0], q[1]), q[2])
	for q: Array in [[8.7, 14.6]]: _crate(Transform3D(Basis(Vector3.UP, q[0]), P(q[0], q[1])))
	_cart(Transform3D(Basis(Vector3.UP, 0.25), P(9.4, 21.9)))
	_cat(Transform3D(Basis(Vector3.UP, -1.25), P(28.12, 15.1, 1.28))); _tree(P(10.6, 12.6, 0.2), 6.2); _tree(P(19.0, 6.5, 1.8), 6.8); _tree(P(9.5, 6.6, 1.8), 6.4); _tree(P(30.2, 14.2, -0.3), 6.0)
func _barrel(p: Vector3, a: float) -> void:
	use(s, 15, WOOD); s.lathe(p, [[0.24, 0.0], [0.31, 0.22], [0.33, 0.44], [0.31, 0.66], [0.25, 0.88], [0.22, 0.86], [0.0, 0.85]], 10, a); use(s, 4, IRON); for y: Array in [[0.12, 0.285], [0.68, 0.315]]: s.lathe(p, [[y[1] + 0.005, y[0]], [y[1] + 0.012, y[0] + 0.05]], 10, a)
func _crate(f: Transform3D) -> void:
	use(s, 15, WOOD); box(s, f, -0.35, 0, -0.35, 0.35, 0.62, 0.35, "flrkt", 0.6); for k in 4: var g := at(f, 0, 0, 0, k * PI / 2); box(d, g, -0.36, 0.52, 0.35, 0.36, 0.62, 0.38, "flrtb") if false else null; use(d, 15, WOOD); for y: float in [0.0, 0.53]: box(d, g, -0.37, y, 0.35, 0.37, y + 0.10, 0.375, "flrtb"); beam(d, g, Vector2(-0.3, 0.08), Vector2(0.3, 0.55), 0.09, 0.02, 0.35)
func _cart(f: Transform3D) -> void:                               # the one the coffins go up on
	use(s, 15, WOOD); box(s, f, -0.5, 0.62, -0.95, 0.5, 0.70, 0.95, "flrktb", 0.7); for x: float in [-0.5, 0.44]: box(s, f, x, 0.70, -0.95, x + 0.06, 0.95, 0.95, "flrkt"); box(s, f, x + 0.0, 0.60, 0.95, x + 0.06, 0.66, 2.0, "flrktb")
	for k: float in [-1.0, 1.0]:
		var g := Transform3D(f.basis * Basis(Vector3(0, 0, -k), Vector3(0, 1, 0), Vector3(k, 0, 0)), f * Vector3(k * 0.57, 0.52, -0.1)); use(s, 15, WOOD)
		for i in 12: var a := i * TAU / 12; var b := (i + 1) * TAU / 12; beam(s, g, Vector2(cos(a), sin(a)) * 0.48, Vector2(cos(b), sin(b)) * 0.48, 0.09, 0.07, 0.0, "flrk"); if i % 2: beam(s, g, Vector2.ZERO, Vector2(cos(a), sin(a)) * 0.46, 0.05, 0.05, 0.01, "flr")
	use(s, 6, 0); box(s, at(f, 0, 0.70, -0.2), -0.3, 0, -0.5, 0.3, 0.16, 0.5, "flrkt", 0.4)
func _cat(f: Transform3D) -> void:                                # sits on the wall at the end of the lane and has seen worse
	use(s, 6, 4, 0.5); s.lathe(f.origin, [[0.105, 0.0], [0.135, 0.04], [0.132, 0.12], [0.105, 0.21], [0.070, 0.29], [0.0, 0.32]], 10, 0.0, 1.0, 1.25); s.lathe(f * Vector3(0, 0.285, 0.05), [[0.0, 0.0], [0.050, 0.014], [0.072, 0.045], [0.070, 0.085], [0.046, 0.115], [0.0, 0.126]], 10)
	for k: float in [-1.0, 1.0]: tri(s, at(f, 0, 0.38, 0.05), Vector2(k * 0.02, 0), Vector2(k * 0.07, 0), Vector2(k * 0.055, 0.075)); tri(s, Transform3D(Basis(-f.basis.x, f.basis.y, -f.basis.z), f * Vector3(0, 0.38, 0.045)), Vector2(-k * 0.02, 0), Vector2(-k * 0.07, 0), Vector2(-k * 0.055, 0.075)); use(d, 4, 14); box(d, f, k * 0.03 - 0.008, 0.355, 0.115, k * 0.03 + 0.008, 0.37, 0.124, "f"); use(s, 6, 4, 0.5)
	var last := Vector2(0.10, 0.03); for i in range(1, 7): var q := Vector2(0.10 + i * 0.045, 0.03 - i * i * 0.012); beam(s, at(f, 0, 0, -0.06), last, q, 0.045, 0.045, 0.0, "flrk"); last = q
func _tree(p: Vector3, h: float) -> void:                          # bare, black
	use(s, 4, DARK, 0.6); _bough(p, Vector3(rng.randf_range(-0.1, 0.1), 1, rng.randf_range(-0.1, 0.1)).normalized(), h * 0.36, 0.17, 0)
func _bough(p: Vector3, way: Vector3, l: float, w: float, deep: int) -> void:
	var q := p + way * l; var x := way.cross(Vector3(0.3, 0.1, 0.9)).normalized(); var z := x.cross(way); var n := 5 if deep < 2 else 3; var b := s.v.size()
	for i in n: var a := TAU * i / n; var nn := x * cos(a) + z * sin(a); s.vert(p + nn * w, nn, way, 1.0, Vector2(a * w, 0)); s.vert(q + nn * w * 0.62, nn, way, 1.0, Vector2(a * w, l))
	for i in n: var a := b + i * 2; var c := b + (i + 1) % n * 2; s.tri(a, c, c + 1); s.tri(a, c + 1, a + 1)
	if deep >= 4: return
	for i in (3 if deep < 3 else 2): var a := rng.randf() * TAU; var t := rng.randf_range(0.45, 0.85); _bough(p.lerp(q, rng.randf_range(0.75, 1.0) if i else 1.0), (way + (x * cos(a) + z * sin(a)) * t + Vector3.UP * 0.12).normalized(), l * rng.randf_range(0.62, 0.8), w * 0.58, deep + 1)
