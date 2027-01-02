extends RefCounted
## THE HERO IN NUMBERS. Knows no node, draws nothing, asks nobody. One object for a game; everything in save(). SYSTEMS.md says who calls what and when.
##   new_hero(made) save() load_(d)     give take count entry wear drop     hit killed stopped wounded healed passed (a fight tells what happened, skills rise)     light rest_star hook kit (stars)     pick (a level)
## Signals: changed("skill blade" | "level" | "stars" | "gold" | "items" | "worn" | "spell" | "word" | "life")
signal changed(what: String)
const Files := preload("res://core/files.gd")
const Gear := preload("res://game/gear.gd")
const Skills := preload("res://rules/skills.gd")
const Stars := preload("res://rules/stars.gd")
const Arms := preload("res://rules/arms.gd")
const Bars := preload("res://rules/bars.gd")
const Craft := preload("res://rules/craft.gd")
const Trade := preload("res://rules/trade.gd")
const Loot := preload("res://rules/loot.gd")
const Foes := preload("res://rules/foes.gd")
const PICKS := ["life", "stamina", "magic"]
const FEE := [0.1, 40]                                          # what the undertaker takes for bringing one back: a tenth, never more than that
const GOODWORD := 8                                             # A Good Word: so much better one passes for in talk
const LEVELS := 60

var made := {}                                                  # what was written in the book of the dead: name, body, class, origin, face ... kept as it is
var cls := "knight"
var skills := {}                                                # id -> int
var use := {}                                                   # id -> use gathered since the last rise
var level := 1
var level_use := 0.0
var picks := {"life": 0, "stamina": 0, "magic": 0}
var ups := 0                                                    # levels whose choice has not been made
var stars := 0                                                  # star points
var lit := {}                                                   # star id -> rank
var asleep: Array = []
var known: Array = []                                           # spells of the class and from books; the stars teach theirs by themselves
var words: Array = []
var bag: Array = []                                             # [{u, id, n, t tempered, plus trait, b so many of them bought}]
var worn := {"helm": 0, "chest": 0, "hands": 0, "feet": 0, "ring": 0}      # u of the entry, 0 nothing
var sets: Array = [{"w": 0, "spell": ""}, {"w": 0, "spell": ""}]      # two hands full: weapon and spell go together, one tap changes both
var hand := 0
var gold := 0: set = _gold
var bars := Bars.new()
var met := {}                                                   # kinds of foes one has learnt from: the first of each teaches most
var friends: Array = []                                         # merchants who like one (the story says so)
var taught := {}                                                # foe id -> what is left in its pools, see skills.gd
var deeds := {}                                                 # foe id -> {k how often he was laid to rest, r robbed, l what he had is taken}
var done := {}                                                  # what has been made how often
var shops := {}
var day := 1                                                    # a day of the story: merchants fill purse and table
var dry := 0
var deaths := 0
var clock := 0.0                                                # s played
var seed_ := 1
var _u := 0
var _owed := [0.0, 0.0]                                         # life lost to foes that can still be healed, and what that teaches
var _kit := {}

func _gold(n: int) -> void: var was := gold; gold = maxi(0, n); if gold != was: changed.emit("gold")
static func classes() -> Dictionary: return Files.json("rules/classes.json").classes
static func base() -> Dictionary: return Files.json("rules/classes.json").base
func new_hero(m: Dictionary) -> void:
	made = m.duplicate(true); cls = m.get("class", m.get("cls", "knight")); if not classes().has(cls): cls = "knight"
	var c: Dictionary = classes()[cls]; skills = {}; use = {}
	for s in Skills.IDS: skills[s] = int(c.skills.get(s, base().skills)); use[s] = 0.0
	level = 1; level_use = 0.0; picks = {"life": 0, "stamina": 0, "magic": 0}; ups = 0; stars = 0; lit = {}; asleep = []; known = c.spells.duplicate(); words = []; bag = []; worn = {"helm": 0, "chest": 0, "hands": 0, "feet": 0, "ring": 0}
	sets = [{"w": 0, "spell": ""}, {"w": 0, "spell": ""}]; hand = 0; gold = 0; bars = Bars.new(); met = {}; friends = []; taught = {}; deeds = {}; done = {}; shops = {}; day = 1; dry = 0; deaths = 0; clock = 0.0; seed_ = int(m.get("seed", hash(str(m)) % 1000000)); _u = 0; _owed = [0.0, 0.0]
	for id in c.gear: give(id)
	for id in c.things: give(id, int(c.things[id]))
	touched("all"); bars.full()

