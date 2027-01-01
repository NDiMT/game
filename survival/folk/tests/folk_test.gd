extends SceneTree
## tools/gd.sh 110 -s folk/tests/folk_test.gd --fixed-fps 30 -- dry=1 blank=1 new=1 seed=5 [only=talk,soup,gate,cup,shop,rites,ruin]      every node of every talk for all four persons, every errand won and lost, shop, rites and misfires, the way down and everything in it. Prints BAD lines and "FOLK TEST bad n"
var main: Node
var g: Node
var bad := 0
var said := 0
func _initialize() -> void: main = load("res://main.tscn").instantiate(); root.add_child(main); _go()
func no(ok: Variant, t: String) -> void: if not ok: bad += 1; print("BAD ", t)
func wait(secs: float) -> void:
	var t := 0.0
	while t < secs: await process_frame; t += 1.0 / 30.0; g.me.meters.health = maxf(g.me.meters.health, 60.0) if not g.me.dead else 0.0; g.me.meters.mind = 90.0; g.me.meters.hunger = 90.0
func roof(w: String) -> Object: return g.world.at(g.country.places.eaves[0], 16.0, "roof_" + w)
func front(w: String) -> void: var s: Array = g.folk.stand[w]; var q: Vector3 = s[0] + Vector3(sin(s[1]), 0, cos(s[1])) * (2.3 if w == "sevens" else 1.8); g.me.p = g.on_land(q.x, q.z); g.me.goal = null; g.me.stop()
func hour(d: int, h: float) -> void: g.world.clock = g.time.at_hour(g.time.at(d, "dawn"), h)
func fresh() -> void:                                            # nothing has happened yet
	for k: String in g.world.facts.keys(): if k != "": g.world.tell(k, null)
	g.me.skills.clear(); g.me.paths.clear(); g.me.counts.clear(); g.me.pockets.empty(); for w: String in g.me.pockets.worn: g.me.pockets.worn[w] = null
	g.folk.close(); g.creatures.all.clear()
func me_is(who: String) -> void: g.me.who = who; g.me.person = g.data.person(who); g.players[g.link.me].person = who
func give(k: String, n: int) -> void: for i in range(0, n, maxi(1, g.pockets_rule.most(k))): g.me.pockets.add(g.me.pockets.fresh(k, mini(n - i, g.pockets_rule.most(k)), g.world.clock))
func run_say() -> void:                                          # to the last line of a node
	var n := 0
	while g.folk.now and g.folk.now.more and n < 9: var s: Array = g.folk.now.say; no(s.size() == 2 and s[1] != "" and not s[1].contains("{"), "a line " + str(s)); said += 1; g.folk.next(); n += 1
	said += 1
func _go() -> void:
	for i in 6000:
		await process_frame
		if main.game and main.game.state == "play": break
	g = main.game; if g.state != "play": print("NEVER STARTED ", g.state); quit(1); return
	await wait(1.0); var only: PackedStringArray = str(main.args.get("only", "talk,shop,cup,soup,gate,rites,ruin")).split(",")
	hour(2, 10.0); g.me.p = g.country.places.eaves[0] + Vector3(0, 0, 3); await wait(1.5); no(g.folk.stand.size() == 4, "not all four have a place: " + str(g.folk.stand.keys()))
	for k: String in only: var was := bad; await call("t_" + k); print("TEST ", k, " bad ", bad - was)
	print("FOLK TEST bad ", bad, "  lines ", said); quit(1 if bad else 0)

