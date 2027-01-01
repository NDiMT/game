extends RefCounted
## What somebody carries: stacks [kind, n, wear (uses or seconds left; 0 it does not wear), rots (clock when it is muck; 0 never)]. Also what lies in a chest or a lost bag.
##   add(stack) -> what did not fit    take(kind, n) -> stacks    count(kind)    has(needs) -> bool    at(i) set_(i, stack or null)    swap(i, j)    move between two: a.add(b.cut(i, n))
##   worn: SLOTS -> stack or null (data/arms.json); on(w) -> item or ""       size   places: the first own() are pockets, what comes after is in the pack        changed: bumped by everything, for the face        weight()
signal news(kind: String, n: int)                               # something new came in
var data: RefCounted
var base := 12
var slots: Array = []
const SLOTS := ["hand", "off", "head", "body", "hands", "feet", "pack"]    # order = on the line and in saves
var worn := {"hand": null, "off": null, "head": null, "body": null, "hands": null, "feet": null, "pack": null}
var changed := 0
func _init(d: RefCounted, n := 12) -> void: data = d; base = n; slots.resize(n)
func on(w: String) -> String: return worn[w][0] if worn[w] else ""
func own() -> int: return base + int(data.item(on("body")).get("more_slots", 0))
func size() -> int: return own() + int(data.item(on("pack")).get("more_slots", 0))
func weight(times := 1.0, from := 999.0) -> float:               # times: heavy things (from that weight on) weigh so much more
	var n := 0.0; for s: Variant in all(): var w: float = data.load_of(s[0]) * s[1]; n += w * (times if data.load_of(s[0]) >= from else 1.0)
	return n
func fit() -> Array:                                            # the places follow the bag; -> what has no place any more
	var o := []; changed += 1
	while slots.size() < size(): slots.append(null)
	while slots.size() > size(): var q: Variant = slots.pop_back(); if q: var r: Variant = add(q); if r: o.append(r)
	return o
func fresh(kind: String, n: int, clock: float) -> Array: var i: Dictionary = data.item(kind); return [kind, n, float(i.get("uses", i.get("burn_time", i.get("lasts_harm", 0)))) if int(i.get("stack", 1)) == 1 or i.has("uses") else 0.0, clock + float(i.rot) if i.has("rot") else 0.0]
func most(kind: String) -> int: return int(data.item(kind).get("stack", 1))
func add(q: Array) -> Variant:
	var n: int = q[1]; changed += 1
	for s: Variant in slots: if s and s[0] == q[0] and s[1] < most(q[0]) and n > 0 and absf(s[2] - q[2]) < 0.5: var k := mini(n, most(q[0]) - s[1]); s[3] = (s[3] * s[1] + q[3] * k) / (s[1] + k); s[1] += k; n -= k
	for i in slots.size(): if slots[i] == null and n > 0: var k := mini(n, most(q[0])); slots[i] = [q[0], k, q[2], q[3]]; n -= k
	if n < q[1]: news.emit(q[0], q[1] - n)
	return [q[0], n, q[2], q[3]] if n > 0 else null
func room(kind: String) -> bool: return slots.any(func(s: Variant) -> bool: return s == null or (s[0] == kind and s[1] < most(kind)))
func count(kind: String) -> int:
	var n := 0
	for s: Variant in slots: if s and s[0] == kind: n += s[1]
	return n
func has(needs: Dictionary) -> bool: return needs.keys().all(func(k: String) -> bool: return count(k) >= int(needs[k]))
func take(kind: String, n: int) -> Array:                       # the oldest first
	var o := []; changed += 1; var l := range(slots.size()).filter(func(i: int) -> bool: return slots[i] and slots[i][0] == kind); l.sort_custom(func(a: int, b: int) -> bool: return slots[a][3] < slots[b][3])
	for i: int in l: if n > 0: var k := mini(n, slots[i][1]); o.append([kind, k, slots[i][2], slots[i][3]]); slots[i][1] -= k; n -= k; if slots[i][1] <= 0: slots[i] = null
	return o
func cut(i: int, n := 999) -> Variant:
	if i < 0 or i >= slots.size() or slots[i] == null: return null
	changed += 1; var s: Array = slots[i]; var k := mini(n, s[1]); var o := [s[0], k, s[2], s[3]]; s[1] -= k; if s[1] <= 0: slots[i] = null
	return o
func swap(i: int, j: int) -> void: var a: Variant = slots[i]; slots[i] = slots[j]; slots[j] = a; changed += 1
func put_on(i: int) -> bool:                                    # the thing in place i goes where it belongs, what was there comes back to i
	var s: Variant = slots[i] if i < slots.size() else null; if s == null: return false
	var w: String = data.item(s[0]).get("slot", ""); if w == "": return false
	slots[i] = worn[w]; worn[w] = s; changed += 1
	var two: String = "off" if w == "hand" and data.item(s[0]).get("two", false) else "hand" if w == "off" and data.item(on("hand")).get("two", false) else ""      # both hands full: the other one is emptied
	if two != "" and worn[two]:
		if slots[i] == null: slots[i] = worn[two]; worn[two] = null
		elif add(worn[two]) == null: worn[two] = null
		else: var back: Variant = worn[w]; worn[w] = slots[i]; slots[i] = back; return false
	return true
## The pack comes off with all that is in it -> [stack of the pack, its stacks], or []
func off_pack() -> Array:
	if worn.pack == null: return []
	var s: Array = worn.pack; var l: Array = slots.slice(own()); slots.resize(own()); worn.pack = null; changed += 1; return [s, l]
func on_pack(s: Array, l: Array) -> Array:                      # -> what had no place
	worn.pack = s; fit(); var o := []; var at := own()
	for q: Variant in l:
		if q == null: continue
		if at < slots.size(): slots[at] = q; at += 1
		else: o.append(q)
	changed += 1; return o
func take_off(w: String) -> Variant: var s: Variant = worn[w]; worn[w] = null; changed += 1; return s
func hand() -> String: return worn.hand[0] if worn.hand else ""
func wear(w: String, by: float) -> bool:                        # true: it has just broken
	var s: Variant = worn[w]; if s == null or s[2] <= 0.0: return false
	s[2] -= by; changed += 1; if s[2] > 0.0: return false
	worn[w] = null; return true
func rot(clock: float) -> int:                                  # what is past its time turns to muck -> how many stacks did
	var n := 0
	for i in slots.size(): if slots[i] and slots[i][3] > 0.0 and slots[i][3] <= clock: slots[i] = ["muck", slots[i][1], 0.0, 0.0]; n += 1; changed += 1
	return n
func all() -> Array: return slots.filter(func(s: Variant) -> bool: return s != null) + worn.values().filter(func(s: Variant) -> bool: return s != null)
func empty() -> void: for i in slots.size(): slots[i] = null
## For saves and the line: numbers instead of names
func write() -> Array: return [slots.map(_w), SLOTS.map(func(w: String) -> Variant: return _w(worn[w]))]
func _w(s: Variant) -> Variant: return [data.no(s[0]), s[1], s[2], s[3]] if s else null
func _r(s: Variant) -> Variant: return [data.kind(s[0]), maxi(1, int(s[1])), float(s[2]), float(s[3])] if s is Array and s.size() == 4 and s[0] is int and data.items.has(data.kind(s[0])) else null
func read(x: Variant) -> void:
	if not x is Array or x.size() != 2 or not x[0] is Array or not x[1] is Array: return
	for i in mini(SLOTS.size(), x[1].size()): worn[SLOTS[i]] = _r(x[1][i])
	slots = x[0].map(_r); fit()
