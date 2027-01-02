extends Node
## Everything between the things and the glass: the DRAWN look (rules and colours: looks/kit/LOOK.md; how to add a model, a pose, a puff: ARCHITECTURE.md "Drawn").
##   world  Node3D: every 3D node lives here      cam  the camera (core/eye.gd moves it through see())      hud  Control over everything, size in pixels of the window
## ONE PROGRAM draws all that is solid (toon), one casts shadows, one draws all that has no body (puff). So nothing new has to be warmed when a model is added.
##   material(name)   "thing" "land" (goes by with the line) "ground" "bits" (pieces that fly) "puff"
##   draw(mesh, transform, colour, custom, casts := true)      whatever moves: call it anew every frame, at any time before flush(); all copies of a mesh are one draw. colour multiplies the paint (ink stays ink). custom: x own number (moves the brush), y flash 0..1, z > 0 burning < 0 frozen
##   figure(mesh, fig, transform, colour, custom, casts)       the same for a body with bones: fig = Fig.new() (picture/fig.gd) whose bones were set this frame
##   put(mesh, buffer, material, casts, coarse) -> node      what stays: change it with set_buf(node, buffer), hide with show_(node, on), free with drop(node)       stand(x, y, z, size, turn, colour, lap, pace) -> 20 numbers for put(.., "land"): comes round again after `lap` metres
##   air(p, size, kind, colour, seed, age 0..1, turn)   one drawn puff for this frame only       dab(p, along, width, colour, seed, kind 3 7 8)  a stroke along a line, for this frame       kinds: SMOKE STAR RING STREAK FIRE STORM FORCE WIND BEAM
##   born(p, v, kind, size, life, colour, pull, drag, wind, turn, late)      a puff that lives by itself; kind BANG = fire that becomes smoke      piece(p, v, size, life, colour, pull, drag, floor, stretch)   a splinter that hops and lies
##   bill(p, size, roll, near) -> Transform3D   a flat drawing turned to the eye       wedge(p, d, long, wide) -> Transform3D   flat along d
##   land(o)  dist speed bend cut(Vector4 from, to, kind)      day(hour, grey, deep)   light, sky, colours; deep 0..1 inside a tunnel      region("haywire" "cold" "lastly")      fires(list)  [[Vector3, reach, Color], ...] at most 4: lamps and fires, warm pools of light
##   see(place, yaw, pitch, far, fov)    on_glass(Vector3) -> pixels (curve and rolling land counted in)    ground_ray(pixels) -> [from, direction]    at_height(pixels, y) -> Vector3
##   step(shift) -> Vector3  a wobble in whole pixels     px  so many pixels of the window is one of the picture     film(folder, n)  the small glass frame by frame
##   hurt fade (0..1)  picture() -> Image  tier 0 high 1 middle 2 low  set_tier(t)  stats()    smoke gulp  the colours of the hour for smoke and for the Gulp
## Globals of the shaders: g_sun (towards the light) g_lit g_shd g_haze g_haze2 g_air(start, full, strength) g_ink g_lamp0..3 g_lampc0..3 g_box g_roll g_time g_hand g_dist g_speed g_bend g_cut
enum {SMOKE, STAR, RING, STREAK, FIRE, STORM, FORCE, WIND, BEAM, BANG}
const Mesh_ := preload("res://core/mesh.gd")
const Paint := preload("res://picture/paint.gd")
const ROW := 240.0                                              # the small glass: as many whole enlargements as leave at least so many rows and COLUMNS of pixels; a phone gets 260 to 292 rows, a pixel of 1.3 to 1.5 points
const COLUMN := 500.0
const RIM := 1                                                  # so many pixels more on every side: the enlarged picture is pushed about by what the camera has left over
const ROWS := 64                                                # figures in one picture
const TEXELS := 80
const PUFFS := 220
const BITS := 160
signal tiered(t: int)
var world: Node3D
var cam: Camera3D
var hud: Control
var size := Vector2i(563, 260)                                  # of the small glass, rim included
var px := 1                                                     # a pixel of the picture is so many pixels of the window
var left := Vector2.ZERO                                        # what the camera could not move in whole pixels (pixels of the window)
var tier := 1
var own := true
var focus := Vector3.ZERO
var hurt := 0.0
var fade := 0.0
var t := 0.0
var bend := 0.0
var sun := Vector3.UP
var night := 0.0
var smoke := Color("#ffe9cc")
var gulp := Color("#4f3080")
var mats := {}
var brush: ImageTexture
var wash: ImageTexture
var _v3: SubViewport
var _vp: SubViewport
var _ink: ShaderMaterial
var _vl: SubViewport
var _bake: ShaderMaterial
var _vs: SubViewport
var _out: TextureRect
var _page: ColorRect
var _sky: ShaderMaterial
var _dt := 0.016
var _slow := 0.0
var _easy := 0.0
var _wait := 20.0
var _tick := 0
var _dist := 0.0

