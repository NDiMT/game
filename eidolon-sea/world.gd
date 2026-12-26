extends Node3D
# THE SEA AND THE THUMB: what every level shares. The sea is the thumb's: up and down it goes where the finger takes it, at once, and stays where it is
# left; nothing ever stops it. A finger drawn sideways turns the eye round the place. A tap: Ione goes there, over whatever is open to her as the sea
# moves, and waits for what is not. A level (woman.gd, tower.gd) says what stands in the sea, what floats on it, and which ways there are.
# World: y up; the eye looks down 30 degrees, at home from the corner between x and z. `-- auto` plays a level; LOOK takes stills.

const INK := Color(0.36, 0.27, 0.42); const LIFT := 0.30; const WADE := 0.95; const STEP := 0.60; const SWIFT := 22.0
var rest := -5.7; var top := 7.9; var home_sea := -5.7; var home := ""; var size := 22.6; var mid := Vector2.ZERO      # how low and high the sea goes; where it returns to and where she comes out again when she is lost; the picture's height; the axis of what stands in it
var sea := -5.7; var sv := 0.0; var now := 0.0; var mv := 0.0; var want := -5.7; var stir := 0.0; var run := 0.0; var wet_y := -5.7; var flow := 0.0
var held := false; var mode := 0; var y0 := 0.0; var x0 := 0.0; var press_at := Vector2.ZERO; var moved := 0.0; var heard := 0.0; var pull := 0.0; var spin := 0.0; var quick := 0.0; var let_go := 9.0
var cam: Camera3D; var turn := 0.0; var tv := 0.0; var swirl := 0.0; var ty := 0.0; var zoom := 0.0; var px := 0.02; var mats := []; var sea_m: ShaderMaterial; var back_m: ShaderMaterial; var block: MeshInstance3D; var sea_sh := "sea"; var snap := true; var shy := 0.45; var eye_to := NAN; var ex := Vector2(0.70711, -0.70711); var ev := Vector2(0.70711, 0.70711)
var hero: Node3D; var hero_m: ShaderMaterial; var hap: AnimationPlayer; var hk := 1.0; var at := ""; var pos := Vector3.ZERO; var yaw := 0.0; var speed := 0.0; var look := 0.0; var lean := 0.0; var axis := Vector3(0, 0, -1)
var way := false; var way_i := 0; var way_u := 0.0; var way_from := ""; var way_to := ""; var trip := []; var trip_t := 0.0; var hid := ""; var breath := 0.0
var done := false; var end_t := 0.0; var clear := 0.0; var idle := 0.0; var taught := {}; var ring := Vector4(0, 0, -1, 0); var poke := Vector3(0, 0, -1)
var lost := -1.0; var vel := Vector3.ZERO; var wet := -1.0; var drops := Vector4(0, 0, 0, -1); var deaths := 0; var gone := 0.0; var how := ""
var ui: CanvasLayer; var title: Label; var line: Label; var white: ColorRect; var logo: Label; var mark: Control; var mark_k := 0.0; var mark_t := 0.0; var mark_what := ""; var line_k := 0.0; var line_to := ""; var hint := ""; var music: AudioStreamPlayer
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

func mat(sh: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); m.set_shader_parameter("noise_t", load("res://tex/noise.png")); mats.append(m); return m
func meshes(n: Node) -> Array: return n.find_children("*", "MeshInstance3D", true, false)
func model(file: String) -> Node3D: var st := GLTFState.new(); var doc := GLTFDocument.new(); doc.append_from_buffer(FileAccess.get_file_as_bytes(file), "", st); var b := doc.generate_scene(st); add_child(b); return b

