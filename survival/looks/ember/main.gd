extends Node
## The key scene of EMBERGLASS. name=value behind --:  mode=dusk|day|night  cam=sink|play|close  out=<png>  t=<seconds of wind>  film=<prefix> n= every=   size of the window = size of the picture
const STANDS := {dusk = Vector3(-9, 10.5, -24), day = Vector3(-7.0, 9.4, -19.5), night = Vector3(-70, 12, -34)}
var a := {}; var t := 0.0; var v3: SubViewport; var vs: SubViewport; var world: Node3D; var cam: Camera3D; var mats := {}; var meshes := {}; var nodes := {}; var mode := "dusk"; var lamp := Vector3.ZERO; var frame := 0; var round_img: Array = []; var base := {}
func G(k: String, v: Variant) -> void: RenderingServer.global_shader_parameter_set(k, v)
static func L(h: String, g := 1.0) -> Color:                    # the light that the last pass turns into just this colour (times g)
	var c := Color(h).srgb_to_linear(); return Color(-log(1.0 - c.r * 0.97) / 1.25 * g, -log(1.0 - c.g * 0.97) / 1.25 * g, -log(1.0 - c.b * 0.97) / 1.25 * g)
# rows of stops: [where, colour, strength]
const LAMP := [[0, "#FFF0B8", 2.0], [9, "#FFD56A", 1.10], [16, "#FFBA40", 0.92], [21, "#FF9F45", 0.82], [25, "#FF8660", 0.74], [28, "#F87A88", 0.72], [30.6, "#B268DC", 0.64], [32.8, "#5A68D8", 0.28], [35, "#3060B0", 0.0], [48, "#000000", 0.0]]
const NOONLIGHT := [[0, "#FFF4C8", 2.1], [12, "#FFE690", 1.30], [20, "#FFDC7A", 1.20], [27, "#FFC862", 1.05], [32, "#FF9F60", 0.85], [36, "#F87A88", 0.66], [40, "#9068D8", 0.36], [44, "#3060B0", 0.0], [48, "#000000", 0.0]]
const DUSK := [LAMP,
	[[0, "#B48AD0", 0.60], [16, "#8E72CC", 0.52], [24, "#7C64C8", 0.50], [30, "#5E68C8", 0.52], [35, "#2F86B0", 0.58], [48, "#237C9C", 0.56]],
	[[0, "#D08058", 0.40], [16, "#A85878", 0.34], [26, "#743C88", 0.32], [33, "#2E4090", 0.32], [48, "#183E78", 0.32]],
	[[0.0, "#FFE49C", 1.0], [0.045, "#FFCB78", 1.0], [0.10, "#FFA06C", 1.0], [0.155, "#F58CA0", 1.0], [0.205, "#B890DC", 1.0], [0.26, "#62A0CE", 1.0], [0.32, "#2A8CA0", 1.0], [0.5, "#1F7088", 1.0], [1.0, "#1F6A8A", 1.0]],
	[[0.0, "#FFAE70", 1.0], [0.07, "#F98A80", 1.0], [0.14, "#CC78B8", 1.0], [0.20, "#7A6CC8", 1.0], [0.28, "#2A5CA0", 1.0], [0.4, "#1D4A86", 1.0], [1.0, "#1D4A86", 1.0]],
	[[0.0, "#8E5CC0", 1.0], [0.12, "#5E4CB0", 1.0], [0.25, "#2C3C92", 1.0], [1.0, "#243A80", 1.0]]]
const DAY := [NOONLIGHT,
	[[0, "#BFD0E8", 0.72], [24, "#A8B8E4", 0.66], [32, "#8C8CD8", 0.58], [38, "#5E78C8", 0.54], [48, "#2F86B0", 0.56]],
	[[0, "#E0A868", 0.46], [22, "#D09068", 0.42], [32, "#A85878", 0.36], [40, "#4A4090", 0.32], [48, "#183E78", 0.32]],
	[[0.0, "#FFF0B4", 1.0], [0.07, "#FFE08A", 1.0], [0.15, "#FFC880", 1.0], [0.22, "#FFA888", 1.0], [0.28, "#E090B0", 1.0], [0.35, "#90A0D8", 1.0], [0.45, "#3C98B8", 1.0], [1.0, "#1F7090", 1.0]],
	[[0.0, "#FFD890", 1.0], [0.10, "#FFC08C", 1.0], [0.19, "#F0A0A4", 1.0], [0.27, "#B090CC", 1.0], [0.35, "#6888CC", 1.0], [0.5, "#2A5CA0", 1.0], [1.0, "#1D4A86", 1.0]],
	[[0.0, "#F0B4A0", 1.0], [0.12, "#C898C0", 1.0], [0.25, "#7C80CC", 1.0], [0.4, "#3C50A0", 1.0], [1.0, "#243A80", 1.0]]]
