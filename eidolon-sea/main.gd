extends Node3D
# EIDOLON, the great one in the sea. The wish: the sea over her eyes, and she wakes. The limit: the sea never rises over Ione's feet.
# The means: what the sea covers lives and floats, what it leaves is stone as it was. So Ione must go up, and the great one's own hands,
# floating as anyone's do in the sea, take her. Hold and drag: the sea comes with the finger; let go: it falls; a tap: Ione walks.
# World: x is where the great one faces, y up, z to her right; the eye looks down the corner between x and z. `-- auto` plays it; LOOK takes stills.

const REST := -5.7; const GAP := 0.30; const EYES := 7.75; const HALF := 6.4; const INK := Color(0.36, 0.27, 0.42)
const FLOOR := -0.82; const STEP := 8.16; const DOOR := 8.42; const MID := -0.14

class Arm:                                                                    # shoulder, elbow, wrist; the hand stays level, as a hand that floats
	var S: Vector3; var E: Vector3; var W: Vector3; var P: Vector3; var sg := 1.0; var L1: float; var L2: float; var sk: Skeleton3D; var ids := []; var keys := []; var y := 0.0; var low := 0.0; var top := 0.0
	var e: Vector3; var w: Vector3; var hb: Basis; var palm: Vector3; var heel: Vector3; var tip: Vector3
	static func fr(a: Vector3, b: Vector3) -> Basis: a = a.normalized(); b = (b - a * a.dot(b)).normalized(); return Basis(a, b, a.cross(b))
	func make(J: Dictionary, n: String, s: Skeleton3D, k: Array) -> void:
		sk = s; sg = 1.0 if n == "r" else -1.0; S = v3(J[n + "_up"]); E = v3(J[n + "_fore"]); W = v3(J[n + "_hand"]); P = v3(J["palm_" + n]); L1 = S.distance_to(E); L2 = E.distance_to(W); keys = k; low = k[0][0]; top = k[-1][0]
		for q in ["_up", "_fore", "_hand"]: ids.append(sk.find_bone(n + q))
	static func v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
	# keys: palm's height, wrist x, wrist out from her middle, the hand's turn, its tilt, the elbow's side (x, y, out)
	func key(i: int, h: float) -> float:
		var n := 0
		while n < keys.size() - 2 and h > keys[n + 1][0]: n += 1
		var a: Array = keys[n]; var b: Array = keys[n + 1]; var pa: Array = keys[maxi(n - 1, 0)]; var nb: Array = keys[mini(n + 2, keys.size() - 1)]; var d: float = b[0] - a[0]; var t := clampf((h - a[0]) / d, 0.0, 1.0)
		var ma: float = (b[i] - pa[i]) / maxf(b[0] - pa[0], 0.01) * d; var mb: float = (nb[i] - a[i]) / maxf(nb[0] - a[0], 0.01) * d; var t2 := t * t; var t3 := t2 * t
		return (2 * t3 - 3 * t2 + 1) * a[i] + (t3 - 2 * t2 + t) * ma + (3 * t2 - 2 * t3) * b[i] + (t3 - t2) * mb
	func pose(h: float) -> void:
		y = clampf(h, low, top); hb = Basis(Vector3.UP, key(3, y) * sg) * Basis(Vector3(0, 0, 1), key(4, y)); var po := hb * (P - W); w = Vector3(key(1, y), y - po.y, MID + sg * key(2, y))
		var d := w - S; var r := d.length(); var st := maxf(1.0, r / (0.985 * (L1 + L2))); var a := L1 * st; var b := L2 * st; d /= r; var x := (a * a - b * b + r * r) / (2.0 * r); var o := sqrt(maxf(a * a - x * x, 0.0)); var q := Vector3(key(5, y), key(6, y), sg * key(7, y)); q = (q - d * d.dot(q)).normalized(); e = S + d * x + q * o
		var hinge0 := (E - S).cross(W - E); var hinge := (e - S).cross(w - e); var u0 := (E - S).normalized(); var f0 := (W - E).normalized()
		var bu := fr(e - S, hinge) * fr(u0, hinge0).transposed() * long(u0, st); var bf := fr(w - e, hinge) * fr(f0, hinge0).transposed() * long(f0, st)
		sk.set_bone_pose(ids[0], Transform3D(bu, S)); sk.set_bone_pose(ids[1], Transform3D(bf, e)); sk.set_bone_pose(ids[2], Transform3D(hb, w)); palm = w + po; heel = palm - hb * Vector3(0.62, 0.02, 0); tip = palm + hb * Vector3(0.95, 0.1, 0)
	static func long(a: Vector3, k: float) -> Basis: var m := (k - 1.0) * a; return Basis(Vector3(1, 0, 0) + m * a.x, Vector3(0, 1, 0) + m * a.y, Vector3(0, 0, 1) + m * a.z)

