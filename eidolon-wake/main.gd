extends Node3D
# EIDOLON, Wake her. One law: what the sea covers lives and floats; what it leaves is stone, as it was. One limit: the sea stops at
# Ione's feet. One wish: the sea over the great one's eyes. Hold and drag: the sea comes to the finger with her hands on it; let go: it
# falls, and all is stone. A tap: Ione walks from hand to hand.
# World: x right, y up from the lowest sea, z toward the eye; the painting's 100 px are 1. The body lies exactly as painted (tools/body.py);
# the arms are real, posed by `Arm` through the places of models/stage.json. `-- auto` plays it; LOOK takes chosen stills.

const TC := 0.898794; const TS := 0.438371; const H0 := -8.9217             # the painting's eye: 26 degrees from above
const REST := 0.70; const EYES := 13.75; const HERO_K := 1.62
const INK := Color(0.294, 0.247, 0.333)

class Arm:
	# shoulder, wrist, the elbow's side, the way of the hand and of its palm -> every bone's place
	var names := []; var par := []; var h := []; var t := []; var sg := 1.0; var k := 2.2; var sk: Skeleton3D; var node: MeshInstance3D; var mat: ShaderMaterial; var bone := []
	var u0: Vector3; var fo0: Vector3; var h0: Vector3; var f0: Vector3; var p0: Vector3; var a0: Vector3; var L1 := 0.0; var L2 := 0.0; var S: Vector3; var keys := []; var tab := []; var curl := []; var thumb := []; var up := 0.34; var stand := 0.6
	var O := []; var H := []; var E: Vector3; var W: Vector3; var palm: Vector3; var tip: Vector3; var low := 0.0; var top := 0.0; var i3 := 0; var i33 := 0; var y := 0.0; var bend := 0.0
	static func fr(a: Vector3, b: Vector3) -> Basis: a = a.normalized(); b = (b - a * a.dot(b)).normalized(); return Basis(a, b, a.cross(b))
	func make(J: Dictionary, G: Dictionary, side: String) -> void:
		sg = 1.0 if side == "l" else -1.0; names = J.names; par = J.par; k = G.scale; up = G.up; stand = G[side].stand; curl = G.curl; thumb = G.thumb; S = v3(G[side].S); keys = G[side].keys
		for q in J.head: h.append(Vector3(q[0] * sg, q[1], q[2]))
		for q in J.tail: t.append(Vector3(q[0] * sg, q[1], q[2]))
		i3 = names.find("finger3-1"); i33 = names.find("finger3-3"); u0 = (h[2] - h[0]).normalized(); fo0 = (h[4] - h[2]).normalized(); h0 = u0.cross(fo0).normalized(); f0 = (h[i3] - h[4]).normalized()
		a0 = (h[names.find("finger2-1")] - h[names.find("finger5-1")]).normalized(); p0 = f0.cross(a0).normalized() * sg; L1 = (h[2] - h[0]).length() * k; L2 = (h[4] - h[2]).length() * k
		for n in names: O.append(Basis()); H.append(Vector3()); bone.append(sk.find_bone(n) if sk else -1)
		for i in 97: solve((keys.size() - 1) * i / 96.0); tab.append(palm.y)
		low = tab[0]; top = tab[96]
	static func v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
	static func cr(a: Vector3, b: Vector3, c: Vector3, d: Vector3, x: float) -> Vector3: return b + 0.5 * x * (c - a + x * (2.0 * a - 5.0 * b + 4.0 * c - d + x * (3.0 * (b - c) + d - a)))
	func key(n: String, u: float) -> Vector3:
		var m := keys.size() - 1; var i := clampi(int(u), 0, m - 1); return cr(v3(keys[maxi(i - 1, 0)][n]), v3(keys[i][n]), v3(keys[i + 1][n]), v3(keys[mini(i + 2, m)][n]), u - i)
	func at(py: float) -> void:                                                # the palm at this height
		y = clampf(py, low, top); var a := 0; var b := 96
		while b - a > 1:
			var c := (a + b) >> 1
			if tab[c] > y: b = c
			else: a = c
		solve((keys.size() - 1) * (a + (y - tab[a]) / maxf(tab[b] - tab[a], 1e-4)) / 96.0)
	func solve(u: float) -> void:
		W = key("W", u); var pole := key("pole", u); var f := key("f", u).normalized(); var p := key("p", u); var d := W - S; var r := minf(d.length(), (L1 + L2) * 0.995); d = d.normalized(); W = S + d * r
		var x := (L1 * L1 - L2 * L2 + r * r) / (2.0 * r); var yy := sqrt(maxf(L1 * L1 - x * x, 0.0)); var q := pole - S; q = (q - d * d.dot(q)).normalized(); E = S + d * x + q * yy
		var a := (E - S).normalized(); var fo := (W - E).normalized(); var hh := a.cross(fo).normalized(); var RU := fr(a, hh) * fr(u0, h0).transposed(); var RF := fr(fo, hh) * fr(fo0, h0).transposed(); var RH := fr(f, p) * fr(f0, p0).transposed()
		var q1 := RH * p0; q1 = (q1 - fo * fo.dot(q1)).normalized(); var q0 := RF * p0; q0 = (q0 - fo * fo.dot(q0)).normalized(); var tw := atan2(q0.cross(q1).dot(fo), q0.dot(q1)); var c := f0.cross(p0).normalized(); var th := (p0 * 0.55 - a0 * 0.8).normalized()
		for j in names.size():
			var n: String = names[j]; var Q: Basis
			if j < 2: Q = RU
			elif j == 2: Q = Basis(fo, tw * 0.30) * RF
			elif j == 3: Q = Basis(fo, tw * 0.72) * RF
			elif j == 4: Q = RH
			elif n[0] == "m": Q = RH * Basis(c, 0.1 * [0.0, 0.0, 0.0, 0.5, 1.0][n.right(1).to_int()])
			else:
				var fi := n.substr(6, 1).to_int(); var ph := n.right(1).to_int(); Q = O[par[j]]
				if fi == 1: Q = Q * Basis(((t[j] - h[j]) as Vector3).normalized().cross(th).normalized(), float(thumb[ph - 1]) + bend * 0.5)
				else:
					if ph == 1: Q = Q * Basis(p0, -0.06 * [0.0, 0.0, -1.0, -0.25, 0.5, 1.2][fi] * sg)
					Q = Q * Basis(c, (float(curl[ph - 1]) + bend) * [0.0, 0.0, 0.85, 1.0, 1.1, 1.25][fi])
			O[j] = Q; H[j] = S if par[j] < 0 else (O[par[j]] as Basis) * ((h[j] - h[par[j]]) * k) + H[par[j]]
		palm = (H[4] as Vector3).lerp(H[i3], stand) + (O[4] as Basis) * p0 * up; tip = H[i33] + (O[i33] as Basis) * p0 * 0.2
	func pose() -> void:
		for j in names.size():
			if bone[j] >= 0: sk.set_bone_pose(bone[j], Transform3D((O[j] as Basis).scaled(Vector3.ONE * k), H[j]))

