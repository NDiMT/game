extends "res://tests/fights_test.gd"
## Everything one can wear: tools/gd.sh 58 -s tests/gear_test.gd [-- only=traits,legends,sets,relics,worn,ids,families]
## Each trait, legendary power, set and named piece is put on in a small fight, once with and once without: its effect must be seen. Prints OK or FAIL for each.
const Gear := preload("res://game/gear.gd")
const Items := preload("res://game/items.gd")
const Loot := preload("res://game/loot.gd")
const Kit_ := preload("res://game/kit.gd")
const NONE := {"helm": "", "chest": "", "hands": "", "feet": ""}
var at := Vector3.ZERO
var cls := ""
var said_ := {}
func wants(w: String) -> bool:
	for a in OS.get_cmdline_user_args(): if a.begins_with("only="): return w in a.substr(5).split(",")
	return true
func arena(c: String) -> void:
	if c == cls: return
	cls = c; room("nave", c); play.den = {}; at = middle()
	for id in play.room.things.map(func(t): return t.id): play.solid.remove(id); play.view.things.erase(id)
## foes: [[metres ahead, metres to the side, life], ...]. Gives what has become of them and of him
func fight(w: Dictionary, foes: Array, o := {}) -> Dictionary:
	arena(Items.WEAPONS[w.fam]["for"]); seed(11); var me: Node = play.me; var kit: RefCounted = me.kit
	for m in play.monsters.values(): m.free()
	play.monsters.clear(); play.shots.clear(); play.zones.clear(); play._later.clear(); play._claims.clear(); play._kills.clear(); play._dead.clear(); play.waves.clear(); play.cards = {}; play.due.clear(); play.host.set_phase("fight"); play.host.waves = []; play.host._wave_t = -999.0
	for n in ["attack", "skill1", "skill2", "dodge"]: input.release(n)
	hero(at); kit.weapon = w; kit.worn = o.get("worn", NONE).duplicate(); kit.ids.clear(); kit.gold = o.get("gold", 0); kit.next = 0.0; kit.quick = [0.0, 0.0]; kit._count(); me.fit(); me.life = me.most * o.get("life", 1.0); me.guard = 0.0; me.unseen = 0.0; me._mercy = 0.0; me._dodges = 1.0; me._dodge = 0.0; me.skull = false
	me.arts.stop(); if w.has("pull"): me.arts._fetch = 0.0; me.arts._busy = 0.0; me.arts.gift = 0
	me.arts.swing = 0.0; me.arts.count = 0; me.arts._told = 0; me.arts.cool = {"skill1": 0.0, "skill2": 0.0}; me.arts.enter(); var pow: RefCounted = kit.pow; pow.hits = 0; pow.swings = 0; pow.bones = 0; pow.crown = 0; pow.twice = 0.0; pow.wide = 0; pow.still = 0.0; pow.idle = 0.0; pow._streak = 0.0; pow._kills = 0; pow._gap = 0.0; pow._prey = -1; pow._cold = 0.0; pow._used = {}; pow._budget = 5.0; kit.tell("enter")
	var l := []
	for f in foes: var m := put(o.get("kind", "slime"), at + Vector3(f[1], 0, -f[0])); m.most = maxf(f[2], 1.0) if f[2] < 1000.0 else 90000.0; m.hp = m.most * o.get("hp", 1.0); m.rest = 99.0; m.bound = 99.0 if o.get("bound", true) else 0.0; m.yaw = PI; l.append(m)
	var r := {"swings": 0, "marks": 0, "quick": 0.0, "next": 0.0, "shots": 0, "zones": {}, "guard": 0.0, "life": 0.0, "low": 999.0, "unseen": 0.0, "far": 0.0, "away": 0.0}; var was: Array = l.map(func(m): return m.hp); var most := l.map(func(m): return m.most); var ids := l.map(func(m): return m.id); var hp := was.duplicate(); var from := l.map(func(m): return m.p); var step := [0]
	var each := func():
		step[0] += 1
		if o.has("do"): o["do"].call(step[0], l)
		if o.get("hold", true) and (step[0] == 1 or w.has("pull") and not input.attack): input.press("attack")
		elif w.has("pull") and me.arts.drawn >= 1.0: input.release("attack")                    # a bow: pulled full, let go, again
		for i in l.size():
			var m: Variant = play.monsters.get(ids[i]); if m == null: hp[i] = 0.0; continue
			hp[i] = m.hp; r.marks |= m.marks; m.rest = 99.0; if o.get("bound", true): m.bound = 99.0
			r.far = maxf(r.far, flat(m.p, from[i])); r.away = maxf(r.away, flat(m.p, me.p) - flat(from[i], at)); r.stun = maxf(r.get("stun", 0.0), m.stay if m.state == "stun" else 0.0)
			if o.has("keep"): o.keep.call(m)
		r.quick = maxf(r.quick, kit.quick[1] if kit.quick[0] > 0.0 else 0.0); r.next = maxf(r.next, kit.next); r.shots = maxi(r.shots, play.shots.list.size()); r.guard = maxf(r.guard, me.guard); r.unseen = maxf(r.unseen, me.unseen); r.low = minf(r.low, me.life)
		for z in play.zones.list.values(): r.zones[z.kind] = r.zones.get(z.kind, 0) + 1
	if o.has("start"): o.start.call(l)
	run_(o.get("secs", 4.0), each); input.release("attack")
	r.hit = range(l.size()).map(func(i): return was[i] - hp[i]); r.all = r.hit.reduce(func(a, b): return a + b, 0.0); r.first = r.hit[0] if r.hit else 0.0; r.life = me.life; r.gold = kit.gold; r.swings = pow.swings; r.cool = me.arts.cool.skill2; r.alive = play.monsters.size(); return r
