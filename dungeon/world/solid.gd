extends RefCounted
## What one cannot walk through: walls, door posts, closed doors, things. Circles against boxes on the floor plan; no physics engine.

const F := preload("res://world/floor.gd")
const THICK := 0.3

var f: Dictionary
var boxes := {}                        # cell -> Array[Rect2]
var rounds := {}                       # cell -> Array[Vector3] (x, z, radius)
var shut := {}                         # door id -> bool
var _door_at := {}                     # cell -> Array of door ids

func _init(floor_: Dictionary) -> void:
	f = floor_
	var corners := {}
	for w in f.walls:
		var c := Vector2i(w.cell[0], w.cell[1]); var v: Vector2i = F.DIRS[w.dir]
		var a := Vector2(w.x, w.z); var along := Vector2(absi(v.y), absi(v.x))
		if w.kind == "door":
			var m := (F.DOOR_HALF + 1.5) * 0.5; var hw := (1.5 - F.DOOR_HALF) * 0.5
			for s in [-1.0, 1.0]: _box(c, a + along * m * s, along * hw + Vector2(absi(v.x), absi(v.y)) * THICK)
		else: _box(c, a, along * 1.5 + Vector2(absi(v.x), absi(v.y)) * THICK)
		for s in [-1.5, 1.5]: corners[Vector2i((a + along * s) / F.CELL * 2.0)] = a + along * s
	for k in corners:
		for dx in [-1, 0]:
			for dy in [-1, 0]: _box(Vector2i((corners[k] / F.CELL).round()) + Vector2i(dx, dy), corners[k], Vector2(0.42, 0.42))
	for p in f.props:
		if p.r > 0.0: _round(Vector3(p.x, p.z, p.r) if p.kind != "coffin" else Vector3(p.x, p.z, 0.62), p)
	for d in f.doors:
		shut[d.id] = true
		var c := Vector2i(d.cell[0], d.cell[1])
		for q in [c, c + F.DIRS[d.dir]]:
			if not _door_at.has(q): _door_at[q] = []
			_door_at[q].append(d.id)

func _box(c: Vector2i, mid: Vector2, half: Vector2) -> void:
	if not boxes.has(c): boxes[c] = []
	boxes[c].append(Rect2(mid - half, half * 2.0))

func _round(o: Vector3, p: Dictionary) -> void:
	var list := [o]
	if p.kind == "coffin":                                # a long thing: two circles
		var d := Vector2(sin(p.yaw), cos(p.yaw)) * 0.6
		list = [Vector3(o.x + d.x, o.y + d.y, 0.56), Vector3(o.x - d.x, o.y - d.y, 0.56), Vector3(o.x, o.y, 0.5)]
	elif p.kind == "stall":
		var d := Vector2(cos(p.yaw), -sin(p.yaw))
		list = [Vector3(o.x + d.x * 0.6, o.y + d.y * 0.6, 0.45), Vector3(o.x - d.x * 0.6, o.y - d.y * 0.6, 0.45), Vector3(o.x, o.y, 0.45)]
	for q in list:
		var c := Vector2i(floori(q.x / F.CELL), floori(q.y / F.CELL))
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				var k := c + Vector2i(dx, dy)
				if not rounds.has(k): rounds[k] = []
				rounds[k].append(q)

func door_box(id: int) -> Rect2:
	var d: Dictionary = f.doors[id]
	var h := Vector2(0.14, F.DOOR_HALF) if d.axis == 0 else Vector2(F.DOOR_HALF, 0.14)
	return Rect2(Vector2(d.x, d.z) - h, h * 2.0)

## Pushes a circle out of everything. Give the step in small bites (move() does).
func resolve(p: Vector2, r: float) -> Vector2:
	for pass_ in 3:
		var moved := false
		var c := Vector2i(floori(p.x / F.CELL), floori(p.y / F.CELL))
		var list: Array = boxes.get(c, []).duplicate()
		for id in _door_at.get(c, []):
			if shut[id]: list.append(door_box(id))
		for dx in [-1, 1]:                                   # posts of the cell next door, when standing in a doorway
			var n := c + Vector2i(dx, 0)
			if absf(p.x - (c.x + (1 if dx > 0 else 0)) * F.CELL) < r + 0.5: list.append_array(boxes.get(n, []))
			n = c + Vector2i(0, dx)
			if absf(p.y - (c.y + (1 if dx > 0 else 0)) * F.CELL) < r + 0.5: list.append_array(boxes.get(n, []))
		for b: Rect2 in list:
			var q := p.clamp(b.position, b.end); var d := p - q; var l := d.length()
			if l >= r: continue
			if l > 0.0001: p = q + d / l * r
			else:                                              # inside: the shortest way out
				var a := [p.x - b.position.x, b.end.x - p.x, p.y - b.position.y, b.end.y - p.y]; var k := a.find(a.min())
				p += [Vector2(-a[0] - r, 0), Vector2(a[1] + r, 0), Vector2(0, -a[2] - r), Vector2(0, a[3] + r)][k]
			moved = true
		for o: Vector3 in rounds.get(c, []):
			var d := p - Vector2(o.x, o.y); var l := d.length()
			if l < o.z + r:
				p = Vector2(o.x, o.y) + (d / l if l > 0.001 else Vector2.RIGHT) * (o.z + r); moved = true
		if not moved: break
	return p

func move(p: Vector3, step: Vector3, r: float) -> Vector3:
	var a := Vector2(p.x, p.z); var s := Vector2(step.x, step.z)
	var n := maxi(1, ceili(s.length() / 0.2))
	for i in n: a = resolve(a + s / n, r)
	return Vector3(a.x, p.y, a.y)

func fits(p: Vector2, r: float) -> bool: return resolve(p, r).distance_squared_to(p) < 0.0004

## How far one can see or shoot from a towards b (1.0 = all the way). Things below the eye do not count unless things=true.
func ray(a: Vector3, b: Vector3, things := false) -> float:
	var p := Vector2(a.x, a.z); var d := Vector2(b.x, b.z) - p; var best := 1.0
	var n := maxi(1, ceili(d.length() / 0.5)); var seen := {}
	for i in n + 1:
		var c := Vector2i(((p + d * (float(i) / n)) / F.CELL).floor())
		if seen.has(c): continue
		seen[c] = true
		var list: Array = boxes.get(c, []).duplicate()
		for id in _door_at.get(c, []):
			if shut[id]: list.append(door_box(id))
		for r: Rect2 in list:
			var lo := 0.0; var hi := 1.0
			for k in 2:
				if absf(d[k]) < 0.0001:
					if p[k] < r.position[k] or p[k] > r.end[k]: hi = -1.0
					continue
				var t0: float = (r.position[k] - p[k]) / d[k]; var t1: float = (r.end[k] - p[k]) / d[k]
				lo = maxf(lo, minf(t0, t1)); hi = minf(hi, maxf(t0, t1))
			if lo <= hi and lo < best: best = lo
		if things:
			for o: Vector3 in rounds.get(c, []):
				var m := p - Vector2(o.x, o.y); var aa := d.dot(d); var bb := m.dot(d); var cc := m.dot(m) - o.z * o.z
				var q := bb * bb - aa * cc
				if q >= 0.0 and aa > 0.0:
					var t := (-bb - sqrt(q)) / aa
					if t >= 0.0 and t < best: best = t
	return best

func sees(a: Vector3, b: Vector3) -> bool: return ray(a, b) >= 0.999