var G := {}; var sea := REST; var sv := 0.0; var now := 0.0; var mv := 0.0; var tr := 0.0
var held := false; var y0 := 0.0; var s0 := 0.0; var fx := 0.0; var press_t := 0.0; var moved := 0.0; var want := REST; var press_at := Vector2.ZERO; var peak := 0.0; var short := false; var poke := Vector3(0, 0, -1); var stop_k := 0.0; var still := 0.0
var L := Arm.new(); var R := Arm.new(); var pl := 0.0; var pr := 0.0; var afl := false; var afr := false; var gap := 0.3
var cam: Camera3D; var mir: Camera3D; var sub: SubViewport; var cx := 765.0; var cy := 1392.0; var ch := 2860.0; var zoom := 0.0; var tx := 0.0; var ty := 0.0
var body_m: ShaderMaterial; var sea_m: ShaderMaterial; var hero_m: ShaderMaterial; var back_m: ShaderMaterial; var sheet: MeshInstance3D; var mats := []
var hero: Node3D; var hap: AnimationPlayer; var on := "l"; var pos := Vector3.ZERO; var yaw := 0.0; var way := []; var way_i := 0; var speed := 0.0; var down := false; var look := 0.0
var done := false; var end_t := 0.0; var wake := 0.0; var clear := 0.0; var idle := 0.0; var taught := {}; var ring := Vector4(0, 0, -1, 0)
var ui: CanvasLayer; var title: Label; var line: Label; var white: ColorRect; var mark: Control; var mark_k := 0.0; var mark_t := 0.0; var line_k := 0.0; var line_to := ""; var hint := ""; var logo: Label; var music: AudioStreamPlayer
var auto := false; var shot_dir := ""; var beat := 0; var beat_t := 0.0; var fr := []; var was := 0.0; var tq := 2.0; var fixed := false; var qk := 1.0

