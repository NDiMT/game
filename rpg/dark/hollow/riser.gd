extends Node3D
## THE LATE RISERS: people of the town, dead without a star, in the linen they were buried in. A person (dark/people/person.gd) without colour, with the calls of a monster (art/visuals.gd).
##   set_state(name, k)   as there, and "buried" "help" "bow" "sit" from game/monsters/hollow.gd        how "lunge" both hands reach for you | "chop" both fists come down from over the head
##   named(look)          one whose face the story knows
## Poses are goals of the hands, the chest and so on in metres, laid over what a person does by himself (person.gd _acts, heroes/hero.gd _keys).
## His gown goes with his knees, which that of a living person never has to
class Body extends "res://dark/people/person.gd":
	func _drape(w: float, s: float) -> void:
		super(w, s); var b := clampf(-0.08 - (_cur.hp as Vector3).y, 0.0, 0.4) / 0.4; if b <= 0.0: return
		for n: String in ["robr", "robl"]: rig.turn(n, Vector3(-1.05 * b, 0, 0))
		rig.turn("robb", Vector3(-0.45 * b, 0, 0)); rig.turn("skf", Vector3(-0.8 * b, 0, 0)); rig.turn("skf2", Vector3(0.6 * b, 0, 0))
const WAN := [Vector3(0.27, 0.235, 0.19), Vector3(0.22, 0.21, 0.185), Vector3(0.28, 0.225, 0.17), Vector3(0.19, 0.18, 0.165)]      # the skin of the dead
const LINEN := [Vector3(0.175, 0.145, 0.105), Vector3(0.15, 0.135, 0.115), Vector3(0.165, 0.13, 0.085), Vector3(0.12, 0.112, 0.105)]
const HAIRS := ["", "crop", "curls", "", "crop"]
const FINGERS := Vector3(-0.3, 0.9, 0.3)
const REACH := {"r": [Vector3(-0.17, 1.30, 0.52), Vector3(0.25, 0.75, 0.60), Vector3(0.10, -0.60, 0.80)], "l": [Vector3(0.15, 1.22, 0.55), Vector3(-0.25, 0.75, 0.60), Vector3(-0.10, -0.60, 0.80)], "c": Vector3(0.26, 0.05, 0), "n": Vector3(-0.14, 0.0, 0.16), "hp": Vector3(0, -0.05, 0.05)}
const DRAWN := {"r": [Vector3(-0.36, 1.60, 0.24), Vector3(0.2, 0.9, 0.25), Vector3(0.1, -0.2, 1.0)], "l": [Vector3(0.36, 1.52, 0.26), Vector3(-0.2, 0.9, 0.25), Vector3(-0.1, -0.2, 1.0)], "c": Vector3(-0.24, 0.10, 0.04), "n": Vector3(0.10, 0, 0.22), "hp": Vector3(0, -0.07, -0.12)}
const OVER := {"r": [Vector3(-0.12, 1.98, 0.02), Vector3(0.2, 0.3, -0.9), Vector3(0.1, 0.9, 0.3)], "l": [Vector3(0.12, 1.96, 0.02), Vector3(-0.2, 0.3, -0.9), Vector3(-0.1, 0.9, 0.3)], "c": Vector3(-0.30, 0, 0), "n": Vector3(0.24, 0, 0.12), "hp": Vector3(0, 0.0, -0.08)}
const DOWN := {"r": [Vector3(-0.09, 0.78, 0.55), Vector3(0.2, 0.2, 0.9), Vector3(0.1, -0.9, 0.3)], "l": [Vector3(0.09, 0.78, 0.55), Vector3(-0.2, 0.2, 0.9), Vector3(-0.1, -0.9, 0.3)], "c": Vector3(0.72, 0, 0), "n": Vector3(-0.35, 0, 0.1), "hp": Vector3(0, -0.12, 0.04)}
const SIT := {"r": [Vector3(-0.13, 0.62, 0.36), Vector3(0.4, 0.2, 0.9), Vector3(0.0, -1.0, 0.1)], "l": [Vector3(0.13, 0.62, 0.36), Vector3(-0.4, 0.2, 0.9), Vector3(0.0, -1.0, 0.1)], "hp": Vector3(0, -0.42, -0.10), "fr": Vector3(0.02, 0, 0.36), "fl": Vector3(-0.02, 0, 0.33), "c": Vector3(0.14, 0, 0), "n": Vector3(-0.16, 0, 0.05)}
const HELP := {"r": [Vector3(-0.14, 0.78, 0.62), Vector3(-0.5, 0.5, 0.7), Vector3(0.1, -0.3, 1.0)], "l": [Vector3(0.20, 0.90, 0.16), Vector3(-0.22, 0.04, 1.0), Vector3(0.05, -1.0, 0.04)], "c": Vector3(0.52, 0.10, 0), "n": Vector3(-0.22, 0, 0.06), "hp": Vector3(0, -0.10, -0.06)}
const BOW := {"c": Vector3(0.46, 0, 0), "n": Vector3(0.30, 0, 0), "h": Vector3(0.10, 0, 0)}
const HOLD_ON := {"r": [Vector3(-0.30, 1.52, 0.36), Vector3(0.6, 0.1, 0.7), Vector3(0.0, -1.0, 0.2)], "l": [Vector3(0.30, 1.52, 0.36), Vector3(-0.6, 0.1, 0.7), Vector3(0.0, -1.0, 0.2)], "c": Vector3(0.12, 0, 0), "n": Vector3(-0.30, 0, 0.1)}
const REEL := {"r": [Vector3(-0.42, 1.10, -0.02), Vector3(-0.5, 0.6, 0.5), Vector3(0.0, -0.6, 0.6)], "l": [Vector3(0.40, 1.16, 0.10), Vector3(0.5, 0.6, 0.5), Vector3(0.0, -0.6, 0.6)], "c": Vector3(-0.30, 0.2, 0.10), "n": Vector3(-0.30, 0.2, 0.3), "hp": Vector3(0.03, -0.09, -0.10)}
const STOOP := {"r": [Vector3(-0.20, 0.86, 0.17), Vector3(0.16, 0.16, 1.0), Vector3(-0.04, -1.0, 0.16)], "c": Vector3(0.17, 0, 0.05), "n": Vector3(0.05, 0, 0.17), "hp": Vector3(0, -0.035, 0)}      # how the dead stand
const KNEES := {"hp": Vector3(0, -0.46, 0.0), "fr": Vector3(0, 0.02, -0.30), "fl": Vector3(0, 0.02, -0.24), "c": Vector3(0.20, 0, 0.05), "n": Vector3(0.30, 0, 0.1), "r": [Vector3(-0.17, 0.52, 0.20), Vector3(0.16, 0.16, 1.0), Vector3(-0.04, -1.0, 0.16)], "l": [Vector3(0.17, 0.52, 0.18), Vector3(-0.22, 0.04, 1.0), Vector3(0.05, -1.0, 0.04)]}
const LIES := 5.0                                              # s he lies there, then the earth has him again
var who: Node3D
var anchors := {}
var tall := 1.75
var how := ""
var habit := ""
var guard := 0.0
var step_ := 0.0                                               # tools: a fixed step instead of the clock
var _t := 0
var _clock := 0.0
var _hurt := 0.0
var _push := Vector3.ZERO
var _die := -1.0
var _w := {}                                                   # pose -> how far it is taken up
var _seed := 0.0
var _said := 0.0
func setup(id: int, size: float) -> void:
	_seed = fmod(id * 0.6180339, 1.0); _clock = _seed * 9.0; var g := RandomNumberGenerator.new(); g.seed = hash([id, "riser"]); var w := g.randf() < 0.45
	named({"body": int(w), "face": g.randi() % 8, "mix": [g.randi() % 8, g.randf() * 0.6], "age": g.randf_range(0.35, 1.0), "hair": "bun" if w else HAIRS[g.randi() % HAIRS.size()], "haircol": [1, 1, 6, 7, 7][g.randi() % 5], "beard": 0 if w else g.randi() % 5, "skin": 7, "tall": g.randf_range(0.93, 1.03)}, g.randi()); scale = Vector3.ONE * size
