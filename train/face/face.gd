extends Control
## Everything on the glass: a stand-in of FRAME, drawn with plain shapes and two letters. The FACE builder replaces this folder and keeps:
##   setup(game) tick(dt)   page  "" in play, else "title" "code" "wait" "pause" "crew"     title()  open(name)  close()
##   touch(finger, 0 down 1 moves 2 up, place) -> bool mine     hover(place)     key(key, pressed) -> bool     typing() -> bool
##   spots() -> {"act": Rect2, "swing": Rect2, every button by its name}: input, tools and tests find them by it      press(name) as if touched
##   told(text, secs, colour)  the big line in the upper middle
## Measures in points of a phone 390 high: u pixels each. The map is no page: it lies over the running train (S.phase == "map") and play goes on.
const Run := preload("res://play/run.gd")
const INK := Color("#2a1a2e")
const PAPER := Color("#fff3dc")
const RED := Color("#e8483a")
const GOLD := Color("#ffc83c")
const ICE := Color("#7fd0e8")
const GREEN := Color("#7cc46a")
var game: Node
var S: RefCounted
var page := "title"
var who := "gaskell"
var typed := ""
var u := 1.0
var w := Vector2(844, 390)                                       # the glass in points
var safe := 12.0
var head: FontFile
var say_: FontFile
var _btn := {}                                                  # name -> [rect in points, what it does, text]
var _sel := ""
var _told := ["", 0.0, PAPER, 0.0]                              # text, s left, colour, s it is there
var _end := ["", ""]                                            # the line under the last word, and who did most of the harm
var _hurt := ["", 0.0]
var _bad := 0.0
var _warned := {}
var _first := {}                                                # hints already understood
var _hint := 0.0
var _lines := {}                                                # id -> [text, s]
var _down := {}
var _phase_t := 0.0
func setup(g: Node) -> void:
	game = g; S = g.S; set_anchors_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; head = _font("head"); say_ = _font("say"); if game.pic: get_parent().remove_child(self); game.pic.hud.add_child(self)
	game.happened.connect(_heard); for k: Variant in game.keep.setting("known", []): _first[str(k)] = true
func _font(n: String) -> FontFile: var f := FontFile.new(); f.data = FileAccess.get_file_as_bytes("res://face/fonts/%s.ttf.bin" % n); f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY; f.hinting = TextServer.HINTING_NONE; return f
func typing() -> bool: return page == "code"
func open(p: String) -> void: page = p; _sel = ""; _btn.clear(); game.input.on = p == ""; game.input.clear(); _build()
func close() -> void: open("")
func title() -> void: open("title")
func told(t: String, secs := 2.0, c := PAPER) -> void: _told = [t, secs, c, 0.0]
func spots() -> Dictionary:
	var o := {}; for k: String in _btn: o[k] = Rect2(_btn[k][0].position * u, _btn[k][0].size * u)
	if page == "" and game.state == "play": var a := _act_at(); var b := _swing_at(); o["act"] = Rect2((a[0] - Vector2.ONE * a[1]) * u, Vector2.ONE * a[1] * 2.0 * u); o["swing"] = Rect2((b[0] - Vector2.ONE * b[1]) * u, Vector2.ONE * b[1] * 2.0 * u)
	return o
func _act_at() -> Array: return [Vector2(w.x - safe - 66, w.y - 74), 54.0]
func _swing_at() -> Array: return [Vector2(w.x - safe - 166, w.y - 50), 37.0]
func press(n: String) -> bool:
	if not _btn.has(n): return false
	var f: Callable = _btn[n][1]; game.sound.play("click"); f.call(); return true
# ------------------------------------------------------------------ fingers
func touch(i: int, phase: int, p: Vector2) -> bool:
	var q := p / u
	if phase == 0:
		for n: String in _btn: if _btn[n][0].grow(5.0).has_point(q): _down[i] = n; _sel = n; return true
		if page != "": _down[i] = ""; return true
		return false
	if phase == 2 and _down.has(i): var n: String = _down[i]; _down.erase(i); if n != "" and _btn.has(n) and _btn[n][0].grow(16.0).has_point(q): press(n)
	return true
