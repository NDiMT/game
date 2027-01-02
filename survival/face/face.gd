extends Node
## Everything on the glass. Who paints what: hud.gd what stands there while one plays, title.gd the beginning, make.gd the drawer of recipes, bag.gd pack chest pot bed ring and the card of a thing, talk.gd folk and their table, rest.gd pause settings falling and the end, book.gd what one has learnt and the map.  kit.gd sizes and letters, sheet.gd drawing.
##   setup(game)    prepare() -> bool sliced, under the cover    title()    tick(dt)    view() -> where the title is seen from    hud: picture.hud; a point of the phone = kit.u pixels
##   for core/input.gd:  spots() -> {name: Rect2 in pixels}    touch(finger, 0 down 1 moves 2 up, place) -> true: the finger is mine    key(k, down) -> bool    hover(place)    typing() -> bool
##   for the game:  open(page, thing) page = "title" "join" "wait" "pause" "set" "make" "chest" "pot" "bed" "item" "pack" "talk" "book" "map" "over"    close()    say_(who, text) who = "me", an id, "failed"    news(kind, n)    mark(place)   told(sentence, secs) on the dark    event comes by game.happened
##   font  our small letter, for who writes on the land himself      art(kind) -> name of its picture in the sheet
const Input_ := preload("res://core/input.gd")
const Kit := preload("res://face/kit.gd")
const Sheet := preload("res://face/sheet.gd")
const PARTS := ["hud", "title", "make", "bag", "talk", "rest", "book"]
const HOLD := 320                                               # ms: a long touch
const LOOSE := ["item", "make", "chest", "pot", "bed", "pack", "ring"]      # pages over the running game: the pockets stay in reach, a touch beside them closes
var game: Node
var page := "title"
var thing: Object
var pic: Node
var typed := ""
var who := "odile"
var code := ""
var kit: RefCounted
var font: FontFile
var hot := ""
var pressed := ""
var held := ""                                                  # the long touch has happened
var drag := {}                                                  # {"from", "s" stack, "at" in points, "finger"}
var sel := -1
var note := ["", 0.0, "me"]
var story := ["", 0.0, 0.0]
var rows: Array = []                                            # [kind, n, seconds left]
var pops := {}                                                  # kind -> ms when it came
var mine := {}                                                  # kept with me in this world: game.mine["face"]
var p := {}                                                     # the parts
var ready_ := false
var beat := 0.0                                                 # seconds since the glass was there
var touched_ms := 0
var _fingers := {}
var _hide := false
var _was := "-"
var _slow := 0.0
var _u0 := 0.0
var sheet: Control                                              # the page
var top: Control                                                # what hangs on a finger
var toast: Control                                              # what is said
var dark: Control
func setup(g: Node) -> void:
	game = g; pic = g.picture if g.people.pic else null; if pic == null: return
	_hide = game.args.has("nohud"); kit = Kit.new(); if game.args.has("safe"): kit._test = Array(str(game.args.safe).split(",")).map(func(t: String) -> float: return float(t))
	for n: String in PARTS: var q: RefCounted = load("res://face/%s.gd" % n).new(); q.face = self; q.game = game; q.k = kit; p[n] = q
	game.happened.connect(_event)
func prepare() -> bool:                                         # under the cover: the pictures, then the letters, some each frame
	if pic == null: return true
	if kit.atlas == null:
		kit.setup(); font = kit.say; kit.measure(pic.hud)
		for n: String in PARTS: if p[n].has_method("sheets"): p[n].sheets(pic.hud)
		sheet = glass(_page); toast = glass(_toast); top = glass(_top); dark = glass(_dark); dark.z_index = 2; return false
	ready_ = kit.letters(); return ready_
func glass(f: Callable) -> Control: return Sheet.new().setup(self, kit, pic.hud, f)
func view() -> Dictionary: return p.title.view() if pic else {}
func title() -> void:
	page = "title"; code = ""; thing = null; drag = {}; who = str(game.args.get("who", game.keep.setting("who", who))); if pic: p.title.enter()
func open(n: String, t: Object = null) -> void:
	if n == page and t == thing and n != "item": return
	page = n; thing = t; sel = -1 if n != "item" else sel; typed = ""; drag = {}; if game.input: game.input.clear()
	if pic: for q: RefCounted in p.values(): if q.has_method("opened"): q.opened(n, t)
func close() -> void:
	if page == "talk" and game.folk.at: game.folk.close()
	if page not in ["title", "join", "wait", "over"]: page = ""; thing = null; sel = -1; drag = {}; game.pause(false)