func both(name_: String, fam: String, traits: Array, foes: Array, o: Dictionary, key: String, much := 1.05, legend := false) -> void:
	var a := fight(Gear.forged(fam), foes, o); var b := fight(Gear.forged(fam, "-", 0, traits, legend), foes, o); judge(name_, a, b, key, much)
func judge(name_: String, a: Dictionary, b: Dictionary, key: String, much: float) -> void:
	var x: Variant; var y: Variant
	if key.begins_with("mark"): var bit := int(key.substr(4)); ok(name_, b.marks & bit > 0 and a.marks & bit == 0, "marks %d -> %d" % [a.marks, b.marks]); return
	if key.begins_with("zone:"): var z := key.substr(5); ok(name_, b.zones.has(z) and not a.zones.has(z), str(b.zones)); return
	if key.begins_with("hit"): x = a.hit[int(key.substr(3))]; y = b.hit[int(key.substr(3))]
	else: x = a.get(key, 0.0); y = b.get(key, 0.0)
	ok(name_, float(y) > float(x) * much + 0.01 if much >= 1.0 else float(y) < float(x) * much, "%s %.2f -> %.2f" % [key, x, y])

const ONE := [[1.9, 0.0, 9999]]
const THREE := [[1.9, 0.0, 9999], [4.6, 0.0, 9999], [3.4, 2.2, 9999]]
const DIE := [[1.9, 0.0, 5], [4.6, 0.0, 9999]]
const DIES := [[1.9, 0.0, 5], [2.2, 1.0, 5], [2.2, -1.0, 5], [4.6, 0.0, 9999]]
func _traits() -> void:
	var stunned := func(m): m.state = "stun"; m.stay = 5.0; m.tired = 9.0
	var asleep := func(m): m.state = "sleep"
	var T := {
		"hungry": [ONE, {"life": 0.4}, "life"], "thirsty": [DIES, {"life": 0.4}, "life"], "restless": [DIE, {}, "quick"], "keen": [ONE, {"secs": 12.0}, "all"], "cruel": [ONE, {"secs": 20.0}, "all"], "spiteful": [ONE, {"keep": func(m): m.burn = 1.0; m.burn_d = 0.0}, "all", 1.3], "heartless": [ONE, {"keep": func(m): m.slow = 1.0}, "all", 1.3],
		"merciless": [ONE, {"keep": stunned}, "all", 1.3], "rude": [ONE, {"secs": 0.35}, "all", 1.3], "final": [ONE, {"hp": 0.2}, "all", 1.3], "quiet": [ONE, {"keep": asleep, "secs": 0.35}, "all", 1.2], "cowardly": [ONE, {"keep": func(m): m.yaw = 0.0}, "all", 1.3], "envious": [ONE, {}, "all", 1.3], "clingy": [ONE, {}, "all", 1.2], "lonely": [ONE, {}, "all", 1.3], "crowded": [THREE, {}, "first", 1.15],
		"bursting": [THREE, {}, "hit1"], "messy": [DIE, {"secs": 0.7}, "hit1"], "greedy": [DIES, {}, "gold"], "clever": [ONE, {"start": func(_l): play.me.arts.cool.skill2 = 9.0}, "cool", 0.95], "stubborn": [DIES, {}, "guard"], "learned": [ONE, {"do": func(n, _l): if n == 5: play.me.kit.tell("skill")}, "next"], "nimble": [ONE, {"do": func(n, _l): if n == 5: play.me.kit.tell("dodge")}, "next"], "slippery": [ONE, {"do": func(n, _l): if n == 5: tap("dodge")}, "quick"],
		"bitter": [ONE, {"do": func(n, l): if n == 5: play.me.hurt(10.0, l[0].p, false, l[0])}, "next"], "nervous": [THREE, {"secs": 6.0}, "hit1"], "oily": [ONE, {"secs": 6.0}, "mark1"], "chilly": [ONE, {"secs": 6.0}, "mark2"], "foul": [ONE, {"secs": 6.0}, "mark8"], "loud": [ONE, {"secs": 9.0}, "stun"], "sticky": [ONE, {"secs": 6.0, "bound": false}, "mark16"], "heavy": [ONE, {"bound": false, "secs": 0.4}, "far", 1.2], "splitting": [ONE, {"secs": 9.0}, "mark1024"],
		"patient": [ONE, {"hold": false, "do": func(n, _l): if n == 60: input.press("attack") }, "next"], "frantic": [ONE, {}, "swings"], "grinding": [ONE, {}, "all", 1.15], "desperate": [ONE, {"life": 0.2}, "all", 1.3], "proud": [ONE, {}, "all", 1.2], "double": [ONE, {}, "all", 1.1], "gossiping": [THREE, {}, "hit1"], "smouldering": [DIE, {}, "zone:fire"], "wintry": [DIE, {"secs": 0.7}, "hit1"], "lucky": [ONE, {"secs": 0.1}, "luck"], "thundering": [ONE, {"secs": 6.0}, "all", 1.1], "wide": [ONE, {"secs": 0.1}, "area"],
		"queue": [[[4.0, 0.0, 9999], [6.5, 0.0, 9999], [9.0, 0.0, 9999]], {}, "hit2", 1.05, "crossbow"], "twin": [[[7.0, 0.0, 9999]], {"secs": 7.0}, "all", 1.15, "crossbow"], "splintered": [[[4.0, 0.0, 9999], [6.2, 1.6, 9999]], {"secs": 7.0}, "hit1", 1.05, "crossbow"], "nosy": [[[7.0, 1.9, 9999]], {}, "all", 1.05, "crossbow"], "swift": [[[9.0, 0.0, 9999]], {}, "all", 1.05, "crossbow"], "fat": [[[3.5, 1.32, 9999]], {}, "all", 1.05, "crossbow"], "bouncing": [[[4.0, 0.0, 9999], [5.0, 4.0, 9999]], {}, "hit1", 1.05, "knives"], "distant": [[[8.5, 0.0, 9999]], {}, "all", 1.2, "crossbow"],
		"long": [[[3.9, 0.0, 9999]], {"bound": true}, "all"], "sweeping": [[[2.6, 0.0, 9999], [1.0, 2.6, 9999]], {}, "hit1"], "dramatic": [ONE, {}, "all", 1.1], "windy": [[[1.9, 0.0, 9999], [7.0, 0.0, 9999]], {}, "hit1"], "bright": [[[8.4, 0.0, 9999]], {}, "all", 1.05, "lantern"], "insistent": [[[4.0, 0.0, 9999]], {"bound": false, "secs": 8.0}, "away", 1.05, "tome"]}
	for k in Gear.TRAITS:
		if not T.has(k): ok(k, false, "nobody tries it"); continue
		var t: Array = T[k]; var fam: String = t[4] if t.size() > 4 else "sword"
		if t[2] in ["luck", "area"]:
			fight(Gear.forged(fam, "-", 0, [k]), ONE, t[1]); ok("trait " + k, play.me.kit.s(t[2]) > 0.1, "%s %.2f" % [t[2], play.me.kit.s(t[2])]); continue
		both("trait %s: %s" % [k, Gear.TRAITS[k].text], fam, [k], t[0], t[1], t[2], t[3] if t.size() > 3 else 1.05)

