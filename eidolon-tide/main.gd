extends Node3D
# EIDOLON, the sea that is your thumb. The great one lives only in the water, the small one only out of it.
# Drag: the sea. Tap: Ione's step. Her hand has one rule: under the water it comes to Ione's feet, and with Ione on it, it
# lifts her as high as the water goes; where the water leaves it, it is stone. Her arm reaches no higher than her shoulder.
# A boat stands on the water: it goes up and down with it at its own mooring, and whoever is in it is never covered.
# She comes under the boat too when Ione is in it, and then it rests on her palm.
# One body, one journey: leg 0 the terrace -> the temple (the hand); leg 1 the temple -> the tree on her head (the boat);
# leg 2 back down to the terrace: her hand catches the boat, and must be called away (tools/puzzle/legs.py proves the three).
# The places come from models/stage.json (tools/build_stage.py). Autoplay: `-- auto` (SHOT_DIR keeps stills at its beats).

const SLICE_L := 9
const TALL := 2.35                 # Ione, metres
const HERO_K := 2.2                # her model's scale
const EYE_YAW := -24.0
const EYE_PITCH := -27.0
const HULL := 0.75                 # from her palm to the boat's floor
const LIFT := 5.5                  # how fast the hand follows the water, metres a second

var S := {}                        # the stage
var sea := 0.0; var sv := 0.0; var now := 0.0; var cov := PackedFloat32Array(); var mv := 0.0
var top_sea := 0.0; var low_sea := 0.0; var revealed := false; var idle := 0.0
var held := false; var drag_px := 0.0; var press_t := 0.0; var last_idx := 0
var cam: Camera3D; var cb: Basis; var eye := Vector3.ZERO; var wide := 40.0
var stone_m: ShaderMaterial; var built_m: ShaderMaterial; var arm_m: ShaderMaterial; var hero_m: ShaderMaterial; var sea_m: ShaderMaterial; var sky_m: ShaderMaterial
var sheet: MeshInstance3D; var slice_cam: Camera3D
var arm_sk: Skeleton3D; var b_fore := -1; var b_hand := -1; var palm_off := Vector3.ZERO; var wrist_rest := Transform3D(); var fore_rest := Transform3D()
var hp := Vector3.ZERO; var hu := -1.0; var hw := 0.0; var hand_alive := false     # the palm; where it is on its way: -1 its lap, 0 the terrace, 1 the landing; hw: under the boat
var boat: Node3D; var by := 0.0; var bob := 0.0; var glow: MeshInstance3D; var leg := 0; var hold := false; var ledge: Node3D; var stuck := 0.0; var notch := 0.0; var moor_yaw := 0.0
var hero: Node3D; var hap: AnimationPlayer; var pos := Vector3.ZERO; var yaw := 0.0; var at := "T"; var way := []; var way_i := 0; var way_to := ""; var speed := 0.0; var hstone := 1.0; var hfade := 1.0; var down := true
var murk := 1.0                    # the water is milk till it has fallen once: the island is only an island
var done := false; var ring := Vector4.ZERO
var ui: CanvasLayer; var pill: PanelContainer; var goal_l: Label; var hint_l: Label; var hand_t: TextureRect; var flash: ColorRect; var end_box: Control; var hint_key := ""; var hint_t := 0.0; var mark: MeshInstance3D; var mark_k := 0.0
var music: AudioStreamPlayer
var auto := false; var hurry := false; var shot_dir := ""; var beat := 0; var beat_t := 0.0; var qframes := 0


func v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])

func load_glb(p: String) -> Node3D:
	var st := GLTFState.new(); var doc := GLTFDocument.new()
	doc.append_from_buffer(FileAccess.get_file_as_bytes(p), "", st); return doc.generate_scene(st)

func mat(sh: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); return m

func skin(n: Node, m: Material, layers: int, shadow := true) -> void:
	for g in n.find_children("*", "MeshInstance3D", true, false):
		g.material_override = m; g.layers = layers
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _ready() -> void:
	auto = OS.get_cmdline_user_args().has("auto"); shot_dir = OS.get_environment("SHOT_DIR")
	S = JSON.parse_string(FileAccess.get_file_as_string("res://models/stage.json"))
	top_sea = S.crown; low_sea = S.low; sea = top_sea
	cov.resize(64); cov.fill(-100.0)
	_eye(); _light(); _great(); _boat(); _sea(); _small(); _hud()
	for i in 64: cov[i] = 0.0 if S.h * i / 63.0 <= sea else -100.0
	music = AudioStreamPlayer.new(); music.stream = load("res://music/theme.ogg"); music.volume_db = -4.0; add_child(music)
	var from := int(OS.get_environment("LEG"))                  # (for the tests: LEG=1 or 2 on a desktop, #2 or #3 after the page's address)
	if OS.has_feature("web"): var hs := str(JavaScriptBridge.eval("location.hash.slice(1)")); from = hs.to_int() - 1; hurry = hs.ends_with("!")      # (a "!" after it: the third speaks at once, for page_check.js)
	if from == 1 or from == 2: _begin_at(from)
	print("TIDE ready")
	if OS.get_environment("LOOK") != "": _look()

