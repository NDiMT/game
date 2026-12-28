extends "res://tests/events_test.gd"
## The forge: tools/gd.sh 58 -s tests/forge_test.gd     the nine steps, what hangs on the wall, the lines, kneeling, buying, alone and by two with 120 ms between them, and bots on their way through. Prints OK or FAIL for each
const Forge := preload("res://game/events/forge.gd")
const Gear := preload("res://game/gear.gd")
const Items := preload("res://game/items.gd")
const Kit := preload("res://game/kit.gd")
func _all() -> void:
	Book.on = false; seed(5); _nine(); _wares()
	for n in [1, 2]: open(n); _visit("alone: " if n == 1 else "two: ")
	_bots(); print("FORGE bad ", bad); quit(bad)
func forge(sd: int, floor_ := 0, second := 0) -> Node3D:
	runs += 1; var start: Dictionary = Run.chain(1, [])[0]; var s := start.duplicate()
	s.merge({"shape": "forge", "seed": sd, "kind": "forge", "event": "forge", "visit": floor_ * 2 + second, "step": 1, "at": 8 if second else 5, "floor": floor_, "exits": 1 if second else 3, "pay": "", "luck": 0, "waves": []}, true)
	var h: Node = men[0]; h.seed_ = 800000 + runs; Run._known[str(h.seed_, [1])] = [start, s]; h._next = {}; h._enter([1], true); h.host.enter(); run_(1.2)
	for m in men: m.cards = {}; m.due.clear()
	for l in lines: l.clear()
	return h.events.scene
func _nine() -> void:
	var all := 0; var mixed := 0; var open_ := 0; var visits := {}; var late := 0
	for sd in 40:
		var path := []; var seen := []; var rng := RandomNumberGenerator.new(); rng.seed = sd
		for i in Run.ROOMS * Run.FLOORS:
			var o: Array = Run.offers(sd, path); var f := o.filter(func(d): return d.kind == "forge").size(); mixed += int(f > 0 and f < o.size()); all += int(f > 0); var k := rng.randi_range(1, o.size()); path.append(k); var d: Dictionary = o[k - 1]
			if f > 0: seen.append(int(d.visit)); open_ += int(d.waves.is_empty() and d.event == "forge"); late += int(i % 9 in [4, 7])
		visits[str(seen)] = true
	ok("nine steps, the forge in the middle and before the King, behind every door", Run.ROOMS == 9 and all == 240 and mixed == 0 and open_ == 240 and late == 240, "%d %d %d" % [all, mixed, open_]); ok("six visits a run, each its own", visits.keys() == [str([0, 1, 2, 3, 4, 5])], str(visits.keys()))
	var twice := 0; for sd in 300: var l := range(6).map(func(v): return Forge.line(sd, v)); for x in l: twice += int(l.count(x) > 1)
	ok("never the same line twice in a run", twice == 0 and Forge.LINES.size() >= 14, "%d lines" % Forge.LINES.size()); ok("said in one breath", Forge.LINES.all(func(x): return x.length() < 62))
func _wares() -> void:
	var bad_ := []; var by := [[0, 0, 0, 0, 0], [0, 0, 0, 0, 0], [0, 0, 0, 0, 0]]; var other := 0; var ids := {}
	for cls: String in ["knight", "ranger", "mage", "cleric"]:
		var kit := Kit.new(null, cls)
		for sd in 150:
			var f := sd % 3; var o: Array = Forge.offers(sd, 5, "p0", kit, f, 0); var fam := o.map(func(id): return Gear.look(id).fam); if o != Forge.offers(sd, 5, "p0", kit, f, 0): bad_.append("not the same again")
			if o.size() != 3 or fam[0] == fam[1] or fam[1] == fam[2] or fam[0] == fam[2]: bad_.append(o)
			if not fam.all(func(x): return Items.families(kit.cls).has(x)): bad_.append([cls, fam])
			if not o.any(func(id): return Gear.look(id).rare >= 2): bad_.append(["nothing rare", o])
			for id in o: by[f][Gear.look(id).rare] += 1; ids[id] = true
			other += int(o != Forge.offers(sd, 5, "p1", kit, f, 0))
	ok("three families of one's own, one rare or better", bad_.is_empty(), str(bad_.slice(0, 3))); ok("a friend sees others", other > 590, "%d of 600" % other); ok("better further down", by[2][3] + by[2][4] > by[0][3] + by[0][4], str(by)); ok("hardly ever the same again", ids.size() > 1700, "%d of 1800" % ids.size())
