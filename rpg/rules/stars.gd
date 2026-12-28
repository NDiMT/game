extends RefCounted
## The perks: eight constellations of nine stars (rules/stars.json). A star can be lit when one of its neighbours below is lit (`needs`, any of them; a first star needs none) and its skill is high enough.
## What a lit star does is data the fight already understands:
##   has   ids of game/items.gd ALL: kit.has(id) says yes, and the line's add/vs/on count          pow   keys of game/powers.gd `has`
##   add vs on   as in game/items.gd          hook   a name for code that must ask rules.hook("name")          cost   spells cost so many times more
##   hold: only while something of that skill is in the hand          sleeps: touch the lit star again and it rests, once more and it is back (what changes a button must be a choice)
const Files := preload("res://core/files.gd")
const Items := preload("res://game/items.gd")
static func book() -> Dictionary: return Files.json("rules/stars.json")
static var _by := {}
static func all() -> Array: return book().stars
static func star(id: String) -> Dictionary:
	if _by.is_empty(): for s in all(): _by[s.id] = s
	return _by.get(id, {})
static func of(constellation: String) -> Array: return all().filter(func(s): return s.constellation == constellation)
static func rank(lit: Dictionary, id: String) -> int: return int(lit.get(id, 0))
## "" = it can be lit now, else why not: "full" "far" (no neighbour lit) "skill" "points"
static func why_not(id: String, lit: Dictionary, skill: int, points: int) -> String:
	var s := star(id); if s.is_empty(): return "far"
	if rank(lit, id) >= int(s.ranks): return "full"
	if not s.needs.is_empty() and not s.needs.any(func(n): return rank(lit, n) > 0): return "far"
	if skill < need(s, rank(lit, id)): return "skill"
	return "" if points > 0 else "points"
static func need(s: Dictionary, have := 0) -> int: return int(s.skill) + 3 * have      # a second rank asks a little more
## Everything the lit stars do now, summed. held: the skill in the hand
static func work(lit: Dictionary, asleep: Array, held: String) -> Dictionary:
	var o := {"has": [], "pow": [], "hook": [], "add": {}, "vs": {}, "on": {}, "cost": 1.0}
	for id in lit:
		var s := star(id); if s.is_empty() or id in asleep or s.get("hold", false) and not _held(s.constellation, held): continue
		for i in mini(rank(lit, id), s["does"].size()): join(o, s["does"][i])
	return o
static func _held(c: String, held: String) -> bool: return held == c or c == "shield" and held == "blade"      # a shield comes with every blade
static func join(o: Dictionary, d: Dictionary) -> void:
	for k in ["has", "pow", "hook"]: for x in d.get(k, []): if not o[k].has(x): o[k].append(x)
	for k in ["add", "vs"]: for x in d.get(k, {}): o[k][x] = o[k].get(x, 0.0) + d[k][x]
	for w in d.get("on", {}): if not o.on.has(w): o.on[w] = []
	for w in d.get("on", {}): o.on[w].append(d.on[w])
	o.cost *= float(d.get("cost", 1.0))
static func spells(lit: Dictionary) -> Array:                   # what the lit ones have taught
	var o := []; for id in lit: for x in star(id).get("teaches", []): if not o.has(x): o.append(x)
	return o
