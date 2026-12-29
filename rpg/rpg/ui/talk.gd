extends "res://dark/ui/page.gd"
## What people say, what one can answer, the one thing his hands do in a led scene (rpg/scene.gd), and what one reads. It stands where dark/ui/cards.gd stood in the hud. Ink from below, words of bone, names of brass; no boxes.
## A tap anywhere is the next line. Keys: Space, Enter; 1..5 or the arrows choose; Esc leaves a conversation at a line that can be left.
const Story := preload("res://rpg/story.gd")
const Paper := preload("res://rpg/ui/paper.gd")
var hud: Control
var play: Node
var page := {}                                                  # a scrap: {name, text}
var _line := ""
var _since := 0.0
var _pull := 0.0
var _wait := 0.0
var _in := 0.0                                                 # how long somebody has been speaking: the ink comes and goes softly
var _open := 0.0
var leaf := 0

func setup(hud_: Control) -> void:
	hud = hud_; play = hud.play; start(hud.look)
	play.shown.connect(func(kind: String, id: String) -> void: if kind == "scrap": read(id))
func src() -> RefCounted: return play.talk if play.talk else play.scene
func wants() -> bool: return play != null and hud.over.mode == "" and (not page.is_empty() or play.talk != null or play.scene != null and play.scene.still())
func taken() -> Array: return [Rect2(Vector2.ZERO, Kit.art(look))] if wants() else []
func fold() -> void:                                              # Esc
	if page: _shut_page()
	elif play.talk and _since > 0.2: missed(Vector2.ZERO)
func read(id: String) -> void:
	var s := Story.scrap(id); if s.is_empty(): push_warning("no such scrap: " + id); return
	page = {"name": str(s.get("name", s.get("title", ""))), "lines": _lines_of(s).map(func(t: String) -> String: return play.tale.text(t))}; leaf = 0; _open = 0.0; play.reading = id; _wait = 0.35; hud.input.clear()
static func _lines_of(s: Dictionary) -> Array:
	for k in ["text", "lines", "say", "page"]: if s.has(k): return Story.lines(s[k])
	return []
func _shut_page() -> void: page = {}; play.reading = ""; hud.input.clear(); play._use_again = play.now() + 400
func _process(dt: float) -> void:
	super(dt); _wait = maxf(0.0, _wait - dt); deaf = not wants(); if play == null: return
	var s := src(); var l: String = (s.line + str(s.choices.size())) if s else ""
	if l != _line: _line = l; _since = 0.0; at = ""
	_since += dt; _open += dt; _in = _in + dt if s and (s.line != "" or s.choices) else 0.0 if s == null else maxf(0.0, minf(_in, 0.2) - dt)
	if s and "hand" in s and s.hand and s.hand.how == "hold" and (pressed("hand") or Input.is_physical_key_pressed(KEY_SPACE)): s.press(dt)
func missed(_p: Vector2) -> void:                                  # a tap beside everything
	if not wants() or _wait > 0.0: return
	if page: _shut_page(); return
	var s := src(); if s and s.choices.is_empty() and s.line != "" and _since > 0.12: s.tap()
func hit() -> void:
	if at != "": super(); return
	var s := src(); if page or s and s.line != "": missed(Vector2.ZERO); return
	if s and "hand" in s and s.hand and s.hand.how == "tap" and _since > 0.12: s.once()
func _keyed(e: InputEventKey) -> void:
	if not wants(): return
	if e.keycode == KEY_ESCAPE: return                               # the hud calls fold()
	var i := e.keycode - KEY_1; if i >= 0 and i < 5 and not e.echo and play.talk: _pick(i); return
	super(e)
func _pick(i: int) -> void: if _since > 0.15 and play.talk: play.talk.pick(i)
func _heard(e: InputEvent) -> void:
	if e is InputEventScreenDrag or e is InputEventMouseMotion and pressed("hand"):
		var s := src(); if s and "hand" in s and s.hand and s.hand.how == "drag" and not deaf: _pull += e.relative.length() / (look.uipx * maxf(1.0, u(70))); if _pull > 1.0: _pull = 0.0; s.once()
	super(e)

func _draw() -> void:
	first(); if look == null: last(); return
	var s: Rect2 = Kit.safe(look); var a := Kit.art(look)
	if not wants():
		if play and play.scene and play.scene.hand and hud.over.mode == "" and play.reading == "": _hint(play.scene.hand, s, a)
		last(); return
	if page: _page(s, a); last(); return
	var q := src(); if q == null: last(); return
	if q.line != "" or q.choices: _speech(q, s, a)
	if "hand" in q and q.hand and q.still(): _hand(q.hand, s, a)
	last()