func _ready() -> void:
	for k in ["auto", "sway", "fall", "drown", "monkey"]: if OS.get_cmdline_user_args().has(k): auto = true; play = k
	if _elsewhere(): return
	shot_dir = OS.get_environment("SHOT_DIR"); cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 170.0; add_child(cam); cam.current = true
	_build(); sea = home_sea; want = sea; wet_y = sea
	hero = (load("res://hero/ione.glb") as PackedScene).instantiate(); add_child(hero); hero_m = mat("hero"); var box := AABB()
	for g in meshes(hero): g.material_override = hero_m; box = box.merge(g.get_aabb())
	hk = 1.36 / maxf(box.size.y, 0.1); hap = hero.find_child("AnimationPlayer", true, false); for n in ["walk", "idle"]: hap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	hap.play("idle"); _water(); _hud(); _carry(0.0); _begin(); pos = place(at); yaw = _face(); _eye(0.0)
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
	block = MeshInstance3D.new(); block.mesh = m; sea_m = mat(sea_sh); sea_m.set_shader_parameter("rip_t", Vector4.ONE * -99.0); sea_m.set_shader_parameter("rip_k", Vector4.ZERO); sea_m.set_shader_parameter("mid", mid); block.material_override = sea_m; block.custom_aabb = AABB(Vector3(-90, -2, -90), Vector3(180, 4, 180)); add_child(block)
	back_m = mat("back"); var bq := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(80, 80); bq.mesh = qm; bq.material_override = back_m; cam.add_child(bq); bq.position = Vector3(0, 0, -160)

func _label(p: int, wgt: int) -> Label:
	var l := Label.new(); var f := FontVariation.new(); f.base_font = load("res://fonts/CormorantGaramond-Variable.ttf"); f.variation_opentype = {"wght": wgt}; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", p); l.add_theme_color_override("font_color", INK); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(l); return l
var reach := 0.21; var under: TextureRect; var dusk := 0.0                                        # a breath of deeper water under the words, where a level is pale there
func _hud() -> void:
	ui = CanvasLayer.new(); add_child(ui); title = _label(66, 520); title.modulate.a = 0.0; var gr := Gradient.new(); gr.set_color(0, Color(0.10, 0.30, 0.42, 0.0)); gr.set_color(1, Color(0.10, 0.30, 0.42, 0.62)); var gt := GradientTexture2D.new(); gt.gradient = gr; gt.fill_to = Vector2(0, 1); gt.width = 4; gt.height = 64
	under = TextureRect.new(); under.texture = gt; under.stretch_mode = TextureRect.STRETCH_SCALE; under.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; under.mouse_filter = Control.MOUSE_FILTER_IGNORE; under.modulate.a = 0.0; ui.add_child(under); line = _label(48, 640); line.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; line.add_theme_color_override("font_color", Color.WHITE); line.modulate.a = 0.0
	mark = Control.new(); mark.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(mark); mark.draw.connect(_draw_mark)
	white = ColorRect.new(); white.color = Color(1.0, 0.965, 0.93); white.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(white); logo = _label(92, 420); logo.text = "EIDOLON"; logo.modulate.a = 0.0
	create_tween().tween_property(white, "modulate:a", 0.0, 2.0).set_trans(Tween.TRANS_SINE); var t := create_tween(); t.tween_interval(1.1); t.tween_property(title, "modulate:a", 1.0, 1.3)
func view() -> Vector2: return get_viewport().get_visible_rect().size
func _layout() -> void:
	var s := view(); title.position = Vector2(0, s.y * lerpf(0.038, 0.016, smoothstep(0.48, 0.56, s.x / s.y))); title.size = Vector2(s.x, 90); line.position = Vector2(0, s.y * 0.905 - 60.0); line.size = Vector2(s.x, 118); under.position = Vector2(0, s.y * 0.78); under.size = Vector2(s.x, s.y * 0.22); white.size = s; logo.position = Vector2(0, s.y * 0.40); logo.size = Vector2(s.x, 120)

