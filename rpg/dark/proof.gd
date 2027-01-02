extends Node3D
## The proof of the dark look: the drowned nave, the Knight's hands, a Hollow, the Flayed Hound and the Executioner, played from a written score (24 s).
## Without settings it plays in real time, over and over (so does the web page).
##   out=<png> t=3,6.5,..  pictures at these seconds, on one sheet with cols=   (each=<folder>: one file for each instead)    zoom=
##   film=<folder> from=<frame> to=<frame>   30 pictures a second at art size          nohands=1  at=x,y,z,yaw,pitch: another camera
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const Build := preload("res://dark/nave/build.gd")
const Fx := preload("res://dark/fx.gd")
const DT := 1.0 / 30.0
const END := 23.6
## The way of the eye: [second, x, y, z, yaw, pitch]
const WAY := [
	[-1.0, 0.75, 1.60, 7.75, 2.0, 5.0], [0.0, 0.70, 1.60, 7.4, 2.0, 5.0], [1.4, 0.45, 1.60, 5.9, 3.0, 4.0], [2.8, 0.20, 1.62, 4.1, 2.0, 2.0], [4.2, 0.10, 1.62, 2.3, 1.5, 0.0], [5.2, 0.12, 1.62, 1.45, 3.0, -1.0], [6.2, 0.10, 1.60, 1.15, 9.0, -3.0],
	[6.5, 0.10, 1.60, 1.28, 8.0, -3.0], [6.9, 0.08, 1.58, 0.95, 3.0, -4.0], [7.5, 0.06, 1.57, 0.70, 2.0, -6.0], [8.2, 0.06, 1.55, 0.45, 2.0, -11.0], [8.8, 0.06, 1.58, 0.45, 3.0, -15.0], [9.6, 0.10, 1.62, 0.45, 12.0, -5.0], [10.7, 0.15, 1.62, 0.45, 14.0, -4.0], [11.6, 0.20, 1.58, 0.50, 12.0, -6.0],
	[12.0, 0.25, 1.58, 0.55, 11.0, -6.0], [12.6, 0.15, 1.55, 0.25, 9.0, -13.0], [13.5, 0.14, 1.58, 0.08, 10.0, -12.5], [14.4, -0.15, 1.62, -1.0, 2.0, 5.0], [15.4, -0.45, 1.62, -2.5, -1.0, 12.0], [16.4, -0.70, 1.62, -3.6, -4.0, 6.0], [17.6, -0.80, 1.62, -4.1, -5.0, 3.0], [19.0, -0.80, 1.62, -4.2, -5.5, 3.0], [20.6, -0.75, 1.58, -4.1, -6.0, 7.0], [22.0, -0.66, 1.46, -4.35, -5.5, 14.0], [23.4, -0.62, 1.38, -4.5, -5.5, 17.0], [25.0, -0.62, 1.38, -4.5, -5.5, 17.0]]
var a := {}
var look: Look
var light: Light
var place: Build
var fx: Fx
var hands: Node3D
var hollow: Node3D
var hound: Node3D
var exe: Node3D
var t := 0.0
var _was := -1.0
var _bob := 0.0
var _last := Transform3D()
var _shake := 0.0
var _push := Vector2.ZERO
var _pushv := Vector2.ZERO
var _live := false
var _hold := 0.0
var _acc := 0.0
var _hp := Vector3.ZERO
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	look = Look.new(); add_child(look); look.set_process(false); light = Light.new(); add_child(light); place = Build.new(); look.world.add_child(place); place.build(light)
	fx = Fx.new(); look.world.add_child(fx); fx.setup(light, Vector2(look.art)); look.resized.connect(func(): fx.size(Vector2(look.art)); _motes()); _motes()
	fx.floor_ = func(p: Vector3) -> float: return ground(p.z) if absf(p.x) < 4.2 else 0.0
	light.every = 1 if a.has("film") else 2
	begin()
	if a.has("film"): _film()
	elif a.has("out") or a.has("each"): _pictures()
	else: _up()
