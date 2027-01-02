extends SceneTree
## godot --headless --fixed-fps 60 --path . -s sound/tools/pieces.gd      the longest single piece of work of each noise, without a pause (the smallest of four goes, so that other programs on the machine do not count)
func _initialize() -> void:
	var best := {}
	for go in 4:
		var s: Node = load("res://sound/sound.gd").new(); s.forge(); var F: RefCounted = s._f; F.budget = 1; F.pieces = {}; F.now = "raw"; F.start(); await F.ready_raw(); F.now = "instruments"; await s._tunes.prepare()
		for k: String in s.order(): F.now = k; await s.one(k)
		F.stop(); for k: String in F.pieces: best[k] = mini(best.get(k, 1 << 30), F.pieces[k])
		print("go ", go, ": ", F.spent / 1000, " ms in all"); s.free()
	var l := best.keys(); l.sort_custom(func(a: String, b: String) -> bool: return best[a] > best[b]); for k: String in l.slice(0, 14): print(k, " ", best[k] / 1000.0, " ms")
	quit()
