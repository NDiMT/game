extends Node
# THE DAY IS LEAVING THE CAMP, in cloth. view=dusk|night|day|above|close|face  t=<seconds>  out=<png>  film=<prefix> n= every=  ui=1
const V := {
	"dusk": {lamp = Vector4(-9, 9.7, -24, 1.0), fire = .46, edge = Vector4(-.6, .1, -.6, 0.0), mood = Vector4(1.0, 17, .022, 1.15), expo = 1.15, cam = [Vector3(0, 4.6, 9.5), -10.0, 46.0, 0.0]},
	"night": {lamp = Vector4(-62, 9.7, -40, 0.0), fire = 1.7, edge = Vector4(-.90, .16, -.40, 1.0), mood = Vector4(0.0, 14, .026, 1.10), expo = 1.30, cam = [Vector3(0, 4.6, 9.5), -10.0, 46.0, 0.0]},
	"day": {lamp = Vector4(-7, 9.7, -19.5, 1.0), fire = .25, edge = Vector4(-.6, .1, -.6, 0.0), mood = Vector4(1.9, 24, .013, 1.2), expo = 1.0, cam = [Vector3(0, 4.6, 9.5), -9.2, 46.0, 0.0]},
	"above": {lamp = Vector4(-9, 9.7, -24, 1.0), fire = .46, edge = Vector4(-.6, .1, -.6, 0.0), mood = Vector4(1.0, 20, .012, 1.15), expo = 1.12, cam = [Vector3(1.2, 11.4, 10.0), -46.0, 38.0, 0.0]},
	"close": {lamp = Vector4(-9, 9.7, -24, 1.0), fire = .46, edge = Vector4(-.6, .1, -.6, 0.0), mood = Vector4(1.0, 15, .030, 1.15), expo = 1.12, cam = [Vector3(-.15, 1.75, 5.1), -9.0, 42.0, 0.0]},
}
const PANES: Array[Vector3] = [Vector3(12.7, 1.0, -13.5), Vector3(10.7, 1.0, -15.0), Vector3(17.5, 1.2, -17.6), Vector3(15.8, 1.3, -19.4)]; var a := {}; var mats := {}; var world: Node3D; var v3: SubViewport; var vs: SubViewport; var v1: SubViewport; var v2: SubViewport; var cam: Camera3D; var view := "dusk"; var t := 3.0; var f := 0; var node := {}; var ended := false; var cost0 := 0
func bin(n: String) -> PackedByteArray: return FileAccess.get_file_as_bytes("res://data/%s.bin" % n)
func mesh(n: String) -> ArrayMesh:
	var b := bin(n); var nv := b.decode_s32(0); var ni := b.decode_s32(4); var o := 8; var q := []; q.resize(Mesh.ARRAY_MAX)
	var vec := func(from: int, c: int) -> PackedVector3Array: return b.slice(from, from + c * 12).to_vector3_array()
	q[Mesh.ARRAY_VERTEX] = vec.call(o, nv); o += nv * 12; q[Mesh.ARRAY_NORMAL] = vec.call(o, nv); o += nv * 12; q[Mesh.ARRAY_TEX_UV] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8
	var cl := PackedColorArray(); cl.resize(nv); for i in nv: cl[i] = Color8(b[o + i * 4], b[o + i * 4 + 1], b[o + i * 4 + 2], b[o + i * 4 + 3])
	o += nv * 4; var cu := b.slice(o, o + nv * 4)
	if n.begins_with("house") and view != "day":                     # somebody left the light on: the dark panes burn amber when the day has gone
		for i in nv: if absf(cl[i].r - .173) + absf(cl[i].g - .204) + absf(cl[i].b - .251) < .03: cl[i] = Color(1, .62, .18, 1); cu[i * 4 + 3] = 105 if view == "night" else 46
	q[Mesh.ARRAY_COLOR] = cl; q[Mesh.ARRAY_CUSTOM0] = cu; o += nv * 4; q[Mesh.ARRAY_INDEX] = b.slice(o, o + ni * 4).to_int32_array()
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q, [], {}, Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); return m
func put(n: String, me: Mesh, mat: String, rows: PackedFloat32Array, cast := false, pri := 0) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = me; mm.instance_count = rows.size() / 20; mm.buffer = rows
	var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = mats[mat]; i.name = n; i.sorting_offset = pri; world.add_child(i); node[n] = i
	if cast: var s := MultiMeshInstance3D.new(); s.multimesh = mm; s.material_override = mats.cast; s.layers = 2; s.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); world.add_child(s); node["~" + n] = s
	return i
