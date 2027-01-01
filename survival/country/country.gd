extends Node
## STAND-IN of FRAME, for COUNTRY to fill. The calls stay; what is behind them is his. Everything follows from the seed alone, the same on every machine (no randf(), no clock).
##   setup(seed, data, picture)    build() -> bool    makes the island a slice (about 4 ms) at a time: call it each frame until true. No picture (null): only the numbers, for tests and for a host without a window
##   height_at(x, z) -> m, below 0 is water    land_at(x, z) -> "honeygrass" "tallowwood" "clatter" or "" (water)    walk_at(x, z) -> may one stand there    path_at(x, z) 0..1    shore(x, z) -> metres to the water, negative in it
##   places  {"signal" "house" "late_camp" "cot" (the first) ...: [Vector3, turn]}    start() -> Vector3 where a world begins
##   things_of(chunk) -> [[kind, x, z, turn, size], ...]   ORDER AND LENGTH MUST NEVER CHANGE for a seed once people have saves: new kinds go behind the others; "" = nothing stands there
##   around(focus, dt)    every frame: what is near is drawn, what is far is let go; shakes, falls, flights
##   show_(thing)    it is new, changed or gone (main game calls it on world.changed, at once)      shake(thing, dx, dz, strong)      glow(thing or null) the one the big button means
##   fall(kind, p, turn, size, dx, dz)    what stood there falls away from the striker with weight, lies a moment, sinks      fly(item, from, to: Callable -> Vector3, done := Callable())    into a pocket, out of a tree      pop(p, n, colour) chips, leaves, dust
##   holds(item) -> [layer, ...] what it looks like (country/looks.gd)
const M := preload("res://core/mesh.gd")
const World := preload("res://core/world.gd")
const Looks := preload("res://country/looks.gd")
const N := 200                                                  # the numbers: 2 m apart; the picture 1 m
const NEAR := 32.0                                              # m round the focus: things are drawn
var seed_ := 1
var data: RefCounted
var pic: Node                                                   # picture/picture.gd or null
var world: RefCounted                                           # set by the game: whose things are drawn
var places := {}
var ready_ := false
var _h := PackedFloat32Array()                                  # N x N, 2 m
var _s := PackedFloat32Array()                                  # shore
var _w := PackedColorArray()                                    # weights of the lands, path
var _row := 0
var _n1 := FastNoiseLite.new()
var _n2 := FastNoiseLite.new()
var _always := {}                                               # chunk -> rows set by plan
var _centres: Array = []                                        # kept free: [x, z, r]
const LANDS := ["honeygrass", "tallowwood", "clatter"]

func setup(s: int, data_: RefCounted, picture_: Node = null) -> void:
	seed_ = s; data = data_; pic = picture_; ready_ = false; _row = 0; _h.resize(N * N); _s.resize(N * N); _w.resize(N * N); _always.clear(); _centres.clear(); places.clear()
	_n1.seed = s; _n1.frequency = 0.03; _n2.seed = s + 7; _n2.frequency = 0.09
func _ell(p: Vector2, q: Dictionary) -> float:
	if q.has("ellipse"): var d := p - Vector2(q.ellipse[0], q.ellipse[1]); var r := Vector2(q.radii[0], q.radii[1]); var k := (d / r).length(); return (k - 1.0) * minf(r.x, r.y) if k > 0.01 else -minf(r.x, r.y)
	var a := Vector2(q.capsule[0][0], q.capsule[0][1]); var b := Vector2(q.capsule[1][0], q.capsule[1][1]); return p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) - float(q.radius)
