extends Node3D
## Everything the smith's room has of its own, in one node: the middle of the far wall, +z into the room. side 1: the wall for the weapons is on the left (x < 0), -1: on the right.
##   setup(side, half the width of the room)      hang([id, id, id], hook -> takes(i) what is sold)      tick(dt, eye)      warm(k) the fire flares up because somebody kneels      smith   spots(side, half) where things are, also without pictures
const Look := preload("res://dark/look.gd")
const Glow := preload("res://dark/things/glow.gd")
const Mesh_ := preload("res://dark/arms/mesh.gd")
const Prop := preload("res://dark/things/prop.gd")
const Smith := preload("res://dark/things/smith.gd")
const FIRE := Color(1.0, 0.37, 0.085)
const TALL := 1.42                                              # a weapon on the wall is as high as this, or as wide as WIDE
const WIDE := 0.86
var smith: Smith
var fx: Node
var _light: Node
var _t := 0.0; var _warm := 0.0; var _was := 0.0; var _spit := 0.0; var _all := []; var _fire: MeshInstance3D; var _coal: ShaderMaterial; var _flames: Node3D; var _lung: Node3D; var _lamps := {}; var _arms: Array = [null, null, null]; var _side := 1.0; var _half := 9.0

static func spots(side: float, half: float) -> Dictionary:
	var o := {"smith": Vector3(1.75 * side, 0, 3.55), "turn": -0.30 * side, "kneel": Vector3(-0.35 * side, 0, 2.75), "bellows": Vector3(3.72 * side, 0, 1.15), "tools": Vector3(-4.1 * side, 0, 0.12), "rack": Vector3((0.42 - half) * side, 0, 6.6), "hooks": []}
	for i in 3: o.hooks.append(Vector3((0.76 - half) * side, 1.62, 6.6 + (i - 1) * 1.36))
	return o
