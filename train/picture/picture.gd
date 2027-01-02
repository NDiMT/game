extends Node
## Everything between the things and the glass (from survival/picture, FRAME; the look itself belongs to LAND later).
##   world  Node3D: every 3D node lives here      cam  the camera (core/eye.gd moves it through see())      hud  Control over everything, size in pixels of the window
##   material(name)   one for all: "thing" "land" (the same, moving with the line) "ground" "bits" "puff" "spark". Everything is a MultiMesh with colours and custom data
##   draw(mesh, transform, colour, custom, casts := true)      for whatever moves: call it anew every frame, at any time before flush(); all copies of a mesh are one draw. About 2 us a copy (native)
##   put(mesh, buffer, material, casts, coarse) -> node      for what stays: change it with set_buf(node, buffer), hide with show_(node, on), free with drop(node)
##   burst(mesh, kind "bits"|"puff"|"spark", list)      see fx/fx.gd: born once, the rest happens in the shader
##   land(o)  dist speed bend cut(Vector4) night wind      day(hour, grey, deep)   sun, sky, colours; deep 0..1 inside a tunnel      fires(list)  [[Vector3, reach], ...] nearest first, 8 count: lamps and fires, light up what is round them
##   see(place, yaw, pitch, far, fov)    on_glass(Vector3) -> pixels (counts the curve in)    ground_ray(pixels) -> [from, direction]    at_height(pixels, y) -> Vector3
##   hurt fade (0..1)  picture() -> Image  tier 0 high 1 middle 2 low  set_tier(t)  stats()
## Globals of the shaders: g_shade g_sun (towards the light) g_sunc g_sunc2 g_sky g_sky2 g_fog g_fog2 (near the sun, far from it) g_dn g_air(start, density) g_box g_eye g_pool g_poolbox g_time g_night g_wind g_dist g_speed g_bend g_cut
const Mesh_ := preload("res://core/mesh.gd")
const SHADERS := ["thing", "ground", "bits", "spark", "cast"]
const WEAK := ["thing", "ground"]
const WIDE := [1266.0, 844.0, 600.0]
const POOL := 24.0
signal tiered(t: int)
var world: Node3D
var cam: Camera3D
var hud: Control
var size := Vector2i(844, 390)
var tier := 1
var own := true
var focus := Vector3.ZERO
var hurt := 0.0
var fade := 0.0
var t := 0.0
var bend := 0.0
var sun := Vector3.UP
var mats := {}
var _full := {}
var _v3: SubViewport
var _vs: SubViewport
var _vp: SubViewport
var _pool: ShaderMaterial
var _g: Array[SubViewport] = []
var _out: ColorRect
var _cam2: Camera3D
var _dt := 0.016
var _slow := 0.0
var _easy := 0.0
var _wait := 20.0
var _tick := 0

static func G(k: String, v: Variant) -> void: RenderingServer.global_shader_parameter_set(k, v)
static func L(h: String, g := 1.0) -> Vector3: var c := Color(h).srgb_to_linear(); return Vector3(-log(1.0 - c.r * 0.97), -log(1.0 - c.g * 0.97), -log(1.0 - c.b * 0.97)) / 1.25 * g      # the light the last pass turns into this colour
static func lin(h: String) -> Vector3: var c := Color(h).srgb_to_linear(); return Vector3(c.r, c.g, c.b)
static var _known := false
static func globals() -> void:
	if _known: return
	_known = true; var rs := RenderingServer; var im := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8); im.fill(Color.WHITE)
	for k: String in ["g_shade", "g_pool"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_SAMPLER2D, ImageTexture.create_from_image(im))
	for k: String in ["g_sun", "g_sunc", "g_sunc2", "g_sky", "g_sky2", "g_dn", "g_fog", "g_fog2", "g_eye"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC3, Vector3.UP)
	for k: String in ["g_box", "g_poolbox", "g_cut"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 0, 0))
	rs.global_shader_parameter_add("g_air", rs.GLOBAL_VAR_TYPE_VEC2, Vector2(30, 0.01))
	for k: String in ["g_time", "g_night", "g_wind", "g_dist", "g_speed", "g_bend"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)

