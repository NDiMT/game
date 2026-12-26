extends Node3D
# EIDOLON, the great one in the sea. The wish: Ione through the gate on her head, and she wakes. The sea is the thumb's: it goes where the
# finger takes it and stays where it is left. The great one's hands float on it, up and down, and carry Ione. The danger: the sea over Ione, or
# the hand let down under her, and she is lost in the water: the sea goes back and she comes out of her door again. A tap: Ione walks.
# World: x is where the great one faces, y up, z to her right; the eye looks down the corner between x and z. `-- auto` plays it; LOOK takes stills.

const REST := -5.7; const GAP := 0.30; const INK := Color(0.36, 0.27, 0.42)
const FLOOR := 0.27; const STEP := 8.16; const MID := -0.14; const KEEN := 1.8; const SWIFT := 22.0
const GATE_ON := Vector3(-0.172, 8.47, -0.328); const GATE_AT := Vector3(-0.320, 8.47, 0.129); const GATE_IN := Vector3(-1.271, 8.47, -0.181)      # where she steps onto the gate's floor, before its opening, lost in its light (tools/gate.py prints them)

class Arm:                                                                    # one arm, sleeve and hand: made ready for every height of the palm (tools/arms.py), here only looked up
	var low := 0.0; var top := 0.0; var at := []; var m: ShaderMaterial; var S: Vector3; var e: Vector3; var w: Vector3; var palm: Vector3; var tip: Vector3; var side: Vector3; var cuff: Vector3; var nail: Vector3; var heel: Vector3
	static func v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
	func make(J: Dictionary, file: String, mt: ShaderMaterial) -> MeshInstance3D:
		low = J.low; top = J.top; m = mt
		for q in J.at: var o := {}; at.append(o); for k in q: o[k] = v3(q[k])
		var b := FileAccess.get_file_as_bytes(file); var hd := b.slice(0, 16).to_int32_array(); var n := hd[0]; var W := 1024; var o := 16; var ix := b.slice(o, o + hd[1] * 12).to_int32_array(); o += hd[1] * 12; var kd := b.slice(o, o + n * 4).to_float32_array(); o += n * 4; var px := W * hd[2] * hd[3]
		var lo := [0, 0, 0]; var ly := [9.0, 9.0, 9.0]      # what hangs lowest, there the drops fall from: of the sleeve and of the hand as the arm hangs, of the hand as it is held out
		for i in n:
			for k in 3: var y := b.decode_half(o + (i + (12 * hd[2] * W if k == 2 else 0)) * 8 + 2); if y < ly[k] and (kd[i] > 0.5) == (k > 0): ly[k] = y; lo[k] = i
		for f in at.size(): for k in 3: var j: int = o + (f * hd[2] * W + lo[k]) * 8; at[f][["cuff", "nail", "heel"][k]] = at[f].e + Vector3(b.decode_half(j), b.decode_half(j + 2), b.decode_half(j + 4))
		m.set_shader_parameter("pos_t", ImageTexture.create_from_image(Image.create_from_data(W, hd[2] * hd[3], false, Image.FORMAT_RGBAH, b.slice(o, o + px * 8)))); o += px * 8; m.set_shader_parameter("nor_t", ImageTexture.create_from_image(Image.create_from_data(W, hd[2] * hd[3], false, Image.FORMAT_RGBA8, b.slice(o, o + px * 4)))); m.set_shader_parameter("rows", hd[2])
		var v := PackedVector3Array(); var u := PackedVector2Array(); var u2 := PackedVector2Array(); v.resize(n); u.resize(n); u2.resize(n)
		m.set_shader_parameter("a_up", at[0].S - at[0].e); m.set_shader_parameter("a_low", at[0].w - at[0].e)
		for i in n: u[i] = Vector2(kd[i], 0); u2[i] = Vector2(i % W, i >> 10)
		for i in range(0, ix.size(), 3): var t := ix[i]; ix[i] = ix[i + 1]; ix[i + 1] = t
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_TEX_UV] = u; ar[Mesh.ARRAY_TEX_UV2] = u2; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); var g := MeshInstance3D.new(); g.mesh = me; g.material_override = m; g.custom_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24)); return g
	func pose(h: float) -> void:
		var x := (clampf(h, low, top) - low) / (top - low) * (at.size() - 1); var i := mini(int(x), at.size() - 2); var t := x - i; var a: Dictionary = at[i]; var b: Dictionary = at[i + 1]
		S = a.S.lerp(b.S, t); e = a.e.lerp(b.e, t); w = a.w.lerp(b.w, t); palm = a.palm.lerp(b.palm, t); tip = a.tip.lerp(b.tip, t); side = a.side.lerp(b.side, t); cuff = a.cuff.lerp(b.cuff, t); nail = a.nail.lerp(b.nail, t); heel = a.heel.lerp(b.heel, t)
		m.set_shader_parameter("f0", i); m.set_shader_parameter("f1", i + 1); m.set_shader_parameter("ft", t); m.set_shader_parameter("e0", a.e); m.set_shader_parameter("e1", b.e)

