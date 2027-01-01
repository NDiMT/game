extends Node
## STAND-IN of FRAME, for INTERFACE to fill: everything on the glass. The calls stay; looks, pages and words are his. Plain drawing on purpose.
##   setup(game)    tick(dt)    hud: picture.hud (pixels of the window); a point of the phone = Input_.unit() pixels
##   for core/input.gd:  spots() -> {"act": Rect2, "strike": Rect2, ...every button by its name, for the tools}    touch(finger, 0 down 1 moves 2 up, place) -> true: the finger is mine    key(k, down) -> bool    hover(place)    typing() -> bool
##   for the game:  open(page, thing) page = "title" "join" "pause" "make" "chest" "pot" "item" "pack" "talk" "over"    close()    say_(who, text) who = "me", an id, "failed"    news(kind, n)    mark(place)   told(sentence, secs) on the dark   event comes by game.happened
##   it calls:  game.new_world go join open_door leave pause save, me.use me.let_go me.make me.strike ...
const Input_ := preload("res://core/input.gd")
var game: Node
var page := "title"
var thing: Object
var pic: Node
var typed := ""
var who := "odile"
var note := ["", 0.0]
var code := ""
var _spots := {}
var _do := {}                                                   # name -> Callable
var _fingers := {}
var _rows: Array = []                                           # [text, seconds left]
var _sheet: Texture2D
var _cell := {}                                                 # kind -> number in the sheet
var _mark := [Vector3.ZERO, 0.0]
var _hot := ""
var _a: Control
var _b: Control
var _c: Control
var _icons: Array = []
var _texts: Array = []
var _worlds: Array = []
var _sel := -1
var _hide := false
var ready_ := false
func setup(g: Node) -> void:
	game = g; pic = g.picture if g.people.pic else null; if pic == null: return
	for i in 3: var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.set_anchors_preset(Control.PRESET_FULL_RECT); pic.hud.add_child(c); c.draw.connect([_back, _pics, _words][i]); if i == 0: _a = c
	elif i == 1: _b = c; c.material = pic.icon()
	else: _c = c
	game.happened.connect(_event); _hide = game.args.has("nohud")
func prepare() -> void:                                         # under the cover: the small pictures
	if pic == null: return
	var Looks: GDScript = game.country.Looks; var l := []
	for k: String in game.data.items: if not game.data.items[k].has("dish"): _cell[k] = l.size(); l.append([Looks.item(k)])
	for k: String in game.data.things: var q: Array = Looks.layers(k); if q: _cell[k] = l.size(); l.append(q)
	_sheet = pic.sheet(l); _worlds = game.keep.list(); ready_ = true
func title() -> void: page = "title"; _worlds = game.keep.list(); who = str(game.args.get("who", game.keep.setting("who", who)))
func open(n: String, t: Object = null) -> void: page = n; thing = t; _sel = -1; typed = ""; game.input.clear()
func close() -> void:
	if page == "talk" and game.folk.at: game.folk.close()
	if page not in ["title", "join", "wait", "over"]: page = ""; thing = null; game.pause(false)
func typing() -> bool: return page == "join"
func say_(from: String, t: String) -> void:
	if from == "failed":
		note = [{"nobody": "Nobody is behind that code.", "full": "Four are there already.", "taken": "That code is taken.", "version": "Your friend has a newer game. Reload.", "busy": "Too many doors are open. Try again soon.", "unreachable": "The line is dead here."}.get(t, "The line broke."), 4.0]; if page != "": title()
	else: note = [t, clampf(1.5 + t.length() * 0.055, 2.0, 5.0)]
func news(kind: String, n: int) -> void: _rows.append(["+%d %s" % [n, game.data.name(kind)], 2.2]); if _rows.size() > 5: _rows.pop_front()
func mark(p: Vector3) -> void: _mark = [p, 0.6]
func _event(what: String, _arg: Variant) -> void: if what == "over": page = "over"
func spots() -> Dictionary: return _spots
func hover(p: Vector2) -> void: _hot = _at(p)
func _at(p: Vector2) -> String:
	for n: String in _do: if _spots.has(n) and _spots[n].has_point(p): return n
	return ""
