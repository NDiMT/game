extends "res://dark/king/base.gd"
## THE KING BELOW. 4.2 m: a small dead face with wax over its eyes, a crown that grew into it, and the real mouth where the breast should be. His robe falls behind him and at his sides.
## how: "bite" "stomp" "spit" "leap" "swallow". States: sleep (he sits: his seat dark/king/throne.gd stands on the same spot, he gets up and one step forward), rise (k 0..1, drawn for 5 s), idle walk wind strike after stun, open (or stun + opened(k)): the soft place.
## rage 0..1 (his stages), shut 0..1 (he feeds from his roots: the ribs stay closed). glows() = the lights he carries, for light.gd. heard(what, where) for sounds; the crown has its own (crown.heard), it still rings when he is gone.
const Crown := preload("res://dark/king/crown.gd")
const SEAT := Vector3(0, -0.30, -1.30)                          # what his hips do when he sits
const TIMES := {"bite": [1.0, 0.25, 0.3], "stomp": [1.05, 1.15, 0.3], "spit": [0.9, 0.3, 0.7], "leap": [1.25, 0.35, 0.7], "swallow": [1.1, 0.35, 0.9]}       # wind, strike, after, as in game/table.gd
const FAR := 12.0                                                # metres from which his coarse mesh is enough: he is large
const DOWN := Vector3(0, -1, 0)
var rage := 0.0
var shut := 0.0
var crown: Node3D
var _sits := 1.0                                                # 1 on his seat .. 0 on his feet
var _was := ""
var _gape := 0.0
var _maw := 0.15
var _tong := 0.0                                                # how far the tongue is out: 0 swallowed, 1 it hangs, more: it strikes
var _lash := Vector3.ZERO
var _soft := 0.0
var _gait := 0.0
var _pace := 1.9
var _at := Vector3.INF
var _gone := false                                              # the crown has left him
var _dead: Array = []                                           # [bone, push direction, when, how far]
var _wake := 1.0
var _fell := {}                                                 # what the robe has let go: bone -> [Transform3D, way, spin]
var _stepped := 0

func _build(id: int) -> void:
	tints({2: Vector3(0.8, 0.8, 0.85), 4: Vector3(1.15, 1.02, 0.85), 6: Vector3(0.84, 0.98, 1.20), 7: Vector3(1.45, 1.40, 1.26), 8: Vector3(1.06, 1.18, 1.34), 9: Vector3(0.95, 1.05, 1.15), 11: Vector3(1.05, 0.98, 0.86), 12: Vector3(1.6, 1.55, 1.45)})
	model("king", AABB(Vector3(-4.5, -0.6, -6.5), Vector3(9.0, 7.5, 12.0))); tall = 4.2; last = 7.5; beat = [1.05, 0.35]
	crown = Crown.new(); crown.set_process(false); add_child(crown); crown.setup(id); rig.hang("head", crown, Vector3(0, 0.323, 0.084))
	hang("head", "head", Vector3(0, 0.2, 0.1)); hang("mouth", "chest", Vector3(0, 0.0, 0.85)); hang("hand", "handr", Vector3(0, -0.3, 0)); hang("handl", "handl", Vector3(0, -0.3, 0))
	for s: String in ["l", "r"]: hang("wrist" + s, "hand" + s, Vector3(0, -0.10, 0)); hang("claw" + s, "hand" + s, Vector3(0, -0.72, 0))
	solid = [["hips", Vector3(0, 0.9, -0.12), Vector3(0, 1.5, -0.15), 0.32], ["chest", Vector3(0, 1.75, -0.15), Vector3(0, 2.55, -0.2), 0.62], ["chest", Vector3(-0.8, 2.8, -0.15), Vector3(0.8, 2.8, -0.15), 0.30], ["head", Vector3(0, 3.2, 0.38), Vector3(0, 3.6, 0.42), 0.17], ["head", Vector3(-0.35, 3.72, 0.4), Vector3(0.35, 3.72, 0.4), 0.05], ["head", Vector3(0.36, 3.7, 0.3), Vector3(0.75, 4.2, 0.3), 0.045], ["head", Vector3(-0.36, 3.7, 0.3), Vector3(-0.68, 4.0, 0.3), 0.045],
		["bk2", Vector3(0, 1.9, -0.6), Vector3(0, 0.9, -0.8), 0.55], ["rsl2", Vector3(1.25, 1.5, -0.2), Vector3(1.35, 0.1, -0.2), 0.22], ["rsr2", Vector3(-1.25, 1.5, -0.2), Vector3(-1.35, 0.1, -0.2), 0.22], ["rsl1", Vector3(1.05, 2.6, -0.2), Vector3(1.25, 1.5, -0.2), 0.2], ["rsr1", Vector3(-1.05, 2.6, -0.2), Vector3(-1.25, 1.5, -0.2), 0.2]]
	for s: String in ["l", "r"]:
		for q: String in ["arm%s1" % s, "arm%s2" % s, "leg%s1" % s, "leg%s2" % s]: var n: int = rig.names[q]; solid.append([q, rig.joint[n], rig.tip[n], 0.10])
		var h: int = rig.names["hand" + s]; solid.append(["hand" + s, rig.joint[h], rig.tip[h] + DOWN * 0.28, 0.12])
	for b: Array in [["bk1", 0.03], ["bk2", 0.012], ["bk3", 0.004], ["tr1", 0.0], ["tr2", 0.0], ["rsl1", 0.05], ["rsl2", 0.015], ["rsr1", 0.05], ["rsr2", 0.015], ["skl", 0.05], ["skr", 0.05], ["tab1", 0.03], ["tab2", 0.008]]: rig.loose(b[0], b[1], 0.05, 0.05)
	_dead = [["d1", Vector3(0.867, 0, 0.5), 1.5, 0.0], ["d2", Vector3(-0.867, 0, 0.5), 5.0, 0.0], ["d3", Vector3(-0.295, 0, -0.955), 3.0, 0.0], ["d4", Vector3(0.389, 0, -0.92), 7.0, 0.0]]

func glows() -> Array:                                           # [[place, colour, strength, reach], ...] in the world: his candles, his throat
	var g := global_transform; var out := []
	if crown and not _gone and crown.wick > 0.05: out.append([crown.global_transform * Vector3(0, 0.45, 0.1), Color(1.0, 0.56, 0.22), 5.0 * crown.wick, 6.5])
	if _maw > 0.3 and _die < 0.7: out.append([g * (rig.at("chest") * Vector3(0, 0.0, 1.15)), Color(1.0, 0.22, 0.07), 5.5 * _maw, 5.0])
	return out
func opened(k: float) -> void: _soft = 1.0 - smoothstep(0.86, 1.0, k); _softat = clock
var _softat := -9.0
func hurt(dir := Vector3.ZERO) -> void:                          # one that large hardly moves: the head goes, the ribs snap
	super(dir); var s := 1.0 if fmod(clock * 7.3, 1.0) > 0.5 else -1.0; rig.kick("head", Vector3(-0.16, 0.22 * s, 0.10 * s)); rig.kick("chest", Vector3(-0.04, 0.03 * s, 0)); rig.kick("ribl", Vector3(0, 0.12, 0)); rig.kick("ribr", Vector3(0, -0.12, 0))