func hover(p: Vector2) -> void: for n: String in _btn: if _btn[n][0].has_point(p / u): _sel = n
func key(k: Key, on: bool) -> bool:
	if page == "code" and on:
		var s := OS.get_keycode_string(k); if s.length() == 1 and game.LETTERS.contains(s) and typed.length() < 4: typed += s; _build(); return true
		if k == KEY_BACKSPACE: typed = typed.left(-1); _build(); return true
	if k == KEY_ESCAPE and on:
		if page == "" and game.state == "play": open("pause")
		elif page in ["pause", "crew"]: close()
		elif page in ["code", "wait"]: game.leave(); title()
		return true
	if _btn.size() < 2 and page == "": return false
	var step := 1 if k in [KEY_RIGHT, KEY_DOWN, KEY_D, KEY_S] else -1 if k in [KEY_LEFT, KEY_UP, KEY_A, KEY_W] else 0
	if page == "" and S.phase != "map": return false
	if step and page != "":
		if on: var l := _btn.keys(); _sel = l[posmod(l.find(_sel) + step, l.size())] if l else ""
		return true
	if page == "" and on and k in [KEY_1, KEY_2, KEY_3]: var l := _btn.keys().filter(func(n: String) -> bool: return n.begins_with("go")); var i := k - KEY_1; if i < l.size(): press(l[i]); return true
	if k in [KEY_ENTER, KEY_SPACE] and page != "":
		if on and _sel != "": press(_sel)
		return true
	return page != ""
# ------------------------------------------------------------------ what is heard
func _heard(k: String, a: Variant) -> void:
	match k:
		"begin", "host": if page in ["title", "wait", "code"] and game.link.status == "in" or k == "begin" and game.link.code == "": close()
		"link":
			if a == "failed": told({"nobody": "Nobody is there", "full": "Four are aboard already", "version": "Reload the page", "unreachable": "No line to friends here"}.get(game.link.why, "Line lost"), 4.0, RED); game.leave(); title()
			elif a == "in" and page != "": close()
		"came": told("%s is aboard" % "Somebody", 2.0)
		"went": told("Somebody left", 2.0)
		"phase": _phase_t = 0.0; _phased(str(a))
		"end": _end[1] = str(game.data.d.words.harm_by.get(str(a[0]), ""))
		"hurt": _hurt = [str(game.data.d.words.harm_by.get(str(a), "")), 1.6]
		"poor": told("Not enough", 1.2, RED)
		"did": if not _first.has(a): _first[a] = true; game.keep.set_("known", _first.keys())
		"crew": open("crew")
		"says": told(str(a[0]), 4.5)
		"ready": if game.count() > 1: told("%d of %d ready" % [a[1], game.count()], 1.6)
		"broken": told("Wagon is done for. Unhook it!", 2.5, RED)
		"bought": told(str(game.data.d.depot.unlocks[a].name) + "!", 2.0, GOLD)
		"kill": if game.data.ids.bosses.has(a): told("TIDY!", 3.0, GOLD)
		"had":
			var t := ""; match str(a[0]):
				"trinket": var q: Dictionary = game.data.trinket(game.data.id("trinkets", int(a[1]))); t = q.name + ": " + q.line
				"gun": t = str(game.data.gun(game.data.id("guns", int(a[1]))).name) + "!"
				"wagon": t = str(game.data.d.train.wagons[game.data.id("wagons", int(a[1]))].name) + " coupled on!"
			if t: told(t, 3.2, GOLD)
func _phased(p: String) -> void:
	match p:
		"fight": var f: Dictionary = game.data.d.fights.fights[game.data.id("fights", S.fight[0])]; told(f.name, 2.4); game.sound.play("whistle")
		"over": _end[0] = str(game.data.d.words.swallowed.pick_random()); told("SWALLOWED", 5.0, RED); game.sound.play("gulp")
		"won": _end[0] = str(game.data.d.words.won.pick_random()); told("REGION CLEAR!", 7.0, GOLD); game.sound.play("got")
		"loot": told("Take one!" if S.stands.any(func(s: Array) -> bool: return s[1] != "ammo") else "", 2.0, GOLD); game.sound.play("got")