func touch(i: int, phase: int, p: Vector2) -> bool:
	if _hide: return false
	if phase == 0:
		var n := _at(p); if n != "": _fingers[i] = [n, Time.get_ticks_msec()]; _hot = n; return true
		if page != "": _fingers[i] = ["", 0]; if page in ["make", "chest", "pot", "item", "pack"] and _spots.has("panel") and not _spots.panel.has_point(p): close()
		return page != "" or _fingers.has(i)
	if phase == 2 and _fingers.has(i):
		var n: String = _fingers[i][0]; var long: bool = Time.get_ticks_msec() - _fingers[i][1] > 450; _fingers.erase(i); _hot = ""
		if n != "" and _at(p) == n: game.sound.play("tap", null, 0.5); _do[n].call(long) if n.begins_with("slot") or n == "pack" else _do[n].call()
		elif n.begins_with("slot") and page == "" and p.y < _spots.slot0.position.y - 20.0: game.me.let_go(int(n.substr(4)))      # dragged out of the pocket onto the land
	return true
func key(k: Key, down: bool) -> bool:
	if not down: return false
	if page == "join":
		if k == KEY_BACKSPACE: typed = typed.left(-1)
		elif k == KEY_ENTER: _join()
		elif k == KEY_ESCAPE: title()
		elif k >= KEY_A and k <= KEY_Z and typed.length() < 4: typed += char(k)
		return true
	if game.state != "play": return false
	if k == KEY_ESCAPE: if page == "": open("pause"); game.pause(true)
	else: close()
	elif k == KEY_TAB or k == KEY_B: if page == "": open("make")
	else: close()
	elif k >= KEY_1 and k <= KEY_9 and page == "talk": if _do.has("say%d" % (k - KEY_1)): _do["say%d" % (k - KEY_1)].call()
	elif k >= KEY_1 and k <= KEY_9: game.me.use(k - KEY_1)
	else: return false
	return true
func _join() -> void:
	if typed.length() == 4: if game.join(typed, who): page = "wait"
	else: note = ["There is no line here. Open the game on its page.", 4.0]
func tick(dt: float) -> void:
	if pic == null: page = ""; return
	note[1] -= dt; _story[1] -= dt; _mark[1] -= dt; for r: Array in _rows: r[1] -= dt
	_rows = _rows.filter(func(r: Array) -> bool: return r[1] > 0.0)
	if game.state == "play" and page in ["title", "wait"]: page = ""; game.keep.set_("who", who)
	if thing and (thing.gone or thing.p.distance_to(game.me.p) > 4.5): close()
	_a.queue_redraw()

# ------------------------------------------------------------------ drawing: one pass fills the buttons, pictures and words
var _w := Vector2.ZERO
var _u := 1.0
const INK := Color(0.10, 0.08, 0.16, 0.74)
const PALE := Color(1.0, 0.94, 0.82)
func _back() -> void:
	_w = pic.hud.size; _u = Input_.unit(); _spots = {}; _do = {}; _icons = []; _texts = []; if _hide: _b.queue_redraw(); _c.queue_redraw(); return
	match page:
		"title": _title()
		"join", "wait": _joinpage()
		"over": _panel(300, 170); _text("You lasted %d days." % game.time.day(game.world.clock), Vector2(_w.x / 2, _w.y / 2 - 20 * _u), 22, 1); _button("home", Rect2(_w / 2 + Vector2(-70, 20) * _u, Vector2(140, 42) * _u), "Title", func() -> void: game.leave(); title())
		_: if game.state == "play": _hud(); if page == "pause": _pause()
		elif page == "make": _make()
		elif page in ["chest", "pot"]: _chest()
		elif page == "item": _item()
		elif page == "pack": _pack()
		elif page == "talk": _talk()
	if note[1] > 0.0 and page in ["", "title", "join", "wait"]: var n2 := ThemeDB.fallback_font.get_string_size(note[0], HORIZONTAL_ALIGNMENT_LEFT, -1, int(16 * _u)).x; var at2: Vector2 = pic.on_glass(game.me.p + Vector3.UP * 2.5) if game.state == "play" and page == "" else Vector2(_w.x / 2, _w.y * 0.17); at2.x = clampf(at2.x, n2 / 2 + 20 * _u, _w.x - n2 / 2 - 20 * _u); at2.y = maxf(at2.y, 60 * _u); _box(Rect2(at2 - Vector2(n2 / 2 + 10 * _u, 15 * _u), Vector2(n2 + 20 * _u, 26 * _u)), INK, 12); _text(note[0], at2, 16, 1)
	_b.queue_redraw(); _c.queue_redraw()