# ------------------------------------------------------------------ skills, level
func skill(id: String) -> int: return int(skills.get(Skills.known(id), 0))
func skill_said(id: String) -> int: return skill(id) + (GOODWORD if hook("goodword") else 0)      # what a conversation asks for
func power(id := "") -> float: return Skills.power(skill(id if id != "" else Arms.skill_of(held().id)))
func part(id: String) -> float: return clampf(use.get(id, 0.0) / Skills.need(skill(id)), 0.0, 1.0)          # how far to the next, for a bar
func level_part() -> float: return clampf(level_use / Skills.need_level(level), 0.0, 1.0)
func used(id: String, much: float) -> void:
	id = Skills.known(id); if id == "" or much <= 0.0 or skills[id] >= Skills.MOST: return
	use[id] += much
	while use[id] >= Skills.need(skills[id]) and skills[id] < Skills.MOST: use[id] -= Skills.need(skills[id]); _rise(id)
	if skills[id] >= Skills.MOST: use[id] = 0.0
func skill_add(id: String, n: int) -> void: id = Skills.known(id); if id != "": for i in n: if skills[id] < Skills.MOST: _rise(id)
func _rise(id: String) -> void:
	level_use += Skills.need(skills[id]); skills[id] += 1; changed.emit("skill " + id)
	while level_use >= Skills.need_level(level) and level < LEVELS: level_use -= Skills.need_level(level); _up()
func _up() -> void: level += 1; ups += 1; stars += 1; changed.emit("level")
func stars_add(n: int) -> void: stars = maxi(0, stars + n); changed.emit("stars")
func pick(what: String) -> bool:                               # the choice of a level: life, stamina or magic; that bar is full again
	if ups < 1 or not what in PICKS: return false
	ups -= 1; picks[what] += 1; _fit(); bars.now[what] = bars.most[what]; changed.emit("life"); return true
func most() -> Dictionary:                                     # before clothes and stars
	var c: Dictionary = classes()[cls]; var g: Dictionary = Files.json("rules/classes.json").level; var o := {}
	for k in PICKS: o[k] = float(c[k]) + float(g[k]) * picks[k]
	return o
func _fit() -> void: var m := most(); m.life = roundf(m.life * maxf(0.3, 1.0 + stat("life"))); bars.fit(m)

# ------------------------------------------------------------------ what happens in a fight. foe: {id (its own, for good), kind, level, elite, again, harmless}
func _pool(foe: Dictionary, pool: String, share: float) -> float:      # takes from what it can still teach
	var id := str(foe.get("id", "")); if id == "" or not foe.has("kind") or share <= 0.0: return 0.0
	if not taught.has(id): taught[id] = Skills.POOL.duplicate(); if not met.has(foe.kind) and foe.kind != "straw": met[foe.kind] = 1; taught[id].new = 1
	var x: float = minf(share, taught[id][pool]); taught[id][pool] -= x; return x
func _deed(foe: Dictionary, what: String) -> int: return int(deeds.get(str(foe.get("id", "")), {}).get(what, 0))
func _did(foe: Dictionary, what: String) -> void:
	var id := str(foe.id); if not deeds.has(id): deeds[id] = {}
	deeds[id][what] = _deed(foe, what) + 1
func _worth(foe: Dictionary) -> float: return Skills.worth(foe, level) * pow(Skills.AGAIN, maxi(0, _deed(foe, "k") - int(foe.get("again", 0)))) * (Skills.NEW if taught.get(str(foe.get("id", "")), {}).has("new") else 1.0)
func _learn(foe: Dictionary, pool: String, share: float, id: String) -> void:
	if foe.get("kind", "") == "straw" and skill(id) >= Skills.STRAW: return
	var x := _pool(foe, pool, share); used(id, x * _worth(foe))
## A blow has taken this share of its WHOLE life (never more than it had left). o: skill (else what is in the hand), unseen
func hit(foe: Dictionary, share: float, o := {}) -> void:
	var id: String = o.get("skill", Arms.skill_of(held().id)); _learn(foe, "life", share, id)
	if o.get("unseen", false): _learn(foe, "trick", Skills.TRICK, "shadow")
	var t: Variant = taught.get(str(foe.get("id", ""))); if t != null: t.by = id; t.mine = minf(1.0, t.get("mine", 0.0) + share)
