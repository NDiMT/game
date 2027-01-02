extends RefCounted
## What only the host does: the train's hurts, waves, the land's surprises, stops, loot, death and home. He changes S (play/state.gd) and foes; everybody sees it a moment later. Whoever becomes the host goes on from there: nothing that matters is kept only here.
##   tick(dt)   heard(who, verb, args)   took_over()
##   blow(foe, how, place, harm, hole)   throw(foe, how, place, secs)   killed(foe, who, how)   points(foe)   ready(who)   enter(phase)   start()
##   id() a number nobody has had     column() of the map     rng     in_tunnel on_bridge
const Run := preload("res://play/run.gd")
var game: Node
var S: RefCounted
var data: RefCounted
var rng := RandomNumberGenerator.new()
var in_tunnel := false
var on_bridge := false
var _land: Array = []                                           # forks and eggs that will come down: {id, how, p, harm, t, hole}
var _queue: Array = []                                          # [s from now, foe, side, gold]
var _ready := {}
var _fire := {}                                                 # fire -> [s to the next harm, s to the next of its kind]
var _spare := 0.0
var _lost := {}                                                 # gun -> s nobody has been holding it
var _deep := 0
var quiet := false                                              # tests: nobody comes
var god := false                                                # tests
func _init(g: Node) -> void: game = g; S = g.S; data = g.data; rng.randomize()
func id() -> int: _id += 1; return _id
var _id := 1
func say(w: String, a: Array) -> void: game.say("fx", [w] + a)
func column() -> int: return int(Run.map_(data, S.run[0])[S.run[1]].c) if S.run else 0
func took_over() -> void:
	_id = 2000 + rng.randi() % 9000 * 10; _ready.clear(); _queue.clear(); _land.clear(); game.foes.took_over()
func tick(dt: float) -> void:
	S.t += dt; var n: int = game.count()
	if S.spare and n > 1 and S.phase in ["map", "home"]: S.spare = []
	_guns(dt)
	match S.phase:
		"home":
			S.speed = 0.0; if S.stands.is_empty(): Run.depot(self)
			else: Run.offers(self, dt)
		"map": _speed(10.0, dt); _vote()
		"fight": _speed(_cruise(), dt); _fight(dt)
		"loot":
			_speed(11.0, dt); if (S.t > 3.0 and not S.stands.any(func(s: Array) -> bool: return not s[7])) or S.t > 16.0: enter("map")
		"stop":
			var l: float = S.plat - S.dist; S.speed = minf(S.speed + 6.0 * dt, maxf(0.6, sqrt(maxf(0.0, 2.0 * 5.0 * l)))) if l > 0.02 else 0.0
			if l <= 0.02: S.dist = S.plat; if S.t > _most_stay(): _ready.clear(); enter("map")
		"over", "won": _speed(2.0 if S.phase == "over" else 12.0, dt); if S.t > (float(data.d.rules.lost.secs) + 1.0 if S.phase == "over" else 7.0): enter("home")
	S.dist += S.speed * dt
	if S.phase in ["fight", "map", "loot"]: _burning(dt); _boil(dt); _drift(dt); _land_(dt)
	if S.phase != "fight" and S.feat and S.feat[2] < S.dist - 40.0: S.feat = []
func _most_stay() -> float: return {"shop": 90.0, "stranger": 45.0, "shed": 30.0}.get(Run.map_(data, S.run[0])[S.run[1]].kind, 60.0)
func _cruise() -> float: return 14.0 * float(data.d.rules.boiler.speed_of_land[S.heat()])
func _speed(to: float, dt: float) -> void: S.speed = move_toward(S.speed, to, dt * 5.0)
# ------------------------------------------------------------------ phases
func _worst() -> String:                                        # what hurt the train most in this run, for the last page
	var w := ""; for k: String in harmed: if w == "" or harmed[k] > harmed[w]: w = k
	return w