func _pics() -> void: for q: Array in _icons: var i: int = _cell.get(q[0], -1); if i >= 0 and _sheet: _b.draw_texture_rect_region(_sheet, q[1], Rect2(i % 10 * pic.CELL, i / 10 * pic.CELL, pic.CELL, pic.CELL), q[2])
func _words() -> void:
	for q: Array in _texts:
		var f: Font = ThemeDB.fallback_font; var s := int(q[2] * _u); var p: Vector2 = q[1]; var n := f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; p.x -= [0.0, n / 2, n][q[3]]; p.y += s * 0.35; _c.draw_string_outline(f, p, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s, int(3 * _u), Color(0.06, 0.04, 0.1, 0.7)); _c.draw_string(f, p, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, s, q[4])
func _text(t: String, p: Vector2, s: float, align := 0, c := PALE) -> void: _texts.append([t, p, s, align, c])
func _icon(k: String, r: Rect2, c := Color.WHITE) -> void:
	if _cell.has(k): _icons.append([k, r, c])
	else: _a.draw_circle(r.get_center(), r.size.x * 0.34, Color.from_hsv(float(absi(hash(k)) % 97) / 97.0, 0.5, 0.85)); _text(game.data.name(k).left(4), r.get_center(), 10, 1)
var _style := {}
func _box(r: Rect2, c: Color, round_ := 10.0, edge := Color(0, 0, 0, 0)) -> void:
	var k := [c, int(round_ * _u), edge]; 
	if not _style.has(k): var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(k[1]); s.border_color = edge; s.set_border_width_all(int(2 * _u) if edge.a > 0.0 else 0); _style[k] = s
	_a.draw_style_box(_style[k], r)
func _button(n: String, r: Rect2, t: String, f: Callable, on := true, s := 16.0) -> void: _spots[n] = r; _do[n] = f; _box(r, INK if _hot != n else Color(0.3, 0.2, 0.36, 0.85), 12, Color(1, 0.85, 0.6, 0.35 if on else 0.1)); _text(t, r.get_center(), s, 1, PALE if on else Color(PALE, 0.4))
func _panel(w: float, h: float) -> Rect2: var r := Rect2((_w - Vector2(w, h) * _u) / 2, Vector2(w, h) * _u); _spots.panel = r; _box(r, Color(0.12, 0.09, 0.2, 0.9), 16, Color(1, 0.85, 0.6, 0.3)); return r
func _title() -> void:
	_text("NIGHT FERRY", Vector2(_w.x / 2, 62 * _u), 40, 1); var y := [118.0]; var bw := 210.0; var put := func(n: String, t: String, f: Callable) -> void: _button(n, Rect2(_w.x / 2 - bw / 2 * _u, y[0] * _u, bw * _u, 44 * _u), t, f); y[0] += 52.0
	var live: Array = _worlds.filter(func(q: Dictionary) -> bool: return not q.over); var go := func(q: Dictionary) -> void: game.sound.unlock(); if game.go(q.id, q.who): who = q.who
	if live: put.call("continue", "Continue, day %d" % live[0].day, go.bind(live[0]))
	put.call("new", "New world", func() -> void: game.sound.unlock(); game.new_world(who)); put.call("joinp", "Join friends", func() -> void: open("join"))
	for i in range(1, mini(4, live.size())): var q: Dictionary = live[i]; _button("world%d" % i, Rect2(_w.x / 2 + 130 * _u, (118 + (i - 1) * 52) * _u, 170 * _u, 44 * _u), "Day %d, %s" % [q.day, game.data.person(q.who).name], go.bind(q), true, 13.0)
	var l: Array = game.data.people.keys(); for i in l.size(): var k: String = l[i]; var r := Rect2(_w.x / 2 + (i - 2) * 104 * _u, _w.y - 62 * _u, 98 * _u, 44 * _u); _button("who_" + k, r, game.data.person(k).name, func() -> void: who = k); if k == who: _box(r.grow(2 * _u), Color(1, 0.8, 0.4, 0.22), 12, Color(1, 0.85, 0.5, 0.9))
	if game.state == "build": _text("...", Vector2(_w.x / 2, 95 * _u), 20, 1)
