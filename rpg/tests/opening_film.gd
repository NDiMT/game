extends "res://main.gd"
## The first minutes as somebody plays them who reads: a picture every so many seconds.   STEP=12 tools/shot.sh tests/opening_film.tscn 844x390 dpr=1 touch=1 out=/tmp/x- every=5 upto=360   from=<s> begins to take them there   book=1 with the book   stop=<scene beat> ends there   go=<effects at the beginning>
##   whole=1 plays on to the gate; whole=all right through town and nave to the card "To be continued": WHOLE lines say when what happened, with how much life. at=<place.spot> do=<effects> begins there; sides=estate,nails does those first; basher=1 only strikes, skill=0.85 is what game/bot.gd fights with otherwise
var _next := 0.0
var _n := 0
var _read := 0.0
var _was := ""
var _clock := 0.0
var _pull := 0.0
class Legs extends RefCounted:
	var go := false; var strike := false
	func drive(i: Node, _dt: float) -> void: i.move = Vector2(0, 1) if go else Vector2.ZERO; i.call("press" if strike else "release", "attack")
var _legs := Legs.new()
func _ready() -> void:
	super(); Save.on = false; if args.has("touch"): input.touch = true
	_next = float(args.get("from", "0"))
func _process(dt: float) -> void:
	RenderingServer.render_loop_enabled = _clock < 1.5 or _clock >= _next - 0.31 or _warms()      # a door opens only when what lies behind it was drawn once
	if not _still: super(dt)
	_clock += dt
	if play == null:
		if menu and menu.has_signal("chosen") and _clock > 0.5: _clock = 0.0; menu.chosen.emit("new")
		elif menu and menu.has_signal("done") and args.has("book"): _book()
		elif menu and menu.has_signal("done") and not args.has("book"): menu.done.emit({"name": args.get("name", "Ansel"), "body": args.get("body", "man"), "class": args.get("cls", "knight"), "origin": "river", "age": "grown"})
	elif not play.room.is_empty(): input.bot = _fighter if _fighter and play.phase == "fight" and args.get("whole") == "all" and not play.quiet() else _legs; _sky(dt); _play(dt); _whole(dt)
	if _clock >= _next and play:
		_next += float(args.get("every", "5")); await RenderingServer.frame_post_draw; look.picture().save_png("%s%03d.png" % [args.get("out", "/tmp/film-"), _n]); _n += 1
		var s: RefCounted = play.scene if play else null; print("FILM ", _n - 1, " ", snappedf(_clock, 0.1), " ", ("%s %d" % [s.id, s._i]) if s else "", " ", play.talk.line if play and play.talk else s.line if s else "")
	if _clock > float(args.get("upto", "120")): print("FILM done, worst preparing ", play.worst if play else 0.0); get_tree().quit(); set_process(false)
func _play(dt: float) -> void:                                     # reads, taps, holds, looks up; never walks
	var s: RefCounted = play.talk if play.talk else play.scene; if s == null: return
	var l: String = s.line; if l != _was: _was = l; _read = 0.0
	_read += dt; var slow := float(args.get("slow", "1"))
	if s.choices or l != "":
		if _read > (1.1 + 0.055 * l.length()) * slow:
			_read = 0.0
			if s.choices: s.pick(_least(s))
			else: s.tap()
	elif "hand" in s and s.hand:
		_pull += dt
		match s.hand.how:
			"tap":
				if _pull > 1.1 * slow: _pull = 0.0; s.once()
			"hold": s.press(dt)
			"look": play.me.pitch = minf(1.0, play.me.pitch + dt * 0.5)
			"drag":
				if _pull > 2.5 * slow: _pull = 0.0; s.once()
var _still := false
func _warms() -> bool:                                             # doors wait for programs that a machine without a GPU makes for minutes: not in a film
	if play != null and _clock > 1.5: load("res://dark/warm.gd").now = null
	return false