func killed(foe: Dictionary) -> void:                          # it lies: what fire or a friend did for me counts if half of the work was mine
	var t: Variant = taught.get(str(foe.get("id", ""))); if t == null: return
	if t.has("by"): _learn(foe, "life", t.life * minf(1.0, 2.0 * t.mine), t.by)
	if foe.kind == "straw": return
	_did(foe, "k"); taught.erase(str(foe.id)); if level == 1: level_use = 0.0; _up()      # the first one laid to rest: the first star, whatever one did it with
func stopped(foe: Dictionary, parry := false) -> void: if not Skills.harmless(foe): _learn(foe, "guard", Skills.PARRY if parry else Skills.BLOCK, "shield")
func wounded(foe: Dictionary, n: float) -> void: _owed[0] += n; var x := _pool(foe, "wound", n / maxf(1.0, bars.most.life)); _owed[1] += x * _worth(foe); bars.hurt()
func healed(n: float) -> void:                                 # by a spell, really gained. Only what foes have done teaches: nobody practises on his own falls
	if _owed[0] <= 0.0 or n <= 0.0: return
	var k: float = minf(1.0, n / _owed[0]); used("light", _owed[1] * k); _owed = [_owed[0] * (1.0 - k), _owed[1] * (1.0 - k)]
## Left behind without having noticed (the game says when: closer than 6 m, now further than 9 or out of sight). near: how close it was
func passed(foe: Dictionary, near := 6.0) -> Dictionary:       # {gold, things} with Light Fingers, if near enough
	_learn(foe, "trick", Skills.PASSED, "shadow"); var t: Variant = taught.get(str(foe.get("id", "")))
	if not hook("pilfer") or near > 1.8 or t == null or _deed(foe, "r") + _deed(foe, "k") + _deed(foe, "l") > 0 or foe.kind == "straw": return {}
	_did(foe, "r"); _learn(foe, "trick", Skills.PILFER, "shadow"); var g := Loot.dice(self, "pilfer " + str(foe.id)); var o := {"gold": 2 + Foes.purse(foe.kind, foe.get("level", 1)), "things": []}
	for x in Foes.book().stuff.get(foe.kind, []): if g.randf() < 0.3 + float(x[1]): o.things.append([x[0], 1])
	return o
## A lock: skill opens it and learns from it. hard = the Craft it takes
func unlock(id: String, hard: int) -> bool:
	if skill("craft") < hard: return false
	if not done.has("lock:" + id): done["lock:" + id] = 1; used("craft", 2.0 + 0.3 * hard)
	return true
# ---- the four gifts, as far as they are numbers
var _steps := 0
func arrive() -> void: _steps = 0                               # in a place
func moved() -> void: _steps += 1                               # he begins to walk after having stood
func unnoticed() -> bool: return _steps < 2 and hook("moved")
func put_out(foe: Dictionary) -> float:                         # frost on what burns: some magic back. Once for each foe, so nobody lights and quenches one for ever
	if not hook("putout"): return 0.0
	var t: Variant = taught.get(str(foe.get("id", ""))); if t == null or t.has("out"): return 0.0
	t.out = 1; var was: float = bars.now.magic; bars.now.magic = minf(bars.most.magic, was + 16.0); return bars.now.magic - was
func longer(n: float) -> float: return n * 0.3 if hook("longer") else 0.0      # more of a healing, over four seconds; not of itself again
func loot(foe: Dictionary) -> Dictionary:                      # what it leaves, once, however often it gets up; whoever was robbed asleep has no purse left
	if _deed(foe, "l") > 0: return {"gold": 0, "things": []}
	var o := Loot.drop(self, foe); _did(foe, "l"); if _deed(foe, "r") > 0: o.gold = 0
	return o
func fell() -> int:                                            # dead: he wakes where he knelt last. Returns what it cost
	deaths += 1; var fee: int = mini(roundi(gold * FEE[0]), FEE[1]); gold -= fee; kneel(); return fee
