extends Node
## The lamps of a place in the dark look. The engine's lights are not used; dark/surface.gdshaderinc reads what is written here.
##   Light.begin()                       once per program, BEFORE the first material that uses surface.gdshaderinc: adds the shader globals, loads the textures
##   var l := Light.new(); add_child(l)  then l.lamp(place, colour, strength, reach, shadow) -> number, l.move(id, place), l.remove(id), l.tick(dt, eye)
##   l.test()                            three lamps and a moon for looking at a figure
##   l.solid(boxes, only for the moon)                    what stands still and throws shadows: [Transform3D of a unit cube, ...]
##   l.bodies = [[from, to, radius], ...] what moves and throws shadows (capsules, in the world), set it every frame; or l.gather = true: everything in the group "dark_bodies" that has capsules()
## In the game every room has its own: Light.new(true) sleeps (the next room is made while one still stands in the old one) until activate(). There it also has the calls of art/light.gd:
##   add(place, strength, seconds, colour, reach) -> number   a flash or a glowing shot (seconds 0 stays); move, remove      shine(door, on) the lamps of a passage (lamps[id].door = its number)
## The 12 that matter most are taken by nearness and strength (_choose). Whoever comes or goes does so in a third of a second, its shadow too, so nothing jumps.
const MAX := 12
const FAINT := 11.0                                             # a lamp worth less than this (see _worth: a candle 8 m off, or 3 m behind the back) is left out even when there is room: every lamp costs every pixel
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
var own := Color(0.62, 0.80, 1.0) * 1.9                            # what the hero carries himself: a weak wide light round his eye, so that floor and shape are readable up to own_reach; see surface.gdshaderinc
var own_reach := 0.0                                            # 0: none (stages, the proof)
var wet := Vector4(-9, 0, 0, 0)                                 # the water on the floor, see floor.gdshaderinc; -9: as in the nave of the proof
var cast := CAST                                                  # so many of them now (tiers)
var gather := false
var hidden := {}                                                # doors whose passage is dark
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
	var n := picture("res://dark/tex/noise.png.bin"); n.convert(Image.FORMAT_RGBA8); n.generate_mipmaps(); rs.global_shader_parameter_add("d_noise", rs.GLOBAL_VAR_TYPE_SAMPLER2D, ImageTexture.create_from_image(n))
	rs.global_shader_parameter_add("d_time", rs.GLOBAL_VAR_TYPE_FLOAT, 0.0)

static func picture(path: String) -> Image:
	var i := Image.new(); var b := FileAccess.get_file_as_bytes(path); var e := i.load_webp_from_buffer(b) if b.size() > 4 and b[0] == 0x52 else i.load_png_from_buffer(b); if e != OK: push_error("no picture " + path)
	if path == HALF and i.get_width() > 512: i.resize(i.get_width() / 2, i.get_height() / 2, Image.INTERPOLATE_BILINEAR)
	return i
const HALF := "res://dark/people/skin.bin"                    # 24 MB less on the graphics chip, and nobody sees it (compared at the closest a talk comes)

static func _array(name: String) -> Texture2DArray:             # one tall strip of square pictures
	var strip := picture("res://dark/tex/%s.bin" % name); strip.convert(Image.FORMAT_RGBA8); var s := strip.get_width(); var all: Array[Image] = []
	for i in strip.get_height() / s:
		var p := strip.get_region(Rect2i(0, i * s, s, s)); p.generate_mipmaps(); all.append(p)
	var t := Texture2DArray.new(); t.create_from_images(all)
	return t

var _asleep := false
func _init(asleep := false) -> void:
	_asleep = asleep; begin(); _img = Image.create_empty(16, 4, false, Image.FORMAT_RGBAF); _tex = ImageTexture.create_from_image(_img)
	if not asleep: RenderingServer.global_shader_parameter_set("d_lamps", _tex)
	_view = SubViewport.new(); _view.size = Vector2i(1024, 1024); _view.own_world_3d = true; _view.positional_shadow_atlas_size = 0; _view.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(_view)
	var c := Camera3D.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.WHITE; c.environment = e; _view.add_child(c)
	_mat = ShaderMaterial.new(); _mat.shader = load("res://dark/look.gd").reads("shadow"); _mat.set_shader_parameter("squares", CAST * 6)
	_still = _many(); _moving = _many()