func build() -> bool:
	if ready_: return true
	var t := Time.get_ticks_usec(); var lands: Dictionary = data.lands.lands
	while _row < N and Time.get_ticks_usec() - t < 3500:
		var z := _row * 2.0 - 199.0; var far := absf(z) > 110.0
		for i in N:
			var x := i * 2.0 - 199.0; var k := i + _row * N
			if far or absf(x) > 110.0: _h[k] = -5.0; _s[k] = -30.0; _w[k] = Color(1, 0, 0, 0); continue
			var p := Vector2(x, z); var b := _n1.get_noise_2d(x, z); var sd := INF; var e := [INF, INF, INF]
			for l in 3: for q: Dictionary in lands[LANDS[l]].shapes: e[l] = minf(e[l], _ell(p, q)); sd = minf(sd, e[l])
			for q: Dictionary in data.lands.sandbars: var d := _ell(p, q); sd = minf(sd, maxf(d * 0.4 + 3.0, 1.2))
			sd += b * 4.0
			var tw := smoothstep(4.0, -4.0, e[1] + b * 7.0); var cl := smoothstep(3.0, -4.0, e[2] + b * 6.0) * (1.0 - tw); _w[k] = Color(maxf(0.0, 1.0 - tw - cl), tw, cl, 0.0)
			var roll := _n2.get_noise_2d(x, z) * 0.5 + 0.5; var top := lerpf(0.9, 2.6, roll) * _w[k].r + lerpf(1.6, 5.0, b * 0.5 + 0.5) * tw + (lerpf(3.0, 7.5, b * 0.5 + 0.5) + floorf(roll * 3.0) * 0.5) * cl
			_s[k] = -sd; _h[k] = top * smoothstep(0.0, 15.0, -sd) + 0.35 * smoothstep(-0.5, 4.0, -sd) - 0.05 if sd < 0.0 else maxf(-5.0, -sd * 0.28 - 0.05)
		_row += 1
	if _row < N: return false
	if _row == N: _row += 1; _plan(); return false
	if _row == N + 1: _row += 1; _paint(); return false
	ready_ = true; return true
func _plan() -> void:                                           # what every world has: places, paths, the first finds
	var r := RandomNumberGenerator.new(); r.seed = hash([seed_, "plan"]); var at := {}
	for k: String in data.lands.places: var q: Dictionary = data.lands.places[k]; var a := r.randf() * TAU; var p := Vector2(q.at[0], q.at[1]) + Vector2.from_angle(a) * r.randf() * 5.0; at[k] = p; _centres.append([p.x, p.y, float(q.free)])
	for path: Array in data.lands.paths:                         # worn into the weights and a little into the ground
		for i in path.size() - 1:
			var a := Vector2(path[i][0], path[i][1]); var b := Vector2(path[i + 1][0], path[i + 1][1])
			for z in range(int((minf(a.y, b.y) + 196) / 2), int((maxf(a.y, b.y) + 204) / 2)): for x in range(int((minf(a.x, b.x) + 196) / 2), int((maxf(a.x, b.x) + 204) / 2)):
				var p := Vector2(x * 2.0 - 199.0, z * 2.0 - 199.0); var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) + _n2.get_noise_2d(p.x, p.y) * 0.9; var k := x + z * N; _w[k].a = maxf(_w[k].a, smoothstep(1.35, 0.1, d)); _h[k] -= 0.0
	var put := func(kind: String, p: Vector2, turn: float, size := 1.0) -> void:
		var c := World.chunk_at(p.x, p.y); if not _always.has(c): _always[c] = []
		_always[c].append([kind, p.x, p.y, turn, size])
	for k: String in ["signal", "house", "late_camp"]: var t := r.randf_range(-0.5, 0.5); put.call(k, at[k], t); places[k] = [_v3(at[k]), t]
	for i in 5: var a := i * TAU / 5.0 + r.randf() * 0.2; var p: Vector2 = at.cots + Vector2.from_angle(a) * 3.4; put.call("cot", p, -a + PI / 2); places["cot%d" % (i + 1)] = [_v3(p), -a + PI / 2]
	for i in 4: var a := PI / 4 + i * PI / 2; var p: Vector2 = at.eaves + Vector2.from_angle(a) * 7.5; put.call(["roof_captain", "roof_sevens", "roof_hush", "roof_mark"][i], p, -a - PI / 2); places[["captain", "sevens", "hush", "mark"][i]] = [_v3(at.eaves + Vector2.from_angle(a) * 4.0), 0.0]
	for k: String in data.lands.places: if not places.has(k): places[k] = [_v3(at[k]), 0.0]
	var s: Dictionary = data.lands.start; var c0 := Vector2(s.at[0], s.at[1]); places.start = [_v3(c0), 0.0]; _centres.append([c0.x, c0.y, 3.0])
	for kind: String in s.always: for i in int(s.always[kind]):
		for guard in 12: var p := c0 + Vector2.from_angle(r.randf() * TAU) * r.randf_range(3.0 if kind != "tuliptree" else 7.0, 13.0 if kind != "tuliptree" else 16.0); if _room(p, 1.2, _always.get(World.chunk_at(p.x, p.y), [])) or guard == 11: put.call(data.first(kind, 0.5), p, r.randf() * TAU, r.randf_range(0.9, 1.1)); break
	for l: String in LANDS: for kind: String in data.lands.lands[l].get("one", {}):
		for guard in 40: var q: Dictionary = data.lands.lands[l].shapes[0]; var a: Variant = q.get("ellipse", q.get("capsule", [[0, 0]])[0]); var p := Vector2(a[0], a[1]) + Vector2.from_angle(r.randf() * TAU) * r.randf_range(12.0, 38.0); if land_at(p.x, p.y) == l and shore(p.x, p.y) > 7.0 and _free(p, 3.0) and path_at(p.x, p.y) < 0.1: put.call(data.first(kind, 0.1), p, r.randf() * TAU); _centres.append([p.x, p.y, 3.5]); break
