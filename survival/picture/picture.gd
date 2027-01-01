extends Node
## STAND-IN of FRAME, to be filled by PICTURE: everything between the things and the glass. The calls below stay as they are; what is behind them is his.
##   world            Node3D: every 3D node of the game is put in here        cam        the camera (play/eye.gd moves it through see())        hud    Control over everything, size in pixels of the window: the interface lives there
##   material(name)   -> ShaderMaterial, one for all: "thing" "ground" "water" "ghost" "spark" "cast". Draw everything as MultiMesh with colours and custom data (core/mesh.gd), also single things: each shader drawn another way is one more program for the phone
##   put(mesh, buffer, material, casts) -> MultiMeshInstance3D in the world, with its twin for the sun's picture if it casts; change it with set_buf(node, buffer); free it with drop(node)
##   day(clock)       the hour, season and weather of the world: sun, sky, colours, rain          fires(list)  [[Vector3 flame, reach m], ...] nearest first, 4 count; walls(list) [[Vector2, radius, height of its head], ...] what throws shadows in their light
##   see(place, yaw, pitch, far, fov)          focus: Vector3 what the camera looks at       ground_ray(p) -> [from, direction] of a point of the window
##   hurt fade mind (0..1)   flash(k)   picture() -> Image   tier 0 high 1 middle 2 low, set_tier(t), signal tiered   size (of the 3D picture)   stats() -> {triangles, draws, ms}
## Globals of the shaders: g_land g_soil (country gives them: maps()) g_shade g_round g_sun (towards the light) g_sunc g_sky g_dn g_fog g_air(start, density) g_box g_eye g_fire0..3(place, reach) g_time g_night g_snow g_wet g_wind g_mind
const Mesh_ := preload("res://core/mesh.gd")
const SHADERS := ["thing", "ground", "water", "ghost", "spark", "cast"]
const WIDE := [1266.0, 844.0, 600.0]                            # the 3D picture's width by tier
signal tiered(t: int)
var world: Node3D
var cam: Camera3D
var hud: Control
var size := Vector2i(844, 390)
var tier := 1
var own := true                                                 # finds its tier by the clock
var info := false
var focus := Vector3.ZERO
var hurt := 0.0
var fade := 0.0
var mind := 0.0
var t := 0.0
var still := false                                              # pause: nothing sways
var night := 0.0
var mats := {}
var _v3: SubViewport
var _vs: SubViewport
var _g: Array[SubViewport] = []
var _out: ColorRect
var _cam2: Camera3D
var _rain: MultiMeshInstance3D
var _dt := 0.016
var _slow := 0.0
var _easy := 0.0
var _wait := 20.0

static func G(k: String, v: Variant) -> void: RenderingServer.global_shader_parameter_set(k, v)
static func L(h: String, g := 1.0) -> Vector3: var c := Color(h).srgb_to_linear(); return Vector3(-log(1.0 - c.r * 0.97), -log(1.0 - c.g * 0.97), -log(1.0 - c.b * 0.97)) / 1.25 * g      # the light the last pass turns into this colour
static func lin(h: String) -> Vector3: var c := Color(h).srgb_to_linear(); return Vector3(c.r, c.g, c.b)
static var _known := false
static func globals() -> void:
	if _known: return
	_known = true; var rs := RenderingServer; var im := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8); im.fill(Color.WHITE)
	for k: String in ["g_land", "g_soil", "g_shade", "g_round"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_SAMPLER2D, ImageTexture.create_from_image(im))
	for k: String in ["g_sun", "g_sunc", "g_sky", "g_dn", "g_fog", "g_eye"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC3, Vector3.UP)
	for k: String in ["g_box", "g_fire0", "g_fire1", "g_fire2", "g_fire3"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 0, 0))
	rs.global_shader_parameter_add("g_air", rs.GLOBAL_VAR_TYPE_VEC2, Vector2(30, 0.01))
	for k: String in ["g_time", "g_night", "g_snow", "g_wet", "g_wind", "g_mind"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)