func load_glb(p: String) -> Node3D:
	var st := GLTFState.new(); var doc := GLTFDocument.new(); doc.append_from_buffer(FileAccess.get_file_as_bytes(p), "", st); return doc.generate_scene(st)
func mat(sh: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); mats.append(m); return m
func meshes(n: Node) -> Array: return n.find_children("*", "MeshInstance3D", true, false)

func _ready() -> void:
	auto = OS.get_cmdline_user_args().has("auto"); shot_dir = OS.get_environment("SHOT_DIR"); G = JSON.parse_string(FileAccess.get_file_as_string("res://models/stage.json")); gap = G.gap
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 420.0; add_child(cam); cam.current = true
	body_m = mat("body"); for n in ["marble", "alive"]: body_m.set_shader_parameter(n + "_t", load("res://tex/%s.webp" % n))
	for n in ["half", "open"]: body_m.set_shader_parameter(n + "_t", load("res://tex/eyes_%s.webp" % n))
	var b := load_glb("res://models/body.glb"); add_child(b); for g in meshes(b): g.material_override = body_m
	var J = JSON.parse_string(FileAccess.get_file_as_string("res://models/arm.json"))
	for a in [[L, "l"], [R, "r"]]:
		var A: Arm = a[0]; var n := load_glb("res://models/arm_%s.glb" % a[1]); add_child(n); A.sk = n.find_children("*", "Skeleton3D", true, false)[0]; A.mat = mat("arm"); A.mat.set_shader_parameter("cap_m", load("res://tex/cap_marble.png")); A.mat.set_shader_parameter("cap_s", load("res://tex/cap_skin.png")); A.mat.set_shader_parameter("vein", load("res://tex/vein.webp"))
		for g in meshes(n): g.material_override = A.mat; g.custom_aabb = AABB(Vector3(-20, -20, -20), Vector3(40, 40, 40)); A.node = g
		A.make(J, G, a[1])
	L.mat.set_shader_parameter("den", Vector4(3.0, 6.0, -5.6, 2.6)); L.mat.set_shader_parameter("out_z", -3.6); R.mat.set_shader_parameter("den", Vector4(-3.6, 8.8, -6.2, 3.2))
	pl = L.low; pr = R.low; pos = Vector3.ZERO
	hero = (load("res://hero/ione.glb") as PackedScene).instantiate(); add_child(hero); hero_m = mat("hero"); for g in meshes(hero): g.material_override = hero_m
	hap = hero.find_child("AnimationPlayer", true, false); for n in ["walk", "idle"]: hap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	hap.play("idle")
	_sea(); _hud(); _arms(true); pos = L.palm; yaw = 0.35; _place(0.0)
	if not OS.has_feature("web"):                                                # (in a browser the page itself plays it: web/head.html)
		music = AudioStreamPlayer.new(); music.stream = load("res://music/still_sea.ogg"); music.volume_db = -30.0; add_child(music)
		if OS.get_environment("NO_MUSIC") == "": music.play(); create_tween().tween_property(music, "volume_db", -5.0, 4.0)
	print("WAKE ready L %.2f..%.2f R %.2f..%.2f" % [L.low, L.top, R.low, R.top])
	if OS.get_environment("LOOK") != "": _look()

func _sea() -> void:
	sub = SubViewport.new(); sub.transparent_bg = true; sub.msaa_3d = Viewport.MSAA_DISABLED; sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(sub)
	mir = Camera3D.new(); mir.projection = Camera3D.PROJECTION_ORTHOGONAL; mir.near = 1.0; mir.far = 160.0; mir.cull_mask = 1; sub.add_child(mir); mir.current = true
	back_m = mat("back"); var q := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(90, 90); q.mesh = qm; q.material_override = back_m; q.layers = 2; cam.add_child(q); q.position = Vector3(0, 0, -400)
	sheet = MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(400, 700); sheet.mesh = pm; sea_m = mat("sea"); sheet.material_override = sea_m; sheet.layers = 2; add_child(sheet)
	for m in mats: m.set_shader_parameter("sky", load("res://tex/sea.webp")); m.set_shader_parameter("noise_t", load("res://tex/noise.png"))
	sea_m.set_shader_parameter("refl", sub.get_texture())

func _label(px: int, wgt: int) -> Label:
	var l := Label.new(); var f := FontVariation.new(); f.base_font = load("res://fonts/CormorantGaramond-Variable.ttf"); f.variation_opentype = {"wght": wgt}; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", px); l.add_theme_color_override("font_color", INK); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(l); return l

