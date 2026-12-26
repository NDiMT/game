extends "res://tools/tower/play/base.gd"
# many seeds: a careless finger for a while, then the help followed to the letter; what breaks is said once
var said := {}; var count := {}; var fps := 0
func once(k: String, t: String) -> void:
	count[k] = count.get(k, 0) + 1
	if not said.has(k): said[k] = true; print("FOUND %s :: %s" % [k, t])
var set_open := true; var dead_t := 0.0; var was_way := false; var was_lost := -1.0; var phase := ""; var last := ""; var before := {}; var eye_t := 0.0; var air := ""; var last_hint := ""; var quiet := 0.0; var still_t := 0.0; var leap_open := true; var trace := []
func note(t: String) -> void: trace.append("%.1f %s" % [g.now, t]); if trace.size() > 14: trace.pop_front()
func see() -> void:                                                            # after every frame
	var dt: float = g.get_process_delta_time()
	if g.done: return
	if g.at == "in": return
	if g.way and not was_way or (g.way and before.get("to", "") != g.way_to):
		set_open = g.open(g.way_from, g.way_to) or g.shelter(g.way_to); before = {"to": g.way_to, "from": g.way_from, "sea": g.sea}
	was_way = g.way
	if g.way and g.way_i == g.hop(g.way_from, g.way_to) and g.way_u > 0.0 and before.get("lp", -1) != g.way_i: before["lp"] = g.way_i; before["lsea"] = g.sea
	if g.lost >= 0.0 and was_lost < 0.0:
		var k: String = "%s LOST %s" % [phase, g.how]
		if g.how == "fall": k += " on %s>%s set out %s" % [g.way_from, g.way_to, "OPEN" if set_open else "SHUT"]
		else: k += " at %s%s" % [g.at, " way %s>%s" % [g.way_from, g.way_to] if before.get("w", false) else ""]
		if phase == "FOLLOW" or (g.how == "fall" and not set_open): once(k + (" (chain %s)" % [last] if phase == "FOLLOW" else ""), st() + "  before " + str(before) + "  trace " + str(trace))
		else: count[k] = count.get(k, 0) + 1
	was_lost = g.lost; before["w"] = g.way
	if g.lost >= 0.0: dead_t = 0.0; quiet = 0.0; return
	var deep: float = g.water(g.pos) - g.pos.y; var safe: bool = g.shelter(g.way_to) if g.way else g.shelter(g.at)
	if g.waits(): deep = maxf(deep, g.water(g.place(g.way_from)) - g.road(g.way_from, g.way_to)[g.way_i].y)
	if g.waits() and absf(g.pos.y - g.road(g.way_from, g.way_to)[g.way_i].y) > 0.3: once("HANGS IN THE AIR waiting %s>%s" % [g.way_from, g.way_to], st())
	dead_t = dead_t + dt if deep > 1.0 and not safe else 0.0
	if dead_t > g.hold_s + 0.5: once("ALIVE UNDER at " + g.at + (" waiting for " + g.way_to if g.waits() else ""), st())
	if g.way:
		quiet = 0.0
		var r: Array = g.road(g.way_from, g.way_to); var hp: int = g.hop(g.way_from, g.way_to)
		if not g.jumps(g.way_from, g.way_to, g.way_i) and g.way_i + 1 < r.size() and not g.ways[g.way_from + ">" + g.way_to][0].has("inside"):
			var d: Vector3 = r[g.way_i + 1] - r[g.way_i]; var hz := Vector2(d.x, d.z).length()
			if absf(d.y) > maxf(0.75, hz * 1.3): once("IN THE AIR %s>%s stretch %d" % [g.way_from, g.way_to, g.way_i], st() + " rises %.2f over %.2f  trace %s" % [d.y, hz, trace])
	else:
		if g.pos.distance_to(g.place(g.at)) > 0.05: once("NOT AT ITS PLACE " + g.at, st())
		quiet += dt; still_t = still_t + dt if absf(g.sv) < 0.05 else 0.0
		if quiet > 0.8 and deep < 0.98 and still_t > 0.5 and g.trip.size() == 0 and g._help() == "": once("NO HELP trial %d %s|%s" % [g.trial + 1, g.at, ",".join(g.pools.keys().filter(func(p): return g.full[p]))], st())
	eye_t = eye_t + dt if g.mode != 2 and absf(g.tv) > 0.02 else 0.0
	if eye_t > 14.0: once("EYE TURNS ON", st() + " tv %.2f eye_to %s" % [g.tv, g.eye_to]); eye_t = 0.0
	if g.hint != last_hint: last_hint = g.hint
	if g.lost < 0.0 and not is_finite(g.sea + g.turn + g.pos.length()): once("NAN", st())
func ev(kind: String, p: Vector2) -> void:
	var e: InputEvent
	if kind == "drag": e = InputEventScreenDrag.new()
	else: e = InputEventScreenTouch.new(); e.pressed = kind == "down"
	e.index = 3; e.position = p; g._unhandled_input(e)
