extends SceneTree
## Which part of preparing a room is the longest? tools/gd.sh 50 -s tests/parts_test.gd
const Room := preload("res://world/room.gd")
const View := preload("res://world/view.gd")
const Files := preload("res://core/files.gd")
func _init() -> void:
	var t0 := Time.get_ticks_usec(); while not Files.warm(1): pass
	print("PARTS warm %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	var worst := {}
	for shape in Room.shapes():
		var v: Node3D = View.new(); root.add_child(v); v.setup(Room.make({"shape": shape, "seed": 3, "mirror": false, "turn": 0, "kind": Room.shapes()[shape].get("kind", "fight"), "floor": 0}))
		var names := []; var ms := 0.0; var all := 0.0; var done := false
		while not done:
			var n: int = v._jobs.size(); var t := Time.get_ticks_usec(); done = v.step(1); var d := (Time.get_ticks_usec() - t) / 1000.0; all += d
			if d > ms: ms = d; names = [n]
		worst[shape] = "%s worst %.1f ms (jobs left %s) all %.0f ms" % [shape, ms, names, all]; print("PARTS ", worst[shape]); v.free()
	quit()
