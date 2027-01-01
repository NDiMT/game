extends Node
## The land (COUNTRY). Everything follows from the seed alone, the same on every machine (no randf(), no clock).
##   setup(seed, data, picture)    build() -> bool    makes the island a slice (about 4 ms) at a time: call it each frame until true. No picture (null): only the numbers, for tests and for a host without a window
##   height_at(x, z) -> m, below 0 is water    land_at(x, z) -> "honeygrass" "tallowwood" "clatter" or "" (water)    walk_at(x, z) -> may one stand there    path_at(x, z) 0..1    shore(x, z) -> metres to the next water (sea or pond), negative in it
##   places  {"signal" "house" "late_camp" "cots" "cot1".. "eaves" "larder" "start" ...: [Vector3, turn]}    start() -> Vector3 where a world begins    ponds [[x, z, radius], ...]
##   things_of(chunk) -> [[kind, x, z, turn, size], ...]   ORDER AND LENGTH MUST NEVER CHANGE for a seed once people have saves: new kinds go behind the others; "" = nothing stands there
##   around(focus, dt)    every frame: what is near is drawn, what is far is let go; shakes, falls, flights
##   show_(thing)    it is new, changed or gone (main game calls it on world.changed, at once)      shake(thing, dx, dz, strong)      glow(thing or null) the one the big button means
##   fall(kind, p, turn, size, dx, dz)    what stood there falls away from the striker with weight, lies a moment, sinks      fly(item, from, to: Callable -> Vector3, done := Callable())    into a pocket, out of a tree      pop(p, n, colour) chips, leaves, dust
##   holds(item) -> [layer, ...] what it looks like (country/looks.gd)      below: who knows the ground under the island (x > 200): height_at walk_at things_of      lights(): the lamp of Eaves at dusk
const M := preload("res://core/mesh.gd")
const World := preload("res://core/world.gd")
const Thing := preload("res://core/thing.gd")
const Looks := preload("res://country/looks.gd")
const N := 112                                                  # the numbers are made 2 m apart, smoothed to 1 m; feet and picture read the same ones
const F := 224
const HALF := 112.0                                             # as HALF in picture/light.gdshaderinc
const NEAR := 30.0                                              # m round the focus: chunks whose things are at hand
const STEPS := [-NEAR, -10.0, 10.0, NEAR]                        # closer than a chunk is wide
const G := 6.0                                                  # m: a piece of undergrowth
const LANDS := ["honeygrass", "tallowwood", "clatter"]
var seed_ := 1
var data: RefCounted
var pic: Node                                                   # picture/picture.gd or null
var world: RefCounted                                           # set by the game: whose things are drawn
var below: Node = null
var places := {}
var ponds: Array = []
var ready_ := false
var _h := PackedFloat32Array()                                  # height, N x N, then F x F
var _s := PackedFloat32Array()                                  # shore
var _w := PackedColorArray()                                    # r g weights of Wood and Clatter, b how lush; N x N
var _p := PackedFloat32Array()                                  # m to the edge of the next path, F x F, at most 2.5
var _step := 0
var _rows_of := {}                                              # chunk -> what things_of says
var _todo: Array = []
var _soil := PackedByteArray()
static var _bodies_read := false
var _row := 0
var _lines: Array = []                                          # points along the paths: [x, z, half the width]
var _n1 := FastNoiseLite.new()
var _n2 := FastNoiseLite.new()
var _n3 := FastNoiseLite.new()
var _n4 := FastNoiseLite.new()
var _always := {}                                               # chunk -> rows set by plan
var _centres: Array = []                                        # kept free: [x, z, r]
var _flat: Array = []                                           # level ground: [x, z, r, height]
var _decor := {}                                                # chunk -> things of no use: hedges, slabs, fallen trunks, the lamp
var _solid := {}                                                # cell of 4 m -> [[x, z, r], ...] of those
var _lamp := Vector3.ZERO

func setup(s: int, data_: RefCounted, picture_: Node = null) -> void:
	seed_ = s; data = data_; pic = picture_; ready_ = false; _step = 0; _row = 0; _h.resize(N * N); _s.resize(N * N); _w.resize(N * N); _p.resize(F * F); _p.fill(2.5)
	_rows_of.clear(); _todo.clear(); _always.clear(); _centres.clear(); _flat.clear(); _lines.clear(); _decor.clear(); _solid.clear(); places.clear(); ponds.clear()
	for q: Array in [[_n1, 0, 0.03], [_n2, 7, 0.09], [_n3, 13, 0.015], [_n4, 29, 0.055]]: q[0].seed = s + q[1]; q[0].frequency = q[2]; q[0].fractal_octaves = 3 if q[0] != _n4 else 2
func _ell(p: Vector2, q: Dictionary) -> float:
	if q.has("ellipse"): var d := p - Vector2(q.ellipse[0], q.ellipse[1]); var r := Vector2(q.radii[0], q.radii[1]); var k := (d / r).length(); return (k - 1.0) * minf(r.x, r.y) if k > 0.01 else -minf(r.x, r.y)
	var a := Vector2(q.capsule[0][0], q.capsule[0][1]); var b := Vector2(q.capsule[1][0], q.capsule[1][1]); return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) - float(q.radius)
func _raw(p: Vector2) -> Array:                                 # [height, metres out to sea, share of Wood, share of Clatter] before places and ponds
	var b := _n1.get_noise_2d(p.x, p.y); var sd := INF; var e := [INF, INF, INF]; var lands: Dictionary = data.lands.lands
	for l in 3: for q: Dictionary in lands[LANDS[l]].shapes: e[l] = minf(e[l], _ell(p, q)); sd = minf(sd, e[l])
	for q: Dictionary in data.lands.sandbars: var d := _ell(p, q); sd = minf(sd, maxf(d * 0.4 + 3.0, 1.2))
	sd += b * 4.0; var tw := smoothstep(4.0, -4.0, e[1] + b * 7.0); var cl := smoothstep(3.0, -4.0, e[2] + b * 6.0) * (1.0 - tw)
	if sd >= 0.0: return [maxf(-5.0, -sd * 0.28 - 0.05), sd, tw, cl]
	var big := _n3.get_noise_2d(p.x, p.y); var roll := _n2.get_noise_2d(p.x, p.y)
	var v := smoothstep(-0.42, 0.42, b * 0.7 + big * 0.5) * 3.999; var st := floorf(v) + smoothstep(0.52, 1.0, fposmod(v, 1.0))        # the Clatter goes up in steps
	var top := (lerpf(0.75, 3.5, smoothstep(-0.38, 0.40, big)) + roll * 0.5) * (1.0 - tw - cl) + (lerpf(1.6, 5.8, smoothstep(-0.4, 0.4, big * 0.6 + b * 0.5)) + roll * 0.8) * tw + (3.0 + st * 2.25 + roll * 0.5) * cl
	return [top * smoothstep(0.0, lerpf(14.0, 7.0, cl), -sd) + 0.35 * smoothstep(-0.5, 4.0, -sd) - 0.05, sd, tw, cl]