func enter(p: String) -> void:
	S.phase = p; S.t = 0.0; _ready.clear()
	match p:
		"home": game.foes.clear(); _queue.clear(); _land.clear(); S.stands = []; S.holes = []; S.fires = []; S.hooks = []; S.feat = []; S.run = []; S.fight = []; S.hull = S.full; S.cars = S.cars.slice(0, 2); S.shelf = []; S.stock = []; S.coins = 0; S.cogs = 0; S.plat = S.dist; S.speed = 0.0; S.boiler = 45.0; S.votes = []; S._key = -1; _first_guns()
		"map": S.stands = []; S.votes = []; S.holes = []; S.fires = []; _gift()
		"fight": S.stands = []
		"loot": S.holes = []; S.fires = []; S.hooks = []
		"over", "won": say("end", [_worst()])
var fast := false                                               # the lever for the harder train, in the depot after the first victory
func start() -> void:                                            # out of the depot
	harmed.clear(); S.run = [rng.randi() & 0xffffff, 0, [0], -int(data.d.rules.gulp.columns_behind), 0, [], 0, 1]; S.seen = []; S.cogs = 0; S.coins = 0; S.shots = 0; S.boost = 0; S.full = float(data.d.rules.hull.full) + Run.sum(self, "hull"); S.hull = S.full; S.boiler = float(data.d.rules.boiler.start); S.cars = [[0, 0.0, 0.0, 0], [1, 0.0, 0.0, 0]]; S.shelf = []; S.stock = []
	for a: Array in data.d.rules.ammo.start: Run.ammo(self, data.no("ammo", a[0]), int(a[1]))
	for u: String in data.d.depot.unlocks: if S.unlocked(u): for x: Array in data.d.depot.unlocks[u].does: if x[0] == "start_ammo": Run.ammo(self, data.no("ammo", x[1]), int(x[2]))
	if fast: S.run.append("express")
	_first_guns(); S.spare = [float(data.d.rules.helper.start_wound), -PI / 2] if game.count() == 1 else []; enter("map")
func _first_guns() -> void:
	S.guns = []; for i in int(data.by(data.d.rules.guns_at_start, game.count())): add_gun("longnose")
func _gift() -> void:                                            # as many guns as hands ask for (rules.more_guns, and a friend who came late)
	var n: int = game.count(); var want := int(data.by(data.d.rules.guns_at_start, n)) + int(data.by(data.d.rules.guns_gift.after_first_fight, n))
	while S.guns.size() < want and S.run[4] >= 1: add_gun("longnose"); say("gift", [])
func add_gun(k: String) -> void:
	var u: Array = S.used(); var m := ""; for q: String in data.d.train.start_guns + ["nose", "tail"]: if not u.has(q) and m == "": m = q
	S.guns.append([data.no("guns", k), data.no("mounts", m), [], 0.0])
func add_car(k: String) -> void: var more := _car_hull(k); S.full += more; S.hull += more; S.cars.append([data.no("wagons", k), 0.0, 0.0, 1]); game.rebuild(); if k == "turret": S.guns.append([0, data.no("mounts", "top"), [], 0.0])
func _car_hull(k: String) -> float: return float(data.d.train.wagons[k].get("does", {}).get("hull", 0.0))
func clear_mount(m: String) -> void: var g: int = S.at_mount(m); if g >= 0: S.guns[g][1] = -1; _lost[g] = 9.0
func ready(who: String) -> void:
	_ready[who] = true; say("ready", [who, _ready.size()]); if game.players.keys().any(func(p: String) -> bool: return not _ready.has(p)): return
	_ready.clear(); if S.phase == "home": start()
	elif S.phase == "stop": enter("map")
func _vote() -> void:
	var there: Array = game.link.seats; S.votes = S.votes.filter(func(v: Array) -> bool: return v[0] < there.size()); var ways := Run.ways(data, S.run); var m: Dictionary = data.d.map.times
	if S.t < 1.0 or not (S.votes.size() >= there.size() and S.t > 1.0 or S.votes and S.t > float(m.vote_most_s) or S.t > float(m.vote_most_s) * 3.0): return
	var c := {}; for v: Array in S.votes: if ways.has(v[1]): c[v[1]] = c.get(v[1], 0) + 1
	var best: int = ways[0]; for w: int in ways: if c.get(w, 0) > c.get(best, 0) or (c.get(w, 0) == c.get(best, 0) and rng.randf() < 0.5): best = w
	travel(best)
