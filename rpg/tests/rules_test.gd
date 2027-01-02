extends SceneTree
## The rules of the hero (rules/): tools/gd.sh 58 -s tests/rules_test.gd [-- only=data,stars,learn,hour,trade,craft,bars,loot,save] [talk=1 prints the hour minute by minute]
const Rules := preload("res://rules/rules.gd")
const Skills := preload("res://rules/skills.gd")
const Stars := preload("res://rules/stars.gd")
const Arms := preload("res://rules/arms.gd")
const Craft := preload("res://rules/craft.gd")
const Trade := preload("res://rules/trade.gd")
const Loot := preload("res://rules/loot.gd")
const Foes := preload("res://rules/foes.gd")
const Gear := preload("res://game/gear.gd")
const Items := preload("res://game/items.gd")
const Files := preload("res://core/files.gd")
const T := preload("res://game/table.gd")
var bad := 0
var n := 0
var args := {}
func ok(is_: bool, what: String) -> bool:
	n += 1; if not is_: bad += 1; print("FAIL ", what)
	return is_
func _init() -> void:
	for a in OS.get_cmdline_user_args(): args[a.get_slice("=", 0)] = a.get_slice("=", 1)
	for t in ["data", "stars", "learn", "hour", "trade", "craft", "bars", "loot", "save"]:
		if args.has("only") and not t in args.only.split(","): continue
		var was := bad; var at := Time.get_ticks_msec(); call(t); print("%s %s  %d ms" % ["OK  " if bad == was else "FAIL", t, Time.get_ticks_msec() - at])
	print("RULES ", n, " checks, ", bad, " bad"); quit(1 if bad else 0)
func hero(cls: String, sd := 7) -> RefCounted: var r := Rules.new(); r.new_hero({"class": cls, "name": "Maud", "seed": sd}); return r
func src(p: String) -> String: return FileAccess.get_file_as_string("res://" + p)
func words(s: String) -> int: return s.split(" ", false).size()

func data() -> void:
	var b: Dictionary = Arms.book()
	for f in Items.WEAPONS: ok(b.families.has(f) and b.families[f].stance == Items.WEAPONS[f]["for"] and b.families[f].skill in Skills.IDS, "family " + f)
	for s in b.stances: ok(b.spells.has(b.stances[s].other) and b.spells[b.stances[s].other].stance == s and FileAccess.file_exists("res://game/heroes/%s.gd" % s), "stance " + s)
	for s in b.spells: ok(b.spells[s].skill in Skills.IDS and src("game/heroes/%s.gd" % b.spells[s].stance).contains("func %s()" % b.spells[s].slot), "spell " + s)
	for c in Rules.classes():
		var l: Dictionary = Rules.classes()[c]; ok(l.skills.size() == 2 and l.skills.keys().all(func(x): return x in Skills.IDS), "two skills " + c); ok(words(l.gift.words) <= 14, "gift " + c)
		for id in l.gear: ok(Gear.is_gear(id), "gear " + id)
		var r := hero(c); ok(r.held().id == l.gear[0] and r.spell() == l.spells[0] and r.worn.values().filter(func(u): return u > 0).size() == 2, "dressed " + c)
	for id in Craft.things(): var t := Craft.thing(id); ok(t.has("name") and t.words.length() <= 90, "words " + id); if t.has("make"): ok(t.make.keys().all(func(k): return Craft.thing(k).kind == "stuff"), "made of " + id)
	var world: Dictionary = Files.json("story/places.json").places; for p in world: ok(Foes.book().places.has(p), "no level for the place " + p)
	for p in Foes.book().course: for k in p.packs: ok(world[p.place].packs.any(func(x): return x.id == k), "course %s/%s" % [p.place, k])
	for k in Foes.book().packs: ok(world.has(k.get_slice("/", 0)) and world[k.get_slice("/", 0)].packs.any(func(x): return x.id == k.get_slice("/", 1)), "level of a pack " + k)
	var sky: Array = Files.json("story/stars.json").constellations; for i in 8: ok(sky[i].id == Stars.book().constellations[i].id and sky[i].name == Stars.book().constellations[i].name and sky[i].stars.size() == 9, "the sky of the story: " + sky[i].id)
	var items: Dictionary = Files.json("story/items.json").items
	for id in items:                                               # everything the story hands out arrives in the bag, whatever it is, and goes again
		var r := hero("knight"); var had: int = r.count(id); ok(r.give(id) > 0 and (id == "grave_goods" or r.count(id) == had + 1), "give " + id); if id != "grave_goods": ok(r.take(id) and r.count(id) == had, "take " + id)
		if items[id].kind == "gear" and id != "grave_goods": r = hero("knight"); var was := JSON.stringify(r.kit()); var u: int = r.give(id); ok(r.wear(u) and JSON.stringify(r.kit()) != was and r.name_of(r.entry(u)) == items[id].name and r.worn_at(u) != "", "worn: " + id)
	for k in Foes.book().stuff: ok(T.MONSTERS.has(k) and Foes.book().stuff[k].all(func(x): return Craft.things().has(x[0])), "stuff of " + k)

