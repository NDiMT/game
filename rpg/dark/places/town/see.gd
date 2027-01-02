extends "res://tools/walk.gd"
## tools/walk.gd with three words more: stand <tile x> <tile y> <degrees> [pitch]      bare (no hud)      hour <name>      cost <name>      who      to <tile x> <tile y> (walks there)
func _process(dt: float) -> void:
	if play and not play.room.is_empty() and _t > 1.0 and _list and _hold - dt <= 0.0 and not _goal.is_finite():
		var q: PackedStringArray = str(_list[0]).split(" ", false)
		if q[0] == "stand": _list.pop_front(); play.me.place(play.place.at([float(q[1]) - 0.5, float(q[2]) - 0.5]), -deg_to_rad(float(q[3]))); play.me.pitch = deg_to_rad(float(q[4])) if q.size() > 4 else 0.0; _hold = 0.35; return
		if q[0] == "bare": _list.pop_front(); hud.visible = false; return
		if q[0] == "to": _list.pop_front(); _goal = play.place.at([float(q[1]) - 0.5, float(q[2]) - 0.5]); _near = 0.6; _late = 0.0; return
		if q[0] == "who": _list.pop_front(); for w: String in play.people: print("WHO ", w, " ", play.people[w].p, " ", play.people[w].visible); return
		if q[0] == "cost": _list.pop_front(); _cost(q[1]); return
		if q[0] == "hour": _list.pop_front(); play.place.code.hour(play, q[1]); return
	var next := str(_list[0]) if _list else ""; super(dt)
	if next.begins_with("shot") and (_list.is_empty() or str(_list[0]) != next): _hold = 0.4
func _cost(n: String) -> void:
	_hold = 99.0; RenderingServer.render_loop_enabled = true; for i in 3: await RenderingServer.frame_post_draw
	var t0 := Time.get_ticks_usec(); for i in 5: await RenderingServer.frame_post_draw
	print("COST %s %s: %d ms here, %d triangles in %d calls" % [play.here, n, (Time.get_ticks_usec() - t0) / 5000, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]); _hold = 0.1; RenderingServer.render_loop_enabled = false