#                    palm   x     out   turn  tilt  elbow's side
const KL := [[-1.45, 2.00, 0.42, 0.10, 0.0, -0.3, -0.4, 1.0], [-0.80, 2.12, 0.50, 0.08, 0.0, -0.3, -0.5, 1.0], [1.40, 2.62, 0.85, 0.03, 0.0, -0.4, -0.8, 0.6], [4.44, 2.68, 1.20, 0.0, 0.0, -0.4, -1.0, 0.25], [6.40, 1.85, 1.45, 0.04, 0.0, 0.2, -0.8, 0.9], [8.16, 0.62, 1.06, 0.0, 0.0, 0.3, -0.4, 1.2]]
const KR := [[-1.45, 0.75, 2.05, -0.55, 0.0, -0.3, -0.4, 1.0], [-0.80, 0.95, 2.05, -0.50, 0.0, -0.3, -0.5, 1.0], [1.40, 2.05, 1.65, 0.02, 0.0, -0.4, -0.8, 0.6], [4.65, 2.68, 1.20, 0.0, 0.0, -0.4, -1.0, 0.25], [6.10, 2.05, 2.00, 0.25, 0.0, 0.0, -1.0, 0.6], [6.90, 1.65, 2.35, 0.35, 0.0, 0.0, -1.0, 0.7]]

var L := Arm.new(); var R := Arm.new(); var pl := -1.45; var pr := -1.45; var afl := false; var afr := false
var sea := REST; var sv := 0.0; var now := 0.0; var mv := 0.0; var held := false; var want := REST; var y0 := 0.0; var s0 := 0.0; var press_at := Vector2.ZERO; var press_t := 0.0; var moved := 0.0; var stop_k := 0.0; var still := 0.0; var short := false
var cam: Camera3D; var size := 22.6; var cy := 0.35; var ty := 0.0; var zoom := 0.0; var mats := []; var great: ShaderMaterial; var sea_m: ShaderMaterial; var back_m: ShaderMaterial; var block: MeshInstance3D
var hero: Node3D; var hap: AnimationPlayer; var hk := 1.0; var at := "balcony"; var pos := Vector3.ZERO; var yaw := 0.0; var way := []; var way_i := 0; var way_u := 0.0; var way_to := ""; var speed := 0.0; var look := 0.0
var done := false; var end_t := 0.0; var wake := 0.0; var clear := 0.0; var idle := 0.0; var taught := {}; var ring := Vector4(0, 0, -1, 0); var poke := Vector3(0, 0, -1)
var ui: CanvasLayer; var title: Label; var line: Label; var white: ColorRect; var logo: Label; var mark: Control; var mark_k := 0.0; var mark_t := 0.0; var mark_what := ""; var line_k := 0.0; var line_to := ""; var hint := ""; var music: AudioStreamPlayer
var auto := false; var shot_dir := ""; var beat := 0; var beat_t := 0.0; var fr := []; var was := 0.0; var tq := 2.0; var fixed := false; var qk := 1.0

func mat(sh: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); m.set_shader_parameter("noise_t", load("res://tex/noise.png")); mats.append(m); return m
func meshes(n: Node) -> Array: return n.find_children("*", "MeshInstance3D", true, false)

