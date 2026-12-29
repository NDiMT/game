extends Node3D
## One room in the dark look, made ahead of time and a little at a time; world/view.gd passes everything on to it. setup(room), step(budget) until true, activate(); door far bars smash as there.
## What stands is made by build.gd (shell) and dress.gd (furniture of the place); this file holds light, air, doors, things and flames together.
const Room := preload("res://world/room.gd")
const Look := preload("res://dark/look.gd")
const Light := preload("res://dark/light.gd")
const Place := preload("res://dark/rooms/place.gd")
const Build := preload("res://dark/rooms/build.gd")
const Cull := preload("res://dark/rooms/cull.gd")
const Figures := preload("res://dark/figures.gd")
var r: Dictionary
var place: Dictionary
var light: Node
var things := {}
var leaves := {}                                               # door id -> [near hinge, far hinge]
var build: RefCounted
var cull: RefCounted                                          # leaves out what is behind one or behind a wall (cull.gd)
var flames: Array = []                                          # [foot, width, height, seed, squares, calm (1 a candle), door of its passage or -1]
var fires: Array = []                                           # where sparks rise
var _bars := {}
var ways := {}                                                 # door id -> its lamp
var passages := {}                                             # door id -> Node3D, hidden while its door is shut
var _want := {}
var _jobs := []
var _look: Node

func setup(room: Dictionary) -> void:
	r = room; visible = false; place = Place.of(r.spec); _look = Look.now
	light = Light.new(true); light.name = "Light"; light.gather = true; light.moon = place.moon; light.ambient = place.ambient; light.own = place.own; light.own_reach = 8.5; add_child(light)
	for d in r.doors: var p := Node3D.new(); p.name = "Passage%d" % d.id; p.visible = d.id == 0; add_child(p); light.shine(d.id, d.id == 0); passages[d.id] = p
	cull = Cull.new(r); process_priority = 50; build = Build.new(self); _jobs = build.jobs()
	for t in r.things:
		_jobs.append(_thing.bind(t)); if t.kind == "stall": _jobs.append(func() -> void: if things.has(t.id) and things[t.id].has_method("guest"): things[t.id].guest())
	for d in r.doors: _jobs.append(_door.bind(d))
	if build.grand: _jobs.append(build.grand.roof); for i in ceili(int(r.h) / 8.0): _jobs.append(build._rocks)
	if build.grand: _jobs.append(build._shadows)      # pillars, trees and stones have laid theirs by now
	for i in 4: _jobs.append(build.dress._show.bind(i, 4))
	_jobs.append(build._odds); for i in (6 if build.grand else 1): _jobs.append(build._show.bind(i, 6 if build.grand else 1))
	_jobs.append_array([_flames, _heaven, _dust])

func step(budget := 1 << 30) -> bool:                          # microseconds; true when the room stands
	var t := Time.get_ticks_usec()
	while not _jobs.is_empty() and Time.get_ticks_usec() - t < budget:
		var j: Callable = _jobs.pop_front(); var u := Time.get_ticks_usec(); j.call(); u = Time.get_ticks_usec() - u
		if u > 4000: heavy.append([snappedf(u / 1000.0, 0.1), (str(j.get_method()) + " " + str(j.get_bound_arguments())).left(48)])
	return _jobs.is_empty()
static var heavy := []                                          # [ms, which]: pieces longer than 4 ms, told by main.gd report=

func activate() -> void:
	step(); visible = true; light.activate(); _look = Look.now
	if _look:
		_look.ramp(place.ramp); build.air(_look.air); light.tier(_look.tier); _tier(_look.tier)
		if not _look.tiered.is_connected(_tier): _look.tiered.connect(_tier); _look.resized.connect(_size)
		_size()
var _motes: ShaderMaterial
var _specks: MultiMeshInstance3D
func _size() -> void: if _motes and _look: _motes.set_shader_parameter("art", Vector2(_look.art))
func _tier(t: int) -> void:
	light.tier(t); cull.tier(t); if _specks: _specks.multimesh.visible_instance_count = [420, 340, 200][t]
	if _blobs: _blobs.visible = t == 2
	if build and build.grand: build.grand.tier(t)

func many(mesh: Mesh, mat: Material, list: Array, custom := false, to: Node = null) -> MultiMeshInstance3D:   # list: [[Transform3D, Color], ...]
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = not custom; mm.use_custom_data = custom; mm.mesh = mesh; mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i][0])
		if custom: mm.set_instance_custom_data(i, list[i][1])
		else: mm.set_instance_color(i, list[i][1])
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.material_override = mat; (to if to else self).add_child(m); return m

