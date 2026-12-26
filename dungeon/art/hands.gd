extends Node3D
## One's own two hands and what they hold, a child of the camera (looks along -z).
##   setup(cls)   arm(id) = the weapon of game/items.gd ("w:mace:fire:2"); without it the hands ask whoever they belong to for kit.weapon
##   move(speed, bob_phase, turn, fall, dt) every frame   act(name) = the deeds of ARCHITECTURE.md   show_hands(on)
##   tip() = where magic leaves, in the world
## A blow lands AT[family] seconds after its act, the same numbers as in game/items.gd.
const Files := preload("res://core/files.gd")
const Mats := preload("res://art/mats.gd")
const Rig := preload("res://art/rig.gd")
const Arm := preload("res://art/arm.gd")
const CLASSES := ["knight", "ranger", "mage", "cleric"]
const FIRST := {"knight": "w:sword:-:0", "ranger": "w:bow:-:0", "mage": "w:wand:-:0", "cleric": "w:censer:-:0"}
const AT := {"sword": 0.13, "mace": 0.24, "spear": 0.12, "flail": 0.2, "censer": 0.16, "bell": 0.22, "candlestick": 0.13}
## Where the hands rest: [place, turn] right, [place, turn, what the left one does]. Turns are euler angles; the left hand is the mirror of the right one, its numbers are too (+x = outwards).
const REST := {
	"sword": [Vector3(0.34, -0.31, -0.62), Vector3(-0.35, 0.15, -0.2)], "mace": [Vector3(0.36, -0.33, -0.62), Vector3(-0.25, 0.15, -0.28)], "spear": [Vector3(0.30, -0.27, -0.46), Vector3(-1.32, 0.1, 0.0)], "flail": [Vector3(0.33, -0.23, -0.66), Vector3(-0.45, 0.2, 0.25)],
	"wand": [Vector3(0.33, -0.27, -0.60), Vector3(-0.62, 0.1, 0.22)], "staff": [Vector3(0.36, -0.30, -0.66), Vector3(-0.18, 0.0, -0.12)], "tome": [Vector3(0.36, -0.30, -0.56), Vector3(-0.5, 0.35, 0.5)], "skulls": [Vector3(0.36, -0.40, -0.56), Vector3(-0.4, 0.2, 1.3)],
	"bow": [Vector3(0.20, -0.33, -0.42), Vector3(-0.2, 0.3, 1.1)], "longbow": [Vector3(0.20, -0.33, -0.42), Vector3(-0.2, 0.3, 1.1)], "crossbow": [Vector3(0.20, -0.25, -0.50), Vector3(0.05, 0.08, 0.0)], "knives": [Vector3(0.34, -0.29, -0.58), Vector3(-0.5, 0.25, 0.1)],
	"censer": [Vector3(0.31, 0.0, -0.70), Vector3(0.1, 0.2, -0.5)], "bell": [Vector3(0.35, -0.29, -0.62), Vector3(-0.3, 0.1, -0.25)], "candlestick": [Vector3(0.33, -0.36, -0.60), Vector3(-0.3, 0.1, -0.12)], "beads": [Vector3(0.31, -0.07, -0.62), Vector3(0.0, 0.2, 0.35)]}
const LEFT := {"knight": [Vector3(0.43, -0.37, -0.62), Vector3(0.1, 0.35, -0.1)], "ranger": [Vector3(0.40, -0.52, -0.6), Vector3(-0.4, 0.2, 0.5)], "mage": [Vector3(0.35, -0.27, -0.60), Vector3(0.1, 0.25, 0.75)], "cleric": [Vector3(0.36, -0.30, -0.60), Vector3(0.0, 0.25, 0.75)]}
const BOW := [Vector3(0.10, -0.17, -0.66), Vector3(-0.05, 0.06, 0.42)]
const WRIST := Vector3(0.052, -0.03, 0.082)
const ARM := Vector3(0.1779, -0.4995, 0.8479)                   # the way the forearm was baked
const FIST := 0.0                                               # how far the fingers are open: 0 closed round a grip, 1 flat
var cls := "knight"
var arm_id := ""
var weapon: Node3D
var shield: Node3D
var off: Node3D                                                 # a second weapon in the left hand
var glow := 0.0                                                 # 0..1 light gathers in the left palm
var _hands := []                                                # right, left: {n, rig, mat, p, q, open, side}
var _acts := []                                                 # what they are doing: [name, seconds, length]
var _side := 1.0
var _sway := Vector2.ZERO
var _kick := 0.0; var _tilt := 0.0; var _down := 0.0; var _gone := 1.0
var _block := 0.0; var _up := false; var _away := false; var _draw := 0.0; var _pulls := false
var _t := 0.0
var _next := ""                                                 # the weapon that comes up when this one is down
var _orb: MeshInstance3D
var _trail: MeshInstance3D; var _way_ := []                     # [near end, far end, seconds old]