# ------------------------------------------------------------------ his limbs
## a hand, given for the left one (x away from the body), sgn -1 = the right one: where its wrist is, where the fingers point, where the palm looks, how closed (0 flat .. 1 fist), how spread
func _hand(s: String, p: Vector3, fingers: Vector3, palm: Vector3, curl: float, spread := 0.5, w := 1.0) -> void:
	var m := 1.0 if s == "l" else -1.0; var q := Vector3(m, 1, 1); p *= q; var y := -(fingers * q).normalized(); var z := -(palm * q); z = (z - y * z.dot(y)).normalized(); var b := Basis(y.cross(z), y, z)
	rig.reach("arm%s1" % s, "arm%s2" % s, "hand" + s, p, Vector3(1.0 * m, -0.25, -0.75), b, w)
	for i in 4:
		var tw := 0.05 * sin(clock * (1.3 + 0.21 * i) + i * 1.9 + m); rig.turn("f%s%da" % [s, i], Vector3(curl * 1.15 + tw, 0, spread * (i - 1.5) * 0.17 * m)); rig.turn("f%s%db" % [s, i], Vector3(curl * 1.35 + tw, 0, 0))
	rig.turn("th" + s, Vector3(curl * 0.7, 0, (curl * 0.55 - spread * 0.35) * m))
func _both(p: Vector3, fingers: Vector3, palm: Vector3, curl: float, spread := 0.5) -> void: _hand("l", p, fingers, palm, curl, spread); _hand("r", p, fingers, palm, curl, spread)
func _foot(s: String, p: Vector3, tilt := 0.0) -> void:          # p: where the ankle is over its place on the floor
	var m := 1.0 if s == "l" else -1.0; var b := Basis(Vector3.UP, 0.18 * m) * Basis(Vector3.RIGHT, tilt); var ball := Vector3(0, -0.15, 0.30)
	rig.reach("leg%s1" % s, "leg%s2" % s, "foot" + s, Vector3(p.x * m, p.y, p.z) + ball - b * ball, Vector3(0.45 * m, 0.0, 1.0), b)
func _open(v: float) -> void:                                    # the ribs. 0 closed .. 1 as wide as they go
	var a := lerpf(-0.13, 0.54, v); var o := 0.21 * smoothstep(0.2, 1.0, v); rig.turn("ribl", Vector3(0, a, o)); rig.turn("ribr", Vector3(0, -a, -o)); rig.shift("ribl", Vector3(0.05 * v, 0, 0)); rig.shift("ribr", Vector3(-0.05 * v, 0, 0))
func _tongue(v: float, dt: float) -> void:
	var t := clock; var inn := 1.0 - clampf(v, 0.0, 1.0); var far := maxf(0.0, v - 1.0); var y := lerpf(1.0, 0.45, inn)
	rig.shift("tg1", Vector3(0, 0.10 * inn, -0.12 * inn)); rig.size("tg1", Vector3(1, 1, y + far * 1.5)); rig.turn("tg1", Vector3(-0.25 * inn - 0.30 * minf(far, 1.0), 0.16 * sin(t * 2.3) * clampf(v, 0.0, 1.0) * (1.0 - minf(far, 1.0)), 0))
	rig.turn("tg2", Vector3(0.9 * inn - 0.62 * minf(far, 1.0) + 0.14 * sin(t * 2.9), 0.30 * sin(t * 1.9 + 1.0) * (1.0 - minf(far, 1.0)), 0)); rig.turn("tg3", Vector3(1.6 * inn - 0.66 * minf(far, 1.0) + 0.2 * sin(t * 3.7), 0.25 * sin(t * 2.6) * (1.0 - minf(far, 1.0)), 0))
	rig.size("tg2", Vector3(1, 1, 1)); if dt < 0.0: pass

# ------------------------------------------------------------------ what he does
func step(dt: float) -> void:
	if is_inside_tree():
		var p := global_position
		if _at.x < INF: var v := Vector2(p.x - _at.x, p.z - _at.z).length() / maxf(dt, 0.001); _pace = lerpf(_pace, clampf(v, 0.8, 5.0) if v > 0.15 else 1.9, 1.0 - exp(-dt * 4.0))
		_at = p
	super(dt); if _near and is_inside_tree() and get_viewport().get_camera_3d(): _far.visible = get_viewport().get_camera_3d().global_position.distance_to(global_position) > FAR; _near.visible = not _far.visible
	if crown and not _gone: crown.step(dt)
func _act(s: String, k: float, dt: float) -> void:
	if s == "stun" and clock - _softat < 0.12: s = "open"
	if s != _was: _was = s
	var r := rig; r.rest(); var t := clock; var br := sin(t * (1.15 + 0.8 * rage)); var speed := 8.0
	var g := 0.20 + 0.05 * br + 0.12 * rage; var glow := 0.34 + 0.08 * br + 0.35 * rage; var tong := 0.0; var gs := 6.0
	if s == "sleep": _sits = 1.0
	elif s != "rise": _sits = move_toward(_sits, 0.0, dt / 1.3)
	r.turn("jaw", Vector3(0.10 + 0.04 * br, 0, 0)); r.turn("chest", Vector3(0.012 * br, 0, 0))
	match s:
		"sleep": g = 0.02 + 0.05 * maxf(0.0, sin(t * 0.8)); glow = 0.10 + 0.12 * maxf(0.0, sin(t * 0.8)); speed = 4.0; _seated(t)
		"rise": var q := _rise(k, t); g = q.x; glow = q.y; tong = q.z; speed = 7.0
		"walk": _walk(dt); speed = 12.0; g += 0.10 * absf(sin(_gait * TAU))
		"wind": var q := _wind(k, t); g = q.x; glow = q.y; tong = q.z; speed = 12.0; gs = 14.0
		"strike": var q := _blow(k, t); g = q.x; glow = q.y; tong = q.z; speed = 34.0; gs = 40.0
		"after": var q := _after(k, t); g = q.x; glow = q.y; tong = q.z; speed = 7.0
		"open": _sag(t); g = 0.92 + 0.05 * sin(t * 3.0); glow = 1.0 + 0.25 * sin(t * 6.0); tong = 1.0; speed = 6.0; gs = 9.0
		"stun":
			var q := sin(t * 3.0); apply({"+hips": Vector3(0.08 * q, -0.16, -0.18), "spine": Vector3(-0.12, 0.05 * q, 0.06 * q), "chest": Vector3(-0.10, 0, 0.05 * q), "head": Vector3(0.20, 0.35 * q, 0.2 * q)}); _hand("l", Vector3(0.75, 1.75, 0.95), Vector3(-0.8, 0.5, 0.1), Vector3(-0.1, 0, -1), 0.45); _hand("r", Vector3(1.75, 1.9, 0.5), Vector3(0.4, 0.4, 0.8), Vector3(0, -0.6, 0.6), 0.25, 1.0); _foot("l", Vector3(0.40, 0.17, 0.12)); _foot("r", Vector3(0.44, 0.17, -0.45)); g = 0.3
		_: _stand(t)
	if shut > 0.0 and not s in ["wind", "strike", "open"]: g = lerpf(g, 0.0, shut); glow = lerpf(glow, 0.5 + 0.35 * sin(t * 3.0), shut)
	_gape = lerpf(_gape, g, 1.0 - exp(-dt * gs)); _maw = lerpf(_maw, glow, 1.0 - exp(-dt * maxf(gs, 5.0))); _tong = lerpf(_tong, tong, 1.0 - exp(-dt * (gs if tong > _tong else 7.0)))
	_soft_heart(s == "open", t, dt); _open(_gape); _tongue(_tong, dt); _under(dt, s); _crawl(s)
	r.pose(dt, speed); mat.set_shader_parameter("maw", _maw)
	if how in ["bite", "stomp", "leap"] and (s == "wind" and k > (0.86 if how == "stomp" else 0.95) or s == "strike" and (how != "stomp" or k < 0.06) and (how != "leap" or k > 0.45)): for h: String in ["l", "r"]: edge(anchors["claw" + h], anchors["wrist" + h], anchors["claw" + h], Color(1.7, 1.45, 1.15))
	_wake = move_toward(_wake, 0.35 if s == "sleep" else 1.0, dt * 0.8); _suck = lerpf(_suck, 1.0 if how == "swallow" and (s == "wind" and k > 0.3 or s == "strike") else 0.0, 1.0 - exp(-dt * 7.0)); _candles(_wake * (1.0 + 0.25 * rage) * (1.0 - 0.85 * _suck))      # before he swallows he draws the breath out of his own candles
