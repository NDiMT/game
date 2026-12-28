extends Node3D
## What stands, hangs and burns in the drowned nave.
const Shape := preload("res://dark/nave/shape.gd")
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const Files := preload("res://core/files.gd")
const FIRE := Color(1.0, 0.47, 0.165)
const CANDLE := Color(1.0, 0.58, 0.24)
var light: Light
var cast: Array
var stone: ShaderMaterial
var prop: ShaderMaterial
var flames: Array = []                                          # [foot, width, height, seed, squares, calm]
var fires: Array = []
var rng := RandomNumberGenerator.new()
var places := {}                                                # part -> [[Transform3D, Color], ...]
static var _json: Dictionary

static func part(name: String) -> ArrayMesh:                    # with the coarse one for far away behind it, as core/files.gd does
	if _json.is_empty(): _json = JSON.parse_string(FileAccess.get_file_as_string("res://dark/nave/mesh/stones.json"))
	var p: Dictionary = _json.parts[name]; var m := ArrayMesh.new(); var x := Files._part(p, false); var lods := {}
	if p.has("f"):
		var f := Files._part(p.f, false); var ix: PackedInt32Array = f[Mesh.ARRAY_INDEX]; var n := int(p.n)
		for i in ix.size(): ix[i] += n
		lods[float(p.f.e) * 2.4] = ix
		for k: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_CUSTOM0]: var all: Variant = x[k]; all.append_array(f[k]); x[k] = all
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, x, [], lods, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); return m
func put(name: String, at: Vector3, turn := 0.0, size := 1.0, c := Color(1, 0.3, 0.3), lean := Vector3.ZERO) -> void:
	if not places.has(name): places[name] = []
	places[name].append([Transform3D(Basis.from_euler(Vector3(lean.x, turn, lean.z)).scaled_local(Vector3.ONE * size), at), c])
func block(at: Vector3, size: Vector3, turn := 0.0) -> void: cast.append(Transform3D(Basis(Vector3.UP, turn).scaled_local(size), at))
func many(mesh: Mesh, mat: Material, list: Array, custom := false) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = not custom; mm.use_custom_data = custom; mm.mesh = mesh; mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i][0])
		if custom: mm.set_instance_custom_data(i, list[i][1])
		else: mm.set_instance_color(i, list[i][1])
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.material_override = mat; add_child(m); return m

