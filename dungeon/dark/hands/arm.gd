extends Node3D
## One weapon, the same picture in one's own hands and in a friend's. Grip at the origin, along +y; what shoots points along -z. Same calls as art/arm.gd:
##   setup(id, who, near)   id "w:<family>:<element or ->:<rare 0..4>[:<seed>]" as in game/gear.gd, or "shield:<grade>"
##   what it looks like comes from Gear.look(id): three cuts (bones k0 k1 k2 k02 ..: only those of its cut are shown), five metals, five cords, element, rarity; a legendary has a colour of its own (LEGEND) and two odd things hung on it (dark/hands/mesh/o_*.json, places in SPOT)
##   draw 0..1  string pulled   loaded  an arrow lies on it   open 0..1  the book   clap  the bell rings   cock 0..1 the crossbow is spanned (1 = ready)   pose(dt) every frame
##   tip() where its magic leaves, in the world   colour() of its glow (linear)   lit() how much light it gives   flare  0..1 brighter for a moment (falls by itself)   charge 0..1 the arrow glows
const Rig := preload("res://dark/hands/rig.gd")
const Look := preload("res://dark/heroes/looks.gd")
const Glow := preload("res://dark/hands/glow.gd")
const Odd := preload("res://dark/hands/odd.gd")
const ELEMENTS := ["-", "fire", "frost", "spark", "rot"]
const LEFT := ["bow", "longbow", "tome"]                        # these lie in the left hand
const COLOUR := {"fire": Vector3(1.0, 0.34, 0.06), "frost": Vector3(0.30, 0.72, 1.0), "spark": Vector3(0.62, 0.55, 1.0), "rot": Vector3(0.27, 0.36, 0.15)}
## what glows when it has no element: by family, else embers
const OWN := {"wand": Vector3(0.16, 0.50, 1.0), "staff": Vector3(0.16, 0.50, 1.0), "tome": Vector3(0.30, 0.55, 1.0), "skulls": Vector3(0.20, 0.60, 1.0), "censer": Vector3(1.0, 0.45, 0.10), "candlestick": Vector3(1.0, 0.55, 0.16), "bell": Vector3(1.0, 0.70, 0.25), "beads": Vector3(1.0, 0.72, 0.30), "bow": Vector3(0.45, 1.0, 0.25), "longbow": Vector3(0.45, 1.0, 0.25), "crossbow": Vector3(1.0, 0.45, 0.12), "knives": Vector3(0.45, 1.0, 0.25),
	"repeater": Vector3(1.0, 0.45, 0.12), "chakram": Vector3(0.45, 1.0, 0.25), "orb": Vector3(0.42, 0.40, 1.0), "lantern": Vector3(0.24, 0.62, 1.0), "mace2": Vector3(1.0, 0.72, 0.30), "icon": Vector3(1.0, 0.62, 0.22)}
const LIGHT := {"wand": 1.0, "staff": 1.3, "tome": 1.0, "skulls": 0.8, "censer": 1.0, "candlestick": 1.3, "beads": 0.35, "orb": 1.1, "lantern": 1.5, "icon": 0.7}      # what shines by itself, even without an element
## chains: [bone of each link, ...], where it begins, how long each piece is (made along +y), how heavy the end is
const CHAINS := {"flail": [["c1", "c2", "c3", "ball"], Vector3(0, 0.36, 0), 0.080, 0.075], "censer": [["c1", "c2", "c3", "ball"], Vector3(0, 0.15, -0.075), 0.085, 0.10], "beads": [["c1", "c2", "c3", "c4"], Vector3(0, -0.046, -0.036), 0.085, 0.060], "lantern": [["c1", "c2", "ball"], Vector3(0, 0.262, -0.120), 0.060, 0.17]}
const TIP := {"sword": Vector3(0, 0.93, 0), "mace": Vector3(0, 0.55, 0), "spear": Vector3(0, 1.45, 0), "wand": Vector3(0, 0.40, -0.02), "staff": Vector3(0, 0.80, 0), "candlestick": Vector3(0, 0.86, 0), "bell": Vector3(0, 0.30, 0), "bow": Vector3(0, 0.03, -0.35), "longbow": Vector3(0, 0.03, -0.40), "crossbow": Vector3(0, 0.05, -0.50), "tome": Vector3(0, 0.12, -0.10), "skulls": Vector3(0, 0.02, -0.12), "knives": Vector3(0, 0.22, 0), "shield": Vector3(0, 0, -0.12),
	"axe": Vector3(0, 0.62, -0.10), "greatsword": Vector3(0, 1.38, 0), "mace2": Vector3(0, 0.60, 0), "repeater": Vector3(0, 0.058, -0.37), "chakram": Vector3(0, 0, -0.30), "orb": Vector3(0, 0, -0.07), "icon": Vector3(0, 0.35, -0.05)}
