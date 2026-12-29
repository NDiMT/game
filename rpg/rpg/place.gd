extends RefCounted
## A hand-made place. story/places.json says WHAT is there (exits, things, chests, packs: story/FORMAT.md "Places"), places/<name>.gd says WHERE and how it looks: `const PLACE := {...}` and, if it wants, functions of its own.
## This reads both, puts the map among the shapes of world/room.gd and answers questions about it. x, y are inner tiles of the map (1.5 m; 0,0 the first one inside the border, fractions allowed); degrees: 0 looks up the map (north), 90 to the right.
##
##   "map"     rows "floor   things", drawn as in world/shapes.txt (both columns with the border; the second may be missing). NEVER mirrored
##   "spots"   {name: [x, y] or [x, y, degrees]}   every "at" of the story is one of them. A pack that patrols walks to the spot "<at>_to"
##   "doors"   {letter: exit id, or [exit id, letter of the door on the other side]}   The letters stand in the border of the map, or as "AA" along the edge of a block of rock inside it (three blocks deep) for the door of a house.
##             Two places whose doors lead to each other are walked through without a cut. Every place needs a door "I": the light and the window of a vault are laid out from it. An exit without a letter is a way one USES
##             (a hatch, a gate) at the spot with its name: a short dark, then the other side.
##   "high"    extra storeys of wall 0..3   "sky"  "" a vault, "moon", "rain"   "look" "nave" "drains" "books" (needs "roof") or "nave" "cistern" "archive" for a small one with one vault   "wax" false: no candles at the feet of the doors   "near" {exit id: m} so close one has to come before that door opens (else 2.2)
##   "roof"    [[bays along x, in blocks of 3 m], [along z], ["lho", ...]]: makes it a large place; l low, h high, o open     "front" false: no church front in the far wall under the moon
##   "mood"    moon fire hole candle        "end"  win0 win1 win2 apse      "air" {any key of dark/rooms/place.gd: moon ambient fog thick stone candle dir wet mossy ...}
##   "fires"   [[x, y], ...] torches on the wall nearest to each (left out: they spread by themselves)         "litter" true: bones and candles along the walls
##   "extra"   [[kind, x, y, degrees], ...] things beside the grid (kinds: world/room.gd THINGS)       "blocks" [[x, y, wide, deep, metres high], ...] solid, for what build() sets there
##   "level"   [1..9, 0..2] how hard its monsters are     "music" a word for sound/       "story" {...} an entry as in story/places.json, "cast" {people talk quests scraps barks}: for places the story does not know (tests)
## Functions the file may have (static): build(view, room) -> Array of Callables, small pieces of work that set its own meshes, lights (view.light.lamp) and things;   ready(world) once it stands;   tick(world, dt) while one is in it;
##   see(world, scene, what, beat) -> float  a beat {see} of a led scene, says how many seconds it takes;   word(world, id, from, dir) when a Word is spoken here;   hour(world, name) the sky changes
const Room := preload("res://world/room.gd")
const Files := preload("res://core/files.gd")
const Story := preload("res://rpg/story.gd")
const DIR := "res://places/"
##   "alone"   [spots nobody has to reach on foot]: tests/places_test.gd walks from door I to every other spot and back
const KEYS := ["map", "spots", "doors", "high", "sky", "look", "roof", "front", "mood", "end", "air", "fires", "litter", "extra", "blocks", "level", "music", "story", "cast", "alone", "wax", "near"]
static var _all := {}

var id := ""
var d := {}                                                     # PLACE as it is written
var t := {}                                                     # its entry in story/places.json
var ways := {}                                                  # exit id -> {id, to: place, spot, letter "" for a way one uses, there: letter of the door on the other side or ""} and all the exit says
var code: GDScript
var shape := ""
var r := {}                                                     # its room (world/room.gd), always the same

static func names() -> Array:
	var o := []
	for f in ResourceLoader.list_directory(DIR): if f.ends_with(".gd"): o.append(f.get_basename())
	o.sort(); return o
