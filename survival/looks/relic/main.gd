extends Node
## LAST LIGHT: the day is leaving the camp. Everything is made here or in tools/ from numbers; nothing is a picture from elsewhere.
## main.tscn -- pic=dusk|night|day|above|close  shot=/x.png  [look=x,y,z  from=x,y,z  fov=]  [one=mesh  turn=deg]  [film=/x  n=6  every=.3]  [brush=0]
var a := {}; var v3: SubViewport; var vs: SubViewport; var world: Node3D; var cam: Camera3D; var post: ShaderMaterial; var t := 0.0; var sh := {}; var mats := {}; var meshes := {}
var land := PackedFloat32Array(); var mask := PackedByteArray(); var vis: Array[Node] = []; var rope: MeshInstance3D
var noon: Array[Node3D] = []; var lamp := Vector3(-9, 10.5, -24); var off := Vector3.ZERO
# id: paint, second paint, gloss, own light
const PAINT := {0: ["dcb27a", "94653e", .25, .030], 1: ["e2b95c", "a06f2c", .05, 0.], 2: ["31465c", "1b293f", .12, 0.], 3: ["4b9388", "27574f", .1, 0.], 4: ["d0a047", "7d5a24", .8, 0.], 5: ["a9b7bd", "5b6a74", .95, 0.], 6: ["8a5230", "4a2a1a", .45, 0.], 7: ["c23a2c", "6f1a22", .12, 0.],
	8: ["752548", "40142f", .10, 0.], 9: ["ffb45e", "ffb45e", 0., .11], 10: ["ffcf7a", "ffcf7a", 0., .42], 11: ["7c8791", "4a5665", .35, 0.], 12: ["6f8a45", "3f6244", .05, 0.], 13: ["6b4234", "2f2738", .5, 0.], 14: ["806047", "453447", .15, 0.], 15: ["c9b694", "8f8378", .08, 0.],
	16: ["56677a", "333f57", .5, 0.], 17: ["a8874a", "6b5436", .05, 0.], 18: ["eadfc4", "b8a78a", .05, 0.], 19: ["182338", "0f1728", .7, 0.], 20: ["ffb04a", "ff8a2a", .2, .25], 21: ["4a4a55", "1e2338", .06, 0.], 22: ["3c3236", "1f212f", .6, 0.], 23: ["ffe3a0", "ffc35c", 0., .85],
	24: ["e0c08c", "8f5f38", .6, 0.], 25: ["d9b777", "8f6c3e", .05, 0.], 26: ["6d5547", "3b3542", .12, 0.], 27: ["a82b38", "3a1426", .1, 0.], 28: ["b9a23e", "6e7434", .05, 0.], 29: ["d99a35", "8d5a22", .05, 0.], 30: ["8fae4e", "4c7a4a", .15, 0.], 31: ["ff7a2a", "c22a10", 0., .30], 32: ["20242f", "12151f", .1, 0.], 33: ["d7ccb4", "8d8b86", .1, 0.], 34: ["5f7f78", "2c4352", .08, 0.], 35: ["8a6a3c", "5b3f2c", .1, 0.], 36: ["ffe2a0", "ffb050", .3, .16], 37: ["3a3e48", "24262f", .6, 0.], 38: ["5b3c31", "33222a", .2, 0.]}
func num(k: String, d: float) -> float: return float(a[k]) if a.has(k) else d
func vec(k: String, d: Vector3) -> Vector3:
	if not a.has(k): return d
	var s: PackedStringArray = String(a[k]).split(","); return Vector3(float(s[0]), float(s[1]), float(s[2]))
func h(x: float, z: float) -> float:
	var u := clampf((x + 50.0) * 5.12 - 0.5, 0, 510.9); var v := clampf((z + 75.0) * 5.12 - 0.5, 0, 510.9); var i := int(u); var j := int(v); u -= i; v -= j; var k := j * 512 + i
	return lerpf(lerpf(land[k], land[k + 1], u), lerpf(land[k + 512], land[k + 513], u), v)