func _hud() -> void:
	ui = CanvasLayer.new(); add_child(ui); title = _label(70, 500); title.text = "Wake her."; line = _label(50, 600); line.add_theme_color_override("font_outline_color", Color(0.90, 0.875, 0.93, 0.8)); line.add_theme_constant_override("outline_size", 14); line.modulate.a = 0.0; line.z_index = 3; title.modulate.a = 0.0
	mark = Control.new(); mark.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(mark); mark.draw.connect(_draw_mark)
	white = ColorRect.new(); white.color = Color(0.985, 0.972, 0.965); white.modulate.a = 1.0; white.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(white); logo = _label(92, 420); logo.text = "EIDOLON"; logo.modulate.a = 0.0
	create_tween().tween_property(white, "modulate:a", 0.0, 2.2).set_trans(Tween.TRANS_SINE)
	var t := create_tween(); t.tween_interval(1.2); t.tween_property(title, "modulate:a", 1.0, 1.4)

func _layout() -> void:
	var s := get_viewport().get_visible_rect().size; title.position = Vector2(0, s.y * 0.055); title.size = Vector2(s.x, 90); line.position = Vector2(0, s.y * 0.872); line.size = Vector2(s.x, 66); white.size = s; logo.position = Vector2(0, s.y * 0.40); logo.size = Vector2(s.x, 120)
	var win := Vector2(get_window().size)
	sub.render_target_update_mode = SubViewport.UPDATE_ALWAYS if sea < 15.9 else SubViewport.UPDATE_DISABLED
	sub.size = Vector2i((win * 0.5).max(Vector2(64, 64)))

# THE EYE: from above, still; it goes a little round her, so she is felt to be solid
func _place(dt: float) -> void:
	var s := get_viewport().get_visible_rect().size; var asp := s.x / maxf(s.y, 1.0); var hh := maxf(ch, 1310.0 / asp); var z := smoothstep(0.0, 1.0, zoom); hh = lerpf(hh, maxf(1720.0, 790.0 / asp), z); var ex := lerpf(cx, 668.0, z); var ey := lerpf(cy, 800.0, z)
	var gx := (0.026 * sin(now * 0.42) + (fx * 0.05 if held else 0.0)) * (1.0 - 0.5 * z); var gy := 0.014 * sin(now * 0.31 + 1.0); tx += (gx - tx) * minf(1.0, dt * 2.0); ty += (gy - ty) * minf(1.0, dt * 2.0)
	var mid := Vector3(0.0, 7.0, -3.4); var B := Basis(Vector3.UP, tx) * Basis(Vector3.RIGHT, -deg_to_rad(26.0) + ty); var B0 := Basis(Vector3.RIGHT, -deg_to_rad(26.0))
	var c := Vector3((ex - 768.0) * 0.01, (1376.0 - ey) * 0.01 / TC - H0, 0.0); var o := B0.inverse() * (c - mid); cam.size = hh * 0.01; cam.global_transform = Transform3D(B, mid + B * o + B.z * 70.0)
	var u := B.y; var f := -B.z; var m := Vector3(1, -1, 1); var f2 := f * m; var u2 := -(u * m); mir.size = cam.size; var p := cam.global_position; mir.global_transform = Transform3D(Basis(f2.cross(u2).normalized(), u2, -f2), Vector3(p.x, 2.0 * sea - p.y, p.z))
	var v := Vector4(ex - hh * asp * 0.5, ey - hh * 0.5, hh * asp, hh); 
	for q in mats: q.set_shader_parameter("view", v)

func _arms(force := false) -> void:
	if force or absf(L.y - pl) > 0.0005 or L.bend > 0.0: L.at(pl); L.pose()
	if force or absf(R.y - pr) > 0.0005 or R.bend > 0.0: R.at(pr); R.pose()
	R.mat.set_shader_parameter("from", 0.12); L.mat.set_shader_parameter("from", lerpf(1.4, 1.0, smoothstep(5.8, 8.0, pl)))      # (her left arm comes from behind the mantle: what lies behind it is not drawn)
	var a := PackedVector4Array(); var b := PackedVector4Array(); a.resize(6); b.resize(6); var i := 0
	for A in [L, R]:
		var e: Vector3 = A.E; var k := 1.0
		if A == L: var d: float = A.W.z - e.z; var q := clampf((-2.7 - e.z) / d, 0.0, 0.9) if d > 0.01 else 0.0; e = e.lerp(A.W, q)
		else: k = smoothstep(6.4, 8.2, pr)
		a[i] = Vector4(e.x, e.y, e.z, 0.44 * k); b[i] = Vector4(A.W.x, A.W.y, A.W.z, 0.0); var m: Vector3 = A.H[A.i3]; a[i + 1] = Vector4(A.W.x, A.W.y, A.W.z, 0.46 * k); b[i + 1] = Vector4(m.x, m.y, m.z, 0.0); var t: Vector3 = A.H[A.i33]; a[i + 2] = Vector4(m.x, m.y, m.z, 0.40 * k); b[i + 2] = Vector4(t.x, t.y, t.z, 0.0); i += 3
	body_m.set_shader_parameter("cap_a", a); body_m.set_shader_parameter("cap_b", b)