func _v3(p: Vector2) -> Vector3: return Vector3(p.x, height_at(p.x, p.y), p.y)
func _free(p: Vector2, r: float) -> bool: return _centres.all(func(c: Array) -> bool: return Vector2(c[0], c[1]).distance_to(p) > c[2] + r)
func _room(p: Vector2, r: float, rows: Array) -> bool: return rows.all(func(q: Array) -> bool: return Vector2(q[1], q[2]).distance_to(p) > r)
func _bil(x: float, z: float) -> Array: var a := clampf((x + 199.0) * 0.5, 0.0, N - 1.001); var b := clampf((z + 199.0) * 0.5, 0.0, N - 1.001); return [int(a) + int(b) * N, a - floorf(a), b - floorf(b)]
func height_at(x: float, z: float) -> float: var q := _bil(x, z); var k: int = q[0]; return lerpf(lerpf(_h[k], _h[k + 1], q[1]), lerpf(_h[k + N], _h[k + N + 1], q[1]), q[2])
func shore(x: float, z: float) -> float: var q := _bil(x, z); var k: int = q[0]; return lerpf(lerpf(_s[k], _s[k + 1], q[1]), lerpf(_s[k + N], _s[k + N + 1], q[1]), q[2])
func path_at(x: float, z: float) -> float: return _w[_bil(x, z)[0]].a
func walk_at(x: float, z: float) -> bool: return height_at(x, z) > -0.25
func land_at(x: float, z: float) -> String:
	if height_at(x, z) < 0.02: return ""
	var c := _w[_bil(x, z)[0]]; return LANDS[0] if c.r >= c.g and c.r >= c.b else LANDS[1] if c.g >= c.b else LANDS[2]
func start() -> Vector3: return places.start[0]
func _in(x: float) -> float: var h := World.C * 0.5 - 0.1; return -2.0 * h - x if x < -h else 2.0 * h - x if x > h else x
func things_of(c: int) -> Array:
	var o: Array = _always.get(c, []).duplicate(); var m := World.middle(c); if absf(m.x) > 112.0 or absf(m.y) > 112.0: return o
	var r := RandomNumberGenerator.new(); r.seed = hash([seed_, c]); var s: Dictionary = data.lands.start; var c0 := Vector2(s.at[0], s.at[1]); var a := World.C * World.C / 1000.0
	for li in 3:
		var l: Dictionary = data.lands.lands[LANDS[li]]
		for kind: String in l.per_1000:
			var want := float(l.per_1000[kind]) * a; var clump := int(l.clump.get(kind, 1)); var groups := int(want / clump + r.randf()); var wide: float = {"tuliptree": 2.4, "wrackpine": 2.1, "boulder": 2.4, "berry_bush": 1.9}.get(kind, 1.0)
			for g in groups:
				var mid := m + Vector2(r.randf() - 0.5, r.randf() - 0.5) * World.C
				for i in clump:
					var turn := r.randf() * TAU; var x := r.randf(); var size := lerpf(0.85, 1.15, r.randf())
					for guard in 5:
						var p := mid + Vector2.from_angle(r.randf() * TAU) * r.randf_range(0.0 if guard == 0 and i == 0 else 0.9, 0.01 if guard == 0 and i == 0 else 3.4); p = m + Vector2(_in(p.x - m.x), _in(p.y - m.y)); var w := _w[_bil(p.x, p.y)[0]]
						if r.randf() > [w.r, w.g, w.b][li]: break                # another land's ground
						if shore(p.x, p.y) < 2.5 or w.a > 0.25 or not _free(p, 0.5) or (p.distance_to(c0) < float(s.radius) and kind in s.never) or not _room(p, wide, o): continue
						o.append([data.first(kind, x), p.x, p.y, turn, size]); break
	return o