func _begin_at(n: int) -> void:
	leg = n; revealed = true; murk = 0.0; hu = 1.0; hstone = 0.0; down = false; at = ["T", "P", "K"][n]; sea = 20.0 if n == 1 else top_sea; hw = float(n - 1); ledge.visible = n == 1
	hp = _hand_u(hu); by = clampf(sea + float(S.boat.free), _boat_floor(), float(S.boat.top)); _boat_tick(1.0); hp = _hand_u(hu).lerp(_under_boat(), hw); _pose_arm(); pos = _place(at); hap.play("idle"); glow.position = v3(S.lights[n]) + Vector3(0, 1.4, 0); built_m.set_shader_parameter("glow_at", glow.position)
	goal_l.text = ["", "The light is on her head", "The light went down"][n]; eye = v3(S.eye_up.c); eye.y = _up_y(); wide = S.eye_up.h; for i in 64: cov[i] = 0.0 if S.h * i / 63.0 <= sea else -100.0

func _eye() -> void:
	cb = Basis.from_euler(Vector3(deg_to_rad(EYE_PITCH), deg_to_rad(EYE_YAW), 0))
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.keep_aspect = Camera3D.KEEP_HEIGHT; cam.near = 1.0; cam.far = 320.0
	cam.cull_mask = 0xFFFFF & ~(1 << SLICE_L); add_child(cam); cam.current = true
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.80, 0.77, 0.83)
	var we := WorldEnvironment.new(); we.environment = e; add_child(we)
	eye = v3(S.eye_isle.c); wide = S.eye_isle.h; _place_eye()

func _place_eye() -> void:
	cam.size = wide; cam.global_transform = Transform3D(cb, eye + cb.z * 150.0)

func _light() -> void:
	var sd := Vector3(0.62, 0.66, 0.42).normalized()
	var l := DirectionalLight3D.new(); add_child(l); l.look_at_from_position(sd * 10.0, Vector3.ZERO); l.shadow_enabled = true; l.shadow_opacity = 0.85
	l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; l.directional_shadow_max_distance = 260.0; l.shadow_bias = 0.08; l.shadow_normal_bias = 1.6; l.shadow_blur = 1.6
	set_meta("sun", sd)

func _great() -> void:
	var sd: Vector3 = get_meta("sun")
	stone_m = mat("stone"); built_m = mat("stone"); arm_m = mat("stone")
	stone_m.set_shader_parameter("alive_tex", load("res://models/alive.jpg")); arm_m.set_shader_parameter("alive_tex", load("res://models/arm_alive.jpg"))
	built_m.set_shader_parameter("built_k", 1.0); built_m.set_shader_parameter("glow_k", 1.0); built_m.set_shader_parameter("glow_at", v3(S.lights[0]) + Vector3(0, 1.4, 0))
	for m in [stone_m, built_m, arm_m]: m.set_shader_parameter("sun_dir", sd); m.set_shader_parameter("h1", S.h)
	var g := load_glb("res://models/giant.glb"); add_child(g); skin(g, stone_m, 1 | (1 << SLICE_L))
	var b := load_glb("res://models/built.glb"); add_child(b); skin(b, built_m, 1 | (1 << SLICE_L))
	for n in b.find_children("tree*", "MeshInstance3D", true, false): n.layers = 1; var tm := StandardMaterial3D.new(); tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; tm.vertex_color_use_as_albedo = true; n.material_override = tm
	var a := load_glb("res://models/arm.glb"); add_child(a); skin(a, arm_m, 1 | (1 << SLICE_L))
	arm_sk = a.find_child("Skeleton3D", true, false) as Skeleton3D
	b_fore = arm_sk.find_bone("fore"); b_hand = arm_sk.find_bone("hand")
	fore_rest = arm_sk.get_bone_global_rest(b_fore); wrist_rest = arm_sk.get_bone_global_rest(b_hand); palm_off = v3(S.palm) - wrist_rest.origin
	hp = v3(S.hand.rest); hu = -1.0; _pose_arm()

# her arm: the palm where the rule has brought it, level; the forearm runs from the wrist toward her sleeve
func _pose_arm() -> void:
	var f := clampf((hp.y - v3(S.hand.rest).y) / maxf(v3(S.hand.top).y - v3(S.hand.rest).y, 0.01), 0.0, 1.0)
	var turn := Basis(Vector3.UP, deg_to_rad(lerpf(S.hand.turn_low, S.hand.turn_top, f))); var w := hp - turn * palm_off      # (the hand turned a little out, as an arm held out turns it; the wrist)
	var e: Vector3 = v3(S.hand.elbow_low).lerp(v3(S.hand.elbow_top), f)
	var d0 := turn * (fore_rest.origin - wrist_rest.origin).normalized(); var d1 := (e - w).normalized(); var len0 := (fore_rest.origin - wrist_rest.origin).length()
	var q := Quaternion(d0, d1)
	var L := clampf(e.distance_to(w), len0, len0 * 1.42); var k := L / len0 - 1.0      # (reaching far, the forearm is drawn out a little, so its end always lies within her cloak)
	var st := Basis(Vector3(1.0 + k * d1.x * d1.x, k * d1.x * d1.y, k * d1.x * d1.z), Vector3(k * d1.x * d1.y, 1.0 + k * d1.y * d1.y, k * d1.y * d1.z), Vector3(k * d1.x * d1.z, k * d1.y * d1.z, 1.0 + k * d1.z * d1.z))
	var ft := Transform3D(st * Basis(q) * turn * fore_rest.basis, w + d1 * L)
	arm_sk.set_bone_global_pose(b_fore, ft); arm_sk.set_bone_global_pose(b_hand, Transform3D(turn * wrist_rest.basis, w))

