extends RefCounted
## The run: a chain of rooms chosen door by door. Everything follows from (seed of the run, doors taken), so nothing else has to be sent.
##   chain(seed, path)   descriptions of all rooms so far, the last one is where the party is
##   offers(seed, path)  descriptions of the rooms behind doors 1, 2, 3 of the last one
##   sign(offer)         what one may know of it before: for the board over the door
## A description: {shape, seed, kind (start fight elite shrine merchant treasure encounter forge boss), event (which encounter, game/events/list.gd), step, floor, at (1..ROOMS on its floor, 0 the start), exits, lead (monster on the sign), waves [{kind: count}],
##   pay (skill item weapon gold life, "" nothing), luck 0..2 (how good), purse (gold on top), risk 0..3, dark (true: the sign says only "unknown"),
##   large (true: packs instead of waves), task ("packs roots key": what clears a large one)}

const Room := preload("res://world/room.gd")
const Table := preload("res://game/table.gd")
const Packs := preload("res://game/packs.gd")
const Events := preload("res://game/events/list.gd")
## A floor: large = scattered packs in a large place (game/packs.gd), small = a room with one or two waves, or something else for once, quiet = no fight, hard = an elite is among the doors, forge = the smith (game/events/forge.gd): whatever door one takes leads to him, boss
const COURSE := ["large", "small", "quiet", "large", "forge", "hard", "large", "forge", "boss"]
const ROOMS := 9                                               # COURSE.size(): per floor, the last one is the boss
const FLOORS := 3
## Mixes for fights: who leads, waves for one player, from which room on, how hard (0 easy, 1, 2 hard), how often. Every one wants another answer:
## crowds something wide, bats quick hands, imps attention, hounds a wall behind them, watchers a way to get near or cover, boulders a step aside, the dead soldiers something heavy or a way round their shield.
const MIXES := [
	{"lead": "slime", "waves": [{"slime": 3}, {"slime": 2, "slimelet": 3}, {"slime": 3}], "from": 1, "risk": 0, "w": 3},
	{"lead": "bats", "waves": [{"bats": 5}, {"bats": 4, "slime": 1}, {"bats": 6, "slimelet": 2}], "from": 1, "risk": 0, "w": 3},
	{"lead": "imp", "waves": [{"imp": 1, "slime": 2}, {"imp": 2, "slimelet": 2}, {"imp": 1, "slime": 2}], "from": 1, "risk": 0, "w": 2},
	{"lead": "hound", "waves": [{"hound": 1, "slimelet": 3}, {"hound": 2}, {"hound": 2, "slimelet": 2}], "from": 1, "risk": 1, "w": 3},
	{"lead": "slime", "waves": [{"slime": 4}, {"slime": 2, "bats": 4}, {"slime": 4, "slimelet": 2}], "from": 2, "risk": 1, "w": 2},
	{"lead": "watcher", "waves": [{"watcher": 1, "slime": 2}, {"watcher": 2, "slimelet": 2}, {"watcher": 1, "slime": 3}], "from": 2, "risk": 1, "w": 3},
	{"lead": "imp", "waves": [{"imp": 2, "bats": 3}, {"imp": 1, "hound": 2}, {"imp": 2, "slime": 2}], "from": 3, "risk": 1, "w": 2},
	{"lead": "bats", "waves": [{"bats": 6}, {"bats": 4, "watcher": 1}, {"bats": 5, "hound": 1}], "from": 3, "risk": 1, "w": 2},
	{"lead": "boulder", "waves": [{"boulder": 1, "slimelet": 4}, {"boulder": 1, "slime": 2}, {"boulder": 1, "bats": 4}], "from": 3, "risk": 1, "w": 3},
	{"lead": "hound", "waves": [{"hound": 3}, {"hound": 2, "watcher": 1}, {"hound": 3, "slimelet": 2}], "from": 3, "risk": 2, "w": 3},
	{"lead": "watcher", "waves": [{"watcher": 2, "slime": 2}, {"watcher": 2, "hound": 1}, {"watcher": 2, "bats": 5}], "from": 3, "risk": 2, "w": 3},
	{"lead": "boulder", "waves": [{"boulder": 1, "hound": 2}, {"boulder": 2, "slimelet": 3}, {"boulder": 1, "bats": 5, "imp": 1}], "from": 4, "risk": 2, "w": 3},
	{"lead": "slime", "waves": [{"slime": 5, "imp": 1}, {"slime": 3, "watcher": 1, "bats": 3}, {"slime": 5, "hound": 1}], "from": 4, "risk": 2, "w": 2},
	{"lead": "hollow", "waves": [{"hollow": 2}, {"hollow": 2, "slimelet": 2}, {"hollow": 2}], "from": 1, "risk": 0, "w": 5},
	{"lead": "hollow", "waves": [{"hollow": 2, "bats": 2}, {"hollow": 3}, {"hollow": 2, "slime": 1}], "from": 2, "risk": 1, "w": 4},
	{"lead": "hollow", "waves": [{"hollow": 2, "watcher": 1}, {"hollow": 2, "hound": 1}, {"hollow": 3, "bats": 2}], "from": 4, "risk": 2, "w": 4}]