func _ready() -> void:
	auto = OS.get_cmdline_user_args().has("auto"); shot_dir = OS.get_environment("SHOT_DIR"); var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/joints.json"))
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.near = 1.0; cam.far = 160.0; add_child(cam); cam.current = true
	var st := GLTFState.new(); var doc := GLTFDocument.new(); doc.append_from_buffer(FileAccess.get_file_as_bytes("res://models/great.glb"), "", st); var b := doc.generate_scene(st); add_child(b); great = mat("great")
	for n in ["stone", "alive", "open", "shade"]: great.set_shader_parameter(n + "_t", load("res://tex/%s.webp" % n))
	for g in meshes(b): g.material_override = great; g.custom_aabb = AABB(Vector3(-12, -12, -12), Vector3(24, 24, 24))
	var sk: Skeleton3D = b.find_children("*", "Skeleton3D", true, false)[0]; L.make(J, "l", sk, KL); R.make(J, "r", sk, KR)
	hero = (load("res://hero/ione.glb") as PackedScene).instantiate(); add_child(hero); var hm := mat("hero"); var box := AABB()
	for g in meshes(hero): g.material_override = hm; box = box.merge(g.get_aabb())
	hk = 1.36 / maxf(box.size.y, 0.1); hap = hero.find_child("AnimationPlayer", true, false); for n in ["walk", "idle"]: hap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	hap.play("idle"); _sea(); _hud(); _arms(); pos = place("balcony"); yaw = 1.2; _eye(0.0)
	if not OS.has_feature("web"):
		music = AudioStreamPlayer.new(); music.stream = load("res://music/still_sea.ogg"); music.volume_db = -30.0; add_child(music)
		if OS.get_environment("NO_MUSIC") == "": music.play(); create_tween().tween_property(music, "volume_db", -5.0, 4.0)
	print("SEA ready"); if OS.get_environment("LOOK") != "": _look()

func _sea() -> void:                                                          # a block of water: its top and the two cut sides toward the eye
	var v := PackedVector3Array(); var n := PackedVector3Array(); var ix := PackedInt32Array(); var N := 40; var q := 2.0 * HALF / N
	for i in N + 1: for j in N + 1: v.append(Vector3(-HALF + i * q, 0, -HALF + j * q)); n.append(Vector3.UP)
	for i in N: for j in N: var a := i * (N + 1) + j; ix.append_array([a, a + N + 1, a + 1, a + 1, a + N + 1, a + N + 2])
	for s in 2:
		var o := v.size()
		for i in N + 1:
			var p := Vector3(HALF, 0, HALF - i * q) if s == 0 else Vector3(-HALF + i * q, 0, HALF)
			for y in [0.0, -30.0]: v.append(Vector3(p.x, y, p.z)); n.append(Vector3(1, 0, 0) if s == 0 else Vector3(0, 0, 1))
		for i in N: var a := o + i * 2; ix.append_array([a, a + 2, a + 1, a + 1, a + 2, a + 3])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	block = MeshInstance3D.new(); block.mesh = m; sea_m = mat("sea"); sea_m.set_shader_parameter("half_w", HALF); block.material_override = sea_m; block.custom_aabb = AABB(Vector3(-20, -40, -20), Vector3(40, 60, 40)); add_child(block)
	back_m = mat("back"); var bq := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(80, 80); bq.mesh = qm; bq.material_override = back_m; cam.add_child(bq); bq.position = Vector3(0, 0, -150)

func _label(px: int, wgt: int) -> Label:
	var l := Label.new(); var f := FontVariation.new(); f.base_font = load("res://fonts/CormorantGaramond-Variable.ttf"); f.variation_opentype = {"wght": wgt}; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", px); l.add_theme_color_override("font_color", INK); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(l); return l
func _hud() -> void:
	ui = CanvasLayer.new(); add_child(ui); title = _label(66, 520); title.text = "Wake her."; title.modulate.a = 0.0; line = _label(48, 640); line.add_theme_color_override("font_color", Color.WHITE); line.modulate.a = 0.0
	mark = Control.new(); mark.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(mark); mark.draw.connect(_draw_mark)
	white = ColorRect.new(); white.color = Color(1.0, 0.965, 0.93); white.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(white); logo = _label(92, 420); logo.text = "EIDOLON"; logo.modulate.a = 0.0
	create_tween().tween_property(white, "modulate:a", 0.0, 2.0).set_trans(Tween.TRANS_SINE); var t := create_tween(); t.tween_interval(1.1); t.tween_property(title, "modulate:a", 1.0, 1.3)