const WHOSE := {"bow": "ranger", "crossbow": "ranger", "knives": "ranger", "longbow": "ranger", "wand": "mage", "staff": "mage", "tome": "mage", "skulls": "mage", "censer": "cleric", "bell": "cleric", "candlestick": "cleric", "beads": "cleric", "repeater": "ranger", "chakram": "ranger", "orb": "mage", "lantern": "mage", "mace2": "cleric", "icon": "cleric"}
const LIE := Vector3(0.022, 0.058, 0)                         # the arrow lies on the fist that holds the bow, not in it
const HALF := {"bow": [0.46, 0.125], "longbow": [0.72, 0.135]}      # the string: from the middle to its end, how far behind the grip it lies at rest
## crossbows: [half the string, how high, where it lies at rest, let go, spanned]
const SPAN := {"crossbow": [0.24, 0.052, -0.300, -0.285, -0.085], "repeater": [0.19, 0.052, -0.250, -0.240, -0.120]}
## metals: 0 brown, 1 iron, 2 dark steel, 3 bronze, 4 old gold: [colour near, seen from afar, what its ornaments are made of]
const METAL := [[Vector3(1.06, 0.74, 0.54), Vector3(0.46, 0.33, 0.25), Vector3(1.50, 0.95, 0.45)], [Vector3(0.96, 1.02, 1.10), Vector3(0.62, 0.70, 0.82), Vector3(1.75, 1.15, 0.42)], [Vector3(0.40, 0.45, 0.60), Vector3(0.27, 0.31, 0.42), Vector3(1.10, 1.16, 1.24)], [Vector3(1.50, 0.86, 0.40), Vector3(0.80, 0.47, 0.22), Vector3(1.12, 1.10, 1.00)], [Vector3(1.90, 1.22, 0.42), Vector3(1.00, 0.68, 0.24), Vector3(1.55, 0.72, 0.34)]]
## the same for what is made of gold from the start (the Cleric's things)
const GILT := [Vector3(1.20, 0.74, 0.42), Vector3(1.02, 1.08, 1.14), Vector3(0.46, 0.46, 0.54), Vector3(1.55, 0.80, 0.34), Vector3(1.80, 1.18, 0.42)]
const CORD := [Vector3(0.085, 0.040, 0.018), Vector3(0.016, 0.015, 0.018), Vector3(0.130, 0.014, 0.014), Vector3(0.040, 0.062, 0.050), Vector3(0.210, 0.175, 0.120)]      # brown, black, oxblood, moss, linen
const TIMBER := [Vector3(1.0, 1.0, 1.0), Vector3(0.42, 0.42, 0.48), Vector3(1.25, 0.62, 0.42), Vector3(1.05, 1.15, 1.20), Vector3(1.75, 1.60, 1.30)]      # oak, bog, yew, ash, bleached
const GOLDEN := ["censer", "bell", "candlestick", "beads", "mace2", "icon"]
## a legendary burns in a colour nothing else has, and something is wrong with it
const LEGEND := {"promise": [Vector3(0.55, 0.85, 1.0), "ribbon"], "landlord": [Vector3(0.75, 1.0, 0.20), "key"], "goodbye": [Vector3(1.0, 0.35, 0.80), "wings"], "reunion": [Vector3(1.0, 0.12, 0.10), "teeth"], "headache": [Vector3(1.0, 0.20, 0.06), "eye"], "funeral": [Vector3(0.45, 0.60, 1.0), "halo"],
	"unfinished": [Vector3(0.35, 1.0, 0.40), "ribbon"], "argument": [Vector3(1.0, 0.40, 0.05), "teeth"], "cutlery": [Vector3(0.80, 0.95, 1.0), "key"], "moonwidow": [Vector3(0.50, 0.75, 1.0), "halo"], "wasp": [Vector3(1.0, 0.78, 0.05), "wings"], "moons": [Vector3(0.78, 0.90, 1.0), "chain"],
	"murmur": [Vector3(0.10, 1.0, 0.80), "teeth"], "grandmother": [Vector3(1.0, 0.45, 0.20), "fingers"], "chapter": [Vector3(1.0, 0.10, 0.22), "eye"], "parents": [Vector3(1.0, 0.45, 0.60), "crown"], "sun": [Vector3(1.0, 0.72, 0.28), "crown"], "bluehour": [Vector3(0.12, 0.35, 1.0), "fingers"],
	"house": [Vector3(1.0, 0.30, 0.08), "key"], "curfew": [Vector3(0.95, 0.85, 0.40), "chain"], "vigil": [Vector3(1.0, 0.65, 0.35), "wings"], "sorry": [Vector3(0.65, 0.95, 0.75), "eye"], "morning": [Vector3(1.0, 0.55, 0.50), "crown"], "saint": [Vector3(1.0, 0.95, 0.75), "fingers"]}
