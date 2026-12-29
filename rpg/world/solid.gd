extends RefCounted
## What stops a body, a glance or a shot in one room: rock, steps that are too high, door posts, shut doors, things. No physics engine:
## circles against boxes on the floor plan, with heights. Everybody asks this one, players and monsters alike.

const Room := preload("res://world/room.gd")
const T := Room.TILE
const THICK := 0.3                                             # the stone's face stands this far inside the edge of the rock
const STEP := 0.5                                              # what one walks up without noticing

var r: Dictionary
var shut := {}                                                 # door id -> bool: the doorway to its passage
var far := {}                                                  # door id -> bool: the doorway at the other end
var _boxes := {}                                               # tile index -> Array[Rect2]
var _rounds := {}                                              # tile index -> Array[[x, z, radius, bottom, top, thing id]]
var _tall: Array = []                                           # [Rect2, top]: the seat of the King (dark/king/throne.gd solids())
var folk := {}                                                 # number -> [x, z, radius, bottom, top, number]: people who stand and walk about (rpg/person.gd moves its own line)
var but := 0                                                   # the number of the one who asks: nobody stands in his own way. -1: people do not count at all
var _gates := {}                                               # tile index -> Array[[Rect2, door id, is far]]

func _init(room: Dictionary) -> void:
	r = room
	if r.get("spec", {}).get("kind", "") == "boss" and r.has("boss"):
		var b := Vector3(r.boss[0], r.boss[1], r.boss[2]); _tall = [[Rect2(b.x - 1.65, b.z - 2.9, 3.3, 2.1), b.y + 1.3], [Rect2(b.x - 1.3, b.z - 2.75, 2.6, 0.6), b.y + 4.4]]
	for q in r.get("hard", []): _tall.append(q)
	for p in r.piers: _box(Rect2(p[0] - 0.42, p[1] - 0.42, 0.84, 0.84))
	for d in r.doors:
		shut[d.id] = true; far[d.id] = true
		var v := Vector2(Room.DIRS[d.dir]).abs(); var along := Vector2(v.y, v.x)
		var hw := (1.5 - Room.DOOR_HALF) * 0.5
		for z in [0.0, Room.PASSAGE]:
			var q := Room.from_door(d, Vector3(0, 0, z)); var m := Vector2(q.x, q.z)
			for s in [-1.0, 1.0]:
				var h := along * hw + v * THICK
				_box(Rect2(m + along * s * (1.5 - hw) - h, h * 2.0))
			var g := along * Room.DOOR_HALF + v * 0.16
			var rect := Rect2(m - g, g * 2.0)
			for i in _tiles(rect.grow(0.6)):
				if not _gates.has(i): _gates[i] = []
				_gates[i].append([rect, d.id, z > 0.0])
	for t in r.things:
		var k: Dictionary = Room.THINGS[t.kind]
		if k.r <= 0.0: continue
		var ends := [0.0]
		if k.has("long"): ends = [-k.long, 0.0, k.long]
		if t.kind == "fence": ends = [-0.65, -0.4, -0.2, 0.0, 0.2, 0.4, 0.65]
		for e in ends:
			var o := [t.x + cos(t.yaw) * e, t.z - sin(t.yaw) * e, k.r, t.y, t.y + float(t.get("tall", k.h)), t.id]
			for i in _tiles(Rect2(o[0], o[1], 0, 0).grow(k.r + 0.7)):
				if not _rounds.has(i): _rounds[i] = []
				_rounds[i].append(o)

func _about(i: int) -> Array:                                   # what is round on this tile, and everybody who may be
	var l: Array = _rounds.get(i, []); if folk.is_empty() or but == -1: return l
	var x := (i % int(r.w) + 0.5) * T; var z := (i / int(r.w) + 0.5) * T
	for o: Array in folk.values(): if o[5] != but and absf(o[0] - x) < 2.4 and absf(o[1] - z) < 2.4: l = l + [o]
	return l
