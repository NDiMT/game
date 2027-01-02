extends "res://main.gd"
## The real game led by words, with pictures: STEP=20 tools/shot.sh tools/walk.tscn 844x390 dpr=1 tier=high at=town.gate out=/tmp/x- "go=speak josse; tap; shot talk; pick 1; tap 2; walk well; look big_door; use; shot door; page book; shot book"
## Without at= it begins at the title: new · old · write (the book is done)
## Words: wait s · shot name (out + name + .png) · film name n s (n pictures s apart on one sheet .jpg) · send who [pace] (leaves by the way the story wants) · step who spot [pace] · follow who · hear s (what sounds meanwhile) · speak who · talk id · tap [n] · pick n · leave (ends a talk) · hand (does what a scene asks) · at spot (stands there) · walk spot · look spot|degrees [up] · use · do effect · go place.spot · scene id · page pause|book|set|"" · key name · fight s (strikes at what is near) · die · save · again (reads the save) · say (prints where he is)
## Drawn only for the pictures asked for, so waiting and walking cost next to nothing; draw=1 draws all (to see what is shown for the first time)
## STEP: pictures a second of the game's own time, so that it runs the same on a slow machine. touch=1 in the arguments shows the thumbs.
var _list := []
var _hold := 0.0
var _goal := Vector3.INF
var _to := ""
var _late := 0.0
var _near := 0.5
class Legs extends RefCounted:                                   # instead of thumbs and keys
	var go := false
	var strike := false
	func drive(i: Node, _dt: float) -> void:
		i.move = Vector2(0, 1) if go else Vector2.ZERO
		if strike != i.attack: i.call("press" if strike else "release", "attack")
var _legs := Legs.new()
func _ready() -> void:
	super(); Save.on = false; if args.has("touch"): input.touch = true
	for s: String in str(args.get("go", "")).split(";", false): _list.append(s.strip_edges())
	args["wait"] = "9999"
func _find(s: String) -> Vector3:
	if play.people.has(s): return play.people[s].p
	var p: Vector3 = play.place.at(s); if p.is_finite(): return p
	for w: Dictionary in play.place.ways.values(): if w.id == s: return play._way_at(w)
	print("WALK there is no ", s, " in ", play.here); return Vector3.INF