# ---- the eye
func _eye(dt: float) -> void:
	if mode != 2:                                                              # let go, it glides on a little and comes to rest; near one of its four corners, in it
		turn += tv * dt; tv *= exp(-dt * 5.0); var q := roundf(turn / (PI * 0.5)) * PI * 0.5
		if not is_nan(eye_to): tv = lerpf(tv, clampf((eye_to - turn) * 2.2, -1.5, 1.5), 1.0 - exp(-dt * 6.0)); if absf(eye_to - turn) < 0.01: eye_to = NAN
		elif snap and absf(q - turn) < 0.26: turn += (q - turn) * (1.0 - exp(-dt * 3.0 * smoothstep(0.6, 0.0, absf(tv))))
	swirl += (clampf(absf(tv) * 0.9, 0.0, 1.0) - swirl) * minf(1.0, dt * 6.0)
	var s := view(); var asp := s.x / maxf(s.y, 1.0); var z := smoothstep(0.0, 1.0, zoom); var h := lerpf(maxf(size, 0.513 * size / asp), maxf(13.2, 8.0 / asp), z); ty += (0.022 * sin(now * 0.35) - ty) * minf(1.0, dt * 2.0)
	var th := PI * 0.25 + turn + ty; var B := Basis(Vector3.UP, th) * Basis(Vector3.RIGHT, -PI / 6.0); cam.size = h; cam.global_transform = Transform3D(B, B.z * 75.0 + B.y * _centre()); ex = Vector2(cos(th), -sin(th)); ev = Vector2(sin(th), cos(th)); block.rotation.y = th
	px = h / maxf(s.y, 1.0) * (s.y / maxf(get_window().size.y, 1.0)); sea_m.set_shader_parameter("px_u", px)
	# the sun: whole, always clear of the sea. It stands behind what she climbs; as the sea comes up it goes up before it. The sea is lost in the air on this side of it
	var over := -cam.global_transform.origin.dot(B.y); var r := lerpf(2.1, 1.55, z); var fl := 0.866 * sea + 0.5 * FAR.y * 0.80 + over; var c := cam.unproject_position(sun_by()) / s; var y := (0.5 - c.y) * h; var lo := fl + r + 0.25; y = lo + 0.5 * (y - lo + sqrt((y - lo) * (y - lo) + 0.5)); var hi := h * 0.5 - r - 0.3; y = hi - 0.5 * (hi - y + sqrt((hi - y) * (hi - y) + 0.1)); c = Vector2(c.x + (0.58 + 0.9 * sin(turn)) / (h * asp), 0.5 - y / h)
	for m in [back_m, sea_m]: m.set_shader_parameter("sun", c); m.set_shader_parameter("sun_r", r / (h * asp))
	back_m.set_shader_parameter("far_v", 0.5 - (0.866 * sea + 3.25 + over) / h); back_m.set_shader_parameter("u_h", h); sea_m.set_shader_parameter("far_l", FAR)
const FAR := Vector2(-0.5, 15.0)                                               # behind its axis the sea begins to be lost in the air, and is lost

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
	if spin != 0.0: var a := -spin / view().x * 2.3; spin = 0.0; turn += a; tv = lerpf(tv, a / maxf(dt, 0.004), 1.0 - exp(-dt * 14.0))
	elif mode == 2: tv *= exp(-dt * 12.0)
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
	var rt: Vector4 = sea_m.get_shader_parameter("rip_t"); var ri := rt.max_axis_index(); if rt[ri] < now - 3.0 or rt[ri] > now: rt = Vector4(now - 0.3, now - 1.05, now - 1.8, now - 2.55); sea_m.set_shader_parameter("rip_t", rt); sea_m.set_shader_parameter("rip_k", Vector4.ONE * (0.30 + 0.70 * mv))      # (after a leap of time, as in a still: as if the sea had moved so all along)
	elif now - rt[ri] > lerpf(2.6, 0.75, smoothstep(0.05, 0.5, mv)): var rk: Vector4 = sea_m.get_shader_parameter("rip_k"); ri = rt.min_axis_index(); rt[ri] = now; rk[ri] = 0.30 + 0.70 * minf(mv * 1.5, 1.0); sea_m.set_shader_parameter("rip_t", rt); sea_m.set_shader_parameter("rip_k", rk)      # a ring leaves what stands there: often while the sea moves, now and then while it is still
	sea_m.set_shader_parameter("stir", stir); sea_m.set_shader_parameter("ring", ring); sea_m.set_shader_parameter("clear_k", clear); sea_m.set_shader_parameter("swirl", swirl); sea_m.set_shader_parameter("lostp", Vector4(pos.x, pos.y + 0.62, pos.z, gone if lost >= 0.0 and hero.visible else 0.0)); back_m.set_shader_parameter("warm", clear); _more()