func build() -> bool:
	if ready_: return true
	var t := Time.get_ticks_usec()
	match _step:
		0: _plan(); _step += 1
		1:
			while _row < N and Time.get_ticks_usec() - t < 3000: _line(_row); _row += 1
			if _row == N: _row = 0; _step += 1
		2: _fine(_row); _row += 1; if _row == 2: _row = 0; _step += 1
		3:
			while _row < _lines.size() and Time.get_ticks_usec() - t < 3000: _tread(_lines[_row]); _row += 1
			if _row == _lines.size(): _row = 0; _step += 1
		4, 5, 6: _dress(_step - 4); _step += 1
		7: _finds(); _step += 1
		8:                                                       # every chunk's things are thought of now, so that walking costs nothing
			while _row < 256 and Time.get_ticks_usec() - t < 2500: _rows_of[_row] = _scatter(_row); _row += 1
			if _row == 256: _row = 0; _step += 1; _never_without()
		9:
			if pic == null: _step += 1; return false
			if _soil.is_empty(): var w := Image.create_from_data(N, N, false, Image.FORMAT_RGBAF, _w.to_byte_array()); w.resize(F, F, Image.INTERPOLATE_CUBIC); w.convert(Image.FORMAT_RGBA8); _soil = w.get_data(); return false
			while _row < F and Time.get_ticks_usec() - t < 2500:
				for k in range(_row * F, _row * F + F): if _p[k] < 2.49: _soil[k * 4 + 3] = int(clampf((_p[k] + 1.5) * 0.25, 0.0, 1.0) * 255.0)
				_row += 1
			if _row == F: _row = 0; _step += 1; _paint(); _soil = PackedByteArray()
		10:
			if pic: _sheet()
			_step += 1
		11:                                                      # all bodies are read under the cover of the beginning, a few at a time
			if pic == null or _bodies_read: _step += 1; return false
			if _todo.is_empty():
				for k: String in data.items: _todo.append([k, true])
				for k: String in data.things: for s: String in [""] + data.things[k].get("stages", {}).keys() + (["picked", "emptied", "opened", "cracked", "cooking", "growing", "ripe", "caught", "lit"] if not data.things[k].has("stages") else []): _todo.append([k + (":" + s if s else ""), false])
				for k: String in ["hedge", "slab_a", "slab_b", "slab_c", "log_down", "lamp_post"]: _todo.append([k, false])
			while _todo and Time.get_ticks_usec() - t < 3000:
				var q: Array = _todo.pop_back()
				if q[1]: Looks.item(q[0])
				else: Looks.layers(q[0])
			if _todo.is_empty(): _bodies_read = true; _step += 1
		_: ready_ = true; return true
	return false
func _line(j: int) -> void:
	var z := j * 2.0 + 1.0 - HALF
	for i in N:
		var x := i * 2.0 + 1.0 - HALF; var k := i + j * N; var p := Vector2(x, z); var q := _raw(p); var h: float = q[0]; var inland: float = -q[1]
		if inland > 0.0:
			for c: Array in _flat: var d := Vector2(c[0], c[1]).distance_to(p); if d < c[2] + 7.0: h = lerpf(c[3], h, smoothstep(c[2], c[2] + 7.0, d))
			for c: Array in ponds:
				var d := Vector2(c[0], c[1]).distance_to(p); if d < c[2] + 12.0: d += _n2.get_noise_2d(x * 1.3, z * 1.3) * 2.2 - c[2]; h = lerpf(0.34, h, smoothstep(0.8, 10.0, d)); h = lerpf(-0.85, h, smoothstep(-2.0, 0.9, d)); inland = minf(inland, d)
		var lush: float = smoothstep(-0.16, 0.24, _n4.get_noise_2d(x, z)) * (1.0 - 0.72 * q[3]) * (1.0 - 0.25 * q[2]) * smoothstep(1.5, 5.0, inland)
		_h[k] = h; _s[k] = inland; _w[k] = Color(q[2], q[3], lush, 1.0)
func _plan() -> void:                                           # where everything is that every world has
	var r := RandomNumberGenerator.new(); r.seed = hash([seed_, "plan"]); var at := {}; var base := {}
	for k: String in data.lands.places: var q: Dictionary = data.lands.places[k]; var a := r.randf() * TAU; var p := Vector2(q.at[0], q.at[1]); base[k] = p; p += Vector2.from_angle(a) * r.randf() * (5.0 if k not in ["larder", "late_camp"] else 3.0); at[k] = p; _centres.append([p.x, p.y, 12.0 if k == "signal" else float(q.free) + (2.5 if k == "eaves" else 0.5)]); _flat.append([p.x, p.y, float(q.free) * 0.9, maxf(0.7, _raw(p)[0])])
	var s: Dictionary = data.lands.start; var c0 := Vector2(s.at[0], s.at[1]); at.start = c0; _centres.append([c0.x, c0.y, 3.0]); _flat.append([c0.x, c0.y, 4.0, maxf(0.9, _raw(c0)[0])]); places.at = at
	for path: Array in data.lands.paths:
		var l: Array = path.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1]))
		for i in l.size():
			var near := ""; for k: String in base: if base[k].distance_to(l[i]) < 5.0: near = k
			if near == "": l[i] += Vector2(r.randf_range(-2.5, 2.5), r.randf_range(-2.5, 2.5)) if i < l.size() - 1 and i > 0 else Vector2.ZERO
			else: var d: Vector2 = (l[i - 1] - at[near]).normalized(); l[i] = at[near] + d * {"signal": 5.5, "house": 6.0, "cots": 5.0, "eaves": 3.0}.get(near, 4.0)
		for i in l.size() - 1:
			var a: Vector2 = l[maxi(0, i - 1)]; var b: Vector2 = l[i]; var c: Vector2 = l[i + 1]; var d: Vector2 = l[mini(l.size() - 1, i + 2)]; var n := ceili(b.distance_to(c) / 0.8)
			for j in n: var q := b.cubic_interpolate(c, a, d, j / float(n)); q += Vector2(_n1.get_noise_2d(q.x * 1.6, q.y * 1.6), _n1.get_noise_2d(q.y * 1.6 + 50.0, q.x * 1.6)) * 4.0 * minf(1.0, minf(j + i * 99, n - j + (l.size() - 2 - i) * 99) / 8.0); _lines.append([q.x, q.y, 0.62 + 0.4 * _n2.get_noise_2d(q.x * 2.0, q.y * 2.0)])
	_lines.append([at.eaves.x, at.eaves.y, 3.3]); _lines.append([at.cots.x, at.cots.y, 1.5])
	for q: Array in [["honeygrass", 3, 4.2], ["tallowwood", 1, 3.4]]:      # still waters
		var sh: Dictionary = data.lands.lands[q[0]].shapes[0]; var mid := Vector2(sh.ellipse[0], sh.ellipse[1]) if sh.has("ellipse") else Vector2(sh.capsule[0][0], sh.capsule[0][1]).lerp(Vector2(sh.capsule[1][0], sh.capsule[1][1]), 0.5); var made := 0
		for guard in 60:
			if made >= q[1]: break
			var p := mid + Vector2.from_angle(r.randf() * TAU) * r.randf_range(4.0, 38.0 if q[0] == "honeygrass" else 22.0); var rad := float(q[2]) * r.randf_range(0.75, 1.25); var w := _raw(p)
			if w[1] > -15.0 or w[3] > 0.1 or (w[2] > 0.3) != (q[0] == "tallowwood") or p.distance_to(c0) < rad + 9.0: continue
			if not _free(p, rad + 4.0) or _lines.any(func(l: Array) -> bool: return Vector2(l[0], l[1]).distance_to(p) < rad + 4.5) or ponds.any(func(o: Array) -> bool: return Vector2(o[0], o[1]).distance_to(p) < o[2] + rad + 14.0): continue
			ponds.append([p.x, p.y, rad]); made += 1
