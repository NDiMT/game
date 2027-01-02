extends Control
## Everything on the glass, drawn by the pen of the world. Pages and fingers are here; the glass of the running game in glass.gd, the crayon map in way.gd, who did what in deeds.gd, the pen in pen.gd, all pictures in face/make/*.py, all words in data/words.json.
##   setup(game) tick(dt)   page  "" in play, else "title" "code" "wait" "pause" "crew"     title()  open(name)  close()
##   touch(finger, 0 down 1 moves 2 up, place) -> bool mine     hover(place)     key(key, pressed) -> bool     typing() -> bool
##   spots() -> {"act": Rect2, "swing": Rect2, every button by its name}: input, tools and tests find them by it      press(name) as if touched
##   told(text, secs, colour, picture)  two words at the upper edge      card(picture, name, line, secs)  a thing and what it does, at the upper edge
## Measures in points of a phone 390 high: u pixels each (a lower or larger glass: everything a little smaller or larger). The map is no page: it lies over the running train (S.phase == "map") and play goes on.
const Run := preload("res://play/run.gd")
const Pen := preload("res://face/pen.gd")
const INK := Pen.INK; const CREAM := Pen.CREAM; const RED := Pen.RED; const GOLD := Pen.GOLD
var game: Node
var S: RefCounted
var W: Dictionary                                                # the words
var pen: RefCounted
var glass: RefCounted
var way: RefCounted
var deeds: RefCounted = preload("res://face/deeds.gd").new()
var page := "title"
var who := "gaskell"
var typed := ""
var u := 1.0
var w := Vector2(844, 390)                                       # the glass in points
var safe := 12.0                                                 # what the edge (and a notch) takes at both sides
var note := ["", 0.0, GOLD, "", 0.0]                             # text, s left, colour, picture, s it is there
var shown := ["", "", "", 0.0]                                   # picture, name, line, s left
var speech := ["", 0.0]                                          # what the stranger says now
var end_ := ["", ""]                                             # the line under the last word, and what did most of the harm
var hurt := ["", 0.0]
var known := {}                                                  # hints already understood
var phase_t := 0.0
var page_t := 0.0
var btn := {}                                                    # name -> [rect, what it does, text, body, picture]
var sel := ""
var since := {}                                                  # player -> when he came
var _down := {}
var _warned := {}
var _again := 0.0
var _look := ""                                                  # the trinket one looks at in the pause
var _ready_ := false
var loud := 3
var shaking := true
func setup(g: Node) -> void:
	game = g; S = g.S; W = g.data.d.words; set_anchors_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; pen = Pen.new(); glass = preload("res://face/glass.gd").new(self); way = preload("res://face/way.gd").new(self)
	if game.pic: pen.setup(); get_parent().remove_child(self); game.pic.hud.add_child(self); _pixels()
	else: pen.fat = pen._font("head"); pen.thin = pen._font("say")
	game.happened.connect(_heard); _settings()
func _pixels() -> void:                                          # pictures and frames in the same pixels as the world (face/pixel.gdshader); letters stay sharp
	var m := ShaderMaterial.new(); m.shader = load("res://face/pixel.gdshader"); m.set_shader_parameter("one", Vector2.ONE / pen.tex.get_size()); m.set_shader_parameter("two", Vector2.ONE / pen.map.get_size()); material = m
func _settings() -> void:
	for k: Variant in game.keep.setting("known", []): known[str(k)] = true
	loud = int(game.keep.setting("loud", 3)); shaking = bool(game.keep.setting("shaking", true)); _volume(); _ready_ = true
func _volume() -> void: AudioServer.set_bus_mute(0, loud == 0 or game.args.has("mute")); AudioServer.set_bus_volume_db(0, [-60.0, -15.0, -7.0, 0.0][clampi(loud, 0, 3)])
func typing() -> bool: return page == "code"
func open(p: String) -> void: page = p; page_t = 0.0; sel = ""; btn.clear(); game.input.on = p == ""; game.input.clear(); _build()
func close() -> void: open("")
func title() -> void: open("title")
func told(t: String, secs := 0.9, c := GOLD, picture := "") -> void: note = [t, secs, c, picture, 0.0]
func card(picture: String, name_: String, line: String, secs := 2.2) -> void: shown = [picture, name_, line, secs]
func spots() -> Dictionary:
	var o := {}; for k: String in btn: o[k] = Rect2(btn[k][0].position * u, btn[k][0].size * u)
	if page == "" and game.state == "play": for q: Array in [["act", act_at()], ["swing", swing_at()]]: o[q[0]] = Rect2((q[1][0] - Vector2.ONE * q[1][1]) * u, Vector2.ONE * q[1][1] * 2.0 * u)
	return o
