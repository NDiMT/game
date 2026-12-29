extends "res://dark/ui/pages.gd"
## The title: the name over the hill, the sky and the cathedral, one tap to go on. page: title sure settings. chosen("old" | "new")
const TITLE := "THE LOW SKY"                                     # the forged picture of it: dark/ui/bake/bake.py title()
signal chosen(what: String)
const Backdrop := preload("res://dark/ui/backdrop.gd")
const Save := preload("res://rpg/save.gd")
var page := "title"
var note := ""
var room: Node3D
var _old := {}
var _got := false
func setup(look_: Node, note_ := "") -> void:
	var top: Node = look_.get_parent(); var args: Dictionary = top.args if top and top.get("args") is Dictionary else {}
	if args.has("dpr"): Kit.dpr = float(args.dpr)
	if args.has("shot"): Set.on = false
	start(look_); note = note_; input = top.input if top else null; Set.apply(look, input); _old = Save.read()
func at_door() -> bool: return page == "title"
func _process(dt: float) -> void:
	super(dt); if room == null: room = Backdrop.show_in(look)
	if fmod(_t, 1.0) < dt and page == "title" and _old.is_empty(): _old = Save.read()                     # the page's store may answer late
func turn(p: String) -> void: page = p; at = ""; note = ""
func back() -> void: if page != "title": turn("title")
func _exit_tree() -> void: Backdrop.clear()                         # the book and the game have the eye now
func _draw() -> void:
	first(); var s: Rect2 = Kit.safe(look); var a := Kit.art(look); var m := roundf(a.x * 0.5)
	match page:
		"settings": dark(0.72); corner(back); var w := minf(s.size.x - 2.0 * (maxf(u(44), 34.0) + u(12)), u(470)); settings(Rect2(roundf(m - w * 0.5), s.position.y + u(6), w, s.size.y - u(12)))
		"sure":
			dark(0.6); corner(back); var bh := maxf(u(52), 34.0); var w := u(180); var y := roundf(a.y * 0.42); Kit.text(self, "Begin again?", Vector2(m, y), Color(1.1, 1.1, 1.1), "head", 1); Kit.text(self, "The grave you had will be dug over.", Vector2(m, y + Kit.line("aside") * 1.3), Kit.BONE, "aside", 1)
			button("no", Rect2(m - w - u(10), s.end.y - bh - u(34), w, bh), "Never mind", back); button("new", Rect2(m + u(10), s.end.y - bh - u(34), w, bh), "Begin again", chosen.emit.bind("new"), "", true)
		_: _title(s, a, m)
	last()
func _title(s: Rect2, a: Vector2, m: float) -> void:
	var k := clampf(_t * 0.8 - 0.2, 0.0, 1.0); Kit.shade(self, Rect2(0, a.y * 0.58, a.x, a.y * 0.42), 0.0, 0.62); Kit.shade(self, Rect2(0, 0, a.x, a.y * 0.5), 0.55, 0.0)
	var z: Vector2 = Kit.size("title"); var w := roundf(minf(z.x, s.size.x * 0.72)); var r := Rect2(Vector2(roundf(m - w * 0.5), roundf(s.position.y + a.y * 0.09)), Vector2(w, roundf(z.y * w / z.x))); Kit.part(self, "title", Rect2(Vector2.ZERO, z), r, Color(1, 1, 1, k)); accessibility_name = TITLE
	var y := r.end.y + u(4); Kit.hair(self, m - u(110), y, u(220), Color(Kit.GOLD, 0.8 * k)); Kit.stud(self, Vector2(m, y + 0.5), u(3), Color(Kit.GOLD, k))
	var bh := maxf(u(52), 34.0); var bw := u(200); var by := s.end.y - bh - u(20); var i := maxf(u(48), 34.0)
	if _old:
		button("begin", Rect2(m - bw - u(10), by, bw, bh), "Begin again", turn.bind("sure")); button("old", Rect2(m + u(10), by, bw, bh), "Go on", chosen.emit.bind("old"), "", true); Kit.text(self, str(_old.get("title", "")), Vector2(m + u(10) + bw * 0.5, by - u(9)), Kit.BONE, "aside", 1)
	else: button("new", Rect2(m - bw * 0.5, by, bw, bh), "Begin", chosen.emit.bind("new"), "", true)
	button("settings", Rect2(s.end.x - i, s.end.y - i, i, i), "", turn.bind("settings"), "p:cog@26"); if OS.has_feature("web") and Save.where() == "": button("paste", Rect2(s.position.x, by, u(110), bh), "Paste game", _paste)
	if note != "": Kit.tag(self, note, Vector2(m, by - u(34)), Kit.EMBER)
func _paste() -> void:                                            # a page that keeps nothing: the letters one has copied
	var d := Save.from_code(DisplayServer.clipboard_get()); if d.is_empty(): note = "Copy the letters of your game first"; return
	_old = d; Save.write(d); note = "There you are"
