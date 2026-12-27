extends "res://dark/ui/pages.gd"
## The door to the game in the dark look: the name over a living room, one tap to play. page: title class party join settings book busy. ui/menu.gd hands on chosen(what, code).
signal chosen(what: String, code: String)
const Backdrop := preload("res://dark/ui/backdrop.gd")
const KEYS := "ABCDEFGHJKLMNPQRSTUVWXYZ"
var page := "title"
var note := ""
var busy := false: set = _busy
var code := ""
var room: Node3D
var _go := ""                                                   # what follows once a class is chosen
var _who := 0

func setup(look_: Node, note_ := "") -> void:
	var top: Node = look_.get_parent(); var args: Dictionary = top.args if top and top.get("args") is Dictionary else {}
	if args.has("dpr"): Kit.dpr = float(args.dpr)
	if args.has("shot"): Set.on = false
	start(look_); note = note_; input = look.get_parent().input if look.get_parent() else null; Set.apply(look, input); _who = maxi(0, Backdrop.CLASSES.find(Set.v.cls))
func _busy(b: bool) -> void: busy = b; page = "busy" if b else "title"
func _process(dt: float) -> void:
	super(dt)
	if room == null and page != "busy": room = Backdrop.show_in(look)
	if room and is_instance_valid(room): room.who = _who if page == "class" else -1; if page == "class" or _t > 2.0: room.cast()
func turn(p: String) -> void: page = p; at = ""; note = ""; code = ""
func back() -> void:
	match page:
		"join": turn("party")
		"busy": var top := look.get_parent(); top.link.close(); top.call_deferred("_menu", "")
		"title": pass
		_: turn("title")
func play(what: String, letters := "") -> void:
	if Set.v.cls == "" and what != "join": _go = what; turn("class"); return
	chosen.emit(what, letters)
func choose() -> void:
	Set.put("cls", Backdrop.CLASSES[_who], look, input); var g := _go; _go = ""
	if g != "": chosen.emit(g, "")
	else: turn("title")
func _keyed(e: InputEventKey) -> void:
	if page == "join":
		if e.keycode == KEY_BACKSPACE: code = code.left(-1); return
		if e.unicode > 0 and KEYS.contains(char(e.unicode).to_upper()): _letter(char(e.unicode).to_upper()); return
	super(e)
func hit() -> void:
	if at == "" and page == "title": play("alone")
	else: super()
func go(d: Vector2) -> void:
	if page == "class" and d.y == 0.0: _who = posmod(_who + int(d.x), 4)
	else: super(d)
func _pick(i: int) -> void:
	if _who == i: choose()
	else: _who = i
func _letter(l: String) -> void:
	if code.length() < 4: code += l
	if code.length() == 4: chosen.emit("join", code)

func _draw() -> void:
	first(); var s: Rect2 = Kit.safe(look)
	match page:
		"title": _title(s)
		"class": _class(s)
		"party": _party(s)
		"join": _join(s)
		"settings": dark(0.6); corner(back); var w := minf(s.size.x - 2 * maxf(u(44), 34) - 20, 320.0); var r := Rect2(roundf(Kit.art(look).x * 0.5 - w * 0.5), s.position.y, w, s.size.y); Kit.hang(self, Rect2(r.position + Vector2(0, 7), r.size - Vector2(0, 7))); Kit.rod(self, r.position.x - 5, r.position.y, w + 10, "iron"); settings(Rect2(r.position + Vector2(18, 18), r.size - Vector2(36, 36)))
		"book": dark(0.72); corner(back); book(s)
		"busy": _wait(s)
	last()
func _shade(y: float, h: float, k := 0.75) -> void:                  # the lower dark, in steps
	for i in 8: Kit.fill(self, Rect2(0, y + h * i / 8.0, Kit.art(look).x, ceilf(Kit.art(look).y - y - h * i / 8.0)), Color(0.01, 0.01, 0.015, k / 8.0 * 1.6))
