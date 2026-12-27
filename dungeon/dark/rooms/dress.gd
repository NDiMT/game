extends RefCounted
## What stands in the niches, lies on the tombs, hangs from the vault and burns, out of the way of everybody's feet. jobs() for view.gd, after the walls of build.gd (b) are known.
const Kit := preload("res://dark/rooms/kit.gd")
const Look := preload("res://dark/look.gd")
const Room := preload("res://world/room.gd")
const Stones := preload("res://dark/nave/dress.gd")            # part(name): the sculptures of the proof
static var _parts := {}
var b: RefCounted
var v: Node3D
var r: Dictionary
var place: Dictionary
var rng := RandomNumberGenerator.new()
var small := {}                                                 # sculpture -> [[Transform3D, Color], ...], all of a kind in one call
func _init(build: RefCounted) -> void: b = build; v = b.v; r = b.r; place = b.place; rng.seed = place.seed + 7
func jobs() -> Array: return [_niches, _tombs, _fires, _end, _hang, _ground, _roots, _sky, _seat, _dim, _show]
static func arrays(name: String) -> Array:                      # of a sculpture of the proof: fine with the coarse one behind it, the levels, the coarse one alone
	if Stones._json.is_empty(): Stones._json = JSON.parse_string(FileAccess.get_file_as_string("res://dark/nave/mesh/stones.json"))
	var p: Dictionary = Stones._json.parts[name]; var x: Array = Stones.Files._part(p, false); var f: Array = Stones.Files._part(p.f, false); var g := f.duplicate(true); var ix: PackedInt32Array = f[Mesh.ARRAY_INDEX].duplicate(); var n := int(p.n)
	for i in ix.size(): ix[i] += n
	for k: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0]: var all: Variant = x[k]; all.append_array(f[k]); x[k] = all
	return [x, {float(p.f.e) * 2.4: ix}, g]
static func part(name: String) -> Mesh:                         # name' is only the coarse one, for small copies
	if not _parts.has(name):
		var m := Kit.baked(name)
		if m == null: var a := arrays(name.trim_suffix("'")); m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a[2] if name.ends_with("'") else a[0], [], {} if name.ends_with("'") else a[1], Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		_parts[name] = m
	return _parts[name]
func one(name: String, t: Transform3D, c := Color(1, 0.3, 0.3)) -> void: v.many(part(name), b.prop, [[t, c]])      # alone, so that it goes coarse for itself far away
func lay(name: String, t: Transform3D, c := Color(1, 0.3, 0.3)) -> void:
	if not small.has(name): small[name] = []
	small[name].append([t, c])
func fire(at: Vector3, s: float, reach: float, w := 0.8, shadow := true, sparks := true) -> void:
	v.light.lamp(at + Vector3.UP * 0.55, place.fire, s, reach, shadow); v.flames.append([at, w, w * 1.4, rng.randf(), w * 60.0, 0.0]); v.flames.append([at + Vector3(0.10, 0, 0.05), w * 0.6, w * 0.8, rng.randf(), w * 36.0, 0.0])
	if sparks: v.fires.append(at)
func wax(t: Transform3D, size := 1.0) -> void:
	lay("wax", t.scaled_local(Vector3.ONE * size), Color.WHITE)
	for i in 9:                                                     # wicks as in stones.glsl wx_heap
		if i in [4, 7]: continue
		var a := i * 2.4 + 0.5; var q := (0.05 + 0.052 * sqrt(i) * 1.5) * (0.0 if i < 1 else 1.0); var k := fposmod(sin((i * 1.7 + 0.6) * 127.1) * 43758.5453, 1.0); var h: float = 0.09 + 0.24 * k * (1.0 - (0.05 + 0.078 * sqrt(i)) * 1.4)
		v.flames.append([t * (Vector3(cos(a) * q, h + 0.008, sin(a) * 0.8 * q) * size), 0.05 * size, 0.105 * size, rng.randf(), 7.0, 1.0])
