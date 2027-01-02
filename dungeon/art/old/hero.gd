extends Node3D
## A hero as the friends see him: a short skeleton with a big skull, dressed for its class, moved by 14 bones. Looks along +z, stands on its origin, the crown of the skull at 1.5 m.
##   setup(seat, cls)   arm(id) = weapon id of game/items.gd   pose(speed, side, look_up, dt) every frame   act(name) = the deeds of ARCHITECTURE.md   carry(on)
##   anchors: head, hand_r, hand_l, arm (where a friend's skull is carried)
## When it is hidden while alive (its skull takes over) the body stays behind for a moment and falls into its bones.
const Files := preload("res://core/files.gd")
const Mats := preload("res://art/mats.gd")
const Rig := preload("res://art/rig.gd")
const Arm := preload("res://art/arm.gd")
const CLASSES := ["knight", "ranger", "mage", "cleric"]
const FIRST := {"knight": "w:sword:-:0", "ranger": "w:bow:-:0", "mage": "w:wand:-:0", "cleric": "w:censer:-:0"}
const AT := {"sword": 0.13, "mace": 0.24, "spear": 0.12, "flail": 0.2, "censer": 0.16, "bell": 0.22, "candlestick": 0.13}
const LONG := {"bash": 0.36, "throw": 0.45, "leap": 0.75, "slam": 0.5, "arrow": 0.34, "pierce": 0.45, "knife": 0.24, "trap": 0.5, "volley": 0.7, "bolt": 0.28, "ring": 0.55, "fireball": 0.5, "blink": 0.3, "bead": 0.36, "circle": 0.7, "light": 0.8, "grow": 0.7, "dodge": 0.3, "bite": 0.3, "switch": 0.4, "catch": 0.25}
var mat: ShaderMaterial
var anchors := {}
var cls := "knight"
var arm_id := ""
var weapon: Node3D
var shield: Node3D
var _seat := 0
var _rig: RefCounted
var _mesh: MeshInstance3D
var _r: Node3D; var _l: Node3D                                  # the fists: grip along +y, what shoots along -z
var _shadow: MeshInstance3D
var _t := randf() * 9.0
var _walk := 0.0; var _speed := 0.0; var _hurt := 0.0; var _side := 1.0
var _acts := []                                                 # [name, seconds, length]
var _carries := false; var _up := false; var _block := 0.0; var _away := false; var _draw := 0.0; var _pulls := false; var _fresh := 0

func setup(seat: int, cls_: String) -> void:
	for c in get_children(): c.queue_free()
	_seat = seat; cls = cls_ if cls_ in CLASSES else "knight"; mat = Mats.flesh(Mats.WHO.player + seat); mat.set_shader_parameter("thin", 0.6)
	_rig = Rig.new("hero_" + cls, mat); _mesh = MeshInstance3D.new(); _mesh.mesh = _rig.mesh; _mesh.material_override = mat; _mesh.custom_aabb = AABB(Vector3(-1.2, -0.3, -1.2), Vector3(2.4, 2.9, 2.4)); add_child(_mesh)
	_r = _place("armr2", Vector3(-0.32, 0.46, 0.06)); _l = _place("arml2", Vector3(0.32, 0.46, 0.06)); anchors = {"hand_r": _r, "hand_l": _l}
	anchors.head = _place("head", Vector3(0, 1.32, 0)); anchors.arm = _place("torso", Vector3(0.34, 0.66, 0.16))
	_shadow = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.2, 1.2); q.orientation = PlaneMesh.FACE_Y; _shadow.mesh = q; _shadow.material_override = Mats.plain("blob"); _shadow.position.y = 0.02; add_child(_shadow)
	shield = null; weapon = null; _acts = []; _take(FIRST[cls])
func _place(b: String, p: Vector3) -> Node3D:
	var n := Node3D.new(); add_child(n); _rig.hang(b, n, p - _rig.joint[_rig.names[b]]); return n
