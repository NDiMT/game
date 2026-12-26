extends Node
## What the player wants, from fingers, mouse and keyboard or a gamepad. The game reads: move, take_look(), attack (held), pressed(name), touch.
##   move          Vector2, x right, y forward, length up to 1
##   take_look()   Vector2 radians since the last call (x to the right, y up)
##   pressed(n)    true once: "attack" "skill1" "skill2" "dodge" "use" "back"; held(n) while it is down
## BUTTONS are places at art resolution, counted from the lower right corner; ui/hud.gd draws them from here.
const Look := preload("res://core/look.gd")
const BUTTONS := {"attack": [44, 46, 27], "skill1": [98, 28, 17], "skill2": [100, 72, 17], "dodge": [54, 100, 16], "use": [146, 34, 15]}   # x, y, radius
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
var bot: RefCounted                                            # something with drive(input) that plays instead (game/bot.gd)
var _look := Vector2.ZERO
var _down := {}
var _once := {}
var _fingers := {}                                             # index -> ["stick"] or ["look", last place] or ["button", name, last place]

func _attack() -> bool: return _down.has("attack")
func held(n: String) -> bool: return _down.has(n)
func pressed(n: String) -> bool: return _once.erase(n)
func press(n: String) -> void: _down[n] = true; _once[n] = true
func release(n: String) -> void: _down.erase(n)
func turn(v: Vector2) -> void: _look += v
func take_look() -> Vector2:
	var l := _look; _look = Vector2.ZERO
	return l
func clear() -> void: _down.clear(); _once.clear(); _fingers.clear(); stick = []; move = Vector2.ZERO; _look = Vector2.ZERO

func place(n: String) -> Vector2: return Vector2(look.art.x - BUTTONS[n][0], look.art.y - BUTTONS[n][1])

func _input(e: InputEvent) -> void:
	if not on: return
	if e is InputEventScreenTouch:
		touch = true; var p: Vector2 = look.to_art(e.position)
		if e.pressed and not e.canceled:
			for n in BUTTONS:
				if p.distance_to(place(n)) < BUTTONS[n][2] + 6 and (n != "use" or show_use): _fingers[e.index] = ["button", n, p]; press(n); return
			if p.x < look.art.x * 0.45:
				if not _fingers.values().any(func(f): return f[0] == "stick"): _fingers[e.index] = ["stick"]; stick = [p, p]
			else: _fingers[e.index] = ["look", p]
		elif _fingers.has(e.index):
			var f: Array = _fingers[e.index]; _fingers.erase(e.index)
			if f[0] == "stick": stick = []; move = Vector2.ZERO
			elif f[0] == "button": release(f[1])
	elif e is InputEventScreenDrag and _fingers.has(e.index):
		var p: Vector2 = look.to_art(e.position); var f: Array = _fingers[e.index]
		if f[0] == "stick":
			stick[1] = p; var d: Vector2 = p - stick[0]
			if d.length() > REACH: stick[0] = p - d.normalized() * REACH; d = p - stick[0]     # the stick follows a thumb that wanders
			var l := d.length() / REACH; move = Vector2.ZERO if l < 0.12 else Vector2(d.x, -d.y).normalized() * clampf((l - 0.12) / 0.7, 0.0, 1.0)
		else:                                                          # a thumb on a button may look around too
			var d: Vector2 = p - f[-1]; f[-1] = p
			_look += Vector2(d.x, -d.y) * 0.0105 * sense * (1.0 + minf(d.length() * 0.045, 0.9))
	elif e is InputEventMouseButton and not touch_soon():
		touch = false
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			if e.pressed: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed: press("attack")
			else: release("attack")
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			if e.pressed: press("skill1")
			else: release("skill1")
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: _look += Vector2(e.relative.x, -e.relative.y) * 0.0024 * sense
	elif e is InputEventKey and not e.echo and KEYS.has(e.physical_keycode): touch = false; _key(KEYS[e.physical_keycode], e.pressed)
	elif e is InputEventJoypadButton and PAD.has(e.button_index): touch = false; _key(PAD[e.button_index], e.pressed)

func touch_soon() -> bool: return not _fingers.is_empty()
func _key(n: String, down: bool) -> void:
	if down: press(n)
	else: release(n)

func _process(dt: float) -> void:
	if not on: return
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