var _suck := 0.0
func _candles(v: float) -> void: mat.set_shader_parameter("wick", v if not _gone else 0.0); if not _gone: crown.light(v)
var _heart := 0.0
func _soft_heart(on: bool, t: float, dt: float) -> void: _heart = lerpf(_heart, 1.0 if on else 0.0, 1.0 - exp(-dt * 5.0)); rig.shift("heart", Vector3(0, -0.02, 0.36 * _heart)); rig.size("heart", Vector3.ONE * (1.0 + 0.45 * _heart + (0.10 + 0.10 * _heart) * maxf(0.0, sin(t * (3.0 + 4.0 * _heart)))))

func _stand(t: float) -> void:                                   # he waits, and there is time to look at him
	var q := sin(t * 0.55); var h := sin(t * 0.31); apply({"+hips": Vector3(0.05 * q, -0.10 + 0.012 * sin(t * 1.15), 0), "hips": Vector3(0.04, 0, 0.02 * q), "spine": Vector3(0.09, 0.03 * q, -0.02 * q), "chest": Vector3(0.05, 0.05 * h, 0), "neck": Vector3(0.10, 0.06 * h, 0), "head": Vector3(0.16, 0.26 * h, 0.10 * sin(t * 0.43))})
	_hand("l", Vector3(1.32 + 0.03 * q, 2.00 + 0.04 * sin(t * 0.8), 0.80), Vector3(-0.22, -0.35, 0.85), Vector3(-0.45, -0.75, -0.35), 0.36 + 0.08 * sin(t * 0.9), 0.95); _hand("r", Vector3(1.42 - 0.03 * q, 1.52 + 0.04 * sin(t * 0.8 + 1.3), 0.76), Vector3(-0.15, -0.55, 0.75), Vector3(-0.5, -0.55, -0.45), 0.46 + 0.08 * sin(t * 1.1 + 2.0), 0.8)
	_foot("l", Vector3(0.40, 0.17, 0.16)); _foot("r", Vector3(0.42, 0.17, -0.30))
func _seated(t: float) -> void:
	var b := sin(t * 0.8); apply({"+hips": SEAT, "hips": Vector3(-0.10, 0, 0), "spine": Vector3(0.10 + 0.02 * b, 0, 0.02), "chest": Vector3(0.12 + 0.02 * b, 0, 0.03), "neck": Vector3(0.30, 0, 0.04), "head": Vector3(0.42 + 0.02 * b, 0.06, 0.14)}); _rests(t)
func _rests(t: float) -> void:                                   # both hands on the ends of the arms of his seat; one finger after the other
	_hand("l", Vector3(1.10, 1.50, -0.62), Vector3(-0.02, -0.55, 0.85), Vector3(0, -1, -0.4), 0.30, 0.6); _hand("r", Vector3(1.10, 1.50, -0.62), Vector3(-0.02, -0.55, 0.85), Vector3(0, -1, -0.4), 0.30, 0.6)
	for i in 4: rig.turn("fr%da" % i, Vector3(-0.35 * maxf(0.0, sin(t * 3.1 - (3 - i) * 0.7)) * float(sin(t * 0.55) > 0.2), 0, 0))
	_foot("l", Vector3(0.44, 0.17, -0.52)); _foot("r", Vector3(0.46, 0.17, -0.70))