func setup(cls_: String) -> void:
	cls = cls_ if cls_ in CLASSES else "knight"
	for i in 2:
		var n := Node3D.new(); add_child(n); var mat := Mats.flesh(Mats.WHO.hands + i); mat.set_shader_parameter("near", 1.0); var r := Rig.new("hand_%d" % CLASSES.find(cls), mat)
		var m := MeshInstance3D.new(); m.mesh = r.mesh; m.material_override = mat; m.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)); n.add_child(m)
		_hands.append({"n": n, "rig": r, "mat": mat, "p": Vector3(0.4, -1.0, -0.6), "q": Quaternion.IDENTITY, "open": 0.0, "side": 1.0 if i == 0 else -1.0})
	if cls == "knight": shield = Arm.new(); _hands[1].n.add_child(shield); shield.setup("shield:0", Mats.WHO.hands + 1, true)
	_orb = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 10; s.rings = 6; _orb.mesh = s; var gm := Mats.shader("glow"); gm.set_shader_parameter("near", 1.0); _orb.material_override = gm; add_child(_orb); _orb.visible = false
	_trail = MeshInstance3D.new(); _trail.mesh = ImmediateMesh.new(); _trail.material_override = Mats.plain("trail"); _trail.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)); add_child(_trail)
	_take(FIRST[cls])
func arm(id: String) -> void:
	if id == arm_id: return
	if weapon == null: _take(id)
	else: _next = id; if not _busy("switch"): _acts.append(["switch", 0.0, 0.42])
func _take(id: String) -> void:
	arm_id = id; if weapon: weapon.queue_free()
	weapon = Arm.new(); var left: bool = Arm.parse(id)[0] in ["bow", "longbow", "tome"]; (_hands[1].n if left else _hands[0].n).add_child(weapon); weapon.setup(id, Mats.WHO.hands + 2, true); weapon.frame = get_parent() as Node3D if get_parent() is Node3D else null
	if left: weapon.scale.x = -1.0
	if weapon.fam == "skulls": weapon.reparent(self, false); weapon.position = Vector3(0, -0.12, -0.72)
	if weapon.fam == "staff": weapon.position.y = -0.34
	if weapon.fam == "candlestick": weapon.position.y = -0.12
	if weapon.fam == "tome": weapon.position = Vector3(0.05, 0.065, -0.05); weapon.rotation = Vector3(0, 0, 0)
	if shield and shield.grade != weapon.grade: shield.queue_free(); shield = Arm.new(); _hands[1].n.add_child(shield); shield.setup("shield:%d" % weapon.grade, Mats.WHO.hands + 1, true)
func _ask() -> void:                                             # whose hands are these, and what did he pick up?
	var n: Node = get_parent()
	while n and not "kit" in n: n = n.get_parent()
	if n and n.kit and "weapon" in n.kit and n.kit.weapon is Dictionary: arm(str(n.kit.weapon.get("id", arm_id)))
func tip() -> Vector3: return weapon.tip() if weapon else global_position
func show_hands(on: bool) -> void: _down = 0.0 if on else 1.0

