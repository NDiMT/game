extends Node
## Everything between the things and the glass (COUNTRY). Look 3: smooth bodies in strong luminous colour, warm on the sun's side of the picture, cool on the far side; nights teal, never black.
##   world            Node3D: every 3D node of the game is put in here        cam        the camera (core/eye.gd moves it through see())        hud    Control over everything, size in pixels of the window: the interface lives there
##   material(name)   -> ShaderMaterial, one for all: "thing" "hole" "ground" "water" "ghost" "spark" "cast". Draw everything as MultiMesh with colours and custom data (core/mesh.gd), also single things: each shader drawn another way is one more program for the phone
##   put(mesh, buffer, material, casts, coarse) -> MultiMeshInstance3D in the world, with its twin for the sun's picture if it casts; change it with set_buf(node, buffer); free it with drop(node). put_sun(mesh, buffer): only a shadow
##   day(clock, time)  the hour, season and weather of the world: sun, sky, colours, rain          fires(list, walls)  [[Vector3 flame, reach m], ...] nearest first, 8 count; walls [[Vector2, radius, height of its head], ...] what throws shadows in the light of the nearest three
##   land(light, fog, dt)  the air of the land one stands in (country calls it)          below 0..1 under the ground          feet: Vector3 of the one who plays here: grass gives way, trees before him open
##   see(place, yaw, pitch, far, fov)          focus: Vector3 what the camera looks at       ground_ray(p) -> [from, direction] of a point of the window       sees(x, z, margin) is that piece of land in the picture
##   hurt fade mind (0..1)   flash(k)   picture() -> Image   tier 0 high 1 middle 2 low, set_tier(t), signal tiered   size (of the 3D picture)   stats() -> {triangles, draws, ms}
## Globals of the shaders: g_land g_soil (country gives them: maps()) g_shade g_sun (towards the light) g_sunc g_sunc2 g_sky g_sky2 g_fog g_fog2 (near the sun, far from it) g_dn g_air(start, density) g_box g_eye g_pool g_poolbox g_feet g_time g_night g_snow g_wet g_wind g_mind g_ripple (MYSTERY sets it)
const Mesh_ := preload("res://core/mesh.gd")
const SHADERS := ["thing", "hole", "ground", "water", "ghost", "spark", "cast"]
const WEAK := ["thing", "ground"]                      # these have a light twin (<name>_weak.gdshader) for tier 2
const WIDE := [1266.0, 844.0, 600.0]                            # the 3D picture's width by tier
const POOL := 24.0                                              # half the width of the fires' picture, m
signal tiered(t: int)
var world: Node3D
var cam: Camera3D
var hud: Control
var size := Vector2i(844, 390)
var tier := 1
var own := true                                                 # finds its tier by the clock
var info := false
var focus := Vector3.ZERO
var feet := Vector3(0, -99, 0)
var hurt := 0.0
var fade := 0.0
var mind := 0.0
var below := 0.0
var t := 0.0
var still := false                                              # pause: nothing sways
var night := 0.0
var dusk := 0.0
var sun := Vector3.UP                                           # towards the light
var mats := {}
var _full := {}                                                 # name -> [shader, its light twin]
var _v3: SubViewport
var _vs: SubViewport
var _vp: SubViewport                                            # the fires' picture
var _pool: ShaderMaterial
var _g: Array[SubViewport] = []
var _out: ColorRect
var _cam2: Camera3D
var _rain: MultiMeshInstance3D
var _fx: MultiMeshInstance3D                                    # halos and sparks of the fires
var _motes: MultiMeshInstance3D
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
	for k: String in ["g_land", "g_soil", "g_shade", "g_pool"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_SAMPLER2D, ImageTexture.create_from_image(im))
	for k: String in ["g_sun", "g_sunc", "g_sunc2", "g_sky", "g_sky2", "g_dn", "g_fog", "g_fog2", "g_eye"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC3, Vector3.UP)
	for k: String in ["g_box", "g_poolbox", "g_feet"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 0, 0))
	rs.global_shader_parameter_add("g_air", rs.GLOBAL_VAR_TYPE_VEC2, Vector2(30, 0.01))
	for k: String in ["g_time", "g_night", "g_snow", "g_wet", "g_wind", "g_mind", "g_ripple"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)

