extends Node
## Puts the game together and runs it. Each part sits in its own folder behind the calls written at its head (ARCHITECTURE.md).
## Settings behind -- (or behind # in the page): new=1 starts a world at once, who= seed= hour= day= at=x,z give=axe:1,log:4 bot=day|walk host=CODE join=CODE relay=ws://.. lag= jitter= loss= tier= shot= out= wait= info=1 nohud=1 mute=1 dry=1 blank=1 beat=s falls=who@s do="..." (tools/walk.sh)
var args := {}
var data: RefCounted
var game: Node
var picture: Node
var face: Node
var sound: Node
var _cover := 0
var _t := 0.0
var _frame := 0
var _beat := 0.0
var _js: JavaScriptObject
var _hide: JavaScriptObject
var _slow := 0.0
func _ready() -> void:
	var l := OS.get_cmdline_user_args(); if OS.has_feature("web"): _js = JavaScriptBridge.get_interface("Net"); if _js: l = PackedStringArray(str(_js.args).split("&", false))
	for a: String in l: var k := a.trim_prefix("--"); args[k.get_slice("=", 0)] = k.substr(k.find("=") + 1) if k.contains("=") else "1"
	_step(0.02, "data"); data = preload("res://core/data.gd").new()
	game = load("res://play/game.gd").new(); game.name = "game"; game.data = data; game.keep = load("res://save/keep.gd").new(args.has("dry")); add_child(game)
	if not args.has("blank"): picture = load("res://picture/picture.gd").new(); add_child(picture); picture.setup(args)
	for k: String in ["country", "people", "creatures", "sound", "mystery", "folk", "face"]: var n: Node = load("res://%s/%s.gd" % [k, k]).new(); n.name = k; add_child(n); game.set(k, n)
	var inp: Node = load("res://core/input.gd").new(); add_child(inp); game.input = inp; game.picture = picture if picture else load("res://picture/none.gd").new(); face = game.face; sound = game.sound; inp.face = face
	sound.setup(args); game.people.setup(data, picture, game.country); game.setup(args); face.setup(game); face.who = str(args.get("who", game.keep.setting("who", "odile")))
	if args.has("bot"): inp.bot = load("res://play/bot.gd").new(); inp.bot.setup(game, args)
	if OS.has_feature("web"): _hide = JavaScriptBridge.create_callback(_hidden); JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _hide)
func _hidden(_a: Array) -> void: if str(JavaScriptBridge.get_interface("document").visibilityState) == "hidden": away()
func away() -> void: game.keep_me(); game.save(); game.link.hand_over()      # the phone goes into a pocket
func _notification(what: int) -> void: if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED] and game: away()
func _step(k: float, t: String) -> void: if _js: _js.step(k, t)
func _process(dt: float) -> void:
	_frame += 1; _t += dt; var t0 := Time.get_ticks_usec()
	if picture: picture.tick(dt)
	if _cover < 100: _uncover(); if _cover < 100: return
	game.tick(dt); var t1 := Time.get_ticks_usec(); face.tick(dt); game.heavy.face = maxf(game.heavy.get("face", 0.0), (Time.get_ticks_usec() - t1) / 1000.0)
	_slow = maxf(_slow, (Time.get_ticks_usec() - t0) / 1000.0); _beat -= dt
	if _beat < 0.0: _beat = float(args.get("beat", "5")); if args.has("info") or args.has("bot"): _info()
	if args.has("spots"): _tell_spots(dt)
	if args.has("shot"): _shot()
	if args.has("days") and game.state in ["play", "over"] and (game.time.day(game.world.clock) > int(args.days) or game.state == "over"): _info(); print("LIVED to day ", game.time.day(game.world.clock), " ", game.state, " ", game.input.bot.did if game.input.bot else {}); get_tree().quit()
	if args.has("do"): _walk(dt)
	if args.has("falls") and game.state == "play" and game.me.who == str(args.falls).get_slice("@", 0) and _t > float(str(args.falls).get_slice("@", 1)): args.erase("falls"); game.me.die("fall")      # falls=barnaby@12: for trying defeat with two
## The first picture: each step one frame, the page's bar moves with it
func _uncover() -> void:
	match _cover:
		0: if not game.keep.ready() and _t < 6.0: _cover -= 1
		else: game.title(_first())
		1: _step(0.3, ""); if not game.country.build(): _cover -= 1
		2: _step(0.5, ""); game.tick(0.016); if not game.country.full(): _cover -= 1
		3: if picture: picture.warm_begin(); face.prepare()
		4: _step(0.7, ""); game.tick(0.016); face.tick(0.016); if picture and not picture.warm(): _cover -= 1
		5: _step(0.9, ""); if not sound.make(8000): _cover -= 1
		6:
			_cover = 99; _step(1.0, ""); if _js: _js.up()
			print("UP after ms ", Time.get_ticks_msec()); face.title(); _begin()
	_cover += 1
