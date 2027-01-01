extends "res://core/bot.gd"
## bot=story: plays the whole round with the same input as a thumb, without touching the clock or giving itself anything: axe, bench, pick, spade, spear, Eaves, the house, the cots, the suitcase of the second night, the Left Luggage, the Signal. For tests and films only (tools/film.sh); never in the page.
## Prints STEP <name> clock when something is done, STUCK when a step takes more than three minutes.
var step := 0
var _said_ := -1
var _way2 := 0
var _old := Vector3.ZERO
var _press := 0.0
var _talked := 0
var _tired := {}                                                # step -> clock until which it is left
const STEPS := ["axe", "wood", "bench", "pick", "spade", "spear", "talk", "house", "lens", "stair", "case", "wick", "mend", "fit", "light", "after"]
const FROM := {"twigs": ["sapling", "twigs"], "flint": ["flint_bit", "flint", "boulder"], "stone": ["stone_bit", "stone", "boulder"], "grass": ["grass_tuft", "grass"], "log": ["log", "tuliptree", "wrackpine"], "resin": ["resin", "wrackpine"], "berries": ["berry_bush", "berries"], "root": ["root_top", "root"]}
var _want := {}
func _sig() -> Array: return game.world.fact("m:sig", [0, 0, 0, 0, 0])
func _have(k: String) -> int: return game.me.pockets.count(k) + (1 if game.me.pockets.hand() == k else 0)
func _done(s: String) -> bool:
	var g := _sig(); var w: RefCounted = game.world
	match s:
		"axe": return _have("axe") > 0
		"wood": return _bench() != null or _have("log") >= 6
		"bench": return _bench() != null
		"pick": return _have("pick") > 0 or g[1] > 0 or _have("crank") > 0
		"spade": return _have("spade") > 0 or _opened()
		"spear": return _have("spear") > 0
		"talk": return _talked >= 2
		"house": return g[1] > 0 or _have("crank") > 0
		"lens": return g[0] > 0 or _have("lens") > 0
		"stair": return _opened()
		"case": return _have("ticket") > 0 or g[2] > 0 or _have("wick") > 0 or game.time.day(w.clock) > 2
		"wick": return g[2] > 0 or _have("wick") > 0
		"mend": return g[3] >= 2 and g[4] >= 3 or _have("plank") + g[3] >= 2 and _have("resin") + g[4] >= 3
		"fit": return not ["lens", "crank", "wick", "plank", "resin"].any(func(k: String) -> bool: return _have(k) > 0 and g[["lens", "crank", "wick", "plank", "resin"].find(k)] < [1, 1, 1, 2, 3][["lens", "crank", "wick", "plank", "resin"].find(k)]) or g[0] > 0 and g[1] > 0 and g[2] > 0 and g[3] >= 2 and g[4] >= 3
		"light": return w.fact("m:anchor") != null or g[0] * g[1] * g[2] == 0 or g[3] < 2 or g[4] < 3
	return false
func _opened() -> bool: return game.world.near(Vector3.ZERO, 120.0, func(t: Object) -> bool: return t.kind == "stair:opened").size() > 0
func _bench() -> Object: var l: Array = game.world.near(game.me.p, 200.0, func(t: Object) -> bool: return t.kind == "bench"); return l[0] if l else null
func _kind(k: String) -> Object:
	var best: Object = null; for t: Object in game.world.near(game.me.p, 400.0, func(t: Object) -> bool: return t.kind == k): if best == null or t.p.distance_to(game.me.p) < best.p.distance_to(game.me.p): best = t
	return best
func _now() -> String:
	if str(game.args.get("only", "")) == "light" and not _done("fit"): return "fit"
	if str(game.args.get("only", "")) == "light" and not _done("mend"): return "mend"
	if game.args.has("only"): return str(game.args.only) if _opened() or str(game.args.only) != "wick" else "stair"
	if game.me.p.x > 200.0 and _have("wick") == 0: return "wick" if game.me.meters.health > 30.0 else "after"
	for s: String in STEPS:
		if _tired.get(s, 0.0) > game.world.clock and not (s in ["fit", "mend"] and _sig()[0] + _sig()[1] + _sig()[2] + _have("wick") + _have("lens") + _have("crank") >= 3) or _done(s): continue
		if s == "talk" and (game.time.day(game.world.clock) < 2 or game.time.part(game.world.clock) != "day"): continue
		if s == "case" and (game.time.day(game.world.clock) != 2 or game.time.part(game.world.clock) != "night" or game.time.into(game.world.clock) < 54.0): continue
		if s == "wick" and (_have("ticket") == 0 and game.time.day(game.world.clock) < 3 or game.me.meters.health < 60.0 or game.time.part(game.world.clock) == "day" and game.time.left(game.world.clock) < 60.0): continue
		if s == "light" and (game.time.part(game.world.clock) != "night" or game.time.day(game.world.clock) < 3): continue
		return s
	return ""
