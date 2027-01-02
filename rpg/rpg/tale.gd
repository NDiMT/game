extends RefCounted
## What has happened so far: flags, quests, who likes one, what was said, taken, killed, opened. Knows the two small languages of story/FORMAT.md: test(condition) and run(effects).
## No nodes. What a word does to the world (go, fight, shop, scene ...) is passed on with the signal `asked`; rpg/world.gd does it. Everything in here is kept by save() and load_().
signal flag_set(id: String, on: bool)
signal quest_moved(id: String, stage: int)                       # DONE: it is over
signal got(kind: String, id: String, n: int)                     # "item" "gold" "star" "skill" "word" "scrap" "gear": something came to him (n < 0: went), for the line on the screen
signal asked(verb: String, id: String, n: int)                   # shop scene fight go rest open shut time gear: for the world
signal liked(who: String, by: int)
const Story := preload("res://rpg/story.gd")
const DONE := 100
const VERBS := ["flag", "quest", "done", "give", "take", "gear", "gold", "star", "skill", "like", "word", "scrap", "shop", "scene", "fight", "go", "rest", "open", "shut", "time", "sound", "end"]
const OUT := [[], ["graveyard", "town", "nave"]]                  # places that are finished, by part of the chapter; a part without a list has them all
static var part := 1                                           # how far the chapter goes in this version: `part:2` in a condition, `end:part` where it stops. 2: all of it (tests of the whole story set it)
static func out(place: String) -> bool: return part >= OUT.size() or place in OUT[part] or place.begins_with("test_")
const TERMS := ["part", "flag", "quest", "done", "has", "gold", "level", "skill", "class", "origin", "body", "like", "word", "said", "place"]

var rules: RefCounted                                           # the hero in numbers: rules/rules.gd, or rpg/bag.gd as long as that is not there
var made := {"name": "Nobody", "body": "man", "class": "knight", "origin": ""}      # what the undertaker wrote
var here := ""                                                  # where one is
var hour := "dusk"
var flags := {}
var quests := {}                                                # id -> stage
var ends := {}                                                  # quest -> number of its ending
var likes := {}
var words := []
var scraps := []
var said := {}                                                  # "talk.node" and "talk.node#choice"
var places := {}                                                # place -> {what: ...}: see note()
var knelt := []                                                 # [place, x, z, yaw]: where he gets up after a death
var seconds := 0.0                                              # played

# ------------------------------------------------------------------ conditions
func test(c: Variant) -> bool:
	if c == null or str(c).strip_edges() == "": return true
	for part in str(c).split("|"):
		var ok := true
		for t in part.split("&"): if not _term(t.strip_edges()): ok = false; break
		if ok: return true
	return false
static func parse(t: String) -> Dictionary:                       # {not, what, id, how, n} or {} when it is no term
	var o := {"not": t.begins_with("!"), "id": "", "how": "", "n": 0}; t = t.trim_prefix("!").strip_edges()
	for h in [">=", "<=", "=", ">", "<"]:
		var i := t.find(h); if i < 0: continue
		var n := t.substr(i + h.length()); if not n.is_valid_int(): return {}
		o.how = h; o.n = int(n); t = t.left(i); break
	o.what = t.get_slice(":", 0); o.id = t.substr(o.what.length() + 1)
	return o if o.what in TERMS and (o.id != "" or o.what in ["gold", "level"]) else {}