## The second floor: nobody comes alone any more. Somebody holds you while somebody else shoots, runs or rolls
const SECOND := [
	{"lead": "hollow", "waves": [{"hollow": 2, "watcher": 1}, {"hollow": 2, "bats": 2}, {"hollow": 2, "watcher": 1}], "from": 1, "risk": 0, "w": 4},
	{"lead": "slime", "waves": [{"slime": 2, "watcher": 1}, {"slime": 2, "hound": 1}, {"slime": 3, "imp": 1}], "from": 1, "risk": 0, "w": 3},
	{"lead": "imp", "waves": [{"imp": 2, "hollow": 1}, {"imp": 2, "slime": 2}, {"imp": 1, "boulder": 1}], "from": 1, "risk": 0, "w": 3},
	{"lead": "bats", "waves": [{"bats": 5, "hollow": 1}, {"bats": 4, "watcher": 1}, {"bats": 5, "hound": 1}], "from": 1, "risk": 0, "w": 3},
	{"lead": "hound", "waves": [{"hound": 2, "bats": 2}, {"hound": 2, "hollow": 1}, {"hound": 2, "watcher": 1}], "from": 1, "risk": 1, "w": 4},
	{"lead": "boulder", "waves": [{"boulder": 1, "hollow": 2}, {"boulder": 1, "watcher": 1}, {"boulder": 1, "hound": 1}], "from": 1, "risk": 1, "w": 4},
	{"lead": "watcher", "waves": [{"watcher": 2, "hollow": 1}, {"watcher": 1, "hound": 2}, {"watcher": 2, "slime": 1}], "from": 2, "risk": 1, "w": 4},
	{"lead": "hound", "waves": [{"hound:armoured": 1, "bats": 3}, {"hound": 2, "watcher": 1}, {"hound": 3}], "from": 3, "risk": 2, "w": 3},
	{"lead": "hollow", "waves": [{"hollow:loud": 1, "watcher": 1}, {"hollow": 3, "bats": 2}, {"hollow": 2, "boulder": 1}], "from": 3, "risk": 2, "w": 4},
	{"lead": "boulder", "waves": [{"boulder": 2, "bats": 2}, {"boulder": 1, "hound": 2}, {"boulder": 1, "watcher": 2}], "from": 3, "risk": 2, "w": 3}]