## 5 s: the head comes up, the hands close on the stone, he leans out, stands, comes one step nearer, and shows what he has instead of a breast
func _rise(k: float, _t: float) -> Vector3:
	var p := between(k, [
		[0.0, {"+hips": SEAT, "hips": Vector3(-0.10, 0, 0), "spine": Vector3(0.10, 0, 0.02), "chest": Vector3(0.12, 0, 0.03), "neck": Vector3(0.30, 0, 0.04), "head": Vector3(0.42, 0.06, 0.14), "@h": Vector3(1.10, 1.50, -0.62), "@l": Vector3(0.44, 0.17, -0.52), "@r": Vector3(0.46, 0.17, -0.70), "@m": Vector3(0.02, 0.15, 0)}],
		[0.16, {"+hips": SEAT, "hips": Vector3(-0.10, 0, 0), "spine": Vector3(0.05, 0, 0), "chest": Vector3(0.02, 0, 0), "neck": Vector3(0.02, 0, 0), "head": Vector3(-0.10, 0, 0.0), "@h": Vector3(1.10, 1.50, -0.62), "@l": Vector3(0.44, 0.17, -0.52), "@r": Vector3(0.46, 0.17, -0.70), "@m": Vector3(0.10, 0.35, 0)}],
		[0.40, {"+hips": SEAT + Vector3(0, 0.02, 0.30), "hips": Vector3(0.40, 0, 0), "spine": Vector3(0.30, 0.04, 0), "chest": Vector3(0.18, 0.05, 0), "neck": Vector3(-0.15, 0, 0), "head": Vector3(-0.42, 0.06, 0.0), "@h": Vector3(1.12, 1.46, -0.60), "@l": Vector3(0.44, 0.17, -0.40), "@r": Vector3(0.46, 0.17, -0.74), "@m": Vector3(0.14, 0.45, 0)}],
		[0.62, {"+hips": Vector3(0, -0.12, -0.72), "hips": Vector3(0.18, 0, 0), "spine": Vector3(0.22, 0, 0), "chest": Vector3(0.16, 0, 0), "neck": Vector3(0.05, 0, 0), "head": Vector3(0.05, 0, 0), "@h": Vector3(1.36, 1.35, -0.25), "@l": Vector3(0.40, 0.30, -0.25), "@r": Vector3(0.44, 0.17, -0.85), "@m": Vector3(0.12, 0.40, 0)}],
		[0.76, {"+hips": Vector3(0, -0.10, -0.10), "hips": Vector3(0.06, 0, 0), "spine": Vector3(0.10, 0, 0), "chest": Vector3(0.06, 0, 0), "neck": Vector3(0.10, 0, 0), "head": Vector3(0.18, 0, 0), "@h": Vector3(1.50, 1.35, 0.30), "@l": Vector3(0.40, 0.17, 0.30), "@r": Vector3(0.42, 0.24, -0.50), "@m": Vector3(0.08, 0.30, 0)}],
		[0.90, {"+hips": Vector3(0, -0.03, -0.12), "hips": Vector3(-0.08, 0, 0), "spine": Vector3(-0.20, 0, 0), "chest": Vector3(-0.20, 0, 0), "neck": Vector3(0.20, 0, 0), "head": Vector3(0.36, 0, 0), "@h": Vector3(1.95, 2.35, 0.35), "@l": Vector3(0.40, 0.17, 0.22), "@r": Vector3(0.42, 0.17, -0.34), "@m": Vector3(1.0, 1.25, 0.9)}],
		[1.0, {"+hips": Vector3(0, -0.08, 0.02), "hips": Vector3(0.02, 0, 0), "spine": Vector3(0.12, 0, 0), "chest": Vector3(0.10, 0, 0), "neck": Vector3(0.10, 0, 0), "head": Vector3(0.10, 0, 0), "@h": Vector3(1.55, 1.75, 0.85), "@l": Vector3(0.40, 0.17, 0.18), "@r": Vector3(0.42, 0.17, -0.32), "@m": Vector3(0.45, 0.7, 0.2)}]])
	apply(p); _sits = 1.0 - smoothstep(0.42, 0.72, k); var h: Vector3 = p["@h"]; var u := smoothstep(0.50, 0.62, k); var v := smoothstep(0.76, 0.90, k)
	_both(h, Vector3(-0.02, -0.55, 0.85).lerp(Vector3(0.45, 0.55, 0.65), v), Vector3(0, -1, -0.4).lerp(Vector3(-0.35, -0.35, 0.85), v), lerpf(0.30 + 0.25 * smoothstep(0.1, 0.35, k) * (1.0 - u), 0.18, v), 0.6 + 0.5 * v); _foot("l", p["@l"]); _foot("r", p["@r"]); return p["@m"]

func _walk(dt: float) -> void:                                   # long, slow, and every step lets the whole weight down
	var r := rig; var was := _gait; _gait = fmod(_gait + dt * _pace / 1.85, 1.0); var g := _gait * TAU
	if (was < 0.5) != (_gait < 0.5): say("step", Vector3(0, 0, 0.3))
	r.shift("hips", Vector3(-0.09 * sin(g), -0.20 - 0.055 * cos(g * 2.0 + 0.5), 0)); r.turn("hips", Vector3(0.08, 0.16 * cos(g), 0.05 * sin(g))); r.turn("spine", Vector3(0.14, -0.10 * cos(g - 0.3), -0.04 * sin(g))); r.turn("chest", Vector3(0.08, -0.12 * cos(g - 0.5), -0.05 * sin(g - 0.3)))
	r.turn("neck", Vector3(0.05, 0.05 * cos(g), 0)); r.turn("head", Vector3(0.10 + 0.05 * cos(g * 2.0 - 0.6), 0.10 * cos(g - 0.8), 0.10 * sin(g - 0.7)))
	for q: Array in [["l", 0.0], ["r", 0.5]]:
		var f := fposmod(_gait + float(q[1]), 1.0); var L := 0.56; var o := Vector3(0.38, 0.17, -0.05); var tilt := 0.0
		if f < 0.62: var u := f / 0.62; o.z += lerpf(L, -L, u); tilt = lerpf(-0.25, 0.0, minf(u * 7.0, 1.0)) + 0.8 * pow(maxf(0.0, u - 0.7) / 0.3, 1.6)
		else: var u := (f - 0.62) / 0.38; o.z += lerpf(-L, L, u * u * (3.0 - 2.0 * u)); o.y += 0.22 * sin(PI * u); tilt = lerpf(0.8, -0.25, u)
		_foot(q[0], o, tilt)
		var a := cos(TAU * f + PI - 0.4); _hand(q[0], Vector3(1.30, 1.22 + 0.10 * a + 0.25 * rage, 0.72 + 0.34 * a), Vector3(-0.08, -0.72, 0.62 + 0.3 * a), Vector3(-0.35, -0.5, -0.5), 0.35 - 0.2 * a, 0.7)