func act_at() -> Array: return [Vector2(w.x - safe - 64, w.y - 68), 54.0]
func swing_at() -> Array: return [Vector2(w.x - safe - 162, w.y - 46), 37.0]
func press(n: String) -> bool:
	if not btn.has(n): return false
	var f: Callable = btn[n][1]; game.sound.play("click"); f.call(); return true
# ------------------------------------------------------------------ fingers
func touch(i: int, phase: int, p: Vector2) -> bool:
	var q := p / u
	if phase == 0:
		var best := 14.0; var o := ""                            # the nearest one: between two small ones nothing falls through
		for n: String in btn: var r: Rect2 = btn[n][0]; var l := q.distance_to(q.clamp(r.position, r.end)); if l < best: best = l; o = n
		if o: _down[i] = o; sel = o; return true
		if page != "": _down[i] = ""; return true
		return false
	if phase == 2 and _down.has(i): var n: String = _down[i]; _down.erase(i); if n != "" and btn.has(n) and btn[n][0].grow(18.0).has_point(q): press(n)
	return true
func hover(p: Vector2) -> void: for n: String in btn: if btn[n][0].has_point(p / u): sel = n
func key(k: Key, on: bool) -> bool:
	if page == "code" and on:
		var s := OS.get_keycode_string(k); if s.length() == 1 and game.LETTERS.contains(s): _type(s); return true
		if k == KEY_BACKSPACE: _type(""); return true
	if k == KEY_ESCAPE and on:
		if page == "" and game.state == "play": open("pause")
		elif page in ["pause", "crew"]: close()
		elif page in ["code", "wait"]: game.leave(); title()
		return true
	if page == "" and (S.phase != "map" or btn.size() < 2): return false
	var step := 1 if k in [KEY_RIGHT, KEY_DOWN, KEY_D, KEY_S] else -1 if k in [KEY_LEFT, KEY_UP, KEY_A, KEY_W] else 0; var l: Array = btn.keys() if page != "" else btn.keys().filter(func(n: String) -> bool: return n.begins_with("go"))
	if step:
		if on and l: sel = l[posmod(l.find(sel) + step, l.size())] if l.has(sel) else l[0]
		return true
	if page == "" and on and k in [KEY_1, KEY_2, KEY_3]: var i := k - KEY_1; if i < l.size(): press(l[i]); return true
	if k in [KEY_ENTER, KEY_SPACE]:
		if on and l.has(sel): press(sel)
		return true
	return page != ""
func _type(s: String) -> void:
	if s == "": typed = typed.left(-1)
	elif typed.length() < 4: typed += s
	_build(); sel = "go" if typed.length() == 4 else ""
# ------------------------------------------------------------------ what is heard
func _name(id: String) -> String: return str(game.data.who(game.players[id].who).name) if game.players.has(id) else "Somebody"
func _heard(k: String, a: Variant) -> void:
	match k:
		"begin", "host":
			since.clear(); if page in ["title", "wait", "code"] and game.link.status == "in" or k == "begin" and game.link.code == "": close()
		"title": title()
		"link":
			if a == "failed": var t: String = W.link.get(game.link.why, W.link.lost); game.leave(); title(); told(t, 4.0, RED)
			elif a == "in" and page != "": close()
		"came": if str(a) != game.link.me: since[a] = game.time
		"went": told(str(W.shout.went) % "Somebody", 1.6, CREAM)
		"phase": phase_t = 0.0; _phased(str(a))
		"end": end_[1] = str(a[0])
		"hurt": hurt = [str(a), 1.8]
		"poor": told(W.shout.poor, 0.9, RED, "coin" if S.phase != "home" else "cog")
		"did": if not known.has(a): known[a] = true; game.keep.set_("known", known.keys())
		"crew": open("crew")
		"says": speech = [str(a[0]), 4.5]
		"ready": if game.count() > 1: told(str(W.shout.ready) % [a[1], game.count()], 1.4, CREAM)
		"broken": told(W.warn.broken, 1.8, RED, "v_unhook")
		"bought": var q: Dictionary = game.data.d.depot.unlocks[a]; card(glass.unlock_pic(str(a)), q.name + "!", q.line, 2.4)
		"kill": if game.data.ids.bosses.has(a): told(W.shout.boss, 2.4, GOLD, "aunt")
		"had":
			if S.phase == "loot" and not known.has("picked"): known["picked"] = true; game.keep.set_("known", known.keys())
			var id := ""; var l: Array = glass.goods(str(a[0]), int(a[1]), 1); if l and a[0] in ["trinket", "gun", "wagon", "ammo"]: card(l[0], l[1], l[2], 2.4 if a[0] != "ammo" else 1.2)
