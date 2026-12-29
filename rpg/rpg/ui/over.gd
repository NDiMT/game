extends "res://rpg/ui/goods.gd"
## The pages over the world. mode: "" pause bag journal shop set end (dead) done (the chapter is over) part (this version is over: To be continued). The world stands still behind them; behind a shop it goes on, the merchant is looked at.
const Save := preload("res://rpg/save.gd")
const Paper := preload("res://rpg/ui/paper.gd")
const DEAD := ["The undertaker charges by the visit.", "Odo has kept your place.", "It was only a short walk back.", "Somebody will be cross about the flowers."]
var mode := ""
var _held := 0                                                  # when the world was stopped
var _since := 0.0
var _copied := 0.0
var _word := 0
var _back := ""                                                  # the page the settings go back to
var _look_at := ""                                               # the quest one reads about
func mode_() -> String: return mode
func setup(hud_: Control) -> void: hud = hud_; play = hud.play; input = hud.input; start(hud.look); play.entered.connect(_him); Paper.begin()
func _him() -> void: if stand == null and play.me.rules and not play.bare: stand = Stand.new(); stand.ready_him(play)      # the first place is still dark: he is made now
func trade(w: String) -> void: who = w; side_ = "buy"; sel = ""; leaf = 0; _said = ["", 0.0]; show_page("shop"); _says("shop")
func show_page(m: String) -> void:
	if mode == m: return
	var was := mode; mode = m; at = ""; _since = 0.0; _down.clear()
	if was == "": input.clear(); input.on = false; if m == "pause": play.save_now()
	if m == "set": _back = was
	if m == "bag" and was != "shop": sel = ""; leaf = 0; side_ = "buy"
	if m == "end": _word = randi() % DEAD.size()
	if (m == "shop") != (was == "shop"): play.reading = "shop" if m == "shop" else ""; if was == "shop": play._use_again = play.now() + 400; play.keep(0.5)
	if stand and m == "bag" and not stand.on: stand.enter()
	elif stand and m != "bag" and stand.on: stand.leave()
	if m == "": input.on = true; input.clear()
	if m == "part": play.save_now(); play.reading = "part"
	elif was == "part": play.reading = ""; play._use_again = play.now() + 400
	var still := m in ["pause", "bag", "journal", "set", "part"]
	if still and _held == 0: _hold(true); _held = Time.get_ticks_msec()
	elif not still and _held > 0:
		var gone := Time.get_ticks_msec() - _held; _held = 0; _hold(false)
		for q: Node in play.monsters.values(): if q.get("blow") is Dictionary and q.blow.has("at"): q.blow.at += gone      # a blow that was under way comes as late as it would have
func _hold(yes: bool) -> void:
	var top := look.get_parent(); if top.has_method("hold"): top.hold(yes)
	else: top.set_process(not yes)
func back() -> void:
	match mode:
		"set": show_page(_back if _back != "" else "pause")
		"bag", "shop":
			if sel != "": sel = ""
			else: show_page("")
		"pause", "journal": show_page("")
func taken() -> Array: return [Rect2(Vector2.ZERO, Kit.art(look))] if mode != "" else []
func _process(dt: float) -> void:
	super(dt); deaf = mode == ""; _tick(dt); _copied = maxf(0.0, _copied - dt); if play == null: return
	if mode == "shop" and not play.me.alive(): show_page("")
	if play.phase in ["over", "won"]:
		if mode in ["", "pause", "set", "bag", "journal", "shop"] and play.since > 1.6: show_page("end")
	elif mode == "end": show_page("")
	if mode != "": _since += dt
func leave() -> void:
	play.save_now(); if stand: stand.leave()
	if _held > 0: _held = 0; _hold(false)
	look.get_parent().leave()
func _exit_tree() -> void: if stand and is_instance_valid(stand): stand.leave(); stand.queue_free(); stand = null
func open_stars() -> void:
	show_page(""); if stars_there(): load("res://rpg/ui/sky.gd").open(play)