static func G(k: String, v: Variant) -> void: RenderingServer.global_shader_parameter_set(k, v)
static func col3(h: String) -> Vector3: var c := Color(h); return Vector3(c.r, c.g, c.b)
static var _known := false
static func globals() -> void:
	if _known: return
	_known = true; var rs := RenderingServer
	for k: String in ["g_sun", "g_lit", "g_shd", "g_haze", "g_haze2", "g_ink", "g_lampc0", "g_lampc1", "g_lampc2", "g_lampc3", "g_ahead"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC3, Vector3.UP)
	for k: String in ["g_eye", "g_box", "g_roll", "g_cut", "g_air", "g_lamp0", "g_lamp1", "g_lamp2", "g_lamp3"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 0, 0))
	for k: String in ["g_time", "g_hand", "g_dist", "g_speed", "g_bend"]: rs.global_shader_parameter_add(k, rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)

func setup(a: Dictionary) -> void:                              # a: tier= info= wide=
	globals(); G("g_roll", Vector4(-7.5, 0.05, 0, 0)); G("g_lamp0", Vector4.ZERO)
	_v3 = SubViewport.new(); _v3.own_world_3d = true; _v3.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _v3.positional_shadow_atlas_size = 0; _vp = SubViewport.new(); _vp.disable_3d = true; _vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(_vp); _vp.add_child(_v3); world = Node3D.new(); _v3.add_child(world)
	_vs = SubViewport.new(); _vs.size = Vector2i(1024, 1024); _vs.render_target_update_mode = SubViewport.UPDATE_ONCE; _vs.positional_shadow_atlas_size = 0; _v3.add_child(_vs)
	cam = Camera3D.new(); cam.near = 1.0; cam.far = 400.0; cam.cull_mask = 1; cam.environment = _env(Color.BLACK); world.add_child(cam)
	var c2 := Camera3D.new(); c2.cull_mask = 2; c2.fov = 120; c2.position = Vector3(0, 30, 30); c2.rotation.x = -PI / 4; c2.environment = _env(Color.WHITE); _vs.add_child(c2)
	var im := Image.create_from_data(128, 128, false, Image.FORMAT_RGB8, FileAccess.get_file_as_bytes("res://picture/mesh/brush.bin")); im.generate_mipmaps(); brush = ImageTexture.create_from_image(im)
	im = Image.create_from_data(128, 128, false, Image.FORMAT_RGBA8, FileAccess.get_file_as_bytes("res://picture/mesh/wash.bin")); im.generate_mipmaps(); wash = ImageTexture.create_from_image(im)
	_rows.resize(ROWS * TEXELS * 16); _bones = ImageTexture.create_from_image(Image.create_from_data(TEXELS, ROWS, false, Image.FORMAT_RGBAF, _rows))
	for k: String in ["thing", "ground", "land", "bits", "cast", "land_cast"]:
		var m := ShaderMaterial.new(); m.shader = preload("res://picture/cast.gdshader") if k.ends_with("cast") else preload("res://picture/toon.gdshader"); m.set_shader_parameter("bones", _bones); m.set_shader_parameter("way", 1 if k.begins_with("land") else 2 if k == "bits" else 0); mats[k] = m
		if not k.ends_with("cast"): m.set_shader_parameter("brush", brush); m.set_shader_parameter("shade", _vs.get_texture())
	mats.puff = ShaderMaterial.new(); mats.puff.shader = preload("res://picture/puff.gdshader"); mats.puff.set_shader_parameter("wash", wash)
	var q := QuadMesh.new(); q.size = Vector2.ONE; var s := MeshInstance3D.new(); s.mesh = q; _sky = ShaderMaterial.new(); _sky.shader = preload("res://picture/sky.gdshader"); _sky.set_shader_parameter("wash", wash); _sky.render_priority = -100; s.material_override = _sky; s.custom_aabb = AABB(Vector3.ONE * -800, Vector3.ONE * 1600); world.add_child(s)
	var gone := PackedFloat32Array(); var one := Mesh_.one(Transform3D(Basis(Vector3(0.0, -99.0, 0.001), Vector3.ZERO, Vector3.ZERO), Vector3.ZERO), Color(1, 1, 1, 0)); for i in PUFFS: gone.append_array(one)
	_born = put(q, gone, "puff").multimesh; _posed = put(q, PackedFloat32Array(), "puff")
	gone.clear(); for i in BITS: gone.append_array(one)
	_bits = put(Mesh_.of("splinter", [["box", Vector3.ZERO, Vector3(8, 12, 5), Vector3(1.0, 0.62, 0.34), "ffffff"]]), gone, "bits").multimesh
	_vl = SubViewport.new(); _vl.disable_3d = true; _vl.size = Vector2i(1024, 96); _vl.render_target_update_mode = SubViewport.UPDATE_ONCE; _vp.add_child(_vl); var lut := ColorRect.new(); lut.size = _vl.size; _bake = ShaderMaterial.new(); _bake.shader = preload("res://picture/bake.gdshader"); lut.material = _bake; _vl.add_child(lut)
	_ink = ShaderMaterial.new(); _ink.shader = preload("res://picture/ink.gdshader"); _ink.set_shader_parameter("src", _v3.get_texture()); _ink.set_shader_parameter("wash", wash); _ink.set_shader_parameter("lut", _vl.get_texture()); _page = ColorRect.new(); _page.material = _ink; _vp.add_child(_page)
	_out = TextureRect.new(); _out.texture = _vp.get_texture(); _out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; _out.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_out)
	hud = Control.new(); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(hud); region("haywire")
	own = not a.has("tier") and not a.has("shot"); tier = maxi(0, ["high", "middle", "low"].find(str(a.get("tier", "middle")).replace("mid", "middle").replace("dledle", "dle"))); get_window().size_changed.connect(_fit); set_tier(tier)