func _flames() -> void:
	var q := QuadMesh.new(); var by := {}
	for f: Array in flames:
		var k: int = f[6] if f.size() > 6 else -1
		if not by.has(k): by[k] = []
		by[k].append([Transform3D(Basis.from_scale(Vector3(f[1], f[2], 1)), f[0]), Color(f[3], f[4], f[5], 0)])
	for k in by: many(q, Look.shader("things/fire"), by[k], true, passages[k] if k >= 0 else self)
func _heaven() -> void:
	if r.get("sky", "") != "" or r.get("big", false): _open(); return
	var sky := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 60; sm.height = 120; sm.radial_segments = 24; sm.rings = 12; sky.mesh = sm; sky.material_override = Look.shader("sky"); sky.material_override.set_shader_parameter("moon", build.sky); sky.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); add_child(sky)
func _open() -> void:                                          # the sky of dark/heaven.gdshader, all round, and the weather
	var sky := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 60; sm.height = 120; sm.radial_segments = 24; sm.rings = 12; sky.mesh = sm; sky.name = "Sky"; sky.material_override = Look.shader("heaven"); sky.material_override.set_shader_parameter("moon", Vector3(build.sky.x, build.sky.y, 1.25)); sky.material_override.set_shader_parameter("storm", 1.0 if r.sky == "rain" else 0.0); sky.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); add_child(sky); build.grand.weather(self)
func _dust() -> void:
	var q := QuadMesh.new(); var rng := RandomNumberGenerator.new(); rng.seed = 5; var dust := []; var b: Rect2 = r.inner
	for i in 420: dust.append([Transform3D.IDENTITY, Color(rng.randf(), rng.randf(), rng.randf(), 0.0 if i < 340 or fires.is_empty() else 1.0 + i % mini(fires.size(), 4))])
	_motes = Look.shader("mote"); _motes.render_priority = 10; var fv := PackedVector3Array(fires.slice(0, 4)); fv.resize(4); _motes.set_shader_parameter("fires", fv)
	_motes.set_shader_parameter("lo", Vector3(b.position.x, 0.1, b.position.y)); _motes.set_shader_parameter("hi", Vector3(b.end.x, build.spring + 2.0, b.end.y)); _motes.set_shader_parameter("ash", 1.0 if place.name == "archive" else 0.0)
	_specks = many(q, _motes, dust, true); _specks.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000)
	_blobs = MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var pm := PlaneMesh.new(); pm.size = Vector2(2, 2); mm.mesh = pm; mm.instance_count = 20; mm.visible_instance_count = 0; _blobs.multimesh = mm; _blobs.material_override = Look.shader("rooms/blob"); _blobs.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); _blobs.visible = false; add_child(_blobs)

func _thing(t: Dictionary) -> void:
	if build.thing(t): return                                      # part of the building
	if t.kind in ["bones", "candles"]:                              # they never move: all of a kind in one call
		build.dress.lay_thing(t.kind, Transform3D(Basis(Vector3.UP, t.yaw), Vector3(t.x, t.y, t.z))); if t.kind == "bones": return
		t = t.duplicate(); t.laid = true
	if t.kind == "stall": t = t.duplicate(); t.later = true
	# a wheel in a high room hangs out of the way of the great window; its place is set before it makes its lamp
	var n: Node3D = load("res://art/props.gd").make(t); n.position = Vector3(t.x, t.y + (1.5 if t.kind == "wheel" and r.storeys > 1 else 0.0), t.z); n.rotation.y = t.yaw; add_child(n); things[t.id] = n; cull.watch(n, n.position, 2.6)

# ------------------------------------------------------------------ doors
static func _face(dir: int) -> float: return [-PI / 2, PI, PI / 2, 0.0][dir]
func _door(d: Dictionary) -> void:
	var o := []; var D: Variant = load("res://dark/things/door.gd") if FileAccess.file_exists("res://dark/things/door.gd") else null
	for z in [0.0, Room.PASSAGE]:
		var h := Node3D.new(); var to: Node3D = self if z == 0.0 else passages[d.id]; h.position = Room.from_door(d, Vector3(-0.84 if z == 0.0 else 0.84, 0, z)); h.rotation.y = _face(d.dir) + (PI if z > 0.0 else 0.0); to.add_child(h)
		var leaf: Node3D = D.leaf(int(d.id)) if D else build.leaf(); h.add_child(leaf); leaf.position = Vector3(0.84, 0, 0);  o.append(h); cull.watch(leaf, h.position, 3.6)
	leaves[d.id] = o
	var b: Node3D = D.bars() if D else build.bars(); b.position = Room.from_door(d, Vector3(0, 2.75, -0.19)); b.rotation.y = _face(d.dir); b.visible = false; b.set_meta("y", d.y); add_child(b); _bars[d.id] = b