func missed(_p: Vector2) -> void: pass
func _keyed(e: InputEventKey) -> void:
	if e.keycode in [KEY_I, KEY_TAB] and mode == "bag" or e.keycode == KEY_J and mode == "journal": show_page(""); return
	super(e)

func _draw() -> void:
	first(); var s: Rect2 = Kit.safe(look); var a := Kit.art(look)
	match mode:
		"pause": _pause(s, a)
		"bag": _bag(s, a); corner(back); _row(s)
		"journal": _journal(s, a); corner(back); _row(s)
		"shop": _shop(s, a); corner(back)
		"set": _options(s, a)
		"end": _end(s, a)
		"done": _done(s, a)
		"part": _part(s, a)
	last()
func _row(s: Rect2) -> void: _tabs(s, [["bag", "Bag", show_page.bind("bag")], ["journal", "Journal", show_page.bind("journal")]] + ([["sky", "Stars", open_stars]] if stars_there() else []), mode)
func _pause(s: Rect2, a: Vector2) -> void:
	dark(0.42); Kit.shade(self, Rect2(0, 0, a.x * 0.62, a.y), 0.92, 0.0, true); var x := s.position.x + u(28); var w := u(250); var bh := maxf(u(50), 34.0); var y := maxf(s.position.y + u(6), a.y * 0.5 - (bh * 4.0 + u(64)) * 0.5)
	Kit.text(self, play.place.say() if play.place else "", Vector2(x, y + Kit.line("head")), Color(1.1, 1.1, 1.1), "head"); var min_ := int(play.tale.seconds / 60.0); Kit.text(self, "%s, level %d, %s" % [str(play.tale.made.get("name", "")), r_().level, "%d minutes" % min_ if min_ > 1 else "a minute"], Vector2(x, y + Kit.line("head") + Kit.line()), Kit.DIM); y += u(62)
	for o: Array in [["on", "Go on", show_page.bind("")], ["journal", "Journal", show_page.bind("journal")], ["set", "Options", show_page.bind("set")], ["leave", "Leave", leave]]:
		var r := Rect2(x - u(14), y, w, bh); var on := hot(o[0]) or pressed(o[0]); if on: Kit.stroke(self, r.grow_individual(20, -2, 10, -2), 0.6, 30.0); Kit.glow(self, Vector2(x, r.get_center().y), u(40), Color(Kit.EMBER, 0.30))
		Kit.stud(self, Vector2(x - u(2), r.get_center().y), u(4) if on else u(3), Color(Kit.GOLD, 1.0 if on else 0.7)); Kit.text(self, o[1], Vector2(x + u(14), r.get_center().y + Kit.high("head") * 0.35), Color(1.15, 1.12, 1.05) if on else Color(0.92, 0.92, 0.92), "head"); spot(o[0], r, o[2]); y += bh
func _options(s: Rect2, a: Vector2) -> void:
	dark(0.72); corner(back); var w := minf(s.size.x - 2.0 * (maxf(u(44), 34.0) + u(12)), u(470)); settings(Rect2(roundf(a.x * 0.5 - w * 0.5), s.position.y + u(6), w, s.size.y - u(12)))
	if Save.where() == "": var h := maxf(u(44), 32.0); button("copy", Rect2(s.end.x - u(120), s.position.y, u(120), h), "Copy game" if _copied <= 0.0 else "Copied", func() -> void: play.save_now(); DisplayServer.clipboard_set(Save.code()); _copied = 2.0)