# the boat at its mooring, and the light she goes to
func _boat() -> void:
	boat = load_glb("res://models/boat.glb"); add_child(boat)
	for g in boat.find_children("*", "MeshInstance3D", true, false):
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo = true; g.material_override = m
		var cut := MeshInstance3D.new(); cut.mesh = g.mesh; cut.material_override = built_m; cut.layers = 1 << SLICE_L; cut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(cut)
	by = v3(S.boat.at).y; _boat_tick(1.0)
	ledge = load_glb("res://models/ledge.glb"); add_child(ledge); skin(ledge, built_m, 1 | (1 << SLICE_L))
	glow = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(5.6, 5.6); glow.mesh = q; var gm := StandardMaterial3D.new(); gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; gm.no_depth_test = true; gm.render_priority = 5
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0.0, 0.18, 0.5, 1.0]); gr.colors = PackedColorArray([Color(1, 0.90, 0.70, 0.62), Color(1, 0.78, 0.50, 0.34), Color(1, 0.68, 0.40, 0.10), Color(1, 0.6, 0.3, 0.0)]); var gt := GradientTexture2D.new(); gt.gradient = gr; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5); gm.albedo_texture = gt; glow.material_override = gm; glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(glow)
	glow.position = v3(S.lights[0]) + Vector3(0, 1.4, 0)

# its mooring line: it drifts in toward her as it rises
func _moor_at(y: float) -> Vector3:
	var l: Array = S.boat.line
	for i in l.size() - 1:
		if y <= l[i + 1][1] or i == l.size() - 2:
			var k := smoothstep(0.0, 1.0, clampf((y - l[i][1]) / (l[i + 1][1] - l[i][1]), 0.0, 1.0)); moor_yaw = lerpf(l[i][3], l[i + 1][3], k); return Vector3(lerpf(l[i][0], l[i + 1][0], k), y, lerpf(l[i][2], l[i + 1][2], k))
	return Vector3.ZERO

func _boat_floor() -> float:
	var f: float = v3(S.boat.at).y if leg < 2 else float(S.boat.rest)
	return maxf(f, hp.y + HULL) if hw > 0.45 else f

func _boat_tick(dt: float) -> void:
	var fl := _boat_floor(); var want := clampf(sea + float(S.boat.free), fl, float(S.boat.top)); by = lerpf(by, want, 1.0 - exp(-dt * 9.0)); if absf(by - want) < 0.004: by = want
	var afloat := smoothstep(0.0, 0.5, sea + float(S.boat.free) - fl); var b := _moor_at(by)
	boat.position = Vector3(b.x, by + 0.05 * sin(now * 1.5) * afloat, b.z); boat.rotation = Vector3(0.022 * sin(now * 1.1) * afloat, moor_yaw + 0.03 * sin(now * 0.43) * afloat, 0.03 * sin(now * 1.3 + 1.0) * afloat)

func _sea() -> void:
	sky_m = mat("sky"); var tex: Texture2D = load("res://tex/sky.png"); sky_m.set_shader_parameter("sky", tex); sky_m.render_priority = -100
	var q := MeshInstance3D.new(); var qm := QuadMesh.new(); q.mesh = qm; q.material_override = sky_m; q.extra_cull_margin = 16384.0; q.custom_aabb = AABB(Vector3(-500, -500, -500), Vector3(1000, 1000, 1000)); add_child(q)
	var N := 320; var half: float = S.half; var c: Vector3 = v3(S.mid)
	var v0 := SubViewport.new(); v0.size = Vector2i(N, N); v0.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v0)
	slice_cam = Camera3D.new(); slice_cam.projection = Camera3D.PROJECTION_ORTHOGONAL; slice_cam.size = half * 2.0; slice_cam.cull_mask = 1 << SLICE_L; slice_cam.near = 0.05; slice_cam.far = 90.0
	var e2 := Environment.new(); e2.background_mode = Environment.BG_COLOR; e2.background_color = Color.BLACK; slice_cam.environment = e2; v0.add_child(slice_cam); slice_cam.rotation = Vector3(-PI / 2, 0, 0); slice_cam.position = Vector3(c.x, 0, c.z); slice_cam.current = true
	var prev: Texture2D = v0.get_texture()
	for i in 2:
		var v := SubViewport.new(); v.size = Vector2i(N, N); v.disable_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
		var cr := ColorRect.new(); cr.size = Vector2(N, N); var m := mat("dist"); m.set_shader_parameter("src", prev); m.set_shader_parameter("n", float(N)); m.set_shader_parameter("ax", Vector2(1, 0) if i == 0 else Vector2(0, 1)); m.set_shader_parameter("first", 1.0 if i == 0 else 0.0); cr.material = m; v.add_child(cr); prev = v.get_texture()
	sea_m = mat("sea"); sea_m.set_shader_parameter("sky", tex); sea_m.set_shader_parameter("dist", prev); sea_m.set_shader_parameter("rect", Vector4(c.x - half, c.z - half, 0.5 / half, 0.5 / half)); sea_m.set_shader_parameter("reach", 20.0 * half * 2.0 / N)
	sheet = MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(900, 900); sheet.mesh = pm; sheet.material_override = sea_m; sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(sheet)
	mark = MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 0.80; tm.outer_radius = 0.94; tm.rings = 40; tm.ring_segments = 8; mark.mesh = tm; var mm := StandardMaterial3D.new(); mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mm.albedo_color = Color(1, 0.96, 0.86, 0.0); mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mark.material_override = mm; mark.scale = Vector3(1, 0.3, 1); mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mark)