func kneel() -> void: bars.full(); bars.gauge = 0.0; bars.wait.clear(); _owed = [0.0, 0.0]; changed.emit("life")
func new_day() -> void: day += 1
func tick(dt: float, o := {}) -> void: clock += dt; bars.tick(dt, o)

# ------------------------------------------------------------------ the bag
func entry(u: int) -> Dictionary:
	for e in bag: if e.u == u: return e
	return {}
func count(id: String) -> int: return bag.reduce(func(n, e): return n + (int(e.n) if e.id == id or e.get("s", "") == id else 0), 0)
func room_for(id: String) -> int: return 999 if Gear.is_gear(id) else int(Craft.thing(id).get("most", 99)) - count(id)
func give(id: String, n := 1, o := {}) -> int:                  # returns u of what came last; more than one can carry stays where it was (0)
	var last := 0; var w := Craft.worn(id)
	if id == "grave_goods": return entry(sets[0].w).get("u", 0)        # what he was buried with he has already: new_hero()
	if w.has("id"): last = give(w.id, n, {"s": id}); return last
	if w.get("slot", "") == "ring": _u += 1; bag.append({"u": _u, "id": id, "n": 1}); if worn.ring == 0: worn.ring = _u
	if w: touched("worn"); changed.emit("items"); return _u
	if Gear.is_gear(id):
		for i in n:
			_u += 1; last = _u; var e := {"u": _u, "id": id, "n": 1}; e.merge(o); bag.append(e); var slot: String = Gear.look(id).slot
			if slot != "weapon":
				if worn[slot] == 0: worn[slot] = _u                         # nobody walks bare when he has something to put on
			elif sets[0].w == 0: sets[0].w = _u
			elif sets[1].w == 0: sets[1].w = _u
		touched("worn"); changed.emit("items"); return last
	n = mini(n, room_for(id)); if n < 1: return 0
	for e in bag: if e.id == id: e.n += n; last = e.u; if o.has("b"): e.b = int(e.get("b", 0)) + n
	if last == 0: _u += 1; last = _u; bag.append({"u": _u, "id": id, "n": n, "b": n} if o.has("b") else {"u": _u, "id": id, "n": n})
	changed.emit("items"); return last
func take(id: String, n := 1) -> bool:                          # what one wears goes last
	if count(id) < n: return false
	var l: Array = bag.filter(func(e): return e.id == id or e.get("s", "") == id); l.sort_custom(func(a, b): return int(worn_at(a.u) != "") < int(worn_at(b.u) != ""))
	for e in l: var x := mini(n, int(e.n)); n -= x; if x > 0: drop(e.u, x)
	return true
func drop(u: int, n := 1) -> void:
	var e := entry(u); if e.is_empty(): return
	e.n -= n; if e.has("b"): e.b = mini(int(e.b), maxi(0, int(e.n)))
	if e.n <= 0:
		bag.erase(e); for s in worn: if worn[s] == u: worn[s] = 0
		for s in sets: if s.w == u: s.w = 0
		if sets[hand].w == 0 and sets[1 - hand].w != 0: hand = 1 - hand
		if sets[0].w == 0 and sets[1].w != 0: sets.reverse(); hand = 1 - hand
	if slot_of(e) != "": touched("worn")
	changed.emit("items")
func worn_at(u: int) -> String:
	for s in worn: if worn[s] == u and u != 0: return s
	return "first" if sets[0].w == u and u != 0 else "second" if sets[1].w == u and u != 0 else ""
func wear(u: int, at := -1) -> bool:                            # a weapon goes to the hand `at` (0, 1; else the one in use)
	var e := entry(u); var slot := slot_of(e); if slot == "": return false
	if slot != "weapon": worn[slot] = u
	else:
		if at < 0: at = hand
		var o := 1 - at; if sets[o].w == u: sets[o].w = sets[at].w
		sets[at].w = u
	touched("worn"); return true
func slot_of(e: Dictionary) -> String: return "" if e.is_empty() else Gear.look(e.id).slot if Gear.is_gear(e.id) else Craft.worn(e.id).get("slot", "")      # helm chest hands feet ring weapon, "" = one cannot wear it
func name_of(e: Dictionary) -> String: return Craft.thing(e.s).name if e.has("s") else Gear.name(e.id) if Gear.is_gear(e.id) else str(Craft.thing(e.id).get("name", e.id.capitalize()))
func unwear(slot: String) -> void: if worn.has(slot): worn[slot] = 0; touched("worn")
func swap() -> bool:
	if sets[1 - hand].w == 0: return false
	hand = 1 - hand; if not spell() in spells(): sets[hand].spell = ""
	touched("worn"); return true

