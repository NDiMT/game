extends "res://tools/rules_check.gd"
# Whoever does just what the screen shows must come to the end: the finger that is drawn, copied as it is drawn (its path, its length), at four paces, evenly and
# easing, from the start, after a loss, and with the eye turned away; a tap where the mark is. godot --headless --fixed-fps 60 --path . -s tools/copy_check.gd  (COPY_PART=1..3, as three may run side by side; LEN=0.85: a finger that draws it so much shorter)
func put(p: Vector2, kind: String) -> void: var v: Vector2 = g.view(); x = p.x / v.x; y = p.y / H(); ev(kind)
var len_ := maxf(OS.get_environment("LEN").to_float(), 0.0)
func copy(from: Vector2, to_: Vector2, T: float, ease_: bool) -> void:
	if len_ > 0.0: to_ = from.lerp(to_, len_)
	put(from, "down"); await process_frame; var a: float = g.now
	while g.now < a + T: await process_frame; var u := clampf((g.now - a) / T, 0.0, 1.0); put(from.lerp(to_, smoothstep(0.0, 1.0, u) if ease_ else u), "drag")
	put(to_, "up")
func follow(n: String, T: float, ease_: bool) -> void:                          # what is shown, done, until the gate
	var did := []; var t0: float = g.now; var d0: int = g.deaths
	while not g.done and did.size() < 16 and g.now < t0 + 70.0:
		await wait(0.15); var w: String = g.mark_what if g.mark_k > 0.9 else ""; if w == "": continue
		var v: Vector2 = g.view(); var c := v.x * 0.5 + minf(v.x * 0.38, v.y * 0.21); var lo := Vector2(c, v.y * 0.87); var hi := Vector2(c, v.y * (0.87 - g.reach)); did.append("%s %.2f" % [w, g.reach] if w in ["up", "down"] else w)      # (the marks as world.gd _draw_mark draws them)
		if w == "up": await copy(lo, hi, T, ease_)
		elif w == "down": await copy(hi, lo, T, ease_)
		elif w == "round": await copy(Vector2(v.x * 0.76, v.y * 0.85), Vector2(v.x * 0.26, v.y * 0.85), T, ease_)
		else: put(g.cam.unproject_position(g.spot_of(w.substr(4))), "down"); await wait(0.08); ev("up")
		await wait(0.6)
	say("%s, %.1f s, %s" % [n, T, "easing" if ease_ else "even"], g.done and g.deaths == d0, "%.0f s: %s" % [g.now - t0, ", ".join(did)])
func _run() -> void:
	var p := OS.get_environment("COPY_PART"); root.size = Vector2i(390, 844) if OS.get_environment("WIDE") == "" else Vector2i(720, 1280); await process_frame
	for ease_ in [false, true]:
		for T in [0.5, 0.8, 1.2, 1.6]:
			if p in ["", "1"]: await anew(); await follow("from the start", T, ease_)
			if p in ["", "2"]: await on_hand(); await to(3.0); y = 0.4; ev("down"); await move(-0.4, 0.6); ev("up"); await wait(0.5); await follow("after a loss (%d)" % g.deaths, T, ease_)
			if p in ["", "3"]: await anew(); g.turn = PI * (1.0 if ease_ else 1.5); await follow("from behind her", T, ease_)
	print("RULES %s" % ("all hold" if bad == 0 else "%d broken" % bad)); quit(bad)