func _env(c: Color) -> Environment: var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = c; return e
func _fit() -> void:
	var w := Vector2(get_window().size); px = maxi(1, floori(minf(w.y / ROW, w.x / COLUMN))); size = Vector2i(maxi(64, ceili(w.x / px)), maxi(32, ceili(w.y / px))) + Vector2i.ONE * RIM * 2; _v3.size = size; _vp.size = size; _page.size = size; _v3.msaa_3d = Viewport.MSAA_DISABLED
	_out.size = Vector2(size * px); hud.size = w; hud.position = Vector2.ZERO
func set_tier(n: int) -> void:                                   # the glass is the same for all: what gets less is the sun's picture (every frame, every second, every third) and, in crew/ foes/ fx/, the lighter models and the number of pieces
	tier = clampi(n, 0, 2); _fit()
	tiered.emit(tier)

# ------------------------------------------------------------------ things in the picture
func material(n: String) -> ShaderMaterial: return mats[n]
class Batch:
	var node: MultiMeshInstance3D
	var buf := PackedFloat32Array()
	var n := 0
	var was := 0
var _now := {}                                                  # mesh -> Batch
func draw(m: Mesh, x: Transform3D, c := Color.WHITE, k := Color(0, 0, 0, 0), casts := true) -> void: _add(m, x, c, k.r, k.g, k.b, 0.0, casts)
func _add(m: Mesh, x: Transform3D, c: Color, k0: float, k1: float, k2: float, k3: float, casts: bool) -> void:
	var q: Batch = _now.get(m); if q == null: q = Batch.new(); q.node = put(m, PackedFloat32Array(), "thing", casts, m.get_meta("solid") if m.has_meta("solid") else null); _now[m] = q
	var b := x.basis; var o := x.origin; q.n += 1; q.buf.append_array(PackedFloat32Array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z, c.r, c.g, c.b, 1.0, k0, k1, k2, k3]))