func travel(to: int) -> void:
	S.run[1] = to; S.run[2].append(to); S.run[3] += 1; S.run[4] += 1; var n: Dictionary = Run.map_(data, S.run[0])[to]; S.cogs += int(data.d.depot.cogs.column)
	for e: Variant in S.run.slice(8): if e is Array and e[0] == "after": e[1] -= 1; if e[1] <= 0: Run.do_(self, e[2], ""); S.run.erase(e)
	if S.run[6] > 0 and n.kind in ["fight", "hard", "boss"]: S.run[6] -= 1
	match n.kind:
		"fight" when S.run[4] == 1 and game.keep.best.runs == 0 and (not game.keep.dry or game.args.has("before")):
			S.run.append("first"); S.boiler = float(data.d.rules.first_runs.boiler); begin("first_furrow")
			if S.spare: S.spare[0] = 0.0                                # the first boom is the player's own: Mr Spare wakes with the third wave
		"fight", "hard", "boss": begin("in_the_gulp" if n.c <= S.run[3] and n.kind != "boss" else n.fight, n.kind == "hard")
		_:
			enter("stop"); S.plat = S.dist + 46.0
			match n.kind:
				"shop": Run.shop(self)
				"shed": Run.shed(self)
				_: Run.stranger(self, n.enc)
func begin(f: String, hard := false) -> void: S.fight = [data.no("fights", f), 0.0, 0, 1 if hard else 0, 0.0, 0.0, rng.randf_range(10, 16), 0, 1.0, 0]; enter("fight"); if f == "in_the_gulp": S.run[3] -= 2
func again() -> void:                                            # a run taken out of the page's store: it goes on where it stood, never earlier. In a fight the last wave comes once more, the hull is as hurt as it was
	_id = 3000 + rng.randi() % 9000 * 10; _ready.clear(); _queue.clear(); _land.clear(); S.speed = minf(S.speed, 10.0); var n: int = game.count(); if n > 1: S.spare = []
	elif S.spare.is_empty(): S.spare = [float(data.d.rules.helper.start_wound), -PI / 2]
	match S.phase:
		"fight": S.feat = []; S.fight[2] = maxi(0, int(S.fight[2]) - 1); S.fight[4] = 0.0; S.fight[5] = 0.0
		"stop": S.dist = S.plat; S.speed = 0.0
		"loot": S.t = 0.0
		_: enter("map")
func lost() -> void:
	if S.phase in ["over", "home"] or god: return
	game.foes.clear(); _queue.clear(); _land.clear(); S.feat = []; enter("over")
# ------------------------------------------------------------------ a fight
func _fight(dt: float) -> void:
	var F: Array = S.fight; var d: Dictionary = data.d.fights; var f: Dictionary = d.fights[data.id("fights", F[0])]; F[1] += dt; F[4] += dt; _features(f, F)
	if quiet: _queue.clear(); return
	for q: Array in _queue.duplicate():
		q[0] -= dt; if q[0] > 0.0 or (on_bridge and q[2] in ["l", "r"] and q[1] != "wirewalker"): continue
		_queue.erase(q); if game.foes.alive() >= int(data.by(data.d.rules.scale.foes_most, game.count())): continue
		var b: Object = game.foes.spawn(q[1], q[2], q[3]); if first() and F[2] <= 1: b.pause += float(data.d.rules.first_runs.first_foe_waits_s)
	if F[1] < float(d.start_calm): return
	var waves := waves_(f); var there: int = game.foes.alive() + _queue.size()
	if f.has("boss"):
		if F[2] == 0: F[2] = 1; F[4] = 0.0; var b: Object = game.foes.spawn(f.boss, "r"); b.hp = maxf(1.0, b.life * float(F[8]))
		for b: Object in game.foes.all: if b.boss: F[8] = clampf(b.hp / b.life, 0.0, 1.0)
	elif F[2] < waves.size():
		var w: Array = waves[F[2]]; if F[2] == 0 or F[4] >= float(w[1]) or there <= (0 if first() else maxi(int(w[0]), int(data.by(data.d.rules.scale.next_at, game.count())))) and F[4] > float(d.least_gap): _wave(w, F[3] == 1 and F[2] == 2); F[2] += 1; F[4] = 0.0
		return
	elif F[4] > float(d.stragglers_s): for q: Object in game.foes.all.duplicate(): if not q.boss and not q.dead: game.foes.off(q, "fell")      # one left alive on purpose is no mine of gold, and nobody who is stuck somewhere holds up the train
	if there == 0 and F[4] > 1.0: F[5] += dt
	else: F[5] = 0.0
	if F[5] > float(d.end_calm): _won(f)