func one(x := Transform3D(), own := Color(0, 0, 0, 0), c := Color.WHITE) -> PackedFloat32Array:
	var b := x.basis; var o := x.origin; return PackedFloat32Array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, c.r, c.g, c.b, 1, own.r, own.g, own.b, own.a])
func tex(n: String, s: int) -> ImageTexture: var i := Image.create_from_data(s, s, false, Image.FORMAT_RGBA8, bin(n)); return ImageTexture.create_from_image(i)
func sub(size: Vector2i, own := false) -> SubViewport: var v := SubViewport.new(); v.size = size; v.own_world_3d = own; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; return v
func pass_(v: SubViewport, sh: Shader, par: Dictionary) -> void:
	var r := ColorRect.new(); r.size = v.size; var m := ShaderMaterial.new(); m.shader = sh; for k: String in par: m.set_shader_parameter(k, par[k])
	r.material = m; v.add_child(r)
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	view = a.get("view", "dusk"); t = float(a.get("t", "3.0")); var W := get_window().size; var rs := RenderingServer
	var L := []; var cb := bin("cloth"); var o := 0; for k in 8: var sz := 87380 * 1; sz = 349524; L.append(Image.create_from_data(256, 256, true, Image.FORMAT_RGBA8, cb.slice(o, o + sz))); o += sz
	var ta := Texture2DArray.new(); ta.create_from_images(L); rs.global_shader_parameter_add("s_cloth", rs.GLOBAL_VAR_TYPE_SAMPLER2DARRAY, ta)
	var white := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8); white.fill(Color.WHITE); rs.global_shader_parameter_add("s_shade", rs.GLOBAL_VAR_TYPE_SAMPLER2D, ImageTexture.create_from_image(white))
	for k: String in ["s_lamp", "s_from", "s_span", "s_fire", "s_edge", "s_mood"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 1, 0, 1))
	rs.global_shader_parameter_add("s_eye", rs.GLOBAL_VAR_TYPE_VEC3, Vector3.ZERO); rs.global_shader_parameter_add("s_time", rs.GLOBAL_VAR_TYPE_FLOAT, t)
	v3 = sub(W, true); add_child(v3); world = Node3D.new(); v3.add_child(world); cam = Camera3D.new(); cam.near = .3; cam.far = 220; cam.cull_mask = 1; world.add_child(cam); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; cam.environment = e
	vs = sub(Vector2i(2048, 1024)); v3.add_child(vs); var c2 := Camera3D.new(); c2.cull_mask = 2; c2.far = 900; var e2 := Environment.new(); e2.background_mode = Environment.BG_COLOR; e2.background_color = Color.WHITE; c2.environment = e2; vs.add_child(c2); rs.global_shader_parameter_set("s_shade", vs.get_texture())
	for k: String in ["thing", "ground", "silk", "fuzz", "cast", "sky", "air"]: mats[k] = ShaderMaterial.new(); mats[k].shader = load("res://%s.gdshader" % k)
	mats.ground.set_shader_parameter("map_a", tex("land_a", 1024)); mats.ground.set_shader_parameter("map_b", tex("land_b", 1024)); mats.ground.render_priority = 0; mats.air.render_priority = 3; mats.fuzz.render_priority = 1; mats.silk.render_priority = 2; mats.sky.render_priority = -10
	_build()
	var S: Dictionary = V[view]; rs.global_shader_parameter_set("s_lamp", S.lamp); rs.global_shader_parameter_set("s_edge", Vector4(S.edge.x, S.edge.y, S.edge.z, S.edge.w)); rs.global_shader_parameter_set("s_mood", S.mood)
	var C: Array = S.cam; cam.position = C[0]; cam.rotation_degrees = Vector3(C[1], C[3], 0); cam.fov = C[2]
	if a.has("at"): var q: PackedFloat64Array = str(a.at).split_floats(","); cam.position = Vector3(q[0], q[1], q[2]); cam.rotation_degrees = Vector3(q[3], q[4], 0); cam.fov = q[5]
	rs.global_shader_parameter_set("s_eye", cam.position); var night := view == "night"
	rs.global_shader_parameter_set("s_from", Vector4(0, .62, 0, 1) if night else Vector4(S.lamp.x, S.lamp.y, S.lamp.z, 0)); rs.global_shader_parameter_set("s_span", Vector4(PI, PI, -2.2, 3.2) if night else Vector4(0, 1.9 if view != "day" else PI, -2.6, .7))
	var q4 := Vector2i(W.x / 4, W.y / 4); v1 = sub(q4); v2 = sub(q4); add_child(v1); add_child(v2); var gl: Shader = load("res://glow.gdshader"); pass_(v1, gl, {src = v3.get_texture(), dir = Vector2(1.5 / q4.x, 0), first = 1.0}); pass_(v2, gl, {src = v1.get_texture(), dir = Vector2(0, 1.5 / q4.y), first = 0.0})
	var r := ColorRect.new(); r.size = W; var m := ShaderMaterial.new(); m.shader = load("res://grade.gdshader"); m.set_shader_parameter("src", v3.get_texture()); m.set_shader_parameter("glow", v2.get_texture()); m.set_shader_parameter("expo", S.expo); m.set_shader_parameter("sat", 1.30 if night else 1.06); m.set_shader_parameter("tint", Vector3(.90, 1.0, 1.10) if night else Vector3.ONE); r.material = m; add_child(r)
	if a.has("ui"): _ui(Vector2(W))