func _mesh(id: String, p: Vector3, turn := 0.0, moss := 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = Mesh_.mesh("things/smith_" + id); m.material_override = Look.shader("things/thing"); m.material_override.set_shader_parameter("moss", moss); m.position = p; m.rotation.y = turn; m.scale = Vector3.ONE * (2.0 if id in ["furnace", "rack"] else 1.0); add_child(m); return m      # these two are baked at half their size
func setup(side: float, half: float) -> void:
	_side = side; _half = half; var s := spots(side, half)
	_fire = _mesh("furnace", Vector3(0, 0, -0.02)); _coal = _fire.material_override
	_flames = Prop.flames([[Vector3(-0.42, 0.14, 0.92), 0.62, 0.95, 26.0, 0.0], [Vector3(0.36, 0.16, 0.84), 0.70, 1.12, 26.0, 0.0], [Vector3(0.0, 0.10, 1.10), 0.78, 0.80, 26.0, 0.0]]); add_child(_flames); _flames.position.y = 0.86
	_mesh("tools", s.tools); _mesh("rack", s.rack, PI / 2 * side); var b := _mesh("bellows", s.bellows, 0.0 if side > 0 else PI); _lung = _mesh("lung", s.bellows + Vector3(0, 0.82, 0), b.rotation.y)
	smith = Smith.new(); var turn := Basis(Vector3.UP, s.turn); smith.home = Transform3D(turn, s.smith); smith.fire = Transform3D(Basis(Vector3.UP, PI + 0.42 * side), Vector3(0.95 * side, 0, 2.62)); add_child(smith)
	_mesh("anvil", s.smith + turn * Vector3(0.02, 0, 1.0), s.turn); smith.struck.connect(_struck)
func lit(l: Node) -> void:                                       # the lamps: once the room is entered
	_light = l; var s := spots(_side, _half)
	_lamps.fire = [Glow.lamp(l, global_transform * Vector3(0, 1.55, 2.25), FIRE, 11.0, 13.0, 0.5, true, true), 11.0]; _lamps.hood = [Glow.lamp(l, global_transform * Vector3(-0.2 * _side, 3.9, 3.4), Color(1.0, 0.36, 0.09), 2.6, 6.0, 0.5, false), 2.6]
	_lamps.iron = [Glow.lamp(l, global_transform * (s.smith + Vector3(0, 1.25, 1.15)), Color(1.0, 0.50, 0.16), 2.0, 3.0, 0.2, false), 2.0]
func hang(ids: Array) -> void:
	var s := spots(_side, _half); var C := preload("res://game/gear.gd").COLOUR
	for i in mini(3, ids.size()):
		var n: Node3D = load("res://dark/hands/arm.gd").new(); var h := Node3D.new(); add_child(h); h.position = s.hooks[i]; h.rotation.y = PI / 2 * _side; h.add_child(n); n.setup(ids[i], 0, false); if "loaded" in n and "bow" in n.fam: n.loaded = false
		n.pose(0.0); _fit(n, h); _arms[i] = h
		var c: Color = C[clampi(int(str(ids[i]).get_slice(":", 3)), 0, 4)].srgb_to_linear(); var k: float = [7.0, 6.2, 5.4, 5.4, 6.2][clampi(int(str(ids[i]).get_slice(":", 3)), 0, 4)]
		_lamps["w%d" % i] = [Glow.lamp(_light, global_transform * (s.hooks[i] + Vector3(0.80 * _side, 0.62, 0.0)), Color(1.0, 0.78, 0.52).lerp(c / maxf(0.05, c.get_luminance()) * 0.55, 0.78), k, 2.7, 0.15, false), k]
static func _fit(n: Node3D, h: Node3D) -> void:                   # to the size of its place, its middle on the hook, its broad side to the room
	var box := AABB(); var first := true
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		if m.mesh == null or not m.visible: continue
		var t: Transform3D = m.transform; var up: Node = m.get_parent()
		while up != n: t = up.transform * t; up = up.get_parent()
		var a: AABB = t * m.mesh.get_aabb(); box = a if first else box.merge(a); first = false
	if first: return
	var turn := Basis(Vector3.UP, PI / 2) if box.size.z > box.size.x * 1.25 else Basis(); var q := Transform3D(turn, Vector3.ZERO) * box
	if n.fam == "tome": turn = Basis(Vector3.RIGHT, 1.15) * turn; q = Transform3D(turn, Vector3.ZERO) * box      # what lies flat (an open book) shows its face
	var k := clampf(minf(TALL / maxf(q.size.y, 0.1), WIDE / maxf(q.size.x, 0.1)), 0.5, 2.3) * (1.2 if n.fam == "lantern" else 1.0); var tilt := Basis(Vector3(0, 0, 1), 0.20 if q.size.y > q.size.x * 2.0 else 0.0)
	n.transform = Transform3D(tilt * turn, -(tilt * (q.get_center() * Vector3(0.15 if "bow" in n.fam and n.fam != "crossbow" else 1.0, 1.0 if n.fam != "lantern" else 1.25, 0)))); h.scale = Vector3.ONE * k; h.position += h.basis.orthonormalized().z * maxf(0.0, -q.position.z * k - 0.20)
func sold(i: int) -> void:
	if _arms[i]: _arms[i].queue_free(); _arms[i] = null
	if _lamps.has("w%d" % i): Glow.power(_light, _lamps["w%d" % i][0], 0.0); _lamps.erase("w%d" % i)
func warm() -> void: _warm = 1.0
func _struck(p: Vector3, _k: float) -> void:
	if fx == null or not is_instance_valid(fx): return
	fx.throw("spark", p, 18, Vector3.UP * 2.0 + global_basis.z * 0.9, 2.8, 0.042, 0.6); fx.throw("spark", p, 10, Vector3.UP * 0.4, 4.2, 0.032, 0.35); fx.throw("star", p, 1, Vector3.ZERO, 0.0, 0.34, 0.12)
func _process(dt: float) -> void: tick(dt)
func tick(dt: float) -> void:
	_t += dt; _warm = maxf(0.0, _warm - dt * 0.45); var b: float = smith.breath + 0.8 * smoothstep(0.0, 0.6, _warm); _was = lerpf(_was, b, minf(1.0, dt * 6.0)); var slow := 0.5 + 0.5 * sin(_t * 0.85)      # it breathes even when nobody blows
	_coal.set_shader_parameter("heat", 0.62 + 0.18 * slow + 0.50 * _was); _flames.scale = Vector3(1.0, 0.86 + 0.12 * slow + 0.42 * _was, 1.0); _lung.scale.y = clampf(1.0 - 0.72 * smith.breath, 0.25, 1.0)
	for h: Variant in _arms: if h != null: h.get_child(0).pose(dt)
	if _light == null: return
	Glow.power(_light, _lamps.fire[0], _lamps.fire[1] * (0.78 + 0.16 * slow + 0.30 * _was)); Glow.power(_light, _lamps.hood[0], _lamps.hood[1] * (0.7 + 0.3 * slow + 0.6 * _was)); Glow.move(_light, _lamps.iron[0], smith.iron() + Vector3.UP * 0.3); Glow.power(_light, _lamps.iron[0], 0.5 + 2.6 * smith.hot + 3.0 * smith._jar)
	_spit -= dt
	if _spit <= 0.0 and fx != null and is_instance_valid(fx): _spit = randf_range(0.10, 0.35) / (1.0 + 2.0 * _was); fx.throw("ember", global_transform * Vector3(randf_range(-0.7, 0.7), 1.25, 1.35), 1 + int(3.0 * _was), Vector3(0, 1.3, 0.55), 0.35, 0.036, 1.7)