func _small() -> void:
	hero = (load("res://hero/ione.glb") as PackedScene).instantiate(); add_child(hero); hero_m = mat("hero"); hero_m.set_shader_parameter("sun_dir", get_meta("sun")); hero_m.set_shader_parameter("tall", TALL); skin(hero, hero_m, 1)
	hap = hero.find_child("AnimationPlayer", true, false) as AnimationPlayer
	for nm in ["walk", "idle"]: hap.get_animation(nm).loop_mode = Animation.LOOP_LINEAR
	pos = v3(S.nodes.T); yaw = float(S.start_yaw); hap.play("kneel"); hap.seek(hap.current_animation_length, true); hap.pause()

func _hud() -> void:
	ui = CanvasLayer.new(); add_child(ui); var font: Font = load("res://fonts/CormorantGaramond-Variable.ttf"); var fv := FontVariation.new(); fv.base_font = font; fv.variation_opentype = {"wght": 560}
	pill = PanelContainer.new(); var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.169, 0.129, 0.188, 0.80); sb.set_corner_radius_all(34); sb.content_margin_left = 38; sb.content_margin_right = 38; sb.content_margin_top = 12; sb.content_margin_bottom = 18; pill.add_theme_stylebox_override("panel", sb); pill.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(pill)
	var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", -6); pill.add_child(vb)
	goal_l = Label.new(); hint_l = Label.new()
	for l in [goal_l, hint_l]: l.add_theme_font_override("font", fv); l.add_theme_color_override("font_color", Color(0.953, 0.902, 0.839)); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; vb.add_child(l)
	goal_l.add_theme_font_size_override("font_size", 27); goal_l.modulate.a = 0.72; hint_l.add_theme_font_size_override("font_size", 37); goal_l.text = "Bring Ione to the light"; pill.modulate.a = 0.0
	hand_t = TextureRect.new(); hand_t.texture = load("res://tex/hand.png"); hand_t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; hand_t.size = Vector2(150, 150); hand_t.modulate.a = 0.0; hand_t.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(hand_t)
	flash = ColorRect.new(); flash.color = Color(1, 0.965, 0.91, 0.0); flash.set_anchors_preset(Control.PRESET_FULL_RECT); flash.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(flash)
	end_box = ColorRect.new(); (end_box as ColorRect).color = Color(0.169, 0.129, 0.188); end_box.set_anchors_preset(Control.PRESET_FULL_RECT); end_box.modulate.a = 0.0; end_box.visible = false; end_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(end_box)
	var t := Label.new(); t.text = "EIDOLON"; var fs := FontVariation.new(); fs.base_font = font; fs.variation_opentype = {"wght": 460}; fs.spacing_glyph = 16; t.add_theme_font_override("font", fs); t.add_theme_font_size_override("font_size", 84); t.add_theme_color_override("font_color", Color(0.953, 0.902, 0.839)); t.set_anchors_preset(Control.PRESET_FULL_RECT); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; end_box.add_child(t)

func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if ev.index != 0: return
		if ev.pressed:
			held = true; notch = 0.0; drag_px = 0.0; press_t = now; sv = 0.0; idle = 0.0
			if not music.playing: music.play()
		else:
			held = false
			if drag_px < 14.0 and now - press_t < 0.5: _tap(ev.position)
	elif ev is InputEventScreenDrag and ev.index == 0:
		drag_px += ev.relative.length()
		if drag_px < 12.0: return
		var vp := get_viewport().get_visible_rect().size; var k := lerpf(1.9, 1.35, smoothstep(40.0, 16.0, wide))
		_drag(-ev.relative.y * wide / vp.y / cos(deg_to_rad(-EYE_PITCH)) * k)
		if notch <= 0.0: sv = clampf(sv * 0.6 + 0.4 * (-ev.relative.y * wide / vp.y * k) / maxf(get_process_delta_time(), 0.008), -30.0, 30.0)

# under the thumb the water catches for a moment where the boat lies level, as a drawer does in its notch
func _drag(dh: float) -> void:
	if notch > 0.0: notch -= absf(dh); return
	var w := _level(); var s1 := sea + dh
	if w > -50.0 and absf(sea - w) > 0.01 and (sea - w) * (s1 - w) <= 0.0: idle = 0.0; sea = w; notch = 2.2; sv = 0.0; return
	_pull(dh)

func _pull(dh: float) -> void:
	if done or hold or way.size() > 0: return
	idle = 0.0; sea = clampf(sea + dh, low_sea, top_sea)

func _tap(p := Vector2.INF) -> void:
	if done:
		if end_box.modulate.a > 0.9: get_tree().reload_current_scene()
		return
	if way.size() > 0 or hold or not _dry(): return
	var best := ""; var bd := 1e9; var r := _reach()
	for n in r:
		var d := cam.unproject_position(_place(n) + Vector3(0, 0.6, 0)).distance_to(p) if p != Vector2.INF else 0.0
		if d < bd: bd = d; best = n
	if best != "" and (r.size() == 1 or bd < get_viewport().get_visible_rect().size.x * 0.34): _go(best)

func _dry() -> bool: return sea < pos.y - 0.05 and hstone < 0.1 and not down
func _hand_at(k: String) -> bool: return hw < 0.02 and absf(hu - (0.0 if k == "T" else 1.0)) < 0.002 and sea < hp.y - 0.35
func _dock(k: String) -> float: return v3(S.boat.jetty).y if k == "K" else _place(k).y      # (where the boat lies level with a place)
func _boat_at(k: String) -> bool: var d := by - _dock(k); return d > -0.35 and d < 0.95 and sea < _dock(k) - 0.05
func _place(n: String) -> Vector3: return hp if n == "palm" else (boat.position if n == "boat" else v3(S.nodes[n]))

