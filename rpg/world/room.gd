extends RefCounted
## One room as plain data, the same on every machine for the same description. No nodes, no pictures.
## Format of the result: ARCHITECTURE.md, "A room". Shapes come from world/shapes.txt, hand-made places from places/*.gd (rpg/place.gd puts them among the shapes with "hand": true: never mirrored, up to
## eleven doors, doors in blocks of rock in the middle too, lights and things where the file says).

const Files := preload("res://core/files.gd")
const TILE := 1.5
const LEVEL := 0.9
const BLOCK := 3.0                                             # walls stand on a grid of 2 x 2 tiles
const MARGIN := 4                                              # tiles of rock around the inside, where the passages are cut
const PASSAGE := 6.0                                           # metres between the two doorways of a passage
const ROCK := 99.0
const PIT := -99.0
const DOOR_HALF := 0.86
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const LETTERS := "IABCDEFGHJK"

## What a thing is to whoever walks and shoots: r radius it blocks (0: nothing), h height, "long" half length along its own x, hp when it can break.
const THINGS := {
	"pillar": {"r": 0.5, "h": 3.0}, "cover": {"r": 0.34, "h": 1.05, "long": 0.45}, "coffin": {"r": 0.5, "h": 0.85, "long": 0.65},
	"urn": {"r": 0.32, "h": 0.8, "hp": 1}, "keg": {"r": 0.36, "h": 0.95, "hp": 1}, "spikes": {"r": 0.0, "h": 0.0}, "bones": {"r": 0.0, "h": 0.0},
	"candles": {"r": 0.0, "h": 0.0}, "wheel": {"r": 0.0, "h": 0.0}, "shrine": {"r": 0.95, "h": 2.0}, "stall": {"r": 0.45, "h": 1.0, "long": 0.6}, "chest": {"r": 0.45, "h": 0.6},
	"grave": {"r": 0.22, "h": 1.15, "long": 0.22}, "cross": {"r": 0.24, "h": 1.7}, "fence": {"r": 0.10, "h": 1.35, "long": 0.65}, "tree": {"r": 0.42, "h": 5.0}, "angel": {"r": 0.55, "h": 3.2}, "ruin": {"r": 0.5, "h": 2.6}, "fount": {"r": 1.35, "h": 1.0}}
const CHARS := {"o": "pillar", "c": "cover", "C": "cover", "k": "coffin", "K": "coffin", "u": "urn", "x": "keg", "s": "spikes", "b": "bones", "l": "candles", "w": "wheel", "S": "shrine", "M": "stall", "H": "chest",
	"g": "grave", "+": "cross", "f": "fence", "F": "fence", "t": "tree", "a": "angel", "r": "ruin", "O": "fount"}

static var _shapes := {}

static func shapes() -> Dictionary:
	if _shapes.is_empty():
		var cur := {}
		for line in Files.text("world/shapes.txt").split("\n"):
			if line.begins_with("@ ") and not cur.is_empty(): cur.spots.append(line.split(" ", false).slice(1))
			elif line.begins_with("roof ") and not cur.is_empty():
				var g := line.trim_prefix("roof ").split("/"); cur.roof = [Array(g[0].split(" ", false)).map(func(q): return int(q)), Array(g[1].split(" ", false)).map(func(q): return int(q)), Array(g[2].split(" ", false))]
			elif line.begins_with("= "):
				var w := line.split(" ", false)
				cur = {"name": w[1], "for": [], "high": 0, "map": [], "things": [], "spots": [], "roof": [], "sky": "", "big": false, "look": ""}
				for i in range(2, w.size()):
					if w[i] == "high":
						cur.high = int(w[i + 1])
						for j in range(i + 2, w.size()):
							if w[j] == "big": cur.big = true
							elif w[j].begins_with("sky:"): cur.sky = w[j].substr(4)
							elif w[j].begins_with("look:"): cur.look = w[j].substr(5)
						break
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

