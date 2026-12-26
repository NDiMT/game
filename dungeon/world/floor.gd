extends RefCounted
## One dungeon floor as plain data, the same on every machine for the same (seed, depth). No nodes, no pictures.
## Format of the result: ARCHITECTURE.md, "A floor".

const CELL := 3.0
const SLOT := 6                       # one room lives in a square of 6 x 6 cells
const COLS := 4
const ROWS := 3
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const THEMES := ["crypt", "cistern", "archive"]
const DOOR_HALF := 0.86

var rng := RandomNumberGenerator.new()
var W := COLS * SLOT
var H := ROWS * SLOT
var reg := PackedInt32Array()          # region of each cell, -1 = rock

static func make(seed_: int, depth: int) -> Dictionary:
	for attempt in 200:
		var g: RefCounted = load("res://world/floor.gd").new()
		g.rng.seed = hash([seed_, depth, attempt])
		var f: Dictionary = g._try(depth)
		if not f.is_empty():
			f.seed = seed_
			return f
	push_error("no floor for seed %d" % seed_)
	return {}

func _r(a: int, b: int) -> int: return rng.randi_range(a, b)
func _pick(a: Array): return a[rng.randi_range(0, a.size() - 1)]
func _shuffle(a: Array) -> Array:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i); var t = a[i]; a[i] = a[j]; a[j] = t
	return a

func _try(depth: int) -> Dictionary:
	reg.resize(W * H); reg.fill(-1)
	# 1. the way down: a walk over the slots from the start to the boss
	var kinds := ["start", "fight", "fight", "shrine", "fight", "elite", "boss"]
	var way: Array[Vector2i] = [Vector2i(_r(0, COLS - 1), _r(0, ROWS - 1))]
	while way.size() < kinds.size():
		var open := []
		for d in DIRS:
			var n := way[-1] + d
			if n.x >= 0 and n.y >= 0 and n.x < COLS and n.y < ROWS and not way.has(n): open.append(n)
		if open.is_empty(): return {}
		way.append(_pick(open))
	var slots := {}
	var rooms := []
	var links := []
	for i in way.size():
		slots[way[i]] = i
		rooms.append({"id": i, "kind": kinds[i], "slot": way[i], "step": i})
		if i > 0: links.append([i - 1, i])
	# 2. rooms beside the way
	for k in ["merchant", "treasure", "fight"]:
		var spots := []
		for i in range(1, way.size() - 1):
			if k == "merchant" and i < 2: continue
			for d in DIRS:
				var n: Vector2i = way[i] + d
				if n.x >= 0 and n.y >= 0 and n.x < COLS and n.y < ROWS and not slots.has(n): spots.append([n, i])
		if spots.is_empty():
			if k == "fight": continue
			return {}
		var s: Array = _pick(spots)
		slots[s[0]] = rooms.size()
		links.append([s[1], rooms.size()])
		rooms.append({"id": rooms.size(), "kind": k, "slot": s[0], "step": s[1] + 1})
	# 3. sizes in cells
	for r in rooms:
		var w := _r(3, 4); var h := _r(3, 4)
		match r.kind:
			"start": w = 3; h = 3
			"shrine": w = 3; h = 3
			"merchant": w = _r(2, 3); h = _r(2, 3)
			"treasure": w = _r(2, 3); h = _r(2, 3)
			"elite": w = 4; h = 4
			"boss": w = 5; h = 5
		r.w = w; r.h = h
		r.x = r.slot.x * SLOT + _r(0, SLOT - 1 - w)
		r.y = r.slot.y * SLOT + _r(0, SLOT - 1 - h)
		for y in h:
			for x in w: reg[(r.y + y) * W + r.x + x] = r.id
	# 4. corridors and doors
	var halls := []
	var doors := []
	for l in links:
		var a: Dictionary = rooms[l[0]]; var b: Dictionary = rooms[l[1]]
		var hall := _corridor(a, b, rooms.size() + halls.size(), doors)
		if hall.is_empty(): return {}
		halls.append(hall)
	var f := {"seed": 0, "depth": depth, "theme": THEMES[(depth - 1) % THEMES.size()], "w": W, "h": H, "cell": CELL,
		"region": reg, "rooms": rooms, "halls": halls, "doors": doors}
	_furnish(f)
	return f