# ------------------------------------------------------------------ what can be touched
func _build() -> void:
	_btn.clear(); var c := w * 0.5; var W: Dictionary = game.data.d.words.menu
	match page:
		"title":
			var l: Array = []; if game.keep.run(): l.append(["continue", "Go on", func() -> void: game.go_on(who)])
			l.append_array([["new", W.alone, func() -> void: game.alone(who)], ["host", W.host, func() -> void: _host()], ["join", W.join, func() -> void: typed = ""; open("code")]]); var bw := minf(178.0, (w.x - 40.0) / l.size() - 10.0)
			for i in l.size(): _btn[l[i][0]] = [Rect2(c.x + (i - l.size() * 0.5) * (bw + 10.0) + 5.0, w.y - 62.0, bw, 46.0), l[i][2], l[i][1]]
			if game.pic: for id: String in game.players: var q: Dictionary = game.players[id]; var p: Vector2 = game.picture.on_glass(q.p + Vector3(0, 0.8, 0)) / u; _btn["who_" + str(q.who)] = [Rect2(p - Vector2(34, 42), Vector2(68, 84)), func() -> void: who = q.who; game.keep.set_("who", who), ""]
			if _sel == "": _sel = l[0][0]
		"code":
			var l: String = game.LETTERS; var b := minf(54.0, (w.x - 60.0) / 9.0); var x0 := c.x - b * 4.5
			for i in l.length(): _btn["k_" + l[i]] = [Rect2(x0 + (i % 9) * b, 150.0 + (i / 9) * 48.0, b - 6.0, 42.0), func() -> void: if typed.length() < 4: typed += l[i]; _build(), l[i]]
			_btn["del"] = [Rect2(x0 + 7 * b, 150.0 + 2 * 48.0, b * 2.0 - 6.0, 42.0), func() -> void: typed = typed.left(-1); _build(), "<"]
			_btn["no"] = [Rect2(c.x - 190, w.y - 60, 140, 44), title, "Back"]; if typed.length() == 4: _btn["go"] = [Rect2(c.x - 30, w.y - 60, 220, 44), func() -> void: game.join(typed, who); open("wait"), "Go"]
		"wait": _btn["no"] = [Rect2(c.x - 70, w.y - 70, 140, 46), func() -> void: game.leave(); title(), "Back"]
		"pause":
			_btn["on"] = [Rect2(c.x - 100, c.y - 84, 200, 46), close, "Go on"]; _btn["sound"] = [Rect2(c.x - 100, c.y - 30, 200, 46), func() -> void: AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0)); _build(), "Sound: " + ("off" if AudioServer.is_bus_mute(0) else "on")]
			_btn["home"] = [Rect2(c.x - 100, c.y + 24, 200, 46), func() -> void: game.leave(); title(), "Leave"]
		"crew":
			var i := 0; for k: String in game.data.d.crew.crew: _btn["who_" + k] = [Rect2(c.x - 372 + i * 188, c.y - 74, 180, 148), func() -> void: who = k; game.me.who = k; game.keep.set_("who", k); close(), ""]; i += 1
			_btn["no"] = [Rect2(c.x - 70, w.y - 62, 140, 44), close, "Back"]
		"":
			_btn["pause"] = [Rect2(w.x - safe - 40, 10, 40, 36), func() -> void: open("pause"), "II"]
			if S.phase == "map" and S.run and game.state == "play": _map_btns()
func _host() -> void: game.open_(who); open("wait")
func _node_at(n: Dictionary) -> Vector2: var x0 := 72.0; var dx := (w.x - 144.0) / maxf(8.0, _cols); return Vector2(x0 + n.c * dx, 176.0 + (n.row - (n.rows - 1) * 0.5) * 58.0)
var _cols := 8.0
func _map_btns() -> void:
	var m := Run.map_(game.data, S.run[0]); _cols = 1.0; for q: Dictionary in m: _cols = maxf(_cols, q.c)
	for k: int in Run.ways(game.data, S.run): _btn["go%d" % k] = [Rect2(_node_at(m[k]) - Vector2(26, 26), Vector2(52, 52)), func() -> void: game.ask("vote", [maxi(0, game.link.seats.find(game.link.me)), k]), ""]
func tick(dt: float) -> void:
	u = game.input.unit(); var z := Vector2(get_window().size) / u; if z != w: w = z; _build()
	_told[1] -= dt; _told[3] += dt; _hurt[1] -= dt; _phase_t += dt; game.picture.hurt = maxf(0.0, game.picture.hurt - dt * 2.4); _hint += dt
	if page in ["", "title"]: _build()
	if page == "title" and game.state == "play": close()
	_watch(dt); if game.pic: queue_redraw()