func setup(a: Dictionary) -> void:                              # a: tier= info= wide=
	globals()
	_v3 = SubViewport.new(); _v3.own_world_3d = true; _v3.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _v3.positional_shadow_atlas_size = 0; add_child(_v3); world = Node3D.new(); _v3.add_child(world)
	_vs = SubViewport.new(); _vs.size = Vector2i(1024, 1024); _vs.render_target_update_mode = SubViewport.UPDATE_ONCE; _vs.positional_shadow_atlas_size = 0; _v3.add_child(_vs)
	cam = Camera3D.new(); cam.near = 0.5; cam.far = 130.0; cam.cull_mask = 1; cam.environment = _env(Color.BLACK); world.add_child(cam)
	_cam2 = Camera3D.new(); _cam2.cull_mask = 2; _cam2.projection = Camera3D.PROJECTION_ORTHOGONAL; _cam2.size = 420; _cam2.far = 900; _cam2.position = Vector3(0, 400, 0); _cam2.rotation.x = -PI / 2; _cam2.environment = _env(Color.WHITE); _vs.add_child(_cam2); G("g_shade", _vs.get_texture())
	_vp = SubViewport.new(); _vp.size = Vector2i(192, 192); _vp.disable_3d = true; _vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; _v3.add_child(_vp); _pool = ShaderMaterial.new(); _pool.shader = load("res://picture/pool.gdshader"); var pr := ColorRect.new(); pr.size = Vector2(192, 192); pr.material = _pool; _vp.add_child(pr); G("g_pool", _vp.get_texture())
	for k: String in SHADERS: mats[k] = ShaderMaterial.new(); mats[k].shader = load("res://picture/%s.gdshader" % k); if k in WEAK: _full[k] = [mats[k].shader, load("res://picture/%s_weak.gdshader" % k)]
	mats.land = ShaderMaterial.new(); mats.land.shader = mats.thing.shader; mats.land.set_shader_parameter("moving", 1.0); mats.land_cast = ShaderMaterial.new(); mats.land_cast.shader = mats.cast.shader; mats.land_cast.set_shader_parameter("moving", 1.0); mats.puff = mats.bits; mats.spark.render_priority = 10; mats.ground.set_shader_parameter("noise", _noise())
	var src: Texture2D = _v3.get_texture()
	for i in 3:
		var v := SubViewport.new(); v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v); var r := ColorRect.new(); var m := ShaderMaterial.new(); m.shader = load("res://picture/glow.gdshader"); r.material = m; v.add_child(r); m.set_shader_parameter("src", src); m.set_shader_parameter("cut", 2.4 if i == 0 else 0.0); src = v.get_texture(); _g.append(v)
	_out = ColorRect.new(); var f := ShaderMaterial.new(); f.shader = load("res://picture/final.gdshader"); f.set_shader_parameter("src", _v3.get_texture()); f.set_shader_parameter("glow", src); _out.material = f; _out.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_out)
	hud = Control.new(); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(hud)
	own = not a.has("tier") and not a.has("shot"); tier = maxi(0, ["high", "middle", "low"].find(str(a.get("tier", "middle")).replace("mid", "middle").replace("dledle", "dle"))); get_window().size_changed.connect(_fit); set_tier(tier)
func _noise() -> ImageTexture:                                  # three soft noises that repeat: the ground's plates, its relief, its fine grain
	var l: Array[Image] = []
	for q: Array in [[11, 0.022], [23, 0.030], [37, 0.016]]:
		var n := FastNoiseLite.new(); n.seed = q[0]; n.frequency = q[1]; n.fractal_octaves = 2; l.append(n.get_seamless_image(128, 128, false, false, 0.25, true))
	var o := PackedFloat32Array(); o.resize(128 * 128 * 3)
	for c in 3:                                                 # eight bits make steps: smoothed as numbers, over the edge too
		var w := Image.create_empty(192, 192, false, Image.FORMAT_L8); l[c].convert(Image.FORMAT_L8); for j in [-96, 32, 160]: for i in [-96, 32, 160]: w.blit_rect(l[c], Rect2i(0, 0, 128, 128), Vector2i(i, j))
		w.convert(Image.FORMAT_RF); w.resize(64, 64, Image.INTERPOLATE_BILINEAR); w.resize(192, 192, Image.INTERPOLATE_CUBIC); var q := w.get_region(Rect2i(32, 32, 128, 128)).get_data().to_float32_array()
		for i in 128 * 128: o[i * 3 + c] = q[i]
	var im := Image.create_from_data(128, 128, false, Image.FORMAT_RGBF, o.to_byte_array()); im.convert(Image.FORMAT_RGBH); im.generate_mipmaps(); return ImageTexture.create_from_image(im)
