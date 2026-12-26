extends RefCounted
## One room as plain data, the same on every machine for the same description. No nodes, no pictures.
## Format of the result: ARCHITECTURE.md, "A room". Shapes come from world/shapes.txt.

const Files := preload("res://core/files.gd")
const TILE := 1.5
const LEVEL := 0.9
const MARGIN := 4                                              # tiles of rock around the inside, where the passages are cut
const PASSAGE := 6.0                                           # metres between the two doorways of a passage
const ROCK := 99.0
const PIT := -99.0
const DOOR_HALF := 0.86
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const LETTERS := "IABC"

## What a thing is to whoever walks and shoots: r radius it blocks (0: nothing), h height, "long" half length along its own x, hp when it can break.
const THINGS := {
	"pillar": {"r": 0.5, "h": 3.0}, "cover": {"r": 0.34, "h": 1.05, "long": 0.45}, "coffin": {"r": 0.5, "h": 0.85, "long": 0.65},
	"urn": {"r": 0.32, "h": 0.8, "hp": 1}, "keg": {"r": 0.36, "h": 0.95, "hp": 1}, "spikes": {"r": 0.0, "h": 0.0}, "bones": {"r": 0.0, "h": 0.0},
	"candles": {"r": 0.0, "h": 0.0}, "wheel": {"r": 0.0, "h": 0.0}, "shrine": {"r": 0.95, "h": 2.0}, "stall": {"r": 0.45, "h": 1.0, "long": 0.6}, "chest": {"r": 0.45, "h": 0.6}}
const CHARS := {"o": "pillar", "c": "cover", "C": "cover", "k": "coffin", "K": "coffin", "u": "urn", "x": "keg", "s": "spikes", "b": "bones", "l": "candles", "w": "wheel", "S": "shrine", "M": "stall", "H": "chest"}

static var _shapes := {}

static func shapes() -> Dictionary:
	if _shapes.is_empty():
		var cur := {}
		for line in Files.text("world/shapes.txt").split("\n"):
			if line.begins_with("= "):
				var w := line.split(" ", false)
				cur = {"name": w[1], "for": [], "high": 0, "map": [], "things": []}
				for i in range(2, w.size()):
					if w[i] == "high": cur.high = int(w[i + 1]); break
					cur.for.append(w[i])
				_shapes[w[1]] = cur
			elif not cur.is_empty() and line.length() > 4 and not line.begins_with(" "):
				var w := line.split(" ", false)
				cur.map.append(w[0]); cur.things.append(w[1])
	return _shapes

static func shapes_for(kind: String) -> Array:
	var o := []
	for n in shapes():
		if shapes()[n].for.has(kind): o.append(n)
	return o

static func doors_of(shape: String) -> int:                    # ways out of a shape
	var s := "".join(shapes()[shape].map); var n := 0
	for c in "ABC": n += 1 if s.contains(c) else 0
	return n

## spec: {shape, seed, kind, step, exits, ...}; everything else in it is kept in .spec for the others
static func make(spec: Dictionary) -> Dictionary:
	var g: RefCounted = load("res://world/room.gd").new()
	return g._make(spec)

var rng := RandomNumberGenerator.new()
var R := {}

func _pick(a: Array): return a[rng.randi_range(0, a.size() - 1)]