func _watch(_dt: float) -> void:                                  # says what is coming, once each time
	var W: Dictionary = game.data.d.words.warn; var f := ""
	if game.state != "play" or S.phase != "fight": _warned.clear(); return
	if S.feat: f = game.data.id("features", S.feat[0]); if not _warned.has(f) or _warned[f] != S.feat[1]: _warned[f] = S.feat[1]; told(W.get(f, ""), 2.2, GOLD); game.sound.play("horn")
	for k: Array in [["red", S.heat() == "red"], ["cold", S.heat() == "cold"], ["low", S.hull < S.full * 0.25], ["bale", game.foes.all.any(func(q: Object) -> bool: return q.kind == "bale" and not q.dead)], ["points", game.foes.all.any(func(q: Object) -> bool: return q.kind == "signal" and not q.dead)]]:
		if k[1] and not _warned.has(k[0]): _warned[k[0]] = true; told(W[k[0]], 1.8, RED if k[0] != "points" else GOLD); game.sound.play("horn" if k[0] in ["bale", "red"] else "no")
		elif not k[1]: _warned.erase(k[0])
# ------------------------------------------------------------------ drawing
func _s(t: String, p: Vector2, size: float, c := PAPER, mid := 0.5, f: FontFile = null, out := 5.0) -> void:
	var q: FontFile = f if f else head; var z := maxi(6, roundi(size * u)); var l := q.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z); var at := p * u - Vector2(l.x * mid, -q.get_ascent(z) * 0.36)
	if out > 0.0: draw_string_outline(q, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, roundi(out * u), INK)
	draw_string(q, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, c)
var _boxes := {}
func _box(r: Rect2, c: Color, corner := 12.0, line := 2.5, edge := INK) -> void:
	var k := [c, corner, line, edge, u]; var b: StyleBoxFlat = _boxes.get(k); if b == null: b = StyleBoxFlat.new(); b.bg_color = c; b.set_corner_radius_all(roundi(corner * u)); b.set_border_width_all(roundi(line * u)); b.border_color = edge; b.anti_aliasing = true; _boxes[k] = b
	draw_style_box(b, Rect2(r.position * u, r.size * u))
func _round(p: Vector2, r: float, c: Color, line := 3.0) -> void: _box(Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2.0), c, r, line)
func _pill(n: String) -> void: var b: Array = _btn[n]; _box(b[0], GOLD if _sel == n else PAPER, 14.0, 3.0); _s(b[2], b[0].get_center(), 18, INK, 0.5, head, 0.0)
func _draw() -> void:
	if game == null: return
	match page:
		"title":
			_s("MIND THE GULP", Vector2(w.x * 0.5, 54), 52, PAPER, 0.5, head, 12.0); _s("a co-op train, 1 to 4", Vector2(w.x * 0.5, 92), 16, GOLD)
			for id: String in game.players: var q: Dictionary = game.players[id]; if q.who == who: var p: Vector2 = game.picture.on_glass(q.p + Vector3(0, -0.5, 0)) / u; var d: Dictionary = game.data.who(who); _s(d.name, p + Vector2(0, 14), 17, GOLD); _s(d.trait, p + Vector2(0, 32), 12.5, PAPER, 0.5, say_)
			for n: String in _btn: if not n.begins_with("who_"): _pill(n)
		"code":
			draw_rect(Rect2(Vector2.ZERO, w * u), Color(INK, 0.55)); _s("Code of your friend", Vector2(w.x * 0.5, 34), 20)
			for i in 4: var r := Rect2(w.x * 0.5 - 124 + i * 64, 60, 56, 62); _box(r, PAPER, 10.0, 3.0); if i < typed.length(): _s(typed[i], r.get_center(), 36, INK, 0.5, head, 0.0)
			for n: String in _btn: _pill(n)
		"wait":
			draw_rect(Rect2(Vector2.ZERO, w * u), Color(INK, 0.55)); _s("Opening the door" if game.link.code == "" else "Looking for " + game.link.code, w * 0.5 + Vector2(0, -20), 26); _pill("no")
		"pause":
			_hud(); draw_rect(Rect2(Vector2.ZERO, w * u), Color(INK, 0.5)); _s("PAUSE", Vector2(w.x * 0.5, w.y * 0.5 - 118), 34); if game.link.code: _s("Code " + game.link.code, Vector2(w.x * 0.5, w.y - 34), 22, GOLD)
			for n: String in _btn: _pill(n)
		"crew":
			draw_rect(Rect2(Vector2.ZERO, w * u), Color(INK, 0.55)); _s("Who are you?", Vector2(w.x * 0.5, 50), 26)
			for k: String in game.data.d.crew.crew:
				var d: Dictionary = game.data.who(k); var r: Rect2 = _btn["who_" + k][0]; _box(r, GOLD if _sel == "who_" + k or k == game.me.who else PAPER, 14.0, 3.0); _round(r.position + Vector2(90, 40), 26, Color(str(d.colours[0]))); _round(r.position + Vector2(90, 46), 14, Color(str(d.colours[1])), 0.0); _s(d.name, r.position + Vector2(90, 82), 18, INK, 0.5, head, 0.0)
				var t: PackedStringArray = str(d.trait).split(" "); var l := ""; var y := 102.0
				for x: String in t:
					if (l + x).length() > 24: _s(l, r.position + Vector2(90, y), 11.5, INK, 0.5, say_, 0.0); y += 14.0; l = x + " "
					else: l += x + " "
				_s(l, r.position + Vector2(90, y), 11.5, INK, 0.5, say_, 0.0)
			_pill("no")
		"": if game.state == "play": _hud(); if S.phase == "map": _map()
	if _told[1] > 0.0 and _told[0] != "": var k: float = minf(_told[3] * 7.0, 1.0); var a: float = minf(_told[1] * 3.0, 1.0); var z: float = 30.0 if str(_told[0]).length() < 22 else 20.0; _s(_told[0], Vector2(w.x * 0.5, 92.0 if page != "title" else 128.0), z * (1.5 - 0.5 * k), Color(_told[2], a), 0.5, head, 8.0 * a)