func _wind(k: float, t: float) -> Vector3:                       # -> mouth, light in it, tongue
	var sh := 0.010 * sin(t * 43.0) * smoothstep(0.35, 0.75, k)
	match how:
		"stomp":                                                    # both fists go up together, as high as the vault; at 1 they are in the floor
			var p := between(k, [
				[0.0, {"+hips": Vector3(0, -0.12, 0), "spine": Vector3(0.10, 0, 0), "@p": Vector3(1.0, 1.35, 0.85), "@c": Vector3(0.4, 0, 0)}],
				[0.22, {"+hips": Vector3(0, -0.34, 0.02), "spine": Vector3(0.34, 0, 0), "chest": Vector3(0.20, 0, 0), "head": Vector3(-0.25, 0, 0), "@p": Vector3(0.34, 0.95, 1.05), "@c": Vector3(1, 0, 0)}],
				[0.58, {"+hips": Vector3(0, 0.0, -0.10), "spine": Vector3(-0.22, 0, 0), "chest": Vector3(-0.24, 0, 0), "neck": Vector3(0.15, 0, 0), "head": Vector3(0.40, 0, 0), "@p": Vector3(0.24, 4.72, 0.32), "@c": Vector3(1, 0, 0)}],
				[0.84, {"+hips": Vector3(0, 0.03, -0.14), "spine": Vector3(-0.28, 0, 0), "chest": Vector3(-0.28, 0, 0), "neck": Vector3(0.18, 0, 0), "head": Vector3(0.44, 0, 0), "@p": Vector3(0.24, 4.80, 0.10), "@c": Vector3(1, 0, 0)}, 2.4],
				[1.0, _slam()]])
			apply(p); var q: Vector3 = p["@p"]; var up := smoothstep(0.25, 0.55, k) * (1.0 - smoothstep(0.88, 1.0, k)); _both(q + Vector3(0, sh, 0), Vector3(-0.15, -1, 0.25).lerp(Vector3(-0.15, 1, 0.1), up), Vector3(-1, 0, -0.2), (p["@c"] as Vector3).x, 0.0); _foot("l", Vector3(0.42, 0.17, 0.30)); _foot("r", Vector3(0.44, 0.17, -0.34)); return Vector3(0.22 + 0.3 * k, 0.5 + 0.5 * k, 0)
		"spit":                                                     # bends over himself and holds the ribs shut over what wants out
			var u := smoothstep(0.0, 0.45, k); var o := smoothstep(0.86, 1.0, k); var c := u * (1.0 - o); var ch := sin(t * 21.0) * 0.02 * c * smoothstep(0.3, 0.8, k)
			apply({"+hips": Vector3(0, -0.12 - 0.30 * c, -0.16 * c + 0.12 * o), "spine": Vector3(0.10 + 0.24 * c - 0.02 * o, 0, sh), "chest": Vector3(0.05 + 0.20 * c - 0.12 * o, 0, sh), "neck": Vector3(-0.2 * c, 0, 0), "head": Vector3(-0.35 * c + 0.30 * o, 0, sh * 3.0), "+ribl": Vector3(0.05 * c + ch, 0, 0.05 * c), "+ribr": Vector3(-0.05 * c - ch, 0, 0.05 * c)})
			_hand("l", Vector3(1.24, 1.46, 0.78).lerp(Vector3(0.62, 1.86, 1.06), c).lerp(Vector3(1.85, 2.0, 0.35), o), Vector3(-1, 0.1, 0.05).lerp(Vector3(0.6, 0.2, 0.6), o), Vector3(0, -0.1, -1).lerp(Vector3(-0.2, 0, 1), o), 0.28, 0.6); _hand("r", Vector3(1.24, 1.36, 0.75).lerp(Vector3(0.62, 1.52, 1.10), c).lerp(Vector3(1.85, 1.8, 0.35), o), Vector3(-1, 0.05, 0.05).lerp(Vector3(0.6, 0.1, 0.6), o), Vector3(0, -0.1, -1).lerp(Vector3(-0.2, 0, 1), o), 0.28, 0.6)
			_foot("l", Vector3(0.42, 0.17, 0.26)); _foot("r", Vector3(0.44, 0.17, -0.36)); return Vector3(0.10 * (1.0 - u) + 0.95 * o, 0.35 + 1.1 * k, 0.6 * o)
		"leap":                                                     # goes down on all fours like a beast; only the crown looks up
			var u := smoothstep(0.0, 0.42, k); var o := smoothstep(0.93, 1.0, k); var c := u * (1.0 - 0.75 * o)
			apply({"+hips": Vector3(0, -0.10 - 0.62 * c, -0.45 * c), "hips": Vector3(0.45 * c, 0, 0), "spine": Vector3(0.10 + 0.30 * c, 0, sh), "chest": Vector3(0.10 * c, 0, sh), "neck": Vector3(-0.35 * c, 0, 0), "head": Vector3(-0.45 * c, 0, 0)})
			_both(Vector3(1.24, 1.42, 0.76).lerp(Vector3(1.02, 0.14, 0.86), u) + Vector3(0, 0.5 * o, 0), Vector3(-0.1, -0.7, 0.7).lerp(Vector3(0.12, -0.12, 1), u), Vector3(-0.3, -0.7, -0.3).lerp(DOWN, u), 0.32 * (1.0 - u) + 0.10, 0.6 + 0.6 * u); _foot("l", Vector3(0.52, 0.17, -0.12 * u)); _foot("r", Vector3(0.52, 0.17, -0.36), 0.5 * u); return Vector3(0.15, 0.55 + 0.4 * k, 0)
		"swallow":                                                  # takes hold of his own ribs and tears them open
			var u := smoothstep(0.0, 0.30, k); var o := smoothstep(0.32, 0.72, k); var v := 1.0 * o; apply({"+hips": Vector3(0, -0.16 - 0.10 * o, -0.10 + 0.14 * o), "spine": Vector3(0.10 - 0.16 * o, 0, sh * 2.0), "chest": Vector3(0.05 - 0.12 * o, 0, sh), "neck": Vector3(0.25 * o, 0, 0), "head": Vector3(0.45 * o, 0, sh * 4.0)})
			_both(Vector3(1.24, 1.46, 0.78).lerp(Vector3(0.62, 2.12, 1.02), u).lerp(Vector3(1.32, 2.16, 0.86), o) + Vector3(sh * 2.0, 0, 0), Vector3(-0.1, -0.6, 0.7).lerp(Vector3(-1, 0.10, 0.0), u).lerp(Vector3(-0.92, 0.05, 0.25), o), Vector3(-0.4, -0.5, -0.3).lerp(Vector3(0, 0, -1), u).lerp(Vector3(-0.3, 0, -1), o), 0.32 + 0.40 * u, 0.7); _foot("l", Vector3(0.46, 0.17, 0.30)); _foot("r", Vector3(0.48, 0.17, -0.40)); return Vector3(0.12 + 1.03 * v, 0.4 + 1.3 * o, 1.0 * smoothstep(0.45, 0.8, k))
	# bite: leans back, both arms wide, the mouth opens towards you
	var p := between(k, [
		[0.0, {"+hips": Vector3(0, -0.12, 0), "spine": Vector3(0.10, 0, 0), "@p": Vector3(1.24, 1.42, 0.76), "@m": Vector3(0.12, 0.3, 0)}],
		[0.50, {"+hips": Vector3(0, -0.14, -0.36), "hips": Vector3(-0.08, 0, 0), "spine": Vector3(-0.20, 0, 0), "chest": Vector3(-0.18, 0, 0), "neck": Vector3(0.20, 0, 0), "head": Vector3(0.40, 0, 0), "@p": Vector3(1.92, 1.95, 0.30), "@m": Vector3(0.80, 1.0, 0.3)}],
		[0.86, {"+hips": Vector3(0, -0.20, -0.48), "hips": Vector3(-0.08, 0, 0), "spine": Vector3(-0.24, 0, 0), "chest": Vector3(-0.22, 0, 0), "neck": Vector3(0.22, 0, 0), "head": Vector3(0.46, 0, 0), "@p": Vector3(1.98, 2.08, 0.12), "@m": Vector3(0.98, 1.35, 0.4)}, 2.0],
		[1.0, {"+hips": Vector3(0, -0.28, 0.10), "hips": Vector3(0.12, 0, 0), "spine": Vector3(0.06, 0, 0), "chest": Vector3(0.02, 0, 0), "neck": Vector3(0.10, 0, 0), "head": Vector3(0.10, 0, 0), "@p": Vector3(1.60, 1.85, 0.95), "@m": Vector3(1.05, 1.4, 0.4)}]])
	apply(p); rig.turn("chest", Vector3(sh, 0, sh)); _both(p["@p"], Vector3(0.25, 0.25, 0.9), Vector3(-0.85, -0.2, 0.35), 0.20, 1.2); _foot("l", Vector3(0.44, 0.17, 0.34)); _foot("r", Vector3(0.46, 0.17, -0.55)); return p["@m"]
