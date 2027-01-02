extends Node3D
## One's own two hands in the dark look, a child of the camera (looks along -z), with whatever weapon they carry. Same calls as art/hands.gd:
##   setup(cls)   arm(id)   move(speed, bob_phase, turn, fall, dt) every frame   act(name)   show_hands(on)   tip() where the magic leaves   settle() at once where they belong   gauge(k) 0..1 what the class has gathered: the knight's notches   wear({hands: armour id ..}, now) the gloves one wears (dark/hands/gloves.gd)
##   act: swing swing2 heavy poke shieldup shielddn block bash throw catch leap slam | arrow pierce knife trap volley (bow and longbow: the string goes with me.arts.drawn; "arrow" and "pierce" are the moment it is let go) | bolt ring fireball blink | censer bead circle light parry aside bash0..bash5 (how hard) | dodge land hurt grow bite switch
## A blow lands Arm-family AT seconds after its act. Everything that is shot leaves at once.
## The Knight's gauntlets are the model of dark/arms (his shield and sword are in dark/hands/arm.gd with the others); the other three have their own hands here, with every finger bone, so that they can open.
const Look := preload("res://dark/heroes/looks.gd")
const Arm := preload("res://dark/hands/arm.gd")
const Rig := preload("res://dark/hands/rig.gd")
const RigK := preload("res://dark/arms/rig.gd")
const Core := preload("res://core/look.gd")
const Frame := preload("res://dark/look.gd")
const HandMesh := preload("res://dark/hands/mesh.gd")
const ArmMesh := preload("res://dark/arms/mesh.gd")
const Gloves := preload("res://dark/hands/gloves.gd")
const Living := preload("res://dark/hands/living.gd")
const FIRST := {"knight": "w:sword:-:0", "ranger": "w:bow:-:0", "mage": "w:wand:-:0", "cleric": "w:censer:-:0"}
const AT := {"sword": 0.13, "mace": 0.22, "spear": 0.12, "flail": 0.13, "censer": 0.13, "bell": 0.22, "candlestick": 0.13, "axe": 0.13, "greatsword": 0.22, "mace2": 0.22}
const LEN := {"swing": 0.50, "swing2": 0.50, "heavy": 0.78, "slam": 0.55, "poke": 0.46, "whirl": 0.66, "censer": 0.56, "toll": 0.74, "bash": 0.46, "parry": 0.46, "aside": 2.00, "throw": 0.45, "leap": 0.75, "grow": 0.7, "block": 0.36, "switch": 0.5,
	"arrow": 0.24, "pierce": 0.30, "reload": 0.46, "knife": 0.30, "trap": 0.40, "volley": 0.44, "bolt": 0.34, "ring": 0.62, "fireball": 0.62, "blink": 0.42, "bead": 0.38, "circle": 0.90, "light": 0.95, "bite": 0.4,
	"shot": 0.20, "fling": 0.68, "send": 0.62, "sweep": 1.20}      # a bolt of the repeater, the chakram thrown and caught, an orb sent off, the great sweep of the greatsword
const WRIST := Vector3(0.052, -0.03, 0.086)
const ARM := Vector3(0.080, -0.225, 0.382)                     # the way the forearm was made
const DOWN := 0.62                                              # how far they sink when they go
## A pose is [place of the grip, way of the weapon's upright (the thumb), way it points (the knuckles)]. For the left hand x counts outwards.
const R := {
	"sword": [Vector3(0.420, -0.225, -0.60), Vector3(0.05, 0.93, -0.36), Vector3(-0.30, -0.20, -0.95)],
	"mace": [Vector3(0.430, -0.265, -0.60), Vector3(0.02, 0.90, -0.42), Vector3(-0.45, -0.36, -0.82)],
	"spear": [Vector3(0.440, -0.235, -0.58), Vector3(0.10, 0.76, -0.64), Vector3(-0.40, -0.40, -0.82)],
	"flail": [Vector3(0.430, -0.175, -0.60), Vector3(0.10, 0.74, -0.66), Vector3(-0.35, -0.62, -0.70)],
	"bow": [Vector3(0.480, -0.330, -0.56), Vector3(-0.55, 0.62, -0.55), Vector3(-0.60, 0.10, -0.80)],
	"crossbow": [Vector3(0.450, -0.275, -0.42), Vector3(0.24, 0.96, 0.10), Vector3(-0.10, 0.10, -0.99)],
	"knives": [Vector3(0.440, -0.275, -0.58), Vector3(-0.20, 0.90, -0.36), Vector3(-0.72, -0.35, -0.60)],
	"wand": [Vector3(0.385, -0.165, -0.60), Vector3(-0.16, 0.90, -0.40), Vector3(-0.50, -0.38, -0.78)],
	"staff": [Vector3(0.440, -0.290, -0.62), Vector3(0.03, 0.97, -0.24), Vector3(-0.40, -0.22, -0.89)],
	"tome": [Vector3(0.500, -0.320, -0.56), Vector3(-0.20, 0.72, -0.66), Vector3(-0.72, -0.55, -0.42)],
	"skulls": [Vector3(0.450, -0.325, -0.60), Vector3(0.95, 0.10, 0.10), Vector3(-0.25, 0.20, -0.95)],
	"censer": [Vector3(0.420, -0.050, -0.66), Vector3(-0.05, 0.86, -0.50), Vector3(-0.45, -0.46, -0.77)],
	"bell": [Vector3(0.430, -0.285, -0.60), Vector3(0.02, 0.92, -0.38), Vector3(-0.42, -0.36, -0.83)],
	"candlestick": [Vector3(0.440, -0.330, -0.62), Vector3(0.02, 0.96, -0.28), Vector3(-0.42, -0.26, -0.87)],
	"beads": [Vector3(0.420, -0.030, -0.62), Vector3(-0.10, 0.86, -0.50), Vector3(-0.55, -0.45, -0.70)],
	"axe": [Vector3(0.430, -0.285, -0.60), Vector3(0.03, 0.92, -0.38), Vector3(-0.62, -0.26, -0.74)],
	"greatsword": [Vector3(0.285, -0.170, -0.60), Vector3(-0.14, 0.84, -0.52), Vector3(-0.46, -0.50, -0.73)],
	"mace2": [Vector3(0.430, -0.275, -0.60), Vector3(0.02, 0.92, -0.38), Vector3(-0.42, -0.34, -0.84)],
	"repeater": [Vector3(0.300, -0.265, -0.44), Vector3(0.20, 0.97, 0.12), Vector3(-0.16, 0.12, -0.98)],
	"chakram": [Vector3(0.410, -0.215, -0.56), Vector3(-0.10, 0.95, -0.28), Vector3(-0.62, -0.28, -0.73)],
	"orb": [Vector3(0.420, -0.345, -0.60), Vector3(0.95, 0.10, 0.10), Vector3(-0.25, 0.20, -0.95)],
	"lantern": [Vector3(0.420, -0.110, -0.60), Vector3(-0.03, 0.93, -0.36), Vector3(-0.50, -0.34, -0.80)],
	"icon": [Vector3(0.400, -0.290, -0.60), Vector3(0.02, 0.96, -0.26), Vector3(-0.42, -0.24, -0.88)]}
## what is held up for as long as it works
const HOLD := {"lantern": [Vector3(0.270, -0.030, -0.70), Vector3(-0.16, 0.95, -0.24), Vector3(-0.90, -0.10, -0.42)], "icon": [Vector3(0.330, -0.205, -0.72), Vector3(0.01, 0.99, -0.08), Vector3(-0.22, -0.08, -0.97)]}
const L := {"knight": [Vector3(0.590, -0.475, -0.60), Vector3(0.30, 0.93, -0.20), Vector3(0.80, 0.0, -0.60)], "ranger": [Vector3(0.500, -0.400, -0.58), Vector3(-0.45, 0.70, -0.55), Vector3(-0.60, 0.05, -0.80)],
	"mage": [Vector3(0.405, -0.205, -0.62), Vector3(0.88, 0.40, 0.10), Vector3(-0.30, 0.52, -0.80)], "cleric": [Vector3(0.430, -0.235, -0.62), Vector3(0.10, 0.62, -0.78), Vector3(-0.42, 0.76, 0.50)]}
const LO := {"knight": 0.0, "ranger": 0.30, "mage": 0.62, "cleric": 0.55}             # how open the free left hand is
## THE BOW (and longbow). arts.drawn 0..1 is the one truth of the pull; without it what gauge() was told.  rest: low, lying across, the arrow on the string and the hand at it.  aim: a hand's breadth up and more upright, right of what one looks at, never across it
const BOW := {"bow": [[Vector3(0.135, -0.335, -0.72), Vector3(-0.82, 0.52, -0.10), Vector3(0.25, 0.02, -1.0)], [Vector3(-0.090, -0.200, -0.90), Vector3(-0.38, 0.92, 0.0), Vector3(0.010, 0.035, -1.0)]],
	"longbow": [[Vector3(0.135, -0.345, -0.74), Vector3(-0.84, 0.50, -0.14), Vector3(0.25, 0.02, -1.0)], [Vector3(-0.090, -0.205, -0.94), Vector3(-0.38, 0.92, 0.0), Vector3(0.010, 0.035, -1.0)]]}