func _hud() -> void:
	var me: RefCounted = game.me; var x := safe; var k := clampf(S.hull / S.full, 0.0, 1.0); var beat := 1.0 + (0.08 * sin(game.time * 12.0) if k < 0.25 else 0.0)
	_box(Rect2(x, 10, 190, 22), Color(INK, 0.85), 11.0, 2.5, PAPER); if k > 0.01: _box(Rect2(x + 3, 13, maxf(16.0, 184.0 * k), 16), GREEN if k > 0.5 else GOLD if k > 0.25 else RED, 8.0, 0.0)
	_s("%d" % ceili(S.hull), Vector2(x + 95, 21), 14 * beat, PAPER, 0.5, head, 4.0)
	if S.phase == "fight":
		var b: Dictionary = game.data.d.rules.boiler; var hot: float = (float(b.hot_from) + S.stat("hot_from")) / 100.0; var red := float(b.red_from) / 100.0; var q := Rect2(x, 38, 130, 15); _box(q, Color(INK, 0.85), 7.5, 2.0, PAPER); draw_rect(Rect2((x + 128.0 * hot) * u, 40 * u, 128.0 * (red - hot) * u, 11 * u), Color(GOLD, 0.35)); draw_rect(Rect2((x + 128.0 * red) * u, 40 * u, 128.0 * (1.0 - red) * u, 11 * u), Color(RED, 0.6))
		if S.boiler > 2.0: _box(Rect2(x + 2, 40, maxf(11.0, 126.0 * S.boiler / 100.0), 11), {"cold": ICE, "warm": Color("#f0a04a"), "hot": GOLD, "red": RED}[S.heat()], 5.5, 0.0)
		_s({"cold": "COLD", "warm": "STEAM", "hot": "HOT!", "red": "TOO HOT"}[S.heat()], Vector2(x + 138, 46), 11.5, PAPER, 0.0, head, 4.0)
		var f: Dictionary = game.data.d.fights.fights[game.data.id("fights", S.fight[0])]; var n: int = f.waves.size() + (1 if S.fight[3] else 0); for i in n: _round(Vector2(w.x * 0.5 + (i - (n - 1) * 0.5) * 18.0, 20), 6.0, GOLD if i < S.fight[2] else Color(INK, 0.7), 2.0)
		for q2: Object in game.foes.all: if q2.boss and not q2.dead: _box(Rect2(w.x * 0.5 - 150, 12, 300, 18), Color(INK, 0.85), 9.0, 2.5, PAPER); _box(Rect2(w.x * 0.5 - 147, 15, maxf(12.0, 294.0 * (q2.hp - q2.soft) / q2.life), 12), RED, 6.0, 0.0); _s(q2.def.name, Vector2(w.x * 0.5, 40), 13)
	for i in int(game.data.d.rules.crew.hearts): _heart(Vector2(x + 11 + i * 22, 68 if S.phase == "fight" else 48), 8.5, RED if i < me.hearts else Color(INK, 0.6))
	if S.phase == "home": _round(Vector2(w.x - 130, 28), 9, Color("#c8a24a")); _s("%d cogs" % game.keep.cogs, Vector2(w.x - 116, 28), 17, PAPER, 0.0)
	else: _round(Vector2(w.x - 116, 28), 9, GOLD); _s(str(S.coins), Vector2(w.x - 102, 28), 18, PAPER, 0.0)
	_pill("pause"); if game.link.code: _s(game.link.code, Vector2(w.x - safe - 20, 60), 15, GOLD)
	_prices(); _arrows(); _over_heads()
	for q: Array in game.fx.shown: var p: Vector2 = game.picture.on_glass(q[1]) / u; var t: float = q[2]; _s(q[0], p - Vector2(0, 46.0 * (1.0 - exp(-t * 4.0))), q[4] * (1.0 + 0.5 * maxf(0.0, 1.0 - t * 8.0)), Color(q[3], clampf((0.9 - t) * 4.0, 0.0, 1.0)), 0.5, head, 5.0 * clampf((0.9 - t) * 4.0, 0.0, 1.0))
	if S.phase in ["over", "won"] and page == "":
		_s(_end[0], Vector2(w.x * 0.5, 126), 16, PAPER); _s("+%d cogs" % S.cogs, Vector2(w.x * 0.5, w.y - 84), 26, GOLD)
		if _end[1]: _s("Most harm: " + _end[1], Vector2(w.x * 0.5, w.y - 52), 16, PAPER)
	if _hurt[1] > 0.0 and me.off <= 0.0: _s("Ouch! " + _hurt[0], Vector2(w.x * 0.5, w.y - 30), 18, RED)
	if me.off > 0.0: _s(game.data.d.words.warn.off, Vector2(w.x * 0.5, w.y - 60), 24, PAPER); _s("%d" % ceili(me.off), Vector2(w.x * 0.5, w.y - 30), 20, GOLD)
	if page == "" and S.phase not in ["over", "won"]: _buttons()
