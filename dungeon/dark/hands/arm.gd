extends Node3D
## One weapon, the same picture in one's own hands and in a friend's. Grip at the origin, along +y; what shoots points along -z. Same calls as art/arm.gd:
##   setup(id, who, near)   id "w:<family>:<element or ->:<grade 0..3>" as in game/items.gd, or "shield:<grade>"
##   draw 0..1  string pulled   loaded  an arrow lies on it   open 0..1  the book   clap  the bell rings   cock 0..1 the crossbow is spanned (1 = ready)   pose(dt) every frame
##   tip() where its magic leaves, in the world   colour() of its glow (linear)   lit() how much light it gives   flare  0..1 brighter for a moment (falls by itself)   charge 0..1 the arrow glows
const Rig := preload("res://dark/hands/rig.gd")
const Look := preload("res://dark/heroes/looks.gd")
const Glow := preload("res://dark/hands/glow.gd")
const ELEMENTS := ["-", "fire", "frost", "spark", "rot"]
const LEFT := ["bow", "longbow", "tome"]                        # these lie in the left hand
const COLOUR := {"fire": Vector3(1.0, 0.34, 0.06), "frost": Vector3(0.30, 0.72, 1.0), "spark": Vector3(0.62, 0.55, 1.0), "rot": Vector3(0.27, 0.36, 0.15)}
## what glows when it has no element: by family, else embers
const OWN := {"wand": Vector3(0.16, 0.50, 1.0), "staff": Vector3(0.16, 0.50, 1.0), "tome": Vector3(0.30, 0.55, 1.0), "skulls": Vector3(0.20, 0.60, 1.0), "censer": Vector3(1.0, 0.45, 0.10), "candlestick": Vector3(1.0, 0.55, 0.16), "bell": Vector3(1.0, 0.70, 0.25), "beads": Vector3(1.0, 0.72, 0.30), "bow": Vector3(0.45, 1.0, 0.25), "longbow": Vector3(0.45, 1.0, 0.25), "crossbow": Vector3(1.0, 0.45, 0.12), "knives": Vector3(0.45, 1.0, 0.25)}
const LIGHT := {"wand": 1.0, "staff": 1.3, "tome": 1.0, "skulls": 0.8, "censer": 1.0, "candlestick": 1.3, "beads": 0.35}      # what shines by itself, even without an element
## chains: [bone of each link, ...], where it begins, how long each piece is (made along +y), how heavy the end is
const CHAINS := {"flail": [["c1", "c2", "c3", "ball"], Vector3(0, 0.36, 0), 0.080, 0.075], "censer": [["c1", "c2", "c3", "ball"], Vector3(0, 0.15, -0.075), 0.085, 0.10], "beads": [["c1", "c2", "c3", "c4"], Vector3(0, -0.046, -0.036), 0.085, 0.060]}
const TIP := {"sword": Vector3(0, 0.93, 0), "mace": Vector3(0, 0.55, 0), "spear": Vector3(0, 1.45, 0), "wand": Vector3(0, 0.40, -0.02), "staff": Vector3(0, 0.80, 0), "candlestick": Vector3(0, 0.86, 0), "bell": Vector3(0, 0.30, 0), "bow": Vector3(0, 0.03, -0.35), "longbow": Vector3(0, 0.03, -0.40), "crossbow": Vector3(0, 0.05, -0.50), "tome": Vector3(0, 0.12, -0.10), "skulls": Vector3(0, 0.02, -0.12), "knives": Vector3(0, 0.22, 0), "shield": Vector3(0, 0, -0.12)}
const WHOSE := {"bow": "ranger", "crossbow": "ranger", "knives": "ranger", "longbow": "ranger", "wand": "mage", "staff": "mage", "tome": "mage", "skulls": "mage", "censer": "cleric", "bell": "cleric", "candlestick": "cleric", "beads": "cleric"}
const HALF := {"bow": [0.46, 0.125], "longbow": [0.72, 0.135]}      # the string: from the middle to its end, how far behind the grip it lies at rest
var fam := "sword"; var elem := "-"; var grade := 0
var mat: ShaderMaterial
var rig: RefCounted
var draw := 0.0; var loaded := true; var open := 1.0; var clap := 0.0; var cock := 1.0; var flare := 0.0
var charge := 0.0                                               # 0..1 a great arrow lies on the string: it glows
var wide := 0.0                                                 # how much further apart the two skulls float
var calm := false                                               # the chain hangs still (sheets)
var frame: Node3D                                               # the chain swings in the space of this node; null = the world
var down := Vector3.DOWN                                        # there
var _near := false
var _t := randf() * 9.0
var _p := PackedVector3Array(); var _o := PackedVector3Array()
var _glow: Node3D
var gauge := 0.0                                                # 0..1 the notches in a shield's rim (notches.gd)
var _notch: MeshInstance3D