const NIGHT := [[[0, "#000000", 0.0], [48, "#000000", 0.0]],
	[[0, "#2E8FA8", 0.62], [48, "#2E8FA8", 0.62]], [[0, "#3A3F9C", 0.50], [48, "#3A3F9C", 0.50]],
	[[0.0, "#FFC070", 1.0], [0.06, "#D89088", 0.95], [0.13, "#7C90B4", 1.0], [0.24, "#3C9CAE", 1.0], [0.6, "#2A7F98", 1.0], [1.0, "#236A88", 1.0]],
	[[0.0, "#5A7CB0", 1.0], [0.12, "#2F6CA0", 1.0], [0.4, "#1F5590", 1.0], [1.0, "#1D4480", 1.0]],
	[[0.0, "#2C3C92", 1.0], [0.5, "#232C78", 1.0], [1.0, "#26266C", 1.0]]]
func ramps(r: Array) -> ImageTexture:
	var im := Image.create_empty(256, 6, false, Image.FORMAT_RGBAH)
	for j in 6:
		var s: Array = r[j]; var w := 48.0 if j < 3 else 1.0
		for i in 256:
			var u := i / 255.0 * w; var k := 0
			while k < s.size() - 2 and u > float(s[k + 1][0]): k += 1
			var f := smoothstep(0.0, 1.0, clampf((u - float(s[k][0])) / (float(s[k + 1][0]) - float(s[k][0])), 0, 1)) * 0.5 + 0.5 * clampf((u - float(s[k][0])) / (float(s[k + 1][0]) - float(s[k][0])), 0, 1)
			im.set_pixel(i, j, L(s[k][1], s[k][2]).lerp(L(s[k + 1][1], s[k + 1][2]), f))
	return ImageTexture.create_from_image(im)
func mesh(n: String) -> Array:                                  # [fine, coarse]
	if meshes.has(n): return meshes[n]
	var f := FileAccess.open("res://mesh/%s.bin" % n, FileAccess.READ); var k := f.get_32(); var hd := []; for i in k: hd.append([f.get_32(), f.get_32()])
	var o := []
	for h: Array in hd:
		var v: int = h[0]; var q := []; q.resize(Mesh.ARRAY_MAX); q[Mesh.ARRAY_VERTEX] = f.get_buffer(v * 12).to_vector3_array(); q[Mesh.ARRAY_NORMAL] = f.get_buffer(v * 12).to_vector3_array(); q[Mesh.ARRAY_TEX_UV] = f.get_buffer(v * 8).to_vector2_array(); q[Mesh.ARRAY_TEX_UV2] = f.get_buffer(v * 8).to_vector2_array()
		var c := f.get_buffer(v * 4); var cl := PackedColorArray(); cl.resize(v); for i in v: cl[i] = Color8(c[i * 4], c[i * 4 + 1], c[i * 4 + 2], c[i * 4 + 3])
		q[Mesh.ARRAY_COLOR] = cl; q[Mesh.ARRAY_INDEX] = f.get_buffer(int(h[1]) * 4).to_int32_array(); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q); o.append(m)
	meshes[n] = o; return o
func put(n: String, mat: String, buf: PackedFloat32Array, cast := false, as_ := "") -> MultiMeshInstance3D:
	var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.use_custom_data = true; m.mesh = mesh(n)[1 if cast else 0]; m.instance_count = buf.size() / 20; m.buffer = buf
	var i := MultiMeshInstance3D.new(); i.multimesh = m; i.material_override = mats[mat]; i.custom_aabb = AABB(Vector3.ONE * -300, Vector3.ONE * 600); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if cast: i.layers = 2
	world.add_child(i); nodes[(as_ if as_ else n) + ("*" if cast else "")] = i; return i