func arm(id: String) -> void: if id != arm_id and id != "": _take(id)
func _take(id: String) -> void:
	arm_id = id; if weapon: weapon.queue_free()
	if shield: shield.queue_free(); shield = null
	weapon = Arm.new(); var f: String = Arm.parse(id)[0]; var left := f in ["bow", "longbow", "tome"]; (_l if left else _r).add_child(weapon); weapon.setup(id, Mats.WHO.player + _seat)
	var up := Basis(Vector3.RIGHT, PI * 0.5); weapon.basis = {"tome": up * Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.5), "skulls": Basis()}.get(f, up * Basis(Vector3.UP, PI)) * Basis.from_scale(Vector3.ONE * 1.12)      # the forearm ahead: grip up, arrows forward
	if f == "skulls": weapon.reparent(self, false); weapon.rotation.y = PI
	if f == "staff": weapon.position.z = 0.1
	if cls == "knight": shield = Arm.new(); _l.add_child(shield); shield.setup("shield:%d" % weapon.grade, Mats.WHO.player + _seat); shield.rotation = Vector3(PI * 0.5, 0, PI); shield.scale = Vector3.ONE * 1.05

func act(n: String) -> void:
	match n:
		"shieldup": _up = true
		"shielddn": _up = false
		"hurt": _hurt = 1.0; _rig.kick("torso", Vector3(-0.35, 0.2, 0)); _rig.kick("head", Vector3(-0.35, 0, 0.2))
		"draw": _pulls = true
		_:
			var l: float = AT.get(weapon.fam, 0.15) * 2.9 if n in ["swing", "swing2", "heavy", "poke", "censer"] else LONG.get(n, 0.0)
			if l <= 0.0: return
			if n in ["arrow", "pierce", "volley"]: _pulls = false
			if n == "throw": _away = true
			if n == "catch": _away = false
			if n in ["swing", "swing2"]: _side = 1.0 if n == "swing" else -1.0
			if n == "bell" or (n == "censer" and weapon.fam == "bell"): weapon.clap = 1.0
			_acts = _acts.filter(func(a): return a[0] == "dodge"); _acts.append([n, 0.0, l])
func carry(on: bool) -> void: _carries = on
static func bump(k: float, a: float, b: float) -> float: return smoothstep(a, b, k)
static func _hit(k: float, up: Vector3, end: Vector3, rest: Vector3) -> Vector3:      # back, blow (at 1/2.9 of the way), home
	if k < 0.22: return rest.lerp(up, ease(k / 0.22, 0.45))
	if k < 0.42: return up.lerp(end, ease((k - 0.22) / 0.20, 0.5))
	return end.lerp(rest, smoothstep(0.55, 1.0, k))