func _fine(i: int) -> void:                                     # 2 m to 1 m, smoothly
	var a: Array = [["_h", _h], ["_s", _s]][i]; var im := Image.create_from_data(N, N, false, Image.FORMAT_RF, a[1].to_byte_array()); im.resize(F, F, Image.INTERPOLATE_CUBIC); set(a[0], im.get_data().to_float32_array())
func _tread(q: Array) -> void:                                  # one point of a path: how far is its edge, and the ground a little lower
	var x0 := int(q[0] + HALF); var z0 := int(q[1] + HALF); var n := 3 + int(q[2])
	for z in range(maxi(0, z0 - n), mini(F - 1, z0 + n + 1)): for x in range(maxi(0, x0 - n), mini(F - 1, x0 + n + 1)):
		var a: float = x + 0.5 - HALF - q[0]; var b: float = z + 0.5 - HALF - q[1]; var d: float = sqrt(a * a + b * b) - q[2]; var k := x + z * F; if d < _p[k]: _h[k] -= 0.13 * (smoothstep(0.6, -0.5, d) - smoothstep(0.6, -0.5, _p[k])); _p[k] = d
func _stand(kind: String, p: Vector2, turn: float, size: float, tall: float, rounds: Array) -> void:      # something nobody can use; rounds [[dx, dz, r], ...] where one cannot walk
	var t := Thing.new(); t.chunk = World.chunk_at(p.x, p.y); t.kind = kind; t.turn = turn; t.size = size; t.p = _v3(p); t.def = {"tall": tall, "solid": 0.0, "size": 2.0, "base": kind}
	if not _decor.has(t.chunk): _decor[t.chunk] = []
	_decor[t.chunk].append(t); t.id = -(t.chunk * 64 + _decor[t.chunk].size())
	for c: Array in rounds:
		var v := Vector2(c[0], c[1]).rotated(-turn) * size + p; var r: float = c[2] * size; _centres.append([v.x, v.y, r + 0.2])
		for z in range(floori((v.y - r) / 4.0), floori((v.y + r) / 4.0) + 1): for x in range(floori((v.x - r) / 4.0), floori((v.x + r) / 4.0) + 1): var i := Vector2i(x, z); if not _solid.has(i): _solid[i] = []
		for z in range(floori((v.y - r) / 4.0), floori((v.y + r) / 4.0) + 1): for x in range(floori((v.x - r) / 4.0), floori((v.x + r) / 4.0) + 1): _solid[Vector2i(x, z)].append([v.x, v.y, r])
func _dress(part: int) -> void:
	var r := RandomNumberGenerator.new(); r.seed = hash([seed_, "dress", part]); var at: Dictionary = places.at
	if part == 0:                                                # slabs of the Clatter
		var made := 0
		for guard in 140:
			if made >= 17: break
			var p := Vector2(40, 8).lerp(Vector2(66, -34), r.randf()) + Vector2.from_angle(r.randf() * TAU) * r.randf_range(0.0, 24.0); var k := made % 3; var size := r.randf_range(0.9, 1.35)
			if land_at(p.x, p.y) != "clatter" or shore(p.x, p.y) < 4.0 or path_at(p.x, p.y) > 0.0 or not _free(p, 3.4 + 2.2 * size): continue
			_stand(["slab_a", "slab_b", "slab_c"][k], p, r.randf_range(-0.7, 0.7), size, [1.7, 3.2, 0.7][k], [[[0.0, 0.0, 1.25], [1.1, 0.5, 0.9], [-0.9, 0.0, 0.9]], [[0.0, 0.0, 0.75], [0.6, 0.3, 0.5]], [[0.0, 0.0, 0.8]]][k]); made += 1
	elif part == 1:                                              # hedges in the meadow: short rows that bend with the hill; fallen trunks in the Wood
		var made := 0
		for guard in 60:
			if made >= 7: break
			var p: Vector2 = Vector2(0, 22) + Vector2.from_angle(r.randf() * TAU) * r.randf_range(10.0, 44.0); var a := r.randf() * PI; var bend := r.randf_range(-0.16, 0.16); var n := r.randi_range(3, 6); var l := []; var ok := true
			for i in n: l.append([p, a]); ok = ok and land_at(p.x, p.y) == "honeygrass" and shore(p.x, p.y) > 5.0 and path_at(p.x, p.y) <= 0.0 and _free(p, 3.0); a += bend; p += Vector2.from_angle(a) * 2.5
			if not ok or p.distance_to(at.start) < 9.0: continue
			for q: Array in l: _stand("hedge", q[0], -q[1], r.randf_range(0.95, 1.12), 1.0, [[-0.85, 0.0, 0.42], [0.0, 0.0, 0.46], [0.85, 0.0, 0.42]])
			made += 1
	else:
		var made := 0
		for guard in 60:
			if made >= 8: break
			var p := Vector2(4, -22).lerp(Vector2(-4, -60), r.randf()) + Vector2.from_angle(r.randf() * TAU) * r.randf_range(3.0, 24.0)
			if land_at(p.x, p.y) != "tallowwood" or shore(p.x, p.y) < 3.0 or path_at(p.x, p.y) > 0.0 or _p[_at(p.x, p.y)] < 2.0 or not _free(p, 3.0): continue
			_stand("log_down", p, r.randf() * TAU, r.randf_range(0.95, 1.3), 0.7, [[-1.2, 0.0, 0.30], [-0.4, 0.0, 0.32], [0.4, 0.0, 0.32], [1.1, 0.0, 0.28]]); made += 1
		_stand("lamp_post", at.eaves, r.randf() * TAU, 1.0, 3.8, [[0.0, 0.0, 0.3]]); _lamp = _v3(at.eaves) + Vector3(0, 3.3, 0)
func _finds() -> void:                                          # things of every world: places, the first finds
	var r := RandomNumberGenerator.new(); r.seed = hash([seed_, "finds"]); var at: Dictionary = places.at; places.erase("at")
	var put := func(kind: String, p: Vector2, turn: float, size := 1.0) -> void:
		var c := World.chunk_at(p.x, p.y); if not _always.has(c): _always[c] = []
		_always[c].append([kind, p.x, p.y, turn, size])
	for k: String in ["signal", "house", "late_camp", "larder"]: var t := r.randf_range(-0.5, 0.5); put.call(k, at[k], t); places[k] = [_v3(at[k]), t]
	for i in 5: var a := i * TAU / 5.0 + r.randf() * 0.2; var p: Vector2 = at.cots + Vector2.from_angle(a) * 3.4; put.call("cot", p, -a + PI / 2); places["cot%d" % (i + 1)] = [_v3(p), -a + PI / 2]
	var w := r.randf_range(-0.2, 0.2)
	for i in 4: var a := PI / 4 + i * PI / 2 + w; var p: Vector2 = at.eaves + Vector2.from_angle(a) * 9.0; put.call(["roof_captain", "roof_sevens", "roof_hush", "roof_mark"][i], p, -a - PI / 2); places[["captain", "sevens", "hush", "mark"][i]] = [_v3(at.eaves + Vector2.from_angle(a) * 5.4), 0.0]
	for k: String in data.lands.places: if not places.has(k): places[k] = [_v3(at[k]), 0.0]
	var s: Dictionary = data.lands.start; var c0: Vector2 = at.start; places.start = [_v3(c0), 0.0]
	var first: Dictionary = s.always.duplicate(); first.root_top = maxi(2, int(first.get("root_top", 0)))
	for kind: String in first: for i in int(first[kind]):
		for guard in 20:
			var p := c0 + Vector2.from_angle(r.randf() * TAU) * r.randf_range(3.2 if kind != "tuliptree" else 8.0, 13.0 if kind != "tuliptree" else 17.0); if guard < 19 and (not _room(p, 1.3, _always.get(World.chunk_at(p.x, p.y), [])) or not _free(p, 0.3) or shore(p.x, p.y) < 1.5 or _p[_at(p.x, p.y)] < 0.5): continue
			put.call(data.first(kind, 0.5), p, r.randf() * TAU, r.randf_range(0.9, 1.1)); break
	for l: String in LANDS: for kind: String in data.lands.lands[l].get("one", {}):
		for guard in 60: var q: Dictionary = data.lands.lands[l].shapes[0]; var a: Variant = q.get("ellipse", q.get("capsule", [[0, 0]])[0]); var p := Vector2(a[0], a[1]) + Vector2.from_angle(r.randf() * TAU) * r.randf_range(12.0, 38.0); if (land_at(p.x, p.y) == l or guard > 50 and land_at(p.x, p.y) != "") and shore(p.x, p.y) > 6.0 and _free(p, 3.0) and _p[_at(p.x, p.y)] > 2.2: put.call(data.first(kind, 0.1), p, r.randf() * TAU); _centres.append([p.x, p.y, 3.5]); break