func _slam() -> Dictionary: return {"+hips": Vector3(0, -0.52, -0.02), "hips": Vector3(0.36, 0, 0), "spine": Vector3(0.40, 0, 0), "chest": Vector3(0.24, 0, 0), "neck": Vector3(-0.20, 0, 0), "head": Vector3(-0.30, 0, 0), "@p": Vector3(0.40, 0.50, 1.45), "@c": Vector3(1, 0, 0)}

func _blow(k: float, _t: float) -> Vector3:
	match how:
		"stomp": var p := _slam(); var j := 0.10 * exp(-k * 9.0) * sin(k * 40.0); var b := smoothstep(0.45, 1.0, k); apply(p); rig.shift("hips", Vector3(0, j + 0.16 * b, 0)); rig.turn("spine", Vector3(-0.14 * b, 0, 0)); rig.turn("head", Vector3(-0.2 * b, 0, 0)); _both(Vector3(0.40, 0.42 + j, 1.45), Vector3(-0.15, -1, 0.25), Vector3(-1, 0, -0.2), 1.0 - 0.5 * b, 0.0); _foot("l", Vector3(0.42, 0.17, 0.30)); _foot("r", Vector3(0.44, 0.17, -0.34)); return Vector3(0.55 * (1.0 - k) + 0.12, 1.0 - 0.5 * k, 0)
		"spit": apply({"+hips": Vector3(0, -0.24, 0.30), "spine": Vector3(0.32, 0, 0), "chest": Vector3(0.16, 0, 0), "neck": Vector3(-0.1, 0, 0), "head": Vector3(-0.25, 0, 0)}); _both(Vector3(1.90, 1.75, -0.05), Vector3(0.6, -0.1, 0.4), Vector3(-0.2, -0.2, 1), 0.15, 1.2); _foot("l", Vector3(0.42, 0.17, 0.34)); _foot("r", Vector3(0.44, 0.17, -0.42), 0.3); return Vector3(1.05, 1.6, 1.0)
		"leap":                                                     # the robe opens over him like something with wings; then both hands come first
			var d := smoothstep(0.55, 0.95, k); apply({"+hips": Vector3(0, 0.02 - 0.35 * d, 0), "hips": Vector3(0.10 + 0.30 * d, 0, 0), "spine": Vector3(-0.16 + 0.46 * d, 0, 0), "chest": Vector3(-0.14 + 0.30 * d, 0, 0), "head": Vector3(-0.10, 0, 0)}); _both(Vector3(1.75, 4.1, 0.25).lerp(Vector3(1.15, 0.30, 1.30), d), Vector3(0.2, 1, 0.3).lerp(Vector3(0.1, -0.2, 1), d), Vector3(-0.2, -0.1, 1).lerp(DOWN, d), 0.15, 1.2); _foot("l", Vector3(0.42, 0.60 - 0.43 * d, -0.35 + 0.4 * d), 0.7 * (1.0 - d)); _foot("r", Vector3(0.46, 0.50 - 0.33 * d, -0.75 + 0.3 * d), 0.8 * (1.0 - d)); return Vector3(0.75, 1.2, 0)
		"swallow":                                                  # the tongue is out for a third of it, then everything closes
			var o := smoothstep(0.0, 0.25, k) * (1.0 - smoothstep(0.40, 0.90, k)); var c := smoothstep(0.55, 1.0, k); apply({"+hips": Vector3(0, -0.26, 0.24 - 0.15 * c), "spine": Vector3(0.22, 0, 0), "chest": Vector3(0.14, 0, 0), "neck": Vector3(-0.1, 0, 0), "head": Vector3(-0.2, 0, 0)}); _both(Vector3(1.40, 2.10, 0.90).lerp(Vector3(0.66, 1.95, 1.10), c), Vector3(-0.9, 0.05, 0.3), Vector3(-0.3, 0, -1), 0.6, 0.8); _foot("l", Vector3(0.46, 0.17, 0.30)); _foot("r", Vector3(0.48, 0.17, -0.40)); return Vector3(1.15 - 1.1 * c, 1.7 - 0.6 * c, 1.0 + 3.6 * o)
	var c := smoothstep(0.20, 0.55, k); apply({"+hips": Vector3(0, -0.36, 0.42), "hips": Vector3(0.22, 0, 0), "spine": Vector3(0.36, 0, 0), "chest": Vector3(0.16, 0, 0), "neck": Vector3(-0.2, 0, 0), "head": Vector3(-0.30, 0, 0)}); _both(Vector3(1.50, 1.70, 1.25).lerp(Vector3(0.62, 1.45, 1.55), c), Vector3(-0.3, 0, 0.9).lerp(Vector3(-0.9, 0, 0.4), c), Vector3(-0.9, 0, -0.2), 0.25 + 0.6 * c, 0.9); _foot("l", Vector3(0.44, 0.17, 0.62)); _foot("r", Vector3(0.46, 0.17, -0.45), 0.6)
	return Vector3(1.05 - 1.08 * c, 1.4, 0.5 * (1.0 - c))

func _after(k: float, t: float) -> Vector3:
	var u := 1.0 - smoothstep(0.25, 1.0, k); _stand(t)
	match how:
		"stomp": apply({"+hips": Vector3(0, -0.24 * u, 0), "spine": Vector3(0.26 * u, 0, 0), "chest": Vector3(0.18 * u, 0, 0)}); _both(Vector3(1.24, 1.42, 0.76).lerp(Vector3(0.62, 0.52, 1.35), u), Vector3(-0.1, -0.7, 0.7), Vector3(-0.5, -0.5, -0.3), 0.3 + 0.4 * u)
		"leap": apply({"+hips": Vector3(0, -0.50 * u, -0.05 * u), "hips": Vector3(0.30 * u, 0, 0), "spine": Vector3(0.30 * u, 0, 0), "chest": Vector3(0.12 * u, 0, 0), "head": Vector3(-0.3 * u, 0, 0)}); _both(Vector3(1.24, 1.42, 0.76).lerp(Vector3(1.10, 0.14, 1.10), u), Vector3(-0.1, -0.7, 0.7).lerp(Vector3(0.1, -0.1, 1), u), Vector3(-0.4, -0.5, -0.3).lerp(DOWN, u), 0.3 - 0.2 * u, 0.6 + 0.6 * u); return Vector3(0.5 * u + 0.1, 0.4 + 0.5 * u, 0)
		"swallow": var gulp := absf(sin(k * 13.0)) * u; apply({"+hips": Vector3(0, -0.20 * u, 0), "spine": Vector3(-0.10 * gulp, 0, 0), "chest": Vector3(-0.12 * gulp, 0, 0), "head": Vector3(-0.35 * u, 0, 0), "+ribl": Vector3(0.09 * gulp, 0, 0.06 * gulp), "+ribr": Vector3(-0.09 * gulp, 0, 0.06 * gulp)}); return Vector3(0.0, 0.7 * u + 0.3, 0)
		"spit": apply({"spine": Vector3(0.18 * u, 0, 0)}); return Vector3(0.7 * u + 0.1, 0.5 + 0.7 * u, 0.7 * u)
		_: apply({"+hips": Vector3(0, -0.20 * u, 0.24 * u), "spine": Vector3(0.24 * u, 0, 0)}); return Vector3(0.06, 0.5, 0)
	return Vector3(0.15, 0.4, 0)