func setup(a: Dictionary) -> void:                              # a: tier= info= wide=
	globals(); info = a.has("info")
	_v3 = SubViewport.new(); _v3.own_world_3d = true; _v3.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _v3.positional_shadow_atlas_size = 0; add_child(_v3); world = Node3D.new(); _v3.add_child(world)
	_vs = SubViewport.new(); _vs.size = Vector2i(1024, 1024); _vs.render_target_update_mode = SubViewport.UPDATE_ONCE; _vs.positional_shadow_atlas_size = 0; _v3.add_child(_vs)
	cam = Camera3D.new(); cam.near = 0.5; cam.far = 130.0; cam.cull_mask = 1; cam.environment = _env(Color.BLACK); world.add_child(cam)
	_cam2 = Camera3D.new(); _cam2.cull_mask = 2; _cam2.projection = Camera3D.PROJECTION_ORTHOGONAL; _cam2.size = 420; _cam2.far = 900; _cam2.position = Vector3(0, 400, 0); _cam2.rotation.x = -PI / 2; _cam2.environment = _env(Color.WHITE); _vs.add_child(_cam2); G("g_shade", _vs.get_texture())
	_vp = SubViewport.new(); _vp.size = Vector2i(192, 192); _vp.disable_3d = true; _vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; _v3.add_child(_vp); _pool = ShaderMaterial.new(); _pool.shader = load("res://picture/pool.gdshader"); var pr := ColorRect.new(); pr.size = Vector2(192, 192); pr.material = _pool; _vp.add_child(pr); G("g_pool", _vp.get_texture())
	for k: String in SHADERS: mats[k] = ShaderMaterial.new(); mats[k].shader = load("res://picture/%s.gdshader" % k); if k in WEAK: _full[k] = [mats[k].shader, load("res://picture/%s_weak.gdshader" % k)]
	mats.water.render_priority = -5; mats.ghost.render_priority = 5; mats.spark.render_priority = 10; mats.ground.set_shader_parameter("noise", _noise())
	var src: Texture2D = _v3.get_texture()
	for i in 3:
		var v := SubViewport.new(); v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v); var r := ColorRect.new(); var m := ShaderMaterial.new(); m.shader = load("res://picture/glow.gdshader"); r.material = m; v.add_child(r); m.set_shader_parameter("src", src); m.set_shader_parameter("cut", 2.4 if i == 0 else 0.0); src = v.get_texture(); _g.append(v)
	_out = ColorRect.new(); var f := ShaderMaterial.new(); f.shader = load("res://picture/final.gdshader"); f.set_shader_parameter("src", _v3.get_texture()); f.set_shader_parameter("glow", src); _out.material = f; _out.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_out)
	hud = Control.new(); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(hud)
	own = not a.has("tier") and not a.has("shot"); tier = maxi(0, ["high", "middle", "low"].find(str(a.get("tier", "middle")).replace("mid", "middle").replace("dledle", "dle"))); get_window().size_changed.connect(_fit); set_tier(tier)
	var b := PackedFloat32Array(); for i in 300: b.append_array(Mesh_.one(Transform3D(Basis(), Vector3.ZERO), Color(1, 1, 1, 1), Color(0, i / 300.0, 0, 0)))
	_rain = put(quad(), b, "spark"); _rain.visible = false
	b = PackedFloat32Array(); for i in 70: b.append_array(Mesh_.one(Transform3D(Basis().scaled(Vector3.ONE * (0.02 + 0.03 * fposmod(i * 0.37, 1.0))), Vector3.ZERO), Color(1, 1, 1, 1), Color(6, i / 70.0, 0.8, 0)))
	_motes = put(quad(), b, "spark"); _fx = put(quad(), PackedFloat32Array(), "spark"); _fx.visible = false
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
	tiered.emit(tier)