func build(l: Light, boxes: Array, st: ShaderMaterial) -> void:
	light = l; cast = boxes; stone = st; rng.seed = 11; prop = Look.shader("prop"); prop.set_shader_parameter("dark_density", 44.0)
	var s := Shape.new(); s.rng.seed = 3
	# faceless ones before the piers; one has fallen
	for i in 4:
		for sx: float in [-1.0, 1.0]:
			var z: float = [3.0, -2.0, -7.0, -12.0][i]; var at := Vector3(sx * 3.12, 0, z); var y := 0.0 if z > -10.0 else 0.51
			s.kind = 4; s.id = 0; _plinth(s, at + Vector3.UP * y, 0.44, 1.0)
			block(at + Vector3.UP * (y + 0.5), Vector3(0.95, 1.0, 0.95))
			if i == 2 and sx > 0.0: put("rock_b", at + Vector3(0, y + 0.96, 0), 1.0, 1.1); put("rock_a", at + Vector3(-0.15, y + 0.95, 0.2), 2.0, 0.7); continue
			var who := "guard" if (i + int(sx > 0)) % 2 == 0 or i == 1 else "pray"; put(who, at + Vector3.UP * (y + 0.98), -sx * PI / 2 + rng.randf_range(-0.06, 0.06), 1.16, Color(rng.randf_range(0.85, 1.1), rng.randf(), rng.randf()), Vector3(rng.randf_range(-0.02, 0.02), 0, rng.randf_range(-0.03, 0.03)))
			block(at + Vector3.UP * (y + 1.7), Vector3(0.55, 1.5, 0.55), PI / 4); block(at + Vector3.UP * (y + 2.75), Vector3(0.36, 0.5, 0.36))
	put("guard", Vector3(2.35, 0.16, -5.75), 2.1, 1.16, Color(0.95, 0.9, 0.4), Vector3(-1.42, 0, 0.12)); block(Vector3(1.8, 0.25, -6.1), Vector3(1.5, 0.45, 0.6), 0.5)   # the fallen one
	# the Mother before the window
	s.kind = 4; s.id = 0; _plinth(s, Vector3(0, 0.51, -14.3), 0.95, 0.9); s.box(Vector3(0, 0.62, -14.0), Basis(Vector3.RIGHT * 1.9, Vector3.UP * 0.13, Vector3.BACK * 1.35), 0.04); s.box(Vector3(0, 0.80, -14.1), Basis(Vector3.RIGHT * 1.45, Vector3.UP * 0.09, Vector3.BACK * 1.1), 0.04)
	put("mother", Vector3(0, 1.38, -14.4), 0.0, 2.0, Color(1.0, 0.1, 0.5)); block(Vector3(0, 0.9, -14.3), Vector3(1.9, 1.0, 1.9)); block(Vector3(0, 2.9, -14.4), Vector3(1.3, 3.0, 1.1)); block(Vector3(0, 4.8, -14.3), Vector3(0.75, 1.1, 0.7))
	# tombs between the piers
	for q: Array in [[Vector3(-4.5, 0, 0.5), 0.0, true], [Vector3(4.5, 0, -4.5), 0.05, true], [Vector3(-4.55, 0, -9.0), -0.04, false], [Vector3(4.6, 0, 0.6), 0.0, true]]:
		var at: Vector3 = q[0]; var b := Basis(Vector3.UP, q[1]); s.box(at + Vector3.UP * 0.09, b.scaled_local(Vector3(0.66, 0.09, 1.32)), 0.04); s.box(at + Vector3.UP * 0.47, b.scaled_local(Vector3(0.50, 0.30, 1.14)), 0.02)
		for j in 5:
			for sx: float in [-1.0, 1.0]: s.box(at + b * Vector3(sx * 0.52, 0.47, -1.0 + j * 0.5), b.scaled_local(Vector3(0.05, 0.27, 0.07)), 0.03)
		for sz: float in [-1.0, 1.0]:
			for j in 3: s.box(at + b * Vector3(-0.42 + j * 0.42, 0.47, sz * 1.15), b.scaled_local(Vector3(0.06, 0.27, 0.05)), 0.03)
		var lid := at + Vector3.UP * 0.84
		if not q[2]: b = b * Basis(Vector3.UP, 0.32) * Basis(Vector3.BACK, 0.10); lid += Vector3(0.22, 0.03, 0.1)
		s.box(lid, b.scaled_local(Vector3(0.64, 0.075, 1.30)), 0.045); put("lying", lid + Vector3.UP * 0.06, q[1] + (0.32 if not q[2] else 0.0), 1.12); block(at + Vector3.UP * 0.55, Vector3(1.2, 1.1, 2.5), q[1])
	# what the vault let fall
	put("heap", Vector3(2.45, -0.02, -7.7), 0.4, 1.75, Color(1, 0.7, 0.5)); put("heap", Vector3(3.6, -0.02, -9.0), 2.4, 1.2, Color(0.9, 0.6, 0.5)); block(Vector3(2.45, 0.25, -7.7), Vector3(1.9, 0.6, 1.9), 0.5)
	for i in 46:
		var c := Vector3(1.9, 0, -7.4) if i < 30 else Vector3(rng.randf_range(-3, 3), 0, rng.randf_range(-9, 4)); var an := rng.randf() * TAU; var r := 1.2 + absf(rng.randfn(0, 1.1)); var p := c + Vector3(cos(an), 0, sin(an)) * r
		if p.z < -10.0 or absf(p.x) > 3.6 or (p.x < 1.15 and p.x > -1.9 and p.z < -4.0): continue
		put("rock_a" if i % 2 else "rock_b", p - Vector3.UP * 0.05, rng.randf() * 6.0, clampf(absf(rng.randfn(0.45, 0.3)), 0.16, 1.2), Color(rng.randf_range(0.75, 1.1), rng.randf(), 0.8), Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)))
	for i in 5: s.kind = 1; s.lathe(Vector3(rng.randf_range(0.6, 3.0), 0.12, rng.randf_range(-9.4, -6.0)), [[0.05, 0.0], [0.2, 0.02], [0.2, 0.34], [0.05, 0.36]], 9)
	_fires(s); _chains(s); _banners()
	var m := MeshInstance3D.new(); m.mesh = s.mesh(); m.material_override = stone; add_child(m)
	for k: String in places:
		var m2 := part(k)
		if k in ["pray", "guard", "lying", "mother"]: for x: Array in places[k]: many(m2, prop, [x])        # each chooses for itself
		else: many(m2, prop, places[k])
	var fq := QuadMesh.new(); var fl := []
	for f: Array in flames: fl.append([Transform3D(Basis.from_scale(Vector3(f[1], f[2], 1)), f[0]), Color(f[3], f[4], f[5], 0)])
	many(fq, Look.shader("things/fire"), fl, true)
	var sky := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 60; sm.height = 120; sm.radial_segments = 24; sm.rings = 12; sky.mesh = sm; sky.material_override = Look.shader("sky"); sky.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); add_child(sky)
	var dust := []
	for i in 420: dust.append([Transform3D.IDENTITY, Color(rng.randf(), rng.randf(), rng.randf(), 0.0 if i < 340 else 1.0 + i % maxi(fires.size(), 1))])
	var mm := Look.shader("mote"); mm.render_priority = 10; var fv := PackedVector3Array(fires); fv.resize(4); mm.set_shader_parameter("fires", fv); many(fq, mm, dust, true).custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000)

