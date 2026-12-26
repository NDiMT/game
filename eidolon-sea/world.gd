extends Node3D
# THE SEA AND THE THUMB: what every level shares. The sea is the thumb's: up and down it goes where the finger takes it, at once, and stays where it is
# left; nothing ever stops it. A finger drawn sideways turns the eye round the place. A tap: Ione goes there, over whatever is open to her as the sea
# moves, and waits for what is not. A level (woman.gd, tower.gd) says what stands in the sea, what floats on it, and which ways there are.
# World: y up; the eye looks down 30 degrees, at home from the corner between x and z. `-- auto` plays a level; LOOK takes stills.

const INK := Color(0.36, 0.27, 0.42); const LIFT := 0.30; const WADE := 0.95; const STEP := 0.60; const SWIFT := 22.0
var rest := -5.7; var top := 7.9; var home_sea := -5.7; var home := ""; var size := 22.6; var isles := true; var mid := Vector2.ZERO      # how low and high the sea goes; where it returns to and where she comes out again when she is lost; the picture's height; the axis of what stands in it
var sea := -5.7; var sv := 0.0; var now := 0.0; var mv := 0.0; var want := -5.7; var stir := 0.0; var run := 0.0; var wet_y := -5.7; var flow := 0.0
var held := false; var mode := 0; var y0 := 0.0; var x0 := 0.0; var press_at := Vector2.ZERO; var moved := 0.0; var heard := 0.0; var pull := 0.0; var spin := 0.0; var quick := 0.0; var let_go := 9.0
var cam: Camera3D; var turn := 0.0; var tv := 0.0; var ty := 0.0; var zoom := 0.0; var px := 0.02; var mats := []; var sea_m: ShaderMaterial; var back_m: ShaderMaterial; var block: MeshInstance3D; var sea_sh := "sea"; var snap := true; var shy := 0.45; var eye_to := NAN; var ex := Vector2(0.70711, -0.70711); var ev := Vector2(0.70711, 0.70711)
var hero: Node3D; var hero_m: ShaderMaterial; var edge: ShaderMaterial; var body: RefCounted; var hk := 1.0; var at := ""; var pos := Vector3.ZERO; var yaw := 0.0; var speed := 0.0; var look := 0.0; var lean := 0.0; var axis := Vector3(0, 0, -1)
var way := false; var way_i := 0; var way_u := 0.0; var way_from := ""; var way_to := ""; var trip := []; var trip_t := 0.0; var hid := ""; var breath := 0.0
var done := false; var end_t := 0.0; var clear := 0.0; var idle := 0.0; var taught := {}; var ring := Vector4(0, 0, -1, 0); var poke := Vector3(0, 0, -1)
var lost := -1.0; var vel := Vector3.ZERO; var wet := -1.0; var drops := Vector4(0, 0, 0, -1); var deaths := 0; var gone := 0.0; var how := ""
var hold_s := 0.7; var ui: CanvasLayer; var title: Label; var line: Label; var white: ColorRect; var logo: Label; var mark: Control; var mark_k := 0.0; var mark_t := 0.0; var mark_what := ""; var line_k := 0.0; var line_to := ""; var hint := ""; var music: AudioStreamPlayer
var auto := false; var play := ""; var shot_dir := ""; var beat := 0; var beat_t := 0.0; var fr := []; var was := 0.0; var tq := 2.0; var fixed: bool = Engine.get_meta("pace_fixed", false); var qk: float = Engine.get_meta("pace", 1.0); var qp := 1.0

# ---- what a level says
func _build() -> void: pass                                                   # what stands in the sea
func _begin() -> void: pass
func place(_n: String) -> Vector3: return Vector3.ZERO                        # where a place is now
func spots() -> Array: return []                                             # the places a tap may mean
func nexts(_n: String) -> Array: return []                                   # the places a way leads to
func road(a: String, b: String) -> Array: return [place(a), place(b)]         # the way between two, read anew each moment: it goes with what floats
func hop(_a: String, _b: String) -> int: return -1                           # which stretch of it is a jump
func to_edge(a: String, b: String) -> bool: return hop(a, b) > 0              # may she go to its edge and wait there
func jumps(a: String, b: String, i: int) -> bool: return i == hop(a, b)
func hidden(_p: Vector3) -> bool: return false
func back_ok() -> bool: return true
func open(_a: String, _b: String) -> bool: return false                      # may she set out now
func shelter(_n: String) -> bool: return false                               # a door: the sea does not reach her there
func water(_p: Vector3) -> float: return sea                                  # how high the water stands at a place
func _carry(_dt: float) -> void: pass                                         # what floats follows the sea
func _under() -> String: return ""                                           # is what she stands on gone from under her
func _finish(_dt: float) -> void: pass
func _sea_end(_dt: float) -> void: pass
func _more() -> void: pass                                                    # the level's own part of what the shaders are told
func _next() -> Array: return ["", ""]                                       # what to do next: in words, as a mark
func _meets() -> Array: return []                                            # heights of the sea at which something floats level with where she stands
func _centre() -> float: return 0.35                                         # what the eye looks at, up the picture
func _face() -> float: return 0.8                                            # which way she looks as she stands
func _back_again() -> void: pass                                             # lost, and come out of her door again
func _pose(_q: Dictionary) -> void: pass                                     # for a still
func _other(_p: Vector2) -> bool: return false                                # a tap on something that is no place
func hides(_n: String) -> bool: return true                                   # a door she goes in at, out of sight
func _auto(_dt: float) -> void: pass
func sun_by() -> Vector3: return Vector3(-0.4, 7.6, -0.1)                     # the sun stands behind this

func mat(sh: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); for t in ["noise", "ball", "sky"]: m.set_shader_parameter(t + "_t", load("res://tex/%s.png" % t))
	mats.append(m); return m
func meshes(n: Node) -> Array: return n.find_children("*", "MeshInstance3D", true, false)
func model(file: String) -> Node3D: var st := GLTFState.new(); var doc := GLTFDocument.new(); doc.append_from_buffer(FileAccess.get_file_as_bytes(file), "", st); var b := doc.generate_scene(st); add_child(b); return b

func _ready() -> void:
	for k in ["auto", "sway", "fall", "drown", "monkey"]: if OS.get_cmdline_user_args().has(k): auto = true; play = k
	if _elsewhere(): return
	shot_dir = OS.get_environment("SHOT_DIR"); cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 170.0; add_child(cam); cam.current = true
	_build(); sea = home_sea; want = sea; wet_y = sea
	hero = (load("res://hero/ione.glb") as PackedScene).instantiate(); add_child(hero); hero_m = mat("hero"); edge = mat("edge"); hero_m.next_pass = edge; var box := AABB()
	for g in meshes(hero): g.material_override = hero_m; box = box.merge(g.get_aabb())
	hk = 1.36 / maxf(box.size.y, 0.1); body = preload("res://ione.gd").new(); body.make(hero, hk)
	_water(); _hud(); _carry(0.0); _begin(); pos = place(at); seen = pos; yaw = _face(); _eye(0.0)
	if not OS.has_feature("web"):
		music = AudioStreamPlayer.new(); music.stream = load("res://music/still_sea.ogg"); music.volume_db = -30.0; add_child(music)
		if OS.get_environment("NO_MUSIC") == "": music.play(); create_tween().tween_property(music, "volume_db", -5.0, 4.0)
	_layout(); _give(); print("SEA ready"); if OS.get_environment("LOOK") != "": _stills()

func _elsewhere() -> bool:                                                    # for the tests: an address ending in #2 begins at the second level, #2auto plays it by itself; on a desktop LEVEL=2
	if Engine.has_meta("begun"): play = Engine.get_meta("play", play); auto = play != ""; return false
	var h: String = str(JavaScriptBridge.eval("location.hash")) if OS.has_feature("web") else "#" + OS.get_environment("LEVEL"); Engine.set_meta("begun", true)
	if h.contains("auto"): Engine.set_meta("play", "auto"); play = "auto"; auto = true
	if h.contains("t"): var t := h.get_slice("t", h.get_slice_count("t") - 1).to_int(); if t > 0: Engine.set_meta("trial", t - 1)      # (#2t3: at its third puzzle)
	if not h.contains("2") or get_tree().current_scene != self or not ResourceLoader.exists("res://tower.tscn") or scene_file_path.ends_with("tower.tscn"): return false
	set_process(false); set_process_unhandled_input(false); get_tree().change_scene_to_file.call_deferred("res://tower.tscn"); return true