# ------------------------------------------------------------------ things in the picture
func material(n: String) -> ShaderMaterial: return mats[n]
func put(mesh: Mesh, buf: PackedFloat32Array, mat := "thing", casts := false, coarse: Mesh = null) -> MultiMeshInstance3D:
	var i := MultiMeshInstance3D.new(); i.multimesh = Mesh_.many(mesh, buf); i.material_override = mats[mat]; i.custom_aabb = AABB(Vector3.ONE * -800, Vector3.ONE * 1600); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; world.add_child(i); i.visible = not buf.is_empty()
	if casts:
		var c := MultiMeshInstance3D.new(); c.multimesh = i.multimesh if coarse == null else Mesh_.many(coarse, buf); c.material_override = mats.cast; c.layers = 2; c.custom_aabb = i.custom_aabb; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; world.add_child(c); c.visible = i.visible; i.set_meta("twin", c)
	return i
func put_sun(mesh: Mesh, buf: PackedFloat32Array) -> MultiMeshInstance3D: var i := put(mesh, buf, "cast"); i.layers = 2; return i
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
func maps(land: Texture2D, soil: Texture2D) -> void: G("g_land", land); G("g_soil", soil)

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
var _lt := Vector3.ONE                                          # the light and mist of the land
var _lf := Vector3.ONE * 0.5
var _was := -99.0
func land(light: Vector3, fog: Vector3, dt: float) -> void: var k := 1.0 - exp(-dt * 0.8); _lt = _lt.lerp(light, k); _lf = _lf.lerp(fog, k)
func _sky(h: float) -> Array:
	if _rows.is_empty(): for r: Array in HOURS: _rows.append([r[0], L(r[1], r[2]), L(r[3], r[4]), L(r[5], r[6]), L(r[7], r[8]), L(r[9], r[10]), L(r[11], 0.92), L(r[12], 0.92), float(r[13])])
	var i := 0
	while i < _rows.size() - 2 and h >= _rows[i + 1][0]: i += 1
	var a: Array = _rows[i]; var b: Array = _rows[i + 1]; var f := smoothstep(0.0, 1.0, (h - a[0]) / (b[0] - a[0])); var o := [h]
	for k in range(1, 9): o.append(lerp(a[k], b[k], f))
	return o