# ---- Ione
func _go(a: String, b: String) -> void: way = true; way_from = a; way_to = b; way_i = 0; way_u = 0.0; idle = 0.0
func _door_by(n: String) -> String:                                           # a door she can reach from here at once
	for m in nexts(n):
		if shelter(m) and open(n, m): return m
	return ""
func waits() -> bool: return way and way_u == 0.0 and jumps(way_from, way_to, way_i) and not open(way_from, way_to)      # she stands at the edge, ready, till what she is to step onto comes
func _turn_back() -> void: var n := way_from; way_from = way_to; way_to = n; way_i = road(way_from, way_to).size() - 1 - way_i; way_u = 0.0
func _small(dt: float) -> void:
	if lost >= 0.0: _lost(dt); return
	var deep := water(pos) - pos.y; trip_t += dt
	if waits() and back_ok() and (trip_t > 9.0 or (deep > shy and _door_by(way_from) != "")): trip = []; _turn_back()
	if not way and not done and at != "in":
		var d := _door_by(at)
		if deep > shy and not shelter(at) and d != "": hid = at; trip = []; _go(at, d)      # the sea comes: she goes in at the door
		elif hid != "" and water(place(hid)) < place(hid).y + 0.2 and open(at, hid): trip = [hid]; hid = ""      # and comes out again when it has gone
		if not way and trip.size() > 0:
			if trip[0] == at: trip.pop_front()
			elif open(at, trip[0]) or to_edge(at, trip[0]): _go(at, trip.pop_front())
			elif trip_t > 9.0: trip = []
	if way:
		var r := road(way_from, way_to)
		var wait := waits()
		var leap := jumps(way_from, way_to, way_i); var a: Vector3 = r[way_i]; var b: Vector3 = r[way_i + 1]; var d := b - a; var len := maxf(d.length(), 0.01); speed = move_toward(speed, _pace_of(way_to, way_i), dt * 7.0)
		if wait: speed = 0.0
		else: way_u += (speed * dt / len) if not leap else dt / clampf(Vector2(d.x, d.z).length() / 1.75 * 0.75, 0.26, 0.6)
		if Vector2(d.x, d.z).length() > 0.02 and not wait: yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 9.0))
		var u := clampf(way_u, 0.0, 1.0); pos = a.lerp(b, u)
		if leap and not wait: pos.y = maxf(lerpf(a.y, b.y, smoothstep(0.0, 0.6, u)), b.y - 1.2 * (1.0 - u)) + (0.13 * minf(len, 1.5) + 0.06) * 4.0 * u * (1.0 - u)      # wherever it has gone meanwhile, she comes down on it
		if way_u >= 1.0:
			way_i += 1; way_u = 0.0
			if way_i >= r.size() - 1: way = false; at = way_to; idle = 0.0; pos = place(at); print("SEA at %s" % at); _came(at)
		if wait:
			if hap.current_animation == "walk": hap.speed_scale = 1.0; hap.play("idle", 0.3)
		else:
			if hap.current_animation != "walk": hap.play("walk", 0.2)
			hap.speed_scale = maxf(speed, 1.0) / (0.81 * hk) * (0.35 if leap else 1.0)
	else:
		pos = place(at); speed = 0.0; if hap.current_animation == "walk": hap.speed_scale = 1.0; hap.play("idle", 0.3)
		look = maxf(0.0, look - dt); yaw = lerp_angle(yaw, _face() + 0.5 * sin(now * 14.0) * clampf(look - 1.0, 0.0, 0.5), 1.0 - exp(-dt * 3.0))
	_stand(); if done or at == "in": return
	var safe := shelter(way_to) if way else shelter(at); breath = breath + dt if deep > WADE + 0.03 and not safe else maxf(0.0, breath - 2.0 * dt); hero.visible = not (safe and not way and deep > 0.3 and hides(at))
	var u := _under(); if u != "": _lose(u, Vector3(sin(yaw), 0, cos(yaw)))
	elif breath > 0.7: _lose("drown", Vector3(pos.x - mid.x, 0, pos.z - mid.y).normalized())
