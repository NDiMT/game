extends Node3D
## What is found and lies there: a small stand of gold with a lit window in it, and a light of the colour of how rare it is, seen across the room.
##   make({"slot": "skill" | "item" | "weapon" | "gold" | "life", "rare": 0..3}) -> Node3D, 1 m high, facing +z      act("lift", 0..1) it can be taken now      take() it goes: rises, then frees itself
const Shape := preload("res://dark/magic/shape.gd")
const Glow := preload("res://dark/things/glow.gd")
const PAYS := ["skill", "item", "weapon", "gold", "life"]
const RARE := [Color(0.62, 0.66, 0.70), Color(0.16, 0.80, 0.20), Color(0.12, 0.40, 1.0), Color(0.95, 0.08, 1.0), Color(1.0, 0.20, 0.02)]      # the five of game/gear.gd
static var _pic: Texture2D
var _mat: ShaderMaterial; var _beam: ShaderMaterial; var _up: Node3D
var _c := Color.WHITE; var _t := 0.0; var _near := 0.0; var _want := 0.0; var _go := -1.0; var _power := 2.0
var _l: Node; var _id := 0; var _fx: Node; var _leave := 0.0
static func make(d: Dictionary) -> Node3D:
	var n: Node3D = load("res://dark/things/loot.gd").new(); n._build(maxi(0, PAYS.find(str(d.get("slot", "item")))), clampi(int(d.get("rare", 0)), 0, 4)); return n
func _build(pay: int, rare: int) -> void:
	if _pic == null: _pic = ImageTexture.create_from_image(preload("res://dark/light.gd").picture("res://dark/things/tex/signs.png.bin"))
	_c = RARE[rare]; _power = 1.6 + 0.9 * rare; _t = randf() * 9.0; _up = Node3D.new(); add_child(_up); _up.add_child(Shape.body("things/relic", _c.darkened(0.3)))
	var q := QuadMesh.new(); q.size = Vector2.ONE * 0.36; var g := MeshInstance3D.new(); g.mesh = q; g.position.y = 0.62; _mat = Shape.Look.shader("things/glass"); _mat.set_shader_parameter("pic", _pic); _mat.set_shader_parameter("pay", float(pay)); _mat.set_shader_parameter("tint", _c); g.material_override = _mat; _up.add_child(g)
	var b := Shape.rise(5, Shape.outline("ring", 0.17), 1.3 + 0.5 * rare); _beam = b.material_override; _beam.set_shader_parameter("tint", _c); add_child(b)
func _ready() -> void: _l = Glow.of(self); _id = Glow.lamp(_l, global_transform * Vector3(0, 0.75, 0.3), _c, _power, 3.6 + 0.5 * _power, 0.3, false); _fx = get_tree().get_first_node_in_group("fx")
func _exit_tree() -> void: Glow.remove(_l, _id)
func act(name_: String, k: float) -> void: if name_ == "lift": _want = k
func take() -> void: _go = 0.0
func _process(dt: float) -> void: step(dt)
func step(dt: float) -> void:
	_t += dt; _near = move_toward(_near, _want, dt * 4.0); _mat.set_shader_parameter("lift", _near); _up.rotation.y = 0.35 * sin(_t * 0.6) * (1.0 - _near); _up.position.y = 0.05 + 0.03 * sin(_t * 1.6) + 0.08 * _near
	if _go >= 0.0: _go += dt * 2.2; _up.position.y += _go * _go; _up.scale = Vector3.ONE * maxf(0.01, 1.0 - _go); Glow.power(_l, _id, _power * (1.0 + 2.0 * _go) * (1.0 - _go)); if _go >= 1.0: queue_free(); return
	_beam.set_shader_parameter("a", 0.8 + 0.5 * _near); _leave -= dt
	if _leave <= 0.0 and _fx and is_instance_valid(_fx): _leave = 0.22; var a := randf() * TAU; _fx.throw("life", global_position + Vector3(cos(a) * 0.25, 0.1, sin(a) * 0.25), 1, Vector3.UP * 0.8, 0.05, 0.02, 1.3)
