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
	if args.has("quick"): Engine.time_scale = float(args.quick); Engine.max_fps = 240      # tests: the world runs so many times as fast, the line does not
	_step(0.02, "data"); data = preload("res://core/data.gd").new()
	game = load("res://core/game.gd").new(); game.name = "game"; game.data = data; game.keep = load("res://save/keep.gd").new(args.has("dry")); add_child(game)
	if not args.has("blank"): picture = load("res://picture/picture.gd").new(); add_child(picture); picture.setup(args)
	for k: String in ["country", "people", "creatures", "sound", "mystery", "folk", "making", "ruin", "face"]:
		var f := "res://%s/%s.gd" % [k, k]; if not FileAccess.file_exists(f): continue
		var n: Node = load(f).new(); n.name = k; add_child(n); game.set(k, n); game.parts.append([k, n])
	var inp: Node = load("res://core/input.gd").new(); add_child(inp); game.input = inp; game.picture = picture if picture else load("res://picture/none.gd").new(); face = game.face; sound = game.sound; inp.face = face
	sound.setup(args); game.people.setup(data, picture, game.country); game.setup(args); face.setup(game); face.who = str(args.get("who", game.keep.setting("who", "odile")))
	if args.has("bot"): inp.bot = load("res://tests/player.gd" if args.bot == "story" else "res://core/bot.gd").new(); inp.bot.setup(game, args)
	if OS.has_feature("web"): _hide = JavaScriptBridge.create_callback(_hidden); JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _hide)
func _hidden(_a: Array) -> void: if str(JavaScriptBridge.get_interface("document").visibilityState) == "hidden": away()
func away() -> void: game.keep_me(); game.save(); game.link.hand_over()      # the phone goes into a pocket
func _notification(what: int) -> void: if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED] and game: away()
func _step(k: float, t: String) -> void: if _js: _js.step(k, t)
func _process(dt: float) -> void:
	_frame += 1; _t += dt; var t0 := Time.get_ticks_usec()
	if picture: picture.tick(dt)
	if _cover < 100: _uncover(); if _cover < 100: return
	if not _sounds: _sounds = sound.make(2500)                     # the noises are made while one looks at the title
	game.tick(dt); var t1 := Time.get_ticks_usec(); face.tick(dt); game.heavy.face = maxf(game.heavy.get("face", 0.0), (Time.get_ticks_usec() - t1) / 1000.0)
	_slow = maxf(_slow, (Time.get_ticks_usec() - t0) / 1000.0); _beat -= dt
	if _beat < 0.0: _beat = float(args.get("beat", "5")); if args.has("info") or args.has("bot"): _info()
	if args.has("spots"): _tell_spots(dt)
	if args.has("shot"): _shot()
	if args.has("film"): _film()
	if args.has("days") and game.state in ["play", "over"] and (game.time.day(game.world.clock) > int(args.days) or game.state == "over"): _info(); print("LIVED to day ", game.time.day(game.world.clock), " ", game.state, " ", game.input.bot.did if game.input.bot else {}); get_tree().quit()
	if args.has("until") and game.state == "play" and game.world.clock >= float(args.until): away(); _info(); print("UNTIL ", args.until); get_tree().quit()      # saved in the middle: tools/long.mjs go
	if args.has("rounds") and game.state == "play" and game.time.into(game.world.clock) > 8.0: _round()
	if args.has("do"): _walk(dt)
	if args.has("falls") and game.state == "play" and game.me.who == str(args.falls).get_slice("@", 0) and _t > float(str(args.falls).get_slice("@", 1)): args.erase("falls"); game.me.die("fall")      # falls=barnaby@12: for trying defeat with two