func step() -> void: await process_frame; see()
func careless(T: float) -> void:
	phase = "MONKEY"; var end: float = g.now + T; var v: Vector2 = g.view()
	while g.now < end and not g.done:
		var r := randf()
		if r < 0.45:                                                           # a tap: on a place, a chain or anywhere
			var p := Vector2(randf() * v.x, randf() * v.y); var q := randf(); var n := "-"
			if q < 0.75: n = g.nexts(g.at).pick_random() if g.places.has(g.at) and randf() < 0.6 else g.places.keys().pick_random(); p = px(g.place(n) + Vector3(0, randf_range(0.0, 1.0), 0))
			elif q < 0.85: n = ["pull_cistern3", "pull_basin5"].pick_random(); p = px(g.place(n))
			ev("down", p); await step(); ev("up", p); note("tap %s at %s sea %.1f trip %s want %s" % [n, g.at, g.sea, g.trip, g.want_sluice])
		else:                                                                  # a stroke, up and down or sideways, let go somewhere or held still first
			var p := v * 0.5; var up := randf() < 0.75; var len := randf_range(0.02, 0.9) * v.y * (1.0 if randf() < 0.5 else -1.0); var T2 := randf_range(0.05, 1.4); var a: float = g.now; ev("down", p); await step(); var s0: float = g.sea
			while g.now < a + T2 and not g.done: await step(); var u := clampf((g.now - a) / T2, 0.0, 1.0); ev("drag", p + (Vector2(0, -len * u) if up else Vector2(len * u * 0.5, 0)))
			if randf() < 0.3: a = g.now; var h := randf_range(0.1, 1.5); while g.now < a + h: await step()
			ev("up", p + Vector2(0, -len) if up else p); note("sea %.1f>%.1f at %s" % [s0, g.sea, g.at]) if up else note("eye")
		var a2: float = g.now; var w := randf_range(0.0, 2.5) * randf(); while g.now < a2 + w: await step()
func quiet_down() -> void: var a: float = g.now; while g.now < a + 25.0 and (g.way or g.trip.size() > 0 or g.lost >= 0.0) and not g.done: await step()
func follow() -> bool:
	phase = "WAIT"; await quiet_down(); phase = "FOLLOW"; var from := st(); var d0: int = g.deaths; var chain := []
	for i in 60:
		if g.done or g.at == "in": return true
		if g.deaths > d0: return false
		var w := 0; while g._help() == "" and w < 20 and not g.done and g.lost < 0.0: await step(); w += 1
		var m: String = g._help(); if g.done or g.at == "in": return true
		if m == "": once("STUCK no help trial %d %s|%s" % [g.trial + 1, g.at, ",".join(g.pools.keys().filter(func(p): return g.full[p]))], st() + " began " + from); return false
		chain.append(m + "@" + g.at); last = "%s at %s|%s" % [m, g.at, ",".join(g.pools.keys().filter(func(p): return g.full[p]))]; note("help: " + m + " at " + g.at + " sea %.2f" % g.sea); var q := m.split(" ")
		if q[0] == "sea":
			var s := q[1].to_float(); var sp := [2.0, 6.0, 15.0, 40.0].pick_random() as float; var a: float = g.now
			while absf(g.want - s) > 0.001 and g.lost < 0.0 and g.now < a + 25.0: g.want = move_toward(g.want, s, sp * g.get_process_delta_time()); g.let_go = 9.0; await step()
			a = g.now; while g.now < a + 0.5: await step()
		elif q[0] == "tap":
			g.call_to(q[1]); await step(); await quiet_down()
			if g.at != q[1] and not g.done and g.at != "in" and g.lost < 0.0: once("HELP TAP DID NOT ARRIVE %s from %s" % [m, chain[-1]], st() + " trace " + str(trace))
		else: g._drain(g.at); var a: float = g.now; while g.now < a + 0.4: await step()
	once("LOOP following help", st() + " began " + from + " " + str(chain.slice(-8))); return false
func _run() -> void:
	root.size = Vector2i(390, 844); await process_frame; var s0 := OS.get_environment("SEED").to_int(); var t0 := Time.get_ticks_msec(); var n := 0; var won := 0; var gs := 0.0
	while Time.get_ticks_msec() - t0 < 50000:
		seed(s0 * 1000 + n); trace = []; was_way = false; was_lost = -1.0; before = {}; await anew([0, 1, 2, 3, 4].pick_random()); await careless(randf_range(6.0, 45.0)); won += int(await follow()); n += 1; gs += g.now
	print("SUM seeds %d, finished %d, %.0f game-seconds" % [n, won, gs]); var ks := count.keys(); ks.sort(); for k in ks: print("COUNT %4d  %s" % [count[k], k])
	quit()
