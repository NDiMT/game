extends RefCounted
## Sets up what plan.gd and make.gd have made of Low Vesper (town.bin, made by bake.gd): houses in pieces of the town, thirty one lamps (those that are real lights; the rest is glass that glows and warm light baked into the walls),
## smoke, the four hours, and the door of one's own house. All of it is wood, lime and slate of dark/world.gdshader (kinds 6 to 15).
const Room := preload("res://world/room.gd")
const Look := preload("res://dark/look.gd")
const Pack := preload("res://dark/pack.gd")
const Night := preload("res://dark/sky/sky.gd")
const FILE := "res://dark/places/town/town.bin"
## hour -> how strong the warm light of windows is, how many are lit, grey from above, how strong the lamps, share of the lamps that burn, light of the sky
const HOURS := {"dusk": [1.0, 1.0, 0.070, 1.0, 1.0, Color(0.50, 0.52, 0.86) * 2.1], "night": [0.95, 0.86, 0.022, 1.0, 1.0, Color(0.42, 0.63, 1.0) * 1.9], "late": [0.42, 0.24, 0.016, 0.92, 0.7, Color(0.38, 0.60, 1.0) * 2.2], "dawn": [0.30, 0.16, 0.260, 0.55, 0.6, Color(0.70, 0.72, 0.90) * 2.6]}
const AMBIENT := {"dusk": Color(0.050, 0.058, 0.100), "night": Color(0.034, 0.054, 0.096), "late": Color(0.028, 0.048, 0.090), "dawn": Color(0.105, 0.110, 0.135)}
const SMALL := 26.0                                             # farther than this the small things are left out
const DOOR := [25.5, 16.02, 1.0, 0.2]                           # the hole of one's own door (tiles)
const PUFFS := 7
static var _data := {}
static var _now := {}                                            # what the town one is in keeps: parts lamps smoke door ...
## the file: {key, more, parts: {name: [size, what Pack.surface gives, folded]}}: each part is unfolded by itself, so that no piece of work is long
static func data() -> Dictionary:
	if _data.is_empty() and FileAccess.file_exists(FILE): var f := FileAccess.open(FILE, FileAccess.READ); var d: Variant = f.get_var(); if d is Dictionary: _data = d
	return _data
static func part(n: String) -> Array:
	var q: Array = data().get("parts", {}).get(n, []); if q.is_empty(): return []
	return bytes_to_var((q[1] as PackedByteArray).decompress(q[0], FileAccess.COMPRESSION_ZSTD))
static func keep(key: int, parts: Dictionary, more: Dictionary) -> int:
	var o := {}; for n: String in parts: var b := var_to_bytes(parts[n]); o[n] = [b.size(), b.compress(FileAccess.COMPRESSION_ZSTD)]
	var f := FileAccess.open(FILE, FileAccess.WRITE); f.store_var({"key": key, "parts": o, "more": more}); var s := f.get_position(); f.close(); return s
static func P(tx: float, ty: float, y := 0.0) -> Vector3: return Vector3((Room.MARGIN + tx) * Room.TILE, y, (Room.MARGIN + ty) * Room.TILE)