func named(look: Dictionary, n := 0) -> void:
	if who == null: who = Body.new(); add_child(who); who.set_process(false)
	who.make(look, {"is": "linen", "dye": [LINEN[n % LINEN.size()], LINEN[n % LINEN.size()] * 0.55, Vector3(0.10, 0.09, 0.08), Vector3(0.11, 0.09, 0.07)], "stand": "rest"}); anchors = who.anchors; tall = who.tall; anchors["hand"] = anchors.hand_r
	who.flesh.set_shader_parameter("tone", WAN[n % WAN.size()]); who.flesh.set_shader_parameter("hue", Vector2(0.90, 0.80)); who.flesh.set_shader_parameter("flush", 0.0); who.flesh.set_shader_parameter("iris", Vector3(0.40, 0.44, 0.43)); who.flesh.set_shader_parameter("grime", 0.85)
	who.mood("sorrow" if n % 3 else "tired")
func _to(name_: String, goal: float, dt: float, quick := 7.0) -> void: _w[name_] = lerpf(_w.get(name_, 0.0), goal, 1.0 - exp(-dt * quick))
func set_state(name_: String, k: float) -> void:
	if _die >= 0.0: return
	var now := Time.get_ticks_usec(); var dt := clampf((now - _t) * 1e-6, 0.0, 0.05) if _t > 0 else 0.016
	if step_ > 0.0: dt = step_
	_t = now; _clock += dt; var speed := 0.0; var want := {}; var quick := 6.0; var y := 0.0
	match name_:
		"walk": speed = 1.5; want = {"stoop": 1.0}
		"wind":                                                         # the last tenth belongs to the blow: a body has weight and lags behind
			quick = 9.0 if k < 0.88 else 30.0; want = ({"down": 1.0} if how == "chop" else {"reach": 1.0}) if k >= 0.88 else {"over": smoothstep(0.0, 0.7, k)} if how == "chop" else {"drawn": smoothstep(0.0, 0.5, k) * (1.0 - smoothstep(0.75, 1.0, k)), "reach": smoothstep(0.75, 1.0, k) * 0.4}
		"strike": quick = 26.0; want = {"down": 1.0} if how == "chop" else {"reach": 1.0}
		"after": quick = 5.0; want = {"down" if how == "chop" else "reach": 1.0 - smoothstep(0.35, 0.8, k), "stoop": smoothstep(0.4, 1.0, k)}
		"stun": want = {"reel": 1.0}
		"buried": y = -2.2
		"rise": want = {"hold": 1.0 - smoothstep(0.62, 0.90, k), "stoop": k}; y = -1.86 * (1.0 - _climb(k)); quick = 5.0
		"sit": want = {"sit": 1.0}
		"kneel": want = {"knees": 1.0}; quick = 5.0
		"help": want = {"help": smoothstep(0.0, 0.25, k) * (1.0 - smoothstep(0.85, 1.0, k))}
		"bow": want = {"bow": sin(PI * clampf(k, 0.0, 1.0)), "stoop": 0.4}; quick = 9.0
		_: want = {"stoop": 1.0}
	for n: String in _all: if want.has(n) or _w.get(n, 0.0) > 0.002: _to(n, want.get(n, 0.0), dt, quick)
	_layers(dt)
	who.visible = name_ != "buried"; who.position.y = y
	if _hurt > 0.0: _hurt = maxf(0.0, _hurt - dt * 4.0); who.position.x = _push.x * _hurt * _hurt * 0.12; who.position.z = _push.z * _hurt * _hurt * 0.12; who.rotation = Vector3(_push.z, 0, -_push.x) * _hurt * _hurt * 0.15
	if _said > 0.0: _said -= dt; if _said <= 0.0: who.say(false)
	if who.visible: who.pose(speed, dt)
