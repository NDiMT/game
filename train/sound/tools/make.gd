extends SceneTree
## godot --headless --path . -s sound/tools/make.gd -- <folder>/ [name ...]     makes the sounds (all, or those) at once, writes them as .wav and says what each of them cost. Then: python3 sound/tools/ears.py <folder>
func _init() -> void:
	var a: Array = OS.get_cmdline_user_args(); var S: GDScript = load("res://sound/sound.gd"); var s: Node = S.new(); s.forge(); var F: RefCounted = s._f; F.start(); await F.ready_raw(); print("raw ", F.longest / 1000.0, " ms"); var all := 0; var long := 0.0; var size := 0
	var t0 := Time.get_ticks_usec(); await s._tunes.prepare(); print("instruments ", (Time.get_ticks_usec() - t0) / 1000.0); for k: String in s._tunes.notes: if a.has("inst"): var q: Variant = s._tunes.notes[k]; (q if q is AudioStreamWAV else q[0][1]).save_to_wav(a[0] + "i_" + k + ".wav")
	for k: String in s.order():
		if a.size() > 1 and not a.slice(1).any(func(q: String) -> bool: return k.begins_with(q)): continue
		var t := Time.get_ticks_usec(); var w: AudioStreamWAV = await s.one(k); t = Time.get_ticks_usec() - t; all += t; size += w.data.size(); long += w.data.size() / 2.0 / w.mix_rate; w.save_to_wav(a[0] + k + ".wav"); if t > 12000 or a.size() > 1: print(k, " ", t / 1000.0, " ms")
	print("all ", all / 1000.0, " ms, ", size / 1024, " K, ", snappedf(long, 0.1), " s"); s.free(); quit()