func _visit(w: String) -> void:
	var s: Node3D = forge(3); var a: Node = men[0]; var b: Node = men[-1]
	ok(w + "nobody is held up", a.phase == "clear" and men.all(func(m): return m.phase == "clear"))
	for m in men: m.me.life = m.me.most * 0.3; m.me.kit.gold = 500
	stand(a, s._spots.kneel); a.me.yaw = 0.0; run_(0.2); var l0: float = a.me.life; var words := use(a); run_(2.6)
	ok(w + "the fire gives back two fifths", words == "Kneel" and absf(a.me.life - l0 - a.me.most * 0.4) < 2.0, "%s: %.0f of %.0f" % [words, a.me.life - l0, a.me.most]); ok(w + "once", a.events.words() == "")
	if a != b: stand(b, s._spots.kneel); b.me.yaw = 0.0; run_(0.3); var l1: float = b.me.life; use(b); run_(2.6); ok(w + "and once to the other", absf(b.me.life - l1 - b.me.most * 0.4) < 2.0 and a.me.life < a.me.most and a.events.scene.knelt.size() == 2, "%.0f" % (b.me.life - l1)); ok(w + "each his own three", a.wall.map(func(x): return x.id) != b.wall.map(func(x): return x.id))
	ok(w + "he said one thing", lines.all(func(l): return l.filter(func(x): return Forge.LINES.has(x)).size() == 1), str(lines))
	for m in men: stand(m, Vector3(0, 0, 8.5)); m.me.yaw = 0.0
	run_(0.2); ok(w + "nothing is bought from afar", a.usable() != "buy", a.usable())
	var item: Dictionary = a.wall[1]; var p: Vector3 = item.p + Vector3(s._side * 1.1, 0, 0); p = a.solid.resolve(p, 0.36); p.y = 0.0; a.me.place(p, PI / 2 * s._side); run_(0.3); var g0: int = a.me.kit.gold; words = use(a)
	ok(w + "one is bought", item.sold and a.me.kit.weapon.id == item.id and a.me.kit.gold <= g0 - int(item.price) + Gear.melt("w:sword:-:0:0") + 5, "%s %s at %s" % [words, a.me.kit.weapon.id, a.me.p.snapped(Vector3.ONE * 0.1)]); ok(w + "out", leave())
func _bots() -> void:                                            # thirty times through it: nobody hangs; who is hurt kneels, who has gold buys
	for n in [1, 2]:
		open(n); var worst := 0.0; var knelt := 0; var bought := 0; var hurt := 0; var many := 24 if n == 1 else 8
		for i in many:
			var s := forge(i + 1, i % 3, i % 2); var t := 0.0
			for m in men: m.me.life = m.me.most * (0.4 if i % 2 else 1.0); hurt += i % 2; m.me.kit.gold = 40 * (i % 4); m.input.bot = Bot.new(m, {"seed": i + 7})
			var c := [0, 0]
			while men[0].path.size() == 1 and t < 70.0: c = [s.knelt.size(), men.reduce(func(k, m): return k + m.wall.filter(func(x): return x.sold).size(), 0)]; run_(0.2, func(): for m in men: m.input.bot.drive(m.input, DT)); t += 0.2
			worst = maxf(worst, t); knelt += c[0]; bought += c[1]; for m in men: m.input.bot = null; m.input.release("attack")
		ok("bots, %d of them, %d times: they go on" % [n, many], worst < 60.0, "longest %.0f s" % worst); ok("they kneel and buy", knelt >= hurt * 0.9 and bought >= many / 5, "knelt %d of %d, bought %d" % [knelt, hurt, bought])
