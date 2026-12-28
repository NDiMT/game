extends RefCounted
## What lies about. The same foe and the same chest give the same thing however often one loads: everything follows from the seed of the game and its id.
const Gear := preload("res://game/gear.gd")
const Items := preload("res://game/items.gd")
const Foes := preload("res://rules/foes.gd")
const Craft := preload("res://rules/craft.gd")
const CHANCE := {"slime": 0.10, "slimelet": 0.03, "bats": 0.04, "imp": 0.18, "hound": 0.10, "watcher": 0.16, "boulder": 0.24, "clerk": 1.0, "hollow": 0.13, "grave": 0.0, "it": 1.0, "straw": 0.0}
const DRY := 3                                                  # so many finds in a row that were no better than what one wears: the next one is
static func dice(r: RefCounted, key: String) -> RandomNumberGenerator: var g := RandomNumberGenerator.new(); g.seed = hash([r.seed_, "loot", key]); return g
static func cap(level: int) -> int: return 1 if level <= 2 else 2 if level <= 5 else 3 if level <= 8 else 4      # nothing purple in the first ten minutes
static func depth(level: int) -> int: return clampi(level / 4, 0, 3)            # Gear.level: 1 to 3 plain, 4 to 7 one deeper, ...
## stance: what he fights with now, half of all weapons are for it (""= any). cls: whose armour comes a little more often. least: at least that rare
static func gear(g: RandomNumberGenerator, level: int, luck: float, stance := "", cls := "", slot := "", but := [], least := 0) -> String:
	if slot == "": slot = "weapon" if g.randf() < 0.42 else Gear.PARTS[g.randi() % 4]
	var r := clampi(Gear.rarity(g, luck), least, maxi(least, cap(level))); var s: int = Gear.seed_for(g, depth(level))
	if slot == "weapon":
		var had: Array = but.map(func(x): return x.get_slice(":", 1)); var f: Array = Items.WEAPONS.keys().filter(func(w): return not w in had and (stance == "" or Items.WEAPONS[w]["for"] == stance)) if g.randf() < 0.5 else []
		if f.is_empty(): f = Items.WEAPONS.keys().filter(func(w): return not w in had)
		return "w:%s:%s:%d:%d" % [f[g.randi() % f.size()], Gear.ELEM.keys()[g.randi() % 4] if g.randf() < [0.10, 0.5, 0.65, 0.8, 0.85][r] else "-", r, s]
	var own: Array = Gear.SETS.keys().filter(func(x): return Gear.SETS[x]["for"] == cls); var set_: String = own[g.randi() % own.size()] if cls != "" and g.randf() < 0.35 else Gear.SETS.keys()[g.randi() % Gear.SETS.size()]
	return "a:%s:%s:%d:%d" % [slot, set_, r, s]
## One piece for this hero: like gear(), but after DRY useless ones something he can use
static func find(r: RefCounted, g: RandomNumberGenerator, level: int, luck: float, least := 0) -> String:
	var id := gear(g, level, luck + 0.15 * r.stat("luck"), r.stance(), r.cls, "", [], least)
	if not better(r, id) and r.dry >= DRY:
		for i in 60: id = gear(g, level, luck + 0.05 * i, r.stance(), r.cls, "", [], least); if better(r, id) and (id.begins_with("a:") or Items.WEAPONS[id.get_slice(":", 1)]["for"] == r.stance()): break
	r.dry = 0 if better(r, id) else r.dry + 1; return id
## What the story gives with "gear:2": at least that rare. key: where it comes from
static func gift(r: RefCounted, key: String, level: int, least: int) -> String: return find(r, dice(r, "gift " + key), level, 0.4 + 0.5 * least, least)
static func better(r: RefCounted, id: String) -> bool:
	if id.begins_with("w:"): return Gear.worth(id) > Gear.worth(r.held().id) * 1.05
	var e: Dictionary = r.entry(r.worn[Gear.look(id).slot]); return e.is_empty() or Gear.worth(id) > Gear.worth(e.id) * 1.05
## What a dead one leaves: {gold, things: [[id, n], ...]}. foe as in rules.hit(). Whoever gets up again has given what he had
static func drop(r: RefCounted, foe: Dictionary) -> Dictionary:
	var o := {"gold": 0, "things": []}; if int(foe.get("again", 0)) > 0 or foe.kind == "straw": return o
	var g := dice(r, str(foe.id)); var l: int = foe.get("level", 1); var el: bool = foe.get("elite", false); var luck: float = foe.get("luck", 0.3)
	o.gold = roundi(Foes.purse(foe.kind, l, el) * (1.0 + r.stat("gold")))
	for x in Foes.book().stuff.get(foe.kind, []): if g.randf() < float(x[1]): o.things.append([x[0], 1])
	if foe.kind == "it": o.things.append([find(r, g, l + 1, luck + 1.2, 3), 1]); o.things.append([find(r, g, l, luck), 1]); return o
	if el or g.randf() < CHANCE.get(foe.kind, 0.1): o.things.append([find(r, g, l, luck + (1.4 if el else 0.0)), 1])
	return o
## hard: behind a lock, a riddle, a secret
static func chest(r: RefCounted, id: String, place_level: int, luck: float, hard := false) -> Dictionary:
	var g := dice(r, "chest " + id); var o := {"gold": g.randi_range(5, 11) + 3 * place_level, "things": []}
	var n := 0; for x in Foes.book().chest: if n < 2 and g.randf() < float(x[1]): o.things.append([x[0], 1]); n += 1
	if hard or g.randf() < 0.6: o.things.append([find(r, g, place_level + int(hard), luck + (1.3 if hard else 0.2), 2 if hard else 0), 1])
	return o