func _make(spec: Dictionary) -> Dictionary:
	rng.seed = hash([spec.seed, spec.shape])
	var s: Dictionary = shapes()[spec.shape]
	var flip := rng.randf() < 0.5
	var iw: int = s.map[0].length() - 2; var ih: int = s.map.size() - 2
	var W := iw + MARGIN * 2; var H := ih + MARGIN * 2
	var hgt := PackedFloat32Array(); hgt.resize(W * H); hgt.fill(ROCK)
	var ramp := PackedByteArray(); ramp.resize(W * H)              # 0 or 1 + direction uphill
	var pas := PackedByteArray(); pas.resize(W * H)                # 0 the room, 1 + door id a passage
	R = {"spec": spec, "w": W, "h": H, "hgt": hgt, "ramp": ramp, "pas": pas, "storeys": 1 + int(s.high), "doors": [], "walls": [], "piers": [], "torches": [], "things": [], "liked": [],
		"inner": Rect2(MARGIN * TILE, MARGIN * TILE, iw * TILE, ih * TILE)}
	var at := func(rows: Array, x: int, y: int) -> String:          # one character, mirrored when the seed says so
		var c: String = rows[y + 1][iw - x if flip else x + 1]
		return {"<": ">", ">": "<"}.get(c, c) if flip else c
	var level := {}
	for y in ih:
		for x in iw:
			var c: String = at.call(s.map, x, y); var i := (y + MARGIN) * W + x + MARGIN
			if c in ".12_-": hgt[i] = {".": 0.0, "1": LEVEL, "2": LEVEL * 2, "_": -LEVEL, "-": PIT}[c]
			elif c in "><^v": level[Vector2i(x, y)] = {">": 0, "v": 1, "<": 2, "^": 3}[c]
	for t in level:                                              # stairs begin at the level behind them
		var d: int = level[t]; var b: Vector2i = t - DIRS[d]; var i: int = (t.y + MARGIN) * W + t.x + MARGIN
		hgt[i] = hgt[(b.y + MARGIN) * W + b.x + MARGIN]; ramp[i] = d + 1
	# doors and passages
	for id in LETTERS.length():
		if id > int(spec.get("exits", 3)): continue
		for q in _door_cells(s.map, LETTERS[id], iw, ih, flip):
			var d: int = q[1]; var c: Vector2i = q[0]                    # c: the cell inside, in blocks of 2 x 2 tiles; d: the way out
			var v := DIRS[d]; var y0: float = hgt[(c.y * 2 + MARGIN) * W + c.x * 2 + MARGIN]
			var mid := Vector2(MARGIN + c.x * 2 + 1 + v.x, MARGIN + c.y * 2 + 1 + v.y) * TILE
			R.doors.append({"id": id, "x": mid.x, "y": y0, "z": mid.y, "dir": d})
			for k in [1, 2]:
				for dx in 2:
					for dy in 2:
						var i: int = ((c.y + v.y * k) * 2 + MARGIN + dy) * W + (c.x + v.x * k) * 2 + MARGIN + dx
						hgt[i] = y0; pas[i] = id + 1
	R.hgt = hgt; R.ramp = ramp; R.pas = pas
	R.doors.sort_custom(func(a, b): return a.id < b.id)
	_walls()
	var chars := {}
	for y in ih:
		for x in iw:
			var c: String = at.call(s.things, x, y)
			if c == ".": continue
			var p := Vector2(MARGIN + x + 0.5, MARGIN + y + 0.5) * TILE
			var h := height(R, p.x, p.y)
			if c == "m": R.liked.append([p.x, h, p.y])
			elif c == "E": R.boss = [p.x, h, p.y]
			else: _put(CHARS[c], p, h, 0.0 if c in "ckSMH" else PI / 2 if c == "C" else (PI / 2 if c == "K" else rng.randf() * TAU), c)
	_dress()
	return R

func _door_cells(map: Array, letter: String, iw: int, ih: int, flip: bool) -> Array:
	for x in range(0, iw, 2):
		var m := iw - 2 - x if flip else x
		if map[0][x + 1] == letter: return [[Vector2i(m / 2, 0), 3]]
		if map[ih + 1][x + 1] == letter: return [[Vector2i(m / 2, ih / 2 - 1), 1]]
	for y in range(0, ih, 2):
		if map[y + 1][0] == letter: return [[Vector2i(iw / 2 - 1 if flip else 0, y / 2), 0 if flip else 2]]
		if map[y + 1][iw + 1] == letter: return [[Vector2i(0 if flip else iw / 2 - 1, y / 2), 2 if flip else 0]]
	return []

func _put(kind: String, p: Vector2, h: float, yaw: float, _c := "") -> void:
	if kind == "wheel": h = 3.0 if R.storeys == 1 else 4.4
	var a := yaw + (rng.randf_range(-0.12, 0.12) if kind in ["cover", "coffin"] else 0.0)
	R.things.append({"id": R.things.size(), "kind": kind, "x": snappedf(p.x, 0.01), "y": snappedf(h, 0.01), "z": snappedf(p.y, 0.01), "yaw": snappedf(a, 0.001)})

func _cell(x: int, y: int) -> int:                             # 0 rock, 1 the room, 2 + door a passage
	var i := y * 2 * int(R.w) + x * 2
	if x < 0 or y < 0 or x * 2 >= R.w or y * 2 >= R.h or R.hgt[i] == ROCK: return 0
	return 1 + R.pas[i]