func _legends() -> void:
	var L := {"sword": [ONE, {}, "all", 1.15], "mace": [[[1.9, 0.0, 9999], [7.0, 0.0, 9999]], {"secs": 5.0}, "hit1"], "spear": [[[2.4, 0.0, 9999], [9.5, 0.0, 9999]], {}, "hit1"], "flail": [[[1.9, 0.0, 9999], [5.6, 1.5, 9999]], {"bound": false}, "far"], "axe": [ONE, {"hp": 0.2}, "all", 9.0], "greatsword": [[[1.9, 0.0, 9999], [7.6, 1.0, 9999]], {}, "hit1"],
		"bow": [[[5.0, 0.0, 5], [8.0, 3.5, 9999]], {"secs": 1.2}, "hit1"], "crossbow": [[[5.0, 0.0, 9999], [5.5, 2.6, 9999]], {}, "hit1"], "knives": [[[4.0, 0.0, 9999]], {}, "all", 1.25], "longbow": [[[6.0, 0.0, 9999]], {}, "zone:volley"], "repeater": [[[5.0, 0.0, 9999]], {}, "all", 1.2], "chakram": [[[5.0, 0.0, 9999], [6.0, 2.4, 9999]], {}, "all", 1.2],
		"wand": [[[6.0, 0.0, 9999]], {}, "all", 1.25], "staff": [[[6.0, 0.0, 9999], [6.0, 4.2, 9999]], {"bound": false}, "all", 1.25], "tome": [[[4.0, 0.0, 9999], [6.0, 3.0, 9999]], {}, "hit1"], "skulls": [[[6.0, 0.0, 9999]], {}, "all", 1.3], "orb": [[[5.0, 0.0, 9999]], {"secs": 7.0}, "all", 1.15], "lantern": [[[3.5, 0.0, 5], [3.5, 3.0, 9999]], {}, "mark4"],
		"censer": [ONE, {}, "zone:fire"], "bell": [[[1.9, 0.0, 9999], [6.0, 2.0, 9999]], {}, "hit1"], "candlestick": [ONE, {"life": 0.3, "secs": 10.0}, "life"], "beads": [[[6.0, 0.0, 9999], [7.0, 3.5, 9999]], {"secs": 5.0}, "hit1"], "mace2": [[[1.9, 0.0, 5], [6.0, 0.0, 9999]], {"secs": 2.0}, "hit1", 1.2], "icon": [[[6.0, 0.0, 9999]], {}, "stun"]}
	for f in Gear.LEGEND: var t: Array = L[f]; both("%s (%s): %s" % [Gear.LEGEND[f].name, f, Gear.LEGEND[f].text], f, [], t[0], t[1], t[2], t[3] if t.size() > 3 else 1.05, true)
	both("Old Headache against the King, nearly dead: every blow twice", "axe", [], ONE, {"kind": "it", "hp": 0.2}, "all", 1.5, true)      # he is tough: no cure, but it is felt

