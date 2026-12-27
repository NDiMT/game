extends Node
## The lamps of a place in the dark look. The engine's lights are not used; dark/surface.gdshaderinc reads what is written here.
##   Light.begin()                       once per program, BEFORE the first material that uses surface.gdshaderinc: adds the shader globals, loads the textures
##   var l := Light.new(); add_child(l)  then l.lamp(place, colour, strength, reach, shadow) -> number, l.move(id, place), l.remove(id), l.tick(dt, eye)
##   l.test()                            three lamps and a moon for looking at a figure
##   l.solid(boxes, only for the moon)                    what stands still and throws shadows: [Transform3D of a unit cube, ...]
##   l.bodies = [[from, to, radius], ...] what moves and throws shadows (capsules, in the world), set it every frame
const MAX := 12
const CAST := 4                                                 # lamps with shadows at the same time: the nearest ones that ask for it
static var _on := false
var lamps := {}
var moon_dir := Vector3(0.025, -0.52, 0.86).normalized()         # the way the light travels
var moon := Color(0.40, 0.62, 1.0) * 2.4
var ambient := Color(0.011, 0.019, 0.034)
var moon_at := Vector3(0, 5.5, -5)                                # the middle of what the moon's shadow picture covers, and half its width
var moon_wide := 13.0
var window := Rect2()                                             # the window with coloured glass the moon shines through (x, y in the world), and its z; see glass()
var window_z := 0.0
var bodies: Array = []
var every := 3                                                  # shadows are drawn anew every n frames
var time := 0.0
var _img: Image
var _tex: ImageTexture
var _next := 1

static func begin() -> void:
	if _on: return
	_on = true
	var img := Image.create_empty(16, 4, false, Image.FORMAT_RGBAF); var white := Image.create_empty(4, 4, false, Image.FORMAT_RGBA8); white.fill(Color.WHITE)
	var rs := RenderingServer
	rs.global_shader_parameter_add("d_lamps", rs.GLOBAL_VAR_TYPE_SAMPLER2D, ImageTexture.create_from_image(img))
	rs.global_shader_parameter_add("d_shadow", rs.GLOBAL_VAR_TYPE_SAMPLER2D, ImageTexture.create_from_image(white))
	rs.global_shader_parameter_add("d_window", rs.GLOBAL_VAR_TYPE_SAMPLER2D, ImageTexture.create_from_image(white))
	rs.global_shader_parameter_add("d_skin", rs.GLOBAL_VAR_TYPE_SAMPLER2DARRAY, _array("skin"))
	rs.global_shader_parameter_add("d_bump", rs.GLOBAL_VAR_TYPE_SAMPLER2DARRAY, _array("bump"))
	rs.global_shader_parameter_add("d_time", rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)

static func picture(path: String) -> Image:
	var i := Image.new(); var e := i.load_png_from_buffer(FileAccess.get_file_as_bytes(path)); if e != OK: push_error("no picture " + path)
	return i

static func _array(name: String) -> Texture2DArray:             # one tall strip of square pictures
	var strip := picture("res://dark/tex/%s.png.bin" % name); strip.convert(Image.FORMAT_RGBA8); var s := strip.get_width(); var all: Array[Image] = []
	for i in strip.get_height() / s:
		var p := strip.get_region(Rect2i(0, i * s, s, s)); p.generate_mipmaps(); all.append(p)
	var t := Texture2DArray.new(); t.create_from_images(all)
	return t

func _init() -> void:
	begin(); _img = Image.create_empty(16, 4, false, Image.FORMAT_RGBAF); _tex = ImageTexture.create_from_image(_img)
	RenderingServer.global_shader_parameter_set("d_lamps", _tex)
	_view = SubViewport.new(); _view.size = Vector2i(1024, 1024); _view.own_world_3d = true; _view.positional_shadow_atlas_size = 0; _view.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(_view)
	var c := Camera3D.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.WHITE; c.environment = e; _view.add_child(c)
	_mat = ShaderMaterial.new(); _mat.shader = load("res://dark/shadow.gdshader"); _mat.set_shader_parameter("squares", CAST * 6)
	_still = _many(); _moving = _many()

func _ready() -> void: RenderingServer.global_shader_parameter_set("d_shadow", _view.get_texture())

var _view: SubViewport
var _mat: ShaderMaterial
var _still: MultiMeshInstance3D
var _moving: MultiMeshInstance3D
var _frame := 0

func _many() -> MultiMeshInstance3D:
	var m := MultiMeshInstance3D.new(); m.material_override = _mat; m.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); _view.add_child(m); return m

func solid(boxes: Array, for_moon: Array = []) -> void:         # one mesh of all boxes, copied once a square; the second list goes to the moon's picture only
	_copy(_still, _boxes(boxes), CAST * 6 + 1)
	if _fine == null: _fine = _many(); _fine.material_override = _mat.duplicate(); _fine.material_override.set_shader_parameter("squares", 0)
	_copy(_fine, _boxes(for_moon), 1)
var _fine: MultiMeshInstance3D
func _copy(m: MultiMeshInstance3D, mesh: ArrayMesh, n: int) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = n; m.multimesh = mm
	for i in n: mm.set_instance_transform(i, Transform3D.IDENTITY)
