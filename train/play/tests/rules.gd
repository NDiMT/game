extends SceneTree
## The rules one by one, with the real code and nobody playing: godot --headless --path . -s play/tests/rules.gd [-- only=word]
## DESIGN 3 of SEAMS.md, points 1-10; the laws of the map; the first five minutes; what a cheat would try; the changes of PLAN.md. Last line: RULES bad 0
const World := preload("res://play/tests/world.gd")
const St := preload("res://play/tests/stubs.gd")
const Link := preload("res://net/link.gd")
const Run := preload("res://play/run.gd")
var data: RefCounted
var bad := 0
var g: Node
var w: RefCounted
var ms := 1000
var only := ""
func _initialize() -> void:
	for x: String in OS.get_cmdline_user_args(): if x.begins_with("only="): only = x.substr(5)
	data = load("res://core/data.gd").new(); var l := get_script().get_script_method_list().map(func(m: Dictionary) -> String: return m.name).filter(func(n: String) -> bool: return n.begins_with("t_") and (only == "" or n.contains(only))) as Array
	var had := {}; for n: String in l: if not had.has(n): had[n] = true; seed(7); print("-- ", n.substr(2).replace("_", " ")); call(n); _end()
	print("RULES bad ", bad); quit(1 if bad else 0)
func ok(x: bool, t: String) -> void: print("   ok  " if x else "   BAD ", t); bad += 0 if x else 1
func near(a: float, b: float, t: String, by := 0.02) -> void: ok(absf(a - b) <= by, "%s: %.2f, wanted %.2f" % [t, a, b])
func new_(a := {}) -> void:
	_end(); St.Wire.all.clear(); Link.clock = ms; a.nobot = "1"; if not a.has("mates"): a.mates = "1"
	w = World.new(root, data, 0, a); g = w.game; g.host.rng.seed = 11; w.go(0, 1, a); go(0.1)
func _end() -> void:
	if w: w.free_()
	w = null; g = null; Link.clock = -1
func go(s: float, f := Callable()) -> void: for i in int(s * 30.0): ms += 33; Link.clock = ms; g.tick(1.0 / 30.0); if f.is_valid(): f.call()
func crowd(n: int) -> void: for i in range(1, n): g._player("x%d" % i).p = Vector3(-3.0 - i, 1.2, 1.4); g.link.seats.append("x%d" % i); g.link.peers["x%d" % i] = {"snaps": [], "seq": 1, "got": 0, "acked": 1 << 40, "last": 1 << 60, "heard": 0, "clock": 0, "off": 0.0, "near": 0.0, "near2": 0.0, "turn": 0, "delay": 0.0, "rtt": 0.0, "term": 0, "busy": 0}
func fight(f := "first_furrow", n := 1, hard := false) -> void:
	new_(); if n > 1: crowd(n)
	g.host.start(); g.S.run[1] = 1; g.S.run[4] = 1; g.host.begin(f, hard); g.host.quiet = true
func foe(k: String, side: String) -> Object: var f: Object = g.foes.spawn(k, side); f.p = Vector3(f.x, f.p.y, f.side * 7.0) if absi(f.side) == 1 else f.p; f.act = "run"; f.pause = 0.0; return f
func thorough() -> void: pass
# ------------------------------------------------------------------ DESIGN 3
func t_1_signs_at_once() -> void:
	for n: int in [1, 2, 3, 4]:
		fight("first_furrow", n); for i in 8: foe("bumpkin", "l" if i % 2 else "r")
		var box := [0]; go(12.0, func() -> void: box[0] = maxi(box[0], g.foes.all.filter(func(f: Object) -> bool: return f.act == "wind").size())); ok(box[0] == int(data.d.rules.scale.signs_at_once[n - 1]), "%d players: at most %d signs at once" % [n, box[0]])
	fight(); var b: Object = g.foes.spawn("bale", "front"); foe("bumpkin", "r"); var box := [false]; go(4.0, func() -> void: if b.act == "wind" and g.foes.all.any(func(f: Object) -> bool: return f.kind == "bumpkin" and f.act == "wind"): box[0] = true); ok(box[0], "a rolling bale keeps nobody else from his turn (foes.gd _turn, FOES)")