func typing() -> bool: return page == "join"
func say_(from: String, t: String) -> void:
	if from == "failed":
		note = [{"nobody": "Nobody is behind that code.", "full": "Four are there already.", "taken": "That code is taken.", "version": "Your friend has a newer game. Reload.", "busy": "Too many doors are open. Try again soon.", "unreachable": "The line is dead here. Alone is still on.", "lost": "The line is gone.", "gone": "The door is closed."}.get(t, "That did not work."), 5.0, "failed"]; page = "join" if page in ["join", "wait"] else page; code = ""
	elif t != "": note = [t, clampf(1.6 + t.length() * 0.058, 2.2, 6.0), from]
func news(kind: String, n: int) -> void:
	pops[kind] = Time.get_ticks_msec(); for r: Array in rows: if r[0] == kind: r[1] += n; r[2] = 2.4; return
	rows.append([kind, n, 2.4]); if rows.size() > 5: rows.pop_front()
func mark(q: Vector3) -> void: if pic: p.hud.mark = [q, 0.6]
func told(t: String, secs: float) -> void: story = [t, secs + 1.0, secs + 1.0]      # one sentence on the dark (an outcome)
func _event(what: String, arg: Variant) -> void:
	if what == "over": page = "over"
	for q: RefCounted in p.values(): if q.has_method("event"): q.event(what, arg)
# ------------------------------------------------------------------ small answers for all sheets
func art(kind: String) -> String:
	if kit.has(kind): return kind
	var b := kind.get_slice(":", 0); return b if kit.has(b) else "b_" + b if kit.has("b_" + b) else ""
func fresh(kind: String) -> float: var i: Dictionary = game.data.item(kind); return float(i.get("uses", i.get("burn_time", i.get("lasts_harm", 0.0))))
func pop(kind: String) -> float: var t: float = (Time.get_ticks_msec() - pops.get(kind, -9999)) / 260.0; return sin(t * PI) if t < 1.0 else 0.0
func dragged(n: String) -> bool: return drag.get("from", "") == n
func no() -> void: game.sound.play("no")
func sheets_on() -> Array: return ([sheet] if page != "" else []) + (p.hud.all() if page == "" or page in LOOSE or page == "talk" or page == "down" else []) + p.title.all()
func spots() -> Dictionary:                                     # what a finger finds: the page over what stands there always
	var o := {}; if _hide or not ready_: return o
	for s: Control in sheets_on(): for n: String in s.spots: if not o.has(n): o[n] = s.spots[n]
	return o
var _do: Dictionary:                                            # name -> what it does (tools call it)
	get:
		var o := {}; for s: Control in sheets_on(): for n: String in s.does: if not o.has(n): o[n] = s.does[n]
		return o
func _at(q: Vector2) -> String:                                 # the nearest spot whose 44 points the finger touches; a page first
	if not ready_: return ""
	for s: Control in sheets_on():
		var best := INF; var o := ""; for n: String in s.does:
			var r: Rect2 = s.spots[n]; var g := r.grow_individual(maxf(0, (44 * kit.u - r.size.x) / 2), maxf(0, (44 * kit.u - r.size.y) / 2), maxf(0, (44 * kit.u - r.size.x) / 2), maxf(0, (44 * kit.u - r.size.y) / 2)); if not g.has_point(q): continue
			var d: Vector2 = (q - r.get_center()).abs() - r.size / 2; var l := maxf(0.0, maxf(d.x, d.y)) + q.distance_to(r.get_center()) * 0.01; if l < best: best = l; o = n
		if o != "": return o
		if s == sheet and s.spots.has("panel") and s.spots.panel.has_point(q): return ""
	return ""
func inside(q: Vector2) -> bool:
	if page == "": return false
	for n: String in sheet.spots: if n.begins_with("panel") and sheet.spots[n].has_point(q): return true
	return false
# ------------------------------------------------------------------ fingers
func hover(q: Vector2) -> void: hot = _at(q)
func touch(i: int, phase: int, q: Vector2) -> bool:
	if _hide or not ready_: return false
	touched_ms = Time.get_ticks_msec()
	if phase == 0:
		var n := _at(q)
		if n != "": _fingers[i] = {"n": n, "t": Time.get_ticks_msec(), "from": q, "at": q, "far": 0.0}; pressed = n; held = ""; hot = n if not game.input.finger else ""; return true
		if page == "" and game.state == "play" and game.me.placing and not _thumb(q) and (q.x > kit.px.x * game.input.LEFT or q.distance_to(pic.on_glass(game.me.placing.p)) < 64.0 * kit.u): _fingers[i] = {"n": "", "put": true, "t": 0, "from": q, "at": q, "far": 0.0}; _put(q); return true
		if page == "": return false
		if page in LOOSE and not inside(q): close(); return false
		_fingers[i] = {"n": "", "t": 0, "from": q, "at": q, "far": 0.0}; if p.title.has_method("pressed") and page == "title": p.title.pressed(q)
		return true
	if not _fingers.has(i): return false
	var f: Dictionary = _fingers[i]; f.far = maxf(f.far, q.distance_to(f.from)); f.at = q
	if f.has("put"):
		if phase == 1: _put(q)
		else: _fingers.erase(i)
		return true
	if phase == 1:
		if page == "map": p.book.pull(q - f.get("last", q)); f.last = q
		if drag.get("finger", -9) == i: drag.at = q / kit.u; hot = _at(q); return true
		if f.n != "" and f.far > 9.0 * kit.u and held == "":
			var s: Variant = p.bag.stack_at(f.n)
			if _at(q) != f.n or s: pressed = ""
			if s: drag = {"from": f.n, "s": s, "at": q / kit.u, "finger": i}; page = "" if page == "item" else page
		return true
	_fingers.erase(i); pressed = ""; if game.input.finger: hot = ""
	if drag.get("finger", -9) == i: var d := drag; drag = {}; hot = ""; p.bag.dropped(d.from, _at(q), q, inside(q)); return true
	if f.n == "" or held == f.n: held = ""; return true
	if _at(q) == f.n and f.far < 30.0 * kit.u: _press(f.n, false)
	return true