func _boxes(boxes: Array) -> ArrayMesh:
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var m := ArrayMesh.new()
	for t: Transform3D in boxes:
		var n := v.size()
		for i in 8: v.append(t * Vector3((i & 1) - 0.5, ((i >> 1) & 1) - 0.5, (i >> 2) - 0.5))
		for q: int in [0, 1, 3, 0, 3, 2, 4, 6, 7, 4, 7, 5, 0, 4, 5, 0, 5, 1, 2, 3, 7, 2, 7, 6, 0, 2, 6, 0, 6, 4, 1, 5, 7, 1, 7, 3]: ix.append(n + q)
	if v.is_empty(): return m
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_INDEX] = ix; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

func _bodies() -> void:
	if _moving.multimesh == null:
		var c := CylinderMesh.new(); c.top_radius = 0.92; c.bottom_radius = 0.92; c.height = 1.0; c.radial_segments = 5; c.rings = 0; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = c; _moving.multimesh = mm
	var m := _moving.multimesh; var k := CAST * 6 + 1
	if m.instance_count != bodies.size() * k: m.instance_count = bodies.size() * k
	var b := PackedFloat32Array(); b.resize(bodies.size() * k * 12); var o := 0
	for q: Array in bodies:
		var u: Vector3 = q[1] - q[0]; var l := maxf(u.length(), 0.001); var r: float = q[2]; u /= l
		var x := u.cross(Vector3(0.31, 0.2, 0.93)).normalized(); var z := x.cross(u); l += r * 1.2; var c: Vector3 = (q[0] + q[1]) * 0.5
		var row := [x.x * r, u.x * l, z.x * r, c.x, x.y * r, u.y * l, z.y * r, c.y, x.z * r, u.z * l, z.z * r, c.z]
		for i in k:
			for j in 12: b[o] = row[j]; o += 1
	if b.size() > 0: m.buffer = b

func lamp(p: Vector3, c: Color, strength := 6.0, reach := 9.0, shadow := false, flicker := 1.0, haze := true) -> int:      # haze: does the air around it glow
	lamps[_next] = {"p": p, "c": c, "s": strength, "r": reach, "sh": shadow, "f": flicker, "k": _next * 1.7, "h": haze}; _next += 1
	return _next - 1
func move(id: int, p: Vector3) -> void:
	if lamps.has(id): lamps[id].p = p
func glass(where: Rect2, z: float, img: Image) -> void: window = where; window_z = z; RenderingServer.global_shader_parameter_set("d_window", ImageTexture.create_from_image(img))    # img: half of what the glass does to the light (grey .5 = nothing), top row first
func power(id: int, s: float) -> void:
	if lamps.has(id): lamps[id].s = s
func remove(id: int) -> void: lamps.erase(id)

func test() -> void:
	lamp(Vector3(-2.2, 2.2, 1.6), Color(1.0, 0.5, 0.18), 14.0, 9.0); lamp(Vector3(2.8, 1.2, 0.6), Color(1.0, 0.42, 0.14), 5.0, 7.0); lamp(Vector3(1.5, 3.2, -2.5), Color(0.4, 0.6, 1.0), 9.0, 9.0)
	moon_at = Vector3.ZERO; tick(0.0, Vector3.ZERO)

func tick(dt: float, eye: Vector3) -> void:
	time += dt; RenderingServer.global_shader_parameter_set("d_time", time); _frame += 1
	var beat := floorf(time * 12.0) / 12.0                          # fire moves in steps, like the drawn flames
	var ids := lamps.keys(); ids.sort_custom(func(a, b): return eye.distance_squared_to(lamps[a].p) - lamps[a].s < eye.distance_squared_to(lamps[b].p) - lamps[b].s)
	var slot := 0
	for i in MAX:
		if i >= ids.size(): _img.set_pixel(i, 0, Color(0, 0, 0, 0)); continue
		var l: Dictionary = lamps[ids[i]]; var p: Vector3 = l.p; var c: Color = l.c; var s: float = l.s; var k: float = l.k; var sh := -1.0 if l.h else -2.0
		s *= 1.0 + l.f * (0.09 * sin(beat * 11.0 + k * 9.0) + 0.08 * sin(beat * 23.7 + k * 5.0))
		p += Vector3(sin(beat * 7.3 + k), sin(beat * 9.1 + k * 3.0) * 0.6, sin(beat * 8.3 + k * 2.0)) * 0.035 * l.f
		if l.sh and slot < CAST: sh = slot; _img.set_pixel(slot, 3, Color(p.x, p.y, p.z, l.r)); slot += 1
		_img.set_pixel(i, 0, Color(p.x, p.y, p.z, l.r)); _img.set_pixel(i, 1, Color(c.r * s, c.g * s, c.b * s, sh))
	for i in range(slot, CAST): _img.set_pixel(i, 3, Color(0, 0, 0, 0))
	_img.set_pixel(0, 2, Color(moon_dir.x, moon_dir.y, moon_dir.z)); _img.set_pixel(1, 2, moon); _img.set_pixel(2, 2, ambient); _img.set_pixel(5, 2, Color(window.position.x, window.position.y, 1.0 / maxf(window.size.x, 0.01), 1.0 / maxf(window.size.y, 0.01))); _img.set_pixel(6, 2, Color(window_z, 1.0 if window.size.x > 0.0 else 0.0, 0)); _img.set_pixel(4, 2, Color(moon_at.x, moon_at.y, moon_at.z, moon_wide))
	_tex.update(_img)
	if _frame % every == 0 or _frame < 4: _bodies(); _view.render_target_update_mode = SubViewport.UPDATE_ONCE