func first() -> bool: return S.run.size() > 8 and S.run[4] == 1 and S.run.slice(8).has("first")      # the very first fight of a player's life
func waves_(f: Dictionary) -> Array: return f.first if first() and f.has("first") else f.waves + ([data.d.fights.hard.extra_wave] if S.fight[3] else [])
func _wave(w: Array, gold: bool) -> void:
	var x := "l" if rng.randf() < 0.5 else "r"; var n: int = game.count(); var m: float = data.by(data.d.rules.scale.foes, n) * (float(data.d.fights.hard.foes) if S.fight[3] else 1.0) * (float(data.d.depot.express.foes) if express() else 1.0); var at := 0.2
	for e: Variant in S.run.slice(8): if e is Array and e[0] == "next": m *= float(e[1].get("foes", 1.0))
	if first() and S.fight[2] == 2 and S.spare: S.spare[0] = float(data.d.rules.helper.wound_s)
	for g: Array in w[2]:
		var side: String = {"x": x, "o": "r" if x == "l" else "l"}.get(g[2], g[2]); var many := int(g[1]) if first() else maxi(mini(2, int(g[1])) if S.fight[2] else 1, roundi(float(g[1]) * m))
		for i in many:                                               # in pairs, and every third of them from the other side
			var at_side := side; if i % 3 == 2 and S.fight[2] and not first() and side in ["l", "r"]: at_side = "r" if side == "l" else "l"
			_queue.append([at, g[0], at_side, gold]); gold = false; at += 0.15 if i % 2 == 0 and i < many - 1 else 1.3
func _won(f: Dictionary) -> void:
	var n: Dictionary = Run.map_(data, S.run[0])[S.run[1]]; S.feat = []; for e: Variant in S.run.slice(8): if e is Array and e[0] == "next": S.run.erase(e)
	game.happen("won", data.id("fights", S.fight[0])); S.hull = minf(S.full, S.hull + float(data.d.rules.hull.after_fight_back) + S.cars.reduce(func(a: float, c: Array) -> float: return a + float(data.d.train.wagons[data.id("wagons", c[0])].get("does", {}).get("hull_after_fight", 0.0)), 0.0)); S.cogs += int(data.d.depot.cogs.get(n.kind, 2)); say("hearts", [9])
	if f.has("boss"): enter("won"); return
	if f.has("no_loot"): enter("map"); return
	coins_(rng.randi_range(9, 13) + column(), Vector3.ZERO); enter("loot"); Run.loot(self, n)