func _water() -> void:                                                        # one sheet of water, square to the eye: fine in the middle, where the small waves meet what stands there, wider and wider away; it runs off every screen
	var X := PackedFloat32Array(); var V := PackedFloat32Array(); var q := 0.0; var st := 0.34
	while q < 84.0: X.append(q); st *= 1.0 if q < 6.0 else 1.28; q += st
	X.append(84.0); for i in range(X.size() - 1, 0, -1): V.append(-X[i])
	V.append_array(X); var n := V.size(); var v := PackedVector3Array(); var ix := PackedInt32Array()
	for i in n: for j in n: v.append(Vector3(V[i], 0, V[j]))
	for i in n - 1: for j in n - 1: var a := i * n + j; if V[j] > -34.0: ix.append_array([a, a + n, a + 1, a + 1, a + n, a + n + 1])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	block = MeshInstance3D.new(); block.mesh = m; sea_m = mat(sea_sh); sea_m.set_shader_parameter("water_t", load("res://tex/water.png")); sea_m.set_shader_parameter("rip_t", Vector4.ONE * -99.0); sea_m.set_shader_parameter("rip_k", Vector4.ZERO); sea_m.set_shader_parameter("mid", mid); block.material_override = sea_m; block.custom_aabb = AABB(Vector3(-90, -2, -90), Vector3(180, 4, 180)); add_child(block)
	back_m = mat("back"); if isles: back_m.set_shader_parameter("isles_t", load("res://tex/isles.png"))
	var bq := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(80, 80); bq.mesh = qm; bq.material_override = back_m; cam.add_child(bq); bq.position = Vector3(0, 0, -160)

func _label(p: int, wgt: int) -> Label:
	var l := Label.new(); var f := FontVariation.new(); f.base_font = load("res://fonts/CormorantGaramond-Variable.ttf"); f.variation_opentype = {"wght": wgt}; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", p); l.add_theme_color_override("font_color", INK); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(l); return l
var reach := 0.21; var under: TextureRect; var dusk := 0.0                                        # a breath of deeper water at the foot, for the words, where a level is pale there: it goes with the sea alone, _deep (come and gone with each line, a quarter of the picture flashed)
func _hud() -> void:
	ui = CanvasLayer.new(); add_child(ui); title = _label(66, 520); title.modulate.a = 0.0; var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0.0, 0.16, 0.46, 1.0]); gr.colors = PackedColorArray([Color(0.09, 0.44, 0.62, 0.0), Color(0.09, 0.44, 0.62, 0.05), Color(0.09, 0.44, 0.62, 0.40), Color(0.09, 0.42, 0.60, 0.50)]); var gt := GradientTexture2D.new(); gt.gradient = gr; gt.fill_to = Vector2(0, 1); gt.width = 4; gt.height = 64
	under = TextureRect.new(); under.texture = gt; under.stretch_mode = TextureRect.STRETCH_SCALE; under.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; under.mouse_filter = Control.MOUSE_FILTER_IGNORE; under.modulate.a = 0.0; ui.add_child(under); line = _label(50, 680); line.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; line.add_theme_color_override("font_color", Color.WHITE); line.add_theme_color_override("font_shadow_color", Color(0.04, 0.20, 0.32, 0.50)); line.add_theme_constant_override("shadow_offset_x", 0); line.add_theme_constant_override("shadow_offset_y", 2); line.add_theme_constant_override("shadow_outline_size", 12); line.modulate.a = 0.0
	mark = Control.new(); mark.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(mark); mark.draw.connect(_draw_mark)
	white = ColorRect.new(); white.color = Color(1.0, 0.965, 0.93); white.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(white); logo = _label(92, 420); logo.text = "EIDOLON"; logo.modulate.a = 0.0
	create_tween().tween_property(white, "modulate:a", 0.0, 2.0).set_trans(Tween.TRANS_SINE); var t := create_tween(); t.tween_interval(1.1); t.tween_property(title, "modulate:a", 1.0, 1.3)
func view() -> Vector2: return get_viewport().get_visible_rect().size
func _layout() -> void:
	var s := view(); title.position = Vector2(0, s.y * lerpf(0.038, 0.016, smoothstep(0.48, 0.56, s.x / s.y))); title.size = Vector2(s.x, 90); line.position = Vector2(0, s.y * 0.905 - 60.0); line.size = Vector2(s.x, 118); under.position = Vector2(0, s.y * 0.75); under.size = Vector2(s.x, s.y * 0.25); white.size = s; logo.position = Vector2(0, s.y * 0.40); logo.size = Vector2(s.x, 120)

# ---- the eye: it goes round one still world. All that is far goes by with it as far things do, the sun and the moon in their places in the sky; the light goes round too (_light)
const GRIP := 5.0                                                              # the finger holds the world by its near side, so many metres before the axis: there a thing stays under the finger
const HEAVY := 1.0                                                            # let go, it glides on for about so long, slower and slower
var owed := 0.0; var g_from := 0.0; var g_way := 0.0; var g_v := 0.0; var g_t := -1.0; var g_T := 1.0; var g_to := NAN; var g_last := 0.0; var turning := false; var g_off := 0.0      # what of the finger's way the eye has still to go; a glide: from where, how far, how fast at first, its time; where it is g_to; where it was last
func _glide(to: float, v: float, T: float) -> void: g_from = turn; g_way = to - turn; g_v = v; g_T = T; g_t = 0.0      # one unbroken motion, with the speed it has now, to rest just there
func _turns(dt: float) -> void:
	if absf(turn - g_last) > 0.0001: g_t = -1.0; owed = 0.0                        # (someone else has set it)
	if mode == 2:
		var a := owed * (1.0 - exp(-dt * 34.0)); owed -= a; turn += a; tv = lerpf(tv, a / maxf(dt, 0.004), 1.0 - exp(-dt * 16.0)); g_t = -1.0; g_to = NAN; turning = true
	elif not is_nan(eye_to):                                                    # by itself: it sets out softly, takes its time by the way there is to go, and comes in softly
		if g_t < 0.0 or g_to != eye_to: g_to = eye_to; turning = false; owed = 0.0; _glide(eye_to, tv, clampf(0.9 + 0.95 * sqrt(absf(eye_to - turn)), 0.9, 2.6))
	elif turning:                                                               # let go: on where it was going, and near one of its four corners into that corner
		turning = false; g_to = NAN; var fast := clampf(tv, -9.0, 9.0); tv = clampf(tv, -4.5, 4.5); var to := turn + owed + tv * HEAVY / 2.3; owed = 0.0; var q := roundf(to / (PI * 0.5)) * PI * 0.5
		if snap: to = q if absf(tv) < 0.8 or (q - turn) / tv > 0.2 else q + signf(tv) * PI * 0.5      # (never one it is all but past, or it would have to stop short or come back: on to the next)
		_glide(to, fast, HEAVY if absf(fast) < 0.25 else clampf(2.3 * (to - turn) / fast, 0.46, 1.5))      # (from the finger's own speed, however quick: no jerk as it lifts)
	if g_t >= 0.0 and mode != 2:
		g_t = minf(g_t + dt, g_T); var u := g_t / g_T; var u2 := u * u; var u3 := u2 * u
		turn = g_from + g_way * u3 * (10.0 - 15.0 * u + 6.0 * u2) + g_v * g_T * (u - u3 * (6.0 - 8.0 * u + 3.0 * u2)); tv = g_way / g_T * 30.0 * u2 * (1.0 - u) * (1.0 - u) + g_v * (1.0 - u2 * (18.0 - 32.0 * u + 15.0 * u2))
		if u >= 1.0: g_t = -1.0; tv = 0.0; eye_to = NAN
	elif mode != 2: tv *= exp(-dt * 5.0)
	g_last = turn; g_off += (smoothstep(0.15, 1.7, absf(tv)) - g_off) * (1.0 - exp(-dt * (3.2 if absf(tv) > 0.4 else 2.2)))