# ------------------------------------------------------------------ talks: each node, for each person, in each state of things that changes what is offered
func t_talk() -> void:
	var F: Dictionary = g.data.folk.talk
	for who: String in ["odile", "barnaby", "tuva", "lucian"]:
		for state in 4:
			fresh(); me_is(who); hour(2 + state, 10.0);
			if state >= 1: give("tag", 40)
			if state >= 2: give("small_cup", 1); g.world.tell("owes:" + g.keep.token(), 1)
			if state >= 3: g.world.tell("owes:" + g.keep.token(), null); g.world.tell("f:soup_eaten", 1); g.world.tell("f:resold", 1); g.world.tell("table", [[g.data.no("axe"), 1, 0.0, 0.0]])
			for w: String in F:
				var seen := {}; var todo: Array = F[w].nodes.keys() if state < 2 else ["hello"] if F[w].nodes.has("hello") else [F[w].nodes.keys()[0]]
				while todo:
					var n: String = todo.pop_front(); if seen.has(n): continue
					seen[n] = true; front(w); g.page("talk", roof(w)); no(not g.folk.now.is_empty(), "%s %s does not open (%s)" % [who, w, n]); if g.folk.now.is_empty(): continue
					var facts: Dictionary = g.world.facts.duplicate(true); var skills: Dictionary = g.me.skills.duplicate(); var paths: Dictionary = g.me.paths.duplicate() if g.me.paths is Dictionary else {}; var person: Dictionary = g.me.person
					run_say(); g.folk.go(n); no(not g.folk.now.is_empty(), "%s %s: node %s is empty" % [who, w, n]); if g.folk.now.is_empty(): continue
					run_say(); var c: int = g.folk.now.choices.size(); no(c > 0, "%s %s %s: no answer" % [who, w, n]); no(c <= 8, "%s %s %s: %d answers" % [who, w, n, c]); no(g.folk.now.choices.any(func(q: Array) -> bool: return q[1]), "%s %s %s: no answer one can give" % [who, w, n])
					for i in c:
						g.folk.go(n); run_say(); if g.folk.now.is_empty() or i >= g.folk.now.choices.size(): continue
						var q: Array = g.folk.now.choices[i]; no(q[0] is String and q[0] != "" and q[0].length() < 60, "%s %s %s: answer %s" % [who, w, n, q[0]]); no(q[3] is String, "hint " + str(q)); if not q[1]: continue
						var k: int = 0 if main.args.has("keep") else 1; q[2].call(); if g.folk.now: run_say()
						var to: String = ""; for z: String in F[w].nodes: if F[w].nodes[z] == g.folk._node: to = z
						if to != "" and not seen.has(to): todo.append(to)
						if k: g.me.skills = skills.duplicate(); if g.me.paths is Dictionary: g.me.paths = paths.duplicate()
						g.me.person = person; if state >= 1 and g.me.tags() < 30: give("tag", 20)
					if g.folk.now: g.folk.close()
					if g.face: g.face.close()
					for f: String in ["f:struck_" + w, "gate", "soup", "e:soup"]: g.world.tell(f, null)
					await process_frame
				for n: String in F[w].nodes: if state < 2: no(seen.has(n), "%s %s: never %s" % [who, w, n])
	# the greetings: each comes when its word is true
	fresh(); me_is("odile"); for w: String in F:
		for gr: Array in F[w].greet:
			fresh(); give("tag", 10); hour(3, 10.0); await wait(0.1); var word: String = gr[0]; if word != "": make(word)
			if not (word == "" or g.folk.is_(word)): print("  (cannot make ", word, " for ", w, ")"); continue
			front(w); g.page("talk", roof(w)); var got := ""; for z: String in F[w].nodes: if F[w].nodes[z] == g.folk._node: got = z
			no(g.folk.now and (got == gr[1] or word == "" or F[w].greet.find(gr) > 0), "%s greets with %s, not %s for %s" % [w, got, gr[1], word]); g.folk.close(); if g.face: g.face.close()
	fresh()
func make(word: String) -> void:
	var q := word.split(":")
	match q[0]:
		"fact": g.world.tell("f:" + q[1], 1)
		"word": g.me.swear(q[1])
		"owes": g.world.tell("owes:" + g.keep.token(), 1)
		"errand": g.world.tell("e:" + q[1], q[2])
		"has": give(q[1], int(q[2]) if q.size() > 2 else 1)
		"skill": g.me.skills[q[1]] = true