## The large places (36 m across and more), and which of them lie outside
static func large(shape: String) -> bool: return shapes().has(shape) and shapes()[shape].big
static func outside(shape: String) -> bool: return shapes().has(shape) and shapes()[shape].sky != ""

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
	var hand: bool = s.get("hand", false); var flip := rng.randf() < 0.5 and not hand
	var iw: int = s.map[0].length() - 2; var ih: int = s.map.size() - 2
	var W := iw + MARGIN * 2; var H := ih + MARGIN * 2
	var hgt := PackedFloat32Array(); hgt.resize(W * H); hgt.fill(ROCK)
	var ramp := PackedByteArray(); ramp.resize(W * H)              # 0 or 1 + direction uphill
	var pas := PackedByteArray(); pas.resize(W * H)                # 0 the room, 1 + door id a passage
	R = {"spec": spec, "w": W, "h": H, "hgt": hgt, "ramp": ramp, "pas": pas, "storeys": 1 + int(s.high), "doors": [], "walls": [], "piers": [], "torches": [], "things": [], "liked": [], "packs": [], "goals": [], "sky": s.sky, "big": s.big, "look": s.look, "hand": hand, "fires": s.get("fires", []), "front": s.get("front", true), "hard": [], "grass": [], "grid": {},
		"inner": Rect2(MARGIN * TILE, MARGIN * TILE, iw * TILE, ih * TILE)}
	var at := func(rows: Array, x: int, y: int) -> String:          # one character, mirrored when the seed says so
		var c: String = rows[y + 1][iw - x if flip else x + 1]
		return {"<": ">", ">": "<"}.get(c, c) if flip else c
	var level := {}
	for y in ih:
		for x in iw:
			var c: String = at.call(s.map, x, y); var i := (y + MARGIN) * W + x + MARGIN
			if c in ".,_-": hgt[i] = {".": 0.0, ",": 0.0, "_": -LEVEL, "-": PIT}[c]
			elif c.is_valid_int(): hgt[i] = LEVEL * int(c)            # 1 to 9
			if c == ",": R.grass.append(i)
			elif c in "><^v": level[Vector2i(x, y)] = {">": 0, "v": 1, "<": 2, "^": 3}[c]
	for t in level:                                              # stairs begin at the level behind them
		var d: int = level[t]; var b: Vector2i = t - DIRS[d]; var i: int = (t.y + MARGIN) * W + t.x + MARGIN; var up := 0.0
		while level.get(b, -1) == d: b -= DIRS[d]; up += LEVEL          # two flights, one after the other
		hgt[i] = hgt[(b.y + MARGIN) * W + b.x + MARGIN] + up; ramp[i] = d + 1
	# doors and passages
	for id in LETTERS.length():
		if id > int(spec.get("exits", 3)) and not hand: continue
		var cells := _door_cells(s.map, LETTERS[id], iw, ih, flip); if cells.is_empty() and hand: cells = _inner_door(s.map, LETTERS[id], iw, ih)
		for q in cells:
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
	if s.roof: _grid(s, flip)
	for y in ih:
		for x in iw:
			var c: String = at.call(s.things, x, y)
			if c == ".": continue
			var p := Vector2(MARGIN + x + 0.5, MARGIN + y + 0.5) * TILE
			var h := height(R, p.x, p.y)
			if c == "m": R.liked.append([p.x, h, p.y])
			elif c == "E": R.boss = [p.x, h, p.y]
			else: _put(CHARS[c], p, h, 0.0 if c in "ckSMHfgaO+" else PI / 2 if c in "CKF" else rng.randf() * TAU, c)
	for q: PackedStringArray in s.spots:                             # who lives here, and what there is to do
		var v := []
		for i in range(1, q.size()):
			if q[i].contains(","):
				var c := q[i].split(","); var x := (iw - 1 - int(c[0]) if flip else int(c[0])); var m := Vector2(MARGIN + x + 0.5, MARGIN + int(c[1]) + 0.5) * TILE; v.append([m.x, height(R, m.x, m.y), m.y])
		if q[0] == "goal": R.goals.append({"kind": q[1], "at": v[0]})
		else: R.packs.append({"at": v[0], "habit": q[0], "to": v[1] if v.size() > 1 else null, "size": int(q[-1])}); if R.liked.size() < 16: R.liked.append(v[0])
	for t: Array in s.get("extra", []):                                # [kind, x, y (inner tiles, fractions too), yaw]
		var m := Vector2(MARGIN + t[1] + 0.5, MARGIN + t[2] + 0.5) * TILE; _put(t[0], m, height(R, m.x, m.y), t[3], "hand")
	for q: Array in s.get("blocks", []):                               # [x, y, wide, deep, high]: what the place's own build() sets there is solid
		var m := Vector2(MARGIN + q[0], MARGIN + q[1]) * TILE; var g := height(R, m.x + 0.1, m.y + 0.1); R.hard.append([Rect2(m, Vector2(q[2], q[3]) * TILE), (g if absf(g) < 50.0 else 0.0) + q[4]])
	if not hand or s.get("litter", false): _dress()
	return R

## A door into a block of rock inside a hand-made map: "AA" along the edge of the block that is to be entered, floor before it, two more blocks of rock behind it for the passage
func _inner_door(map: Array, letter: String, iw: int, ih: int) -> Array:
	for y in ih:
		for x in iw:
			if map[y + 1][x + 1] != letter: continue
			var level: bool = x + 1 < iw and map[y + 1][x + 2] == letter
			for d in ([1, 3] if level else [0, 2]):
				var o := Vector2i(x, y) - DIRS[d]
				if o.x < 0 or o.y < 0 or o.x >= iw or o.y >= ih or not map[o.y + 1][o.x + 1] in ".,123456789_": continue
				return [[Vector2i(o.x / 2, o.y / 2), d]]
	return []

