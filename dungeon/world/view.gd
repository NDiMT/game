extends Node3D
## The picture of one room, made ahead of time and a little at a time: setup(room), then step(budget) until it says true, then activate().
## Contains no rules. door(id, open), far(id, open), bars(down), things[id] are for the game to move.

## With look=dark everything is passed on to dark/rooms/view.gd (_d); things and light are then its own.

const Look := preload("res://core/look.gd")
var _d: Node3D
const Room := preload("res://world/room.gd")
const Shell := preload("res://world/shell.gd")
const Light := preload("res://art/light.gd")
const Files := preload("res://core/files.gd")
const Mats := preload("res://art/mats.gd")
const Props := preload("res://art/props.gd")
const Flames := preload("res://art/flames.gd")
const Dress := preload("res://art/dress.gd")

var r: Dictionary
var light: Node
var things := {}                                               # id -> node of art/props.gd
var leaves := {}                                               # door id -> [near hinge, far hinge]
var _bars := {}                                                # door id -> node
var _passages := {}                                            # door id -> Node3D, hidden while its door is shut
var _want := {}                                                # node -> [property, value], what is on its way
var _jobs := []
var _shell: RefCounted
var _flames: MultiMeshInstance3D

func _notification(what: int) -> void:                          # the stone and its furniture (dark/rooms/build.gd, dress.gd) hold each other: untie them, or every room stays in memory
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_d) and _d.get("build") and "dress" in _d.build: _d.build.dress = null
func setup(room: Dictionary) -> void:
	r = room; visible = false
	if Look.dark: _d = load("res://dark/rooms/view.gd").new(); add_child(_d); _d.setup(r); light = _d.light; things = _d.things; return
	light = Light.new(); light.name = "Light"; add_child(light)
	_shell = Shell.new(r)
	for d in r.doors:
		var p := Node3D.new(); p.name = "Passage%d" % d.id; p.visible = d.id == 0; add_child(p); light.shine(d.id, d.id == 0); _passages[d.id] = p
	_flames = Flames.new(); add_child(_flames)
	_jobs = light.setup(r)
	for w in r.walls: _jobs.append(_wall.bind(w))
	_jobs.append(_piers)
	for d in r.doors: _jobs.append(_door.bind(d))
	for t in r.things: _jobs.append(_thing.bind(t))
	_jobs.append_array(Dress.jobs(self, r))
	for t in r.torches: _flames.add(Vector3(t.x, t.y, t.z), 0.2, 1.0)
	_jobs.append(func(): _flames.done())

func step(budget := 1 << 30) -> bool:                          # microseconds; true when the room stands
	if _d: return _d.step(budget)
	var t := Time.get_ticks_usec()
	while not _jobs.is_empty() and Time.get_ticks_usec() - t < budget: _jobs.pop_front().call()
	if not _jobs.is_empty(): return false
	if _shell:
		if not _shell.step(maxi(300, budget - (Time.get_ticks_usec() - t))): return false
		_put(self, _shell.mesh(), Vector3.ZERO, 0.0); _shell = null
	return true

func activate() -> void:
	step(); visible = true
	if _d: _d.activate()
	else: light.activate()

func _put(to: Node3D, m: Mesh, p: Vector3, yaw: float, who := 0) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = m; n.material_override = Mats.world(who); n.position = p; n.rotation.y = yaw
	to.add_child(n)
	return n

static func _face(dir: int) -> float:                          # a baked wall looks along +z; on side dir of a room it must look back in
	return [-PI / 2, PI, PI / 2, 0.0][dir]

func _wall(w: Dictionary) -> void:
	var to: Node3D = self if w.in == 0 else _passages[w.in - 1]
	var y: float = w.base if w.in > 0 else 0.0; var p := Vector3(w.x, y, w.z); var yaw := _face(w.dir)
	match w.kind:
		"door", "far": _put(to, Files.mesh("kit/doorway"), p + Vector3.UP * (w.base - y), yaw)
		"torch":
			_put(to, Files.mesh("kit/wall_plain"), p, yaw); _put(to, Files.mesh("kit/torch"), Vector3(w.x, w.base, w.z), yaw, Mats.WHO.sign + 9)
		_: _put(to, Files.mesh("kit/wall_" + w.kind), p, yaw)
	if w.kind == "door" and w.base > 0.1: _put(to, Files.mesh("kit/wall_plain"), p + Vector3.UP * (w.base - 3.0), yaw)
	if w.in == 0:
		for s in range(1, r.storeys):
			var k := "kit/wall_" + ("arch" if (int(w.x / 3.0) + int(w.z / 3.0)) % 2 else "plain")
			_put(to, Files.mesh(k), p + Vector3.UP * (3.0 * s + (w.base if w.kind == "door" else 0.0)), yaw)