var L := Arm.new(); var R := Arm.new(); var pl := -1.25; var pr := -1.25
var sea := REST; var sv := 0.0; var now := 0.0; var mv := 0.0; var held := false; var want := REST; var y0 := 0.0; var from := REST; var ask := 0.0; var press_at := Vector2.ZERO; var press_t := 0.0; var moved := 0.0; var stop_k := 0.0
var cam: Camera3D; var size := 22.6; var cy := 0.35; var ty := 0.0; var zoom := 0.0; var mats := []; var great: ShaderMaterial; var gate: ShaderMaterial; var sea_m: ShaderMaterial; var back_m: ShaderMaterial; var block: MeshInstance3D; var drip_m: ShaderMaterial; var flow := 0.0; var stir := 0.0
var hero: Node3D; var hap: AnimationPlayer; var hk := 1.0; var at := "balcony"; var pos := Vector3.ZERO; var yaw := 0.0; var way := false; var way_i := 0; var way_u := 0.0; var way_from := ""; var way_to := ""; var speed := 0.0; var look := 0.0
var done := false; var end_t := 0.0; var wake := 0.0; var clear := 0.0; var idle := 0.0; var taught := {}; var ring := Vector4(0, 0, -1, 0); var poke := Vector3(0, 0, -1)
var lost := -1.0; var vel := Vector3.ZERO; var wet := -1.0; var lean := 0.0; var axis := Vector3.RIGHT; var drops := Vector4(0, 0, 0, -1); var deaths := 0; var gone := 0.0; var how := ""; var wet_y := REST; var run := 0.0; var heard := 0.0; var hero_m: ShaderMaterial
var ui: CanvasLayer; var title: Label; var line: Label; var white: ColorRect; var logo: Label; var mark: Control; var mark_k := 0.0; var mark_t := 0.0; var mark_what := ""; var line_k := 0.0; var line_to := ""; var hint := ""; var music: AudioStreamPlayer
var auto := false; var play := ""; var shot_dir := ""; var beat := 0; var beat_t := 0.0; var fr := []; var was := 0.0; var tq := 2.0; var fixed: bool = Engine.get_meta("pace_fixed", false); var qk: float = Engine.get_meta("pace", 1.0); var qp := 1.0

func mat(sh: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); m.set_shader_parameter("noise_t", load("res://tex/noise.png")); mats.append(m); return m
func meshes(n: Node) -> Array: return n.find_children("*", "MeshInstance3D", true, false)

func _ready() -> void:
	for k in ["auto", "sway", "fall", "drown", "gap", "monkey"]: if OS.get_cmdline_user_args().has(k): auto = true; play = k
	shot_dir = OS.get_environment("SHOT_DIR"); var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/arms.json"))
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 160.0; add_child(cam); cam.current = true
	var st := GLTFState.new(); var doc := GLTFDocument.new(); doc.append_from_buffer(FileAccess.get_file_as_bytes("res://models/great.glb"), "", st); var b := doc.generate_scene(st); add_child(b); great = mat("great")
	for n in ["stone", "alive", "open", "shade"]: great.set_shader_parameter(n + "_t", load("res://tex/%s.webp" % n))
	for g in meshes(b): g.material_override = great; g.custom_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24))
	st = GLTFState.new(); doc = GLTFDocument.new(); doc.append_from_buffer(FileAccess.get_file_as_bytes("res://models/gate.glb"), "", st); b = doc.generate_scene(st); add_child(b); gate = mat("gate")
	for g in meshes(b): g.material_override = gate
	for q in [[L, "l"], [R, "r"]]: var am := mat("arm"); am.set_shader_parameter("ball_t", load("res://tex/ball.png")); add_child(q[0].make(J[q[1]], "res://models/arm_%s.bin" % q[1], am))
	pl = L.low; pr = R.low
	hero = (load("res://hero/ione.glb") as PackedScene).instantiate(); add_child(hero); var hm := mat("hero"); hero_m = hm; var box := AABB()
	for g in meshes(hero): g.material_override = hm; box = box.merge(g.get_aabb())
	hk = 1.36 / maxf(box.size.y, 0.1); hap = hero.find_child("AnimationPlayer", true, false); for n in ["walk", "idle"]: hap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	hap.play("idle"); _sea(); _hud(); _arms(); pos = place("balcony"); yaw = 1.2; _eye(0.0)
	if not OS.has_feature("web"):
		music = AudioStreamPlayer.new(); music.stream = load("res://music/still_sea.ogg"); music.volume_db = -30.0; add_child(music)
		if OS.get_environment("NO_MUSIC") == "": music.play(); create_tween().tween_property(music, "volume_db", -5.0, 4.0)
	print("SEA ready"); if OS.get_environment("LOOK") != "": _look()