func _door_cells(map: Array, letter: String, iw: int, ih: int, flip: bool) -> Array:
	for x in range(0, iw, 2):
		var m := iw - 2 - x if flip else x
		if map[0][x + 1] == letter: return [[Vector2i(m / 2, 0), 3]]
		if map[ih + 1][x + 1] == letter: return [[Vector2i(m / 2, ih / 2 - 1), 1]]
	for y in range(0, ih, 2):
		if map[y + 1][0] == letter: return [[Vector2i(iw / 2 - 1 if flip else 0, y / 2), 0 if flip else 2]]
		if map[y + 1][iw + 1] == letter: return [[Vector2i(0 if flip else iw / 2 - 1, y / 2), 2 if flip else 0]]
	return []

## Bays of a large place: which stretch of it has which vault. R.grid = {xs, zs: the lines between them in metres, roof: rows of letters, one a bay: l low, h high, o open to the sky}. Where bays meet stands a pillar.
func _grid(s: Dictionary, flip: bool) -> void:
	var lines := []; var rows: Array = s.roof[2].duplicate()
	for k in 2:
		var w: Array = s.roof[k].duplicate(); if k == 0 and flip: w.reverse()
		var l := [MARGIN * TILE]; for q: int in w: l.append(l[-1] + q * BLOCK)
		lines.append(l)
	if flip: for i in rows.size(): rows[i] = str(rows[i]).reverse()
	R.grid = {"xs": lines[0], "zs": lines[1], "roof": rows}
	for j in range(1, lines[1].size() - 1):
		for i in range(1, lines[0].size() - 1):
			var x: float = lines[0][i]; var z: float = lines[1][j]; var open := true; var rock := false; var lo := 99.0
			for q: Vector2i in [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
				if str(rows[j + q.y])[i + q.x] != "o": open = false
				var h := height(R, x + q.x * 0.5 + 0.25, z + q.y * 0.5 + 0.25); rock = rock or h > 50.0
				if h > -50.0: lo = minf(lo, h)
			if open or rock: continue
			_put("pillar", Vector2(x, z), lo if lo < 50.0 else -12.0, 0.0); R.things[-1].tall = 15.0; if lo > 50.0: R.things[-1].deep = true

func _put(kind: String, p: Vector2, h: float, yaw: float, _c := "") -> void:
	if kind == "wheel": h = 3.0 if R.storeys == 1 else 4.4
	var a := yaw + (rng.randf_range(-0.12, 0.12) if kind in ["cover", "coffin"] and _c != "hand" else 0.0)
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
	for n in (22 if R.big else 8) if R.fires.is_empty() else 0:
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
	for q: Array in R.fires:                                         # the piece of wall nearest to that tile
		var at := Vector2(MARGIN + q[0] + 0.5, MARGIN + q[1] + 0.5) * TILE; var near: Dictionary = {}; var bd := 9.0
		for e: Dictionary in edges: var d := at.distance_to(Vector2(e.x, e.z)); if e.kind == "plain" and d < bd: bd = d; near = e
		if near: near.kind = "torch"
	for e in R.walls:
		if e.in > 0 and e.kind == "plain" and not R.torches.any(func(t): return t.in == e.in): e.kind = "torch"   # one in every passage
		if e.kind == "torch":
			var v := DIRS[e.dir]
			R.torches.append({"x": e.x - v.x * 0.72, "y": 2.16 + e.base, "z": e.z - v.y * 0.72, "in": e.in})
		elif e.kind == "plain" and e.in == 0 and R.look != "" and R.look != "nave": e.kind = _pick(["arch", "shelves"] if R.look == "books" else ["arch", "plain", "plain"])
		elif e.kind == "plain" and e.in == 0: e.kind = _pick(["arch", "arch", "shelves", "arch", "plain"])

func _base(x: int, y: int) -> float:                            # how high the floor stands along the wall of a cell
	var h := 0.0
	for dx in 2:
		for dy in 2: h = maxf(h, R.hgt[(y * 2 + dy) * R.w + x * 2 + dx])
	return h

func _dress() -> void:                                          # bones and candles where nobody walks
	for e in R.walls:
		if e.in != 0 or e.kind in ["door", "far"] or rng.randf() > (0.16 if R.big else 0.3): continue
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

## Leaving a through door k is entering b through its door j (0 in rolled rooms): the passage is the same one. Returns [place, change of yaw].
static func carry(a: Dictionary, k: int, b: Dictionary, p: Vector3, j := 0) -> Array:
	var da := door(a, k); var db := door(b, j); var q := to_door(da, p)
	return [from_door(db, Vector3(-q.x, q.y, PASSAGE - q.z)), wrapf(yaw_out(db) + PI - yaw_out(da), -PI, PI)]