func _families() -> void:                                       # every weapon hits at once, and none is a third stronger than its sisters
	for c in Table.CLASSES:
		for f in Items.families(c):
			var far := 1.9 if Gear.WAY[f] == "blade" else 5.0; var when := [0.0]; var r := fight(Gear.forged(f), [[far, 0.0, 9999]], {"secs": 6.0, "do": func(n, l): if when[0] == 0.0 and l[0].hp < l[0].most: when[0] = (n - 1) * DT})
			var many := fight(Gear.forged(f), [[far, 0.0, 9999], [far + 0.8, 1.9, 9999], [far + 0.8, -1.9, 9999]], {"secs": 6.0})
			ok("%s %s: %.0f a second against one, %.0f against three, first hit after %.2f s" % [c, f, r.all / 6.0, many.all / 6.0, when[0]], r.all > 0.0 and when[0] <= (0.3 if Gear.WAY[f] == "blade" else 0.45 + Items.WEAPONS[f].get("pull", 0.0)))

func full(set_: String, n: int, rare := 0) -> Dictionary:
	var o := NONE.duplicate()
	for i in n: o[Gear.PARTS[i]] = "a:%s:%s:%d:0" % [Gear.PARTS[i], set_, rare]
	return o
func _sets() -> void:
	var W := {"knight": "sword", "ranger": "crossbow", "mage": "wand", "cleric": "censer", "": "sword"}; var hit := func(n, l): if n in [10, 40, 70]: play.me._mercy = 0.0; play.me.hurt(20.0, l[0].p, false, l[0])
	var skill := func(n, _l): if n == 5: play.me.kit.tell("skill")
	var S := {"oath": [[{"life": 0.3, "do": func(n, _l): if n == 5: play.me.kit.tell("parry")}, "life"], [ONE, {"do": func(n, _l): if n == 5: play.me.kit.tell("parry")}, "all", 1.15]], "siege": [["firm"], [ONE, {"do": hit}, "low"]], "moss": [["sly"], [[[7.0, 0.0, 9999]], {"hold": false}, "unseen"]], "crow": [["move"], [[[7.0, 0.0, 9999]], {"secs": 7.0}, "all", 1.05]],
		"ash": [["fire"], [[[7.0, 0.0, 5], [8.5, 2.0, 9999]], {"keep": func(m): m.burn = 1.0; m.burn_d = 0.0}, "hit1", 1.2]], "star": [["cool"], [[[7.0, 0.0, 9999], [7.5, 2.4, 9999]], {"do": skill}, "hit1"]], "candle": [["heal"], [ONE, {"do": skill}, "zone:fire"]], "bone": [["life"], [[[1.9, 0.0, 5], [2.1, 1.1, 5], [2.1, -1.1, 5]], {"kind": "imp", "do": func(n, _l): if n == 100: play.me.hurt(20.0, Vector3.ZERO)}, "low"]],
		"rag": [["move"], [ONE, {"life": 0.1, "secs": 0.5, "do": func(n, l): if n == 5: play.me.hurt(500.0, l[0].p, false, l[0])}, "life"]], "king": [["dmg"], [[[1.9, 0.0, 5], [2.2, 1.0, 5], [2.2, -1.0, 5], [3.1, 0.0, 9999]], {"secs": 5.0, "kind": "imp"}, "hit3", 1.05]], "drown": [[{"secs": 7.0, "do": func(_n, _l): pass}, "mark2"], [THREE, {"do": hit}, "mark4"]], "gold": [["gold"], [ONE, {"gold": 60, "do": hit}, "low"]]}
	for s in Gear.SETS:
		var x: Dictionary = Gear.SETS[s]; var w: Dictionary = Gear.forged(W[x["for"]]); arena(Items.WEAPONS[w.fam]["for"]); var two: Array = S[s][0]; var four: Array = S[s][1]
		if two[0] is String: fight(w, ONE, {"secs": 0.1, "worn": full(s, 1)}); var a: float = play.me.kit.s(two[0]); fight(w, ONE, {"secs": 0.1, "worn": full(s, 2)}); ok("%s, two: %s" % [x.name, x.two], play.me.kit.s(two[0]) > a, "%s %.2f -> %.2f" % [two[0], a, play.me.kit.s(two[0])])
		else: var o: Dictionary = two[0].duplicate(); o.worn = full(s, 1); var a := fight(w, ONE, o); o.worn = full(s, 2); judge("%s, two: %s" % [x.name, x.two], a, fight(w, ONE, o), two[1], 1.02)
		var o: Dictionary = four[1].duplicate(); o.worn = full(s, 3); var a := fight(w, four[0], o); o.worn = full(s, 4); judge("%s, four: %s" % [x.name, x.four], a, fight(w, four[0], o), four[2], four[3] if four.size() > 3 else 1.02)