func _thumb(q: Vector2) -> bool:
	for n: String in ["act", "strike"]: if p.hud.thumb.spots.has(n) and p.hud.thumb.spots[n].grow(6.0 * kit.u).has_point(q): return true
	return false
func _put(q: Vector2) -> void:                                  # what one builds hangs a little above the finger, never under it
	var m: Dictionary = game.me.placing; var g: Variant = game.eye.ground(pic, game.country, q - Vector2(0, 34.0 * kit.u)); if m.is_empty() or not g is Vector3: return
	var d := Vector2(g.x - game.me.p.x, g.z - game.me.p.z).limit_length(6.2); m.fixed = true; m.p = game.on_land(game.me.p.x + d.x, game.me.p.z + d.y)
func _press(n: String, long: bool) -> void:
	var d := _do; if not d.has(n): return
	game.sound.play("tap", null, 0.45); if n.begins_with("slot") or n == "pack": d[n].call(long)
	else: d[n].call()
func _long() -> void:                                           # a finger that stays: the pockets show their card, the pack comes off, a recipe only tells
	for i: int in _fingers:
		var f: Dictionary = _fingers[i]; if f.n == "" or held != "" or drag or f.far > 9.0 * kit.u or Time.get_ticks_msec() - f.t < HOLD: continue
		if f.n.begins_with("slot") or f.n == "pack": held = f.n; pressed = ""; _press(f.n, true)
		elif f.n.begins_with("r_") or f.n.begins_with("new_"): held = f.n; pressed = ""; p.make.tell(f.n.get_slice("_", 0) + "_", f.n.substr(f.n.find("_") + 1))
func toggle(n: String) -> void:
	if page != "": close()
	else: open(n); if n == "pause": game.pause(true)
func key(k: Key, down: bool) -> bool:
	if not down: return false
	if page == "join": return p.title.key(k)
	if game.state != "play": return false
	var n: String = {KEY_ESCAPE: "pause", KEY_TAB: "make", KEY_B: "make", KEY_I: "pack", KEY_M: "map"}.get(k, ""); if n != "": toggle(n); return true
	if page == "pause" and k == KEY_ENTER: close(); return true
	if page == "talk" and k == KEY_SPACE: if _do.has("more"): _do.more.call(); return true
	if k < KEY_1 or k > KEY_9: return false
	if page != "talk": p.bag.tap(false, k - KEY_1); return true
	if _do.has("say%d" % (k - KEY_1)): _do["say%d" % (k - KEY_1)].call()
	return true
# ------------------------------------------------------------------ every frame
var spent := [0, 0, 0]                                          # frames, microseconds in all, the worst: face/try/cost.sh
func tick(dt: float) -> void: var t := Time.get_ticks_usec(); _tick(dt); t = Time.get_ticks_usec() - t; spent[0] += 1; spent[1] += t; spent[2] = maxi(spent[2], t)
func cost() -> String:
	var o := "ticks %d, %.0f us each, worst %d | drawings %d, %.0f us each" % [spent[0], spent[1] / maxf(1.0, spent[0]), spent[2], Sheet.drawn[0], Sheet.drawn[1] / maxf(1.0, Sheet.drawn[0])]; spent = [0, 0, 0]; Sheet.drawn[0] = 0; Sheet.drawn[1] = 0; return o