func _heart(p: Vector2, r: float, c: Color) -> void:
	for o: Array in [[2.0, INK], [0.0, c]]: var z: float = (r + o[0]) * u; var q := p * u; draw_circle(q + Vector2(-0.45, -0.25) * r * u, z * 0.56, o[1]); draw_circle(q + Vector2(0.45, -0.25) * r * u, z * 0.56, o[1]); draw_colored_polygon(PackedVector2Array([q + Vector2(-0.98, -0.02) * z, q + Vector2(0.98, -0.02) * z, q + Vector2(0, 1.0) * z]), o[1])
func _buttons() -> void:
	var me: RefCounted = game.me; var a := _act_at(); var b := _swing_at(); var on: bool = game.input.held("act"); var l: String = me.label() if me.at < 0 else ("AIM" if not on else "LET GO"); var can: bool = l != ""
	if game.input.stick: var s: Array = game.input.stick; _round(s[0] / u, 44, Color(PAPER, 0.16), 2.0); _round(s[1] / u, 22, Color(PAPER, 0.55), 2.5)
	elif game.input.finger and not _first.has("take") and S.phase != "map": _round(Vector2(110, w.y - 90), 44, Color(PAPER, 0.2), 2.0); _s("run", Vector2(110, w.y - 90), 16)
	_round(a[0], a[1] * (0.93 if on else 1.0), GOLD if can else Color(PAPER, 0.30), 3.5)
	if me.at >= 0: var wait: float = me.ready_in(); if wait > 0.0: draw_arc(a[0] * u, a[1] * 0.86 * u, -PI / 2, -PI / 2 + TAU * (1.0 - wait), 32, RED, 6.0 * u, true)
	if me.progress > 0.0: draw_arc(a[0] * u, a[1] * 0.86 * u, -PI / 2, -PI / 2 + TAU * me.progress, 32, GREEN, 8.0 * u, true)
	_s(l, a[0], 20 if l.length() < 6 else 16, INK if can else Color(PAPER, 0.5), 0.5, head, 0.0); _round(b[0], b[1] * (0.9 if me._swing >= 0.0 else 1.0), RED if _need_swing() else PAPER, 3.5); _s("SHOVEL", b[0], 13, INK, 0.5, head, 0.0)
	if me.at >= 0 and game.input.held("act") and game.input.finger: var d: Vector2 = game.input.drag.limit_length(90.0); if d.length() > 6.0: draw_line(a[0] * u, (a[0] + d) * u, Color(PAPER, 0.7), 5.0 * u, true); _round(a[0] + d, 16, PAPER, 2.5)
	var h := ""; if S.phase == "fight" and game.input.finger or game.args.has("hints"): for q: Array in [["take", "take"], ["load", "load"], ["fire", "aim"], ["swat", "swing"]]: if not _first.has(q[0]): h = game.data.d.words.first[q[1]]; break
	if h: _s(h, Vector2(w.x * 0.5, w.y - 24), 20, PAPER)