func _phased(p: String) -> void:
	if p != "map": shown[3] = 0.0
	speech = ["", 0.0]; since["phase"] = game.time
	match p:
		"home": if page == "": deeds.clear()
		"map": if S.run and S.run[4] == 0: deeds.clear()
		"fight": var f: Dictionary = game.data.d.fights.fights[game.data.id("fights", S.fight[0])]; told(f.name, 1.5, CREAM); game.sound.play("whistle")
		"over": end_[0] = str(W.swallowed.pick_random()); game.sound.play("gulp")
		"won": end_[0] = str(W.won.pick_random()); game.sound.play("got")
		"loot": game.sound.play("got")
# ------------------------------------------------------------------ what can be touched
func _b(n: String, r: Rect2, f: Callable, text := "", body := "", picture := "") -> void: btn[n] = [r, f, text, body, picture]
func _build() -> void:
	btn.clear(); var c := w * 0.5; var M: Dictionary = W.menu
	match page:
		"title":
			var l: Array = []; if game.keep.run(): l.append(["continue", M["continue"], func() -> void: game.go_on(who), "engine"])
			l.append_array([["new", M.alone, func() -> void: game.alone(who), who], ["host", M.host, func() -> void: game.open_(who); open("wait"), "heads"], ["join", M.join, func() -> void: typed = ""; open("code"), "key"]])
			var bw := minf(168.0, (w.x - safe * 2.0) / l.size() - 10.0); for i in l.size(): _b(l[i][0], Rect2(c.x + (i - l.size() * 0.5) * (bw + 10.0) + 5.0, w.y - 62.0, bw, 52.0), l[i][2], l[i][1], "pill_gold" if i == 0 else "pill_cream", l[i][3])
			if game.pic: for id: String in game.players: var q: Dictionary = game.players[id]; var p: Vector2 = game.picture.on_glass(q.p + Vector3(0, 1.0, 0)) / u; _b("who_" + str(q.who), Rect2(p - Vector2(36, 48), Vector2(72, 96)), func() -> void: who = q.who; game.keep.set_("who", who); game.sound.say(who, "start"); _build())
			if sel == "": sel = l[0][0]
		"code":
			var l: String = game.LETTERS; var bx := minf(62.0, (w.x - safe * 2.0) / 9.0); var x0 := c.x - bx * 4.5; var y0 := 150.0
			for i in l.length(): _b("k_" + l[i], Rect2(x0 + (i % 9) * bx, y0 + (i / 9) * 54.0, bx - 6.0, 48.0), func() -> void: _type(l[i]), l[i], "card")
			_b("del", Rect2(x0 + 6 * bx, y0 + 108.0, bx - 6.0, 48.0), func() -> void: _type(""), "", "card_dark", "back"); _b("no", Rect2(x0 + 7 * bx, y0 + 108.0, bx * 2 - 6.0, 48.0), title, M.back, "pill_cream")
			if typed.length() == 4: _b("go", Rect2(c.x + 176, 62, 124, 60), func() -> void: game.join(typed, who); open("wait"), M.go, "pill_gold", "v_go")
		"wait": _b("no", Rect2(c.x - 76, w.y - 74, 152, 52), func() -> void: game.leave(); title(), M.back, "pill_cream", "back")
		"pause":
			_b("on", Rect2(c.x - 250, 104, 236, 56), close, M["continue"], "pill_gold", "play"); _b("home", Rect2(c.x - 250, 170, 236, 52), func() -> void: game.leave(); title(), M.home, "pill_cream", "door")
			_b("sound", Rect2(c.x + 14, 104, 112, 118), func() -> void: loud = (loud + 3) % 4; _volume(); game.keep.set_("loud", loud); _build(), M.sound, "card", "sound%d" % loud); _b("shake", Rect2(c.x + 138, 104, 112, 118), func() -> void: shaking = not shaking; game.keep.set_("shaking", shaking); _build(), M.shake, "card", "shake" if shaking else "calm")
			var n: int = S.shelf.size(); var dx := minf(60.0, (w.x - safe * 2.0 - 40.0) / maxf(n, 1)); for i in n: var k: String = game.data.id("trinkets", S.shelf[i][0]); _b("t%d" % i, Rect2(c.x + (i - n * 0.5) * dx, 252, dx, 62), func() -> void: _look = k, "", "", k)
		"crew":
			var i := 0; var bw := minf(184.0, (w.x - safe * 2.0) / 4.0); for k: String in game.data.d.crew.crew: _b("who_" + k, Rect2(c.x + (i - 2) * bw + 4.0, 84, bw - 8.0, 210), func() -> void: who = k; game.me.who = k; game.keep.set_("who", k); game.sound.say(k, "start"); close(), str(game.data.who(k).name), "card_gold" if k == game.me.who else "card", k); i += 1
			_b("no", Rect2(c.x - 70, w.y - 66, 140, 50), close, M.back, "pill_cream", "back")
		"":
			if game.state == "play": _b("pause", Rect2(w.x - safe - 46, 8, 46, 44), func() -> void: open("pause"), "", "pill_cream", "pause"); if S.phase == "map" and S.run: way.build()
