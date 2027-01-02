extends SceneTree
## Whole runs by bots, as quick as the machine can: everybody in one process, a clock of their own, a line with lag between them.
## godot --headless --path . -s play/tests/bench.gd -- n=2 runs=6 skill=.5 seed=1 [unlock=all|a,b] [say=1] [fight=name column=4] [secs=90 most of real time] [lag= jitter= loss=]
## Prints a line for each run and the sum: won, minutes, columns, who did the harm, hearts, what was shot and loaded.
const World := preload("res://play/tests/world.gd")
const St := preload("res://play/tests/stubs.gd")
const Link := preload("res://net/link.gd")
const STEP := 1.0 / 24.0
func _initialize() -> void:
	var a := {}; for x: String in OS.get_cmdline_user_args(): a[x.get_slice("=", 0)] = x.substr(x.find("=") + 1) if x.contains("=") else "1"
	for k: String in ["lag", "jitter", "loss"]: if a.has(k): St.Wire.line[k] = float(a[k])
	var n := int(a.get("n", "1")); var runs := int(a.get("runs", "4")); var t0 := Time.get_ticks_msec(); var most := float(a.get("secs", "55")) * 1000.0; var won := 0; var mins := []; var harm := {}; var hulls := 0.0; var done := 0; var falls := 0; var cols := []; var spent := {}; var wall := 0.0
	for r in runs:
		if Time.get_ticks_msec() - t0 > most: break
		var seed_ := int(a.get("seed", "1")) + r; seed(seed_ * 77); var q := play(n, seed_, a, most - (Time.get_ticks_msec() - t0)); if q.is_empty(): print("(time is up)"); break
		done += 1; won += 1 if q.won else 0; mins.append(q.time / 60.0); cols.append(q.col); falls += q.falls; for k: String in q.harm: harm[k] = harm.get(k, 0.0) + q.harm[k]
		for k: String in q.spent: spent[k] = spent.get(k, 0.0) + q.spent[k]
		if a.has("json"): q.seed = seed_; q.n = n; print("JSON ", JSON.stringify(q))
		else: print("RUN seed %d %s %.1f min, column %d in %s, fights %s, falls %d, hurt %s, did %s, cogs %d, shelf %s, cars %s" % [seed_, "WON " if q.won else "LOST", q.time / 60.0, q.col, q.fight, q.fights, q.falls, q.hurt, q.did, q.cogs, q.shelf, q.cars])
	var all := 0.0; for k: String in harm: all += harm[k]
	var hk := harm.keys(); hk.sort_custom(func(x: String, y: String) -> bool: return harm[x] > harm[y]); var st := 0.0; for k: String in spent: st += spent[k]
	var sk := spent.keys(); sk.sort_custom(func(x: String, y: String) -> bool: return spent[x] > spent[y]); mins.sort()
	print("SUM n=%d skill=%s: won %d of %d (%d%%), minutes %s, columns %s, falls %.1f a run, harm a run %d: %s | time: %s | %.0f s" % [n, a.get("skill", "0.5"), won, done, 100.0 * won / maxf(1, done), mins.map(func(x: float) -> float: return snappedf(x, 0.1)), cols, falls / maxf(1, done), all / maxf(1, done), ", ".join(hk.map(func(k: String) -> String: return "%s %d%%" % [k, 100.0 * harm[k] / maxf(all, 1)])), ", ".join(sk.map(func(k: String) -> String: return "%s %d%%" % [k, 100.0 * spent[k] / maxf(st, 1)])), (Time.get_ticks_msec() - t0) * 0.001])
	quit()
func play(n: int, seed_: int, a: Dictionary, ms: float) -> Dictionary:
	var data: RefCounted = load("res://core/data.gd").new(); var t0 := Time.get_ticks_msec(); St.Wire.all.clear(); Link.clock = 1000; var b := a.duplicate(); b.seed = str(seed_); b.mates = str(n); var w: Array = []
	for i in n: w.append(World.new(root, data, i, b))
	for i in n: w[i].go(i, n, b)
	var h: Node = w[0].game; h.host.rng.seed = seed_ * 991; var tick := 0; var end := {}; var began := 0.0
	if a.has("fight"): h.host.start(); h.S.run[1] = int(a.get("node", "1")); h.host.begin(a.fight, a.has("hard"))
	while true:
		tick += 1; Link.clock = 1000 + roundi(tick * STEP * 1000.0); for x: RefCounted in w: x.game.tick(STEP)
		if a.has("say") and tick % 300 == 0: print("  %d s %s hull %d node %s foes %d boiler %d" % [tick * STEP, h.S.phase, h.S.hull, h.S.run[1] if h.S.run else -1, h.foes.alive(), h.S.boiler])
		if h.S.phase != "home" and began == 0.0: began = h.time
		if h.S.phase in ["over", "won"] or a.has("fight") and h.S.phase != "fight":
			var spent := {}; var did := {}; var hurt := 0; var falls := 0; for x: RefCounted in w: falls += x.count.get("off", 0); hurt += x.count.get("hurt", 0); if x.bot: for k: String in x.bot.spent: spent[k] = spent.get(k, 0.0) + x.bot.spent[k]
			for x: RefCounted in w: if x.bot: for k: String in x.bot.did: did[k] = did.get(k, 0) + x.bot.did[k]
			end = {"won": h.S.phase != "over", "time": h.time - began, "col": h.host.column(), "fight": data.id("fights", h.S.fight[0]), "fights": h.S.run[2].size(), "falls": falls, "hurt": hurt, "harm": h.host.harmed.duplicate(), "did": did, "cogs": h.S.cogs, "shelf": h.S.shelf.size(), "cars": h.S.cars.size(), "spent": spent, "hull": h.S.hull}; break
		if tick % 100 == 0 and Time.get_ticks_msec() - t0 > ms: break
		if tick > 108000: print("NEVER ENDS seed ", seed_, " ", h.S.phase); end = {"won": false, "time": 3600.0, "col": h.host.column(), "fight": "stuck", "fights": 0, "falls": 0, "hurt": 0, "harm": {}, "did": {}, "cogs": 0, "shelf": 0, "cars": 0, "spent": {}, "hull": 0}; break
	for x: RefCounted in w: x.free_()
	return end
