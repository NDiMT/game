extends SceneTree
## godot --headless --path . -s tests/floor_test.gd   many floors: connected, same twice, every door passable, spawns usable
const F := preload("res://world/floor.gd")
const Solid := preload("res://world/solid.gd")
const Nav := preload("res://world/nav.gd")
func _init() -> void:
	var bad := 0; var t := Time.get_ticks_msec(); var n := 60; var spawns := 99
	for s in n:
		var f := F.make(s * 7919 + 3, 1 + s % 3)
		if f.is_empty(): bad += 1; continue
		if JSON.stringify(F.make(s * 7919 + 3, 1 + s % 3)) != JSON.stringify(f): print("not the same twice ", s); bad += 1
		var so := Solid.new(f); var nav := Nav.new(so)
		for d in so.shut: so.shut[d] = false
		var a: Dictionary = f.rooms[0]
		for r in f.rooms:
			if r.kind in ["fight", "elite", "boss"]:
				spawns = mini(spawns, r.spawns.size())
				if r.spawns.size() < 5: print("few spawns ", s, " ", r.kind, r.spawns.size()); bad += 1
			# walk there
			var goal := Vector3(r.cx + 1.6, 0, r.cz + 0.3); var p := Vector3(a.cx, 0, a.cz + 1.5); var steps := 0
			while p.distance_to(goal) > 1.0 and steps < 1500:
				var q: Vector3 = nav.toward(p, goal); p = so.move(p, (q - p).limit_length(0.2), 0.36); steps += 1
			if p.distance_to(goal) > 1.0: print("cannot walk to ", r.kind, " seed ", s, " stuck at ", p, " goal ", goal); bad += 1
	print("FLOORS ", n, " bad ", bad, " fewest spawns ", spawns, " ms/floor ", (Time.get_ticks_msec() - t) / n)
	quit(1 if bad else 0)