func _sag(t: float) -> void:                                     # on one knee, one hand on the floor, and what is behind the ribs lies open
	var q := sin(t * 2.4); apply({"+hips": Vector3(0.04 * q, -0.66, -0.22), "hips": Vector3(0.06, 0.05, 0.03), "spine": Vector3(0.06 + 0.02 * q, 0, 0.05), "chest": Vector3(-0.02 + 0.03 * q, 0, 0.04), "neck": Vector3(0.10, 0, 0.10), "head": Vector3(0.20, 0.22 * sin(t * 1.3), 0.32 + 0.1 * q)})
	_hand("r", Vector3(1.20, 0.14, 0.72), Vector3(0.10, -0.1, 1), DOWN, 0.12, 1.1); _hand("l", Vector3(1.42, 0.72 + 0.03 * q, 0.72), Vector3(0.1, -0.75, 0.6), Vector3(-0.3, 0.2, 0.7), 0.35, 0.6); _foot("l", Vector3(0.48, 0.17, 0.42)); _foot("r", Vector3(0.46, 0.17, -0.62), 0.9)

# ------------------------------------------------------------------ those under the robe
func _under(dt: float, s: String) -> void:
	for d: Array in _dead:
		if _fell.has(d[0]): continue
		d[2] = float(d[2]) - dt * (1.0 + rage) * (0.6 if s == "sleep" else 1.0); var u := -float(d[2]); var o := 0.0                             # below 0: it pushes; 2.6 s, then it is still for a while
		if u > 0.0: o = smoothstep(0.0, 0.7, u) * (1.0 - smoothstep(1.9, 2.6, u)); if u > 2.6: d[2] = 3.5 + 5.0 * fmod(clock * 3.7 + seed_, 1.0)
		var w := Vector3(sin(clock * 5.1 + o), sin(clock * 6.3), 0) * 0.03 * o; rig.shift(d[0], (d[1] as Vector3) * lerpf(-0.22, 0.05, o) + w); rig.size(d[0], Vector3.ONE * maxf(0.001, minf(1.0, o * 1.6))); rig.turn(d[0], Vector3(0.12 * sin(clock * 4.0), 0.25 * sin(clock * 3.1), 0.2 * sin(clock * 2.7)) * o)
func _crawl(s: String) -> void:                                  # two arms under the hem that pull with him
	for q: Array in [["c1", 1.0, 0.0], ["c2", -1.0, 0.5]]:
		if _fell.has(q[0]): continue
		var m: float = q[1]; var f := fposmod((_gait if s == "walk" else clock * 0.17) + float(q[2]), 1.0); var z := lerpf(0.26, -0.22, f / 0.7) if f < 0.7 else lerpf(-0.22, 0.26, smoothstep(0.7, 1.0, f)); var up := sin(PI * maxf(0.0, f - 0.7) / 0.3) * 0.10; var j: Vector3 = rig.joint[rig.names[q[0]]]
		rig.hold(q[0], Transform3D(Basis(Vector3.UP, 0.12 * sin(clock * 0.9) * m) * Basis(Vector3.RIGHT, -up * 2.0), Vector3(j.x - 0.06 * m, j.y + up, j.z + z - 0.10 + SEAT.z * _sits)))

# ------------------------------------------------------------------ his end: 7.5 s
## .00 struck through   .12 holds his own mouth shut, the light beats through   .36 on his knees, the robe lets go of them   .52 looks up, his hands are empty   .66 falls, the crown rolls away   .80 dust; the crown still rings
const Dead := preload("res://dark/king/dead.gd")
var _once := {}
func _first(what: String) -> bool:
	if _once.has(what): return false
	_once[what] = true; return true