func _plinth(s: Shape, at: Vector3, w: float, h: float) -> void:
	s.box(at + Vector3.UP * 0.08, Basis(Vector3.RIGHT * (w + 0.08), Vector3.UP * 0.08, Vector3.BACK * (w + 0.08)), 0.04); s.box(at + Vector3.UP * h * 0.5, Basis(Vector3.RIGHT * w * 0.86, Vector3.UP * (h * 0.5 - 0.1), Vector3.BACK * w * 0.86), 0.02); s.box(at + Vector3.UP * (h - 0.07), Basis(Vector3.RIGHT * w, Vector3.UP * 0.07, Vector3.BACK * w), 0.04)
	for a in 4: var d := Vector3.RIGHT.rotated(Vector3.UP, a * PI / 2); var e := Vector3.BACK.rotated(Vector3.UP, a * PI / 2); for q: float in [-1.0, 1.0]: s.box(at + Vector3.UP * h * 0.5 + d * w * 0.86 + e * q * w * 0.72, Basis(d * 0.03, Vector3.UP * (h * 0.5 - 0.15), e * 0.06), 0.02)

func brazier(s: Shape, at: Vector3, k := 1.0) -> void:
	s.kind = 4; s.id = 2
	s.lathe(at + Vector3.UP * 0.92 * k, [[0.05, 0.0], [0.17, 0.02], [0.31, 0.12], [0.37, 0.25], [0.41, 0.27], [0.41, 0.32], [0.36, 0.32], [0.33, 0.24]], 14)
	s.id = 13; s.lathe(at + Vector3.UP * 0.92 * k, [[0.345, 0.27], [0.24, 0.33], [0.0, 0.37]], 12); s.id = 3
	for i in 8: var a := TAU * i / 8; var d := Vector3(cos(a), 0, sin(a)); s.box(at + d * 0.41 + Vector3.UP * (0.92 * k + 0.38), Basis(Vector3(-d.z, 0, d.x) * 0.03, Vector3.UP * 0.10, d * 0.013), 0.012)
	s.id = 2
	for i in 3:
		var a := TAU * i / 3 + 0.4; var d := Vector3(cos(a), 0, sin(a)); var p := []; for q: Array in [[0.10, 0.96 * k], [0.22, 0.70 * k], [0.16, 0.40 * k], [0.34, 0.10], [0.46, 0.02]]: p.append([at + d * q[0] + Vector3.UP * q[1], Vector3(-d.z, 0, d.x), d])
		s.sweep(Shape.faces([Vector2(-0.025, -0.02), Vector2(-0.025, 0.02), Vector2(0.025, 0.02), Vector2(0.025, -0.02), Vector2(-0.025, -0.02)]), p)
	s.lathe(at + Vector3.UP * 0.38 * k, [[0.17, 0.0], [0.21, 0.0], [0.21, 0.04], [0.17, 0.04]], 12)
	var f := at + Vector3.UP * (0.92 * k + 0.24); fires.append(f); flames.append([f, 0.78, 1.10, rng.randf(), 48.0, 0.0]); flames.append([f + Vector3(0.10, 0, 0.05), 0.46, 0.62, rng.randf(), 28.0, 0.0])
	block(at + Vector3.UP * (0.92 * k + 0.1), Vector3(0.6, 0.18, 0.6)); block(at + Vector3.UP * (0.92 * k + 0.1), Vector3(0.6, 0.18, 0.6), PI / 4)
