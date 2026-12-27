extends Node3D
## What a monster has let fall: the thing itself a hand above the floor, a beam of the colour of how rare it is, a lamp, and a hum near by (sound/sound.gd reads the group "drops").
##   make(id) -> Node3D standing on the floor      piece(id) -> Node3D only the thing, about its own middle (the wall of the forge may use it)      fly(from) it comes out of a body in an arc
##   act("near", 0..1) its card shows      take() it goes to the hand, then frees itself      rare 0..4
const Shape := preload("res://dark/magic/shape.gd")
const Glow := preload("res://dark/things/glow.gd")
## light of the five, linear; how high the beam stands, how wide, how strong it and its lamp are
const LIGHT := [Color(0.50, 0.48, 0.40), Color(0.12, 0.80, 0.16), Color(0.04, 0.24, 1.0), Color(0.80, 0.07, 1.0), Color(1.0, 0.20, 0.02)]
const HIGH := [1.0, 1.7, 2.5, 3.4, 6.0]
const WIDE := [0.42, 0.50, 0.58, 0.68, 1.05]
const BEAM := [0.6, 0.85, 1.1, 1.7, 2.0]
const LAMP := [1.0, 1.7, 2.4, 3.2, 6.0]
const HOVER := 0.50
static var _quad: ArrayMesh
var rare := 0
var id := ""
var _up: Node3D; var _thing: Node3D; var _beam: ShaderMaterial; var _ring: ShaderMaterial
var _t := 0.0; var _on := 0.0; var _near := 0.0; var _want := 0.0; var _go := -1.0; var _air := -1.0; var _from := Vector3.ZERO; var _way := 1.0
var _l: Node; var _id := 0; var _fx: Node; var _leave := 0.0

static func make(id_: String) -> Node3D: var n: Node3D = load("res://dark/things/drop.gd").new(); n._build(id_); return n
static func rarity(id_: String) -> int: var s := id_.split(":"); return clampi(int(s[3]), 0, 4) if s.size() > 3 else 0
static func piece(id_: String) -> Node3D:
	var home := Node3D.new(); var s := id_.split(":"); var n: Node3D = null
	if s[0] == "w":
		n = load("res://dark/hands/arm.gd").new(); home.add_child(n); n.setup(id_, 0, false); var tip: Vector3 = n.TIP.get(n.fam, Vector3(0, 0.4, 0)) if "TIP" in n else Vector3(0, 0.4, 0)
		var tall: float = tip.y if absf(tip.y) > 0.1 else 0.0; var turn := Basis(Vector3(0, 0, 1), 0.62) if tall > 0.2 else Basis(Vector3(1, 0, 0), 0.25); n.transform = Transform3D(turn, turn * Vector3(0, -tall * 0.42, 0)); var k := clampf(0.95 / maxf(tall, 0.5), 0.72, 1.35); home.scale = Vector3.ONE * k; return home
	for f: String in ["res://dark/heroes/armour.gd", "res://dark/armour/armour.gd", "res://dark/heroes/worn.gd"]:      # ARMOUR's pieces
		if FileAccess.file_exists(f): var g: GDScript = load(f); if g and g.has_method("piece"): n = g.piece(id_); break
	if n == null: n = Shape.body("things/relic", Color(LIGHT[rarity(id_)]).darkened(0.3)); n.position.y = -0.35; n.scale = Vector3.ONE * 0.8      # a plain bundle
	home.add_child(n); return home

func _build(id_: String) -> void:
	id = id_; rare = rarity(id_); _t = randf() * 9.0; add_to_group("drops"); var c: Color = LIGHT[rare]; _up = Node3D.new(); add_child(_up); _thing = piece(id_); _up.add_child(_thing); _up.position.y = HOVER
	_fine(_lod)                                                     # six of them may lie about in a fight
	if _quad == null:
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, 0, 0), Vector3(1, 0, 0), Vector3(1, 1, 0), Vector3(-1, 0, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)]); a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]); _quad = ArrayMesh.new(); _quad.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var b := MeshInstance3D.new(); b.mesh = _quad; _beam = Shape.Look.shader("things/beam"); _beam.render_priority = 6; b.material_override = _beam; b.custom_aabb = AABB(Vector3(-1, 0, -1), Vector3(2, HIGH[rare], 2)); add_child(b)
	for q: Array in [["tint", Vector3(c.r, c.g, c.b)], ["high", HIGH[rare]], ["wide", WIDE[rare]], ["rays", 1.0 if rare == 4 else 0.35 if rare == 3 else 0.0], ["seed", randf() * 20.0], ["a", 0.0]]: _beam.set_shader_parameter(q[0], q[1])
	var r := Shape.rise(5, Shape.outline("ring", 0.24 + 0.04 * rare), 0.10 + 0.05 * rare); _ring = r.material_override; _ring.set_shader_parameter("tint", c); _ring.set_shader_parameter("a", 0.0); add_child(r)