# where one can walk now: the stair between landing and temple, her palm where it stands as stone, the boat where it lies level
func _links() -> Array:
	var o := []
	if sea < _place("L").y - 0.05: o.append(["L", "P"])
	for k in ["T", "L"]: if _hand_at(k): o.append([k, "palm"])
	for k in ["T", "L", "P", "K"]: if _boat_at(k): o.append([k, "boat"])
	return o

# each place she can reach -> the places she passes
func _reach() -> Dictionary:
	var out := {}; var q := [at]; var seen := {at: [at]}; var l := _links()
	while q.size() > 0:
		var u: String = q.pop_front()
		for e in l:
			for v in [e[1]] if e[0] == u else ([e[0]] if e[1] == u else []):
				if not seen.has(v): seen[v] = seen[u] + [v]; out[v] = seen[v]; q.append(v)
	return out

func _go(to: String) -> void:
	var r: Array = _reach()[to]; way = [pos]; way_i = 0; way_to = to; speed = 0.0
	for i in r.size() - 1:
		var a: String = r[i]; var b: String = r[i + 1]; var pts: Array = []
		if S.via.has(a + ">" + b): pts = S.via[a + ">" + b]
		elif S.via.has(b + ">" + a): pts = (S.via[b + ">" + a] as Array).duplicate(); pts.reverse()
		for p in pts: way.append(v3(p))
		way.append(_place(b))

# stills of chosen moments: LOOK='[{"n":"a","sea":20,"at":"start","hk":1,"hand":"feet","dry":9,"eye":"near"}]'
func _look() -> void:
	for c in JSON.parse_string(OS.get_environment("LOOK")):
		sea = c.sea; revealed = true; murk = float(c.get("murk", 0.0)); leg = int(c.get("leg", 0)); hu = float(c.get("u", 0.0)); at = c.get("at", "T"); hw = float(c.get("w", 0.0)); hstone = float(c.get("stone", 0.0)); down = c.get("down", false)
		hp = _hand_u(hu).lerp(_under_boat(), hw); by = clampf(sea + float(S.boat.free), _boat_floor(), float(S.boat.top)); _boat_tick(0.05); hp = _hand_u(hu).lerp(_under_boat(), hw); pos = _place(at); ledge.visible = leg < 2; now += 30.0; glow.position = v3(S.lights[leg]) + Vector3(0, 1.4, 0)
		for i in 64: cov[i] = now - clampf((S.h * i / 63.0 - sea) / float(c.get("fall", 8.0)), 0.0, 1.0) * float(c.get("dry", 9.0))
		hap.play("kneel" if down else "idle"); hap.seek(10.0 if down else 0.4, true); hap.pause(); _pose_arm(); _set_all(0.05)
		var e: Dictionary = S["eye_" + c.get("eye", "near")]; eye = v3(e.c); wide = e.h
		if c.get("eye", "near") == "near": eye.y = pos.y + float(e.up)
		if c.get("eye", "near") == "up": eye.y = _up_y()
		if c.get("eye", "near") == "low": eye.y = pos.y + float(S.eye_near.up) + float(e.up)
		_place_eye(); _hero_at(); pill.modulate.a = 0.0
		for i in 4: await get_tree().process_frame
		_shot(c.n)
	get_tree().quit()

func _set_all(m: float) -> void:
	for q in [stone_m, built_m, arm_m]: q.set_shader_parameter("sea", sea); q.set_shader_parameter("now", now); q.set_shader_parameter("cov", cov); q.set_shader_parameter("move", m); q.set_shader_parameter("murk", murk)
	sheet.position = Vector3(0, sea, 0); slice_cam.position.y = sea + 0.051
	var asp := get_viewport().get_visible_rect().size
	for q in [sea_m, sky_m]: q.set_shader_parameter("asp", asp.x / asp.y); q.set_shader_parameter("now", now)
	sea_m.set_shader_parameter("move", m); sea_m.set_shader_parameter("sea", sea); sea_m.set_shader_parameter("ring", ring)

func _hero_at() -> void:
	hero.global_transform = Transform3D(Basis(Vector3.UP, yaw - PI * 0.5 + float(S.hero_front)).scaled(Vector3.ONE * HERO_K), pos)
	hero_m.set_shader_parameter("sea", sea); hero_m.set_shader_parameter("stone_k", hstone); hero_m.set_shader_parameter("foot_y", pos.y); hero_m.set_shader_parameter("fade", hfade)

func _process(dt: float) -> void:
	if OS.get_environment("LOOK") != "": return
	dt = minf(dt, 0.25 if auto else 0.05); now += dt; idle += dt
	if auto: _autoplay(dt)
	var was := sea
	if not held:
		if absf(sv) > 0.05:
			var w := _level(); var s0 := sea; _pull(sv * dt)
			if w > -50.0 and (s0 - w) * (sea - w) < 0.0: sea = w; sv = 0.0        # (coasting, it stops where the boat lies level)
		sv *= exp(-dt * 6.0)
	mv = lerpf(mv, clampf(absf(sea - was) / dt / 14.0, 0.0, 1.0), 1.0 - exp(-dt * 6.0))
	if sea < S.revealed: revealed = true
	if sea < top_sea - 3.0 and not done: murk = move_toward(murk, 0.0, dt / 2.5)
	if not held and absf(sv) < 6.0 and not hold and way.is_empty(): _moor(dt)
	stuck = 0.0 if way.size() > 0 or hold else stuck + dt
	_hand_tick(dt); _boat_tick(dt); _small_tick(dt); _eye_tick(dt); _hints(dt)
	for i in 64:
		if S.h * i / 63.0 <= sea: cov[i] = now
	if OS.has_environment("TIDE_DBG") and Engine.get_process_frames() % 60 == 0: print("DBG ", snappedf(now, 0.1), " at ", at, " leg ", leg, " sea ", snappedf(sea, 0.01), " by ", snappedf(by, 0.01), " hu ", snappedf(hu, 0.01), " hw ", snappedf(hw, 0.01), " hold ", hold, " way ", way.size(), " down ", down, " stone ", snappedf(hstone, 0.01), " beat_t ", snappedf(beat_t, 0.1))
	ring.z += dt; _set_all(mv)