var _rows := PackedByteArray()
var _bones: ImageTexture
var _fig := PackedFloat32Array()
var _figs := 0
func figure(m: Mesh, f: RefCounted, x: Transform3D, c := Color.WHITE, k := Color(0, 0, 0, 0), casts := true) -> void:
	if _figs >= ROWS: return
	_figs += 1; _fig.append_array(f.row); _add(m, x, c, k.r if k.r != 0.0 else f.own, k.g, k.b, _figs, casts)
var _air := PackedFloat32Array()
var _posed: MultiMeshInstance3D
var _born: MultiMesh
var _bits: MultiMesh
var _ib := 0
var _ip := 0
func airs(buf: PackedFloat32Array) -> void: _air.append_array(buf)      # many at once, kept by whoever made them: twelve new pictures a second are enough
func air(p: Vector3, s: float, kind: int, c: Color, seed_ := 0.0, age := 0.0, turn := 0.0) -> void: _air.append_array(PackedFloat32Array([s, 0, 0, p.x, 0, s, 0, p.y, 0, 0, s, p.z, c.r, c.g, c.b, 1.0, kind, seed_, age, turn]))
func dab(p: Vector3, along: Vector3, w: float, c: Color, seed_ := 0.0, kind := STREAK) -> void: _air.append_array(PackedFloat32Array([along.x, 0, 0, p.x, along.y, w, 0, p.y, along.z, 0, 1, p.z, c.r, c.g, c.b, 1.0, kind, seed_, 0, 0]))
func born(p: Vector3, v: Vector3, kind: int, s: float, life: float, c := Color.WHITE, pull := 0.0, drag := 3.0, wind := 0.6, turn := 0.0, late := 0.0) -> void:
	_born.set_instance_transform(_ip, Transform3D(Basis(Vector3(s, t, life), v, Vector3(pull, drag, wind)), p)); _born.set_instance_color(_ip, Color(c.r, c.g, c.b, 0.0)); _born.set_instance_custom_data(_ip, Color(kind, randf(), turn, late)); _ip = (_ip + 1) % PUFFS
func piece(p: Vector3, v: Vector3, s: float, life: float, c: Color, pull := 17.0, drag := 0.5, floor_ := 0.0, stretch := 1.0) -> void:
	_bits.set_instance_transform(_ib, Transform3D(Basis(Vector3(s, t, life), v, Vector3(pull, drag, floor_)), p)); _bits.set_instance_color(_ib, Color(c.r, c.g, c.b, 1.0)); _bits.set_instance_custom_data(_ib, Color(randf(), 0.0, stretch, 0.0)); _ib = (_ib + 1) % BITS
func bill(p: Vector3, s: float, roll := 0.0, near := 0.0) -> Transform3D: var b := cam.transform.basis; return Transform3D(b * Basis(Vector3.BACK, roll) * Basis.from_scale(Vector3.ONE * s), p + b.z * near)
func wedge(p: Vector3, d: Vector3, l: float, w: float) -> Transform3D: var e := (cam.position - p).normalized(); var x := d.normalized(); var y := e.cross(x).normalized(); return Transform3D(Basis(x * l, y * w, x.cross(y)), p)
func flush() -> void:                                            # the game calls it once a frame, when everything has been drawn
	for q: Batch in _now.values():
		if q.n == 0:
			if q.was: show_(q.node, false); q.was = 0
			continue
		var room := maxi(1, nearest_po2(q.n)); q.buf.resize(room * 20); var l := [q.node]; var tw: Variant = _twin(q.node); if tw != null and tw.multimesh != q.node.multimesh: l.append(tw)
		for n: MultiMeshInstance3D in l:
			var mm := n.multimesh; if mm.instance_count != room: mm.instance_count = room
			mm.buffer = q.buf; mm.visible_instance_count = q.n
		if q.was == 0: show_(q.node, true)
		q.was = q.n; q.n = 0; q.buf.clear()
	if _figs:
		var b := _fig.to_byte_array(); b.resize(_rows.size()); _bones.update(Image.create_from_data(TEXELS, ROWS, false, Image.FORMAT_RGBAF, b)); _fig.clear(); _figs = 0
	var k := _air.size() / 20
	if k:
		var room := maxi(16, nearest_po2(k)); _air.resize(room * 20); var mm := _posed.multimesh; if mm.instance_count != room: mm.instance_count = room
		mm.buffer = _air; mm.visible_instance_count = k; _air.clear()
	_posed.visible = k > 0