func stars() -> void:
	var all := Stars.all(); ok(all.size() == 72 and Stars.book().constellations.size() == 8, "eight times nine")
	var code := ""; for d in ["game/heroes", "game", "rules"]: for f in DirAccess.get_files_at("res://" + d): if f.ends_with(".gd") and f != "items.gd": code += src(d + "/" + f)
	var pow := src("game/powers.gd"); var names := {}; var does := {}
	for c in Stars.book().constellations:
		var l := Stars.of(c.id); ok(c.id in Skills.IDS and l.size() == 9 and l.map(func(s): return int(s.order)) == range(1, 10), "nine in order: " + c.id); ok(l.filter(func(s): return s.needs.is_empty()).size() == 1, "one beginning: " + c.id)
		# light them all, the lowest skill first, and never be asked for more than the star itself says
		var r := hero("knight"); r.skills[c.id] = 5; r.stars = 99; var sk := 5; var left := l.map(func(s): return s.id)
		while sk <= Skills.MOST and left.size() > 0:
			r.skills[c.id] = sk; var go_ := true
			while go_: go_ = false; for id in left.duplicate(): if r.light(id): go_ = true; ok(r.lit[id] > 1 or sk == int(Stars.star(id).skill), "%s waits for more than its skill (%d)" % [id, sk]); if r.lit[id] >= int(Stars.star(id).ranks): left.erase(id)
			sk += 1
		ok(left.is_empty(), "out of reach: " + str(left)); ok(r.stars == 99 - l.reduce(func(a, s): return a + int(s.ranks), 0), "points spent " + c.id)
		for s in l: for n_ in s.needs: ok(Stars.star(n_).get("constellation", "") == c.id and n_ != s.id, "needs of " + s.id)
		for i in 9: for j in i: ok(Vector2(l[i].x, l[i].y).distance_to(Vector2(l[j].x, l[j].y)) > 0.18, "too close: %s %s" % [l[i].id, l[j].id])
		ok(l.any(func(s): return int(s.skill) == 30) and l.filter(func(s): return int(s.skill) <= 15).size() >= 4, "steps of " + c.id)
	for s in all:
		ok(words(s.words) <= 12 and s.name.length() <= 24, "words " + s.id); ok(not names.has(s.name), "name twice " + s.name); names[s.name] = true
		ok(s["does"].size() == int(s.ranks) and s.code != "" and s.state in ["there", "move", "small", "new", "rules"], "line of " + s.id)
		for d in s["does"]:
			var k := JSON.stringify(d); ok(not does.has(k), "%s does what %s does" % [s.id, does.get(k, "")]); does[k] = s.id
			for h in d.get("has", []): ok(Items.ALL.has(h) and (code.contains("has(\"%s\")" % h) or Items.ALL[h].has("add")), "%s: nobody asks for %s" % [s.id, h])
			for h in d.get("pow", []): ok(pow.contains("has(\"%s\")" % h), "%s: powers.gd does not know %s" % [s.id, h])
			for h in d.get("hook", []): ok(s.state == "rules" or code.contains("hook(\"%s\")" % h), "%s: nobody asks for the hook %s" % [s.id, h])
			ok(d.has("has") or d.has("pow") or d.has("hook"), "%s changes only a number" % s.id)
		# each does something in the hand it is meant for, and nothing while it sleeps
		var r := hero("knight"); var fam: String = {"blade": "sword", "shield": "sword", "bow": "bow", "fire": "wand", "frost": "orb", "light": "bell", "shadow": "knives", "craft": "sword"}[s.constellation]; r.sets[0].w = r.give("w:%s:-:0:0" % fam); r.touched("worn")
		var was := JSON.stringify(r.kit()); r.lit[s.id] = 1; r.touched("stars"); var is_ := JSON.stringify(r.kit()); ok(is_ != was, "no use: " + s.id)
		if s.get("sleeps", false): ok(r.rest_star(s.id) and JSON.stringify(r.kit()) == was and r.rest_star(s.id) and JSON.stringify(r.kit()) == is_, "sleeps: " + s.id)
		else: ok(not r.rest_star(s.id), "must not sleep: " + s.id)
	for sp in Arms.book().spells: ok(Arms.book().stances.values().any(func(x): return x.other == sp) or all.any(func(s): return sp in s.get("teaches", [])) , "nobody teaches " + sp)

