extends RefCounted
## Flasks, tempering, breaking, and the one masterpiece. `r` is always rules/rules.gd. Every call gives back "" when done, else why not in plain words (at most 40 letters).
const Files := preload("res://core/files.gd")
const Gear := preload("res://game/gear.gd")
const Arms := preload("res://rules/arms.gd")
const STEPS := [{"iron": 1, "gold": 18, "craft": 5}, {"iron": 3, "gold": 45, "craft": 15}, {"iron": 6, "gold": 110, "craft": 25}]      # the smith asks gold, one's own hands the skill
const IRON := [1, 1, 2, 4, 7]                                   # what a broken piece gives, by rarity
const LEARN := {"flask": 3.0, "temper": 5.0, "break": 1.0}      # what the first of a kind teaches; the next one half, and so on
static func things() -> Dictionary: return Files.json("rules/things.json").things
static var _by := {}
## Numbers from rules/things.json, name and words from story/items.json where the story has them. {} = nobody knows it
static func thing(id: String) -> Dictionary:
	if not _by.has(id):
		var t: Dictionary = things().get(id, {}).duplicate(); var s: Dictionary = Files.json("story/items.json").get("items", {}).get(id, {})
		if s: t.name = s.name; t.words = s.text; t.merge({"kind": s.kind, "price": 0, "most": 99})
		var w: Dictionary = worn(id); if w: t.price = w.get("price", 0); t["does"] = w["does"]
		_by[id] = t
	return _by[id]
static func worn(id: String) -> Dictionary: return Files.json("rules/things.json").worn.get(id, {})      # named gear of the story: boots, a coat, two rings, Agnes
static func flasks() -> Array: return things().keys().filter(func(k): return things()[k].kind == "flask" and things()[k].has("make"))

static func can_brew(r: RefCounted, id: String) -> String:
	var t := thing(id); if not t.has("make"): return "Nobody can make that"
	if r.skill("craft") < int(t.craft): return "Needs Craft %d" % int(t.craft)
	if r.count(id) >= int(t.most): return "You cannot carry more of it"
	for k in t.make: if r.count(k) < int(t.make[k]): return "Needs %s" % thing(k).name
	return ""
static func brew(r: RefCounted, id: String) -> String:
	var no := can_brew(r, id); if no != "": return no
	for k in thing(id).make: r.take(k, int(thing(id).make[k]))
	r.give(id, 1); teach(r, "flask", id, 1.0 + 0.1 * int(thing(id).craft)); return ""
## Making the same thing again and again teaches less and less: 1, 1/2, 1/4 ...
static func teach(r: RefCounted, what: String, key: String, k := 1.0) -> void:
	var n: int = r.done.get(what + ":" + key, 0); r.done[what + ":" + key] = n + 1; r.used("craft", LEARN[what] * k * 2.2 * pow(0.5, n))

## What a flask does: a list of [s from now, {effects}] for the game to carry out (now: shares of the whole bar, over: s it takes, for: {name: s}). [] = there is none
static func drink(r: RefCounted, id: String) -> Array:
	var t := thing(id); if t.get("kind", "") != "flask" or t.get("throws", false) or t.get("oil", false) or not r.take(id, 1): return []
	var e := {}; for k in ["now", "over", "for"]: if t.has(k): e[k] = t[k]
	return [[0.0, e], [8.0, e]] if r.hook("strong") and not t.get("for", {}).has("again") else [[0.0, e]]
static func throw(r: RefCounted, id: String) -> Dictionary:    # {} = he cannot; the knock flies for everybody, the others with Good Arm
	var t := thing(id); if t.get("kind", "") != "flask" or not (t.get("throws", false) or r.hook("throw")) or not r.take(id, 1): return {}
	return t.thrown
const DIPS := 12
static func dip(r: RefCounted, id: String) -> Dictionary:      # {bits steal haste, n: blows it lasts}
	var t := thing(id); if t.get("kind", "") != "flask" or not (t.get("oil", false) or r.hook("dip")) or not r.take(id, 1): return {}
	var d: Dictionary = t.dip.duplicate(); d.n = DIPS; return d

## smith: the one in town does it for gold and iron; else one's own hands at an anvil, for iron alone
static func can_temper(r: RefCounted, u: int, smith: bool) -> String:
	var e: Dictionary = r.entry(u); if e.is_empty() or not Gear.is_gear(e.id): return "That cannot be tempered"
	var t: int = e.get("t", 0); if t >= STEPS.size(): return "It cannot get any better"
	var s: Dictionary = STEPS[t]
	if r.count("iron") < s.iron: return "Needs %d Coffin Iron" % s.iron
	if smith and r.gold < s.gold: return "Costs %d gold" % s.gold
	if not smith and r.skill("craft") < s.craft: return "Needs Craft %d" % s.craft
	return ""
static func temper(r: RefCounted, u: int, smith: bool) -> String:
	var no := can_temper(r, u, smith); if no != "": return no
	var e: Dictionary = r.entry(u); var s: Dictionary = STEPS[int(e.get("t", 0))]; r.take("iron", s.iron); if smith: r.gold -= s.gold
	e.t = int(e.get("t", 0)) + 1
	if not smith: teach(r, "temper", str(u) + "." + str(e.t), 1.0 + 0.5 * e.t)      # each piece once a step: a new one is always worth it
	if e.t == 2 and r.hook("secret") and not e.has("plus") and e.id.begins_with("w:"):
		var can: Array = Gear.TRAITS.keys().filter(func(k): return Arms.fits(e.id, k)); var g := RandomNumberGenerator.new(); g.seed = hash([r.seed_, u, "secret"]); e.plus = can[g.randi() % can.size()]
	r.touched("worn"); return ""
static func iron_of(r: RefCounted, e: Dictionary) -> int: return IRON[Gear.look(e.id).rare] * (2 if r.hook("waste") else 1)
static func break_(r: RefCounted, u: int, smith: bool) -> String:
	var e: Dictionary = r.entry(u); if e.is_empty() or not Gear.is_gear(e.id): return "That does not come apart"
	if not smith and not r.hook("waste"): return "Only at an anvil"
	if r.worn_at(u) != "": return "You are wearing it"
	var n := iron_of(r, e); var k: int = Gear.look(e.id).rare; r.drop(u); r.give("iron", n); teach(r, "break", str(k)); return ""
## Once in a life: the weapon becomes the legendary one of its family. It keeps its element and its temper
static func masterpiece(r: RefCounted, u: int) -> String:
	if not r.hook("master"): return "You do not know how"
	if r.done.has("master"): return "One in a life"
	var e: Dictionary = r.entry(u); if e.is_empty() or not e.id.begins_with("w:"): return "It must be a weapon"
	var s: PackedStringArray = e.id.split(":"); if s[3] == "4": return "It is one already"
	if e.has("s"): return "It is somebody's"
	s[3] = "4"; e.id = ":".join(s); e.erase("plus"); r.done.master = 1; r.touched("worn"); return ""
