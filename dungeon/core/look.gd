extends CanvasLayer
## The picture: the world at a few hundred pixels, then four tones, dither and outlines (core/screen.gdshader), then whole pixels blown up.
##   world   Node3D: put everything three-dimensional here         cam   the camera
##   hud     Control at art resolution, drawn over the picture in the palette's colours, never dithered. Its size is `art`.
##   pain, flash, fade (0..1) are pushed up by the game; flash and fade go back by themselves
##   px      device pixels of one art pixel                         to_art(p)   from window to art coordinates
const THEMES := ["crypt", "cistern", "archive"]
const PALETTES := {"crypt": ["#0b0a10", "#2b2838", "#8d8699", "#ece5d5"], "cistern": ["#06110f", "#143a38", "#5fa08f", "#e2f3df"], "archive": ["#120708", "#47181c", "#c0604a", "#f6dfc0"]}
const CSS_PER_PIXEL := 2.0                                     # an art pixel on a phone
const TALLEST := 270                                           # more art lines than this would no longer look like the game

## Two looks: this one, and dark/look.gd (look=dark). `dark` is set by main.gd before anything else is made; make() gives the one that is on. `play` is the run that is seen, if there is one.
static var dark := false
static var play: Node
static func make() -> Node: return load("res://dark/look.gd").new() if dark else load("res://core/look.gd").new()

signal resized
signal heard(e: InputEvent)                                     # every input event: controls inside hud get none by themselves, they connect to this
var world: Node3D
var cam: Camera3D
var hud: Control
var art := Vector2i(422, 195)
var px := 2
var pal: Array[Color] = []
var fov := 60.0
var pain := 0.0
var fade := 0.0
var flash := 0.0
var gain := 1.0
var _v3: SubViewport
var _v2: SubViewport
var _rect: ColorRect
var _out: TextureRect
var _mat: ShaderMaterial
var _t := 0.0

func _init() -> void:
	layer = 0
	_v3 = SubViewport.new(); _v3.own_world_3d = true; _v3.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _v3.positional_shadow_atlas_size = 0
	_v3.handle_input_locally = false; _v3.gui_disable_input = true
	world = Node3D.new(); world.name = "World"; _v3.add_child(world)
	cam = Camera3D.new(); cam.near = 0.05; cam.far = 60.0; cam.rotation_order = EULER_ORDER_YXZ; world.add_child(cam)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color.BLACK; env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	cam.environment = env
	add_child(_v3)
	_v2 = SubViewport.new(); _v2.disable_3d = true; _v2.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _v2.gui_disable_input = true
	_v2.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	_rect = ColorRect.new(); _mat = ShaderMaterial.new(); _mat.shader = load("res://core/screen.gdshader"); _rect.material = _mat; _v2.add_child(_rect)
	hud = Control.new(); hud.name = "Hud"; hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; _v2.add_child(hud)
	add_child(_v2)
	_out = TextureRect.new(); _out.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST; _out.mouse_filter = Control.MOUSE_FILTER_IGNORE; _out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(_out)
	theme(0)

func _ready() -> void:
	_mat.set_shader_parameter("src", _v3.get_texture()); _out.texture = _v2.get_texture()
	get_window().size_changed.connect(_fit); _fit()

func _input(e: InputEvent) -> void: heard.emit(e)

func _fit() -> void:
	var w := get_window().size; var s := maxf(DisplayServer.screen_get_scale(), 1.0) if OS.has_feature("web") or OS.has_feature("mobile") else 1.0
	px = maxi(maxi(1, roundi(CSS_PER_PIXEL * s)), ceili(float(mini(w.x, w.y)) / TALLEST))
	art = Vector2i(maxi(64, ceili(float(w.x) / px)), maxi(64, ceili(float(w.y) / px)))
	_v3.size = art; _v2.size = art; _rect.size = art; hud.size = art
	_out.size = art * px; _out.position = Vector2.ZERO
	resized.emit()

func theme(floor_: int) -> void:                               # 0, 1, 2 ...: the palette of a floor
	pal.clear()
	for c in PALETTES[THEMES[floor_ % 3]]: pal.append(Color(c))
	_mat.set_shader_parameter("pal", PackedColorArray(pal))
	RenderingServer.global_shader_parameter_set("g_theme", float(floor_ % 3))

func to_art(p: Vector2) -> Vector2: return p / px

func _process(dt: float) -> void:
	_t = fmod(_t + dt, 3600.0); RenderingServer.global_shader_parameter_set("g_time", _t)
	var a := float(art.x) / art.y
	cam.fov = fov if a > 1.2 else clampf(rad_to_deg(2.0 * atan(tan(deg_to_rad(38.0)) / a)), fov, 100.0)
	var f := art.y * 0.5 / tan(deg_to_rad(cam.fov * 0.5))
	_mat.set_shader_parameter("slide", Vector2(roundf(fposmod(cam.rotation.y * f, 8.0)), roundf(fposmod(cam.rotation.x * f, 8.0))))
	_mat.set_shader_parameter("pain", pain); _mat.set_shader_parameter("fade", fade); _mat.set_shader_parameter("flash", flash); _mat.set_shader_parameter("gain", gain)
	flash = move_toward(flash, 0.0, dt * 6.0); fade = move_toward(fade, 0.0, dt * 1.8)

func picture() -> Image: return _v2.get_texture().get_image()   # for tools