func hold(still: bool) -> void: _still = still; sound.still = still
var _pick := 0.0
var _begun := false
func _sky(dt: float) -> void:                                      # sky=1 begins with LOOK UP; then somebody who takes a star after a while.  page=<how many lit>: only the page, as one opens it later
	if args.has("sky") and not _begun and (play.scene or args.has("at")):
		_begun = true; play.rules.stars = int(args.get("stars", "1")); _clock = 0.0; _next = float(args.get("from", "0"))
		if play.scene: play.scene.leave(); play.scene = null; play.tale.run("quest:main=1"); play.me.p = play.place.at("rest") + Vector3(3, 0, 0); play.me.yaw = 0.4
		for i in int(args.get("page", "0")): play.rules.lit[load("res://rules/stars.gd").all()[(i * 10) % 72].id] = 1
		if args.has("page"): load("res://rpg/ui/sky.gd").open(play)
		else: play.play_scene("look_up")
	var s: Control = load("res://rpg/ui/sky.gd").one; if not is_instance_valid(s) or not s.asked and not args.has("page"): return
	_pick += dt; if args.has("shut") and _clock > float(args.shut): s.close(); return
	if _pick > 2.5 and s.sel == "" and not s._down_ and s._thread < 0.0: _pick = 0.0; s.pick(str(args.get("star", load("res://rules/stars.gd").all().filter(func(q: Dictionary) -> bool: return play.rules.why_not(q.id) == "")[0].id)))
	elif _pick > 4.0 and s.sel != "" and s._thread < 0.0 and not args.has("page"): _pick = -99.0; s.light()
var _steps: Array = []
var _left := -1.0
var _shots := 0
func _book() -> void:                                              # book=<s between>,row:face,skin3,blot   what a finger touches in the book, a picture after each; then the film goes on
	if _left < 0.0: _steps = Array(str(args.book).split(",")); _left = float(_steps.pop_front()); _clock = 0.0; _next = 1e9
	RenderingServer.render_loop_enabled = _clock > _left - 0.31
	if _clock < _left: return
	_clock = 0.0; await RenderingServer.frame_post_draw; look.picture().save_png("%sb%03d.png" % [args.get("out", "/tmp/film-"), _shots]); _shots += 1; print("BOOK ", _shots - 1, " ", menu.made if menu and menu.get("made") is Dictionary else {})
	if _steps.is_empty():
		if args.has("only"): get_tree().quit(); set_process(false)
		_next = 0.0; return
	var w: String = _steps.pop_front(); if w == "" or menu == null: return
	for s: Array in menu._spots: if s[0] == w: s[2].call(); return
	print("BOOK there is no ", w, " but ", menu._spots.map(func(s: Array) -> String: return s[0]))
var _swing := 0.0
var _told := ""
func _whole(dt: float) -> void:                                    # whole=1: walks too, from the grave to the gate: Nettie, Gaffer Lunt, the first star, the two late risers
	if not args.has("whole"): return
	if args.has("after") and not _begun and play.scene: _begun = true; play.scene.leave(); play.scene = null; play.tale.run("quest:main=1"); play._stand_at("graveside"); return
	_legs.go = false; _legs.strike = false
	if args.whole == "all": _on(dt); return
	if play.talk or play.scene or play.reading != "": return
	var foe: Node = null; var far := 14.0
	for m: Node in play.monsters.values() if play.monsters is Dictionary else play.monsters:
		if is_instance_valid(m) and m.hp > 0.0 and play.tale.test("flag:heard_heart") and m.p.distance_to(play.me.p) < far: foe = m; far = m.p.distance_to(play.me.p)
	var to: Vector3 = foe.p if foe else play.people.nettie.p if not play.tale.test("flag:star_lesson") else play.place.at("gate")
	var w := "foe" if foe else "nettie" if not play.tale.test("flag:star_lesson") else "gate"
	if w != _told: _told = w; print("WHOLE ", snappedf(_clock, 0.1), " s: to ", w)
	var d: Vector3 = to - play.me.p; var l := Vector2(d.x, d.z).length()
	play.me.yaw = lerp_angle(play.me.yaw, atan2(-d.x, -d.z), minf(1.0, dt * 5.0)); play.me.pitch = lerpf(play.me.pitch, -0.12 if foe else 0.0, dt * 3.0)
	_legs.go = l > (1.7 if foe else 1.9); _swing += dt
	if foe and l < 2.4: _legs.strike = fmod(_swing, 0.9) < 0.12
	if w == "nettie" and l < 2.1: play.speak("nettie")
	if w == "gate" and l < 2.2: print("WHOLE ", snappedf(_clock, 0.1), " s: at the gate, life ", play.me.life); args["upto"] = "0"
