extends Node
## What the player wants, from fingers, mouse, keyboard and pad. play/me.gd reads it; who plays by itself (core/bot.gd, tools) writes the same words.
##   move            Vector2, x right, y away from the eye, length up to 1, as seen on the glass
##   held(n) pressed(n) press(n) release(n) released(n)     "act" the big button, "swing" the shovel, "back"; pressed() and released() are true once
##   drag            Vector2, points from where the thumb came down on "act" to where it is (y down); with the mouse: from aim_from (pixels, me.gd sets it) to the pointer; with keys and pad the stick. Zero: no drag
##   dragged         the thumb has left the middle since it came down     taps: short touches elsewhere
##   stick           [start, now] while the left thumb is down, for the face to draw     finger   the last input was a finger
## Who gets a finger: first the face (its touch() says yes: pages, pills), then left of LEFT = the stick wherever the thumb comes down, right of it the nearer of "act" and "swing": a right thumb never misses.
const LEFT := 0.45
const REACH := 42.0                                             # points from the middle of the stick to its end
const SHORT := 260                                              # ms
const DEAD := 13.0                                              # points: less is no drag
const THUMB := ["act", "swing"]
const KEYS := {KEY_SPACE: "act", KEY_E: "act", KEY_ENTER: "act", KEY_F: "swing", KEY_J: "swing", KEY_SHIFT: "swing", KEY_ESCAPE: "back"}
const PAD := {JOY_BUTTON_A: "act", JOY_BUTTON_X: "swing", JOY_BUTTON_B: "swing", JOY_BUTTON_START: "back"}
var face: Node
var on := false
var move := Vector2.ZERO
var drag := Vector2.ZERO
var dragged := false
var aim_from := Vector2.ZERO
var taps: Array = []
var stick := []
var finger := false
var mouse := false                                              # aims with the pointer
var bot: Object
var _down := {}
var _once := {}
var _up := {}
var _f := {}                                                    # finger -> {what, from, at, t}
func held(n: String) -> bool: return _down.has(n)
func pressed(n: String) -> bool: return _once.erase(n)
func released(n: String) -> bool: return _up.erase(n)
func press(n: String) -> void:
	if not _down.has(n): _once[n] = true; _up.erase(n); if n == "act": drag = Vector2.ZERO; dragged = false
	_down[n] = true
func release(n: String) -> void:
	if _down.erase(n): _up[n] = true
func clear() -> void: _down.clear(); _once.clear(); _up.clear(); _f.clear(); stick = []; move = Vector2.ZERO; drag = Vector2.ZERO; dragged = false; taps.clear()
func _notification(what: int) -> void: if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED] and bot == null: clear()
static func unit() -> float: return maxf(1.0, DisplayServer.window_get_size().y / 390.0) if not OS.has_feature("web") else maxf(0.5, float(JavaScriptBridge.get_interface("window").devicePixelRatio))      # pixels of a point
func _input(e: InputEvent) -> void:
	if bot and (face == null or face.page == ""): return
	if e is InputEventScreenTouch: finger = true; mouse = false; _point(e.index, 0 if e.pressed else 2, e.position)
	elif e is InputEventScreenDrag: _point(e.index, 1, e.position)
	elif e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_LEFT:
			finger = false; mouse = true
			if e.pressed:
				if face and face.touch(-1, 0, e.position): _f[-1] = {"what": "face"}
				elif on: _f[-1] = {"what": "mouse"}; press("act"); _pointer(e.position)
			elif _f.has(-1):
				var w: String = _f[-1].what; _f.erase(-1)
				if w == "face": face.touch(-1, 2, e.position)
				else: release("act")
		elif e.button_index == MOUSE_BUTTON_RIGHT and on:
			if e.pressed: press("swing")
			else: release("swing")
	elif e is InputEventMouseMotion:
		if _f.has(-1) and _f[-1].what == "face": face.touch(-1, 1, e.position)
		elif _f.has(-1): _pointer(e.position)
		elif face and not finger: face.hover(e.position)
	elif e is InputEventKey and not e.echo:
		var k: Key = e.physical_keycode if e.physical_keycode else e.keycode; finger = false
		if face and face.key(k, e.pressed): return
		if KEYS.has(k):
			if e.pressed: mouse = false; press(KEYS[k])
			else: release(KEYS[k])
	elif e is InputEventJoypadButton and PAD.has(e.button_index):
		finger = false; mouse = false; if face and face.key(KEY_ENTER if PAD[e.button_index] == "act" else KEY_ESCAPE, e.pressed) and face.page != "": return
		if e.pressed: press(PAD[e.button_index])
		else: release(PAD[e.button_index])