func learn() -> void:
	var f := {"id": "yard/1/1", "kind": "hollow", "level": 1}; var all_ := func(r): return Skills.IDS.reduce(func(a, s): return a + r.use[s] + range(5, r.skills[s]).reduce(func(b, i): return b + Skills.need(i), 0.0), 0.0)
	var r := hero("knight"); var zero: float = all_.call(r); r.hit(f, 0.5); r.hit(f, 0.5); var once: float = all_.call(r) - zero; for i in 200: r.hit(f, 0.5)      # it is healed, or never dies
	ok(once > 1.0 and is_equal_approx(all_.call(r) - zero, once), "one foe teaches once (%.1f)" % once)
	r = hero("knight"); for i in 500: r.stopped(f)
	var a: float = all_.call(r) - zero; ok(a <= Skills.NEW * Skills.POOL.guard * Skills.WORTH.hollow + 0.01, "standing behind the shield (%.1f)" % a)
	r = hero("knight"); for i in 500: r.stopped({"id": "g", "kind": "grave", "level": 9}); r.hit({}, 1.0); r.hit({"id": "", "kind": "hollow"}, 1.0); r.killed({"id": "x", "kind": "hollow", "level": 1})
	ok(all_.call(r) == zero, "walls, urns, roots and what others killed teach nothing")
	r = hero("cleric"); zero = all_.call(r); for i in 100: r.healed(50.0)
	ok(all_.call(r) == zero, "healing what no foe did"); for i in 300: r.wounded(f, 20.0); r.healed(20.0)
	a = all_.call(r) - zero; ok(a > 0.5 and a <= Skills.NEW * Skills.POOL.wound * Skills.WORTH.hollow + 0.01, "one weak foe and a healer (%.1f)" % a)
	r = hero("ranger"); zero = all_.call(r); for i in 100: r.passed(f)
	a = all_.call(r) - zero; ok(a <= Skills.NEW * Skills.POOL.trick * Skills.WORTH.hollow + 0.01, "walking to and fro behind a sleeper (%.1f)" % a)
	r = hero("knight"); for i in 4000: r.hit({"id": "straw", "kind": "straw", "level": 1}, 0.1)
	ok(r.skills.blade <= 16 and r.level == 1, "the straw man (%d)" % r.skills.blade)
	r = hero("knight"); r.level = 9; for i in 300: var g := {"id": "again", "kind": "slime", "level": 1, "again": i}; r.hit(g, 1.0); r.killed(g)
	ok(r.skills.blade == 15, "the same weak one, three hundred times: blade %d" % r.skills.blade)
	r = hero("knight"); r.level = 5; var up: float = all_.call(r); r.killed(f); for i in 40: r.hit(f, 1.0); r.killed(f)      # one who gets up for ever, and nobody says so
	a = all_.call(r) - up; ok(a < Skills.NEW * Skills.WORTH.hollow * 1.6, "gets up for ever (%.1f)" % a); ok(r.loot(f).gold > 0 and r.loot(f).gold == 0, "one purse")
	r = hero("knight"); r.hit(f, 0.3); r.killed(f); a = r.use.blade; ok(a > 0.0 and not r.taught.has(f.id), "forgotten when dead")
	r = hero("knight"); r.hit(f, 0.1); r.killed(f); ok(r.level == 2 and r.stars == 1, "the first one at rest, the first star"); r.killed(f); ok(r.level == 2, "only once")
	r = hero("knight"); r.used("speech", 5.0); ok(r.use.craft > 0.0 and r.skill("speech") == r.skill("craft"), "speech is craft"); r.used("nonsense", 5.0); r.skill_add("shadow", 2); ok(r.skill("shadow") == 7, "skill_add")

# ------------------------------------------------------------------ an hour of the chapter
const WAYS := {                                                 # how one spends the blows: shares by skill; stops: how many of the pool of blows; unseen: how often the first blow; heals; passes; crafts
	"knight": {"cls": "knight", "by": {"blade": 0.92, "shield": 0.08}, "stops": 0.8, "unseen": 0.1, "heals": 0.0, "passes": 0.3, "craft": 0.6, "path": ["blade", "shield"]},
	"ranger": {"cls": "ranger", "by": {"bow": 1.0}, "stops": 0.0, "unseen": 0.5, "heals": 0.0, "passes": 0.8, "craft": 0.6, "path": ["bow", "shadow"]},
	"mage": {"cls": "mage", "by": {"fire": 0.65, "frost": 0.35}, "stops": 0.0, "unseen": 0.15, "heals": 0.0, "passes": 0.3, "craft": 0.8, "path": ["fire", "frost"]},
	"cleric": {"cls": "cleric", "by": {"light": 1.0}, "stops": 0.0, "unseen": 0.1, "heals": 0.8, "passes": 0.3, "craft": 1.0, "path": ["light", "craft"]},
	"everything": {"cls": "knight", "by": {"blade": 0.3, "bow": 0.25, "fire": 0.2, "light": 0.2, "shield": 0.05}, "stops": 0.3, "unseen": 0.2, "heals": 0.3, "passes": 0.5, "craft": 0.8, "path": ["blade", "bow", "fire"]},
	"sneak": {"cls": "ranger", "by": {"bow": 0.5, "blade": 0.5}, "stops": 0.0, "unseen": 0.8, "heals": 0.0, "passes": 1.0, "craft": 0.5, "path": ["shadow", "bow"]},
	"hasty": {"cls": "knight", "by": {"blade": 1.0}, "stops": 0.2, "unseen": 0.0, "heals": 0.0, "passes": 0.0, "craft": 0.0, "path": ["blade"], "skips": 0.35}}
