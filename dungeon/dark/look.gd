extends CanvasLayer
## The picture of the dark look: the world in colour at about 600 art pixels, then glow, tone and one ramp of colours, blown up by a whole number.
## Same calls as core/look.gd: world, cam, hud, art, px, pain, fade, flash, gain, fov, resized, heard, to_art, picture(), theme(floor), pal.
##   settle(args)    tier= and info= from main.gd      tier   0 high, 1 middle, 2 low; tiered(tier) tells who draws      ramp(place) the colours, look.air the air of a place
## The tier follows the frame time: it falls after about a second that is too slow and climbs only after a long easy time, each climb that fails makes the next wait longer (_weigh).
static var WIDE := [600.0, 600.0, 480.0]                             # art pixels across, about, by tier
const STEPS := [22, 13, 8]                                      # of the shafts, by tier
const MIRROR := [22, 12, 0]                                     # of the mirror of the floor
const TIERS := ["high", "middle", "low"]
const PAL := ["#0a090d", "#3a3840", "#a39786", "#eee0c4"]        # for who draws the screens as in the old look
static var now: Node                                            # the one that is on
signal tiered(t: int)
signal resized
signal heard(e: InputEvent)
var world: Node3D
var cam: Camera3D
var hud: Control
var art := Vector2i(632, 292)
var px := 2
var fov := 56.0
var pain := 0.0
var fade := 0.0
var flash := 0.0
var gain := 1.0
var pal: Array[Color] = []
var tier := 0
var own := false                                                # it finds its tier by itself
var info := false
var cold := false                                               # warm=0: nothing is drawn beforehand (dark/warm.gd), to measure what that is worth
var air: ShaderMaterial                                         # the pass over the finished picture; its settings belong to the place
var out: ShaderMaterial
var _v3: SubViewport
var _v2: SubViewport
var _g: Array[SubViewport] = []
var _rect: ColorRect
var _out: TextureRect

static func shader(path: String) -> ShaderMaterial:
	if not _shaders.has(path): _shaders[path] = load("res://dark/%s.gdshader" % path)
	var m := ShaderMaterial.new(); m.shader = _shaders[path]; return m
static var held: Array[GDScript] = []                            # likewise scripts: one that nobody uses is thrown away and costs up to 10 ms again (dark/warm.gd)
static var _shaders := {}                                        # held on to: reading one takes 5 ms

func _init() -> void:
	preload("res://dark/light.gd").begin(); now = self; for c in PAL: pal.append(Color(c))
	layer = 0
	_v3 = SubViewport.new(); _v3.own_world_3d = true; _v3.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _v3.positional_shadow_atlas_size = 0; _v3.handle_input_locally = false; _v3.gui_disable_input = true
	_v3.mesh_lod_threshold = 4.6                                   # the art is small: from about 8 m a figure needs only its coarse mesh
	world = Node3D.new(); world.name = "World"; _v3.add_child(world)
	cam = Camera3D.new(); cam.near = 0.05; cam.far = 90.0; cam.rotation_order = EULER_ORDER_YXZ; world.add_child(cam)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color.BLACK; env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; cam.environment = env
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(2, 2); q.mesh = qm; air = shader("air"); air.render_priority = -100; q.material_override = air; q.custom_aabb = AABB(Vector3.ONE * -1000, Vector3.ONE * 2000); cam.add_child(q)
	add_child(_v3)
	for i in 2:
		var v := _flat(); var r := ColorRect.new(); r.material = shader("glow"); v.add_child(r); add_child(v); _g.append(v)
	_v2 = _flat(); _rect = ColorRect.new(); out = shader("screen"); _rect.material = out; _v2.add_child(_rect)
	hud = Control.new(); hud.name = "Hud"; hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; _v2.add_child(hud); add_child(_v2)
	_out = TextureRect.new(); _out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; _out.mouse_filter = Control.MOUSE_FILTER_IGNORE; _out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; add_child(_out)

func _flat() -> SubViewport:
	var v := SubViewport.new(); v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.gui_disable_input = true; v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST; return v

func _ready() -> void:
	var a: ShaderMaterial = _g[0].get_child(0).material; a.set_shader_parameter("src", _v3.get_texture()); a.set_shader_parameter("dir", Vector2(1, 0)); a.set_shader_parameter("first", 1.0)
	var b: ShaderMaterial = _g[1].get_child(0).material; b.set_shader_parameter("src", _g[0].get_texture()); b.set_shader_parameter("dir", Vector2(0, 1)); b.set_shader_parameter("first", 0.0)
	out.set_shader_parameter("src", _v3.get_texture()); out.set_shader_parameter("glow", _g[1].get_texture()); ramp("nave"); _out.texture = _v2.get_texture()
	get_window().size_changed.connect(_fit); _fit(); if not cold: add_child(load("res://dark/warm.gd").new())

func ramp(place: String) -> void:                                # the colours of a place: dark/tex/ramp_<place>.png.bin, made by dark/tools/ramp.py
	if not _ramps.has(place): _ramps[place] = ImageTexture.create_from_image(preload("res://dark/light.gd").picture("res://dark/tex/ramp_%s.png.bin" % place))
	out.set_shader_parameter("lut", _ramps[place])