func _joinpage() -> void:
	_panel(420, 290); var c := _w / 2; if page == "wait": _text("Knocking on %s ..." % typed if game.link.status != "in" else "Fetching the world  %d%%" % int(game.link.parcel.share("all") * 100), c, 20, 1); _button("no", Rect2(c + Vector2(-60, 70) * _u, Vector2(120, 42) * _u), "Back", func() -> void: game.link.close(); game.title({"seed": randi() & 0xffffff}); title()); return
	_text("Code: " + (typed + "____").left(4), c + Vector2(0, -118) * _u, 24, 1)
	var l: String = game.LETTERS; for i in l.length(): _button("k_" + l[i], Rect2(c + Vector2(-196 + (i % 8) * 49, -92 + i / 8 * 46) * _u, Vector2(45, 42) * _u), l[i], func() -> void: if typed.length() < 4: typed += l[i])
	_button("del", Rect2(c + Vector2(147, 0) * _u, Vector2(45, 42) * _u), "<", func() -> void: typed = typed.left(-1)); _button("go", Rect2(c + Vector2(10, 62) * _u, Vector2(180, 44) * _u), "Join", _join, typed.length() == 4); _button("no", Rect2(c + Vector2(-190, 62) * _u, Vector2(180, 44) * _u), "Back", title)
