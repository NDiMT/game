extends "res://main.gd"
## The real game led by words, with pictures: STEP=20 tools/shot.sh tools/walk.tscn 844x390 dpr=1 tier=high at=town.gate out=/tmp/x- "go=speak josse; tap; shot talk; pick 1; tap 2; walk well; look big_door; use; shot door; page book; shot book"
## Words: wait s · shot name (out + name + .png) · speak who · talk id · tap [n] · pick n · hand (does what a scene asks) · at spot (stands there) · walk spot · look spot|degrees [up] · use · do effect · go place.spot · scene id · page pause|book|set|"" · key name · fight s (strikes at what is near) · die · save · again (reads the save) · say (prints where he is)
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
	func drive(i: Node, _dt: float) -> void: i.move = Vector2(0, 1) if go else Vector2.ZERO; i.attack = strike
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
	if play == null or play.room.is_empty() or _t < 1.0: return
	input.bot = _legs; _hold -= dt; _late += dt; if _hold > 0.0 or not play._cut.is_empty() or not play._through.is_empty(): return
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
			await RenderingServer.frame_post_draw
			look.picture().save_png(str(args.get("out", "/tmp/walk-")) + a + ".png")
		"speak": play.speak(a)
		"talk": play.speak_id(a)
		"tap": for i in maxi(1, int(a)): var s: RefCounted = play.talk if play.talk else play.scene; if s: s.tap()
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