func _corridor(a: Dictionary, b: Dictionary, id: int, doors: Array) -> Dictionary:
	var across: bool = a.slot.y == b.slot.y             # side by side, else one below the other
	if (across and a.slot.x > b.slot.x) or (not across and a.slot.y > b.slot.y): var t := a; a = b; b = t
	var ka := "y" if across else "x"; var kb := "h" if across else "w"
	var pa: int; var pb: int
	var lo := maxi(a[ka], b[ka]); var hi := mini(a[ka] + a[kb], b[ka] + b[kb]) - 1
	if lo <= hi and rng.randf() < 0.65:
		pa = _r(lo, hi); pb = pa
	else:
		pa = _r(a[ka], a[ka] + a[kb] - 1); pb = _r(b[ka], b[ka] + b[kb] - 1)
	var s0: int = (a.x + a.w) if across else (a.y + a.h)
	var s1: int = (b.x if across else b.y) - 1
	if s1 < s0: return {}
	if pa != pb and s1 - s0 < 0: return {}
	var mid := _r(s0, s1)
	var cells: Array[Vector2i] = []
	for s in range(s0, mid + 1): cells.append(Vector2i(s, pa))
	var st := 1 if pb > pa else -1
	if pa != pb:
		for p in range(pa + st, pb + st, st): cells.append(Vector2i(mid, p))
	for s in range(mid + 1, s1 + 1): cells.append(Vector2i(s, pb))
	for i in cells.size():
		if not across: cells[i] = Vector2i(cells[i].y, cells[i].x)
		if cells[i].x < 0 or cells[i].y < 0 or cells[i].x >= W or cells[i].y >= H or reg[cells[i].y * W + cells[i].x] != -1: return {}
		reg[cells[i].y * W + cells[i].x] = id
	var d := 0 if across else 1
	for q in [[a, cells[0], d + 2], [b, cells[-1], d]]:     # direction from the corridor into the room
		var c: Vector2i = q[1]
		var into: Vector2i = DIRS[q[2]]
		doors.append({"id": doors.size(), "room": q[0].id, "hall": id, "cell": [c.x + into.x, c.y + into.y], "dir": (q[2] + 2) % 4,
			"x": (c.x + 0.5 + into.x * 0.5) * CELL, "z": (c.y + 0.5 + into.y * 0.5) * CELL, "axis": 0 if into.x != 0 else 1})
	return {"id": id, "a": a.id, "b": b.id, "cells": cells}

# ------------------------------------------------------------------ walls, light, things, places for monsters
func region(x: int, y: int) -> int: return -1 if x < 0 or y < 0 or x >= W or y >= H else reg[y * W + x]

func _furnish(f: Dictionary) -> void:
	var walls := []; var torches := []; var props := []; var is_door := {}
	for d in f.doors:
		is_door[Vector3i(d.cell[0], d.cell[1], d.dir)] = d.id
		var v: Vector2i = DIRS[d.dir]
		is_door[Vector3i(d.cell[0] + v.x, d.cell[1] + v.y, (d.dir + 2) % 4)] = d.id
	for r in f.rooms:
		r.doors = []
		for d in f.doors:
			if d.room == r.id: r.doors.append(d.id)
		var n := 0
		var odd := _r(0, 1)
		for w in _edges(r):
			var k := "plain"
			if is_door.has(w): k = "door"
			else:
				n += 1
				if n % 2 == odd: k = "torch"
				else: k = _pick(["arch", "arch", "shelves", "plain"]) if r.kind != "treasure" else "shelves"
			_wall(walls, torches, r.id, w, k)
		_props(f, r, props, is_door)
	for h in f.halls:
		var n := _r(0, 1)
		for c in h.cells:
			for d in 4:
				var e := Vector3i(c.x, c.y, d)
				if region(c.x + DIRS[d].x, c.y + DIRS[d].y) == h.id: continue
				var k := "door" if is_door.has(e) else "plain"
				if k == "plain":
					n += 1
					if n % 4 == 1: k = "torch"
					elif n % 4 == 3: k = "arch"
				_wall(walls, torches, h.id, e, k)
	f.walls = walls; f.torches = torches; f.props = props

func _edges(r: Dictionary) -> Array:
	var o := []
	for x in r.w: o.append(Vector3i(r.x + x, r.y, 3))
	for y in r.h: o.append(Vector3i(r.x + r.w - 1, r.y + y, 0))
	for x in r.w: o.append(Vector3i(r.x + r.w - 1 - x, r.y + r.h - 1, 1))
	for y in r.h: o.append(Vector3i(r.x, r.y + r.h - 1 - y, 2))
	return o

func _wall(walls: Array, torches: Array, id: int, e: Vector3i, k: String) -> void:
	var v := DIRS[e.z]
	var x := (e.x + 0.5 + v.x * 0.5) * CELL; var z := (e.y + 0.5 + v.y * 0.5) * CELL
	walls.append({"region": id, "cell": [e.x, e.y], "dir": e.z, "x": x, "z": z, "kind": "plain" if k == "torch" else k})
	if k == "torch":
		torches.append({"region": id, "x": x - v.x * 0.72, "y": 2.16, "z": z - v.y * 0.72, "dir": e.z, "kind": "torch", "cell": [e.x, e.y]})