func _eye(dt: float) -> void:
	_turns(dt)
	var s := view(); var asp := s.x / maxf(s.y, 1.0); var z := smoothstep(0.0, 1.0, zoom); var h := lerpf(maxf(size, 0.513 * size / asp), maxf(13.2, 8.0 / asp), z) * (1.0 + 0.03 * g_off); ty = 0.0
	var th := PI * 0.25 + turn + ty; var B := Basis(Vector3.UP, th) * Basis(Vector3.RIGHT, -PI / 6.0); cam.size = h; cam.global_transform = Transform3D(B, B.z * 75.0 + B.y * _centre()); ex = Vector2(cos(th), -sin(th)); ev = Vector2(sin(th), cos(th)); block.rotation.y = th
	px = h / maxf(s.y, 1.0) * (s.y / maxf(get_window().size.y, 1.0)); sea_m.set_shader_parameter("px_u", px); _far(h, asp, z); _light()
# what is far: a thing at such a distance goes by so many metres of the picture as the eye goes round
const R_SKY := 16.0; const R_BANK := 11.5
const FAR := Vector2(-0.5, 15.0)                                               # behind its axis the sea begins to be lost in the air, and is lost
func _far(h: float, asp: float, z: float) -> void:
	# the sun: whole, always clear of the sea. At home it stands behind what she climbs; as the sea comes up it goes up before it. Over against it in the sky, the moon. The sea is lost in the air on this side of both
	var k := maxf(h / 23.5, 1.0); var sky := R_SKY * k      # (seen from further off, the picture wider, the sky is no smaller: it is too far away)
	var by := sun_by(); var phi := turn + ty; var x := Vector2(by.x, by.z).dot(ex) + 0.58; var w := phi + x / sky; var a := wrapf(w, -PI, PI); var moon := absf(a) > PI * 0.5; if moon: a = wrapf(a + PI, -PI, PI)
	var over := -cam.global_transform.origin.dot(cam.global_basis.y); var r := lerpf(2.1, 1.55, z); var fl := 0.866 * sea + 0.5 * FAR.y * 0.80 + over; var y := by.y * 0.866 - 0.5 * Vector2(by.x, by.z).dot(ev) + over; var lo := fl + r + 0.25; y = lo + 0.5 * (y - lo + sqrt((y - lo) * (y - lo) + 0.5)); var hi := h * 0.5 - r - 0.3; y = hi - 0.5 * (hi - y + sqrt((hi - y) * (hi - y) + 0.1))
	var c := Vector2(0.5 + a * sky / (h * asp), 0.5 - y / h)
	for m in [back_m, sea_m]: m.set_shader_parameter("sun", c); m.set_shader_parameter("sun_r", r / (h * asp))
	back_m.set_shader_parameter("far_v", 0.5 - (0.866 * sea + 3.25 + over) / h); back_m.set_shader_parameter("u_h", h); sea_m.set_shader_parameter("far_l", FAR)
	if isles: var ik := k * r / 2.1; back_m.set_shader_parameter("isle", Vector2(ik, 0.35 + 0.11 * (sea - rest) + clampf(0.866 * sea + 3.25 + over + 4.8 * ik - 0.5 * h, 0.0, 3.0)))      # the far isles, as far as the sun: always so far beside it, no larger as the eye comes near. They drown a little as the sea comes up, their rocks first
	var night := 0.5 - 0.5 * cos(w)                                            # 0 toward the sun, 1 toward the moon
	tell = {"pan": Vector4(fposmod(0.5 - w / TAU, 1.0), fposmod(0.5 - w / TAU + now * 0.0004, 1.0), 1.0 / (TAU * sky), 1.0 / (TAU * R_BANK * k)), "hz_x": -fposmod(w, TAU) * R_SKY, "hz_k": 1.0 / k, "sky_k": k,
		"orb": Vector4(0.965, 0.968, 0.985, 0.20) if moon else Vector4(1.0, 0.95, 0.865, 0.24), "orb_l": Vector3(0.93, 0.945, 1.0) if moon else Vector3(1.0, 0.925, 0.83),
		"sea_c": Vector3(1, 1, 1).lerp(Vector3(0.94, 0.965, 1.03), night)}
var tell := {}
# where the light stands, by how far the eye has gone round (degrees; the angle to the right of the way to the eye; how fast it changes): with the world, but it hurries where it would fall straight from before or from behind,
# so at each corner it stands clearly to one side: on the right at home and with the sun away to the right, on the left toward the moon and with the sun away to the left
const SIDE := [[0, 82, -1.1], [90, 30, -0.6], [145, 2, -0.9], [180, -56, -1.0], [200, -64, -0.35], [255, -82, -0.7], [314, -180, -2.45], [360, -278, -1.1]]
func _light() -> void:
	var d := fposmod(rad_to_deg(turn + ty), 360.0); var i := 0
	while d > SIDE[i + 1][0]: i += 1
	var a: Array = SIDE[i]; var b: Array = SIDE[i + 1]; var L: float = b[0] - a[0]; var u: float = (d - a[0]) / L; var k := deg_to_rad(a[1] + (b[1] - a[1]) * u * u * (3.0 - 2.0 * u) + L * u * (1.0 - u) * (a[2] * (1.0 - u) - b[2] * u))
	var night := 0.5 - 0.5 * cos(turn); var n := absf(wrapf(deg_to_rad(d), -PI, PI)); tell.key = ex * sin(k) + ev * cos(k); tell.lit_c = Vector3.ONE.lerp(Vector3(1.02, 1.0, 0.955), night); tell.dim_c = Vector3.ONE.lerp(Vector3(0.93, 0.95, 1.05), night)
	tell.back_c = Vector3(0.05, 0.07, 0.11) * smoothstep(0.1, 0.9, -cos(k) + 0.45 * night)
	tell.side_k = smoothstep(0.12, 0.75, 0.5 - 0.5 * cos(turn - 0.6)); tell.moon_k = lerpf(0.35, 0.9, smoothstep(0.0, 0.95, -cos(k)))
	tell.ball_u = fposmod((deg_to_rad(d) + k - PI * 0.25 - deg_to_rad(37.0) * smoothstep(1.75, 0.0, n)) / TAU, 1.0)      # (her pictures were painted by a light that stands a little more before her)

# ---- the finger
const NONE := -(1 << 40)
var finger := NONE
func _notification(w: int) -> void:
	if (w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT) and held: finger = NONE; held = false; mode = 0
func _unhandled_input(e: InputEvent) -> void:                                 # (an iPhone's browser numbers its touches as it likes: the newest finger plays)
	if e is InputEventScreenTouch:
		if e.pressed:
			if held and moved >= 18.0 and now - heard < 0.3: return             # (a palm laid on the glass does not take the sea from the finger that moves it)
			finger = e.index; heard = now; _press(e.position)
		elif e.index == finger:
			finger = NONE
			if e.canceled: held = false; mode = 0
			else: _release(e.position)
	elif e is InputEventScreenDrag:
		if e.index != finger:
			if held and now - heard < 0.3: return
			finger = e.index; y0 = e.position.y; x0 = e.position.x; press_at = e.position
		heard = now; _drag(e.position)
	elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: pull += (0.02 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -0.02) * view().y
func _press(p: Vector2) -> void:
	if done:
		if end_t > 11.5: _on()
		return
	held = true; mode = 0; y0 = p.y; x0 = p.x; moved = 0.0; press_at = p; pull = 0.0