func _climb(k: float) -> float: return 0.42 * smoothstep(0.02, 0.30, k) + 0.16 * smoothstep(0.42, 0.60, k) + 0.42 * smoothstep(0.66, 0.95, k)      # the arms, a rest, a knee, and up
const _all := {"stoop": STOOP, "sit": SIT, "hold": HOLD_ON, "help": HELP, "bow": BOW, "drawn": DRAWN, "over": OVER, "reach": REACH, "down": DOWN, "reel": REEL, "knees": KNEES}
func _layers(dt: float) -> void:
	who._acts = []; for n: String in _all: var x: float = _w.get(n, 0.0); if x > 0.002: who._acts.append([n, minf(x, 0.998) - dt, 1.0, [[0.0, 1.0, {}], [1.0, 1.0, _all[n]]]])
## The turf he has come through: a mouth in the ground with what lay on it heaped round it. Made beforehand, shown when he moves
static func mouth(seed__: int) -> MeshInstance3D:
	var g := RandomNumberGenerator.new(); g.seed = seed__; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); const N := 26; var rings := [[0.0, 0.012, 0.0], [0.50, 0.012, 0.03], [0.60, 0.10, 0.12], [0.76, 0.20, 0.36], [0.95, 0.13, 0.42], [1.22, -0.05, 0.30]]; var p := []
	for r: Array in rings:
		var l := []; for i in N: var a := TAU * i / N; var w: float = g.randf_range(-1.0, 1.0); var far: float = r[0] * (1.0 + 0.10 * w * float(r[0] > 0.0)); l.append([Vector3(cos(a) * far * 0.80, r[1] + (0.09 * g.randf_range(-0.6, 1.0) if r[1] > 0.05 else 0.0), sin(a) * far * 1.05), r[2] * g.randf_range(0.75, 1.1)])
		p.append(l)
	for k in rings.size() - 1:
		for i in N:
			var j := (i + 1) % N; for q: Array in [p[k][i], p[k + 1][i], p[k + 1][j], p[k][i], p[k + 1][j], p[k][j]]: st.set_color(Color(q[1], q[1], q[1])); st.add_vertex(q[0])
	st.generate_normals(); var m := MeshInstance3D.new(); m.mesh = st.commit(); var mat := preload("res://dark/look.gd").shader("plain"); mat.set_shader_parameter("id", 3.0); mat.set_shader_parameter("dark_density", 64.0); m.material_override = mat; return m