func _tiles(b: Rect2) -> Array:
	var o := []
	for y in range(floori(b.position.y / T), floori(b.end.y / T) + 1):
		for x in range(floori(b.position.x / T), floori(b.end.x / T) + 1):
			if x >= 0 and y >= 0 and x < r.w and y < r.h: o.append(y * r.w + x)
	return o

func _box(b: Rect2) -> void:
	for i in _tiles(b.grow(0.6)):
		if not _boxes.has(i): _boxes[i] = []
		_boxes[i].append(b)

func add(id: int, p: Vector3, q: float, high: float) -> void:   # somebody who stands about: a round of radius q
	for i in _tiles(Rect2(p.x, p.z, 0, 0).grow(q + 0.7)):
		if not _rounds.has(i): _rounds[i] = []
		_rounds[i].append([p.x, p.z, q, p.y, p.y + high, id])
func remove(id: int) -> void:                                   # something broke
	for i in _rounds: _rounds[i] = _rounds[i].filter(func(o): return o[5] != id)

func floor_at(p: Vector3) -> float: return Room.height(r, p.x, p.z)

## Pushes a body (radius q, feet at p.y) out of everything. Steps are taken in small bites by move().
func resolve(p: Vector3, q: float) -> Vector3:
	var a := Vector2(p.x, p.z)
	for pass_ in 3:
		var moved := false
		var tx := floori(a.x / T); var tz := floori(a.y / T); var i := tz * int(r.w) + tx
		var list: Array = _boxes.get(i, []).duplicate()
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var x: int = tx + dx; var z: int = tz + dz
				var b := Rect2(x * T, z * T, T, T)
				if x < 0 or z < 0 or x >= r.w or z >= r.h or r.hgt[z * r.w + x] == Room.ROCK: list.append(b.grow(THICK)); continue
				if r.hgt[z * r.w + x] < p.y + STEP - Room.LEVEL: continue
				if r.ramp[z * r.w + x]:                                    # the side of a stair: only as much of it as is too high to step on
					var way: Vector2 = Vector2(Room.DIRS[r.ramp[z * r.w + x] - 1]); var side := a.y - b.position.y if way.x != 0.0 else a.x - b.position.x
					if side < 0.0 or side > T:
						var from := clampf((p.y + maxf(STEP, q * Room.LEVEL / T + 0.02) - r.hgt[z * r.w + x]) / Room.LEVEL, 0.0, 1.0) * T; if from >= T - 0.01: continue
						var hi := b.end; if way.x + way.y > 0.0: b.position += way * from
						else: hi += way * from
						b.end = hi; list.append(b); continue
				var n := a.clamp(b.position + Vector2(0.001, 0.001), b.end - Vector2(0.001, 0.001))
				if Room.height(r, n.x, n.y) > p.y + STEP: list.append(b)
		for g in _gates.get(i, []):
			if (far if g[2] else shut)[g[1]]: list.append(g[0])
		for b: Rect2 in list:
			var n := a.clamp(b.position, b.end); var d := a - n; var l := d.length()
			if l >= q: continue
			if l > 0.0001: a = n + d / l * q
			else:                                                  # inside: the shortest way out
				var o := [a.x - b.position.x, b.end.x - a.x, a.y - b.position.y, b.end.y - a.y]; var k := o.find(o.min())
				a += [Vector2(-o[0] - q, 0), Vector2(o[1] + q, 0), Vector2(0, -o[2] - q), Vector2(0, o[3] + q)][k]
			moved = true
		for o: Array in _tall:
			if p.y > o[1] - 0.1: continue
			var w := minf(q, 0.75); var n := a.clamp(o[0].position, o[0].end); var d := a - n; var l := d.length(); if l >= w: continue      # a great body leans over it
			a = n + d / l * w if l > 0.0001 else Vector2(a.x, o[0].end.y + w); moved = true
		for o in _about(i):
			if p.y > o[4] - 0.1 or p.y + 1.5 < o[3]: continue
			var d := a - Vector2(o[0], o[1]); var l := d.length()
			if l < o[2] + q: a = Vector2(o[0], o[1]) + (d / l if l > 0.001 else Vector2.RIGHT) * (o[2] + q); moved = true
		if not moved: break
	return Vector3(a.x, p.y, a.y)