func _pace_of(to: String, _i: int) -> float: return 1.75 if hid == "" else 3.4 if shelter(to) else 1.75
func _came(_n: String) -> void: pass
func _stand() -> void:
	var c := Vector3(0, 0.62, 0) * clampf(lost, 0.0, 1.0); var q := Basis(axis, lean); hero.global_transform = Transform3D(q * Basis(Vector3.UP, yaw - PI * 0.5).scaled(Vector3.ONE * hk), pos + c - q * c)

func _lose(k: String, d: Vector3) -> void:                                    # she is lost: she falls, the sea takes her
	how = k; lost = 0.0; wet = 0.0 if k == "drown" else -1.0; mode = 0; trip = []; hid = ""; breath = 0.0; want = sea; way = false; deaths += 1; axis = Vector3.UP.cross(d).normalized(); vel = d * (1.5 if k != "drown" else 0.9) + Vector3(0, 1.5 if k != "drown" else 0.7, 0); hap.play("walk", 0.1); hap.speed_scale = 2.4 if k != "drown" else 0.7; print("SEA lost %s" % k)
	if k == "drown": ring = Vector4(pos.x, pos.z, 0.0, 0.5)
func _lost(dt: float) -> void:
	lost += dt; if wet >= 0.0: wet += dt
	if lost > 3.0 and wet < 0.0: wet = 0.3; vel = Vector3.ZERO                 # (fallen on dry stone, the sea is not under her)
	if wet < 1.1:
		var mid3 := pos + Vector3(0, 0.62 * clampf(lost, 0.0, 1.0), 0); var dr := how == "drown"
		if wet < 0.0 and sea > mid3.y - 0.12 and vel.y < 0.0: wet = 0.0; ring = Vector4(mid3.x, mid3.z, 0.0, 0.5); drops = Vector4(mid3.x, sea, mid3.z, 0.0); hap.speed_scale = 0.5
		if wet >= 0.0: vel = vel.lerp((axis.cross(Vector3.UP) * 2.4 + Vector3(0, 1.5, 0)) if dr and wet < 0.45 else Vector3(0.35, -2.4, -0.1), 1.0 - exp(-dt * (9.0 if dr else 6.0)))
		else: vel.y -= 8.5 * dt
		pos += vel * dt; lean = move_toward(lean, 0.6 if dr else 1.0, dt * 1.7); gone = smoothstep(0.35, 1.05, wet); _stand()
	else:
		hero.visible = false
		if absf(sea - home_sea) < 0.25: lost = -1.0; wet = -1.0; gone = 0.0; lean = 0.0; hero.visible = true; at = home; pos = place(home); want = home_sea; speed = 0.0; _back_again(); _stand(); print("SEA again")

# ---- what to do next, shown only while it is new or she waits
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
	line.modulate.a = line_k; under.modulate.a = 0.0 if done else line_k * dusk; line.add_theme_color_override("font_color", INK if done else Color.WHITE)
	mark_k = move_toward(mark_k, 1.0 if mk != "" else 0.0, dt * 2.6); if mk != "" and mark_what != mk: mark_t = 0.0; mark_what = mk
	if poke.z >= 0.0: poke.z = poke.z + dt if poke.z < 0.5 else -1.0
	mark_t += dt; mark.queue_redraw()