## One leaf of paper: what is going on, in five lines. The other matters by name at the left
func _journal(s: Rect2, a: Vector2) -> void:
	dark(0.60); Kit.shade(self, Rect2(0, 0, a.x * 0.5, a.y), 0.85, 0.0, true); var h := maxf(u(44), 32.0); var top := s.position.y + h + u(8); var tale: RefCounted = play.tale; var ids: Array = tale.quests.keys(); var on: String = tale.watch(); var lw := clampf(s.size.x * 0.32, u(180), u(290))
	ids.sort_custom(func(p: String, q: String) -> bool: return int(tale.stage(p) >= tale.DONE) * 2 - int(p == "main") < int(tale.stage(q) >= tale.DONE) * 2 - int(q == "main")); if not _look_at in ids: _look_at = on if on in ids else ids[0] if ids else ""
	var rh := minf(maxf(u(46), 32.0), (s.end.y - top) / maxf(1.0, mini(ids.size(), 8))); var y := top
	for id: String in ids.slice(0, 8):
		var r := Rect2(s.position.x, y, lw, rh); var over: bool = tale.stage(id) >= tale.DONE; var here_ := id == _look_at; if here_: Kit.stroke(self, r, 0.7, u(24)); Kit.glow(self, Vector2(r.position.x + u(10), r.get_center().y), u(30), Color(Kit.EMBER, 0.28))
		Kit.stud(self, Vector2(r.position.x + u(10), r.get_center().y), u(4) if id == on else u(2.6), Kit.GOLD if id == on else Color(Kit.ASH, 0.8)); var t: String = str(Story.quest(id).get("name", id.capitalize())); var f := "caps" if Kit.wide(t, "caps") < lw - u(26) else "caps2"; Kit.text(self, t, Vector2(r.position.x + u(24), r.get_center().y + Kit.high(f) * 0.35), Color(0.55, 0.52, 0.5) if over else Color(1.1, 1.1, 1.1) if here_ else Color(0.85, 0.84, 0.82), f)
		spot("q:" + id, r, func() -> void: _look_at = id; if tale.stage(id) < tale.DONE: play.watch(id)); y += rh
	var p := Rect2(s.position.x + lw + u(16), top - u(4), s.end.x - s.position.x - lw - u(16), s.end.y - top + u(4)); Paper.lay(self, p); var x := p.position.x + p.size.x * 0.085; var w := p.size.x * 0.83; y = p.position.y + p.size.y * 0.09 + Kit.line("head") * 0.8
	if _look_at == "": Kit.text(self, "Nothing is written here yet", Vector2(x, y), Paper.INK, "aside"); return
	var id := _look_at; var done: bool = tale.stage(id) >= tale.DONE; Kit.text(self, str(Story.quest(id).get("name", id.capitalize())), Vector2(x, y), Paper.INK, "head" if Kit.wide(str(Story.quest(id).get("name", "")), "head") < w else "caps"); y += Kit.line("head") * 0.4; Kit.hair(self, x, y, w, Color(Paper.PALE, 0.6)); y += Kit.line("aside") * 1.05
	var l: Array = Story.lines(Story.quest(id).get("ends", [{}])[tale.ends.get(id, 0)].get("journal")) if done and int(tale.ends.get(id, -1)) >= 0 else Story.lines(Story.stage(id, tale.stage(id)).get("journal")) if not done else ["It is done."]
	for t: String in l:
		for row in Kit.lines(tale.text(t), w, "aside"): Kit.text(self, row, Vector2(x, y), Paper.INK, "aside"); y += Kit.line("aside")
	y += Kit.line() * 0.6
	for g: Dictionary in tale.goals(id) if not done else []:
		if y > p.end.y - p.size.y * 0.08: break
		Kit.stud(self, Vector2(x + u(5), y - Kit.high() * 0.3), u(4), Paper.INK if not g.done else Color(Paper.PALE, 0.7)); var rows := Kit.lines(g.say, w - u(20))
		for row in rows:
			Kit.text(self, row, Vector2(x + u(18), y), Paper.INK if not g.done else Color(Paper.PALE, 0.9)); if g.done: Kit.fill(self, Rect2(x + u(16), y - Kit.high() * 0.28, Kit.wide(row) + u(4), 1), Color(Paper.INK, 0.8))
			y += Kit.line()