func _on() -> void: get_tree().reload_current_scene()
func _drag(p: Vector2) -> void:                                               # up and down the sea, sideways the eye: the first way the finger goes says which, for as long as it stays on the glass
	if done: return
	if not held: _press(p); return
	moved = maxf(moved, p.distance_to(press_at))
	if moved < 18.0: y0 = p.y; x0 = p.x; return
	if mode == 0: var d := (p - press_at).abs(); mode = 2 if d.x > d.y * 1.15 else 1
	idle = 0.0; if mode == 1: pull += y0 - p.y
	else: spin += p.x - x0; eye_to = NAN
	y0 = p.y; x0 = p.x
func _release(p: Vector2) -> void:
	if not held: return
	held = false; let_go = 0.0; mode = 0; if moved < 18.0: _tap(p)
func _tap(p: Vector2) -> void:
	if done or lost >= 0.0: return
	poke = Vector3(p.x, p.y, 0.0); var best := ""; var bd := 1e9; var k := view().y / cam.size
	if mark_k > 0.3 and mark_what.begins_with("tap ") and p.distance_to(cam.unproject_position(spot_of(mark_what.substr(4)))) < 1.1 * k: _marked(mark_what.substr(4)); return      # what the screen shows to touch is what is touched
	if _other(p): return
	for n in spots():
		if n == at and not way: continue
		for c in near(n):
			if hidden(c): continue
			var d := p.distance_to(cam.unproject_position(c))
			if d < bd: bd = d; best = n
	if bd > 2.2 * k or (best == at and not way): return
	call_to(best)
func _marked(n: String) -> void: call_to(n)
func near(n: String) -> Array: return [place(n) + Vector3(0, 0.5, 0)]           # the points by which a tap finds a place
func call_to(n: String) -> void:                                              # she sets out for it: over what is open, and waits where it is not yet
	hid = ""; taught[n] = true
	var on := route(way_from, n) if waits() else []
	if on.size() > 0 and on[0] == way_to: trip = on.slice(1); trip_t = 0.0; _asked(); return      # (a second tap on what she waits for: she goes on waiting)
	if waits() and back_ok(): _turn_back()
	trip = route(way_to if way else at, n); trip_t = 0.0; if not way and trip.size() > 0 and not open(at, trip[0]): look = 1.5
func route(a: String, b: String) -> Array:                                     # the shortest way, over ways open now if there is one, else over any
	for any in [false, true]:
		var f := {a: ""}; var q := [a]
		while q.size() > 0 and not f.has(b):
			var n: String = q.pop_front()
			for m in nexts(n):
				if not f.has(m) and (any or open(n, m)): f[m] = n; q.append(m)
		if f.has(b) and a != b:
			var r := []
			while b != a: r.push_front(b); b = f[b]
			return r
	return []

# ---- each moment
func _process(dt: float) -> void:
	_pace(dt * 1000.0); dt = minf(dt, 0.25); now += dt; idle += dt; let_go += dt; _layout(); if auto: _auto(dt)
	if spin != 0.0: owed -= spin * cam.size / view().y / GRIP; spin = 0.0
	_sea_moves(dt); _carry(dt); _finish(dt); _small(dt); _eye(dt); _teach(dt); block.position.y = sea
	if ring.z >= 0.0: ring.z = ring.z + dt if ring.z < 4.0 else -1.0
	if drops.w >= 0.0: drops.w = drops.w + dt if drops.w < 1.2 else -1.0
	_give()
func _sea_moves(dt: float) -> void:                                           # finger and sea are one: no spring, no stop. A slow finger moves it just as far as itself, a quick one twice as far
	var was_at := sea
	if done: _sea_end(dt); want = sea; pull = 0.0
	elif lost >= 0.0 and wet > 1.0: want = home_sea; pull = 0.0; sea = move_toward(sea, home_sea, dt * clampf(absf(sea - home_sea) * 4.5, 0.6, 15.0) * smoothstep(0.95, 1.25, wet))      # she is lost: the sea goes back to where it was
	else:
		if lost >= 0.0: pull = 0.0
		var f := pull / view().y; pull = 0.0; quick = lerpf(quick, absf(f) / maxf(dt, 0.004), 1.0 - exp(-dt * 20.0)); want = clampf(want + f * cam.size / 0.866 * lerpf(1.05, 2.1, smoothstep(0.22, 0.9, quick)), rest, top)
		if not held and let_go < 0.8 and lost < 0.0:                             # let go close to where something floats level with her, it comes to rest there
			for m in _meets():
				if absf(m - want) < 0.5: want = lerpf(want, m, 1.0 - exp(-dt * 5.0)); break
		sea += clampf((want - sea) * (1.0 - exp(-dt * SWIFT)), -45.0 * dt, 45.0 * dt)
	sv = (sea - was_at) / maxf(dt, 0.001); mv += (clampf(absf(sv) / 9.0, 0.0, 1.0) - mv) * minf(1.0, dt * 3.0)
	stir = maxf(minf(mv * 1.4, 1.0), stir - dt * 0.35); run += (clampf(sv / 5.0, -1.0, 1.0) - run) * minf(1.0, dt * 6.0); wet_y = maxf(sea, wet_y - (wet_y - sea + 0.556) * (1.0 - exp(-0.45 * dt))); flow = fmod(flow + dt * (0.5 + 0.45 * minf(wet_y - sea, 5.0)) * smoothstep(0.0, 0.3, wet_y - sea), 256.0)      # the way the sea goes; how high the stone is still wet from it: it dries from the top
func _give() -> void:
	for m in mats: m.set_shader_parameter("sea", sea); m.set_shader_parameter("now", now); m.set_shader_parameter("mv", mv); m.set_shader_parameter("wet_y", wet_y); m.set_shader_parameter("run", run); m.set_shader_parameter("ex", ex); m.set_shader_parameter("ev", ev)
	for k in tell: var v = tell[k]; for m in mats: m.set_shader_parameter(k, v)
	var rt: Vector4 = sea_m.get_shader_parameter("rip_t"); var ri := rt.max_axis_index(); if rt[ri] < now - 3.0 or rt[ri] > now: rt = Vector4(now - 0.3, now - 1.05, now - 1.8, now - 2.55); sea_m.set_shader_parameter("rip_t", rt); sea_m.set_shader_parameter("rip_k", Vector4.ONE * mv)      # (after a leap of time, as in a still: as if the sea had moved so all along)
	elif mv > 0.05 and now - rt[ri] > lerpf(1.5, 0.9, smoothstep(0.05, 0.5, mv)): var rk: Vector4 = sea_m.get_shader_parameter("rip_k"); ri = rt.min_axis_index(); rt[ri] = now; rk[ri] = smoothstep(0.03, 0.36, mv); sea_m.set_shader_parameter("rip_t", rt); sea_m.set_shader_parameter("rip_k", rk)      # a ring leaves what stands there now and again while the sea moves; none while it is still
	sea_m.set_shader_parameter("stir", stir); sea_m.set_shader_parameter("ring", ring); sea_m.set_shader_parameter("clear_k", clear); sea_m.set_shader_parameter("lostp", Vector4(seen.x, seen.y + 0.62, seen.z, gone if lost >= 0.0 and hero.visible and not froths else 0.0)); hero_m.set_shader_parameter("melt", gone if lost >= 0.0 and froths else 0.0); back_m.set_shader_parameter("warm", clear); _more()

# ---- what floats and hangs, as it is drawn: the rules have it just where the sea says; what is seen lives a few centimetres and degrees about that
func swell(p: Vector2) -> float: return (0.045 + 0.05 * mv) * (sin(p.x * 0.95 + now * 0.8) + 0.8 * sin(p.y * 1.25 - now * 0.65 + 1.3) + 0.5 * sin((p.x + p.y) * 0.55 + now * 0.45))      # the sea's own swell there: level() of common.gdshaderinc, to be kept the same
func heave(p: Vector2) -> Vector3:                                             # and how it slopes there: along x, its height, along z
	var a := p.x * 0.95 + now * 0.8; var b := p.y * 1.25 - now * 0.65 + 1.3; var c := (p.x + p.y) * 0.55 + now * 0.45; var k := 0.045 + 0.05 * mv; var m := 0.275 * cos(c)
	return Vector3(0.95 * cos(a) + m, sin(a) + 0.8 * sin(b) + 0.5 * sin(c), cos(b) + m) * k