func setup(a: Dictionary) -> void:                              # a: tier= info= wide=
	globals(); info = a.has("info")
	_v3 = SubViewport.new(); _v3.own_world_3d = true; _v3.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _v3.positional_shadow_atlas_size = 0; _v3.msaa_3d = Viewport.MSAA_DISABLED; add_child(_v3); world = Node3D.new(); _v3.add_child(world)
	_vs = SubViewport.new(); _vs.size = Vector2i(1024, 1024); _vs.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _vs.positional_shadow_atlas_size = 0; _v3.add_child(_vs)
	cam = Camera3D.new(); cam.near = 0.5; cam.far = 130.0; cam.cull_mask = 1; cam.environment = _env(Color.BLACK); world.add_child(cam)
	_cam2 = Camera3D.new(); _cam2.cull_mask = 2; _cam2.projection = Camera3D.PROJECTION_ORTHOGONAL; _cam2.size = 420; _cam2.far = 900; _cam2.position = Vector3(0, 400, 0); _cam2.rotation.x = -PI / 2; _cam2.environment = _env(Color.WHITE); _vs.add_child(_cam2); G("g_shade", _vs.get_texture())
	for k: String in SHADERS: mats[k] = ShaderMaterial.new(); mats[k].shader = load("res://picture/%s.gdshader" % k)
	mats.water.render_priority = -5; mats.ghost.render_priority = 5; mats.spark.render_priority = 10
	var src: Texture2D = _v3.get_texture()
	for i in 3:
		var v := SubViewport.new(); v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v); var r := ColorRect.new(); var m := ShaderMaterial.new(); m.shader = load("res://picture/glow.gdshader"); r.material = m; v.add_child(r); m.set_shader_parameter("src", src); m.set_shader_parameter("cut", 2.4 if i == 0 else 0.0); src = v.get_texture(); _g.append(v)
	_out = ColorRect.new(); var f := ShaderMaterial.new(); f.shader = load("res://picture/final.gdshader"); f.set_shader_parameter("src", _v3.get_texture()); f.set_shader_parameter("glow", src); _out.material = f; _out.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_out)
	hud = Control.new(); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(hud)
	own = not a.has("tier") and not a.has("shot"); tier = maxi(0, ["high", "middle", "low"].find(str(a.get("tier", "middle")))); get_window().size_changed.connect(_fit); _fit()
	var b := PackedFloat32Array(); for i in 300: b.append_array(Mesh_.one(Transform3D(Basis(), Vector3.ZERO), Color(1, 1, 1, 1), Color(0, i / 300.0, 0, 0)))
	_rain = put(quad(), b, "spark"); _rain.visible = false
func quad() -> Mesh: var q := QuadMesh.new(); q.size = Vector2(2, 2); return q
func _env(c: Color) -> Environment: var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = c; e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; return e
func _fit() -> void:
	var w := Vector2(get_window().size); var k := minf(1.0, WIDE[tier] / maxf(w.x, 1.0)); size = Vector2i(maxi(64, roundi(w.x * k)), maxi(32, roundi(w.y * k))); _v3.size = size
	for i in 3: _g[i].size = Vector2i(maxi(16, size.x / 4), maxi(8, size.y / 4)); _g[i].get_child(0).size = _g[i].size; _g[i].get_child(0).material.set_shader_parameter("step_", [Vector2(0.5 / size.x, 0.5 / size.y), Vector2(4.0 / size.x, 0), Vector2(0, 4.0 / size.y)][i])
	_out.size = w; hud.size = w; hud.position = Vector2.ZERO
func set_tier(n: int) -> void: tier = clampi(n, 0, 2); _fit(); tiered.emit(tier)

# ------------------------------------------------------------------ things in the picture
func material(n: String) -> ShaderMaterial: return mats[n]
func put(mesh: Mesh, buf: PackedFloat32Array, mat := "thing", casts := false, coarse: Mesh = null) -> MultiMeshInstance3D:
	var i := MultiMeshInstance3D.new(); i.multimesh = Mesh_.many(mesh, buf); i.material_override = mats[mat]; i.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; world.add_child(i)
	if casts:
		var c := MultiMeshInstance3D.new(); c.multimesh = i.multimesh if coarse == null else Mesh_.many(coarse, buf); c.material_override = mats.cast; c.layers = 2; c.custom_aabb = i.custom_aabb; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; world.add_child(c); i.set_meta("twin", c)
	return i
