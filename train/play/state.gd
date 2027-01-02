extends RefCounted
## All that is true about the train and the run. The host changes it; it rides whole in each of his messages (pack/unpack), so everybody always has all of it and can become the host or keep it (save/keep.gd).
##   apply(who, verb, args) -> bool     what hands do to the train. The same function runs on the host (who decides) and at once on the phone of whoever does it (game.gd plays what the host has not heard yet over his state)
##   stat(key) sum of the trinkets' "stat"     does(when) -> [[the does entry, its strength], ...]     heat() "cold" "warm" "hot" "red"     pause(gun) s between two shots of it
##   at_mount(name) -> number of the gun there or -1     used() names of mounts taken      phase: "home" "map" "fight" "loot" "stop" "over" "won"
## Numbers in the arrays are places in the lists of data/ids.json.
var data: RefCounted
var phase := "home"
var t := 0.0                                                    # s in this phase
var hull := 100.0
var full := 100.0
var boiler := 45.0
var red := 0.0                                                  # s it has been red
var coins := 0
var cogs := 0                                                   # won in this run
var dist := 0.0                                                 # m gone, and how fast
var speed := 0.0
var plat := 0.0                                                 # m of the line where the platform is
var guns: Array = []                                            # [kind, mount (-1: in somebody's hands), loads [[ammo, shots left], ...], s it is out of order]
var cars: Array = []                                            # [kind, harm]
var holes: Array = []                                           # [id, x, z, harm]
var fires: Array = []                                           # [id, x, z]
var stock: Array = []                                           # [ammo, loads], three places
var shelf: Array = []                                           # [trinket, 1 polished]
var stands: Array = []                                          # [id, kind, x, z, n, amount, price, used] what one can press on: loot, goods, signs, unlocks, the lever (play/run.gd)
var hooks: Array = []                                           # [id, what, x, side -1|1, how many] crates drifting by
var feat: Array = []                                            # [which (ids.features), from m, to m, side]: now or soon on the line
var shots := 0                                                  # all shots of this run, for "every 3rd"
var boost := 0                                                  # shots that are still stronger (glue pot)
var spare: Array = []                                           # the helper: [s wound, angle] or nothing
var run: Array = []                                             # [seed, node, [nodes been], gulp column, journeys, loot of the last stop, piano fights, extra]
var fight: Array = []                                           # [which, s, waves sent, hard, s since the last, calm s, next hook s, things done]
var votes: Array = []                                           # [seat, node]
var unlocks: Array = []                                         # of all who ride along
var seen: Array = []                                            # fights and encounters had in this run
const FIELDS := ["phase", "t", "hull", "full", "boiler", "red", "coins", "cogs", "dist", "speed", "plat", "guns", "cars", "holes", "fires", "stock", "shelf", "stands", "hooks", "feat", "shots", "boost", "spare", "run", "fight", "votes", "unlocks", "seen"]
func pack() -> Array: return FIELDS.map(func(k: String) -> Variant: return get(k))
func unpack(a: Array) -> bool:
	if a.size() != FIELDS.size(): return false
	for i in a.size():
		var was: Variant = get(FIELDS[i]); if typeof(a[i]) != typeof(was): return false
	for i in a.size(): set(FIELDS[i], a[i].duplicate(true) if a[i] is Array else a[i])
	_key = -1; return true
# ------------------------------------------------------------------ reading
func kinds() -> Array: return cars.map(func(c: Array) -> String: return data.id("wagons", c[0]))
func at_mount(n: String) -> int:
	var k: int = data.no("mounts", n); for i in guns.size(): if guns[i][1] == k: return i
	return -1
func used() -> Array:
	var o := guns.map(func(g: Array) -> String: return data.id("mounts", g[1]) if g[1] >= 0 else ""); if spare: o.append("l2")
	if run.size() > 7 and run[6] > 0: o.append("l1")
	return o
func heat() -> String:
	var b: Dictionary = data.d.rules.boiler; return "cold" if boiler < b.cold_below else "red" if boiler >= b.red_from else "hot" if boiler >= float(b.hot_from) + stat("hot_from") else "warm"
func pause(g: int) -> float: return float(data.gun(data.id("guns", guns[g][0])).pause) * float(data.d.rules.boiler.gun_pause[heat()]) if g < guns.size() else 1.0
func hole_near(p: Vector3, r: float) -> Array:
	var best := r; var o := []; for h: Array in holes: var l := Vector2(h[1] - p.x, h[2] - p.z).length(); if l < best: best = l; o = h
	return o