func quad() -> Mesh: var q := QuadMesh.new(); q.size = Vector2(2, 2); return q
func _env(c: Color) -> Environment: var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = c; e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; return e
func _fit() -> void:
	var w := Vector2(get_window().size); var k := minf(1.0, WIDE[tier] / maxf(w.x, 1.0)); size = Vector2i(maxi(64, roundi(w.x * k)), maxi(32, roundi(w.y * k))); _v3.size = size; _v3.msaa_3d = [Viewport.MSAA_4X, Viewport.MSAA_2X, Viewport.MSAA_DISABLED][tier]
	for i in 3: _g[i].size = Vector2i(maxi(16, size.x / 4), maxi(8, size.y / 4)); _g[i].get_child(0).size = _g[i].size; _g[i].get_child(0).material.set_shader_parameter("step_", [Vector2(0.5 / size.x, 0.5 / size.y), Vector2(4.0 / size.x, 0), Vector2(0, 4.0 / size.y)][i])
	_out.size = w; hud.size = w; hud.position = Vector2.ZERO
func set_tier(n: int) -> void:
	tier = clampi(n, 0, 2); _fit(); for k: String in _full: if mats[k].shader != _full[k][1 if tier == 2 else 0]: mats[k].shader = _full[k][1 if tier == 2 else 0]
	mats.land.shader = mats.thing.shader; tiered.emit(tier)

# ------------------------------------------------------------------ things in the picture
func material(n: String) -> ShaderMaterial: return mats[n]
class Batch:
	var node: MultiMeshInstance3D
	var buf := PackedFloat32Array()
	var n := 0
	var was := 0
var _now := {}                                                  # mesh -> Batch
func draw(m: Mesh, x: Transform3D, c := Color.WHITE, k := Color(0, 0, 0, 0), casts := true) -> void:
	var q: Batch = _now.get(m); if q == null: q = Batch.new(); q.node = put(m, PackedFloat32Array(), "thing", casts); _now[m] = q
	var b := x.basis; var o := x.origin; q.n += 1; q.buf.append_array(PackedFloat32Array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, c.r, c.g, c.b, c.a, k.r, k.g, k.b, k.a]))
func flush() -> void:                                            # the game calls it once a frame, when everything has been drawn
	for q: Batch in _now.values():
		if q.n == 0:
			if q.was: show_(q.node, false); q.was = 0
			continue
		var room := maxi(4, nearest_po2(q.n)); q.buf.resize(room * 20); var mm := q.node.multimesh
		if mm.instance_count != room: mm.instance_count = room
		mm.buffer = q.buf; mm.visible_instance_count = q.n; if q.was == 0: show_(q.node, true)
		q.was = q.n; q.n = 0; q.buf.clear()
func put(mesh: Mesh, buf: PackedFloat32Array, mat := "thing", casts := false, coarse: Mesh = null) -> MultiMeshInstance3D:
	var i := MultiMeshInstance3D.new(); i.multimesh = Mesh_.many(mesh, buf); i.material_override = mats[mat]; i.custom_aabb = AABB(Vector3.ONE * -800, Vector3.ONE * 1600); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; world.add_child(i); i.visible = not buf.is_empty()
	if casts:
		var c := MultiMeshInstance3D.new(); c.multimesh = i.multimesh if coarse == null else Mesh_.many(coarse, buf); c.material_override = mats.land_cast if mat == "land" else mats.cast; c.layers = 2; c.custom_aabb = i.custom_aabb; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; world.add_child(c); c.visible = i.visible; i.set_meta("twin", c)
	return i