func _v3(p: Vector2) -> Vector3: return Vector3(p.x, height_at(p.x, p.y), p.y)
func _free(p: Vector2, r: float) -> bool:
	for c: Array in _centres: var x: float = c[0] - p.x; var z: float = c[1] - p.y; var l: float = c[2] + r; if x * x + z * z < l * l: return false
	return true
func _room(p: Vector2, r: float, rows: Array) -> bool:
	for q: Array in rows: var x: float = q[1] - p.x; var z: float = q[2] - p.y; if x * x + z * z < r * r: return false
	return true
func _at(x: float, z: float) -> int: return clampi(int(x + HALF), 0, F - 1) + clampi(int(z + HALF), 0, F - 1) * F
func _mix(l: PackedFloat32Array, x: float, z: float) -> float:
	var a := clampf(x + HALF - 0.5, 0.0, F - 1.001); var b := clampf(z + HALF - 0.5, 0.0, F - 1.001); var i := int(a); var j := int(b); var k := i + j * F; var f := a - i; return lerpf(lerpf(l[k], l[k + 1], f), lerpf(l[k + F], l[k + F + 1], f), b - j)
func height_at(x: float, z: float) -> float:
	if x > 200.0: return below.height_at(x, z) if below else -5.0
	return _mix(_h, x, z)
func shore(x: float, z: float) -> float: return 5.0 if x > 200.0 else _mix(_s, x, z)
func path_at(x: float, z: float) -> float: return 0.0 if x > 200.0 else smoothstep(0.35, -0.25, _mix(_p, x, z))
func walk_at(x: float, z: float) -> bool:
	if x > 200.0: return below.walk_at(x, z) if below else false
	if _mix(_h, x, z) < -0.25: return false
	for c: Array in _solid.get(Vector2i(floori(x / 4.0), floori(z / 4.0)), []): var a: float = c[0] - x; var b: float = c[1] - z; if a * a + b * b < c[2] * c[2]: return false
	return true
func _share(x: float, z: float) -> Color: return _w[clampi(int((x + HALF) * 0.5), 0, N - 1) + clampi(int((z + HALF) * 0.5), 0, N - 1) * N]
func land_at(x: float, z: float) -> String:
	if x > 200.0: return "below"
	if height_at(x, z) < 0.02: return ""
	var c := _share(x, z); return LANDS[1] if c.r > 0.5 else LANDS[2] if c.g > 0.5 else LANDS[0]
func start() -> Vector3: return places.start[0]
func lights() -> Array: return [[_lamp, 7.0]] if ready_ and world and world.time and world.time.part(world.clock) == "dusk" and _lamp != Vector3.ZERO else []
func _in(x: float) -> float: var h := World.C * 0.5 - 0.1; return -2.0 * h - x if x < -h else 2.0 * h - x if x > h else x
const WIDE := {"tuliptree": 2.3, "wrackpine": 2.0, "boulder": 2.3, "berry_bush": 1.9, "clinker_heap": 3.0}
func things_of(c: int) -> Array:
	if c >= World.SIDE * World.SIDE: return below.things_of(c) if below else []
	return _rows_of.get(c, [])
func _never_without() -> void:                                  # what chance left out of a world is added behind the others
	var n := {}; var r := RandomNumberGenerator.new(); r.seed = hash([seed_, "never without"]); for c: int in _rows_of: for q: Array in _rows_of[c]: var b: String = q[0].get_slice(":", 0); n[b] = n.get(b, 0) + 1
	for need: Array in [["clinker_heap", 2, "clatter"], ["hopkin_hole", 4, "honeygrass"], ["mushroom_ring", 4, "tallowwood"], ["salt_crust", 2, "clatter"], ["root_top", 5, "honeygrass"], ["boulder", 6, "clatter"]]:
		for guard in 200:
			if n.get(need[0], 0) >= need[1]: break
			var p := Vector2(r.randf_range(-70, 90), r.randf_range(-85, 72)); if land_at(p.x, p.y) != need[2] or shore(p.x, p.y) < 3.0 or _p[_at(p.x, p.y)] < 1.5 or not _free(p, 1.0) or p.distance_to(Vector2(places.start[0].x, places.start[0].z)) < 22.0: continue
			var c := World.chunk_at(p.x, p.y); if _room(p, 2.2, _rows_of[c]): _rows_of[c].append([data.first(need[0], 0.3), p.x, p.y, r.randf() * TAU, 1.0]); n[need[0]] = n.get(need[0], 0) + 1
func _scatter(c: int) -> Array:
	var o: Array = _always.get(c, []).duplicate(); var m := World.middle(c); if absf(m.x) > 112.0 or absf(m.y) > 112.0: return o
	var r := RandomNumberGenerator.new(); r.seed = hash([seed_, c]); var s: Dictionary = data.lands.start; var c0 := Vector2(s.at[0], s.at[1]); var a := World.C * World.C / 1000.0
	for li in 3:
		var l: Dictionary = data.lands.lands[LANDS[li]]
		for kind: String in l.per_1000:
			var want := float(l.per_1000[kind]) * a; var clump := int(l.clump.get(kind, 1)); var groups := int(want / clump + r.randf()); var wide: float = WIDE.get(kind, 1.0); var off := 1.5 if wide > 2.0 else 0.6
			for g in groups:
				var mid := m + Vector2(r.randf() - 0.5, r.randf() - 0.5) * World.C
				for i in clump:
					var turn := r.randf() * TAU; var x := r.randf(); var size := lerpf(0.85, 1.15, r.randf())
					for guard in 5:
						var p := mid + Vector2.from_angle(r.randf() * TAU) * r.randf_range(0.0 if guard == 0 and i == 0 else 0.9, 0.01 if guard == 0 and i == 0 else 3.4); p = m + Vector2(_in(p.x - m.x), _in(p.y - m.y)); var w := _share(p.x, p.y)
						if r.randf() > [1.0 - w.r - w.g, w.r, w.g][li]: break                # another land's ground
						if _p[_at(p.x, p.y)] < off or shore(p.x, p.y) < 2.0 or not _room(p, wide, o) or not _free(p, 0.5) or (p.distance_to(c0) < float(s.radius) and kind in s.never): continue
						o.append([data.first(kind, x), p.x, p.y, turn, size]); break
	return o

