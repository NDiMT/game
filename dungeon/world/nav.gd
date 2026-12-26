extends RefCounted
## Ways for monsters on a grid of 0.75 m. For every goal one field of distances is made and kept, so a crowd after one player costs one search.
## Steps up only where stairs are, jumps down allowed, pits never.

const Room := preload("res://world/room.gd")
const S := 0.75
const LIVES := 700                                             # ms a field stays good

var solid: RefCounted
var w := 0
var h := 0
var open := PackedByteArray()
var hgt := PackedFloat32Array()
var _into := []                                                # cell -> PackedInt32Array of cells from which one can walk into it
var _fields := {}                                              # goal cell -> [time, PackedInt32Array]

var _row := 0

func _init(s: RefCounted) -> void:                              # cheap; the work is done by step(), a little at a time, before the first question
	solid = s; w = s.r.w * 2; h = s.r.h * 2
	open.resize(w * h); hgt.resize(w * h); _into.resize(w * h); hgt.fill(Room.ROCK)

## Works for about so many microseconds. True when everything is ready.
func step(budget := 1 << 30) -> bool:
	var t := Time.get_ticks_usec(); var m := Room.MARGIN * 2
	while _row < h * 2 and Time.get_ticks_usec() - t < budget:
		var z := _row % h
		for x in range(m, w - m):
			var i := z * w + x
			if _row < h:
				if z < m or z >= h - m: continue
				var p := place(i); hgt[i] = Room.height(solid.r, p.x, p.z); p.y = hgt[i]
				if absf(hgt[i]) < 50.0 and solid.resolve(p, 0.4).distance_to(p) < 0.12: open[i] = 1
			elif open[i]:
				var o := PackedInt32Array(); var y := hgt[i]
				for j in [i - 1, i + 1, i - w, i + w]:
					if open[j] and y - hgt[j] < 0.5: o.append(j)
				for dx in [-1, 1]:                                             # across a corner only when both sides are level with it
					for dz in [-w, w]:
						if open[i + dx] and open[i + dz] and open[i + dx + dz] and absf(hgt[i + dx] - y) < 0.5 and absf(hgt[i + dz] - y) < 0.5 and y - hgt[i + dx + dz] < 0.5: o.append(i + dx + dz)
				_into[i] = o
		_row += 1
	return _row >= h * 2

func place(i: int) -> Vector3: return Vector3((i % w + 0.5) * S, 0, (i / w + 0.5) * S)

func near(p: Vector3) -> int:                                   # step() first; the open cell under or beside a place, -1 when there is none
	if _row < h * 2: step()
	var x := clampi(floori(p.x / S), 0, w - 1); var z := clampi(floori(p.z / S), 0, h - 1)
	if open[z * w + x]: return z * w + x
	var best := -1; var bd := INF
	for dz in range(-3, 4):
		for dx in range(-3, 4):
			var a := x + dx; var b := z + dz
			if a < 0 or b < 0 or a >= w or b >= h or not open[b * w + a]: continue
			var q := place(b * w + a); var d := Vector2(q.x - p.x, q.z - p.z).length() + absf(hgt[b * w + a] - p.y) * 2.0
			if d < bd: bd = d; best = b * w + a
	return best

func field(goal: int) -> PackedInt32Array:                      # steps to the goal in tenths of a cell; 1 << 30 = no way
	var now := Time.get_ticks_msec()
	if _fields.has(goal) and now - _fields[goal][0] < LIVES * 20: return _fields[goal][1]
	if _fields.size() > 12:
		var old: int = _fields.keys()[0]
		for k in _fields: old = k if _fields[k][0] < _fields[old][0] else old
		_fields.erase(old)
	var f := PackedInt32Array(); f.resize(w * h); f.fill(1 << 30); f[goal] = 0
	var ring := [goal]
	while not ring.is_empty():
		var next := []
		for i in ring:
			var d := f[i]
			for j in _into[i]:
				var c := d + (10 if j % w == i % w or j / w == i / w else 14)
				if c < f[j]:
					f[j] = c; next.append(j)
		ring = next
	_fields[goal] = [now, f]
	return f

## Where to walk next to get from a to b. Returns a itself when there is no way.
func toward(a: Vector3, b: Vector3, r := 0.4) -> Vector3:
	if clear(a, b, r): return b
	var ga := near(a); var gb := near(b)
	if ga < 0 or gb < 0: return a
	var f := field(gb)
	if f[ga] >= 1 << 30: return a
	var i := ga; var best := place(ga); best.y = hgt[ga]
	for n in 7:                                                    # the farthest step of the way that can be walked straight
		var m := i
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var j: int = i + dz * w + dx
				if j >= 0 and j < w * h and f[j] < f[m] and _into[j] != null and _into[j].has(i): m = j
		if m == i: break
		var q := place(m); q.y = hgt[m]
		if n > 0 and not clear(a, q, r): break
		best = q; i = m
	return best

func reach(a: Vector3, b: Vector3) -> bool:
	var ga := near(a); var gb := near(b)
	return ga >= 0 and gb >= 0 and field(gb)[ga] < 1 << 30

## Can a body of radius r walk straight from a to b?
func clear(a: Vector3, b: Vector3, r: float) -> bool:
	var d := Vector3(b.x - a.x, 0, b.z - a.z); var l := d.length()
	if l < 0.01: return true
	if l > 14.0: return false
	var n := ceili(l / 0.4); var side := Vector3(-d.z, 0, d.x) / l * r * 0.8; var last := a.y; var down := b.y < a.y - 0.5           # only somebody who wants down may step over an edge
	for k in range(1, n + 1):
		var p := a + d * (float(k) / n)
		var y := Room.height(solid.r, p.x, p.z)
		if y - last > 0.5 or y < -50.0 or last - y > (1.2 if down else 0.5): return false
		last = y
		for s in [side, -side]:
			var q: Vector3 = p + s; q.y = y
			var e := Room.height(solid.r, q.x, q.z)
			if e - y > 0.5 or e < -50.0 or (y - e > 0.5 and not down) or not solid.fits(q, 0.12): return false
	return true