static func parse(id: String) -> Array:                          # [family, element, grade]
	var s := id.split(":")
	if s[0] == "shield": return ["shield", "-", clampi(int(s[1]) if s.size() > 1 else 0, 0, 3)]
	return [s[1], s[2], clampi(int(s[3]), 0, 3)] if s.size() == 4 else ["sword", "-", 0]
func setup(id: String, _who: int, near := false) -> void:
	var a := parse(id); fam = a[0]; elem = a[1] if a[1] in ELEMENTS else "-"; grade = a[2]; _near = near; mat = Look.material("arms", near); mat.set_shader_parameter("dye", (Look.DYE[WHOSE.get(fam, "knight")] as Array).map(func(c: Vector3) -> Vector3: return c * (0.62 if fam != "spear" else 0.34))); if not FileAccess.file_exists("res://dark/hands/mesh/w_%s.json" % fam): fam = "sword"
	mat.set_shader_parameter("grade", grade); if fam == "tome": mat.set_shader_parameter("who", 5)
	mat.set_shader_parameter("grade", grade); mat.set_shader_parameter("elem", ELEMENTS.find(elem)); mat.set_shader_parameter("spell", colour()); mat.set_shader_parameter("eyes", colour()); mat.set_shader_parameter("calm", 0.2 if near else 0.4)
	mat.set_shader_parameter("steel", [Vector3(0.40, 0.42, 0.44), Vector3(0.60, 0.70, 0.84), Vector3(0.70, 0.78, 0.90), Vector3(0.30, 0.33, 0.44)][grade]); if elem == "-" and grade == 0: mat.set_shader_parameter("lit", 0.8)
	rig = Rig.new("hands/w_" + fam, mat, 0 if near else 1); var m := MeshInstance3D.new(); m.mesh = rig.mesh; m.material_override = mat; m.custom_aabb = AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)); add_child(m)
	_glow = Glow.new(); add_child(_glow); _glow.setup(self, near)
	if a[0] == "shield": _notch = preload("res://dark/hands/notches.gd").new(); add_child(_notch); _notch.setup(near)
	pose(0.016)
func colour() -> Vector3: return COLOUR.get(elem, OWN.get(fam, Look.SPELL.knight))
func lit() -> float: return (LIGHT.get(fam, 0.0) + (0.45 if elem != "-" else 0.0)) * (1.0 + 2.0 * flare) * (0.9 + 0.1 * sin(_t * 9.0) * sin(_t * 23.0))
func tip() -> Vector3:
	if CHAINS.has(fam): return global_transform * (rig.at(CHAINS[fam][0][-1]) as Transform3D * Vector3(0, CHAINS[fam][3] * 0.6, 0))
	return global_transform * (TIP.get(fam, Vector3.ZERO) as Vector3)

