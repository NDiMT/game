extends RefCounted
## What a room pays: three cards, chosen by one player for himself. Nothing here travels; it is the same again for the same (seed, step, player).
const Items := preload("res://game/items.gd")
const Book := preload("res://game/book.gd")
const CHANCE := [[62, 30, 8, 0], [44, 38, 15, 3], [22, 44, 26, 8], [6, 38, 38, 18]]       # how often each rarity, by luck 0..3
const PRICE := [18, 28, 42, 65]
const HEAL_PRICE := 15

static func _rare(rng: RandomNumberGenerator, luck: float) -> int:
	var c: Array = CHANCE[clampi(int(luck) + (1 if rng.randf() < luck - int(luck) else 0), 0, 3)]; var x := rng.randi_range(1, 100)
	for i in 4:
		x -= c[i]
		if x <= 0: return i
	return 0

static func pool(kit: RefCounted, kind: String) -> Array:        # everything of a kind this hero could still get
	return Items.ALL.keys().filter(func(id): return Items.ALL[id].has("slot") == (kind == "skill") and Items.fits(id, kit.cls) and not kit.full(id) and Book.open(id) and not _against(kit, id))
static func _against(kit: RefCounted, id: String) -> bool:       # things that would do nothing together
	for p in [["sixshields", "secondsword"], ["secondsword", "ricochet"], ["secondsword", "saw"], ["secondsword", "mirror"], ["secondsword", "ironjaw"], ["secondsword", "embered"], ["secondsword", "knell"], ["secondsword", "brace"], ["onearrow", "cheapstring"], ["onearrow", "quiver"], ["casket", "bread"], ["casket", "crumbs"], ["casket", "hollowleg"], ["toss", "winter"], ["allatonce", "weather"]]:
		if (p[0] == id and kit.has(p[1])) or (p[1] == id and kit.has(p[0])): return true
	return false

static func _one(from: Array, rng: RandomNumberGenerator, luck: float, had: Array) -> String:
	var can := from.filter(func(i): return not had.has(i))
	if can.is_empty(): return ""
	var r := _rare(rng, luck)
	for d in [0, -1, 1, -2, 2, -3, 3]:
		var l := can.filter(func(i): return Items.ALL[i].rare == r + d)
		if l: return l[rng.randi() % l.size()]
	return can[0]

static func weapon(kit: RefCounted, rng: RandomNumberGenerator, luck: float, had: Array) -> String:
	var r := _rare(rng, luck + 0.5); var f := Items.families(kit.cls)
	var used := had.map(func(h): return h.split(":")[1])
	var fresh := f.filter(func(w): return not used.has(w))
	if fresh: f = fresh
	var e: String = ["fire", "frost", "spark", "rot"][rng.randi() % 4] if r > 0 else "-"
	return "w:%s:%s:%d" % [f[rng.randi() % f.size()], e, r]

## kind: skill item weapon. Skills come from different slots when they can, and one of them fits a slot already begun, so that two may work together
static func cards(kind: String, kit: RefCounted, rng: RandomNumberGenerator, luck: float, count := 3) -> Array:
	var o := []; luck += kit.s("luck")
	if kind == "weapon":
		for i in count: o.append(weapon(kit, rng, luck, o))
	else:
		var all := pool(kit, kind)
		var begun: Array = kit.skills().map(func(i): return Items.ALL[i].slot)
		for i in count:
			var l := all.filter(func(x): return not o.has(x))
			if kind == "skill":
				var slots := o.map(func(x): return Items.ALL[x].slot)
				var other := l.filter(func(x): return not slots.has(Items.ALL[x].slot))
				if other: l = other
				if i == 0 and rng.randf() < 0.6:
					var more := l.filter(func(x): return begun.has(Items.ALL[x].slot))
					if more: l = more
			elif i < 2:                                               # two of the class, one for everybody
				var own := l.filter(func(x): return Items.ALL[x].has("for"))
				if own: l = own
			else:
				var any := l.filter(func(x): return not Items.ALL[x].has("for"))
				if any: l = any
			var id := _one(l, rng, luck, o)
			if id != "": o.append(id)
	return o.map(func(id): return Items.card(id))

## The merchant: three things and a bandage
static func goods(kit: RefCounted, rng: RandomNumberGenerator, floor_: int) -> Array:
	var o := cards("item", kit, rng, 1.0, 2) + cards("weapon", kit, rng, 1.0, 1) + cards("skill", kit, rng, 0.5, 1)
	for c in o: c.price = roundi(PRICE[c.rare] * (1.0 + 0.3 * floor_) * rng.randf_range(0.85, 1.15))
	o.append({"id": "!heal", "name": "Bandage", "text": "Dead people do not need this. Half your life.", "rare": 0, "kind": "deal", "slot": "", "price": roundi(HEAL_PRICE * (1.0 + 0.3 * floor_))})
	return o
## The shrine: it always wants something
static func deals(kit: RefCounted, rng: RandomNumberGenerator) -> Array:
	var o := [{"id": "!blood", "name": "Give Blood", "text": "A fifth of your life for something fine.", "rare": 2}, {"id": "!coin", "name": "Give Gold", "text": "All your gold. Healed, and a skill.", "rare": 1}, {"id": "!limb", "name": "Give It Back", "text": "Lose your newest thing for two others.", "rare": 1}, {"id": "!pray", "name": "Just Pray", "text": "It heals you a little. It is disappointed.", "rare": 0}]
	if kit.gold < 12: o = o.filter(func(d): return d.id != "!coin")
	if kit.ids.is_empty(): o = o.filter(func(d): return d.id != "!limb")
	while o.size() > 3: o.remove_at(rng.randi() % (o.size() - 1))
	for d in o: d.kind = "deal"; d.slot = ""
	return o