func _ready() -> void: _l = Glow.of(self); _id = Glow.lamp(_l, global_transform * Vector3(0, 0.75, 0), LIGHT[rare], 0.01, 2.4 + 0.7 * rare, 0.25, false); _fx = get_tree().get_first_node_in_group("fx")
func _exit_tree() -> void: Glow.remove(_l, _id)
func fly(from: Vector3) -> void: _from = from; _air = 0.0; _way = clampf(from.distance_to(position) * 0.16, 0.42, 0.8); _up.position = to_local(from) if is_inside_tree() else Vector3.UP
func _fine(k: float) -> void: for g: GeometryInstance3D in _thing.find_children("*", "GeometryInstance3D", true, false): g.lod_bias = k
var _lod := 0.5; var _look := 0
func act(what: String, k: float) -> void: if what == "near": _want = k
func take() -> void: if _go < 0.0: _go = 0.0; remove_from_group("drops")
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_look -= 1
	if _look < 0:                                                  # before one's feet it is as fine as it is, from four metres on coarse
		_look = 7; var cam := get_viewport().get_camera_3d() if is_inside_tree() else null; var k := 0.5 if cam == null else 8.0 if cam.global_position.distance_to(global_position) < (3.4 if _lod < 1.0 else 3.9) else 0.5
		if k != _lod: _lod = k; _fine(k)
	_t += dt; _near = move_toward(_near, _want, dt * 5.0); var w: Node3D = _thing.get_child(0); if w.has_method("pose"): w.pose(dt)
	_up.rotation.y = wrapf(_up.rotation.y + dt * (0.7 + 0.5 * _near), -PI, PI)
	if _air >= 0.0:
		_air += dt / _way; var k := minf(_air, 1.0); var a := to_local(_from); _up.position = a.lerp(Vector3(0, HOVER, 0), k) + Vector3.UP * sin(k * PI) * 0.7; _up.rotation.x = (1.0 - k) * 5.0
		if _air < 1.0: return
		_air = -1.0; _up.rotation.x = 0.0
	_on = move_toward(_on, 1.0, dt * (1.6 if rare < 4 else 0.9)); var on := smoothstep(0.0, 1.0, _on); var beat := 1.0 + (0.10 + 0.05 * rare) * sin(_t * (1.6 + 0.3 * rare))
	if _go < 0.0: _up.position = Vector3(0, HOVER + 0.04 * sin(_t * 1.5) + 0.10 * _near, 0)
	else:                                                          # to the hand
		_go += dt * 3.6; var cam := get_viewport().get_camera_3d(); var to := to_local(cam.global_transform * Vector3(0.15, -0.45, -0.5)) if cam else Vector3.UP; _up.position = _up.position.lerp(to, clampf(_go, 0.0, 1.0)); _up.scale = Vector3.ONE * maxf(0.01, 1.0 - _go * 0.9); on *= maxf(0.0, 1.0 - _go)
		if _go >= 1.0: queue_free(); return
	_beam.set_shader_parameter("a", BEAM[rare] * on * beat * (1.0 - 0.55 * _near)); _beam.set_shader_parameter("high", HIGH[rare] * (0.3 + 0.7 * on)); _ring.set_shader_parameter("a", (2.2 + 1.6 * _near) * on)
	var eye := get_viewport().get_camera_3d(); if eye: var d := eye.global_position - global_position; d.y = 0.0; Glow.move(_l, _id, global_position + d.normalized() * 0.55 + Vector3.UP * 1.05)      # between the eye and the thing, so that one sees what it is
	Glow.power(_l, _id, LAMP[rare] * on * beat * (1.0 + 0.3 * _near) * (1.0 + 2.0 * maxf(0.0, _go))); _leave -= dt
	if _leave <= 0.0 and rare >= 3 and _fx and is_instance_valid(_fx): _leave = 0.30 if rare == 3 else 0.10; var a := randf() * TAU; _fx.throw("ember" if rare == 4 else "life", global_position + Vector3(cos(a) * 0.3, 0.1, sin(a) * 0.3), 1, Vector3.UP * 0.9, 0.08, 0.025, 1.4)