func _props(f: Dictionary, r: Dictionary, props: Array, is_door: Dictionary) -> void:
	var x0: float = r.x * CELL; var z0: float = r.y * CELL; var x1: float = x0 + r.w * CELL; var z1: float = z0 + r.h * CELL
	var mid := Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5)
	r.cx = mid.x; r.cz = mid.y
	var taken: Array = []                                  # [Vector2, radius]
	for i in r.doors:
		var d: Dictionary = f.doors[i]
		var into: Vector2i = -DIRS[d.dir]
		taken.append([Vector2(d.x + into.x * 1.2, d.z + into.y * 1.2), 1.5])
	var put := func(kind: String, p: Vector2, yaw: float, rad: float, extra := {}) -> void:
		var o := {"id": props.size(), "kind": kind, "x": snappedf(p.x, 0.01), "z": snappedf(p.y, 0.01), "yaw": snappedf(yaw, 0.001), "r": rad, "region": r.id}
		o.merge(extra)
		props.append(o); taken.append([p, maxf(rad, 0.3)])
	var free := func(p: Vector2, rad: float) -> bool:
		for t in taken:
			if (t[0] as Vector2).distance_to(p) < float(t[1]) + rad: return false
		return true
	# towards which a thing on the main axis looks: the first door
	var face := func() -> float:
		var d: Dictionary = f.doors[r.doors[0]]
		return atan2(d.x - mid.x, d.z - mid.y) if r.w == 0 else snappedf(atan2(d.x - mid.x, d.z - mid.y), PI / 2)
	match r.kind:
		"shrine": put.call("shrine", mid, face.call(), 1.05)
		"merchant": put.call("stall", mid, face.call(), 1.0)
		"treasure": put.call("chest", mid, face.call(), 0.55, {"tier": 1})
		"start":                                               # the four of them got up from here
			for s in _shuffle([Vector2(-2.7, -2.2), Vector2(2.7, -2.2), Vector2(2.7, 2.2), Vector2(-2.7, 2.2)]):
				if free.call(mid + s, 0.95): put.call("coffin", mid + s, (0.3 if s.x * s.y > 0 else -0.35), 1.0)
	if r.kind in ["fight", "elite"] and r.w >= 4 and r.h >= 4:
		for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			put.call("pillar", mid + s * CELL, 0.0, 0.62)
	if r.kind == "boss":
		for s in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			put.call("pillar", mid + s * CELL * 1.5, 0.0, 0.62)
	if r.kind in ["fight", "elite", "start", "boss"]: props.append({"id": props.size(), "kind": "wheel", "x": mid.x, "z": mid.y, "yaw": 0.0, "r": 0.0, "region": r.id})
	# along the walls: corners first
	var corners := [Vector2(x0 + 0.95, z0 + 0.95), Vector2(x1 - 0.95, z0 + 0.95), Vector2(x1 - 0.95, z1 - 0.95), Vector2(x0 + 0.95, z1 - 0.95)]
	_shuffle(corners)
	for c in corners:
		var k: String = _pick(["candles", "candles", "urn", "bones", "urn"])
		if free.call(c, 0.3): put.call(k, c, rng.randf() * TAU, 0.0 if k == "candles" else 0.42 if k == "urn" else 0.0)
		if k == "urn" and rng.randf() < 0.6:
			var c2: Vector2 = c + (mid - c).normalized().rotated(1.1) * 0.75
			if free.call(c2, 0.3): put.call("urn", c2, rng.randf() * TAU, 0.42)
	for i in (_r(2, 4) if r.kind in ["fight", "elite", "boss"] else 1):
		for t in 12:
			var e: Vector3i = _pick(_edges(r))
			if is_door.has(e): continue
			var v := Vector2(DIRS[e.z])
			var along := Vector2(-v.y, v.x)
			var k: String = _pick(["coffin", "bones", "bones", "candles"])
			var p := Vector2((e.x + 0.5) * CELL, (e.y + 0.5) * CELL) + v * (0.42 if k == "coffin" else 0.8) + along * rng.randf_range(-0.7, 0.7)
			var rad := 0.95 if k == "coffin" else 0.5
			if not free.call(p, rad): continue
			put.call(k, p, atan2(along.x, along.y) if k == "coffin" else rng.randf() * TAU, rad if k == "coffin" else 0.0)
			break
	# places to stand for monsters: away from the doors and from things
	var spawns := []
	for t in 600:
		if spawns.size() >= 14: break
		var p := Vector2(rng.randf_range(x0 + 1.1, x1 - 1.1), rng.randf_range(z0 + 1.1, z1 - 1.1))
		var ok := true
		for i in r.doors:
			var d: Dictionary = f.doors[i]
			if Vector2(d.x, d.z).distance_to(p) < 4.0: ok = false
		if not ok or not free.call(p, 0.6): continue
		for s in spawns:
			if Vector2(s[0], s[1]).distance_to(p) < 1.3: ok = false
		if ok: spawns.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01)])
	r.spawns = spawns

# ------------------------------------------------------------------ questions about a floor
static func cell_of(p: Vector3) -> Vector2i: return Vector2i(floori(p.x / CELL), floori(p.z / CELL))
static func region_at(f: Dictionary, p: Vector3) -> int:
	var c := cell_of(p)
	return -1 if c.x < 0 or c.y < 0 or c.x >= f.w or c.y >= f.h else f.region[c.y * f.w + c.x]
static func room_of_kind(f: Dictionary, kind: String) -> Dictionary:
	for r in f.rooms:
		if r.kind == kind: return r
	return {}