func _layout() -> void:
	var s := get_viewport().get_visible_rect().size; title.position = Vector2(0, s.y * 0.038); title.size = Vector2(s.x, 90); line.position = Vector2(0, s.y * 0.905); line.size = Vector2(s.x, 66); white.size = s; logo.position = Vector2(0, s.y * 0.40); logo.size = Vector2(s.x, 120)

func _eye(dt: float) -> void:
	var s := get_viewport().get_visible_rect().size; var asp := s.x / maxf(s.y, 1.0); var z := smoothstep(0.0, 1.0, zoom); var h := lerpf(maxf(size, 11.6 / asp), maxf(12.5, 7.2 / asp), z); ty += (0.022 * sin(now * 0.35) - ty) * minf(1.0, dt * 2.0)
	var B := Basis(Vector3.UP, PI * 0.25 + ty) * Basis(Vector3.RIGHT, -deg_to_rad(30.0)); cam.size = h; cam.global_transform = Transform3D(B, B.z * 70.0 + B.y * lerpf(cy, 5.9, z))
	var px := h / maxf(float(get_viewport().get_visible_rect().size.y), 1.0) * (get_viewport().get_visible_rect().size.y / maxf(get_window().size.y, 1.0)); sea_m.set_shader_parameter("px_u", px)
	var c := cam.unproject_position(Vector3(-0.4, 7.6, -0.1)) / s; back_m.set_shader_parameter("sun", Vector2(c.x + 0.05, c.y)); back_m.set_shader_parameter("sun_r", 2.55 / (h * asp)); sea_m.set_shader_parameter("sun", Vector2(c.x + 0.05, c.y))

func _arms() -> void: L.pose(pl); R.pose(pr)
func place(n: String) -> Vector3:
	match n:
		"balcony": return Vector3(1.36, FLOOR, MID)
		"hand": return L.palm
	return Vector3(-0.17, DOOR, MID - 0.10)
func open(a: String, b: String) -> bool:                                      # may she go from a to b now
	if a == b: return false
	if a != "hand" and b != "hand": return false
	var o := b if a == "hand" else a; return absf(pl - (FLOOR if o == "balcony" else STEP)) < 0.45
func road(a: String, b: String) -> Array:
	var o := b if a == "hand" else a; var r := []
	if o == "balcony": r = [place(o), Vector3(1.58, FLOOR, lerpf(MID, L.heel.z, 0.35)), L.heel, L.palm]
	else: r = [place(o), Vector3(0.02, STEP + 0.12, MID - 0.22), L.heel, L.palm]
	if a == "hand": r.reverse()
	return r

# ---- the finger
const NONE := -(1 << 40)
var finger := NONE
func _notification(w: int) -> void:
	if (w == NOTIFICATION_APPLICATION_FOCUS_OUT or w == NOTIFICATION_WM_WINDOW_FOCUS_OUT) and held: finger = NONE; held = false; sv = minf(sv, 0.0)
func _unhandled_input(e: InputEvent) -> void:                                 # (an iPhone's browser numbers its touches as it likes: the newest finger plays)
	if e is InputEventScreenTouch:
		if e.pressed: finger = e.index; _press(e.position)
		elif e.index == finger: finger = NONE; _release(e.position)
	elif e is InputEventScreenDrag and e.index == finger: _drag(e.position)
func _press(p: Vector2) -> void:
	if done:
		if end_t > 11.5: get_tree().reload_current_scene()
		return
	held = true; y0 = p.y; s0 = sea; want = s0; press_t = 0.0; moved = 0.0; press_at = p
func _drag(p: Vector2) -> void:
	if not held: return
	moved = maxf(moved, p.distance_to(press_at)); want = s0 + (y0 - p.y) / get_viewport().get_visible_rect().size.y * cam.size / 0.866 * 1.3
	if moved > 26.0: idle = 0.0
func _release(p: Vector2) -> void:
	if not held: return
	held = false; sv = minf(sv, 0.0); short = moved > 90.0
	if moved < 26.0: _tap(p)