func _hud() -> void:
	var me: RefCounted = game.me; var u := _u; var x := 14.0
	for m: Array in [["health", "e05a5a"], ["hunger", "e8a848"], ["mind", "9a8af0"]]: var v: float = me.meters[m[0]] / me.most(m[0]); var r := Rect2(x * u, 12 * u, 84 * u, 16 * u); _box(r, INK, 8); _box(Rect2(r.position + Vector2(2, 2) * u, Vector2(maxf(8.0, 80.0 * v), 12) * u), Color(m[1]) if v > 0.3 or fmod(game.world.clock, 0.8) < 0.5 else Color.WHITE, 6); _text(str(int(me.meters[m[0]])), r.get_center(), 11, 1); x += 90.0
	var c: float = game.world.clock; _text("Day %d  %s  %d:%02d" % [game.time.day(c), game.time.part(c), int(game.time.left(c)) / 60, int(game.time.left(c)) % 60], Vector2(_w.x - 64 * u, 20 * u), 14, 2)
	_button("pause", Rect2(_w.x - 52 * u, 6 * u, 44 * u, 40 * u), "II", func() -> void: open("pause"); game.pause(true)); _button("make", Rect2(14 * u, 40 * u, 74 * u, 42 * u), "Make", func() -> void: open("make"))
	if code != "": _text("Door: " + code, Vector2(290 * u, 20 * u), 14)
	# pockets
	var l: Array = me.pockets.slots.slice(0, me.pockets.own()); var s: float = minf(44.0, (_w.x / u - 250.0) / (l.size() + 2)); var x0: float = _w.x / u / 2 - s * (l.size() + 2) / 2.0 - 40.0
	for i in l.size(): _slot("slot%d" % i, Rect2((x0 + i * s) * u, _w.y - (s + 6) * u, (s - 3) * u, (s - 3) * u), l[i], _tap_slot.bind(i))
	_slot("hand", Rect2((x0 + l.size() * s + 8) * u, _w.y - (s + 6) * u, (s - 3) * u, (s - 3) * u), me.pockets.worn.hand, func() -> void: me.let_go_worn("hand"), Color(0.4, 0.26, 0.2, 0.8))
	_slot("pack", Rect2((x0 + (l.size() + 1) * s + 12) * u, _w.y - (s + 6) * u, (s - 3) * u, (s - 3) * u), me.pockets.worn.pack, _tap_pack, Color(0.3, 0.2, 0.36, 0.8)); if me.pockets.worn.pack == null: _text("Body", _spots.pack.get_center(), 10, 1, Color(PALE, 0.5))
	# the two buttons of the right thumb
	if not me.dead: _thumb(me)
	elif game.players.size() > 1: _spots["act"] = Rect2(_w.x - 104 * u, _w.y - 112 * u, 92 * u, 92 * u); _button("letgo", _spots.act.grow(-14 * u), "Let go", func() -> void: me.down.t = minf(me.down.get("t", 0.0), 0.5), false, 14)
	if game.input.stick: _a.draw_arc(game.input.stick[0], game.input.REACH * u, 0, TAU, 40, Color(1, 1, 1, 0.35), 2 * u, true); _a.draw_circle(game.input.stick[1], 20 * u, Color(1, 1, 1, 0.3))
	if _mark[1] > 0.0: _a.draw_arc(pic.on_glass(_mark[0]), (8 + 22 * (0.6 - _mark[1])) * u, 0, TAU, 24, Color(1, 0.9, 0.6, _mark[1]), 2 * u, true)
	for i in _rows.size(): _text(_rows[i][0], Vector2(_w.x - 14 * u, (64 + i * 18) * u), 14, 2, Color(PALE, minf(1.0, _rows[i][1])))
	if me.dead: _text("You are down. A friend can lift you.  %d" % ceili(me.down.get("t", 0.0)) if game.players.size() > 1 and me.down else "", Vector2(_w.x / 2, _w.y * 0.4), 22, 1)
	elif me.dark > 0.3: _text("Too dark. Make light!", Vector2(_w.x / 2, _w.y * 0.3), 22, 1, Color(1, 0.6, 0.5))
	if me.fight.breath < me.fight.most_breath() - 0.5 or me.fight.ring: var k: float = me.fight.breath / 100.0; var q: Vector2 = pic.on_glass(me.p + Vector3.UP * 2.1) - Vector2(26 * u, 0); _box(Rect2(q, Vector2(52, 6) * u), INK, 3); _box(Rect2(q + Vector2(1, 1) * u, Vector2(maxf(3.0, 50 * k), 4) * u), Color("a8e0c0") if k > 0.25 else Color("ff8a5a"), 2)
	if game.dusk_ > 0.0 and _story[1] > 0.0: _text(_story[0], Vector2(_w.x / 2, _w.y * 0.45), 19, 1, Color(PALE, game.dusk_))