func _walls() -> void:
	var edges := []; var corners := {}
	var door_at := {}
	for d in R.doors:
		var v := DIRS[d.dir]; door_at[Vector2i(roundi(d.x * 2), roundi(d.z * 2))] = "door"
		door_at[Vector2i(roundi((d.x + v.x * PASSAGE) * 2), roundi((d.z + v.y * PASSAGE) * 2))] = "far"
	for y in R.h / 2:
		for x in R.w / 2:
			var a := _cell(x, y)
			if a == 0: continue
			for d in 4:
				var v := DIRS[d]
				if _cell(x + v.x, y + v.y) == a: continue
				var wx: float = (x + 0.5 + v.x * 0.5) * 3.0; var wz: float = (y + 0.5 + v.y * 0.5) * 3.0
				var k: String = door_at.get(Vector2i(roundi(wx * 2), roundi(wz * 2)), "plain")
				if k == "door" and a > 1: continue                         # a doorway stands once
				var e := {"x": wx, "z": wz, "dir": d, "kind": k, "in": a - 1, "base": _base(x, y)}
				if a == 1 and k == "plain": edges.append(e)
				R.walls.append(e)
				for s in [-1.5, 1.5]:
					var c := Vector2(wx + absi(v.y) * s, wz + absi(v.x) * s)
					corners[c] = corners.get(c, false) or a == 1
	for c in corners: R.piers.append([c.x, c.y, corners[c]])
	# torches: as far from each other as they can be, eight at most
	var taken: Array[Vector2] = []
	for d in R.doors: taken.append(Vector2(d.x, d.z))
	var i := rng.randi_range(0, edges.size() - 1)
	for n in 8:
		if n > 0:
			var best := 5.0; i = -1
			for j in edges.size():
				if edges[j].kind != "plain": continue
				var m := 99.0
				for t in taken.size(): m = minf(m, taken[t].distance_to(Vector2(edges[j].x, edges[j].z)) + (2.5 if t < R.doors.size() else 0.0))
				if m > best: best = m; i = j
			if i < 0: break
		var e: Dictionary = edges[i]; e.kind = "torch"
		taken.append(Vector2(e.x, e.z))
	for e in R.walls:
		if e.in > 0 and e.kind == "plain" and not R.torches.any(func(t): return t.in == e.in): e.kind = "torch"   # one in every passage
		if e.kind == "torch":
			var v := DIRS[e.dir]
			R.torches.append({"x": e.x - v.x * 0.72, "y": 2.16 + e.base, "z": e.z - v.y * 0.72, "in": e.in})
		elif e.kind == "plain" and e.in == 0: e.kind = _pick(["arch", "arch", "shelves", "arch", "plain"])

func _base(x: int, y: int) -> float:                            # how high the floor stands along the wall of a cell
	var h := 0.0
	for dx in 2:
		for dy in 2: h = maxf(h, R.hgt[(y * 2 + dy) * R.w + x * 2 + dx])
	return h

func _dress() -> void:                                          # bones and candles where nobody walks
	for e in R.walls:
		if e.in != 0 or e.kind in ["door", "far"] or rng.randf() > 0.3: continue
		var v := Vector2(DIRS[e.dir]); var p := Vector2(e.x, e.z) - v * 0.85 + Vector2(v.y, v.x) * rng.randf_range(-0.8, 0.8)
		var h := height(R, p.x, p.y)
		if h < -10.0 or is_ramp(R, p.x, p.y): continue
		if R.things.any(func(t): return Vector2(t.x, t.z).distance_to(p) < 1.2): continue
		_put("bones" if rng.randf() < 0.6 else "candles", p, h, atan2(-v.x, -v.y))

# ------------------------------------------------------------------ questions about a room
static func height(r: Dictionary, x: float, z: float) -> float:
	var tx := floori(x / TILE); var tz := floori(z / TILE)
	if tx < 0 or tz < 0 or tx >= r.w or tz >= r.h: return ROCK
	var i: int = tz * r.w + tx; var h: float = r.hgt[i]
	match r.ramp[i]:
		0: return h
		1: return h + LEVEL * (x / TILE - tx)
		2: return h + LEVEL * (z / TILE - tz)
		3: return h + LEVEL * (1.0 - x / TILE + tx)
	return h + LEVEL * (1.0 - z / TILE + tz)

static func is_ramp(r: Dictionary, x: float, z: float) -> bool:
	var i := floori(z / TILE) * int(r.w) + floori(x / TILE)
	return i >= 0 and i < r.ramp.size() and r.ramp[i] > 0

static func passage_at(r: Dictionary, x: float, z: float) -> int:   # -1 the room itself, else the door whose passage this is
	var i := floori(z / TILE) * int(r.w) + floori(x / TILE)
	return int(r.pas[i]) - 1 if i >= 0 and i < r.pas.size() else -1

static func door(r: Dictionary, id: int) -> Dictionary:
	for d in r.doors:
		if d.id == id: return d
	return {}

## A place in the frame of a door: x to the right when leaving, y up from its sill, z metres outwards (0..PASSAGE is the passage)
static func to_door(d: Dictionary, p: Vector3) -> Vector3:
	var v := Vector2(DIRS[d.dir]); var q := Vector2(p.x - d.x, p.z - d.z)
	return Vector3(q.dot(Vector2(-v.y, v.x)), p.y - d.y, q.dot(v))
static func from_door(d: Dictionary, q: Vector3) -> Vector3:
	var v := Vector2(DIRS[d.dir]); var p := v * q.z + Vector2(-v.y, v.x) * q.x
	return Vector3(d.x + p.x, d.y + q.y, d.z + p.y)
## Yaw of somebody who walks out through a door (0 looks along -z)
static func yaw_out(d: Dictionary) -> float:
	var v := DIRS[d.dir]; return atan2(-v.x, -v.y)

## Leaving a through door k is entering b through its door 0: the passage is the same one. Returns [place, change of yaw].
static func carry(a: Dictionary, k: int, b: Dictionary, p: Vector3) -> Array:
	var da := door(a, k); var db := door(b, 0); var q := to_door(da, p)
	return [from_door(db, Vector3(-q.x, q.y, PASSAGE - q.z)), wrapf(yaw_out(db) + PI - yaw_out(da), -PI, PI)]