# where the boat lies level with the stone she would step from or onto, the water is slow under the thumb, and let go it settles
func _level() -> float:
	if leg == 0 or at == "palm": return -99.0
	var best := -99.0
	for k in (["T", "L", "P", "K"] if at == "boat" else [at]):
		if k == "T" and leg < 2: continue
		var w := _dock(k) - float(S.boat.free)
		if absf(sea - w) < absf(sea - best) and (by < sea + float(S.boat.free) + 0.3 or sea < w): best = w
	return best if best + float(S.boat.free) > _boat_floor() - 0.05 else -99.0

func _moor(dt: float) -> void:
	var w := _level(); if w < -50.0: return
	if absf(sea - w) < 1.7 and absf(sea - w) > 0.001: sv *= exp(-dt * 12.0); sea = move_toward(lerpf(sea, w, 1.0 - exp(-dt * 3.5)), w, dt * 0.2)

# THE HAND'S ONE RULE
func _hand_tick(dt: float) -> void:
	hand_alive = sea > hp.y + 0.25
	if not hand_alive or hold: return
	var was := hp; var to := hu; var tw := hw
	if at == "palm" and way.is_empty():
		if sea > hp.y + TALL + 0.1: to = maxf(hu, _u_of(sea - TALL))      # covered, she is lifted as high as the water goes
	elif at == "T" and revealed and sea > v3(S.hand.feet).y - 1.2: to = 0.0; tw = 0.0
	elif at == "L": to = _u_of(sea - 0.3); tw = 0.0
	elif at == "boat": to = _u_of(minf(sea - 0.3, sea + float(S.boat.free) - HULL)); tw = 1.0
	hu = move_toward(hu, to, dt * (0.53 if hu < 0.0 else LIFT / (v3(S.hand.top).y - v3(S.hand.feet).y))); hw = move_toward(hw, tw, dt * 1.5); hp = _hand_u(hu).lerp(_under_boat(), smoothstep(0.0, 1.0, hw))
	if at == "palm" and way.is_empty(): pos = hp
	if hp.distance_to(was) > 0.002:
		_pose_arm()
		if ring.z > 1.4: ring = Vector4(hp.x, hp.z, 0.0, 1.0)

func _under_boat() -> Vector3: var h := _hand_u(maxf(hu, 0.0)).y; var b := _moor_at(h + HULL); return Vector3(b.x + float(S.hand.under), h, b.z)

func _u_of(y: float) -> float: var a := v3(S.hand.feet).y; return clampf((y - a) / (v3(S.hand.top).y - a), 0.0, 1.0)

func _hand_u(u: float) -> Vector3:
	var a := v3(S.hand.feet); var out := v3(S.out)
	if u < 0.0:
		var j := smoothstep(0.0, 1.0, u + 1.0); return v3(S.hand.rest).lerp(a, j) + Vector3(0, -sin(j * PI) * 0.8, 0) + out * sin(j * PI) * 1.6
	var b := v3(S.hand.top); return Vector3(lerpf(a.x, b.x, smoothstep(0.0, 1.0, u)), lerpf(a.y, b.y, u), lerpf(a.z, b.z, u)) + out * sin(u * PI) * float(S.bulge)

func _small_tick(dt: float) -> void:
	var cover := sea > pos.y + 0.5 and at != "boat"
	hstone = move_toward(hstone, 1.0 if cover else 0.0, dt * (3.5 if cover else 0.9))
	if way.size() > 0:
		var tgt: Vector3 = way[way_i + 1]; var d := tgt - pos; var flat := Vector3(d.x, 0, d.z); var left := d.length()
		for i in range(way_i + 1, way.size() - 1): left += (way[i + 1] as Vector3).distance_to(way[i])
		speed = move_toward(speed, minf(2.3, 0.5 + left * 1.6), dt * 4.5)
		if flat.length() > 0.01: yaw = lerp_angle(yaw, atan2(flat.x, flat.z), 1.0 - exp(-dt * 9.0))
		var stp := speed * dt
		if d.length() <= stp:
			pos = tgt; way_i += 1
			if way_i >= way.size() - 1:
				way = []; at = way_to
				if at == ["P", "K", "T"][leg]: _light_goes()
		else: pos += d.normalized() * stp
		if hap.current_animation != "walk": hap.play("walk", 0.25)
		hap.speed_scale = speed / (0.81 * HERO_K)                 # (the planted foot stays where it stands: 0.81 of her height a second)
	else:
		if at == "boat": pos = boat.position
		var want := cover or (at == "palm" and sea > pos.y - 1.2)
		if want != down:
			down = want; hap.speed_scale = 1.0
			if down: hap.play("kneel", 0.3)
			else: hap.play_backwards("kneel", 0.1)
		elif not down and hap.current_animation != "idle" and not hap.is_playing(): hap.play("idle", 0.3)
		elif not down and hap.current_animation == "walk": hap.speed_scale = 1.0; hap.play("idle", 0.35)
		if cover: hap.speed_scale = 0.0 if hstone > 0.9 else 1.0
		elif hap.speed_scale == 0.0: hap.speed_scale = 1.0
	_hero_at()