# ------------------------------------------------------------------ the picture
var _ground: MultiMeshInstance3D
var _water: MultiMeshInstance3D
var _keys := {}                                                 # key -> {node, sun, hole, q, ids {thing id: numbers}, at {id: number in node}, sat, dirty}
var _has := {}                                                  # thing id -> [keys]
var _big := {}                                                  # thing id -> [x, z, half its width, height]
var _seen := {}                                                 # chunk -> true
var _shakes := {}                                               # thing id -> [dx, dz, strong, t]
var _lean := {}                                                 # thing id -> way it gives
var _bits: Array = []                                           # falls and flights
var _spare := {}                                                # key -> [nodes that are free]
var _cells := {}                                                # Vector2i -> {kind: numbers} undergrowth
var _green := {}                                                # kind -> node
var _greens: Array = []                                         # cells in the picture now
var _cut := {}                                                  # thing id -> true: stands between the eye and him
var _view := [Vector2(1e9, 0), 0.0, 0.0]
var _glow := 0
var _hour := -99.0
var _soils: Array = []
var focus := Vector3.ZERO
const UNDER := ["drift", "drift2", "fern", "hosta", "star", "coral", "reeds", "pads"]
func _paint() -> void:
	var h := Image.create_from_data(F, F, false, Image.FORMAT_RF, _h.to_byte_array()); h.convert(Image.FORMAT_RH)
	pic.maps(ImageTexture.create_from_image(h), ImageTexture.create_from_image(Image.create_from_data(F, F, false, Image.FORMAT_RGBA8, _soil))); clear()
func _sheet() -> void:
	if _soils.is_empty():
		for part: String in ["day", "dusk", "night"]:
			var l := []; for k: String in LANDS: for c: String in data.lands.lands[k].ground[part]: l.append(pic.lin(c))
			l.append(pic.lin(data.lands.lands.honeygrass.ground.path)); _soils.append(l)
	_hour = -99.0; if _ground: return
	_ground = pic.put(_rings(), M.one(Transform3D()), "ground"); var q := PlaneMesh.new(); q.size = Vector2(300, 300); q.subdivide_width = 11; q.subdivide_depth = 11; _water = pic.put(q, M.one(Transform3D()), "water")
	for k: String in UNDER: _green[k] = pic.put(M.get_("country/mesh/" + k, _fine_of(k, pic.tier)), PackedFloat32Array(), "thing")
	pic.tiered.connect(_tier)
func _rings() -> ArrayMesh:                                      # fine in the middle, coarser outside, without cracks: [half its width, side of a square]
	var pts: Array[Vector3] = []; var ix := PackedInt32Array(); var at := {}
	var p := func(x: float, z: float) -> int:
		var k := Vector2(x, z); if not at.has(k): at[k] = at.size(); pts.append(Vector3(x, 0, z))
		return at[k]
	var was := 0.0
	for r: Array in [[16.0, 1.0], [36.0, 2.0], [76.0, 4.0]]:
		var s: float = r[1]; var n := int(r[0] * 2.0 / s)
		for j in n: for i in n:
			var x: float = i * s - r[0]; var z: float = j * s - r[0]; if x >= -was and x < was and z >= -was and z < was: continue
			var c := [[x, z], [x + s, z], [x + s, z + s], [x, z + s]]; var l := []
			for e in 4:
				var a: Array = c[e]; var b: Array = c[(e + 1) % 4]; l.append(p.call(a[0], a[1])); var mx: float = (a[0] + b[0]) * 0.5; var mz: float = (a[1] + b[1]) * 0.5
				if was > 0.0 and ((absf(mx) == was and absf(mz) < was) or (absf(mz) == was and absf(mx) < was)): l.append(p.call(mx, mz))
			if l.size() == 4: ix.append_array([l[0], l[1], l[2], l[0], l[2], l[3]])
			else: var m: int = p.call(x + s * 0.5, z + s * 0.5); for e in l.size(): ix.append_array([m, l[e], l[(e + 1) % l.size()]])
		was = r[0]
	var q := []; q.resize(Mesh.ARRAY_MAX); q[Mesh.ARRAY_VERTEX] = PackedVector3Array(pts); q[Mesh.ARRAY_INDEX] = ix; var o := ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q); return o
func _fine_of(k: String, t: int) -> int: return 1 if t == 2 or t == 1 and k in ["fern", "hosta"] else 0
func _tier(t: int) -> void:
	_greens = []
	for k: String in _green: _green[k].multimesh.mesh = M.get_("country/mesh/" + k, _fine_of(k, t))
	for k: String in _keys: _keys[k].node.multimesh.mesh = _shape(_keys[k].q)
	_view[0] = Vector2(1e9, 0)
func _shape(q: Dictionary) -> Mesh: return q.far if q.get("far") and (pic.tier == 2 or pic.tier == 1 and q.has("warm")) else q.mesh
func clear() -> void:                                          # another world
	for k: String in _keys: for n: String in ["node", "sun", "hole"]: if _keys[k][n]: pic.drop(_keys[k][n])
	_keys.clear(); _has.clear(); _big.clear(); _seen.clear(); _shakes.clear(); _lean.clear(); _cells.clear(); _greens = []; _cut.clear(); _glow = 0; _view[0] = Vector2(1e9, 0)
var _stood := Vector3.INF
var _hurry := 0
static var _offs: Array[Vector2] = []
static func _near_first() -> Array[Vector2]:                     # the chunks round the player, the nearest first
	if _offs.is_empty():
		for dz: float in STEPS: for dx: float in STEPS: _offs.append(Vector2(dx, dz))
		_offs.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.length_squared() < b.length_squared())
	return _offs
func around(f: Vector3, dt: float) -> void:
	if pic == null or not ready_ or _ground == null: return
	focus = f; var up := f.x < 200.0; if _ground.visible != up: for n: Node3D in [_ground, _water] + _green.values(): pic.show_(n, up)
	_ground.position = Vector3(roundf(f.x * 0.25) * 4.0 + 0.5, 0, roundf(f.z * 0.25) * 4.0 + 0.5); _water.position = Vector3(roundf(f.x / 25.0) * 25.0, 0, roundf(f.z / 25.0) * 25.0); pic.feet = f
	var t := Time.get_ticks_usec(); var want := {}; var old := _seen.keys(); var far := f.distance_to(_stood) > 15.0; _stood = f; if far: _hurry = 12
	var long := 1500 if _hurry <= 0 else 9000; _hurry -= 1          # somebody was set down elsewhere: behind the short dark there is more time
	for o: Vector2 in _near_first(): want[World.chunk_at(f.x + o.x, f.z + o.y) if up else World.chunk_at(maxf(200.0, f.x + o.x), f.z + o.y)] = true
	var one := true; for c: int in want: if not _seen.has(c) and (one or Time.get_ticks_usec() - t < long): one = false; _seen[c] = true; for th: Object in world.chunk(c) + _decor.get(c, []): show_(th, false)
	for c: int in old: if not want.has(c) and World.middle(c).distance_to(Vector2(f.x, f.z)) > NEAR + 24.0 and Time.get_ticks_usec() - t < 1500: _seen.erase(c); for th: Object in world.chunk(c) + _decor.get(c, []): _off(th.id)
	_look(t)
	for k: String in _keys: if _keys[k].dirty and Time.get_ticks_usec() - t < long + 1000: _fill(_keys[k])
	_move(dt); _colours(dt)