func _needs() -> Dictionary:
	var o := super._needs(); for k: String in _want: if _have(k) < int(_want[k]): for f: String in FROM.get(k, []): if f != "boulder" or _have("pick"): o[f] = maxf(o.get(f, 0.0), 5.0)
	return o
func _pressing(inp: Node, dt: float) -> void:                    # one clear press now and then, as a thumb does
	_press -= dt
	if _press < 0.0: _press = 0.7; inp.press("act")
	elif _press < 0.55: inp.release("act")
func _walk_to(inp: Node, to: Vector3, near: float, _dt: float) -> bool:    # true when there
	var me: RefCounted = game.me; if Vector2(to.x - me.p.x, to.z - me.p.z).length() < near: inp.move = Vector2.ZERO; return true
	_go(inp, to); return false
var _grid: AStarGrid2D
var _gat := -99.0
var _path: PackedVector2Array = []
var _bad: Array[Vector2] = []                                     # where one got stuck: not again
var _goal2 := Vector2(1e9, 0)
var _stand2 := 0.0
func _go(inp: Node, to: Vector3) -> void:                       # a way round water, rocks and trees, as eyes would find it
	var me: RefCounted = game.me; var here := Vector2(me.p.x, me.p.z); var there := Vector2(to.x, to.z)
	if here.distance_to(there) < 2.2: super(inp, to); return
	var w: RefCounted = game.world
	if _old.distance_to(me.p) > 0.4: _old = me.p; _stand2 = w.clock
	if _grid == null or w.clock - _gat > 25.0 or (_grid.region.position.x > 300) != (me.p.x > 200.0) or w.clock - _stand2 > 2.0 and w.clock - _gat > 2.0:
		_gat = w.clock; _grid = AStarGrid2D.new(); var low: bool = me.p.x > 200.0; _grid.region = Rect2i(398, 0, 50, 36) if low else Rect2i(-90, -90, 180, 180); _grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _grid.update()
		for x in range(_grid.region.position.x, _grid.region.end.x): for z in range(_grid.region.position.y, _grid.region.end.y): if not game.country.walk_at(x, z): _grid.set_point_solid(Vector2i(x, z))
		for t: Object in w.near(Vector3(422, 0, 17) if low else Vector3.ZERO, 130.0):
			var r: float = float(t.def.solid) * t.size; if r < 0.15: continue
			r += 0.6; for x in range(ceili(t.p.x - r), floori(t.p.x + r) + 1): for z in range(ceili(t.p.z - r), floori(t.p.z + r) + 1): if Vector2(x - t.p.x, z - t.p.z).length() < r and _grid.is_in_boundsv(Vector2i(x, z)): _grid.set_point_solid(Vector2i(x, z))
		if w.clock - _stand2 > 2.0 and _path: _bad.append(_path[0]); _bad = _bad.slice(-6)
		for b_: Vector2 in _bad: if _grid.is_in_boundsv(Vector2i(b_)): _grid.set_point_solid(Vector2i(b_))
		_goal2 = Vector2(1e9, 0)
	if _goal2.distance_to(there) > 1.0 or _path.is_empty():
		_goal2 = there; var a := _free(here); var b := _free(there); _path = _grid.get_point_path(a, b, true)
	while _path.size() > 1 and here.distance_to(_path[0]) < 1.1: _path.remove_at(0)
	super(inp, Vector3(_path[0].x, 0, _path[0].y) if _path else to)
func _free(p: Vector2) -> Vector2i:
	var c := Vector2i(p.round()); c = c.clamp(_grid.region.position, _grid.region.end - Vector2i.ONE); for r in 8: for dx in range(-r, r + 1): for dz in range(-r, r + 1): if maxi(absi(dx), absi(dz)) == r and _grid.is_in_boundsv(c + Vector2i(dx, dz)) and not _grid.is_point_solid(c + Vector2i(dx, dz)): return c + Vector2i(dx, dz)
	return c