func day(c: float, time: RefCounted) -> void:
	var h: float = time.hour(c); var w: Dictionary = time.weather(c); var grey := maxf(w.rain, w.snow); night = time.dark(c); dusk = smoothstep(16.8, 19.0, h) * (1.0 - night) if h > 12.0 else 0.0; var q := _sky(h); var day_ := clampf((h - 5.0) / 16.0, 0.0, 1.0); var s := sin(day_ * PI)
	var d := Vector3(cos(day_ * PI) * 0.90, 0.35 + 0.95 * pow(s, 1.3), -0.48); var m := Vector3(0.50, 0.95, -0.55); d = d.normalized(); m = m.normalized(); d = d if night < 0.5 else m      # the sun goes round in the north: in the usual view it stands before us and shines through leaves and grass
	var deep := below; var lit := 1.0 - night; sun = d if deep < 0.5 else Vector3(0.25, 1.0, -0.35).normalized(); var tint := Vector3.ONE.lerp(_lt, 0.28 * lit); var air := 0.34 * lit
	var v := [q[1] * tint * (1.0 - 0.72 * grey), q[2] * tint * (1.0 - 0.72 * grey), q[3] * (1.0 + 0.2 * grey), q[4] * (1.0 + 0.2 * grey), q[5], q[6].lerp(_lf, air).lerp(q[3], grey * 0.6), q[7].lerp(_lf, air).lerp(q[4], grey * 0.6)]
	if deep > 0.0: var u := [L("#7FD8D0", 0.20), L("#4A86C8", 0.16), L("#2F8C98", 0.50), L("#2C5F9C", 0.48), L("#3E4A90", 0.36), L("#123E50", 0.8), L("#102C50", 0.8)]; for i in 7: v[i] = v[i].lerp(u[i], deep)
	var names := ["g_sunc", "g_sunc2", "g_sky", "g_sky2", "g_dn", "g_fog", "g_fog2"]; for i in 7: G(names[i], v[i])
	_sunc = v[0]; G("g_air", Vector2(lerpf(q[8], 15.0, deep) - 9.0 * w.fog * (1.0 - deep), 0.021 + 0.03 * w.fog + 0.012 * grey)); G("g_night", maxf(night, deep)); G("g_snow", time.lies(c) * (1.0 - deep)); G("g_wet", lerpf(time.wet(c), 0.35, deep)); G("g_wind", w.wind * (1.0 - deep)); var fog: Vector3 = v[5].lerp(v[6], 0.5); cam.environment.background_color = Color(sqrt(fog.x / (1 + fog.x)), sqrt(fog.y / (1 + fog.y)), sqrt(fog.z / (1 + fog.z)))
	_rain.visible = grey > 0.05 and deep < 0.5; _motes.visible = grey < 0.3 and deep < 0.5
	if _rain.visible:
		var mm := _rain.multimesh; mm.visible_instance_count = int(300 * grey); var kind := 4.0 if w.snow > 0.0 else 3.0
		if (_rain.get_meta("kind") if _rain.has_meta("kind") else 0.0) != kind: _rain.set_meta("kind", kind); for j in 300: mm.set_instance_transform(j, Transform3D(Basis().scaled(Vector3.ONE * (1.0 if kind == 3.0 else 0.035)), Vector3.ZERO)); mm.set_instance_custom_data(j, Color(kind, j / 300.0, 0.30 if kind == 3.0 else 0.9, 0))
	_out.material.set_shader_parameter("sat", lerpf(1.16 - 0.08 * dusk, 1.20, maxf(night, deep)))
	_out.material.set_shader_parameter("crisp", (0.42 - 0.22 * dusk) * (1.0 - maxf(night, deep)))
var _sunc := Vector3.ONE
var _round := PackedFloat32Array()
var _tex: ImageTexture
var _key := 0
func fires(l: Array, walls: Array) -> void:                     # all of them into one small picture of their light (pool.gdshader): what is drawn looks there once, however many burn
	l = l.slice(0, 8)
	if l.is_empty(): if _key != 0: _key = 0; G("g_poolbox", Vector4.ZERO); _vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; _fx.visible = false
	if l.is_empty(): return
	var b := Vector4(snappedf(focus.x, 0.25), snappedf(focus.z, 0.25), POOL, l[0][0].y - 0.6); var f: Array = []
	for i in 8: f.append(Vector4(l[i][0].x, l[i][0].z, l[i][1] * (1.0 + 0.030 * sin(t * 9.0 + i * 3.0) + 0.022 * sin(t * 14.3 + i)), 0.6) if i < l.size() else Vector4.ZERO)
	if _tick % 2 == 0 or _tex == null:
		_round.resize(8192); _round.fill(1e4)
		for i in mini(3, l.size()):
			var p: Vector3 = l[i][0]; var r: float = l[i][1]
			for o: Array in walls:
				var d: Vector2 = o[0] - Vector2(p.x, p.z); var far := d.length(); if far > r * 1.2 or far < o[1] + 0.25: continue
				var m := (d.angle() / TAU + 0.5) * 512.0; var k := int(ceilf(asin(minf(1.0, o[1] / far)) / TAU * 512.0)); var tall: float = clampf((o[2] - p.y + 0.6) * 1.2, 0.3, 30.0) * far / 2.0
				for j in range(int(m) - k, int(m) + k + 1): var q := (i * 512 + posmod(j, 512)) * 2; if far < _round[q]: _round[q] = far; _round[q + 1] = tall
		var im := Image.create_from_data(512, 8, false, Image.FORMAT_RGF, _round.to_byte_array())
		if _tex == null: _tex = ImageTexture.create_from_image(im); _pool.set_shader_parameter("near_", _tex)
		else: _tex.update(im)
	_pool.set_shader_parameter("f", f); _pool.set_shader_parameter("box", Vector4(b.x, b.y, POOL, l.size())); _vp.render_target_update_mode = SubViewport.UPDATE_ONCE; G("g_poolbox", b)
	var key := hash(l.map(func(q: Array) -> Array: return [q[0].snapped(Vector3.ONE * 0.06), roundf(q[1])]))
	if key != _key:
		_key = key; var s := PackedFloat32Array(); var k := 0
		for q: Array in l:
			var p: Vector3 = q[0]; var r := clampf(q[1] / 9.0, 0.35, 1.1); s.append_array(Mesh_.one(Transform3D(Basis().scaled(Vector3.ONE * 2.1 * r), p), Color(1.0, 0.36, 0.09), Color(1, k * 0.13, 0.20, 0))); s.append_array(Mesh_.one(Transform3D(Basis().scaled(Vector3.ONE * 0.9 * r), p), Color(1.0, 0.62, 0.22), Color(1, k * 0.13 + 0.05, 0.34, 0)))
			if q[1] > 3.5: for i in 5: s.append_array(Mesh_.one(Transform3D(Basis().scaled(Vector3.ONE * 0.026), p), Color.WHITE, Color(2, fposmod(k * 0.17 + i * 0.21, 1.0), 1, 0)))
			k += 1
		set_buf(_fx, s); _fx.visible = true