var again := "Again"
func _why() -> String: return ""                                            # what took her
func spot_of(n: String) -> Vector3: return place(n) + Vector3(0, 0.12, 0)      # where a mark for it is drawn
func _draw_mark() -> void:
	var s := view(); var c := Color(1, 1, 1)
	if breath > 0.05 and lost < 0.0:                                           # the sea stands over her: how long she can still hold out
		var hp := cam.unproject_position(pos + Vector3(0, 0.7, 0)); mark.draw_arc(hp, 46.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - breath / 0.7), 48, Color(0.95, 0.27, 0.17), 6.0, true)
	if drops.w >= 0.0:                                                          # the drops she throws up as the sea takes her
		var o := cam.unproject_position(Vector3(drops.x, drops.y, drops.z)); var k := s.y / cam.size; var t := drops.w
		for i in 11: var h := fposmod(sin(i * 12.9) * 43.7, 1.0); var ang := i * 2.399; var v := Vector2(cos(ang) * (0.7 + 0.9 * h), -(2.6 + 2.2 * h)); var q := Vector2(cos(ang) * 0.2, 0) + v * t + Vector2(0, 5.2 * t * t); if q.y < 0.25 * absf(sin(ang)): mark.draw_circle(o + q * k, k * (0.035 + 0.04 * h) * (1.0 - 0.5 * t), Color(c, 0.9 * (1.0 - smoothstep(0.55, 1.1, t))), true, -1.0, true)
	if poke.z >= 0.0: mark.draw_arc(Vector2(poke.x, poke.y), lerpf(12.0, 46.0, poke.z / 0.5), 0.0, TAU, 40, Color(c, 0.75 * (1.0 - poke.z / 0.5)), 2.5, true)
	var aim: String = trip[-1] if trip.size() > 0 else way_to; if ((trip.size() > 0 and not way) or waits()) and lost < 0.0 and not (mark_k > 0.1 and mark_what.ends_with(aim)):      # where she waits to go
		var w := cam.unproject_position(place(aim) + Vector3(0, 0.12, 0)); mark.draw_set_transform(w, 0.0, Vector2(1.0, 0.5)); mark.draw_arc(Vector2.ZERO, 26.0 + 4.0 * sin(now * 4.0), 0.0, TAU, 40, Color(c, 0.55), 3.0, true); mark.draw_set_transform(Vector2.ZERO)
	if mark_k <= 0.0: return
	if mark_what in ["up", "down", "round"]:
		var t := fmod(mark_t, 3.4); var u := smoothstep(0.25, 1.5, t); var a := smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(2.7, 3.2, t)) * mark_k * (0.5 if held else 1.0); var x := s.x * 0.5 + minf(s.x * 0.38, s.y * 0.21); var p0 := Vector2(x, s.y * 0.87); var p1 := Vector2(x, s.y * (0.87 - reach))
		if mark_what == "down": var q := p0; p0 = p1; p1 = q
		if mark_what == "round": p0 = Vector2(s.x * 0.76, s.y * 0.85); p1 = Vector2(s.x * 0.26, s.y * 0.85)
		var y := p0.lerp(p1, u)
		for i in 30: var q := i / 29.0; mark.draw_circle(p0.lerp(y, q), 13.0 * q + 2.0, Color(c, 0.13 * a * q))
		mark.draw_circle(y, 28.0, Color(c, 0.6 * a), true, -1.0, true); mark.draw_arc(y, 42.0, 0.0, TAU, 48, Color(c, 0.9 * a), 3.5, true)
	else:
		var p := cam.unproject_position(spot_of(mark_what.substr(4))); var t := fmod(mark_t, 1.7) / 1.7; mark.draw_set_transform(p, 0.0, Vector2(1.0, 0.5 if spot_of(mark_what.substr(4)).y - place(mark_what.substr(4)).y < 0.3 else 1.0)); mark.draw_arc(Vector2.ZERO, lerpf(20.0, 70.0, t), 0.0, TAU, 56, Color(c, (1.0 - t) * mark_k), 5.0, true); mark.draw_circle(Vector2.ZERO, 17.0, Color(c, 0.75 * mark_k), true, -1.0, true); mark.draw_set_transform(Vector2.ZERO)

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
		_layout(); _carry(0.0); pos = Vector3(q.p[0], q.p[1], q.p[2]) if q.has("p") else place(at); yaw = q.get("yaw", 0.8); mv = q.get("mv", 0.0); wet_y = q.get("wet", sea); flow = q.get("flow", 0.0); stir = q.get("stir", minf(mv * 1.4, 1.0)); run = q.get("run", 0.0); _eye(0.0); _stand(); hap.seek(0.5, true); block.position.y = sea; _give()
		for i in 3: await get_tree().process_frame
		await _shot(q.n)
	get_tree().quit()
