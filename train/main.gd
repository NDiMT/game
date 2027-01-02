extends Node
## Puts the game together and runs it. ARCHITECTURE.md explains the parts.
## Settings behind -- (or behind # in the page): new=1 a run alone at once (fight=<name> that fight, phase=map|stop..) who= seed= bot=1 skill= botseed= host=CODE|1 join=CODE relay=ws://.. lag= jitter= loss= tier= shot=1 out= wait= info=1 mute=1 dry=1 blank=1 beat=s quick=8 (faster) runs=3 (bot: so many runs, then quit) unlock=all god=1 players=2 (numbers as for so many) give=trinket,.. hull= feat=tunnel at=guns film=/x- every= do="..." (tools/walk.sh)
const Run := preload("res://play/run.gd")
var args := {}
var data: RefCounted
var game: Node
var picture: Node
var face: Node
var sound: Node
var _cover := 0
var _t := 0.0
var _beat := 0.0
var _slow := 0.0
var _js: JavaScriptObject
var _hide: JavaScriptObject
var _sounds := false
var _warms := 0.0
var _runs := 0
var _began := 0.0
func _ready() -> void:
	var l := OS.get_cmdline_user_args(); if OS.has_feature("web"): _js = JavaScriptBridge.get_interface("Net"); if _js: l = PackedStringArray(str(_js.args).split("&", false))
	for a: String in l: var k := a.trim_prefix("--"); args[k.get_slice("=", 0)] = k.substr(k.find("=") + 1) if k.contains("=") else "1"
	if args.has("quick"): Engine.time_scale = float(args.quick); Engine.max_fps = 240
	_step(0.05, "data"); data = preload("res://core/data.gd").new(); game = _new("core/game"); if game == null: return
	game.name = "game"; game.data = data; game.args = args; game.keep = load("res://save/keep.gd").new(args.has("dry")); add_child(game)
	if args.get("unlock", "") == "all": for u: String in data.ids.unlocks: if not game.keep.unlocks.has(u): game.keep.unlocks.append(u)
	if args.has("before"): game.keep.best.runs = int(args.before)      # so many runs played already: 0 is somebody's very first
	if args.has("cogs"): game.keep.cogs = int(args.cogs)
	if not args.has("blank"): picture = _new("picture/picture"); add_child(picture); picture.setup(args)
	game.pic = picture; game.picture = picture if picture else load("res://picture/none.gd").new()
	for k: String in ["shells:play/shells", "foes:foes/foes", "crew:crew/crew", "train:train/train", "land:land/land", "fx:fx/fx", "sound:sound/sound", "face:face/face", "input:core/input"]:
		var n: Node = _new(k.get_slice(":", 1)); if n == null: return
		n.name = k.get_slice(":", 0); add_child(n); game.set(k.get_slice(":", 0), n)
	sound = game.sound; face = game.face; sound.setup(args); game.setup(); for k: String in ["shells", "foes", "crew", "train", "land", "fx", "face"]: game.get(k).setup(game)
	game.input.face = face; face.who = str(args.get("who", game.keep.setting("who", "gaskell"))); if args.has("bot"): game.input.bot = load("res://core/bot.gd").new(); game.input.bot.setup(game, args)
	if args.has("god"): game.host.god = true
	if args.has("calm"): game.host.quiet = true                    # nobody comes
	game.happened.connect(_heard); if OS.has_feature("web"): _hide = JavaScriptBridge.create_callback(_hidden); JavaScriptBridge.get_interface("document").addEventListener("visibilitychange", _hide)
func _new(p: String) -> Node:                                    # a part that does not compile ends the game at once instead of failing in every frame
	var s: GDScript = load("res://%s.gd" % p); if s and s.can_instantiate(): return s.new()
	print("BROKEN ", p); set_process(false); get_tree().quit(1); return null