func at(x: float, z: float, y := 0.0) -> Vector3: return Vector3(x, h(x, z) + y, z)
func msk(x: float, z: float, c: int) -> float: return mask[(clampi(int((z + 75.0) * 5.12), 0, 511) * 512 + clampi(int((x + 50.0) * 5.12), 0, 511)) * 4 + c] / 255.0
func glob(n: String, v: Variant) -> void: RenderingServer.global_shader_parameter_set(n, v)
func pic(path: String, w: int, hh: int, f: int, mip := false) -> ImageTexture:
	var i := Image.create_from_data(w, hh, false, f, FileAccess.get_file_as_bytes("res://tex/" + path)); if mip: i.generate_mipmaps()
	if f == Image.FORMAT_RF: i.convert(Image.FORMAT_RH)
	return ImageTexture.create_from_image(i)
func mat(n: String, pr := 0) -> ShaderMaterial:
	if not mats.has(n): var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n); m.render_priority = pr; mats[n] = m
	return mats[n]
func mesh(n: String) -> ArrayMesh:
	if meshes.has(n): return meshes[n]
	var b := FileAccess.get_file_as_bytes("res://mesh/%s.bin" % n); if b.is_empty(): return null
	var c := b.decode_u32(0); var tr := b.decode_u32(4); var q := []; q.resize(Mesh.ARRAY_MAX); var vx := PackedVector3Array(); var nn := PackedVector3Array(); var co := PackedColorArray(); var uv := PackedVector2Array(); var u2 := PackedVector2Array(); vx.resize(c); nn.resize(c); co.resize(c); uv.resize(c); u2.resize(c)
	var f := b.slice(8, 8 + c * 12).to_float32_array(); var o := 8 + c * 12; var o2 := o + c * 4
	for i in c:
		vx[i] = Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2]); nn[i] = Vector3(b.decode_s8(o + i * 4), b.decode_s8(o + i * 4 + 1), b.decode_s8(o + i * 4 + 2)) / 127.0
		var p: Array = PAINT.get(int(b[o2 + i * 4]), PAINT[0]); var k := Color(p[0]).lerp(Color(p[1]), b[o2 + i * 4 + 3] / 255.0); k.a = 0; co[i] = k; uv[i] = Vector2(b[o2 + i * 4 + 1], b[o2 + i * 4 + 2]) / 255.0; u2[i] = Vector2(p[2], p[3])
	q[Mesh.ARRAY_VERTEX] = vx; q[Mesh.ARRAY_NORMAL] = nn; q[Mesh.ARRAY_COLOR] = co; q[Mesh.ARRAY_TEX_UV] = uv; q[Mesh.ARRAY_TEX_UV2] = u2; q[Mesh.ARRAY_INDEX] = b.slice(o2 + c * 4, o2 + c * 4 + tr * 12).to_int32_array()
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q); meshes[n] = m; return m
## many copies of one mesh in one draw, and the same copies for the lamp's picture
func put(m: Mesh, list: Array, cus: Array, shader := "thing", cast := true, pr := 0, tint := Color.WHITE) -> MultiMeshInstance3D:
	if m == null or list.is_empty(): return null
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = m; mm.instance_count = list.size()
	for i in list.size(): mm.set_instance_transform(i, list[i]); mm.set_instance_color(i, tint); mm.set_instance_custom_data(i, cus[mini(i, cus.size() - 1)])
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = mat(shader, pr); world.add_child(n)
	if cast: var c := MultiMeshInstance3D.new(); c.multimesh = twin(mm, m); c.material_override = mat("cast"); c.layers = 2; c.custom_aabb = AABB(Vector3.ONE * -300, Vector3.ONE * 600); n.add_child(c)
	return n
func twin(mm: MultiMesh, m: Mesh) -> MultiMesh:
	for n: String in meshes: if meshes[n] == m and FileAccess.file_exists("res://mesh/%s.c.bin" % n): var k := mm.duplicate() as MultiMesh; k.mesh = mesh(n + ".c"); return k
	return mm