func t_2_hull_share() -> void:
	fight(); g.host.add_car("canteen"); var h: float = g.S.hull; g.host._hull(10.0, Vector3(-4, 0, 0), false, "ram"); var a: float = h - g.S.hull; h = g.S.hull; g.host._hull(10.0, Vector3(-11, 0, 0), false, "ram"); near((h - g.S.hull) / a, 0.3, "blow on an extra wagon costs the hull this share"); near(g.S.cars[2][1], 10.0 * data.d.rules.scale.harm[0], "the wagon itself takes all")
func t_3_aim_at() -> void:
	fight(); g.host.add_car("canteen"); g.host.add_car("henhouse"); var c := [0, 0, 0]; for i in 300: g.foes.clear(); var f: Object = g.foes.spawn("bumpkin", "r"); c[mini(2, g.deck.car_at(f.x))] += 1
	ok(c[1] > c[0] and c[1] > c[2] * 1.5, "of 300 foes engine %d, larder %d, extra wagons %d" % c)
func t_4_hull_of_wagons() -> void:
	fight(); var f0: float = g.S.full; g.S.hull = 50.0; g.host.add_car("canteen"); near(g.S.full, f0 + 25, "coupled on: full hull"); near(g.S.hull, 75, "and hull"); g.S.fight[2] = 99; g.S.fight[4] = 0.0; g.host.quiet = false; var h: float = g.S.hull; go(5.5); near(g.S.hull, minf(g.S.full, h + 10 + 20), "after the fight, with the canteen", 0.1)
	fight(); g.host.add_car("canteen"); g.S.cars[2][2] = 13.9; go(0.5); ok(g.S.cars[2][3] >= 1, "a bun is ready"); g.host._hull(30.0, Vector3(-11, 0, 0), false, "ram"); ok(g.S.cars[2][1] >= 24.0 and g.S.fires.size() == 2, "at %d harm it is broken and burns in two places" % g.S.cars[2][1]); var n: int = g.S.cars[2][3]; g.S.cars[2][2] = 13.9; go(0.5); ok(g.S.cars[2][3] == n, "broken: no buns"); g.host.uncouple(2); near(g.S.full, 100, "lost: the full hull falls back")
func t_5_frozen() -> void:
	for k: String in ["bumpkin", "aunt_thresher"]:
		fight(); var f: Object = g.foes.spawn(k, "r"); f.p = Vector3(0, 0, 6); f.st["frozen"] = 2.0; var hits := []; g.shells._meet({"p": f.p, "d": Vector3(0, 0, 1), "harm": 12.0, "mine": true, "flags": 0, "states": [], "shove": 0.3, "colour": Color.WHITE, "cut": {}}, f, hits)
		near(hits[0][1], 12.0 * (2.5 if k == "bumpkin" else 1.5 * float(f.def.soft.closed_times)), k + " frozen, a shot of 12")
func t_6_first_runs() -> void:
	new_({"before": "0"}); near(g.host._ease(), 0.9, "first run"); g.keep.best.runs = 1; near(g.host._ease(), 0.95, "second"); g.keep.best.runs = 2; near(g.host._ease(), 1.0, "third"); g.host.heard("x", "hello", ["0"]); near(g.host._ease(), 0.9, "a friend who is new counts")
	g.keep.best.runs = 0; g.host._newest = 999; g.keep.save_(); g.host.start(); g.S.cogs = 1; g.S.phase = "over"; g._pay(); ok(g.keep.cogs == 8, "the first run brings at least 8 cogs: %d" % g.keep.cogs); g._pay(); ok(g.keep.cogs == 8, "and only once")
func t_7_loot_and_guns() -> void:
	fight(); g.S.phase = "loot"; g.S.run[7] = 1; Run.loot(g.host, {"loot": ["trinket2"]}); var l: Array = g.S.stands.filter(func(s: Array) -> bool: return s[1] == "trinket"); ok(l.size() == 3 and l.all(func(s: Array) -> bool: return s[5] == 2), "three polished to choose from"); ok(Run.press(g.host, "me", l[0][0]) and g.S.shelf.size() == 1 and g.S.shelf[0][1] == 1, "one taken, it shines"); ok(not Run.press(g.host, "me", l[1][0]), "the second is gone")
	for n: int in [1, 2, 3, 4]: new_(); crowd(n); g.host.start(); var a: int = g.S.guns.size(); g.S.run[4] = 1; g.host.enter("map"); ok(a == [1, 2, 3, 3][n - 1] and g.S.guns.size() == [1, 2, 3, 4][n - 1], "%d players: %d guns, after the first fight %d, on %s" % [n, a, g.S.guns.size(), g.S.guns.map(func(q: Array) -> String: return data.id("mounts", q[1]))])