static func has(name_: String) -> bool: return _all.has(name_) or ResourceLoader.exists(DIR + name_ + ".gd")
static func of(name_: String) -> RefCounted:                      # read once, then kept
	if _all.has(name_): return _all[name_]
	if not has(name_): return null
	var p: RefCounted = load("res://rpg/place.gd").new(); p._read(name_); _all[name_] = p; return p
func _read(name_: String) -> void:
	id = name_; code = load(DIR + name_ + ".gd"); d = code.get_script_constant_map().get("PLACE", {}); t = Story.place(name_) if Story.place(name_) else d.get("story", {}); shape = "@" + name_; Story.cast(d.get("cast", {}))
	var s := {"name": shape, "for": [], "high": int(d.get("high", 1)), "map": [], "things": [], "spots": [], "roof": d.get("roof", []), "sky": d.get("sky", ""), "big": d.has("roof"), "look": d.get("look", "nave") if d.has("roof") else "",
		"hand": true, "fires": d.get("fires", []), "front": d.get("front", true), "litter": d.get("litter", false), "extra": [], "wax": d.get("wax", true), "blocks": d.get("blocks", []), "air": d.get("air", {})}
	for line: String in str(d.get("map", "")).split("\n"):
		var w := line.split(" ", false); if w.is_empty(): continue
		s.map.append(w[0]); s.things.append(w[1] if w.size() > 1 else ".".repeat(w[0].length()))
	for e: Array in d.get("extra", []): s.extra.append([e[0], float(e[1]), float(e[2]), -deg_to_rad(e[3] if e.size() > 3 else 0.0)])
	for c: Dictionary in t.get("chests", []): var q: Variant = d.get("spots", {}).get(c.at); if q is Array: s.extra.append(["chest", float(q[0]), float(q[1]), PI - deg_to_rad(q[2] if q.size() > 2 else 180.0)])
	Room.shapes()[shape] = s
	for e: Dictionary in t.get("exits", []): var w: Dictionary = e.duplicate(); w.to = str(e.to).get_slice(".", 0); w.spot = str(e.to).get_slice(".", 1); w.letter = ""; w.there = ""; w.near = float(d.get("near", {}).get(e.id, 2.2)); ways[e.id] = w
	for l: String in d.get("doors", {}): var x: Variant = d.doors[l]; var e: String = x[0] if x is Array else x; if ways.has(e): ways[e].letter = l; ways[e].there = x[1] if x is Array else ""
func laid_out() -> Dictionary:                                   # the plan is the same every time: worked out once, under the loading screen (dark/warm.gd), and handed out as a copy
	return room().duplicate(true)
func spec() -> Dictionary:                                        # what world/room.gd, dark/rooms/place.gd, the monsters and the loot want to know of it
	var l: Array = d.get("level", [1, 0]); var o := {"shape": shape, "seed": hash(id) % 100000, "kind": "place", "step": 1, "exits": 99, "at": int(l[0]), "floor": int(l[1]), "waves": [], "lead": "", "pay": "", "luck": 0, "purse": 0, "risk": 0, "dark": false, "large": true, "task": "place", "name": id}
	if d.has("look") and not d.has("roof"): o.place = d.look
	for k in ["mood", "end"]: if d.has(k): o[k] = d[k]
	return o
func room() -> Dictionary:
	if r.is_empty(): r = Room.make(spec())
	return r

## Where something is: [x, y], [x, y, degrees] or the name of a spot -> on the floor of the room; Vector3.INF if there is no such spot
func at(a: Variant) -> Vector3:
	if a is String: a = d.get("spots", {}).get(a)
	if not a is Array or a.size() < 2: return Vector3.INF
	var p := Vector3((Room.MARGIN + float(a[0]) + 0.5) * Room.TILE, 0, (Room.MARGIN + float(a[1]) + 0.5) * Room.TILE); p.y = Room.height(room(), p.x, p.z); return p
func turn(a: Variant, or_ := 0.0) -> float:                         # the yaw of a spot: 0 looks along -z
	if a is String: a = d.get("spots", {}).get(a)
	return -deg_to_rad(a[2]) if a is Array and a.size() > 2 else or_
