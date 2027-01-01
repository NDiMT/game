extends SceneTree
## tools/gd.sh 55 -s play/tests/duel_test.gd --fixed-fps 60 -- dry=1 blank=1 new=1 seed=5 arms=spear,axe styles=hammer,look foe=skulk n=6 count=1 [off=lid] [guards=1]     -> who wins, with how much life, how long
var main: Node
var game: Node
const Bots := preload("res://play/tests/bots.gd")
func _initialize() -> void: main = load("res://main.tscn").instantiate(); root.add_child(main); _go()
func _go() -> void:
	for i in 4000:
		await process_frame
		if main.game and main.game.state == "play": break
	game = main.game; if game.state != "play": print("NEVER STARTED ", game.state); quit(); return
	for i in 30: await process_frame
	var a: Dictionary = main.args; var at: Vector3 = place(); var bad := 0
	for arm: String in str(a.get("arms", "fists,knife,axe,spear,maul,sling")).split(","):
		for st: String in str(a.get("styles", "hammer,look")).split(","):
			var won := 0; var left := 0.0; var secs := 0.0; var n := int(a.get("n", "5")); var t := {}; var late := 0
			for k in n:
				var r: Array = await duel(arm, st, str(a.get("foe", "skulk")), int(a.get("count", "1")), at, k); won += int(r[0]); left += r[1]; secs += r[2]; late += int(r[2] >= 59.0); for q: String in r[3]: t[q] = t.get(q, 0) + r[3][q]
			print("DUEL %-13s %-7s won %d/%d  late %d  life left %3.0f  secs %4.1f  %s" % [arm, st, won, n, late, left / n, secs / n, t])
	quit(bad)
func place() -> Vector3:                                         # flat, and made empty
	var best: Vector3 = game.me.p; var low := INF
	for i in 400:
		var a := i * 2.4; var q: Vector3 = game.on_land(game.me.p.x + cos(a) * i * 0.12, game.me.p.z + sin(a) * i * 0.12); var n := 0.0
		for k in 8: var e := q + Vector3(cos(k * PI / 4), 0, sin(k * PI / 4)) * 9.0; n += absf(game.country.height_at(e.x, e.z) - q.y) + (0.0 if game.country.walk_at(e.x, e.z) else 50.0)
		if n < low: low = n; best = q
	for t: Object in game.world.near(best, 15.0): game.world.remove(t)
	return best
func duel(arm: String, st: String, foe: String, count: int, at: Vector3, k: int) -> Array:
	var me: RefCounted = game.me; game.creatures.all.clear(); for t: Object in game.world.near(at, 15.0): game.world.remove(t)
	game.world.clock = game.time.at_hour(game.time.at(1, "dawn"), float(main.args.get("hour", "23"))); me.dead = false; me.down = {}; me.p = at; me.pockets.empty(); for w: String in me.pockets.worn: me.pockets.worn[w] = null
	me.meters = {"hunger": 80.0, "health": me.most("health"), "mind": 90.0}; me.creases = 0; me.mercy = 0.0; me.fight = me.Fight.new(); me.fight.setup(me); me.lasts.clear(); me.oils.clear(); me.fight.tally = {"blows": 0, "hits": 0, "caught": 0, "steps": 0, "staggers": 0}
	for s: String in str(main.args.get("skills", "")).split(",", false): me.skills[s] = true
	if arm != "fists": me.pockets.worn.hand = me.pockets.fresh(arm, 1, 0.0)
	if arm == "sling": me.pockets.slots[0] = ["stone", 20, 0.0, 0.0]
	if main.args.has("off"): me.pockets.worn.off = me.pockets.fresh(main.args.off, 1, 0.0)
	if main.args.has("oil"): me.oils[arm] = [main.args.oil, 15]
	var body: String = main.args.get("body", ""); if body: me.pockets.worn.body = me.pockets.fresh(body, 1, 0.0)
	for i in count: var e := k * 1.3 + i * TAU / count; game.creatures.spawn(foe, game.on_land(at.x + cos(e) * (5.0 if arm != "sling" else 9.0), at.z + sin(e) * (5.0 if arm != "sling" else 9.0)))
	var ids: Array = game.creatures.all.keys(); var bot: Object = Bots.new(game, st); bot.guards = main.args.has("guards"); bot.on = true; game.input.bot = bot; game.input.clear(); var t := 0.0
	while t < 60.0:
		await process_frame; t += 1.0 / 60.0; me.dark = -50.0; me.meters.mind = 90.0
		if me.dead or not ids.any(func(i: int) -> bool: return game.creatures.all.has(i) and game.creatures.all[i].act != "die"): break
		for i: int in game.creatures.all.keys(): if not ids.has(i): game.creatures.all.erase(i)
	bot.on = false; var won: bool = not me.dead and t < 59.0; var o := [won, me.meters.health if not me.dead else 0.0, t, me.fight.tally.duplicate()]; me.dead = false; me.down = {}; return o