func _end(s: Rect2, a: Vector2) -> void:
	var k := clampf(_since * 0.9, 0.0, 1.0); dark(0.88 * k); var m := roundf(a.x * 0.5); var y := roundf(a.y * 0.40); var bh := maxf(u(52), 34.0); var w := u(190); Kit.glow(self, Vector2(m, y), u(260), Color(Kit.BLOOD, 0.10 * k))
	Kit.text(self, "Dead Again", Vector2(m, y), Color(1, 1, 1, k), "black", 1); Kit.hair(self, m - u(130), y + u(14), u(260), Color(Kit.GOLD, 0.7 * k)); var k2 := clampf(_since - 0.6, 0.0, 1.0); Kit.text(self, DEAD[_word], Vector2(m, y + u(22) + Kit.line("aside")), Color(Kit.BONE, k2), "aside", 1)
	if _since > 1.0: button("again", Rect2(m - w * 0.5, s.end.y - bh - u(38), w, bh), "Get up", func() -> void: look.get_parent().wake(), "", true); button("leave", Rect2(s.position.x, s.end.y - bh, u(110), bh), "Leave", func() -> void: look.get_parent().leave())
## As far as this version goes (effect end:part, rpg/tale.gd OUT). Nothing is lost: he may stay and finish what is open up here, and the same game goes on from this hole one day
func _part(s: Rect2, a: Vector2) -> void:
	var q := minf(1.0, _since * 0.8); dark(0.2 * q); Kit.shade(self, Rect2(0, 0, a.x, a.y * 0.5), 0.75 * q, 0.0); Kit.shade(self, Rect2(0, a.y * 0.5, a.x, a.y * 0.5), 0.0, 0.85 * q)
	var bh := maxf(u(52), 34.0); var m := roundf(a.x * 0.5); var k := clampf(_since - 0.5, 0.0, 1.0); var y := s.position.y + a.y * 0.16; Kit.text(self, "To be continued", Vector2(m, y), Color(1.1, 1.1, 1.1, k), "black", 1); Kit.hair(self, m - u(130), y + u(12), u(260), Color(Kit.GOLD, 0.7 * k)); y += u(14) + Kit.line("aside")
	Kit.text(self, "There are stars down there. Somebody will have to go and look.", Vector2(m, y), Color(Kit.BONE, k), "aside", 1); var tale: RefCounted = play.tale; var k2 := clampf(_since - 1.4, 0.0, 1.0); var lit: int = r_().lit.size(); y = s.end.y - bh - u(20) - Kit.line("small") * 2.3
	var open: Array = tale.quests.keys().filter(func(id: String) -> bool: return id != "main" and tale.stage(id) < tale.DONE).map(func(id: String) -> String: return str(Story.quest(id).get("name", id)))
	Kit.text(self, "%s, level %d, %s lit, %d min. Your game is kept and goes on from this hole." % [str(tale.made.get("name", "")), r_().level, "one star" if lit == 1 else "no star" if lit == 0 else "%d stars" % lit, maxi(1, int(tale.seconds / 60.0))], Vector2(m, y), Color(Kit.BONE, k2), "small", 1)
	Kit.text(self, "Still open up here: " + ", ".join(open) if open else "People up here still have things to say to you.", Vector2(m, y + Kit.line("small")), Color(Kit.GOLD, k2), "small", 1)
	if _since > 1.6: var w := u(190); button("stay", Rect2(m - w - u(10), s.end.y - bh - u(8), w, bh), "Stay a while", show_page.bind(""), "", true); button("leave", Rect2(m + u(10), s.end.y - bh - u(8), w, bh), "Leave", leave)
func _done(s: Rect2, a: Vector2) -> void:                             # effect end:chapter
	dark(minf(1.0, _since * 0.7)); var bh := maxf(u(52), 34.0); var m := roundf(a.x * 0.5); var y := roundf(a.y * 0.42); var k := clampf(_since - 0.8, 0.0, 1.0); Kit.text(self, "Here ends the first chapter", Vector2(m, y), Color(1, 1, 1, k), "head", 1); Kit.hair(self, m - u(130), y + u(12), u(260), Color(Kit.GOLD, 0.7 * k))
	if _since > 1.6: button("leave", Rect2(m - u(95), s.end.y - bh - u(38), u(190), bh), "Leave", func() -> void: look.get_parent().leave(), "", true)