func coins_(n: int, p: Vector3) -> void: S.coins += n; if n: say("coins", [n, p.x, p.y, p.z])
func _features(f: Dictionary, F: Array) -> void:
	var l: Array = f.things
	if F[7] < l.size() and F[1] >= float(l[F[7]][1]) and S.feat.is_empty():
		var k: String = l[F[7]][0]; F[7] += 1; var q: Dictionary = data.d.fights.features[k]; var v: float = maxf(S.speed, 8.0)
		if k == "points": game.foes.spawn("signal", "l" if rng.randf() < 0.5 else "r")
		else: var d0: float = S.dist + game.deck.nose() + v * float(q.sign) + 8.0; S.feat = [data.no("features", k), d0, d0 + (v * float(q.lasts) if q.has("lasts") else 0.3), 1 if rng.randf() < 0.5 else -1]
	in_tunnel = false; on_bridge = false; if S.feat.is_empty(): return
	var k: String = data.id("features", S.feat[0]); var x: float = S.feat[1] - S.dist; var e: float = S.feat[2] - S.dist
	if e < game.deck.tail() - 12.0: S.feat = []; return
	in_tunnel = k == "tunnel" and x < game.deck.nose() and e > game.deck.tail(); on_bridge = k == "bridge" and x < game.deck.nose() + 4.0 and e > game.deck.tail() - 4.0
	for q: Object in game.foes.all.duplicate():
		if q.dead or q.boss or q.p.x < x or q.p.x > e or q.st.has("feat"): continue
		match k:
			"tunnel": if q.def.get("lane", "") in ["far", "air", "wire"]: q.st["feat"] = 9.0; game.foes.hurt(q.id, 14.0, Vector3(-2, 0, 0), [], "", "tunnel")
			"bridge": if absi(q.side) == 1 and q.def.get("lane", "") != "wire" and not q.aboard() and q.act != "leap": game.foes.off(q, "fell")
			"beam": if q.aboard() and absf(q.p.x - x) < 1.0: q.st["feat"] = 2.0; game.foes.hurt(q.id, float(data.d.fights.features.beam.harm_to_aboard), Vector3(-2, 0, 0), [], "", "beam")
func points(f: Object) -> void: for i in 3: S.hooks.append([id(), "coins", game.deck.nose() + 5.0 + i * 2.4, f.side, rng.randi_range(3, 4)])
func _drift(dt: float) -> void:
	for h: Array in S.hooks.duplicate(): h[2] -= float(data.d.fights.hook.drift) * dt; if h[2] < game.deck.tail() - 9.0: S.hooks.erase(h)
	if S.phase != "fight" or on_bridge or S.fight[2] >= waves_(data.d.fights.fights[data.id("fights", S.fight[0])]).size() and S.fight[4] > 15.0 and S.fight[8] >= 1.0: return
	S.fight[6] -= dt; if S.fight[6] > 0.0 or S.hooks.size() > 2: return
	var q: Dictionary = data.d.fights.hook; S.fight[6] = rng.randf_range(q.every[0], q.every[1]); var g: Array = q.gives[0 if rng.randf() < 0.45 else 1 if rng.randf() < 0.7 else 2]; S.hooks.append([id(), g[0], game.deck.nose() + 7.0, 1 if rng.randf() < 0.6 else -1, int(g[1])])
# ------------------------------------------------------------------ hurts
func blow(f: Object, how: String, p: Vector3, harm: float, hole: bool) -> void:
	say("blow", [f.id if f else 0, how, p.x, p.z]); _hull(harm, p, hole, how)
	if how == "reel": for i in 2: _hole(p + Vector3(1.6 * (i * 2 - 1), 0, 0), harm * 0.5)
func _hull(harm: float, p: Vector3, hole: bool, how: String) -> void:
	harm *= data.by(data.d.rules.scale.harm, game.count()); if god: harm = 0.0
	harm *= _ease() * (float(data.d.depot.express.harm) if express() else 1.0); var c: int = game.deck.car_at(p.x); var at := harm * (float(data.d.rules.wagon.hull_share) if c >= 2 else 1.0)
	S.hull -= at; harmed[how] = harmed.get(how, 0.0) + at; game.happen("hull", [how, at]); if hole: _hole(p, harm)
	if c >= 2 and c < S.cars.size() and S.cars[c][1] < float(data.d.rules.wagon.broken_at): S.cars[c][1] += harm; if S.cars[c][1] >= float(data.d.rules.wagon.broken_at): say("broken", [c]); for i in 2: _fire_at(Vector3(game.deck.cars[c].mid + rng.randf_range(-2, 2), 0, rng.randf_range(-1, 1)))
	if S.hull <= 0.0: S.hull = 0.0; lost()
var harmed := {}                                                # for the tests: what took the hull
func _ease() -> float: var l: Array = data.d.rules.first_runs.harm; var n: int = mini(game.keep.best.runs, _newest); return float(l[n]) if n < l.size() and not game.keep.dry else 1.0      # the first runs of whoever is newest here, nobody is told
var _newest := 999
func express() -> bool: return S.run.size() > 8 and S.run.slice(8).has("express")
func _hole(p: Vector3, harm: float) -> void:
	if S.holes.size() >= int(data.d.rules.hull.holes_most): return
	var q: Vector3 = game.deck.walk(Vector3(game.deck.spot(p.x), 0, clampf(p.z, -1.45, 1.45)), 0.3); for h: Array in S.holes: if Vector2(h[1] - q.x, h[2] - q.z).length() < 0.8: h[3] += harm; return
	S.holes.append([id(), q.x, q.z, harm])