func _term(t: String) -> bool:
	var q := parse(t); if q.is_empty(): push_warning("no such condition: " + t); return false
	var x: Variant = false
	match q.what:
		"flag": x = flags.has(q.id)
		"quest": x = stage(q.id) if q.how != "" else quests.has(q.id)
		"done": x = stage(q.id) >= DONE
		"has": x = rules.count(q.id) if q.how != "" else rules.count(q.id) > 0
		"gold": x = int(rules.gold)
		"part": x = part >= int(q.id)
		"level": x = int(rules.level)
		"skill": x = _said_skill(q.id) if q.how != "" else _said_skill(q.id) > 0
		"class", "origin", "body": x = str(made.get(q.what, "")) == q.id
		"like": x = int(likes.get(q.id, 0)) if q.how != "" else int(likes.get(q.id, 0)) > 0
		"word": x = words.has(q.id)
		"said": x = said.has(q.id)
		"place": x = here == q.id or places.has(q.id)
	if x is int:
		match q.how:
			">=": x = x >= q.n
			"<=": x = x <= q.n
			">": x = x > q.n
			"<": x = x < q.n
			_: x = x == q.n
	return bool(x) != bool(q.not)
func _said_skill(id: String) -> int: return rules.skill_said(id) if rules.has_method("skill_said") else rules.skill(id)      # a star makes one pass for better in talk
func stage(id: String) -> int: return int(quests.get(id, 0))
## "[Shadow 25]": what is missing, for a grey choice
static func need(c: String) -> String:
	var o := []
	for t in c.split("|")[0].split("&"):
		var q := parse(t.strip_edges()); if q.is_empty(): continue
		match q.what:
			"gold": o.append("%d gold" % q.n)
			"level": o.append("Level %d" % q.n)
			"has": o.append(str(Story.item(q.id).get("name", q.id)) + (" x%d" % q.n if q.n > 1 else ""))
			"class", "origin", "word", "flag": o.append(str(q.id).capitalize())
			_: o.append(str(q.id).capitalize() + (" %d" % q.n if q.how != "" else ""))
	return "[" + ", ".join(o) + "]" if o else ""

# ------------------------------------------------------------------ effects
static func order(s: String) -> Dictionary:                       # {verb, id, n, sign} or {} when it is none
	var v := s.strip_edges(); if v == "rest": return {"verb": "rest", "id": "", "n": 0, "sign": ""}
	var o := {"verb": v.get_slice(":", 0), "id": v.substr(v.get_slice(":", 0).length() + 1), "n": 1, "sign": ""}
	if not o.verb in VERBS or o.id == "": return {}
	var id: String = o.id
	if o.verb == "flag": o.sign = "-" if id.begins_with("-") else "+"; o.id = id.trim_prefix("-"); return o
	if o.verb in ["gold", "star", "gear"]: if not id.is_valid_int(): return {}
	if o.verb in ["gold", "star", "gear"]: o.n = int(id); o.id = ""; return o
	for h in ["=", "*", "+", "-"]:
		var i := id.rfind(h); if i <= 0 or not id.substr(i + 1).is_valid_int(): continue
		o.id = id.left(i); o.sign = h; o.n = int(id.substr(i + 1)) * (-1 if h == "-" else 1); break
	if o.verb == "quest" and o.sign != "=": return {}
	return o
func run(l: Variant) -> void: for s: Variant in Story.lines(l): _do(str(s))
func _do(s: String) -> void:
	var o := order(s); if o.is_empty(): push_warning("no such effect: " + s); return
	match o.verb:
		"flag": set_flag(o.id, o.sign != "-")
		"quest": move(o.id, o.n)
		"done": end(o.id)
		"give": rules.give(o.id, o.n); got.emit("item", o.id, o.n)
		"take": rules.take(o.id, o.n); got.emit("item", o.id, -o.n)
		"gold": rules.gold = maxi(0, int(rules.gold) + o.n); got.emit("gold", "", o.n)
		"star": rules.stars_add(o.n); got.emit("star", "", o.n)
		"skill": rules.skill_add(o.id, o.n); got.emit("skill", o.id, o.n)
		"like": likes[o.id] = clampi(int(likes.get(o.id, 0)) + (o.n if o.sign in ["+", "-"] else 1), -5, 5); liked.emit(o.id, o.n)
		"word": if not words.has(o.id): words.append(o.id); got.emit("word", o.id, 1)
		"scrap": if not scraps.has(o.id): scraps.append(o.id)
		"time": hour = o.id
	if o.verb == "scrap": got.emit("scrap", o.id, 1)
	if o.verb in ["shop", "scene", "fight", "go", "rest", "open", "shut", "time", "gear", "sound", "end"]: asked.emit(o.verb, o.id, o.n)