## The right thumb. In peace: the big button does the sensible thing, the small one hits. In a ring (something means me): the big one strikes (hold: harder), guard left of it, step above, skills further out. core/input.gd finds them by these names.
func _thumb(me: RefCounted) -> void:
	var u := _u; var big := Rect2(_w.x - 104 * u, _w.y - 112 * u, 92 * u, 92 * u); var round_ := func(n: String, r: Rect2, t: String, c: Color, on: bool) -> void: _spots[n] = r; var hot: bool = game.input.held(n); _a.draw_circle(r.get_center(), r.size.x / 2 * (0.93 if hot else 1.0), c if on else Color(c, 0.35)); _a.draw_arc(r.get_center(), r.size.x / 2 - 1.5 * u, 0, TAU, 36, Color(1, 0.85, 0.6, 0.75 if on else 0.25), 2 * u, true); if t != "": _text(t, r.get_center(), 13, 1, PALE if on else Color(PALE, 0.5))
	if me.fight.ring:
		var close: bool = me.fight.helps()
		round_.call("act" if close else "strike", big, me.target.word if close else "", Color(0.34, 0.1, 0.14, 0.8), true); if not close: _icon(me.pockets.hand() if me.pockets.hand() != "" else "stone", big.grow(-20 * u)); _text("Strike", Vector2(big.get_center().x, big.end.y - 8 * u), 14, 1)
		if me.fight.charge > 0.0: _a.draw_arc(big.get_center(), big.size.x / 2 - 5 * u, -PI / 2, -PI / 2 + TAU * me.fight.charge, 32, Color(1, 0.8, 0.4), 6 * u, true)
		round_.call("guard", Rect2(_w.x - 168 * u, _w.y - 84 * u, 58 * u, 58 * u), "Guard", Color(0.14, 0.18, 0.34, 0.8), me.fight.breath > 5.0); round_.call("step", Rect2(_w.x - 126 * u, _w.y - 172 * u, 58 * u, 58 * u), "Step", Color(0.14, 0.26, 0.24, 0.8), me.fight.breath > 9.0)
		for i in me.active.size(): var n: String = me.active[i]; var left: float = me.fight.every.get(n, 0.0); round_.call("skill%d" % (i + 1), Rect2(_w.x - (186 if i == 0 else 62) * u, _w.y - (144 if i == 0 else 166) * u, 50 * u, 50 * u), str(ceili(left)) if left > 0.0 else str(game.data.skills.skills[n].name).get_slice(" ", 0), Color(0.3, 0.2, 0.36, 0.8), left <= 0.0)
		return
	var t: Dictionary = me.target; var on := not t.is_empty() and not t.has("need"); round_.call("act", big, "", Color(0.16, 0.11, 0.24, 0.8), on)
	if t: _icon(t.icon, big.grow(-16 * u), Color(1, 1, 1, 0.45 if t.has("need") else 1.0)); _text("Need " + game.data.name(t.need) if t.has("need") else t.word, Vector2(big.get_center().x, big.end.y - 8 * u), 15, 1)
	if me.doing and not me.doing.get("go", true) and me.doing.get("secs", 0.0) > 0.55: _a.draw_arc(big.get_center(), big.size.x / 2 - 5 * u, -PI / 2, -PI / 2 + TAU * clampf(me.doing.on / me.doing.secs, 0, 1), 32, Color(1, 0.8, 0.4), 5 * u, true)
	round_.call("strike", Rect2(_w.x - 170 * u, _w.y - 128 * u, 56 * u, 56 * u), "Cancel" if me.placing else "Hit", Color(0.3, 0.1, 0.14, 0.7), true)
func _tap_pack(long: bool) -> void:
	if long: game.me.throw_pack()
	else: open("pack")
func _pack() -> void:                                           # what is on the body, and what is in the pack
	var P: RefCounted = game.me.pockets; var n: int = P.size() - P.own(); var r := _panel(420, 92 + 52 * ceilf(n / 8.0)); r.position.y -= 26 * _u; var at := r.position + Vector2(10, 34) * _u
	_text({"light": "Light", "laden": "Laden", "groaning": "Groaning"}[game.me.fight.burden()] + "    %d tags" % game.me.tags(), r.position + Vector2(210, 48) * _u, 14, 1); at.y += 32 * _u
	for i in P.SLOTS.size() - 1: var w: String = P.SLOTS[i + 1] if i < 6 else ""; _slot("worn_" + w, Rect2(at + Vector2(i * 54 + 30, 0) * _u, Vector2(50, 46) * _u), P.worn[w], func() -> void: game.me.let_go_worn(w), Color(0.4, 0.26, 0.2, 0.8)); if P.worn[w] == null: _text(w, at + Vector2(i * 54 + 55, 23) * _u, 10, 1, Color(PALE, 0.45))
	for i in n: _slot("slot%d" % (P.own() + i), Rect2(at + Vector2(4 + (i % 8) * 50, 54 + i / 8 * 50) * _u, Vector2(46, 46) * _u), P.slots[P.own() + i], _tap_slot.bind(P.own() + i))
func _talk() -> void:                                            # folk.now: who, one line, then up to eight answers; a tap anywhere goes on
	var n: Dictionary = game.folk.now; if n.is_empty(): page = ""; return
	var l: Array = n.choices; var two := l.size() > 4; var r := _panel(520, 104 + 42 * (ceilf(l.size() / 2.0) if two else l.size())); _text(n.name, r.position + Vector2(20, 24) * _u, 14, 0, Color("ffca7a")); var s: String = n.say[1]; var y := 50.0
	for line: String in _lines(s, 480 * _u, 17): _text(line, r.position + Vector2(20, y) * _u, 17); y += 22
	if n.more: _text("...", r.position + Vector2(490, 84) * _u, 18, 1); _spots.more = Rect2(Vector2.ZERO, _w); _do.more = game.folk.next; return
	for i in l.size(): _button("say%d" % i, Rect2(r.position + (Vector2(14 + (i % 2) * 248, 94 + i / 2 * 42) if two else Vector2(14, 94 + i * 42)) * _u, Vector2(242 if two else 492, 37) * _u), l[i][0], l[i][2] if l[i][1] else func() -> void: game.sound.play("no"), l[i][1], 14)
