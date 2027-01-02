extends RefCounted
## Where one can stand on the train, and where its things are. Plain geometry out of data/train.json; nothing is drawn here. The train stands still, nose at +x, deck at height Y; side l = -z, r = +z.
##   build(data, kinds, platform)    kinds: ["engine", "larder", "turret", ...]; platform: a stop, the ground beside the r side can be walked on
##   cars     [{kind, x0 (behind), x1, mid, def}]          tail() x of the end, nose() x of the front
##   mounts   name -> {p, mid, half (radians: angle 0 = +x, PI/2 = +z), car}        places  [{what "bin" "special1".."special3" "firebox" "coal" "shelf" "bun" "nest", p, car}]
##   walk(p, r) -> p   the nearest place where one of radius r may stand        solids [Rect2 in x z]
##   way(a, b) -> where to go next from a to b round the solids
##   dir(angle) -> Vector3    spot(x) -> x kept over a wagon, not over a gap        free_mount(used, from) -> name
const Y := 1.2
const HALF := 1.9
const GAP := 0.7
const PLAT := Rect2(-9.5, 1.9, 19.0, 5.0)
var cars: Array[Dictionary] = []
var mounts := {}
var places: Array[Dictionary] = []
var solids: Array[Rect2] = []
var platform := false
var key := ""
var _areas: Array[Rect2] = []
static func dir(a: float) -> Vector3: return Vector3(cos(a), 0, sin(a))
func tail() -> float: return cars[-1].x0
func nose() -> float: return cars[0].x1
func build(data: RefCounted, kinds: Array, plat: bool) -> void:
	var k := ",".join(kinds) + str(plat); if k == key: return
	key = k; cars.clear(); mounts.clear(); places.clear(); solids.clear(); _areas.clear(); platform = plat; var w: Dictionary = data.d.train.wagons; var at := 0.0
	for i in kinds.size():
		var d: Dictionary = w[kinds[i]]; var x0: float; var x1: float; var off := 0.0
		if d.has("x"): x0 = d.x[0]; x1 = d.x[1]
		else: x1 = at - GAP; x0 = x1 - float(d.length); off = (x0 + x1) * 0.5
		at = x0; cars.append({"kind": str(kinds[i]), "x0": x0, "x1": x1, "mid": (x0 + x1) * 0.5, "def": d}); _areas.append(Rect2(x0, -HALF, x1 - x0, HALF * 2.0))
		if i: _areas.append(Rect2(x1 - 1.0, -HALF, GAP + 2.0, HALF * 2.0))            # one runs across a gap anywhere: getting caught at the edge was no fun
		for s: Dictionary in d.solid: solids.append(Rect2(s.x[0] + off, s.z[0], s.x[1] - s.x[0], s.z[1] - s.z[0]))
		for n: String in d.places: places.append({"what": n, "p": Vector3(float(d.places[n][0]) + off, Y, d.places[n][1]), "car": i})
		for n: String in d.mounts:
			var m: Dictionary = d.mounts[n]; var q: Array = m.at if m.has("at") else m.mid
			if not mounts.has(n): mounts[n] = {"p": Vector3(float(q[0]) + off, Y + float(m.get("high", 0.0)), q[1]), "mid": deg_to_rad(m.arc[0]), "half": deg_to_rad(m.arc[1]), "car": i}
	var t: Dictionary = data.d.train.tail; mounts["tail"] = {"p": Vector3(tail() + float(t.from_end), Y, t.z), "mid": deg_to_rad(t.arc[0]), "half": deg_to_rad(t.arc[1]), "car": cars.size() - 1}
	if plat: _areas.append(Rect2(PLAT.position.x, 0.6, PLAT.size.x, PLAT.size.y + 1.3))
func walk(p: Vector3, r: float) -> Vector3:
	var best := INF; var o := p
	for a in _areas:
		var q := Vector3(clampf(p.x, a.position.x + r, a.end.x - r), p.y, clampf(p.z, a.position.y + r, a.end.y - r)); var l := Vector2(q.x - p.x, q.z - p.z).length_squared()
		if l < best: best = l; o = q
		if l == 0.0: break
	for s in solids:
		var b := s.grow(r * 0.85); if not b.has_point(Vector2(o.x, o.z)): continue
		var d := [o.x - b.position.x, b.end.x - o.x, o.z - b.position.y, b.end.y - o.z]; var m: float = d.min()
		if m == d[0]: o.x = b.position.x
		elif m == d[1]: o.x = b.end.x
		elif m == d[2]: o.z = b.position.y
		else: o.z = b.end.y
	return o
func spot(x: float) -> float:
	var best := INF; var o := x
	for c in cars: var q := clampf(x, c.x0 + 0.6, c.x1 - 0.6); if absf(q - x) < best: best = absf(q - x); o = q
	return o
func car_at(x: float) -> int:
	var best := INF; var o := 0
	for i in cars.size(): var l: float = absf(clampf(x, cars[i].x0, cars[i].x1) - x); if l < best: best = l; o = i
	return o
func free_mount(used: Array, from: Vector3) -> String:
	var best := INF; var o := ""
	for n: String in mounts: if not used.has(n): var l: float = mounts[n].p.distance_to(from); if l < best: best = l; o = n
	return o
func place(what: String) -> Dictionary:
	for q in places: if q.what == what: return q
	return {}
func way(a: Vector3, b: Vector3) -> Vector3:                     # where to go next to get from a to b round what stands on the deck (bots, tests, helpers)
	a = walk(a, 0.5); b = walk(b, 0.5); if _free(a, b): return b
	var l: Array[Vector3] = [a, b]
	for s in solids:
		var q := s.grow(0.44); for c: Vector2 in [q.position, q.end, Vector2(q.position.x, q.end.y), Vector2(q.end.x, q.position.y)]: var o := Vector2(c.x, clampf(c.y, -1.45, 1.45)); if not solids.any(func(z: Rect2) -> bool: return z.grow(0.32).has_point(o)): l.append(Vector3(o.x, a.y, o.y))
	var cost: Array[float] = []; var from: Array[int] = []; var open: Array[int] = []; for i in l.size(): cost.append(INF); from.append(-1); open.append(i)
	cost[0] = 0.0
	while open:
		var i := open[0]; for k in open: if cost[k] < cost[i]: i = k
		open.erase(i); if i == 1 or cost[i] == INF: break
		for k in open:
			var d := cost[i] + Vector2(l[k].x - l[i].x, l[k].z - l[i].z).length(); if d < cost[k] and _free(l[i], l[k]): cost[k] = d; from[k] = i
	if from[1] < 0: return b
	var n := 1; var after := 1
	while from[n] > 0: after = n; n = from[n]
	return l[n] if Vector2(l[n].x - a.x, l[n].z - a.z).length() > 0.2 else l[after]
func _free(a: Vector3, b: Vector3) -> bool:
	for s in solids:
		var q := s.grow(0.30); if q.has_point(Vector2(b.x, b.z)) or q.has_point(Vector2(a.x, a.z)): continue
		var n := ceili(Vector2(b.x - a.x, b.z - a.z).length() / 0.25); for i in n: var p := a.lerp(b, float(i) / n); if q.has_point(Vector2(p.x, p.z)): return false
	return true