## The first picture: each step one frame, the page's bar moves with it
var _took := {}                                                 # ms of each step of the cover, and its worst single frame
var _at0 := 0
var _tell_at := 1500
func _uncover() -> void:
	var was := _cover; var now := Time.get_ticks_msec(); if _at0: var q: Array = _took.get(was, [0, 0]); _took[was] = [q[0] + now - _at0, maxi(q[1], now - _at0)]
	_at0 = now; if args.has("info") and now > _tell_at: _tell_at = now + 1500; print("COVER ", _cover, " ", now, " parts ", _ready_parts.slice(0, 1), " ", _took)
	match _cover:
		0: if not game.keep.ready() and _t < 6.0: _cover -= 1
		else: game.title(_first())
		1:                                                       # nobody sees anything yet: no picture is drawn, and the work comes in large pieces
			RenderingServer.render_loop_enabled = false; _step(0.3, ""); var t := Time.get_ticks_usec(); var done: bool = game.country.build()
			while not done and Time.get_ticks_usec() - t < 40000: done = game.country.build()
			if not done: _cover -= 1
		2:
			_step(0.5, ""); var t := Time.get_ticks_usec(); game.tick(0.016)
			while not game.country.full() and Time.get_ticks_usec() - t < 40000: game.tick(0.016)
			if not game.country.full(): _cover -= 1
		3:
			if _ready_parts.is_empty(): _ready_parts = game.hook("prepare").map(func(h: Array) -> Callable: return h[1])
			var t := Time.get_ticks_usec(); _step(0.6, "")
			while _ready_parts and Time.get_ticks_usec() - t < 40000:      # step after step, and still no picture is drawn: prepare() must not wait for one
				if _ready_parts[0].call() != false: _ready_parts.pop_front()
			if _ready_parts: _cover -= 1
			else: RenderingServer.render_loop_enabled = true
			if _ready_parts.is_empty(): _warmed = []; _warms = game.hook("warm") + [["play", game.me.fx.warm]] if picture else []; if picture: picture.warm_begin()
		4:
			_step(0.7, "")
			if _warms:                                          # one part a frame, so the bar goes on: each brings its own shaders
				var h: Array = _warms.pop_front(); var t := Time.get_ticks_msec(); _warmed.append_array(h[1].call(picture)); _took["warm " + h[0]] = Time.get_ticks_msec() - t; return
			game.tick(0.016); face.tick(0.016); for n: Node in _warmed: if n is Node3D and is_instance_valid(n): n.position = picture.cam.position - picture.cam.basis.z * 3.0
			_warm_for += dt_(); if picture and _warm_for < 20.0 and not picture.warm(): _cover -= 1
			else: for n: Node in _warmed: if is_instance_valid(n): n.queue_free()
		5: _step(0.9, "")
		6:
			_cover = 99; _step(1.0, ""); if _js: _js.up()
			print("UP after ms ", Time.get_ticks_msec(), "  steps [all, worst frame] ", _took); face.title(); _begin()
	_cover += 1
var _sounds := false
var _ready_parts: Array = []
var _warms: Array = []
var _warm_for := 0.0                                            # a driver that never says "ready" must not keep anybody at the door
func dt_() -> float: return get_process_delta_time()
var _warmed: Array = []
func _first() -> Dictionary:
	if args.has("seed") or args.has("new") or args.has("join") or args.has("host"): return {}
	var w: Array = game.keep.list(); if w.is_empty(): return {}
	var b: Array = game.World.open(game.keep.read(w[0].id)); return {"seed": b[3]} if b else {}
func _begin() -> void:
	if args.has("join"): game.join(args.join, face.who); face.page = "wait"
	elif args.has("go") and game.keep.list(): game.go(game.keep.list()[0].id)
	elif args.has("new") or args.has("bot") and not args.has("wait_title") or args.has("host") or args.has("do") and not args.has("wait_title"): game.new_world(face.who)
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
	print("HEAVY worst ms of 5 s: all ", snappedf(_slow, 0.1), " ", o, "  ", picture.stats() if picture else {}, " fps ", Engine.get_frames_per_second(), " mem ", snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1), " objects ", int(Performance.get_monitor(Performance.OBJECT_COUNT)), " nodes ", int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))); game.heavy.clear(); _slow = 0.0
	if game.state == "play": print("BELIEF ", JSON.stringify(belief()))
func belief() -> Dictionary:
	var w: RefCounted = game.world; var b := {}; for k: String in game.players: if game.players[k].fig or k == game.link.me: var q: Dictionary = game.players[k]; b[k] = [snappedf(q.p.x, 0.1), snappedf(q.p.z, 0.1), q.dead, q.hand]
	return {"me": game.link.me, "host": game.link.host, "code": game.link.code, "status": game.link.status, "clock": snappedf(w.clock, 0.1), "day": game.time.day(w.clock), "part": game.time.part(w.clock), "n": w.n, "sum": w.sums.values().reduce(func(a: int, x: int) -> int: return a ^ x, 0), "players": b, "meters": game.me.meters.values().map(func(x: float) -> int: return roundi(x)), "has": game.me.pockets.all().map(func(s: Array) -> String: return "%s:%d" % [s[0], s[1]]), "target": game.me.target.get("word", ""), "beasts": game.creatures.all.size(), "page": face.page, "rtt": game.link.peers.values().map(func(p: Dictionary) -> int: return roundi(p.rtt)), "big": game.link.biggest, "long": game.link.largest, "land": w.sums.keys().reduce(func(a: int, k: int) -> int: return a if k < 0 else a ^ w.sums[k], 0), "skills": game.me.skills.keys(), "pack": game.me.pockets.on("pack"), "log": w.log_.size(), "facts": w.facts.size(), "did": game.input.bot.did if game.input.bot else {}}
