extends CanvasLayer
## The picture of the dark look: the world in colour at about 844 pixels across (or finer, or coarser: restyle), then glow, tone and the colours of the place, blown up by a whole number. The interface lies over it on a glass of its own.
## Same calls as core/look.gd: world, cam, hud, art, px, pain, fade, flash, gain, fov, resized, heard, to_art, picture(), theme(floor), pal.
##   settle(args)    tier= and info= from main.gd      tier   0 high, 1 middle, 2 low; tiered(tier) tells who draws      ramp(place) the colours, look.air the air of a place
## The tier follows the frame time: it falls when pictures take longer than 28 ms for one and a half seconds and climbs only after a long easy time; a climb that fails makes the next wait longer, a second one was the last (_weigh).
const Warm := preload("res://dark/warm.gd")
const WIDES := [[1266.0, 844.0, 600.0], [844.0, 844.0, 600.0], [600.0, 600.0, 480.0]]      # art pixels across, about: by style (0 fine, 1 pixels, 2 big pixels) and tier. On a glass of 2532: 2 3 4, 3 3 4, 4 4 5 of its pixels
static var WIDE: Array = WIDES[1]
static var style := 1                                           # the player's choice (dark/ui/set.gd), or pixels=0..2 from the page's address
const STEPS := [10, 7, 5]                                       # of the shafts, by tier; two neighbours share their finds (air.gdshader)
const MIRROR := [20, 12, 7]                                     # of the mirror of the floor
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
var ui := Vector2i(632, 292)                                    # the interface has a glass of its own: always about 633 wide, whatever the picture is
var uipx := 2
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
var _vh: SubViewport
var _over: TextureRect

static func shader(path: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = reads(path); return m
static func reads(path: String) -> Shader:                       # the shader itself. Never load() one: when the last monster that wears it goes, the engine throws its programs away and makes them again for the next (a freeze in every room)
	if not _shaders.has(path): _shaders[path] = load("res://dark/%s.gdshader" % path)
	return _shaders[path]
static var held: Array[GDScript] = []                            # likewise scripts: one that nobody uses is thrown away and costs up to 10 ms again (dark/warm.gd)
static var _shaders := {}                                        # held on to: reading one takes 5 ms

func _init() -> void:
	preload("res://dark/light.gd").begin(); now = self; for c in PAL: pal.append(Color(c))
	layer = 0
	_v3 = SubViewport.new(); _v3.own_world_3d = true; _v3.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _v3.positional_shadow_atlas_size = 0; _v3.handle_input_locally = false; _v3.gui_disable_input = true
	world = Node3D.new(); world.name = "World"; _v3.add_child(world)
	cam = Camera3D.new(); cam.near = 0.05; cam.far = 90.0; cam.rotation_order = EULER_ORDER_YXZ; world.add_child(cam)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color.BLACK; env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; cam.environment = env
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(2, 2); q.mesh = qm; air = shader("air"); air.render_priority = -100; q.material_override = air; q.custom_aabb = AABB(Vector3.ONE * -1000, Vector3.ONE * 2000); cam.add_child(q)
	add_child(_v3)
	for i in 3:                                                    # gathered, blurred across, blurred down
		var v := _flat(); var r := ColorRect.new(); r.material = shader("glow"); v.add_child(r); add_child(v); _g.append(v)
	_v2 = _flat(); _rect = ColorRect.new(); out = shader("screen"); _rect.material = out; _v2.add_child(_rect)
	hud = Control.new(); hud.name = "Hud"; hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_v2); _vh = _flat(); _vh.transparent_bg = true; _vh.add_child(hud); add_child(_vh)
	_out = TextureRect.new(); _out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; _out.mouse_filter = Control.MOUSE_FILTER_IGNORE; _out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; add_child(_out)
	_over = _out.duplicate(); var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA; _over.material = m; add_child(_over)

func _flat() -> SubViewport:
	var v := SubViewport.new(); v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.gui_disable_input = true; v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST; return v

func _ready() -> void:
	for i in 3: var m: ShaderMaterial = _g[i].get_child(0).material; m.set_shader_parameter("src", _v3.get_texture() if i == 0 else _g[i - 1].get_texture()); m.set_shader_parameter("dir", Vector2(1, 0) if i == 1 else Vector2(0, 1)); m.set_shader_parameter("first", 1.0 if i == 0 else 0.0)
	out.set_shader_parameter("src", _v3.get_texture()); out.set_shader_parameter("glow", _g[2].get_texture()); ramp("nave"); _out.texture = _v2.get_texture(); _over.texture = _vh.get_texture(); restyle(style)
	get_window().size_changed.connect(_fit); _fit(); if not cold: add_child(Warm.new())