func T(p: Vector3, yaw := 0.0, s := 1.0, pitch := 0.0, roll := 0.0) -> Transform3D: return Transform3D(Basis.from_euler(Vector3(deg_to_rad(pitch), deg_to_rad(yaw), deg_to_rad(roll))).scaled(Vector3.ONE * s), p)
func C(frost := 0.0, seed_ := 0.0, sway := 0.0, size := 1.0) -> Color: return Color(frost, seed_, sway, size)
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): var p := s.split("=", true, 1); a[p[0]] = p[1] if p.size() > 1 else "1"
	var size := get_window().size; t = num("t", 3.0)
	v3 = SubViewport.new(); v3.own_world_3d = true; v3.size = size; v3.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v3); world = Node3D.new(); v3.add_child(world); cam = Camera3D.new(); cam.cull_mask = 1; cam.near = 0.2; cam.far = 900; v3.add_child(cam)
	vs = SubViewport.new(); vs.size = Vector2i(2048, 1024); vs.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v3.add_child(vs); var c2 := Camera3D.new(); c2.cull_mask = 2; c2.projection = Camera3D.PROJECTION_ORTHOGONAL; c2.size = 600; c2.far = 1200; c2.position = Vector3(0, 500, 0); c2.rotation.x = -PI / 2; vs.add_child(c2)
	var en := Environment.new(); en.background_mode = Environment.BG_COLOR; en.background_color = Color.BLACK; var we := WorldEnvironment.new(); we.environment = en; v3.add_child(we)
	glob("g_shade", vs.get_texture()); glob("g_brush", pic("brush.bin", 512, 512, Image.FORMAT_RGBA8, true)); glob("g_land", pic("land.bin", 512, 512, Image.FORMAT_RF)); glob("g_mask", pic("mask.bin", 512, 512, Image.FORMAT_RGBA8))
	land = FileAccess.get_file_as_bytes("res://tex/land.bin").to_float32_array(); mask = FileAccess.get_file_as_bytes("res://tex/mask.bin"); mat("cloth").set_shader_parameter("shapes", pic("cloth.bin", 1024, 256, Image.FORMAT_R8))
	# the last passes: two small pictures of glow, then the painting
	var px := Vector2(1, 1) / Vector2(size); var g := [v3]
	for i in 2:
		var s2 := SubViewport.new(); s2.size = size / (4 if i == 0 else 12); s2.render_target_update_mode = SubViewport.UPDATE_ALWAYS; s2.disable_3d = true; add_child(s2); var r := ColorRect.new(); r.size = s2.size; var m := ShaderMaterial.new(); m.shader = load("res://shaders/small.gdshader"); m.set_shader_parameter("src", (g[i] as SubViewport).get_texture()); m.set_shader_parameter("kind", float(i)); m.set_shader_parameter("px", Vector2(1, 1) / Vector2(s2.size)); r.material = m; s2.add_child(r); g.append(s2)
	post = ShaderMaterial.new(); post.shader = load("res://shaders/last.gdshader"); post.set_shader_parameter("src", v3.get_texture()); post.set_shader_parameter("g1", (g[1] as SubViewport).get_texture()); post.set_shader_parameter("g2", (g[2] as SubViewport).get_texture()); post.set_shader_parameter("brush", num("brush", .55)); post.set_shader_parameter("expo", num("expo", 1))
	var rect := ColorRect.new(); rect.size = size; rect.material = post; add_child(rect); var _u := px
	light(); build(); eye(); step(0.0); shoot()
func light() -> void:
	var p := String(a.get("pic", "dusk")); var night := 1.0 if p == "night" else 0.0; var pw := 1.0
	if p == "day": off = Vector3(3.4, -2.2, 11)
	lamp += off
	if night > 0: lamp = Vector3(-62, 12, -40); pw = 0.9
	if p == "day": pw = 1.18; mat("sky", -10).set_shader_parameter("noon", 1.0)
	glob("g_lamp", Vector4(lamp.x, lamp.y, lamp.z, pw)); glob("g_night", night); glob("g_az", deg_to_rad(-55.0)); glob("g_fire", Vector4(0, .62, 0, 1.25 if night > 0 else (1.05 if p != "day" else .4)))
	var e := (Vector3(-1, .32, -.35)).normalized(); glob("g_edge", Vector4(e.x, e.y, e.z, .95 if night > 0 else .10)); post.set_shader_parameter("night", night)