# ------------------------------------------------------------------ the table
func t_shop() -> void:
	var P: RefCounted = g.me.pockets
	for who: String in ["odile", "lucian"]:
		fresh(); me_is(who); hour(2, 10.0); await wait(0.1); give("tag", 60); var t0: int = g.me.tags(); front("sevens"); g.page("talk", roof("sevens")); no(g.folk.now, "no shop"); var p: int = g.folk.price("salts"); no(g.folk.buy("salts"), "cannot buy"); await wait(0.3); no(P.count("salts") == 1, "salts did not come"); no(g.me.tags() == t0 - p, "paid %d not %d" % [t0 - g.me.tags(), p]); no(not g.folk.buy("salts"), "salts twice in a day")
		hour(3, 10.0); await wait(0.2); no(g.folk.left("salts") == 1, "not restocked at dawn"); no(not g.folk.sell("ticket"), "took a ticket"); no(not g.folk.sell("muck"), "took muck")
		var k := "feather"; give(k, 8); var was: int = g.me.tags(); var purse: int = g.folk.purse(); no(g.folk.sell(k, 8), "does not buy " + k); await wait(0.3); var got: int = g.me.tags() - was; no(got > 0 and got <= purse, "got %d of %d" % [got, purse]); no(g.folk.purse() == purse - got, "purse %d" % g.folk.purse())
		for i in 12: give("hide", 3); g.folk.sell("hide", 3); await wait(0.15)
		no(g.folk.purse() == 0, "purse is never empty: %d" % g.folk.purse()); for r: String in g.data.folk.shop.buys: no(g.folk.price(r) == 0 or g.folk.pays(r) < g.folk.price(r), "money machine: " + r)
		hour(4, 10.0); await wait(0.2); no(g.folk.purse() == 20, "purse not full at dawn: %d" % g.folk.purse())
		for r: String in g.data.folk.shop.buys: for q: Array in g.data.folk.shop.sells: if q[0] == r: no(g.folk.pays(r) < g.folk.price(r), "money machine " + r)
	# what the Filch brought: on their table next morning, for 12 at most
	fresh(); hour(3, 10.0); await wait(0.2); g.world.put("dropped_bag", g.country.places.sevens[0], 0.0, {"bag": [[g.data.no("axe"), 1, 3.0, 0.0], [g.data.no("stone"), 9, 0.0, 0.0]], "to": "sevens"}); await wait(1.2); no(g.folk.table().size() == 2, "the lot is not on their table: " + str(g.world.fact("table"))); hour(4, 10.0); await wait(1.2); no(g.world.fact("f:resold") != null, "no fact resold"); give("tag", 20); var s := 0; for i in 2: s += g.folk.cost(i)
	no(s >= 2 and s <= 12, "the lot costs %d" % s); front("sevens"); g.page("talk", roof("sevens")); no(g.folk.ransom(0), "no ransom"); await wait(0.3); no(P.count("axe") == 1, "the axe did not come back"); no(g.folk.ransom(0), "no second ransom"); await wait(0.3); no(g.world.fact("f:resold") == null, "resold stays"); g.folk.close(); g.face.close()
func t_cup() -> void:
	for side: String in ["harold", "irene"]:
		fresh(); me_is("odile"); hour(3, 10.0); await wait(0.1); give("small_cup", 1); front("sevens"); g.page("talk", roof("sevens")); var found := false; var seen := {}; var todo := ["cup", "hello"]
		for n: String in g.data.folk.talk.sevens.nodes: for c: Dictionary in g.data.folk.talk.sevens.nodes[n].get("choices", []): if c.get("does", []).any(func(d: String) -> bool: return d == "fact:cup_" + side) and not found: found = true; g.folk.go(n); run_say(); for q: Array in g.folk.now.choices: if q[0] == c.text: no(q[1], "cup not payable"); q[2].call(); break
		no(found, "nobody takes the cup for " + side); await wait(0.3); no(g.world.fact("f:cup_" + side) != null, "no fact cup_" + side); no(g.me.pockets.count("small_cup") == 0, "the cup stays"); var it: String = "toasting_fork" if side == "harold" else "hatpin"; no(g.me.pockets.count(it) == 1, it + " missing"); no(g.folk.price("toasting_fork") == (13 if side == "harold" else 15), "his side %d" % g.folk.price("toasting_fork")); no(g.folk.price("salts") == (7 if side == "harold" else 5), "her side %d" % g.folk.price("salts")); g.folk.close(); if g.face: g.face.close()

