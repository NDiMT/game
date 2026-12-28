extends "res://dark/ui/page.gd"
## What people say: the line below, with the name of who says it; what one can answer in a column by the right thumb. Also the hand of a led scene (rpg/scene.gd), and a page one reads. It stands where dark/ui/cards.gd stood in the hud.
## A tap anywhere is the next line. Keys: Space, Enter; 1..5 or the arrows choose; Esc leaves a conversation at a line that can be left.
const Story := preload("res://rpg/story.gd")
var hud: Control
var play: Node
var page := {}                                                  # a scrap: {name, text}
var _line := ""
var _since := 0.0
var _pull := 0.0
var _wait := 0.0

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
	page = {"name": str(s.get("name", s.get("title", ""))), "text": _lines_of(s)}; play.reading = id; _wait = 0.35; hud.input.clear()
static func _lines_of(s: Dictionary) -> Array:
	for k in ["text", "lines", "say", "page"]: if s.has(k): return Story.lines(s[k])
	return []
func _shut_page() -> void: page = {}; play.reading = ""; hud.input.clear(); play._use_again = play.now() + 400
func _process(dt: float) -> void:
	super(dt); _wait = maxf(0.0, _wait - dt); deaf = not wants(); if play == null: return
	var s := src(); var l: String = (s.line + str(s.choices.size())) if s else ""
	if l != _line: _line = l; _since = 0.0; at = ""
	_since += dt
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
	first(); if not wants() or look == null: last(); return
	var s: Rect2 = Kit.safe(look); var a := Kit.art(look)
	if page: _page(s, a); last(); return
	var q := src(); if q == null: last(); return
	if q.line != "" or q.choices: _speech(q, s, a)
	if "hand" in q and q.hand and q.still(): _hand(q.hand, s, a)
	last()
func _speech(q: RefCounted, s: Rect2, a: Vector2) -> void:
	var ln := float(Kit.line()) + 2.0; var many: int = q.choices.size(); var bh := maxf(u(44), 30.0); var gap := 4.0
	var side := clampf(roundf(s.size.x * 0.46), 200.0, 340.0) if many else 0.0; var w := minf(s.size.x - side - (16.0 if many else 0.0), 430.0)
	if many * (bh + gap) > s.size.y - 6.0: bh = floorf((s.size.y - 6.0) / many - gap)
	var l: PackedStringArray = Kit.lines(q.line, w - 34.0); var h := 34.0 + l.size() * ln; var nobody: bool = q.who in ["none", ""]; if nobody: h -= 14.0
	var r := Rect2(roundf(s.position.x if many else a.x * 0.5 - w * 0.5), roundf(s.end.y - h - 2.0), w, h)
	if many == 0: r.position.y -= u(6)
	for i in 5: Kit.fill(self, Rect2(0, r.position.y - 26 + i * 6, a.x, a.y - r.position.y + 26 - i * 6), Color(0.01, 0.01, 0.015, 0.13))
	if q.line != "":
		Kit.nine(self, "plate", r); var y := r.position.y + 19.0
		if not nobody: Kit.text(self, Story.name_of(q.who), Vector2(r.position.x + 16, y), Color.WHITE, "caps"); y += 19.0
		else: y += 3.0
		var left := int(_since * 110.0)
		for t in l: Kit.text(self, t.left(left), Vector2(r.position.x + 17, y), Color("b9c3d6") if nobody else Kit.BONE); left -= t.length(); y += ln; if left <= 0: break
		if many == 0 and _since > 0.35: Kit.mid(self, "way:4@15", Vector2(r.end.x - 13, r.end.y - 11 + roundf(sin(_t * 4.0))), Color(1, 1, 1, 0.9))
	for i in many:
		var c: Dictionary = q.choices[i]; var b := Rect2(s.end.x - side, s.end.y - (many - i) * (bh + gap) + gap - 2.0, side, bh); var id := "say%d" % i; var on: bool = (hot(id) or pressed(id)) and c.ok
		Kit.nine(self, "plate:gold" if on else "plate", b, 16, Color.WHITE if c.ok else Color(0.6, 0.6, 0.65)); var need: String = c.need.trim_prefix("[").trim_suffix("]"); var x := b.position.x + 13.0; var room := side - 24.0
		var t: String = (need + ": " if need != "" else "") + c.say; var rows: PackedStringArray = Kit.lines(t, room).slice(0, maxi(1, int((bh - 6.0) / Kit.line()))); var y := roundf(b.get_center().y + 5.0 - (rows.size() - 1) * Kit.line() * 0.5)
		for k in rows.size():
			Kit.text(self, rows[k], Vector2(x, y), (Kit.GOLD if need != "" else Color.WHITE if on else Kit.BONE) if c.ok else Kit.ASH); y += Kit.line()
		spot(id, b, _pick.bind(i))
func _hand(h: Dictionary, s: Rect2, a: Vector2) -> void:           # one thing his hands do
	var w := maxf(Kit.wide(h.word, "caps") + 44.0, u(130)); var bh := maxf(u(56), 40.0); var r := Rect2(roundf(a.x * 0.5 - w * 0.5), s.end.y - bh - u(18), w, bh)
	button("hand", r, h.word, func() -> void: var q := src(); if q and "hand" in q and q.hand and q.hand.how == "tap": q.once(), "", true)
	if h.how != "tap" or h.times > 1: Kit.fill(self, Rect2(r.position.x + 12, r.end.y - 7, r.size.x - 24, 3), Color(0, 0, 0, 0.7)); Kit.fill(self, Rect2(r.position.x + 12, r.end.y - 7, roundf((r.size.x - 24) * h.done), 3), Kit.EMBER)
	var how: String = {"hold": "Hold", "drag": "Drag"}.get(h.how, ""); if how != "": Kit.tag(self, how, Vector2(a.x * 0.5, r.position.y - 7), Kit.DIM)
func _page(s: Rect2, a: Vector2) -> void:
	Kit.fill(self, Rect2(Vector2.ZERO, a), Color(0.015, 0.012, 0.02, 0.6)); var w := minf(s.size.x - 40.0, 330.0); var l := []
	for t: String in page.text: l.append_array(Array(Kit.lines(play.tale.text(t), w - 44.0))); l.append("")
	var ln := float(Kit.line()) + 1.0; var h := minf(s.size.y, 62.0 + l.size() * ln); var r := Rect2(roundf(a.x * 0.5 - w * 0.5), roundf(a.y * 0.5 - h * 0.5), w, h)
	Kit.hang(self, Rect2(r.position + Vector2(0, 7), r.size - Vector2(0, 7))); Kit.rod(self, r.position.x - 5, r.position.y, w + 10, "iron"); Kit.text(self, page.name, Vector2(a.x * 0.5, r.position.y + 32), Color.WHITE, "caps", 1); var y := r.position.y + 52.0
	for t: String in l:
		if y > r.end.y - 10.0: break
		Kit.text(self, t, Vector2(r.position.x + 22, y), Kit.BONE); y += ln