func _look(t: int) -> void:                                     # what of all this is in the picture
	var at: Vector2 = pic._c; var way: Vector2 = pic._f; if at.distance_to(_view[0]) > 1.0 or absf(way.angle_to(Vector2.from_angle(_view[1]))) > 0.05 or absf(pic.size.x - _view[2]) > 1.0: _view = [at, way.angle(), float(pic.size.x)]; for k: String in _keys: _keys[k].dirty = true
	var cut := {}; var b := Vector2(focus.x, focus.z); var d := at - b; var l := d.length(); d /= maxf(l, 0.1)
	for i: int in _big:
		var q: Array = _big[i]; if q[3] < 2.0: continue
		var x: float = q[0] - b.x; var z: float = q[1] - b.y; var on := x * d.x + z * d.y; if on < 0.15 or on > l: continue
		if absf(x * d.y - z * d.x) < q[2] + 0.55 and on - q[2] * 0.5 < q[3] * 0.95: cut[i] = true
	if cut.hash() != _cut.hash(): for i: int in cut: if not _cut.has(i): for k: String in _has.get(i, []): _keys[k].dirty = true
	if cut.hash() != _cut.hash(): for i: int in _cut: if not cut.has(i): for k: String in _has.get(i, []): _keys[k].dirty = true
	_cut = cut
	if focus.x > 200.0: return
	var now := []; var late := false; var c := Vector2i(floori(focus.x / G), floori(focus.z / G)); var todo := []
	for j in range(-7, 8): for i in range(-7, 8):
		var q := c + Vector2i(i, j); if not pic.sees((q.x + 0.5) * G, (q.y + 0.5) * G, G * 0.75): continue
		if _cells.has(q): now.append(Vector3i(q.x, q.y, _thin(q)))
		else: todo.append(q)
	todo.sort_custom(func(u: Vector2i, v: Vector2i) -> bool: return (u - c).length_squared() < (v - c).length_squared())
	for q: Vector2i in todo:
		if Time.get_ticks_usec() - t < 2000: _cells[q] = _grow(q); now.append(Vector3i(q.x, q.y, _thin(q)))
		else: late = true; break
	_late = late; if now != _greens:
		_greens = now
		for k: String in UNDER:
			var buf := PackedFloat32Array(); for w: Vector3i in now:
				var o: Dictionary = _cells[Vector2i(w.x, w.y)]; if o.has(k): buf.append_array(o.get(k + "~", o[k]) if w.z else o[k])
			pic.set_buf(_green[k], buf)
	if _cells.size() > 320: for q: Vector2i in _cells.keys(): if (q - c).length_squared() > 130: _cells.erase(q)
func _thin(q: Vector2i) -> int: return int(pic.tier > 0 and Vector2((q.x + 0.5) * G - focus.x, (q.y + 0.5) * G - focus.z).length() > 11.0)     # far off every second tuft does
var _late := true
var _airs := {}
func _grow(q: Vector2i) -> Dictionary:                          # the undergrowth of one piece: soft grass in drifts, ferns under trees, stones and stars on the height, reeds at the water
	var o := {}; var x0 := q.x * G; var z0 := q.y * G; var mid := Vector2(x0 + G * 0.5, z0 + G * 0.5); if absf(mid.x) > 108.0 or absf(mid.y) > 108.0: return o
	var r := RandomNumberGenerator.new(); r.seed = hash([seed_, q, 3]); var keep := []; var pond := INF
	for t: Object in world.near(Vector3(mid.x, 0, mid.y), G * 0.75 + 2.5): if not t.d.has("s"): keep.append([t.p.x, t.p.z, (0.30 if t.def.tall > 2.0 else 0.34) + float(t.def.get("size", 0.5)) * 0.5 * (0.55 if t.def.tall > 2.0 else 1.0)])
	for c: Array in _centres: if c[2] < 3.0 and Vector2(c[0], c[1]).distance_to(mid) < G + 2.0: keep.append([c[0], c[1], c[2] - 0.15])
	for c: Array in ponds: pond = minf(pond, Vector2(c[0], c[1]).distance_to(mid) - c[2])
	for i in 121:
		var x := x0 + ((i % 11) + r.randf()) * G / 11.0; var z := z0 + (i / 11 + r.randf()) * G / 11.0; var u := r.randf(); var v := r.randf(); var turn := r.randf() * TAU; var s := r.randf_range(0.8, 1.25); var w := _share(x, z); var at := _at(x, z); var sh := _s[at]
		if sh < 1.7:
			if pond > 7.0: continue
			if sh > -0.35 and sh < 0.95 and u < 0.24: _add(o, "reeds", x, z, turn, s, Color(1, 1, 1), 0.0, u)
			elif sh < -1.0 and u < 0.10: _add(o, "pads", x, z, turn, s, Color.WHITE, 0.0, u, 0.0)
			continue
		if _p[at] < 0.18 + 0.3 * v: continue
		var ok := true; for k: Array in keep: var a: float = k[0] - x; var b: float = k[1] - z; if a * a + b * b < k[2] * k[2]: ok = false; break
		if not ok: continue
		var lush := w.b + (_n2.get_noise_2d(x * 2.0, z * 2.0)) * 0.5; var edge: float = smoothstep(0.2, 1.4, _p[at])
		if w.g > 0.5:
			var rich := smoothstep(0.02, 0.30, _n4.get_noise_2d(x * 1.5 - 90.0, z * 1.5)); u += (1.0 - rich) * 0.10 * float(u < 0.095)
			if u < 0.034: _add(o, "star", x, z, turn, s * 1.25, Color(1, 1, 1), 0.0, v)
			elif u < 0.062: _add(o, "coral", x, z, turn, s, Color(1, 1, 1), 0.0, v)
			elif u < 0.074: pass
			elif u < 0.095: pass
			elif u < 0.095 + 0.7 * smoothstep(0.16, 0.34, lush): _add(o, "drift", x, z, turn, s * 0.72, Color(1.18, 0.90, 0.72), 0.0, v)
		elif w.r > 0.5:
			if u < 0.032 * edge + 0.04 * smoothstep(0.3, 0.9, lush): _add(o, "fern", x, z, turn, s * 1.05, Color(1, 1, 1), 0.0, v)
			elif u < 0.095 and lush > 0.5: _add(o, "hosta", x, z, turn, s * 0.9, Color(0.92, 1.0, 1.04), 0.0, v)
			elif u < 0.10 + 0.62 * smoothstep(0.42, 0.62, lush): _add(o, "drift", x, z, turn, s * 0.95, Color(0.80, 0.98, 1.0).lerp(Color(1.05, 1.0, 0.8), v * 0.5), 0.0, v)
		else:
			var gold := clampf(_n4.get_noise_2d(x + 70.0, z * 1.4) * 1.6 + 0.45, 0.0, 1.0)
			if u < 0.015 + 0.95 * smoothstep(0.42, 0.62, lush) * lerpf(0.5, 1.0, edge): _add(o, "drift2" if v < 0.30 + 0.25 * gold else "drift", x, z, turn, s * lerpf(0.72, 1.12, smoothstep(0.3, 0.9, lush)), Color(0.72, 1.0, 0.74).lerp(Color(1.16, 1.0, 0.72), gold), 0.0, v)
	if pic and pic.tier > 0: for k: String in ["drift", "drift2"]: if o.has(k):
		var all: PackedFloat32Array = o[k]; var few := PackedFloat32Array(); for i in all.size() / 20: if i % 2: few.append_array(all.slice(i * 20, i * 20 + 20))
		o[k + "~"] = few
	return o