static func one(x: Transform3D, c := Color.WHITE, k := Color(0, 0, 0, 0)) -> PackedFloat32Array:
	var b := x.basis; var o := x.origin; return PackedFloat32Array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, c.r, c.g, c.b, c.a, k.r, k.g, k.b, k.a])
static func rot(x: float, y: float, z: float) -> Basis: return Basis.from_euler(Vector3(deg_to_rad(x), deg_to_rad(y), deg_to_rad(z)))
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	mode = a.get("mode", "dusk"); t = float(a.get("t", "3.3")); var rs := RenderingServer; var t0 := Time.get_ticks_msec()
	var im := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8); im.fill(Color.WHITE)
	for k: String in ["g_ramp", "g_shade", "g_round"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_SAMPLER2D, ImageTexture.create_from_image(im))
	for k: String in ["g_lamp", "g_fire", "g_edge", "g_air"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC4, Vector4.ZERO)
	for k: String in ["g_eye", "g_side"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC3, Vector3.ONE)
	for k: String in ["g_time", "g_night"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)
	var size := get_window().size; v3 = SubViewport.new(); v3.own_world_3d = true; v3.size = size; v3.msaa_3d = Viewport.MSAA_4X if a.get("aa", "1") == "1" else Viewport.MSAA_DISABLED; v3.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v3.positional_shadow_atlas_size = 0
	vs = SubViewport.new(); vs.size = Vector2i(2048, 1024); vs.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vs.positional_shadow_atlas_size = 0; v3.add_child(vs); add_child(v3); world = Node3D.new(); v3.add_child(world)
	cam = Camera3D.new(); cam.near = 0.3; cam.far = 400; cam.cull_mask = 1; world.add_child(cam); var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color.BLACK; env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; cam.environment = env
	var c2 := Camera3D.new(); c2.cull_mask = 2; c2.projection = Camera3D.PROJECTION_ORTHOGONAL; c2.size = 400; c2.far = 900; c2.position = Vector3(0, 400, 0); c2.rotation.x = -PI / 2; vs.add_child(c2); var e2 := Environment.new(); e2.background_mode = Environment.BG_COLOR; e2.background_color = Color.WHITE; c2.environment = e2; G("g_shade", vs.get_texture())
	for k: String in ["thing", "ground", "cloth", "sky", "spark", "cast"]: mats[k] = ShaderMaterial.new(); mats[k].shader = load("res://shade/%s.gdshader" % k)
	mats.sky.render_priority = -50; mats.cloth.render_priority = 5; mats.spark.render_priority = 10
	var mask := Image.create_from_data(512, 512, false, Image.FORMAT_RGBAF, FileAccess.get_file_as_bytes("res://mesh/mask.bin")); mask.convert(Image.FORMAT_RGBAH)
	mats.ground.set_shader_parameter("mask", ImageTexture.create_from_image(mask))
	scene(); lights()
	# the three small passes of the glow, then the last
	var g := []; var src: ViewportTexture = v3.get_texture()
	for i in 3:
		var v := SubViewport.new(); v.size = size / 4; v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v); var r := ColorRect.new(); r.size = v.size; var m := ShaderMaterial.new(); m.shader = load("res://shade/glow.gdshader"); r.material = m; v.add_child(r)
		m.set_shader_parameter("src", src); m.set_shader_parameter("step_", [Vector2(0.5 / size.x, 0.5 / size.y), Vector2(4.0 / size.x, 0) * size.y / 780.0, Vector2(0, 4.0 / size.y) * size.y / 780.0][i]); m.set_shader_parameter("cut", 2.6 if i == 0 else 0.0); src = v.get_texture()
	var f := ColorRect.new(); f.size = size; var mf := ShaderMaterial.new(); mf.shader = load("res://shade/final.gdshader"); mf.set_shader_parameter("src", v3.get_texture()); mf.set_shader_parameter("glow", src); f.material = mf; add_child(f); mats.final = mf; mf.set_shader_parameter("sat", 1.28 if mode == "night" else 1.08)
	if a.has("pad"): add_child(load("res://pad.gd").new())
	print("made in ", Time.get_ticks_msec() - t0, " ms")