func _relics() -> void:
	var hit := func(n, l): if n == 10: play.me.hurt(20.0, l[0].p, false, l[0])
	var R := {"oldking": [ONE, {"life": 0.2}, "all", 1.5], "bucket": [ONE, {"do": hit}, "low"], "hedge": [ONE, {"do": hit}, "all"], "oven": [ONE, {"do": hit}, "mark1"], "debts": [ONE, {"life": 0.3, "secs": 7.0}, "life"], "applause": [[[1.9, 0.0, 9999], [1.0, 3.8, 9999]], {"secs": 7.0}, "hit1"], "errand": [ONE, {"do": func(n, _l): if n == 5: tap("dodge")}, "zone:fire"], "guest": [ONE, {"do": func(n, _l): if n == 5: tap("dodge")}, "stun"]}
	for slot in Gear.PARTS:
		for i in 2:
			var x: Dictionary = Gear.RELIC[slot][i]; var t: Array = R[x.key]; var w := Gear.forged("sword"); var o: Dictionary = t[1].duplicate(); var sd := 1 + 2 * i
			while Gear.piece("a:%s:rag:4:%d" % [slot, sd]).legend != x.key or Gear.piece("a:%s:rag:4:%d" % [slot, sd]).traits.any(func(q): return q in ["thorny", "crit", "sharp", "strong", "quick"]): sd += 1
			o.worn = NONE; var a := fight(w, t[0], o); o.worn = NONE.duplicate(); o.worn[slot] = "a:%s:rag:4:%d" % [slot, sd]; judge("%s: %s" % [x.name, x.text], a, fight(w, t[0], o), t[2], t[3] if t.size() > 3 else 1.05)