func _twin(i: Object) -> Variant: return i.get_meta("twin") if i.has_meta("twin") else null
func set_buf(i: MultiMeshInstance3D, buf: PackedFloat32Array) -> void:
	for n: MultiMeshInstance3D in [i, _twin(i)]: if n and (n == i or n.multimesh != i.multimesh): if n.multimesh.instance_count != buf.size() / 20: n.multimesh.instance_count = buf.size() / 20
	if buf.is_empty(): return
	i.multimesh.buffer = buf; var c: Variant = _twin(i); if c and c.multimesh != i.multimesh: c.multimesh.buffer = buf
func show_(i: MultiMeshInstance3D, on: bool) -> void: i.visible = on; var c: Variant = _twin(i); if c: c.visible = on
func drop(i: MultiMeshInstance3D) -> void:
	var c: Variant = _twin(i); if c: c.queue_free()
	i.queue_free()
func maps(land: Texture2D, soil: Texture2D) -> void: G("g_land", land); G("g_soil", soil)

# ------------------------------------------------------------------ light
# hour: sun colour, strength, sky, strength, from below, strength, fog, how far one sees
const HOURS := [[0.0, "#62A4DC", 0.36, "#3A86B4", 0.44, "#3A4F9C", 0.34, "#1F4F80", 24], [4.8, "#62A4DC", 0.36, "#3A86B4", 0.44, "#3A4F9C", 0.34, "#2A5A88", 24], [5.8, "#FFD2A4", 0.85, "#B4C0EA", 0.62, "#C0A898", 0.38, "#E8CDB8", 20], [7.5, "#FFDCA0", 1.15, "#B8CBEC", 0.62, "#D0A870", 0.38, "#E8DCC0", 26],
	[10.0, "#FFF2DC", 1.02, "#C4D8F4", 0.64, "#C8B078", 0.40, "#CFE0E4", 34], [15.5, "#FFEFD0", 1.02, "#C4D4F2", 0.62, "#CCAA70", 0.40, "#D8DCD8", 32], [18.0, "#FFD2A0", 1.0, "#B8ACDC", 0.60, "#C88060", 0.38, "#F0B890", 26], [19.3, "#FFB08C", 0.92, "#9C92D8", 0.66, "#A87894", 0.36, "#C878A0", 24], [20.6, "#A088CC", 0.52, "#6484C4", 0.56, "#5A4890", 0.38, "#5A5A9C", 22], [21.3, "#62A4DC", 0.36, "#3A86B4", 0.44, "#3A4F9C", 0.34, "#1F4F80", 24], [24.0, "#62A4DC", 0.36, "#3A86B4", 0.44, "#3A4F9C", 0.34, "#1F4F80", 24]]