const ODDS := ["eye", "crown", "chain", "horns", "candle", "key", "fingers", "wings", "teeth", "halo", "ribbon", "thorns"]
## where such things sit: [bone, place from its joint, turn, size] high on it and low on it
const SPOT := {"sword": [["all", Vector3(0, 0.155, 0), V0, 0.75], ["all", Vector3(0, -0.176, 0), V0, 0.95]], "mace": [["all", Vector3(0, 0.300, 0), V0, 0.85], ["all", Vector3(0, -0.205, 0), V0, 0.95]], "spear": [["all", Vector3(0, 0.930, 0), V0, 0.95], ["all", Vector3(0, 0.420, 0), V0, 0.85]], "flail": [["all", Vector3(0, 0.255, 0), V0, 0.85], ["all", Vector3(0, -0.205, 0), V0, 0.90]],
	"axe": [["all", Vector3(0, 0.375, 0), V0, 0.90], ["all", Vector3(0, -0.250, 0), V0, 1.0]], "greatsword": [["all", Vector3(0, 0.225, 0), V0, 1.05], ["all", Vector3(0, -0.300, 0), V0, 1.15]], "bow": [["all", Vector3(0, 0.105, -0.015), V0, 0.70], ["all", Vector3(0, -0.105, -0.015), V0, 0.70]], "longbow": [["all", Vector3(0, 0.115, -0.015), V0, 0.75], ["all", Vector3(0, -0.115, -0.015), V0, 0.75]],
	"crossbow": [["all", Vector3(0, 0.028, -0.300), Vector3(-PI / 2, 0, 0), 1.0], ["all", Vector3(0, 0.020, 0.235), Vector3(PI / 2, 0, 0), 0.95]], "repeater": [["all", Vector3(0, 0.030, -0.262), Vector3(-PI / 2, 0, 0), 0.95], ["all", Vector3(0, -0.105, 0.036), V0, 0.85]], "knives": [["all", Vector3(0, 0.050, 0), V0, 0.55], ["all", Vector3(0, -0.060, 0), V0, 0.60]], "chakram": [["all", Vector3(0, 0.135, -0.006), V0, 0.75], ["all", Vector3(0, -0.135, -0.006), V0, 0.75]],
	"wand": [["all", Vector3(0, 0.250, 0), V0, 0.75], ["all", Vector3(0, -0.130, 0), V0, 0.75]], "staff": [["all", Vector3(0, 0.560, 0), V0, 1.0], ["all", Vector3(0, 0.330, 0), V0, 0.85]], "tome": [["all", Vector3(0, 0.060, 0.135), Vector3(PI / 2, 0, 0), 0.75], ["all", Vector3(0, 0.060, -0.180), Vector3(-PI / 2, 0, 0), 0.75]], "skulls": [["a", Vector3(0, 0.075, 0), V0, 1.25], ["b", Vector3(0, 0.075, 0), V0, 1.25]],
	"orb": [["all", Vector3(0, 0.070, 0), V0, 1.0], ["all", Vector3(0, -0.075, 0), V0, 0.85]], "lantern": [["all", Vector3(0, 0.205, 0), V0, 0.90], ["all", Vector3(0, -0.200, 0), V0, 0.85]], "censer": [["all", Vector3(0, 0.120, 0), V0, 0.75], ["all", Vector3(0, -0.165, 0), V0, 0.85]], "bell": [["all", Vector3(0, 0.085, 0), V0, 0.85], ["all", Vector3(0, -0.105, 0), V0, 0.80]], "candlestick": [["all", Vector3(0, 0.500, 0), V0, 0.95], ["all", Vector3(0, 0.250, 0), V0, 0.85]],
	"beads": [["all", Vector3(0, 0.050, 0), V0, 0.70], ["c4", Vector3(0, 0.030, 0), Vector3(PI, 0, 0), 0.65]], "mace2": [["all", Vector3(0, 0.345, 0), V0, 0.90], ["all", Vector3(0, -0.245, 0), V0, 0.95]], "icon": [["all", Vector3(0, 0.150, 0), V0, 0.85], ["all", Vector3(0, -0.215, 0), V0, 0.85]]}