func _tick(dt: float) -> void:
	if pic == null: page = ""; return
	if not ready_: return
	beat += dt; note[1] -= dt; story[1] -= dt; for r: Array in rows: r[2] -= dt
	if rows and rows[0][2] <= 0.0: rows.pop_front()
	_slow -= dt; if _slow <= 0.0: _slow = 0.5; if kit.measure(pic.hud): _all_again()
	kit.letters(); _long()
	if game.state == "play" and page in ["title", "wait", "join"]: page = ""; game.keep.set_("who", who); _load()
	elif game.state == "play" and not mine.has("ok"): _load()
	if thing and (thing.gone or page != "talk" and thing.p.distance_to(game.me.p) > maxf(4.6, float(thing.def.solid) + 2.5)): close()
	if page != _was: _was = page; sheet.again(); for n: String in PARTS: if p[n].has_method("came"): p[n].came(page)
	for n: String in PARTS: if p[n].has_method("tick"): p[n].tick(dt)
	if _hide: _blind()
	else:
		var s: Variant = _sig(); if s == null: sheet.empty()
		else: sheet.full(); sheet.look(s)
		_say_tick(); _drag_tick(); _story_tick()
func _blind() -> void: for c: Node in pic.hud.get_children(): if c is Sheet: c.visible = false
func _all_again() -> void: for c: Node in pic.hud.get_children(): if c is Sheet: c.again()
func _load() -> void: mine = game.mine.get("face", {}) if game.mine.get("face") is Dictionary else {}; mine.ok = 1; game.mine["face"] = mine; for q: RefCounted in p.values(): if q.has_method("loaded"): q.loaded()
func _owner() -> RefCounted:
	match page:
		"title", "join", "wait": return p.title
		"make": return p.make
		"item", "pack", "chest", "pot", "bed": return p.bag
		"talk": return p.talk
		"pause", "set", "over": return p.rest
		"book", "map": return p.book
	return null
func _sig() -> Variant:
	var o := _owner(); if o == null: return null
	return [page, hot, pressed, drag.get("from", ""), sel, typed, o.sig()]
func _page(s: Control) -> void: var o := _owner(); if o: o.draw(s)
func _drag_tick() -> void:
	if drag.is_empty(): top.empty(); return
	top.full(); top.look([drag.from, hot]); top.position = (drag.at * kit.u).round() - Vector2(0, 26) * kit.u
func _top(s: Control) -> void: if drag: s.pic("glow", Rect2(-46, -42, 92, 92), Color(0.1, 0.05, 0.15, 0.5)); s.stack(drag.s, Rect2(-32, -32, 64, 64))
# what somebody says: over his head in the land, in the middle on a page
func _say_tick() -> void:
	if note[1] <= 0.0 or note[0] == "" or page in ["talk", "book", "map", "over"]: toast.empty(); return
	toast.full(); toast.look([note[0], page == ""]); toast.modulate.a = clampf(note[1] * 3.0, 0.0, 1.0); var c := Vector2(kit.px.x / 2, kit.px.y * (0.30 if page in LOOSE or page == "" else 0.92))
	if game.state == "play" and page == "": var h: float = 0.5 * _toast_h * kit.u; c = pic.on_glass(game.me.p + Vector3.UP * 2.15) - Vector2(0, h + 6 * kit.u); c = c.clamp(Vector2(kit.px.x * 0.3, h + 62 * kit.u), Vector2(kit.px.x * 0.7, kit.px.y * 0.7))
	if game.state == "play" and page == "" and game.me.fight.ring: c = Vector2(kit.px.x * 0.5, (62.0 + 0.5 * _toast_h) * kit.u)        # in a fight never over his head
	elif page == "pack": c.y = kit.u * (10.0 + 0.5 * _toast_h)
	elif page == "make": c = Vector2(kit.px.x * 0.5 + 190.0 * kit.u, kit.u * (70.0 + 0.5 * _toast_h)) if kit.w.x > 760.0 else Vector2(-9999, 0)
	toast.position = c.round()
var _toast_h := 20.0
func _toast(s: Control) -> void:
	var w := 250.0; var l: Array = kit.lines(note[0], w, 15); _toast_h = l.size() * 18.0; var m := 0.0; for t: String in l: m = maxf(m, kit.wide(t, 15))
	s.soft(Rect2(-m / 2 - 8, -_toast_h / 2 - 2, m + 16, _toast_h + 4), Color(1, 1, 1, 0.0) if false else Color(0.09, 0.05, 0.14, 0.62)); for i in l.size(): s.say(l[i], Vector2(0, -_toast_h / 2 + 18.0 * (i + 0.5)), 15, {"at": 1, "shade": 0.9})
func _story_tick() -> void:
	if game.dusk_ <= 0.0 or story[1] <= 0.0: dark.empty(); return
	dark.full(); dark.look(story[0]); dark.modulate.a = game.dusk_ * clampf(story[1], 0.0, 1.0)
func _dark(s: Control) -> void: s.para(story[0], Vector2(kit.w.x / 2 - 210, kit.w.y * 0.42), 420, 19, {"at": 1, "f": "head"})