func _need_swing() -> bool: var me: RefCounted = game.me; return fmod(game.time, 0.24) < 0.14 and (game.foes.all.any(func(f: Object) -> bool: return not f.dead and f.aboard() and f.p.distance_to(me.p) < 2.2) or game.foes.throws.any(func(t: Dictionary) -> bool: return t.b.distance_to(me.p) < 1.9 and t.flight - t.t < 0.5))
func _prices() -> void:
	if S.phase not in ["home", "stop", "loot"]: return
	for s: Array in S.stands:
		if s[1] in ["go", "crew"] and S.phase != "loot": var q: Vector2 = game.picture.on_glass(Vector3(s[2], 2.9, s[3])) / u; _s("GO!" if s[1] == "go" else "Who?", q + Vector2(0, 3.0 * sin(game.time * 5.0)), 20 if s[1] == "go" else 13, GOLD)
		if s[7] or s[1] in ["go", "crew"]: continue
		if s[1] == "express": _s("Express " + ("ON" if s[5] else "off"), game.picture.on_glass(Vector3(s[2], 2.6, s[3])) / u, 13, RED if s[5] else PAPER); continue
		var p: Vector2 = game.picture.on_glass(Vector3(s[2] + (S.plat - game.dist if S.phase != "loot" else 0.0), 1.2, s[3])) / u; var close_: bool = game.me.target.get("stand", []) == s; var n := ""; var t := ""
		match s[1]:
			"trinket": var q: Dictionary = game.data.trinket(game.data.id("trinkets", s[4])); n = q.name; t = q.line
			"ammo": var q: Dictionary = game.data.ammo(game.data.id("ammo", s[4])); n = "%s x%d" % [q.name, s[5]]; t = q.line
			"gun": var q: Dictionary = game.data.gun(game.data.id("guns", s[4])); n = q.name; t = q.line
			"wagon": var q: Dictionary = game.data.d.train.wagons[game.data.id("wagons", s[4])]; n = q.name; t = q.line
			"mend": n = "Hull +%d" % s[5]
			"shed": n = game.data.d.map.shed.choose_one[s[4]].text
			"sign": var q: Dictionary = game.data.d.encounters.encounters[Run.map_(game.data, S.run[0])[S.run[1]].enc].choices[s[4]]; n = q.text; t = q.shows
			"unlock":
				if S.unlocks.has(s[4]): continue
				var q: Dictionary = game.data.d.depot.unlocks[game.data.id("unlocks", s[4])]; n = q.name; t = q.line
		if s[6]: var c: bool = s[6] <= (S.coins if s[1] != "unlock" else game.keep.cogs); _s(str(s[6]), p + Vector2(0, 10), 15, GOLD if c else RED)
		if close_: _box(Rect2(p.x - 120, p.y - 104, 240, 44), PAPER, 10.0, 3.0); _s(n, p + Vector2(0, -90), 16, INK, 0.5, head, 0.0); _s(t, p + Vector2(0, -72), 12, INK, 0.5, say_, 0.0)
		elif s[1] in ["sign", "shed"]: _s(n, p + Vector2(0, -44), 14, PAPER)
	if S.phase == "stop" and S.speed < 0.1: var n: Dictionary = Run.map_(game.data, S.run[0])[S.run[1]]; if n.kind == "stranger" and S.stands.any(func(q: Array) -> bool: return q[1] == "sign" and not q[7]): _s(game.data.d.encounters.encounters[n.enc].says, Vector2(w.x * 0.5, 62), 18)
