extends RefCounted
## What stays when a run is over: teeth brought home, what they opened, what one has seen. One small file on this machine.
## Teeth open the next thing by themselves, in one order for everybody; nothing has to be bought. The more is open, the wider the choice, not the stronger the hero.
const Items := preload("res://game/items.gd")
const FILE := "user://book.json"
static var on := true                                          # tests switch it off: nothing is read or written
static var _b := {}

static func _read() -> Dictionary:
	if _b.is_empty():
		_b = {"teeth": 0, "seen": [], "start": {}, "runs": 0, "won": 0}
		if on and FileAccess.file_exists(FILE):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
			if d is Dictionary: _b.merge(d, true)
	return _b
static func _write() -> void:
	if not on: return
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(_b))

static func teeth() -> int: return int(_read().teeth)
static func open(id: String) -> bool:                            # may it turn up?
	var i: Dictionary = Items.ALL.get(id, Items.WEAPONS.get(id, {}))
	return int(i.get("lock", 0)) <= teeth()
static func locked() -> Array:                                   # [[teeth needed, id], ...] in order
	var o := []
	for l in [Items.ALL, Items.WEAPONS]: for id in l: if l[id].has("lock"): o.append([int(l[id].lock), id])
	o.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	return o
static func home(more: int, won: bool) -> Array:                 # a run is over: returns the ids that have just come open
	var was := teeth(); _read().teeth = was + more; _b.runs = int(_b.runs) + 1; _b.won = int(_b.won) + int(won); _write()
	return locked().filter(func(l): return l[0] > was and l[0] <= was + more).map(func(l): return l[1])
static func key(id: String) -> String: return id.split(":")[1] if id.begins_with("w:") else "a:" + ":".join(id.split(":").slice(1, 3)) if id.begins_with("a:") else id      # a family, "a:<slot>:<set>", or the id itself: what the book remembers
static func see(id: String) -> bool:                             # true the first time
	var k := key(id)
	if _read().seen.has(k): return false
	_b.seen.append(k); _write()
	return true
static func seen(id: String) -> bool: return _read().seen.has(key(id))
static func start(cls: String) -> String:                        # the weapon this class begins with
	var w: String = _read().start.get(cls, Items.FIRST[cls])
	return w if Items.WEAPONS.has(w) and open(w) else Items.FIRST[cls]
static func next_start(cls: String) -> String:                   # the next one that is open
	var f := Items.families(cls).filter(func(w): return open(w)); var w: String = f[(f.find(start(cls)) + 1) % f.size()]
	_read().start[cls] = w; _write()
	return w