## The third: his court. In an ordinary room stands one of those who had a room for himself above
const THIRD := [
	{"lead": "hollow", "waves": [{"hollow": 3, "watcher": 1}, {"hollow": 2, "hound": 1}, {"hollow": 2, "boulder": 1}], "from": 1, "risk": 0, "w": 4},
	{"lead": "hound", "waves": [{"hound": 2, "watcher": 1}, {"hound": 2, "hollow": 2}, {"hound": 3}], "from": 1, "risk": 0, "w": 3},
	{"lead": "bats", "waves": [{"bats": 6, "watcher": 1}, {"bats": 4, "boulder": 1}, {"bats": 5, "hollow": 2}], "from": 1, "risk": 0, "w": 3},
	{"lead": "watcher", "waves": [{"watcher": 2, "hound": 1}, {"watcher:armoured": 1, "hollow": 2}, {"watcher": 2, "boulder": 1}], "from": 1, "risk": 1, "w": 4},
	{"lead": "slime", "waves": [{"slime:splitting": 1, "watcher": 1}, {"slime": 3, "hound": 1}, {"slime": 4, "bats": 3}], "from": 2, "risk": 1, "w": 3},
	{"lead": "imp", "waves": [{"imp:thieving": 1, "hollow": 2}, {"imp": 2, "hound": 1}, {"imp": 2, "boulder": 1}], "from": 2, "risk": 1, "w": 3},
	{"lead": "clerk", "waves": [{"clerk": 1, "hollow": 1}, {"hollow": 3, "bats": 2}], "from": 2, "risk": 2, "w": 5},
	{"lead": "boulder", "waves": [{"boulder:splitting": 1, "bats": 3}, {"boulder": 2, "hollow": 1}, {"boulder": 1, "watcher": 2}], "from": 3, "risk": 2, "w": 4},
	{"lead": "hound", "waves": [{"hound:loud": 1, "watcher": 1}, {"hound": 3, "bats": 2}, {"hound": 2, "boulder": 1}], "from": 3, "risk": 2, "w": 3}]
## An elite: monster and its rule, and who is with it
const ELITES := [{"lead": "clerk", "waves": [{"clerk": 1, "slimelet": 3}, {"slime": 2, "bats": 3}]}, {"lead": "hound", "waves": [{"hound:splitting": 1, "slimelet": 3}, {"hound": 2}]}, {"lead": "slime", "waves": [{"slime:armoured": 1, "bats": 4}, {"slime": 3, "imp": 1}]},
	{"lead": "watcher", "waves": [{"watcher:loud": 1, "slime": 2}, {"watcher": 1, "hound": 1}]}, {"lead": "imp", "waves": [{"imp:thieving": 1, "slime": 2}, {"imp": 2, "bats": 3}]}, {"lead": "boulder", "waves": [{"boulder:splitting": 1, "slimelet": 2}, {"slime": 3}]},
	{"lead": "slime", "waves": [{"slime:loud": 1, "slime": 2}, {"bats": 5}]}, {"lead": "hound", "waves": [{"hound:armoured": 1, "bats": 3}, {"hound": 1, "slime": 2}]},
	{"lead": "hollow", "waves": [{"hollow:loud": 1, "hollow": 2}, {"hollow": 3}]}, {"lead": "clerk", "waves": [{"clerk": 1, "hollow": 1}, {"hollow": 2, "slimelet": 2}]}]
const ELITES_2 := [{"lead": "clerk", "waves": [{"clerk": 1, "watcher": 1}, {"hollow": 3}]}, {"lead": "hound", "waves": [{"hound:splitting": 1, "hound": 1}, {"hound": 2, "bats": 3}]}, {"lead": "watcher", "waves": [{"watcher:armoured": 1, "hollow": 2}, {"watcher": 1, "hound": 1}]},
	{"lead": "boulder", "waves": [{"boulder:armoured": 1, "bats": 3}, {"boulder": 1, "hollow": 1}]}, {"lead": "hollow", "waves": [{"hollow:loud": 1, "hollow:armoured": 1}, {"hollow": 2, "watcher": 1}]}, {"lead": "imp", "waves": [{"imp:thieving": 1, "imp:splitting": 1}, {"imp": 2, "hound": 1}]}]
const ELITES_3 := [{"lead": "clerk", "waves": [{"clerk": 1, "hound:armoured": 1}, {"hollow": 3, "bats": 2}]}, {"lead": "watcher", "waves": [{"watcher:loud": 1, "watcher:armoured": 1}, {"hound": 3}]}, {"lead": "boulder", "waves": [{"boulder:splitting": 1, "watcher": 1}, {"clerk": 1}]},
	{"lead": "hollow", "waves": [{"hollow:armoured": 1, "hollow:splitting": 1, "watcher": 1}, {"clerk": 1}]}, {"lead": "clerk", "waves": [{"clerk": 1, "bats": 3}, {"clerk": 1, "hollow": 1}]}]