# ------------------------------------------------------------------ a frame
func _measure() -> void:
	var z := Vector2(get_window().size); var unit: float = game.input.unit(); var fit := clampf(minf(z.y / unit / 390.0, z.x / unit / 693.0), 0.72, 2.2); u = unit * fit; z /= u; if material: (material as ShaderMaterial).set_shader_parameter("px", float(game.pic.px))
	if z == w: return
	w = z; safe = 12.0; var net: Variant = JavaScriptBridge.get_interface("Net") if OS.has_feature("web") else null
	if net: var e: PackedStringArray = str(net.edges()).split(","); if e.size() == 4: safe = maxf(12.0, maxf(float(e[0]), float(e[2])) * unit / u * 0.86 + 4.0)
	_build()
func tick(dt: float) -> void:
	_measure(); note[1] -= dt; note[4] += dt; hurt[1] -= dt; shown[3] -= dt; speech[1] -= dt; phase_t += dt; page_t += dt; _again -= dt; game.picture.hurt = maxf(0.0, game.picture.hurt - dt * 2.4)
	if not shaking: game.eye.shake = 0.0
	if page in ["", "title"] and _again < 0.0: _again = 0.1; _build()
	if page == "title" and game.state == "play": close()
	if game.state == "play": deeds.watch(game); _watch()
	if game.state == "play" and S.phase == "map" and S.run and page == "": game.eye.look(Vector3((game.deck.tail() + game.deck.nose()) * 0.5, 1.2, -6.9), 0.1, 26.0)      # she runs along under the paper
	glass.tick(dt); if game.pic: queue_redraw()
func _watch() -> void:                                            # says what is coming, once each time
	if S.phase != "fight": _warned.clear(); return
	if S.feat: var f: String = game.data.id("features", S.feat[0]); if _warned.get("feat", 0.0) != S.feat[1]: _warned["feat"] = S.feat[1]; told(W.warn.get(f, ""), 1.5, GOLD, {"beam": "beam", "points": "v_aim"}.get(f, "")); game.sound.play("horn")
	for k: Array in [["red", S.heat() == "red", "boiler"], ["cold", S.heat() == "cold", "v_coal"], ["low", S.hull < S.full * 0.25, "engine"], ["bale", game.foes.all.any(func(q: Object) -> bool: return q.kind == "bale" and not q.dead), "bale"], ["points", game.foes.all.any(func(q: Object) -> bool: return q.kind == "signal" and not q.dead), "v_aim"]]:
		if k[1] and not _warned.has(k[0]): _warned[k[0]] = true; told(W.warn[k[0]], 1.1, RED if k[0] != "points" else GOLD, k[2]); game.sound.play("horn" if k[0] in ["bale", "red"] else "no")
		elif not k[1]: _warned.erase(k[0])