# ------------------------------------------------------------------ the eye
var _c := Vector2.ZERO                                          # of the camera on the map, its way, and what of the land is in the picture
var _f := Vector2(0, -1)
var _z := Vector2(0, 40)
var _w := Vector2(10, 0.7)
func see(at: Vector3, yaw: float, pitch: float, far: float, fov := 38.0) -> void:
	focus = at; cam.fov = fov; cam.position = at + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * far; cam.rotation = Vector3(-pitch, yaw, 0); G("g_eye", cam.position); G("g_feet", Vector4(feet.x, feet.y, feet.z, 1.05))
	var every: int = [1, 2, 3][tier]; _tick += 1
	if _tick % every == 0 or _tick < 9:                         # the sun's picture: the lower the tier, the less often; its box moves only with it
		var mid := at + Vector3(-sin(yaw), 0, -cos(yaw)) * 4.0; var half: float = [30.0, 27.0, 25.0][tier]; var s := half / 512.0 * 8.0; G("g_box", Vector4(snappedf(mid.x, s), snappedf(mid.y, s), snappedf(mid.z, s), half)); G("g_sun", sun); _vs.render_target_update_mode = SubViewport.UPDATE_ONCE
	var h := sin(pitch) * far; var half_ := deg_to_rad(fov * 0.5); var tx := tan(half_) * size.x / maxf(1.0, size.y); _c = Vector2(cam.position.x, cam.position.z); _f = Vector2(-sin(yaw), -cos(yaw)); _z = Vector2(h / tan(minf(pitch + half_, 1.55)), minf(h / tan(maxf(pitch - half_, 0.05)), 46.0)); _w = Vector2(h * sin(pitch) * tx, cos(pitch) * tx)
func sees(x: float, z: float, m := 1.0) -> bool:
	var dx := x - _c.x; var dz := z - _c.y; var f := dx * _f.x + dz * _f.y; return f > _z.x - m and f < _z.y + m and absf(dz * _f.x - dx * _f.y) < _w.x + _w.y * f + m * 1.2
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
	for k: String in _full:                                     # the twin that is not in use
		var m := ShaderMaterial.new(); m.shader = _full[k][0 if tier == 2 else 1]; var i := put(Mesh_.of("warm", []), Mesh_.one(Transform3D(Basis(), Vector3.ZERO)), k); i.material_override = m; i.add_to_group("warm")
	var r := ColorRect.new(); r.size = Vector2(2, 2); r.material = icon(); r.add_to_group("warm"); hud.add_child(r); _vp.render_target_update_mode = SubViewport.UPDATE_ONCE; _warm = 3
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
