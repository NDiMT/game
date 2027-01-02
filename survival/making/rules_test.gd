extends SceneTree
## tools/gd.sh 50 -s making/rules_test.gd     chests, cooking, the bed, wear: nothing is lost, nothing comes from nowhere, food does not get younger
const Rules := preload("res://making/rules.gd")
const Pockets := preload("res://play/pockets.gd")
var D: RefCounted = load("res://core/data.gd").new()
var bad := 0
func say(ok: bool, t: String) -> void:
	if not ok: bad += 1
	print("ok  " if ok else "BAD ", t)
func n_of(b: Array) -> Dictionary:
	var o := {}; for q: Variant in b: if q: o[q[0]] = o.get(q[0], 0) + q[1]
	return o
func _init() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 7; var bag := []; var hand := {}; var kinds := ["grass", "berries", "log", "axe", "meat", "flint"]; var fine := true; var out := {}
	for i in 4000:
		if r.randf() < 0.55:
			var k: String = kinds[r.randi() % 6]; var m: int = int(D.item(k).get("stack", 1)); var n := r.randi_range(1, m); var s := [D.no(k), n, 30.0 if k == "axe" else 0.0, 1000.0 if k in ["berries", "meat"] else 0.0]
			var q := Rules.put(bag, 12, s, m, 500.0, Rules.SLOW, r.randi_range(-1, 12)); bag = q[0]; hand[s[0]] = hand.get(s[0], 0) + n - (q[1][1] if q[1] else 0)
		else: var q := Rules.take(bag, r.randi_range(-1, 13), r.randi_range(1, 30), 500.0); bag = q[0]; if q[1]: hand[q[1][0]] -= q[1][1]; if q[1][3] > 1000.01: fine = false
		if bag.size() > 12 or n_of(bag).keys().any(func(k: int) -> bool: return n_of(bag)[k] != hand.get(k, 0)) or bag.any(func(q: Variant) -> bool: return q != null and q[1] > int(D.item(D.kind(q[0])).get("stack", 1))): fine = false; break
	say(fine, "4000 times in and out of a chest: nothing lost, nothing made, never more than fits, food not younger")
	say(absf(Rules.back(Rules.spoil(900.0, 500.0), 500.0) - 900.0) < 0.01 and Rules.spoil(900.0, 500.0) > 900.0, "a chest keeps food longer, going in and out at once wins nothing")
	var raw: Array = D.items.keys().filter(func(k: String) -> bool: return D.item(k).has("pot")); var seen := {}; var worst := 0
	for a: String in raw: for b: String in raw: for c: String in raw: var d := Rules.cook([a, b, c], D); seen[d] = seen.get(d, 0) + 1; if d != Rules.cook([c, a, b], D): worst += 1
	say(worst == 0, "the order in the pot does not matter"); say(seen.size() == D.dishes.size(), "every dish can be cooked: %s" % [seen])
	var g := Rules.guess(["berries", "berries"], D, ["nut", "petals", "berries"]); say(g[0][0] in ["jam", "midnight_cake"] and Rules.guess(["berries", "nut", "petals"], D)[0][0] == "midnight_cake", "the guess: %s" % [g]); say(Rules.guess([], D).is_empty(), "an empty pot guesses nothing")
	var bed: Dictionary = D.thing("farm_bed"); say(Rules.grow("berries", 0, bed) == 2.0 * Rules.grow("berries", 2, bed) and Rules.grow("axe", 1, bed) == 0.0 and Rules.crop("root", bed) == 3, "a bed: muck halves the time, axes do not grow")
	var ax := ["axe", 1, 10.0, 0.0]; var m := Rules.mend(ax, D); var q2 := Rules.mended(ax, D); say(m.size() > 0 and q2[2] > 10.0 and q2[2] <= Rules.whole("axe", D), "an axe is mended for %s: %s" % [m, q2]); say(Rules.mend(["axe", 1, 99.0, 0.0], D).is_empty() and Rules.mend(["torch", 1, 5.0, 0.0], D).is_empty() and Rules.mend(["grass", 5, 0.0, 0.0], D).is_empty(), "what is whole, burns or does not wear is not mended")
	var dear := true; for x: Dictionary in D.recipes: if not D.item(x.makes).is_empty(): var c := Rules.mend([x.makes, 1, 1.0, 0.0], D); for k: String in c: if c[k] > int(x.needs.get(k, 99)): dear = false
	say(dear, "mending never costs more than making")
	var P: RefCounted = Pockets.new(D, 12); P.add(["twigs", 2, 0.0, 0.0]); say(Rules.can(D.recipe("axe"), P, true) == "missing" and Rules.can(D.recipe("spear"), P, false) == "bench", "what is missing is said"); P.add(["flint", 1, 0.0, 0.0]); say(Rules.can(D.recipe("axe"), P, true) == "", "and when it is there, it can be made")
	print("RULES bad ", bad); quit(1 if bad else 0)