func _tap(p: Vector2) -> void:
	if not way.is_empty() or done: return
	poke = Vector3(p.x, p.y, 0.0); var best := ""; var bd := 1e9
	for n in ["balcony", "hand", "temple"]:
		var d := p.distance_to(cam.unproject_position(place(n) + Vector3(0, 0.5, 0))); if n == "hand": d = minf(d, p.distance_to(cam.unproject_position(L.tip)))
		if d < bd: bd = d; best = n
	if bd > 2.6 * get_viewport().get_visible_rect().size.y / cam.size or best == at: return
	if not open(at, best): look = 1.5; return
	way = road(at, best); way_i = 0; way_u = 0.0; way_to = best; taught[best] = true; idle = 0.0

func cap() -> float:                                                          # the sea's limit: Ione's feet; on the floating hand, as high as it can go
	if not way.is_empty(): return minf(minf(pl, FLOOR if way_to == "balcony" or at == "balcony" else STEP), pos.y) - GAP
	return (L.top if at == "hand" else pos.y) - GAP

func _process(dt: float) -> void:
	_pace(dt * 1000.0); dt = minf(dt, 0.25); now += dt; idle += dt; press_t += dt; _layout(); if auto: _auto(dt)
	var c := cap(); var to := REST; var w := 2.6; var lim := 99.0
	if held and not done: to = clampf(want, REST - 0.1, c); w = 6.5; lim = 8.5
	elif done: to = STEP + 0.15 + 0.03 * sin(now * 0.9); w = 3.0
	if held and press_t < 0.12 and moved < 14.0: to = sea
	var n := maxi(1, ceili(dt / 0.012))
	for i in n: var q := dt / n; sv = clampf(sv + (w * w * (to - sea) - 2.0 * w * sv) * q, -99.0, lim); sea += sv * q
	stop_k = move_toward(stop_k, 1.0 if held and way.is_empty() and not done and want > c + 0.35 and sea > c - 0.4 else 0.0, dt * 2.5); still = still + dt if held and absf(sv) < 0.25 else 0.0; mv += (clampf(absf(sv) / 9.0, 0.0, 1.0) - mv) * minf(1.0, dt * 3.0)
	# her hands float: while the sea is held they go with it, up and down; let go, it leaves them and they are stone where they are
	var live := held or done; afl = live and way.is_empty() and (sea + GAP >= pl - 0.02 or (afl and sv < 0.0)); afr = live and (sea + GAP >= pr - 0.02 or (afr and sv < 0.0))
	if afl: pl = clampf(sea + GAP, L.low, L.top)
	if afr: pr = clampf(sea + GAP, R.low, R.top)
	_arms(); _small(dt); _finish(dt); _eye(dt); _teach(dt); block.position.y = sea
	if ring.z >= 0.0: ring.z = ring.z + dt if ring.z < 4.0 else -1.0
	_give()
func _give() -> void:
	for m in mats: m.set_shader_parameter("sea", sea); m.set_shader_parameter("now", now); m.set_shader_parameter("mv", mv)
	sea_m.set_shader_parameter("ring", ring); sea_m.set_shader_parameter("clear_k", clear); great.set_shader_parameter("wake", wake); great.set_shader_parameter("foot", Vector4(pos.x, pos.y, pos.z, 0.42)); back_m.set_shader_parameter("warm", clear)

