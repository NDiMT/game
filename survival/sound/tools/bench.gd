extends SceneTree
## tools/gd.sh 55 -s sound/tools/bench.gd -- out=<folder> [only=chop,door]   makes every sound, says how long it took, writes them as .wav; then python3 sound/tools/measure.py <folder>
func _initialize() -> void:
	var a := {}
	for s: String in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); a[k[0]] = k[1] if k.size() > 1 else "1"
	var f: RefCounted = load("res://sound/tunes.gd").new(); var t0 := Time.get_ticks_usec(); f.start(); await f.ready_raw(); f.stop(); print("raw %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0)); var secs := 0.0; var bytes := 0; var l := []; var only: PackedStringArray = a.get("only", "").split(",", false)
	for n: String in f.ALL:
		if not only.is_empty() and not only.has(n): continue
		var t := Time.get_ticks_usec(); var d := 0.0
		for v: int in f.ALL[n]:
			var w: AudioStreamWAV = await f.make(n, v)
			if w == null: print("NOTHING ", n); continue
			d += w.get_length(); secs += w.get_length(); bytes += w.data.size()
			if a.has("out"): w.save_to_wav("%s/%s_%d.wav" % [a.out, n, v])
		l.append([(Time.get_ticks_usec() - t) / 1000.0, n, d])
	l.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
	for x: Array in l.slice(0, int(a.get("top", "14"))): print("%-14s %6.1f ms  %5.1f s" % [x[1], x[0], x[2]])
	print("ALL %d kinds, %.1f s of sound, %.2f MB, %.0f ms" % [l.size(), secs, bytes / 1048576.0, (Time.get_ticks_usec() - t0) / 1000.0]); quit()