func _sea() -> void:                                                          # one sheet of water, square to the eye: fine about her, where the small waves meet her, wider and wider away; it runs off every screen
	var X := PackedFloat32Array(); var V := PackedFloat32Array(); var q := 0.0; var st := 0.34
	while q < 46.0: X.append(q); st *= 1.0 if q < 6.0 else 1.28; q += st
	X.append(46.0); for i in range(X.size() - 1, 0, -1): V.append(-X[i])
	V.append_array(X); var n := V.size(); var v := PackedVector3Array(); var ix := PackedInt32Array()
	for i in n: for j in n: v.append(Vector3(V[i] + V[j], 0, V[j] - V[i]) * 0.70711)
	for i in n - 1: for j in n - 1: var a := i * n + j; if V[j] > -34.0: ix.append_array([a, a + n, a + 1, a + 1, a + n, a + n + 1])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	block = MeshInstance3D.new(); block.mesh = m; sea_m = mat("sea"); sea_m.set_shader_parameter("shore_t", load("res://tex/shore.png")); sea_m.set_shader_parameter("rip_t", Vector4.ONE * -99.0); sea_m.set_shader_parameter("rip_k", Vector4.ZERO); block.material_override = sea_m; block.custom_aabb = AABB(Vector3(-70, -2, -70), Vector3(140, 4, 140)); add_child(block)
	back_m = mat("back"); var bq := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(80, 80); bq.mesh = qm; bq.material_override = back_m; cam.add_child(bq); bq.position = Vector3(0, 0, -150)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var dq := QuadMesh.new(); dq.size = Vector2(2, 2); mm.mesh = dq; mm.instance_count = 40; for i in 40: mm.set_instance_transform(i, Transform3D())
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; drip_m = mat("drip"); drip_m.render_priority = 1; mi.material_override = drip_m; mi.custom_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24)); add_child(mi)

func _label(px: int, wgt: int) -> Label:
	var l := Label.new(); var f := FontVariation.new(); f.base_font = load("res://fonts/CormorantGaramond-Variable.ttf"); f.variation_opentype = {"wght": wgt}; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", px); l.add_theme_color_override("font_color", INK); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(l); return l
func _hud() -> void:
	ui = CanvasLayer.new(); add_child(ui); title = _label(66, 520); title.text = "Wake her."; title.modulate.a = 0.0; line = _label(48, 640); line.add_theme_color_override("font_color", Color.WHITE); line.modulate.a = 0.0
	mark = Control.new(); mark.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(mark); mark.draw.connect(_draw_mark)
	white = ColorRect.new(); white.color = Color(1.0, 0.965, 0.93); white.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(white); logo = _label(92, 420); logo.text = "EIDOLON"; logo.modulate.a = 0.0
	create_tween().tween_property(white, "modulate:a", 0.0, 2.0).set_trans(Tween.TRANS_SINE); var t := create_tween(); t.tween_interval(1.1); t.tween_property(title, "modulate:a", 1.0, 1.3)
func _layout() -> void:
	var s := get_viewport().get_visible_rect().size; title.position = Vector2(0, s.y * lerpf(0.038, 0.016, smoothstep(0.48, 0.56, s.x / s.y))); title.size = Vector2(s.x, 90); line.position = Vector2(0, s.y * 0.905); line.size = Vector2(s.x, 66); white.size = s; logo.position = Vector2(0, s.y * 0.40); logo.size = Vector2(s.x, 120)

func _eye(dt: float) -> void:
	var s := get_viewport().get_visible_rect().size; var asp := s.x / maxf(s.y, 1.0); var z := smoothstep(0.0, 1.0, zoom); var h := lerpf(maxf(size, 11.6 / asp), maxf(13.2, 8.0 / asp), z); ty += (0.022 * sin(now * 0.35) - ty) * minf(1.0, dt * 2.0)
	var B := Basis(Vector3.UP, PI * 0.25 + ty) * Basis(Vector3.RIGHT, -deg_to_rad(30.0)); cam.size = h; cam.global_transform = Transform3D(B, B.z * 70.0 + B.y * lerpf(cy + 0.75 * smoothstep(0.48, 0.56, asp), 5.9, z))
	var px := h / maxf(float(get_viewport().get_visible_rect().size.y), 1.0) * (get_viewport().get_visible_rect().size.y / maxf(get_window().size.y, 1.0)); sea_m.set_shader_parameter("px_u", px)
	var c := cam.unproject_position(Vector3(-0.4, 7.6, -0.1)) / s; var fv := cam.unproject_position(Vector3(-4.6, sea, -4.6)).y / s.y; var up := fv - 0.6 / h; var q := 3.0 / h; var u := clampf(0.5 + 0.5 * (up - c.y) / q, 0.0, 1.0); c = Vector2(c.x + 0.58 / (h * asp), lerpf(up, c.y, u) - q * u * (1.0 - u)); up = 3.1 / h; q = 1.2 / h; u = clampf(0.5 + 0.5 * (c.y - up) / q, 0.0, 1.0); c.y = lerpf(up, c.y, u) + q * u * (1.0 - u)      # the sun stands behind her head; once the sea comes up to it it rises with it, and never leaves the picture
	for m in [back_m, sea_m]: m.set_shader_parameter("sun", c); m.set_shader_parameter("sun_r", lerpf(2.55, 2.1, z) / (h * asp))
	back_m.set_shader_parameter("far_v", fv); back_m.set_shader_parameter("u_h", h)

func _arms() -> void: L.pose(pl); R.pose(pr); great.set_shader_parameter("arm", PackedVector3Array([L.S, L.e, L.w, R.S, R.e, R.w]))
func place(n: String) -> Vector3:
	match n:
		"balcony": return Vector3(1.24, FLOOR, MID)
		"door": return Vector3(0.62, FLOOR, MID)
		"hand": return L.palm
		"gate": return GATE_AT
	return GATE_IN
func open(a: String, b: String) -> bool:                                      # may she go from a to b now: only when the hand lies level with it
	if a == b or (a != "hand" and b != "hand"): return false
	var o := b if a == "hand" else a; return absf(pl - FLOOR) < 0.42 if o == "balcony" else pl > STEP - 0.42