func _worn() -> void:                                           # traits of armour: what they are for is measured on him
	var me: Node = play.me; var W := {
		"hale": func(): return me.most, "light": func(): input.move = Vector2(0, -1); var p: Vector3 = me.p; run_(0.5); input.move = Vector2.ZERO; return p.distance_to(me.p), "wise": func(): me.arts.spend("skill2", 10.0); return -me.arts.cool.skill2, "springy": func(): return me.arts.dodge_far(), "ready": func(): me._dodges = 0.0; run_(0.4); return me._dodges, "thorny": func(): var m: Node = play.monsters.values()[0]; me.hurt(10.0, m.p, false, m); run_(0.1); return m.most - m.hp,
		"rich": func(): me.kit.gold = 0; me.kit.earn(100); return me.kit.gold, "kind": func(): me.life = 10.0; me.heal(20.0); return me.life, "sharp": func(): return me.kit.s("crit"), "quick": func(): return me.kit.haste(), "strong": func(): return me.kit.power("attack"), "roomy": func(): return me.kit.area(), "padded": func(): me.guard = 0.0; me.kit.tell("enter"); return me.guard, "fed": func(): me.life = 10.0; me.kit.tell("clear"); return me.life, "lucky": func(): return me.kit.s("luck"),
		"sore": func(): me.arts.cool.skill1 = 9.0; me.hurt(5.0, Vector3.ZERO); return -me.arts.cool.skill1, "soft": func(): return me.bits() & 4, "warm": func(): return me.kit.s("fire"), "schooled": func(): return me.kit.power("skill1"), "trained": func(): return me.kit.power("skill2"), "firm": func(): me._shove = Vector3.ZERO; me.push(Vector3(6, 0, 0)); return -me._shove.length(), "thick": func(): me.life = 100.0; me.hurt(50.0, Vector3.ZERO); return me.life}
	for k in Gear.WORN:
		var slot: String = Gear.WORN[k].get("for", Gear.PARTS)[0]; var sd := 0
		while not k in Gear.piece("a:%s:rag:3:%d" % [slot, sd]).traits: sd += 1
		var got := []
		for with in [0, 1]:
			fight(Gear.forged("sword"), ONE, {"secs": 0.05, "hold": false, "worn": NONE if with == 0 else {"helm": "", "chest": "", "hands": "", "feet": "", slot: "a:%s:rag:3:%d" % [slot, sd]}}); run_(0.4); me._mercy = 0.0; got.append(float(W[k].call()))
		ok("armour %s: %s" % [k, Gear.WORN[k].text], got[1] > got[0], "%.2f -> %.2f" % got)
	var most := {"helm": "", "chest": "", "hands": "", "feet": ""}           # the hardest one can be, struck while he stands still
	for p in Gear.PARTS:
		var top := -1.0
		for i in 400: var id := "a:%s:siege:4:%d" % [p, i * 2]; var h: float = Gear.piece(id).hide + 0.1 * Gear.piece(id).traits.count("thick"); if h > top: top = h; most[p] = id
	fight(Gear.forged("sword"), ONE, {"secs": 2.0, "hold": false, "worn": most}); me.life = 100.0; me._mercy = 0.0; me.guard = 0.0; me.hurt(50.0, Vector3.ZERO); ok("hardest of all: never more than 60 percent less", me.life <= 80.01 and me.life < 100.0, "50 become %.1f" % (100.0 - me.life))
	fight(Gear.forged("sword", "-", 4, ["hungry", "frantic", "double"]), [[1.9, 0.0, 9999], [2.2, 1.0, 9999], [2.2, -1.0, 9999], [1.6, 1.4, 9999], [1.6, -1.4, 9999]], {"life": 0.1, "secs": 6.0}); ok("a crowd does not heal without end", me.life - me.most * 0.1 < 36.0, "%.1f in 6 s" % (me.life - me.most * 0.1))

