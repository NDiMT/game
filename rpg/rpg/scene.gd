extends RefCounted
## A led scene (story/scenes.json): beat after beat, no picture of its own. rpg/ui/talk.gd draws line and hand, places/<name>.gd  static func see(world, scene, what, beat) -> float  moves what is there and says how many seconds that takes (0: the next beat at once).
##   line who mood    as in rpg/talk.gd          hand {} or {word, how "tap hold drag look walk", times, done 0..1}: what he has to do now          over
signal ended
const Story := preload("res://rpg/story.gd")
var world: Node
var id := ""
var who := ""
var line := ""
var mood := "calm"
var act := ""
var hand := {}
var choices := []
var over := false
var beat := {}
var _l := []
var _i := -1
var _wait := 0.0
var _n := 0
var _from := []                                                 # [place, yaw, pitch] when a beat of the hand began

func _init(world_: Node, id_: String) -> void:
	world = world_; id = id_; var d := Story.scene(id); _l = d.get("beats", []); next()
func next() -> void:
	line = ""; hand = {}; _wait = 0.0
	while not over:
		_i += 1; if _i >= _l.size(): over = true; ended.emit(); return
		beat = _l[_i]; if not world.tale.test(beat.get("if", "")): continue
		var took: float = world.see(id, str(beat.see), _i) if beat.has("see") else 0.0
		if beat.has("do"): world.tale.run(beat.do)
		if beat.has("say"): var l := Story.lines(beat.say); line = world.tale.text(str(l[0])) if l else ""; who = str(beat.get("who", "none")); mood = str(beat.get("mood", "calm")); act = str(beat.get("act", "")); world.spoke.emit(who, line); return
		if beat.has("hand") or beat.has("word") and beat.has("how"): hand = {"word": str(beat.get("word", "Go on")), "how": str(beat.get("how", "tap")), "times": maxi(1, int(beat.get("times", 1))), "done": 0.0}; _n = 0; _from = [world.me.p, world.me.yaw, world.me.pitch]; return
		if beat.has("talk"): world.speak_id(str(beat.talk), str(beat.get("who", ""))); return
		if beat.has("wait") or took > 0.0: _wait = maxf(0.01, took + float(beat.get("wait", 0.0))); return
func tap() -> void: if line != "": next()                          # the next line
func pick(_k: int) -> void: pass
func once() -> void:                                               # the button was tapped, or pulled far enough
	if hand.is_empty(): return
	_n += 1; hand.done = float(_n) / hand.times; if _n >= hand.times: next()
func press(dt: float) -> void: if hand: hand.done = minf(1.0, hand.done + dt / (0.9 * hand.times)); if hand.done >= 1.0: next()      # held down
func tick(dt: float) -> void:
	if over: return
	if _wait > 0.0:
		_wait -= dt; if _wait <= 0.0: next()
	elif beat.has("talk") and line == "" and hand.is_empty() and world.talk == null: next()
	elif hand and hand.how in ["look", "walk"]:                      # done with the thumbs themselves
		hand.done = minf(1.0, (absf(angle_difference(_from[1], world.me.yaw)) + absf(world.me.pitch - _from[2])) / 0.9 if hand.how == "look" else world.me.p.distance_to(_from[0]) / (2.0 * hand.times))
		if hand.done >= 1.0: next()
func still() -> bool: return hand.is_empty() or hand.how in ["tap", "hold", "drag"]      # his feet stand still
func leave() -> void: if not over: over = true; ended.emit()