const NONE := -(1 << 40)
var finger := NONE
func _notification(w: int) -> void:
	if (w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT) and held: finger = NONE; held = false; sv = minf(sv, 0.0)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:                                              # (the newest finger plays: an iPhone's browser numbers its touches as it likes, never from 0)
		if e.pressed: finger = e.index; _press(e.position)
		elif e.index == finger: finger = NONE; _release(e.position)
	elif e is InputEventScreenDrag and e.index == finger: _drag(e.position)

func _press(p: Vector2) -> void:
	if done:
		if end_t > 12.6: get_tree().reload_current_scene()
		return
	held = true; y0 = p.y; s0 = sea if way.is_empty() else REST; want = s0; press_t = 0.0; moved = 0.0; press_at = p; peak = sea
func _drag(p: Vector2) -> void:
	if not held: return
	var s := get_viewport().get_visible_rect().size; moved = maxf(moved, p.distance_to(press_at)); want = s0 + (y0 - p.y) / s.y * cam.size * (1.45 if on == "l" else 1.75); fx = p.x / s.x - 0.5
	if moved > 26.0: idle = 0.0
func _release(p: Vector2) -> void:
	if not held: return
	var s := get_viewport().get_visible_rect().size
	held = false; sv = minf(sv, 0.0); short = moved > s.y * 0.10 and peak < (L.top if on == "l" else EYES) - 1.4 and not done; idle = 0.0 if moved > 26.0 else idle
	if moved < 26.0: _tap(p)

func _open_way() -> bool: return absf(pl - pr) < 0.7 and L.tip.distance_to(R.tip) < 2.4
func _tap(p: Vector2) -> void:
	if not way.is_empty() or done: return
	poke = Vector3(p.x, p.y, 0.0)
	var A: Arm = R if on == "l" else L; var q := cam.unproject_position(A.palm + Vector3(0, 0.6, 0)); var q2 := cam.unproject_position(A.tip); var r := get_viewport().get_visible_rect().size.y / cam.size
	if minf(p.distance_to(q), p.distance_to(q2)) > (3.6 if _open_way() else 2.2) * r: return
	var own: Arm = L if on == "l" else R
	if p.distance_to(cam.unproject_position(own.palm + Vector3(0, 0.6, 0))) < minf(p.distance_to(q), p.distance_to(q2)): return
	if not _open_way(): look = 1.6; return
	var B: Arm = L if on == "l" else R; way = [pos, B.H[B.i3] + (B.O[B.i3] as Basis) * B.p0 * 0.30, B.tip, A.tip, A.H[A.i3] + (A.O[A.i3] as Basis) * A.p0 * 0.30, A.palm]; way_i = 0; on = "r" if on == "l" else "l"; taught["tap"] = true

