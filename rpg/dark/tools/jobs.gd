extends SceneTree
## How long is each piece of work when a room is made during play?   godot --headless --path . -s dark/tools/jobs.gd -- [over=3] [from=0 to=99] [sets=3]
## Everything that is kept once read is read before (as dark/warm.gd does behind the title); then every shape is made in three places. Prints the pieces over so many milliseconds and the longest.
## The clock of a busy machine lies upwards: each room is made `sets` times and the shortest time of a piece counts.
const Room := preload("res://world/room.gd")
const View := preload("res://dark/rooms/view.gd")
func _init() -> void: _all.call_deferred()
func _all() -> void:
	var a := {"over": "3", "from": "0", "to": "99", "sets": "3"}
	for s in OS.get_cmdline_user_args(): var q := s.split("="); if q.size() == 2: a[q[0]] = q[1]
	load("res://core/look.gd").dark = true; var _game: GDScript = load("res://world/view.gd"); load("res://dark/rooms/kit.gd").baked(""); var W: Node = load("res://dark/warm.gd").new(); W.list()
	for j: Array in W._jobs:
		if str(j[0]).ends_with(".gdshader"): load("res://dark/look.gd").shader(str(j[0]).trim_suffix(".gdshader"))
		else: j[1].call()
	W.free(); var names: Array = Room.shapes().keys(); var worst := {}; var total := 0.0; var rooms := 0
	for i in names.size():
		if i < int(a.from) or i >= int(a.to): continue
		for k in 3:
			var kind: String = Room.shapes()[names[i]].for[0]; var spec := {"shape": names[i], "seed": 11 + i, "kind": kind, "step": 1, "floor": 0, "at": i, "place": ["nave", "cistern", "archive"][k], "mood": ["moon", "fire", "hole", "candle"][(i + k) % 4]}; var best := {}; var whole := 1e9
			for n in int(a.sets):
				var r := Room.make(spec); var t := Time.get_ticks_usec(); var v := View.new(); root.add_child(v); v.setup(r); var l := {"setup": (Time.get_ticks_usec() - t) / 1000.0}; var all: float = l.setup
				while v._jobs:
					var j: Callable = v._jobs.pop_front(); var b := j.get_bound_arguments(); var w := str(j.get_method()) + (" " + str(b[0].get("kind", "")) if b and b[0] is Dictionary else ""); t = Time.get_ticks_usec(); j.call(); var d := (Time.get_ticks_usec() - t) / 1000.0; l[w] = maxf(float(l.get(w, 0.0)), d); all += d
				v.free(); whole = minf(whole, all); for w: String in l: best[w] = minf(float(best.get(w, 1e9)), float(l[w]))
			rooms += 1; total += whole
			for w: String in best: if float(best[w]) > float(worst.get(w, [0.0])[0]): worst[w] = [best[w], names[i], spec.place]
	var o := worst.keys(); o.sort_custom(func(p, q): return worst[p][0] > worst[q][0])
	for w: String in o: if worst[w][0] >= float(a.over): print("%6.2f ms  %-18s %s in %s" % [worst[w][0], w, worst[w][1], worst[w][2]])
	print("LONGEST %.2f ms, a whole room %.0f ms, %d rooms" % [worst[o[0]][0], total / rooms, rooms]); quit()