func _hidden(_a: Array) -> void: if str(JavaScriptBridge.get_interface("document").visibilityState) == "hidden": away()
func away() -> void: if game.count() > 1: game.link.hand_over()
func _notification(what: int) -> void: if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED] and game: away()
func _step(k: float, t: String) -> void: if _js: _js.step(k, t)
func _process(dt: float) -> void:
	_t += dt; var t0 := Time.get_ticks_usec(); if picture: picture.tick(dt)
	if _cover < 100: _uncover(); return
	if not _sounds:
		_sounds = sound.make(2500)
		if _sounds and args.has("waves"): print("SOUNDS made after ms ", Time.get_ticks_msec(), " ", sound.waves.size()); for k: String in sound.waves: sound.waves[k].save_to_wav(str(args.waves) + k + ".wav")
	game.tick(dt); var t1 := Time.get_ticks_usec(); face.tick(dt); game.heavy.face = maxf(game.heavy.get("face", 0.0), (Time.get_ticks_usec() - t1) / 1000.0); sound.tick(dt, game)
	_slow = maxf(_slow, (Time.get_ticks_usec() - t0) / 1000.0); _beat -= dt
	if _beat < 0.0: _beat = float(args.get("beat", "5")); if args.has("info") or args.has("bot"): _info()
	if args.has("spots"): _tell_spots(dt)
	if args.has("do"): _walk(dt)
	if args.has("film"): _film(dt)
	elif args.has("shot") and _t > float(args.get("wait", "3")) and not args.has("done"): args.done = "1"; _shot(args.get("out", "/tmp/shot.png"), true)
func _uncover() -> void:                                         # the first picture; behind it every shader is drawn once
	match _cover:
		0:
			if not game.keep.ready() and _t < 6.0: return
			game.keep.open(); face.who = str(args.get("who", game.keep.setting("who", "gaskell"))); _step(0.4, "")
		1: for k: String in ["land", "train", "crew"]: game.get(k).prepare()
		2: game.foes.looks.prepare(); _step(0.6, ""); if picture: picture.warm_begin(); _warm_bits()
		3:
			_step(0.75, ""); game.tick(0.016); face.tick(0.016); _warms += get_process_delta_time(); if picture and _warms < 20.0 and not picture.warm(): return
		4: _step(0.95, ""); game.tick(0.016)
		5: _cover = 100; _step(1.0, ""); if _js: _js.up()
	_cover += 1; if _cover > 100: print("UP after ms ", Time.get_ticks_msec()); _begin()
func _warm_bits() -> void: for i in 3: game.fx.muzzle(Vector3(0, 1.5, 0), Vector3.RIGHT, data.ammo("doorknob"), false)
func _begin() -> void:
	game.fx._stars.clear(); game.fx._light.clear()      # what was fired for warming is not seen
	face.title(); if args.has("title"): return
	if args.has("join"): game.join(args.join, face.who); face.open("wait")
	elif args.has("host"): game.open_(face.who); face.open("wait"); print("DOOR ", game.link.code)
	elif args.has("go"): game.go_on(face.who)
	elif args.has("new") or args.has("bot") or args.has("do"): game.alone(face.who)
	if game.state == "play" or args.has("host") or args.has("join"): face.page = "" if game.link.code == "" else face.page