class Ride:                                                                   # x: how it slopes along x, how far it stands from its height, how it slopes along z; s: how far aside it hangs; on: her weight on it, and where
	var x := Vector3.ZERO; var v := Vector3.ZERO; var s := Vector2.ZERO; var sv := Vector2.ZERO; var y := NAN; var vy := 0.0; var run := 0.0; var on := 0.0; var at := Vector2.ZERO
	func go(to: Vector3, f: float, z: float, dt: float) -> void: var h := dt * f * f; var q := 1.0 + 2.0 * dt * z * f; var d := 1.0 / (q + dt * h); var n := (x * q + v * dt + to * dt * h) * d; v = (v + (to - x) * h) * d; x = n
	func hang(to: Vector2, f: float, z: float, dt: float) -> void: var h := dt * f * f; var q := 1.0 + 2.0 * dt * z * f; var d := 1.0 / (q + dt * h); var n := (s * q + sv * dt + to * dt * h) * d; sv = (sv + (to - s) * h) * d; s = n
	func moved(ny: float, dt: float) -> float:                                   # its height now; what comes back is how suddenly it was set going or stopped
		if is_nan(y) or dt <= 0.0: y = ny; return 0.0
		var n := clampf((ny - y) / dt, -12.0, 12.0) if absf(ny - y) < 3.0 else 0.0; var j := n - vy; y = ny; vy = n; run += (clampf(vy / 5.0, -1.0, 1.0) - run) * (1.0 - exp(-dt * 7.0)); return j
	func hit(p: Vector2, k: float) -> void: v += Vector3(p.x * 0.55, -0.30, p.y * 0.55) * k      # she comes down on it, p from its middle
	func tilt() -> Basis: var a := Vector3(-x.z, 0, x.x); return Basis(a.normalized(), minf(a.length(), 0.07)) if a.length() > 0.00001 else Basis()
	func over(p: Vector2) -> float: return x.y + x.x * p.x + x.z * p.y
static func smin(a: float, c: float, k: float) -> float: return 0.5 * (a + c - sqrt((a - c) * (a - c) + k * k))
func soft(a: float, lo: float, hi: float) -> float: return -smin(-smin(a, hi, 0.13), -lo, 0.13) - clampf(a, lo, hi)      # it comes to the end of its way softly, not dead

# ---- Ione. `pos` is what the rules read: she goes along the straight stretches of the way. What is seen of her, `seen`, rounds its corners, and rides what she stands on; her body is ione.gd's
const NOWHERE := Vector3(0, -999, 0)
var seen := Vector3.ZERO; var tail := []; var spare := 0.0; var trod := Vector3.ZERO; var was_y := 0.0; var rise := 0.0; var rise_on := false; var yv := 0.0; var leap_y := 0.0; var bears := ""; var here := 1.0; var on_way := 0.0; var off := Vector3.ZERO; var laid := Vector3.RIGHT; var from_run := false; var froths := false; var busy := 0.0; var aside := Vector3.ZERO; var stepped := Vector3.ZERO      # (busy: she does something where she stands, and goes on only after; aside: a step she takes for it; froths: where there is a wall or a deck behind her in the water she goes to foam, not into the open sea's own colour; off: which way she fell; laid: the axis about which the water lays her back, seen from the eye)
func bearer(_a: String, _b: String, _i: int) -> String: return ""              # what the i-th point of a road lies on, if it floats or hangs
func rests(_n: String) -> String: return ""                                    # and what a place lies on
func ride(_m: String, _p: Vector3) -> Vector3: return Vector3.ZERO              # how far a point on it is seen from where the rules have it
func slopes(_m: String) -> Vector2: return Vector2.ZERO                       # how it slopes now
func alight(_m: String, _p: Vector3, _k: float) -> void: pass                   # she comes down on it
func thinks() -> Vector3: return NOWHERE                                       # what she looks at, now and then, as she stands
func dark() -> Color: return Color(0.33, 0.24, 0.38)                           # the colour of the doorway she comes out of
func _go(a: String, b: String) -> void: way = true; way_from = a; way_to = b; way_i = 0; way_u = 0.0; idle = 0.0
func _door_by(n: String) -> String:                                           # a door she can reach from here at once
	for m in nexts(n):
		if shelter(m) and open(n, m): return m
	return ""
func waits() -> bool: return way and way_u == 0.0 and jumps(way_from, way_to, way_i) and not open(way_from, way_to)      # she stands at the edge, ready, till what she is to step onto comes
func _turn_back() -> void: var n := way_from; way_from = way_to; way_to = n; way_i = road(way_from, way_to).size() - 1 - way_i; way_u = 0.0; tail = []
func _line(r: Array) -> Array:                                                 # the way with what lies before and after it, if she passes through: [points, the number of the first of r, does she stop at its end, does she leap from it]
	var e := r.duplicate(); var o := 0; var stop := true; var hops := false
	if tail.size() > 0: e = tail + e; o = tail.size()
	for k in range(way_i + 1, r.size() - 1):
		if jumps(way_from, way_to, k): return [e.slice(0, k + o + 1), o, not open(way_from, way_to), open(way_from, way_to)]
	if trip.size() > 0 and trip[0] != way_to and open(way_to, trip[0]):
		var f := way_to; stop = false; var far := 0.0
		for g in trip:
			if far > 1.2: break
			if g == f or not open(f, g): stop = true; break
			var n := road(f, g); var f0 := f; f = g; stop = true
			for k in n.size() - 1:
				if jumps(f0, g, k): far = 9.0; stop = false; hops = true; break
				far += n[k].distance_to(n[k + 1]); e.append(n[k + 1])
	return [e, o, stop, hops]
func _left(e: Array, i: int, p: Vector3) -> float:                              # how far it is along it to its end
	var l: float = p.distance_to(e[i + 1]); for k in range(i + 1, e.size() - 1): l += e[k].distance_to(e[k + 1])
	return l
static func _along(e: Array, i: int, p: Vector3, d: float) -> Vector3:         # the point a way further (d) along it than p, which lies on its stretch i
	while d >= 0.0:
		var l: float = p.distance_to(e[i + 1]); if d <= l or i + 2 >= e.size(): return p.move_toward(e[i + 1], d)
		d -= l; i += 1; p = e[i]
	d = -d
	while true:
		var l: float = p.distance_to(e[i]); if d <= l or i == 0: return p.move_toward(e[i], d)
		d -= l; p = e[i]; i -= 1
	return p
