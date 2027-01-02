extends Node3D
## The real room behind the title: built a little at a time while the first words already stand, then a slow look around. The four who may go down stand in it, and at its end he who wears them.
const Look := preload("res://core/look.gd")
const Kit := preload("res://dark/ui/kit.gd")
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
var _air := {"shafts": 1.0, "fog_thick": 0.016}              # the air of the room; thinner while one looks at faces
var who := -1                                                  # the one that is looked at; -1 the room
var _t := 0.0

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
## The title is a picture: under the great window stands the King Below, who wears their bodies, and the four stand before him with their backs to us. For the choice of a class there is a cut, and they face us.
const TITLE := [[-1.95, -4.0, -0.30], [-1.02, -5.1, -0.12], [1.05, -5.2, 0.14], [2.02, -4.1, 0.34]]      # across from the aisle's middle, in from the door, turn: seen from behind
const FACES := [[1.75, -6.3, 0.22], [0.6, -6.7, 0.08], [-0.6, -6.7, -0.08], [-1.75, -6.3, -0.22]]
var king: Node3D
var _base := {}                                                # the lamps of the room as they are: id -> strength
var _front := []                                               # [id, strength] the light for faces
var _back := []                                                # and that for the title
var _shown := -2
func cast() -> void: pass                                        # they are there from the beginning
func _cast() -> bool:                                           # one a frame, still in the dark; true when all are there
	if heroes.size() < 4: _hero(heroes.size()); return false
	if king == null:
		king = Figures.monster("it", 3); if king == null: king = Node3D.new()
		view.add_child(king); king.position = _at(0.38, -11.6); king.rotation.y = Room.yaw_out(Room.door(room, 0)) + PI; return false
	return true
func _at(x: float, z: float, y := 0.0) -> Vector3: var p := Room.from_door(Room.door(room, 0), Vector3(MID + x, 0, z)); p.y = Room.height(room, p.x, p.z) + y; return p
func _hero(i: int) -> void:
	var n: Node3D = Figures.cast(load("res://dark/heroes/hero.gd").new()); view.add_child(n); n.setup(i, CLASSES[i]); heroes.append(n)
func _lamps_() -> void:
	var l: Node = view.light; for id: int in l.lamps: _base[id] = float(l.lamps[id].s)
	for q: Array in [[Vector3(1.5, 3.0, -3.2), Color(1.0, 0.76, 0.52), 10.0, 8.0, true], [Vector3(0.2, 0.9, -4.0), Color(1.0, 0.60, 0.34), 1.3, 5.0, false], [Vector3(0.0, 3.4, -9.0), Color(0.62, 0.78, 1.0), 11.0, 6.5, false]]: _front.append([l.lamp(_at(q[0].x, q[0].z, q[0].y), q[1], 0.0, q[3], q[4], 0.5, false), q[2]])
	for q: Array in [[Vector3(0.9, 1.0, -9.9), Color(1.0, 0.34, 0.12), 13.0, 7.0, true], [Vector3(-1.6, 4.4, -9.8), Color(1.0, 0.70, 0.42), 14.0, 7.0, false], [Vector3(0.0, 1.6, -7.2), Color(1.0, 0.50, 0.22), 6.0, 5.5, true], [Vector3(0.38, 3.9, -8.9), Color(1.0, 0.86, 0.66), 5.0, 3.6, false], [Vector3(0.0, 2.3, -1.6), Color(0.80, 0.88, 1.0), 2.2, 6.0, false]]: _back.append([l.lamp(_at(q[0].x, q[0].z, q[0].y), q[1], 0.0, q[3], q[4], 1.0, false), q[2]])
func _turn(k: float) -> void:                                    # 0 the title, 1 the faces
	var out_: float = Room.yaw_out(Room.door(room, 0)) + PI
	for i in heroes.size(): var q: Array = (FACES if k > 0.5 else TITLE)[i]; heroes[i].position = _at(q[0], q[1]); heroes[i].rotation.y = out_ + q[2] + (0.0 if k > 0.5 else PI)
	king.visible = k < 0.5; var l: Node = view.light
	for id: int in _base: l.power(id, _base[id] * (0.34 if k > 0.5 else 0.8))      # before a dark hall faces are seen
	for q: Array in _front: l.power(q[0], q[1] * k)
	for q: Array in _back: l.power(q[0], q[1] * (1.0 - k))
	look.air.set_shader_parameter("lift", -9.0 if k > 0.5 else 0.0)      # no fog before their feet
	for q: String in _air: look.air.set_shader_parameter(q, _air[q] * (1.0 - 0.7 * k))
func _process(dt: float) -> void:
	if not up:
		look.fade = 1.0
		if view.step(30000 if look.get("under") else 9000) and _cast():
			up = true; view.activate(); if "close" in look: look.close = true
			for q: String in _air: var x: Variant = look.air.get_shader_parameter(q); _air[q] = float(x) if x != null else _air[q]
			_lamps_()
		if up and look.has_method("theme"): look.theme(0)
		return
	_t += dt; var k := 1.0 if who >= 0 else 0.0
	if _shown != int(k): look.fade = 1.0; _shown = int(k); _turn(k)
	var eye := _at(0.10 + sin(_t * 0.21) * 0.30, -0.75, 1.50 + sin(_t * 0.17) * 0.06) if k < 0.5 else _at(-0.35, -0.9, 1.40); var to := _at(sin(_t * 0.13) * 0.12, -12.0, 2.62) if k < 0.5 else _at(0.0, -6.6, 1.02)
	look.cam.look_at_from_position(eye, to); look.fov = 46.0 if k < 0.5 else 34.5; view.light.tick(dt, eye)
	if king and king.has_method("set_state") and king.visible: king.set_state("wind", 0.60 + 0.08 * sin(_t * 0.7))      # his arms open, his head up, the ribs breathing
	for i in heroes.size(): heroes[i].pose(0.0, 0.0, 0.12 if i == who else -0.05, dt)
func at(i: int) -> Rect2:                                            # where he stands in the picture
	if i >= heroes.size() or look.cam.is_position_behind(heroes[i].position): return Rect2()
	var a: Vector2 = look.cam.unproject_position(heroes[i].position) / Kit.k; var b: Vector2 = look.cam.unproject_position(heroes[i].position + Vector3.UP * [2.02, 1.92, 2.34, 2.12][i]) / Kit.k; var w := (a.y - b.y) * 0.42; return Rect2(b.x - w * 0.5, b.y, w, a.y - b.y)
func _exit_tree() -> void:
	look.fov = 56.0; if "close" in look: look.close = false
	if up: look.air.set_shader_parameter("lift", 0.0); for q: String in _air: look.air.set_shader_parameter(q, _air[q])