var _still := false
func hold(still: bool) -> void: _still = still; sound.still = still      # the pause stops the world, not the one who takes the pictures
func _process(dt: float) -> void:
	if not _still: super(dt)
	if _t < 1.0 or play and play.room.is_empty(): return
	if play == null:                                              # the title and the book: new, old, write (the book is done with what it says), wait, shot, film
		_hold -= dt; if _hold > 0.0 or _list.is_empty() or menu == null: return
		var w: PackedStringArray = str(_list[0]).split(" ", false)
		if w[0] in ["new", "old"]: _list.pop_front(); _hold = 0.3; menu.chosen.emit(w[0]); return
		if w[0] == "write": _list.pop_front(); _hold = 0.3; menu.done.emit({"name": "Ansel", "body": "man", "class": str(args.get("cls", "knight")), "origin": ""}); return
		if not w[0] in ["wait", "shot", "film", "hud"]: return
	if _t < 1.5: RenderingServer.render_loop_enabled = args.has("draw")
	if play: input.bot = _legs; _hold -= dt
	_late += dt; if _hold > 0.0 or play and (not play._cut.is_empty() or not play._through.is_empty()): return
	if _goal.is_finite():
		var d: Vector3 = _goal - play.me.p; var far := Vector2(d.x, d.z).length()
		if far > _near and _late < 14.0: play.me.yaw = atan2(-d.x, -d.z); _legs.go = true; return
		if far > _near: print("WALK does not get to it, stands at ", play.me.p)
		_goal = Vector3.INF; _legs.go = false
	if _list.is_empty(): print("WALK done, worst preparing ", snappedf(play.worst, 0.1), " ms"); get_tree().quit(); set_process(false); return
	var q: PackedStringArray = str(_list.pop_front()).split(" ", false); var a: String = q[1] if q.size() > 1 else ""; _late = 0.0; _hold = 0.3
	match q[0]:
		"wait": _hold = float(a)
		"shot":
			RenderingServer.render_loop_enabled = true; for i in 3: await RenderingServer.frame_post_draw
			look.picture().save_png(str(args.get("out", "/tmp/walk-")) + a + ".png"); RenderingServer.render_loop_enabled = args.has("draw")
		"film":                                                        # film <name> <how many> <s between>: one sheet, three beside each other
			var n := int(q[2]) if q.size() > 2 else 9; var gap := float(q[3]) if q.size() > 3 else 1.0; _hold = 9999.0; var l: Array[Image] = []; var now := 0.0; var next := 0.0      # its own clock: a page stops the clock of the game
			while l.size() < n:                                          # drawn only when a picture is due: a minute of play in seconds
				RenderingServer.render_loop_enabled = now >= next - 0.31
				if now < next: await get_tree().process_frame; now += get_process_delta_time(); continue
				await RenderingServer.frame_post_draw; now += get_process_delta_time(); l.append(look.picture()); next += gap
			RenderingServer.render_loop_enabled = args.has("draw")
			var w := l[0].get_width(); var h := l[0].get_height(); var o := Image.create_empty(w * 3, h * ceili(n / 3.0), false, Image.FORMAT_RGB8)
			for i in n: l[i].convert(Image.FORMAT_RGB8); o.blit_rect(l[i], Rect2i(0, 0, w, h), Vector2i(i % 3 * w, i / 3 * h))
			o.save_jpg(str(args.get("out", "/tmp/walk-")) + a + ".jpg", 0.85); _hold = 0.1
		"hear": _hold = float(a); sound.log_ = []; await get_tree().create_timer(_hold - 0.1).timeout; print("HEAR ", " ".join(sound.log_.map(func(x: Array) -> String: return "%s%.0f" % [x[1], x[2]]))); print("HUM ", play.here, " ", sound._loops.values().map(func(l: Dictionary) -> String: return "%s%.0f" % [l.name, l.db]), sound._music.keys().map(func(n: String) -> String: return "%s%.0f" % [n, sound._fade[n][0]]), " to make ", sound._todo.size(), " monsters ", play.monsters.values().map(func(m: Node) -> String: return m.kind)); sound.log_ = null      # what sounds in these seconds, with dB
		"ahead": _legs.go = true; get_tree().create_timer(float(a)).timeout.connect(func() -> void: _legs.go = false)      # straight on for so long, while the next words already run
		"until":                                                        # until <beat>: taps, answers and pushes through a led scene up to that beat
			if play.scene and not play.scene.over and play.scene._i < int(a):
				if play.talk:
					play.talk.tap()
					if play.talk and play.talk.choices: play.talk.pick(0)
				elif play.scene.hand: play.scene.next()
				else: play.scene.tap()
				_list.push_front(" ".join(q)); _hold = 0.35
		"hud": look.hud.modulate.a = float(a != "0"); if menu: menu.visible = a != "0"                             # hud 0: the picture without letters
		"mem":
			var mb := func(k: int) -> String: return "%.1f" % (Performance.get_monitor(k) / 1048576.0)
			print("MEM textures %s MB, meshes %s MB, memory %s MB, nodes %d" % [mb.call(Performance.RENDER_TEXTURE_MEM_USED), mb.call(Performance.RENDER_BUFFER_MEM_USED), mb.call(Performance.MEMORY_STATIC), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
		"cold": var c: Node = load("res://dark/warm.gd").now; if c: c.queue_free(); load("res://dark/warm.gd").done = true      # no waiting for shaders: doors do not stick
		"warm":
			_hold = 9999.0; RenderingServer.render_loop_enabled = true
			while not load("res://dark/warm.gd").done: await get_tree().process_frame
			_hold = 0.1; RenderingServer.render_loop_enabled = args.has("draw")
		"pieces":                                                       # makes a place as the game does behind his back and tells the ten longest pieces
			var H: GDScript = play.Heavy; H.heavy.clear(); if play._have_.has(a): play._drop_place(play._have_[a]); play._have_.erase(a)
			play._making = ""; play.want(a); var n := 0; var worst := 0
			while play._have_.has(a) and not play._have_[a].done and n < 5000: var u := Time.get_ticks_usec(); play._build(3500); n += 1; worst = maxi(worst, Time.get_ticks_usec() - u)
			var l: Array = H.heavy.duplicate(); l.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0]); print("PIECES %s: %d frames, longest %.1f ms, over 4 ms: %s" % [a, n, worst / 1000.0, " | ".join(l.slice(0, 18).map(func(x: Array) -> String: return "%s %s" % [x[0], str(x[1]).left(26)]))])
		"send": if play.people.has(a): play.people[a].leave("", float(q[2]) if q.size() > 2 else 1.45)
		"step": if play.people.has(a): play.people[a].walk_to(q[2], float(q[3]) if q.size() > 3 else 1.45)
		"follow": if play.people.has(a): play.people[a].follow()
		"speak": play.speak(a)
		"talk": play.speak_id(a)
		"tap": for i in maxi(1, int(a)): var s: RefCounted = play.talk if play.talk else play.scene; if s: s.tap()
		"leave": if play.talk: play.talk.leave()
		"pick": if play.talk: play.talk.pick(int(a))
		"hand": if play.scene and play.scene.hand: play.scene.next()
		"at": play._stand_at(a)
		"walk": _goal = _find(a); _near = 1.7 if play.people.has(a) else 0.5
		"look":
			var p := Vector3.INF if a.is_valid_float() else _find(a); var d: Vector3 = p - play.me.p if p.is_finite() else Vector3.FORWARD
			play.me.yaw = atan2(-d.x, -d.z) if p.is_finite() else -deg_to_rad(float(a)); play.me.pitch = deg_to_rad(float(q[2])) if q.size() > 2 else 0.0
		"use": play._look_for(); play._use_again = 0; play.use()
		"do": play.tale.run(" ".join(q.slice(1)))
		"go": play.go(a)
		"scene": play.play_scene(a)
		"page": hud.over.show_page(a)
		"key":
			for down: bool in [true, false]: var e := InputEventKey.new(); e.keycode = OS.find_keycode_from_string(a); e.physical_keycode = e.keycode; e.pressed = down; Input.parse_input_event(e)
		"fight": _legs.strike = true; _hold = float(a); get_tree().create_timer(float(a) - 0.1).timeout.connect(func() -> void: _legs.strike = false)
		"die": play.me.life = 1.0; play.me.hurt(99.0, play.me.p + Vector3.RIGHT)
		"save": play.save_now()
		"again": wake(); _hold = 2.0
		"say": print("WALK ", play.here, " ", play.me.p, " near ", play.near.get("id", "-"), " ", play.usable(), " task ", play.task.get("words", "-"), " quests ", play.tale.quests)
		_: print("WALK what is ", q[0])