func _at(inp: Node, k: String, verb: String, dt: float) -> void:
	var t: Object = _kind(k); if t == null: return
	var tg: Dictionary = game.me.target; if tg.get("verb", "") == verb and tg.get("t") == t and not tg.has("need"): inp.move = Vector2.ZERO; _pressing(inp, dt); return
	var d: Vector3 = t.p - game.me.p; d.y = 0.0; var near: float = float(t.def.solid) * t.size + 0.7
	if d.length() < near + 2.5 and d.length() > near: super._go(inp, t.p); return
	if _walk_to(inp, t.p, near, dt): for e: Dictionary in game.me.verbs(t): if e.verb == verb and not e.has("need"): game.me.begin(e, true); return
func _make(k: String) -> bool:
	var me: RefCounted = game.me; var r: Dictionary = {}; for q: Dictionary in game.data.recipes: if q.id == k: r = q
	_want = r.needs; if me.can(k) == "": me.make(k); return true
	return false
var _wig := -1.0
var _wd := Vector2.ZERO
var _wp0 := Vector3.ZERO
var _wt := 0.0
func drive(inp: Node, dt: float) -> void:                        # who pushes and does not get on goes another way for a moment, as anybody would
	var c: float = game.world.clock; var still: bool = game.state == "play" and game.me.doing.is_empty() and not game.me.dead and game.me.using.is_empty() and game.folk.now.is_empty()
	if c < _wig and _wig - c < 2.0 and still: inp.move = _wd; return
	_drive(inp, dt); if not still or inp.move.length() < 0.3 or game.me.p.distance_to(_wp0) > 0.7: _wp0 = game.me.p; _wt = 0.0
	else: _wt += dt
	if _wt > 3.5: _wt = 0.0; _wig = c + 1.3; _wd = Vector2.from_angle(randf() * TAU)