func cresset(s: Shape, at: Vector3, h := 1.75) -> void:           # a pole with a basket of fire
	s.kind = 4; s.id = 2
	for i in 3: var a := TAU * i / 3 + 0.3; var d := Vector3(cos(a), 0, sin(a)); s.box(at + d * 0.15 + Vector3.UP * 0.10, Basis(Vector3(-d.z, 0, d.x) * 0.022, (Vector3.UP * 0.75 - d).normalized() * 0.20, (Vector3.UP + d * 0.75).normalized() * 0.016), 0.01)
	s.lathe(at, [[0.035, 0.16], [0.024, 0.24], [0.022, h * 0.5 - 0.05], [0.045, h * 0.5 - 0.02], [0.045, h * 0.5 + 0.03], [0.022, h * 0.5 + 0.06], [0.022, h - 0.12], [0.06, h - 0.06], [0.13, h], [0.13, h + 0.03], [0.05, h + 0.03]], 8)
	for i in 7: var a := TAU * i / 7; var d := Vector3(cos(a), 0, sin(a)); s.box(at + d * 0.165 + Vector3.UP * (h + 0.16), Basis(Vector3(-d.z, 0, d.x) * 0.018, (Vector3.UP + d * 0.35).normalized() * 0.17, d * 0.009), 0.006)
	s.lathe(at + Vector3.UP * (h + 0.19), [[0.185, 0.0], [0.205, 0.0], [0.205, 0.03], [0.185, 0.03]], 12)
	s.id = 13; s.lathe(at + Vector3.UP * h, [[0.12, 0.04], [0.14, 0.12], [0.06, 0.20], [0.0, 0.21]], 9); s.id = 2
	var f := at + Vector3.UP * (h + 0.10); fires.append(f); flames.append([f, 0.50, 0.84, rng.randf(), 34.0, 0.0]); flames.append([f + Vector3(0.05, 0, 0.04), 0.30, 0.48, rng.randf(), 20.0, 0.0])
	block(at + Vector3.UP * (h + 0.02), Vector3(0.24, 0.12, 0.24)); block(at + Vector3.UP * h * 0.5, Vector3(0.05, h, 0.05))
func torch(s: Shape, at: Vector3, out: Vector3) -> void:         # an iron arm on the wall
	s.kind = 4; s.id = 2; var side := out.cross(Vector3.UP); s.box(at, Basis(side * 0.07, Vector3.UP * 0.17, out * 0.02), 0.012); s.box(at + out * 0.13 - Vector3.UP * 0.05, Basis(side * 0.018, (Vector3.UP * 0.4 + out).normalized() * 0.15, (Vector3.UP - out * 0.4).normalized() * 0.018), 0.008)
	var c := at + out * 0.26 - Vector3.UP * 0.12; s.lathe(c, [[0.03, -0.1], [0.05, 0.0], [0.09, 0.14], [0.11, 0.16], [0.11, 0.20], [0.08, 0.2]], 8); s.id = 13; s.lathe(c, [[0.08, 0.18], [0.0, 0.24]], 8); flames.append([c + Vector3.UP * 0.16, 0.36, 0.58, rng.randf(), 22.0, 0.0])
