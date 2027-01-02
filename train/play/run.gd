extends RefCounted
## The run: the map (the same on every machine out of the seed), and, only on the host, what lies at a stop and what becomes of a choice. Rules: data/map.json encounters.json depot.json.
##   map_(data, seed) -> [{c, row, rows, kind, fight, enc, loot [kinds], to [numbers of stops], loop -1 or a stop of the same column}, ...]      stop 0 is the start, the last one the boss
##   host only, h = play/host.gd:   loot(h, stop)  shop(h)  shed(h)  stranger(h, name)  depot(h)  lay out S.stands      press(h, who, stand) -> bool      do_(h, list, who) the words "does" of encounters.json
## A stand is [id, kind, x, z, n, amount, price, used]; kind: trinket ammo gun wagon mend coins (n = its number in ids) sign shed (n = which choice) unlock (price in cogs) go crew goods
static var _maps := {}
static func map_(data: RefCounted, seed_: int) -> Array:
	if _maps.has(seed_): return _maps[seed_]
	var rng := RandomNumberGenerator.new(); rng.seed = hash([seed_, "map"]); var o: Array = []; for i in 60: o = _throw(data, rng); if _lawful(o): break
	_maps[seed_] = o; return o
static func _lawful(o: Array) -> bool:                           # every way has at least four fights before her and never more than two stops in a row without one
	var way := {0: [0, 0]}; for i in o.size():                     # stop -> [fewest fights so far, most stops in a row without one]
		if not way.has(i): return false
		for k: int in o[i].to:
			var f: bool = o[k].kind in ["fight", "hard"]; var q := [way[i][0] + (1 if f else 0), 0 if f or o[k].kind == "boss" else way[i][1] + 1]; if q[1] > 2: return false
			way[k] = [mini(way[k][0], q[0]), maxi(way[k][1], q[1])] if way.has(k) else q
	return way[o.size() - 1][0] >= 4
static func _throw(data: RefCounted, rng: RandomNumberGenerator) -> Array:
	var m: Dictionary = data.d.map; var o: Array = []; var cols: Array = []; var seen := []; var encs: Array = data.d.encounters.encounters.keys(); _mix(encs, rng)
	for c: Dictionary in m.columns:
		var k: Array = c.stops.duplicate(); _mix(k, rng); var l := []; var had := []
		for r in k.size():
			var n := {"c": int(c.c), "row": r, "rows": k.size(), "kind": str(k[r]), "fight": "", "enc": "", "loot": [], "to": [], "loop": -1}
			if n.kind in ["fight", "hard"]:
				n.fight = _fight(data, n.c, seen, rng); seen.append(n.fight); var w: Dictionary = m.stops[n.kind].loot; var q := w.keys().filter(func(x: String) -> bool: return not had.has(x)); n.loot = [_pick(q, q.map(func(x: String) -> float: return float(w[x])), rng)]; had.append(n.loot[0])
			elif n.kind == "boss": n.fight = m.regions.haywire.boss
			elif n.kind == "stranger": n.enc = encs[0]; encs.append(encs.pop_front())
			l.append(o.size()); o.append(n)
		cols.append(l)
	for i in cols.size() - 1:
		var a: Array = cols[i]; var b: Array = cols[i + 1]
		for j in a.size():
			var lo := floori(float(j) * b.size() / a.size()); var hi := ceili(float(j + 1) * b.size() / a.size()) - 1
			for k in range(lo, hi + 1): o[a[j]].to.append(b[k])
		if a.size() == b.size() and a.size() > 1:               # straight on everywhere would be no choice: some points between neighbours that do not cross
			for j in a.size() - 1:
				var r := rng.randf(); if r < 0.38 and o[a[j]].to.size() < 2: o[a[j]].to.append(b[j + 1])
				elif r < 0.75: o[a[j + 1]].to.push_front(b[j])
		if m.loops_in.has(float(i)) and a.size() > 1: var j := rng.randi() % (a.size() - 1); o[a[j]].loop = a[j + 1]; o[a[j + 1]].loop = a[j]
	return o
static func _mix(l: Array, rng: RandomNumberGenerator) -> void: for i in range(l.size() - 1, 0, -1): var j := rng.randi() % (i + 1); var x: Variant = l[i]; l[i] = l[j]; l[j] = x
static func _pick(l: Array, w: Array, rng: RandomNumberGenerator) -> Variant:
	var s := 0.0; for x: float in w: s += x
	var r := rng.randf() * s; for i in l.size(): r -= w[i]; if r <= 0.0: return l[i]
	return l[-1]
