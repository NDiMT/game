extends Node
## What the player wants, from fingers, mouse and keyboard or a gamepad. The game reads: move, take_look(), attack (held), pressed(name), touch.
##   move          Vector2, x right, y forward, length up to 1
##   take_look()   Vector2 radians since the last call (x to the right, y up)
##   pressed(n)    true once: "attack" "skill1" "skill2" "dodge" "use" "back"; held(n) while it is down
## BUTTONS are places at art resolution, counted from the lower right corner; ui/hud.gd draws them from here. With look=dark they are THUMBS, in points of the phone, so that a thumb finds them on every screen.
##   place(n) radius(n)   where a button is and how big       left   mirrored, for the left hand
##   taken   Rect2s that belong to the interface: a finger or a click that begins there is not ours       loose   the mouse belongs to the interface
##   wheel   {} or {from, at, t}: "use" held where there is nothing to use (only if calls is true); let go = called(kind), pulled towards one of WAYS. A short tap calls "here"
const Look := preload("res://core/look.gd")
const BUTTONS := {"attack": [44, 46, 27], "skill1": [98, 28, 17], "skill2": [100, 72, 17], "dodge": [54, 100, 16], "use": [146, 34, 15]}   # x, y, radius
const THUMBS := {"attack": [66, 70, 38], "skill1": [148, 38, 27], "skill2": [144, 104, 27], "dodge": [70, 146, 26], "use": [208, 60, 25]}
const WAYS := {"loot": PI, "here": -PI * 0.78, "help": -PI * 0.56, "run": -PI * 0.34}      # where they lie round the button (mirrored for the left hand)
const FULL := {"help": -PI * 0.5, "here": 0.0, "run": PI * 0.5, "loot": PI}                # and round the middle, for a mouse
const Kit := preload("res://dark/ui/kit.gd")
signal called(kind: String)
const KEYS := {KEY_1: "skill1", KEY_2: "skill2", KEY_SPACE: "dodge", KEY_E: "use", KEY_ESCAPE: "back"}
const PAD := {JOY_BUTTON_RIGHT_SHOULDER: "skill1", JOY_BUTTON_LEFT_SHOULDER: "skill2", JOY_BUTTON_A: "dodge", JOY_BUTTON_X: "use", JOY_BUTTON_START: "back"}
const REACH := 26.0                                            # art pixels from the middle of the stick to its end

var look: Node                                                 # core/look.gd, for the size of an art pixel
var move := Vector2.ZERO
var attack: bool: get = _attack
var touch := false                                             # the last input was a finger
var on := false                                                # only listens while a game is played
var sense := 1.0                                               # setting: speed of looking
var stick := []                                                # [start, now] at art resolution while the left thumb is down
var show_use := false                                          # set by the game when "use" would do something
var left := false                                              # setting: attack under the left thumb
var taken: Array = []
var loose := false
var calls := false
var wheel := {}
var bot: RefCounted                                            # something with drive(input) that plays instead (game/bot.gd)
var _look := Vector2.ZERO
var _down := {}
var _once := {}
var _fingers := {}                                             # index -> ["stick"] or ["look", last place] or ["button", name, last place]

func _notification(what: int) -> void: if what in [NOTIFICATION_WM_WINDOW_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED] and bot == null: clear()      # nobody will tell us when those fingers go up
func _attack() -> bool: return _down.has("attack")
func held(n: String) -> bool: return _down.has(n)
func pressed(n: String) -> bool: return _once.erase(n)
func press(n: String) -> void: _down[n] = true; _once[n] = true
func release(n: String) -> void: _down.erase(n)
func turn(v: Vector2) -> void: _look += v
func take_look() -> Vector2:
	var l := _look; _look = Vector2.ZERO
	return l
var cuts := 0                                                  # how often a finger was taken away without letting go: a pause, a lost window, a call
var _kept := []                                                # [finger, middle of its stick] that clear() took away: whoever holds the thumb forward through a door goes on walking behind it
func clear() -> void:
	for i: int in _fingers: if _fingers[i][0] == "stick" and stick: _kept = [i, stick[0]]
	cuts += 1; wheel = {}; _down.clear(); _once.clear(); _fingers.clear(); stick = []; move = Vector2.ZERO; _look = Vector2.ZERO

func _art() -> Vector2: return Kit.art(look) if Look.dark else Vector2(look.art)
func _at(p: Vector2) -> Vector2: return Kit.to_art(look, p) if Look.dark else look.to_art(p)
func place(n: String) -> Vector2:
	if not Look.dark: return Vector2(look.art.x - BUTTONS[n][0], look.art.y - BUTTONS[n][1])
	var s: Rect2 = Kit.safe(look); var k := Kit.one(look); var x: float = THUMBS[n][0] * k
	return Vector2(s.position.x + x if left else s.end.x - x, s.end.y - THUMBS[n][1] * k)
func radius(n: String) -> float: return THUMBS[n][2] * Kit.one(look) if Look.dark else BUTTONS[n][2]
func reach() -> float: return 44.0 * Kit.one(look) if Look.dark else REACH
func _mine(p: Vector2) -> bool: return taken.any(func(r: Rect2) -> bool: return r.has_point(p))
## What the wheel points at now: "" = nothing yet
func pull() -> String:
	if wheel.is_empty(): return ""
	var d: Vector2 = wheel.at - wheel.from; var far := 26.0 * Kit.one(look)
	if d.length() < far: return ""
	var best := ""; var by := 0.7; var ways: Dictionary = WAYS if wheel.thumb else FULL
	for k: String in ways: var a := absf(angle_difference(d.angle(), PI - ways[k] if left and wheel.thumb else ways[k])); if a < by: by = a; best = k
	return best