func _build() -> void:
	var night := view == "night"; var day := view == "day"; var Z := Transform3D()
	var sk := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 1; sm.height = 2; sm.radial_segments = 24; sm.rings = 12; sk.mesh = sm; sk.material_override = mats.sky; sk.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); world.add_child(sk)
	put("ground", mesh("ground"), "ground", one()); put("sewn", mesh("sewn"), "thing", one())
	if a.has("walk"): _walk(int(a.walk))
	for k: String in ["camp", "line", "leanto", "bed", "tree1", "tree2", "house1", "house2", "hedges", "poles", "boulder", "bram", "tuck", "rope"]:
		if a.has("walk") and k in ["bram", "rope"]: continue
		put(k, mesh(k), "thing", one(Z, Color(1, 0, 0, 0) if k.begins_with("house") else Color(0, 0, 0, 0)), k != "boulder" and k != "rope")
	if not night:                                                   # he is never in the lamp's picture: he throws no shadow
		var go := Transform3D() if not day else Transform3D(Basis(), Vector3(2, 0, 4.5)); put("boots", mesh("boots"), "thing", one(go, Color(0, .55, 0, 0))); put("coat", mesh("coat"), "thing", one(go, Color(0, .35, 0, 0))); put("lamp", mesh("lamp"), "thing", one(go))
	for k: String in ["tuft_loop", "tuft_tall", "tuft_far", "flower"]:
		var tr := bin("at_" + k).to_float32_array()
		for i in int(tr.size() / 20.0): tr[i * 20 + 19] = 1.0
		put(k, mesh(k), "thing", tr)
	put("hung", mesh("hung"), "silk", one(Z, Color(1, .80, .45 if night else .85, 0))); put("blanket", mesh("blanket"), "silk", one(Z, Color(.25, .93, .5 if night else .95, .0), Color(.75, .7, .8))); put("fire", mesh("fire"), "silk", one(Transform3D(Basis().scaled(Vector3.ONE * (1.15 if night else .85)), Vector3(0, .05, 0)), Color(1, 1, 1, 0)))
	var dg := Transform3D(Basis(Vector3(-1.05, 0, .10), Vector3(.25, 0, -1.25), Vector3(0, 1, 0)), Vector3(3.55, .30, 1.60))
	if night: dg = Transform3D(Basis(Vector3(-1.0, 0, .25), Vector3(0, 1.1, 0), Vector3(.25, 0, 1)), Vector3(3.45, .95, 1.25))
	put("dog", mesh("dog"), "silk", one(dg, Color(.06, .80, .5 if night else .8, 1)))
	put("fuzz", mesh("fuzz"), "fuzz", one())
	var rn := RandomNumberGenerator.new(); rn.seed = 4; var rows := PackedFloat32Array(); var B := func(p: Vector3, s: float, own: Color, c := Color.WHITE) -> void: rows.append_array(one(Transform3D(Basis().scaled(Vector3.ONE * s), p), own, c))
	for k in 26: var z := rn.randf_range(-34, -7); B.call(Vector3(rn.randf_range(-.95, .95) * (9.5 - z), rn.randf_range(.1, .7) - .5, z), rn.randf_range(3.5, 7.5), Color(0, rn.randf(), .22, rn.randf_range(.35, .75)))
	if not night: var l: Vector4 = V[view].lamp; var p := Vector3(l.x, l.y, l.z); B.call(p, 9.0, Color(1, 0, 1, .55), Color(1, .62, .26)); B.call(p, 2.6, Color(1, 0, 1, .9), Color(1, .84, .52))
	B.call(Vector3(0, .5, 0), 2.8 if night else 1.5, Color(1, 0, 1, .36 if night else .20), Color(1, .40, .10))
	if night: for p: Vector3 in PANES: B.call(p, 1.5, Color(1, 0, 1, .30), Color(1, .42, .08))
	for k in 70: B.call(Vector3(rn.randf_range(-11, 11), rn.randf_range(.4, 6), rn.randf_range(-16, 5)), rn.randf_range(.016, .034), Color(2, rn.randf(), 1, .75))
	for k in 16: B.call(Vector3(rn.randf_range(-.2, .2), .5, rn.randf_range(-.2, .2)), rn.randf_range(.02, .035), Color(3, rn.randf(), 1, 1))
	for p: Vector3 in [Vector3(-3.2, .35, -1.15), Vector3(4.6, .3, .6), Vector3(-2.9, .4, 2.6), Vector3(.9, .4, 2.2), Vector3(2.4, 1.0, -1.7)]: B.call(p, .42, Color(1, 0, 1, .30), Color(1, .78, .34))
	var qm := QuadMesh.new(); qm.size = Vector2(2, 2); put("air", qm, "air", rows); node.air.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000)
	var bl := PackedVector4Array([Vector4(-1.75, 1.25, .75, .5), Vector4(1.55, .25, .7, .45), Vector4(3.3, -1.4, .0, .0), Vector4(-1, -30, 3.2, .30), Vector4(6.2, -33, 1.8, .30), Vector4(0, 0, .6, .4), Vector4(0, 0, 0, 0), Vector4(0, 0, 0, 0), Vector4(0, 0, 0, 0), Vector4(0, 0, 0, 0)])
	if night or day: bl[3].w = 0; bl[4].w = 0
	mats.ground.set_shader_parameter("blot", bl)