func t_8_express() -> void:
	new_(); g.S.stands = []; g.host.tick(0.03); ok(not g.S.stands.any(func(s: Array) -> bool: return s[1] == "express"), "no lever before the first victory"); g.keep.best.won = 1; g.S.stands = []; g.host.tick(0.03); var s: Array = g.S.stands.filter(func(q: Array) -> bool: return q[1] == "express"); ok(s.size() == 1, "a lever after it"); Run.press(g.host, "me", 991); g.host.start(); ok(g.host.express(), "pulled: the harder train"); g.S.run[1] = 1; g.host.begin("first_furrow"); var h: float = g.S.hull; g.host._hull(10.0, Vector3(-4, 0, 0), false, "ram"); near(h - g.S.hull, 10 * data.d.rules.scale.harm[0] * 1.35, "harm")
	g.S.cogs = 10; g.keep.cogs = 0; g.S.phase = "won"; g._pay(); ok(g.keep.cogs == 15, "ten cogs become %d" % g.keep.cogs)
func t_9_two_lines_of_trinkets() -> void:
	fight(); g.S.shelf = [[data.no("trinkets", "toffee_hammer"), 0], [data.no("trinkets", "copper_wire"), 0]]; g.S.shots = 5; ok("chilled" in g.shells.mods(0, true, "warm").states, "Toffee Hammer: the 6th shot chills"); g.S.shots = 3; ok(not "chilled" in g.shells.mods(0, true, "warm").states, "the 4th does not")
	var a: Object = foe("bumpkin", "r"); var b: Object = foe("bumpkin", "r"); var c: Object = foe("bumpkin", "r"); for f: Object in [a, b, c]: f.p = Vector3(0, 0, 7); f.hp = 50.0
	a.hp = 1.0; a.st["frozen"] = 2.0; g.foes.hurt(a.id, 5.0, Vector3.ZERO, [], "me", "shot"); ok(a.dead and b.hp < 31.0, "a frozen one bursts into its neighbours (20), copper wire jumps (3): left %d and %d of 50" % [b.hp, c.hp]); ok(g.S.stat("bolt_jumps") == 1.0, "lightning jumps once more")
func t_10_butt_shovelled() -> void:
	fight(); g.me.p = Vector3(-4, 1.2, 1.45); var f: Object = foe("bumpkin", "r"); f.x = -4.0; f.p = Vector3(-4, 0, 6.9); var hull: float = g.S.hull; var t := 0.0
	while t < 6.0 and not (f.act == "wind" and f.t > 0.75): go(0.034); t += 0.034
	print("       at %.2f s of its sign it is %.2f m from the rail" % [f.t, absf(f.p.z) - 1.9]); g.input.press("swing"); go(0.1); g.input.release("swing"); ok(f.act == "stun" or f.dead, "shovelled at the rail while it shows its sign: %s" % f.act); go(0.8); near(g.S.hull, hull, "no harm done")
# ------------------------------------------------------------------ the map
func t_map() -> void:
	var least := 99; var most := 0; var sum := 0.0; var n := 0; for s in 200:
		var m := Run.map_(data, s * 7919 + 1); ok(false, "map %d breaks the laws" % s) if not Run._lawful(m) else null
		for i in 5: var k := 0; var f := 0; while m[k].to: k = m[k].to[randi() % m[k].to.size()]; f += 1 if m[k].kind in ["fight", "hard"] else 0
			#
		var q := 0; var c := 0; while m[q].to: q = m[q].to[randi() % m[q].to.size()]; c += 1 if m[q].kind in ["fight", "hard"] else 0
		least = mini(least, c); most = maxi(most, c); sum += c; n += 1
	ok(least >= 4, "200 maps, one way through each: %d to %d fights before her, %.1f in the middle" % [least, most, sum / n])
# ------------------------------------------------------------------ PLAN
func t_plan_waves() -> void:
	for n: int in [1, 2, 4]:
		var both := 0; var all := 0; var few := 9; for s in 20:
			fight("crow_mile" if s % 2 else "gate_lane", n); g.host.rng.seed = s; for k: int in [1, 2, 3, 4]: g.host._queue.clear(); g.S.fight[2] = k; g.host._wave(data.d.fights.fights[data.id("fights", g.S.fight[0])].waves[k], false); var q: Array = g.host._queue; few = mini(few, q.size()); all += 1; both += 1 if q.any(func(x: Array) -> bool: return x[2] != q[0][2]) else 0
		ok(few >= 2 and both * 2 > all, "%d players, from the second wave on: never fewer than %d, %d%% from two sides" % [n, few, 100 * both / all])