func pose(speed: float, side: float, look_up: float, dt: float) -> void:
	_t += dt; _fresh += 1; _since = 0.0; var r := _rig; r.rest(); _speed = lerpf(_speed, speed, minf(1.0, dt * 10.0)); _walk += dt * (2.0 + _speed * 2.1)
	var w := clampf(_speed / 5.0, 0.0, 1.0); var s := sin(_walk); var c := cos(_walk); var br := sin(_t * 1.9) * (1.0 - w); var f: String = weapon.fam; var fast := 17.0; var y := 0.0; var robe := cls in ["mage", "cleric"]
	# a waddle: the head is heavy
	y = 0.055 * w * absf(c) + 0.008 * br; r.turn("hips", Vector3(0.10 * w, 0.16 * s * w, 0.07 * s * w)); r.turn("torso", Vector3(0.08 * w + 0.02 * br, -0.28 * s * w, -side * 0.14 - 0.05 * s * w)); r.turn("head", Vector3(-look_up * 0.6 - 0.12 * w, 0.12 * s * w + 0.12 * sin(_t * 0.7) * (1.0 - w), 0.05 * sin(_t * 0.9) * (1.0 - w) + 0.09 * s * w))
	r.turn("jaw", Vector3(0.05 + 0.12 * absf(s) * w + 0.05 * maxf(0.0, sin(_t * 0.6)), 0, 0)); r.turn("top", Vector3(-0.16 * w + 0.05 * sin(_t * 1.7) - 0.12 * absf(c) * w, 0, 0.12 * sin(_walk - 0.7) * w)); r.turn("cape", Vector3(0.42 * w + 0.05 * sin(_t * 2.0) + 0.1 * absf(s) * w, 0, 0.08 * s * w))
	var stride := 0.55 if robe else 0.85
	for i in 2: var k := 1.0 if i == 0 else -1.0; var b: String = ["legr", "legl"][i]; r.turn(b + "1", Vector3(-stride * s * k * w, 0, 0)); r.turn(b + "2", Vector3((0.25 + 0.75 * maxf(0.0, -c * k)) * w * stride * 1.2, 0, 0))
	# arms at rest, by what they hold: [upper right, lower right, upper left, lower left]
	var R1 := Vector3(-0.35 + 0.35 * s * w, 0, -0.18); var R2 := Vector3(-0.95, 0.0, 0.05); var L1 := Vector3(-0.15 - 0.5 * s * w, 0, 0.18); var L2 := Vector3(-0.45 - 0.2 * w, 0, 0)
	match f:
		"spear": R1 = Vector3(-0.1 + 0.2 * s * w, 0, -0.25); R2 = Vector3(-0.6, 0, 0)
		"staff": R1 = Vector3(-0.55 + 0.25 * s * w, 0, -0.25); R2 = Vector3(-0.95, 0, 0)
		"bow", "longbow": L1 = Vector3(-0.55 - 0.2 * s * w, 0.0, 0.25); L2 = Vector3(-0.75, 0, -0.2); R1 = Vector3(-0.25 + 0.45 * s * w, 0, -0.2); R2 = Vector3(-0.7, 0, 0)
		"crossbow": R1 = Vector3(-0.35, 0.1, -0.15); R2 = Vector3(-1.05, -0.3, 0); L1 = Vector3(-0.7, -0.45, 0.0); L2 = Vector3(-0.8, -0.35, 0)
		"tome": L1 = Vector3(-0.55, -0.25, 0.1); L2 = Vector3(-1.0, -0.2, 0); r.turn("head", Vector3(0.22 * (1.0 - w), -0.0, 0))
		"skulls": R1 = Vector3(-0.5, 0, -0.55); R2 = Vector3(-0.95, 0, 0); L1 = Vector3(-0.5, 0, 0.55); L2 = Vector3(-0.95, 0, 0)
		"censer", "beads", "flail": R1 = Vector3(-0.75 + 0.2 * s * w, 0, -0.35); R2 = Vector3(-0.75, 0, 0)
	if cls == "knight": L1 = Vector3(-0.35 - 0.15 * s * w, 0.0, 0.32); L2 = Vector3(-0.95, -0.55, 0)
	var big := Vector3.ONE; var loaded := true; var goal_draw := 0.0
	for a in _acts:
		a[1] += dt; var k: float = clampf(a[1] / a[2], 0.0, 1.0); var n: String = a[0]; fast = 38.0
		match n:
			"swing", "swing2":
				var d := _side; R1 = _hit(k, Vector3(-1.45, 1.0 * d, -0.3), Vector3(-1.25, -1.15 * d, 0.1), R1); R2 = _hit(k, Vector3(-0.9, 0, 0), Vector3(-0.1, 0, 0), R2); r.turn("torso", Vector3(0.15 * bump(k, 0.2, 0.4) * (1.0 - k), _hit(k, Vector3(0, -0.7 * d, 0), Vector3(0, 0.85 * d, 0), Vector3.ZERO).y * -1.0, 0)); r.turn("hips", Vector3(0, 0.0, 0))
			"heavy": R1 = _hit(k, Vector3(-3.0, 0, 0.15), Vector3(-0.75, 0.2, 0.2), R1); R2 = _hit(k, Vector3(-0.9, 0, 0), Vector3(-0.05, 0, 0), R2); L1 = _hit(k, Vector3(-2.2, -0.3, 0), Vector3(-0.4, 0, 0.3), L1) if cls != "knight" else L1; r.turn("torso", _hit(k, Vector3(-0.4, 0, 0), Vector3(0.75, 0.15, 0), Vector3.ZERO)); y += _hit(k, Vector3(0, 0.08, 0), Vector3(0, -0.08, 0), Vector3.ZERO).y
			"poke": R1 = _hit(k, Vector3(0.7, 0, -0.35), Vector3(-1.35, 0.15, 0.1), R1); R2 = _hit(k, Vector3(-2.1, 0, 0), Vector3(-0.15, 0, 0), R2); r.turn("torso", _hit(k, Vector3(-0.1, 0.5, 0), Vector3(0.3, -0.5, 0), Vector3.ZERO))
			"censer":
				if f == "candlestick": R1 = _hit(k, Vector3(0.6, 0, -0.35), Vector3(-1.35, 0.15, 0.1), R1); R2 = _hit(k, Vector3(-2.0, 0, 0), Vector3(-0.15, 0, 0), R2)
				elif f == "bell": R1 = _hit(k, Vector3(-2.8, 0, 0.1), Vector3(-0.8, 0.2, 0.1), R1); R2 = _hit(k, Vector3(-0.8, 0, 0), Vector3(-0.1, 0, 0), R2); r.turn("torso", _hit(k, Vector3(-0.3, 0, 0), Vector3(0.5, 0, 0), Vector3.ZERO))
				else: R1 = _hit(k, Vector3(-1.5, 1.1, -0.5), Vector3(-1.5, -1.2, 0.2), R1); R2 = _hit(k, Vector3(-0.4, 0, 0), Vector3(-0.1, 0, 0), R2); r.turn("torso", Vector3(0.1, -_hit(k, Vector3(0, -0.9, 0), Vector3(0, 0.9, 0), Vector3.ZERO).y, 0))
			"bash": L1 = _hit(k, Vector3(0.2, 0.3, 0.3), Vector3(-1.45, -0.1, 0.0), L1); L2 = _hit(k, Vector3(-1.3, -0.4, 0), Vector3(-0.3, 0, 0), L2); r.turn("torso", _hit(k, Vector3(-0.1, 0.3, 0), Vector3(0.45, -0.4, 0), Vector3.ZERO))
			"throw": L1 = _hit(k, Vector3(-0.9, 1.4, 0.5), Vector3(-1.5, -0.7, 0), L1); L2 = _hit(k, Vector3(-0.8, 0, 0), Vector3(-0.1, 0, 0), L2); r.turn("torso", Vector3(0.1, _hit(k, Vector3(0, 0.9, 0), Vector3(0, -0.7, 0), Vector3.ZERO).y, 0))
			"catch": L1 = Vector3(-1.4, 0, 0.1)
			"leap": var u := sin(PI * k); y += 0.0; R1 = Vector3(-2.9, 0, 0.1); R2 = Vector3(-0.6, 0, 0); r.turn("torso", Vector3(-0.25 * u, 0, 0)); for b in ["legr", "legl"]: r.turn(b + "1", Vector3(-1.1 * u, 0, 0)); r.turn(b + "2", Vector3(1.5 * u, 0, 0))
			"slam": var u := 1.0 - bump(k, 0.35, 1.0); R1 = R1.lerp(Vector3(-0.6, 0, 0.2), u); R2 = R2.lerp(Vector3(-0.05, 0, 0), u); y -= 0.2 * u; r.turn("torso", Vector3(0.8 * u, 0, 0)); for b in ["legr", "legl"]: r.turn(b + "1", Vector3(-0.9 * u, 0, 0)); r.turn(b + "2", Vector3(1.4 * u, 0, 0))
			"arrow", "pierce": loaded = k > 0.6; if f != "crossbow": _aim_bow(r, 1.0 - bump(k, 0.6, 1.0)); L1 = _bl(L1, k); L2 = L2.lerp(Vector3(-0.05, 0, 0), 1.0 - bump(k, 0.6, 1.0)); R1 = R1.lerp(Vector3(-1.2, 1.2, -0.7), 1.0 - bump(k, 0.3, 0.9)); R2 = R2.lerp(Vector3(-1.5, 0, 0), 1.0 - bump(k, 0.3, 0.9))
			"volley": loaded = k < 0.3; goal_draw = 1.0 if k < 0.3 else 0.0; var u := sin(PI * minf(1.0, k * 1.25)); L1 = L1.lerp(Vector3(-2.6, 0, 0.1), u); L2 = L2.lerp(Vector3(-0.05, 0, 0), u); R1 = R1.lerp(Vector3(-2.2, 0.6, -0.5), u); R2 = R2.lerp(Vector3(-1.3, 0, 0), u); r.turn("torso", Vector3(-0.35 * u, 0, 0)); r.turn("head", Vector3(-0.4 * u, 0, 0))
			"knife", "bead", "trap": R1 = _hit(k, Vector3(-2.7, 0.3, -0.3), Vector3(-1.1, -0.2, 0.1), R1); R2 = _hit(k, Vector3(-1.4, 0, 0), Vector3(-0.1, 0, 0), R2); r.turn("torso", _hit(k, Vector3(-0.1, 0.45, 0), Vector3(0.25, -0.35, 0), Vector3.ZERO)); loaded = k > 0.7 or k < 0.3
			"bolt": R1 = _hit(k, Vector3(-1.7, 0, -0.1), Vector3(-1.45, 0, 0.05), R1); R2 = _hit(k, Vector3(-1.1, 0, 0), Vector3(-0.1, 0, 0), R2); r.turn("torso", Vector3(0, -0.25 * sin(PI * k), 0))
			"ring", "circle": var up := Vector3(-2.7, 0, 0); var dn := Vector3(-0.3, 0, 0); R1 = _hit(k, up + Vector3(0, 0, -0.4), dn + Vector3(0, 0, -0.9), R1); L1 = _hit(k, up + Vector3(0, 0, 0.4), dn + Vector3(0, 0, 0.9), L1); R2 = _hit(k, Vector3(-0.3, 0, 0), Vector3(-0.1, 0, 0), R2); L2 = _hit(k, Vector3(-0.3, 0, 0), Vector3(-0.1, 0, 0), L2); r.turn("torso", _hit(k, Vector3(-0.3, 0, 0), Vector3(0.5, 0, 0), Vector3.ZERO)); y += _hit(k, Vector3(0, 0.06, 0), Vector3(0, -0.1, 0), Vector3.ZERO).y
			"fireball": L1 = _hit(k, Vector3(-3.0, 0, 0.2), Vector3(-1.4, -0.2, 0), L1); L2 = _hit(k, Vector3(-0.9, 0, 0), Vector3(-0.05, 0, 0), L2); r.turn("torso", _hit(k, Vector3(-0.35, -0.3, 0), Vector3(0.4, 0.4, 0), Vector3.ZERO))
			"light": var u := bump(k, 0.0, 0.2) * (1.0 - bump(k, 0.7, 1.0)); L1 = L1.lerp(Vector3(-3.0, 0, 0.15), u); L2 = L2.lerp(Vector3(-0.1, 0, 0), u); r.turn("torso", Vector3(-0.2 * u, 0, 0)); r.turn("head", Vector3(-0.35 * u, 0, 0)); r.turn("jaw", Vector3(0.5 * u, 0, 0)); y += 0.05 * u
			"dodge": var u := sin(PI * k); y -= 0.16 * u; r.turn("hips", Vector3(0.55 * u, 0, -0.4 * side * u)); r.turn("legr1", Vector3(-0.9 * u, 0, 0)); r.turn("legl1", Vector3(0.7 * u, 0, 0)); r.turn("legl2", Vector3(0.9 * u, 0, 0)); r.turn("cape", Vector3(0.7 * u, 0, 0)); R1 += Vector3(0.8 * u, 0, 0); L1 += Vector3(0.8 * u, 0, 0)
			"blink": big = Vector3(1.0 - 0.6 * sin(PI * k), 1.0 + 0.4 * sin(PI * k), 1.0 - 0.6 * sin(PI * k))
			"bite": r.turn("jaw", Vector3(0.7 * sin(PI * k), 0, 0))
			"switch": var u := sin(PI * k); R1 = R1.lerp(Vector3(0.7, 0, -0.3), u); R2 = R2.lerp(Vector3(-1.6, 0, 0), u)
			"grow":                                                       # the bones find each other from below
				fast = 60.0; for p in [["legr1", 0.0], ["legl1", 0.08], ["torso", 0.2], ["cape", 0.35], ["armr1", 0.45], ["arml1", 0.52]]: var u := bump(k, p[1], p[1] + 0.35); r.size(p[0], Vector3.ONE * maxf(0.02, u * (1.0 + 0.3 * sin(PI * u))))
				var h := bump(k, 0.0, 0.7); y -= 0.42 * (1.0 - h); r.size("head", Vector3.ONE / maxf(0.02, bump(k, 0.2, 0.55) * (1.0 + 0.3 * sin(PI * bump(k, 0.2, 0.55))))); r.shift("head", Vector3(0, 0.3 * sin(PI * h), 0)); r.turn("head", Vector3(0, TAU * h, 0)); r.settle("head")
	_acts = _acts.filter(func(a): return a[1] < a[2])
	_block = move_toward(_block, 1.0 if _up else 0.0, dt * 9.0)
	if _block > 0.0: L1 = L1.lerp(Vector3(-1.15, -0.55, 0.1), _block); L2 = L2.lerp(Vector3(-0.75, -0.75, 0), _block); r.turn("torso", Vector3(0.15 * _block, 0, 0)); y -= 0.06 * _block
	if _pulls: goal_draw = 1.0
	_draw = move_toward(_draw, goal_draw, dt * (1.9 if goal_draw > 0.5 else 30.0))
	if _draw > 0.0 and f in ["bow", "longbow"] and _pulls: var u := bump(_draw, 0.0, 0.2); _aim_bow(r, u); L1 = L1.lerp(Vector3(-1.5, -0.95, 0.1), u); L2 = L2.lerp(Vector3(-0.05, 0, 0), u); R1 = R1.lerp(Vector3(-1.3, 0.75 + 0.45 * _draw, -0.3), u); R2 = R2.lerp(Vector3(-1.3 - 0.5 * _draw, 0, 0), u)
	if _carries: L1 = Vector3(-0.35, 0.15, 0.55); L2 = Vector3(-1.25, -0.6, 0); if shield: shield.visible = false
	elif shield: shield.visible = not _away
	r.turn("armr1", R1); r.turn("armr2", R2); r.turn("arml1", L1); r.turn("arml2", L2); r.size("hips", big); r.shift("hips", Vector3(0, y, 0)); r.pose(dt, fast)
	if f == "crossbow" or (f in ["bow", "longbow"] and (_draw > 0.0 or _acts.any(func(a): return a[0] in ["arrow", "pierce", "volley"]))):       # it points where he looks, not where the arm happens to
		var hand := _l if f != "crossbow" else _r; weapon.basis = hand.basis.orthonormalized().inverse() * Basis.from_euler(Vector3(look_up + (1.0 * sin(PI * minf(1.0, _acts[-1][1] / _acts[-1][2])) if not _acts.is_empty() and _acts[-1][0] == "volley" else 0.0), PI, 0.0)) * Basis.from_scale(Vector3.ONE * 1.12)
	weapon.draw = _draw; weapon.loaded = loaded; if f == "skulls": weapon.position = Vector3(0.0, 1.25 + 0.04 * sin(_t * 2.0), 0.42); weapon.scale = Vector3.ONE * 1.5
	weapon.pose(dt); if shield: shield.pose(dt)
	if _hurt > 0.0: _hurt = maxf(0.0, _hurt - dt * 4.0); mat.set_shader_parameter("hurt", _hurt)
func _bl(l: Vector3, k: float) -> Vector3: return l.lerp(Vector3(-1.5, -0.95, 0.1), 1.0 - bump(k, 0.6, 1.0))
func _aim_bow(r: RefCounted, u: float) -> void: r.turn("torso", Vector3(0, -0.95 * u, 0)); r.turn("head", Vector3(0, 0.95 * u, 0))      # side on, looking over the shoulder

var _since := 0.0                                               # nobody moves it: then it stands there by itself (the four one can choose from)
func _process(dt: float) -> void:
	_since += dt
	if _since > 0.25 and is_visible_in_tree(): pose(0.0, 0.0, 0.0, dt); _since = 0.3; _fresh = 0

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and _rig and is_inside_tree():
		if is_visible_in_tree(): _fresh = 0
		elif not visible and _fresh > 20 and get_parent().is_visible_in_tree(): _fresh = 0; _leave()
func _leave() -> void:                                            # what was worn falls where he stood; the skull goes its own way
	var f := preload("res://art/remains.gd").new(); var home := get_tree().get_first_node_in_group("world"); (home if home else get_parent().get_parent()).add_child(f); f.global_transform = global_transform; f.take(self, cls, _seat)