func put(mesh: Mesh, buf: PackedFloat32Array, mat := "thing", casts := false, coarse: Mesh = null) -> MultiMeshInstance3D:
	var i := MultiMeshInstance3D.new(); i.multimesh = Mesh_.many(mesh, buf); i.material_override = mats[mat]; i.custom_aabb = AABB(Vector3.ONE * -800, Vector3.ONE * 1600); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; world.add_child(i); i.visible = not buf.is_empty()
	if casts:
		if coarse == null and mesh.has_meta("solid"): coarse = mesh.get_meta("solid")
		var c := MultiMeshInstance3D.new(); c.multimesh = i.multimesh if coarse == null else Mesh_.many(coarse, buf); c.material_override = mats.land_cast if mat == "land" else mats.cast; c.layers = 2; c.custom_aabb = i.custom_aabb; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; world.add_child(c); c.visible = i.visible; i.set_meta("twin", c)
	return i
static func stand(x: float, y: float, z: float, s := 1.0, turn := 0.0, c := Color.WHITE, lap := 56.0, pace := 1.0) -> PackedFloat32Array: return Mesh_.one(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * s), Vector3(x, y, z)), c, Color(fposmod(x * 0.37 + z * 0.61, 1.0), lap, pace, 0.0))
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
# colours as they are painted, nothing is bent behind them. sun: towards the light; air: haze begins, is full, how strong; c0..c3 the sky from the bottom up, d0..d2 the dark that turns in it; disc: the sun on the picture (x, y from below, size, strength)
const GOLD := {"sun": Vector3(-0.46, 0.58, 0.62), "lit": Vector3(1.08, 0.99, 0.80), "shd": Vector3(0.56, 0.48, 0.78), "haze": Vector3(1.0, 0.80, 0.62), "haze2": Vector3(0.58, 0.42, 0.68), "air": Vector4(24, 62, 0.62, 0), "ink": Vector3(0.105, 0.05, 0.165),
	"c0": "#ffe49a", "c1": "#ffc877", "c2": "#fb9d6e", "c3": "#e2738a", "d0": "#2f1c52", "d1": "#4b2c70", "d2": "#87478a", "sunc": "#fff6cc", "disc": Vector4(0.60, 0.075, 0.036, 1.0), "smoke": "#ffe9cc", "gulp": "#4f3080"}
const EVENING := {"sun": Vector3(-0.60, 0.46, 0.60), "lit": Vector3(1.06, 0.84, 0.70), "shd": Vector3(0.44, 0.36, 0.72), "haze": Vector3(1.0, 0.62, 0.50), "haze2": Vector3(0.46, 0.30, 0.62), "air": Vector4(24, 60, 0.66, 0), "ink": Vector3(0.09, 0.04, 0.155),
	"c0": "#ffd08a", "c1": "#fb9168", "c2": "#dd5f7c", "c3": "#7c4a92", "d0": "#281650", "d1": "#43286c", "d2": "#6f3a86", "sunc": "#ffe6a8", "disc": Vector4(0.64, 0.055, 0.042, 1.0), "smoke": "#fbd2b4", "gulp": "#462a7a"}