func _small(dt: float) -> void:
	if lost >= 0.0: _lost(dt); return
	var deep := water(pos) - pos.y; trip_t += dt; var was_yaw := yaw; var facing := yaw; var keen := 6.0; var climb := 0.0; body.air = -1.0
	if waits() and back_ok() and (trip_t > 9.0 or (deep > shy and _door_by(way_from) != "")): trip = []; _turn_back()
	if not way and not done and at != "in":
		var d := _door_by(at)
		if deep > shy and not shelter(at) and d != "": hid = at; trip = []; _go(at, d)      # the sea comes: she goes in at the door
		elif hid != "" and water(place(hid)) < place(hid).y + 0.2 and open(at, hid): trip = [hid]; hid = ""      # and comes out again when it has gone
		if not way and trip.size() > 0 and busy <= 0.0:
			if trip[0] == at: trip.pop_front()
			elif open(at, trip[0]) or to_edge(at, trip[0]): _go(at, trip.pop_front())
			elif trip_t > 9.0: trip = []
	if way:
		var r := road(way_from, way_to); var wait := waits(); var leaps := jumps(way_from, way_to, way_i); var a: Vector3 = r[way_i]; var b: Vector3 = r[way_i + 1]; var d := b - a; var len := maxf(d.length(), 0.01); var flat := Vector2(d.x, d.z).length(); var u := clampf(way_u, 0.0, 1.0)
		pos = a.lerp(b, u); facing = atan2(d.x, d.z) if flat > 0.02 else yaw; keen = 12.0; bears = bearer(way_from, way_to, way_i if u < 0.5 else way_i + 1); body.ahead = 9.0
		if wait: speed = move_toward(speed, 0.0, dt * 9.0); on_way = 0.0; tail = []
		elif leaps:                                                                # a small gathering, a true arc, and down on it wherever it has gone meanwhile
			var air := clampf(flat / 2.1, 0.30, 0.56); if way_u == 0.0: leap_y = a.y; body.leap(); from_run = speed > 0.7
			var gather := 0.09 if from_run else 0.15; var g := gather / (air + gather)
			way_u += dt / (air + gather); u = clampf(way_u, 0.0, 1.0); var f := clampf((u - g) / (1.0 - g), 0.0, 1.0)
			if f <= 0.0: leap_y = a.y; body.fear = 0.0; body.knees = lerpf(body.knees, 0.075, 1.0 - exp(-dt * 22.0)); body.kv = 0.0
			else: body.air = f
			var h := 0.15 + 0.10 * minf(flat, 1.5) + 0.25 * absf(b.y - leap_y); pos = a.lerp(b, 0.10 * (u / g if from_run else smoothstep(0.0, 1.0, u / g)) if f <= 0.0 else 0.10 + 0.90 * f)
			pos.y = a.y if f <= 0.0 else maxf(lerpf(leap_y, b.y, f), b.y - 1.2 * (1.0 - f)) + 4.0 * h * f * (1.0 - f); speed = lerpf(speed, flat / air, 1.0 - exp(-dt * 9.0)); seen = pos + ride(bearer(way_from, way_to, way_i), pos).lerp(ride(bearer(way_from, way_to, way_i + 1), pos), f); bears = "" if f > 0.0 else bears; tail = []; on_way = 0.0
		else:
			var q := _line(r); var e: Array = q[0]; var i: int = way_i + q[1]; var rush := maxf(_pace_of(way_to, way_i), 3.4 if deep > shy and not shelter(way_to) and hid == "" else 0.0); var left := _left(e, i, pos); body.ahead = left if q[2] else 9.0
			var off := absf(angle_difference(yaw, facing)); var go := rush * (1.0 - 0.85 * smoothstep(0.6, 2.0, off)) if rush < 3.0 else rush      # turned the other way, she turns first
			if hid == "" and q[2] and rush < 3.0: go = minf(go, sqrt(2.0 * 5.5 * left) + 0.18)                  # and stops softly
			if q[3] and rush < 3.0 and left < 0.28: go = minf(go, lerpf(1.1, rush, left / 0.28)); body.knees = lerpf(body.knees, 0.045, 1.0 - exp(-dt * 14.0)); body.kv = 0.0      # her last step before a leap is shorter and lower
			speed = move_toward(speed, go, dt * (12.0 if go < speed else maxf(6.0, rush * 2.6))); var m := speed * dt; way_u += (m + spare) / len; spare = 0.0; u = clampf(way_u, 0.0, 1.0); pos = a.lerp(b, u); on_way += m; if rush < 5.0: body.ground(m)
			# the corners rounded: the mean of the way a little before and after her, less of it near where she sets out, leaps or stops
			left = _left(e, i, pos); var c := minf(minf(0.36, on_way), left); var x := (way_u - u) * len; seen = Vector3.ZERO; for k in 7: seen += _along(e, i, pos, x + c * (k - 3) / 3.5) * (4 - absi(k - 3)) / 16.0
			var on := _along(e, i, pos, minf(0.22, left)) - _along(e, i, pos, -minf(0.12, on_way)); var ol := Vector2(on.x, on.z).length(); if ol > 0.03: facing = atan2(on.x, on.z); climb = clampf(on.y / ol, -1.2, 1.2)
			seen += ride(bearer(way_from, way_to, way_i), seen).lerp(ride(bearer(way_from, way_to, way_i + 1), seen), u)
		if wait: seen = pos + ride(bears, pos)
		if way_u >= 1.0:
			if leaps: _alight(b, bearer(way_from, way_to, way_i + 1), Vector3(d.x, 0, d.z) / maxf(flat, 0.01))
			way_i += 1; var more := (way_u - 1.0) * len; way_u = 0.0
			if way_i >= r.size() - 1: tail = [] if leaps else (tail + r.slice(0, -1)).slice(-4); spare = more if not leaps else 0.0; way = false; at = way_to; idle = 0.0; pos = place(at); print("SEA at %s" % at); _came(at)
			elif not leaps and not jumps(way_from, way_to, way_i): way_u = clampf(more / maxf(b.distance_to(r[way_i + 1]), 0.01), 0.0, 0.9)
	else:
		var st := (aside - stepped).length(); stepped = aside; if st > 0.001: body.ground(st)
		pos = place(at); bears = rests(at); seen = pos + ride(bears, pos) + aside; speed = st / maxf(dt, 0.004); on_way = 0.0; tail = []; spare = 0.0
		look = maxf(0.0, look - dt); facing = _face() + 0.5 * sin(now * 9.0) * clampf(look - 1.0, 0.0, 0.5); keen = 3.6 if busy <= 0.0 else 9.0
	# she turns as one with weight does: into it and out of it, never at once
	var ho := dt * keen * keen; var hq := 1.0 + 2.0 * dt * keen; var hd := 1.0 / (hq + dt * ho); var dy := angle_difference(yaw, facing); yv = clampf((yv + dy * ho) * hd, -8.0, 8.0); yaw = wrapf(yaw + yv * dt, -PI, PI)
	_look(facing); body.speed = speed; body.turning = angle_difference(was_yaw, yaw) / maxf(dt, 0.004); body.fear = 0.0; body.fall = 0.0; body.sink = 0.0
	var u2 := "" if done or at == "in" else _under(); var bs := seen - ride(bears, pos); body.moved = bs - trod if bears == "" else Vector3(bs.x - trod.x, 0.0, bs.z - trod.z); trod = bs; body.climb = climb; body.rock = slopes(bears) if not way else Vector2.ZERO
	var vy := (seen.y - was_y) / maxf(dt, 0.004); if not way and rise_on: body.kv += clampf((vy - rise) * 0.045, -0.12, 0.22)      # what bears her starts up or stops: her knees take it
	rise = vy; rise_on = not way; was_y = seen.y; _stand(); body.pose(dt); if done or at == "in": return
	var safe := shelter(way_to) if way else shelter(at); breath = breath + dt if deep > WADE + 0.03 and not safe and body.air < 0.0 else maxf(0.0, breath - 2.0 * dt)
	var din := 0.0; for n in [way_from, way_to] if way else [at]: if shelter(n) and hides(n): var p := place(n); din = maxf(din, 1.0 - smoothstep(0.12, 0.62, Vector2(p.x - seen.x, p.z - seen.z).length()))      # she comes out of a doorway's dark and goes into it, never through a wall
	here = move_toward(here, 1.0 - din, dt * 4.0); hero.visible = here > 0.02; hero_m.set_shader_parameter("dim", Vector4(dark().r, dark().g, dark().b, 1.0 - smoothstep(0.0, 1.0, here))); var gl: Variant = hero_m.get_shader_parameter("glow"); edge.set_shader_parameter("k", 0.0 if lost >= 0.0 else smoothstep(0.4, 1.0, here) * smoothstep(0.5, 0.0, gl if gl else 0.0))      # (glow: she goes into the gate's light)
	if u2 != "": _lose(u2, Vector3(sin(yaw), 0, cos(yaw)))
	elif breath > hold_s: _lose("drown", Vector3(pos.x - mid.x, 0, pos.z - mid.y).normalized())
func _alight(p: Vector3, m: String, d: Vector3) -> void:                        # she comes down: her knees give, and so does what she comes down on; the sea makes a ring about it
	body.land(1.15); speed = minf(speed, 0.85); on_way = 0.0
	if m != "": alight(m, p - d * 0.25, 1.0); if ring.z < 0.0 or ring.z > 1.0: ring = Vector4(p.x, p.z, 0.0, 0.25)