# ------------------------------------------------------------------ the picture
var _ground: MultiMeshInstance3D
var _under: Array = []
var _keys := {}                                                 # key -> {node, ids {thing id: number}, things [ids], dirty}
var _has := {}                                                  # thing id -> [keys]
var _seen := {}                                                 # chunk -> true
var _shakes := {}                                               # thing id -> [dx, dz, strong, t]
var _bits: Array = []                                           # falls and flights
var _pool := {}                                                 # key -> [nodes that are free]
var _glow := 0
var focus := Vector3.ZERO
func _paint() -> void:
	if pic == null: return
	var h := Image.create_from_data(N, N, false, Image.FORMAT_RF, _h.to_byte_array()); h.resize(N * 2, N * 2, Image.INTERPOLATE_CUBIC); h.convert(Image.FORMAT_RH); var w := Image.create_from_data(N, N, false, Image.FORMAT_RGBAF, _w.to_byte_array()); w.convert(Image.FORMAT_RGBA8); w.resize(N * 2, N * 2, Image.INTERPOLATE_CUBIC)
	pic.maps(ImageTexture.create_from_image(h), ImageTexture.create_from_image(w)); clear()
	var g: ShaderMaterial = pic.material("ground"); var cols := PackedVector3Array()
	for l: String in LANDS: var c: Dictionary = data.lands.lands[l].ground; var d: Array = c.day; cols.append(pic.lin(d[2]).lerp(pic.lin(d[0]), 0.7) * 0.5); cols.append(pic.lin(d[0]) * 0.62); cols.append(pic.lin(d[1]) * 0.62)
	g.set_shader_parameter("soil", cols); g.set_shader_parameter("path", pic.lin(data.lands.lands.honeygrass.ground.path) * 0.55)
	if _ground: return
	var p := PlaneMesh.new(); p.size = Vector2(72, 72); p.subdivide_width = 71; p.subdivide_depth = 71; _ground = pic.put(p, M.one(Transform3D()), "ground")
	var q := PlaneMesh.new(); q.size = Vector2(260, 260); var wa: MultiMeshInstance3D = pic.put(q, M.one(Transform3D()), "water"); _under.append(wa)
	var r := RandomNumberGenerator.new(); r.seed = 5
	for k: Array in [["tuftm", 800, 0.62], ["tuftf", 900, 0.72], ["tuft", 260, 0.66]]:
		var b := PackedFloat32Array()
		for i in k[1]: b.append_array(M.one(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.75, 1.3) * k[2]), Vector3(r.randf() * 50, 0, r.randf() * 50)), Color(r.randf_range(0.9, 1.1), r.randf_range(0.9, 1.1), r.randf_range(0.8, 1.1)), Color(r.randf() * 0.6, 0, 0, 1)))
		_under.append(pic.put(M.get_("country/mesh/" + k[0]), b, "thing"))
func clear() -> void:                                          # another world
	for k: String in _keys: pic.drop(_keys[k].node)
	_keys.clear(); _has.clear(); _seen.clear(); _shakes.clear(); _glow = 0
func around(f: Vector3, dt: float) -> void:
	if pic == null or not ready_ or _ground == null: return
	focus = f; _ground.position = Vector3(roundf(f.x), 0, roundf(f.z)); var t := Time.get_ticks_usec(); var want := {}; var drop := _seen.keys()
	for dz in [-NEAR, 0.0, NEAR]: for dx in [-NEAR, 0.0, NEAR]: want[World.chunk_at(f.x + dx, f.z + dz)] = true
	for c: int in want: if not _seen.has(c) and Time.get_ticks_usec() - t < 2500: _seen[c] = true; for th: Object in world.chunk(c): show_(th, false)
	for c: int in drop: if not want.has(c) and World.middle(c).distance_to(Vector2(f.x, f.z)) > NEAR + 22.0 and Time.get_ticks_usec() - t < 2500: _seen.erase(c); for th: Object in world.chunk(c): _off(th.id)
	for k: String in _keys: if _keys[k].dirty and Time.get_ticks_usec() - t < 3000: _fill(_keys[k])
	_move(dt)
