extends "res://dark/ui/pages.gd"
## The title of UNBURIED: the name over a living room, one tap to go on. page: title sure settings code. A stand-in until the interface is made: rpg/ui/ belongs to UI in PLAN.md. chosen("old" | "new")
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
	if room and is_instance_valid(room): room.who = -1; if _t > 2.0: room.cast()
	if fmod(_t, 1.0) < dt and page == "title" and _old.is_empty(): _old = Save.read()                     # the page's store may answer late
func turn(p: String) -> void: page = p; at = ""; note = ""
func back() -> void: if page != "title": turn("title")
func _shade(y: float, h: float) -> void: for i in 8: Kit.fill(self, Rect2(0, y + h * i / 8.0, Kit.art(look).x, ceilf(Kit.art(look).y - y - h * i / 8.0)), Color(0.01, 0.01, 0.015, 0.19 * i / 8.0 * 1.0 + 0.02))
func _draw() -> void:
	first(); var s: Rect2 = Kit.safe(look); var a := Kit.art(look); var m := roundf(a.x * 0.5); var bh := maxf(u(48), 34.0); var i := maxf(u(44), 34.0)
	match page:
		"settings": dark(0.6); corner(back); var w := minf(s.size.x - 2 * i - 20, 320.0); var r := Rect2(roundf(m - w * 0.5), s.position.y, w, s.size.y); Kit.hang(self, Rect2(r.position + Vector2(0, 7), r.size - Vector2(0, 7))); Kit.rod(self, r.position.x - 5, r.position.y, w + 10, "iron"); settings(Rect2(r.position + Vector2(18, 18), r.size - Vector2(36, 36)))
		"sure": dark(0.6); corner(back); Kit.text(self, "Begin again?", Vector2(m, a.y * 0.42), Color.WHITE, "caps", 1); Kit.text(self, "The grave you had will be dug over", Vector2(m, a.y * 0.42 + 20), Kit.BONE, "serif", 1); button("new", Rect2(m - 126, s.end.y - bh - 4, 122, bh), "Begin", chosen.emit.bind("new"), "", true); button("no", Rect2(m + 4, s.end.y - bh - 4, 122, bh), "Never mind", back)
		_: _title(s, a, m, bh, i)
	last()
func _title(s: Rect2, a: Vector2, m: float, bh: float, i: float) -> void:
	_shade(a.y * 0.64, a.y * 0.36); var y := roundf(s.position.y + a.y * 0.15); Kit.glow(self, Vector2(m, y - 12), 190, Color(0, 0, 0, 0.6)); Kit.glow(self, Vector2(m, y - 8), 130, Color(Kit.EMBER, 0.10 + 0.03 * sin(_t * 3.1)))
	var n := "UNBURIED"; var wide := -3.0; for c in n: wide += Kit.wide(c, "big") + 3.0
	var x := roundf(m - wide * 0.5); for c in n: x += Kit.text(self, c, Vector2(x, y), Color(1.0, 0.93, 0.80), "big") + 3.0
	var by := s.end.y - bh - 2; var w := maxf(u(150), 130.0)
	if _old: button("old", Rect2(m - w - 4, by, w, bh), "Continue", chosen.emit.bind("old"), "", true); button("begin", Rect2(m + 4, by, w, bh), "Begin", turn.bind("sure")); Kit.text(self, str(_old.get("title", "")), Vector2(m - w * 0.5 - 4, by - 8), Kit.BONE, "serif", 1)
	else: button("new", Rect2(m - w * 0.5, by, w, bh), "Begin", chosen.emit.bind("new"), "", true)
	button("settings", Rect2(s.end.x - i, by + bh - i, i, i), "", turn.bind("settings"), "p:cog@26"); button("paste", Rect2(s.position.x, by + bh - i, i, i), "", _paste, "p:back@20") if OS.has_feature("web") and Save.where() == "" else null
	if note != "": Kit.tag(self, note, Vector2(m, by - 24), Kit.EMBER)
func _paste() -> void:                                            # a page that keeps nothing: the letters one has copied
	var d := Save.from_code(DisplayServer.clipboard_get()); if d.is_empty(): note = "Copy the letters of your game first"; return
	_old = d; Save.write(d); note = "There you are"