func _look(facing: float) -> void:                                             # her head goes first where she is going; standing, she looks now and then at what she thinks of
	var g := Vector2(clampf(angle_difference(yaw, facing) * 0.9, -0.9, 0.9), 0.0); var p := thinks()
	if not way and p != NOWHERE: var d := p - seen - Vector3(0, 1.2, 0); var k := smoothstep(-0.25, 0.35, sin(now * 0.62 + 0.4)); var s := angle_difference(yaw, atan2(d.x, d.z)); if absf(s) < 2.0: g = g.lerp(Vector2(clampf(s, -1.05, 1.05), clampf(atan2(d.y, Vector2(d.x, d.z).length()), -0.55, 0.65)), k)
	body.gaze = g
func _pace_of(to: String, _i: int) -> float: return 1.75 if hid == "" else 3.4 if shelter(to) else 1.75
func _came(_n: String) -> void: pass
func _stand() -> void:
	var c := Vector3(0, 0.62, 0) * clampf(lost, 0.0, 1.0); var q := Basis(axis, lean); hero.global_transform = Transform3D(q * Basis(Vector3.UP, yaw - PI * 0.5).scaled(Vector3.ONE * hk), seen + c - q * c)

func _lose(k: String, d: Vector3) -> void:                                    # she is lost: she falls, the sea takes her
	edge.set_shader_parameter("k", 0.0); how = k; lost = 0.0; wet = 0.0 if k == "drown" else -1.0; mode = 0; trip = []; hid = ""; breath = 0.0; want = sea; way = false; deaths += 1; axis = Vector3.UP.cross(d).normalized(); pos = seen; var e := cam.global_transform.basis.z; e.y = 0.0; laid = (axis - e.normalized() * (2.2 if d.dot(cam.global_transform.basis.x) > 0.0 else -2.2)).normalized(); off = (d * 0.6 + Vector3(pos.x - mid.x, 0, pos.z - mid.y).normalized()).normalized(); tail = []; body.air = -1.0; body.speed = 0.0; body.turning = 0.0; body.gaze = Vector2(0, 0.25); yv = 0.0
	vel = d * 0.75 + Vector3(0, 0.55, 0) if k != "drown" else d * 0.25; print("SEA lost %s" % k); if k == "drown": ring = Vector4(pos.x, pos.z, 0.0, 0.5)
func _lost(dt: float) -> void:                                                 # her feet go from under her, she falls with her arms open, leaning back; the water takes her speed, then she sinks slowly, laid back in it, and is gone
	lost += dt; if wet >= 0.0: wet += dt
	if lost > 3.0 and wet < 0.0: wet = 0.3; vel = Vector3.ZERO                 # (fallen on dry stone, the sea is not under her)
	var d := off; var dr := how == "drown"
	if wet < 1.1:
		if wet < 0.0 and sea > pos.y + 0.18 and vel.y < 0.0: wet = 0.0; ring = Vector4(pos.x, pos.z, 0.0, 0.5); drops = Vector4(pos.x, sea, pos.z, 0.0)
		if wet >= 0.0: vel = vel.lerp(d * 0.35 + Vector3(0, 0.55, 0) if dr and wet < 0.35 else d * 0.55 + Vector3(0, -1.05 if d != Vector3.ZERO else 0.1, 0), 1.0 - exp(-dt * (5.0 if dr else 6.5)))
		else: vel.y -= 8.0 * dt
		pos += vel * dt; seen = pos; if wet >= 0.0: axis = axis.lerp(laid, 1.0 - exp(-dt * 5.0)).normalized()
		lean = lerpf(lean, -1.05 if wet >= 0.0 else -0.30, 1.0 - exp(-dt * (2.4 if wet >= 0.0 else 4.0))); gone = smoothstep(0.35, 1.05, wet)
		body.fear = 0.0; body.fall = smoothstep(0.0, 0.30 if not dr else 0.55, lost); body.sink = smoothstep(0.0, 0.8, wet); _stand(); body.pose(dt)
	else:
		hero.visible = false
		if absf(sea - home_sea) < 0.25: lost = -1.0; wet = -1.0; gone = 0.0; lean = 0.0; hero.visible = true; at = home; pos = place(home); seen = pos; want = home_sea; speed = 0.0; here = 0.0; body.fall = 0.0; body.knees = 0.0; body.kv = 0.0; body.gz = Vector2.ZERO; body.held = [false, false]; body.slack = [Vector3.ZERO, Vector3.ZERO]; trod = pos; was_y = pos.y; body.sink = 0.0; body.fear = 0.0; body.w = 0.0; _back_again(); body.pose(0.01); _stand(); hero.visible = false; print("SEA again")

# ---- what to do next, shown only while it is new or she waits
func _deep() -> float: return 0.0 if done else dusk * (1.0 - smoothstep(0.62, 0.90, 0.5 + (cam.position.dot(cam.global_basis.y) - sea * 0.866) / cam.size))      # the deeper water at the foot goes with the sea, never with the words, and never lies on dry stone
var dried := 0.0
func _dry() -> void:                                                          # over dry pale stone the words' own shadow is deeper and wider
	var q := snappedf(1.0 - under.modulate.a / dusk, 0.1) if dusk > 0.0 and not done else 0.0; if q == dried: return
	dried = q; line.add_theme_color_override("font_shadow_color", Color(0.04, 0.20, 0.32, 0.50).lerp(Color(0.20, 0.16, 0.36, 0.72), q)); line.add_theme_constant_override("shadow_outline_size", roundi(lerpf(12.0, 20.0, q)))
func _teach(dt: float) -> void:
	var say := ""; var mk := ""; var s := view()
	if done: say = again if end_t > 11.5 else ""
	elif lost >= 0.0: say = _why()
	elif (not way or waits()) and lost < 0.0 and now > 2.4: var n := _next(); say = n[0]; mk = n[1]
	if say + mk != hint: hint = say + mk; var p2 := cam.unproject_position(spot_of(mk.substr(4))) / s if mk.begins_with("tap") else Vector2.ZERO; print("SEA hint %s | %s | %.3f %.3f | sea %.1f" % [mk if mk != "" else "-", say, p2.x, p2.y, sea])
	if say != line_to:
		line_k = move_toward(line_k, 0.0, dt * 6.0)
		if line_k <= 0.0: line_to = say; line.text = say
	else: line_k = move_toward(line_k, 1.0 if say != "" else 0.0, dt * 2.4)
	line.modulate.a = line_k; under.modulate.a = _deep(); line.add_theme_color_override("font_color", INK if done else Color.WHITE); _dry()
	mark_k = move_toward(mark_k, 1.0 if mk != "" else 0.0, dt * 2.6)
	if mk != "" and mark_what != mk:
		if mark_what.begins_with("tap ") and mark_k > 0.05: left = mark_k; left_at = spot_of(mark_what.substr(4))
		mark_t = 0.0; mark_what = mk
	if poke.z >= 0.0: poke.z = poke.z + dt if poke.z < 0.5 else -1.0
	mark_t += dt; mark.queue_redraw()

var again := "Again"
func _why() -> String: return ""                                            # what took her
func _asked() -> void: pass                                                  # she is sent again where she already waits to go
func spot_of(n: String) -> Vector3: return place(n) + Vector3(0, 0.12, 0)      # where a mark for it is drawn
func sight(_n: String) -> float: return 1.0                                   # and how much of it
# the marks breathe, they never blink: each comes up out of nothing, sends one ring off quick and then ever slower, and rests before the next
var ask := 0.0; var ask_at := Vector3.ZERO; var left_at := Vector3.ZERO; var left := 0.0      # the ring where she waits to go; the mark that has just been done with, going out where it was
func _disc(p: Vector3, flat: float, t: float, k: float) -> void:
	if k <= 0.01: return
	var c := Color(1, 1, 1); var f := fmod(t, 2.6); var u := clampf((f - 0.35) / 1.75, 0.0, 1.0); var e := 1.0 - pow(1.0 - u, 3.0); var up := smoothstep(0.0, 0.45, t); var b := sin(PI * clampf(f / 0.7, 0.0, 1.0))      # it swells a little, and the ring goes off as it sinks back
	mark.draw_set_transform(cam.unproject_position(p), 0.0, Vector2(1.0, flat)); if u > 0.0: mark.draw_arc(Vector2.ZERO, lerpf(17.0, 68.0, e), 0.0, TAU, 56, Color(c, 0.9 * (1.0 - smoothstep(0.25, 1.0, u)) * k), lerpf(5.5, 2.5, e), true)
	mark.draw_circle(Vector2.ZERO, 17.0 * (up * (1.0 + 0.25 * sin(PI * up)) + 0.10 * b) * (0.6 + 0.4 * k), Color(c, 0.78 * k), true, -1.0, true); mark.draw_set_transform(Vector2.ZERO)