static func _fight(data: RefCounted, c: int, seen: Array, rng: RandomNumberGenerator) -> String:
	var f: Dictionary = data.d.fights.fights; var l := f.keys().filter(func(k: String) -> bool: return c >= f[k].columns[0] and c <= f[k].columns[1] and not f[k].has("boss")); var q := l.filter(func(k: String) -> bool: return not seen.has(k)); if q: l = q
	return l[rng.randi() % l.size()] if l else "first_furrow"
static func ways(data: RefCounted, run: Array) -> Array: var n: Dictionary = map_(data, run[0])[run[1]]; return n.to + ([n.loop] if n.loop >= 0 and not run[2].has(n.loop) else [])

# ------------------------------------------------------------------ what can be had (host)
static func own(h: RefCounted, list: String) -> Array:          # trinkets ammo guns wagons that may turn up: what is there at first, and what any of us has unlocked
	var d: Dictionary = h.data.d.depot; var o: Array = d.at_first[list].duplicate()
	for u: String in d.unlocks: if h.S.unlocked(u): for x: Array in d.unlocks[u].does: if x[0] == list: o.append(x[1])
	return o
static func sum(h: RefCounted, key: String) -> float:
	var s := 0.0; for u: String in h.data.d.depot.unlocks: if h.S.unlocked(u): for x: Array in h.data.d.depot.unlocks[u].does: if x[0] == key: s += float(x[1])
	return s
static func trinkets(h: RefCounted, n: int, rank := 0) -> Array:
	var w: Dictionary = h.data.d.trinkets.weights; var l := own(h, "trinkets").filter(func(k: String) -> bool: return not h.S.has(k) and (rank == 0 or int(h.data.trinket(k).rank) == rank)); var o := []
	while o.size() < n and l: var k: String = _pick(l, l.map(func(x: String) -> float: return float(w[str(int(h.data.trinket(x).rank))])), h.rng); l.erase(k); o.append(k)
	return o
static func _at(h: RefCounted, n: int, all: int, on_deck: bool) -> Vector2:
	if not on_deck: return Vector2(-6.6 + 11.2 * (n + 0.5) / all, 4.3 + (0.7 if n % 2 else 0.0))
	return Vector2(-3.6 + (n - (all - 1) * 0.5) * 2.0, 1.15 if n % 2 == 0 else -1.15)
static func _lay(h: RefCounted, l: Array, on_deck := false) -> void:      # l: [[kind, n, amount, price], ...]
	for i in l.size(): var p := _at(h, i, l.size(), on_deck); h.S.stands.append([h.id(), l[i][0], p.x, p.y, l[i][1], l[i][2], l[i][3], 0])
static func loot(h: RefCounted, n: Dictionary) -> void:
	var m: Dictionary = h.data.d.map.loot; var S: RefCounted = h.S; S.stands = []; var extra: int = S.run[7]; S.run[7] = 0; var l := []; S.run[5] = []
	for i in maxi(1, extra):
		for k: String in n.loot:
			if k == "gun" and S.guns.size() >= int(h.data.d.rules.guns_most): k = m.gun.if_full
			var d: Dictionary = m[k]; if d.has("cogs"): S.cogs += int(d.cogs)
			match k:
				"coins": h.coins_(h.rng.randi_range(d.coins[0], d.coins[1]), Vector3.ZERO)
				"ammo": for a: String in _ammo(h, int(d.kinds)): l.append(["ammo", h.data.no("ammo", a), int(d.loads), 0])
				"trinket", "trinket2": for a: String in trinkets(h, int(d.show)): l.append(["trinket", h.data.no("trinkets", a), 2 if d.get("polished", false) else 1, 0])
				"wagon": for a: String in _some(h, own(h, "wagons").filter(func(x: String) -> bool: return not S.kinds().has(x)), int(d.show)): l.append(["wagon", h.data.no("wagons", a), 1, 0])
				"gun": for a: String in _some(h, own(h, "guns"), int(d.show)): l.append(["gun", h.data.no("guns", a), 1, 0])
			S.run[5] = [k, int(d.get("take", 99))]
	_lay(h, l.slice(0, 6), true)