func pose(dt: float) -> void:
	_t += dt; flare = move_toward(flare, 0.0, dt * 3.0); var r := rig; r.rest()
	for b: String in r.names:                                       # ornaments: bones g1 g2 g3 and those that hang on a moving part, o1u h2 ..: small as dust below their grade
		if b[0] in "goh" and b.length() > 1 and b[1] in "123": r.size(b, Vector3.ONE if grade >= int(b[1]) else Vector3.ONE * 0.0001)
	if CHAINS.has(fam): _chain(dt)
	match fam:
		"bow", "longbow":
			var h: Array = HALF[fam]; var l: float = h[0]; var z0: float = h[1]; var bend := 0.03 + 0.34 * draw; r.turn("limbu", Vector3(bend, 0, 0)); r.turn("limbd", Vector3(-bend, 0, 0)); r.turn("limbu2", Vector3(bend * 0.6, 0, 0)); r.turn("limbd2", Vector3(-bend * 0.6, 0, 0))
			r.pose(0.0, 0.0); var nock := Vector3(0, 0, z0 + 0.012 + 0.42 * draw)
			for s: String in ["u", "d"]:                                  # the string goes from the horn, wherever that is now, to the nock
				var tb: Transform3D = r.at("limb%s2" % s); var y := l if s == "u" else -l; var t: Vector3 = tb * (Vector3(0, y, z0) - (r.joint[r.names["limb%s2" % s]] as Vector3)); var d := nock - t
				r.shift("s" + s, t - Vector3(0, y, z0)); r.turn_to("s" + s, Quaternion(Vector3(0, -signf(y), 0), d.normalized())); r.size("s" + s, Vector3(1, d.length() / l, 1))
			r.shift("arrow", Vector3(0, 0, nock.z - z0)); r.size("arrow", Vector3.ONE if loaded else Vector3.ONE * 0.001)
		"crossbow":
			var b := cock * 0.30; r.turn("limbr", Vector3(0, -b, 0)); r.turn("limbl", Vector3(0, b, 0)); r.pose(0.0, 0.0)
			for s: String in ["r", "l"]:
				var sg := 1.0 if s == "r" else -1.0; var tb: Transform3D = r.at("limb" + s); var home := Vector3(sg * 0.24, 0.052, -0.300); var t: Vector3 = tb * (home - (r.joint[r.names["limb" + s]] as Vector3)); var d := Vector3(0, 0.052, lerpf(-0.285, -0.085, cock)) - t
				r.shift("s" + s, t - home); r.turn_to("s" + s, Quaternion(Vector3(-sg, 0, 0), d.normalized())); r.size("s" + s, Vector3(d.length() / 0.24, 1, 1))
			r.size("arrow", Vector3.ONE if loaded and cock > 0.9 else Vector3.ONE * 0.001)
		"knives": r.size("all", Vector3.ONE if loaded else Vector3.ONE * 0.001)
		"tome":
			var shut := 1.0 - open; r.turn("right", Vector3(0, 0, 0.12 + 1.40 * shut)); r.turn("left", Vector3(0, 0, -0.12 - 1.40 * shut)); var f := smoothstep(0.55, 1.0, fmod(_t * 0.45, 1.0))
			r.turn("page", Vector3(0, 0, 0.14 + 2.80 * f)); r.turn("page2", Vector3(0, 0, 0.5 * sin(PI * f))); r.size("page", Vector3.ONE if open > 0.6 else Vector3.ONE * 0.001)
		"skulls":
			for i in 2:
				var b: String = "ab"[i]; r.shift(b, Vector3([-1.0, 1.0][i] * wide + 0.010 * sin(_t * 1.3 + i * 2.0), 0.018 * sin(_t * 1.9 + i * 2.4), 0)); r.turn(b, Vector3(0.08 * sin(_t * 0.9 + i), 0.22 * sin(_t * 0.6 + i * 3.0) + [-0.22, 0.22][i], 0.10 * sin(_t * 1.1 + i))); r.turn("j" + b, Vector3(0.06 + 0.24 * absf(sin(_t * 6.0 + i * 1.3)) * maxf(0.0, sin(_t * 0.9 + i * 2.6)) + 0.5 * flare, 0, 0))
		"bell": clap = move_toward(clap, 0.0, dt * 1.4); r.turn("clap", Vector3(0.0, 0, 0.42 * sin(_t * 24.0) * clap))
	r.pose(dt, 0.0); _glow.pose(dt); if _notch: _notch.show_(roundi(gauge * 5.0), dt)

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