func _go(n: Node3D, what: String, to: float, speed: float) -> void: _want[n] = [what, to, speed]
func door(id: int, open: bool) -> void:                        # the leaf swings out into the passage
	if open: passages[id].visible = true; light.shine(id, true)
	_leaf(leaves[id][0], open)
	if not open and id > 0: get_tree().create_timer(2.0).timeout.connect(func(): if is_instance_valid(self) and not _is_open(id): passages[id].visible = false; light.shine(id, false))
func far(id: int, open: bool) -> void: _leaf(leaves[id][1], open)
func _is_open(id: int) -> bool: return absf(leaves[id][0].get_meta("swing", 0.0)) > 0.02
func _leaf(h: Node3D, open: bool) -> void:
	if not h.has_meta("yaw"): h.set_meta("yaw", h.rotation.y)
	_go(h, "swing", 1.72 if open else 0.0, 3.6 if open else 5.0)
func bars(down: bool) -> void:
	for id in ways: light.power(ways[id], 3.6 if down else 9.0)
	for id in _bars:
		var b: Node3D = _bars[id]
		if down: b.visible = true
		_go(b, "drop", 0.0 if down else 2.75, 9.0 if down else 3.0)
func smash(id: int) -> void:
	if things.has(id): things[id].smash(); things.erase(id)

# ------------------------------------------------------------------ every frame
var _blobs: MultiMeshInstance3D
func _process(dt: float) -> void:
	for n in _want.keys():
		var w: Array = _want[n]
		if not is_instance_valid(n): _want.erase(n); continue
		var v := move_toward(n.get_meta(w[0], 2.75 if w[0] == "drop" else 0.0), w[1], dt * w[2]); n.set_meta(w[0], v)
		if w[0] == "swing": n.rotation.y = n.get_meta("yaw") + v
		else: n.position.y = n.get_meta("y") + v; n.visible = v < 2.7
		if v == w[1]: _want.erase(n)
	if not visible or _look == null: return
	var c: Camera3D = _look.cam; cull.tick(c); var p := c.global_position; var f := -c.global_basis.z * Vector3(1, 0, 1); f = f.normalized() if f.length() > 0.1 else Vector3.FORWARD
	for id in leaves: for h: Node3D in leaves[id]: if h.get_child(0).visible: h.get_child(0).side(p, absf(h.get_meta("swing", 0.0)) > 0.001)
	var y := Room.height(r, p.x, p.z); var up := p.y - y                    # the one who looks throws a shadow too
	if up > 1.0 and up < 3.0:
		var me := p - f * 0.22; var s := f.cross(Vector3.UP)
		light.also = [[me + Vector3.UP * 0.02, me + Vector3.UP * 0.10, 0.13], [me - Vector3.UP * 0.75, me - Vector3.UP * 0.27, 0.19], [me + s * 0.12 - Vector3.UP * 0.8, Vector3(me.x, y + 0.05, me.z) + s * 0.13, 0.08], [me - s * 0.12 - Vector3.UP * 0.8, Vector3(me.x, y + 0.05, me.z) - s * 0.13, 0.08]]
	else: light.also = []
	if _blobs and _blobs.visible: _blob()
func _blob() -> void:                                          # low tier: a dark patch under everybody instead of thrown shadows
	var k := 0; var mm := _blobs.multimesh
	for n: Node in get_tree().get_nodes_in_group("dark_bodies"):
		if k >= mm.instance_count: break
		if not n is Node3D or not n.is_visible_in_tree(): continue
		var q: Vector3 = n.global_position; var y := Room.height(r, q.x, q.z); if y < -50.0 or y > 50.0: continue
		var w: float = clampf(float(n.get("tall") if n.get("tall") != null else 1.6) * 0.36, 0.35, 1.7); mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(w, 1, w)), Vector3(q.x, y + 0.015, q.z))); k += 1
	mm.visible_instance_count = k