# ------------------------------------------------------------------ drawing
func pill(n: String, size := 20.0) -> void:
	var b: Array = btn[n]; var r: Rect2 = b[0]; var held: bool = _down.values().has(n); var body: String = b[3]; if held: r = r.grow(-2.5)
	if body: pen.part(body if sel != n or body == "pill_gold" or game.input.finger else "pill_gold" if body == "pill_cream" else "card_gold" if body == "card" else body, r)
	var c := r.get_center(); if b[4] == "": pen.say(b[2], c, size, INK, 0.5, true, 0.0); return
	if b[2] == "": pen.pic(b[4], c, minf(r.size.x, r.size.y) * 0.62, Color.WHITE, pen.live(c.x) if held else 0.0); return
	var z := r.size.y * 0.80; var l: float = pen.wide(b[2], size); var all := z + 6.0 + l; var x := c.x - all * 0.5
	if b[4] == "heads": for i in 2: pen.pic(_mates()[i], Vector2(x + z * (0.30 + 0.5 * i), c.y - 1.0 + 4.0 * i), z * 0.72)
	else: pen.pic(b[4], Vector2(x + z * 0.5, c.y - 1.0), z * (0.62 if b[4] in ["play", "back"] else 1.0), INK if b[4] == "back" and body == "pill_cream" else Color.WHITE, pen.live(c.x) if sel == n else 0.0)
	pen.say(b[2], Vector2(x + z + 6.0, c.y), size, INK, 0.0, true, 0.0)
func _mates() -> Array: return [who, "pim" if who != "pim" else "oona"]
func dim(a := 0.6) -> void: pen.rect(Rect2(Vector2.ZERO, w), Color(INK, a))
func _draw() -> void:
	if game == null or pen.tex == null: return
	pen.begin(self, u); var c := w * 0.5
	if page != "": pen.warm(18)
	match page:
		"title": _title(c)
		"code":
			dim(0.66); pen.say(W.pages.code, Vector2(c.x, 30), 22)
			for i in 4: var r := Rect2(c.x - 140 + i * 72, 56, 64, 70); pen.part("card" if i < typed.length() else "card_dark", r); if i < typed.length(): pen.say(typed[i], r.get_center(), 42, INK, 0.5, true, 0.0)
			pen.pic("key", Vector2(c.x - 196, 92), 66, Color.WHITE, pen.live()); for n: String in btn: pill(n, 24.0 if n.begins_with("k_") else 20.0)
		"wait":
			dim(0.66); var code: String = game.link.code; pen.say(W.pages.door if code == "" else str(W.pages.wait) % code, Vector2(c.x, 90), 26); pen.pic("engine", Vector2(c.x + sin(pen.t * 2.0) * 60.0, 190), 110, Color.WHITE, pen.live(1.0, 2.0)); pill("no")
		"pause": _pause(c)
		"crew":
			dim(); pen.say(W.pages.crew, Vector2(c.x, 48), 28)
			for n: String in btn:
				if n == "no": pill(n); continue
				var r: Rect2 = btn[n][0]; var k: String = btn[n][4]; var x := r.get_center().x; pen.part(btn[n][3] if sel != n else "card_gold", r); pen.pic(k, Vector2(x, r.position.y + 72), 108, Color.WHITE, pen.live(x) if sel == n else 0.0); pen.say(btn[n][2], Vector2(x, r.position.y + 146), 22, INK, 0.5, true, 0.0); lines(str(W.traits[k]), Vector2(x, r.position.y + 172), 14.0, r.size.x - 20.0, INK)
		"": if game.state == "play": glass.draw()
	if note[1] > 0.0 and note[0] != "": _note()
	pen.end()
func lines(s: String, p: Vector2, size: float, room: float, col: Color, ink := 0.0, fat := false) -> void:      # in as few lines as fit
	var l := ""; var y := p.y
	for x: String in s.split(" "):
		if l != "" and pen.wide(l + " " + x, size, fat) > room: pen.say(l, Vector2(p.x, y), size, col, 0.5, fat, ink); y += size * 1.22; l = x
		else: l = l + " " + x if l else x
	pen.say(l, Vector2(p.x, y), size, col, 0.5, fat, ink)
func _note() -> void:                                            # two words on a stroke of ink, at the upper edge, never over the crew
	var k := clampf(note[4] * 9.0, 0.0, 1.0); var a := clampf(note[1] * 5.0, 0.0, 1.0); var size := (27.0 if str(note[0]).length() < 17 else 18.0) * (1.35 - 0.35 * k); var l: float = pen.wide(note[0], size); var p := Vector2(w.x * 0.5, 128.0 if page == "title" else 31.0 if not glass.boss else 62.0); var ic: float = 46.0 if note[3] else 0.0
	pen.part("swash", Rect2(p.x - (l + ic) * 0.5 - 24, p.y - 21, l + ic + 48, 42), Color(1, 1, 1, a * 0.94)); if ic: pen.pic(note[3], Vector2(p.x - l * 0.5 - 4.0, p.y), 48.0 * (1.5 - 0.5 * k), Color(1, 1, 1, a), pen.live(2.0, 3.0))
	pen.say(note[0], p + Vector2(ic * 0.5, 0), size, Color(note[2], a), 0.5, true, 0.0)