func road(a: String, b: String) -> Array:                                     # her way, read anew each moment: it goes with the hand; its second stretch is the step over the water
	if a == "door": return [place("door"), place("balcony")]
	var o := b if a == "hand" else a; var r := []
	if o == "balcony": r = [place(o), Vector3(1.24, FLOOR, MID - 0.50), L.side, L.palm]
	else: r = [GATE_IN, GATE_AT, GATE_ON, L.tip.lerp(L.palm, 0.2), L.palm]
	if a == "hand": r.reverse()
	return r
func on_hand() -> bool: return at == "hand" if not way else (way_i == 0 and way_from == "hand") or (way_to == "hand" and way_i == (2 if way_from == "balcony" else 3))

# ---- the finger
const NONE := -(1 << 40)
var finger := NONE
func _notification(w: int) -> void:
	if (w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT) and held: finger = NONE; held = false; sv = minf(sv, 0.0)
func _unhandled_input(e: InputEvent) -> void:                                 # (an iPhone's browser numbers its touches as it likes: the newest finger plays)
	if e is InputEventScreenTouch:
		if e.pressed:
			if held and moved >= 18.0 and now - heard < 0.3: return             # (a palm laid on the glass does not take the sea from the finger that moves it)
			finger = e.index; heard = now; _press(e.position)
		elif e.index == finger:
			finger = NONE
			if e.canceled: held = false; ask = 0.0
			else: _release(e.position)
	elif e is InputEventScreenDrag:
		if e.index != finger:
			if held and now - heard < 0.3: return
			finger = e.index; y0 = e.position.y; press_at = e.position
		heard = now; _drag(e.position)
func over_her() -> bool: return pos.y < 1.0 and not on_hand()                 # she stands where the sea can cover her
func _press(p: Vector2) -> void:
	if done:
		if end_t > 11.5: get_tree().reload_current_scene()
		return
	if lost >= 0.0: return
	held = true; y0 = p.y; from = want; moved = 0.0; press_at = p; ask = 0.0
func _drag(p: Vector2) -> void:                                               # finger and sea are one: no spring, no fall; a turn of the finger turns the sea at once
	if done or lost >= 0.0: return
	if not held: _press(p); moved = 18.0; return                               # (a finger that waited on the glass while she was lost takes the sea again)
	moved = maxf(moved, p.distance_to(press_at)); if moved < 18.0: y0 = p.y; return
	idle = 0.0; var d := (y0 - p.y) / get_viewport().get_visible_rect().size.y * cam.size / 0.866 * KEEN; y0 = p.y
	var ride := on_hand(); var low := over_her(); var lo := REST; var hi := L.top - GAP; var n := FLOOR - GAP
	if way and way_to == "hand" and not ride and d > 0.0: return               # while she steps over to the hand the sea waits for her
	var to := want + d; var q := maxf(want, n) if d > 0.0 else minf(want, n)
	if low and d > 0.0 and to > n: to = minf(q + (to - q) * 0.45, maxf(sea + 0.5, n))      # over her feet it goes slower, and only as long as the finger pushes: there is time to think again
	if ride and d < 0.0 and to < n: to = q + (to - q) * 0.35                    # the hand going under with her on it: slower, so she is seen to lean before she falls
	if from < n - 0.03 and low: hi = maxf(minf(hi, n), want)                    # one stroke never passes the balcony's floor: it stops there, level; to go on, a new one
	elif from > n + 0.03 and not ride: lo = minf(n, want)                      # (with her on the hand nothing stops it: let down, it goes under, and she with it)
	ask = maxf(to - hi, lo - to) if to > hi or to < lo else 0.0; want = clampf(to, lo, hi)
func _release(p: Vector2) -> void:
	if not held: return
	held = false; ask = 0.0; if over_her() and want > FLOOR - GAP: want = minf(want, maxf(sea, FLOOR - GAP))
	if moved < 18.0: _tap(p)
func _tap(p: Vector2) -> void:
	if way or done or lost >= 0.0: return
	poke = Vector3(p.x, p.y, 0.0); var best := ""; var bd := 1e9
	for n in ["balcony", "hand", "gate"]:
		var d := p.distance_to(cam.unproject_position(place(n) + Vector3(0, 0.5, 0))); if n == "hand": d = minf(d, p.distance_to(cam.unproject_position(L.tip)))
		if d < bd: bd = d; best = n
	if bd > 2.6 * get_viewport().get_visible_rect().size.y / cam.size or best == at: return
	if not open(at, best): look = 1.5; return
	_go(at, best); taught[best] = true
func _go(a: String, b: String) -> void: way = true; way_from = a; way_to = b; way_i = 0; way_u = 0.0; idle = 0.0