const PULL := [0.05, 0.82]                                     # how far the string is held back: at rest, at the cheek
const NOCK := {"bow": 0.137, "longbow": 0.147}                 # how far behind the grip the arrow sits on the resting string
const BOOK := [Vector3(0.545, -0.300, -0.60), Vector3(0.95, 0.12, 0.10), Vector3(-0.20, 0.32, -0.92)]
const PALM_L := [Vector3(0.450, -0.325, -0.60), Vector3(0.95, 0.10, 0.10), Vector3(-0.25, 0.20, -0.95)]
const UP_L := [Vector3(0.235, -0.300, -0.58), Vector3(0.04, 0.99, 0.06), Vector3(0.10, 0.05, -1.0)]
const REST_OF := {"longbow": "bow"}
## A cut: [share of the whole, how it gets there (<1 fast first, >1 fast last), pose]. The second key is the blow: it falls AT[family] after the act.
const CUTS := {
	"sweep": [[0.20, 0.6, [Vector3(0.52, -0.10, -0.40), Vector3(0.92, 0.26, 0.30), Vector3(-0.30, -0.25, -0.92)]],      # all the way round, level
		[0.30, 1.4, [Vector3(0.20, -0.215, -0.62), Vector3(0.16, 0.20, -0.97), Vector3(-0.97, -0.16, -0.19)]],
		[0.40, 0.8, [Vector3(-0.16, -0.225, -0.58), Vector3(-0.96, 0.10, -0.24), Vector3(-0.26, -0.20, 0.94)]],
		[0.62, 0.7, [Vector3(-0.24, -0.235, -0.48), Vector3(-0.88, 0.10, 0.46), Vector3(0.42, -0.25, 0.87)]]],
	"swing": [[0.14, 0.6, [Vector3(0.50, 0.02, -0.44), Vector3(0.74, 0.60, 0.30), Vector3(-0.35, 0.10, -0.93)]],
		[0.25, 1.35, [Vector3(0.18, -0.205, -0.62), Vector3(0.30, 0.44, -0.85), Vector3(-0.88, -0.42, -0.25)]],
		[0.33, 0.8, [Vector3(-0.13, -0.255, -0.62), Vector3(-0.82, 0.02, -0.57), Vector3(-0.50, -0.45, 0.74)]],
		[0.52, 0.6, [Vector3(-0.21, -0.285, -0.56), Vector3(-0.93, -0.10, -0.34), Vector3(-0.20, -0.45, 0.87)]]],
	"swing2": [[0.15, 0.6, [Vector3(-0.20, -0.265, -0.52), Vector3(-0.93, 0.06, 0.10), Vector3(-0.20, -0.45, 0.87)]],
		[0.26, 1.35, [Vector3(0.10, -0.225, -0.63), Vector3(-0.26, 0.42, -0.87), Vector3(-0.90, -0.36, 0.05)]],
		[0.35, 0.8, [Vector3(0.40, -0.10, -0.58), Vector3(0.72, 0.56, -0.40), Vector3(-0.55, 0.05, -0.83)]],
		[0.50, 0.6, [Vector3(0.49, -0.07, -0.52), Vector3(0.80, 0.58, -0.06), Vector3(-0.35, 0.10, -0.93)]]],
	"heavy": [[0.18, 0.5, [Vector3(0.30, 0.13, -0.42), Vector3(0.24, 0.66, 0.70), Vector3(0.0, 0.70, -0.70)]],
		[0.27, 1.5, [Vector3(0.24, -0.03, -0.62), Vector3(0.10, 0.56, -0.82), Vector3(-0.20, -0.86, -0.46)]],
		[0.33, 0.7, [Vector3(0.11, -0.29, -0.62), Vector3(-0.14, 0.02, -0.99), Vector3(-0.22, -0.92, 0.10)]],
		[0.56, 0.4, [Vector3(0.10, -0.31, -0.60), Vector3(-0.16, -0.05, -0.98), Vector3(-0.20, -0.95, 0.10)]]],
	"poke": [[0.13, 0.6, [Vector3(0.36, -0.19, -0.26), Vector3(-0.10, 0.16, -0.98), Vector3(-0.35, -0.92, -0.12)]],
		[0.26, 1.4, [Vector3(0.17, -0.175, -0.96), Vector3(-0.07, 0.10, -0.99), Vector3(-0.35, -0.93, -0.07)]],
		[0.36, 0.7, [Vector3(0.18, -0.185, -0.92), Vector3(-0.07, 0.09, -0.99), Vector3(-0.35, -0.93, -0.07)]],
		[0.62, 1.0, [Vector3(0.34, -0.23, -0.44), Vector3(-0.08, 0.34, -0.94), Vector3(-0.35, -0.88, -0.30)]]],
	"whirl": [[0.13, 0.6, [Vector3(0.40, 0.01, -0.50), Vector3(0.40, 0.90, 0.20), Vector3(-0.35, 0.10, -0.93)]],
		[0.25, 1.3, [Vector3(0.12, -0.05, -0.66), Vector3(-0.10, 0.62, -0.78), Vector3(-0.90, -0.30, -0.20)]],
		[0.40, 0.8, [Vector3(-0.16, -0.08, -0.60), Vector3(-0.70, 0.66, -0.10), Vector3(-0.50, -0.45, 0.74)]],
		[0.66, 0.9, [Vector3(0.28, 0.00, -0.50), Vector3(0.40, 0.88, 0.28), Vector3(-0.30, 0.20, -0.93)]]],
	"censer": [[0.14, 0.6, [Vector3(0.54, 0.10, -0.50), Vector3(0.50, 0.80, 0.10), Vector3(-0.45, 0.0, -0.89)]],
		[0.27, 1.3, [Vector3(0.14, 0.03, -0.72), Vector3(-0.16, 0.62, -0.76), Vector3(-0.72, -0.50, -0.45)]],
		[0.42, 0.7, [Vector3(-0.17, 0.02, -0.64), Vector3(-0.62, 0.74, -0.26), Vector3(-0.72, -0.50, 0.40)]],
		[0.62, 0.8, [Vector3(-0.06, 0.02, -0.62), Vector3(-0.35, 0.86, -0.36), Vector3(-0.70, -0.40, -0.40)]]],
	"toll": [[0.16, 0.5, [Vector3(0.36, 0.10, -0.46), Vector3(0.30, 0.86, 0.40), Vector3(-0.20, 0.40, -0.89)]],
		[0.28, 1.4, [Vector3(0.16, -0.14, -0.70), Vector3(-0.08, 0.36, -0.93), Vector3(-0.40, -0.86, -0.32)]],
		[0.40, 0.7, [Vector3(0.14, -0.19, -0.68), Vector3(-0.10, 0.22, -0.97), Vector3(-0.40, -0.90, -0.20)]],
		[0.62, 0.8, [Vector3(0.20, -0.15, -0.62), Vector3(-0.05, 0.62, -0.78), Vector3(-0.42, -0.60, -0.66)]]]}
const HOLD_S := Transform3D()
var cls := "knight"
var arm_id := ""
var weapon: Node3D
var shield: Node3D
var off: Node3D                                                 # the second handful of knives
var glow := 0.0                                                 # 0..1 light gathers in the left palm
var _hands: Array[Dictionary] = []                              # right, left: {n, rig, mat, p, q, open, grip, side, lag}
var worn := {}; var _dress := false; var _low := false
var _acts := []                                                 # [name, seconds, length]
var _sway := Vector2.ZERO; var _swv := Vector2.ZERO
var _kick := 0.0; var _tilt := 0.0; var _down := 0.0; var _gone := 1.0; var _jolt := 0.0
var _force := 0.0; var _gauge := 0.0
var _block := 0.0; var _up := false; var _away := false
var _draw := 0.0; var _hum := 0.0                              # the string: how far, trembling after a shot
var _lift := 0.0; var _liftv := 0.0; var _since := 9.0          # the bow: 0 at rest 1 before the eye, on a spring; s since the last arrow
var _fetch := 1.0; var _from := [Vector3.ZERO, Quaternion.IDENTITY]; var _power := 0.0; var _reach := 0.2; var _aloft := 0.0      # the right hand: 0 the string has just left it .. 1 the next arrow lies on the string; from where; how far it was pulled; s until the next arrow lies there; how far its elbow is up
var narrow := 0.0                                               # degrees the view is narrower while the bow is drawn (game/player.gd)
var feed := -1.0                                                # a tool says how far the string is pulled
var _t := 0.0; var _side := 1.0; var _next := ""
var _trail: MeshInstance3D; var _way := []
var _fire: MeshInstance3D; var _fmat: ShaderMaterial