# ------------------------------------------------------------------ what is in the hand: weapon, OTHER button, SPELL button
func held() -> Dictionary: var e := entry(sets[hand].w); return e if not e.is_empty() else {"u": 0, "id": "w:sword:-:0", "n": 1}      # nothing: a gravedigger's old sword is always somewhere about
func weapon() -> Dictionary: return Arms.weapon(held())
func stance() -> String: return Arms.stance(Arms.fam_of(held().id))
func other() -> String: return Arms.other(Arms.fam_of(held().id))
func spells() -> Array:
	var o := known.duplicate(); for s in Stars.spells(lit): if not o.has(s): o.append(s)
	return o.filter(func(s): return s != other())
func spell() -> String: var s: String = sets[hand].spell; var l := spells(); return s if s in l else l[0] if l else ""      # nothing chosen: the first one he knows
func choose(id: String) -> bool:
	if not id in spells(): return false
	sets[hand].spell = id; changed.emit("spell"); return true
func learn(id: String) -> void: if not Arms.spell(id).is_empty() and not known.has(id): known.append(id); changed.emit("spell")
func word(id: String) -> void: if not words.has(id): words.append(id); changed.emit("word")
func cost(id: String) -> float: return kit().cost if id in ["fireball", "ring"] else 1.0
func ready(id: String) -> bool: return bars.ready(id, Arms.fam_of(held().id), cost(id))
func price(id: String) -> float: return bars.price(id, Arms.fam_of(held().id), cost(id))
func cast(id: String) -> Dictionary: return bars.cast(id, Arms.fam_of(held().id), cost(id))
func strong() -> bool: return bars.strong(Arms.line(Arms.fam_of(held().id)).strong)      # third blow, great sweep, full pull: is there strength in it?
func warm() -> void: bars.warm(Arms.fam_of(held().id), weapon().every)

# ------------------------------------------------------------------ stars
func why_not(id: String) -> String: return Stars.why_not(id, lit, skill(Stars.star(id).get("constellation", "")), stars)
func light(id: String) -> bool:
	if why_not(id) != "": return false
	stars -= 1; lit[id] = int(lit.get(id, 0)) + 1; touched("stars"); return true
func rest_star(id: String) -> bool:                             # a star that changes a button may sleep
	if not lit.has(id) or not Stars.star(id).get("sleeps", false): return false
	if id in asleep: asleep.erase(id)
	else: asleep.append(id)
	touched("stars"); return true
func hook(n: String) -> bool: return kit().hook.has(n)
## All that stars and gift do now: {has, pow, hook, add, vs, on, cost}, and what tempered armour adds. game/kit.gd puts it on top of what one wears
func kit() -> Dictionary:
	if _kit.is_empty():
		_kit = Stars.work(lit, asleep, Arms.skill_of(held().id)); Stars.join(_kit, classes()[cls].gift.does)
		for u in worn.values() + [sets[hand].w]: var e := entry(u); if e: Stars.join(_kit, Craft.worn(e.get("s", e.id)).get("does", {}))
		for k in worn: var e := entry(worn[k]); if e.get("t", 0) > 0: _kit.add["hide"] = _kit.add.get("hide", 0.0) + Gear.piece(e.id).hide * 0.15 * e.t
	return _kit
## One number of all that is worn, held and lit together, as game/kit.gd s() counts it: for life, luck and gold, which are needed without a fight
func stat(n: String) -> float:
	var x: float = kit().add.get(n, 0.0); var parts := {}
	for k in worn:
		var e := entry(worn[k]); if e.is_empty() or k == "ring": continue
		var p: Dictionary = Gear.piece(e.id); x += p.add.get(n, 0.0); parts[p.set] = parts.get(p.set, 0) + 1
	for k in parts: if parts[k] >= 2: x += Gear.SETS[k].get("add2", {}).get(n, 0.0)
	for k in weapon().traits: x += Gear.TRAITS[k].get("add", {}).get(n, 0.0)
	return x
func touched(what: String) -> void: _kit = {}; _fit(); changed.emit(what)