func _ready() -> void: if not _asleep: RenderingServer.global_shader_parameter_set("d_shadow", _view.get_texture())
func activate() -> void:
	_asleep = false; _frame = 0; RenderingServer.global_shader_parameter_set("d_lamps", _tex); RenderingServer.global_shader_parameter_set("d_shadow", _view.get_texture())
	if _glass: RenderingServer.global_shader_parameter_set("d_window", _glass)
func tier(t: int) -> void:                                       # 0 high 1 middle 2 low
	cast = [4, 2, 1][t]; every = [3, 3, 4][t]; _mat.set_shader_parameter("squares", cast * 6); _frame = 0; _slots.fill(0); _shade.fill(0.0)
	if _still.multimesh: _still.multimesh.visible_instance_count = cast * 6 + 1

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
	var m := _moving.multimesh; var k := cast * 6 + 1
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
var _glass: Texture2D
static var _glasses := {}
static func pane(name: String) -> ImageTexture:                   # dark/tex/glass_<name>, kept once read
	if not _glasses.has(name): var i := picture("res://dark/tex/glass_%s.png.bin" % name); i.generate_mipmaps(); _glasses[name] = ImageTexture.create_from_image(i)
	return _glasses[name]
func glass(where: Rect2, z: float, what: Variant) -> void:          # the name of a pane, or a picture of one
	window = where; window_z = z
	if what is String: _glass = pane(what)
	else: what.generate_mipmaps(); _glass = ImageTexture.create_from_image(what)
	if not _asleep: RenderingServer.global_shader_parameter_set("d_window", _glass)    # img: half of what the glass does to the light (grey .5 = nothing), top row first
func power(id: int, s: float) -> void:
	if lamps.has(id): lamps[id].s = s
func remove(id: int) -> void: lamps.erase(id)
func add(p: Vector3, strength: float, secs := 0.0, c := Color(1.0, 0.60, 0.28), reach := 0.0) -> int:
	var id := lamp(p, c, strength * 1.5, reach if reach > 0.0 else 4.5 + strength * 0.6, false, 0.4, secs <= 0.0); lamps[id].left = secs; lamps[id].all = secs; lamps[id].flash = true; return id
func shine(door: int, on: bool) -> void:
	if on: hidden.erase(door)
	else: hidden[door] = true

func test() -> void:
	lamp(Vector3(-2.2, 2.2, 1.6), Color(1.0, 0.5, 0.18), 14.0, 9.0); lamp(Vector3(2.8, 1.2, 0.6), Color(1.0, 0.42, 0.14), 5.0, 7.0); lamp(Vector3(1.5, 3.2, -2.5), Color(0.4, 0.6, 1.0), 9.0, 9.0)
	moon_at = Vector3.ZERO; tick(0.0, Vector3.ZERO)

# ------------------------------------------------------------------ who shines
var _fresh := 0
var _on_: Array = []                                            # numbers of the lamps that shine, 12 at most
var _u := {}                                                    # number -> how far it has come up, 0..1
var _slots := [0, 0, 0, 0]                                      # shadow squares: number of the lamp, 0 free
var _shade := [0.0, 0.0, 0.0, 0.0]                              # how dark its shadows are yet
func _worth(l: Dictionary, id: int, eye: Vector3, way: Vector3) -> float:      # smaller is more important; one behind the back counts less
	var d: Vector3 = l.p - eye; if not gather: return d.length_squared() - l.s
	var r := d.length(); var w := r / (sqrt(float(l.s)) * float(l.r)) * 10.0         # what it gives to the picture: strong and wide counts, far does not
	if way != Vector3.ZERO and d.dot(way) < -float(l.r) * 0.25: w *= 2.4      # a torch one looks at goes before a great fire behind the back, else its flame stands on a black wall
	if l.has("flash"): w *= 0.35
	if l.has("way"): w *= 0.22                                     # what shows the way out is never left out
	return w * (0.85 if _u.has(id) else 1.0)