func setup(cls_: String) -> void:
	cls = cls_ if FIRST.has(cls_) else "knight"
	for c in get_children(): c.queue_free()
	_hands.clear(); _acts.clear(); weapon = null; off = null; shield = null
	for i in 2:
		var n := Node3D.new(); add_child(n); var mat: ShaderMaterial; var r: RefCounted
		if cls == "knight": mat = ShaderMaterial.new(); mat.shader = load("res://dark/look.gd").reads("arms/body"); mat.set_shader_parameter("near", 1.0); mat.set_shader_parameter("dark_density", 288.0); r = RigK.new("arms/hand", mat)
		else: mat = Look.material(cls, true); mat.set_shader_parameter("grade", 2); if cls == "ranger": mat.set_shader_parameter("dye", [Vector3(0.040, 0.080, 0.016), Vector3(0.026, 0.040, 0.014), Vector3(0.17, 0.17, 0.115), Vector3(0.036, 0.050, 0.018)])
		if cls != "knight": r = Rig.new("hands/%s_hand" % cls, mat)
		var m := MeshInstance3D.new(); m.mesh = r.mesh; m.material_override = mat; m.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)); n.add_child(m)
		_hands.append({"n": n, "rig": r, "mat": mat, "p": Vector3(0.45, -1.0, -0.55), "q": Quaternion.IDENTITY, "side": 1.0 if i == 0 else -1.0, "grip": 0.0, "open": 0.0, "lag": Vector3.ZERO, "was": Vector3.ZERO})
	if cls == "knight": shield = Arm.new(); _hands[1].n.add_child(shield); shield.setup("shield:0", 1, true)
	_trail = MeshInstance3D.new(); _trail.mesh = ImmediateMesh.new(); var tm := ShaderMaterial.new(); tm.shader = load("res://dark/look.gd").reads("arms/arc"); _trail.material_override = tm; _trail.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)); add_child(_trail)
	_fire = MeshInstance3D.new(); _fire.mesh = ImmediateMesh.new(); _fmat = ShaderMaterial.new(); _fmat.shader = load("res://dark/look.gd").reads("hands/glow"); _fmat.set_shader_parameter("near", 1.0); _fire.material_override = _fmat; _fire.custom_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6)); add_child(_fire); _fire.visible = false
	_dress = str(worn.get("hands", "")) != ""; _take(FIRST[cls]); if Frame.now and not Frame.now.tiered.is_connected(_tier): Frame.now.tiered.connect(_tier)
func wear(w: Dictionary, now := false) -> void:
	worn = w.duplicate(); _dress = true; if now: while _dress: _dress = not Gloves.put(self, worn)
func _tier(t: int) -> void:                                    # low tier: what one holds is coarse as well, it would be a third of the picture
	if _low != (t == 2): _low = t == 2; _dress = true                # the gloves
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if not m.mesh is ArrayMesh or _hands.any(func(h: Dictionary) -> bool: return h.get("skin") == m) or shield and shield.is_ancestor_of(m): continue                # the shield stays as it is: it is what the knight looks at
		for lib: GDScript in [HandMesh, ArmMesh]:
			var k: Variant = lib._mesh.find_key(m.mesh)
			if k == null: continue
			var path := str(k).get_slice("#", 0); m.mesh = lib.mesh(path, 1 if t == 2 else 0) if lib == HandMesh else lib.coarse(path) if t == 2 else lib.mesh(path); break
func arm(id: String) -> void:
	if id == "" or id == arm_id and _next == "": return
	if id.begins_with("shield"):
		if shield: var old := shield; shield = Arm.new(); _hands[1].n.add_child(shield); shield.setup(id, 1, true); old.queue_free(); _tier(Frame.now.tier if Frame.now else 0)
		return
	_next = id if id != arm_id else ""
	if not busy("switch"): _acts.append(["switch", 0.0, LEN.switch])
func _take(id: String) -> void:
	arm_id = id; _next = ""
	for o in [weapon, off]: if is_instance_valid(o): o.queue_free()
	off = null; var f: String = Arm.parse(id)[0]; weapon = Arm.new()
	if f in ["tome", "skulls", "orb"]: add_child(weapon)
	else: _hands[1 if f in Arm.LEFT else 0].n.add_child(weapon)
	weapon.setup(id, 0, true); weapon.frame = get_parent() as Node3D
	if f in ["bow", "longbow"]: weapon.scale.x = -1.0
	weapon.position.y = {"staff": -0.30, "candlestick": -0.32, "spear": -0.36, "icon": -0.135, "axe": -0.05, "mace2": -0.05}.get(f, 0.0)      # where it is held
	if f == "skulls": weapon.position = Vector3(0, -0.185, -0.66); weapon.wide = 0.16; weapon.scale = Vector3.ONE * 0.92
	if f == "orb": weapon.scale = Vector3.ONE * 0.80
	if f == "repeater": weapon.cock = 1.0
	if shield: shield.scale = Vector3.ONE
	if f == "knives": off = Arm.new(); _hands[1].n.add_child(off); off.setup(id, 0, true)
	_draw = PULL[0]; _fetch = 1.0; _lift = 0.0; _liftv = 0.0; _fmat.set_shader_parameter("tone", weapon.colour()); _fmat.set_shader_parameter("elem", 0)
	if cls == "knight" and shield: shield.mat.set_shader_parameter("spell", weapon.colour())
	if Frame.now: _tier(Frame.now.tier)
func _swap() -> void:                                          # out of sight one goes and the other comes
	_take(_next)
	for h in _hands: h.p = Vector3(h.p.x, -0.9, h.p.z)
func tip() -> Vector3: return weapon.tip() if weapon else global_position
func show_hands(on: bool) -> void: _down = 0.0 if on else 1.0
func busy(n: String) -> bool: return _acts.any(func(a): return a[0] == n)
func settle() -> void:
	_acts.clear(); if _next != "": _take(_next)
	_gone = _down; for i in 40: move(0.0, 0.0, Vector2.ZERO, 0.0, 0.033)
func _me() -> Node: var p: Variant = Core.play if "play" in Core else null; return p.me if is_instance_valid(p) and "me" in p and is_instance_valid(p.me) else null

func gauge(k: float) -> void: _gauge = k
## The eight that came later: what a deed is called when it is done with one of them
const NEW := ["axe", "greatsword", "mace2", "repeater", "chakram", "orb", "lantern", "icon"]
const SLOW := {"axe": 0.60, "greatsword": 0.95, "mace2": 0.80}
var _held := 0.0; var _raise := 0.0; var _pump := 0.0; var _two := 0.0; var _spin := 0.0
func _new(n: String, f: String) -> String:
	match f:
		"greatsword": return "sweep" if n == "heavy" else n
		"mace2": if n == "censer": _side = -_side; return "heavy" if _side > 0.0 else "swing2"
		"repeater": if n in ["arrow", "pierce"]: _pump = 1.0; weapon.cock = 0.0; weapon.loaded = false; _acts = _acts.filter(func(a): return a[0] != "shot"); return "shot"
		"chakram": if n in ["knife", "arrow", "pierce"]: _acts = _acts.filter(func(a): return a[0] != "fling"); return "fling"
		"orb": if n == "bolt": _acts = _acts.filter(func(a): return a[0] != "send"); return "send"
		"lantern": if n == "bolt": _held = 0.55; return ""
		"icon": if n in ["bead", "censer"]: _held = 0.60; return ""
	return n
## Their own way of being held, every frame, after everything else
func _keep(f: String, r: Dictionary, l: Dictionary, dt: float) -> Array:      # [how open right, left; both fast]
	var ro := 0.0; var lo := -1.0; var fast := false; _held = maxf(0.0, _held - dt)
	match f:
		"greatsword":                                                  # both fists on the grip; the shield is there when it is needed
			var need := _up or _block > 0.02 or _away or busy("bash") or busy("parry") or busy("aside") or busy("block") or busy("throw") or busy("catch"); _two = move_toward(_two, 0.0 if need else 1.0, dt * (12.0 if need else 4.0))
			var q: Quaternion = r.q; var p: Vector3 = (r.p as Vector3) + q * Vector3(0, -0.205, 0.004); var u := smoothstep(0.0, 1.0, _two); l.p = (l.p as Vector3).lerp(Vector3(-p.x, p.y, p.z), u); l.q = (l.q as Quaternion).slerp(Quaternion(q.x, -q.y, -q.z, q.w), u); fast = _two > 0.5
			if shield: shield.scale = Vector3.ONE * maxf(0.001, 1.0 - smoothstep(0.1, 0.7, _two)); shield.gauge = _gauge
			weapon.flare = maxf(weapon.flare, _gauge * 0.8)
		"lantern", "icon":
			if f == "icon": var me := _me(); if me and "arts" in me and me.arts and "_raised" in me.arts and "_clock" in me.arts and me.arts._clock > 0.6 and me.arts._clock - me.arts._raised < 0.35: _held = maxf(_held, 0.1)
			_raise = move_toward(_raise, 1.0 if _held > 0.0 else 0.0, dt * (6.5 if _held > 0.0 else 3.0)); var u := 1.0 - pow(1.0 - _raise, 2.0); _to(r, HOLD[f], u); r.p += Vector3(0.003 * sin(_t * 23.0), 0.003 * sin(_t * 31.0), 0.0) * _raise; weapon.flare = maxf(weapon.flare, _raise * (0.8 + 0.2 * sin(_t * 17.0))); weapon.open = u
		"repeater":                                                    # the left hand bears it from below; the lever goes to and fro, bolt after bolt
			_pump = maxf(0.0, _pump - dt / 0.17); var u := sin(PI * _pump); weapon.pump = move_toward(weapon.pump, u, dt * 30.0); weapon.cock = 1.0 - smoothstep(0.35, 1.0, _pump); weapon.loaded = _pump < 0.3
			var kick := _pump * _pump; r.p += Vector3(0.0, 0.010, 0.045) * kick; r.q = Quaternion(Vector3.RIGHT, 0.07 * kick) * (r.q as Quaternion); var x := Transform3D(Basis(r.q as Quaternion), r.p) * weapon.transform; var h: Vector3 = x * Vector3(0.012, -0.004, -0.235); h.x = -h.x
			if not (busy("trap") or busy("volley")): l.p = h; l.q = face(Vector3(-0.35, 0.10, 0.93), Vector3(-0.42, 0.88, -0.22)); lo = 0.18; fast = true
		"orb": ro = 0.55
	return [ro, lo, fast]