func ramp(place: String) -> void:                                # the colours of a place: dark/tex/ramp_<place>.png.bin, made by dark/tools/ramp.py
	_place = place; var n := ("ramp_" if style == 0 else "hard_") + place
	if not _ramps.has(n): _ramps[n] = ImageTexture.create_from_image(preload("res://dark/light.gd").picture("res://dark/tex/%s.png.bin" % n))
	out.set_shader_parameter("lut", _ramps[n])
var _place := "nave"
func restyle(n: int) -> void:                                    # 0 fine and smooth, 1 pixels and few colours, 2 the same with big ones
	var was := style; style = clampi(n, 0, 2); if not _odd_wide: WIDE = WIDES[style]
	out.set_shader_parameter("hard", 0.0 if style == 0 else 1.0); ramp(_place); if is_inside_tree() and was != style: _fit()
var _odd_wide := false
static var _ramps := {}

func _input(e: InputEvent) -> void: heard.emit(e)

func _fit() -> void:
	var w := get_window().size; var big := maxf(w.x, w.y); var was := 0
	for t in tier + 1: px = maxi(1, roundi(big / WIDE[t])); px = maxi(px, was if t == 0 or WIDE[t] == WIDE[t - 1] or big / (was + 1) < 480.0 + 60.0 * float(style < 2) else was + 1); was = px      # a tier that shall be coarser than the one above is, but none under 540 across
	art = Vector2i(maxi(64, ceili(float(w.x) / px)), maxi(64, ceili(float(w.y) / px)))
	art += art % 2                                                  # blocks of 2 x 2 share their work (air.gdshader)
	_v3.size = art if not under else Vector2i(32, 16); _v2.size = art; _rect.size = art
	uipx = maxi(1, roundi(big / 640.0)); ui = Vector2i(ceili(float(w.x) / uipx), ceili(float(w.y) / uipx)); _vh.size = ui; hud.size = ui; _over.size = ui * uipx; _over.position = Vector2.ZERO
	for v in _g: v.size = Vector2i(ceili(art.x / 4.0), ceili(art.y / 4.0)); v.get_child(0).size = v.size; v.get_child(0).material.set_shader_parameter("far", v.size.x * 0.066)
	for v: SubViewport in _g + [_v2]: v.render_target_update_mode = SubViewport.UPDATE_ALWAYS if not under else SubViewport.UPDATE_DISABLED
	_out.size = art * px; _out.position = Vector2.ZERO; resized.emit()

var under := false: set = _under                                # behind the loading screen (main.gd _covered): the world is drawn as small as can be, only so that its shaders are translated
func _under(on: bool) -> void: under = on; if is_inside_tree(): _fit()
func to_art(p: Vector2) -> Vector2: return p / px
func theme(_floor: int) -> void: RenderingServer.global_shader_parameter_set("g_theme", 9.0)   # the colours come with the room (ramp); old pictures turn grey

# ------------------------------------------------------------------ how much this machine can bear
func settle(a: Dictionary) -> void:
	if a.has("pixels"): restyle(int(a.pixels))
	if a.has("wide"): var f := float(a.wide); _odd_wide = true; WIDE = [f, f / 1.5, f / 2.0]                    # how fine the picture is, to compare
	cold = a.get("warm", "1") == "0"; info = a.has("info"); own = not a.has("tier"); if own and (a.has("shot") or a.has("film")): own = false; set_tier(0)      # pictures for looking at
	elif not own: set_tier(maxi(0, TIERS.find(a.tier)))
	elif OS.has_feature("web") or OS.has_feature("mobile"): set_tier(1)         # a phone begins in the middle
func set_tier(t: int) -> void:
	tier = clampi(t, 0, 2); air.set_shader_parameter("steps", STEPS[tier]); air.set_shader_parameter("mirror", MIRROR[tier]); _lod(); _t = 0.0; _n = 0; _easy = 0.0
	if is_inside_tree(): _fit()
	tiered.emit(tier)