var _sun := Vector3.UP
func day(c: float, time: RefCounted) -> void:
	var h: float = time.hour(c); var i := 0
	while i < HOURS.size() - 2 and h >= HOURS[i + 1][0]: i += 1
	var a: Array = HOURS[i]; var b: Array = HOURS[i + 1]; var f := smoothstep(0.0, 1.0, (h - a[0]) / (b[0] - a[0])); var w: Dictionary = time.weather(c); var grey := maxf(w.rain, w.snow); night = time.dark(c)
	var mix_ := func(k: int) -> Vector3: return L(a[k], a[k + 1]).lerp(L(b[k], b[k + 1]), f)
	var day_ := clampf((h - 5.0) / 16.0, 0.0, 1.0); var d := Vector3(cos(day_ * PI) * 0.9, 0.42 + 0.75 * sin(day_ * PI), 0.30).normalized(); if night > 0.5: d = Vector3(-0.45, 0.85, 0.35).normalized()
	_sun = d; G("g_sun", d); var sc: Vector3 = mix_.call(1); G("g_sunc", sc * (1.0 - 0.72 * grey)); var sk: Vector3 = mix_.call(3); G("g_sky", sk * (1.0 + 0.25 * grey)); G("g_dn", mix_.call(5)); var fog := L(a[7], 0.9).lerp(L(b[7], 0.9), f).lerp(sk, grey * 0.6); G("g_fog", fog)
	G("g_air", Vector2(lerpf(a[8], b[8], f) - 10.0 * w.fog, 0.009 + 0.03 * w.fog + 0.01 * grey)); G("g_night", night); G("g_snow", time.lies(c)); G("g_wet", time.wet(c)); G("g_wind", w.wind); cam.environment.background_color = Color(sqrt(fog.x / (1 + fog.x)), sqrt(fog.y / (1 + fog.y)), sqrt(fog.z / (1 + fog.z)))
	_rain.visible = grey > 0.05
	if _rain.visible:
		var mm := _rain.multimesh; mm.visible_instance_count = int(300 * grey); var kind := 4.0 if w.snow > 0.0 else 3.0
		if (_rain.get_meta("kind") if _rain.has_meta("kind") else 0.0) != kind: _rain.set_meta("kind", kind); for j in 300: mm.set_instance_transform(j, Transform3D(Basis().scaled(Vector3.ONE * (1.0 if kind == 3.0 else 0.035)), Vector3.ZERO)); mm.set_instance_custom_data(j, Color(kind, j / 300.0, 0.30 if kind == 3.0 else 0.9, 0))
	_out.material.set_shader_parameter("sat", lerpf(1.02, 1.16, night))
var _round := PackedFloat32Array()
var _tex: ImageTexture
func fires(l: Array, walls: Array) -> void:                     # a fire's shadows: one row of 512 directions each
	_round.resize(4096); for i in 2048: _round[i * 2] = 1e4; _round[i * 2 + 1] = 0.0
	for i in 4:
		if i >= l.size(): G("g_fire%d" % i, Vector4.ZERO); continue
		var p: Vector3 = l[i][0]; var r: float = l[i][1] * (1.0 + 0.03 * sin(t * 9.0 + i) + 0.02 * sin(t * 14.3)); G("g_fire%d" % i, Vector4(p.x, p.y, p.z, r))
		for o: Array in walls:
			var d: Vector2 = o[0] - Vector2(p.x, p.z); var far := d.length(); if far > r or far < o[1] + 0.25: continue
			var m := (d.angle() / TAU + 0.5) * 512.0; var k := int(ceilf(asin(minf(1.0, o[1] / far)) / TAU * 512.0)); for j in range(int(m) - k, int(m) + k + 1): var q := (i * 512 + posmod(j, 512)) * 2; if far < _round[q]: _round[q] = far; _round[q + 1] = o[2]
	var im := Image.create_from_data(512, 4, false, Image.FORMAT_RGF, _round.to_byte_array())
	if _tex == null: _tex = ImageTexture.create_from_image(im); G("g_round", _tex)
	else: _tex.update(im)

# ------------------------------------------------------------------ the eye
func see(at: Vector3, yaw: float, pitch: float, far: float, fov := 38.0) -> void:
	focus = at; cam.fov = fov; cam.position = at + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * far; cam.rotation = Vector3(-pitch, yaw, 0); G("g_eye", cam.position)
	var mid := at + Vector3(-sin(yaw), 0, -cos(yaw)) * 5.0; var s := 30.0 / 512.0 * 8.0; G("g_box", Vector4(snappedf(mid.x, s), snappedf(mid.y, s), snappedf(mid.z, s), 30.0))
func ground_ray(p: Vector2) -> Array: var q := p * Vector2(size) / _out.size; return [cam.project_ray_origin(q), cam.project_ray_normal(q)]
func on_glass(p: Vector3) -> Vector2: return cam.unproject_position(p) * _out.size / Vector2(size)
func behind(p: Vector3) -> bool: return cam.is_position_behind(p)
func flash(_k: float) -> void: pass
func picture() -> Image: return get_window().get_texture().get_image()
func stats() -> Dictionary:
	var q := func(v: SubViewport, k: int) -> int: return RenderingServer.viewport_get_render_info(v.get_viewport_rid(), 0, k)
	return {"triangles": q.call(_v3, 1), "draws": q.call(_v3, 2), "sun_triangles": q.call(_vs, 1), "sun_draws": q.call(_vs, 2), "ms": snappedf(_dt * 1000.0, 0.1), "tier": tier, "size": [size.x, size.y]}
