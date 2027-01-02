extends SceneTree
## tools/gd.sh 55 -s sound/tools/slices.gd   makes everything as the game does, 1.3 ms a frame, and names the sounds with the longest piece of work at one go (three runs, the best of each: other programs disturb)
func _initialize() -> void:
	var f: RefCounted = load("res://sound/tunes.gd").new(); f.budget = 1300; f.start(); await f.ready_raw(); f.stop(); print("raw: longest %.1f ms" % (f.longest / 1000.0)); var best := {}
	for k in 3:
		for n: String in f.ALL: f.longest = 0; f.start(); await f.make(n, 0); f.stop(); best[n] = minf(best.get(n, INF), f.longest / 1000.0)
	var l: Array = best.keys(); l.sort_custom(func(a: String, b: String) -> bool: return best[a] > best[b])
	for n: String in l.slice(0, 14): print("%-14s %.1f ms" % [n, best[n]])
	quit()