func full() -> bool:                                          # everything near is drawn (for the cover of a beginning)
	if pic == null: return true
	for dz in [-NEAR, 0.0, NEAR]: for dx in [-NEAR, 0.0, NEAR]: if not _seen.has(World.chunk_at(focus.x + dx, focus.z + dz)): return false
	return _keys.values().all(func(k: Dictionary) -> bool: return not k.dirty)
func _off(i: int) -> void:
	for k: String in _has.get(i, []): _keys[k].ids.erase(i); _keys[k].dirty = true
	_has.erase(i); _shakes.erase(i)
func show_(t: Object, now := true) -> void:
	if pic == null or not _seen.has(t.chunk): return
	var was: Array = _has.get(t.id, []); _off(t.id); var l: Array = [] if t.gone else Looks.layers(t.kind); var names := []; if t.d.has("b"): l = l + [Looks.bin("flame", clampf(t.def.tall * 0.8, 1.0, 3.5), Color.WHITE, false, 0.1)]
	for q: Dictionary in l:
		if not _keys.has(q.key): _keys[q.key] = {"node": pic.put(q.mesh, PackedFloat32Array(), "thing", q.coarse != null, q.coarse if q.coarse != q.mesh else null), "ids": {}, "at": {}, "dirty": true}
		_keys[q.key].ids[t.id] = _rows(t, q); _keys[q.key].dirty = true; names.append(q.key)
	if names: _has[t.id] = names
	if now: for k: String in was + names: if _keys[k].dirty: _fill(_keys[k])
func _xf(p: Vector3, turn: float, size: float, q: Dictionary) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size * q.size), p + Vector3(0, q.lift * size - 0.02, 0))
func _rows(t: Object, q: Dictionary) -> PackedFloat32Array: var h := float(hash(t.id) & 255) / 255.0; var c: Color = q.tint; return M.one(_xf(t.p, t.turn, t.size, q), Color(c.r * (0.92 + 0.16 * h), c.g, c.b * (1.08 - 0.16 * h), c.a), Color(h, 0.16 if t.id == _glow else 0.0, 0, 0))
func _fill(k: Dictionary) -> void:
	var b := PackedFloat32Array(); var i := 0; k.at = {}
	for id: int in k.ids: b.append_array(k.ids[id]); k.at[id] = i; i += 1
	pic.set_buf(k.node, b); k.dirty = false
func _each(id: int, f: Callable) -> void:                      # f(multimesh, number, row) for every layer of a thing, and the sun's twin
	for k: String in _has.get(id, []):
		var q: Dictionary = _keys[k]; if not q.at.has(id): continue
		f.call(q.node.multimesh, q.at[id], q.ids[id]); var c: Variant = pic._twin(q.node); if c and c.multimesh != q.node.multimesh: f.call(c.multimesh, q.at[id], q.ids[id])
func glow(t: Object) -> void:
	var i: int = t.id if t else 0; if i == _glow: return
	var old := _glow; _glow = i
	for id: int in [old, i]: if id: _each(id, func(m: MultiMesh, n: int, b: PackedFloat32Array) -> void: b[17] = 0.16 if id == _glow else 0.0; m.set_instance_custom_data(n, Color(b[16], b[17], b[18], b[19])))
	for id: int in [old, i]: for k: String in _has.get(id, []): _keys[k].ids[id][17] = 0.16 if id == _glow else 0.0
func shake(t: Object, dx: float, dz: float, strong := 1.0) -> void: if t and _has.has(t.id): _shakes[t.id] = [dx, dz, strong, 0.0]
func fall(kind: String, p: Vector3, turn: float, size: float, dx: float, dz: float) -> void:
	for q: Dictionary in Looks.layers(kind): _bits.append({"node": _take(q), "q": q, "p": p, "turn": turn, "size": size, "d": Vector3(dx, 0, dz).normalized(), "t": 0.0, "fall": true})