func wax(at: Vector3, size := 1.0, turn := 0.0) -> void:
	put("wax", at, turn, size, Color.WHITE)
	for i in 9:                                                     # wicks as in stones.glsl wx_heap
		var a := i * 2.4 + 0.5; var q := (0.05 + 0.052 * sqrt(i) * 1.5) * (0.0 if i < 1 else 1.0); var h11 := func(n: float) -> float: return fposmod(sin(n * 127.1) * 43758.5453, 1.0)
		var h: float = 0.09 + 0.24 * h11.call(i * 1.7 + 0.6) * (1.0 - (0.05 + 0.078 * sqrt(i)) * 1.4)
		if i in [4, 7]: continue
		flames.append([at + (Vector3(cos(a) * q, h + 0.008, sin(a) * 0.8 * q)).rotated(Vector3.UP, turn) * size, 0.05 * size, 0.105 * size, rng.randf(), 7.0, 1.0])

func _fires(s: Shape) -> void:
	brazier(s, Vector3(2.35, 0, -2.9)); light.lamp(Vector3(2.35, 1.75, -2.9), FIRE, 15.0, 11.0, true)
	brazier(s, Vector3(-2.5, 0, -8.7)); light.lamp(Vector3(-2.5, 1.75, -8.7), FIRE, 13.0, 10.0, true)
	cresset(s, Vector3(-1.95, 0, 4.3)); light.lamp(Vector3(-1.95, 2.32, 4.3), FIRE, 10.0, 9.5, true)
	torch(s, Vector3(-8.18, 2.75, -6.6), Vector3.RIGHT); light.lamp(Vector3(-7.8, 3.05, -6.6), FIRE, 7.0, 7.5)
	torch(s, Vector3(8.18, 2.75, -7.9), Vector3.LEFT); light.lamp(Vector3(7.8, 3.05, -7.9), FIRE, 6.0, 7.0)
	for q: Array in [[Vector3(-1.05, 0.89, -13.25), 1.3, 0.3], [Vector3(-0.5, 0.89, -13.12), 0.95, 1.4], [Vector3(0.75, 0.89, -13.2), 1.4, 2.0], [Vector3(1.25, 0.89, -13.6), 1.0, 0.0], [Vector3(-1.5, 0.75, -12.85), 1.1, 2.0], [Vector3(1.65, 0.75, -12.85), 1.2, 4.0], [Vector3(0.2, 0.75, -12.75), 0.9, 1.0]]: wax(q[0], q[1], q[2])
	light.lamp(Vector3(-0.9, 1.25, -12.5), CANDLE, 2.0, 4.6, false, 0.5); light.lamp(Vector3(1.3, 1.25, -12.5), CANDLE, 2.0, 4.6, false, 0.5)
	for q: Array in [[Vector3(-3.1, 0.0, -1.18), 1.35, 0.3], [Vector3(-2.72, 0.0, -1.5), 1.0, 2.3], [Vector3(-3.62, 0.0, -1.0), 0.9, 1.0]]: wax(q[0], q[1], q[2])
	light.lamp(Vector3(-2.75, 0.62, -0.95), CANDLE, 3.2, 5.5, true, 0.5)
	for q: Array in [[Vector3(4.15, 0.91, -3.7), 0.85, 0.3], [Vector3(4.85, 0.91, -5.3), 0.8, 2.3]]: wax(q[0], q[1], q[2])
	light.lamp(Vector3(4.2, 1.5, -4.0), CANDLE, 1.8, 4.5, false, 0.5)
	light.lamp(Vector3(1.9, 8.5, -7.4), Color(0.36, 0.60, 1.0), 16.0, 11.0, false, 0.0, false)             # the sky through the hole