func _add(o: Dictionary, k: String, x: float, z: float, turn: float, s: float, c: Color, warm: float, n: float, y := -99.0) -> void:
	if not o.has(k): o[k] = PackedFloat32Array()
	o[k].append_array(M.one(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3(s, s, s)), Vector3(x, _mix(_h, x, z) - 0.02 if y < -90.0 else y, z)), c, Color(n, 0, 0, warm)))
func _colours(dt: float) -> void:                                # the air and ground of the land one is in, by the hour
	var l := land_at(focus.x, focus.z)
	if l in LANDS:
		if not _airs.has(l): var q: Dictionary = data.lands.lands[l]; var c: Vector3 = pic.lin(q.light); _airs[l] = [c / maxf(0.1, c.dot(Vector3(0.3, 0.55, 0.15))), pic.L(q.fog, 0.85)]
		pic.land(_airs[l][0], _airs[l][1], dt)
	var h: float = pic.night * 2.0 + pic.dusk; if absf(h - _hour) < 0.01 or _soils.is_empty(): return
	_hour = h; var cols := PackedVector3Array(); for i in 10: cols.append((_soils[0][i] as Vector3).lerp(_soils[1][i] if i < 9 else _soils[0][i], pic.dusk * 0.45).lerp(_soils[2][i] if i < 9 else _soils[0][i] * 0.8, pic.night * 0.5) * 0.66)
	var g: ShaderMaterial = pic.material("ground"); g.set_shader_parameter("path", cols[9]); cols.resize(9); g.set_shader_parameter("soil", cols)
func full() -> bool:                                          # everything near is drawn (for the cover of a beginning)
	if pic == null: return true
	if not ready_ or _late: return false
	for dz: float in STEPS: for dx: float in STEPS: if not _seen.has(World.chunk_at(focus.x + dx, focus.z + dz)): return false
	return _keys.values().all(func(k: Dictionary) -> bool: return not k.dirty)
func _off(i: int) -> void:
	for k: String in _has.get(i, []): _keys[k].ids.erase(i); _keys[k].dirty = true
	_has.erase(i); _shakes.erase(i); _big.erase(i)
func _layers(t: Object) -> Array:
	var l: Array = [] if t.gone else Looks.layers(t.kind); if t.d.has("b") and not t.gone: l = l + [Looks.flames(t.kind)]
	return l.map(func(q: Dictionary) -> Dictionary: return q.vary[absi(t.id) % q.vary.size()] if q.has("vary") else q)
func _key(q: Dictionary) -> Dictionary:
	if not _keys.has(q.key): _keys[q.key] = {"node": pic.put(_shape(q), PackedFloat32Array(), "thing"), "sun": pic.put_sun(q.coarse, PackedFloat32Array()) if q.coarse else null, "hole": null, "q": q, "ids": {}, "at": {}, "sat": {}, "dirty": true}
	return _keys[q.key]
func show_(t: Object, now := true) -> void:
	if pic == null or not _seen.has(t.chunk): return
	var was: Array = _has.get(t.id, []); _off(t.id); var names := []
	for q: Dictionary in _layers(t): var k := _key(q); k.ids[t.id] = _rows(t, q); k.dirty = true; names.append(q.key)
	if names: _has[t.id] = names; _big[t.id] = [t.p.x, t.p.z, maxf(float(t.def.get("size", 0.5)) * 0.6, {"tuliptree": 1.5, "wrackpine": 1.4}.get(t.def.get("base", ""), 0.0) * clampf(t.def.tall / 5.0, 0.2, 1.3)) * t.size, t.def.tall * t.size]
	else: _lean.erase(t.id)
	if now: for k: String in was + names: if _keys[k].dirty: _fill(_keys[k])
	if now and not t.wild and t.def.get("from", "") == "built": for z in [-1.2, 1.2]: for x in [-1.2, 1.2]: _cells.erase(Vector2i(floori((t.p.x + x) / G), floori((t.p.z + z) / G)))
func _xf(p: Vector3, turn: float, size: float, q: Dictionary) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size * q.size), p + Vector3(0, q.lift * size - 0.02, 0))
func _rows(t: Object, q: Dictionary) -> PackedFloat32Array:
	var h := float(hash(t.id) & 255) / 255.0; var c: Color = q.tint; var tint := Color(c.r * (0.94 + 0.12 * h), c.g, c.b * (1.06 - 0.12 * h), c.a); var warm := 0.0; var x := _xf(t.p, t.turn, t.size, q)
	if q.has("warm"): var w := _share(t.p.x, t.p.z); var g := float(hash(t.id * 7) & 255) / 255.0; warm = lerpf(-0.25, 0.80, g * g) if w.r < 0.5 and w.g < 0.5 else (-0.65 + 0.9 * g if g < 0.80 else 0.95) if w.r >= 0.5 else lerpf(0.5, 1.0, g)
	if _lean.has(t.id) and t.def.get("falls", false): var all: float = t.def.get("life", 1.0); x.basis = Basis(_lean[t.id], 0.13 * smoothstep(0.55, 0.05, t.life / maxf(1.0, all))) * x.basis
	var k := Color(h, 0.16 if t.id == _glow else 0.0, 0.62 if t.d.has("b") and q.key != "flame" else 0.0, warm)
	if not q.has("at"): return M.one(x, tint, k)
	var o := PackedFloat32Array(); for f: Array in q.at: o.append_array(M.one(Transform3D(Basis(Vector3.UP, h * 6.0 + f[0].x * 5.0).scaled(Vector3.ONE * f[1] * t.size), x * f[0]), tint, k))
	return o
func _fill(k: Dictionary) -> void:                              # only what is in the picture, and for the sun what can throw a shadow into it
	var a := PackedFloat32Array(); var b := PackedFloat32Array(); var c := PackedFloat32Array(); k.at = {}; k.sat = {}
	for id: int in k.ids:
		var r: PackedFloat32Array = k.ids[id]; var q: Array = _big.get(id, [r[3], r[11], 1.0, 1.0]); var m: float = 1.5 + q[2] + q[3] * 0.75
		if k.sun and pic.sees(q[0], q[1], m + 1.0 + q[3] * 1.3): k.sat[id] = b.size() / 20; b.append_array(r)
		if not pic.sees(q[0], q[1], m): continue
		if _cut.has(id): c.append_array(r)
		else: k.at[id] = a.size() / 20; a.append_array(r)
	pic.set_buf(k.node, a); if k.sun: pic.set_buf(k.sun, b)
	if not c.is_empty() and k.hole == null: k.hole = pic.put(k.q.mesh, c, "hole")
	elif k.hole: pic.set_buf(k.hole, c)
	k.dirty = false
func _each(id: int, f: Callable) -> void:                      # f(multimesh, number, row) for every layer of a thing, and the sun's twin
	for k: String in _has.get(id, []):
		var q: Dictionary = _keys[k]; var r: PackedFloat32Array = q.ids[id]; if r.size() != 20: continue
		if q.at.has(id): f.call(q.node.multimesh, q.at[id], r)
		if q.sun and q.sat.has(id): f.call(q.sun.multimesh, q.sat[id], r)