var close := false: set = _close                                # one looks at faces (the title, who goes down): every figure as fine as it is
func _close(on: bool) -> void: close = on; _lod()
const LOD := [3.4, 3.4, 4.2]                                     # in pixels of the picture: from about 10 m a figure needs only its coarse mesh
const FULL := [130000, 105000, 56000]                           # triangles by tier: more than this in the picture, and the coarse meshes come nearer
var _much := 1.0; var _count := 0
func _lod() -> void: _much = 1.0; _v3.mesh_lod_threshold = 1.0 if close else LOD[tier]
func _spare() -> void:                                           # looks every ninth picture; slowly back, so that nothing flickers
	_count += 1
	if close or _count % 9: return
	var n := RenderingServer.viewport_get_render_info(_v3.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
	var was := _much; _much = minf(_much * 1.35, [2.4, 3.0, 6.0][tier]) if n > FULL[tier] else maxf(_much / 1.06, 1.0) if n < FULL[tier] * 0.62 else _much
	if _much != was: _v3.mesh_lod_threshold = LOD[tier] * _much
const SLOW := 0.028                                             # slower than this for 1.5 s: down
const EASY := 1.0 / 56.0                                        # so long quicker than this: up
var _t := 0.0; var _n := 0; var _easy := 0.0; var _wait := 20.0; var _since := 0.0; var _before := 0.0; var _said := 0.0; var _climbed := false; var _falls := 0; var _bad := 0; var _odd := 0; var _clock := 0
func _weigh(dt: float) -> void:
	if Warm.busy != _busy: _busy = Warm.busy; _afresh()
	if _busy and dt > 0.1: return                                  # a picture that waited for a program (dark/warm.gd) says nothing about this machine
	_since += dt; _odd = _odd + 1 if dt > 0.25 else 0; if dt > 0.25 and (_odd < 4 or dt > 3.0): return      # a hitch or a sleep says nothing, one after the other do
	_t += dt; _n += 1
	if _t < 0.5: return
	var ft := _t / _n; var took := _t; _t = 0.0; _n = 0
	if info and _since - _said > 4.0: _said = _since; tell(ft)
	if not own or _since < 1.0: return
	_bad = _bad + 1 if ft > (SLOW if not _busy else SLOW * 1.8) else 0      # while programs are made beside it only the really slow ones count
	if _bad >= 3 and tier < 2:
		if _climbed and _since < 15.0: _falls += 1; _wait *= 2.5                  # it had just climbed: not again so soon, and after the second time never
		_climbed = false; _before = ft; _since = 0.0; _said = 0.0; _bad = 0; set_tier(tier + 1); return
	if _bad >= 3 and tier == 2 and _before > 0.0 and ft > _before * 0.93 and _since > 4.0: _before = 0.0; own = false; set_tier(1); return   # less work changed nothing: something else is slow
	_easy = _easy + took if ft < EASY else 0.0
	if _easy > _wait and tier > 0 and _falls < 2: _climbed = true; _since = 0.0; _said = 0.0; _bad = 0; set_tier(tier - 1)
var _busy := false
func _afresh() -> void:                                         # everything is translated, or begins to be: what was weighed before does not count. Who fell meanwhile may come back soon
	_t = 0.0; _n = 0; _bad = 0; _odd = 0; _easy = 0.0; _since = 0.0; _before = 0.0; _falls = 0; _climbed = false; _wait = 20.0 if _busy or tier < 2 else 5.0
func tell(ft: float) -> void:
	var v := _v3.get_viewport_rid(); var a := RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE
	print("LOOK tier %s  frame %.1f ms  art %s  draws %d  triangles %d" % [TIERS[tier], ft * 1000.0, art, RenderingServer.viewport_get_render_info(v, a, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), RenderingServer.viewport_get_render_info(v, a, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)])

func _process(dt: float) -> void:
	var c := Time.get_ticks_usec(); if _clock > 0: _weigh((c - _clock) / 1000000.0)      # by the clock: dt is never longer than 8 steps of physics
	_clock = c; _spare(); var a := float(art.x) / art.y
	cam.fov = fov if a > 1.2 else clampf(rad_to_deg(2.0 * atan(tan(deg_to_rad(38.0)) / a)), fov, 100.0)
	for k: String in ["pain", "fade", "flash", "gain"]: out.set_shader_parameter(k, get(k))
	flash = move_toward(flash, 0.0, dt * 6.0); fade = move_toward(fade, 0.0, dt * 1.8)

func picture() -> Image: return (get_window() if hud.visible and hud.get_child_count() > 0 else _v2).get_texture().get_image()      # with the interface: the whole glass