func _draw_mark() -> void:
	var s := view(); var c := Color(1, 1, 1); var dt := minf(get_process_delta_time(), 0.1)
	if breath > 0.05 and lost < 0.0:                                           # the sea stands over her: how long she can still hold out
		var hp := cam.unproject_position(seen + Vector3(0, 0.7, 0)); mark.draw_arc(hp, lerpf(52.0, 46.0, smoothstep(0.05, 0.2, breath)), -PI * 0.5, -PI * 0.5 + TAU * (1.0 - breath / hold_s), 48, Color(0.95, 0.27, 0.17, smoothstep(0.05, 0.15, breath)), 6.0, true)
	if drops.w >= 0.0:                                                          # the drops she throws up as the sea takes her
		var o := cam.unproject_position(Vector3(drops.x, drops.y, drops.z)); var k := s.y / cam.size; var t := drops.w
		for i in 11: var h := fposmod(sin(i * 12.9) * 43.7, 1.0); var ang := i * 2.399; var v := Vector2(cos(ang) * (0.7 + 0.9 * h), -(2.6 + 2.2 * h)); var q := Vector2(cos(ang) * 0.2, 0) + v * t + Vector2(0, 5.2 * t * t); if q.y < 0.25 * absf(sin(ang)): mark.draw_circle(o + q * k, k * (0.035 + 0.04 * h) * (1.0 - 0.5 * t), Color(c, 0.9 * (1.0 - smoothstep(0.55, 1.1, t))), true, -1.0, true)
	if poke.z >= 0.0: var u := 1.0 - pow(1.0 - poke.z / 0.5, 2.6); mark.draw_arc(Vector2(poke.x, poke.y), lerpf(10.0, 46.0, u), 0.0, TAU, 40, Color(c, 0.8 * (1.0 - u)), lerpf(4.0, 1.5, u), true)
	var aim: String = trip[-1] if trip.size() > 0 else way_to; var on := ((trip.size() > 0 and not way) or waits()) and lost < 0.0 and not (mark_k > 0.1 and mark_what.ends_with(aim)); if on: ask_at = place(aim) + Vector3(0, 0.12, 0)      # where she waits to go
	ask = move_toward(ask, 1.0 if on else 0.0, dt * 3.5); if ask > 0.0: mark.draw_set_transform(cam.unproject_position(ask_at), 0.0, Vector2(1.0, 0.5)); mark.draw_arc(Vector2.ZERO, lerpf(14.0, 27.0, smoothstep(0.0, 1.0, ask)) + 2.5 * sin(now * 2.2), 0.0, TAU, 40, Color(c, 0.55 * ask), 3.0, true); mark.draw_set_transform(Vector2.ZERO)
	left = move_toward(left, 0.0, dt * 4.0); if left > 0.0: _disc(left_at, 0.5, 2.5, smoothstep(0.0, 1.0, left))
	if mark_k <= 0.0: return
	var kk := smoothstep(0.0, 1.0, mark_k)
	if mark_what in ["up", "down", "round"]:                                    # a finger: it comes down, presses, draws slowly off and slowly in, rests, and lifts away
		var t := fmod(mark_t, 3.8); var u := smoothstep(0.55, 2.05, t); u = lerpf(u, u * u * (3.0 - 2.0 * u), 0.35); var tail_u := smoothstep(0.95, 2.6, t); var a := smoothstep(0.0, 0.35, t) * (1.0 - smoothstep(2.65, 3.1, t)) * kk * (0.5 if held else 1.0); var x := s.x * 0.5 + minf(s.x * 0.38, s.y * 0.21); var p0 := Vector2(x, s.y * 0.87); var p1 := Vector2(x, s.y * (0.87 - reach))
		if mark_what == "down": var q := p0; p0 = p1; p1 = q
		if mark_what == "round": p0 = Vector2(s.x * 0.76, s.y * 0.85); p1 = Vector2(s.x * 0.26, s.y * 0.85)
		var y := p0.lerp(p1, u); var y0 := p0.lerp(p1, tail_u * 0.92); var press := smoothstep(0.15, 0.5, t) * (1.0 - smoothstep(2.5, 2.95, t))
		if y.distance_to(y0) > 2.0: for i in 30: var q := i / 29.0; mark.draw_circle(y0.lerp(y, q), 13.0 * q + 2.0, Color(c, 0.13 * a * q))
		mark.draw_circle(y, lerpf(35.0, 27.0, press), Color(c, lerpf(0.35, 0.65, press) * a), true, -1.0, true); mark.draw_arc(y, lerpf(56.0, 41.0, press), 0.0, TAU, 48, Color(c, 0.9 * press * a), 3.5, true)
	else:
		var n := mark_what.substr(4); var p := spot_of(n); _disc(p, 0.5 if p.y - place(n).y < 0.3 else 1.0, mark_t, kk * sight(n))

# full sharpness, lowered only when it truly helps; the page then gives a smaller canvas (never scaling_3d_scale: in a browser the sea loses its depth with it)
func _pace(ms: float) -> void:
	if auto or shot_dir != "" or fixed or now < tq or not OS.has_feature("web"): return
	fr.append(ms); if fr.size() > 20: fr.pop_front()
	if fr.size() < 20 or held: return
	fr.sort(); var m: float = fr[10]; fr = []
	if was > 0.0 and m > was * 0.92: qk = qp; fixed = true; get_viewport().msaa_3d = Viewport.MSAA_2X
	elif m > 24.0 and qk > 0.61: was = m; qp = qk; qk = clampf(qk * sqrt(16.0 / m), 0.6, 0.9); get_viewport().msaa_3d = Viewport.MSAA_2X
	else: was = 0.0; tq = now + 1.0; return
	Engine.set_meta("pace", qk); Engine.set_meta("pace_fixed", fixed); tq = now + 0.5; JavaScriptBridge.eval("window.wakeQ=%.3f" % qk); print("SEA pace %.0f ms, canvas x%.2f" % [m, qk])

# ---- stills: LOOK='[{"n":"a","sea":3,"at":"hand","turn":1.57}]' SHOT_DIR=dir
func _shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(shot_dir + "/" + n + ".png")
func _stills() -> void:
	set_process(false); white.visible = false; title.visible = false
	for q in JSON.parse_string(OS.get_environment("LOOK")):
		sea = q.get("sea", rest); want = sea; at = q.get("at", at); clear = q.get("clear", 0.0); zoom = q.get("zoom", 0.0); now = q.get("t", 5.0); turn = q.get("turn", 0.0); _pose(q)
		_layout(); _carry(0.0); pos = Vector3(q.p[0], q.p[1], q.p[2]) if q.has("p") else place(at); seen = pos; yaw = q.get("yaw", 0.8); mv = q.get("mv", 0.0); wet_y = q.get("wet", sea); flow = q.get("flow", 0.0); stir = q.get("stir", minf(mv * 1.4, 1.0)); run = q.get("run", 0.0); _eye(0.0); body.t = now; body.pose(0.5); _stand(); block.position.y = sea; _give()
		line.text = q.get("say", ""); line.modulate.a = 1.0; under.modulate.a = _deep(); _dry()
		for i in 3: await get_tree().process_frame
		await _shot(q.n)
	get_tree().quit()