func _process(dt: float) -> void:
	_pace(dt * 1000.0); dt = minf(dt, 0.25); now += dt; idle += dt; _layout(); if auto: _auto(dt)
	var was_at := sea
	if done: sea = lerpf(sea, STEP + 0.15 + 0.03 * sin(now * 0.9), 1.0 - exp(-dt * 1.6)); want = sea
	elif lost >= 0.0 and wet > 1.0: want = REST; sea = move_toward(sea, REST, dt * clampf((sea - REST) * 4.5, 0.6, 13.0) * smoothstep(0.95, 1.25, wet))      # she is lost: the sea goes back to where it was
	else: sea += clampf((want - sea) * (1.0 - exp(-dt * SWIFT)), -45.0 * dt, (1.6 if over_her() and sea > FLOOR - GAP - 0.04 else 45.0) * dt)
	sv = (sea - was_at) / maxf(dt, 0.001); stop_k = move_toward(stop_k, 1.0 if held and ask > 0.02 else 0.0, dt * 3.0); mv += (clampf(absf(sv) / 9.0, 0.0, 1.0) - mv) * minf(1.0, dt * 3.0)
	stir = maxf(minf(mv * 1.4, 1.0), stir - dt * 0.35); run += (clampf(sv / 5.0, -1.0, 1.0) - run) * minf(1.0, dt * 6.0); wet_y = maxf(sea, wet_y - (wet_y - sea + 0.556) * (1.0 - exp(-0.45 * dt))); flow = fmod(flow + dt * (0.5 + 0.45 * minf(wet_y - sea, 5.0)) * smoothstep(0.0, 0.3, wet_y - sea), 256.0)      # the way the sea goes; how high the stone is still wet from it: it dries from the top
	pl = clampf(sea + GAP, L.low, L.top); pr = clampf(sea + GAP, R.low, R.top)      # her hands float on it
	_finish(dt); _arms(); _small(dt); _eye(dt); _teach(dt); block.position.y = sea
	if ring.z >= 0.0: ring.z = ring.z + dt if ring.z < 4.0 else -1.0
	if drops.w >= 0.0: drops.w = drops.w + dt if drops.w < 1.2 else -1.0
	_give()
func _give() -> void:
	for m in mats: m.set_shader_parameter("sea", sea); m.set_shader_parameter("now", now); m.set_shader_parameter("mv", mv); m.set_shader_parameter("wet_y", wet_y); m.set_shader_parameter("run", run)
	var rt: Vector4 = sea_m.get_shader_parameter("rip_t"); var ri := rt.max_axis_index(); if rt[ri] < now - 3.0 or rt[ri] > now: rt = Vector4(now - 0.3, now - 1.05, now - 1.8, now - 2.55); sea_m.set_shader_parameter("rip_t", rt); sea_m.set_shader_parameter("rip_k", Vector4.ONE * (0.30 + 0.70 * mv))      # (after a leap of time, as in a still: as if the sea had moved so all along)
	elif now - rt[ri] > lerpf(2.6, 0.75, smoothstep(0.05, 0.5, mv)): var rk: Vector4 = sea_m.get_shader_parameter("rip_k"); ri = rt.min_axis_index(); rt[ri] = now; rk[ri] = 0.30 + 0.70 * minf(mv * 1.5, 1.0); sea_m.set_shader_parameter("rip_t", rt); sea_m.set_shader_parameter("rip_k", rk)      # a ring leaves her: often while the sea moves, now and then while it is still
	sea_m.set_shader_parameter("sunk", smoothstep(0.02, 0.12, absf(pl - clampf(sea + GAP, L.low, L.top))) * smoothstep(6.8, 7.4, sea)); sea_m.set_shader_parameter("stir", stir); sea_m.set_shader_parameter("bare", Vector4(R.S.x, 0.0, R.S.z, 0.7 * smoothstep(4.45, 4.95, sea) * smoothstep(5.75, 5.35, sea)) if sea > 3.0 else Vector4(R.palm.x, 0.0, R.palm.z, 0.6 * smoothstep(0.9, 0.3, absf(sea - R.palm.y))));      # (thin foam about a small thing just going under: the top of her shoulder, her free hand) drip_m.set_shader_parameter("em", PackedVector3Array([L.nail, L.cuff, L.heel, R.nail, R.cuff, R.heel, Vector3(1.64, 0.08, 0.46), Vector3(1.63, 0.08, -0.45), Vector3(1.22, 0.08, 0.47), Vector3(-2.35, 4.26, 0.84)])); for m in [great, L.m, R.m]: m.set_shader_parameter("flow", flow)      # what the drops fall from: her nails, cuffs and hands' heels, the balcony's corners, her veil's hem
	sea_m.set_shader_parameter("ring", ring); sea_m.set_shader_parameter("clear_k", clear); great.set_shader_parameter("wake", wake); sea_m.set_shader_parameter("lostp", Vector4(pos.x, pos.y + 0.62, pos.z, gone if lost >= 0.0 and hero.visible else 0.0)); var into := clampf((GATE_AT - pos).dot((GATE_AT - GATE_IN).normalized()), 0.0, 1.1) if pos.y > 8.3 else 0.0; var gl := smoothstep(0.08, 0.92, into); hero_m.set_shader_parameter("glow", gl); gate.set_shader_parameter("lit", 1.0 + 0.25 * gl); for m in [great, gate, L.m, R.m]: m.set_shader_parameter("foot", Vector4(pos.x, pos.y, pos.z, 0.42 if lost < 0.0 else 0.01)); back_m.set_shader_parameter("warm", clear)