func _dying(k: float) -> void:
	var r := rig; r.rest(); var t := clock; var dt := dt_
	var p := between(k, [
		[0.0, {"+hips": Vector3(0, -0.12, 0), "spine": Vector3(0.10, 0, 0), "@l": Vector3(1.3, 1.6, 0.7), "@r": Vector3(1.3, 1.5, 0.7), "@m": Vector3(0.4, 1.0, 0.4)}],
		[0.045, {"+hips": Vector3(0.05, -0.14, -0.30), "hips": Vector3(-0.10, 0, 0), "spine": Vector3(-0.30, 0.10, 0), "chest": Vector3(-0.28, 0.10, 0), "head": Vector3(0.10, 0.3, 0.3), "@l": Vector3(2.0, 2.3, 0.2), "@r": Vector3(1.9, 2.7, 0.1), "@m": Vector3(1.1, 2.0, 0.8)}],
		[0.15, {"+hips": Vector3(-0.03, -0.30, -0.22), "hips": Vector3(0.10, 0, 0), "spine": Vector3(0.32, 0, 0), "chest": Vector3(0.20, 0, 0), "neck": Vector3(-0.1, 0, 0), "head": Vector3(-0.20, -0.1, -0.1), "@l": Vector3(0.52, 2.0, 1.00), "@r": Vector3(0.52, 1.66, 1.04), "@m": Vector3(0.10, 1.3, 0)}],
		[0.30, {"+hips": Vector3(0.0, -0.42, -0.22), "hips": Vector3(0.12, 0, 0), "spine": Vector3(0.30, 0, 0), "chest": Vector3(0.16, 0, 0), "neck": Vector3(-0.1, 0, 0), "head": Vector3(-0.30, 0.1, 0.1), "@l": Vector3(0.74, 1.9, 1.02), "@r": Vector3(0.74, 1.6, 1.06), "@m": Vector3(0.55, 1.8, 0)}, 2.0],
		[0.40, {"+hips": Vector3(0, -0.70, -0.10), "hips": Vector3(0.05, 0, 0), "spine": Vector3(0.05, 0, 0), "chest": Vector3(0.05, 0, 0), "head": Vector3(0.20, 0, 0), "@l": Vector3(1.40, 0.95, 0.60), "@r": Vector3(1.40, 0.95, 0.60), "@m": Vector3(1.1, 1.6, 1.0)}],
		[0.52, {"+hips": Vector3(0, -0.72, -0.14), "hips": Vector3(-0.05, 0, 0), "spine": Vector3(-0.14, 0, 0), "chest": Vector3(-0.12, 0, 0), "neck": Vector3(-0.20, 0, 0), "head": Vector3(-0.45, 0, 0.10), "@l": Vector3(1.20, 1.45, 1.05), "@r": Vector3(1.20, 1.35, 1.05), "@m": Vector3(0.9, 0.9, 1.0)}],
		[0.62, {"+hips": Vector3(0, -0.72, -0.10), "hips": Vector3(0.0, 0, 0), "spine": Vector3(0.10, 0, 0), "chest": Vector3(0.12, 0, 0), "neck": Vector3(0.20, 0, 0), "head": Vector3(0.50, 0, 0.16), "@l": Vector3(1.25, 0.95, 0.95), "@r": Vector3(1.25, 0.85, 0.95), "@m": Vector3(0.8, 0.45, 1.0)}, 2.4],
		[0.72, {"+hips": Vector3(0, -0.80, 0.30), "hips": Vector3(1.10, 0, 0.06), "spine": Vector3(0.24, 0, 0), "chest": Vector3(0.10, 0, 0), "neck": Vector3(-0.35, 0.1, 0), "head": Vector3(-0.30, 0.5, 0), "@l": Vector3(1.35, 0.16, 1.75), "@r": Vector3(1.20, 0.16, 1.95), "@m": Vector3(0.35, 0.15, 0.6)}],
		[1.0, {"+hips": Vector3(0, -0.90, 0.32), "hips": Vector3(1.18, 0, 0.06), "spine": Vector3(0.22, 0, 0), "chest": Vector3(0.10, 0, 0), "neck": Vector3(-0.35, 0.1, 0), "head": Vector3(-0.25, 0.6, 0), "@l": Vector3(1.40, 0.10, 1.75), "@r": Vector3(1.20, 0.10, 1.95), "@m": Vector3(0.25, 0.0, 0.5)}]])
	apply(p); var hold_ := smoothstep(0.08, 0.14, k) * (1.0 - smoothstep(0.30, 0.38, k)); var burst := pow(maxf(0.0, sin(t * 7.5)), 3.0) * hold_; var sh := 0.02 * sin(t * 47.0) * hold_
	r.turn("chest", Vector3(sh - 0.05 * burst, sh, 0)); r.turn("jaw", Vector3(0.55 * smoothstep(0.0, 0.06, k) * (1.0 - smoothstep(0.7, 0.8, k)), 0, 0)); r.shift("ribl", Vector3(0.05 * burst, 0, 0.05 * burst)); r.shift("ribr", Vector3(-0.05 * burst, 0, 0.05 * burst))
	var down := smoothstep(0.62, 0.71, k); var give := smoothstep(0.34, 0.42, k); var plead := give * (1.0 - smoothstep(0.55, 0.62, k)); var held := smoothstep(0.06, 0.13, k) * (1.0 - give)
	var fin := Vector3(-0.1, -0.7, 0.6).lerp(Vector3(-1, 0.1, 0.05), held).lerp(Vector3(-0.05, 0.10, 1), maxf(plead, down)); var palm := Vector3(-0.4, -0.5, -0.4).lerp(Vector3(0, -0.1, -1), held).lerp(Vector3(-0.1, 1, 0.2), plead).lerp(DOWN, down)
	_hand("l", p["@l"], fin, palm, lerpf(0.30 + 0.25 * held, 0.12, down) + 0.06 * sin(t * 9.0) * plead, 0.7 + 0.4 * down); _hand("r", p["@r"], fin, palm, lerpf(0.34 + 0.25 * held, 0.22, down) + 0.06 * sin(t * 8.0) * plead, 0.7 + 0.3 * down)
	var kn := smoothstep(0.32, 0.40, k); _foot("l", Vector3(0.42, 0.17 + 0.02 * kn, lerpf(0.30, -0.62, kn)), 1.15 * kn); _foot("r", Vector3(0.44, 0.17 + 0.02 * kn, lerpf(-0.35, -0.72, kn)), 1.15 * kn)
	var m: Vector3 = p["@m"]; var fade := 1.0 - smoothstep(0.66, 0.80, k); _gape = lerpf(_gape, m.x + 0.22 * burst, 1.0 - exp(-dt * 18.0)); _maw = lerpf(_maw, (m.y + 2.2 * burst) * fade, 1.0 - exp(-dt * 16.0)); _tong = lerpf(_tong, m.z, 1.0 - exp(-dt * 7.0)); _soft_heart(k > 0.36 and k < 0.6, t, dt); r.size("heart", Vector3.ONE * maxf(0.05, 1.0 - smoothstep(0.50, 0.66, k)))
	_open(_gape); _tongue(_tong, dt); mat.set_shader_parameter("maw", _maw); var wild := 1.0 - smoothstep(0.30, 0.42, k)
	for d: Array in _dead: var o := (0.6 + 0.6 * sin(t * 9.0 + float(d[2]))) * wild; r.shift(d[0], (d[1] as Vector3) * (-0.22 + 0.30 * o)); r.size(d[0], Vector3.ONE * maxf(0.001, o))
	for q: Array in [["c1", 1.0], ["c2", -1.0]]: var j: Vector3 = r.joint[r.names[q[0]]]; r.hold(q[0], Transform3D(Basis(Vector3.UP, 0.5 * sin(t * 6.0) * wild), Vector3(j.x, j.y - 0.6 * (1.0 - wild), j.z + 0.15 * sin(t * 7.0) * wild)))
	r.pose(dt, 11.0 if k < 0.62 else 16.0)
	if k > 0.36 and _first("robe"): say("robe", Vector3(0, 0.5, 0)); _let_go()
	if k > 0.705 and _first("slam"): say("slam", Vector3(0, 0, 1.4))
	if k > 0.655 and _first("crown"): _uncrown()
	if not _gone: _candles(1.0 - 0.6 * smoothstep(0.45, 0.62, k))
	mat.set_shader_parameter("die", smoothstep(0.80, 0.99, k))
func _host() -> Node: return get_parent()
func _let_go() -> void:                                          # six of them, from under the hem, to the sides and behind; one comes out ahead
	var g := global_transform; var n := 0
	for a: Array in [[-68.0, 0.7, 1.5, 0.0], [74.0, 0.8, 1.6, 0.25], [122.0, 0.9, 1.3, 0.1], [-128.0, 0.8, 1.5, 0.4], [168.0, 1.2, 1.4, 0.6], [24.0, 0.3, 1.25, 0.55]]:
		var d := Dead.new(); _host().add_child(d); d.setup(n + 1, scale.x); var w := deg_to_rad(a[0]); var o := Vector3(sin(w), 0, cos(w)); d.global_transform = Transform3D(g.basis.orthonormalized() * Basis(Vector3.UP, w + 0.25 * sin(n * 2.4)), g * (o * float(a[1]) + Vector3(0, 0.0, -0.25))).scaled_local(Vector3.ONE * scale.x)
		d.set_process(is_processing()); d.heard.connect(func(what: String, where: Vector3) -> void: heard.emit(what, where)); d.roll(g.basis * (o * float(a[2])), 1.9 + 0.2 * (n % 3), a[3]); n += 1
func _uncrown() -> void:
	_gone = true; mat.set_shader_parameter("wick", 0.0); if crown == null: return
	var t := crown.global_transform
	rig._hang = rig._hang.filter(func(h: Array) -> bool: return h[1] != crown); crown.reparent(_host()); crown.global_transform = t; crown.set_process(is_processing()); crown.light(1.0); var f := global_basis.orthonormalized(); crown.drop(f * Vector3(0.55, 1.2, 1.9), global_position.y)