const NIGHT := {"sun": Vector3(0.30, 0.80, 0.52), "lit": Vector3(0.50, 0.67, 0.99), "shd": Vector3(0.27, 0.32, 0.66), "haze": Vector3(0.27, 0.45, 0.66), "haze2": Vector3(0.19, 0.17, 0.42), "air": Vector4(24, 62, 0.66, 0), "ink": Vector3(0.055, 0.035, 0.13),
	"c0": "#62a6bd", "c1": "#4583ab", "c2": "#3c5f9c", "c3": "#37427f", "d0": "#1d1846", "d1": "#2c2760", "d2": "#45408c", "sunc": "#f2f6df", "disc": Vector4(0.62, 0.05, 0.030, 1.0), "smoke": "#9fb4e0", "gulp": "#37308a"}
const REGIONS := {                                               # the ground's five paints, and what a region does to the light of its day
	"haywire": {"ground0": "#b3bf5c", "ground1": "#cccc6e", "ground2": "#85ab5c", "bed": "#c29180", "gold": "#f2ba47"},
	"cold": {"ground0": "#e9eef8", "ground1": "#f6f8fc", "ground2": "#c3d2ee", "bed": "#a9a3c6", "gold": "#d3def4", "lit": Vector3(0.98, 0.97, 1.0), "shd": Vector3(0.46, 0.52, 0.86)},
	"lastly": {"ground0": "#ecd6a6", "ground1": "#f6e6bc", "ground2": "#d9b98e", "bed": "#c9a58a", "gold": "#8fd0cc", "lit": Vector3(1.0, 0.95, 0.90), "shd": Vector3(0.48, 0.46, 0.74)}}
const HOURS := [[0.0, 2], [4.6, 2], [6.2, 1], [7.2, 0], [15.5, 0], [18.6, 1], [19.6, 1], [20.7, 2], [24.0, 2]]
var _reg := {}
var _said := Vector3.INF
func _paints(a: int, b: int, f: float) -> void:                  # the palette between two hours
	f = snappedf(f, 0.04); if a == b: f = 0.0
	var k := Vector3(a, b, f); if k == _mixed: return
	_mixed = k; var x: Array = Paint.table(_place, a); var y: Array = Paint.table(_place, b); var tone := PackedVector3Array(); var out := PackedVector3Array()
	for i in 64: tone.append(Paint.lab((x[0][i] as Color).lerp(y[0][i], f))); var c := (x[1][i] as Color).lerp(y[1][i], f); out.append(Vector3(c.r, c.g, c.b))
	_bake.set_shader_parameter("tone", tone); _ink.set_shader_parameter("paint", out); _vl.render_target_update_mode = SubViewport.UPDATE_ONCE
var _mixed := Vector3.INF
var _place := "haywire"
func region(n: String) -> void:
	_place = n; _mixed = Vector3.INF; _said = Vector3.INF; _reg = REGIONS.get(n, REGIONS.haywire); for k: String in ["ground0", "ground1", "ground2", "bed", "gold"]: mats.ground.set_shader_parameter(k, col3(_reg[k]))
func land(o: Dictionary) -> void:                                # what moves: every frame
	bend = o.get("bend", 0.0); _dist = o.get("dist", 0.0); G("g_dist", _dist); G("g_speed", o.get("speed", 0.0)); G("g_bend", bend); G("g_cut", o.get("cut", Vector4.ZERO))