func act(n: String) -> void:
	if n.begins_with("bash"): _force = n.substr(4).to_int() / 5.0; n = "bash"
	var f: String = weapon.fam if weapon else "sword"
	if n in ["throw", "bash", "swing", "swing2", "heavy", "leap"]: _up = false      # nobody says "shielddn": the shield is down again as soon as something else is done
	match n:
		"dodge": _kick = 1.0; _tilt = randf_range(0.6, 1.0) * (1.0 if randf() > 0.5 else -1.0) * (0.3 if f in ["bow", "longbow", "crossbow"] else 1.0); if f in ["bow", "longbow", "crossbow"]: _kick = 0.5
		"land": _kick = 0.8
		"hurt": _kick = 0.7; _tilt = randf_range(-0.6, 0.6)
		"shieldup": _up = true
		"shielddn": _up = false
		"catch": _away = false; _jolt = 0.8
		_:
			if f in NEW: n = _new(n, f)
			if n == "": return
			if n in ["censer", "swing", "heavy", "swing2"] and f in ["bell"]: n = "toll"
			elif n in ["censer", "swing", "heavy", "swing2"] and f in ["spear", "candlestick"]: n = "poke"
			elif n in ["swing", "swing2", "heavy"] and f in ["flail"]: n = "whirl"
			elif n in ["swing", "heavy", "swing2"] and f == "censer": n = "censer"
			elif n == "censer" and f == "beads": n = "bead"
			elif n in ["arrow", "pierce"] and f == "knives": n = "knife"
			if not LEN.has(n): return
			var l: float = LEN[n]
			if n in ["swing", "swing2"] and f == "mace": l = 0.80
			if CUTS.has(n) and f in SLOW: l = SLOW[f] * (1.25 if n in ["heavy", "sweep"] else 1.0)
			if n == "bolt": l = {"staff": 0.60, "skulls": 0.50, "tome": 0.24}.get(f, 0.34)
			if n == "block": _jolt = 1.0
			if n == "aside": _jolt = 1.0; _kick = 0.7; _tilt = -0.9
			if n in ["parry", "bash", "aside"]: _acts = _acts.filter(func(a): return not a[0] in ["block", "parry", "bash", "aside"])
			if n == "throw": _away = true
			if n == "knife": _side = -_side
			if n in ["arrow", "pierce"] and f in ["bow", "longbow"]: _power = clampf((_draw - PULL[0]) / (PULL[1] - PULL[0]), 0.25, 1.0); _from = [_hands[0].p, _hands[0].q]; _fetch = 0.0; _since = 0.0; _draw = 0.0; var me := _me(); _reach = clampf(0.76 * float(me.arts._fetch), 0.20, 0.42) if me and "arts" in me and me.arts and "_fetch" in me.arts else lerpf(0.20, 0.36, _power)      # no sooner there than the string can be pulled again, so that the hand never stands and waits
			if n in ["arrow", "pierce", "volley"]: _hum = 1.0; if f == "crossbow": weapon.cock = 0.0; weapon.loaded = false; _acts.append(["reload", 0.0, LEN.reload])
			if CUTS.has(n) or n in ["slam", "leap", "bolt", "bead", "arrow", "pierce", "knife"]: _acts = _acts.filter(func(a): return a[0] in ["switch", "reload", "block", "parry", "aside", "bash", "throw", "grow"]); _way.clear()
			_acts.append([n, 0.0, l])

static func face(up: Vector3, edge: Vector3) -> Quaternion:
	var y := up.normalized(); var z := (-edge - y * -edge.dot(y)).normalized(); return Basis(y.cross(z), y, z).get_rotation_quaternion()
static func _to(g: Dictionary, e: Array, u: float) -> void: g.p = (g.p as Vector3).lerp(e[0], u); g.q = (g.q as Quaternion).slerp(face(e[1], e[2]), u)
static func _cut(g: Dictionary, k: float, keys: Array) -> void:      # rest -> keys -> rest
	var p0: Vector3 = g.p; var q0: Quaternion = g.q; var t0 := 0.0; var home_p := p0; var home_q := q0
	for i in keys.size():
		var t1: float = keys[i][0]; var p1: Vector3 = keys[i][2][0]; var q1 := face(keys[i][2][1], keys[i][2][2])
		if k < t1:
			var u := pow((k - t0) / (t1 - t0), float(keys[i][1])); var pn: Vector3 = keys[mini(i + 1, keys.size() - 1)][2][0]; var pb: Vector3 = home_p if i < 2 else keys[i - 2][2][0]
			g.p = p0.cubic_interpolate(p1, pb, pn, u) if i > 0 else p0.lerp(p1, u); g.q = q0.slerp(q1, u); return
		p0 = p1; q0 = q1; t0 = t1
	var u2 := smoothstep(0.0, 1.0, (k - t0) / (1.0 - t0)); g.p = p0.lerp(home_p, u2) + Vector3(0, -0.05 * sin(PI * u2), 0); g.q = q0.slerp(home_q, u2)
static func _hump(k: float, a: float, b: float, c: float, d: float) -> float: return smoothstep(a, b, k) * (1.0 - smoothstep(c, d, k))

var _own: Node3D                                                # his bare hands before he has a weapon
func _alive(speed: float, bob: float, turn: Vector2, dt: float) -> void:      # in the story he lives: skin on every weapon as long as no glove is worn, and empty hands until he has one
	var me := _me(); if me == null: return
	var l := Living.look_of(me)
	if l.is_empty(): return
	var bare: bool = me.get("fists") == true; var cam := (get_parent() as Node3D).get_parent() if get_parent() else null
	if bare and _own == null and cam: _own = Living.new(); cam.add_child(_own); _own.setup(l)
	if _own: _own.move(speed, bob, turn, bare and _down < 0.5 and not (me.get("skull") == true), dt); if not bare and not _own.visible: _own.queue_free(); _own = null
	var gloved: bool = Gloves.Armour.glove_model(str(worn.get("hands", ""))) in ["hands/g_plate", "hands/g_soft"]      # out of bandages come the tips of bones: a living hand stays as it is, only its sleeve is that of the piece
	for h: Dictionary in _hands:
		var m: MeshInstance3D = h.n.get_child(0)
		if gloved == h.has("skin"):
			if gloved: Living.off(h)
			else: Living.put(h, l, worn, cls)
			m.visible = gloved