func hour() -> void:
	for w in WAYS:
		var sum := {"level": 0.0, "first": 0.0, "gold": 0.0, "lit": 0.0}
		for sd in 5:
			var o := play_hour(w, 100 + sd); for k in sum: sum[k] += o[k] / 5.0
			ok(o.first > 0.0 and o.first <= (6.0 if w != "hasty" else 9.0), "%s: first star after %.1f min" % [w, o.first])
			if w == "hasty": ok(o.level >= 6 and o.level <= 9, "hasty: level %d" % o.level)
			else: ok(o.level >= 8 and o.level <= 10, "%s: level %d after an hour" % [w, o.level])
			if sd == 0 or args.has("all"): print("  %-10s level %d, first star %.1f min, stars %d, skills %s, gold %d (all in all %d), felled in %s blows-seconds, falls after %s hits" % [w, o.level, o.first, o.lit, o.skills, o.gold, o.earned, o.ttk, o.dies]); if args.has("talk"): for l in o.log: print("     ", l)
			if w in ["knight", "ranger", "mage", "cleric"]: ok(o.best >= 27, "%s: the own skill is only %d" % [w, o.best])
			if w in ["knight", "ranger", "mage", "cleric"]: ok(o.end, "%s: no last star of a constellation can be lit within the chapter" % w)
func play_hour(way: String, sd: int) -> Dictionary:
	var w: Dictionary = WAYS[way]; var r := hero(w.cls, sd); var g := RandomNumberGenerator.new(); g.seed = sd; var o := {"first": 0.0, "log": [], "earned": 0, "ttk": [], "dies": []}; var step := 0; var been := {}; var extra := 0
	for p in Foes.book().course:
		step += 1; var place: Dictionary = Foes.place(p.place); var l: int = place.level; var foes := []
		var here: Dictionary = Files.json("story/places.json").places[p.place]
		for q in here.packs: if q.id in p.packs: for k in q.who: for i in int(q.who[k]): foes.append([k, q.id, Foes.level(p.place, q.id)])
		if w.has("skips"): foes = foes.filter(func(x): return x[1] in ["king", "lunt"] or g.randf() > w.skips)
		var each: float = (p.to - p.from) / maxf(1.0, foes.size() + 1.0); var t: float = p.from
		if foes:
			var hp: float = Foes.life("hollow", l); var weapon: Dictionary = r.weapon(); var k: float = 46.0 * weapon.up / Gear.UP[0] * r.power(); o.ttk.append(snappedf(hp / k, 0.1)); o.dies.append(roundi(r.bars.most.life / (Foes.harm("hollow", "chop", l) * (1.0 - r.worn.values().reduce(func(a, u): return a + (Gear.piece(r.entry(u).id).hide if u else 0.0), 0.0)))))
		for i in foes.size():
			var f := {"id": "%s%d/%d" % [p.place, step, i], "kind": foes[i][0], "level": foes[i][2], "luck": place.luck}; t += each
			if g.randf() < w.passes * 0.35 and not foes[i][1] in ["lunt", "square", "king"]: have(r, r.passed(f, 1.5), o); continue      # let lie
			var first := true
			for s in w.by: r.hit(f, w.by[s], {"skill": s, "unseen": first and f.kind != "straw" and g.randf() < w.unseen}); first = false
			if f.kind != "straw":
				for j in 4: if g.randf() < w.stops: r.stopped(f, g.randf() < 0.35)
				var hurt: float = r.bars.most.life * minf(0.35, Skills.WORTH[f.kind] * 0.018); r.wounded(f, hurt); if g.randf() < w.heals: r.healed(hurt)
			r.killed(f); have(r, r.loot(f), o); grow(r, w, o, t)
		for c in ([] if p.place in been else here.get("chests", [])):
			for e in c.loot:
				if e.begins_with("gear:"): have(r, {"gold": 0, "things": [[Loot.gift(r, c.id, l, int(e.substr(5))), 1]]}, o)
				elif e.begins_with("give:"): r.give(e.substr(5).get_slice("*", 0), maxi(1, int(e.get_slice("*", 1)) if e.contains("*") else 1))
				elif e.begins_with("gold:"): have(r, {"gold": int(e.substr(5)), "things": []}, o)
				elif e == "star:+1": r.stars_add(1); extra = 1
			have(r, Loot.chest(r, c.id, l, place.luck), o)
		been[p.place] = 1
		for id in Foes.book().grows.get(p.place, []): r.give(id, 2)

		if g.randf() < w.craft:
			for i in int(p.get("brews", 0)): for id in ["still", "again", "knock", "green_flask", "red_flask", "blue_flask"]: if Craft.brew(r, id) == "": break
			for i in int(p.get("tempers", 0)): Craft.temper(r, r.held().u, false)
		if p.has("sells"):
			r.new_day(); for e in r.bag.duplicate(): if Gear.is_gear(e.id) and r.worn_at(e.u) == "": var was: int = r.gold; Trade.sell(r, "hesper", e.u); o.earned += r.gold - was
			for i in 2: for x in Trade.stock(r, "hesper", l): if x.id.begins_with("w:") and Items.WEAPONS[x.id.get_slice(":", 1)]["for"] == r.stance() and Gear.worth(x.id) > Gear.worth(r.held().id) and Trade.buy(r, "hesper", l, x.key) == "": r.wear(r.bag[-1].u, 0); break
		grow(r, w, o, p.to); o.log.append("%4.0f min %-7s level %d  %s  gold %d  %s" % [p.to, p.place, r.level, str(r.skills.values()), r.gold, Gear.name(r.held().id)])
	var size := JSON.stringify(r.save()).length(); ok(size < 24000, "a whole chapter in %d letters" % size); o.log.append("saved in %d letters" % size)
	o.level = r.level; o.gold = r.gold; o.lit = r.lit.values().reduce(func(a, b): return a + b, 0); o.skills = str(r.skills).replace("\"", ""); o.best = r.skills.values().max(); o.end = r.level - 1 >= way_to(w.path[0]) and r.skills[w.path[0]] >= 30
	return o
