extends SceneTree
## tools/gd.sh 50 -s tests/places_test.gd [-- name]   is every hand-made place in order, and can one walk to every spot and back? Prints what is wrong with it in plain words.
const Place := preload("res://rpg/place.gd")
const Room := preload("res://world/room.gd")
const Solid := preload("res://world/solid.gd")
const Nav := preload("res://world/nav.gd")
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var bad := 0
	for n: String in Place.names():
		if a and a[0] != n: continue
		var p: RefCounted = Place.of(n); var l: Array = p.faults(); if l.is_empty(): l = _walk(p)
		bad += l.size(); print("%s  %s" % ["ok  " if l.is_empty() else "BAD ", n]); for t in l: print("       ", t)
	print("PLACES %d faults" % bad); quit(mini(bad, 1))
## "alone": ["spot", ..] in PLACE names the spots nobody has to reach on foot (a bell under water, the far side of a hole).
func _walk(p: RefCounted) -> Array:
	var r: Dictionary = p.room(); var nav: RefCounted = Nav.new(Solid.new(r)); nav.step(); var o := []
	var d := Room.door(r, Place.number("I")); var from := Room.from_door(d, Vector3(0, 0, -1.6)); from.y = Room.height(r, from.x, from.z)
	if nav.near(from) < 0 or r.is_empty(): return ["one cannot stand inside of door I"]
	for k: String in p.d.get("spots", {}):
		if k in p.d.get("alone", []): continue
		var q: Vector3 = p.at(k); var c: int = nav.near(q); var off := Vector2(q.x, q.z).distance_to(Vector2(nav.place(c).x, nav.place(c).z)) if c >= 0 else 99.0
		if off > 1.7: o.append("spot %s: nobody can stand near it (%.1f m)" % [k, off])
		elif not nav.reach(from, q): o.append("spot %s: no way there from door I" % k)
		elif not nav.reach(q, from): o.append("spot %s: no way back from there" % k)
	return o
