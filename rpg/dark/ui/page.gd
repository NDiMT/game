extends Control
## What every screen of the dark look stands on: things that can be touched, clicked or reached with the arrow keys. Each frame _draw() says with spot() or button() what there is; a tap on it calls what it stands for.
##   steps    the order of the keys; `at` is the one the keys are on, "" as long as nobody uses them
const Kit := preload("res://dark/ui/kit.gd")
const Set := preload("res://dark/ui/set.gd")
var look: Node
var deaf := false
var at := ""                                                    # where the arrow keys are
var _spots := []                                                # [id, Rect2, call] of the picture that is seen
var _new := []
var _down := {}                                                 # finger (-1 the mouse) -> id
var _over := ""                                                 # under the mouse
var _t := 0.0

func start(look_: Node) -> void:
	tell = look_.get_parent() != null and look_.get_parent().get("args") is Dictionary and look_.get_parent().args.has("spots"); name = get_script().resource_path.get_file().get_basename()
	look = look_; Kit.begin(); Set.read(); Kit.measure(look); set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	look.heard.connect(_heard); look.resized.connect(_measure); _measure()
func _measure() -> void: Kit.measure(look)
func u(css: float) -> int: return Kit.u(look, css)
func _process(dt: float) -> void: _t += dt; queue_redraw()
func first() -> void: _new = []
func last() -> void:
	_spots = _new; if not tell: return                               # tests (spots=1): what can be touched, in points of the phone
	var k := Kit.one(look); var s := JSON.stringify(_new.map(func(q: Array) -> Array: return [q[0], roundi(q[1].get_center().x / k), roundi(q[1].get_center().y / k)])); if s != _told: _told = s; print("SPOTS ", name, " ", s)
var _told := ""
static var tell := false
func spot(id: String, r: Rect2, what: Callable) -> void: _new.append([id, r, what])
func hot(id: String) -> bool: return id == at or id == _over
func pressed(id: String) -> bool: return _down.values().has(id)
func taken() -> Array: return _spots.map(func(s): return s[1])
func button(id: String, r: Rect2, t: String, what: Callable, sign := "", strong := false) -> void:      # a word on a stroke of ink between two hairs of brass; a sign alone stands on nothing
	r = Rect2(r.position.round(), r.size.round()); var on := hot(id) or pressed(id); var m := r.get_center() + (Vector2(0, 1) if pressed(id) else Vector2.ZERO)
	if t != "":
		Kit.stroke(self, r.grow_individual(8, 0, 8, 0), 0.78 if strong or on else 0.6, 26.0); if on: Kit.stroke(self, r, 0.0); Kit.glow(self, m, r.size.x * 0.45, Color(Kit.EMBER, 0.20))
		var c := Color(Kit.GOLD, 1.0 if on else 0.85 if strong else 0.32); Kit.hair(self, r.position.x, r.position.y, r.size.x, c); Kit.hair(self, r.position.x, r.end.y - 1, r.size.x, c)
	elif on: Kit.glow(self, m, r.size.x * 0.6, Color(Kit.EMBER, 0.35))
	else: Kit.glow(self, m, r.size.x * 0.62, Color(Kit.INK, 0.55))
	var font := "head" if strong and r.size.y >= u(40) and Kit.wide(t, "head") < r.size.x - 14 else "caps"; var w := Kit.wide(t, font); var i := 0.0
	if sign != "": i = Kit.size(sign).x + (6 if t != "" else 0); Kit.mid(self, sign, Vector2(m.x - (w + i) * 0.5 + Kit.size(sign).x * 0.5, m.y))
	if t != "": Kit.text(self, t, Vector2(m.x - (w - i) * 0.5, m.y + Kit.high(font) * 0.35), Color(1.12, 1.12, 1.12) if on or strong else Color(0.92, 0.92, 0.92), font)
	spot(id, r, what)

func _find(p: Vector2) -> Array:                                 # the one on top; a thumb may miss by a little
	for g: float in [0.0, 3.0]:
		for i in range(_spots.size() - 1, -1, -1): if _spots[i][1].grow(g).has_point(p): return _spots[i]
	return []
func _heard(e: InputEvent) -> void:
	if deaf or look == null or not is_visible_in_tree(): return
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED):
		var f: int = e.index if e is InputEventScreenTouch else -1; var s := _find(Kit.to_art(look, e.position)); if f >= 0: at = ""; _over = ""
		if e.pressed:
			if s: _down[f] = s[0]
			else: missed(Kit.to_art(look, e.position))
		elif _down.has(f):
			var was: String = _down[f]; _down.erase(f)
			if s and s[0] == was: s[2].call()
	elif e is InputEventMouseMotion and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED: var s := _find(Kit.to_art(look, e.position)); _over = s[0] if s else ""; at = ""
	elif e is InputEventKey and e.pressed: _keyed(e)
	elif e is InputEventJoypadButton and e.pressed: _pad(e.button_index)
func missed(_p: Vector2) -> void: pass                             # a tap beside everything
func _pad(b: int) -> void:
	match b:
		JOY_BUTTON_DPAD_LEFT: go(Vector2.LEFT)
		JOY_BUTTON_DPAD_RIGHT: go(Vector2.RIGHT)
		JOY_BUTTON_DPAD_UP: go(Vector2.UP)
		JOY_BUTTON_DPAD_DOWN: go(Vector2.DOWN)
		JOY_BUTTON_A: hit()
		JOY_BUTTON_B: back()
func _keyed(e: InputEventKey) -> void:
	match e.keycode:
		KEY_LEFT: go(Vector2.LEFT)
		KEY_RIGHT: go(Vector2.RIGHT)
		KEY_UP: go(Vector2.UP)
		KEY_DOWN: go(Vector2.DOWN)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE: if not e.echo: hit()
		KEY_ESCAPE: if not e.echo: back()
func back() -> void: pass
func hit() -> void: for s in _spots: if s[0] == at: s[2].call(); return
func go(d: Vector2) -> void:                                      # to the next one that way
	var from: Rect2 = Rect2(Kit.art(look) * 0.5 - d * Kit.art(look).x, Vector2.ZERO); var ok := false
	for s in _spots: if s[0] == at: from = s[1]; ok = true
	if not ok and _spots: at = _spots[0][0]; return
	var best := INF
	for s in _spots:
		if s[0] == at: continue
		var v: Vector2 = s[1].get_center() - from.get_center(); var a := v.dot(d); var b := absf(v.dot(d.orthogonal()))
		if a > 4.0 and a + b * 2.5 < best: best = a + b * 2.5; at = s[0]