func day(h: float, grey := 0.0, deep := 0.0) -> void:
	h = fposmod(h, 24.0); var key := Vector3(snappedf(h, 0.01), grey, snappedf(deep, 0.02)); if key == _said: return
	_said = key; var i := 0
	while i < HOURS.size() - 2 and h >= HOURS[i + 1][0]: i += 1
	var l := [GOLD, EVENING, NIGHT]; var a: Dictionary = l[HOURS[i][1]]; var b: Dictionary = l[HOURS[i + 1][1]]; var f := smoothstep(0.0, 1.0, (h - HOURS[i][0]) / (HOURS[i + 1][0] - HOURS[i][0])); night = (f if b == NIGHT else 0.0) if a != NIGHT else (1.0 - f if b != NIGHT else 1.0)
	_paints(HOURS[i][1], HOURS[i + 1][1], f)
	sun = (a.sun as Vector3).lerp(b.sun, f).normalized(); var lit: Vector3 = (a.lit as Vector3).lerp(b.lit, f); var shd: Vector3 = (a.shd as Vector3).lerp(b.shd, f)
	if _reg.has("lit"): var k := (1.0 - night) * (1.0 - smoothstep(16.0, 18.6, h)); lit = lit.lerp(_reg.lit, k); shd = shd.lerp(_reg.shd, k)
	lit = lit.lerp(Vector3(0.78, 0.80, 0.88), grey * (1.0 - night)).lerp(Vector3(0.40, 0.40, 0.62), deep); shd = shd.lerp(Vector3(0.22, 0.19, 0.42), deep)
	G("g_lit", lit); G("g_shd", shd); for k: String in ["haze", "haze2", "ink"]: G("g_" + k, (a[k] as Vector3).lerp(b[k], f))
	_ink.set_shader_parameter("ink", (a.ink as Vector3).lerp(b.ink, f)); G("g_air", (a.air as Vector4).lerp(b.air, f)); for k: String in ["c0", "c1", "c2", "c3", "d0", "d1", "d2", "sunc"]: _sky.set_shader_parameter(k, col3(a[k]).lerp(col3(b[k]), f).lerp(Vector3(0.10, 0.06, 0.20), deep))
	_sky.set_shader_parameter("sun", (a.disc as Vector4).lerp(b.disc, f)); _sky.set_shader_parameter("mouth", Vector2.ZERO); smoke = Color(a.smoke).lerp(Color(b.smoke), f).lerp(Color("#8f86b0"), deep * 0.6); gulp = Color(a.gulp).lerp(Color(b.gulp), f)
func fires(l: Array) -> void:
	for i in 4:
		if i < l.size(): var q: Array = l[i]; var c: Color = q[2] if q.size() > 2 else Color(1.0, 0.74, 0.36); G("g_lamp%d" % i, Vector4(q[0].x, q[0].y, q[0].z, float(q[1]) * (0.95 + 0.05 * sin(floorf(t * 12.0) * 2.4 + i)))); G("g_lampc%d" % i, Vector3(c.r, c.g, c.b))
		elif i < _lit: G("g_lamp%d" % i, Vector4(0, -50, 0, 0))
	_lit = mini(l.size(), 4)
var _lit := 4

# ------------------------------------------------------------------ the eye
func see(at: Vector3, yaw: float, pitch: float, far: float, fov := 38.0) -> void:
	focus = at; cam.fov = fov; cam.rotation = Vector3(-pitch, yaw, 0); var b := Basis.from_euler(cam.rotation); var m := 2.0 * far * tan(deg_to_rad(fov * 0.5)) / size.y; var u := Vector2(at.dot(b.x), at.dot(b.y)) / m; var v := u.round()      # the eye moves in whole pixels, the enlarged picture takes up the rest
	cam.position = at + (b.x * (v.x - u.x) + b.y * (v.y - u.y)) * m + b.z * far; G("g_eye", Vector4(cam.position.x, cam.position.y, cam.position.z, m / far)); G("g_ahead", -b.z); _m = m; left = (Vector2(v.x - u.x, u.y - v.y) * px).round(); _ink.set_shader_parameter("eye", Vector2i(int(v.x) & 1, -int(v.y) & 1)); _eye = v; _out.position = left - Vector2.ONE * RIM * px
	var every: int = [1, 2, 3][tier]; _tick += 1
	if _tick % every == 0 or _tick < 9:                         # the sun's picture: on a weak phone every third frame; its box moves only with it
		var half := clampf(far * 0.92, 13.0, 20.0); var s := half / 512.0 * 8.0; G("g_box", Vector4(snappedf(at.x, s), snappedf(at.y, s), snappedf(at.z - 1.0, s), half)); G("g_sun", sun); _vs.render_target_update_mode = SubViewport.UPDATE_ONCE