func way_to(c: String) -> int:                                   # the fewest points that lead to the last star of a constellation
	var far := {}; for i in 9: for s in Stars.of(c): if s.needs.is_empty() or s.needs.any(func(x): return far.has(x)): far[s.id] = mini(far.get(s.id, 99), 1 + (0 if s.needs.is_empty() else s.needs.map(func(x): return far.get(x, 99)).min()))
	return Stars.of(c).filter(func(s): return int(s.skill) == 30).map(func(s): return far[s.id]).min()
func have(r: RefCounted, x: Dictionary, o: Dictionary) -> void:
	if x.is_empty(): return
	r.gold += x.gold; o.earned += x.gold
	for t in x.things:
		var u: int = r.give(t[0], t[1]); if not Gear.is_gear(t[0]): continue
		if t[0].begins_with("a:"):
			if Gear.worth(t[0]) > Gear.worth(r.entry(r.worn[Gear.look(t[0]).slot]).id): r.wear(u)
		elif Items.WEAPONS[t[0].get_slice(":", 1)]["for"] == r.stance() and Gear.worth(t[0]) > Gear.worth(r.held().id): r.wear(u, 0)
func grow(r: RefCounted, w: Dictionary, o: Dictionary, t: float) -> void:
	while r.ups > 0: r.pick(["life", {"knight": "stamina", "ranger": "stamina"}.get(r.cls, "magic")][r.ups % 2])
	while r.stars > 0:
		var can := []; for c in w.path: for s in Stars.of(c): if r.why_not(s.id) == "": can.append(s)
		if can.is_empty(): for s in Stars.all(): if r.why_not(s.id) == "": can.append(s)
		if can.is_empty(): return
		can.sort_custom(func(a, b): return int(a.skill) > int(b.skill)); ok(r.light(can[0].id), "light " + can[0].id); if o.first == 0.0: o.first = t

# ------------------------------------------------------------------ gold out of nothing
func trade() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 3; var l := []
	for i in 400: l.append({"id": Loot.gear(g, 1 + i % 14, i % 5, "", ""), "n": 1, "t": i % 4})
	for id in Craft.things(): l.append({"id": id, "n": 1})
	var worst := 0.0
	for e in l:
		var top := 0; var low := 999999; for c in range(1, Skills.MOST + 1): top = maxi(top, Trade.offer(e, c)); low = mini(low, Trade.price(e, c))
		worst = maxf(worst, top / float(low)); if not ok(top < low, "%s sells for %d and costs %d" % [e.id, top, low]): break
	print("  the best that buying and selling again leaves of 100 gold: %d" % roundi(worst * 100.0))
	for id in Craft.flasks():                                      # buy what goes in, sell what comes out
		var inn := 0; for k in Craft.thing(id).make: inn += int(Craft.thing(id).make[k]) * ceili(Craft.thing(k).price * Trade.BUY_LEAST)
		ok(floori(Craft.thing(id).price * Trade.SELL_MOST) < inn, "brewing %s for money: %d out of %d" % [id, floori(Craft.thing(id).price * Trade.SELL_MOST), inn])
	var iron: int = ceili(Craft.thing("iron").price * Trade.BUY_LEAST); var iron_out: float = Craft.thing("iron").price * Trade.SELL_MOST
	for id in ["soup", "lamp_oil"]: ok(Craft.can_brew(hero("cleric"), id) != "", "not to be brewed: " + id)
	for i in 3: ok(Trade.TEMPERED * Craft.STEPS[i].iron * Trade.SELL_MOST < iron * Craft.STEPS[i].iron, "tempering for money")
	for lv in 4: for k in 5: var id := "w:sword:-:%d:%d" % [k, lv * 3000 + 1]; ok(Craft.IRON[k] * 2 * iron_out < Trade.worth({"id": id}) * Trade.BUY_LEAST, "breaking for money"); ok(k == 4 or Trade.worth({"id": id}) * Trade.SELL_MOST < Trade.worth({"id": "w:sword:-:%d:%d" % [k + 1, lv * 3000 + 1]}), "rarer is dearer")
	# a greedy one with everything he could know, a thousand deals: he never has more than he brought in
	var r := hero("cleric"); r.skills.craft = 50; for s in Stars.of("craft"): r.lit[s.id] = 1
	r.touched("stars"); r.gold = 1000; var start := 1000.0
	for i in 1000:
		var who: String = ["hesper", "josse"][i % 2]; if i % 40 == 0: r.new_day()
		var s := Trade.stock(r, who, 9); if s: Trade.buy(r, who, 9, s[g.randi() % s.size()].key)
		if g.randf() < 0.4: Craft.brew(r, Craft.flasks()[g.randi() % 6])
		if g.randf() < 0.3 and r.bag: Craft.break_(r, r.bag[g.randi() % r.bag.size()].u, false)
		if g.randf() < 0.3 and r.bag: Craft.temper(r, r.bag[g.randi() % r.bag.size()].u, false)
		if g.randf() < 0.7 and r.bag: Trade.sell(r, who, r.bag[g.randi() % r.bag.size()].u)
		if not ok(r.gold <= start, "gold out of nothing: %d after %d deals" % [r.gold, i]): break
	print("  1000 gold after 1000 greedy deals: %d" % r.gold)
	var use_: float = r.use.craft; var u: int = r.give("w:sword:-:1:5", 1, {"b": 1}); r.shop("hesper").purse = 500; ok(Trade.sell(r, "hesper", u) == "" and r.use.craft == use_, "sold what was bought: teaches nothing")
	r.shop("hesper").purse = 0; u = r.give("w:sword:-:1:5"); ok(Trade.sell(r, "hesper", u) == "He cannot pay for it today", "an empty purse")
	var a := JSON.stringify(Trade.stock(r, "hesper", 3)); ok(a == JSON.stringify(Trade.stock(r, "hesper", 3)), "the table stays as it is"); r.new_day(); ok(a != JSON.stringify(Trade.stock(r, "hesper", 3)), "a new day, a new table")
	var plain := hero("knight"); ok(not Trade.stock(plain, "hesper", 3).any(func(x): return x.has("under")) and Trade.stock(r, "hesper", 3).any(func(x): return x.has("under") and Gear.look(x.id).rare >= 3), "under the counter")