func move(p: Vector3, step: Vector3, q: float) -> Vector3:
	var n := maxi(1, ceili(Vector2(step.x, step.z).length() / 0.2))
	var s := Vector3(step.x, 0, step.z) / n
	for i in n: p = resolve(p + s, q)
	return p

func fits(p: Vector3, q: float) -> bool: return resolve(p, q).distance_squared_to(p) < 0.0004

## How far one can look or shoot from a towards b, 0..1 (1 = all the way). things = false looks over and past what stands about.
func ray(a: Vector3, b: Vector3, things := true) -> float:
	var d := b - a; var len_ := Vector2(d.x, d.z).length()
	var best := 1.0
	if absf(d.y) > 0.001:                                          # the vault
		var top: float = 60.0 if r.get("sky", "") != "" else r.storeys * 3.0
		if b.y > top and a.y < top: best = (top - a.y) / d.y
	for o: Array in _tall: var e := _enter(o[0], a, d); if e < best and a.y + d.y * e < o[1]: best = e
	var seen := {}
	var n := maxi(1, ceili(len_ / 0.5))
	var t0 := 0.0
	for k in n + 1:
		var t := minf(float(k) / n, 1.0)
		if t0 > best: break
		var p := a + d * t
		var tx := floori(p.x / T); var tz := floori(p.z / T); var i := tz * int(r.w) + tx
		if Room.height(r, p.x, p.z) > p.y:                             # into rock, a step or the floor: find the place exactly
			var lo := t0; var hi := t
			for j in 5:
				var m := (lo + hi) * 0.5; var u := a + d * m
				if Room.height(r, u.x, u.z) > u.y: hi = m
				else: lo = m
			best = minf(best, lo); break
		t0 = t
		if seen.has(i): continue
		seen[i] = true
		var list: Array = _boxes.get(i, []).duplicate()
		for g in _gates.get(i, []):
			if (far if g[2] else shut)[g[1]]: list.append(g[0])
		for box: Rect2 in list:
			var e := _enter(box, a, d)
			if e < best: best = e
		if things:
			for o in _about(i):
				var m := Vector2(a.x - o[0], a.z - o[1]); var dd := Vector2(d.x, d.z); var aa := dd.length_squared(); var bb := m.dot(dd); var q: float = bb * bb - aa * (m.length_squared() - o[2] * o[2])
				if q < 0.0 or aa <= 0.0: continue
				var e := (-bb - sqrt(q)) / aa
				if e >= 0.0 and e < best and a.y + d.y * e < o[4] and a.y + d.y * e > o[3]: best = e
	return best

func _enter(b: Rect2, a: Vector3, d: Vector3) -> float:
	var lo := 0.0; var hi := 1.0
	for k in 2:
		var p := a.x if k == 0 else a.z; var v := d.x if k == 0 else d.z
		if absf(v) < 0.0001:
			if p < b.position[k] or p > b.end[k]: return 2.0
			continue
		var t0 := (b.position[k] - p) / v; var t1 := (b.end[k] - p) / v
		lo = maxf(lo, minf(t0, t1)); hi = minf(hi, maxf(t0, t1))
	return lo if lo <= hi else 2.0

func sees(a: Vector3, b: Vector3) -> bool: return ray(a, b, false) >= 0.999

## The first thing standing in the way of a shot, or -1 (ask after ray() said something was hit)
func thing_near(p: Vector3, q := 0.35) -> int:
	var i := floori(p.z / T) * int(r.w) + floori(p.x / T)
	for o in _rounds.get(i, []):
		if Vector2(p.x - o[0], p.z - o[1]).length() < o[2] + q and p.y < o[4] + q and p.y > o[3] - q: return o[5]
	return -1