## What is said stands low on ink: in the middle as long as nobody asks anything, to the left when answers stand by the right thumb. His face stays free
func _speech(q: RefCounted, s: Rect2, a: Vector2) -> void:
	var many: int = q.choices.size(); var nobody: bool = q.who in ["none", ""]; var font := "aside" if nobody else "say"; var ln := float(Kit.line(font)); var side := _broad(q, s) if many else 0.0
	var w := minf(s.size.x - side - 34.0, u(560)) if not many else s.size.x - side - u(34); var l: PackedStringArray = Kit.lines(q.line, w, font); var foot := s.end.y - u(12); var top := foot - l.size() * ln - (0.0 if nobody else float(Kit.line("caps")) + u(5))
	var k := clampf(_in * 5.0, 0.0, 1.0); Kit.shade(self, Rect2(0, top - u(46), a.x, a.y - top + u(46)), 0.0, 0.90 * k)
	if many: Kit.shade(self, Rect2(a.x - side - u(90), 0, side + u(90), a.y), 0.0, 0.80 * k, true)
	if q.line != "":
		var x := s.position.x + u(4) if many else roundf(a.x * 0.5); var al := 0 if many else 1; var y := top + Kit.line("caps") * 0.8
		if nobody: y = top + ln * 0.8
		else:
			var n := Story.name_of(q.who); var nw := Kit.wide(n, "caps"); Kit.text(self, n, Vector2(x, y), Color.WHITE, "caps", al)
			if many: Kit.hair(self, x + nw + u(8), y - Kit.high("caps") * 0.35, minf(u(90), w - nw), Color(Kit.GOLD, 0.6))
			else: for d: float in [-1.0, 1.0]: Kit.hair(self, x + d * (nw * 0.5 + u(8)) - (u(70) if d < 0 else 0), y - Kit.high("caps") * 0.35, u(70), Color(Kit.GOLD, 0.6))
			y += u(5) + ln * 0.92
		var left := int(_since * 95.0); var all_: bool = left >= q.line.length()
		for t in l:                                                  # it does not jump while it grows: every line begins where it will begin
			var x0 := x if many else roundf(x - Kit.wide(t, font) * 0.5); Kit.text(self, t.left(left), Vector2(x0, y), Color("c3cde0") if nobody else Kit.BONE, font); left -= t.length() + 1; y += ln
			if left <= 0: break
		if many == 0 and all_: Kit.stud(self, Vector2(a.x * 0.5, minf(a.y - u(6), foot + u(6)) + sin(_t * 4.0)), u(4), Color(Kit.GOLD, 0.55 + 0.35 * sin(_t * 4.0)))
	if many: _answers(q, s, side)
func _broad(q: RefCounted, s: Rect2) -> float:                       # only as broad as what can be answered: his face stays free
	var w := 0.0; for c: Dictionary in q.choices: w = maxf(w, maxf(Kit.wide(c.say, "say"), Kit.wide(c.need, "small")))
	return roundf(clampf(w + u(30), minf(u(190), s.size.x * 0.45), s.size.x * 0.46))
func _answers(q: RefCounted, s: Rect2, side: float) -> void:
	var many: int = q.choices.size(); var bh := minf(float(maxi(u(48), 34)), floorf(s.size.y / many)); var x0 := s.end.x - side; var y0 := s.end.y - many * bh; var room := side - u(26); var font := "say" if bh >= u(44) else "serif"
	for i in many:
		var c: Dictionary = q.choices[i]; var b := Rect2(x0, y0 + i * bh, side, bh); var id := "say%d" % i; var on: bool = (hot(id) or pressed(id)) and c.ok; var come := clampf((_since - 0.05 * i) * 7.0, 0.0, 1.0); if come <= 0.0: continue
		var push := roundf((1.0 - come) * u(16)); if on: Kit.stroke(self, b.grow_individual(10, 0, 20, 0), 0.7, 30.0); Kit.glow(self, Vector2(b.position.x + u(8), b.get_center().y), u(34), Color(Kit.EMBER, 0.30))
		if i > 0: Kit.hair(self, b.position.x + u(18), b.position.y, side - u(18), Color(Kit.GOLD, 0.30 * come))
		Kit.stud(self, Vector2(b.position.x + u(7) + push, b.get_center().y), u(4) if on else u(3), Color(Kit.GOLD if c.ok else Kit.ASH, come * (1.0 if on else 0.8)))
		var need: String = c.need.trim_prefix("[").trim_suffix("]"); var f := font; var rows: PackedStringArray = Kit.lines(c.say, room, f); if rows.size() > 1: f = "serif"; rows = Kit.lines(c.say, room, f).slice(0, 2)
		var ln := float(Kit.line(f)); var hi := rows.size() * ln + (Kit.line("small") if need != "" else 0); var y := b.get_center().y - hi * 0.5 + ln * 0.78; var x := b.position.x + u(20) + push
		if need != "": Kit.text(self, need, Vector2(x, y - ln * 0.78 + Kit.line("small") * 0.8), Color(Kit.GOLD if c.ok else Kit.BLOOD.lerp(Kit.ASH, 0.45), come), "small"); y += Kit.line("small")
		for t in rows: Kit.text(self, t, Vector2(x, y), Color(Color.WHITE if on else Kit.BONE if c.ok else Kit.ASH, come), f); y += ln
		spot(id, b, _pick.bind(i))