func _process(dt: float) -> void:
	_pace(dt * 1000.0); dt = minf(dt, 0.25); now += dt; idle += dt; press_t += dt; _layout()
	if auto: _auto(dt)
	# the sea: to the finger, never over Ione's feet; let go, it falls
	var cap := (L.top if on == "l" else R.top) - gap; var to := REST; var w := 2.7; var lim := 99.0
	if held and not done: to = clampf(want, REST - 0.1, cap if way.is_empty() else minf(pl, pr) - gap - 0.05); w = 6.5; lim = 7.0; peak = maxf(peak, sea)
	elif done: to = R.top - gap + 0.02 * sin(now * 0.9); w = 3.6
	if held and press_t < 0.12 and moved < 14.0: to = sea
	var n := maxi(1, ceili(dt / 0.012))
	for i in n: var q := dt / n; sv = clampf(sv + (w * w * (to - sea) - 2.0 * w * sv) * q, -99.0, lim); sea += sv * q
	stop_k = move_toward(stop_k, 1.0 if held and way.is_empty() and not done and want > cap + 0.4 and sea > cap - 0.5 else 0.0, dt * 2.5); still = still + dt if held and absf(sv) < 0.25 else 0.0
	mv += (clampf(absf(sv) / 9.0, 0.0, 1.0) - mv) * minf(1.0, dt * 3.0); tr += ((1.0 if held and want > cap + 0.4 and not done else 0.0) - tr) * minf(1.0, dt * 4.0)
	# her hands: what floats goes with the sea while it is held; what it leaves stays
	var live := held or done
	afl = live and (sea + gap >= pl - 0.02 or (afl and sv < 0.0)) and on == "l" and way.is_empty(); afr = live and (sea + gap >= pr - 0.02 or (afr and sv < 0.0)) and way.is_empty()
	if live and on == "r" and sea + gap >= pl: pass
	if afl: pl = clampf(sea + gap, L.low, L.top)
	elif live and on == "r" and way.is_empty() and sea + gap > pl and pl < L.top: pl = minf(L.top, sea + gap)
	if afr: pr = clampf(sea + gap, minf(pr, L.top - 0.5) if on == "r" else R.low, R.top)
	L.bend = 0.035 * sin(now * 1.1) * float(live) if sea > pl - 0.6 else L.bend; R.bend = (0.035 * sin(now * 1.0 + 1.0) + 0.10 * smoothstep(3.0, 7.0, end_t)) if live and sea > pr - 0.6 else R.bend
	_arms(); _small(dt); _finish(dt); _place(dt); _teach(dt)
	sheet.position = Vector3(cam.global_position.x, sea, 0)
	if ring.z >= 0.0: ring.z = ring.z + dt if ring.z < 3.0 else -1.0
	for m in mats: m.set_shader_parameter("sea", sea); m.set_shader_parameter("now", now); m.set_shader_parameter("mv", mv); m.set_shader_parameter("tr", tr)
	sea_m.set_shader_parameter("ring", ring); sea_m.set_shader_parameter("clear_k", clear); body_m.set_shader_parameter("wake", wake); var ft := Vector4(pos.x, pos.y, pos.z, 0.42); L.mat.set_shader_parameter("foot", ft); R.mat.set_shader_parameter("foot", ft)

func _small(dt: float) -> void:
	if not way.is_empty():
		var tg: Vector3 = way[way_i + 1]; var d := tg - pos; var left := d.length()
		for i in range(way_i + 1, way.size() - 1): left += (way[i + 1] as Vector3).distance_to(way[i])
		speed = move_toward(speed, minf(2.15, 0.5 + left * 1.6), dt * 4.5)
		if Vector2(d.x, d.z).length() > 0.02: yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 8.0))
		if d.length() <= speed * dt:
			pos = tg; way_i += 1
			if way_i >= way.size() - 1:
				way = []; idle = 0.0
		else: pos += d.normalized() * speed * dt
		if hap.current_animation != "walk": hap.play("walk", 0.25)
		hap.speed_scale = speed / (0.81 * HERO_K)
	else:
		var A: Arm = L if on == "l" else R; pos = A.palm; speed = 0.0
		if hap.current_animation == "walk":
			hap.speed_scale = 1.0; hap.play("idle", 0.35)
		look = maxf(0.0, look - dt); var y := 0.35 if on == "l" else 0.55
		if look > 0.0: y = -1.35 if on == "l" else 1.35
		elif done: y = 1.45
		elif held and sea > pos.y - 2.5: y += 0.25 + 0.5 * stop_k
		yaw = lerp_angle(yaw, y, 1.0 - exp(-dt * 2.6))
	hero.global_transform = Transform3D(Basis(Vector3.UP, yaw + float(G.get("front", -PI * 0.5))).scaled(Vector3.ONE * HERO_K), pos)

func _finish(dt: float) -> void:
	if not done and on == "r" and way.is_empty() and sea > EYES: done = true; held = false; end_t = 0.0; ring = Vector4(pos.x, pos.z, 0.0, 0.5); print("WAKE end")
	if not done: return
	end_t += dt; var t := end_t; wake = smoothstep(1.6, 2.5, t) + smoothstep(3.0, 4.0, t)
	if t > 6.4 and t < 6.8: wake = 2.0 - 2.0 * sin((t - 6.4) / 0.4 * PI)      # she wakes, looks, blinks once
	zoom = clampf((t - 0.4) / 5.0, 0.0, 1.0); clear = smoothstep(0.6, 3.4, t); white.modulate.a = smoothstep(8.8, 10.8, t) * 0.96; logo.modulate.a = smoothstep(10.2, 11.4, t)