func scene() -> void:
	put("ground", "ground", one(Transform3D.IDENTITY)); var sp := SphereMesh.new(); sp.radius = 1; sp.height = 2; sp.radial_segments = 24; sp.rings = 12; meshes["sky"] = [sp, sp]; put("sky", "sky", one(Transform3D.IDENTITY))
	var all := FileAccess.get_file_as_bytes("res://mesh/place.bin").to_float32_array()
	for q: Dictionary in JSON.parse_string(FileAccess.get_file_as_string("res://mesh/place.json")):
		if q.front:
			if a.get("cam", "sink") != "play": continue
			q["as"] = q.mesh + "_f"
		if a.get("tier", "high") == "mid" and q.mesh in ["tuft", "tuftm", "tuftf", "rosette"]: q.n = int(float(q.n) * 0.42)
		if a.get("tier", "high") == "mid" and q.mesh == "hedge": q.mesh = "hedgef"; q["as"] = "hedge2"
		var b := all.slice(int(q.at), int(q.at) + int(q.n) * 20); put(q.mesh, q.mat, b, false, q.get("as", ""))
		if q.cast: put(q.mesh, "cast", b, true, q.get("as", ""))
	noon(Vector3(4.0, 0, 5.0) if mode == "day" else Vector3.ZERO, 0.0)
	float_boulder()
	# cut shadows
	var p0 := Vector3(-6, 2.2, -2); var d := Vector3(4.5, 0, -1.5); var yaw := rad_to_deg(atan2(1.5, 4.5)); var k := 0
	for q: Array in [["goose", 0.235, 1.0, 1.0], ["key", 0.475, 1.05, 0.0], ["oak", 0.735, 1.0, 0.0]]: put(q[0], "cloth", one(Transform3D(rot(0, yaw, 0).scaled(Vector3.ONE * q[2]), p0 + d * q[1] + Vector3(0, -0.30 * 4 * q[1] * (1 - q[1]) * 0.55 - 0.03, 0)), Color.WHITE, Color(q[3], k, 0, 0))); k += 1
	if mode == "night": put("dog", "cloth", one(Transform3D(rot(-4, 22, 0).scaled(Vector3.ONE * 0.98), Vector3(3.55, 0.0, 1.35)), Color.WHITE, Color(2, 0, 0, 0)))
	else: put("dog", "cloth", one(Transform3D(rot(-88, 10, 0).scaled(Vector3(1.0, 1.3, 1)), Vector3(3.0, 0.07, 2.36)), Color.WHITE, Color(2, 0, 0, 0)))
	# motes, sparks, halos
	var r := RandomNumberGenerator.new(); r.seed = 4; var b := PackedFloat32Array(); var S := func(p: Vector3, s: float, c: Color, x: float) -> void: b.append_array(one(Transform3D(Basis().scaled(Vector3.ONE * s), p), c, Color(x, r.randf(), 0, 0)))
	for i in 46: S.call(Vector3(r.randf_range(-13, 12), r.randf_range(0.5, 5.0), r.randf_range(-17, 5)), r.randf_range(0.022, 0.055), Color.WHITE, 0.0)
	for i in 12: S.call(Vector3(0, 0.5, 0), 0.028, Color.WHITE, 2.0)
	if mode != "night": S.call(lamp, 7.5, Color(0.95, 0.46, 0.14) * 0.22, 1.0); S.call(lamp, 2.9, Color(1.0, 0.62, 0.22) * 0.38, 1.0)
	S.call(Vector3(0, 0.6, 0), 2.4 if mode == "night" else 1.5, Color(1.0, 0.36, 0.08) * (0.45 if mode == "night" else 0.35), 1.0)
	var qm := QuadMesh.new(); qm.size = Vector2(2, 2); meshes["spark"] = [qm, qm]; put("spark", "spark", b); halo = b.size() / 20 - 3
var halo := 0
func rope(h: Vector3, e: Vector3) -> void:                       # a straight rope mesh along +x of its own length, laid from h to e
	var l := Vector3(1.49, 1.19, -1.27); var q := Quaternion(l.normalized(), (e - h).normalized()); nodes.rope.multimesh.buffer = one(Transform3D(Basis(q).scaled(Vector3.ONE * (e - h).length() / l.length()), h))