func craft() -> void:
	var r := hero("knight"); ok(Craft.brew(r, "green_flask") == "Needs Grave Moss", "says what is missing"); r.give("moss", 9); r.give("feather", 9); ok(Craft.brew(r, "green_flask") == "" and r.count("green_flask") == 1 and r.count("moss") == 8, "brewed")
	for i in 9: Craft.brew(r, "green_flask")
	ok(r.count("green_flask") == 6 and Craft.brew(r, "green_flask") == "You cannot carry more of it", "no more than six"); ok(Craft.brew(r, "again") == "Needs Craft 14", "needs skill")
	var c: int = r.skills.craft; var uses := []; for i in 30: r.take("green_flask", 1); r.give("moss"); r.give("feather"); var was: float = r.use.craft + c * 1000; Craft.brew(r, "green_flask"); uses.append(r.use.craft)
	ok(r.skills.craft <= c + 1, "thirty teas make no master (%d)" % r.skills.craft)
	ok(Craft.drink(r, "green_flask").size() == 1 and Craft.drink(r, "knock") == [] and Craft.throw(r, "green_flask") == {}, "drinking"); r.lit = {"craft_brew": 1, "craft_arm": 1, "craft_dip": 1}; r.touched("stars"); ok(Craft.drink(r, "green_flask").size() == 2 and Craft.throw(r, "green_flask").has("bits") and Craft.dip(r, "green_flask").n == 12, "Strong Brew, Good Arm, Dip It")
	r = hero("knight"); r.give("iron", 40); r.gold = 500; var u: int = r.held().u; var up: float = r.weapon().up; ok(Craft.temper(r, u, true) == "" and r.weapon().up > up * 1.07 and r.gold == 482, "the smith"); ok(Craft.temper(r, u, false) == "Needs Craft 15", "own hands"); r.skills.craft = 50; r.lit = {"craft_secret": 1, "craft_waste": 1, "craft_master": 1}; r.touched("stars")
	var traits_: int = r.weapon().traits.size(); ok(Craft.temper(r, u, false) == "" and r.weapon().traits.size() == traits_ + 1, "Smith's Secret"); ok(Craft.temper(r, u, false) == "" and Craft.temper(r, u, false) == "It cannot get any better", "three times")
	ok(Craft.masterpiece(r, u) == "" and r.weapon().legend == "promise" and r.weapon().rare == 4 and r.weapon().t == 3, "Masterpiece"); ok(Craft.masterpiece(r, r.give("w:axe:-:0:3")) == "One in a life", "only one")
	var x: int = r.give("a:helm:rag:2:7"); r.unwear("helm"); r.worn.helm = 0; var i0: int = r.count("iron"); ok(Craft.break_(r, x, false) == "" and r.count("iron") == i0 + 4, "Waste Nothing"); ok(Craft.break_(r, u, true) == "You are wearing it", "not from the body")
	ok(r.skill_said("blade") == 15, "plain talk"); r.lit.craft_word = 1; r.touched("stars"); ok(r.skill_said("blade") == 23 and r.skill("blade") == 15, "A Good Word")
	r = hero("ranger"); r.lit = {"shadow_fingers": 1}; r.touched("stars"); var f := {"id": "z", "kind": "hollow", "level": 2}; var got: Dictionary = r.passed(f, 1.2); ok(got.gold > 0 and r.passed(f, 1.2).is_empty() and r.loot(f).gold == 0, "robbed once, and then his purse is empty")