# ------------------------------------------------------------------ for the tools: a picture after wait seconds; a play by words
var _shots := 0
var _rounds := 0
func _round() -> void:                                          # rounds=6: into a world, out again, into the next: nothing may be left behind
	_rounds += 1; _info(); game.leave(); print("ROUND ", _rounds); if _rounds >= int(args.rounds): get_tree().quit()
	else: game.new_world(face.who)
var _pics := 0
var _pic_at := 0.0
func _film() -> void:                                           # film=/x- every=6: a picture every so many seconds of the world, named by its number and hour
	RenderingServer.render_loop_enabled = game.state != "play" or game.world.clock > _pic_at - 0.5      # between two pictures nothing is drawn: a whole round in minutes
	if game.state != "play" or game.world.clock < _pic_at: return
	_pic_at = game.world.clock + float(args.get("every", "6")); _pics += 1; await RenderingServer.frame_post_draw; var c: float = game.world.clock; picture.picture().save_jpg("%s%04d_d%d_%04.1f.jpg" % [args.film, _pics, game.time.day(c), game.time.hour(c)], 0.85)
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
		"stand":                                                 # at once beside the nearest of that kind, however far, on its front side
			var best: Object = null; for t: Object in game.world.near(me.p, 590.0): if t.kind == q[1] and (best == null or t.p.distance_to(me.p) < best.p.distance_to(me.p)): best = t
			if best: me.p = game.on_land(best.p.x + sin(best.turn) * a.call(2, best.def.solid + 1.0), best.p.z + cos(best.turn) * a.call(2, best.def.solid + 1.0)); me.face_to(best.p); game.eye.jump(me.p); _busy = 0.6; print("STAND ", q[1], " ", best.id)
			else: print("NO ", q[1], " in this world")
		"x":                                                     # x <expression>: anything the game can be asked or told, e.g. x me.pockets.count("log")    x world.fact("gate_done")    x folk.now.choices[0][2].call()
			var s := " ".join(q.slice(1)); var e := Expression.new(); var r: Variant = null; if e.parse(s, ["data", "world", "me", "folk", "link"]) == OK: r = e.execute([game.data, game.world, me, game.folk, game.link], game)
			print("X ", s, " = ", "FAILED " + e.get_error_text() if e.has_execute_failed() or e.get_error_text() != "" else JSON.stringify(r))
		"costs":                                                 # what is drawn now, by shader: [draws, thousands of triangles], for the eye and for the sun's picture
			var eye_ := {}; var sun := {}
			for n: Node in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
				var g: GeometryInstance3D = n; if not g.is_visible_in_tree(): continue
				var m: Mesh = g.multimesh.mesh if g is MultiMeshInstance3D and g.multimesh else g.mesh if g is MeshInstance3D else null; if m == null or m.get_surface_count() == 0: continue
				var many: int = 1 if g is MeshInstance3D else g.multimesh.instance_count if g.multimesh.visible_instance_count < 0 else g.multimesh.visible_instance_count; if many == 0: continue
				var s: Material = g.material_override if g.material_override else m.surface_get_material(0); var k: String = s.shader.resource_path.trim_prefix("res://").trim_suffix(".gdshader") if s is ShaderMaterial and s.shader else "other"
				var ix: int = (m.surface_get_array_index_len(0) if m.surface_get_array_index_len(0) else m.surface_get_array_len(0)) if m is ArrayMesh else 6; var o: Dictionary = sun if g.layers & 2 else eye_; var w: Array = o.get(k, [0, 0.0]); o[k] = [w[0] + 1, snappedf(w[1] + ix / 3000.0 * many, 0.1)]
			print("COSTS eye ", JSON.stringify(eye_), " sun ", JSON.stringify(sun), " ", picture.stats())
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