func candle(at: Vector3, s := 2.2, reach := 4.6) -> void: v.light.lamp(at, place.candle, s, reach, false, 0.5)
static func at(f: Transform3D, p: Vector3, turn := 0.0, size := 1.0) -> Transform3D: return Transform3D(f.basis * Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), f * p)

func _niches() -> void:
	var i := rng.randi() % 2; var lit := 0
	for f: Transform3D in b.has_.niche:
		i += 1; var who := "guard" if i % 2 else "pray"
		if i % 5 == 4: lay("rock_a", at(f, Vector3(0.1, 1.2, -0.4), 1.0, 0.9)); lay("rock_b", at(f, Vector3(-0.2, 1.2, -0.2), 2.0, 0.6))       # one has gone
		else: one(who, at(f, Vector3(0, 1.11, -0.44), rng.randf_range(-0.1, 0.1), 0.98), Color(rng.randf_range(0.85, 1.1), rng.randf(), rng.randf()))
		if lit < 3 and i % 2 == 0: lit += 1; wax(at(f, Vector3(0.34, 1.12, -0.06), 0.4), 0.8); wax(at(f, Vector3(-0.38, 1.12, -0.1), 1.9), 0.6); candle(f * Vector3(0, 1.75, 0.25))
func _tombs() -> void:
	var i := 0
	for f: Transform3D in b.has_.tomb:
		i += 1; one("lying", at(f, Vector3(0, 1.0, -0.40), PI / 2, 0.86), Color(rng.randf_range(0.9, 1.1), rng.randf(), rng.randf()))
		if i % 2: wax(at(f, Vector3(0.75, 1.0, -0.08), 0.3), 0.9); candle(f * Vector3(0.6, 1.6, 0.3), 2.0, 4.4)
func _fires() -> void:
	for f: Transform3D in b.has_.hearth: fire(f * Vector3(0, 1.12, -0.32), 11.0, 9.0, 0.7)
	var n := 0
	for f: Transform3D in b.has_.drain:                              # something glows in the pipes
		n += 1
		if n % 2: v.light.lamp(f * Vector3(0, 2.0, 0.75), place.accent, 1.1, 5.0, false, 0.25); v.light.lamp(f * Vector3(0, 2.1, -0.5), place.accent, 2.4, 1.7, false, 0.1)
	for f: Transform3D in b.has_.shelf + b.has_.shelf_burnt:
		n += 1
		if n % 3 == 0: wax(at(f, Vector3(-0.3, 0.99, 0.0), 0.3), 0.6); candle(f * Vector3(-0.3, 1.5, 0.3), 2.0, 4.4)
	for f: Transform3D in b.has_.bones:
		for y: float in [1.0, 1.9]: b.put("skulls", at(f, Vector3(0, y + 0.01, -0.24)))
func _end() -> void:
	if not b.end or b.end.name != "apse": return
	var k: float = b.end.k; var p := Vector3(b.end.x, b.end.y + 0.78 * k, b.box.position.y - 0.75); one("mother", Transform3D(Basis.from_scale(Vector3.ONE * 2.05 * k), p), Color(1.0, 0.4 if place.name == "cistern" else 0.1, 0.5))
	for x: float in [-2.3, -1.9, -1.5, 1.45, 1.8, 2.35]: wax(Transform3D(Basis(Vector3.UP, x * 3.0), Vector3(b.end.x + x * k, b.end.y + 0.03, b.box.position.y - 0.35 - 0.2 * absf(sin(x * 9.0)))), 1.3 * k)
	v.light.lamp(Vector3(b.end.x - 1.5 * k, b.end.y + 0.8 * k, b.box.position.y + 0.35), place.candle, 16.0 * k, 9.0 * k, false, 0.4); v.light.lamp(Vector3(b.end.x + 1.9 * k, b.end.y + 3.4 * k, b.box.position.y - 1.3), place.accent if place.name != "archive" else place.fire, 4.0 * k, 5.0 * k, false, 0.1)