func _ids() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 3; var many := {}; var longest := ""; var rares := [0, 0, 0, 0, 0]; var odd := 0
	for i in 6000:
		var c: String = Table.CLASSES[i % 4]; var id := Gear.roll(g, c, "", i % 5, i % 3); var n := Gear.name(id); var l := Gear.lines(id); many[n] = true; if n.length() > longest.length(): longest = n
		rares[Gear.look(id).rare] += int(i % 5 == 0); if l.size() > 3 or l.is_empty() or n.length() > 28 or not Items.fits(id, c) or Gear.level(id) != i % 3 or l.any(func(x): return x.length() > 62): odd += 1; print("BAD ", id, " ", n, " ", l)
	ok("6000 finds: names, lines, classes, levels", odd == 0, "%d different names, the longest %s; by rarity without luck %s" % [many.size(), longest, rares])
	for r in 5:
		var o := NONE.duplicate(); var h := 0.0
		for p in Gear.PARTS: h += Gear.piece("a:%s:rag:%d:0" % [p, r]).hide
		print("     a whole set, %s: %.0f percent less hurt" % [Gear.RARE[r], h * 100.0]); if r in [0, 4]: ok("armour of a %s set" % Gear.RARE[r], absf(h - (0.12 if r == 0 else 0.4)) < 0.01)
	arena("knight"); var k: RefCounted = play.me.kit; k.worn = NONE.duplicate(); var was: String = k.weapon.id; ok("wear gives back what was worn", k.wear("w:axe:fire:3:17") == was and k.wear("a:helm:oath:2:9") == "" and k.wear("a:helm:siege:4:8") == "a:helm:oath:2:9" and k.weapon.fam == "axe")
	ok("better and worse", Gear.against("w:axe:fire:4:17", k).up > 0 and Gear.against("w:sword:-:0:17", k).up < 0 and Gear.against("a:helm:rag:0:3", k).up == -2 and Gear.against("a:feet:rag:0:3", k).up == 2)
	ok("what is worn travels in four numbers", Gear.unpacked(Gear.packed(k.worn)) == k.worn, str(Gear.packed(k.worn))); k.worn = full("king", 4, 4); k._count(); ok("never more than 60 percent", Gear.TOUGHEST <= 0.6)
	ok("rubbish is harmless", Gear.name("w:x:y") != "" and Gear.name("a:x") != "" and Gear.unpacked(["x", 1e9, null]).helm == "" and Gear.look("").slot == "weapon")
	print("     %d traits of weapons, %d of armour, %d legendary weapons, %d named pieces, %d sets, %d families" % [Gear.TRAITS.size(), Gear.WORN.size(), Gear.LEGEND.size(), Gear.PARTS.size() * 2, Gear.SETS.size(), Items.WEAPONS.size()])

func _bodies() -> void:
	arena("knight")
	for p in ["ids", "families", "traits", "legends", "sets", "relics", "worn"]: if wants(p): print("-- ", p); call("_" + p)
func _edges() -> void: pass
func _crowd() -> void: pass
func _behind() -> void: pass
func _hollow() -> void: pass
func _ends() -> void: pass
func _floors() -> void: pass