var _put := false
func _first() -> void:                                           # settings that need a running game
	if args.has("seed"): game.host.rng.seed = int(args.seed)
	if args.has("fight") or args.has("phase"):
		game.host.start(); if args.has("seed"): game.S.run[0] = int(args.seed)
		for k: String in str(args.get("give", "")).split(",", false):
			if data.no("trinkets", k) >= 0: game.S.shelf.append([data.no("trinkets", k), 0])
			elif data.no("wagons", k) >= 0: game.host.add_car(k)
			elif data.no("guns", k) >= 0: game.host.add_gun(k)
			elif data.no("ammo", k) >= 0: Run.ammo(game.host, data.no("ammo", k), 9)
		if args.has("gun"): game.S.guns[0][0] = data.no("guns", args.gun)
		if args.has("hull"): game.S.hull = float(args.hull)
		if args.has("coins"): game.S.coins = int(args.coins)
		match str(args.get("phase", "")):
			"shop", "shed", "stranger", "hard": var m: Array = Run.map_(data, game.S.run[0]); for i in m.size(): if m[i].kind == args.phase: game.S.run[1] = i; game.S.run[2].append(i); game.host.enter("stop"); game.S.plat = game.S.dist; game.S.speed = 0.0; _stop_at(str(args.phase), m[i]); break
			"map": pass
			"loot": game.S.run[1] = 1; game.host.enter("loot"); Run.loot(game.host, Run.map_(data, game.S.run[0])[1])
			_: game.host.begin(str(args.get("fight", "first_furrow")), args.has("hard")); if args.has("feat"): game.S.fight[1] = 0.1; var v := 14.0; game.S.feat = [data.no("features", args.feat), game.S.dist + 28.0, game.S.dist + 28.0 + (v * 7.0 if args.feat in ["tunnel", "bridge"] else 50.0 if args.feat == "curve" else 0.3), 1]
func _stop_at(k: String, n: Dictionary) -> void:
	match k:
		"shop": Run.shop(game.host)
		"shed": Run.shed(game.host)
		"stranger": Run.stranger(game.host, n.enc)
func _heard(w: String, a: Variant) -> void:
	if w == "host" and not _put and game.is_host(): _put = true; _first()
	if (args.has("info") or args.has("bot")) and w not in ["did", "kill", "stands", "coins", "blow", "spare", "landed", "hull", "healed", "hearts", "link", "bolt", "burst", "lit"]: print("HAPPENED ", w, " ", a, " at ", snappedf(game.time, 0.1))
	if w == "phase" and a == "fight": _began = game.time
	if w == "won": print("FIGHT ", a, " ", snappedf(game.time - _began, 0.1), " s hull ", roundi(game.S.hull), " of ", roundi(game.S.full), " coins ", game.S.coins)
	if w == "phase" and a in ["over", "won"] and game.S.run:
		_runs += 1; print("RUN ", _runs, " ", "WON" if a == "won" else "LOST", " in ", data.id("fights", game.S.fight[0]), " column ", game.host.column(), " after ", roundi(game.time), " s cogs ", game.S.cogs, " shelf ", game.S.shelf.map(func(q: Array) -> String: return data.id("trinkets", q[0])), " guns ", game.S.guns.size(), " cars ", game.S.kinds(), " shells ", game.shells.done, " did ", game.input.bot.did if game.input.bot else {}, " harm ", game.host.harmed.keys().map(func(k: String) -> String: return "%s %d" % [k, game.host.harmed[k]]), " spent ", game.input.bot.spent.keys().map(func(k: String) -> String: return "%s %d" % [k, game.input.bot.spent[k]]) if game.input.bot else [])
		if args.has("runs") and _runs >= int(args.runs): _info(); get_tree().create_timer(1.0).timeout.connect(get_tree().quit)
