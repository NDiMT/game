extends SceneTree
var g; var log_ := []
func _initialize() -> void: seed(OS.get_environment("SEED").to_int()); _run.call_deferred()
func anew(t: int, eye := NAN) -> void:
	if g: g.queue_free(); await process_frame
	Engine.set_meta("trial", t); g = load("res://tower.tscn").instantiate(); root.add_child(g); await wait(1.0)
	if not is_nan(eye): look(eye)
func look(b: float) -> void: g.turn = deg_to_rad(b - 45.0); g.eye_to = NAN; g.tv = 0.0; g.shown = true; g._eye(0.0)
func wait(t: float) -> void: var a: float = g.now; while g.now < a + t: await process_frame
func px(p: Vector3) -> Vector2: return g.cam.unproject_position(p)
func tap(n: String) -> void: g._tap(px(g.place(n) + Vector3(0, 0.5, 0)))
func to(s: float, v := 6.0) -> void:
	while absf(g.want - s) > 0.001 and g.lost < 0.0: g.want = move_toward(g.want, s, v * g.get_process_delta_time()); g.let_go = 9.0; await process_frame
	await wait(0.45)
func still(m := 20.0) -> void: var a: float = g.now; await wait(0.1); while g.now < a + m and (g.way or g.trip.size() > 0) and g.lost < 0.0 and not g.done: await process_frame
func st() -> String: return "at %s way %s>%s(%s) i%d u%.2f pos (%.2f %.2f %.2f) sea %.2f full %s lost %.2f/%d trial %d trip %s hint [%s]" % [g.at, g.way_from, g.way_to, g.way, g.way_i, g.way_u, g.pos.x, g.pos.y, g.pos.z, g.sea, ",".join(g.pools.keys().filter(func(p): return g.full[p])), g.lost, g.deaths, g.trial + 1, g.trip, g.hint]
func _run() -> void: pass