func _small(dt: float) -> void:
	if not way.is_empty():
		var a: Vector3 = way[way_i]; var b: Vector3 = way[way_i + 1]; var d := b - a; var len := maxf(d.length(), 0.01); var hop := way_i == 1; speed = move_toward(speed, 1.75, dt * 5.0); way_u += speed * dt / len
		if Vector2(d.x, d.z).length() > 0.02: yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 9.0))
		var u := clampf(way_u, 0.0, 1.0); pos = a.lerp(b, u) + Vector3(0, (0.13 * len + 0.06) * 4.0 * u * (1.0 - u), 0) * float(hop)
		if way_u >= 1.0:
			way_i += 1; way_u = 0.0
			if way_i >= way.size() - 1: way = []; at = way_to; idle = 0.0; print("SEA at %s" % at)
		if hap.current_animation != "walk": hap.play("walk", 0.2)
		hap.speed_scale = speed / (0.81 * hk) * (0.35 if hop else 1.0)
	else:
		pos = place(at); speed = 0.0; if hap.current_animation == "walk": hap.speed_scale = 1.0; hap.play("idle", 0.3)
		look = maxf(0.0, look - dt); var y := 1.15 if at == "balcony" else (0.7 if at == "hand" and pl < 5.0 else (-1.2 if at == "hand" else 0.8)); if held and at != "temple": y = 0.75
		yaw = lerp_angle(yaw, y + 0.5 * sin(now * 14.0) * clampf(look - 1.0, 0.0, 0.5), 1.0 - exp(-dt * 3.0))
	hero.global_transform = Transform3D(Basis(Vector3.UP, yaw - PI * 0.5).scaled(Vector3.ONE * hk), pos)

func _finish(dt: float) -> void:
	if not done and at == "temple" and way.is_empty() and sea > EYES: done = true; held = false; end_t = 0.0; ring = Vector4(0.4, MID, 0.0, 0.5); print("SEA end")
	if not done: return
	end_t += dt; var t := end_t; clear = smoothstep(0.4, 3.0, t); zoom = clampf((t - 0.5) / 4.5, 0.0, 1.0); wake = smoothstep(2.2, 2.9, t)
	if t > 5.6 and t < 5.95: wake = 1.0 - sin((t - 5.6) / 0.35 * PI)
	white.modulate.a = smoothstep(8.0, 10.0, t) * 0.97; logo.modulate.a = smoothstep(9.4, 10.6, t)

# what to do next, shown only while it is new or she waits
func _teach(dt: float) -> void:
	var say := ""; var mk := ""; var s := get_viewport().get_visible_rect().size
	if done: say = "Again" if end_t > 11.5 else ""
	elif way.is_empty() and now > 2.4:
		var next := "hand" if at == "balcony" else ("temple" if at == "hand" else ""); var can := next != "" and open(at, next)
		if held:
			if can and sea > cap() - 0.25: say = "Let go"
			elif not taught.has("up") or idle > 3.0: say = "Drag up"; mk = "up"
			if sea > -2.0: taught["up"] = true
		elif can: say = ("Tap her hand" if next == "hand" else "Tap the temple") if idle > 0.4 else ""; mk = "tap:" + next if idle > 0.4 else ""
		elif idle > (0.4 if not taught.has("up") or at != "balcony" else 1.5): say = "Hold and drag up"; mk = "up"
	if say + mk != hint: hint = say + mk; var hp := cam.unproject_position(place(mk.substr(4)) + Vector3(0, 0.3, 0)) / s if mk.begins_with("tap") else Vector2.ZERO; print("SEA hint %s | %s | %.3f %.3f | sea %.1f" % [mk if mk != "" else "-", say, hp.x, hp.y, sea])
	if say != line_to:
		line_k = move_toward(line_k, 0.0, dt * 6.0)
		if line_k <= 0.0: line_to = say; line.text = say
	else: line_k = move_toward(line_k, 1.0 if say != "" else 0.0, dt * 2.4)
	line.modulate.a = line_k; line.add_theme_color_override("font_color", INK if done else Color.WHITE); title.modulate.a = move_toward(title.modulate.a, 0.0 if at != "balcony" or done else title.modulate.a, dt * 1.2)
	mark_k = move_toward(mark_k, 1.0 if mk != "" else 0.0, dt * 2.6); if mk != "" and mark_what != mk: mark_t = 0.0; mark_what = mk
	if poke.z >= 0.0: poke.z = poke.z + dt if poke.z < 0.5 else -1.0
	mark_t += dt; mark.queue_redraw()