# what to do next, only while it is new or she waits: a ring of light under a finger that rises, one line of words
func _teach(dt: float) -> void:
	var say := ""; var mk := ""; var ready := now > 2.6
	if done:
		if end_t > 12.6: say = "Again"
	elif held:
		if on == "l" and pl > L.top - 0.12 and sea > pl - 1.2 and way.is_empty():
			say = "Let go"; taught["up"] = true
		elif not taught.has("up") and sea < 2.6 and way.is_empty():
			say = "Hold and drag up"; mk = "up"
		elif way.is_empty() and still > 1.0 and (sea < L.top - gap - 0.4 if on == "l" else sea < EYES): say = "Higher"
	elif way.is_empty() and ready:
		if on == "l" and _open_way() and pl > L.top - 0.6:
			if sea < pl - 2.5:
				say = "Tap her other hand"; mk = "tap"
		elif not taught.has("up"):
			if idle > 0.5:
				say = "Keep holding" if short else "Hold and drag up"; mk = "up"
		elif idle > (0.8 if on == "r" else 2.0):
			mk = "up"
			if short: say = "Keep holding"
			elif idle > 4.5: say = "Hold and drag up"
	if say + mk != hint:
		hint = say + mk; var hp := cam.unproject_position(R.palm + Vector3(0, 0.3, 0)) / get_viewport().get_visible_rect().size; print("WAKE hint %s | %s | %.3f %.3f | sea %.1f" % [mk if mk != "" else "-", say, hp.x, hp.y, sea])
	if say != line_to:
		line_k = move_toward(line_k, 0.0, dt * 6.0)
		if line_k <= 0.0:
			line_to = say; line.text = say
	else: line_k = move_toward(line_k, 1.0 if say != "" else 0.0, dt * 2.2)
	line.modulate.a = line_k; title.modulate.a = move_toward(title.modulate.a, 0.0 if (sea > 2.2 or done) else title.modulate.a, dt * 1.2)
	mark_k = move_toward(mark_k, 1.0 if mk != "" else 0.0, dt * 2.5); 
	if mk != "" and mark.get_meta("k", "") != mk:
		mark_t = 0.0; mark.set_meta("k", mk)
	if poke.z >= 0.0: poke.z = poke.z + dt if poke.z < 0.5 else -1.0
	mark_t += dt; mark.queue_redraw(); R.mat.set_shader_parameter("glow", mark_k * (0.55 + 0.45 * sin(now * 3.2)) if mark.get_meta("k", "") == "tap" and on == "l" else 0.55 * clampf(look, 0.0, 1.0))

func _draw_mark() -> void:
	var s := get_viewport().get_visible_rect().size; var c := Color(1, 1, 1); var hp := cam.unproject_position(pos)
	var hello := smoothstep(1.4, 1.9, now) * (1.0 - smoothstep(2.6, 3.6, now)) if on == "l" and not taught.has("up") else 0.0           # once, at the start: here is someone
	for i in 2:                                                                  # her feet are the sea's limit: a ring opens from them when the finger asks for more
		var q := fmod(now * 0.8 + i * 0.5, 1.0); var a := maxf(stop_k, hello) * (1.0 - q) * 0.95
		if a > 0.01: mark.draw_set_transform(hp, 0.0, Vector2(1.0, 0.46)); mark.draw_arc(Vector2.ZERO, lerpf(14.0, 78.0, q), 0.0, TAU, 56, Color(c, a), 4.0, true); mark.draw_set_transform(Vector2.ZERO)
	if poke.z >= 0.0: mark.draw_arc(Vector2(poke.x, poke.y), lerpf(12.0, 46.0, poke.z / 0.5), 0.0, TAU, 40, Color(c, 0.75 * (1.0 - poke.z / 0.5)), 2.5, true)
	if mark_k <= 0.0: return
	if mark.get_meta("k", "") == "up":
		var t := fmod(mark_t, 3.9); var u := smoothstep(0.25, 1.55, t); var a := smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(3.2, 3.7, t)) * mark_k * (0.45 if held else 1.0); var x := s.x * 0.5; var yb := s.y * 0.83; var y := lerpf(yb, s.y * (0.52 if on == "l" else 0.46), u); var pu := 0.5 + 0.5 * sin((t - 1.55) * 5.0) if t > 1.55 else 0.0
		for i in 34: var q := i / 33.0; mark.draw_circle(Vector2(x, lerpf(yb, y, q)), 13.0 * q + 2.0, Color(c, 0.11 * a * q))
		mark.draw_circle(Vector2(x, y), 30.0, Color(c, 0.55 * a), true, -1.0, true); mark.draw_arc(Vector2(x, y), 40.0 + 10.0 * pu, 0.0, TAU, 48, Color(c, (0.95 - 0.35 * pu) * a), 3.5, true)
	else:
		var p := cam.unproject_position(R.palm + Vector3(0, 0.25, 0)); var t := fmod(mark_t, 1.8) / 1.8; mark.draw_arc(p, lerpf(24.0, 74.0, t), 0.0, TAU, 56, Color(c, 0.9 * (1.0 - t) * mark_k), 3.0, true); mark.draw_circle(p, 14.0, Color(c, 0.55 * mark_k), true, -1.0, true)