func reach() -> void: if _own: _own.reach()
func move(speed: float, bob: float, turn: Vector2, fall: float, dt: float) -> void:
	_alive(speed, bob, turn, dt)
	if weapon == null: return
	if _dress: _dress = not Gloves.put(self, worn)
	_t += dt; var w := clampf(speed / 5.0, 0.0, 1.0); var f: String = weapon.fam; var bow := f in ["bow", "longbow"]
	# weight: the hands trail behind the eye on a spring and swing past it a little
	var goal := (turn * 0.9 / maxf(dt, 0.004) * 0.016).limit_length(0.10); _swv += ((goal - _sway) * 190.0 - _swv * 19.0) * minf(dt, 0.03); _sway += _swv * minf(dt, 0.03)
	_kick = maxf(0.0, _kick - dt * 3.6); _jolt = maxf(0.0, _jolt - dt * 3.4); _hum = maxf(0.0, _hum - dt * 4.0); _tilt = lerpf(_tilt, 0.0, minf(1.0, dt * 7.0)); _gone = lerpf(_gone, _down, minf(1.0, dt * 12.0))
	var br := sin(_t * 1.55); var br2 := sin(_t * 1.55 - 0.7); var still := 1.0 - w
	var step := Vector3(sin(bob) * 0.020 * w, -absf(cos(bob)) * 0.022 * w, cos(bob * 2.0) * 0.006 * w)
	var pr: Array = R.get(REST_OF.get(f, f), R.sword); var pl: Array = BOOK if f == "tome" else PALM_L if f == "skulls" else R.knives if f == "knives" else L[cls]
	var r := {"p": pr[0], "q": face(pr[1], pr[2])}; var l := {"p": pl[0], "q": face(pl[1], pl[2])}
	var ro := 0.0; var lo: float = 0.0 if bow or f == "knives" else 0.58 if f == "tome" else 0.5 if f == "skulls" else LO[cls]
	if f == "skulls": ro = 0.5
	if f == "tome": ro = 0.35
	r.p += Vector3(0.0015 * br2, 0.0055 * br, 0.0) * still + step; r.q = (r.q as Quaternion) * Quaternion.from_euler(Vector3(0.016 * br2 * still - 0.05 * absf(sin(bob)) * w, 0.03 * sin(bob) * w, 0.010 * br * still + 0.05 * sin(bob + 0.5) * w))
	l.p += Vector3(0.0, 0.0050 * br2, 0.0) * still + Vector3(-step.x * 0.8, -absf(sin(bob)) * 0.020 * w, 0.03 * sin(bob) * w); l.q = (l.q as Quaternion) * Quaternion.from_euler(Vector3(0.06 * sin(bob) * w, 0.0, 0.012 * br * still))
	var pulled := 0.0; if bow: pulled = _pulled(); _bow(l, f, pulled, step, br * still, dt)
	if _up: var kn := _me(); if kn and "arts" in kn and kn.arts and "up" in kn.arts and not kn.arts.up: _up = false
	_block = move_toward(_block, 1.0 if _up else 0.0, dt * (8.0 if _up else 5.0))
	if _block > 0.0 and cls == "knight":
		var u := 1.0 - pow(1.0 - _block, 3.0) if _up else smoothstep(0.0, 1.0, _block); _to(l, UP_L, u); l.p += Vector3(0, 0.0035 * br, 0) * u
		_to(r, [Vector3(0.47, -0.27, -0.52), Vector3(0.42, 0.88, 0.02), Vector3(-0.45, 0.0, -0.89)], u * 0.9)
	var fast := false; var arc := false; var grip := 0.0; var glow_ := 0.0; var gone_arrow := false; var knife := [true, true]
	var hold := 1.0                                                 # how much of the right hand is at the string
	if bow: var me := _me(); gone_arrow = me != null and "arts" in me and me.arts and me.arts.get("out") == true
	for a in _acts:
		a[1] += dt; var k: float = clampf(a[1] / a[2], 0.0, 1.0); var n: String = a[0]
		if CUTS.has(n):
			var keys: Array = CUTS[n]; var at: float = AT.get(f, 0.13); var kb: float = keys[1][0]; if n != "heavy" and n != "swing" and n != "swing2" or f == "mace" or f in SLOW: k = kb * a[1] / at if a[1] < at else clampf(kb + (1.0 - kb) * (a[1] - at) / maxf(0.1, a[2] - at), 0.0, 1.0)
			fast = true; _cut(r, k, keys); arc = k > keys[0][0] + 0.02 and k < keys[2][0] + 0.03 and not n in ["whirl", "censer", "poke"]; grip = 1.0 if k < keys[2][0] else 0.0
			var u := sin(PI * clampf(k * 1.4, 0.0, 1.0)); l.p += Vector3(0.05, -0.05, 0.05) * u; l.q = (l.q as Quaternion) * Quaternion.from_euler(Vector3(0.0, 0.0, 0.12 * u))      # the other arm goes back against the swing
			if k > kb and a.size() == 3: a.append(1); weapon.flare = 1.0 if n in ["censer", "toll"] or weapon.elem != "-" else 0.0; if n in ["heavy", "sweep"] or f in ["mace", "mace2", "greatsword"]: _jolt = 0.7
			if n == "toll" and k > kb and a.size() == 4: a.append(1); weapon.clap = 1.0; _jolt = 0.45
		match n:
			"shot": grip = 1.0
			"fling":                                                        # out of the wrist; it comes back into the raised hand
				fast = k < 0.4 or k > 0.6; _cut(r, k, [[0.17, 0.5, [Vector3(-0.06, -0.20, -0.46), Vector3(-0.20, 0.96, 0.10), Vector3(-0.92, -0.05, 0.38)]], [0.32, 1.5, [Vector3(0.26, -0.15, -0.84), Vector3(0.15, 0.55, -0.82), Vector3(0.10, -0.84, -0.54)]], [0.46, 0.7, [Vector3(0.36, -0.15, -0.74), Vector3(0.40, 0.70, -0.58), Vector3(0.55, -0.45, -0.70)]], [0.72, 0.8, [Vector3(0.36, -0.12, -0.62), Vector3(-0.05, 0.97, -0.20), Vector3(-0.35, -0.10, -0.93)]]])
				weapon.loaded = k < 0.30 or k > 0.72; ro = 0.75 * _hump(k, 0.27, 0.34, 0.66, 0.73); _spin = 34.0 if k > 0.72 or k > 0.10 and k < 0.3 else _spin
				if k > 0.72 and a.size() == 3: a.append(1); _kick = 0.35; _jolt = 0.4
			"send":                                                         # the palm throws it up and out; a new one gathers over it
				fast = k < 0.4; _cut(r, k, [[0.14, 0.5, [Vector3(0.36, -0.36, -0.50), Vector3(0.92, 0.20, 0.10), Vector3(-0.25, 0.30, -0.92)]], [0.30, 1.4, [Vector3(0.22, -0.20, -0.82), Vector3(0.90, 0.10, 0.30), Vector3(-0.20, 0.75, -0.62)]], [0.46, 0.7, [Vector3(0.25, -0.24, -0.78), Vector3(0.90, 0.10, 0.25), Vector3(-0.20, 0.66, -0.70)]]]); weapon.flare = maxf(weapon.flare, _hump(k, 0.0, 0.2, 0.3, 1.0))
			"switch":
				var u := sin(PI * k); r.p.y -= DOWN * u; if bow or f in ["tome", "skulls", "knives", "repeater"] or Arm.parse(_next)[0] in ["bow", "longbow", "tome", "skulls", "knives", "repeater"] and _next != "": l.p.y -= DOWN * u
				if f == "skulls": weapon.position.y = -0.185 - DOWN * u
				if k >= 0.5 and _next != "": _swap(); return
			"grow": var u := 1.0 - k; r.p.y -= 0.7 * u * u; l.p.y -= 0.7 * u * u
			"bite": var u := _hump(k, 0.0, 0.3, 0.5, 1.0); r.p += Vector3(-0.10, 0.06, -0.10) * u; l.p += Vector3(-0.10, 0.06, -0.10) * u
			"slam": fast = true; _cut(r, k, [[0.05, 0.6, [Vector3(0.2, 0.12, -0.44), Vector3(0.1, 0.7, 0.6), Vector3(0, 0.6, -0.8)]], [0.2, 1.2, [Vector3(0.06, -0.32, -0.68), Vector3(-0.05, -0.36, -0.92), Vector3(0, -0.92, 0.36)]], [0.6, 0.5, [Vector3(0.06, -0.34, -0.66), Vector3(-0.05, -0.42, -0.90), Vector3(0, -0.90, 0.42)]]]); arc = k > 0.06 and k < 0.24; if a.size() == 3: a.append(1); _jolt = 1.0
			"leap": _cut(r, k, [[0.35, 0.6, [Vector3(0.30, 0.10, -0.46), Vector3(0.15, 0.80, 0.55), Vector3(0, 0.5, -0.85)]], [0.85, 1.0, [Vector3(0.24, 0.16, -0.44), Vector3(0.10, 0.70, 0.70), Vector3(0, 0.6, -0.8)]]]); l.p += Vector3(0.0, 0.10, -0.05) * sin(PI * k)
			"bash":                                                         # the more notches, the further back it draws, the further it goes and the longer it stays there
				fast = true; var e := _force; var far := lerpf(-0.70, -0.98, e); _cut(l, k, [[0.20, 0.6, [Vector3(0.34 + 0.16 * e, -0.24 - 0.05 * e, -0.42 + 0.14 * e), Vector3(0.20 + 0.25 * e, 0.96, 0.10), Vector3(0.35, 0.0, -0.94)]], [0.34, 1.3, [Vector3(0.10 - 0.05 * e, -0.15 + 0.07 * e, far), Vector3(0.04 - 0.30 * e, 0.98, -0.12 - 0.2 * e), Vector3(-0.06, 0.0, -1.0)]], [0.50 + 0.14 * e, 0.7, [Vector3(0.10, -0.14 + 0.05 * e, far + 0.05), Vector3(0.06 - 0.25 * e, 0.98, -0.08), Vector3(-0.04, 0.0, -1.0)]]])
				r.p += Vector3(0.08, -0.06, 0.10) * e * sin(PI * k)
				if k > 0.34 and a.size() == 3: a.append(1); _kick = 0.4 + 0.6 * e; _jolt = 0.25 + 0.75 * e
			"parry":                                                        # it goes up to meet the blow, edge first, and turns it over
				fast = true; _cut(l, k, [[0.16, 0.4, [Vector3(0.16, -0.10, -0.76), Vector3(-0.52, 0.84, -0.16), Vector3(0.30, 0.22, -0.93)]], [0.42, 0.8, [Vector3(0.30, -0.05, -0.70), Vector3(-0.66, 0.74, 0.10), Vector3(0.46, 0.24, -0.86)]]])
				r.p += Vector3(-0.03, 0.05, 0.04) * sin(PI * k)
			"aside":                                                        # the guard is broken: it flies out to the side, hangs there shaking and comes back when it can be used again
				fast = k < 0.15; _cut(l, k, [[0.055, 0.4, [Vector3(0.70, -0.16, -0.40), Vector3(0.92, 0.30, 0.24), Vector3(0.80, -0.35, -0.49)]], [0.20, 0.6, [Vector3(0.62, -0.40, -0.56), Vector3(0.90, 0.36, 0.16), Vector3(0.62, -0.30, -0.72)]], [0.84, 1.0, [Vector3(0.60, -0.47, -0.56), Vector3(0.84, 0.50, 0.12), Vector3(0.66, -0.30, -0.68)]]]); l.p += Vector3(0.006 * sin(_t * 47.0), 0.008 * sin(_t * 39.0), 0) * (1.0 - smoothstep(0.1, 0.6, k))
			"throw": fast = true; _cut(l, k, [[0.25, 0.6, [Vector3(0.60, -0.08, -0.40), Vector3(0.7, 0.6, 0.3), Vector3(0.7, -0.5, -0.4)]], [0.50, 1.3, [Vector3(0.0, -0.10, -0.80), Vector3(-0.4, 0.8, -0.3), Vector3(-0.5, 0.0, -0.9)]]])
			"arrow", "pierce":                                              # bow and longbow: see _bow and _string
				var u := exp(-a[1] * 14.0) * minf(1.0, a[1] * 60.0)
				if f == "crossbow": r.p += Vector3(0.0, 0.010, 0.070) * u; r.q = Quaternion(Vector3.RIGHT, 0.10 * u) * (r.q as Quaternion); grip = 1.0; fast = true
			"volley":                                                       # the bow leans back in its place and three arrows are gone
				var u := _hump(k, 0.0, 0.22, 0.45, 1.0)
				if f == "crossbow": r.p += Vector3(0.0, 0.03, 0.05) * u; r.q = Quaternion(Vector3.RIGHT, 0.55 * u) * (r.q as Quaternion)
				elif bow: var v := fmod(a[1], 0.11); l.p += Vector3(0.0, 0.055, 0.06) * u; l.q = Quaternion(Vector3.RIGHT, 0.50 * u) * (l.q as Quaternion); _since = minf(_since, 0.3); if a[1] < 0.33: _draw = lerpf(_draw, 0.34 * smoothstep(0.02, 0.09, v), 1.0 - exp(-dt * 34.0)); gone_arrow = gone_arrow or v < 0.05; _hum = maxf(_hum, 0.8 - v * 6.0)
				else: _to(r, [Vector3(0.26, 0.00, -0.66), Vector3(0.30, 0.55, 0.78), Vector3(-0.05, 0.80, -0.60)], u); knife = [k < 0.1 or k > 0.8, true]
			"trap" when bow:                                                # the free hand lets the arrow be, throws from the wrist, and is back
				hold = 1.0 - _hump(k, 0.0, 0.12, 0.60, 1.0); fast = true; _cut(r, k, [[0.14, 0.6, [Vector3(0.30, -0.24, -0.52), Vector3(-0.2, 0.9, -0.3), Vector3(-0.3, -0.2, -0.9)]], [0.36, 1.2, [Vector3(0.24, -0.20, -0.80), Vector3(-0.2, 0.5, -0.8), Vector3(-0.3, -0.8, -0.5)]], [0.56, 0.7, [Vector3(0.25, -0.23, -0.77), Vector3(-0.2, 0.5, -0.8), Vector3(-0.3, -0.8, -0.5)]]]); ro = 0.7 * _hump(k, 0.24, 0.34, 0.6, 0.8)
			"trap": _cut(l, k, [[0.24, 0.6, [Vector3(0.48, -0.44, -0.40), Vector3(0.6, 0.6, 0.2), Vector3(-0.3, -0.6, -0.7)]], [0.48, 1.3, [Vector3(0.05, -0.20, -0.82), Vector3(0.5, 0.35, -0.8), Vector3(-0.3, -0.8, -0.5)]], [0.62, 0.7, [Vector3(0.07, -0.23, -0.80), Vector3(0.5, 0.35, -0.8), Vector3(-0.3, -0.8, -0.5)]]]); lo = lerpf(0.0, 0.8, smoothstep(0.38, 0.48, k)) if k < 0.85 else lo
			"knife":                                                        # from the wrist, beside what one looks at
				fast = true; var g: Dictionary = r if _side > 0.0 else l; _cut(g, k, [[0.16, 0.5, [Vector3(0.27, -0.17, -0.78), Vector3(-0.15, 0.40, -0.90), Vector3(-0.45, -0.80, -0.35)]], [0.40, 0.7, [Vector3(0.28, -0.22, -0.74), Vector3(-0.25, 0.15, -0.96), Vector3(-0.45, -0.85, 0.05)]], [0.62, 0.9, [Vector3(0.40, -0.33, -0.56), Vector3(-0.2, 0.7, -0.6), Vector3(-0.6, -0.5, -0.6)]]])
				var o := 0.55 * _hump(k, 0.06, 0.16, 0.5, 0.7); knife[0 if _side > 0.0 else 1] = k > 0.62 or k < 0.05; if _side > 0.0: ro = o
				else: lo = o
			"bolt":
				fast = true; weapon.flare = maxf(weapon.flare, 1.0 - k)
				match f:
					"staff": _cut(r, k, [[0.10, 0.5, [Vector3(0.36, -0.20, -0.52), Vector3(0.05, 0.98, 0.14), Vector3(-0.35, -0.1, -0.93)]], [0.24, 1.2, [Vector3(0.24, -0.19, -0.80), Vector3(-0.12, 0.76, -0.64), Vector3(-0.40, -0.62, -0.68)]], [0.42, 0.7, [Vector3(0.25, -0.21, -0.78), Vector3(-0.12, 0.74, -0.66), Vector3(-0.40, -0.62, -0.68)]]])
					"tome": _to(r, [Vector3(0.20, -0.17, -0.76), Vector3(0.30, 0.86, -0.42), Vector3(-0.42, 0.42, -0.60)], _hump(k, 0.0, 0.15, 0.7, 1.0)); ro = 0.65 + 0.2 * sin(_t * 40.0); l.p += Vector3(0, 0.012 * sin(_t * 50.0), 0.0) * (1.0 - k)
					"skulls": _to(r, [Vector3(0.36, -0.27, -0.70), Vector3(0.80, 0.55, 0.10), Vector3(-0.20, 0.30, -0.93)], _hump(k, 0.0, 0.15, 0.3, 1.0)); _to(l, [Vector3(0.36, -0.27, -0.70), Vector3(0.80, 0.55, 0.10), Vector3(-0.20, 0.30, -0.93)], _hump(k, 0.0, 0.15, 0.3, 1.0)); ro = 0.9; lo = 0.9
					_: _cut(r, k, [[0.16, 0.5, [Vector3(0.25, -0.185, -0.74), Vector3(-0.22, 0.42, -0.88), Vector3(-0.45, -0.80, -0.38)]], [0.34, 0.6, [Vector3(0.27, -0.17, -0.68), Vector3(-0.20, 0.62, -0.76), Vector3(-0.45, -0.66, -0.55)]]])
			"ring":                                                         # both arms fling out what stands too close
				glow_ = 1.0 - k; weapon.flare = 1.0 - k; for g: Dictionary in [r, l]: _cut(g, k, [[0.10, 0.5, [Vector3(0.16, -0.10, -0.52), Vector3(0.10, 0.90, -0.30), Vector3(-0.80, 0.10, -0.55)]], [0.30, 0.8, [Vector3(0.50, -0.04, -0.60), Vector3(0.50, 0.82, -0.20), Vector3(0.20, 0.30, -0.93)]], [0.50, 0.8, [Vector3(0.54, -0.10, -0.56), Vector3(0.60, 0.75, -0.20), Vector3(0.30, 0.25, -0.92)]]])
				lo = 1.0
			"fireball":                                                     # it burns on the palm, then the palm pushes it away
				glow_ = 1.35 * _hump(k, 0.0, 0.10, 0.30, 0.38); weapon.flare = glow_; lo = lerpf(0.55, 1.0, smoothstep(0.2, 0.34, k)); _cut(l, k, [[0.18, 0.5, [Vector3(0.26, -0.13, -0.50), Vector3(0.90, 0.30, 0.20), Vector3(-0.20, 0.45, -0.87)]], [0.36, 1.4, [Vector3(0.05, -0.12, -0.84), Vector3(0.50, 0.05, -0.55), Vector3(-0.10, 0.99, 0.08)]], [0.56, 0.6, [Vector3(0.08, -0.14, -0.80), Vector3(0.50, 0.05, -0.55), Vector3(-0.10, 0.99, 0.08)]]])
			"blink": glow_ = sin(PI * k); for g: Dictionary in [r, l]: _to(g, [Vector3(0.13, -0.15, -0.46), Vector3(-0.35, 0.92, 0.10), Vector3(-0.60, 0.10, -0.79)], sin(PI * k))
			"bead": fast = true; weapon.flare = 1.0 - k; _cut(r, k, [[0.22, 0.5, [Vector3(0.14, -0.05, -0.80), Vector3(-0.25, 0.60, -0.76), Vector3(-0.50, -0.55, -0.67)]], [0.42, 0.7, [Vector3(0.12, -0.10, -0.78), Vector3(-0.30, 0.42, -0.86), Vector3(-0.50, -0.70, -0.50)]]]); ro = 0.4 * _hump(k, 0.05, 0.18, 0.4, 0.7)
			"circle": glow_ = 0.9 * _hump(k, 0.10, 0.36, 0.5, 0.9); _cut(l, k, [[0.24, 0.5, [Vector3(0.22, 0.02, -0.54), Vector3(0.10, 0.96, 0.25), Vector3(-0.90, 0.10, -0.40)]], [0.44, 1.2, [Vector3(0.10, -0.24, -0.70), Vector3(0.75, 0.10, -0.60), Vector3(-0.60, 0.10, -0.78)]], [0.66, 0.7, [Vector3(0.12, -0.25, -0.68), Vector3(0.75, 0.10, -0.60), Vector3(-0.60, 0.10, -0.78)]]]); lo = 0.95; l.q = Quaternion(Vector3.BACK, PI * 0.0) * (l.q as Quaternion); weapon.flare = glow_
			"light": var u := _hump(k, 0.0, 0.28, 0.62, 1.0); glow_ = 1.2 * _hump(k, 0.08, 0.34, 0.62, 0.95); weapon.flare = glow_; lo = lerpf(lo, 0.95, u); _to(l, [Vector3(0.20, 0.03, -0.62), Vector3(0.84, 0.50, 0.10), Vector3(-0.34, 0.60, -0.72)], u); _to(r, [Vector3(0.34, -0.01, -0.62), Vector3(0.02, 0.96, -0.22), Vector3(-0.45, -0.30, -0.83)], u * 0.6)
	if f == "crossbow":
		for a in _acts:
			if a[0] != "reload": continue
			var k: float = a[1] / a[2]; var u := _hump(k, 0.05, 0.30, 0.60, 1.0); r.p += Vector3(0.0, -0.015, 0.02) * u; r.q = Quaternion(Vector3.RIGHT, 0.08 * u) * (r.q as Quaternion); weapon.cock = smoothstep(0.12, 0.62, k); weapon.loaded = k > 0.66      # the lever does it; it stays where it is
	_acts = _acts.filter(func(a): return a[1] < a[2])
	if bow: weapon.draw = _draw * hold + (0.030 + 0.045 * _power) * _hum * _hum * sin(_t * 120.0); weapon.loaded = not gone_arrow and (_fetch >= 1.0 or _fetch > 0.46)
	if f == "knives": weapon.loaded = knife[0]; if off: off.loaded = knife[1]
	if f == "tome": weapon.open = move_toward(weapon.open, 1.0 if not busy("switch") else 0.0, dt * 4.0)
	if f in NEW: var kp := _keep(f, r, l, dt); ro = maxf(ro, kp[0]); lo = kp[1] if kp[1] >= 0.0 else lo; fast = fast or kp[2]
	_place(1, l, lo, maxf(_block * 0.6, _jolt * _jolt) if cls == "knight" else 0.4 if bow else 0.0, fast or bow, dt)
	if bow and hold > 0.0: ro = lerpf(ro, _string(r, f, hold), hold); fast = true
	elif bow: weapon.carry = Transform3D()
	_aloft = lerpf(_aloft, 0.0 if not bow or _fetch < 1.0 else smoothstep(0.0, 0.7, pulled) * hold, 1.0 - exp(-dt * 14.0))
	_place(0, r, ro, grip, fast, dt)
	if f == "orb":                                                  # it hangs over the open hand and is never quite where the hand is
		var a: Array = _acts.filter(func(x): return x[0] == "send"); var k: float = a[0][1] / a[0][2] if a else 1.0; var h: Vector3 = (_hands[0].n as Node3D).position + Vector3(-0.015, 0.225 + 0.008 * sin(_t * 1.9), -0.055); var go := smoothstep(0.18, 0.40, k) * (1.0 if k < 0.42 else 0.0)
		weapon.position = weapon.position.lerp(h, 1.0 if a else minf(1.0, dt * 13.0)) + Vector3(0, 0.10, -0.9) * go * go; weapon.scale = Vector3.ONE * 0.80 * (1.0 - 0.6 * go if k < 0.42 else maxf(0.001, smoothstep(0.42, 0.95, k))); weapon.rotation = Vector3(0.10, -0.35 + _sway.x, 0.08)
	if f == "chakram": _spin = maxf(0.6, _spin - dt * 26.0); weapon.spin = fmod(weapon.spin + _spin * dt, TAU)
	if f == "tome":
		var h: Transform3D = (_hands[1].n as Node3D).transform; var up_ := -h.basis.x.normalized(); var fw := -h.basis.z.normalized(); var b := Basis(fw.cross(up_), up_, -fw).orthonormalized(); weapon.transform = Transform3D(b.rotated(b.y, -0.10).scaled(Vector3.ONE * 0.92), h * Vector3(-0.034, 0.012, -0.028))
	weapon.pose(dt); if off: off.pose(dt)
	if shield: shield.gauge = _gauge; shield.pose(dt); shield.visible = not _away
	weapon.visible = _gone < 0.95; glow = lerpf(glow, glow_, minf(1.0, dt * 22.0)); _palm(dt); _shine(); _streak(dt, arc)