func _twin(i: Object) -> Variant: return i.get_meta("twin") if i.has_meta("twin") else null
func set_buf(i: MultiMeshInstance3D, buf: PackedFloat32Array) -> void:
	for n: MultiMeshInstance3D in [i, _twin(i)]:                # an empty one is hidden: the engine would still count and walk it
		if n and (n == i or n.multimesh != i.multimesh): if n.multimesh.instance_count != buf.size() / 20: n.multimesh.instance_count = buf.size() / 20
		if n: n.visible = not buf.is_empty() and not i.has_meta("off")
	if buf.is_empty(): return
	i.multimesh.buffer = buf; var c: Variant = _twin(i); if c and c.multimesh != i.multimesh: c.multimesh.buffer = buf
func show_(i: MultiMeshInstance3D, on: bool) -> void:
	if on: i.remove_meta("off")
	else: i.set_meta("off", true)
	on = on and i.multimesh.instance_count > 0; i.visible = on; var c: Variant = _twin(i); if c: c.visible = on
func drop(i: MultiMeshInstance3D) -> void:
	var c: Variant = _twin(i); if c: c.queue_free()
	i.queue_free()
# ------------------------------------------------------------------ light
# hour; sun near, strength, sun on the far side, strength; sky near, strength, sky far, strength; from below, strength; mist near, mist far, how far one sees
const HOURS := [
	[0.0, "#8CCCF0", 0.36, "#6070E0", 0.32, "#2E9AAC", 0.54, "#4450C4", 0.62, "#4A48A4", 0.40, "#207890", "#2C3A8C", 21],
	[4.0, "#8CCCF0", 0.36, "#6070E0", 0.32, "#2E9AAC", 0.54, "#4450C4", 0.62, "#4A48A4", 0.40, "#207890", "#2C3A8C", 21],
	[5.15, "#FFD490", 1.34, "#ECACC8", 0.80, "#D2C6EA", 0.68, "#88A4EC", 0.74, "#B49498", 0.42, "#FFE2AC", "#94A8DC", 20],
	[7.6, "#FFDE9A", 1.44, "#F2CCD0", 0.94, "#C4D2F0", 0.56, "#8CACF4", 0.64, "#B2A080", 0.38, "#FBE8AC", "#A8C0EC", 23],
	[10.0, "#FFEDC4", 1.48, "#F4E2EC", 1.02, "#B4CCF4", 0.50, "#88A8F8", 0.60, "#A8A070", 0.34, "#EEF0C4", "#A4C8F0", 25],
	[15.0, "#FFE4B0", 1.48, "#F4D4DC", 1.00, "#B8C8F2", 0.50, "#8CA4F4", 0.60, "#AC9C70", 0.34, "#F6E6B4", "#ACC0F0", 25],
	[17.8, "#FFCE80", 1.40, "#F4A8B0", 0.88, "#CDB8E4", 0.56, "#8C8CE4", 0.66, "#AC8494", 0.36, "#FFD890", "#B494D8", 23],
	[19.2, "#FFC07A", 1.26, "#DC84C4", 0.70, "#C8A4E4", 0.62, "#6068E4", 0.84, "#9868AC", 0.40, "#FFC488", "#7C6CD4", 21],
	[20.3, "#FFA684", 0.86, "#8C64D0", 0.48, "#A080DC", 0.62, "#4460D0", 0.72, "#6A54B4", 0.42, "#E090AC", "#4A56BC", 21],
	[21.3, "#8CCCF0", 0.36, "#6070E0", 0.32, "#2E9AAC", 0.54, "#4450C4", 0.62, "#4A48A4", 0.40, "#207890", "#2C3A8C", 21],
	[24.0, "#8CCCF0", 0.36, "#6070E0", 0.32, "#2E9AAC", 0.54, "#4450C4", 0.62, "#4A48A4", 0.40, "#207890", "#2C3A8C", 21]]