func _pointer(p: Vector2) -> void: drag = (p - aim_from) / unit() if aim_from != Vector2.ZERO else Vector2.ZERO; dragged = dragged or drag.length() > DEAD
func _spot(p: Vector2) -> String:
	if face == null: return ""
	var s: Dictionary = face.spots(); var best := INF; var o := ""
	for n: String in THUMB: if s.has(n): var l: float = s[n].get_center().distance_to(p) / (s[n].size.x * 0.5); if l < best: best = l; o = n
	return o
func _point(i: int, phase: int, p: Vector2) -> void:
	if phase == 0:
		if _f.has(i): _point(i, 2, _f[i].get("at", p))            # the browser kept the end of this finger to itself
		var q := {"what": "", "from": p, "at": p, "t": Time.get_ticks_msec(), "far": 0.0}; _f[i] = q
		if face and face.touch(i, 0, p): q.what = "face"; return
		if not on: return
		if p.x < DisplayServer.window_get_size().x * LEFT:
			if stick.is_empty(): q.what = "stick"; stick = [p, p]
		else:
			var n := _spot(p); if n != "" and not held(n): q.what = n; press(n)
		return
	if not _f.has(i):
		if phase == 2: return
		_f[i] = {"what": "", "from": p, "at": p, "t": 0, "far": 0.0}      # it lay on the glass before a page closed: it counts from here on
	if phase == 1 and _f[i].what == "" and on and stick.is_empty() and p.x < DisplayServer.window_get_size().x * LEFT and (face == null or face.page == ""): _f[i].what = "stick"; stick = [_f[i].at, p]
	var f: Dictionary = _f[i]; f.at = p; f.far = maxf(f.far, p.distance_to(f.from)); var u := unit()
	if f.what == "face": face.touch(i, phase, p)
	if phase == 2:
		_f.erase(i)
		match f.what:
			"act", "swing": release(f.what)
			"stick": stick = []; move = Vector2.ZERO
		if f.what in ["stick", ""] and f.far < 12.0 * u and Time.get_ticks_msec() - f.t < SHORT: taps.append(p)
		return
	match f.what:
		"stick":
			var v: Vector2 = p - stick[0]; if v.length() > REACH * u: stick[0] = p - v.normalized() * REACH * u; v = p - stick[0]      # the middle comes along
			stick[1] = p; v /= REACH * u; move = Vector2(v.x, -v.y) if v.length() > 0.16 else Vector2.ZERO
		"act": drag = (p - f.from) / u; dragged = dragged or drag.length() > DEAD
func poll(dt: float) -> void:                                    # the game calls this once a frame
	if bot: bot.drive(self, dt); return
	if not on or stick or (face and face.typing()): return
	var k := func(a: Key, b: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
	var l := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), -Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); if l.length() < 0.25: l = Vector2.ZERO
	move = (Vector2(k.call(KEY_D, KEY_RIGHT) - k.call(KEY_A, KEY_LEFT), k.call(KEY_W, KEY_UP) - k.call(KEY_S, KEY_DOWN)) + l).limit_length()
	if held("act") and not finger and not mouse:                 # keys and pad aim with what walks, the pad with its right stick too
		var r := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)); var a := r if r.length() > 0.35 else Vector2(move.x, -move.y)
		if a.length() > 0.35: drag = a.normalized() * 60.0; dragged = true