func _small(dt: float) -> void:
	if lost >= 0.0: _lost(dt); return
	if way:
		var r := road(way_from, way_to); var hop := way_i == 1 and r.size() > 2
		if way_i == 0 and r.size() > 2 and not open(way_from, way_to): var n := way_from; way_from = way_to; way_to = n; way_i = r.size() - 2; way_u = 1.0 - way_u; r.reverse(); hop = false      # the hand has gone from her: she turns back
		var a: Vector3 = r[way_i]; var b: Vector3 = r[way_i + 1]; var d := b - a; var len := maxf(d.length(), 0.01); speed = move_toward(speed, 0.8 if way_to == "gate" and way_i == r.size() - 2 else 1.75, dt * 5.0); way_u += speed * dt / len
		if Vector2(d.x, d.z).length() > 0.02: yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 9.0))
		var u := clampf(way_u, 0.0, 1.0); pos = a.lerp(b, u) + Vector3(0, (0.13 * len + 0.06) * 4.0 * u * (1.0 - u), 0) * float(hop)
		if hop and absf(a.y - b.y) > 0.8: _lose("gap", Vector3(d.x, 0, d.z) / len); return
		if way_u >= 1.0:
			way_i += 1; way_u = 0.0
			if way_i >= r.size() - 1: way = false; at = "in" if way_to == "gate" else way_to; idle = 0.0; print("SEA at %s" % at)
		if hap.current_animation != "walk": hap.play("walk", 0.2)
		hap.speed_scale = speed / (0.81 * hk) * (0.35 if hop else 1.0)
	else:
		pos = place(at); speed = 0.0; if hap.current_animation == "walk": hap.speed_scale = 1.0; hap.play("idle", 0.3)
		look = maxf(0.0, look - dt); var y := 1.15 if at == "balcony" else (0.7 if pl < 5.0 else -1.2); if held: y = 0.75
		yaw = lerp_angle(yaw, y + 0.5 * sin(now * 14.0) * clampf(look - 1.0, 0.0, 0.5), 1.0 - exp(-dt * 3.0))
	var slip := smoothstep(0.12, -0.32, pl) if on_hand() else 0.0; lean = lerpf(lean, slip * (0.34 + 0.07 * sin(now * 11.0)), 1.0 - exp(-dt * 10.0)); axis = Vector3(0, 0, -1)
	_stand()
	if on_hand() and pl < -0.32: _lose("slip", Vector3(1, 0, -0.15))
	elif not on_hand() and at != "in" and sea > pos.y + 0.98 and not done: _lose("drown", Vector3(1, 0, 0))
func _stand() -> void:
	var c := Vector3(0, 0.62, 0) * clampf(lost, 0.0, 1.0); var q := Basis(axis, lean); hero.global_transform = Transform3D(q * Basis(Vector3.UP, yaw - PI * 0.5).scaled(Vector3.ONE * hk), pos + c - q * c)

func _lose(k: String, d: Vector3) -> void:                                    # she is lost: she falls, the sea takes her
	how = k; lost = 0.0; wet = 0.0 if k == "drown" else -1.0; held = false; ask = 0.0; want = sea; way = false; deaths += 1; axis = Vector3.UP.cross(d).normalized(); vel = d * (1.5 if k != "drown" else 0.9) + Vector3(0, 1.5 if k != "drown" else 0.7, 0); hap.play("walk", 0.1); hap.speed_scale = 2.4 if k != "drown" else 0.7; print("SEA lost %s" % k)
	if k == "drown": ring = Vector4(pos.x + 0.5, pos.z - 0.2, 0.0, 0.5)
func _lost(dt: float) -> void:                                                # (drowned on the balcony, the water lifts her over the rail and out, then takes her down)
	lost += dt; if wet >= 0.0: wet += dt
	if wet < 1.1:
		var mid := pos + Vector3(0, 0.62 * clampf(lost, 0.0, 1.0), 0); var dr := how == "drown"
		if wet < 0.0 and sea > mid.y - 0.12 and vel.y < 0.0: wet = 0.0; ring = Vector4(mid.x, mid.z, 0.0, 0.5); drops = Vector4(mid.x, sea, mid.z, 0.0); hap.speed_scale = 0.5
		if wet >= 0.0: vel = vel.lerp(Vector3(2.2, 1.5, -1.0) if dr and wet < 0.45 else Vector3(0.35, -2.4, -0.1), 1.0 - exp(-dt * (9.0 if dr else 6.0)))
		else: vel.y -= 8.5 * dt
		pos += vel * dt; lean = move_toward(lean, 0.6 if dr else 1.0, dt * 1.7); gone = smoothstep(0.35, 1.05, wet); _stand()
	else:
		hero.visible = false
		if sea < REST + 0.25: lost = -1.0; wet = -1.0; gone = 0.0; lean = 0.0; hero.visible = true; at = "door"; pos = place("door"); yaw = PI * 0.5; want = REST; speed = 0.0; _stand(); _go("door", "balcony"); print("SEA again")

func _finish(dt: float) -> void:
	if not done and at == "in": done = true; held = false; end_t = 0.0; hero.visible = false; print("SEA end")
	if not done: return
	end_t += dt; var t := end_t; clear = smoothstep(0.4, 3.0, t); zoom = clampf((t - 0.5) / 4.5, 0.0, 1.0); wake = smoothstep(2.2, 2.9, t)
	pl = lerpf(pl, 7.35, smoothstep(0.2, 3.0, t));                             # awake, she moves by herself: her hand comes down beside her face
	if t > 5.6 and t < 5.95: wake = 1.0 - sin((t - 5.6) / 0.35 * PI)
	white.modulate.a = smoothstep(8.0, 10.0, t) * 0.97; logo.modulate.a = smoothstep(9.4, 10.6, t)

