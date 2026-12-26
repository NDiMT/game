extends SceneTree
## Every room shape: free ground before every door, a way for monsters and heroes between all doors and to every thing one must reach.   tools/gd.sh 50 -s tests/shapes_test.gd
const Room := preload("res://world/room.gd")
const Solid := preload("res://world/solid.gd")
const Nav := preload("res://world/nav.gd")
func _init() -> void:
	var bad := 0; var shapes: Dictionary = Room.shapes()
	for name in shapes:
		for seed_ in 6:
			var r: Dictionary = Room.make({"shape": name, "seed": seed_, "kind": "fight", "floor": 0, "at": 1, "turn": seed_, "flip": seed_ % 2 == 1})
			var s: RefCounted = Solid.new(r); var n: RefCounted = Nav.new(s); n.step(); var o := []
			for d in r.doors:
				for x in [-0.7, 0.0, 0.7]:
					for z in [-0.9, -1.4]:
						var p := Room.from_door(d, Vector3(x, 0, z)); p.y = s.floor_at(p)
						if absf(p.y - d.y) > 0.6: o.append("door %d: no floor at %.1f %.1f" % [d.id, x, z])
						elif not s.fits(p, 0.34): o.append("door %d: something at %.1f %.1f" % [d.id, x, z])
				if not n.reach(Room.from_door(r.doors[0], Vector3(0, 0, -1.5)), Room.from_door(d, Vector3(0, 0, -1.0))): o.append("door %d: no way" % d.id)
			for t in r.things:
				if t.kind in ["stall", "shrine", "chest"] and not n.reach(Room.from_door(r.doors[0], Vector3(0, 0, -1.5)), Vector3(t.x, t.y, t.z)): o.append("no way to the " + t.kind)
			for l in r.liked: if not n.reach(Room.from_door(r.doors[0], Vector3(0, 0, -1.5)), Vector3(l[0], l[1], l[2])): o.append("no way from %s" % [l])
			if o: bad += 1; print(name, " seed ", seed_, ": ", o.slice(0, 6))
	print("SHAPES %d bad %d" % [shapes.size(), bad]); quit(int(bad > 0))