func _title(s: Rect2) -> void:
	var a := Kit.art(look); var m := roundf(a.x * 0.5); var bh := maxf(u(48), 34.0); var y := roundf(maxf(s.position.y - 2, a.y * 0.015)); _shade(a.y * 0.68, a.y * 0.32)
	Kit.glow(self, Vector2(m, y + 30), 190, Color(0, 0, 0, 0.55)); Kit.glow(self, Vector2(m, y + 40), 130, Color(Kit.EMBER, 0.10 + 0.03 * sin(_t * 3.1) + 0.02 * sin(_t * 7.7))); Kit.pic(self, "title", Vector2(m - Kit.size("title").x * 0.5, y))
	var by := s.end.y - bh - 2; var w := maxf(Kit.wide("With friends", "caps") + 30.0, u(150)); var g := 8.0; var i := maxf(u(44), 34.0); var px := m - w - g * 0.5
	var slim: bool = px < s.position.x + i + 62; if slim: px = s.position.x + i + 8; w = floorf((s.end.x - i * 2 - 13 - px - g) * 0.5)      # no room for the name: only the face
	button("play", Rect2(px, by, w, bh), "Play", play.bind("alone"), "", true); button("party", Rect2(px + w + g, by, w, bh), "With friends", turn.bind("party"))
	button("settings", Rect2(s.end.x - i, by + bh - i, i, i), "", turn.bind("settings"), "p:cog@26"); button("book", Rect2(s.end.x - i * 2 - 5, by + bh - i, i, i), "", turn.bind("book"), Kit.icon("w:tome", 24))
	var c: String = Backdrop.CLASSES[_who]; var r := Rect2(s.position.x, by + bh - i, maxf(i + 8 + Kit.wide(Names.CLASS[c].name), 100) if not slim else i, i)
	var cn: String = Names.CLASS[c].name; if r.position.x + i + 8 + Kit.wide(cn) > px: cn = cn.trim_prefix("The ")
	if Set.v.cls != "": Kit.mid(self, "ring%d" % (roundi(minf(i, 44) / 2) * 2), r.position + Vector2(i, i) * 0.5, Color(1.3, 1.15, 0.95) if hot("class") else Color.WHITE); Kit.mid(self, Kit.icon("c:" + c, 24 if i < 38 else 30), r.position + Vector2(i, i) * 0.5); Kit.text(self, Set.v.name if not slim else "", r.position + Vector2(i + 6, i * 0.5 - 1), Kit.BONE); Kit.text(self, cn if not slim else "", r.position + Vector2(i + 6, i * 0.5 + 13), Kit.DIM); spot("class", r, turn.bind("class"))
	if note != "": Kit.tag(self, note, Vector2(m, by - 10), Kit.EMBER)
	else: Kit.text(self, "Four went down. All four are still there", Vector2(m, by - 8), Kit.BONE, "serif", 1)
func _class(s: Rect2) -> void:
	var a := Kit.art(look); var c: String = Backdrop.CLASSES[_who]; var k: Dictionary = Names.CLASS[c]; var bh := maxf(u(46), 34.0); var m := roundf(a.x * 0.5); _shade(a.y * 0.62, a.y * 0.38, 0.8); corner(back); Kit.text(self, "Who goes down?", Vector2(s.position.x + maxf(u(44), 34.0) + 12, s.position.y + roundf(maxf(u(44), 34.0) * 0.5) + 6), Color.WHITE, "caps")
	for i in 4:
		var r: Rect2 = room.at(i) if room and is_instance_valid(room) else Rect2(); if r.size.y < 10: r = Rect2(m - 220 + i * 110, a.y * 0.2, 100, a.y * 0.45)
		r = r.intersection(Rect2(0, 0, a.x, s.end.y - bh - 40)); spot("hero%d" % i, r, _pick.bind(i))
		Kit.text(self, Names.CLASS[Backdrop.CLASSES[i]].name.trim_prefix("The "), Vector2(r.get_center().x, maxf(r.position.y - 4, s.position.y + 18)), Kit.GOLD if i == _who else Kit.DIM, "serif", 1); if i == _who: Kit.mid(self, "way:8@15", Vector2(r.get_center().x, maxf(r.position.y - 4, s.position.y + 18) + 11 + sin(_t * 4.0) * 1.5))
	var y := s.end.y - bh - 2; button("choose", Rect2(s.end.x - 134, y, 134, bh), "Go down" if _go != "" else "This one", choose, "", true)
	# what he does, in one sentence, and his three buttons in the words one needs
	var rows := 3; var h := clampf(floorf((s.size.y - 96.0) / 6.4), 19.0, 26.0); var ic := 24; var x := s.position.x + 2; var top := s.end.y - h * rows; var nw := 0.0
	for i in 3: nw = maxf(nw, Kit.wide(k["skill%d" % i]))
	var wide := ic + 12.0 + nw + 8.0; for i in 3: wide = maxf(wide, ic + 12.0 + nw + 8.0 + Kit.wide(k["does%d" % i]))
	for i in 6: Kit.fill(self, Rect2(0, top - 38 + i * 3, x + wide + 24 - i * 4, a.y - top + 38 - i * 3), Color(0.01, 0.01, 0.015, 0.16))
	Kit.text(self, k.name, Vector2(x, top - 20), Color.WHITE, "caps"); Kit.text(self, k.line, Vector2(x, top - 5), Kit.BONE)
	for i in rows:
		var q := Vector2(x, top + h * i + h * 0.5); var id := Kit.icon("s:%s%d" % [c, i], ic) if i > 0 else Kit.arm(Items.weapon({"knight": "w:sword:-:0", "ranger": "w:bow:-:0", "mage": "w:wand:-:0", "cleric": "w:censer:-:0"}[c]), ic)
		Kit.mid(self, id, q + Vector2(ic * 0.5, 0)); Kit.text(self, k["skill%d" % i], q + Vector2(ic + 8, 4), Kit.GOLD); Kit.text(self, k["does%d" % i], q + Vector2(ic + 16 + nw, 4), Kit.BONE)