func _fire_at(p: Vector3) -> void:
	if S.fires.size() >= int(data.d.rules.fire.most): return
	var q: Vector3 = game.deck.walk(Vector3(game.deck.spot(p.x), 0, p.z), 0.4); if S.fires.any(func(f: Array) -> bool: return Vector2(f[1] - q.x, f[2] - q.z).length() < 0.7): return
	S.fires.append([id(), q.x, q.z]); say("lit", [q.x, q.z])
func _burning(dt: float) -> void:
	var r: Dictionary = data.d.rules.fire
	for f: Array in S.fires.duplicate():
		var q: Array = _fire.get(f[0], [float(r.hull_every), float(r.spreads_every)]); _fire[f[0]] = q; q[0] -= dt; q[1] -= dt
		if q[0] < 0.0: q[0] = float(r.hull_every); _hull(float(r.hull_harm), Vector3(f[1], 0, f[2]), false, "fire")
		if q[1] < 0.0: q[1] = float(r.spreads_every); var a := rng.randf() * TAU; _fire_at(Vector3(f[1] + cos(a) * 1.3, 0, f[2] + sin(a) * 1.3))
func _boil(dt: float) -> void:
	var b: Dictionary = data.d.rules.boiler; if S.phase != "fight": S.boiler = move_toward(S.boiler, 50.0, dt * 5.0) if S.boiler > 50.0 else S.boiler; S.red = 0.0; return
	S.boiler = maxf(0.0, S.boiler - float(b.burns_per_s) * dt); if S.boiler < float(b.red_from) or S.stat("no_blow") > 0.0: S.red = 0.0; return
	S.red += dt; if S.red < float(b.blows_after_red_s): return
	S.red = 0.0; S.boiler = float(b.blow_leaves); say("boiler", []); _hull(float(b.blow_harm), Vector3(2.0, 0, 0), false, "boiler"); for i in int(b.blow_fires): _fire_at(Vector3(2.0 + rng.randf_range(-1.4, 4), 0, rng.randf_range(-1.6, 1.6)))
func throw(f: Object, how: String, p: Vector3, secs: float) -> void:
	var n := id(); var b: Dictionary = f.def if not f.boss else f.def.blows.straw; var from: Vector3 = f.p + Vector3(0, 0.0 if how == "egg" else f.size * 0.8 if not f.boss else 3.4, 0)
	_land.append({"id": n, "how": how, "p": p, "harm": float(b.harm), "t": secs + (0.3 if game.players.size() > 1 else 0.02), "hole": bool(b.get("hole", false)), "fire": int(b.get("fire", 0))}); game.say("throw", [n, how, f.id, from.x, from.y, from.z, p.x, p.y, p.z, secs])
func _land_(dt: float) -> void:
	for q: Dictionary in _land.duplicate():
		q.t -= dt; if q.t > 0.0: continue
		_land.erase(q); _hull(q.harm, q.p, q.hole, q.how); if q.fire: _fire_at(q.p)