## What jumps out when somebody opens the chest of some treasure rooms
const AMBUSH := [{"slime": 3, "slimelet": 3}, {"bats": 7}, {"imp": 3, "slimelet": 3}, {"hound": 2, "bats": 3}, {"hollow": 3}]

static var _known := {}

static func chain(seed_: int, path: Array) -> Array:
	var key := str(seed_, path)
	if _known.has(key): return _known[key]
	if _known.size() > 80: _known.clear()
	var o: Array
	if path.is_empty(): o = [{"shape": "start", "seed": hash([seed_, "start"]), "kind": "start", "step": 0, "floor": 0, "at": 0, "exits": 3, "lead": "", "waves": [], "pay": "", "luck": 0, "purse": 0, "risk": 0, "dark": false}]
	else:
		var before := path.slice(0, -1); var all := offers(seed_, before)
		o = chain(seed_, before).duplicate(); o.append(all[clampi(int(path[-1]) - 1, 0, all.size() - 1)])
	_known[key] = o
	return o

static func offers(seed_: int, path: Array) -> Array:
	var past := chain(seed_, path); var here: Dictionary = past[-1]; var step: int = here.step + 1
	if step > ROOMS * FLOORS: return []
	var rng := RandomNumberGenerator.new(); rng.seed = hash([seed_, path, "doors"])
	var at := (step - 1) % ROOMS + 1; var floor_ := (step - 1) / ROOMS
	var o := []; var n: int = here.exits
	var used := past.slice(-6).map(func(p): return p.shape)
	var since := func(k: String) -> int:                              # rooms since one like that was chosen on this floor
		for i in range(past.size() - 1, -1, -1): if past[i].kind == k and past[i].floor == floor_: return past.size() - i
		return 99
	var kinds := []; var sort: String = COURSE[at - 1]
	var quiet: bool = not here.kind in ["fight", "elite", "start", "boss"]                    # two rooms without a fight never follow each other
	if sort == "quiet" and quiet: sort = "small"
	match sort:
		"boss": for i in n: kinds.append("boss")
		"forge": for i in n: kinds.append("forge")
		"quiet":
			var other := ["shrine", "merchant", "treasure"]; if not Events.left(past).is_empty(): other.append("encounter")
			_shuffle(rng, other); other.sort_custom(func(a, b): return since.call(a) > since.call(b) and a != b)      # what one has not had yet
			if other.has("encounter"): other.erase("encounter"); other.push_front("encounter")      # the first quiet step of a floor always has one, while there are any
			kinds = other.slice(0, n); while kinds.size() < n: kinds.append(other[0])
			_shuffle(rng, kinds)
		"hard": kinds = ["elite", "fight" if floor_ == 0 else "elite", "treasure" if not quiet and since.call("treasure") > 4 and rng.randf() < 0.3 else "fight"].slice(0, n); _shuffle(rng, kinds)
		"small": kinds = ["fight", "elite" if floor_ > 0 else "fight", ("treasure" if Events.left(past).is_empty() else "encounter") if not quiet and rng.randf() < 0.35 else "fight"].slice(-n); _shuffle(rng, kinds)
		_: for i in n: kinds.append("fight")
	# what they pay: never twice the same, and always something that makes one stronger
	var pays := ["skill", "item", "weapon", "life", "gold"]; _shuffle(rng, pays)
	if at == 1: pays = ["skill", "item", "weapon"]; _shuffle(rng, pays)
	elif pays.slice(0, n).all(func(p): return p in ["life", "gold"]): pays.reverse()
	var risks := [0, 1, 2]; _shuffle(rng, risks); if at == 1: risks = [0, 0, 1]
	var leads := []; var met := []
	for i in kinds.size():
		var k: String = kinds[i]; var event := Events.pick(rng, past, met) if k == "encounter" else ""; if k == "encounter" and event == "": k = "shrine"
		if event != "": met.append(event)
		var shapes: Array = Events.SHAPES[event].duplicate() if event != "" else Room.shapes_for(k)
		if k in ["fight", "elite"]: var fit := shapes.filter(func(s): return Packs.large(s) == (sort == "large")); if fit: shapes = fit
		_shuffle(rng, shapes)
		var fresh := shapes.filter(func(s): return not used.has(s))
		var s: String = (fresh if fresh else shapes)[0]; used.append(s)
		var d := {"shape": s, "seed": rng.randi(), "kind": k, "step": step, "floor": floor_, "at": at, "lead": "", "waves": [], "pay": pays[i % pays.size()], "luck": 0, "purse": 0, "risk": 0, "dark": false}
		d.exits = Room.doors_of(s) if at < ROOMS - 1 else 1; d.large = k == "fight" and Packs.large(s)
		match k:
			"fight":
				var m := _mix(rng, [MIXES, SECOND, THIRD][floor_], at, risks[i % 3], leads); leads.append(m.lead); d.lead = m.lead; d.waves = m.waves.duplicate(true); d.risk = m.risk; d.luck = m.risk; d.purse = [4, 8, 14][m.risk]
				if m.risk == 0 and d.pay in ["skill", "item"] and at > 1: d.purse = 0
				d.waves = d.waves.slice(0, 2)
				if d.large: d.waves = []; d.purse += 6; d.luck = mini(2, d.luck + int(at > 1)); d.task = "packs" if at == 1 else ["roots", "key"][(hash([seed_, floor_]) + int(at > 4) + i) % 2]
			"elite": var l: Array = [ELITES, ELITES_2, ELITES_3][floor_]; var e: Dictionary = l[rng.randi() % l.size()]; d.lead = e.lead; d.waves = e.waves; d.pay = ["item", "skill"][rng.randi() % 2]; d.luck = 2; d.purse = 20; d.risk = 3
			"boss": d.lead = "it"; d.waves = [{"it": 1}]; d.pay = "item"; d.luck = 3; d.purse = 60; d.risk = 3
			"shrine", "merchant": d.pay = ""
			"forge": d.pay = ""; d.event = "forge"; d.visit = floor_ * 2 + int(at > 5)      # which time one comes to him
			"encounter": d.event = event; d.mood = Events.MOOD[event]; d.pay = Events.PAY[event]; d.luck = 2; d.purse = 12
			"treasure": d.pay = ["item", "weapon"][rng.randi() % 2]; d.luck = 1; if rng.randf() < 0.6: d.ambush = AMBUSH[rng.randi() % AMBUSH.size()]
		if at > 1 and at < ROOMS - 1 and k in ["fight", "treasure", "shrine"] and rng.randf() < 0.16 and not o.any(func(x): return x.dark): d.dark = true; d.luck = mini(2, d.luck + 1)       # better, if one dares
		if floor_ > 0 and d.pay != "": d.luck = mini(3, d.luck + 1)                        # deeper down lies what is worth the way
		o.append(d)
	return o

static func sign(d: Dictionary) -> Dictionary:
	if d.kind == "encounter": var e := d.duplicate(); e.erase("event"); e.erase("mood"); e.pay = ""; e.luck = 0; e.purse = 0; e.shape = ""; return e      # only an eye on the glass
	if not d.dark: return d
	var s := d.duplicate(); s.kind = "unknown"; s.lead = "unknown"; s.pay = "?"; s.risk = 1; s.waves = []
	return s

static func _mix(rng: RandomNumberGenerator, all: Array, at: int, risk: int, leads: Array) -> Dictionary:
	var can := all.filter(func(m): return m.from <= at)
	for want in [func(m): return m.risk == risk and not leads.has(m.lead), func(m): return absi(m.risk - risk) == 1 and not leads.has(m.lead), func(m): return not leads.has(m.lead)]:
		var l := can.filter(want)
		if l: can = l; break
	var sum := 0
	for m in can: sum += m.w
	var x := rng.randi_range(1, sum)
	for m in can:
		x -= m.w
		if x <= 0: return m
	return can[0]

static func _shuffle(rng: RandomNumberGenerator, a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i); var t = a[i]; a[i] = a[j]; a[j] = t