func _drive(inp: Node, dt: float) -> void:
	if game.args.has("trace") and absf(game.world.clock - float(game.args.trace)) < 1.5: print("T ", snappedf(game.world.clock, 0.03), game.me.p.snapped(Vector3.ONE * 0.01), " ", game.me.target.get("verb"), " ", game.me.target.t.id if game.me.target.get("t") else 0, " doing ", game.me.doing.get("verb"), " go ", game.me.doing.get("go"), " far ", _far_.id if _far_ else 0, " act ", inp.held("act"), " went ", snappedf(game.me._went, 0.1), " mv ", inp.move)
	inp.move = Vector2.ZERO; if game.state != "play": return
	var me: RefCounted = game.me; var w: RefCounted = game.world; var part: String = game.time.part(w.clock); _want = {}; var s := _now(); var i := STEPS.find(s)
	if i != _said_: _said_ = i; step = i; print("STEP ", s, " clock ", roundi(w.clock), " day ", game.time.day(w.clock), " ", part, " meters ", me.meters.values().map(func(x: float) -> int: return roundi(x))); _tired["_t"] = w.clock
	if s != "" and w.clock - float(_tired.get("_t", 0.0)) > 170.0 and part == "day": print("STUCK at ", s, " at ", me.p.snapped(Vector3.ONE * 0.1), " target ", me.target.get("verb", ""), " bench ", _bench().p.snapped(Vector3.ONE * 0.1) if _bench() else null, " has ", me.pockets.all().map(func(q: Array) -> String: return "%s:%d" % [q[0], q[1]]), " doing ", me.doing.get("verb", ""), " far ", [_far_.kind, _far_.p.snapped(Vector3.ONE * 0.1), _far_.gone] if _far_ else null, " want ", want.kind if want else "", " path ", _path.slice(0, 3), " page ", game.face.page, " lies ", me.lies, " can ", me.can("spear"), " foes ", game.creatures.foes(me.p, 5.0).size()); _tired[s] = w.clock + 60.0; return
	if me.using and not me.dead: return
	if me.dead or me.placing: super.drive(inp, dt); return
	if not game.folk.now.is_empty(): inp.release("act"); _talk(inp, dt); return
	if s == "talk" and game.folk._walk: inp.release("act"); return
	var below: bool = game.under(me.p); if not below: _wp = 0
	if below and s == "wick" or below and s != "wick": _below(inp, dt, s); return
	if game.creatures.foes(me.p, 5.0): super.drive(inp, dt); return
	if part == "day" and _kind("dropped_bag") and _tired.get("bag", 0.0) < w.clock:
		if _bagt == 0.0: _bagt = w.clock
		if w.clock - _bagt > 30.0: _bagt = 0.0; _tired.bag = w.clock + 900.0
		_at(inp, "dropped_bag", "open", dt); return
	var free := 0; for q: Variant in me.pockets.slots: free += int(q == null)
	if free < 2 and me.doing.is_empty():                        # too much carried: the heaviest nonsense goes
		var had := {}; for j in me.pockets.slots.size():
			var q: Variant = me.pockets.slots[j]; if q == null: continue
			if q[0] in ["muck", "tag", "petals", "bone", "salt", "scale"] or had.has(q[0]) and q[0] in ["stone", "grass", "twigs", "flint", "log"]: me.let_go(j); return
			had[q[0]] = true
	if me.meters.hunger < 50.0: for j in me.pockets.slots.size(): if me.pockets.slots[j] and game.data.item(me.pockets.slots[j][0]).get("food", [0])[0] > 4 and me.pockets.slots[j][0] != "mushroom": me.use(j); return
	var story_night: bool = (s in ["light", "case"] or game.args.has("only")) and part == "night"
	if part in ["dusk", "night"] and not story_night and (part == "night" or game.time.left(w.clock) < 45.0): super.drive(inp, dt); return
	if me.doing and s in ["house", "stair", "fit", "light", "lens", "case"]: if int(me.doing.get("v", {}).get("strikes", 0)) > 0: inp._down["act"] = true
	if me.doing and s in ["house", "stair", "fit", "light", "lens", "case"]: return
	if me.meters.hunger < 62.0 and _food() < 2 and not story_night and me.doing.is_empty(): _want = {"berries": 6, "root": 6}; _hungry = true
	elif _hungry and _food() < 8 and not story_night: _want = {"berries": 6, "root": 6}
	else: _hungry = false
	match s if not _hungry else "":
		"axe": if _make("axe"): return
		"wood": _want = {"log": 6, "stone": 4, "flint": 3, "twigs": 6}
		"bench": if _make("bench"): return
		"pick", "spade": if _make(s): return
		"spear":
			if _have("cord") < 1:
				_make("cord")
				if _have("grass") < 4: _want = {"grass": 4}
			else:
				_want = {"log": 1, "flint": 2}
				if _have("log") >= 1 and _have("flint") >= 2: me.make("spear"); return
		"talk":
			if me.target.get("verb", "") == "talk": _pressing(inp, dt); return
		"house": _at(inp, "house", "mine", dt); return
		"lens": if _kind("lens"): _at(inp, "lens", "take", dt); return
		"stair": _at(inp, "stair", "dig", dt); return
		"wick": _at(inp, "stair:opened", "enter", dt); return
		"fit": _at(inp, "signal", "fit", dt); return
		"light":
			if me.lit <= 0.0 and me.pockets.hand() != "torch": if _have("torch"): _hold("torch")
			if me.lit <= 0.0 and not _have("torch") and me.can("torch") == "": me.make("torch"); return
			_at(inp, "signal", "light", dt); return
		"case":
			if me.pockets.hand() != "torch" and _have("torch"): _hold("torch")
			if not _have("torch") and me.can("torch") == "": me.make("torch"); return
			_at(inp, "suitcase", "open", dt); return
		"mend":
			if _have("plank") + int(_sig()[3]) < 2 and _have("log") >= 2: me.make("plank"); return
			elif _have("plank") + int(_sig()[3]) < 2: _want = {"log": 4}
			else: _want = {"resin": 3}
			if _want.is_empty(): return
	if s == "talk" and not _hungry: var q: Vector3 = game.folk.stand.hush[0] if game.folk.stand.has("hush") else game.country.places.eaves[0]; _walk_to(inp, q, 1.3, dt); return
	_look2 -= dt
	for k: String in _want: if _have(k) < int(_want[k]) and me.doing.is_empty():      # what is missing is fetched, however far it lies
		if _far_ == null or _far_.gone or _far_.kind.ends_with(":picked") or _look2 < 0.0 or not _far_.kind.get_slice(":", 0) in FROM[k]:
			_look2 = 3.0; _far_ = null; var best := INF
			for t: Object in w.near(me.p, 160.0):
				if not (t.kind if t.def.get("lies", false) else str(t.def.get("base", ""))) in FROM[k] or t.p.x > 200.0 or t.kind.ends_with(":picked") or _not.get(t.id, 0.0) > w.clock: continue
				var e: Array = me.verbs(t); if e.is_empty() or e[0].has("need") or e[0].verb == "dig": continue
				var l: float = t.p.distance_to(me.p); if l < best: best = l; _far_ = t
		if _far_:
			inp.release("act"); if me.target.get("t") == _far_ or _far_.p.distance_to(me.p) < 1.3 and me.target.get("verb", "") in ["take", "pick"]: inp.press("act"); _not[_far_.id] = w.clock + (5.0 if me.target.get("t") == _far_ else 0.5); return
			_walk_to(inp, _far_.p, 0.4 + float(_far_.def.solid), dt); return
	super.drive(inp, dt)