func _pulled() -> float:                                         # 0..1 how far the string is pulled now
	if feed >= 0.0: return feed
	var me := _me(); return clampf(float(me.arts.drawn), 0.0, 1.0) if me and "arts" in me and me.arts and "drawn" in me.arts else _gauge
## The left hand with the bow, and how far the string is back. Up while one pulls and a breath after the last arrow, so that quick arrows come from a bow that stands still
func _bow(l: Dictionary, f: String, k: float, step: Vector3, br: float, dt: float) -> void:
	var goal := 1.0 if k > 0.0 or _since < 0.75 else 0.0; var w := 24.0 if goal > 0.0 else 6.5; var x := _lift - goal; var j := _liftv + w * x; var e := exp(-w * dt); _lift = goal + (x + j * dt) * e; _liftv = (_liftv - w * j * dt) * e      # a spring that never swings past
	if _fetch < 1.0: _fetch = minf(1.0, _fetch + dt / (lerpf(0.17, _reach, smoothstep(0.35, 0.9, _power)) if k > 0.0 else _reach))
	else: var to := lerpf(PULL[0], PULL[1], Arm.back(k)); _draw = lerpf(_draw, to, 1.0 - exp(-dt * (45.0 if to > _draw else 13.0)))      # quick at first, heavy at the end; let go without an arrow it eases back
	var p: Array = BOW[f]; var full := smoothstep(0.90, 1.0, k); var u := clampf(_lift, 0.0, 1.0); l.p = p[0][0]; l.q = face(p[0][1], p[0][2]); _to(l, p[1], u)
	var b := (_draw - PULL[0]) / (PULL[1] - PULL[0]); l.p += Vector3(-step.x * 0.4, step.y * 0.4 + 0.0030 * br * (1.0 - 0.4 * full), -0.025 * b * u) + Vector3(0.0008 * sin(_t * 31.0) + 0.0005 * sin(_t * 47.0), 0.0010 * sin(_t * 27.0) + 0.0006 * sin(_t * 53.0), 0.0) * full      # the arm that holds it reaches out against the string, and trembles
	var kick := exp(-_since * 10.0) * minf(1.0, _since * 55.0) * _power; l.p += Vector3(0.0, 0.010, -0.060) * kick; l.q = Quaternion(Vector3.RIGHT, -0.16 * kick) * (l.q as Quaternion); _since += dt
	weapon.charge = lerpf(weapon.charge, 0.32, 1.0 - exp(-dt * 5.0)) if k >= 1.0 and weapon.charge > 0.0 else 1.0 if k >= 1.0 else 0.0      # the head of the arrow glints once when it is full, and a little as long as it is
	narrow = lerpf(narrow, 4.0 * smoothstep(0.25, 1.0, k), 1.0 - exp(-dt * (12.0 if k > 0.0 else 9.0)))
