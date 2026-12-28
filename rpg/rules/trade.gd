extends RefCounted
## What things cost. Two laws keep it honest, whatever skill or star comes later: nobody ever sells for more than SELL_MOST of the worth, nobody ever buys for less than BUY_LEAST of it, and what one makes is worth less than what goes into it.
## A merchant has a purse: when it is empty he takes nothing more until the next day of the story (rules.day). His table follows from seed, day and who he is: leaving and coming back changes nothing.
const Files := preload("res://core/files.gd")
const Gear := preload("res://game/gear.gd")
const Craft := preload("res://rules/craft.gd")
const SELL := 0.30
const SELL_MOST := 0.45
const BUY := 1.25
const BUY_LEAST := 1.0
const TEMPERED := 6.0                                           # worth more for each iron that went into it: less than the iron costs
const PURSE := [110, 160]                                       # what he can pay in a day of the story; a smith more
const FRIEND := 0.10                                            # so much cheaper for somebody he likes
const SOLD := 0.035                                             # what a piece of gold teaches when one sells what one has FOUND
static func worth(e: Dictionary) -> float:                      # an entry of the bag; 0 = nobody wants it (things of the story)
	if Gear.is_gear(e.id):
		var v: float = Gear.price(e.id, Gear.level(e.id)); for i in int(e.get("t", 0)): v += TEMPERED * Craft.STEPS[i].iron
		return v
	return float(Craft.thing(e.id).get("price", 0))
static func buys_at(craft: int, friend := false) -> float: return maxf(BUY_LEAST, BUY - 0.006 * (craft - 5) - (FRIEND if friend else 0.0))
static func sells_at(craft: int) -> float: return minf(SELL_MOST, SELL + 0.0035 * (craft - 5))
static func price(e: Dictionary, craft: int, friend := false) -> int: return ceili(worth(e) * buys_at(craft, friend))                 # what he asks
static func offer(e: Dictionary, craft: int) -> int: return floori(worth(e) * sells_at(craft))                 # what he gives

## A merchant's lines are written in story/items.json: shops {josse, hesper}: sells [ids and "gear:n"], buys "all" or gear only. What he has besides (iron, stuff to brew with) is mine
static func shops() -> Dictionary: return Files.json("story/items.json").get("shops", {})
static func smith(who: String) -> bool: return shops().get(who, {}).get("buys", "all") != "all"
## [{key, id, n, price}] today. What was bought from him today is gone
static func stock(r: RefCounted, who: String, level: int) -> Array:
	var g := RandomNumberGenerator.new(); g.seed = hash([r.seed_, who, r.day]); var o := []; var had := []; var Loot: GDScript = load("res://rules/loot.gd"); var i_ := 0
	for x in shops().get(who, {}).get("sells", []):
		if str(x).begins_with("gear:"): var id: String = Loot.gear(g, level, 0.4, "", "", "weapon" if i_ % 2 == 0 else "", had, int(x)); i_ += 1; had.append(id); o.append({"id": id, "n": 1})
		else: o.append({"id": x, "n": 3})
	if smith(who): o.append({"id": "iron", "n": 6})
	else:
		var rare := ["still", "again", "knock"]; o.append({"id": rare[g.randi() % 3], "n": 1})
		for id in ["moss", "milk", "feather", "wax", "salt", "tooth"]: if g.randf() < 0.75: o.append({"id": id, "n": g.randi_range(1, 4)})
	if r.hook("under"):                                           # Under the Counter: one thing far too good for the place, and the odd flask
		o.append({"id": Loot.gear(g, level + 4, 2.6, "", "", "weapon" if smith(who) else "", had, 3), "n": 1, "under": true})
		if not smith(who): for x in ["still", "again", "knock"]: o.append({"id": x, "n": 1, "under": true})
	var gone: Dictionary = r.shop(who).gone
	for i in o.size(): o[i].key = str(i); o[i].n -= int(gone.get(str(i), 0)); o[i].price = price(o[i], r.skill("craft"), r.friends.has(who))
	return o.filter(func(x): return x.n > 0)
static func buy(r: RefCounted, who: String, level: int, key: String) -> String:
	for x in stock(r, who, level):
		if x.key != key: continue
		if r.gold < x.price: return "You cannot pay for it"
		if r.room_for(x.id) < 1: return "You cannot carry more of it"
		var s: Dictionary = r.shop(who); r.gold -= x.price; s.purse += x.price; s.gone[key] = int(s.gone.get(key, 0)) + 1; r.give(x.id, 1, {"b": 1}); return ""
	return "He has none"
static func sell(r: RefCounted, who: String, u: int) -> String:
	var e: Dictionary = r.entry(u); if e.is_empty(): return "You have none"
	if smith(who) and not Gear.is_gear(e.id) and e.id != "iron": return "Not in this shop"
	var x := offer(e, r.skill("craft")); if x < 1: return "Nobody wants that"
	if r.worn_at(u) != "": return "You are wearing it"
	var s: Dictionary = r.shop(who); if s.purse < x: return "He cannot pay for it today"
	var found := int(e.get("b", 0)) < int(e.get("n", 1)); r.drop(u, 1); s.purse -= x; r.gold += x
	if found: r.used("craft", x * SOLD)                              # bought and sold again teaches nothing
	return ""