func _draw_mark() -> void:
	var s := get_viewport().get_visible_rect().size; var c := Color(1, 1, 1); var hp := cam.unproject_position(pos)
	for i in 2:                                                               # her feet are the sea's limit: a ring opens from them when the finger asks for more
		var q := fmod(now * 0.8 + i * 0.5, 1.0); var a := stop_k * (1.0 - q) * 0.95
		if a > 0.01: mark.draw_set_transform(hp, 0.0, Vector2(1.0, 0.5)); mark.draw_arc(Vector2.ZERO, lerpf(12.0, 70.0, q), 0.0, TAU, 56, Color(c, a), 4.0, true); mark.draw_set_transform(Vector2.ZERO)
	if poke.z >= 0.0: mark.draw_arc(Vector2(poke.x, poke.y), lerpf(12.0, 46.0, poke.z / 0.5), 0.0, TAU, 40, Color(c, 0.75 * (1.0 - poke.z / 0.5)), 2.5, true)
	if mark_k <= 0.0: return
	if mark_what == "up":
		var t := fmod(mark_t, 3.4); var u := smoothstep(0.25, 1.5, t); var a := smoothstep(0.0, 0.3, t) * (1.0 - smoothstep(2.7, 3.2, t)) * mark_k * (0.5 if held else 1.0); var x := s.x * 0.5; var yb := s.y * 0.87; var y := lerpf(yb, s.y * 0.56, u)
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
	if was > 0.0 and m > was * 0.92: qk = 1.0; fixed = true; get_viewport().msaa_3d = Viewport.MSAA_2X
	elif m > 24.0 and qk > 0.61: was = m; qk = clampf(qk * sqrt(16.0 / m), 0.6, 0.9); get_viewport().msaa_3d = Viewport.MSAA_2X
	else: was = 0.0; tq = now + 1.0; return
	tq = now + 0.5; JavaScriptBridge.eval("window.wakeQ=%.3f" % qk); print("SEA pace %.0f ms, canvas x%.2f" % [m, qk])

func _shot(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(shot_dir + "/" + n + ".png")
func _look() -> void:                                                         # LOOK='[{"n":"a","sea":3,"l":3,"r":3,"at":"hand"}]' SHOT_DIR=...
	set_process(false); white.visible = false; title.visible = false
	for q in JSON.parse_string(OS.get_environment("LOOK")):
		sea = q.get("sea", REST); pl = q.get("l", L.low); pr = q.get("r", R.low); at = q.get("at", "balcony"); wake = q.get("wake", 0.0); clear = q.get("clear", 0.0); zoom = q.get("zoom", 0.0); now = q.get("t", 5.0)
		_layout(); _arms(); pos = place(at); yaw = q.get("yaw", 0.8); _eye(0.0); hero.global_transform = Transform3D(Basis(Vector3.UP, yaw - PI * 0.5).scaled(Vector3.ONE * hk), pos); hap.seek(0.5, true); block.position.y = sea; _give()
		for i in 3: await get_tree().process_frame
		await _shot(q.n)
	get_tree().quit()

func _auto(dt: float) -> void:                                                # plays itself
	beat_t += dt; var s := get_viewport().get_visible_rect().size; var c := Vector2(s.x * 0.5, s.y * 0.85)
	match beat:
		0: if beat_t > 3.6: _press(c); _beat()
		1: _drag(c - Vector2(0, s.y * 0.30 * smoothstep(0.0, 2.2, beat_t))); if beat_t > 3.2: _release(c - Vector2(0, 400)); _beat()
		2: if beat_t > 2.0: _tap(cam.unproject_position(L.palm)); _beat()
		3: if way.is_empty() and beat_t > 1.0: _beat()
		4: if beat_t > 0.8: _press(c); _beat()
		5: _drag(c - Vector2(0, s.y * 0.62 * smoothstep(0.0, 3.0, beat_t))); if beat_t > 4.0: _release(c - Vector2(0, 700)); _beat()
		6: if beat_t > 2.2: _tap(cam.unproject_position(place("temple") + Vector3(0, 0.5, 0))); _beat()
		7: if way.is_empty() and beat_t > 1.0: _beat()
		8: if beat_t > 0.8: _press(c); _beat()
		9: _drag(c - Vector2(0, s.y * 0.66 * smoothstep(0.0, 3.0, beat_t))); if done: _beat()
		10: if beat_t > 12.0: get_tree().quit()
func _beat() -> void: beat += 1; beat_t = 0.0; print("SEA beat %d t %.1f sea %.2f l %.2f at %s" % [beat, now, sea, pl, at])