func _call(p: Vector2, thumb: bool) -> bool:                    # "use" goes down with nothing to use: the friends are meant
	if not calls or show_use: return false
	wheel = {"from": p, "at": p, "t": 0.0, "thumb": thumb}; return true
func _called() -> void:
	if wheel.is_empty(): return
	var k := pull(); var t: float = wheel.t; wheel = {}
	if k != "": called.emit(k)
	elif t < 0.3: called.emit("here")

func _input(e: InputEvent) -> void:
	if not on: return
	if e is InputEventScreenTouch:
		touch = true; var p: Vector2 = _at(e.position); if _kept and _kept[0] == e.index: _kept = []
		if e.pressed and not e.canceled:
			if _mine(p): return
			for n in BUTTONS if not loose else {}:
				if p.distance_to(place(n)) < radius(n) + (6.0 if not Look.dark else 5.0 * Kit.one(look)) and (n != "use" or show_use or calls):
					if n == "use" and _call(place(n), true): _fingers[e.index] = ["wheel"]; return
					_fingers[e.index] = ["button", n, p]; press(n); return
			if (p.x > _art().x * 0.55 if left else p.x < _art().x * 0.45):
				if not _fingers.values().any(func(f): return f[0] == "stick"): _fingers[e.index] = ["stick"]; stick = [p, p]
			else: _fingers[e.index] = ["look", p]
		elif _fingers.has(e.index):
			var f: Array = _fingers[e.index]; _fingers.erase(e.index)
			if f[0] == "stick": stick = []; move = Vector2.ZERO
			elif f[0] == "button":
				release(f[1])
				if e.canceled: cuts += 1; _once.erase(f[1])
			elif f[0] == "wheel": _called()
	elif e is InputEventScreenDrag and not _fingers.has(e.index):      # put down while a talk or a page was still open (clear() has forgotten it): it counts from here on, nobody has to lift it
		var p: Vector2 = _at(e.position); if _mine(p): return
		if (p.x > _art().x * 0.55 if left else p.x < _art().x * 0.45):
			if not _fingers.values().any(func(f): return f[0] == "stick"): _fingers[e.index] = ["stick"]; stick = [_kept[1] if _kept and _kept[0] == e.index else p, p]; _kept = []
		else: _fingers[e.index] = ["look", p]
		if _fingers.has(e.index): _input(e)
	elif e is InputEventScreenDrag and _fingers.has(e.index):
		var p: Vector2 = _at(e.position); var f: Array = _fingers[e.index]
		if f[0] == "stick":
			stick[1] = p; var d: Vector2 = p - stick[0]
			var far := reach()
			if d.length() > far: stick[0] = p - d.normalized() * far; d = p - stick[0]     # the stick follows a thumb that wanders
			var l := d.length() / far; move = Vector2.ZERO if l < 0.12 else Vector2(d.x, -d.y).normalized() * clampf((l - 0.12) / 0.7, 0.0, 1.0)
		elif f[0] == "wheel":
			if wheel: wheel.at = p
		else:                                                          # a thumb on a button may look around too
			var d: Vector2 = p - f[-1]; f[-1] = p
			if Look.dark: d /= Kit.one(look) * 2.0                          # the same way of the thumb on every screen
			_look += Vector2(d.x, -d.y) * 0.0105 * sense * (1.0 + minf(d.length() * 0.045, 0.9))
	elif e is InputEventMouseButton and not touch_soon():
		touch = false
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			if e.pressed and not loose and not _mine(_at(e.position)): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: press("attack")
			else: release("attack")
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			if e.pressed: press("skill1")
			else: release("skill1")
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and wheel: wheel.at += e.relative / (look.px * (Kit.k if Look.dark else 1))
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: _look += Vector2(e.relative.x, -e.relative.y) * 0.0024 * sense
	elif e is InputEventKey and not e.echo and KEYS.has(e.physical_keycode): touch = false; _key(KEYS[e.physical_keycode], e.pressed)
	elif e is InputEventJoypadButton and PAD.has(e.button_index): touch = false; _key(PAD[e.button_index], e.pressed)

func touch_soon() -> bool: return not _fingers.is_empty()
func _key(n: String, down: bool) -> void:
	if loose and down and n != "back": return                      # the keys belong to the cards
	if n == "use":
		if down and _call(_art() * 0.5, false): return
		if not down and wheel: _called(); return
	if down: press(n)
	else: release(n)

func _process(dt: float) -> void:
	if not on: return
	if wheel: wheel.t += dt
	if bot: bot.drive(self, dt); return
	if stick.is_empty():
		var k := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_S)))
		if Input.get_connected_joypads():
			var a := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), -Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); var b := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), -Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
			if a.length() > 0.2: k = a
			if b.length() > 0.16: _look += b * b.length() * 3.2 * sense * dt
			if Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) > 0.5:
				if not attack: press("attack")
			elif attack and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and _fingers.is_empty(): release("attack")
		move = k.limit_length(1.0)
