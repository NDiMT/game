extends RefCounted
## A stand-in for the hero in numbers until rules/rules.gd is there (rpg/world.gd _rules()): items, gold, skills, level. Same names as SEAMS.md asks of SYSTEMS.
signal changed(what: String)
var gold := 0: set = _gold
var level := 1
var stars := 0
var items := {}
var skills := {}
func _gold(n: int) -> void: gold = maxi(0, n); changed.emit("gold")
func new_hero(_made: Dictionary) -> void: gold = 0; level = 1; stars = 0; items = {}; skills = {}
func count(id: String) -> int: return int(items.get(id, 0))
func give(id: String, n := 1) -> void: items[id] = count(id) + n; changed.emit("items")
func take(id: String, n := 1) -> bool:
	if count(id) < n: return false
	items[id] = count(id) - n; if items[id] <= 0: items.erase(id)
	changed.emit("items"); return true
func skill(id: String) -> int: return int(skills.get(id, 0))
func skill_add(id: String, n: int) -> void: skills[id] = clampi(skill(id) + n, 0, 100); changed.emit("skills")
func stars_add(n: int) -> void: stars += n; changed.emit("stars")
func used(_skill: String, _much: float) -> void: pass
func save() -> Dictionary: return {"gold": gold, "level": level, "stars": stars, "items": items, "skills": skills}.duplicate(true)
func load_(d: Dictionary) -> void: gold = int(d.get("gold", 0)); level = int(d.get("level", 1)); stars = int(d.get("stars", 0)); items = d.get("items", {}).duplicate(); skills = d.get("skills", {}).duplicate()
