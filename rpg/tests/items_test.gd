extends SceneTree
## The things one can get: short texts, enough of them, everything can turn up, everything does something, cards never break.   tools/gd.sh 50 -s tests/items_test.gd
const Items := preload("res://game/items.gd")
const Loot := preload("res://game/loot.gd")
const Book := preload("res://game/book.gd")
const Table := preload("res://game/table.gd")
const Kit := preload("res://game/kit.gd")
const Gear := preload("res://game/gear.gd")
var bad := 0
func no(t: String) -> void: bad += 1; print("BAD ", t)
func words(t: String) -> int: return t.split(" ", false).size()
func _init() -> void:
	Book.on = false; Book._read().teeth = 999; var code := ""
	for f in ["game/player.gd", "game/play.gd", "game/shots.gd", "game/zones.gd", "game/kit.gd", "game/powers.gd", "game/gear.gd", "game/loot.gd", "game/heroes/base.gd", "game/heroes/knight.gd", "game/heroes/ranger.gd", "game/heroes/mage.gd", "game/heroes/cleric.gd"]: code += FileAccess.get_file_as_string("res://" + f)
	var names := {}
	for id in Items.ALL:
		var i: Dictionary = Items.ALL[id]
		if words(i.text) > 10 or i.text.length() > 60: no("%s: %d words" % [id, words(i.text)])
		if names.has(i.name): no("two are called " + i.name)
		names[i.name] = true
		if not (i.has("add") or i.has("on") or i.has("vs")) and not code.contains('"%s"' % id): no(id + " does nothing")
	for c in Table.CLASSES:
		var per := {}; var own := 0
		for id in Items.ALL:
			var i: Dictionary = Items.ALL[id]
			if not Items.fits(id, c): continue
			if i.has("slot"): per[i.slot] = per.get(i.slot, 0) + 1
			elif i.has("for"): own += 1
		for s in ["attack", "skill1", "skill2", "dodge"]: if per.get(s, 0) < 3: no("%s has %d for %s" % [c, per.get(s, 0), s])
		if own < 8: no("%s has only %d things" % [c, own])
		if Items.families(c).size() != 6: no(c + " has not six weapons")
	var said := {}; var none: Dictionary = {}                       # what one can wear: every trait reads apart, every family and set has its things
	for k in Gear.TRAITS: var x: String = Gear.TRAITS[k].text; if words(x) > 7 or said.has(x): no("trait %s: %s" % [k, x]); said[x] = true
	for f in Items.WEAPONS: if not Gear.LEGEND.has(f) or not Gear.NOUN.has(f) or not Gear.WAY.has(f): no("half a family: " + f)
	for f in Items.WEAPONS: if words(Gear.LEGEND[f].text) > 9: no("too long: " + Gear.LEGEND[f].text)
	for c in Table.CLASSES: if Gear.sets_for(c).size() < 5: no("%s has %d sets" % [c, Gear.sets_for(c).size()])
	for id in Items.ALL: none[clampi(Items.ALL[id].rare, 0, 9)] = true
	for r in 5: if not none.has(r): no("nothing is " + Gear.RARE[r])
	if none.size() != 5: no("a rarity that does not exist")
	for teeth in [0, 999]:
		Book._read().teeth = teeth; var got := {}
		for n in 1500:
			var kit: RefCounted = Kit.new(null, Table.CLASSES[n % 4]); var rng := RandomNumberGenerator.new(); rng.seed = n
			for step in 12:
				var kind: String = ["skill", "item", "weapon"][step % 3]; var l := Loot.cards(kind, kit, rng, n / 4 % 4)
				if l.size() < 3 and kind != "skill": no("%d cards of %s" % [l.size(), kind])
				if l.is_empty(): continue
				var ids := l.map(func(x): return x.id)
				for x in ids: if ids.count(x) > 1: no("the same card twice: " + x)
				for x in l:
					got[x.id.split(":")[1] if x.kind == "weapon" else x.id] = true
					if not Items.fits(x.id, kit.cls): no("%s for a %s" % [x.id, kit.cls])
				kit.take(l[rng.randi() % l.size()].id)
			Loot.goods(kit, rng, 0); Loot.deals(kit, rng)
		for id in Items.WEAPONS: if not got.has(id): no(id + " never turns up")
		for id in Items.ALL: if Book.open(id) != got.has(id): no("%s with %d teeth: %s" % [id, teeth, "never turns up" if Book.open(id) else "is still locked"])
	print("ITEMS %d weapons %d locked %s bad %d" % [Items.ALL.size(), Items.WEAPONS.size(), Book.locked().map(func(l): return "%s %d" % [l[1], l[0]]), bad]); quit(int(bad > 0))