const V0 := Vector3.ZERO
var look := {}                                                  # Gear.look(id)
var spin := 0.0                                                 # the ring turns (chakram), the hoops of an orb turn faster
var pump := 0.0                                                 # 0..1 the lever of a repeater
var _own := Vector3.ZERO                                        # a legendary's own colour
var _odds: Array[Node3D] = []
var fam := "sword"; var elem := "-"; var grade := 0
var mat: ShaderMaterial
var rig: RefCounted
var draw := 0.0; var loaded := true; var open := 1.0; var clap := 0.0; var cock := 1.0; var flare := 0.0
var charge := 0.0                                               # 0..1 the string is full: the head of the arrow glints
var carry := Transform3D()                                      # bows: where the arrow is while a hand brings it (not on the string); else nothing
var wide := 0.0                                                 # how much further apart the two skulls float
var calm := false                                               # the chain hangs still (sheets)
var frame: Node3D                                               # the chain swings in the space of this node; null = the world
var down := Vector3.DOWN                                        # there
var _near := false
var _t := randf() * 9.0
var _o1 := 0.0; var _o2 := 0.0
var _p := PackedVector3Array(); var _o := PackedVector3Array()
var _glow: Node3D
var gauge := 0.0                                                # 0..1 the notches in a shield's rim (notches.gd)
var _notch: MeshInstance3D

## how far the string is back when it is pulled 0..1: at once from the first touch, heavy at the end
static func back(k: float) -> float: return 0.32 * (1.0 - exp(-k * 25.0)) + 0.68 * (1.0 - pow(1.0 - k, 2.0))
static func parse(id: String) -> Array:                          # [family, element, grade]
	var s := id.split(":")
	if s[0] == "shield": return ["shield", "-", clampi(int(s[1]) if s.size() > 1 else 0, 0, 3)]
	return [s[1], s[2], clampi(int(s[3]), 0, 4)] if s.size() >= 4 else ["sword", "-", 0]