func _eye_tick(dt: float) -> void:
	var c: Vector3; var h: float
	if not revealed:
		var k := smoothstep(S.crown - 1.0, S.crown - 12.0, sea); c = v3(S.eye_isle.c).lerp(v3(S.eye_all.c), k); h = lerpf(S.eye_isle.h, S.eye_all.h, k)
	else:
		var k := smoothstep(S.crown - 1.0, S.crown - 10.0, sea); c = v3(S.eye_near.c); c.y = pos.y + float(S.eye_near.up); h = S.eye_near.h
		if at == "palm": c.y += 1.0
		if leg == 0: var lo := smoothstep(20.0, 12.0, pos.y); c.x = lerpf(c.x, S.eye_low.c[0], lo); c.y += float(S.eye_low.up) * lo; h = lerpf(h, S.eye_low.h, lo)      # (low on her, the hand and the temple both in sight)
		if leg == 2: c.y = pos.y + lerpf(2.0, -4.0, smoothstep(18.0, 36.0, pos.y)); h = S.eye_near.h + 2.0
		if leg == 1: c = v3(S.eye_up.c); c.y = _up_y(); h = S.eye_up.h
		if hold: c.y = glow.position.y - 2.0; h = S.eye_up.h
		if done: var e := smoothstep(16.0, S.crown - 3.0, sea); c = v3(S.eye_all.c).lerp(v3(S.eye_isle.c), e); h = lerpf(S.eye_all.h, S.eye_isle.h, e)
		if held and at == "T" and hu < -0.99: c = c.lerp(v3(S.eye_all.c), 0.45); h = lerpf(h, S.eye_all.h, 0.45)
	var r := 1.0 - exp(-dt * (2.6 if held else 1.6)); eye = eye.lerp(c, r); wide = lerpf(wide, h, r); _place_eye()

func _up_y() -> float: return lerpf(pos.y + float(S.eye_up.up), v3(S.eye_isle.c).y - 5.0, smoothstep(29.0, 38.0, pos.y))

func _todo() -> Array:
	if done or hold or way.size() > 0: return []
	if not revealed: return ["down", "Drag down: the water falls"]
	if leg == 0:
		if at == "T":
			if hu < -0.001: return ["up", "Drag up: in the water she lives"]
			if _hand_at("T"): return ["tap", "Tap her hand", hp] if _dry() else []
			return ["down", "Her hand came to Ione. Drag down"]
		if at == "palm":
			if hu < 0.999: return ["up", "Drag up: her hand rises with the water"]
			if _hand_at("L") and sea < pos.y - 1.25: return ["tap", "Tap the temple", _place("P")] if _dry() else []
			return ["down", "Drag down: she is stone again"]
		return ["tap", "Tap the temple", _place("P")] if _dry() and _reach().has("P") else ["down", "Drag down"]
	if leg == 1:
		if at == "boat":
			if _boat_at("K"): return ["tap", "Tap the tree", _place("K")] if _dry() else []
			return ["up", "Drag up: the boat rises with the water"]
		if at == "P":
			if _boat_at("P"): return ["tap", "Tap the boat", boat.position] if _dry() else []
			return ["up", "Drag up: bring the boat to her"] if by < _place("P").y else ["down", "Drag down: bring the boat to her"]
		return ["tap", "Tap the temple", _place("P")] if _dry() and _reach().has("P") else ["down", "Drag down"]
	return _todo_down()

# the third is hers to find: it speaks only when she has stood long without a way, one thing at a time
func _todo_down() -> Array:
	if at == "K" and by > _dock("K") - 0.5 and stuck < 2.0: return []
	if stuck < (2.0 if auto or hurry else 26.0): return []
	var caught: bool = _boat_floor() > sea + float(S.boat.free) + 0.4 and hw > 0.45 and by < _boat_floor() + 0.3
	if at == "boat":
		if caught: return ["tap", "Her hand holds the boat. Step off", _place("L")]
		if by < _place("L").y - 0.5: return ["tap", "Tap the terrace", _place("T")] if _boat_at("T") and _dry() else ["down", "Drag down"]
		return ["down", "Drag down: the boat goes with the water"]
	if at == "K" or at == "P":
		if _dry() and at == "K" and _boat_at("K"): return ["tap", "Tap the boat", boat.position]
		if at == "P": return ["tap", "Tap the landing", _place("L")] if _dry() and _reach().has("L") else ["down", "Drag down"]
		return ["up", "Drag up"]
	if at == "L":
		if hw > 0.02: return ["up", "Drag up: her hand comes to Ione"]
		if _boat_at("L") and _dry(): return ["tap", "Tap the boat", boat.position]
		return ["down", "Drag down: bring the boat to her"] if by > _place("L").y else ["up", "Drag up: bring the boat to her"]
	return []