func _busy(n: String) -> bool: return _acts.any(func(a): return a[0] == n)
func act(n: String) -> void:
	var f: String = weapon.fam if weapon else "sword"; var at: float = AT.get(f, 0.13)
	match n:
		"switch": _ask(); if not _busy("switch"): _acts.append(["switch", 0.0, 0.42])
		"dodge": _kick = 1.0; _tilt = randf_range(0.6, 1.0) * (1.0 if randf() > 0.5 else -1.0)
		"land": _kick = 0.8
		"hurt": _kick = 0.7; _tilt = randf_range(-0.6, 0.6)
		"shieldup": _up = true
		"shielddn": _up = false
		"catch": _away = false; _kick = 0.4; if f == "bow" or f == "longbow": weapon.loaded = true
		"draw": _pulls = true
		_:
			_acts = _acts.filter(func(a): return a[0] in ["switch", "reload"])
			if n in ["swing", "swing2", "heavy", "poke", "censer"]:
				if n in ["swing", "swing2"] : _side = 1.0 if n == "swing" else -1.0
				_acts.append([n, 0.0, at * 2.9])
			else:
				var len_: float = {"bash": 0.34, "throw": 0.4, "leap": 0.7, "slam": 0.45, "arrow": 0.3, "pierce": 0.42, "knife": 0.19, "trap": 0.4, "volley": 0.6, "bolt": 0.24, "ring": 0.5, "fireball": 0.46, "blink": 0.25, "bead": 0.34, "circle": 0.6, "light": 0.7, "grow": 0.6}.get(n, 0.0)
				if len_ > 0.0: _acts.append([n, 0.0, len_])
				if n in ["arrow", "pierce", "volley"]: _pulls = false; if f == "crossbow": _acts.append(["reload", 0.0, 0.85])
				if n == "knife": _side = -_side
				if n == "throw": _away = true

## rest -> up at t0 -> end at t1 (the blow) -> rest. e: [place, turn]
static func _way(a: Dictionary, k: float, t0: float, t1: float, t2: float, up: Array, end: Array, bow := 0.0) -> void:
	var p: Vector3 = a.p; var q: Quaternion = a.q; var qu := Quaternion.from_euler(up[1]); var qe := Quaternion.from_euler(end[1])
	if k < t0: var u := ease(k / t0, 0.45); a.p = p.lerp(up[0], u); a.q = q.slerp(qu, u)
	elif k < t1: var u := ease((k - t0) / (t1 - t0), 0.55); a.p = (up[0] as Vector3).lerp(end[0], u) + Vector3(0, 0, -bow * sin(PI * u)); a.q = qu.slerp(qe, u)
	elif k < t2: a.p = end[0]; a.q = qe
	else: var u := smoothstep(0.0, 1.0, (k - t2) / (1.0 - t2)); a.p = (end[0] as Vector3).lerp(p, u); a.q = qe.slerp(q, u)