func noon(at: Vector3, go: float) -> void:                       # go 0..1: one stride. The back boot comes up, swings past and is set down; the body and the lamp move with him
	if mode == "night": return
	var s := smoothstep(0.0, 1.0, go); var body := at + Vector3(-9.0 * go, 0.5 * sin(go * PI), 0); var toe := Vector3(-2.2, 0, 0); var b := Basis(Vector3.BACK, deg_to_rad(18.0 + 16.0 * sin(go * PI) - 18.0 * s))
	var x := Transform3D(rot(0, 6, 0), Vector3(-1, 0, -30) + at); var y := Transform3D(b, Vector3(8.0 - 18.0 * s, 2.6 * sin(go * PI), -33) + at + toe - b * toe); var w := one(x); w.append_array(one(y)); var legs := PackedFloat32Array(); var k := 0
	for q: Transform3D in [x, y]:
		var p: Vector3 = q * Vector3(1.35, 5.9, 0); var hip := body + Vector3(2.9 + 2.0 * k, 15.6, -31.3 - 0.4 * k); var d := hip - p; var u := d.normalized(); var side := u.cross(Vector3.BACK).normalized(); legs.append_array(one(Transform3D(Basis(side, d / 10.0, side.cross(u)), p))); k += 1
	lamp = STANDS[mode] + body - at; var c := Transform3D(Basis(), Vector3(0, 0, -31) + body); var l := Transform3D(rot(0, 12, 3.0 + 4.0 * sin(t * 1.4)) if go > 0.0 else rot(0, 12, 3), lamp); var po := Transform3D(Basis(), lamp)
	for q: Array in [["boot", w], ["leg", legs], ["noon", one(c)], ["lamp", one(l)], ["pole", one(po)]]:
		if nodes.has(q[0]): nodes[q[0]].multimesh.buffer = q[1]
		else: put(q[0], "thing", q[1])
func float_boulder() -> void:                                     # it drifts, he holds
	var bo := Vector3(3.2, 3.0, -1.4) + Vector3(sin(t * 0.9) * 0.10, sin(t * 1.3) * 0.11, cos(t * 0.7) * 0.08); var m := one(Transform3D(rot(8 + 2 * sin(t), 30 + 5 * sin(t * 0.6), 10 + 3 * sin(t * 1.1)), bo))
	if not nodes.has("boulder"): put("boulder", "thing", m); put("boulder", "cast", m, true); put("rope", "thing", one(Transform3D.IDENTITY))
	nodes.boulder.multimesh.buffer = m; nodes["boulder*"].multimesh.buffer = m; var br := Transform3D(rot(0, 112, 0) * rot(-2.0 * sin(t * 1.3), 0, 0), Vector3(1.5, 0, 0.2))
	nodes.bram.multimesh.buffer = one(br); nodes["bram*"].multimesh.buffer = one(br); rope(br * Vector3(0, 1.43, 0.46), bo + Vector3(-0.02, -0.66, 0.05))
func lights() -> void:
	if mode == "night": lamp = STANDS.night
	var n := mode == "night"; G("g_ramp", ramps(NIGHT if n else DUSK if mode == "dusk" else DAY)); G("g_lamp", Vector4(lamp.x, lamp.y, lamp.z, 0.0 if n else 1.0)); G("g_night", 1.0 if n else 0.0); G("g_air", Vector4(17, 0.0125, 0.26, 2.0) if n else Vector4(22, 0.0075, 0.08, 1.6))
	var ed := Vector3(-0.86, 0.25, -0.36).normalized(); G("g_edge", Vector4(ed.x, ed.y, ed.z, 3.4 if n else 0.0))
	# what stands round the fire, as circles
	var b := PackedFloat32Array(); b.resize(1024); for i in 512: b[i * 2] = 1e4
	for o: Array in [[-1.8, 1.15, 0.33, 1.15], [1.45, 0.25, 0.27, 1.6], [2.6, -1.6, 0.55, 0.72], [-6.1, -2, 0.07, 2.2], [-1.45, -3.5, 0.07, 2.2], [3.9, -2.3, 0.3, 1.0], [4.3, -2.0, 0.28, 0.9], [-7.6, -5.4, 0.5, 0.4], [-0.62, -1.18, 0.2, 0.36], [3.75, 2.3, 0.25, 0.5], [-4.5, 1.0, 0.9, 0.3]]:
		var d := Vector2(o[0], o[1]); var l := d.length(); var w := asin(minf(1.0, o[2] / l)); var m := (d.angle() / TAU + 0.5) * 512.0; var k := int(ceilf(w / TAU * 512.0))
		for i in range(int(m) - k, int(m) + k + 1): var j := posmod(i, 512) * 2; if l < b[j]: b[j] = l; b[j + 1] = o[3]
	G("g_round", ImageTexture.create_from_image(Image.create_from_data(512, 1, false, Image.FORMAT_RGF, b.to_byte_array())))