func _arrows() -> void:                                         # who is out of the picture and means it
	if S.phase != "fight": return
	for f: Object in game.foes.all:
		if f.dead or f.aboard() or (f.soft >= f.hp and f.soft > 0.0): continue
		var p: Vector2 = game.picture.on_glass(f.at() + Vector3(0, f.size * 0.5, 0)) / u; if Rect2(Vector2.ZERO, w).grow(-4.0).has_point(p): continue
		var c := w * 0.5; var d := (p - c).normalized(); var k := minf((c.x - 26.0) / maxf(absf(d.x), 0.01), (c.y - (26.0 if d.y > 0.0 else 50.0)) / maxf(absf(d.y), 0.01)); var at := c + d * k; var hot: bool = f.act in ["wind", "blow"]; var z := (15.0 + 3.0 * sin(game.time * 18.0)) if hot else 10.0; var s := Vector2(-d.y, d.x)
		draw_colored_polygon(PackedVector2Array([(at + d * (z + 4)) * u, (at + s * (z + 3) - d * (z * 0.7 + 3)) * u, (at - s * (z + 3) - d * (z * 0.7 + 3)) * u]), INK); draw_colored_polygon(PackedVector2Array([(at + d * z) * u, (at + s * z - d * z * 0.7) * u, (at - s * z - d * z * 0.7) * u]), RED if hot else GOLD)
func _over_heads() -> void:
	for id: String in game.players:
		var q: Dictionary = game.players[id]; if id == game.link.me or q.off: continue
		var p: Vector2 = game.picture.on_glass(q.p + Vector3(0, 2.5, 0)) / u; _s(game.data.who(q.who).name, p, 12, ICE, 0.5, head, 4.0)
func _map() -> void:                                            # over the lower sky, the train goes on underneath
	var m := Run.map_(game.data, S.run[0]); var ways := Run.ways(game.data, S.run); var g: int = S.run[3]; _box(Rect2(34, 66, w.x - 68, 210), Color(PAPER, 0.94), 18.0, 4.0)
	var gx := _node_at({"c": g, "row": 0, "rows": 1}).x + 34.0; if gx > 40.0: _box(Rect2(38, 70, gx - 38, 202), Color("#8a5ac8", 0.75), 14.0, 0.0); _s("GULP", Vector2((38 + gx) * 0.5, 255), 13, PAPER)
	for i in m.size(): for k: int in m[i].to + ([m[i].loop] if m[i].loop > i else []): var on: bool = i == S.run[1] and ways.has(k); draw_line(_node_at(m[i]) * u, _node_at(m[k]) * u, INK if on else Color(INK, 0.3), (6.0 if on else 3.0) * u, true)
	for i in m.size():
		var n: Dictionary = m[i]; var p := _node_at(n); var can := ways.has(i); var here: bool = i == S.run[1]; var been: bool = S.run[2].has(i); var c: Color = {"fight": Color("#f0a04a"), "hard": RED, "shop": GREEN, "shed": ICE, "stranger": Color("#c88ae0"), "boss": Color("#a82a2a"), "start": PAPER}[n.kind]; var z := 17.0 + (3.0 + 2.0 * sin(game.time * 6.0) if can else 0.0)
		_round(p, z, c if not been or here else Color(c.darkened(0.4), 0.6), 4.0 if can or here else 2.0); _s({"fight": "!", "hard": "!!", "shop": "$", "shed": "+", "stranger": "?", "boss": "X", "start": "o"}[n.kind], p, 17, INK, 0.5, head, 0.0)
		if here: _s("YOU", p + Vector2(0, -28), 12, RED, 0.5, head, 3.0)
		if can and n.loot: _s({"trinket": "trinket", "trinket2": "2 trinkets", "ammo": "ammo", "coins": "coins", "wagon": "wagon", "gun": "gun"}[n.loot[0]], p + Vector2(0, 29), 12.5, INK, 0.5, head, 0.0)
		elif can: _s(n.kind, p + Vector2(0, 29), 12.5, INK, 0.5, head, 0.0)
		for v: Array in S.votes: if v[1] == i: _round(p + Vector2(-16 + 11 * v[0], -20), 6.0, [GOLD, ICE, GREEN, RED][clampi(v[0], 0, 3)], 2.0)
	_s("Pick a track", Vector2(w.x * 0.5, 62), 22, PAPER); if g >= 0 or S.run[4] > 0: _s(game.data.d.words.gulp.get(str(clampi(m[S.run[1]].c - g, 0, 3)), ""), Vector2(w.x * 0.5, 292), 15, PAPER)