## The right hand: at the string, two fingers under the arrow, one above; or on its way: along the cheek, down for the next arrow, up with it to the string. Says how open it is
func _string(r: Dictionary, f: String, hold: float) -> float:
	var wx: Transform3D = (_hands[1].n as Node3D).transform * weapon.transform; var y := wx.basis.y.normalized(); var z := wx.basis.z.normalized(); var at := wx * (Vector3(0.030, Arm.LIE.y - 0.030, NOCK[f] + 0.42 * _draw)) + z * 0.030
	var sw := Basis.from_euler(Vector3(_sway.y * 0.5, -_sway.x * 0.5, _tilt * 0.14 + _sway.x * 0.5)).get_rotation_quaternion().inverse(); var q := sw * Basis(y.cross(z), y, z).get_rotation_quaternion() * Quaternion.from_euler(Vector3(0.10, 0.10, 0.18)); var p := at - _hang(); var o := 0.10; weapon.carry = Transform3D()
	if _fetch < 1.0:
		var k := _fetch; var s: Vector3 = _from[0]; var a := s + Vector3(0.030, 0.012, 0.055) * _power; var low := Vector3(0.150, lerpf(-0.255, -0.285, _power), -0.46); var ql := face(Vector3(-0.25, 0.80, 0.50), Vector3(-0.30, 0.45, -0.80)); var to := p; var qt := q
		if k < 0.22: p = s.lerp(a, sin(k / 0.22 * PI * 0.5)); q = _from[1]
		elif k < 0.55: var u := smoothstep(0.0, 1.0, (k - 0.22) / 0.33); p = a.lerp(low, u); q = (_from[1] as Quaternion).slerp(ql, u)
		else: var u := smoothstep(0.0, 1.0, (k - 0.55) / 0.45); p = low.lerp(to, u) + Vector3(0.02, 0.0, 0.05) * sin(PI * u); q = ql.slerp(qt, u)
		o = lerpf(0.60, 0.12, smoothstep(0.25, 0.5, k))
		if k > 0.46:                                                   # the arrow comes with the hand and lies down on the string
			var u := smoothstep(0.55, 1.0, k); var inv := wx.affine_inverse(); var d := (inv.basis * Vector3(-0.22, 0.26, -0.92)).normalized(); var qa := Quaternion(Vector3.FORWARD, d).slerp(Quaternion.IDENTITY, u); var n := Vector3(0.0, Arm.LIE.y, NOCK[f]); weapon.carry = Transform3D(Basis(qa), inv * (wx * (n + Vector3(0, 0, 0.42 * _draw)) + (p - to)) - qa * Vector3(0, 0, NOCK[f] - 0.012))
	r.p = (r.p as Vector3).lerp(p, hold); r.q = (r.q as Quaternion).slerp(q, hold)
	if hold >= 1.0: _hands[0].p = r.p; _hands[0].q = r.q
	return o