func _choose(dt: float, eye: Vector3) -> void:
	var way := Vector3.ZERO; var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if gather and cam: way = -cam.global_basis.z
	var list := []
	for id: int in lamps:
		if lamps[id].s <= 0.0 or hidden.has(lamps[id].get("door", -1)): continue
		var w := _worth(lamps[id], id, eye, way); if gather and w > FAINT and not lamps[id].has("flash"): continue
		list.append([w, id])
	list.sort_custom(func(a, b): return a[0] < b[0]); var want := {}; var step := dt * 3.5; var first := _frame <= 1 or not gather
	for i in mini(MAX, list.size()): want[list[i][1]] = list[i][0]
	for id: int in _on_.duplicate():
		if not lamps.has(id) or not want.has(id) and _u[id] <= step: _on_.erase(id); _u.erase(id)
		else: _u[id] = clampf(_u[id] + (step if want.has(id) else -step), 0.0, 1.0)
	for id: int in want:
		if _u.has(id): continue
		if _on_.size() >= MAX and (first or lamps[id].has("flash")): for x: int in _on_.duplicate(): if not want.has(x): _on_.erase(x); _u.erase(x); break
		if _on_.size() < MAX: _on_.append(id); _u[id] = 1.0 if first or lamps[id].has("flash") else 0.0
	# shadows: the most important ones that ask for them; who has a square keeps it until its shadow has faded
	var ask := []; for x: Array in list: if lamps[x[1]].sh and _u.has(x[1]) and ask.size() < cast: ask.append(x[1])
	for i in CAST:
		var id: int = _slots[i]
		if id and ask.has(id) and i < cast: _shade[i] = minf(1.0, _shade[i] + step * 0.8); ask.erase(id)
		elif id: _shade[i] -= step * 0.8; if _shade[i] <= 0.0 or not _u.has(id) or i >= cast or first: _slots[i] = 0; _shade[i] = 0.0
	for id: int in ask:
		var i := _slots.find(0); if i < 0 or i >= cast: break
		_slots[i] = id; _shade[i] = 1.0 if first else 0.0; _fresh = 3                    # its square is drawn now

func _gather(eye: Vector3) -> void:                             # shadows of whoever is near; the nearest first, 70 pieces at most
	var near := []
	for n: Node in get_tree().get_nodes_in_group("dark_bodies"):
		if n is Node3D and n.is_visible_in_tree() and n.has_method("capsules"): var d: float = n.global_position.distance_to(eye); if d < 16.0: near.append([d, n])
	near.sort_custom(func(a, b): return a[0] < b[0]); bodies = []
	for x: Array in near:
		var c: Array = x[1].capsules()
		if x[0] > 8.0 and c.size() > 6: c = c.slice(0, 6)
		if bodies.size() + c.size() > 70: break
		bodies.append_array(c)
	bodies.append_array(also)
var also: Array = []                                            # e.g. the one who looks

## What the figures carry: whoever in "dark_bodies" says glows() = [[place, colour, strength, reach], ..] or lamp_at() lamp_color lamp_power lamp_reach. They take part in _choose like all others.
var _held := {}                                                 # figure and number of its lamp -> lamp
func _carried() -> void:
	var here := {}
	for n: Node in get_tree().get_nodes_in_group("dark_bodies"):
		var l: Array = []
		if n.has_method("glows"): l = n.glows()
		elif "lamp_power" in n and float(n.lamp_power) > 0.05: l = [[n.lamp_at(), n.lamp_color, n.lamp_power, n.lamp_reach]]
		if l.is_empty() or not (n as Node3D).is_visible_in_tree(): continue
		for i in l.size():
			var key := [n.get_instance_id(), i]; here[key] = true
			if not _held.has(key) or not lamps.has(_held[key]): _held[key] = lamp(l[i][0], l[i][1], l[i][2], l[i][3], false, 0.5)
			var o: Dictionary = lamps[_held[key]]; o.p = l[i][0]; o.c = l[i][1]; o.s = l[i][2]; o.r = l[i][3]
	for key: Array in _held.keys(): if not here.has(key): lamps.erase(_held[key]); _held.erase(key)