func _hang() -> void:
	var c: Vector2 = b.box.get_center(); var hz: float = b.box.size.y * 0.5; var hx: float = b.box.size.x * 0.5; var tall: bool = b.spring > 6.0
	if place.mood in ["fire", "hole"] and r.spec.get("kind", "fight") in ["fight", "elite", "boss"]:      # bowls of fire on chains, behind where monsters wait
		for sx: float in [-1.0, 1.0]:
			var p := Vector3(c.x + sx * hx * 0.52, 3.3 if tall else 3.0, c.y - hz * (0.42 if sx < 0 else 0.60)); b.put("bowl", Transform3D(Basis(Vector3.UP, rng.randf()), p)); _chain(p + Vector3.UP * 1.25); fire(p + Vector3.UP * 0.26, 14.0 if tall else 10.0, 11.0, 0.74); b.block(p + Vector3.UP * 0.1, Vector3(0.6, 0.16, 0.6), 0.4)
	for i in (5 if tall else 2):                                       # chains that hold nothing any more
		var x := c.x + rng.randf_range(-0.8, 0.8) * hx; var z := c.y + rng.randf_range(-0.9, 0.7) * hz; var y := rng.randf_range(3.6, 6.5) if tall else rng.randf_range(3.2, 4.2); _chain(Vector3(x, y, z)); if i % 2: b.put("hook", Transform3D(Basis(Vector3.UP, rng.randf() * 3.0), Vector3(x, y, z)))
	if tall:
		var g := PlaneMesh.new(); g.size = Vector2.ONE; g.subdivide_width = 9; g.subdivide_depth = 12; var n := 0
		for p: Array in r.piers:                                          # torn banners before the shafts of the wall
			var sx := 1.0 if absf(p[0] - b.box.position.x) < 0.4 else -1.0 if absf(p[0] - b.box.end.x) < 0.4 else 0.0
			if not p[2] or sx == 0.0 or absf(p[1] - c.y) > hz - 1.0 or not b.cuts.any(func(q): return absf(q - p[1]) < 0.4): continue
			n += 1; if n % 2 == 0 and place.name != "nave": continue
			var m := MeshInstance3D.new(); var w := 1.15; var l := rng.randf_range(2.4, 3.3); m.mesh = g; m.material_override = Look.shader("cloth"); m.material_override.set_shader_parameter("size", Vector2(w, l)); m.material_override.set_shader_parameter("dye", place.dye)
			m.position = Vector3(p[0] + sx * 0.98, 6.7, p[1]); m.rotation.y = sx * PI / 2; m.custom_aabb = AABB(Vector3(-1.5, -5, -1), Vector3(3, 6, 2)); v.add_child(m); b.put("rod", Transform3D(Basis(Vector3.UP, sx * PI / 2), m.position))
func _chain(p: Vector3) -> void:                                 # from p up into the vault
	var y := p.y; var top: float = b.over(p.x, p.z)
	while y < top: b.put("links" if y < 5.4 else "links_far", Transform3D(Basis(Vector3.UP, rng.randf() * 3.0), Vector3(p.x, y, p.z))); y += 1.3
func _ground() -> void:                                         # what has come down, close along the walls and small, so that it stops nobody
	for f: Transform3D in b.tops:
		for i in rng.randi_range(0, 3):
			var p := f * Vector3(rng.randf_range(-1.4, 1.4), 0.0, rng.randf_range(0.0, 0.34)); var y := Room.height(r, p.x, p.z); if absf(y) > 3.0: continue
			p.y = y - 0.04; lay("rock_a" if i % 2 else "rock_b", Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf() * 6.0, rng.randf())).scaled(Vector3.ONE * rng.randf_range(0.16, 0.42)), p), Color(rng.randf_range(0.75, 1.1), rng.randf(), 0.8))
	for q: Vector4 in b.holes:
		for i in 26:
			var a := rng.randf() * TAU; var d := absf(rng.randfn(0.0, 1.0)) * q.w * 0.8; var p := Vector3(q.x + cos(a) * d, 0, q.z + sin(a) * d); p.y = Room.height(r, p.x, p.z); if absf(p.y) > 3.0: continue
			lay("rock_a" if i % 2 else "rock_b", Transform3D(Basis.from_euler(Vector3(rng.randf(), rng.randf() * 6.0, rng.randf())).scaled(Vector3.ONE * rng.randf_range(0.14, 0.34)), p - Vector3.UP * 0.05), Color(rng.randf_range(0.8, 1.15), rng.randf(), 0.8))