func _hang() -> Vector3: return Vector3(-_sway.x, -_sway.y - _kick * _kick * 0.07 - _gone * 0.8, 0.05 * _kick)      # how far both hang behind the eye
func _place(i: int, g: Dictionary, open: float, grip: float, fast: bool, dt: float) -> void:
	var h := _hands[i]; var sd: float = h.side; var fl := 1.0 - exp(-dt * (120.0 if fast else 22.0)); var j := _jolt * _jolt; var sh := sin(_t * 74.0) * j
	h.p = (h.p as Vector3).lerp(g.p, fl); h.q = (h.q as Quaternion).slerp(g.q, fl); h.grip = lerpf(h.grip, grip, minf(1.0, dt * 18.0)); h.open = lerpf(h.open, open, minf(1.0, dt * 20.0))
	var p: Vector3 = h.p; var q: Quaternion = h.q
	if i == 1 and cls == "knight": p += Vector3(0.012 * sh, 0.016 * sh - 0.02 * j, 0.085 * j); q = q * Quaternion.from_euler(Vector3(0.20 * j, 0.0, 0.10 * sh))
	else: p += Vector3(0, 0.010 * sh, 0.02 * j)
	if sd < 0.0: q = Quaternion(q.x, -q.y, -q.z, q.w); p.x = -p.x
	var b := Basis.from_euler(Vector3(_sway.y * 0.5, -_sway.x * 0.5, _tilt * 0.14 + _sway.x * 0.5)) * Basis(q) * Basis.from_scale(Vector3(sd, 1, 1)); var at := p + _hang() * (1.0 if i == 0 else 1.18)
	h.lag = (h.lag as Vector3).lerp(((h.was as Vector3) - at) / maxf(dt, 0.004), minf(1.0, dt * 9.0)); h.was = at
	(h.n as Node3D).transform = Transform3D(b, at); _fingers(h, i, dt)
func _fingers(h: Dictionary, i: int, dt: float) -> void:           # they close harder in a blow, and ease one after the other at rest
	var g: RefCounted = h.rig; g.rest(); var k: float = h.grip; var o: float = h.open
	for f in 4:
		var e := (0.5 + 0.5 * sin(_t * 0.9 - f * 0.55 + i * 2.0)) * (1.0 - k); var ease_ := e * e
		if g.names.has("th"): g.turn("f%d" % f, Vector3(0, -0.075 * ease_, 0.0)); continue
		var u := clampf(o + 0.05 * ease_ + (0.10 * (f - 1.0) * o * (1.0 - o)), 0.0, 1.0); g.turn("a%d" % f, Vector3(0.10 * (1.2 - f) * o, 0.55 * o * (1.0 - o) - 0.05 * ease_, 0)); g.turn("b%d" % f, Vector3(0, -1.32 * u, 0)); g.turn("c%d" % f, Vector3(0, -1.05 * u, 0))
	if g.names.has("th"): g.turn("th", Vector3(0.0, 0.0, 0.05 * (1.0 - k) * (0.5 + 0.5 * sin(_t * 0.9 + 1.0))))
	else: g.turn("t0", Vector3(0.10 * o, 0.25 * o, -0.42 * o)); g.turn("t1", Vector3(0, 0, -0.42 * o)); g.turn("t2", Vector3(0, 0, -0.30 * o))
	var n: Node3D = h.n; var p := n.transform.origin; var sd: float = h.side; var inv := n.transform.affine_inverse()
	var out := p.x * sd; var elbow := Vector3(sd * (0.30 + 0.55 * out), minf(-0.52, p.y - 0.18) - 0.35 * maxf(0.0, 0.25 - out), maxf(-0.16 - 0.16 * k, p.z + 0.18))        # the arm goes back to its elbow, whatever the hand does
	if i == 0 and _aloft > 0.001: elbow = elbow.lerp(Vector3(0.50, -0.27, 0.02), _aloft)      # the shoulder draws: the elbow comes up and back
	if h.has("skin"): Living.pose(h, o, inv * elbow); return
	var to := (inv * elbow - WRIST).normalized(); var from := ARM.normalized(); var a := from.angle_to(to)
	if a > 1.9: to = from.slerp(to, 1.9 / a)
	var fq := Quaternion(from, to); g.turn("fore", Basis(fq).get_euler())
	if g.names.has("cuff"):                                               # the sleeve hangs from the arm and comes after it
		var pull := fq.inverse() * (inv.basis * ((h.lag as Vector3).limit_length(3.0) * 0.16 + Vector3(0, -0.16, 0))); var ax := from.cross(pull); var l := ax.length(); if l > 0.001: g.turn("cuff", Basis(Quaternion(ax / l, minf(0.42, l))).get_euler())
	g.pose(dt, 0.0)

func _palm(_dt: float) -> void:                                  # what burns in the left palm
	_fire.visible = glow > 0.03; if not _fire.visible: return
	var im: ImmediateMesh = _fire.mesh; im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var h: Transform3D = (_hands[1].n as Node3D).transform; var c := h * Vector3(-0.075, 0.0, -0.030)
	_quad(im, c, 0.120 * glow, 0.0, 0.31); _quad(im, c + Vector3(0.03, -0.01, 0.0) * glow, 0.080 * glow, 0.0, 0.77);
	for i in 7: var a := fposmod(_t * (0.9 + 0.13 * i) + i * 0.37, 1.0); _quad(im, c + Vector3(sin(i * 2.4 + _t), 0.3, cos(i * 2.4 + _t * 1.3)) * 0.075 * glow, 0.013, 2.0 + a * 0.99, fposmod(i * 0.317, 1.0))
	im.surface_end()
func _quad(im: ImmediateMesh, p: Vector3, size: float, kind: float, sd: float) -> void:
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]: im.surface_set_uv(c); im.surface_set_uv2(Vector2(kind, size)); im.surface_set_color(Color(sd, 0, 0)); im.surface_add_vertex(p)
func _shine() -> void:                                          # the light of the weapon, or of what is in the palm, falls on the hands
	if not is_inside_tree() or cls == "knight": return
	var at: Vector3 = weapon.tip(); var c: Vector3 = weapon.colour() * weapon.lit() * 0.8
	for i in 2:
		if _hands[i].has("skin"): continue
		var m: ShaderMaterial = _hands[i].mat; var on := i == 1 and glow > 0.05
		m.set_shader_parameter("own_at", (_hands[1].n as Node3D).global_transform * Vector3(-0.10, 0.03, -0.03) if on else at if not weapon.fam == "skulls" else global_transform * Vector3(0.43 * (1 if i == 0 else -1), -0.13, -0.66)); m.set_shader_parameter("own", weapon.colour() * 1.8 * glow if on else c)

func _streak(dt: float, on: bool) -> void:                      # the air a fast blade has cut
	for w in _way: w[2] += dt
	while _way and (_way[0][2] > 0.13 or _way.size() > 12): _way.pop_front()
	var len_: float = (Arm.TIP.get(weapon.fam, Vector3(0, 0.5, 0)) as Vector3).y
	if on: var t: Transform3D = _hands[0].n.transform; _way.append([t * Vector3(0, len_ * 0.45, 0), t * Vector3(0, len_ * 1.01, 0), 0.0])
	var im: ImmediateMesh = _trail.mesh; im.clear_surfaces(); _trail.visible = _way.size() > 1
	if _way.size() < 2: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var n := _way.size() - 1
	for i in n:
		for j in 4:
			var a := (i + j / 4.0) / n; var b := (i + (j + 1) / 4.0) / n; var q := [_arc(i, j / 4.0, 0), _arc(i, j / 4.0, 1), _arc(i, (j + 1) / 4.0, 0), _arc(i, (j + 1) / 4.0, 1)]
			for v in [[0, a, 0.0], [1, a, 1.0], [2, b, 0.0], [2, b, 0.0], [1, a, 1.0], [3, b, 1.0]]: im.surface_set_uv(Vector2(v[1], v[2])); im.surface_add_vertex(q[v[0]])
	im.surface_end()
func _arc(i: int, k: float, e: int) -> Vector3: var n := _way.size(); return (_way[i][e] as Vector3).cubic_interpolate(_way[i + 1][e], _way[maxi(0, i - 1)][e], _way[mini(n - 1, i + 2)][e], k)
