extends RefCounted
## Large places: who lives where and what he does there, and what has to be done to get through. Nothing here travels: every machine works it out from the room.
##   large(shape)                         is it one of the large ones?
##   plan(room)                           {} in a small room, else {task "packs roots key", packs [{at Vector3, to Vector3 or INF, habit, size}], roots [Vector3], key [Vector3]}. The same on every machine
##   fill(plan, spec, players)            who is in each pack: [[kind or "kind:rule", ...], ...], [] = nobody there this time  (host only)
##   pack_of(monster id)                  number of its pack or -1
const Room := preload("res://world/room.gd")
const Table := preload("res://game/table.gd")
const EACH := 20                                               # numbers kept for one pack; a monster's number = step * 1000 + 1 + pack * EACH + n
const LATER := 500                                             # from here on: born, called, risen
const HOLDS := [1, 2, 3, 5]                                    # size 1..3 -> so many
const WORDS := {"packs": "Kill them all", "roots": "Cut the three roots", "key": "Kill the one that glows"}
const HABITS := ["sleep", "feed", "pray", "guard", "hang", "patrol"]
## Who keeps company, in the order they are taken. Those in one pack help each other: a shield before an eye, a giant beside a thief, dogs with somebody who holds you
const BANDS := [
	{"do": "sleep feed", "who": ["slime", "slimelet", "slimelet", "slime", "slimelet"], "from": 1, "w": 4},
	{"do": "sleep", "who": ["hound", "slimelet", "hound", "slimelet", "hound"], "from": 1, "w": 3},
	{"do": "sleep hang", "who": ["bats", "bats", "bats", "bats", "bats"], "from": 1, "w": 4},
	{"do": "feed", "who": ["hollow", "slimelet", "slimelet", "hollow", "slimelet"], "from": 1, "w": 2},
	{"do": "guard pray", "who": ["hollow", "hollow", "bats", "hollow", "bats"], "from": 1, "w": 4},
	{"do": "patrol", "who": ["hollow", "hollow", "hollow", "slimelet"], "from": 1, "w": 4},
	{"do": "feed guard", "who": ["imp", "slime", "imp", "slimelet", "slimelet"], "from": 1, "w": 2},
	{"do": "pray", "who": ["watcher", "hollow", "hollow", "slimelet", "hollow"], "from": 2, "w": 5},
	{"do": "guard", "who": ["watcher", "hollow", "hollow", "watcher"], "from": 2, "w": 4},
	{"do": "patrol", "who": ["hollow", "hound", "hollow", "hound"], "from": 3, "w": 4},
	{"do": "feed", "who": ["hound", "hound", "bats", "bats", "hound"], "from": 3, "w": 4},
	{"do": "sleep guard", "who": ["boulder", "slimelet", "slimelet", "bats", "bats"], "from": 3, "w": 4},
	{"do": "guard", "who": ["boulder", "imp", "slimelet", "imp"], "from": 4, "w": 3},
	{"do": "patrol", "who": ["watcher", "hound", "hollow", "hollow"], "from": 5, "w": 3},
	{"do": "hang", "who": ["bats", "bats", "watcher", "bats", "bats"], "from": 4, "w": 3},
	{"do": "pray", "who": ["boulder", "watcher", "hollow", "hollow"], "from": 6, "w": 3},
	{"do": "guard pray", "who": ["clerk", "hollow", "bats", "bats"], "from": 10, "w": 2}]

static func large(shape: String) -> bool: return Room.large(shape)

static func pack_of(id: int) -> int: var n := id % 1000; return (n - 1) / EACH if n > 0 and n < LATER else -1

static func plan(room: Dictionary) -> Dictionary:
	var spec: Dictionary = room.spec
	if not spec.get("large", false): return {}
	var rng := RandomNumberGenerator.new(); rng.seed = hash([spec.seed, "packs"]); var l := []; var roots := []
	for p in room.get("packs", []): l.append({"at": _v(p.at), "to": _v(p.to) if p.get("to") != null else Vector3.INF, "habit": p.habit if HABITS.has(p.habit) else "guard", "size": clampi(int(p.get("size", 2)), 1, 3)})
	var d0: Dictionary = room.doors[0]; var way_in := Vector3(d0.x, d0.y, d0.z); var liked: Array = room.liked.map(_v)
	if l.is_empty(): l = _from_liked(liked, way_in, rng)
	var key := []; for g in room.get("goals", []): if g.kind == "root": roots.append(_v(g.at))
	var task: String = spec.get("task", "packs"); if task == "key": for g in room.get("goals", []): if g.kind == "key": key.append(_v(g.at))
	if task == "roots":
		if roots.size() < 3:                                          # as far from each other and from the way in as the place allows
			roots.clear(); var far := [way_in]
			for i in 3:
				var best := Vector3.INF; var bd := 0.0
				for q: Vector3 in liked:
					var d := INF; for f: Vector3 in far: d = minf(d, f.distance_to(q))
					for p in l: if p.at.distance_to(q) < 1.0: d -= 0.5
					if d > bd: bd = d; best = q
				if best != Vector3.INF: roots.append(best); far.append(best)
		roots = roots.slice(0, 3); if roots.is_empty(): task = "packs"
	else: roots = []
	return {"task": task, "packs": l.slice(0, 24), "roots": roots, "key": key}