## a small shift (a wobble, a hop) in whole pixels: nothing on the train may move by less, its edges would flicker
func step(v: Vector3) -> Vector3: var k := Vector3(_m, _m / cos(cam.rotation.x), _m / maxf(0.1, -sin(cam.rotation.x))); return (v / k).round() * k
var _m := 0.045
func ground_ray(p: Vector2) -> Array: var q := (p - _out.position) / px; return [cam.project_ray_origin(q), cam.project_ray_normal(q)]
func at_height(p: Vector2, y: float) -> Vector3: var r := ground_ray(p); var d: Vector3 = r[1]; var q: Vector3 = r[0] + d * ((y - r[0].y) / minf(d.y, -0.01)); q.z -= bend * q.x * q.x; return q
func on_glass(p: Vector3) -> Vector2: p.z += bend * p.x * p.x; var a := maxf(-7.5 - p.z, 0.0); p.y -= a * a * 0.05; return cam.unproject_position(p) * px + _out.position
## the small glass itself, frame by frame, for picture/tools/steady.py:  do="x pic.film('/tmp/x/', 40)" with STEP=60
func film(to: String, n: int) -> void: _film = [to, n, 0]; DirAccess.make_dir_recursive_absolute(to)
var _film := []
var _eye := Vector2.ZERO
func _filming() -> void:
	if _film[2] > 0: _vp.get_texture().get_image().save_png("%s%03d_%d_%d.png" % [_film[0], _film[2], _eye.x, _eye.y])
	_film[2] += 1; if _film[2] > _film[1]: _film = []
func picture() -> Image: return get_window().get_texture().get_image()
func stats() -> Dictionary:
	var q := func(v: SubViewport, k: int) -> int: return RenderingServer.viewport_get_render_info(v.get_viewport_rid(), 0, k)
	return {"triangles": q.call(_v3, 1), "draws": q.call(_v3, 2), "sun_triangles": q.call(_vs, 1), "sun_draws": q.call(_vs, 2), "ms": snappedf(_dt * 1000.0, 0.1), "tier": tier, "size": [size.x, size.y]}
func tick(dt: float) -> void:
	G("g_time", t); G("g_hand", floorf(t * 6.0)); _dt = lerpf(_dt, dt, 0.05); _ink.set_shader_parameter("hurt", hurt); _ink.set_shader_parameter("fade", fade)
	if own: _weigh(dt)
	if _film: _filming()
func run(dt: float) -> void: t += dt                            # the clock of smoke and pieces: the game moves it, so that a short stop holds them too
func _weigh(dt: float) -> void:                                  # slower than 30 ms for 1.5 s: coarser; a long easy time: finer, and each try that fails makes the next wait longer
	if dt > 0.25: return
	_slow = _slow + dt if _dt > 0.030 else 0.0; _easy = _easy + dt if _dt < 0.0175 else 0.0
	if _slow > 1.5 and tier < 2: _slow = 0.0; _wait *= 2.0; set_tier(tier + 1)
	elif _easy > _wait and tier > 0: _easy = 0.0; set_tier(tier - 1)
## Every shader drawn once, under the title's cover: main.gd calls warm_begin() and asks warm() each frame until it is true
func warm_begin() -> void:
	for k: String in ["thing", "land", "ground", "bits"]: var i := put(Mesh_.of("warm", [["ball", Vector3.ZERO, Vector3.ZERO, 0.001, "808080"]]), Mesh_.one(Transform3D(Basis(), Vector3.ZERO), Color.WHITE, Color(0, 56, 1, 0) if k == "land" else Color(0, 0, 0, 0)), k, k in ["thing", "land"]); i.add_to_group("warm")
	air(cam.position - cam.basis.z * 5.0, 0.01, SMOKE, Color.WHITE); _warm = 3
var _warm := 0
func warm() -> bool:
	for i: Node in get_tree().get_nodes_in_group("warm"): if i is Node3D: i.position = cam.position - cam.basis.z * 3.0
	var g: Variant = JavaScriptBridge.get_interface("window").__glsl if OS.has_feature("web") else null
	if g != null and not bool(g.ready("@1")): return false
	_warm -= 1; if _warm > 0: return false
	for i: Node in get_tree().get_nodes_in_group("warm"): i.queue_free()
	return true