func killed(f: Object, who: String, how: String) -> void:
	var c: Array = f.def.get("coins", [0, 0]); var n: int = 0 if how in ["self", "fell"] else (int(data.d.foes.gold.coins) if f.gold else rng.randi_range(int(c[0]), int(c[1]))) + f.took * (int(f.def.get("pays_back", 0)) if f.def.get("how", "") == "steal" else 0); S.coins += n
	say("kill", [f.id, f.p.x, f.p.y, f.p.z, how, n, who, f.no]); game.happen("kill", f.kind); if f.boss: game.foes.all.filter(func(q: Object) -> bool: return q != f).map(func(q: Object) -> void: game.foes.off(q, "fell")); S.cogs += int(data.d.foes.bosses[f.kind].cogs); return
	if f.kind in ["signal"] or _deep >= int(data.d.trinkets.depth): return
	_deep += 1
	for d: Array in S.does("kill"):
		if d[0].get("if", "") == "burning" and not f.has("burning"): continue
		match d[0].do:
			"bolt": bolt(f.p, float(d[0].n) * d[1], int(d[0].jumps), float(d[0].radius), f.id, who)
			"state": for q: Object in _near(f.p, float(d[0].radius), int(d[0].to), [f.id]): game.foes.hurt(q.id, 0.0, Vector3.ZERO, [d[0].state], who, "burn")
	if f.has("frozen"): for d: Array in S.does("shatter"): burst(f.p, float(d[0].n) * d[1], float(d[0].radius), int(d[0].most), f.id, who)
	_deep -= 1
func _near(p: Vector3, r: float, most: int, but: Array) -> Array: var l: Array = game.foes.all.filter(func(q: Object) -> bool: return not q.dead and not but.has(q.id) and q.kind != "signal" and Vector2(q.p.x - p.x, q.p.z - p.z).length() < r + q.r()); l.sort_custom(func(a: Object, b: Object) -> bool: return a.p.distance_squared_to(p) < b.p.distance_squared_to(p)); return l.slice(0, most)
func bolt(p: Vector3, harm: float, jumps: int, r: float, from: int, who: String) -> void:
	var had := [from]; var l := [p.x, p.y + 0.6, p.z]; harm += S.stat("bolt_harm")
	for i in jumps + int(S.stat("bolt_jumps")):
		var q := _near(p, r, 1, had); if q.is_empty(): break
		p = q[0].p; had.append(q[0].id); l.append_array([p.x, p.y + 0.6, p.z]); game.foes.hurt(q[0].id, harm, Vector3.ZERO, [], who, "bolt")
	if l.size() > 3: say("bolt", l)
func burst(p: Vector3, harm: float, r: float, most: int, but: int, who: String) -> void:
	say("burst", [p.x, p.y, p.z, r]); for q: Object in _near(p, r, most, [but]): var d: Vector3 = q.p - p; d.y = 0.0; game.foes.hurt(q.id, harm, d.normalized(), [], who, "burst")
func _guns(dt: float) -> void:
	var held: Array = game.players.values().map(func(p: Dictionary) -> int: return p.gun)
	for i in S.guns.size():
		S.guns[i][3] = maxf(0.0, S.guns[i][3] - dt); if S.guns[i][1] >= 0 or held.has(i): _lost.erase(i); continue
		_lost[i] = _lost.get(i, 0.0) + dt; if _lost[i] > 1.5: _lost.erase(i); S.guns[i][1] = data.no("mounts", game.deck.free_mount(S.used(), Vector3(-3, 1, 0)))
	for i in S.cars.size():
		var d: Dictionary = data.d.train.wagons[data.id("wagons", S.cars[i][0])].get("does", {}); var every := float(d.get("bun_every", d.get("load_every", 0.0))); if every == 0.0 or S.phase != "fight" or S.cars[i][1] >= float(data.d.rules.wagon.broken_at): continue
		S.cars[i][2] += dt; if S.cars[i][2] >= every: S.cars[i][2] = 0.0; S.cars[i][3] = mini(S.cars[i][3] + 1, int(d.get("most_waiting", 1)))
	if S.spare.is_empty() or S.phase != "fight": return
	S.spare[0] = maxf(0.0, S.spare[0] - dt); _spare -= dt; if _spare > 0.0 or S.spare[0] <= 0.0: return
	var h: Dictionary = data.d.rules.helper; var at: Vector3 = game.deck.mounts.l2.p; var l := _near(at, float(h.reach), 9, []).filter(func(q: Object) -> bool: return not q.shut() and not q.aboard()); if l.is_empty(): return
	_spare = float(h.pause); var q: Object = l[0]; var d: Vector3 = q.p - at; S.spare[1] = atan2(d.z, d.x); var hit := rng.randf() < float(h.hits); say("spare", [q.id if hit else 0, q.p.x, q.p.z])
	if hit: game.foes.hurt(q.id, float(h.harm) * maxf(1.0, Run.sum(self, "helper")), d.normalized() * 0.2, [], "", "shot")