func belief() -> Dictionary:
	var S: RefCounted = game.S; var b := {}; for k: String in game.players: var q: Dictionary = game.players[k]; b[k] = [snappedf(q.p.x, 0.1), snappedf(q.p.z, 0.1), q.off, q.held, q.who]
	var go: Array = []; for s: Array in S.stands: if s[1] == "go": go = [s[2], s[3]]
	return {"age": game.link.age(), "open": game._pending.size(), "st": snappedf(S.t, 0.01), "sdist": snappedf(S.dist, 0.01), "tally": game.tally, "go": go, "me": game.link.me, "host": game.link.host, "code": game.link.code, "status": game.link.status, "phase": S.phase, "node": S.run[1] if S.run else -1, "seed": S.run[0] if S.run else 0, "dist": snappedf(game.dist, 0.1), "hull": roundi(S.hull), "coins": S.coins, "boiler": roundi(S.boiler), "guns": S.guns, "cars": S.cars.size(), "holes": S.holes.size(), "fires": S.fires.size(), "shelf": S.shelf.size(), "shots": S.shots, "foes": game.foes.all.filter(func(f: Object) -> bool: return not f.dead).size(), "near": game.foes.all.filter(func(f: Object) -> bool: return not f.dead).slice(0, 1).map(func(f: Object) -> Array: return [f.id, snappedf(f.p.x, 0.1), snappedf(f.p.z, 0.1)]), "players": b, "held": game.me.held, "at": game.me.at, "target": game.me.label(), "page": face.page, "hearts": game.me.hearts, "cogs": game.keep.cogs, "done": game.shells.done, "big": game.link.biggest, "rtt": game.link.peers.values().map(func(p: Dictionary) -> int: return roundi(p.rtt))}
func _info() -> void:
	var o := {}; for k: String in game.heavy: o[k] = snappedf(game.heavy[k], 0.1)
	print("HEAVY worst ms: all ", snappedf(_slow, 0.1), " ", o, "  ", picture.stats() if picture else {}, " fps ", Engine.get_frames_per_second(), " mem ", snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 0.1), " nodes ", int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))); game.heavy.clear(); _slow = 0.0
	if game.state == "play": print("BELIEF ", JSON.stringify(belief()))
# ------------------------------------------------------------------ for the tools
var _said := ""
var _tell := 0.0
func _tell_spots(dt: float) -> void:                            # tools/page.mjs: where the buttons are, as parts of the window, whenever that changes
	_tell -= dt; if _tell > 0.0: return
	_tell = 0.1; var o := {"page": face.page, "state": game.state, "phase": game.S.phase, "word": game.me.label(), "at": game.me.at}; var w := Vector2(get_window().size); var l: Dictionary = face.spots(); for k: String in l: var c: Vector2 = l[k].get_center() / w; o[k] = [snappedf(c.x, 0.001), snappedf(c.y, 0.001)]
	var s := JSON.stringify(o); if s != _said: _said = s; print("SPOTS ", s)
func _shot(p: String, quit_ := false) -> void:
	if picture: await RenderingServer.frame_post_draw; picture.picture().save_png(p); print("SHOT ", p, " ", picture.stats())
	if quit_: get_tree().quit()
var _pics := 0
var _pic_at := 0.0
func _film(_dt: float) -> void:                                  # film=/x- every=0.1 from=3 n=12
	if _t < float(args.get("from", "0")) or game.time < _pic_at: return
	_pic_at = game.time + float(args.get("every", "1")); _pics += 1; if _pics > int(args.get("n", "9999")): args.erase("film"); return
	await RenderingServer.frame_post_draw; picture.picture().save_jpg("%s%04d.jpg" % [args.film, _pics], 0.88)