func _piers() -> void:                                          # all of them in one draw
	var l: Array[Vector3] = []
	for p in r.piers: for s in (r.storeys if p[2] else 1): l.append(Vector3(p[0], s * 3.0, p[1]))
	var m := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Files.mesh("kit/pier"); mm.instance_count = l.size(); m.multimesh = mm; m.material_override = Mats.world(0)
	for i in l.size(): mm.set_instance_transform(i, Transform3D(Basis(), l[i]))
	add_child(m)

func _door(d: Dictionary) -> void:
	var o := []
	for z in [0.0, Room.PASSAGE]:
		var h := Node3D.new(); var to: Node3D = self if z == 0.0 else _passages[d.id]
		h.position = Room.from_door(d, Vector3(-0.84 if z == 0.0 else 0.84, 0, z)); h.rotation.y = _face(d.dir) + (PI if z > 0.0 else 0.0)
		to.add_child(h); _put(h, Files.mesh("kit/leaf"), Vector3(0.84, 0, 0), 0.0, Mats.WHO.sign + int(d.id))
		o.append(h)
	leaves[d.id] = o
	var b := _put(self, Files.mesh("kit/bars"), Room.from_door(d, Vector3(0, 2.75, 0)), _face(d.dir)); b.visible = false
	b.set_meta("y", d.y); _bars[d.id] = b

func _thing(t: Dictionary) -> void:
	var n := Props.make(t); n.position = Vector3(t.x, t.y, t.z); n.rotation.y = t.yaw
	add_child(n); things[t.id] = n
	for f in Props.fires(t.kind): _flames.add(n.transform * Vector3(f[0], f[1], f[2]) + Vector3.UP * f[3] * 0.6, f[3], 0.9)

# ------------------------------------------------------------------ what moves
func _go(n: Node3D, what: String, to: float, speed: float) -> void: _want[n] = [what, to, speed]

func door(id: int, open: bool) -> void:                        # the leaf swings out into the passage
	if _d: _d.door(id, open); return
	if open: _passages[id].visible = true; light.shine(id, true)
	_leaf(leaves[id][0], open)
	if not open and id > 0: get_tree().create_timer(0.7).timeout.connect(func(): if is_instance_valid(self) and not _is_open(id): _passages[id].visible = false; light.shine(id, false))
func far(id: int, open: bool) -> void:
	if _d: _d.far(id, open); return
	_leaf(leaves[id][1], open)
func _is_open(id: int) -> bool: return absf(leaves[id][0].get_meta("swing", 0.0)) > 0.02
func _leaf(h: Node3D, open: bool) -> void:
	if not h.has_meta("yaw"): h.set_meta("yaw", h.rotation.y)
	_go(h, "swing", 1.72 if open else 0.0, 3.6 if open else 5.0)

func bars(down: bool) -> void:
	if _d: _d.bars(down); return
	for id in _bars:
		var b: Node3D = _bars[id]
		if down: b.visible = true
		_go(b, "drop", 0.0 if down else 2.75, 9.0 if down else 3.0)

func smash(id: int) -> void:
	if _d: _d.smash(id); return
	if things.has(id): things[id].smash(); things.erase(id)

func _process(dt: float) -> void:
	for n in _want.keys():
		var w: Array = _want[n]
		if not is_instance_valid(n): _want.erase(n); continue
		var v := move_toward(n.get_meta(w[0], 2.75 if w[0] == "drop" else 0.0), w[1], dt * w[2]); n.set_meta(w[0], v)
		if w[0] == "swing": n.rotation.y = n.get_meta("yaw") + v
		else: n.position.y = n.get_meta("y") + v; n.visible = v < 2.7
		if v == w[1]: _want.erase(n)