# ------------------------------------------------------------------ what the others (and I) ask. S.apply has said yes already
func heard(who: String, verb: String, a: Array) -> void:
	match verb:
		"hits":
			for q: Variant in a: if q is Array and q.size() >= 6: _hit(who, q)
		"swat":                                                 # [harm, x, z, foe, foe...]
			for i in a.slice(3, 9): var f: Object = game.foes.get_(int(i)); if f: game.foes.hurt(int(i), clampf(float(a[0]), 0.0, 80.0), Vector3(a[1], 0, a[2]), [], who, "swat")
		"bat": _land = _land.filter(func(q: Dictionary) -> bool: return q.id != int(a[0]))
		"stand": if not Run.press(self, who, int(a[0])): game.say("no", ["stand", a], who)
		"hello": for u: Variant in a: if u is String: _newest = mini(_newest, int(u))
		elif u is int and not S.unlocks.has(u) and u < data.ids.unlocks.size(): S.unlocks.append(u)
		"spill": if int(a[0]) < S.guns.size() and S.guns[int(a[0])][1] < 0: _lost[int(a[0])] = 9.0
		"hook": coins_(0, Vector3.ZERO)
		"haul": game.say("fx", ["haul", a[0]])
		"mend": for d: Array in S.does("mend"): S.boost = mini(S.boost + int(d[0].shots), int(d[0].most_waiting))
		"uncouple": uncouple(int(a[0]))
func got_hook(what: String, n: int, who: String) -> void:
	match what:
		"coins": coins_(n, Vector3.ZERO)
		"ammo": for k: String in Run._ammo(self, 1): Run.ammo(self, data.no("ammo", k), 3)
		"hearts": game.say("fx", ["hearts", 2], who)
func _hit(who: String, q: Array) -> void:                       # [foe, harm, x, z (shove), bits of states, flags: 1 bullseye, bolt 2, burst 4, batted 8]
	var f: Object = game.foes.get_(int(q[0])); if f == null: return
	var p: Vector3 = f.p; var l := []; for i in 4: if int(q[4]) & (1 << i): l.append(["burning", "sticky", "chilled", "frozen"][i])
	var fl := int(q[5]); game.foes.hurt(int(q[0]), clampf(float(q[1]), 0.0, 400.0), Vector3(q[2], 0, q[3]), l, who, "bat" if fl & 8 else "shot")
	if fl & 2: var b: Dictionary = data.ammo("thunderjar").bolt; bolt(p, float(b.harm), int(b.jumps), float(b.radius), int(q[0]), who)
	if fl & 4: var b: Dictionary = data.ammo("pincushion").burst; burst(p, float(b.harm), float(b.radius), int(b.most), int(q[0]), who)
	if fl & 1: for d: Array in S.does("hit"): if d[0].do == "coin" and S.fight.size() > 9 and S.fight[9] < int(d[0].get("most_per_fight", 10)): S.coins += 1; S.fight[9] += 1
func uncouple(c: int) -> void:
	if c < 2 or c >= S.cars.size(): return
	var x: float = game.deck.cars[c].mid; for i in S.guns.size(): if S.guns[i][1] >= 0 and game.deck.mounts.get(data.id("mounts", S.guns[i][1]), {"car": 0}).car >= c: S.guns[i][1] = -1; _lost[i] = 9.0
	for q: Array in S.cars.slice(c): S.full -= _car_hull(data.id("wagons", q[0]))
	S.hull = minf(S.hull, S.full); S.cars = S.cars.slice(0, c); S.holes = S.holes.filter(func(h: Array) -> bool: return h[1] > game.deck.cars[c].x1); S.fires = S.fires.filter(func(h: Array) -> bool: return h[1] > game.deck.cars[c].x1); say("dropped", [x]); game.rebuild()
	for f: Object in _near(Vector3(x, 0, 0), float(data.d.rules.wagon.dropped_radius), 20, []): game.foes.hurt(f.id, float(data.d.rules.wagon.dropped_harm), Vector3(-1, 0, 0), [], "", "burst")
