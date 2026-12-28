extends Control
## The door to the game: alone, open a room, join one by its four letters. Placeholder for INTERFACE; keep the signal.
signal chosen(what: String, code: String)                      # "alone" "open" "join"
const Files := preload("res://core/files.gd")
const KEYS := "ABCDEFGHJKLMNPQRSTUVWXYZ"
var look: Node
var note := ""
var typing := false
var code := ""
var busy := false:
	set(b): busy = b; if _d: _d.busy = b
var _d: Control                                                 # with look=dark: dark/ui/front.gd
var _spots := {}

func setup(look_: Node, note_ := "") -> void:
	if preload("res://core/look.gd").dark: set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _d = load("res://dark/ui/front.gd").new(); add_child(_d); _d.setup(look_, note_); _d.chosen.connect(chosen.emit); return
	look = look_; look.heard.connect(_heard); note = note_; set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func say(t: String) -> void: note = t; if _d: _d.note = t                      # while busy
func at_door() -> bool: return _d.page == "title" if _d else not typing
func _process(_dt: float) -> void: if look: queue_redraw()
func _box(n: String, r: Rect2, t: String, big := true) -> void:
	_spots[n] = r; var c: Array = look.pal; draw_rect(r.grow(1), c[0]); draw_rect(r, c[3])
	var f := Files.font("Jacquard24" if big else "Jersey10"); var s := 22 if big else 19; var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	draw_string(f, (r.position + Vector2((r.size.x - w) * 0.5, r.size.y * 0.5 + (6 if big else 5))).round(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c[0])
func _line(t: String, y: float, s: int, font := "Jersey10", c := 3) -> void:
	var f := Files.font(font); var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	draw_string(f, Vector2(roundf((size.x - w) * 0.5), roundf(y)), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, look.pal[c])
func _draw() -> void:
	if look == null: return
	_spots.clear(); var m := size.x * 0.5
	if typing:
		_line("Four letters", 25, 22, "Jacquard24")
		for i in 4:
			var r := Rect2(m - 62 + i * 32, 34, 28, 30); draw_rect(r, look.pal[0]); draw_rect(r, look.pal[3], false, 1.0)
			if i < code.length(): draw_string(Files.font("Jersey10"), r.position + Vector2(6, 25), code[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 37, look.pal[3])
		for i in KEYS.length(): _box(KEYS[i], Rect2(m - 146 + i % 12 * 24.5, 78 + i / 12 * 28, 22, 24), KEYS[i], false)
		_box("wipe", Rect2(m - 146, 140, 70, 24), "back", false)
	else:
		_line("Dead Party", 62, 43, "Jacquard24")
		if busy: _line(note, 110, 19)
		else:
			_box("alone", Rect2(m - 150, 96, 92, 34), "Alone"); _box("open", Rect2(m - 46, 96, 92, 34), "Open"); _box("join", Rect2(m + 58, 96, 92, 34), "Join")
			_line(note, 156, 19, "Jersey10", 2)
func _heard(e: InputEvent) -> void:
	if busy or look == null: return
	if e is InputEventKey and e.pressed and typing:
		if e.keycode == KEY_BACKSPACE: _hit("wipe")
		elif KEYS.contains(char(e.unicode).to_upper()) and e.unicode > 0: _hit(char(e.unicode).to_upper())
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) and not (e is InputEventScreenTouch and e.pressed): return
	var p: Vector2 = look.to_art(e.position)
	for n in _spots: if _spots[n].grow(2).has_point(p): _hit(n); return
func _hit(n: String) -> void:
	match n:
		"join": typing = true; code = ""
		"alone", "open": chosen.emit(n, "")
		"wipe":
			if code == "": typing = false
			else: code = code.left(-1)
		_:
			if code.length() < 4: code += n
			if code.length() == 4: typing = false; chosen.emit("join", code)