var _rows: Array = []                                           # the same as light: [hour, sun, sun far, sky, sky far, below, mist, mist far, see]
func _sky(h: float) -> Array:
	if _rows.is_empty(): for r: Array in HOURS: _rows.append([r[0], L(r[1], r[2]), L(r[3], r[4]), L(r[5], r[6]), L(r[7], r[8]), L(r[9], r[10]), L(r[11], 0.92), L(r[12], 0.92), float(r[13])])
	var i := 0
	while i < _rows.size() - 2 and h >= _rows[i + 1][0]: i += 1
	var a: Array = _rows[i]; var b: Array = _rows[i + 1]; var f := smoothstep(0.0, 1.0, (h - a[0]) / (b[0] - a[0])); var o := [h]
	for k in range(1, 9): o.append(lerp(a[k], b[k], f))
	return o
var night := 0.0
func land(o: Dictionary) -> void:                                # what moves: every frame
	bend = o.get("bend", 0.0); G("g_dist", o.get("dist", 0.0)); G("g_speed", o.get("speed", 0.0)); G("g_bend", bend); G("g_cut", o.get("cut", Vector4.ZERO)); G("g_wind", o.get("wind", 0.3))
func day(h: float, grey := 0.0, deep := 0.0) -> void:
	night = clampf(smoothstep(20.0, 21.5, h) + smoothstep(5.2, 4.0, h), 0.0, 1.0); var q := _sky(h); var day_ := clampf((h - 5.0) / 16.0, 0.0, 1.0); var s := sin(day_ * PI)
	var d := Vector3(cos(day_ * PI) * 0.90, 0.35 + 0.95 * pow(s, 1.3), -0.48).normalized(); sun = d if night < 0.5 else Vector3(0.50, 0.95, -0.55).normalized()
	var v := [q[1] * (1.0 - 0.72 * grey), q[2] * (1.0 - 0.72 * grey), q[3] * (1.0 + 0.2 * grey), q[4] * (1.0 + 0.2 * grey), q[5], q[6].lerp(q[3], grey * 0.6), q[7].lerp(q[4], grey * 0.6)]
	if deep > 0.0: var u := [L("#7FB8E0", 0.16), L("#5A6AC8", 0.14), L("#5C4A9C", 0.40), L("#3C3A90", 0.38), L("#4E3A70", 0.30), L("#1C1440", 0.8), L("#141440", 0.8)]; for i in 7: v[i] = v[i].lerp(u[i], deep)
	var names := ["g_sunc", "g_sunc2", "g_sky", "g_sky2", "g_dn", "g_fog", "g_fog2"]; for i in 7: G(names[i], v[i])
	G("g_air", Vector2(lerpf(q[8] + 6.0, 26.0, deep), 0.021 + 0.012 * grey)); G("g_night", maxf(night, deep)); var fog: Vector3 = v[5].lerp(v[6], 0.5); cam.environment.background_color = Color(sqrt(fog.x / (1 + fog.x)), sqrt(fog.y / (1 + fog.y)), sqrt(fog.z / (1 + fog.z)))
	_out.material.set_shader_parameter("sat", lerpf(1.14, 1.20, maxf(night, deep))); _out.material.set_shader_parameter("crisp", 0.36 * (1.0 - maxf(night, deep)))
func fires(l: Array) -> void:                                   # all of them into one small picture of their light (pool.gdshader): what is drawn looks there once, however many burn
	l = l.slice(0, 8)
	if l.is_empty(): if _lit: _lit = false; G("g_poolbox", Vector4.ZERO); _vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if l.is_empty(): return
	_lit = true; var b := Vector4(snappedf(focus.x, 0.25), snappedf(focus.z, 0.25), POOL, l[0][0].y - 0.6); var f: Array = []
	for i in 8: f.append(Vector4(l[i][0].x, l[i][0].z + bend * l[i][0].x * l[i][0].x, l[i][1] * (1.0 + 0.030 * sin(t * 9.0 + i * 3.0) + 0.022 * sin(t * 14.3 + i)), 0.6) if i < l.size() else Vector4.ZERO)
	_pool.set_shader_parameter("f", f); _pool.set_shader_parameter("box", Vector4(b.x, b.y, POOL, l.size())); _vp.render_target_update_mode = SubViewport.UPDATE_ONCE; G("g_poolbox", b)
var _lit := false

