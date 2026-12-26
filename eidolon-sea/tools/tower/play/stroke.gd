extends "res://tools/tower/play/base.gd"
# where the hint shows "up" or "down": the very stroke it draws (from 0.87 to 0.66 of the picture, in 1.25 s), made by a finger, once
func ev(kind: String, p: Vector2) -> void:
	var e: InputEvent
	if kind == "drag": e = InputEventScreenDrag.new()
	else: e = InputEventScreenTouch.new(); e.pressed = kind == "down"
	e.index = 3; e.position = p; g._unhandled_input(e)
func _run() -> void:
	root.size = Vector2i(390, 844); await process_frame; var only := OS.get_environment("T")
	for t in 5:
		if only != "" and not only.contains(str(t + 1)): continue
		await anew(t); await wait(1.0); var fulls := {}; var sol: Array = g.trials[t].solution; var c := []; var at: String = g.at; var s: float = g.sea; var f: Dictionary = g.full.duplicate()
		for m in sol:
			if m.begins_with("sea"): c.append([m, g.at, g.sea, g.full.duplicate()]); await to(m.split(" ")[1].to_float())
			elif m.begins_with("tap"): g.call_to(m.split(" ")[1]); await still()
			else: g._drain(g.at); await wait(1.3)
		for q in c:
			await anew(t); g.at = q[1]; g.want = q[2]; g.sea = q[2]; await wait(0.4); g.full = q[3].duplicate(); g.at = q[1]; g.new_t = -99.0; g.rounded = true; g.since = -99.0; g.idle = 99.0; await wait(3.0); var h: String = g.hint; var v: Vector2 = g.view(); var s0: float = g.sea; var x := v.x * 0.8; var y0 := 0.87 * v.y; var y1: float = (0.87 - g.reach) * v.y
			if h == "down": var z := y0; y0 = y1; y1 = z
			ev("down", Vector2(x, y0)); var a: float = g.now; while g.now < a + 1.25: await process_frame; ev("drag", Vector2(x, lerpf(y0, y1, smoothstep(0.0, 1.0, (g.now - a) / 1.25))))
			ev("up", Vector2(x, y1)); var peak: float = g.sea; await wait(2.0); print("STROKE trial %d at %s, wants [%s], hint [%s]: sea %.1f -> %.1f, %s %s" % [t + 1, q[1], q[0], h, s0, peak, "LOST" if g.deaths > 0 else "ok", g.how])
	quit()