func _chains(s: Shape) -> void:
	var t := TorusMesh.new(); t.inner_radius = 0.028; t.outer_radius = 0.05; t.rings = 5; t.ring_segments = 3; var list := []
	var link := func(p: Vector3, k: int, size: float) -> void: list.append([Transform3D(Basis(Vector3.UP, 0.6 + (PI / 2 if k % 2 else 0.0)) * Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3(0.75, 1, 1.35)).scaled(Vector3.ONE * size), p), Color(0.9, 0, 0)])
	for q: Array in [[Vector3(-1.5, 12.0, -4.5), 5.6, 1.5], [Vector3(2.6, 11.4, -2.2), 2.6, 1.3], [Vector3(-2.9, 11.2, -1.0), 4.1, 1.2], [Vector3(0.9, 12.2, -10.6), 3.2, 1.3], [Vector3(-2.4, 11.6, -9.4), 3.0, 1.2], [Vector3(3.0, 10.6, -9.6), 4.4, 1.2]]:
		var n := int(q[1] / (0.104 * q[2])); for i in n: link.call(q[0] + Vector3(sin(i * 0.05) * 0.03, -i * 0.104 * q[2], 0), i, q[2])
	many(t, _iron(), list)
	# a crown of candles on the longest chain, hanging askew
	s.kind = 4; s.id = 2; var c := Vector3(-1.5, 5.75, -4.5); var b := Basis.from_euler(Vector3(0.10, 0.3, -0.13)); var path := []
	for i in 25: var a := TAU * i / 24; var d := b * Vector3(cos(a), 0, sin(a)); path.append([c + d * 0.78, d, b.y])
	s.sweep(Shape.faces([Vector2(-0.02, -0.06), Vector2(-0.02, 0.06), Vector2(0.02, 0.06), Vector2(0.02, -0.06), Vector2(-0.02, -0.06)]), path)
	for i in 4: var a := TAU * i / 4; var d := b * Vector3(cos(a), 0, sin(a)); var x := (c + Vector3.UP * 0.75) - (c + d * 0.78); s.box(c + d * 0.39 + Vector3.UP * 0.375, Basis(x.cross(Vector3.UP).normalized() * 0.012, x * 0.5, x.cross(x.cross(Vector3.UP)).normalized() * 0.012), 0.006)
	for i in 8:
		var a := TAU * i / 8; var d := b * Vector3(cos(a), 0, sin(a)); var p := c + d * 0.78 + b.y * 0.06; s.id = 2; s.lathe(p, [[0.02, 0], [0.07, 0.03], [0.07, 0.05]], 7)
		if i in [2, 5]: continue
		s.id = 11; var h := 0.10 + 0.08 * rng.randf(); s.lathe(p, [[0.032, 0.03], [0.028, h], [0.0, h]], 6); flames.append([p + Vector3.UP * h, 0.065, 0.13, rng.randf(), 7.0, 1.0])
	light.lamp(c + Vector3.UP * 0.35, CANDLE, 2.6, 6.0, false, 0.5)
func _iron() -> ShaderMaterial: var m := Look.shader("plain"); m.set_shader_parameter("id", 2.0); m.set_shader_parameter("dark_density", 64.0); return m

func _banners() -> void:
	var g := PlaneMesh.new(); g.size = Vector2.ONE; g.subdivide_width = 11; g.subdivide_depth = 14; var i := 0; var s := Shape.new(); s.kind = 4; s.id = 3
	for q: Array in [[Vector3(-3.45, 7.55, -4.4), 1.25, 3.9, 0.15], [Vector3(3.45, 7.35, -4.6), 1.25, 3.3, -0.2], [Vector3(-3.35, 7.7, -9.4), 1.2, 3.6, 0.1], [Vector3(3.4, 7.7, -0.2), 1.2, 3.4, -0.12]]:
		var m := MeshInstance3D.new(); m.mesh = g; m.material_override = Look.shader("cloth"); m.material_override.set_shader_parameter("size", Vector2(q[1], q[2])); m.position = q[0]; m.rotation.y = q[3]; m.custom_aabb = AABB(Vector3(-1.5, -5, -1), Vector3(3, 6, 2)); add_child(m); i += 1
		var b := Basis(Vector3.UP, q[3]); s.box(q[0] + Vector3.UP * 0.02, b.scaled_local(Vector3(q[1] * 0.62, 0.025, 0.025)), 0.01)
		for e: float in [-0.55, 0.55]: s.box(q[0] + b.x * e * q[1] + Vector3.UP * 1.9, Basis(Vector3.RIGHT * 0.008, Vector3.UP * 1.9, Vector3.BACK * 0.008), 0.004)
	var r := MeshInstance3D.new(); r.mesh = s.mesh(); r.material_override = stone; add_child(r)