func _lines(t: String, w: float, size: int) -> Array:
	var o := [""]; for q: String in t.split(" "): if ThemeDB.fallback_font.get_string_size(o[-1] + " " + q, HORIZONTAL_ALIGNMENT_LEFT, -1, int(size * _u)).x > w and o[-1] != "": o.append(q)
	else: o[-1] = (o[-1] + " " + q).strip_edges()
	return o
var _story := ["", 0.0]
func told(t: String, secs: float) -> void: _story = [t, secs + 1.0]      # one sentence on the dark (an outcome)
func _slot(n: String, r: Rect2, s: Variant, f: Callable, c := INK) -> void:
	_spots[n] = r; _do[n] = f; _box(r, c if _hot != n else Color(0.35, 0.25, 0.4, 0.85), 8, Color(1, 0.85, 0.6, 0.25)); if s == null: return
	_icon(s[0], r.grow(-2 * _u)); if s[1] > 1: _text(str(s[1]), r.end - Vector2(4, 8) * _u, 12, 2)
	if s[2] > 0.0: var k: float = s[2] / maxf(1.0, game.me.pockets.fresh(s[0], 1, 0.0)[2]); _a.draw_rect(Rect2(r.position + Vector2(4, r.size.y / _u - 5) * _u, Vector2((r.size.x - 8 * _u) * k, 2 * _u)), Color(0.5, 0.9, 0.5) if k > 0.3 else Color(1, 0.4, 0.3))
	if s[3] > 0.0: var k := clampf((s[3] - game.world.clock) / float(game.data.item(s[0]).get("rot", 900)), 0.0, 1.0); _a.draw_rect(Rect2(r.position + Vector2(4, 3) * _u, Vector2((r.size.x - 8 * _u) * k, 2 * _u)), Color(0.6, 0.9, 0.4) if k > 0.4 else Color(1, 0.7, 0.3))
func _tap_slot(long: bool, i: int) -> void:
	var s: Variant = game.me.pockets.slots[i]; if s == null: return
	if page in ["chest", "pot"] and thing: var q: Variant = game.me.pockets.cut(i, 1 if page == "pot" else 999); game.ask(["in", thing.id, [game.data.no(q[0]), q[1], q[2], q[3]]]); return
	if long or game.me.word(i) == "": page = "item"; _sel = i; return
	game.me.use(i)
func _item() -> void:
	var s: Variant = game.me.pockets.slots[_sel] if _sel >= 0 and _sel < game.me.pockets.slots.size() else null; if s == null: page = ""; return
	var r := Rect2(_spots["slot%d" % _sel].get_center() - Vector2(90, 148) * _u, Vector2(180, 120) * _u); r.position.x = clampf(r.position.x, 8 * _u, _w.x - r.size.x - 8 * _u); _spots.panel = r; _box(r, Color(0.12, 0.09, 0.2, 0.92), 14, Color(1, 0.85, 0.6, 0.3)); _text(game.data.name(s[0]), r.position + Vector2(90, 20) * _u, 16, 1); var w: String = game.me.word(_sel)
	if w != "": _button("use", Rect2(r.position + Vector2(10, 38) * _u, Vector2(160, 34) * _u), w, func() -> void: game.me.use(_sel); close(), true, 14)
	_button("drop1", Rect2(r.position + Vector2(10, 78) * _u, Vector2(77, 34) * _u), "Drop 1", func() -> void: game.me.let_go(_sel, false), true, 13); _button("dropall", Rect2(r.position + Vector2(93, 78) * _u, Vector2(77, 34) * _u), "Drop all", func() -> void: game.me.let_go(_sel); close(), true, 13)