# ------------------------------------------------------------------ what the engine of the rooms would build of this map goes, but for doors and light
static func build(view: Node3D, _room: Dictionary) -> Array:
	var gone := ["_cuts", "_end", "_floor", "_floor_done", "_wall_done", "_piers", "_bays", "_between", "_front", "_tower", "_roofs", "_grass", "_odds"]; var keep := []; var jobs: Array = view._jobs; var here := {}
	for j: Callable in jobs:
		var m := str(j.get_method()); var a := j.get_bound_arguments()
		if m in gone or m == "mesh" and a and not str(a[0]) in ["door", "passage", "torch"]: continue
		if m == "_wall" and str(a[0].kind) != "door": continue
		keep.append(j)
	var k := 0; for i in keep.size(): if str(keep[i].get_method()) == "_shadows": k = i; break
	var own := [data, _lamps.bind(view, here)]
	for n: String in ["panes", "ground00", "ground10", "ground01", "ground11", "ground02", "ground12", "south", "westA", "westB", "eastA", "eastB", "bend", "inn", "well", "crake", "odo", "roof", "east", "lanes", "bridge", "chapel", "own", "stair", "church", "far01", "far11", "far00", "far10", "watch", "things"]: own.append(_part.bind(view, here, n))
	for i in 4: own.append(_things.bind(view, i))
	own.append_array([_smoke.bind(view, here), _own_door.bind(view, here)])
	for i in own.size(): keep.insert(k + i, own[i])
	jobs.clear(); jobs.append_array(keep); view.set_meta("town", here); return []
static func _part(view: Node3D, here: Dictionary, n: String) -> void:
	var l: Array = part(n); if l.is_empty(): return
	if not here.has("parts"): here.parts = []
	var two := []
	for i in 2:
		if l[i].is_empty(): continue
		var m := MeshInstance3D.new(); m.mesh = Pack.mesh([l[i]]); m.material_override = view.build.stone; m.name = n + ("" if i == 0 else "_small"); view.add_child(m)
		two.append(m)
	here.parts.append([n, two, two[0].mesh.get_aabb()])
static func _lamps(view: Node3D, here: Dictionary) -> void:
	var o: Dictionary = data().more; here.lamps = []; var n := 0
	for l: Dictionary in o.lamps: here.lamps.append({"id": view.light.lamp(l.p, l.c, l.s, l.r, l.sh, l.f), "s": l.s, "own": l.get("own", false), "n": n}); n += 1
	view.flames.append_array(o.flames)
	for q: Array in o.moon: var t := Transform3D(Basis.from_scale(q[1]), q[0]); view.build.solid.append(t)
	view.build.stone.set_shader_parameter("town", Vector3(1, 0.9, 0.02)); view.light.wet = Vector4(0.0, 0.0, 349.6, 161.4)      # puddles lie on the street, not down in the stream
static func _things(view: Node3D, which: int) -> void:
	var by := {}
	for q: Array in data().more.things:
		if q[0] == "wax": q = ["candles", q[1], q[2], q[3]]
		if not by.has(q[0]): by[q[0]] = []
		by[q[0]].append([Transform3D(Basis(Vector3.UP, q[2]) * Basis.from_scale(Vector3.ONE * q[3]), q[1]), Color.WHITE])
	if which >= by.size(): return
	for n: String in [by.keys()[which]]: for e: Array in by[n]: var m := MeshInstance3D.new(); m.mesh = load("res://dark/arms/mesh.gd").mesh("things/" + n); m.material_override = Look.shader("things/thing"); m.transform = e[0]; m.name = n; view.add_child(m)
static func _smoke(view: Node3D, here: Dictionary) -> void:
	var l := []; var at: Array = data().more.smoke; for p: Vector3 in at: for i in PUFFS: l.append([Transform3D(Basis(), p), Color(0.34, 0.36, 0.42, 0.0)])
	here.smoke = view.many(QuadMesh.new(), Look.shader("magic/puff"), l, true); here.smoke.name = "Smoke"; here.smoke.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); here.at = at; here.t = 0.0
## one's own door: a leaf in the hole of the wall, shut until one has the key
static func _own_door(view: Node3D, here: Dictionary) -> void:
	var h := Node3D.new(); h.position = P(25.5, 16.13) + Vector3(0.21, 0, 0); view.add_child(h); here.door = h; here.swing = 0.0
	for q: Dictionary in part("leaf"):
		if q: var m := MeshInstance3D.new(); m.mesh = Pack.mesh([q]); m.material_override = view.build.stone; m.position = -h.position; h.add_child(m)

