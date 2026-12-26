extends SceneTree
# The rules of the thumb, proven without drawing: godot --headless --fixed-fps 60 --path . -s tools/rules_check.gd   (also at 15 and 120)
# Each case begins the level anew, plays real touches, and says what must be true at its end. Lengths are parts of the screen's height.
var g; var x := 0.8; var y := 0.8; var bad := 0; var jump := 0.0; var gap := 0.0
func _initialize() -> void: seed(7); _run.call_deferred()
func H() -> float: return g.get_viewport().get_visible_rect().size.y
func ev(kind: String, id := 77) -> void:
	var p := Vector2(g.get_viewport().get_visible_rect().size.x * x, y * H()); var e: InputEvent
	if kind == "drag": e = InputEventScreenDrag.new()
	else: e = InputEventScreenTouch.new(); e.pressed = kind == "down"; e.canceled = kind == "cancel"
	e.index = id; e.position = p; g._unhandled_input(e)
func wait(t: float) -> void:
	var a: float = g.now; while g.now < a + t: var b: float = g.pl; await process_frame; jump = maxf(jump, absf(g.pl - b) / maxf(g.get_process_delta_time(), 0.001) if g.done else 0.0); gap = maxf(gap, minf(absf(g.pos.y - g.FLOOR), absf(g.pos.y - g.pl)) if g.body.air >= 0.0 else 0.0)      # (gap: in a leap, how far she is ever from both the floor and the hand)
func move(d: float, t: float) -> void:                                        # the finger goes up by d in t seconds
	var a: float = g.now; var y0 := y; while g.now < a + t: await process_frame; y = y0 - d * clampf((g.now - a) / t, 0.0, 1.0); ev("drag")
func aside(d: float, t: float) -> void:                                       # the finger goes to the right by d of the width
	x = 0.5 - d * 0.5; y = 0.7; ev("down"); await process_frame; var a: float = g.now; var x0 := x; while g.now < a + t: await process_frame; x = x0 + d * clampf((g.now - a) / t, 0.0, 1.0); ev("drag")
	ev("up"); x = 0.8
func stroke(d: float, t: float, from := 0.85) -> void: y = from; ev("down"); await process_frame; await move(d, t); ev("up")
func tap(n: String) -> void: g._tap(g.cam.unproject_position(g.L.palm if n == "hand" else g.place(n) + Vector3(0, 0.5, 0)))
func say(n: String, ok: bool, more := "") -> void: bad += int(not ok); print("%s %s   (sea %.2f, hand %.2f, at %s, lost %d) %s" % ["ok " if ok else "BAD", n, g.sea, g.pl, g.at, g.deaths, more])
func anew() -> void:
	if g: g.queue_free(); await process_frame
	g = load("res://main.tscn").instantiate(); root.add_child(g); await wait(2.5)
func to(s: float) -> void: g.want = s; await wait(0.4)
func on_hand() -> void: await anew(); await to(-0.03); tap("hand"); await wait(1.6)
func _run() -> void:                                                            # PART=1, 2 or 3 plays a third of them, so that three may run side by side
	var p := OS.get_environment("PART")
	if p in ["", "1"]: await _part1()
	if p in ["", "2"]: await _part2()
	if p in ["", "3"]: await _part3()
	print("RULES %s" % ("all hold" if bad == 0 else "%d broken" % bad)); quit(bad)
func _part1() -> void:
	var s := 0.0
	await anew(); await stroke(0.30, 0.22); await wait(0.9); say("a quick stroke lifts the sea past the balcony, nothing stops it", g.sea > 2.0); say("she has gone in at her door meanwhile", g.at == "door" and g.deaths == 0)
	await to(-0.5); await wait(0.8); say("and comes out when the sea has gone", g.at == "balcony" and g.hero.visible)
	await anew(); await stroke(0.12, 0.12); await process_frame; await process_frame; s = g.want; await wait(0.12); say("after a flick the sea is at rest within 0.12 s", absf(g.sea - s) < 0.35, "%.2f from its place" % absf(g.sea - s))
	await anew(); s = g.sea; await stroke(0.12, 1.2); await wait(0.3); say("a slow finger moves it just as far as itself", absf(g.sea - s - 0.12 * g.cam.size / 0.866 * 1.05) < 0.45, "%.2f" % (g.sea - s))
	await anew(); await to(-0.4); y = 0.6; ev("down"); await move(0.0101, 0.2); ev("up"); await wait(0.7); say("let go near the balcony's level, it comes to rest there", absf(g.sea + 0.03) < 0.1)
	await anew(); tap("hand"); await stroke(0.35, 4.5); await wait(0.5); say("told beforehand, she steps onto the hand as it comes up, and it carries her", g.at == "hand" and g.deaths == 0 and g.pl > 3.0)
	await anew(); tap("hand"); gap = 0.0; await stroke(0.35, 0.9); await wait(1.0); say("it rushes past: she stays, and goes in at her door", g.at == "door" and g.deaths == 0 and gap < 0.1, "gap %.2f" % gap)
func _part2() -> void:
	var s := 0.0
	await anew(); await to(-0.03); tap("hand"); await wait(0.45); gap = 0.0; await stroke(0.35, 0.18); await wait(1.4); say("the sea shot up in the middle of her step: she is on the hand, or back; not lost, and does not fly", g.at in ["hand", "door"] and g.deaths == 0 and gap < 1.3, "gap %.2f" % gap)
	await anew(); await to(-0.03); tap("hand"); await wait(0.1); await stroke(0.35, 0.18); await wait(1.4); say("shot up before her step: she turns back, or is on it; not lost", g.deaths == 0 and not g.way)
	await on_hand(); await to(4.0); y = 0.3; ev("down"); await move(-0.5, 0.8); await wait(0.3); say("the hand let down under her: she is lost", g.deaths == 1); await wait(2.6); say("and back within 2.6 s", g.lost < 0.0)
	await move(0.3, 0.8); await wait(0.2); say("the finger that never left the glass lifts the sea again", g.sea > -4.0)
	await on_hand(); await to(7.86); tap("gate"); await wait(1.7); y = 0.3; ev("down"); jump = 0.0; await move(-0.3, 1.2); await wait(2.5); say("the sea let down as she goes in: the end comes, the hand never leaps", g.done and jump < 12.0, "%.1f u/s" % jump)
func _part3() -> void:
	var s := 0.0
	await anew(); s = g.sea; await aside(0.6, 0.5); say("a finger drawn sideways turns the eye and leaves the sea", absf(g.turn) > 0.8 and absf(g.sea - s) < 0.01, "turned %.2f" % g.turn)
	await anew(); for i in 3: await aside(-0.75, 0.4); await wait(0.15)
	await wait(1.5); var q := absf(g.turn / (PI * 0.5) - roundf(g.turn / (PI * 0.5))); say("three strokes take it round; near a corner it comes to rest in it, else where it is left", absf(g.turn) > 4.0 and absf(g.tv) < 0.01 and (q < 0.02 or q > 0.15), "turned %.2f" % g.turn)
	await to(-0.03); tap("hand"); await wait(1.8); say("and from there too a tap finds the hand", g.at == "hand")
	await anew(); y = 0.8; ev("down"); await move(0.06, 0.3); ev("down", 5); await move(0.1, 0.3); say("a palm on the glass does not take the sea away", g.sea > -3.2)
	await anew(); await to(-0.03); y = g.cam.unproject_position(g.L.palm).y / H(); ev("down"); ev("cancel"); await wait(0.4); say("a touch the phone takes back is no tap", not g.way and g.at == "balcony")
