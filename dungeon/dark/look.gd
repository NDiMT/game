extends CanvasLayer
## The picture of the dark look: the world in colour at about 600 art pixels, then glow, tone and one ramp of colours, blown up by a whole number.
## Same calls as core/look.gd: world, cam, hud, art, px, pain, fade, flash, gain, fov, resized, heard, to_art, picture().
const WIDE := 600.0                                             # art pixels across, about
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
var air: ShaderMaterial                                         # the pass over the finished picture; its settings belong to the place
var out: ShaderMaterial
var _v3: SubViewport
var _v2: SubViewport
var _g: Array[SubViewport] = []
var _rect: ColorRect
var _out: TextureRect

static func shader(path: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://dark/%s.gdshader" % path); return m

func _init() -> void:
	preload("res://dark/light.gd").begin()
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
	get_window().size_changed.connect(_fit); _fit()

func ramp(place: String) -> void:                                # the colours of a place: dark/tex/ramp_<place>.png.bin, made by dark/tools/ramp.py
	out.set_shader_parameter("lut", ImageTexture.create_from_image(preload("res://dark/light.gd").picture("res://dark/tex/ramp_%s.png.bin" % place)))

func _input(e: InputEvent) -> void: heard.emit(e)

func _fit() -> void:
	var w := get_window().size; px = maxi(1, roundi(maxf(w.x, w.y) / WIDE))
	art = Vector2i(maxi(64, ceili(float(w.x) / px)), maxi(64, ceili(float(w.y) / px)))
	_v3.size = art; _v2.size = art; _rect.size = art; hud.size = art
	for v in _g: v.size = Vector2i(ceili(art.x / 4.0), ceili(art.y / 4.0)); v.get_child(0).size = v.size
	_out.size = art * px; _out.position = Vector2.ZERO; resized.emit()

func to_art(p: Vector2) -> Vector2: return p / px

func _process(dt: float) -> void:
	cam.fov = fov
	for k: String in ["pain", "fade", "flash", "gain"]: out.set_shader_parameter(k, get(k))
	flash = move_toward(flash, 0.0, dt * 6.0); fade = move_toward(fade, 0.0, dt * 1.8)

func picture() -> Image: return _v2.get_texture().get_image()