static func _some(h: RefCounted, l: Array, n: int) -> Array: _mix(l, h.rng); return l.slice(0, n)
static func _ammo(h: RefCounted, n: int) -> Array: return _some(h, own(h, "ammo").filter(func(x: String) -> bool: return not h.data.ammo(x).get("endless", false)), n)
static func shop(h: RefCounted) -> void:
	var s: Dictionary = h.data.d.map.shop; var S: RefCounted = h.S; S.stands = []; S.run[5] = []; var l := []; var pr: Dictionary = h.data.d.trinkets.prices
	for a: String in trinkets(h, int(s.trinkets) + int(sum(h, "shop_trinkets"))): l.append(["trinket", h.data.no("trinkets", a), 1, int(pr[str(int(h.data.trinket(a).rank))])])
	for a: String in _ammo(h, int(s.ammo)): l.append(["ammo", h.data.no("ammo", a), int(h.data.ammo(a).loads), int(h.data.ammo(a).price)])
	for a: String in _some(h, own(h, "wagons").filter(func(x: String) -> bool: return not S.kinds().has(x)), int(s.wagons)): l.append(["wagon", h.data.no("wagons", a), 1, int(h.data.d.train.wagons[a].price)])
	if S.guns.size() < int(h.data.d.rules.guns_most): for a: String in _some(h, own(h, "guns"), int(s.guns)): l.append(["gun", h.data.no("guns", a), 1, int(h.data.gun(a).price)])
	l.append(["mend", 0, int(s.mend.hull), int(s.mend.price)]); _lay(h, l); _go(h)
static func shed(h: RefCounted) -> void:
	h.S.stands = []; var c: Array = h.data.d.map.shed.choose_one; var l := []; for i in c.size(): l.append(["shed", i, 1, 0])
	_lay(h, l); _go(h)
static func stranger(h: RefCounted, n: String) -> void:
	h.S.stands = []; var c: Array = h.data.d.encounters.encounters[n].choices; var l := []; for i in c.size(): l.append(["sign", i, 1, int(c[i].get("cost", 0))])
	_lay(h, l); _go(h)
static func depot(h: RefCounted) -> void:
	h.S.stands = []; for c: Array in CORNERS: _offer(h, c)
	h.S.stands.append([990, "crew", 8.4, 3.2, 0, 1, 0, 0]); _go(h)
	if h.game.keep.best.won > 0: h.S.stands.append([991, "express", 6.9, 3.2, 0, 1 if h.fast else 0, 0, 0])
const CORNERS := [[-6.0, "larder shed", "gun rack"], [-1.5, "curio cupboard", "ticket window"], [3.0, "yard", "engine shed"]]      # three things at a time: of each corner the cheapest that nobody here has
static func _offer(h: RefCounted, c: Array) -> void:
	var d: Dictionary = h.data.d.depot.unlocks; var best := ""; for u: String in d: if d[u].place in c and not h.S.unlocked(u) and (not d[u].has("needs") or h.S.unlocked(d[u].needs)) and (best == "" or int(d[u].price) < int(d[best].price)): best = u
	if best != "": h.S.stands.append([1000 + d.keys().find(best), "unlock", c[0], 4.6, h.data.no("unlocks", best), 1, int(d[best].price), 0])
static var _wait := 0.0
static func offers(h: RefCounted, dt: float) -> void:            # bought, or somebody came who has it: gone, and a little later the next one of that corner lies there
	for s: Array in h.S.stands.duplicate(): if s[1] == "unlock" and h.S.unlocks.has(s[4]): h.S.stands.erase(s); _wait = 1.5
	if _wait > 0.0: _wait -= dt; if _wait <= 0.0: for c: Array in CORNERS: if not h.S.stands.any(func(s: Array) -> bool: return s[1] == "unlock" and s[2] == c[0]): _offer(h, c)