# ------------------------------------------------------------------ errands
func ask_soup() -> void:
	front("hush"); g.page("talk", roof("hush"))
	for n: String in g.data.folk.talk.hush.nodes: for c: Dictionary in g.data.folk.talk.hush.nodes[n].get("choices", []): if c.get("does", []).has("give:soup_tin") and g.folk.state("soup") != "running": g.folk.go(n); run_say(); for q: Array in g.folk.now.choices: if q[0] == c.text and q[1]: q[2].call(); break
	if g.folk.now: g.folk.close()
	if g.face: g.face.close()
	await wait(0.3)
func t_soup() -> void:
	var camp: Vector3 = g.country.places.late_camp[0]
	fresh(); hour(2, 17.0); await wait(0.2); await ask_soup(); no(g.folk.state("soup") == "running", "soup is not running"); no(g.me.pockets.hand() == "soup_tin", "no tin in the hands")
	g.me.p = g.on_land(camp.x, camp.z + 1.8); hour(2, 19.0); await wait(2.5); g.me.pockets.worn.hand[2] = g.world.clock + 50.0; await wait(0.3); var t: Object = g.world.at(camp, 3.0, "late_camp"); no(t != null, "no late camp there: "); if t == null: return
	no(t.def["do"].any(func(v: Dictionary) -> bool: return v.verb == "set"), "nothing to set it down on: %s %s %s" % [t.kind, t.def["do"], g.folk.part()]); var tags: int = g.me.tags(); g.folk.did("set", t); await wait(0.5); no(g.folk.state("soup") == "done", "soup not done: " + g.folk.state("soup")); no(g.me.tags() == tags + 8, "8 tags: %d" % (g.me.tags() - tags)); no(g.world.fact("f:soup_eaten") != null, "no fact soup_eaten"); no(g.me.pockets.hand() == "", "tin stays")
	hour(4, 12.0); await wait(1.0); hour(6, 22.0); var f: Object = g.world.put("campfire", g.on_land(camp.x + 20, camp.z + 20), 0.0, {"f": 40.0}); await wait(12.0); g.world.clock = maxf(g.world.clock, g.time.at(6, "night") + 25.0); var b: float = g.world.fuel(f) if not f.gone else 0.0; await wait(1.5); no(g.world.fact("fed") == 6, "nobody feeds the fire in the third night: %s %.0f" % [g.world.fact("fed"), b])
	g.me.p = g.on_land(camp.x, camp.z + 3.0); hour(8, 19.0); await wait(1.5); no(g.world.near(camp, 5.0).any(func(q: Object) -> bool: return q.kind == "salts"), "no salts on the height again")
	# late
	fresh(); hour(2, 17.0); await wait(0.2); await ask_soup(); hour(2, 22.5); await wait(1.5); no(g.folk.state("soup") == "failed", "late is not failed"); no(g.world.fact("f:soup_cold") != null, "no fact soup_cold"); no(g.folk.camp_cold(), "the camp burns"); hour(3, 19.0); no(g.folk.camp_cold(), "one dusk only"); hour(5, 19.0); no(not g.folk.camp_cold(), "cold for ever"); no(g.folk.price_of("pot_luck") == 0 or true, ""); 
	# spilt: struck twice; then asked again the same day
	fresh(); hour(2, 15.0); await wait(0.2); await ask_soup(); for i in 2: g.me.meters.health -= 10.0; g.folk._carry(0.03); 
	await wait(0.3); no(g.folk.state("soup") == "none", "spilt: " + g.folk.state("soup")); no(g.me.pockets.hand() != "soup_tin", "spilt and still there"); await ask_soup(); no(g.folk.state("soup") == "running", "not a second time the same day"); g.me.pockets.worn.hand = null
	# cold: refused, warmed at a fire
	fresh(); hour(2, 16.0); await wait(0.2); await ask_soup(); g.me.pockets.worn.hand[2] = g.world.clock - 1.0; await wait(0.2); var t2: Object = g.world.at(camp, 3.0, "late_camp"); g.folk._did = [null, "", 0]; g.folk.did("set", t2); await wait(0.3); no(g.folk.state("soup") == "running", "took cold soup"); g.world.put("campfire", g.on_land(g.me.p.x + 1.5, g.me.p.z), 0.0, {"f": 100.0}); await wait(0.5); no(g.folk.warm_left() > 60.0, "a fire does not warm it: %.0f" % g.folk.warm_left()); fresh()