func _party(s: Rect2) -> void:
	dark(0.55); corner(back); var m := roundf(Kit.art(look).x * 0.5); var w := minf(214.0, s.size.x * 0.5 - 8); var h := minf(170.0, s.size.y - 34); var y := roundf(s.position.y + 26 + maxf(0, (s.size.y - 34 - h) * 0.4)); var bh := maxf(u(46), 34.0); Kit.text(self, "Make a party", Vector2(m, y - 10), Color.WHITE, "caps", 1)
	var top := look.get_parent(); var no: String = top.alone_because() if top and top.has_method("alone_because") else ""
	if no != "":                                                      # no line to anybody: say so before somebody tries
		var r := Rect2(m - w, y, w * 2, h); Kit.hang(self, Rect2(r.position + Vector2(0, 7), r.size - Vector2(0, 7))); Kit.rod(self, r.position.x - 5, r.position.y, r.size.x + 10, "iron"); Kit.mid(self, Kit.icon("nightlight", 40), Vector2(m, y + 38), Color(0.4, 0.4, 0.45))
		Kit.block(self, no, Vector2(m, y + 80), r.size.x - 40, Kit.BONE, 1); button("alone", Rect2(m - 75, r.end.y - bh - 12, 150, bh), "Go alone", play.bind("alone"), "", true); return
	for i in 2:
		var r := Rect2(m - w - 7 if i == 0 else m + 7, y, w, h); Kit.hang(self, Rect2(r.position + Vector2(0, 7), r.size - Vector2(0, 7))); Kit.rod(self, r.position.x - 5, r.position.y, w + 10, "bronze" if i == 0 else "iron"); var c := roundf(r.get_center().x)
		if h > 120: Kit.mid(self, Kit.icon("nightlight" if i == 0 else "choir", 56 if h > 175 else 40), Vector2(c, y + (46 if h > 175 else 33)))
		var ty := r.end.y - bh - 48; Kit.block(self, "You get four letters. The others need them" if i == 0 else "Somebody sent you four letters? In you go", Vector2(c, ty), w - 24, Kit.BONE, 1); button(["open", "join"][i], Rect2(r.position.x + 14, r.end.y - bh - 14, w - 28, bh), ["Open a door", "Join them"][i], play.bind("open") if i == 0 else turn.bind("join"), "", i == 0)
func _join(s: Rect2) -> void:
	dark(0.6); corner(back); var m := roundf(Kit.art(look).x * 0.5); var c := minf(floorf(s.size.x / 12.0), maxf(u(48), 30.0)); var kh := clampf(u(48), 30, 60); var ky := s.end.y - kh * 2 - 2; var sz := Vector2(46, 52); var y := roundf(maxf(s.position.y + 20, (ky - sz.y) * 0.5 + 4)); Kit.text(self, "Four letters", Vector2(m, y - 8), Color.WHITE, "caps", 1)
	for i in 4:
		var r := Rect2(m - 104 + i * 54, y, sz.x, sz.y); Kit.nine(self, "plate:gold" if i == code.length() else "plate", r)
		if i < code.length(): Kit.text(self, code[i], r.position + Vector2(23, 40), Color.WHITE, "big", 1)
		elif i == code.length() and fmod(_t, 1.0) < 0.6: Kit.fill(self, Rect2(r.position + Vector2(12, 40), Vector2(22, 2)), Kit.GOLD)
	if code != "": var b := maxf(u(44), 34.0); button("wipe", Rect2(m + 116, y + 26 - b * 0.5, b, b), "", func() -> void: code = code.left(-1), "p:back@20")
	for i in KEYS.length(): var r := Rect2(roundf(m - c * 6 + i % 12 * c) + 1, ky + i / 12 * kh + 1, c - 2, kh - 2); var on := hot(KEYS[i]) or pressed(KEYS[i]); Kit.nine(self, "plate:gold" if on else "plate", r, 12); Kit.text(self, KEYS[i], r.get_center() + Vector2(0, 7), Color.WHITE, "caps", 1); spot(KEYS[i], r, _letter.bind(KEYS[i]))
func _wait(s: Rect2) -> void:
	var m := (Kit.art(look) * 0.5).round(); dark(0.7 if room or Backdrop.one else 1.0); Kit.glow(self, m - Vector2(0, 24), 60, Color(Kit.EMBER, 0.22 + 0.06 * sin(_t * 9.0))); Kit.mid(self, Kit.icon("nightlight", 56), m - Vector2(0, 28)); Kit.text(self, note + ".".repeat(1 + int(_t * 2.0) % 3), m + Vector2(-Kit.wide(note, "caps") * 0.5, 26), Color.WHITE, "caps")
	if _t > 1.5: var bh := maxf(u(44), 32.0); button("back", Rect2(m.x - 60, s.end.y - bh, 120, bh), "Never mind", back)