# ------------------------------------------------------------------ merchants
func friend(who: String, on := true) -> void:
	friends.erase(who); if on: friends.append(who)
func shop(who: String) -> Dictionary:
	if not shops.has(who) or int(shops[who].day) != day: shops[who] = {"day": day, "purse": Trade.PURSE[int(Trade.smith(who))], "gone": {}}
	return shops[who]

# ------------------------------------------------------------------ keeping it. rpg/save.gd writes the file, this is its part "rules": plain numbers, words, lists and dictionaries, whole through JSON
const V := 1                                                    # one more when a name or a meaning changes; older() then says how the old one becomes the new one
const KEEPS := ["made", "cls", "skills", "use", "level", "level_use", "picks", "ups", "stars", "lit", "asleep", "known", "words", "bag", "worn", "sets", "hand", "gold", "met", "friends", "taught", "deeds", "done", "shops", "day", "dry", "deaths", "clock", "seed_", "_u"]
func save() -> Dictionary:
	var d := {}; for k in KEEPS: d[k] = get(k)
	d["v"] = V; d["bars"] = {"now": bars.now, "gauge": bars.gauge}; return d.duplicate(true)
## Takes anything, even a file somebody has written in by hand: what makes no sense is left out, stars that no longer exist are paid back
func load_(d0: Dictionary) -> void:
	var d: Dictionary = older(whole(d0)); new_hero(d.get("made", {}) if d.get("made") is Dictionary else {}); var given := {"known": known}
	if classes().has(d.get("cls", "")): cls = d.cls
	for k in KEEPS: if d.has(k) and k != "cls" and typeof(d[k]) == typeof(get(k)) or d.get(k) is int and get(k) is float: set(k, d[k])
	for s in Skills.IDS: skills[s] = clampi(int(skills.get(s, base().skills)), 1, Skills.MOST); use[s] = maxf(0.0, float(use.get(s, 0.0)))
	for s in skills.keys(): if not s in Skills.IDS: skills.erase(s); use.erase(s)
	level = clampi(level, 1, LEVELS); stars = maxi(0, stars); ups = maxi(0, ups); hand = clampi(hand, 0, 1)
	for s in PICKS: picks[s] = maxi(0, int(picks.get(s, 0)))
	for id in lit.keys(): var m: int = Stars.star(id).get("ranks", 0); if int(lit[id]) > m: stars += int(lit[id]) - m; lit[id] = m; if m == 0: lit.erase(id)
	bag = bag.filter(func(e): return e is Dictionary and e.has("u") and e.get("id") is String and int(e.get("n", 0)) > 0)
	for e in bag: _u = maxi(_u, int(e.u))
	for s in ["helm", "chest", "hands", "feet", "ring"]: var e := entry(int(worn.get(s, 0))); if slot_of(e) != s: worn[s] = 0
	if sets.size() != 2 or not sets.all(func(s): return s is Dictionary and s.has("w") and s.get("spell") is String): sets = [{"w": 0, "spell": ""}, {"w": 0, "spell": ""}]
	for s in sets: if not entry(s.w).get("id", "").begins_with("w:"): s.w = 0
	known = known.filter(func(x): return not Arms.spell(str(x)).is_empty()); if known.is_empty(): known = given.known
	_owed = [0.0, 0.0]; touched("all"); var b: Dictionary = d.get("bars", {}) if d.get("bars") is Dictionary else {}
	bars.full(); for k in PICKS: bars.now[k] = clampf(float(b.get("now", {}).get(k, bars.most[k])), 1.0 if k == "life" else -40.0, bars.most[k])
	bars.gauge = clampf(float(b.get("gauge", 0.0)), 0.0, 1.0); changed.emit("all")
static func older(d: Dictionary) -> Dictionary: return d        # match d.v: 1 -> 2 comes here
## JSON knows no whole numbers: 3.0 becomes 3 again, everywhere. What must stay a float is typed above
static func whole(x: Variant) -> Variant:
	if x is float and x == floorf(x) and absf(x) < 1e15: return int(x)
	if x is Dictionary: return _dict(x)
	if x is Array: return x.map(func(y): return whole(y))
	return x
static func _dict(x: Dictionary) -> Dictionary:
	var o := {}; for k in x: o[str(k)] = whole(x[k])
	return o