# ------------------------------------------------------------------ the eye
func see(at: Vector3, yaw: float, pitch: float, far: float, fov := 38.0) -> void:
	focus = at; cam.fov = fov; cam.position = at + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * far; cam.rotation = Vector3(-pitch, yaw, 0); G("g_eye", cam.position)
	var every: int = [1, 2, 3][tier]; _tick += 1
	if _tick % every == 0 or _tick < 9:                         # the sun's picture: the lower the tier, the less often; its box moves only with it
		var mid := at + Vector3(-sin(yaw), 0, -cos(yaw)) * 4.0; var half: float = [19.0, 17.5, 17.0][tier]; var s := half / 512.0 * 8.0; G("g_box", Vector4(snappedf(mid.x, s), snappedf(mid.y, s), snappedf(mid.z, s), half)); G("g_sun", sun); _vs.render_target_update_mode = SubViewport.UPDATE_ONCE
func ground_ray(p: Vector2) -> Array: var q := p * Vector2(size) / _out.size; return [cam.project_ray_origin(q), cam.project_ray_normal(q)]
func at_height(p: Vector2, y: float) -> Vector3: var r := ground_ray(p); var d: Vector3 = r[1]; var q: Vector3 = r[0] + d * ((y - r[0].y) / minf(d.y, -0.01)); q.z -= bend * q.x * q.x; return q
func on_glass(p: Vector3) -> Vector2: p.z += bend * p.x * p.x; return cam.unproject_position(p) * _out.size / Vector2(size)
func picture() -> Image: return get_window().get_texture().get_image()
func stats() -> Dictionary:
	var q := func(v: SubViewport, k: int) -> int: return RenderingServer.viewport_get_render_info(v.get_viewport_rid(), 0, k)
	return {"triangles": q.call(_v3, 1), "draws": q.call(_v3, 2), "sun_triangles": q.call(_vs, 1), "sun_draws": q.call(_vs, 2), "ms": snappedf(_dt * 1000.0, 0.1), "tier": tier, "size": [size.x, size.y]}
func tick(dt: float) -> void:
	G("g_time", t); _dt = lerpf(_dt, dt, 0.05); var m: ShaderMaterial = _out.material; m.set_shader_parameter("hurt", hurt); m.set_shader_parameter("fade", fade)
	if own: _weigh(dt)
func run(dt: float) -> void: t += dt                            # the clock of bits and sparks: the game moves it, so that a short stop holds them too
func _weigh(dt: float) -> void:                                  # slower than 28 ms for 1.5 s: coarser; a long easy time: finer, and each try that fails makes the next wait longer
	if dt > 0.25: return
	_slow = _slow + dt if _dt > 0.030 else 0.0; _easy = _easy + dt if _dt < 0.0175 else 0.0
	if _slow > 1.5 and tier < 2: _slow = 0.0; _wait *= 2.0; set_tier(tier + 1)
	elif _easy > _wait and tier > 0: _easy = 0.0; set_tier(tier - 1)
## Every shader drawn once, under the title's cover: main.gd calls warm_begin() and asks warm() each frame until it is true
func warm_begin() -> void:
	for k: String in ["thing", "land", "ground", "bits", "spark"]: var i := put(Mesh_.of("warm", [["ball", Vector3.ZERO, Vector3.ZERO, 0.001, "808080"]]), Mesh_.one(Transform3D(Basis(), Vector3.ZERO)), k, k == "thing"); i.add_to_group("warm")
	for k: String in _full:                                     # the twin that is not in use
		var m := ShaderMaterial.new(); m.shader = _full[k][0 if tier == 2 else 1]; var i := put(Mesh_.of("warm", []), Mesh_.one(Transform3D(Basis(), Vector3.ZERO)), k); i.material_override = m; i.add_to_group("warm")
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE; _warm = 3
var _warm := 0
func warm() -> bool:
	for i: Node in get_tree().get_nodes_in_group("warm"): if i is Node3D: i.position = cam.position - cam.basis.z * 3.0
	var g: Variant = JavaScriptBridge.get_interface("window").__glsl if OS.has_feature("web") else null
	if g != null and not bool(g.ready("@1")): return false
	_warm -= 1; if _warm > 0: return false
	for i: Node in get_tree().get_nodes_in_group("warm"): i.queue_free()
	return true