static func letter(door: int) -> String: return Room.LETTERS[door]
static func number(letter_: String) -> int: return Room.LETTERS.find(letter_)
func way(door: int) -> Dictionary:                                 # what lies behind a door of the map, {} if nothing does
	for e: Dictionary in ways.values(): if e.letter == letter(door): return e
	return {}
func far(e: Dictionary) -> int:                                    # the door one comes in by on the other side, -1: one is put at the spot
	if e.letter == "": return -1
	if e.there != "": return number(e.there)
	var o: RefCounted = of(e.to); if o == null: return -1
	for q: Dictionary in o.ways.values(): if q.to == id and q.letter != "": return number(q.letter)
	return -1
func all(kind: String) -> Array: return t.get(kind, [])
func say() -> String: return str(t.get("name", id.capitalize()))
func calls(what: String) -> bool: return code.get_script_method_list().any(func(m: Dictionary) -> bool: return m.name == what)

## What is wrong with it, in plain words (tests/places_test.gd)
func faults() -> Array:
	var o := []; if d.is_empty(): return ["no const PLACE"]
	for k in d: if not k in KEYS: o.append("unknown key " + k)
	var s: Dictionary = Room.shapes()[shape]; var w: int = s.map[0].length() if s.map else 0
	if w < 4 or (w - 2) % 2 or (s.map.size() - 2) % 2: return o + ["the inside of the map must be an even number of tiles each way (it is %d x %d)" % [w - 2, s.map.size() - 2]]
	for i in s.map.size(): if s.map[i].length() != w or s.things[i].length() != w: o.append("line %d of the map has another length" % i)
	for i in s.things.size(): for c in s.things[i]: if c != "." and not Room.CHARS.has(c) and not c in "mE": o.append("no thing is called " + c)
	if o: return o
	var iw := w - 2; var ih: int = s.map.size() - 2
	for x in range(0, iw, 2): for y in range(0, ih, 2):
		var k := 0; for q in [[0, 0], [1, 0], [0, 1], [1, 1]]: k += int(not s.map[y + q[1] + 1][x + q[0] + 1] in ".,123456789_-<>^v")
		if k % 4: o.append("rock at %d,%d is no block of 2 x 2" % [x, y])
	if s.roof: for k in 2: var sum: int = s.roof[k].reduce(func(a, b): return a + b, 0) * 2; if sum != [iw, ih][k]: o.append("the roof is %d tiles %s, the map %d" % [sum, ["wide", "deep"][k], [iw, ih][k]])
	if o: return o
	var has_: Array = room().doors.map(func(q): return letter(q.id))
	if not "I" in has_: o.append("no door I")
	for l in d.get("doors", {}): if not l in has_: o.append("door %s is not on the map" % l)
	for l in has_: if not d.get("doors", {}).has(l): o.append("door %s is not in doors" % l)
	for l in d.get("doors", {}): var x: Variant = d.doors[l]; if not ways.has(x[0] if x is Array else x) and str(x) != "": o.append("door %s: the story has no exit %s here" % [l, x])
	for e: Dictionary in ways.values():
		var p: RefCounted = of(e.to); if p == null: o.append("exit %s: there is no place %s yet" % [e.id, e.to]); continue
		if far(e) < 0 and not p.d.get("spots", {}).has(e.spot): o.append("exit %s: %s has no spot %s" % [e.id, e.to, e.spot])
		if e.letter == "" and not d.get("spots", {}).has(e.id): o.append("exit %s: neither a door nor a spot" % e.id)
	for k: String in t.get("spots", {}): if not d.get("spots", {}).has(k): o.append("spot %s of the story is not on the map" % k)
	for k: String in d.get("spots", {}): var p := at(k); if absf(p.y) > 50.0: o.append("spot %s: in rock or over a pit" % k)
	for kind in ["things", "chests", "packs"]: for e: Dictionary in all(kind): if not d.get("spots", {}).has(e.get("at", "")): o.append("%s %s: no spot %s" % [kind, e.get("id", "?"), e.get("at", "")])
	return o