func bars() -> void:
	var r := hero("mage"); var b: RefCounted = r.bars; ok(b.now.magic == 120.0, "full"); var k := 0; while r.ready("fireball") and k < 20: r.cast("fireball"); b.wait.clear(); k += 1
	ok(k == 4, "fireballs out of a full bar: %d" % k); b.gauge = 1.0; ok(r.price("fireball") == 0.0 and r.ready("fireball") and r.cast("fireball").harder == 0.5 and b.gauge == 0.0, "heat pays"); b.wait.clear(); ok(not r.ready("fireball"), "and only once")
	b.gauge = 1.0; r.known.append("light"); ok(r.price("light") == 38.0, "heat does not pay for prayers")
	for fam in ["wand", "staff", "tome", "lantern", "orb", "censer", "bell", "mace2", "icon", "beads"]: b.gauge = 0.0; var s := 0.0; while b.gauge < 1.0 and s < 60.0: b.warm(fam, Items.WEAPONS[fam].every); s += Items.WEAPONS[fam].every
	ok(b.gauge == 1.0, "gauges fill")
	b.gauge = 0.0; b.warm("sword", 0.5); ok(b.gauge == 0.0, "a sword has no heat")
	var kn := hero("knight"); b = kn.bars; var n_ := 0; while b.can("dodge") and n_ < 50: b.pay("dodge"); n_ += 1
	ok(n_ == 7 and b.now.stamina <= 0.0, "dodges in one breath: %d" % n_); ok(not kn.strong() and not b.stopped(12.0, 12), "out of breath: a plain blow, a broken guard"); for i in 60: kn.tick(0.05, {"fight": true}); 
	ok(b.now.stamina > 50.0, "three seconds later (%d)" % b.now.stamina); b.tireless = 5.0; b.now.stamina = 1.0; ok(b.pay("dodge") and b.now.stamina == 1.0, "Black Tea")
	b.now.life = 1.0; b.hurt(); for i in 2000: kn.tick(0.1)
	ok(is_equal_approx(b.now.life, b.most.life * 0.33), "life comes back to a third"); ok(b.shout() and not b.shout() and b.left("word") == 1.0, "the word waits")
	var m: float = b.most.stamina; kn.ups = 1; ok(kn.pick("stamina") and b.most.stamina == m + 12.0 and not kn.pick("life"), "the choice of a level"); ok(not kn.pick("nonsense"), "nonsense")
	# the four gifts
	var h := hero("ranger"); ok(h.unnoticed(), "still"); h.moved(); ok(h.unnoticed(), "once"); h.moved(); ok(not h.unnoticed(), "twice"); h.arrive(); ok(h.unnoticed() and not hero("mage").unnoticed(), "Early Riser")
	h = hero("mage"); var fo := {"id": "b", "kind": "slime", "level": 1}; h.hit(fo, 0.2); h.bars.now.magic = 10.0; ok(h.put_out(fo) == 16.0 and h.put_out(fo) == 0.0, "Fire Safety, once"); ok(hero("cleric").longer(10.0) == 3.0 and hero("knight").longer(10.0) == 0.0, "Half a Loaf"); ok(hero("knight").kit().has.has("opinion"), "Turned Edge")
	ok(not hero("knight").unlock("x", 12) and hero("cleric").unlock("x", 12), "a lock")
	# two sets, any weapon for anybody
	var u: int = kn.give("w:wand:frost:1:44"); ok(kn.sets[1].w == u and kn.swap() and kn.stance() == "mage" and kn.other() == "ring" and kn.spell() == "leap" and Arms.gauge("wand") == "heat", "a knight with a wand"); ok(Arms.skill_of(kn.held().id) == "frost", "and it teaches frost")
	kn.learn("fireball"); ok(kn.choose("fireball") and kn.swap() and kn.spell() == "leap" and kn.swap() and kn.spell() == "fireball", "each hand remembers its spell"); ok(not kn.choose("volley"), "not what he does not know"); kn.drop(u); ok(kn.hand == 0 and kn.held().id == "w:sword:-:0:0", "it is gone, the other hand is back")