func _title(c: Vector2) -> void:
	draw_arc(Vector2(-400, -400), 20.0, 0.0, 2.0, 12, Color.WHITE, 4.0, true); draw_line(Vector2(-400, -400), Vector2(-390, -380), Color.WHITE, 4.0, true)      # every kind of line the game will need, out of sight
	pen.pic("logo", Vector2(c.x, 56 + 1.5 * sin(pen.t * 1.3)), minf(452.0, w.x - 200.0), Color.WHITE, 0.25 * sin(pen.t * 0.9))
	for id: String in game.players:
		var q: Dictionary = game.players[id]; if q.who != who: continue
		var p: Vector2 = game.picture.on_glass(q.p + Vector3(0, -0.1, 0)) / u; var d: Dictionary = game.data.who(who); var l := maxf(pen.wide(d.name, 22.0), pen.wide(W.traits[who], 15.0, false)) + 44.0; var y := minf(p.y + 27.0, w.y - 92.0); var x := clampf(p.x, l * 0.5 + 6.0, w.x - l * 0.5 - 6.0)
		pen.part("swash", Rect2(x - l * 0.5, y - 23, l, 48)); pen.say(d.name, Vector2(x, y - 8), 22, GOLD, 0.5, true, 0.0); pen.say(W.traits[who], Vector2(x, y + 11), 15, CREAM, 0.5, false, 0.0)
		var top: Vector2 = game.picture.on_glass(q.p + Vector3(0, float(d.tall) * 1.5 + 0.75, 0)) / u; pen.pic("foe_arrow", top + Vector2(0, -6.0 - 5.0 * absf(sin(pen.t * 3.2))), 26, GOLD, 90.0)
	for n: String in btn: if not n.begins_with("who_"): pill(n)
func _pause(c: Vector2) -> void:
	glass.draw(); pen.end(); dim(0.72); pen.say(W.menu.pause, Vector2(c.x - 132 if game.link.code else c.x, 62), 34, CREAM)
	if game.link.code: ticket(Vector2(c.x + 132, 60))
	for n: String in btn:
		var b: Array = btn[n]; var r: Rect2 = b[0]
		if n.begins_with("t") and n.length() < 4: continue
		if n in ["sound", "shake"]: pen.part(b[3], r.grow(-2.0 if _down.values().has(n) else 0.0)); pen.pic(b[4], r.get_center() - Vector2(0, 12), 64); pen.say(b[2], Vector2(r.get_center().x, r.end.y - 20), 15, INK, 0.5, true, 0.0)
		else: pill(n, 22.0)
	var n: int = S.shelf.size(); if n == 0: return
	var x0: float = btn.t0[0].position.x - 8.0; var x1: float = btn["t%d" % (n - 1)][0].end.x + 8.0; pen.along("crayon", Vector2(x0, 250), Vector2(x1, 250), 6.0, Color(CREAM, 0.8), false)
	for i in n:
		var r: Rect2 = btn["t%d" % i][0]; var k: String = btn["t%d" % i][4]; if S.shelf[i][1]: pen.pic("shine", r.get_center(), 78, Color(GOLD, 0.9), pen.t * 20.0)
		pen.pic(k, r.get_center() + Vector2(0, 2), 50 if _look != k else 60, Color.WHITE, 4.0 * sin(pen.t * 2.0 + i))
	if _look == "" or not S.has(_look): _look = btn.t0[4]
	var d: Dictionary = game.data.trinket(_look); pen.say(d.name, Vector2(c.x, 334), 20, GOLD); pen.say(d.line, Vector2(c.x, 358), 16, CREAM, 0.5, false)
func ticket(p: Vector2, hint := "") -> void:                     # the code of this room, to be read across a table
	var r := Rect2(p.x - 104, p.y - 27, 208, 54); pen.part("card_gold", r); pen.pic("key", Vector2(r.position.x + 30, p.y), 40, Color.WHITE, pen.live()); pen.say(game.link.code, Vector2(p.x + 20, p.y), 34, INK, 0.5, true, 0.0); if hint: pen.say(hint, Vector2(p.x, p.y + 40), 15, CREAM, 0.5, true)
