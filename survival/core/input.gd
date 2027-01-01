extends Node
## What the player wants, from fingers, mouse and keyboard. play/me.gd and play/eye.gd read it; who plays by itself (play/bot.gd, tools) writes the same words.
##   move            Vector2, x right, y away from the eye, length up to 1, as seen on the glass
##   held(n) pressed(n) press(n) release(n)     "act" "strike" "guard" "step" "skill1" "skill2" "pack" "back"; pressed() is true once
##   take_turn() take_zoom()    radians / factor since the last call        taps: [Vector2, ...] places on the glass touched shortly: walk there, do that
##   stick           [start, now] while the left thumb is down, for the face to draw     finger   the last input was a finger
## Who gets a finger: first the face (its touch() says yes: pockets, pages), then the spots "act" and "strike" (face.spots()), then the land: left of LEFT = the stick wherever the thumb comes down, the rest turns the eye; two fingers there pinch; any short one is a tap.
const LEFT := 0.42
const REACH := 46.0                                             # points from the middle of the stick to its end
const SHORT := 260                                              # ms
const THUMB := ["act", "strike", "guard", "step", "skill1", "skill2"]   # round spots of the right thumb; it may slide from one to the next without lifting
const KEYS := {KEY_SPACE: "act", KEY_E: "act", KEY_F: "strike", KEY_J: "strike", KEY_K: "guard", KEY_L: "step", KEY_SHIFT: "step", KEY_R: "skill1", KEY_T: "skill2", KEY_G: "pack", KEY_ESCAPE: "back"}
var face: Node
var on := false                                                 # listens for the land only while a world is played
var move := Vector2.ZERO
var taps: Array = []
var stick := []
var finger := false
var bot: Object                                                 # something with drive(input, dt) that plays instead
var _down := {}
var _once := {}
var _turn := 0.0
var _zoom := 1.0
var _f := {}                                                    # finger -> {what, from, at, t}
func held(n: String) -> bool: return _down.has(n)
func pressed(n: String) -> bool: return _once.erase(n)
func press(n: String) -> void: _down[n] = true; _once[n] = true
func release(n: String) -> void: _down.erase(n)
func take_turn() -> float: var t := _turn; _turn = 0.0; return t
func take_zoom() -> float: var t := _zoom; _zoom = 1.0; return t
func clear() -> void: _down.clear(); _once.clear(); _f.clear(); stick = []; move = Vector2.ZERO; taps.clear()
func _notification(what: int) -> void: if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED] and bot == null: clear()
static func unit() -> float: return maxf(1.0, DisplayServer.window_get_size().y / 390.0) if not OS.has_feature("web") else maxf(0.5, float(JavaScriptBridge.get_interface("window").devicePixelRatio))      # pixels of a point
func _input(e: InputEvent) -> void:
	if bot and (face == null or face.page == ""): return
	if e is InputEventScreenTouch: finger = true; _point(e.index, 0 if e.pressed else 2, e.position)
	elif e is InputEventScreenDrag: _point(e.index, 1, e.position)
	elif e is InputEventMouseButton:
		match e.button_index:
			MOUSE_BUTTON_LEFT: finger = false; _point(-1, 0 if e.pressed else 2, e.position)
			MOUSE_BUTTON_RIGHT: if e.pressed: _f[-2] = {"what": "turn", "from": e.position, "at": e.position, "t": 0, "far": 99.0}
			else: _f.erase(-2)
			MOUSE_BUTTON_WHEEL_UP: _zoom *= 0.93
			MOUSE_BUTTON_WHEEL_DOWN: _zoom *= 1.07
	elif e is InputEventMouseMotion:
		for i in [-1, -2]: if _f.has(i): _point(i, 1, e.position)
		if not _f.has(-1) and face and not finger: face.hover(e.position)
	elif e is InputEventKey and not e.echo:
		var k: Key = e.physical_keycode if e.physical_keycode else e.keycode
		if face and face.key(k, e.pressed): return
		if KEYS.has(k): if e.pressed: press(KEYS[k])
		else: release(KEYS[k])
func _spot(p: Vector2) -> String:
	if face == null: return ""
	var s: Dictionary = face.spots(); var best := INF; var o := ""
	for n: String in THUMB: if s.has(n): var l: float = s[n].get_center().distance_to(p) / (s[n].size.x * 0.5); if l < 1.15 and l < best: best = l; o = n
	return o
func _point(i: int, phase: int, p: Vector2) -> void:
	if phase == 0:
		var q := {"what": "", "from": p, "at": p, "t": Time.get_ticks_msec(), "far": 0.0}; _f[i] = q
		if face and face.touch(i, 0, p): q.what = "face"; return
		if not on: return
		var n := _spot(p); if n != "": q.what = n; press(n); return
		if p.x < DisplayServer.window_get_size().x * LEFT and i >= 0 and stick.is_empty(): q.what = "stick"; stick = [p, p]
		else: q.what = "turn"
		return
	if not _f.has(i): return
	var f: Dictionary = _f[i]; var d: Vector2 = p - f.at; f.at = p; f.far = maxf(f.far, p.distance_to(f.from)); var u := unit()
	if f.what in THUMB and phase == 1: var n := _spot(p); if n != "" and n != f.what and n != "act" and f.what != "act": release(f.what); f.what = n; press(n)
	if f.what == "face": face.touch(i, phase, p)
	if phase == 2:
		_f.erase(i)
		match f.what:
			"act", "strike", "guard", "step", "skill1", "skill2": release(f.what)
			"stick": stick = []; move = Vector2.ZERO
		if f.what in ["stick", "turn"] and i != -2 and f.far < 12.0 * u and Time.get_ticks_msec() - f.t < SHORT: taps.append(p)
		return
	match f.what:
		"stick":
			var v: Vector2 = p - stick[0]; if v.length() > REACH * u: stick[0] = p - v.normalized() * REACH * u; v = p - stick[0]      # the middle comes along
			stick[1] = p; v /= REACH * u; move = Vector2(v.x, -v.y) if v.length() > 0.16 else Vector2.ZERO
		"turn":
			var other: Array = _f.keys().filter(func(k: int) -> bool: return k != i and _f[k].what == "turn")
			if other: var o: Vector2 = _f[other[0]].at; _zoom *= clampf((p - d).distance_to(o) / maxf(20.0, p.distance_to(o)), 0.8, 1.25)
			elif f.far > 8.0 * u: _turn -= d.x / u * 0.0062
func poll(dt: float) -> void:                                    # the game calls this once a frame
	if bot: bot.drive(self, dt); return
	if not on or stick or (face and face.typing()): return
	var k := func(a: Key, b: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
	move = Vector2(k.call(KEY_D, KEY_RIGHT) - k.call(KEY_A, KEY_LEFT), k.call(KEY_W, KEY_UP) - k.call(KEY_S, KEY_DOWN)).limit_length(); _turn += (k.call(KEY_Z, KEY_Q) - k.call(KEY_X, KEY_C)) * dt * 2.2