# full sharpness, lowered only when it truly helps: the middle one of twenty frames says how slow this phone is; the page then gives a smaller canvas (never scaling_3d_scale: in a browser the sea loses its depth with it)
func _pace(ms: float) -> void:
	if auto or shot_dir != "" or fixed or now < tq or not OS.has_feature("web"): return
	fr.append(ms)
	if fr.size() > 20: fr.pop_front()
	if fr.size() < 20 or held: return                                             # (never while a finger is down: the canvas would change under it)
	fr.sort(); var m: float = fr[10]; fr = []
	if was > 0.0 and m > was * 0.92: qk = 1.0; fixed = true; get_viewport().msaa_3d = Viewport.MSAA_2X
	elif m > 24.0 and qk > 0.61: was = m; qk = clampf(qk * sqrt(16.0 / m), 0.6, 0.9); get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	else:
		was = 0.0; tq = now + 1.0; return
	tq = now + 0.5; JavaScriptBridge.eval("window.wakeQ=%.3f" % qk); print("WAKE pace %.0f ms, canvas x%.2f" % [m, qk])

func _shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(shot_dir + "/" + n + ".png")

# LOOK='[{"n":"a","sea":3.4,"l":3.7,"r":2.6,"on":"l","wake":0,"zoom":0}]' SHOT_DIR=... : stills of chosen moments
func _look() -> void:
	set_process(false); white.visible = false; title.visible = false
	for q in JSON.parse_string(OS.get_environment("LOOK")):
		sea = q.get("sea", REST); pl = q.get("l", L.low); pr = q.get("r", R.low); on = q.get("on", "l"); wake = q.get("wake", 0.0); clear = q.get("clear", 0.0); sea_m.set_shader_parameter("clear_k", clear); zoom = q.get("zoom", 0.0); now = q.get("t", 5.0); tx = q.get("tx", 0.0); done = zoom > 0.0
		_layout(); _arms(true); var A: Arm = L if on == "l" else R; pos = A.palm; yaw = q.get("yaw", 0.35); _place(0.0); _small(0.0); hap.seek(0.5, true); sheet.position = Vector3(cam.global_position.x, sea, 0)
		for m in mats: m.set_shader_parameter("sea", sea); m.set_shader_parameter("now", now)
		body_m.set_shader_parameter("wake", wake); var ft := Vector4(pos.x, pos.y, pos.z, 0.42); L.mat.set_shader_parameter("foot", ft); R.mat.set_shader_parameter("foot", ft)
		for i in 3: await get_tree().process_frame
		await _shot(q.n)
	get_tree().quit()

# plays itself: hold and draw up, let go, tap, hold again
func _auto(dt: float) -> void:
	beat_t += dt; var s := get_viewport().get_visible_rect().size; var c := Vector2(s.x * 0.5, s.y * 0.8)
	match beat:
		0: if beat_t > 4.0: _press(c); _step()
		1: _drag(c - Vector2(0, s.y * 0.40 * smoothstep(0.0, 3.0, beat_t))); if beat_t > 4.2: _release(c - Vector2(0, 400)); _step()
		2: if beat_t > 2.6: _tap(cam.unproject_position(R.palm)); _step()
		3: if way.is_empty() and beat_t > 1.0: _step()
		4: if beat_t > 1.0: _press(c); _step()
		5: _drag(c - Vector2(0, s.y * 0.55 * smoothstep(0.0, 3.4, beat_t))); if done: _step()
		6: if beat_t > 13.0: get_tree().quit()
func _step() -> void:
	beat += 1; beat_t = 0.0; print("WAKE beat %d t %.1f sea %.2f l %.2f r %.2f" % [beat, now, sea, pl, pr])