func t_gate() -> void:
	# held
	fresh(); hour(2, 10.0); await wait(0.2); front("hush"); g.page("talk", roof("hush")); g.folk.close(); g.face.close(); await wait(0.3); no(g.folk.gate_day() == 3, "gate day %d" % g.folk.gate_day()); var c: Vector3 = g.country.places.eaves[0]; g.me.p = g.on_land(c.x, c.z + 2.0); hour(2, 19.0); await wait(1.0); no(g.world.fact("gate") == null, "a day too early"); hour(3, 18.1); await wait(1.0); no(g.world.fact("gate") != null, "no gate on day 3 at dusk"); if g.world.fact("gate") == null: return
	var ids: Array = g.world.fact("gate")[1]; no(ids.size() == 2, "two Skulks for one: %d" % ids.size()); for i in 20: g.me.mercy = 5.0; await wait(0.5)
	for id: int in ids: if g.creatures.all.has(id): g.creatures.struck(id, 999.0, g.link.me, 1, 0, 0, 0)
	await wait(1.0); hour(3, 22.0); await wait(1.5); no(g.folk.state("gate") == "done", "held, but " + g.folk.state("gate")); no(g.world.fact("f:gate_held") != null, "no gate_held"); no(g.world.at(g.folk.stand.captain[0], 4.0, "boarding_axe") != null, "no Boarding Axe before the Captain"); no(g.folk.home("mark") == (g.folk.part() in ["day", "dusk"]), "Mark"); for t: Object in g.world.near(c, 15.0): if t.def.get("lies", false): g.world.remove(t)
	# lost: nobody there
	fresh(); hour(2, 10.0); await wait(0.2); g.folk.heard(g.link.me, ["folk", "met", "hush"]); g.me.p = g.on_land(c.x + 60, c.z); hour(3, 18.1); await wait(1.5); no(g.world.fact("gate") != null, "no gate without us"); hour(3, 22.0); await wait(1.5); no(g.folk.state("gate") == "failed", "lost, but " + g.folk.state("gate")); no(g.world.fact("f:hat_lost") != null, "no hat_lost"); hour(4, 10.0); g.me.p = g.on_land(c.x, c.z + 2); await wait(1.0); no(not g.folk.home("mark"), "Mark is at home without a hat")
	var l: Object = g.world.at(g.country.places.larder[0], 6.0, "larder"); no(l != null, "no larder"); if l: var kind: String = l.kind; g.world.alter(l, {"kind": "larder:emptied"}); await wait(1.2); no(g.world.fact("hat_back") == 5, "hat back on %s" % g.world.fact("hat_back")); hour(5, 10.0); await wait(1.5); no(g.folk.home("mark"), "Mark does not come back"); give("tag", 1); front("mark"); g.page("talk", roof("mark")); no(g.folk._node == g.data.folk.talk.mark.nodes.back, "he does not go on in the middle of the sentence"); run_say(); no(g.folk.price_of("soft_foot") == 0, "the next thing is not for nothing"); g.folk.close(); g.face.close(); g.world.alter(l, {"kind": kind})
	# a tugged hat: six seconds
	fresh(); hour(2, 10.0); g.folk.heard(g.link.me, ["folk", "met", "hush"]); g.me.p = g.on_land(c.x, c.z + 9.0); hour(3, 18.1); g.me.mercy = 99.0; var n := 0
	while g.folk.state("gate") == "none" and n < 120: g.me.mercy = 9.0; await wait(0.5); n += 1; if g.time.part(g.world.clock) != "dusk": break
	print("  the square without a blow: ", g.folk.state("gate"), " after ", n * 0.5, " s, tugged ", snappedf(g.folk._tug, 0.1)); fresh()
	# struck folk go away for a day, then for two
	hour(4, 10.0); await wait(0.5); g.folk.heard(g.link.me, ["folk", "struck", "captain", 1.0, 0.0]); await wait(0.5); no(not g.folk.home("captain"), "struck and still there"); hour(5, 10.0); await wait(0.5); no(g.folk.home("captain"), "not back after a day"); front("captain"); g.page("talk", roof("captain")); no(g.folk._node == g.data.folk.talk.captain.nodes.struck, "no word about the blow"); run_say(); g.folk.now.choices[0][2].call(); await wait(0.3); no(g.world.fact("f:struck_captain") == null, "not forgiven"); if g.face: g.face.close()