# what to do next, shown only while it is new or she waits
func _teach(dt: float) -> void:
	var say := ""; var mk := ""; var s := get_viewport().get_visible_rect().size
	if done: say = "Again" if end_t > 11.5 else ""
	elif not way and lost < 0.0 and now > 2.4:
		var next := "hand" if at == "balcony" else "gate"
		if open(at, next): say = ("Tap her hand" if next == "hand" else "Tap the gate") if absf(sv) < 4.0 or hint.ends_with("tap:" + next) else ""; mk = "tap:" + next if say != "" else ""
		elif at == "balcony" and pl > FLOOR: say = "Drag down" if idle > 1.2 else ""; mk = "down" if say != "" else ""
		elif idle > (0.3 if not taught.has(next) else 2.5): say = "Drag up"; mk = "up"
	if say + mk != hint: hint = say + mk; var hp := cam.unproject_position(place(mk.substr(4)) + Vector3(0, 0.3, 0)) / s if mk.begins_with("tap") else Vector2.ZERO; print("SEA hint %s | %s | %.3f %.3f | sea %.1f" % [mk if mk != "" else "-", say, hp.x, hp.y, sea])
	if say != line_to:
		line_k = move_toward(line_k, 0.0, dt * 6.0)
		if line_k <= 0.0: line_to = say; line.text = say
	else: line_k = move_toward(line_k, 1.0 if say != "" else 0.0, dt * 2.4)
	line.modulate.a = line_k; line.add_theme_color_override("font_color", INK if done else Color.WHITE); title.modulate.a = move_toward(title.modulate.a, 0.0 if (at != "balcony" and at != "door") or done else title.modulate.a, dt * 1.2)
	mark_k = move_toward(mark_k, 1.0 if mk != "" else 0.0, dt * 2.6); if mk != "" and mark_what != mk: mark_t = 0.0; mark_what = mk
	if poke.z >= 0.0: poke.z = poke.z + dt if poke.z < 0.5 else -1.0
	mark_t += dt; mark.queue_redraw()

func _draw_mark() -> void:
	var s := get_viewport().get_visible_rect().size; var c := Color(1, 1, 1); var hp := cam.unproject_position(pos)
	for i in 2:                                                               # her feet are the sea's limit: a ring opens from them when the finger asks for more
		var q := fmod(now * 0.8 + i * 0.5, 1.0); var a := stop_k * (1.0 - q) * 0.95 * (1.0 - (mark_k if mark_what.begins_with("tap") else 0.0))
		if a > 0.01: mark.draw_set_transform(hp, 0.0, Vector2(1.0, 0.5)); mark.draw_arc(Vector2.ZERO, lerpf(12.0, 70.0, q), 0.0, TAU, 56, Color(c, a), 4.0, true); mark.draw_set_transform(Vector2.ZERO)
	if drops.w >= 0.0:                                                          # the drops she throws up as the sea takes her
		var o := cam.unproject_position(Vector3(drops.x, drops.y, drops.z)); var k := s.y / cam.size; var t := drops.w
		for i in 11: var h := fposmod(sin(i * 12.9) * 43.7, 1.0); var ang := i * 2.399; var v := Vector2(cos(ang) * (0.7 + 0.9 * h), -(2.6 + 2.2 * h)); var q := Vector2(cos(ang) * 0.2, 0) + v * t + Vector2(0, 5.2 * t * t); if q.y < 0.25 * absf(sin(ang)): mark.draw_circle(o + q * k, k * (0.035 + 0.04 * h) * (1.0 - 0.5 * t), Color(c, 0.9 * (1.0 - smoothstep(0.55, 1.1, t))), true, -1.0, true)
	if poke.z >= 0.0: mark.draw_arc(Vector2(poke.x, poke.y), lerpf(12.0, 46.0, poke.z / 0.5), 0.0, TAU, 40, Color(c, 0.75 * (1.0 - poke.z / 0.5)), 2.5, true)
	if mark_k <= 0.0: return
	if mark_what == "up" or mark_what == "down":
		var t := fmod(mark_t, 3.4); var u := smoothstep(0.25, 1.5, t); var a := smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(2.7, 3.2, t)) * mark_k * (0.5 if held else 1.0); var x := s.x * 0.5 + minf(s.x * 0.38, s.y * 0.21); var yb := s.y * 0.87; var yt := s.y * 0.66
		if mark_what == "down": var q := yb; yb = yt; yt = q
		var y := lerpf(yb, yt, u)
		for i in 30: var q := i / 29.0; mark.draw_circle(Vector2(x, lerpf(yb, y, q)), 13.0 * q + 2.0, Color(c, 0.13 * a * q))
		mark.draw_circle(Vector2(x, y), 28.0, Color(c, 0.6 * a), true, -1.0, true); mark.draw_arc(Vector2(x, y), 42.0, 0.0, TAU, 48, Color(c, 0.9 * a), 3.5, true)
	else:
		var p := cam.unproject_position(place(mark_what.substr(4)) + Vector3(0, 0.12, 0)); var t := fmod(mark_t, 1.7) / 1.7; mark.draw_set_transform(p, 0.0, Vector2(1.0, 0.5)); mark.draw_arc(Vector2.ZERO, lerpf(20.0, 70.0, t), 0.0, TAU, 56, Color(c, (1.0 - t) * mark_k), 5.0, true); mark.draw_circle(Vector2.ZERO, 17.0, Color(c, 0.75 * mark_k), true, -1.0, true); mark.draw_set_transform(Vector2.ZERO)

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