static func _go(h: RefCounted) -> void: h.S.stands.append([999, "go", 1.25, 1.25, 0, 1, 0, 0])
## Somebody pressed on a stand. false: not to be had
static func press(h: RefCounted, who: String, id: int) -> bool:
	var S: RefCounted = h.S; var s: Array = []; for q: Array in S.stands: if q[0] == id: s = q
	if s.is_empty() or s[7]: return false
	if s[6] > S.coins and s[1] not in ["unlock", "go", "crew"]: return false
	var ids: Dictionary = h.data.ids; var p := Vector3(s[2], 1.9, s[3])
	match s[1]:
		"go": h.ready(who); return true
		"unlock", "crew": return true
		"express": h.fast = not h.fast; s[5] = 1 if h.fast else 0; return true
		"trinket": if S.shelf.size() >= int(h.data.d.rules.shelf.places) + int(sum(h, "shelf")): return false
		"gun": if S.guns.size() >= int(h.data.d.rules.guns_most): return false
		"wagon": if S.cars.size() >= 2 + int(h.data.d.train.wagons_most): return false
	S.coins -= int(s[6]); h.say("had", [s[1], s[4], s[2], s[3], who])
	match s[1]:
		"trinket": S.shelf.append([s[4], 1 if s[5] == 2 else 0])
		"ammo": ammo(h, s[4], int(s[5]))
		"gun": h.add_gun(ids.guns[s[4]])
		"wagon": h.add_car(ids.wagons[s[4]])
		"mend": S.hull = minf(S.full, S.hull + float(s[5])); s[5] = int(s[5]); S.run[5] = [S.run[5][0] + 1 if S.run[5] and S.run[5][0] is int else 1]; if S.run[5][0] < int(h.data.d.map.shop.mend.times): return true
		"shed": do_(h, h.data.d.map.shed.choose_one[s[4]].does, who); for q: Array in S.stands: if q[1] == "shed": q[7] = 1
		"sign":
			var c: Dictionary = h.data.d.encounters.encounters[map_(h.data, S.run[0])[S.run[1]].enc].choices[s[4]]; if c.says: h.say("says", [c.says])
			do_(h, c.does, who); for q: Array in S.stands: if q[1] == "sign": q[7] = 1
	s[7] = 1
	if S.phase == "loot" and s[1] != "ammo": S.run[5][1] -= 1; if S.run[5][1] <= 0: for q: Array in S.stands: if q[1] != "ammo" and not q[7]: q[7] = 2
	return true
static func ammo(h: RefCounted, n: int, loads: int) -> void:
	var most := int(h.data.d.rules.ammo.loads_most); var S: RefCounted = h.S
	for q: Array in S.stock: if q[0] == n: q[1] = mini(most, q[1] + loads); return
	if S.stock.size() < int(h.data.d.rules.ammo.special_places): S.stock.append([n, mini(most, loads)]); return
	var low: Array = S.stock[0]; for q: Array in S.stock: if q[1] < low[1]: low = q
	low[0] = n; low[1] = mini(most, loads)                       # the crate with the least in it is filled anew
static func do_(h: RefCounted, l: Array, who: String) -> void:
	var S: RefCounted = h.S
	for d: Array in l:
		match d[0]:
			"coins": S.coins = maxi(0, S.coins + int(d[1]))
			"coins_share": S.coins = maxi(0, int(S.coins * (1.0 + float(d[1]))))
			"cogs": S.cogs += int(d[1])
			"hull": S.hull = clampf(S.hull + float(d[1]), 1.0, S.full)
			"hearts": h.say("hearts", [int(d[1])])
			"ammo": ammo(h, h.data.no("ammo", d[1]), int(d[2]))
			"ammo_any": for a: String in _ammo(h, int(d[1])): ammo(h, h.data.no("ammo", a), int(d[2]))
			"trinket": for a: String in trinkets(h, 1, int(d[1]) if d[1] is float else 0): S.shelf.append([h.data.no("trinkets", a), 0]); h.say("had", ["trinket", h.data.no("trinkets", a), 0.0, 3.0, who])
			"gulp": S.run[3] += int(d[1])
			"mount_taken": h.clear_mount(d[1]); S.run[6] = int(d[2])
			"after": S.run.append(["after", int(d[1]), d[2]])
			"next_fight": S.run.append(["next", d[1]]); S.run[7] = int(d[1].get("loot", 1))
			"friend": S.run.append(["friend", d[1]])
			"polish": for q: Array in S.shelf: if not q[1]: q[1] = 1; S._key = -1; break
			"odds":
				var r: float = h.rng.randf(); for q: Array in d[1]: r -= float(q[0]); if r <= 0.0: h.say("says", [q[2]]); do_(h, q[1], who); return