var _far_: Object = null
var _hungry := false
var _bagt := 0.0
func _food() -> int:
	var n := 0
	for q: Array in game.me.pockets.all(): n += int(q[1]) if game.data.item(q[0]).get("food", [0])[0] > 4 and q[0] != "mushroom" else 0
	return n
var _look2 := 0.0
var _t2 := 0.0
var _n2 := 0
func _talk(_inp: Node, dt: float) -> void:                       # reads, then takes the first answer, four times
	_t2 -= dt; if _t2 > 0.0: return
	_t2 = 3.0; _n2 += 1; var l: Array = game.folk.now.get("choices", [])
	if _n2 > 9 or game.folk.now.is_empty(): _talked += 1; _n2 = 0; game.folk.close(); game.face.close(); return
	if l: l[0][2].call()
	else: game.folk.next()
const WAY := [[4, 16], [9, 16], [15, 18], [21, 19], [25.8, 21], [29, 20], [33, 19.5], [36.5, 14.5], [38, 12.7]]
var _wp := 0
func _below(inp: Node, dt: float, s: String) -> void:
	var me: RefCounted = game.me; if me.doing: return
	if me.meters.health < 70.0 and not game.creatures.foes(me.p, 4.0): for j in me.pockets.slots.size(): if me.pockets.slots[j] and game.data.item(me.pockets.slots[j][0]).get("food", [0, 0])[1] > 3: me.use(j); return
	var hook: Object = _kind("hook_five"); var b: Variant = null; for x: Object in game.creatures.near(me.p, 30.0): if x.kind == "attendant": b = x
	if me.pockets.hand() == "": for k: String in ["spear", "axe"]: if _have(k): _hold(k)
	if s != "wick":                                             # back up
		var up: Object = _kind("way_up"); _wp = mini(_wp, WAY.size() - 1)
		if _walk_to(inp, Vector3(400.0 + WAY[_wp][0], 0, WAY[_wp][1]), 1.0, dt): _wp = maxi(0, _wp - 1)
		if me.p.distance_to(up.p) < 4.0: inp.move = Vector2.ZERO; _at(inp, "way_up", "enter", dt)
		return
	if me.target.get("verb", "") == "gift":
		for j in me.pockets.slots.size(): if me.pockets.slots[j] and me.pockets.slots[j][0] == "ticket": me.last = j
		_pressing(inp, dt); return
	for t: Object in game.world.near(me.p, 30.0, func(t: Object) -> bool: return t.kind == "wick"): _at(inp, "wick", "take", dt); return
	if hook and hook.kind == "hook_five" and me.target.get("t") == hook: _pressing(inp, dt); return
	if game.creatures.foes(me.p, 3.0) and (b == null or _have("ticket") == 0): inp.press("strike") if Engine.get_process_frames() % 10 == 0 else null; return
	if _wp < WAY.size() - 1:
		if _walk_to(inp, Vector3(400.0 + WAY[_wp][0], 0, WAY[_wp][1]), 1.0, dt): _wp += 1
		return
	if b and b.act != "sleep": _walk_to(inp, b.p, 1.7, dt); return
	if me.target.get("verb", "") == "ring": _pressing(inp, dt); return
	_walk_to(inp, Vector3(438.0, 0, 12.4), 0.3, dt)