static var _ramps := {}

func _input(e: InputEvent) -> void: heard.emit(e)

func _fit() -> void:
	var w := get_window().size; var big := maxf(w.x, w.y); px = maxi(1, roundi(big / WIDE[0])); if tier == 2: px = maxi(roundi(big / WIDE[2]), px + 1 if px > 1 else 1)
	art = Vector2i(maxi(64, ceili(float(w.x) / px)), maxi(64, ceili(float(w.y) / px)))
	_v3.size = art; _v2.size = art; _rect.size = art; hud.size = art
	for v in _g: v.size = Vector2i(ceili(art.x / 4.0), ceili(art.y / 4.0)); v.get_child(0).size = v.size
	_out.size = art * px; _out.position = Vector2.ZERO; resized.emit()

func to_art(p: Vector2) -> Vector2: return p / px
func theme(_floor: int) -> void: RenderingServer.global_shader_parameter_set("g_theme", 9.0)   # the colours come with the room (ramp); old pictures turn grey

# ------------------------------------------------------------------ how much this machine can bear
func settle(a: Dictionary) -> void:
	if a.has("wide"): var f := float(a.wide); WIDE = [f, f, f * 0.8]                    # how fine the picture is, to compare
	cold = a.get("warm", "1") == "0"; info = a.has("info"); own = not a.has("tier"); if own and (a.has("shot") or a.has("film")): own = false; set_tier(0)      # pictures for looking at
	elif not own: set_tier(maxi(0, TIERS.find(a.tier)))
	elif OS.has_feature("web") or OS.has_feature("mobile"): set_tier(1)         # a phone begins in the middle
func set_tier(t: int) -> void:
	tier = clampi(t, 0, 2); air.set_shader_parameter("steps", STEPS[tier]); air.set_shader_parameter("mirror", MIRROR[tier]); _lod(); _t = 0.0; _n = 0; _easy = 0.0
	if is_inside_tree(): _fit()
	tiered.emit(tier)
var close := false: set = _close                                # one looks at faces (the title, who goes down): every figure as fine as it is
func _close(on: bool) -> void: close = on; _lod()
func _lod() -> void: _v3.mesh_lod_threshold = 1.0 if close else [4.6, 5.5, 6.5][tier]      # more than that on the low tier and friends 3 m away lose their faces
const SLOW := 1.0 / 40.0                                        # a second slower than this: down
const EASY := 1.0 / 56.0                                        # so long quicker than this: up
var _t := 0.0; var _n := 0; var _easy := 0.0; var _wait := 20.0; var _since := 0.0; var _before := 0.0; var _said := 0.0; var _climbed := false; var _odd := 0; var _clock := 0
func _weigh(dt: float) -> void:
	_since += dt; _odd = _odd + 1 if dt > 0.25 else 0; if dt > 0.25 and (_odd < 4 or dt > 3.0): return      # a hitch or a sleep says nothing, one after the other do
	_t += dt; _n += 1
	if _t < 1.0: return
	var ft := _t / _n; _t = 0.0; _n = 0
	if info and _since - _said > 4.0: _said = _since; tell(ft)
	if not own or _since < 2.0: return
	if ft > SLOW and tier < 2:
		if _climbed and _since < 15.0 and _wait < 600.0: _wait *= 2.5             # it had just climbed: not again so soon
		_climbed = false; _before = ft; _since = 0.0; _said = 0.0; set_tier(tier + 1); return
	if ft > SLOW and tier == 2 and _before > 0.0 and ft > _before * 0.93 and _since > 4.0: _before = 0.0; own = false; set_tier(1); return   # less work changed nothing: something else is slow
	_easy = _easy + 1.0 if ft < EASY else 0.0
	if _easy > _wait and tier > 0: _climbed = true; _since = 0.0; _said = 0.0; set_tier(tier - 1)
func tell(ft: float) -> void:
	var v := _v3.get_viewport_rid(); var a := RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE
	print("LOOK tier %s  frame %.1f ms  art %s  draws %d  triangles %d" % [TIERS[tier], ft * 1000.0, art, RenderingServer.viewport_get_render_info(v, a, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), RenderingServer.viewport_get_render_info(v, a, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)])

func _process(dt: float) -> void:
	var c := Time.get_ticks_usec(); if _clock > 0: _weigh((c - _clock) / 1000000.0)      # by the clock: dt is never longer than 8 steps of physics
	_clock = c; var a := float(art.x) / art.y
	cam.fov = fov if a > 1.2 else clampf(rad_to_deg(2.0 * atan(tan(deg_to_rad(38.0)) / a)), fov, 100.0)
	for k: String in ["pain", "fade", "flash", "gain"]: out.set_shader_parameter(k, get(k))
	flash = move_toward(flash, 0.0, dt * 6.0); fade = move_toward(fade, 0.0, dt * 1.8)

func picture() -> Image: return _v2.get_texture().get_image()