func move(speed: float, bob: float, turn: Vector2, fall: float, dt: float) -> void:
	_t += dt; var f: String = weapon.fam
	_sway = _sway.lerp((turn * 0.9 / maxf(dt, 0.004) * 0.016).limit_length(0.09), minf(1.0, dt * 12.0)); _kick = maxf(0.0, _kick - dt * 4.0); _tilt = lerpf(_tilt, 0.0, minf(1.0, dt * 7.0)); _gone = lerpf(_gone, _down, minf(1.0, dt * 12.0))
	var w := clampf(speed / 5.0, 0.0, 1.0); var br := sin(_t * 1.6) * (1.0 - w)
	var off_ := Vector3(sin(bob) * 0.02 * w - _sway.x, -absf(cos(bob)) * 0.024 * w - _sway.y - _kick * 0.07 - _gone * 0.75 + clampf(-fall * 0.007, -0.05, 0.06) + 0.004 * br, 0.02 * w)
	var r := {"p": REST[f][0], "q": Quaternion.from_euler(REST[f][1])}; var lr: Array = LEFT[cls]; var l := {"p": lr[0], "q": Quaternion.from_euler(lr[1])}
	var ro := 0.0; var lo := 0.75; var loaded := true; var goal_draw := 0.0; var glow_ := 0.0; var tip_ := 0.0; var snap := false
	if cls == "knight": lo = 0.0
	match f:
		"bow", "longbow": l = {"p": BOW[0], "q": Quaternion.from_euler(BOW[1])}; lo = 0.0; ro = 0.1
		"crossbow": l = {"p": Vector3(-0.12, -0.21, -0.74), "q": Quaternion.from_euler(Vector3(0.1, 0.5, 1.35))}; lo = 0.35
		"tome": l = {"p": Vector3(0.15, -0.31, -0.58), "q": Quaternion.from_euler(Vector3(0.95, 0.05, 0.0))}; lo = 0.55; ro = 0.45
		"skulls": l = {"p": Vector3(0.36, -0.40, -0.56), "q": Quaternion.from_euler(Vector3(-0.4, 0.2, 1.3))}; ro = 0.6; lo = 0.6; var s := 0.02 * sin(_t * 2.3); r.p.y += s; l.p.y -= s
		"knives": lo = 0.5
	_block = move_toward(_block, 1.0 if _up else 0.0, dt * 9.0)
	for a in _acts:
		a[1] += dt; var k: float = clampf(a[1] / a[2], 0.0, 1.0); var T := 1.0 / 2.9; var s := _side
		match a[0]:
			"switch":
				var u := sin(PI * k); r.p.y -= 0.55 * u; if f in ["bow", "longbow", "tome", "crossbow", "skulls"]: l.p.y -= 0.55 * u
				if k >= 0.5 and _next != "": _take(_next); _next = ""; f = weapon.fam; return
			"swing", "swing2":
				snap = true
				if f == "flail": _way(r, k, T * 0.7, T * 1.35, 0.6, [Vector3(0.44 * s, 0.10, -0.52), Vector3(0.2, 0, -0.9 * s)], [Vector3(-0.30 * s, -0.16, -0.72), Vector3(-1.2, 0.3 * s, 1.2 * s)], 0.2)
				else: _way(r, k, T * 0.62, T * 1.3, 0.55, [Vector3(0.42 * s + 0.05, 0.03, -0.52), Vector3(-0.3, -0.3 * s, -1.0 * s)], [Vector3(-0.42 * s + 0.02, -0.34, -0.72), Vector3(-1.3, 0.5 * s, 1.2 * s)], 0.18)
			"heavy": snap = true; _way(r, k, T * 0.7, T * 1.15, 0.62, [Vector3(0.20, 0.17, -0.42), Vector3(0.75, 0.1, 0.25)], [Vector3(0.05, -0.36, -0.74), Vector3(-1.75, 0.0, 0.28)], 0.2); if k > T and k < T + 0.12: _kick = maxf(_kick, 0.5)
			"poke": snap = true; var lift := -1.45 if f == "candlestick" else -1.5; _way(r, k, T * 0.6, T * 1.1, 0.5, [Vector3(0.32, -0.22, -0.26), Vector3(lift, 0.12, 0)], [Vector3(0.10, -0.17, -0.98), Vector3(lift, 0.06, 0.2)])
			"censer":
				snap = true; _side = s
				if f == "candlestick": _way(r, k, T * 0.6, T * 1.1, 0.5, [Vector3(0.32, -0.24, -0.34), Vector3(-1.0, 0.12, 0)], [Vector3(0.10, -0.19, -0.90), Vector3(-1.4, 0.06, 0.2)])
				elif f == "bell": _way(r, k, T * 0.7, T * 1.15, 0.6, [Vector3(0.30, 0.13, -0.46), Vector3(0.5, 0.1, -0.2)], [Vector3(0.06, -0.24, -0.76), Vector3(-1.6, 0.0, 0.3)], 0.15); if k > T * 1.05 and weapon.clap <= 0.0: weapon.clap = 1.0
				else: _way(r, k, T * 0.6, T * 1.4, 0.6, [Vector3(0.50, 0.05, -0.50), Vector3(0.0, 0, -1.0)], [Vector3(-0.34, 0.0, -0.74), Vector3(-0.6, 0.4, 0.9)], 0.22)
			"bash": snap = true; _way(l, k, 0.2, 0.4, 0.6, [Vector3(0.36, -0.26, -0.44), Vector3(0.0, 0.2, 0.0)], [Vector3(0.02, -0.14, -0.86), Vector3(-0.1, 0.0, 0.05)])
			"throw": snap = true; _way(l, k, 0.25, 0.5, 0.65, [Vector3(0.62, -0.10, -0.44), Vector3(0.1, -0.8, -0.3)], [Vector3(-0.02, -0.14, -0.86), Vector3(-0.4, 0.7, 0.2)]); if k > 0.42: lo = 0.9
			"leap": _way(r, k, 0.3, 0.8, 0.9, [Vector3(0.30, 0.10, -0.5), Vector3(0.5, 0, -0.2)], [Vector3(0.26, 0.16, -0.46), Vector3(0.7, 0, 0.0)]); _way(l, k, 0.3, 0.8, 0.9, [Vector3(0.44, -0.12, -0.6), Vector3(0, 0.3, 0)], [Vector3(0.44, -0.08, -0.6), Vector3(0, 0.3, 0)])
			"slam": snap = true; _way(r, k, 0.02, 0.18, 0.55, [Vector3(0.24, 0.14, -0.46), Vector3(0.6, 0, 0)], [Vector3(0.12, -0.42, -0.72), Vector3(-1.7, 0, 0.2)]); _kick = maxf(_kick, 0.6 * (1.0 - k))
			"trap": _way(l, k, 0.35, 0.6, 0.7, [Vector3(0.42, -0.10, -0.40), Vector3(0.4, 0, 0)], [Vector3(0.05, -0.20, -0.86), Vector3(-1.2, 0, 0)]); lo = 0.0 if k < 0.5 else 1.0
			"volley": var u := sin(PI * minf(1.0, k * 1.3)); l.q = (l.q as Quaternion).slerp(Quaternion.from_euler(Vector3(0.95, 0.1, 0.35)), u); l.p = (l.p as Vector3).lerp(Vector3(0.10, -0.02, -0.62), u); loaded = k < 0.3 or k > 0.85; goal_draw = 1.0 if k < 0.3 else 0.0
			"arrow", "pierce":
				loaded = k > 0.62; tip_ = (1.0 - k) * (1.0 if a[0] == "arrow" else 1.7)
				if f == "crossbow": loaded = false; r.p.z += 0.10 * maxf(0.0, 1.0 - k * 2.0); r.q = (r.q as Quaternion) * Quaternion.from_euler(Vector3(0.16 * maxf(0.0, 1.0 - k * 1.6), 0, 0)); l.p.z += 0.10 * maxf(0.0, 1.0 - k * 2.0)
				else: l.p.z -= 0.03 * tip_; l.p.y += 0.015 * tip_; goal_draw = 0.0; ro = 0.7 * (1.0 - k)
			"reload":
				loaded = k > 0.72; var u := sin(PI * k); r.q = (r.q as Quaternion) * Quaternion.from_euler(Vector3(-0.35 * u, 0, 0.3 * u)); r.p.y -= 0.05 * u; l.p = (l.p as Vector3).lerp(Vector3(-0.17, -0.12, -0.50 + 0.12 * sin(k * 12.0)), smoothstep(0.1, 0.35, k) * (1.0 - smoothstep(0.75, 1.0, k))); lo = 0.1
			"knife": snap = true; _way(r, k, 0.12, 0.55, 0.65, [Vector3(0.38 * s + 0.06, -0.02, -0.42), Vector3(0.35, 0.1, -0.35 * s)], [Vector3(0.10 * s + 0.05, -0.18, -0.84), Vector3(-1.4, 0.1, 0.2 * s)]); ro = 0.6 if k > 0.4 and k < 0.8 else 0.0; loaded = k > 0.8 or k < 0.35
			"bolt":
				if f == "tome": r.p += Vector3(-0.14, 0.12, -0.18) * sin(PI * minf(1.0, k * 1.2 + 0.2)); r.q = Quaternion.from_euler(Vector3(-1.1, 0.2, 0.2)); ro = 0.3 + 0.5 * sin(_t * 40.0) * (1.0 - k)
				elif f == "skulls": pass
				elif f == "staff": _way(r, k, 0.12, 0.4, 0.55, [Vector3(0.38, -0.2, -0.5), Vector3(0.12, 0, -0.1)], [Vector3(0.22, -0.18, -0.82), Vector3(-0.75, 0, 0.12)])
				else: _way(r, k, 0.1, 0.38, 0.5, [Vector3(0.34, -0.17, -0.5), Vector3(-0.1, 0.1, 0.0)], [Vector3(0.22, -0.20, -0.78), Vector3(-1.25, 0.0, 0.22)])
			"ring": glow_ = 1.0 - k; for h in [r, l]: _way(h, k, 0.25, 0.5, 0.7, [Vector3(0.22, 0.10, -0.52), Vector3(0.3, 0, 0.6)], [Vector3(0.52, -0.40, -0.56), Vector3(-0.6, 0, 1.0)]); lo = 1.0
			"fireball": glow_ = bump(k, 0.0, 0.3) * (1.0 - bump(k, 0.42, 0.5)); _way(l, k, 0.36, 0.55, 0.7, [Vector3(0.34, 0.06, -0.40), Vector3(0.6, 0.2, 0.5)], [Vector3(-0.02, -0.08, -0.88), Vector3(0.9, 0.0, 0.6)]); lo = 1.0
			"blink": for h in [r, l]: h.p = (h.p as Vector3).lerp(Vector3(0.12, -0.16, -0.44), sin(PI * k))
			"bead": _way(r, k, 0.25, 0.5, 0.6, [Vector3(0.40, 0.06, -0.44), Vector3(0.5, 0.1, -0.2)], [Vector3(0.10, -0.12, -0.84), Vector3(-1.2, 0.1, 0.3)])
			"circle": glow_ = bump(k, 0.0, 0.3) * (1.0 - bump(k, 0.55, 0.7)); _way(l, k, 0.38, 0.6, 0.75, [Vector3(0.18, 0.10, -0.54), Vector3(0.9, 0.1, 0.3)], [Vector3(0.16, -0.36, -0.66), Vector3(-0.5, 0.1, 1.45)]); lo = 1.0
			"light": glow_ = 1.0 - bump(k, 0.6, 1.0); _way(l, k, 0.2, 0.3, 0.6, [Vector3(0.14, 0.16, -0.60), Vector3(1.0, 0.0, 0.2)], [Vector3(0.12, 0.20, -0.62), Vector3(1.1, 0.0, 0.2)]); lo = 1.0
			"grow": var u := 1.0 - k; r.p.y -= 0.7 * u * u; l.p.y -= 0.7 * u * u; ro = u; lo = u
	_acts = _acts.filter(func(a): return a[1] < a[2])
	# the shield, and pulling the string
	if cls == "knight" and _block > 0.0: var u := smoothstep(0.0, 1.0, _block); l.p = (l.p as Vector3).lerp(Vector3(0.20, -0.30, -0.62), u); l.q = (l.q as Quaternion).slerp(Quaternion.from_euler(Vector3(0.05, 0.06, 0.08)), u); r.p = (r.p as Vector3).lerp(r.p + Vector3(0.08, -0.08, 0.06), u)
	if _pulls: goal_draw = 1.0
	_draw = move_toward(_draw, goal_draw, dt * (1.9 if goal_draw > 0.5 else 30.0))
	if f in ["bow", "longbow"]:
		if _draw > 0.0: l.q = (l.q as Quaternion).slerp(Quaternion.from_euler(Vector3(0.0, 0.03, 0.25)), _draw); l.p += Vector3(-0.02, 0.02, -0.05) * _draw + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.0018 * bump(_draw, 0.8, 1.0)
	# one follows, the other too
	for i in 2:
		var h: Dictionary = _hands[i]; var g: Dictionary = r if i == 0 else l; var fl := 1.0 - exp(-dt * (90.0 if snap else 24.0)); var sd: float = h.side
		h.p = (h.p as Vector3).lerp(g.p, fl); h.q = (h.q as Quaternion).slerp(g.q, fl); h.open = lerpf(h.open, ro if i == 0 else lo, 1.0 - exp(-dt * 26.0))
		var q: Quaternion = h.q; if sd < 0.0: q = Quaternion(q.x, -q.y, -q.z, q.w)
		var p := Vector3(h.p.x * sd, h.p.y, h.p.z) + off_ * (1.0 if i == 0 else 1.15) + Vector3(0, 0, 0.05 * _kick)
		if i == 0 and f in ["bow", "longbow"] and not _busy("switch"):       # the right hand is at the string
			var b: Transform3D = _hands[1].n.transform * weapon.transform; var nock := b * Vector3(0.0, 0.0, 0.16 + 0.40 * _draw); var near_ := maxf(bump(_draw, 0.0, 0.06), 0.0 if _busy("arrow") or _busy("pierce") else bump(sin(_t * 0.0) + 1.0, 0.5, 1.0) * 0.0)
			p = p.lerp(nock + Vector3(-0.005, -0.01, 0.0), near_); q = q.slerp(b.basis.get_rotation_quaternion() * Quaternion.from_euler(Vector3(0.0, 0.25, 1.35)), near_) if near_ > 0.0 else q
		var n: Node3D = h.n; n.transform = Transform3D(Basis(q) * Basis.from_euler(Vector3(0, 0, _tilt * 0.14 + _sway.x * 0.6)) * Basis.from_scale(Vector3(sd, 1, 1)), p)
		_fingers(h, dt)
	weapon.draw = _draw; weapon.loaded = loaded
	if weapon.frame: weapon.down = weapon.frame.global_basis.inverse() * Vector3.DOWN
	if f == "skulls":
		weapon.position = Vector3(0, -0.20, -0.70) + off_ * 0.7
		for a in _acts: if a[0] == "bolt": weapon.position += Vector3(0, 0.02, -0.16) * sin(PI * (a[1] / a[2]))
	weapon.visible = _gone < 0.9; weapon.pose(dt)
	if off: off.pose(dt)
	if shield: shield.visible = not _away; shield.pose(dt)
	if cls == "mage" and f != "tome" and f != "crossbow": glow_ = maxf(glow_, 0.16 + 0.04 * sin(_t * 5.0))
	_streak(dt, snap and weapon.fam in ARCS and _acts.any(func(a): return a[0] in ["swing", "swing2", "heavy", "censer"] and a[1] / a[2] > 0.2 and a[1] / a[2] < 0.5))
	glow = lerpf(glow, glow_, minf(1.0, dt * 16.0)); _orb.visible = glow > 0.03
	if _orb.visible: var h: Dictionary = _hands[1]; _orb.position = (h.n as Node3D).transform * Vector3(-0.015, 0.02, -0.05) + Vector3(0, 0.055, -0.01); _orb.scale = Vector3.ONE * (0.012 + 0.05 * glow) * (1.0 + 0.12 * sin(_t * 31.0))