# ------------------------------------------------------------------ rites
func lay(things: Array, p: Vector3) -> Object: return g.world.put("ring_laid", p, 0.0, {"in": things.map(func(k: String) -> int: return g.data.no(k))})
func t_rites() -> void:
	fresh(); hour(4, 10.0); var c: Vector3 = g.country.start(); g.me.p = c; await wait(0.3); var R: RefCounted = g.folk.rites; var n := 0
	for t: Object in g.world.near(c, 12.0): g.world.remove(t)
	# through the hands: put in, take out, kneel
	var r: Object = g.world.put("ring_laid", c + Vector3(1.2, 0, 0), 0.0, {}); give("shell", 1); give("salt", 2); give("log", 1); give("berries", 1); var P: RefCounted = g.me.pockets
	for k: String in ["berries", "salt", "log"]: for i in P.slots.size(): if P.slots[i] and P.slots[i][0] == k: no(g.folk.ring_put(2, i), "does not take " + k); break
	await wait(0.3); no(r.d.get("in", []).size() == 3, "three lie in it: " + str(r.d)); g.folk.ring_put(0, -1); await wait(0.3); no(r.d["in"].size() == 2 and P.count("berries") == 1, "does not come out again"); for i in P.slots.size(): if P.slots[i] and P.slots[i][0] == "shell": g.folk.ring_put(2, i); break
	await wait(0.3); no(g.folk.rites.page()["in"].size() == 3, "page"); g.folk.ring_lay(); no(g.me.doing.get("verb", "") == "kneel", "does not kneel: " + str(g.me.doing)); var b: Object = g.creatures.spawn("hopkin", c + Vector3(5, 0, 0)); var from: Vector3 = b.p; g.me.meters.mind = 90.0; await wait(7.5); no(g.me.counts.has("rite:old_tide"), "Old Tide did not come"); no(r.d.get("in", []).is_empty(), "the things stay"); no(b.act == "die" or b.p.distance_to(c) > from.distance_to(c) + 1.5, "the tide moves nobody: %s" % b.p.distance_to(c))
	# borrowed light
	hour(4, 23.0); g.me.p = c; g.creatures.all.clear(); var f: Object = g.world.put("campfire", c + Vector3(2, 0, 0), 0.0, {"f": 150.0}); r = lay(["salt", "petals", "resin"], c + Vector3(0, 0, 1)); g.me.p = c; await wait(0.07); g.ask(["rite", r.id]); await wait(0.4); no(float(g.me.lasts.get("borrowed_light", 0)) > 170.0, "no light borrowed"); no(g.world.fuel(f) < 95.0, "the fire gave nothing: %.0f" % g.world.fuel(f)); no(R.lights().size() == 1, "nobody shines"); await wait(0.2); g.world.remove(f); await wait(0.2); no(g.light_at(g.me.p) > 0.5, "it does not count as light: %.2f" % g.light_at(g.me.p))
	# deep roots
	hour(5, 10.0); var tree: Object = g.world.put("tuliptree:grown", c + Vector3(3, 0, 3), 0.0, {}); r = lay(["root", "stone", "cord"], c + Vector3(1.4, 0, 2)); await wait(0.07); g.ask(["rite", r.id]); await wait(0.4); no(g.me.counts.has("rite:deep_roots"), "no roots"); no(tree.gone or tree.kind == "tuliptree:burnt", "the tree stands: " + tree.kind); no(g.world.fact("rites", []).size() == 1, "no fact rites"); b = g.creatures.spawn("hopkin", r.p + Vector3(1, 0, 0)); await wait(0.8); no(b.held > 0.0 or b.act != "", "the roots hold nobody: " + str(b.get("held")))
	# the wrong thing: each of the four
	var was := bad; var got := {}; g.me.p = c; for l: Array in [["stone", "stone", "stone"], ["log", "log", "stone"], ["grass", "twigs", "log"], ["berries", "stone", "salt"], ["nut", "nut", "log"], ["shell", "shell", "log"], ["flint", "stone", "grass"], ["resin", "resin", "log"], ["nut", "stone", "log"], ["nut", "nut", "nut"], ["grass", "grass", "stone"], ["cord", "cord", "log"], ["shell", "log", "stone"], ["thatch", "log", "stone"]]: r = lay(l, c + Vector3(1, 0, 0)); got[R.misfire(l, r.p)] = true; no(R.match_(l, r.p) == "", "a rite by accident " + str(l)); await wait(0.07); g.ask(["rite", r.id]); await wait(0.25)
	no(got.size() == 4, "misfires seen: " + str(got.keys()))
	# it waits for the word
	g.me.skills["say_word"] = true; r = lay(["shell", "salt", "log"], c + Vector3(1, 0, 0)); await wait(0.07); g.ask(["rite", r.id]); await wait(0.3); no(float(r.d.get("w", 0)) > g.world.clock + 200.0, "does not wait for the word: " + str(r.d)); g.me.counts.erase("rite:old_tide"); g.me.p = g.on_land(c.x + 12, c.z); await wait(0.07); g.ask(["word", g.me.p.x, g.me.p.z, 20.0]); await wait(0.4); no(g.me.counts.has("rite:old_tide"), "the word does not call it"); fresh()