func fly(item: String, from: Vector3, to: Callable, done := Callable(), wait := 0.0) -> void: var q := Looks.item(item); _bits.append({"node": _take(q), "q": q, "p": from, "to": to, "done": done, "t": -wait, "turn": hash(from) % 6, "size": 1.0, "fall": false})
func pop(p: Vector3, n: int, c: String) -> void:
	if pic == null: return
	var q := Looks.own("chip", [["box", Vector3.ZERO, Vector3.ZERO, 1.0, "ffffff", {"dark": 0.1}]], 1.0, Color(c), false)
	for i in mini(n, 8): var a := hash([p, i, Time.get_ticks_msec()]); _bits.append({"node": _take(q), "q": q, "p": p, "v": Vector3(float(a % 200) / 50.0 - 2.0, 2.0 + float(a / 7 % 100) / 40.0, float(a / 11 % 200) / 50.0 - 2.0), "t": 0.0, "turn": 0.0, "size": 0.05 + 0.05 * float(a % 9) / 9.0, "fall": false})
func holds(item: String) -> Array: return [Looks.item(item)]
func _take(q: Dictionary) -> Node:
	if pic == null: return null
	var l: Array = _pool.get(q.key, []); var n: Node = l.pop_back() if l else pic.put(q.mesh, M.one(Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3.ZERO)), "thing", q.coarse != null, null); n.multimesh.set_instance_color(0, q.tint); return n
func _move(dt: float) -> void:
	for id: int in _shakes.keys():
		var s: Array = _shakes[id]; s[3] += dt; var t: Object = world.things.get(id); if t == null: _shakes.erase(id); continue
		var k: float = exp(-s[3] * 7.0) * sin(s[3] * 38.0) * 0.11 * s[2]; var end: bool = s[3] > 0.7; if end: k = 0.0
		var b := Basis(Vector3(s[1], 0, -s[0]).normalized() if absf(s[0]) + absf(s[1]) > 0.01 else Vector3.RIGHT, k)
		_each(id, func(m: MultiMesh, n: int, r: PackedFloat32Array) -> void: var x := Transform3D(Basis(Vector3(r[0], r[4], r[8]), Vector3(r[1], r[5], r[9]), Vector3(r[2], r[6], r[10])), Vector3(r[3], r[7], r[11])); x.basis = b * x.basis; m.set_instance_transform(n, x))
		if end: _shakes.erase(id)
	for i in range(_bits.size() - 1, -1, -1):
		var b: Dictionary = _bits[i]; b.t += dt; var x := Transform3D(Basis().scaled(Vector3.ONE * 0.001), b.p); var end := false
		if b.t < 0.0: pass
		elif b.fall:
			var a := minf(b.t * b.t * 1.5, PI * 0.47); if b.t > 1.05: a = PI * 0.47 - 0.07 * absf(sin((b.t - 1.05) * 9.0)) * exp(-(b.t - 1.05) * 5.0)
			x = _xf(b.p, b.turn, b.size, b.q); x.basis = Basis(Vector3(b.d.z, 0, -b.d.x), a) * x.basis; if b.t > 2.0: x.basis = x.basis.scaled(Vector3.ONE * maxf(0.001, 1.0 - (b.t - 2.0) * 2.0))
			if a > 1.4 and not b.has("thud"): b.thud = true; pop(b.p + b.d * 2.0 * b.size + Vector3.UP * 0.2, 6, "c8b080")
			end = b.t > 2.5
		elif b.has("v"): b.v.y -= 12.0 * dt; b.p += b.v * dt; x = Transform3D(Basis.from_euler(Vector3(b.t * 9.0, b.t * 7.0, 0)).scaled(Vector3.ONE * b.size * maxf(0.01, 1.0 - b.t * 1.5)), b.p); end = b.t > 0.65
		else:
			var f := minf(1.0, b.t / 0.42); var g := f * f * (3.0 - 2.0 * f); var to: Vector3 = b.to.call(); x = Transform3D(Basis(Vector3.UP, b.turn + b.t * 9.0).scaled(Vector3.ONE * lerpf(1.0, 0.45, f) * b.q.size), b.p.lerp(to, g) + Vector3.UP * sin(f * PI) * 1.1); end = f >= 1.0
			if end and b.done.is_valid(): b.done.call()
		if b.node: b.node.multimesh.set_instance_transform(0, x if not end else Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3(0, -50, 0)))
		if end: _bits.remove_at(i); if b.node: if not _pool.has(b.q.key): _pool[b.q.key] = []
		if end and b.node: _pool[b.q.key].append(b.node)