func view() -> void:
	match a.get("cam", "sink"):
		"play": var p := deg_to_rad(46.0); cam.fov = 38; cam.position = Vector3(0, sin(p), cos(p)) * 15.0; cam.rotation = Vector3(-p, 0, 0)
		"close": cam.fov = 27; cam.position = Vector3(float(a.get("x", "-0.05")), 1.95, 6.7); cam.rotation = Vector3(deg_to_rad(-9.5), deg_to_rad(0.5), 0)
		"free": cam.fov = float(a.get("fov", "30")); cam.position = Vector3(float(a.x), float(a.y), float(a.z)); cam.look_at(Vector3(float(a.lx), float(a.ly), float(a.lz)))
		_: cam.fov = 46; cam.position = Vector3(0, 4.6, 9.5); cam.rotation = Vector3(deg_to_rad(-10), 0, 0)
	G("g_eye", cam.position); var s := Vector2(lamp.x - cam.position.x, lamp.z - cam.position.z).normalized(); G("g_side", Vector3(s.x, 0, s.y)); G("g_time", t); G("g_fire", Vector4(0, 0.62, 0, ({dusk = 3.3, day = 0.5, night = 9.5}[mode]) * (1.0 + 0.07 * sin(t * 9.0) + 0.05 * sin(t * 14.3))))
func film(i: int) -> void:                                      # picture i of the strip
	t = float(a.get("t", "3.3")) + i * float(a.get("every", "0.3")); float_boulder(); noon(Vector3(4.0, 0, 5.0) if mode == "day" else Vector3.ZERO, clampf(i * float(a.get("go", "0.075")), 0, 1)); G("g_lamp", Vector4(lamp.x, lamp.y, lamp.z, 0.0 if mode == "night" else 1.0))
	if mode != "night":
		for k in 2: var q: Transform3D = nodes.spark.multimesh.get_instance_transform(halo + k); q.origin = lamp; nodes.spark.multimesh.set_instance_transform(halo + k, q)
var t1 := 0
func _process(_d: float) -> void:
	frame += 1; view()
	if a.has("film"):
		var n := int(a.get("n", "6")); var i := frame / 4; if i >= n: get_tree().quit(); return
		if frame % 4 == 0: film(i)
		if frame % 4 == 3: await RenderingServer.frame_post_draw; get_window().get_texture().get_image().save_png("%s%d.png" % [a.film, i])
		return
	if a.has("clock"):
		if frame == 10: t1 = Time.get_ticks_usec()
		if frame == 30: print("CLOCK %.1f ms a picture" % ((Time.get_ticks_usec() - t1) / 20000.0)); get_tree().quit()
		return
	if frame == 6 and a.has("out"):
		await RenderingServer.frame_post_draw; get_window().get_texture().get_image().save_png(a.out); var n := func(v: SubViewport, k: int) -> int: return RenderingServer.viewport_get_render_info(v.get_viewport_rid(), 0, k)
		print("COST picture: triangles %d draws %d | lamp's picture: triangles %d draws %d" % [n.call(v3, 1), n.call(v3, 2), n.call(vs, 1), n.call(vs, 2)])
		if a.has("info"): for k: String in nodes: var m: MultiMesh = nodes[k].multimesh; print("  %s x%d = %d" % [k, m.instance_count, m.instance_count * (m.mesh.surface_get_array_index_len(0) / 3 if m.mesh is ArrayMesh else 2)])
		if a.has("shade"): vs.get_texture().get_image().save_png(a.shade)
		get_tree().quit()