## One thing his hands do: a ring where the right thumb lies anyway, and the word beside it. A tap beside it counts as well
func _hand(h: Dictionary, s: Rect2, a: Vector2) -> void:
	var p: Vector2 = Vector2(s.end.x - u(66), s.end.y - u(70)) if not Set.v.left else Vector2(s.position.x + u(66), s.end.y - u(70)); var on := pressed("hand") or Input.is_physical_key_pressed(KEY_SPACE); var beat := 0.5 + 0.5 * sin(_t * 5.0); var d := float(clampi(u(84), 56, 76)); if on: d -= 2.0
	Kit.shade(self, Rect2(0, a.y - u(120), a.x, u(120)), 0.0, 0.55); Kit.glow(self, p, d * (0.85 + 0.12 * beat), Color(Kit.EMBER, 0.30 + 0.22 * beat)); d = Kit.ring(self, p, d, Color(1.3, 1.15, 0.95) if on else Color.WHITE); Kit.mid(self, "p:help@40", p + Vector2(0, int(on)))
	if h.how != "tap" or h.times > 1:
		var n := 40 if h.how != "tap" else int(h.times)
		for i in n: var t := -PI * 0.5 + TAU * (i + 0.5) / n; var q := p + Vector2(cos(t), sin(t)) * (d * 0.5 + 5.0); var lit: bool = i < roundi(h.done * n); Kit.stud(self, q, u(5) if n < 20 else u(2.4), Color(0.02, 0.015, 0.015, 0.85)); Kit.stud(self, q, u(3.6) if n < 20 else u(1.8), Color("ffc46a") if lit else Color(Kit.GOLD, 0.25))
	var al := 2 if not Set.v.left else 0; var x := p.x - d * 0.5 - u(16) if al == 2 else p.x + d * 0.5 + u(16); Kit.text(self, h.word, Vector2(x, p.y + Kit.high("head") * 0.35), Color(1, 1, 1).lerp(Color(1.12, 1.1, 1.05), beat), "head", al)
	var how: String = {"hold": "Hold", "drag": "Drag"}.get(h.how, ""); if how != "": Kit.text(self, how, Vector2(x, p.y + Kit.high("head") * 0.35 + Kit.line()), Kit.DIM, "serif", al)
	spot("hand", Rect2(p - Vector2.ONE * d * 0.75, Vector2.ONE * d * 1.5), func() -> void: var q := src(); if q and "hand" in q and q.hand and q.hand.how == "tap": q.once())
## What his own thumbs have to do: the word low in the middle, a hair that fills, and on the side of that thumb a stud that shows how
func _hint(h: Dictionary, s: Rect2, a: Vector2) -> void:
	var m := roundf(a.x * 0.5); var y := s.end.y - u(26); var w := maxf(u(90), Kit.wide(h.word, "head") + u(30)); var beat := 0.5 + 0.5 * sin(_t * 3.0); Kit.glow(self, Vector2(m, y), u(150), Color(Kit.INK, 0.75)); Kit.text(self, h.word, Vector2(m, y), Color(1, 1, 1).lerp(Color(1.12, 1.1, 1.05), beat), "head", 1)
	Kit.hair(self, m - w * 0.5, y + u(10), w, Color(Kit.GOLD, 0.3)); Kit.stud(self, Vector2(m - w * 0.5 + w * float(h.done), y + u(10.5)), u(4))
	if not hud.input.touch: return
	var looks: bool = h.how == "look"; var p := Vector2(a.x * (0.78 if looks != Set.v.left else 0.22), a.y * 0.62); var k := sin(_t * 2.2); var off := Vector2(k * u(44), 0) if looks else Vector2(0, -u(30) * clampf(k * 1.5 + 0.6, 0.0, 1.0))
	if looks: Kit.hair(self, p.x - u(60), p.y, u(120), Color(Kit.BONE, 0.35))
	else: Kit.mid(self, "ring60", p, Color(1, 1, 1, 0.35))
	Kit.glow(self, p + off, u(34), Color(Kit.EMBER, 0.30)); Kit.stud(self, p + off, u(9), Color(Kit.BONE, 0.85)); Kit.stud(self, p + off, u(5), Kit.INK)
## Something written: ink on old paper. What is longer than the sheet has a next leaf
func _page(_s: Rect2, a: Vector2) -> void:
	Paper.sheet(self, a, page.name, page.lines, clampf(_open * 5.0, 0.0, 1.0), leaf, _t)
	if leaf < Paper.leaves(a, page.name, page.lines) - 1: spot("next", Rect2(Vector2.ZERO, a), func() -> void: leaf += 1)