const ARCS := {"sword": [0.3, 0.85], "mace": [0.3, 0.6], "flail": [-1.0, 0.0], "censer": [-1.0, 0.0], "beads": [-1.0, 0.0], "bell": [0.1, 0.32], "candlestick": [0.4, 0.85]}
func _streak(dt: float, on: bool) -> void:                       # an arc of light behind a fast blade
	for w in _way_: w[2] += dt
	while _way_ and (_way_[0][2] > 0.085 or _way_.size() > 9): _way_.pop_front()
	if on:
		var t: Transform3D = global_transform.affine_inverse() * weapon.global_transform; var c: Array = ARCS[weapon.fam]
		if c[0] < 0.0: var e: Vector3 = global_transform.affine_inverse() * weapon.tip(); _way_.append([e + (t.origin - e).normalized() * 0.12, e - (t.origin - e).normalized() * 0.06, 0.0])
		else: _way_.append([t * Vector3(0, c[0], 0), t * Vector3(0, c[1], 0), 0.0])
	var im: ImmediateMesh = _trail.mesh; im.clear_surfaces(); _trail.visible = _way_.size() > 1
	if _way_.size() < 2: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in _way_.size() - 1:
		for j in 3:                                                      # rounder than the few pictures there are
			var q := [_arc(i, j / 3.0, 0), _arc(i, j / 3.0, 1), _arc(i, (j + 1) / 3.0, 0), _arc(i, (j + 1) / 3.0, 1)]; var a := (i + j / 3.0) / (_way_.size() - 1); var b := (i + (j + 1) / 3.0) / (_way_.size() - 1)
			for v in [[0, a, 0.0], [1, a, 1.0], [2, b, 0.0], [2, b, 0.0], [1, a, 1.0], [3, b, 1.0]]: im.surface_set_uv(Vector2(v[1], v[2])); im.surface_add_vertex(q[v[0]])
	im.surface_end()