func _shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(shot_dir + "/" + n + ".png")
func _look() -> void:                                                         # LOOK='[{"n":"a","sea":3,"l":3,"r":3,"at":"hand"}]' SHOT_DIR=...
	set_process(false); white.visible = false; title.visible = false
	for q in JSON.parse_string(OS.get_environment("LOOK")):
		sea = q.get("sea", REST); pl = q.get("l", L.low); pr = q.get("r", R.low); at = q.get("at", "balcony"); wake = q.get("wake", 0.0); clear = q.get("clear", 0.0); zoom = q.get("zoom", 0.0); now = q.get("t", 5.0)
		_layout(); _arms(); pos = Vector3(q.p[0], q.p[1], q.p[2]) if q.has("p") else place(at); yaw = q.get("yaw", 0.8); mv = q.get("mv", 0.0); wet_y = q.get("wet", sea); flow = q.get("flow", 0.0); stir = q.get("stir", minf(mv * 1.4, 1.0)); run = q.get("run", 0.0); _eye(0.0); hero.global_transform = Transform3D(Basis(Vector3.UP, yaw - PI * 0.5).scaled(Vector3.ONE * hk), pos); hap.seek(0.5, true); block.position.y = sea; _give()
		for i in 3: await get_tree().process_frame
		await _shot(q.n)
	get_tree().quit()

func _auto(dt: float) -> void:                                                # plays itself: auto the way; sway: the sea down and up again on the way; fall, drown, gap: the ways to be lost, then the way; monkey: a careless thumb
	beat_t += dt; var s := get_viewport().get_visible_rect().size; var c := Vector2(s.x * 0.5, s.y * 0.85); var up := func(k: float, t: float) -> void: _drag(c - Vector2(0, s.y * k * smoothstep(0.0, t, beat_t)))
	if play == "monkey": _monkey(s); return
	match beat:
		0: if beat_t > 3.2: _press(c); _beat()
		1: up.call(0.20, 1.5); if beat_t > 1.9: _release(c - Vector2(0, 400)); _beat()
		2:
			if play == "drown" and beat_t > 0.8: _press(c); beat = 19; _beat()
			elif beat_t > 1.4: _tap(cam.unproject_position(L.palm)); _beat()
		3:
			if play == "gap" and way and way_i == 1: _press(c); beat = 29; _beat()
			elif not way and beat_t > 0.8: _beat()
		4: if beat_t > 0.5: _press(c); beat = beat if play != "fall" else 29; _beat()
		5: up.call(0.24, 2.4); if beat_t > 2.8: _release(c - Vector2(0, 700)); _beat()
		6:
			if play == "sway" and beat_t > 1.0: _press(c); beat = 39; _beat()
			elif beat_t > 1.2: _tap(cam.unproject_position(place("gate") + Vector3(0, 0.5, 0))); _beat()
		7: if done: beat = 9; _beat()
		10: if beat_t > 12.0: get_tree().quit()
		20: up.call(0.20, 1.2); if lost >= 0.0: _again()
		30: up.call(-0.20, 1.0); if lost >= 0.0: _again()
		40: up.call(-0.15, 2.0); if beat_t > 2.2: _release(c + Vector2(0, 700)); _beat()
		41: if beat_t > 2.0: play = "auto"; beat = 3; beat_t = 9.0
func _again() -> void: play = "auto"; beat = 1; beat_t = -99.0; _wait_back()
func _wait_back() -> void:
	while lost >= 0.0 or way: await get_tree().process_frame
	beat = 0; beat_t = 2.6
func _beat() -> void: beat += 1; beat_t = 0.0; print("SEA beat %d t %.1f sea %.2f l %.2f at %s" % [beat, now, sea, pl, at])
var mk_p := Vector2.ZERO; var mk_v := Vector2.ZERO; var mk_n := 0
func _monkey(s: Vector2) -> void:
	if beat_t > 0.0 and not held and randf() < 0.1: mk_p = Vector2(randf() * s.x, randf() * s.y); mk_v = Vector2(0, randf_range(-26, 26)); _press(mk_p); mk_n += 1
	elif held: mk_p += mk_v * randf(); _drag(mk_p); if randf() < 0.06: _release(mk_p); 
	if not way and lost < 0.0 and randf() < 0.05: _tap(cam.unproject_position([L.palm, place("gate"), place("balcony")].pick_random()))
	assert(is_finite(sea) and pos.is_finite() and sea >= REST - 0.2 and sea <= 8.4 and pos.length() < 30.0, "the sea or Ione is lost for good")
	if done or now > 400.0: print("SEA monkey: strokes %d, lost %d, %.0f s, done %s, at %s" % [mk_n, deaths, now, done, at]); get_tree().quit()