func eye() -> void:
	if a.has("one"): return
	var p := String(a.get("pic", "dusk")); cam.fov = num("fov", 46); cam.position = Vector3(0, 4.6, 9.5); cam.rotation_degrees = Vector3(-10, 0, 0)
	if p == "above": cam.fov = 38; var d := deg_to_rad(46); cam.position = Vector3(0, sin(d) * 15, cos(d) * 15); cam.rotation = Vector3(-d, 0, 0)
	if p == "close": cam.position = Vector3(.1, 1.75, 5.6); cam.fov = 40; cam.look_at(Vector3(-.05, 1.0, 0))
	if a.has("from"): cam.position = vec("from", Vector3.ZERO)
	if a.has("look"): cam.look_at(vec("look", Vector3.ZERO))
	glob("g_eye", cam.position)
func step(dt: float) -> void:
	t += dt; glob("g_time", t)
func _process(dt: float) -> void:
	if not a.has("shot") and not a.has("film"): step(dt)
func shoot() -> void:
	if a.has("film"):
		for i in int(num("n", 6)):
			moving(i / maxf(num("n", 6) - 1, 1)); step(num("every", .3))
			for k in 3: await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s%d.png" % [a.film, i])
		get_tree().quit(); return
	if not a.has("shot"): return
	for k in 5: await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(a.shot)
	if a.has("shade"): vs.get_texture().get_image().save_png(a.shade)
	var inf := func(v: SubViewport, ty: int, k: int) -> int: return RenderingServer.viewport_get_render_info(v.get_viewport_rid(), ty, k)
	var ms := Time.get_ticks_msec(); for k in 3: await RenderingServer.frame_post_draw
	print("triangles %d draws %d | lamp's picture: triangles %d draws %d | %d ms a picture" % [inf.call(v3, 0, 1), inf.call(v3, 0, 2), inf.call(vs, 0, 1), inf.call(vs, 0, 2), (Time.get_ticks_msec() - ms) / 3]); get_tree().quit()
var S: RefCounted
func moving(f: float) -> void: S.moving(f)
func build() -> void:
	if a.has("one"): one(); return
	ground(); sky()
	S = load("res://scene.gd").new(); S.build(self)
func one() -> void:      # a single carving on a turntable, lit like the camp
	var m := mesh(a.one); var b := m.get_aabb(); var tu := num("turn", 0); sky(); ground(); put(m, [T(Vector3(0, .02, 0), tu)], [C(num("frost", 0), .3, 0, num("size", 1))])
	var r := b.size.length() * num("zoom", .5); cam.fov = 30; cam.position = b.get_center() * Vector3(0, 1, 0) + Vector3(0, r * .7, r * 2.9); cam.look_at(b.get_center() * Vector3(0, 1, 0)); glob("g_eye", cam.position); glob("g_fire", Vector4(r * 1.2, 1.2, r * 2.0, 2.5 + r * r * 2.0)); cam.look_at(b.get_center() * Vector3(0, 1, 0)); var nf := PackedFloat32Array([99., 0.]); glob("g_round", ImageTexture.create_from_image(Image.create_from_data(1, 1, false, Image.FORMAT_RGF, nf.to_byte_array())))
func sky() -> void:
	var s := SphereMesh.new(); s.radius = 500; s.height = 1000; s.radial_segments = 24; s.rings = 12; put(s, [T(Vector3.ZERO)], [C()], "sky", false, -10)
func ground() -> void:   # fine before the eye, coarse far off
	var xs := PackedFloat32Array(); var zs := PackedFloat32Array(); var x := 0.0; while x < 62: xs.append(x); x += .66 if x < 9 else (.66 + (x - 9) * .15)
	var all := PackedFloat32Array(); for i in range(xs.size() - 1, 0, -1): all.append(-xs[i])
	all.append_array(xs); var z := 6.5; while z > -75: zs.append(z); z -= .58 if z > -10 else (.58 + (-10 - z) * .085)
	var w := all.size(); var vx := PackedVector3Array(); var ix := PackedInt32Array()
	for j in zs.size(): for i in w: vx.append(at(all[i], zs[j]))
	for j in zs.size() - 1: for i in w - 1: var k := j * w + i; ix.append_array([k, k + w, k + 1, k + 1, k + w, k + w + 1])
	var q := []; q.resize(Mesh.ARRAY_MAX); q[Mesh.ARRAY_VERTEX] = vx; q[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q); var n := put(m, [T(Vector3.ZERO)], [C()], "ground", false); print("ground ", ix.size() / 3, " ", "front ok" if n else "")