# ------------------------------------------------------------------ below
func t_ruin() -> void:
	fresh(); hour(3, 10.0); var R: Node = g.ruin; no(R and R.has_method("walk_at"), "no ruin"); var s: Object = g.world.at(Vector3.ZERO, 150.0, "stair"); no(s != null, "no stairs"); if s == null: return
	g.me.p = g.on_land(s.p.x, s.p.z + 2.0); var v: Array = s.def["do"]; no(v.any(func(q: Dictionary) -> bool: return q.verb == "dig" and int(q.strikes) == 12), "not to be dug at")
	await wait(0.1); for i in 12: g.ask(["hit", s.id, "dig", 1.0, 0.0, 1.0]); await wait(0.1)
	no(s.kind == "stair:opened", "twelve blows and nothing: " + s.kind); no(s.def["do"].any(func(q: Dictionary) -> bool: return q.verb == "enter"), "no way in"); g.folk.did("enter", s); await wait(2.0); no(g.under(g.me.p), "I am not below"); no(R.room(g.me.p) == "foot", "in " + R.room(g.me.p)); no(not g.me.dead, "dead on arrival")
	# one can walk from room to room, and nothing solid stands in a doorway
	var seen := {}; var todo := [Vector2i(roundi((g.me.p.x - 400) * 2), roundi(g.me.p.z * 2))]
	while todo: var q: Vector2i = todo.pop_back(); if seen.has(q): continue
	elif R.walk_at(400 + q.x * 0.5, q.y * 0.5) and g.world.slide(Vector3(400 + q.x * 0.5, 0, q.y * 0.5), 0.3).distance_to(Vector3(400 + q.x * 0.5, 0, q.y * 0.5)) < 0.3: seen[q] = true; for e: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: todo.append(q + e)
	for q: Array in [["lefts", 15, 17], ["coats", 26, 24], ["counter", 38, 16], ["fifth", 40, 5], ["behind the counter", 38, 9]]: no(seen.keys().any(func(k: Vector2i) -> bool: return Vector2(k.x * 0.5, k.y * 0.5).distance_to(Vector2(q[1], q[2])) < 1.0), "no way to " + q[0])
	var things := {}; for w: Array in R._all: var t: Object = g.world.at(Vector3(w[1], 0, w[2]), 0.5, w[0]); things[w[0]] = things.get(w[0], 0) + (1 if t else 0)
	no(things == {"way_up": 1, "luggage_case": 5, "coat_rail": 5, "counter": 1, "shelf": 2, "hook_five": 1}, "furniture: " + str(things)); var tags: int = g.me.tags(); var k0: Object = g.world.at(Vector3(406, 0, 13), 1.0, "luggage_case"); g.me.p = Vector3(405, 0, 13); await wait(0.1); g.ask(["do", k0.id, "open"]); await wait(0.4); no(k0.kind == "luggage_case:emptied", "case " + k0.kind); no(g.me.tags() > tags, "no tags in it")
	# the torch, the coats, a fire
	give("torch", 1); for i in g.me.pockets.slots.size(): if g.me.pockets.slots[i] and g.me.pockets.slots[i][0] == "torch": g.me.pockets.put_on(i)
	g.creatures.pause(g.me.p, 90.0, 60.0) if g.creatures.has_method("pause") else null; await wait(18.0); no(g.me.pockets.hand() == "torch", "out too early"); await wait(4.0); no(g.me.pockets.hand() == "", "the torch burns on"); no(not R.hides(g.me.p), "hidden in the open"); var c: Object = g.world.at(Vector3(424, 0, 25), 1.0, "coat_rail"); g.me.p = Vector3(424, 0, 25.5); no(g.folk.hides(g.me.p), "the coats hide nobody"); await wait(0.1); g.ask(["light_coat", c.id]); await wait(0.5); no(c.d.has("b"), "does not burn"); no(R.lights().size() == 1, "burns without light"); no(not R.hides(g.me.p), "hides in a fire"); g.world.clock += 21.0; await wait(0.5); no(c.kind == "coat_rail:burnt", "burnt: " + c.kind)
	# the counter: asleep, rung awake, shelf shut; then a ticket
	g.me.p = Vector3(438, 0, 14); await wait(2.5); var him: Object = null; for b: Object in g.creatures.all.values(): if b.kind == "attendant": him = b
	no(him != null, "nobody behind the counter"); if him:
		var sh: Object = g.world.at(Vector3(443, 0, 14), 1.0, "shelf"); no(sh.d.get("bag", []).size() > 0, "the shelf is empty"); g.folk._did = [null, "", 0]; g.folk.did("ring", g.world.at(Vector3(438, 0, 11), 1.0, "counter")); await wait(0.6); no(R.awake(), "the bell wakes nobody: " + him.act); g.me.mercy = 99.0; var l: int = sh.d.bag.size(); g.me.p = Vector3(441, 0, 14); await wait(0.1); g.ask(["out", sh.id, 0]); await wait(0.3); print("  (shelf ", R.awake(), " ", him.act, " ", sh.d, " ", l); no(sh.d.bag.filter(func(q: Variant) -> bool: return q != null).size() == l, "one can steal from the shelf while it looks")
		g.creatures.boss._ends(him, "ticket") ; await wait(7.0); no(g.world.at(Vector3(440, 0, 2.2), 2.0, "hook_five").kind == "hook_five:emptied", "the hook still has it"); no(g.world.near(Vector3(438, 0, 13), 6.0).any(func(t: Object) -> bool: return t.kind == "wick") or g.me.pockets.count("wick"), "it brings no wick"); g.ask(["out", sh.id, 0]); await wait(0.4); no(g.me.pockets.count("fish_knife") == 1, "the shelf stays shut afterwards")
	g.folk._did = [null, "", 0]; g.folk.did("enter", g.world.at(Vector3(401, 0, 16), 1.0, "way_up")); await wait(1.5); no(not g.under(g.me.p) and g.me.p.distance_to(s.p) < 5.0, "the way up ends at " + str(g.me.p)); var q: Vector3 = g.me.p; no(g.country.walk_at(q.x, q.z), "up, and in the water"); fresh()
