extends SceneTree
## godot --headless --path . -s tests/world_test.gd   every shape, many seeds: sound shapes, same twice, every door reachable, passages line up
const Room := preload("res://world/room.gd")
const Solid := preload("res://world/solid.gd")
const Nav := preload("res://world/nav.gd")
var bad := 0
func err(s: String) -> void: bad += 1; print("BAD ", s)
func _init() -> void:
	var t := Time.get_ticks_msec(); var n := 0; var tn := 0; var fights := 0
	for name in Room.shapes():
		var s: Dictionary = Room.shapes()[name]
		if s.for.has("fight"): fights += 1
		var w: int = s.map[0].length()
		if (w - 2) % 2 or (s.map.size() - 2) % 2: err(name + ": inside must be even"); continue
		if s.map.size() != s.things.size(): err(name + ": things and map differ in size")
		for i in s.map.size():
			if s.map[i].length() != w or s.things[i].length() != w: err("%s: line %d has another length" % [name, i])
		var doors := 1 + Room.doors_of(name)
		for seed_ in 6:
			n += 1
			var spec := {"shape": name, "seed": seed_ * 77 + 5, "kind": "fight", "step": 1}
			var r := Room.make(spec)
			if JSON.stringify(Room.make(spec)) != JSON.stringify(r): err(name + ": not the same twice")
			if r.doors.size() != doors: err("%s: %d doors, not %d (letters must begin at inner tile 0, 2, 4)" % [name, r.doors.size(), doors]); break
			for i in range(0, r.w, 2):
				for j in range(0, r.h, 2):
					var k := 0
					for q in [0, 1, r.w, r.w + 1]: k += 1 if r.hgt[j * r.w + i + q] == Room.ROCK else 0
					if k % 4: err("%s: rock at %d,%d is not a block of 2 x 2" % [name, i - 4, j - 4])
			var so := Solid.new(r); var u := Time.get_ticks_usec(); var nav := Nav.new(so); nav.step(); tn += Time.get_ticks_usec() - u
			for d in r.doors: so.shut[d.id] = false
			for d in r.doors:
				if d.id == 0: continue
				var p := Room.from_door(Room.door(r, 0), Vector3(0, 0, 3.0)); var goal := Room.from_door(d, Vector3(0, 0, -1.2)); var k := 0
				var steps := [Room.from_door(Room.door(r, 0), Vector3(0, 0, -1.2)), goal, Room.from_door(d, Vector3(0, 0, 3.0))]
				for g in steps:
					while Vector2(p.x - g.x, p.z - g.z).length() > 0.5 and k < 1200:
						var q: Vector3 = nav.toward(p, g) if g == goal else g
						p = so.move(p, (Vector3(q.x, 0, q.z) - Vector3(p.x, 0, p.z)).limit_length(0.15), 0.34); p.y = so.floor_at(p); k += 1
				if p.y < -5: err("%s seed %d: fell" % [name, spec.seed])
				elif k >= 1200: err("%s seed %d: door %d not reached, stuck at %s" % [name, spec.seed, d.id, p])
				var r2 := Room.make({"shape": "nave", "seed": seed_, "kind": "fight", "step": 2})
				var c := Room.carry(r, d.id, r2, p)
				if Room.passage_at(r2, c[0].x, c[0].z) != 0: err(name + ": carry leaves the passage")
			for m in r.liked:
				var a := Vector3(m[0], m[1], m[2]); var b := Room.from_door(Room.door(r, 0), Vector3(0, 0, -1))
				if not nav.reach(a, b) or not nav.reach(b, a): err("%s: no way between %s and the way in" % [name, m])
			var eye := Vector3(r.doors[0].x, r.doors[0].y + 1.5, r.doors[0].z)
			if so.ray(eye, eye + Vector3(0, 0, 60)) > 0.99 or so.ray(eye, eye + Vector3(60, 0, 0)) > 0.99: err(name + ": one can see out")
	print("ROOMS ", n, " of ", Room.shapes().size(), " shapes, ", fights, " for fights, bad ", bad, ", ms each ", (Time.get_ticks_msec() - t) / n, ", nav us ", tn / n)
	quit(1 if bad else 0)