func setup(id: String, _who: int, near := false) -> void:
	var a := parse(id); fam = a[0]; elem = a[1] if a[1] in ELEMENTS else "-"; grade = a[2]; _near = near; mat = Look.material("arms", near); mat.set_shader_parameter("dye", (Look.DYE[WHOSE.get(fam, "knight")] as Array).map(func(c: Vector3) -> Vector3: return c * (0.62 if fam != "spear" else 0.34))); if not FileAccess.file_exists("res://dark/hands/mesh/w_%s.json" % fam): fam = "sword"
	var arms := fam != "shield"; look = load("res://game/gear.gd").look(id) if arms and id.begins_with("w:") else {}; var metal := clampi(int(look.get("metal", 1)), 0, 4); var cord := clampi(int(look.get("cord", 0)), 0, 4)
	if grade == 4: _own = (LEGEND.get(look.get("legend", ""), [Vector3(1.0, 0.45, 0.10)]) as Array)[0]; _own = Vector3(pow(_own.x, 2.4), pow(_own.y, 2.4), pow(_own.z, 2.4))      # deep, or its light would be white
	mat.set_shader_parameter("grade", grade); if fam == "tome": mat.set_shader_parameter("who", 5)
	mat.set_shader_parameter("elem", ELEMENTS.find(elem)); mat.set_shader_parameter("spell", colour()); mat.set_shader_parameter("eyes", colour()); mat.set_shader_parameter("calm", 0.2 if near else 0.4)
	if arms:
		var g: Color = COLOURS[grade]; var c := Vector3(g.r * g.r, g.g * g.g, g.b * g.b) if grade != 3 else Vector3(0.40, 0.055, 0.85); mat.set_shader_parameter("rare", grade); mat.set_shader_parameter("metal", metal); mat.set_shader_parameter("iron", METAL[metal][0]); mat.set_shader_parameter("steel", METAL[metal][1]); mat.set_shader_parameter("trim", GILT[metal] if fam in GOLDEN else METAL[metal][2])
		mat.set_shader_parameter("cord", CORD[cord]); mat.set_shader_parameter("timber", TIMBER[cord]); mat.set_shader_parameter("aura", _own if grade == 4 else c); mat.set_shader_parameter("spell2", colour() if elem != "-" or grade == 4 else c)
	else: mat.set_shader_parameter("steel", [Vector3(0.40, 0.42, 0.44), Vector3(0.60, 0.70, 0.84), Vector3(0.70, 0.78, 0.90), Vector3(0.30, 0.33, 0.44)][mini(grade, 3)])
	if elem == "-" and grade == 0: mat.set_shader_parameter("lit", 0.8)
	rig = Rig.new("hands/w_" + fam, mat, 0 if near else 1); var m := MeshInstance3D.new(); m.mesh = rig.mesh; m.material_override = mat; m.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)); add_child(m)
	_glow = Glow.new(); add_child(_glow); _glow.setup(self, near)
	if a[0] == "shield": _notch = preload("res://dark/hands/notches.gd").new(); add_child(_notch); _notch.setup(near)
	if grade == 4 and SPOT.has(fam):                                # its own odd thing, and one more by its seed
		var first: String = (LEGEND.get(look.get("legend", ""), [V0, "eye"]) as Array)[1]; var rest: Array = ODDS.filter(func(o: String) -> bool: return o != first); var both := [first, rest[absi(hash(id)) % rest.size()]]
		for i in 2: var s: Array = SPOT[fam][i]; var o := Odd.new(); add_child(o); o.setup(both[i], mat, near, s[3]); rig.hang(s[0], o, s[1], Basis.from_euler(s[2])); _odds.append(o)
	pose(0.016)
const COLOURS := [Color("b9b2a0"), Color("5fae55"), Color("4f8fe0"), Color("a65be0"), Color("ff8a24")]      # as Gear.COLOUR
const SHINE := Vector3(0.45, 0.85, 0.12)                         # rot on a thing is dark and wet; what it sends out shines sickly
func shine() -> Vector3: return SHINE if elem == "rot" else colour()
func colour() -> Vector3: return _own if grade == 4 and elem == "-" else COLOUR.get(elem, OWN.get(fam, Look.SPELL.knight))
func _of_cut(b: String) -> bool:                                # "k02u": in cuts 0 and 2
	var c := str(look.get("cut", 0))
	for i in range(1, b.length()):
		if not b[i] in "012": break
		if b[i] == c: return true
	return false
func lit() -> float: return (LIGHT.get(fam, 0.0) + (0.45 if elem != "-" else 0.0)) * (1.0 + 2.0 * flare) * (0.9 + 0.1 * sin(_t * 9.0) * sin(_t * 23.0))
func tip() -> Vector3:
	if CHAINS.has(fam): return global_transform * (rig.at(CHAINS[fam][0][-1]) as Transform3D * Vector3(0, CHAINS[fam][3] * 0.6, 0))
	return global_transform * (TIP.get(fam, Vector3.ZERO) as Vector3)