func _arc(i: int, k: float, e: int) -> Vector3:
	var n := _way_.size(); return (_way_[i][e] as Vector3).cubic_interpolate(_way_[i + 1][e], _way_[maxi(0, i - 1)][e], _way_[mini(n - 1, i + 2)][e], k)

## open 0: round a grip. 1: a flat hand, the fingers ahead. Each finger a little later than its neighbour
func _fingers(h: Dictionary, dt: float) -> void:
	var g: RefCounted = h.rig; g.rest(); var o: float = h.open
	for j in 4:
		var u := clampf(o + 0.05 * sin(_t * 2.1 + j * 1.4) * minf(1.0, o * 3.0) + (j - 1.5) * 0.05 * o, 0.0, 1.1); g.turn("f%da" % j, Vector3((j - 1.5) * 0.10 * u, -0.22 * u, 0)); g.turn("f%db" % j, Vector3(0, -1.12 * u, 0)); g.turn("f%dc" % j, Vector3(0, -1.0 * u, 0))
	var n: Node3D = h.n; var sh := Vector3(0.34 * h.side, -0.62, -0.02); var to := (n.transform.affine_inverse() * sh - WRIST).normalized()      # the arm goes back to its shoulder, whatever the hand does
	g.turn("fore", Basis(Quaternion(ARM, to)).get_euler())
	g.turn("ta", Vector3(0.25 * o, -0.5 * o, 0.25 * o)); g.turn("tb", Vector3(0, -0.4 * o, 0)); g.pose(dt, 0.0)
static func bump(k: float, a: float, b: float) -> float: return smoothstep(a, b, k)