func set_flag(id: String, on := true) -> void:
	if flags.has(id) == on: return
	if on: flags[id] = true
	else: flags.erase(id)
	flag_set.emit(id, on)
func move(id: String, n: int) -> void:                             # never backwards
	if stage(id) >= n: return
	quests[id] = n; quest_moved.emit(id, n)
	for q: String in quests.keys(): var l: String = str(Story.quest(q).get("late", "")); if l != "" and stage(q) < DONE and test(l): end(q)      # the night has overtaken it
func end(id: String) -> void:
	if stage(id) >= DONE: return
	var l: Array = Story.quest(id).get("ends", []); ends[id] = -1
	for i in l.size(): if test(l[i].get("if", "")): ends[id] = i; break
	quests[id] = DONE; quest_moved.emit(id, DONE)

# ------------------------------------------------------------------ what one is told
## Goals of the stage a quest is at: [{say, at, done}], only those that are shown now
func goals(id: String) -> Array:
	var o := []; if stage(id) in [0, DONE]: return o
	for g: Dictionary in Story.stage(id, stage(id)).get("goals", []): if test(g.get("if", "")): o.append({"say": text(g.get("say", "")), "at": str(g.get("at", "")), "done": g.has("done") and test(g.done)})
	return o
var watched := ""                                                # the quest the compass follows; "" the main one, else any
func watch() -> String:
	if quests.has(watched) and stage(watched) < DONE: return watched
	var o := ""
	for id: String in quests: if stage(id) < DONE and (o == "" or Story.quest(id).get("kind", "side") == "main"): o = id
	return o
func text(t: String) -> String:
	if not t.contains("{"): return t
	var w: bool = str(made.get("body", "man")) == "woman"
	return t.replace("{name}", str(made.get("name", ""))).replace("{he}", "she" if w else "he").replace("{him}", "her" if w else "him").replace("{his}", "her" if w else "his").replace("{He}", "She" if w else "He").replace("{His}", "Her" if w else "His").replace("{man}", "woman" if w else "man")

# ------------------------------------------------------------------ what a place remembers
## note("town", "open", "chest1") writes it down, has_note asks. Kinds in use: open (chests), used (things), dead (monsters, "pack:3"), won (packs), broke (urns), way (doors opened once), shut, drops (list of [id, x, y, z])
func note(place: String, kind: String, id: Variant) -> void:
	if not places.has(place): places[place] = {}
	if not places[place].has(kind): places[place][kind] = []
	if not places[place][kind].has(id): places[place][kind].append(id)
func has_note(place: String, kind: String, id: Variant) -> bool: return places.get(place, {}).get(kind, []).has(id)
func unnote(place: String, kind: String, id: Variant) -> void: if has_note(place, kind, id): places[place][kind].erase(id)
func notes(place: String, kind: String) -> Array: return places.get(place, {}).get(kind, [])

const KEPT := ["made", "here", "hour", "flags", "quests", "ends", "likes", "words", "scraps", "said", "places", "seconds", "watched", "knelt"]
func save() -> Dictionary:
	var o := {}
	for k in KEPT: o[k] = get(k)
	return o.duplicate(true)
func load_(d: Dictionary) -> void:
	for k in KEPT: if d.has(k) and (typeof(d[k]) == typeof(get(k)) or d[k] is float): set(k, _whole(d[k]) if d[k] is Dictionary or d[k] is Array else d[k])
static func _whole(x: Variant) -> Variant:                         # JSON makes 3 into 3.0
	if x is float: return int(x) if x == floorf(x) and absf(x) < 1e9 else x
	if x is Array: return x.map(_whole)
	if not x is Dictionary: return x
	var o := {}
	for k in x: o[k] = _whole(x[k])
	return o