func tick(dt: float) -> void:
	if not still: t += dt
	G("g_time", t); G("g_mind", mind); _dt = lerpf(_dt, dt, 0.05); var m: ShaderMaterial = _out.material; m.set_shader_parameter("hurt", hurt); m.set_shader_parameter("fade", fade); m.set_shader_parameter("mind", mind)
	if own: _weigh(dt)
func _weigh(dt: float) -> void:                                  # slower than 28 ms for 1.5 s: coarser; a long easy time: finer, and each try that fails makes the next wait longer
	if dt > 0.25: return
	_slow = _slow + dt if _dt > 0.030 else 0.0; _easy = _easy + dt if _dt < 0.0175 else 0.0
	if _slow > 1.5 and tier < 2: _slow = 0.0; _wait *= 2.0; set_tier(tier + 1)
	elif _easy > _wait and tier > 0: _easy = 0.0; set_tier(tier - 1)
## Every shader drawn once, under the title's cover: main.gd calls it with something in view and asks warm() each frame until it is true
func warm_begin() -> void:
	for k: String in SHADERS:
		if k == "cast": continue
		var i := put(Mesh_.of("warm", [["ball", Vector3.ZERO, Vector3.ZERO, 0.001, "808080"]]), Mesh_.one(Transform3D(Basis(), Vector3.ZERO)), k, k == "thing"); i.set_meta("warm", true); i.add_to_group("warm")
	var r := ColorRect.new(); r.size = Vector2(2, 2); r.material = icon(); r.add_to_group("warm"); hud.add_child(r); _warm = 3
var _warm := 0
func warm() -> bool:
	for i: Node in get_tree().get_nodes_in_group("warm"): if i is Node3D: i.position = cam.position - cam.basis.z * 3.0
	var g: Variant = JavaScriptBridge.get_interface("window").__glsl if OS.has_feature("web") else null
	if g != null and not bool(g.ready("@1")): return false
	_warm -= 1; if _warm > 0: return false
	for i: Node in get_tree().get_nodes_in_group("warm"): i.queue_free()
	return true
## Small pictures of things for the interface, drawn once out of the same meshes: list of layers (country/looks.gd: mesh, size, tint, lift). -> texture, 10 in a row, CELL pixels each; draw it with icon() as material. Call it while the title stands, at day.
const CELL := 96
func sheet(list: Array) -> Texture2D:
	var v := SubViewport.new(); v.own_world_3d = true; v.transparent_bg = true; v.size = Vector2i(10 * CELL, ceili(list.size() / 10.0) * CELL); v.positional_shadow_atlas_size = 0; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(v)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = v.size.y / float(CELL); c.far = 20.0; v.add_child(c); var o := cam.position; c.position = o + Vector3(0, 0, 8); var i := 0
	for l: Array in list:
		var box := AABB(); for q: Dictionary in l: var b: AABB = q.mesh.get_aabb(); b = AABB(b.position * q.size + Vector3(0, q.lift, 0), b.size * q.size); box = b if box.size == Vector3.ZERO else box.merge(b)
		var k := 0.84 / maxf(0.01, maxf(maxf(box.size.x, box.size.z) * 0.95, box.size.y * 0.9 + box.size.z * 0.3)); var at := o + Vector3(i % 10 - 4.5, (v.size.y / float(CELL)) * 0.5 - 0.5 - i / 10, 0)
		for q: Dictionary in l:
			var m := MultiMeshInstance3D.new(); var r := Basis.from_euler(Vector3(0.42, -0.5, 0.0)); m.multimesh = Mesh_.many(q.mesh, Mesh_.one(Transform3D(r.scaled(Vector3.ONE * k * q.size), at - r * (box.get_center() - Vector3(0, q.lift, 0)) * k), q.tint)); m.material_override = mats.thing; v.add_child(m)
		i += 1
	return v.get_texture()
func icon() -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://picture/icon.gdshader"); return m
