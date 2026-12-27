extends Node3D
## The real room behind the title: built a little at a time while the first words already stand, then a slow look around. cast() puts the four who may go down into it.
const Look := preload("res://core/look.gd")
const Run := preload("res://game/run.gd")
const Room := preload("res://world/room.gd")
const View := preload("res://world/view.gd")
const Figures := preload("res://dark/figures.gd")
const MID := -1.5                                                 # the middle of the aisle, from the door
const CLASSES := ["knight", "ranger", "mage", "cleric"]
static var one: Node3D
var look: Node
var room: Dictionary
var view: Node3D
var up := false
var heroes := []
var _lamps := []
var _air := {"shafts": 1.0, "fog_thick": 0.016}              # the air of the room; thinner while one looks at faces
var who := -1                                                  # the one that is looked at; -1 the room
var _t := 0.0
var _near := 0.0
var _eye := Vector3.ZERO
var _to := Vector3.ZERO

static func show_in(look_: Node) -> Node3D:
	if one == null or not is_instance_valid(one): one = load("res://dark/ui/backdrop.gd").new(); one.look = look_; look_.world.add_child(one)
	return one
static func clear() -> void:
	if one and is_instance_valid(one): one.queue_free()
	one = null
func _ready() -> void:
	room = Room.make(Run.chain(7, [])[0]); var d := Room.door(room, 0); var c: Array = room.things.filter(func(t: Dictionary) -> bool: return t.kind == "candles")
	if c: for x: float in [-2.15, 2.15]: var t: Dictionary = c[0].duplicate(); var p := Room.from_door(d, Vector3(MID + x, 0, -6.9)); t.id = 900 + room.things.size(); t.x = p.x; t.z = p.z; t.y = Room.height(room, p.x, p.z); room.things.append(t)      # candles for the four
	view = View.new(); add_child(view); view.setup(room)
func cast() -> void: if up and heroes.size() < 4: _hero(heroes.size())
func _hero(i: int) -> void:
	var d := Room.door(room, 0); var n: Node3D = Figures.cast(load("res://dark/heroes/hero.gd").new()); view.add_child(n); n.setup(i, CLASSES[i]); n.visible = false; n.position = Room.from_door(d, Vector3(MID + [1.75, 0.6, -0.6, -1.75][i], 0, [-6.3, -6.7, -6.7, -6.3][i])); n.position.y = Room.height(room, n.position.x, n.position.z); n.rotation.y = Room.yaw_out(d) + PI + [0.22, 0.08, -0.08, -0.22][i]; heroes.append(n)
	if i == 0: for x: float in [1.3, 0.0, -1.3]: _lamps.append(view.light.lamp(Room.from_door(d, Vector3(MID + x, 0.75, -5.5)), Color(1.0, 0.58, 0.28), 0.0, 3.3, x > 1.0, 1.0, false))
func _process(dt: float) -> void:
	if not up:
		look.fade = 1.0
		if view.step(9000): up = true; view.activate(); for q: String in _air: var x: Variant = look.air.get_shader_parameter(q); _air[q] = float(x) if x != null else _air[q]
		if up and look.has_method("theme"): look.theme(0)
		return
	_t += dt; _near = move_toward(_near, 1.0 if who >= 0 else 0.0, dt * 1.1); var k := smoothstep(0.0, 1.0, _near); var d := Room.door(room, 0)
	var eye := Room.from_door(d, Vector3(sin(_t * 0.11) * 1.3, 1.62 + sin(_t * 0.17) * 0.08, -1.0)).lerp(Room.from_door(d, Vector3(MID, 1.32, -1.0)), k); var to := Room.from_door(d, Vector3(sin(_t * 0.07 + 1.0) * 2.2, 2.35, -12.0)).lerp(Room.from_door(d, Vector3(MID, 0.88, -6.6)), k)
	look.cam.position = eye; look.cam.look_at_from_position(eye, to); look.fov = lerpf(62.0, 33.0, k); view.light.tick(dt, eye)
	for q: String in _air: look.air.set_shader_parameter(q, _air[q] * (1.0 - 0.7 * k))
	for l in _lamps: view.light.power(l, k * (1.8 + 0.12 * sin(_t * 7.3 + l)))
	for i in heroes.size(): heroes[i].visible = _near > 0.02; heroes[i].pose(0.0, 0.0, 0.12 if i == who else -0.05, dt)
func at(i: int) -> Rect2:                                            # where he stands in the picture
	if i >= heroes.size() or look.cam.is_position_behind(heroes[i].position): return Rect2()
	var a: Vector2 = look.cam.unproject_position(heroes[i].position); var b: Vector2 = look.cam.unproject_position(heroes[i].position + Vector3.UP * 2.0); var w := (a.y - b.y) * 0.42; return Rect2(b.x - w * 0.5, b.y, w, a.y - b.y)
func _exit_tree() -> void:
	look.fov = 56.0
	if up: for q: String in _air: look.air.set_shader_parameter(q, _air[q])