func pose(dt: float) -> void:
	_t += dt; flare = move_toward(flare, 0.0, dt * 3.0); var r := rig; r.rest()
	for b: String in r.names:                                       # ornaments: bones g1 g2 g3 and those that hang on a moving part, o1u h2 ..: small as dust below their grade
		if b[0] in "goh" and b.length() > 1 and b[1] in "123": r.size(b, Vector3.ONE if grade >= int(b[1]) else Vector3.ONE * 0.0001)
		elif b[0] == "k" and b[1] in "012" and not _of_cut(b): r.size(b, Vector3.ONE * 0.0001)
	if CHAINS.has(fam): _chain(dt)
	match fam:
		"bow", "longbow":
			var h: Array = HALF[fam]; var l: float = h[0]; var z0: float = h[1]; var bend := 0.03 + 0.44 * draw; r.turn("limbu", Vector3(bend, 0, 0)); r.turn("limbd", Vector3(-bend, 0, 0)); r.turn("limbu2", Vector3(bend * 0.6, 0, 0)); r.turn("limbd2", Vector3(-bend * 0.6, 0, 0))
			r.pose(0.0, 0.0); var nock := Vector3(0, LIE.y, z0 + 0.012 + 0.42 * draw)
			for s: String in ["u", "d"]:                                  # the string goes from the horn, wherever that is now, to the nock
				var tb: Transform3D = r.at("limb%s2" % s); var y := l if s == "u" else -l; var t: Vector3 = tb * (Vector3(0, y, z0) - (r.joint[r.names["limb%s2" % s]] as Vector3)); var d := nock - t
				r.shift("s" + s, t - Vector3(0, y, z0)); r.turn_to("s" + s, Quaternion(Vector3(0, -signf(y), 0), d.normalized())); r.size("s" + s, Vector3(1, d.length() / l, 1))
			var side := Quaternion(Vector3.UP, atan2(LIE.x, nock.z)); r.shift("arrow", nock - side * Vector3(0, 0, z0) if carry == Transform3D() else carry.origin); r.turn_to("arrow", side if carry == Transform3D() else carry.basis.get_rotation_quaternion()); r.size("arrow", Vector3.ONE if loaded else Vector3.ONE * 0.001)
		"crossbow", "repeater":
			var x: Array = SPAN[fam]; var b := cock * (0.30 if fam == "crossbow" else 0.22); r.turn("limbr", Vector3(0, -b, 0)); r.turn("limbl", Vector3(0, b, 0)); r.turn("lever", Vector3(-1.05 * pump, 0, 0)); r.pose(0.0, 0.0)
			for s: String in ["r", "l"]:
				var sg := 1.0 if s == "r" else -1.0; var tb: Transform3D = r.at("limb" + s); var home := Vector3(sg * x[0], x[1], x[2]); var t: Vector3 = tb * (home - (r.joint[r.names["limb" + s]] as Vector3)); var d := Vector3(0, x[1], lerpf(x[3], x[4], cock)) - t
				r.shift("s" + s, t - home); r.turn_to("s" + s, Quaternion(Vector3(-sg, 0, 0), d.normalized())); r.size("s" + s, Vector3(d.length() / x[0], 1, 1))
			r.size("arrow", Vector3.ONE if loaded and cock > 0.9 else Vector3.ONE * 0.001)
		"chakram": r.size("all", Vector3.ONE if loaded else Vector3.ONE * 0.001); r.turn("spin", Vector3(spin, 0, 0))
		"orb":                                                          # hoops and moons go round, the shell breathes
			_o1 = fmod(_o1 + dt * (0.8 + 5.0 * flare + spin), TAU); _o2 = fmod(_o2 + dt * (1.3 + 7.0 * flare + spin), TAU); r.turn("ra", Vector3(0.35, 0, 0.42)); r.turn("ra", Vector3(0, _o1, 0)); r.turn("rb", Vector3(-0.55, 0, -0.75)); r.turn("rb", Vector3(0, -_o2, 0)); r.turn("k0", Vector3(0, -0.4 * _o1, 0)); r.turn("k2", Vector3(0.05 * sin(_t), 0.25 * sin(_t * 0.7), 0))
			var out := 0.010 + 0.006 * sin(_t * 1.7) + 0.045 * flare
			for i in 5: var b: String = "k1" + "abcde"[i]; r.shift(b, (r.joint[r.names[b]] as Vector3).normalized() * (out + 0.004 * sin(_t * 2.3 + i * 1.9))); r.turn(b, Vector3(0.10 * sin(_t + i), 0.12 * sin(_t * 0.8 + i * 2.0), 0))
			r.turn("all", Vector3(0, 0.25 * _t if false else 0.0, 0))
		"icon": r.turn("k0r", Vector3(0, 0.95 - 1.25 * open, 0)); r.turn("k0l", Vector3(0, -0.95 + 1.25 * open, 0))
		"knives": r.size("all", Vector3.ONE if loaded else Vector3.ONE * 0.001)
		"tome":
			var shut := 1.0 - open; r.turn("right", Vector3(0, 0, 0.12 + 1.40 * shut)); r.turn("left", Vector3(0, 0, -0.12 - 1.40 * shut)); var f := smoothstep(0.55, 1.0, fmod(_t * 0.45, 1.0))
			r.turn("page", Vector3(0, 0, 0.14 + 2.80 * f)); r.turn("page2", Vector3(0, 0, 0.5 * sin(PI * f))); r.size("page", Vector3.ONE if open > 0.6 else Vector3.ONE * 0.001)
		"skulls":
			for i in 2:
				var b: String = "ab"[i]; r.shift(b, Vector3([-1.0, 1.0][i] * wide + 0.010 * sin(_t * 1.3 + i * 2.0), 0.018 * sin(_t * 1.9 + i * 2.4), 0)); r.turn(b, Vector3(0.08 * sin(_t * 0.9 + i), 0.22 * sin(_t * 0.6 + i * 3.0) + [-0.22, 0.22][i], 0.10 * sin(_t * 1.1 + i))); r.turn("j" + b, Vector3(0.06 + 0.24 * absf(sin(_t * 6.0 + i * 1.3)) * maxf(0.0, sin(_t * 0.9 + i * 2.6)) + 0.5 * flare, 0, 0))
		"bell": clap = move_toward(clap, 0.0, dt * 1.4); r.turn("clap", Vector3(0.0, 0, 0.42 * sin(_t * 24.0) * clap))
	r.pose(dt, 0.0); for o in _odds: o.pose(dt)
	_glow.pose(dt); if _notch: _notch.show_(roundi(gauge * 5.0), dt)