func tick(dt: float, eye: Vector3) -> void:
	if gather and is_inside_tree(): _carried()
	time = fmod(time + dt, 3600.0); RenderingServer.global_shader_parameter_set("d_time", time); _frame += 1
	for id: int in lamps.keys():
		var l: Dictionary = lamps[id]
		if l.get("all", 0.0) > 0.0: l.left -= dt; if l.left <= 0.0: lamps.erase(id)
	_choose(dt, eye)
	var beat := floorf(time * 12.0) / 12.0                          # fire moves in steps, like the drawn flames
	for i in CAST: if _slots[i] == 0: _img.set_pixel(i, 3, Color(0, 0, 0, 0))
	for i in MAX:
		if i >= _on_.size(): _img.set_pixel(i, 0, Color(0, 0, 0, 0)); continue
		var id: int = _on_[i]; var l: Dictionary = lamps[id]; var p: Vector3 = l.p; var c: Color = l.c; var s: float = l.s * _u[id]; var k: float = l.k; var sh := -1.0 if l.h else -2.0
		if l.get("all", 0.0) > 0.0: s *= l.left / l.all
		s *= 1.0 + l.f * (0.09 * sin(beat * 11.0 + k * 9.0) + 0.08 * sin(beat * 23.7 + k * 5.0))
		p += Vector3(sin(beat * 7.3 + k), sin(beat * 9.1 + k * 3.0) * 0.6, sin(beat * 8.3 + k * 2.0)) * 0.035 * l.f
		var slot := _slots.find(id); if slot >= 0: sh = slot + 0.9 * _shade[slot]; _img.set_pixel(slot, 3, Color(p.x, p.y, p.z, l.r))      # the number of the square, and behind the point how dark
		_img.set_pixel(i, 0, Color(p.x, p.y, p.z, l.r)); _img.set_pixel(i, 1, Color(c.r * s, c.g * s, c.b * s, sh))
	_img.set_pixel(0, 2, Color(moon_dir.x, moon_dir.y, moon_dir.z)); _img.set_pixel(1, 2, moon); _img.set_pixel(2, 2, ambient); _img.set_pixel(5, 2, Color(window.position.x, window.position.y, 1.0 / maxf(window.size.x, 0.01), 1.0 / maxf(window.size.y, 0.01))); _img.set_pixel(6, 2, Color(window_z, 1.0 if window.size.x > 0.0 else 0.0, 0)); _img.set_pixel(4, 2, Color(moon_at.x, moon_at.y, moon_at.z, moon_wide))
	var side := Vector3.ZERO; var cam := get_viewport().get_camera_3d() if is_inside_tree() else null; if cam: side = cam.global_basis.x * -0.45
	_img.set_pixel(4, 3, Color(eye.x + side.x, eye.y + 0.40, eye.z + side.z)); _img.set_pixel(5, 3, Color(own.r, own.g, own.b, own_reach))      # from over his left shoulder: things keep their shape
	_img.set_pixel(7, 2, Color(wet.x, wet.y, wet.z, wet.w)); _tex.update(_img)
	_fresh -= 1
	if _frame % every == 0 or _frame < 4 or _fresh > 0:
		if gather: _gather(eye)
		_bodies(); _view.render_target_update_mode = SubViewport.UPDATE_ONCE
	if gather: _grey()

var _gi: Image; var _gt: ImageTexture
func _grey() -> void:                                           # the same lamps for what still has its old picture (art/shade.gdshaderinc)
	if _gi == null: _gi = Image.create_empty(MAX, 2, false, Image.FORMAT_RGBAF); _gt = ImageTexture.create_from_image(_gi); _gi.fill(Color(-1, -1, 0, 0))
	for i in MAX: var p := _img.get_pixel(i, 0); var c := _img.get_pixel(i, 1); _gi.set_pixel(i, 0, Color(p.r, p.g, p.b, c.g * 0.30 if p.a > 0.0 else 0.0))
	_gt.update(_gi); RenderingServer.global_shader_parameter_set("g_lights", _gt)