static func _v(a: Variant) -> Vector3: return a if a is Vector3 else Vector3(a[0], a[1], a[2])

static func _from_liked(liked: Array, way_in: Vector3, rng: RandomNumberGenerator) -> Array:
	var got: Array[Vector3] = []; var o := []; var l := liked.duplicate()
	for i in range(l.size() - 1, 0, -1): var j := rng.randi_range(0, i); var t: Variant = l[i]; l[i] = l[j]; l[j] = t
	for apart in [11.0, 8.0, 5.5]:
		for q: Vector3 in l: if got.size() < 6 and q.distance_to(way_in) > 9.0 and got.all(func(g): return g.distance_to(q) > apart): got.append(q)
	got.sort_custom(func(a, b): return a.distance_to(way_in) < b.distance_to(way_in)); var n := rng.randi_range(0, 9)
	for i in got.size():
		var h: String = "guard" if got[i].y > 0.5 else ["feed", "patrol", "sleep", "pray", "hang"][(n + i) % 5]; var to := Vector3.INF
		if h == "patrol": for q: Vector3 in l: if q.distance_to(got[i]) > 8.0 and q.distance_to(got[i]) < 24.0 and absf(q.y - got[i].y) < 0.5: to = q; break
		o.append({"at": got[i], "to": to, "habit": h if h != "patrol" or to != Vector3.INF else "guard", "size": 1 + (n + i * 2) % 3})
	return o

static func fill(den: Dictionary, spec: Dictionary, players: int) -> Array:
	var rng := RandomNumberGenerator.new(); rng.seed = hash([spec.seed, "who"]); var level: int = spec.at + 3 * spec.floor; var n: int = den.packs.size()
	var want: int = mini(14, (9 if spec.at == 1 and spec.floor == 0 else 11 + level / 3) + int(spec.risk == 2)) + 3 * (players - 1); var size := []; var sum := 0
	## Not every place is lived in: about one for each 2.4 of them, others next time. Those beside a root or the key always are
	var on := {}; var must := range(n); var goals: Array = den.roots + den.key
	for i in range(n - 1, 0, -1): var j := rng.randi_range(0, i); var t: int = must[i]; must[i] = must[j]; must[j] = t
	var near := func(i: int) -> float: return goals.reduce(func(m, q): return minf(m, q.distance_to(den.packs[i].at)), 99.0)
	for q in goals: var l := range(n); l.sort_custom(func(a, b): return q.distance_to(den.packs[a].at) < q.distance_to(den.packs[b].at)); if near.call(l[0]) < 12.0: on[l[0]] = true
	for i in must: if on.size() < clampi(roundi(want / 2.4), mini(4, n), n): on[i] = true
	for i in n: size.append(HOLDS[den.packs[i].size] if on.has(i) else 0); sum += size[i]
	while sum > want and size.max() > 1: var i: int = size.find(size.max()); size[i] -= 1; sum -= 1
	var i_ := 0
	while sum < want and i_ < 200: i_ += 1; var i := rng.randi_range(0, n - 1); if on.has(i) and size[i] < 4 + players / 2: size[i] += 1; sum += 1
	var used := {}; var o := []; var lead: String = spec.lead; var led := false
	for i in n:
		if size[i] == 0: o.append([]); continue
		var can := BANDS.filter(func(b): return b.from <= level and den.packs[i].habit in b.do.split(" ")); var x := 0.0; var weigh := {}
		if can.is_empty(): can = BANDS.slice(0, 1)
		for b in can:
			var w: float = b.w / (1.0 + 6.0 * used.get(b, 0)); if not led and b.who.slice(0, size[i]).has(lead): w *= 9.0
			weigh[b] = w; x += w
		x *= rng.randf(); var got: Dictionary = can[0]
		for b in can: x -= weigh[b]; if x <= 0.0: got = b; break
		used[got] = used.get(got, 0) + 1; var who := []
		for k in size[i]: who.append(got.who[k % got.who.size()])
		if who.has(lead): led = true
		o.append(who)
	var some := o.filter(func(x): return not x.is_empty())
	if not led and lead != "" and lead != "it": some[some.size() / 2][0] = lead                    # the board over the door has promised it
	if spec.risk == 2 and level > 3: var a: Array = some[-1]; if not String(a[0]) in ["bats", "clerk", "slimelet"]: a[0] += ":" + ["armoured", "loud", "splitting"][rng.randi() % 3]
	return o