func _walk(k: int) -> void: put("walker", mesh("walk%d" % k), "thing", one(Transform3D(Basis(Vector3.UP, 1.25), Vector3(-.9 + k * .42, .1, 1.45))), true); put("rope2", mesh("rope2"), "thing", one())
func _ui(W: Vector2) -> void: var u: Control = load("res://ui.gd").new(); u.size = W; add_child(u)
func _process(dt: float) -> void:
	f += 1; var S: Dictionary = V[view]; var fl: float = S.fire * (1.0 + .10 * sin(t * 9.0) + .06 * sin(t * 23.0)); RenderingServer.global_shader_parameter_set("s_time", t); RenderingServer.global_shader_parameter_set("s_fire", Vector4(0, 1.5 if view == "night" else .75, 0, fl))
	if f < int(a.get("wait", "4")): return
	if ended: return
	ended = true; await RenderingServer.frame_post_draw
	var n := func(v: SubViewport, k: int) -> int: return RenderingServer.viewport_get_render_info(v.get_viewport_rid(), 0, k)
	print("COST %s  seen: %d tris %d draws | lamp's picture: %d tris %d draws" % [view, n.call(v3, 1), n.call(v3, 2), n.call(vs, 1), n.call(vs, 2)])
	if a.has("out"): get_window().get_texture().get_image().save_png(a.out)
	if a.has("parts"): node.erase("air"); for k: String in node: var i: MultiMeshInstance3D = node[k]; if not k.begins_with("~"): print("  %-10s %6d" % [k, i.multimesh.instance_count * i.multimesh.mesh.surface_get_array_index_len(0) / 3])
	get_tree().quit()