func t_plan_batted_finds_somebody() -> void:
	var hit := 0; for s in 20:
		fight("crow_mile"); var a: Object = foe("stilter", "l" if s % 2 else "r"); a.pause = 99.0; var b: Object = foe("bumpkin", "l"); b.pause = 99.0; g.foes.throw_(77, "fork", a.id, a.p + Vector3(0, 3, 0), Vector3(-4, 1.2, 0.5), 0.3); if s % 4 > 1: a.dead = true
		var l: float = a.hp + b.hp; g.shells.bat(g.foes.throws[0]); go(1.6); if a.hp + b.hp < l: hit += 1
	ok(hit == 20, "of 20 batted forks %d hit somebody, also when the thrower is gone" % hit)
func t_plan_bodies() -> void:
	fight("first_furrow", 2); g.me.p = Vector3(-3.7, 1.2, 1.2); g.players.x1.p = Vector3(-3.7, 1.2, 1.25); go(0.6); var d: Vector3 = g.me.p - g.players.x1.p; ok(d.length() > 0.5, "two in one place: %.2f m apart after .6 s" % d.length())
func t_plan_two_chests() -> void:
	fight(); var l := []; for x: float in [-1.9, -2.35, -5.15, -5.6]: for z: float in [0.8, -0.8]: g.me.p = Vector3(x, 1.2, z); g.S.guns = []; var t: Dictionary = g.me.find(); l.append(t.get("job", "") == "take" and not t.has("place"))
	ok(l.all(func(x: bool) -> bool: return x), "doorknobs at both ends of both sides"); for k in 3: g.S.stock = [[1, 3], [2, 3], [3, 3]]; g.me.p = g.me.special(k) + Vector3(0, 0, 0.8); var t: Dictionary = g.me.find(); ok(t.get("place", -1) == k, "crate %d before me is what I take" % (k + 1))
	g.me.p = Vector3(-3.75, 1.2, 1.4); g.me.goal = Vector3(-3.75, 1.2, -1.2); go(1.5); ok(g.me.p.z < -0.9, "one can cross between them")
# ------------------------------------------------------------------ the first minutes
func t_first_run() -> void:
	new_({"before": "0"}); ok(g.S.phase == "fight" and g.host.first() and data.id("fights", g.S.fight[0]) == "first_furrow", "whoever never played is in First Furrow at once"); go(4.0); ok(g.foes.alive() == 1, "one Bumpkin"); var h: float = g.S.hull; go(20.0); near(g.S.hull, h, "which waits while one learns: %s" % [g.host.harmed]); ok(g.foes.alive() == 1, "and nobody else comes"); ok(g.S.heat() != "cold", "the boiler lasts")
func t_go_on() -> void:
	fight("gate_lane"); g.host.quiet = false; go(30.0); g.S.hull = 33.0; g.S.fight[2] = 3; g._store(); var kept: Array = g.keep.run(); var n: int = g.S.fight[2]; g.keep._run = kept; g.go_on("pim"); ok(g.S.phase == "fight" and g.S.hull <= 33.0 and g.S.fight[2] == n - 1, "closed in a fight: back in it, hull %d, its last wave once more" % g.S.hull); go(6.0); ok(g.foes.alive() > 0, "and they come")
	fight("aunt_thresher"); g.host.quiet = false; go(5.0); var b: Object = g.foes.all.filter(func(f: Object) -> bool: return f.boss)[0]; b.hp = b.life * 0.5; go(0.2); g._store(); g.go_on("pim"); go(5.0); b = g.foes.all.filter(func(f: Object) -> bool: return f.boss)[0]; near(b.hp / b.life, 0.5, "she is as hurt as she was", 0.05)
	fight(); g.S.phase = "loot"; Run.loot(g.host, {"loot": ["trinket"]}); g.S.run[1] = 1; var l: Array = g.S.stands.duplicate(true); g._store(); g.go_on("pim"); go(0.2); ok(g.S.phase == "loot" and g.S.stands == l, "closed before the loot: the same things lie there")