func _hints(dt: float) -> void:
	var d := _todo(); var key: String = d[1] if d.size() > 0 else ""
	if key != hint_key:
		print("TIDE hint ", d[0] if d.size() > 0 else "wait", " | ", key, " | ", (cam.unproject_position(d[2]) / get_viewport().get_visible_rect().size).snapped(Vector2.ONE * 0.001) if d.size() > 2 else Vector2.ZERO, " | sea ", snappedf(sea, 0.1))
	if key != hint_key: hint_key = key; hint_t = 0.0; if key != "": hint_l.text = key; goal_l.visible = revealed; pill.reset_size()
	hint_t += dt; var vp := get_viewport().get_visible_rect().size
	pill.modulate.a = move_toward(pill.modulate.a, 1.0 if key != "" and hint_t > 0.4 else 0.0, dt * 3.0); pill.position = Vector2((vp.x - pill.size.x) * 0.5, vp.y * 0.92 - pill.size.y)
	var a := 0.0; var p := Vector2(vp.x * 0.6, vp.y * 0.5); var tap: bool = d.size() > 0 and d[0] == "tap"
	if d.size() > 0 and not held and hint_t > 0.6:
		if tap:
			var c := fmod(hint_t - 0.6, 1.4) / 1.4; p = cam.unproject_position(d[2]); a = 1.0; p += Vector2(-60, 4 + 18.0 * (1.0 - (smoothstep(0.0, 0.35, c) - smoothstep(0.45, 0.8, c))))
		else:
			var c := fmod(hint_t - 0.6, 2.0) / 2.0; var s := 1.0 if d[0] == "down" else -1.0; a = clampf(c / 0.12, 0.0, 1.0) * clampf((1.0 - c) / 0.22, 0.0, 1.0); p = Vector2(vp.x * 0.62 - 60, vp.y * (0.50 - s * 0.14 + s * 0.28 * smoothstep(0.14, 0.74, c)))
	hand_t.position = p; hand_t.modulate.a = lerpf(hand_t.modulate.a, a, 1.0 - exp(-dt * 14.0))
	mark_k = move_toward(mark_k, 1.0 if tap else 0.0, dt * 2.5); (mark.material_override as StandardMaterial3D).albedo_color.a = mark_k * (0.75 + 0.2 * sin(now * 3.0))
	if tap: mark.position = (d[2] as Vector3) + Vector3(0, 0.1, 0)

# the light leaves the place she has reached and goes where she is to go now: past the great face to her head, then down again
func _light_goes() -> void:
	if leg == 2: _end(); return
	hold = true; held = false; sv = 0.0; await get_tree().create_timer(0.7).timeout
	var a := glow.position; var b := v3(S.lights[leg + 1]) + Vector3(0, 1.4, 0); var t := create_tween(); t.set_trans(Tween.TRANS_SINE); t.set_ease(Tween.EASE_IN_OUT)
	t.tween_method(func(k: float): glow.position = a.lerp(b, k) + (cb.x * 1.6 + v3(S.out) * 5.0) * sin(k * PI); built_m.set_shader_parameter("glow_at", glow.position), 0.0, 1.0, 3.6 if leg == 0 else 5.0)
	if leg == 1: _ledge_falls()
	await t.finished; await get_tree().create_timer(1.1).timeout
	leg += 1; hold = false; stuck = 0.0; murk = 0.0; goal_l.text = ["", "The light is on her head", "The light went down"][leg]; print("TIDE leg ", leg)

# as the light passes, the old ledge the boat lay on breaks off and sinks: from here the boat goes down as far as the water
func _ledge_falls() -> void:
	await get_tree().create_timer(1.6).timeout
	var t := create_tween(); t.set_parallel(true); t.set_trans(Tween.TRANS_QUAD); t.set_ease(Tween.EASE_IN); t.tween_property(ledge, "position", ledge.position + Vector3(-1.5, -34.0, 7.0), 4.2); t.tween_property(ledge, "rotation", Vector3(0.9, 0.3, 0.7), 4.2)
	await t.finished; ledge.visible = false

# back where she woke: she kneels, and the sea rises by itself till there is only an island in it
func _end() -> void:
	done = true; hold = true; goal_l.visible = false; print("TIDE end"); await get_tree().create_timer(1.6).timeout
	var t := create_tween(); t.set_trans(Tween.TRANS_SINE); t.set_ease(Tween.EASE_IN_OUT); t.tween_property(self, "sea", top_sea, 8.0); t.parallel().tween_property(self, "murk", 1.0, 3.5).set_delay(5.5); t.parallel().tween_property(glow, "scale", Vector3.ONE * 0.01, 6.0)
	t.tween_interval(1.6); t.tween_callback(func(): end_box.visible = true; end_box.modulate.a = 0.0); t.tween_property(end_box, "modulate:a", 1.0, 1.8)

# ---- the autoplay does only what the hints say
func _autoplay(dt: float) -> void:
	beat_t += dt; var d := _todo()
	if fmod(now, 1.5) < dt: _shot("t%05d" % int(now * 10.0))
	if done: if beat_t > 3.0 and end_box.modulate.a > 0.95: _shot("end"); get_tree().quit()
	if done: return
	if d.is_empty(): held = false; beat_t = 0.0; return
	if beat_t < 1.7: held = false; return
	if beat_t - dt < 1.7: beat += 1; print("TIDE beat ", beat, " ", d[0], " ", d[1], " sea ", snappedf(sea, 0.1), " hand ", hp.snapped(Vector3.ONE * 0.1))
	if d[0] == "tap": _tap(cam.unproject_position(d[2])); beat_t = 0.0
	else: held = true; _pull((-1.0 if d[0] == "down" else 1.0) * (11.0 if leg == 0 else 4.0) * dt)

func _shot(nm: String) -> void:
	if shot_dir == "": return
	get_viewport().get_texture().get_image().save_jpg(shot_dir + "/" + nm + ".jpg", 0.9)