func _roots() -> void:
	if place.name != "cistern": return
	var n := 0
	for f: Transform3D in b.tops: n += 1; if n % 3 == 0 and b.spring > 6.0 and f.basis.z.z < 0.5: b.put("roots", f)
func _sky() -> void:                                            # the light of the sky under a hole
	for q: Vector4 in b.holes: if q.w > 1.5: v.light.lamp(Vector3(q.x, b.spring + 0.5, q.z), Color(place.moon.r, place.moon.g, place.moon.b), 7.0, 11.0, false, 0.0, false)
func _seat() -> void:                                           # the seat of the King, under the hole in his roof
	if r.spec.get("kind", "") != "boss" or not r.has("boss") or not FileAccess.file_exists("res://dark/king/throne.gd"): return
	var t: Node3D = load("res://dark/king/throne.gd").new(); t.position = Vector3(r.boss[0], r.boss[1], r.boss[2]); v.add_child(t); t.setup(0); t.add_to_group("dark_things")
	for x: Transform3D in t.shadows(): b.solid.append(x)
	for g: Array in t.glows(): v.light.lamp(g[0], g[1], g[2], g[3], false, 0.4)
	v.light.ambient = place.ambient * 2.2; v.light.lamp(Vector3(r.boss[0], 7.0, r.boss[2] + 7.0), Color(place.moon.r, place.moon.g, place.moon.b) * 0.5, 16.0, 17.0, false, 0.0, false)      # one has to see where one steps
	for sx: float in [-1.0, 1.0]:                                    # two fires behind him: he is seen before them
		var p := Vector3(r.boss[0] + sx * 4.6, 2.5, r.boss[2] - 3.4); b.put("bowl", Transform3D(Basis(), p)); _chain(p + Vector3.UP * 1.25); fire(p + Vector3.UP * 0.26, 15.0, 11.0, 0.8, sx > 0.0)
func _dim() -> void:                                            # where nothing burns for a long way somebody has put candles at the foot of the wall; first where one comes in
	var e: Vector3 = Room.from_door(Room.door(r, 0), Vector3(0, 0, -4.0)); var l: Array = b.tops.duplicate(); l.sort_custom(func(p, q): return p.origin.distance_squared_to(e) < q.origin.distance_squared_to(e)); var n := 0; var most := 5 if place.mood == "candle" else 2
	for f: Transform3D in l:
		var p := f * Vector3(0.9, 0, 0.16); p.y = Room.height(r, p.x, p.z); var q := p + Vector3.UP * 1.0; if n >= most or absf(p.y) > 3.0: continue
		if v.light.lamps.values().any(func(k): return k.p.distance_to(q) < (4.6 if place.mood == "candle" else 6.5) and k.r > 3.0): continue
		n += 1; wax(Transform3D(Basis(Vector3.UP, rng.randf() * 6.0), p), 1.25); wax(Transform3D(Basis(Vector3.UP, rng.randf() * 6.0), p + f.basis.x * 0.42), 0.8); v.light.lamp(p + f.basis.z * 0.35 + Vector3.UP * 0.75, place.candle, 5.0, 7.0, false, 0.4)
func _show() -> void: for k: String in small: v.many(part(k + "'"), b.prop, small[k])