func _chain(dt: float) -> void:                                 # a rope of a few points that hangs, swings and pulls; then every piece looks at the next point
	var c: Array = CHAINS[fam]; var names: Array = c[0]; var n := names.size(); var a: Vector3 = c[1]; if not is_inside_tree(): return
	var to: Transform3D = global_transform if frame == null else frame.global_transform.affine_inverse() * global_transform; var k := to.basis.get_scale().y; var root := to * a
	var len_ := []; for i in n: len_.append((c[2] if i < n - 1 else c[3]) * k)
	if _p.size() != n + 1 or calm or _p[n].distance_to(root) > 0.75:
		_p.resize(n + 1); _p[0] = root; for i in n: _p[i + 1] = _p[i] + down * len_[i]
		_o = _p.duplicate()
	var steps := clampi(ceili(dt / 0.010), 1, 5); var h := dt / steps; var first := _p[0]
	for s in steps:
		_p[0] = first.lerp(root, float(s + 1) / steps)
		for i in range(1, n + 1): var v := (_p[i] - _o[i]) * (1.0 - (1.4 if i == n else 2.4) * h); _o[i] = _p[i]; _p[i] += v + (down + Vector3(0.02 * sin(_t * 1.1), 0, 0.02 * sin(_t * 0.8))) * 13.0 * h * h
		for j in 5:
			for i in n:
				var d := _p[i + 1] - _p[i]; var l := d.length()
				if l < 0.0001: continue
				var off: Vector3 = d * ((l - len_[i]) / l); var share: float = 0.0 if i == 0 else (0.80 if i == n - 1 else 0.5); _p[i] += off * share; _p[i + 1] -= off * (1.0 - share)
	var inv := to.basis.orthonormalized().inverse(); var sum := Quaternion.IDENTITY
	for i in n:
		var d := sum.inverse() * (inv * (_p[i + 1] - _p[i]).normalized()); var q := Quaternion(Vector3.UP, d) if d.y > -0.9995 else Quaternion(Vector3.RIGHT, PI); rig.turn_to(names[i], q); sum = sum * q