var _chose := {}
func _least(s: RefCounted) -> int:                                 # what he has not said yet, from the top
	var best := 0; var n := 99
	for i in s.choices.size(): var k := str(s.choices[i]); if _chose.get(k, 0) < n: n = _chose.get(k, 0); best = i
	_chose[str(s.choices[best])] = n + 1; return best
var _log := {}
func _tell(k: String, t: String) -> void:
	if _log.get(k) == t: return
	_log[k] = t; print("WHOLE %5.1f s  life %3d  %s: %s" % [_clock, play.me.life, k, t])
var _done_ := {}
var _still_t := 0.0
var _was_p := Vector3.ZERO
var _stucks := 0
var _fighter: RefCounted
var _down_t := 0.0
var _falls := 0
var _paper := 0.0
func _on(dt: float) -> void:
	_tell("place", play.here); _tell("task", str(play.task.get("words", "-"))); _tell("scene", play.scene.id if play.scene else "-"); _tell("talk", str(play.talk.id) if play.talk and "id" in play.talk else "yes" if play.talk else "-"); _tell("phase", str(play.phase))
	_legs.go = false; _legs.strike = false; _swing += dt; var over: Control = hud.over
	if args.has("sides") and play.here != "nave":                         # sides=estate,nails: those first, the great one after them
		var l: Array = Array(str(args.sides).trim_suffix("!").split(",")).filter(func(q: String) -> bool: return play.tale.stage(q) < play.tale.DONE); var w: String = l[0] if l else "main"
		if play.tale.watch() != w: play.watch(w); print("WHOLE %5.1f s  follows %s" % [_clock, w])
		if l.is_empty() and str(args.sides).ends_with("!"): args["upto"] = str(_clock + 2.0)
	if _fighter == null and not args.has("basher"): _fighter = load("res://game/bot.gd").new(play, {"skill": float(args.get("skill", "0.85")), "loot": true, "seed": int(args.get("seed", "5"))})
	if over and over.mode == "end": _down_t += dt; if _down_t > 3.5: _down_t = 0.0; _falls += 1; _fighter = null; print("WHOLE %5.1f s  gets up again, fall %d" % [_clock, _falls]); input.clear(); wake()
	if play == null or not play.me.alive(): return
	if input.bot == _fighter and _fighter: _still_t = 0.0; return
	if over and over.mode in ["shop", "bag", "journal"]: _paper += dt; if _paper > 6.0: _paper = 0.0; over.show_page("")
	if over and over.mode != "": _tell("page", over.mode)
	if over and over.mode == "part" and not _log.has("end"): _log.end = "1"; print("WHOLE %5.1f s  the end, life %d, level %d, minutes of the tale %.1f, picture %d" % [_clock, play.me.life, play.rules.level, play.tale.seconds / 60.0, _n]); args["upto"] = str(_clock + 4.0)
	if play.reading != "" and not play.talk and not play.scene and hud.cards.page:      # he reads a paper for a while and folds it
		_paper += dt; if _paper > 4.0: _paper = 0.0; hud.cards._shut_page()
	if play.talk or play.scene or play.reading != "" or play.quiet(): _still_t = 0.0; return
	var foe: Node = null; var far := 11.0
	for m: Node in play.monsters.values():
		var d: float = m.p.distance_to(play.me.p) if m.hp > 0.0 else 99.0
		if d < far and not (m.state == "sleep" and play.tale.test("quest:main>=2")) and play.tale.test("flag:heard_heart") and (play.here != "nave" or m.state != "sleep" and m.state != "sit" and d < 7.0 and play.phase == "fight"): foe = m; far = d
	var goal := Vector3.INF; var use := ""
	if foe: goal = foe.p; _tell("fights", str(foe.kind))
	else:
		_tell("fights", "-"); if play.marks: goal = play.marks[0].p; goal.y -= 0.6
		var near := 3.4                                              # what lies about the goal and was not used yet comes first
		if goal.is_finite(): for q: Dictionary in play._offers():
			var k: String = "%s %s %s" % [q.kind, q.id, play.task.get("words", "")]; var l: float = q.p.distance_to(goal) if q.p.is_finite() else 99.0
			if l < near and _done_.get(k, 0) < (4 if q.kind == "person" else 2): near = l; goal = q.p; use = k
	if not goal.is_finite(): _tell("lost", "no goal"); return
	var d: Vector3 = goal - play.me.p; var l := Vector2(d.x, d.z).length(); var way: Vector3 = play.nav.toward(play.me.p, goal, 0.4); var to: Vector3 = way - play.me.p if way.is_finite() and l > (1.2 if use != "" else 2.4) else d
	if use == "" and not foe and l < 3.0:
		for w: Dictionary in play.place.ways.values():               # through a door, not up to it
			if w.letter != "" and Vector2(play._way_at(w).x - goal.x, play._way_at(w).z - goal.z).length() < 0.5: var past: Vector3 = play.Room.from_door(play.Room.door(play.room, play.Place.number(w.letter)), Vector3(0, 0, 2.5 if l < 1.2 else 0.0)); to = Vector3(past.x - play.me.p.x, 0, past.z - play.me.p.z); l = 3.0
	var sill: int = play.Room.passage_at(play.room, play.me.p.x, play.me.p.z)
	if sill >= 0 and l > 3.0 or sill >= 0 and use != "": var in_: Vector3 = play.Room.from_door(play.Room.door(play.room, sill), Vector3(0, 0, -1.6)); to = Vector3(in_.x - play.me.p.x, 0, in_.z - play.me.p.z)      # the paths begin behind the sill
	var shoots: bool = str(args.get("cls", "knight")) in ["mage", "ranger"]; var hits := 7.0 if shoots else 2.3
	if foe and l < hits: to = d
	play.me.yaw = lerp_angle(play.me.yaw, atan2(-to.x, -to.z), minf(1.0, dt * 6.0)); play.me.pitch = lerpf(play.me.pitch, atan2(foe.p.y + 1.1 - play.me.p.y - 1.6, maxf(l, 0.5)) if foe else 0.0, minf(1.0, dt * 5.0))
	_legs.go = l > (hits - 0.6 if foe else 1.3 if use != "" else 0.15); if foe and l < hits: _legs.strike = fmod(_swing, 0.9) < 0.12
	if not foe and use != "" and l < 2.0 and play.usable() != "" and play.usable() != "loot" and play.now() >= play._use_again: _done_[use] = _done_.get(use, 0) + 1; print("WHOLE %5.1f s  uses %s (%s)" % [_clock, use, play.near.get("id", "")]); play.use(); return
	if args.has("where") and fmod(_clock, 1.0) < dt: print("AT %.1f %s goal %s to %s use %s l %.2f door %s" % [_clock, play.me.p, goal, to, use, l, play.Room.to_door(play.room.doors[1], play.me.p)])
	if play.me.p.distance_to(_was_p) > 0.5: _was_p = play.me.p; _still_t = 0.0
	else: _still_t += dt
	if _still_t > 6.0 and not foe: _still_t = 0.0; print("WHOLE %5.1f s  STUCK at %s, goal %s, use %s, usable %s, near %s" % [_clock, play.me.p, goal, use, play.usable(), play.near.get("id", "")]); play.me.yaw += 1.5; _stucks += 1; if _stucks > 8: args["upto"] = "0"