func _first() -> Dictionary:
	if args.has("seed") or args.has("new") or args.has("join") or args.has("host"): return {}
	var w: Array = game.keep.list(); if w.is_empty(): return {}
	var b: Array = game.World.open(game.keep.read(w[0].id)); return {"seed": b[3]} if b else {}
func _begin() -> void:
	if args.has("join"): game.join(args.join, face.who); face.page = "wait"
	elif args.has("new") or args.has("bot") and not args.has("wait_title") or args.has("host") or args.has("do"): game.new_world(face.who)
	elif args.has("go"): var l: Array = game.keep.list(); if l: game.go(l[0].id)
	game.happened.connect(_started)
var _did := false
func _started(what: String, arg: Variant) -> void:
	if args.has("info") or args.has("bot"): print("HAPPENED ", what, " ", arg, " clock ", snappedf(game.world.clock, 0.1))
	if what != "joined" or _did or arg != game.link.me: return
	_did = true; var w: RefCounted = game.world; if args.has("host"): face.code = game.open_door(args.host); print("DOOR ", face.code)
	if not game.is_host(): return
	if args.has("day"): w.clock = game.time.at(int(args.day), "dawn") + fmod(w.clock, 480.0)
	if args.has("hour"): w.clock = game.time.at_hour(w.clock, float(args.hour))
	if args.has("at"): var p: String = args.at; if game.country.places.has(p): game.me.p = game.country.places[p][0] + Vector3(0, 0, 4)
	else: game.me.p = game.on_land(float(p.get_slice(",", 0)), float(p.get_slice(",", 1)))
	if args.has("at"): game.eye.jump(game.me.p)
	if args.has("turn"): game.eye.yaw = deg_to_rad(float(args.turn)); game.eye._y = game.eye.yaw
	if args.has("far"): game.eye._z = float(args.far); game.eye.far = game.eye._z
	for g: String in str(args.get("give", "")).split(",", false): game.me.gain([game.me.pockets.fresh(g.get_slice(":", 0), maxi(1, int(g.get_slice(":", 1))), w.clock)])
	for g: String in str(args.get("with", "")).split(",", false): var q := g.split("@"); w.put(q[0], game.on_land(game.me.p.x + float(q[1].get_slice("/", 0)), game.me.p.z + float(q[1].get_slice("/", 1))), 0.0, {})      # with=campfire@2/1,tuliptree:old@-3/-2
	for g: String in str(args.get("beasts", "")).split(",", false): var q := g.split("@"); game.creatures.spawn(q[0], game.on_land(game.me.p.x + float(q[1].get_slice("/", 0)), game.me.p.z + float(q[1].get_slice("/", 1))))
	if args.has("page"): face.open(args.page)
var _said := ""
var _tell := 0.0
## for tools/page.mjs: where the buttons are, as parts of the window, whenever that changes, and what stands in front
func _tell_spots(dt: float) -> void:
	_tell -= dt; if _tell > 0.0: return
	_tell = 0.25; var o := {"page": face.page, "state": game.state}; var w: Vector2 = Vector2(get_window().size); var l: Dictionary = face.spots()
	for k: String in l: var c: Vector2 = l[k].get_center() / w; o[k] = [snappedf(c.x, 0.001), snappedf(c.y, 0.001)]
	if game.state == "play":
		if game.me.target.get("word"): o["word"] = game.me.target.word
		var best := 1e9                                          # the nearest thing that hands can pick, where it stands on the glass
		for t: Object in game.world.near(game.me.p, 12.0):
			var v: Array = game.me.verbs(t); var g: Vector2 = picture.on_glass(t.p + Vector3.UP * 0.15) / w; var d: float = t.p.distance_to(game.me.p)
			if d < best and v and not v[0].has("need") and v[0].verb == "pick" and absf(g.x - 0.5) < 0.42 and g.y > 0.14 and g.y < 0.8 and not (g.x > 0.75 and g.y > 0.5): best = d; o["thing"] = [snappedf(g.x, 0.002), snappedf(g.y, 0.002), t.kind]
	var s := JSON.stringify(o); if s != _said: _said = s; print("SPOTS ", s)
