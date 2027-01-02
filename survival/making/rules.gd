extends RefCounted
## What becomes of things when hands work on them: numbers in, numbers out, nothing of the world touched (tests/making: making/rules_test.gd). Stacks as in play/pockets.gd [kind, n, wear, rots]; in bags on the line [number, n, wear, rots].
##   put(bag, holds, stack, most, clock, slow, place) -> [bag, what had no place]      take(bag, i, n, clock, slow) -> [bag, stack or null]
##   cook(three, data) -> dish      secs(dish)      guess(three, data) -> [[dish, chance], ...] what it can still become, the likeliest first
##   grow(seed, muck, def) -> seconds      crop(seed, def) -> pieces      spoil(rots, clock, slow) / back(...) how long food keeps in there
##   can(recipe, pockets, bench) -> "" "missing" "bench"      needs for mending: mend(stack, data) -> {} or {item: n}      whole(stack, data) after it
const SLOW := 0.8                                               # a chest: food in it grows old at this speed (day.json meters.rot_food_speed_in_chest)
static func spoil(rots: float, clock: float, slow := SLOW) -> float: return clock + (rots - clock) / slow if rots > clock else rots
static func back(rots: float, clock: float, slow := SLOW) -> float: return clock + (rots - clock) * slow if rots > clock else rots
## place -1: to its like first, then the first free one
static func put(bag: Array, holds: int, s: Array, most: int, clock: float, slow := SLOW, place := -1) -> Array:
	var b: Array = bag.duplicate(true); var n: int = s[1]; var rots: float = spoil(s[3], clock, slow) if s[3] > 0.0 else 0.0
	while b.size() < holds: b.append(null)
	var order: Array = range(b.size()); if place >= 0 and place < b.size(): order.erase(place); order.push_front(place)
	for i: int in order:
		var q: Variant = b[i]; if n <= 0 or not (q is Array) or q.size() != 4 or q[0] != s[0] or q[1] >= most or absf(q[2] - s[2]) >= 0.5: continue
		var k := mini(n, most - int(q[1])); q[3] = (q[3] * q[1] + rots * k) / (q[1] + k) if rots > 0.0 else q[3]; q[1] += k; n -= k
	for i: int in order:
		if n > 0 and b[i] == null: var k := mini(n, most); b[i] = [s[0], k, s[2], rots]; n -= k
	while b and b[-1] == null: b.pop_back()
	return [b, [s[0], n, s[2], s[3]] if n > 0 else null]
static func take(bag: Array, i: int, n: int, clock: float, slow := SLOW) -> Array:
	if i < 0 or i >= bag.size() or not (bag[i] is Array) or bag[i].size() != 4 or n < 1: return [bag, null]
	var b: Array = bag.duplicate(true); var q: Array = b[i]; var k := mini(n, int(q[1])); var o := [q[0], k, q[2], back(q[3], clock, slow) if q[3] > 0.0 else 0.0]; q[1] -= k
	if q[1] <= 0: b[i] = null
	while b and b[-1] == null: b.pop_back()
	return [b, o]
static func cook(three: Array, data: RefCounted) -> String: return data.dish(three)
## With what is in the pot and one or two places still open: every thing the cook could add (only what he carries), counted
static func guess(three: Array, data: RefCounted, have: Array = []) -> Array:
	if three.is_empty(): return []
	if three.size() >= 3: return [[data.dish(three), 1.0]]
	var sum := {}; var all := 0; var l: Array = have if have else three
	for a: String in l:
		if three.size() == 2: var d: String = data.dish(three + [a]); sum[d] = sum.get(d, 0) + 1; all += 1
		else: for b: String in l: var d: String = data.dish(three + [a, b]); sum[d] = sum.get(d, 0) + 1; all += 1
	var o := []; for d: String in sum: o.append([d, float(sum[d]) / all])
	o.sort_custom(func(x: Array, y: Array) -> bool: return x[1] > y[1] if x[1] != y[1] else int(data.item(x[0]).get("rank", 0)) > int(data.item(y[0]).get("rank", 0))); return o
static func grow(seed_: String, muck: int, def: Dictionary) -> float: var g: Dictionary = def.get("grows_", def.get("grows", {})); return float(g[seed_][0]) * (1.0 if muck > 0 else float(def.muck.without)) if g.has(seed_) else 0.0
static func crop(seed_: String, def: Dictionary) -> int: return int(def.get("grows_", def.get("grows", {})).get(seed_, [0, 0])[1])
static func can(r: Dictionary, pockets: RefCounted, bench: bool) -> String: return "bench" if not bench else "" if pockets.has(r.needs) else "missing"
## On a bench a worn thing gets "gives" of its life back for half of its first material (at least one); what nobody can make costs a hide and a cord
static func mend(s: Variant, data: RefCounted) -> Dictionary:
	if s == null or s[2] <= 0.0 or not data.arms.has("mend"): return {}
	var i: Dictionary = data.item(s[0]); var full := whole(s[0], data); if full <= 0.0 or s[2] > full * 0.9 or i.has("burn_time") or int(i.get("stack", 1)) > 1: return {}
	for r: Dictionary in data.recipes: if r.makes == s[0]: var k: String = r.needs.keys()[0]; return {k: maxi(1, int(r.needs[k]) / 2)}
	return {"hide": 1, "cord": 1}
static func whole(k: String, data: RefCounted) -> float: var i: Dictionary = data.item(k); return float(i.get("uses", i.get("lasts_harm", 0.0)))
static func mended(s: Array, data: RefCounted) -> Array: var f := whole(s[0], data); return [s[0], s[1], minf(f, s[2] + f * float(data.arms.mend.get("gives", 0.6))), s[3]]