func _up() -> void:                                              # in real time; on the web page the settings stand behind the # and the curtain is lifted. start=<second> begins there, hold=1 stays there
	var n: Variant = JavaScriptBridge.get_interface("Net") if OS.has_feature("web") else null
	if n: for x in str(n.args).split("&", false): var k := x.split("=", true, 1); if k.size() == 2: a[k[0]] = k[1]
	while t < float(a.get("start", "0")): advance(DT)
	await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame
	if n: n.up()
	_live = not a.has("hold")
	print("proof ", look.art, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
func _motes() -> void: for m in place.find_children("*", "MultiMeshInstance3D", true, false): if m.material_override is ShaderMaterial and m.material_override.shader.resource_path.ends_with("mote.gdshader"): m.material_override.set_shader_parameter("art", Vector2(look.art))

static func ground(z: float) -> float: return 0.0 if z > -10.2 else 0.17 if z > -10.62 else 0.34 if z > -11.04 else 0.51

func begin() -> void:                                            # everybody to their places
	seed(7); rng.seed = 3; t = 0.0; _was = -1.0; _bob = 0.0; _shake = 0.0; _hold = 0.0; light.time = 2.0
	for n in [hands, hollow, hound, exe]: if is_instance_valid(n): n.queue_free()
	hands = load("res://dark/arms/hands.gd").new(); look.cam.add_child(hands); hands.setup("knight"); hands.visible = not a.has("nohands")
	hollow = load("res://dark/hollow/hollow.gd").new(); look.world.add_child(hollow); hollow.setup(2, 1.0); hollow.set_process(false)
	hound = load("res://dark/beasts/hound.gd").new(); look.world.add_child(hound); hound.setup(3); hound.last = 1.9; hound.set_process(false); hound.visible = false
	exe = load("res://dark/beasts/executioner.gd").new(); look.world.add_child(exe); exe.setup(1); exe.trail = 0.34; exe.set_process(false)
	_eye(0.0, DT); _last = look.cam.transform
	for i in 45: hands.move(0.0, 0.0, Vector2.ZERO, 0.0, DT); _hollow(0.0, DT); _exe(0.0, DT)

func _process(dt: float) -> void:
	if not _live: return
	advance(clampf(dt, 0.001, 0.05))
	if t > END + 2.0: begin()

func advance(real: float) -> void:
	var dt := real                                               # a blow that lands holds the time for a moment
	if _hold > 0.0: _hold -= real; dt *= 0.12
	_was = t; t += dt
	_score(); _eye(t, dt); _hollow(t, dt); _hound(t, dt); _exe(t, dt); fx.step(dt if _hold <= 0.0 else dt * 3.0)
	var p := look.cam.global_position; var fw := -look.cam.global_basis.z * Vector3(1, 0, 1); fw = fw.normalized()
	var b: Array = []; if hollow and is_instance_valid(hollow): b += hollow.capsules()
	if is_instance_valid(hound) and hound.visible: b += hound.capsules()
	b += exe.capsules(); var me := p - fw * 0.22                    # the one who looks throws a shadow too
	var rt := fw.cross(Vector3.UP); b += [[Vector3(me.x, 1.62, me.z), Vector3(me.x, 1.70, me.z), 0.13], [Vector3(me.x, 0.85, me.z), Vector3(me.x, 1.35, me.z), 0.19], [me + rt * 0.12 - Vector3.UP * 0.8, Vector3(me.x, 0.05, me.z) + rt * 0.13, 0.08], [me - rt * 0.12 - Vector3.UP * 0.8, Vector3(me.x, 0.05, me.z) - rt * 0.13, 0.08]]
	look.air.set_shader_parameter("bank", Vector4(-2.4, 0.55, -8.3, 2.7)); look.air.set_shader_parameter("bank_k", line(t, [[0.0, 0.10], [7.0, 0.10], [9.0, 0.75], [10.5, 0.75], [14.5, 0.0]]))
	look.air.set_shader_parameter("shafts", line(t, [[0.0, 1.0], [13.0, 1.0], [16.0, 0.78]]))
	light.bodies = b; light.tick(real, p); look._process(real)
func at(s: float) -> bool: return _was < s and t >= s

# ------------------------------------------------------------------ the eye
func _eye(s: float, dt: float) -> void:
	if a.has("at"): var q: PackedStringArray = str(a.at).split(","); look.cam.position = Vector3(float(q[0]), float(q[1]), float(q[2])); look.cam.rotation = Vector3(deg_to_rad(float(q[4])), deg_to_rad(float(q[3])), 0); hands.move(0, 0, Vector2.ZERO, 0, dt); return
	var i := 0
	while i < WAY.size() - 2 and s >= WAY[i + 1][0]: i += 1
	var k := clampf((s - WAY[i][0]) / (WAY[i + 1][0] - WAY[i][0]), 0.0, 1.0); var v := []
	for j in range(1, 6): v.append(_curve(i, j, k))
	var p := Vector3(v[0], v[1], v[2]); var from := _last.origin; var sp := Vector2(p.x - from.x, p.z - from.z).length() / dt if s > 0.0 else 0.0; _bob += sp * dt * 4.1
	_shake = maxf(0.0, _shake - dt * 2.6); var h := _shake * _shake; _pushv += (-_push * 170.0 - _pushv * 17.0) * dt; _push += _pushv * dt
	var w := clampf(sp / 1.4, 0.0, 1.0); var y: float = deg_to_rad(v[3]) + _push.x + h * 0.012 * sin(s * 83.0); var x: float = deg_to_rad(v[4]) + _push.y + h * 0.014 * sin(s * 71.0 + 1.0) + 0.0022 * sin(_bob * 2.0) * w
	var tr := Transform3D(Basis.from_euler(Vector3(x, y, h * 0.010 * sin(s * 61.0) + 0.0025 * sin(_bob) * w)), p + Vector3(0, ground(p.z) - 0.020 * absf(cos(_bob)) * w + 0.004 * sin(s * 1.5), 0))
	look.cam.transform = tr; var old := _last.basis.get_euler(); hands.move(sp * 2.6, _bob, Vector2(angle_difference(old.y, y), x - old.x) if s > 0.0 else Vector2.ZERO, 0.0, dt); _last = Transform3D(tr.basis, p)
func _curve(i: int, j: int, k: float) -> float:                 # through all keys, without jumps in speed
	var p0: float = WAY[i][j]; var p1: float = WAY[i + 1][j]; var d: float = WAY[i + 1][0] - WAY[i][0]; var m0 := 0.0; var m1 := 0.0
	if i > 0: m0 = _slope(i, j)
	if i + 2 < WAY.size(): m1 = _slope(i + 1, j)
	var k2 := k * k; var k3 := k2 * k; return (2 * k3 - 3 * k2 + 1) * p0 + (k3 - 2 * k2 + k) * d * m0 + (-2 * k3 + 3 * k2) * p1 + (k3 - k2) * d * m1
func _slope(i: int, j: int) -> float:                            # never past the keys
	var l: float = (WAY[i][j] - WAY[i - 1][j]) / (WAY[i][0] - WAY[i - 1][0]); var r: float = (WAY[i + 1][j] - WAY[i][j]) / (WAY[i + 1][0] - WAY[i][0]); return 0.0 if l * r <= 0.0 else 2.0 * l * r / (l + r)
func knock(x: float, y: float, shake: float) -> void: _pushv += Vector2(x, y); _shake = minf(1.0, _shake + shake); _hold = 0.05 + 0.05 * shake
func ahead(d: float, up := 0.0, right := 0.0) -> Vector3: var b := look.cam.global_basis; return look.cam.global_position - b.z * d + b.y * up + b.x * right

# ------------------------------------------------------------------ the score
func _score() -> void:
	if at(5.75): hands.act("shieldup")
	if at(6.32): hands.act("block"); var p := ahead(0.95, -0.06, -0.02); fx.sparks(p, look.cam.global_basis.z * 0.5 + Vector3(0.1, 0.55, 0), 46, 5.0); fx.flash(p + Vector3(0, 0.1, 0.0), Color(1, 0.62, 0.30), 4.5, 0.20); fx.dust(p, 3, 0.2); knock(0.25, 0.5, 0.75)
	if at(6.72): hands.act("shielddn")
	if at(6.80): hands.act("swing")
	if at(6.95): _cut_hollow(Vector3(-1.0, 0.1, -0.3), 0.30)
	if at(7.38): hands.act("swing2")
	if at(7.53): _cut_hollow(Vector3(1.0, 0.4, -0.3), 0.30)
	if at(8.02): hands.act("heavy")
	if at(8.27): _cut_hollow(Vector3(0.0, -0.9, -0.6), 0.65, Vector3(0.05, 0.95, 0.42), 48); hollow.die(); hollow._die = 0.236
	if at(8.62): fx.dust(hollow.position + Vector3(0, 0.15, 0), 7, 0.55, Color(0.20, 0.21, 0.23), 0.9, 0.6)
	if at(9.0): fx.drops(hollow.position, 16)
	if at(8.5): hound.visible = true
	if at(11.82): hands.act("bash")
	if at(11.97): var p := ahead(1.05, -0.02, 0.10); fx.sparks(p, look.cam.global_basis.z * 0.2 + Vector3(0.45, 0.6, 0), 54, 5.0); fx.chips(p, -look.cam.global_basis.z * 0.5, 10, Color(0.13, 0.02, 0.016)); fx.flash(p + Vector3(0, 0.15, 0), Color(1, 0.60, 0.30), 4.5, 0.22); fx.dust(p, 5, 0.3); knock(-0.2, 0.6, 0.85); hound.hurt(Vector3(0, 0, -1))
	if at(12.42): hands.act("heavy")
	if at(12.67): var p := _tip(0.75); fx.sparks(p, Vector3(0.3, 0.8, 0.3), 22, 4.0); fx.chips(p, Vector3(0.2, 0.4, -0.6), 16, Color(0.15, 0.02, 0.016)); fx.flash(p + Vector3(0, 0.3, 0.2), Color(1, 0.55, 0.26), 1.5, 0.16); fx.drops(Vector3(p.x, 0, p.z), 14); knock(0.0, -0.7, 0.8); hound.hurt(Vector3(0, 0, -1)); hound.die()
	if at(13.15): fx.dust(hound.position + hound.basis.z * 0.4, 6, 0.5, Color(0.20, 0.21, 0.23), 0.7, 0.5); fx.drops(hound.position, 14)
	if t > 17.0 and t < 20.5:                                     # the stone scrapes over the flags
		var q: Transform3D = exe.anchors.hand.global_transform; var c := Vector3(q.origin.x, ground(q.origin.z) + 0.03, q.origin.z); var pull := maxf(0.0, sin(exe._gait * TAU + 0.5))
		if pull > 0.25: fx.sparks(c + Vector3(rng.randf_range(-0.45, 0.25), 0.02, rng.randf_range(0.35, 0.6)), Vector3(rng.randf_range(-0.7, 0.2), 0.85, 0.35), 4 + int(rng.randf() * 12.0 * pull), 4.8, Color(7.0, 2.6, 0.4), 0.9, 0.7)
		if rng.randf() < 0.22 * pull: fx.dust(c + Vector3(0, 0.08, -0.1), 1, 0.45)
		fx.flash(c + Vector3(-0.1, 0.18, 0.62), Color(1, 0.5, 0.2), 5.5 * pull * (0.6 + 0.4 * rng.randf()), 0.10)
func _tip(k: float) -> Vector3: return hands.weapon.global_transform * Vector3(0, 0.9 * k, 0)
func _cut_hollow(way: Vector3, shake: float, where := Vector3(0, 1.22, 0.16), n := 30) -> void:
	var p := hollow.position + where; var w := look.cam.global_basis * way; fx.sparks(p, w * 0.8 + Vector3(0, 0.35 if n < 40 else 1.1, 0.25), n, 5.0); fx.chips(p, w, 10); fx.dust(p, 4, 0.28, Color(0.24, 0.22, 0.20)); fx.flash(p + Vector3(0, 0.1, 0.5), Color(1, 0.60, 0.30), 1.2, 0.14); hollow.hurt(w); knock(-way.x * 0.12, way.y * 0.25, shake)

# ------------------------------------------------------------------ the three
static func line(s: float, keys: Array) -> Variant:              # [[second, value], ...] softly
	var i := 0
	while i < keys.size() - 2 and s >= keys[i + 1][0]: i += 1
	var k := clampf((s - keys[i][0]) / (keys[i + 1][0] - keys[i][0]), 0.0, 1.0); if keys[i].size() < 3: k = k * k * (3.0 - 2.0 * k)
	return lerp(keys[i][1], keys[i + 1][1], k)
func _hollow(s: float, dt: float) -> void:
	if not is_instance_valid(hollow): return
	hollow.step_ = dt
	if hollow._die >= 0.0: hollow._process(dt); return
	hollow._next = 9.0; hollow._tw = Vector3(line(s, [[2.9, 0.0], [3.15, -0.1]]), line(s, [[2.9, 0.0], [3.15, 1.0], [3.7, 1.0], [4.5, 0.0]]), line(s, [[2.9, 0.0], [3.15, 0.45], [3.7, 0.4], [4.6, 0.0]]))
	if at(3.0) or at(3.6): hollow._twitch = 1.0
	hollow.position = Vector3(line(s, [[3.4, -0.35], [5.3, 0.16], [6.34, 0.24], [7.0, 0.10]]), 0, line(s, [[3.5, -2.5, 1], [5.3, -1.45], [6.20, -1.55, 1], [6.34, -0.98], [6.46, -0.98], [6.80, -1.35], [6.95, -1.35], [7.15, -1.48], [7.53, -1.48], [7.80, -1.62], [8.3, -1.55]]))
	hollow.rotation.y = line(s, [[3.35, PI], [4.6, 0.05], [5.6, -0.10], [6.3, -0.14], [7.0, 0.0]])
	var st := "idle"; var k := s
	if s > 3.4 and s < 5.3: st = "walk"; k = s - 3.4
	elif s >= 5.3 and s < 6.20: st = "wind"; k = (s - 5.3) / 0.9
	elif s >= 6.20 and s < 6.50: st = "strike"; k = (s - 6.20) / 0.42
	elif s >= 6.50 and s < 7.60: st = "idle"
	elif s >= 7.60: st = "stun"; k = clampf((s - 7.60) / 2.6, 0.0, 0.8)
	hollow.set_state(st, k)
func _hound(s: float, dt: float) -> void:
	if not is_instance_valid(hound) or not hound.visible: return
	var from := Vector3(-1.25, 0, -7.6); var mid := Vector3(-0.42, 0, -4.35); var hit := Vector3(-0.02, 0, -2.15); var out := Vector3(-0.50, 0, -2.30)
	hound.position = line(s, [[8.5, from, 1], [10.8, mid], [11.65, mid + Vector3(-0.05, 0, -0.2), 1], [12.00, hit], [12.40, out], [13.2, out]])
	var eye := look.cam.global_position; hound.rotation.y = atan2(eye.x - hound.position.x, eye.z - hound.position.z) + line(s, [[8.5, 0.35], [10.2, 0.3], [11.0, 0.12], [12.0, 0.0], [12.4, 0.5]]) if s < 12.7 else hound.rotation.y
	if s < 10.8: hound.set_state("walk", 0.0)
	elif s < 11.65: hound.set_state("wind", (s - 10.8) / 0.85)
	elif s < 11.98: hound.set_state("strike", (s - 11.65) / 0.42)
	elif s < 12.3: hound.set_state("hurt", 0.0)
	else: hound.set_state("stun", 0.0)
	hound.step(dt); if hound.is_queued_for_deletion(): hound = null
func _exe(s: float, dt: float) -> void:
	var z: float = line(s, [[16.2, -11.75, 1], [20.4, -8.70]]); var y := lerpf(0.51, 0.0, clampf((z + 11.10) / 0.95, 0.0, 1.0)); exe.position = Vector3(line(s, [[16.2, -0.05, 1], [20.4, -0.30]]), y, z); exe.rotation.y = line(s, [[16.0, 0.02], [17.0, 0.05], [20.2, 0.02], [21.2, -0.20]])
	if s < 14.2: exe.set_state("rise", 0.0)
	elif s < 16.2: exe.set_state("rise", (s - 14.2) / 2.0)
	elif s < 20.4: exe.set_state("walk", 0.0)
	else: exe.set_state("wind", minf((s - 20.4) / 2.6, 0.88))
	exe.step(dt)

# ------------------------------------------------------------------ pictures
func _shot() -> Image: await get_tree().process_frame; await RenderingServer.frame_post_draw; return look.picture()
func _pictures() -> void:
	var z := int(a.get("zoom", "1")); var list: Array = []; for s in str(a.get("t", "5")).split(","): list.append(float(s))
	if a.has("every"): list = []; var s := float(a.get("from", "0")); while s < float(a.get("to", str(END))): list.append(s); s += float(a.every)
	var all: Array[Image] = []
	for s: float in list:
		while t + DT * 0.5 < s: advance(DT)
		light._frame = light.every - 1; light.tick(0.0, look.cam.global_position); var im: Image = await _shot(); im = await _shot(); im.convert(Image.FORMAT_RGB8); im.resize(im.get_width() * z, im.get_height() * z, Image.INTERPOLATE_NEAREST)
		if a.has("each"): im.save_png("%s/%05.2f.png" % [a.each, s])
		all.append(im)
		if a.has("info"): print("t %.2f draws %d triangles %d" % [s, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	if a.has("out"):
		var c := mini(int(a.get("cols", "2")), all.size()); var w := all[0].get_width() + 4; var h := all[0].get_height() + 4; var sheet := Image.create_empty(w * c - 4, h * ceili(float(all.size()) / c) - 4, false, Image.FORMAT_RGB8)
		for i in all.size(): sheet.blit_rect(all[i], Rect2i(0, 0, w, h), Vector2i(i % c * w, i / c * h))
		sheet.save_png(a.out)
	get_tree().quit()
func _film() -> void:
	var from := int(a.get("from", "0")); var to := int(a.get("to", "2000"))
	for i in to:
		advance(DT)
		if t > END: break
		if i < from - 2: continue
		var im: Image = await _shot()
		if i >= from: im.save_png("%s/%04d.png" % [a.film, i])
	get_tree().quit()