func speaks(s: float) -> void: _said = s; who.say(true)
func looks(p: Vector3) -> void: who.look_at_point(p)
func hurt(dir := Vector3.ZERO) -> void:
	_hurt = 1.0; var d := global_basis.inverse() * dir; _push = Vector3(d.x, 0, d.z).normalized() if d.length() > 0.01 else Vector3(0, 0, -1); who._hurt = 1.0
	if who.rig: who.rig.kick("chest", Vector3(_push.z * 0.5, randf_range(-0.4, 0.4), -_push.x * 0.5)); who.rig.kick("head", Vector3(_push.z * 0.8, randf_range(-0.5, 0.5), -_push.x * 0.6))
func die() -> void: if _die < 0.0: _die = 0.0; who.mood("calm"); who.look_at_point(Vector3.INF)
func _process(dt: float) -> void:                              # down on his knees, over on his side, still; then the earth
	if _die < 0.0: return
	if step_ > 0.0: dt = step_
	_die += dt; for n: String in _w: if n != "knees": _to(n, 0.0, dt, 8.0)
	_to("knees", 1.0, dt, 7.0); _layers(dt)
	var over := smoothstep(0.55, 1.15, _die); over *= over; who.rotation = Vector3(-0.10 * over, 0, (1.42 if _seed < 0.5 else -1.42) * over); who.position = Vector3(0, 0.13 * over - 1.0 * smoothstep(LIES, LIES + 1.8, _die), 0)
	var shut: PackedFloat32Array = who.does; who.pose(0.0, dt); shut = who.does; if _die > 0.9: shut[0] = 1.0; shut[1] = 1.0; who.flesh.set_shader_parameter("does", shut)
	if _die > LIES + 1.8: queue_free()
func capsules() -> Array: return [] if _die > 1.6 or not who.visible else who.capsules()
func mark(bits: int) -> void: who.mat.set_shader_parameter("marks", bits & 15)
func rule(_name: String) -> void: pass