func glow(t: Object) -> void:
	var i: int = t.id if t else 0; if i == _glow: return
	var old := _glow; _glow = i
	for id: int in [old, i]: if id: for k: String in _has.get(id, []): _keys[k].ids[id][17] = 0.16 if id == i else 0.0
	for id: int in [old, i]: if id: _each(id, func(m: MultiMesh, n: int, b: PackedFloat32Array) -> void: m.set_instance_custom_data(n, Color(b[16], b[17], b[18], b[19])))
func shake(t: Object, dx: float, dz: float, strong := 1.0) -> void:
	if t == null or not _has.has(t.id): return
	_shakes[t.id] = [dx, dz, strong, 0.0]; if t.def.get("falls", false): _lean[t.id] = Vector3(dz, 0, -dx).normalized() if absf(dx) + absf(dz) > 0.01 else Vector3.RIGHT; if strong > 0.6: pop(t.p + Vector3(dx, t.def.tall * 0.55 * t.size, dz), 3, "9ccc4c" if t.def.get("base", "") == "tuliptree" else "3f9a80", "leaf")
func fall(kind: String, p: Vector3, turn: float, size: float, dx: float, dz: float) -> void:
	var tall := float(data.thing(kind).get("tall", 4.0)) * size
	for q: Dictionary in Looks.layers(kind): _bits.append({"node": _take(q), "q": q, "p": p, "turn": turn, "size": size, "d": Vector3(dx, 0, dz).normalized(), "t": 0.0, "fall": true, "tall": tall, "green": "9ccc4c" if kind.begins_with("tulip") else "3f9a80", "on": height_at(p.x + dx * tall * 0.7, p.z + dz * tall * 0.7) - p.y})
func fly(item: String, from: Vector3, to: Callable, done := Callable(), wait := 0.0) -> void: var q := Looks.item(item); _bits.append({"node": _take(q), "q": q, "p": from, "to": to, "done": done, "t": -wait, "turn": hash(from) % 6, "size": 1.0, "fall": false})
func pop(p: Vector3, n: int, c: String, shape := "chip") -> void:
	if pic == null: return
	var q: Dictionary = Looks.own("chip", [["box", Vector3.ZERO, Vector3.ZERO, 1.0, "ffffff", {"dark": 0.1}]], 1.0, Color(c), false) if shape == "chip" else Looks.own("leaf", [["ball", Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 0.12, 2.0), "ffffff", {"through": 0.8, "dark": 0.0}]], 1.0, Color(c), false)
	for i in mini(n, 14): var a := hash([p, i, Time.get_ticks_msec()]); _bits.append({"node": _take(q), "q": q, "p": p + (Vector3(float(a % 31) / 20.0 - 0.75, float(a % 17) / 15.0 - 0.5, float(a % 23) / 15.0 - 0.75) if shape == "leaf" else Vector3.ZERO), "v": Vector3(float(a % 200) / 50.0 - 2.0, 2.0 + float(a / 7 % 100) / 40.0, float(a / 11 % 200) / 50.0 - 2.0) * (0.35 if shape == "leaf" else 1.0), "t": 0.0, "turn": 0.0, "size": 0.05 + 0.05 * float(a % 9) / 9.0, "fall": false, "slow": shape == "leaf"})
func holds(item: String) -> Array: return [Looks.item(item)]
func _take(q: Dictionary) -> Node:
	if pic == null: return null
	var l: Array = _spare.get(q.key, []); var n: Node = l.pop_back() if l else pic.put(q.mesh, M.one(Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3.ZERO)), "thing", q.coarse != null, null); n.multimesh.set_instance_color(0, q.tint); pic.show_(n, true); return n
func _move(dt: float) -> void:
	for id: int in _shakes.keys():
		var s: Array = _shakes[id]; s[3] += dt; if not _has.has(id): _shakes.erase(id); continue
		var k: float = exp(-s[3] * 7.0) * sin(s[3] * 38.0) * 0.11 * s[2]; var end: bool = s[3] > 0.7; if end: k = 0.0
		var b := Basis(Vector3(s[1], 0, -s[0]).normalized() if absf(s[0]) + absf(s[1]) > 0.01 else Vector3.RIGHT, k)
		_each(id, func(m: MultiMesh, n: int, r: PackedFloat32Array) -> void: var x := Transform3D(Basis(Vector3(r[0], r[4], r[8]), Vector3(r[1], r[5], r[9]), Vector3(r[2], r[6], r[10])), Vector3(r[3], r[7], r[11])); x.basis = b * x.basis; m.set_instance_transform(n, x))
		if end: _shakes.erase(id)
	for i in range(_bits.size() - 1, -1, -1):
		var b: Dictionary = _bits[i]; b.t += dt; var x := Transform3D(Basis().scaled(Vector3.ONE * 0.001), b.p); var end := false
		if b.t < 0.0: pass
		elif b.fall:                                             # a groan, then faster and faster, one bounce, it lies, it sinks
			var flat: float = PI * 0.47 - clampf(atan2(b.on, b.tall * 0.7), -0.5, 0.5); var a := minf(0.13 + b.t * 0.10 + pow(b.t, 3.2) * 1.05, flat); if a >= flat: if not b.has("down"): b.down = b.t
			if b.has("down"): var u: float = b.t - b.down; a = flat - 0.085 * absf(sin(u * 8.5)) * exp(-u * 4.5)
			x = _xf(b.p + Vector3.UP * 0.18, b.turn, b.size, b.q); x.basis = Basis(Vector3(b.d.z, 0, -b.d.x), a) * x.basis
			if b.has("down") and not b.has("thud"): b.thud = true; for k in 3: var at: Vector3 = b.p + b.d * b.tall * (0.35 + 0.28 * k); at.y = height_at(at.x, at.z) + 0.35; pop(at, 9, b.green, "leaf"); pop(at, 3, "c8b080")
			if b.has("down"): x.origin.y -= maxf(0.0, b.t - b.down - 1.5) * 1.1; end = b.t - b.down > 2.9
		elif b.has("v"):
			b.v.y -= (3.2 if b.slow else 12.0) * dt; if b.slow: b.v *= 1.0 - dt * 1.4; b.v.x += sin(b.t * 7.0 + b.size * 90.0) * dt * 3.0
			b.p += b.v * dt; var life := 1.5 if b.slow else 0.65; x = Transform3D(Basis.from_euler(Vector3(b.t * (3.0 if b.slow else 9.0), b.t * (4.0 if b.slow else 7.0), 0)).scaled(Vector3.ONE * b.size * maxf(0.01, 1.0 - b.t / life)), b.p); end = b.t > life
		else:
			var f := minf(1.0, b.t / 0.42); var g := f * f * (3.0 - 2.0 * f); var to: Vector3 = b.to.call(); x = Transform3D(Basis(Vector3.UP, b.turn + b.t * 9.0).scaled(Vector3.ONE * lerpf(1.0, 0.45, f) * b.q.size), b.p.lerp(to, g) + Vector3.UP * sin(f * PI) * 1.1); end = f >= 1.0
			if end and b.done.is_valid(): b.done.call()
		if b.node: b.node.multimesh.set_instance_transform(0, x)
		if end: _bits.remove_at(i); if b.node: pic.show_(b.node, false); if not _spare.has(b.q.key): _spare[b.q.key] = []
		if end and b.node: _spare[b.q.key].append(b.node)
