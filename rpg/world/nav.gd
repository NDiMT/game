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
var _into := PackedInt32Array()                                # cell * 8 -> the cells from which one can walk into it, as many as _many says: straight ones first (_flat of them)
var _many := PackedByteArray()
var _flat := PackedByteArray()
var _fields := {}                                              # goal cell -> [time, PackedInt32Array]: the whole place
var _close := {}                                               # the same, only NEAR far: for whoever is about to arrive
const NEAR := 130                                              # tenths of a cell
const FAR := 1 << 30

var _row := 0

func _init(s: RefCounted) -> void:                              # cheap; the work is done by step(), a little at a time, before the first question
	solid = s; w = s.r.w * 2; h = s.r.h * 2
	open.resize(w * h); hgt.resize(w * h); _into.resize(w * h * 8); _many.resize(w * h); _flat.resize(w * h); hgt.fill(Room.ROCK)

## Works for about so many microseconds. True when everything is ready.
func step(budget := 1 << 30) -> bool:
	var t := Time.get_ticks_usec(); var m := Room.MARGIN * 2; var was: int = solid.but; solid.but = -1      # whoever stands there now may be gone when one gets there
	while _row < h * 2 and Time.get_ticks_usec() - t < budget:
		var z := _row % h
		for x in range(m, w - m):
			var i := z * w + x
			if _row < h:
				if z < m or z >= h - m: continue
				var p := place(i); hgt[i] = Room.height(solid.r, p.x, p.z); p.y = hgt[i]
				if absf(hgt[i]) < 50.0 and solid.resolve(p, 0.4).distance_to(p) < 0.12: open[i] = 1
			elif open[i]:
				var o := PackedInt32Array(); var y := hgt[i]; var g := 0
				for j in [i - 1, i + 1, i - w, i + w]:
					if open[j] and y - hgt[j] < 0.5: o.append(j); g += 1
				for dx in [-1, 1]:                                             # across a corner only when both sides are level with it
					for dz in [-w, w]:
						if open[i + dx] and open[i + dz] and open[i + dx + dz] and absf(hgt[i + dx] - y) < 0.5 and absf(hgt[i + dz] - y) < 0.5 and y - hgt[i + dx + dz] < 0.5: o.append(i + dx + dz)
				for k in o.size(): _into[i * 8 + k] = o[k]
				_many[i] = o.size(); _flat[i] = g
		_row += 1
	solid.but = was; return _row >= h * 2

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

## Steps to the goal in tenths of a cell; FAR = no way. A whole field of a large place costs some ms, so it is kept, and who is far off walks by one whose goal lay close by.
func field(goal: int) -> PackedInt32Array: return _spread(goal, _fields, FAR)
func _spread(goal: int, kept: Dictionary, most: int) -> PackedInt32Array:
	var now := Time.get_ticks_msec()
	if kept.has(goal) and now - int(kept[goal][0]) < LIVES * 20: return kept[goal][1]
	if kept.size() > 12:
		var old: int = kept.keys()[0]
		for k: int in kept: old = k if int(kept[k][0]) < int(kept[old][0]) else old
		kept.erase(old)
	var f := PackedInt32Array(); f.resize(w * h); f.fill(FAR); f[goal] = 0
	var ring := PackedInt32Array([goal]); var d := 0; var c := 0; var j := 0; var k := 0; var to := 0; var flat := 0
	while not ring.is_empty():
		var next := PackedInt32Array()
		for i in ring:
			d = f[i]
			if d > most: continue
			k = i * 8; to = k + _many[i]; flat = k + _flat[i]; c = d + 10
			while k < to:
				if k == flat: c = d + 14
				j = _into[k]; k += 1
				if c < f[j]: f[j] = c; next.push_back(j)
		ring = next
	kept[goal] = [now, f]
	return f
func _way(ga: int, gb: int) -> PackedInt32Array:               # the field to walk by from cell ga to cell gb
	if _fields.has(gb): return _fields[gb][1]
	var gx := gb % w; var gz := gb / w; var off := maxi(absi(ga % w - gx), absi(ga / w - gz))
	if off < 10: var f := _spread(gb, _close, NEAR); if f[ga] < FAR: return f
	for g: int in _fields:                                          # the hero has gone a step or two: the way to where he stood is still the way
		if absi(g % w - gx) <= 3 and absi(g / w - gz) <= 3 and absf(hgt[g] - hgt[gb]) < 0.5 and off > 6 and _fields[g][1][ga] < FAR and _fields[g][1][ga] > 50: return _fields[g][1]
	return field(gb)

## Where to walk next to get from a to b. Returns a itself when there is no way.
func toward(a: Vector3, b: Vector3, r := 0.4) -> Vector3:
	if clear(a, b, r): return b
	var ga := near(a); var gb := near(b)
	if ga < 0 or gb < 0: return a
	var f := _way(ga, gb)
	if f[ga] >= FAR: return a
	var i := ga; var best := place(ga); best.y = hgt[ga]
	for n in 7:                                                    # the farthest step of the way that can be walked straight
		var m := i
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var j: int = i + dz * w + dx
				if j >= 0 and j < w * h and f[j] < f[m] and _from(j, i): m = j
		if m == i: break
		var q := place(m); q.y = hgt[m]
		if n > 0 and not clear(a, q, r): break
		best = q; i = m
	return best

func _from(j: int, i: int) -> bool:                             # does a step lead from i into j
	for k in _many[j]: if _into[j * 8 + k] == i: return true
	return false

func reach(a: Vector3, b: Vector3) -> bool:
	var ga := near(a); var gb := near(b)
	return ga >= 0 and gb >= 0 and field(gb)[ga] < FAR

## Can a body of radius r walk straight from a to b?
func clear(a: Vector3, b: Vector3, r: float) -> bool: var was: int = solid.but; solid.but = -1; var ok := _clear(a, b, r); solid.but = was; return ok
func _clear(a: Vector3, b: Vector3, r: float) -> bool:
	var d := Vector3(b.x - a.x, 0, b.z - a.z); var l := d.length()
	if l < 0.01: return true
	if l > 14.0: return false
	if l > 2.6 and _row >= h * 2: return _plain(a, d, l, r, b.y < a.y - 0.5)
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
## the same over the open cells, for longer ways: a fortieth of the work, and a hand's breadth more careful along walls
func _plain(a: Vector3, d: Vector3, l: float, r: float, down: bool) -> bool:
	var n := ceili(l / 0.4); var last := a.y; var sx := d.x / n / S; var sz := d.z / n / S; var x := a.x / S; var z := a.z / S; var e := maxf(r - 0.25, 0.1) / S / l; var ox := -d.z * e; var oz := d.x * e
	for k in n:
		x += sx; z += sz; var i := int(z) * w + int(x); var y := hgt[i]
		if not open[i] or not open[int(z + oz) * w + int(x + ox)] or not open[int(z - oz) * w + int(x - ox)]: return k == n - 1 and absf(y - last) < 0.5
		if solid.r.ramp[int(z * 0.5) * int(solid.r.w) + int(x * 0.5)]: y = Room.height(solid.r, x * S, z * S)
		if y - last > 0.5 or last - y > (1.2 if down else 0.5): return false
		last = y
	return true