var _group := "tools"
func _make() -> void:                                           # a row of groups, the recipes of one, and the chosen one below
	var r := _panel(560, 270); var l: Array = game.data.recipes; var n := 0; var gs: Array = game.data.groups.filter(func(g: Dictionary) -> bool: return l.any(func(x: Dictionary) -> bool: return x.group == g.id and game.me.shown(x)))
	for i in gs.size(): var g: String = gs[i].id; _button("g_" + g, Rect2(r.position + Vector2(12 + i * 77, 10) * _u, Vector2(73, 32) * _u), gs[i].name, func() -> void: _group = g; _sel = -1, g == _group, 12)
	for i in l.size():
		var q: Dictionary = l[i]; if q.group != _group or not game.me.shown(q): continue
		var c: String = game.me.can(q.id); var b := Rect2(r.position + Vector2(12 + (n % 8) * 67, 52 + n / 8 * 62) * _u, Vector2(62, 58) * _u); n += 1; _spots["r_" + q.id] = b; _do["r_" + q.id] = func() -> void: _sel = i
		_box(b, Color(0.3, 0.24, 0.42, 0.9) if c == "" else INK, 10, Color(1, 0.85, 0.5, 0.9) if i == _sel else Color(1, 0.85, 0.6, 0.15)); _icon(q.makes, Rect2(b.position + Vector2(8, 5) * _u, Vector2(46, 46) * _u), Color(1, 1, 1, 1.0 if c == "" else 0.45 if c == "missing" else 0.2))
	if _sel < 0: _text("What shall it be?", r.position + Vector2(280, 228) * _u, 15, 1); return
	var q: Dictionary = l[_sel]; var c: String = game.me.can(q.id); _text(game.data.name(q.makes), r.position + Vector2(20, 206) * _u, 17); _text(str(q.get("line", "")), r.position + Vector2(20, 252) * _u, 12); var x := 20.0
	for k: String in q.needs: _icon(k, Rect2(r.position + Vector2(x, 214) * _u, Vector2(28, 28) * _u)); _text("%d/%d" % [game.me.pockets.count(k), q.needs[k]], r.position + Vector2(x + 30, 230) * _u, 13, 0, PALE if game.me.pockets.count(k) >= q.needs[k] else Color(1, 0.5, 0.4)); x += 74.0
	_button("do", Rect2(r.position + Vector2(410, 200) * _u, Vector2(138, 42) * _u), {"": "Build" if q.get("builds", false) else "Make", "missing": "Not enough", "bench": "Needs a Bench"}[c], func() -> void: if game.me.make(q.id) and q.get("builds", false): close(), c == "")
func _chest() -> void:
	if thing == null: page = ""; return
	var pot := page == "pot"; var n := 3 if pot else int(thing.def.get("holds", 12)); var r := _panel(330, 120 if pot else 170); r.position.y -= 40 * _u; _text(game.data.name(thing.kind), r.position + Vector2(165, 60) * _u, 16, 1); var b: Array = thing.d.get("in" if pot else "bag", [])
	for i in n: var s: Variant = b[i] if i < b.size() else null; _slot("in%d" % i, Rect2(r.position + Vector2(12 + (i % 6) * 51 + (76 if pot else 0), 78 + i / 6 * 51) * _u, Vector2(48, 48) * _u), ([game.data.kind(s), 1, 0.0, 0.0] if pot else [game.data.kind(s[0]), s[1], s[2], s[3]]) if s != null else null, func() -> void: game.ask(["out", thing.id, i]))
func _pause() -> void:
	_panel(260, 230); var c := _w / 2; _button("resume", Rect2(c + Vector2(-100, -100) * _u, Vector2(200, 42) * _u), "Go on", close); _button("door", Rect2(c + Vector2(-100, -50) * _u, Vector2(200, 42) * _u), "Code " + code if code != "" else "Let friends in", func() -> void: if code == "": code = game.open_door(); if code == "": note = ["There is no line here. Open the game on its page.", 4.0]
	); _button("home", Rect2(c + Vector2(-100, 0) * _u, Vector2(200, 42) * _u), "Save and leave", func() -> void: game.leave(); code = ""; title())
