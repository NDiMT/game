extends SceneTree
## tools/gd.sh 60 -s tests/town_test.gd      Low Vesper: is town.bin made from what stands there today, is it small enough, does nothing one sees stand in the way unseen or the other way round, does one's own door keep shut without the key?
const Place := preload("res://rpg/place.gd")
const Room := preload("res://world/room.gd")
const Solid := preload("res://world/solid.gd")
const Nav := preload("res://world/nav.gd")
const Bake := preload("res://dark/places/town/bake.gd")
const Town := preload("res://dark/places/town/town.gd")
var bad := 0
func ok(yes: bool, what: String) -> void:
	if not yes: bad += 1; print("BAD   ", what)
class Tale: 
	var key := false
	var hour := "dusk"
	func test(s: String) -> bool: return key if s == "has:house_key" else false
class World extends Node:
	var solid: RefCounted
	var tale := Tale.new()
	var bare := true
func _init() -> void:
	var o := Town.data(); ok(not o.is_empty(), "there is no town.bin"); if o.is_empty(): quit(1); return
	ok(o.key == Bake.key(), "town.bin is old: tools/gd.sh 110 -s dark/places/town/bake.gd")
	var all := 0; for n: String in o.get("parts", {}): for q: Dictionary in Town.part(n): all += int(q.get("index_count", 0)) / 3
	ok(all < 90000, "the town has %d triangles" % all); ok(o.more.lamps.size() <= 24, "%d real lamps" % o.more.lamps.size())
	var p: RefCounted = Place.of("town"); var r: Dictionary = p.room(); var shades := 0; for l: Dictionary in o.more.lamps: shades += int(l.sh)
	ok(shades >= 3 and shades <= 8, "%d lamps throw shadows" % shades)
	for l: Dictionary in o.more.lamps: var h := Room.height(r, l.p.x, l.p.z); ok(absf(h) > 50.0 or l.p.y > h, "a lamp under the ground at %s" % l.p)
	for k: String in p.d.spots:                                      # nobody stands inside of something
		var q: Vector3 = p.at(k); if k in ["own_bed", "roof_box", "own_chest", "bucket"]: continue
		for b: Array in r.hard: ok(not (b[0] as Rect2).has_point(Vector2(q.x, q.z)) or b[1] < q.y + 0.05, "spot %s is inside of a solid thing" % k)
	for c: Vector2i in o.more.sees: ok("church" in o.more.sees[c] or c.x >= 10 or c.x < 4, "the cathedral is out of sight at block %s" % c)
	var w := World.new(); w.solid = Solid.new(r); var n0: int = w.solid._tall.size(); var out: Vector3 = p.at("own_house"); var into: Vector3 = p.at("own_chest")
	Town.ready(w); ok(w.solid._tall.size() == n0 + 1, "one's own door stands open"); var nav: RefCounted = Nav.new(w.solid); nav.step(); ok(not nav.reach(out, into), "one walks into one's own house without the key")
	w.tale.key = true; Town.ready(w); nav = Nav.new(w.solid); nav.step(); ok(w.solid._tall.size() == n0 and nav.reach(out, into), "one's own door does not open with the key")
	for h: String in ["dusk", "night", "late", "dawn"]: ok(Town.HOURS.has(h) and Town.AMBIENT.has(h), "no hour " + h)
	print("TOWN %d triangles, %d lamps, %d bad" % [all, o.more.lamps.size(), bad]); quit(mini(bad, 1))