var _todo: PackedStringArray = []
var _busy := 0.0
func _walk(dt: float) -> void:                                   # do="to gun0; act; drag 90 0.3; shot /x.png; look"   see tools/walk.sh
	if game.state != "play" or game.link.status != "in": return
	if _todo.is_empty() and not args.has("doing"): args.doing = "1"; _todo = str(args["do"]).split(";", false)
	_busy -= dt; var me: RefCounted = game.me; if _busy > 0.0: if not (me.goal == null and _going): return
	var inp: Node = game.input; if _holding: _holding = false; inp.release("act")
	inp.release("swing"); _going = false; if _todo.is_empty(): return
	var q := _todo[0].strip_edges().split(" ", false); _todo.remove_at(0); var a := func(i: int, or_: float) -> float: return float(q[i]) if q.size() > i else or_; _busy = 0.0
	match q[0]:
		"to":                                                  # gun0 bin special1 firebox coal tail x,z hole
			var p: Vector3 = me.p; if q[1].begins_with("gun"): p = game.gun_p(int(q[1].right(1)))
			elif q[1].contains(","): p = Vector3(float(q[1].get_slice(",", 0)), 1.2, float(q[1].get_slice(",", 1)))
			elif q[1] == "hole" and game.S.holes: p = Vector3(game.S.holes[0][1], 1.2, game.S.holes[0][2])
			elif game.deck.mounts.has(q[1]): p = game.deck.mounts[q[1]].p
			elif game.deck.place(q[1]): p = game.deck.place(q[1]).p
			p = game.deck.walk(p, 0.5); me.goal = p; _going = true; _busy = 6.0
		"stand": me.p = Vector3(float(q[1].get_slice(",", 0)), 1.2, float(q[1].get_slice(",", 1)))
		"act": inp.press("act"); _holding = true; _busy = a.call(1, 0.06)
		"aim": inp.press("act"); inp.drag = Vector2(cos(deg_to_rad(a.call(1, 0.0))), sin(deg_to_rad(a.call(1, 0.0)))) * 70.0; inp.dragged = true; _holding = true; _busy = a.call(2, 0.3)      # degrees: 0 to the nose, 90 towards the eye
		"swing": inp.press("swing"); _busy = 0.05
		"wait": _busy = a.call(1, 1.0)
		"foe": for i in int(a.call(3, 1)): game.foes.spawn(q[1], q[2])
		"dummy":                                               # dummy <kind> x z: one that stands there and does nothing, and nobody else comes
			game.host.quiet = true; game.host.god = true; for f: Object in game.foes.all: f.dead = true
			var f: Object = game.foes.spawn(q[1], "l" if float(q[3]) < 0.0 else "r"); f.p = Vector3(float(q[2]), 0, float(q[3])); f.dummy = true
		"hold": me.held = [data.no("ammo", q[1])]
		"fill": for g: Array in game.S.guns: g[2] = [[data.no("ammo", q[1]), 3], [data.no("ammo", q[1]), 3]]
		"vote": var l := Run.ways(data, game.S.run); game.ask("vote", [0, l[mini(int(a.call(1, 0)), l.size() - 1)]])
		"tap": await get_tree().process_frame; await get_tree().process_frame; if not face.press(q[1]): print("NO BUTTON ", q[1], " of ", face.spots().keys())
		"x":
			var s := " ".join(q.slice(1)); var e := Expression.new(); var r: Variant = null; if e.parse(s, ["S", "me", "foes", "host"]) == OK: r = e.execute([game.S, me, game.foes, game.host], game)
			print("X ", s, " = ", r if not e.has_execute_failed() else "FAILED " + e.get_error_text())
		"film": args.film = q[1]; args.every = q[2] if q.size() > 2 else "0"; args.n = str(_pics + int(a.call(3, 999))); _pic_at = 0.0      # film <path-> <s between> <how many>, while the next orders run
		"say": print("SAY ", " ".join(q.slice(1)))
		"cut": args.erase("film")
		"costs": _costs()
		"look": print("LOOK ", JSON.stringify(belief()))
		"shot": await _shot(q[1])
		"quit": get_tree().quit()
var _holding := false
var _going := false
func _costs() -> void:                                           # what is drawn now, by mesh: triangles in thousands
	var o := []; for n: Node in picture.world.get_children(): if n is MultiMeshInstance3D and n.visible: var m: MultiMesh = n.multimesh; var c: int = m.visible_instance_count if m.visible_instance_count >= 0 else m.instance_count; if c > 0: var ix: int = m.mesh.surface_get_array_index_len(0) if m.mesh is ArrayMesh else 6; o.append([snappedf(ix * c / 3000.0, 0.1), c, n.layers])
	o.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); print("COSTS ", o.slice(0, 16), " of ", o.size(), " ", picture.stats())