func loot() -> void:
	var r := hero("knight"); var f := {"id": "a", "kind": "it", "level": 8, "elite": false, "luck": 2.0}; r.dry = 0; var a := JSON.stringify(Loot.drop(r, f)); r.dry = 0; ok(a == JSON.stringify(Loot.drop(r, f)), "the same dead, the same purse")
	ok(Loot.drop(r, {"id": "a", "kind": "it", "level": 8, "again": 1}).things.is_empty(), "nobody pays twice"); var g := RandomNumberGenerator.new(); g.seed = 1; var by := {}
	for lv in [1, 2, 4, 6, 8, 10]:
		by[lv] = [0, 0, 0, 0, 0]; for i in 600: var id := Loot.gear(g, lv, 0.3 + lv * 0.25, "knight", "knight"); var look := Gear.look(id); by[lv][look.rare] += 1; ok(look.rare <= Loot.cap(lv) and Gear.level(id) == Loot.depth(lv) and (look.fam != "" or look.set != ""), "level %d gives %s" % [lv, id])
	print("  rarities in 600 by level ", by); var fams := {}; for i in 1500: fams[Loot.gear(g, 5, 1.0, "mage", "mage", "weapon").get_slice(":", 1)] = 1
	ok(fams.size() == 24, "everybody may find every kind of weapon"); for lv in [2, 6]: var better := 0; r = hero("mage"); r.level = lv; for i in 40: if Loot.better(r, Loot.find(r, Loot.dice(r, str(lv, i)), lv, 0.5)): better += 1
	r = hero("mage"); var gap := 0; for i in 60: var id := Loot.find(r, Loot.dice(r, "g%d" % i), 5, 0.8); gap = maxi(gap, r.dry); if Loot.better(r, id) and id.begins_with("a:"): r.wear(r.give(id))
	ok(gap <= 14, "a long dry time: %d" % gap)

func save() -> void:
	for cls in ["knight", "ranger", "mage", "cleric"]:
		var r := hero(cls, 991234); r.made.face = {"nose": 0.35, "skin": 3, "scars": ["left"]}; r.hit({"id": "p/1", "kind": "hound", "level": 3}, 0.4); r.used("blade", 300.0); r.stars_add(5); r.light("%s_%s" % [{"knight": "blade", "ranger": "bow", "mage": "fire", "cleric": "light"}[cls], {"knight": "on", "ranger": "wood", "mage": "carpet", "cleric": "amen"}[cls]])
		r.pick("life"); r.gold = 77; r.give("moss", 3, {"b": 1}); r.give("a:hands:bone:3:4711"); r.give("w:bell:rot:2:99"); r.give("letter", 1); r.bag[0].t = 2; r.word("hael")
		Trade.stock(r, "hesper", 2); r.done["flask:tea"] = 2; r.bars.now.life = 33.25; r.tick(1.5)
		var text := JSON.stringify(r.save()); var size := text.length(); ok(size < 8000, "small: %d" % size); if cls == "knight": print("  a hero of %d letters" % size)
		var q := Rules.new(); q.load_(JSON.parse_string(text)); ok(same(q.save(), r.save()), "%s: not what was saved" % cls); ok(q.level is int and q.gold is int and q.skills.blade is int and q.entry(q.held().u).t is int, "whole numbers"); ok(JSON.stringify(q.kit()) == JSON.stringify(r.kit()) and q.count("letter") == 1 and q.weapon().up == r.weapon().up, "%s: he can do the same" % cls)
		q.hit({"id": "p/1", "kind": "hound", "level": 3}, 1.0); r.hit({"id": "p/1", "kind": "hound", "level": 3}, 1.0); ok(same(q.save(), r.save()), "and goes on the same")
		ok(JSON.stringify(Loot.drop(q, {"id": "n", "kind": "it", "level": 8})) == JSON.stringify(Loot.drop(r, {"id": "n", "kind": "it", "level": 8})), "and finds the same")
	# nonsense in it
	var r := Rules.new(); r.load_({"level": -4, "gold": -9, "skills": {"blade": 900, "cheese": 3}, "lit": {"blade_on": 7, "gone_star": 2}, "bag": [3, {"u": 1}, {"u": 9, "id": "w:sword:-:1:3", "n": 1}], "sets": [1], "worn": {"helm": 9}, "bars": 4, "known": ["x"], "cls": "duck"})
	ok(r.level == 1 and r.gold == 0 and r.skills.blade == 50 and not r.skills.has("cheese") and r.lit.blade_on == 1 and not r.lit.has("gone_star") and r.stars == 8 and r.bag.size() == 1 and r.worn.helm == 0 and r.spell() == "leap" and r.cls == "knight", "nonsense is mended, stars are paid back (%d)" % r.stars)
	r.load_({}); ok(r.level == 1 and r.held().id == "w:sword:-:0:0", "nothing at all is a new hero")
	r = hero("knight"); r.gold = 90; r.bars.now.life = 0.0; ok(r.fell() == 9 and r.gold == 81 and r.bars.now.life == r.bars.most.life, "the undertaker's fee"); r.gold = 9000; ok(r.fell() == 40, "never more than forty")
func same(a: Variant, b: Variant) -> bool:                      # whatever became of whole and broken numbers on the way
	if a is Dictionary and b is Dictionary:
		if a.size() != b.size(): print("   sizes ", a.keys(), b.keys()); return false
		for k in a: if not b.has(k) or not same(a[k], b[k]): print("   ", k, ": ", a[k], " / ", b.get(k)); return false
		return true
	if a is Array and b is Array: return a.size() == b.size() and range(a.size()).all(func(i): return same(a[i], b[i]))
	if (a is int or a is float) and (b is int or b is float): return absf(a - b) < 0.0001
	return a == b