var _key := -1
var _stat := {}
func _sum() -> void:
	var k := hash(shelf); if k == _key: return
	_key = k; _stat.clear(); for q: Array in shelf: for d: Dictionary in data.trinket(data.id("trinkets", q[0])).get("does", []): if d.when == "always": _stat[d.get("key", d.do)] = _stat.get(d.get("key", d.do), 0.0) + float(d.get("n", 1.0)) * (1.5 if q[1] else 1.0)
func stat(k: String) -> float: _sum(); return _stat.get(k, 0.0)
func does(when: String) -> Array:
	var o := []; for q: Array in shelf: for d: Dictionary in data.trinket(data.id("trinkets", q[0])).get("does", []): if d.when == when: o.append([d, 1.5 if q[1] else 1.0, q[0]])
	return o
func has(trinket: String) -> bool: var n: int = data.no("trinkets", trinket); return shelf.any(func(q: Array) -> bool: return q[0] == n)
func unlocked(k: String) -> bool: return unlocks.has(data.no("unlocks", k))
func shots_of(gun: int) -> int: return int(data.gun(data.id("guns", guns[gun][0])).shots) + int(stat("shots"))
# ------------------------------------------------------------------ hands
func apply(_who: String, verb: String, a: Array) -> bool:
	var i := int(a[0]) if a and (a[0] is int or a[0] is float) else -1
	match verb:
		"take":                                                 # [place 0..2]
			if i < 0 or i >= stock.size() or stock[i][1] <= 0: return false
			stock[i][1] -= 1; return true
		"load":                                                 # [gun, ammo]
			if i < 0 or i >= guns.size() or guns[i][2].size() >= int(data.gun(data.id("guns", guns[i][0])).holds): return false
			guns[i][2].append([int(a[1]), shots_of(i)]); return true
		"fire":                                                 # [gun]
			if i < 0 or i >= guns.size() or guns[i][2].is_empty(): return false
			guns[i][2][0][1] -= 1; shots += 1; boost = maxi(0, boost - 1); if guns[i][2][0][1] <= 0: guns[i][2].pop_front()
			return true
		"coal": boiler = minf(float(data.d.rules.boiler.full), boiler + clampf(float(a[0]), 0.0, 60.0)); return true      # [how much]
		"mend":                                                 # [hole]
			for h: Array in holes: if h[0] == i: hull = minf(full, hull + h[3] * float(data.d.rules.hull.hole_gives_back)); _heal(h[1], h[3]); holes.erase(h); return true
			return false
		"douse": for f: Array in fires: if f[0] == i: fires.erase(f); return true
		"lift":                                                 # [gun]
			if i < 0 or i >= guns.size() or guns[i][1] < 0: return false
			guns[i][1] = -1; return true
		"set":                                                  # [gun, mount]
			if i < 0 or i >= guns.size() or guns[i][1] >= 0 or at_mount(data.id("mounts", int(a[1]))) >= 0: return false
			guns[i][1] = int(a[1]); return true
		"whack":
			if i < 0 or i >= guns.size(): return false
			guns[i][3] = maxf(0.0, guns[i][3] - 5.0); return true
		"wind":
			if spare.is_empty(): return false
			spare[0] = float(data.d.rules.helper.wound_s); return true
		"hook":
			for h: Array in hooks: if h[0] == i: hooks.erase(h); return true
			return false
		"vote":                                                 # [seat, node]
			for v: Array in votes: if v[0] == i: v[1] = int(a[1]); return true
			votes.append([i, int(a[1])]); return true
		"eat":                                                 # [wagon]: one from the canteen
			if i < 0 or i >= cars.size() or cars[i][3] <= 0: return false
			cars[i][3] -= 1; return true
		"swat", "hits", "bat", "stand", "hello", "haul", "uncouple", "spill", "go": return true      # the host does the rest: play/host.gd
	return false
func _heal(x: float, harm: float) -> void:
	for c in range(2, cars.size()): if cars[c][1] > 0.0 and car_of.is_valid() and car_of.call(x) == c: cars[c][1] = maxf(0.0, cars[c][1] - harm)
var car_of := Callable()                                         # x -> number of the wagon (core/deck.gd)