# ------------------------------------------------------------------ while one is in it
static func ready(world: Node) -> void:
	_now = {}; if world.bare: _lock(world); return
	var v: Node3D = world.view._d; _now = v.get_meta("town", {}); Night.dress(v, false); _lock(world); hour(world, str(world.tale.hour)); Night.lit(world.rules)
static func _lock(world: Node) -> void:
	var box := Rect2(P(DOOR[0], DOOR[1]).x, P(DOOR[0], DOOR[1]).z, DOOR[2] * Room.TILE, DOOR[3] * Room.TILE); var has: bool = world.tale.test("has:house_key"); _now.open = has
	for i in range(world.solid._tall.size() - 1, -1, -1): if world.solid._tall[i][0] == box: world.solid._tall.remove_at(i)
	if not has: world.solid._tall.append([box, 9.0])
static func hour(world: Node, name_: String) -> void:
	if world.bare or _now.is_empty(): return
	var v: Node3D = world.view._d; var h: Array = HOURS.get(name_, HOURS.night); Night.hour(v, name_ if HOURS.has(name_) else "night"); v.build.stone.set_shader_parameter("town", Vector3(h[0], h[1], h[2])); v.light.moon = h[5]; v.light.ambient = AMBIENT.get(name_, AMBIENT.night)
	for l: Dictionary in _now.get("lamps", []): var on: bool = fposmod(l.n * 0.618 + 0.35, 1.0) < h[4]; v.light.power(l.id, (l.s * h[3] if on else l.s * 0.25) if not l.own or _now.open else 0.0)
	_now.hour = name_
static func _sort(eye: Vector3, tier: int) -> void:                  # what is wholly behind houses is not drawn, nor what is small and far
	var c := Vector2i(floori((eye.x / Room.TILE - Room.MARGIN) / 2.0), floori((eye.z / Room.TILE - Room.MARGIN) / 2.0)); var l: Variant = data().more.sees.get(c); var far: float = [SMALL, 18.0, 11.0][tier]
	if _now.get("tier", -1) != tier:                                  # the weaker the phone, the sooner houses become plain
		_now.tier = tier; for q: Array in _now.parts: if q[0] != "panes": q[1][0].lod_bias = [0.55, 0.45, 0.28][tier]
	for q: Array in _now.parts: var on: bool = l == null or q[0] == "panes" or q[0] in l; q[1][0].visible = on; if q[1].size() > 1: q[1][1].visible = on and eye.distance_to(eye.clamp(q[2].position, q[2].end)) < far
static func tick(world: Node, dt: float) -> void:
	if world.bare: return
	if _now.is_empty(): return
	var eye: Vector3 = world.me.p; _now.t += dt; var t: float = _now.t
	if not _now.open and world.tale.test("has:house_key"): _lock(world); hour(world, str(world.tale.hour))
	if _now.open: var near: bool = eye.distance_to(P(26, 16.1)) < 2.6 or eye.x > P(24, 0).x and eye.z > P(0, 16).z; _now.swing = move_toward(_now.swing, -1.65 if near else 0.0, dt * 2.6); _now.door.rotation.y = _now.swing
	_now.n = int(_now.get("n", 0)) + 1
	if _now.n % 6 == 1: _sort(world.look.cam.global_position, world.look.tier)
	if _now.n % 2: return
	var mm: MultiMesh = _now.smoke.multimesh; var k := 0                  # smoke leans to the east and thins out
	for p: Vector3 in _now.at:
		for i in PUFFS: var a := fposmod(t * 0.085 + float(i) / PUFFS + k * 0.0137, 1.0); var s := 0.45 + a * 2.1; mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * s), p + Vector3(a * a * 3.2 + 0.25 * sin(t * 0.5 + k), a * 5.2, a * 0.9 + 0.2 * cos(t * 0.4 + k)))); mm.set_instance_custom_data(k, Color(0.30, 0.32, 0.38, minf(a * 8.0, 1.0) * (1.0 - a) * 0.85)); k += 1