func _info() -> void:
	var o := {}; for k: String in game.heavy: o[k] = snappedf(game.heavy[k], 0.1)
	print("HEAVY worst ms of 5 s: all ", snappedf(_slow, 0.1), " ", o, "  ", picture.stats() if picture else {}, " fps ", Engine.get_frames_per_second()); game.heavy.clear(); _slow = 0.0
	if game.state == "play": print("BELIEF ", JSON.stringify(belief()))
func belief() -> Dictionary:
	var w: RefCounted = game.world; var b := {}; for k: String in game.players: var q: Dictionary = game.players[k]; b[k] = [snappedf(q.p.x, 0.1), snappedf(q.p.z, 0.1), q.dead, q.hand]
	return {"me": game.link.me, "host": game.link.host, "code": game.link.code, "status": game.link.status, "clock": snappedf(w.clock, 0.1), "day": game.time.day(w.clock), "part": game.time.part(w.clock), "n": w.n, "sum": w.sums.values().reduce(func(a: int, x: int) -> int: return a ^ x, 0), "players": b, "meters": game.me.meters.values().map(func(x: float) -> int: return roundi(x)), "has": game.me.pockets.all().map(func(s: Array) -> String: return "%s:%d" % [s[0], s[1]]), "target": game.me.target.get("word", ""), "beasts": game.creatures.all.size(), "page": face.page, "rtt": game.link.peers.values().map(func(p: Dictionary) -> int: return roundi(p.rtt)), "big": game.link.biggest}
# ------------------------------------------------------------------ for the tools: a picture after wait seconds; a play by words
var _shots := 0
func _shot() -> void:
	if (game.state == "play" or not args.has("new")) and _t > float(args.get("wait", "3")) and _shots == 0:
		_shots = 1; await RenderingServer.frame_post_draw; picture.picture().save_png(args.get("out", "/tmp/shot.png")); print("SHOT ", args.get("out", ""), " ", picture.stats(), " ", args.get("note", "")); get_tree().quit()
## do="go 3 4; act 2; give log 3; make campfire; act 1; wait 2; shot /tmp/a.png; strike 1; use 2; hour 21; look; quit"   one after the other; go waits until it is there (8 s at most)
var _todo: PackedStringArray = []
var _busy := 0.0
var _far: Variant = null
func _walk(dt: float) -> void:
	if game.state != "play": return
	if _todo.is_empty() and _far == null and _busy <= 0.0:
		_todo = str(args["do"]).split(";", false); if args.has("done"): return
		args.done = "1"
	_busy -= dt; if _busy > 0.0: if _far == null or game.me.goal is Vector3: return
	var inp: Node = game.input; inp.release("act"); inp.release("strike"); _far = null; if _todo.is_empty(): return
	var q := _todo[0].strip_edges().split(" ", false); _todo.remove_at(0); var a := func(i: int, or_: float) -> float: return float(q[i]) if q.size() > i else or_
	var me: RefCounted = game.me
	match q[0]:
		"go": me.goal = game.on_land(me.p.x + a.call(1, 0.0), me.p.z + a.call(2, 0.0)); _far = me.goal; _busy = 8.0
		"to": var t: Object = game.world.at(me.p, 40.0, q[1]); if t: me.goal = t.p + (me.p - t.p).normalized() * (1.2 + t.def.solid); _far = me.goal; _busy = 12.0
		else: print("NONE NEAR ", q[1])
		"act", "strike": inp.press(q[0]); _busy = a.call(1, 0.3)
		"wait": _busy = a.call(1, 1.0)
		"give": me.gain([me.pockets.fresh(q[1], int(a.call(2, 1.0)), game.world.clock)])
		"make": print("MAKE ", q[1], " ", me.make(q[1]))
		"use": for i in me.pockets.slots.size(): if me.pockets.slots[i] and me.pockets.slots[i][0] == q[1]: me.use(i); break
		"hour": game.world.clock = game.time.at_hour(game.world.clock, a.call(1, 12.0))
		"page": face.open(q[1])
		"close": face.close()
		"tap": await get_tree().process_frame; await get_tree().process_frame; if face._do.has(q[1]): face._do[q[1]].call(q.size() > 2) if q[1].begins_with("slot") or q[1] == "pack" else face._do[q[1]].call()
		else: print("NO BUTTON ", q[1], " of ", face._do.keys())
		"say": print("SAY ", " ".join(q.slice(1)))
		"look": print("LOOK ", JSON.stringify(belief()))
		"shot": await RenderingServer.frame_post_draw; picture.picture().save_png(q[1]); print("SHOT ", q[1], " ", picture.stats())
		"quit": game.save(); get_tree().quit()