func t_first_boom() -> void:                                       # whoever plays slowly: how long till the first boom, and till the first foe falls by his hand
	for k in 4:
		_end(); St.Wire.all.clear(); ms = 1000; Link.clock = ms; w = World.new(root, data, 0, {"before": "0", "mates": "1", "skill": "0.1", "botseed": str(k)}); g = w.game; g.host.rng.seed = 11 + k; w.go(0, 1, {}); var t := 0.0; while g.shells.done.shots == 0 and t < 60.0: go(0.1); t += 0.1
		ok(t < 40.0, "the slowest bot: first boom after %.0f s, hull %d" % [t, g.S.hull]); go(90.0 - t); ok(g.S.phase != "over", "   after 90 s: %s, hull %d, %d shots, %d foes gone" % [g.S.phase, g.S.hull, g.shells.done.shots, g.shells.done.kills])
func t_near_the_gun() -> void:
	fight()
	for x: float in [2.2, 2.6, 3.0, 4.5]:
		g.foes.clear(); var f: Object = foe("bumpkin", "r"); f.pause = 99.0; f.p = Vector3(-1.5, 0, x); var h: float = f.hp; g.shells.fire(Vector3(-1.5, 1.2, 1.5), 0, 0, PI * 0.5, 1, true, {}, 0)
		for i in 20: g.shells.tick(0.03)
		ok(f.hp < h or f.dead, "a foe %.1f m from the middle is hit by the gun above it" % x)
func t_depot_offers() -> void:
	new_({"unlock": "none"}); g.S.stands = []; g.S.unlocks = []; go(0.1); var of := func() -> Array: return g.S.stands.filter(func(s: Array) -> bool: return s[1] == "unlock").map(func(s: Array) -> String: return data.id("unlocks", s[4]))
	ok(of.call() == ["start_kit", "trinkets_warm", "helper_1"], "three things lie there: %s" % [of.call()]); g.S.unlocks.append(data.no("unlocks", "start_kit")); go(0.3); ok(of.call().size() == 2, "one bought: gone"); go(1.6); ok("ammo_jam" in of.call(), "and the next: %s" % [of.call()])
	for i in 40:
		for u: String in of.call(): g.S.unlocks.append(data.no("unlocks", u))
		go(0.3)
	go(2.0); ok(g.S.unlocks.size() == data.d.depot.unlocks.size() or of.call().is_empty(), "all sixteen come round: %d" % g.S.unlocks.size())
# ------------------------------------------------------------------ what a cheat would try
func t_cheat_last_one() -> void:
	fight("crow_mile"); g.host.quiet = false; g.S.fight[2] = 99; var f: Object = foe("stilter", "r"); f.hp = 1e9; f.life = 1e9; var c := [0]; g.S.hooks = []; g.host.god = true; go(60.0, func() -> void: c[0] = maxi(c[0], g.S.hooks.size() if g.S.fight and g.S.fight[4] > 28.0 else 0)); ok(c[0] == 0, "one left alive: no more crates to hook"); go(25.0); ok(g.S.phase != "fight", "and after a while he runs off")
func t_cheat_bullseye_coins() -> void:
	fight(); g.S.shelf = [[data.no("trinkets", "horseshoe"), 0]]; var f: Object = foe("bumpkin", "r"); f.hp = 1e9; for i in 40: g.host._hit("me", [f.id, 1.0, 0, 0, 0, 1]); 
	ok(g.S.coins == 10, "Horseshoe: 40 bullseyes, %d coins" % g.S.coins)
func t_cheat_idle() -> void:                                     # nobody does anything
	for n: int in [1, 2]:
		fight("crow_mile", n); g.host.quiet = false; var k := 0; var t := 0.0; while g.S.phase != "over" and t < 400.0:
			go(1.0); t += 1.0; if g.S.phase not in ["fight", "over"]: k += 1; g.host.begin("crow_mile")
		ok(g.S.phase == "over", "%d who do nothing: swallowed after %d s and %d fights" % [n, t, k])
func t_cheat_hiding() -> void:                                   # is there a place where the crew is never hit?
	var safe := []; for x: float in [7.9, 4.6, 1.2, -0.9, -3.75, -7.0]: for z: float in [1.5, 0.0, -1.5]:
		fight("crow_mile"); var at: Vector3 = g.deck.walk(Vector3(x, 1.2, z), 0.38); g.host.god = true; for i in 3: foe("stilter", "r"); 
		for i in 1500: g.me.p = at; ms += 33; Link.clock = ms; g.tick(1.0 / 30.0); g.S.hooks = []; if w.count.has("hurt"): break
		if not w.count.has("hurt"): safe.append(at)
	ok(safe.is_empty(), "nowhere safe from forks: %s" % [safe])
