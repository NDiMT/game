extends SceneTree
# The rules of the thumb, proven without drawing: godot --headless --fixed-fps 60 --path . -s tools/rules_check.gd   (also at 15 and 120)
# Each case begins the level anew, plays real touches, and says what must be true at its end. Lengths are parts of the screen's height.
var g; var y := 0.8; var bad := 0; var jump := 0.0
func _initialize() -> void: seed(7); _run.call_deferred()
func H() -> float: return g.get_viewport().get_visible_rect().size.y
func ev(kind: String, id := 77) -> void:
	var p := Vector2(g.get_viewport().get_visible_rect().size.x * 0.8, y * H()); var e: InputEvent
	if kind == "drag": e = InputEventScreenDrag.new()
	else: e = InputEventScreenTouch.new(); e.pressed = kind == "down"; e.canceled = kind == "cancel"
	e.index = id; e.position = p; g._unhandled_input(e)
func wait(t: float) -> void:
	var a: float = g.now; while g.now < a + t: var b: float = g.pl; await process_frame; jump = maxf(jump, absf(g.pl - b) / maxf(g.get_process_delta_time(), 0.001) if g.done else 0.0)
func move(d: float, t: float) -> void:                                        # the finger goes up by d in t seconds
	var a: float = g.now; var y0 := y; while g.now < a + t: await process_frame; y = y0 - d * clampf((g.now - a) / t, 0.0, 1.0); ev("drag")
func stroke(d: float, t: float, from := 0.85) -> void: y = from; ev("down"); await process_frame; await move(d, t); ev("up")
func tap(n: String) -> void: g._tap(g.cam.unproject_position(g.L.palm if n == "hand" else g.place(n) + Vector3(0, 0.5, 0)))
func say(n: String, ok: bool, more := "") -> void: bad += int(not ok); print("%s %s   (sea %.2f, hand %.2f, at %s, lost %d) %s" % ["ok " if ok else "BAD", n, g.sea, g.pl, g.at, g.deaths, more])
func anew() -> void:
	if g: g.queue_free(); await process_frame
	g = load("res://main.tscn").instantiate(); root.add_child(g); await wait(2.5)
func on_hand() -> void: await anew(); await stroke(0.2, 0.6); await wait(0.6); tap("hand"); await wait(1.6)
func _run() -> void:
	await anew(); await stroke(0.2, 0.15); await wait(0.25); say("a flick lifts the sea to the balcony, no further", absf(g.sea + 0.03) < 0.02)
	await stroke(0.2, 0.15); await wait(1.0); say("a second flick does not drown her", g.deaths == 0)
	await anew(); await stroke(0.2, 0.6); await wait(0.3); y = 0.85; ev("down"); await move(0.3, 1.6); await wait(0.2); say("but pushed on over her, it does", g.deaths == 1)
	await anew(); await stroke(0.12, 0.12); var s: float = g.want; await wait(0.12); say("after a flick the sea is at rest within 0.12 s", absf(g.sea - s) < 0.35, "%.2f from its place" % absf(g.sea - s))
	await anew(); await stroke(0.2, 0.6); await wait(0.6); tap("hand"); y = 0.85; ev("down"); await move(0.3, 1.8); await wait(0.6); say("tapped and dragged at once: the sea waits for her step, then carries her", g.deaths == 0 and g.at == "hand" and g.pl > 2.0)
	await on_hand(); await stroke(-0.02, 0.2, 0.5); await stroke(0.3, 0.8); await wait(0.4); say("dipped a little, then one stroke goes all the way", g.deaths == 0 and g.sea > 7.0)
	y = 0.3; ev("down"); await move(-0.4, 0.8); await wait(0.2); say("the hand let down under her: she is lost", g.deaths == 1); await wait(2.4); say("and back within 2.4 s", g.lost < 0.0)
	await move(0.2, 0.5); await wait(0.2); say("the finger that never left the glass lifts the sea again", g.sea > -1.0)
	await on_hand(); await stroke(0.3, 0.8); await wait(0.8); tap("gate"); await wait(1.7); y = 0.3; ev("down"); jump = 0.0; await move(-0.3, 1.2); await wait(2.5); say("the sea let down as she goes in: the end comes, the hand never leaps", g.done and jump < 12.0, "%.1f u/s" % jump)
	await anew(); y = 0.8; ev("down"); await move(0.06, 0.3); ev("down", 5); await move(0.1, 0.3); say("a palm on the glass does not take the sea away", g.sea > -2.0)
	await anew(); await stroke(0.2, 0.6); await wait(0.6); y = g.cam.unproject_position(g.L.palm).y / H(); ev("down"); ev("cancel"); await wait(0.4); say("a touch the phone takes back is no tap", not g.way and g.at == "balcony")
	print("RULES %s" % ("all hold" if bad == 0 else "%d broken" % bad)); quit(bad)
