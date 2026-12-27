extends RefCounted
## The first run: one short line at a time, about what one is just about to do, gone for good once it is done. next(hud) gives [words, sign] or [].
const Set := preload("res://dark/ui/set.gd")
var play: Node
var turned := 0.0
var walked := 0.0
var _yaw := 0.0
var _p := Vector3.ZERO
var _hp := -1.0
var now := ""
func setup(play_: Node) -> void:
	play = play_
	play.feel.connect(func(k: String, _s: float) -> void:
		if k in ["hit", "kill"]: _done("hit")
		if k == "hurt" and not Set.taught("dodge"): _sore = 6.0)
	play.entered.connect(func() -> void: if play.step() > 0: _done("door"))
	play.news.connect(func(k: String, a: Array) -> void: _done("skull" if k == "grab" else "call" if k == "ping" and a else ""))
var _sore := 0.0
func _done(k: String) -> void: if k != "": Set.teach(k)
func next(dt: float) -> Array:
	var me: Node = play.me; var input: Node = play.input; var thumb: bool = input.touch or (OS.has_feature("web") and DisplayServer.is_touchscreen_available()); _sore = maxf(0.0, _sore - dt); now = ""
	if input.bot or play.phase in ["over", "won"]: return []
	if _p != Vector3.ZERO: walked += minf(0.3, me.p.distance_to(_p)); turned += minf(0.3, absf(angle_difference(_yaw, me.yaw)))
	_p = me.p; _yaw = me.yaw
	if turned > 0.7: _done("look")
	if walked > 3.0: _done("walk")
	if me.dodging(): _done("dodge")
	var blocks: bool = play.cls == "knight" and me.arts and not me.kit.has("secondsword"); if blocks: _shield(me)
	if me.arts and (me.arts.cool.skill1 > 0.0 or me.arts.cool.skill2 > 0.0): _done("skill")
	var hand := ["left", "right"] if not input.left else ["right", "left"]
	if me.alive():
		if not Set.taught("look"): return _say("look", "Drag on the %s to look around" % hand[1] if thumb else "Click, then look around with the mouse")
		if not Set.taught("walk"): return _say("walk", "The %s thumb walks" % hand[0] if thumb else "W A S D to walk")
		if blocks and (play.phase == "fight" and Set.taught("hit") or play.straw and play.straw.p.distance_to(me.p) < 4.0): var l := _lesson(me, thumb); if l: return l
		if play.phase == "fight":
			if not Set.taught("hit"): return _say("hit", "Hold the big one to keep hitting" if thumb else "Hold the left button to keep hitting")
			if _sore > 0.0 and not Set.taught("dodge"): return _say("dodge", "That hurt. Dodge with the boot" if thumb else "That hurt. Space to dodge")
			if not Set.taught("skill") and play.since > 7.0: return _say("skill", "The small ones are your tricks. Use them" if thumb else "1 and 2 are your tricks. Use them")
		if play.phase == "clear":
			if play._near_skull() != "" and not Set.taught("skull"): return _say("skull", "Pick him up. He grows back after the fight")
			if play.step() == 0 and not Set.taught("door") and play.since > 2.0: return _say("door", "Pick a door. The board says what waits")
			if play.link.seats.size() > 1 and not Set.taught("call") and play.step() > 1: return _say("call", "Hold the hand to call the others" if thumb else "Hold E to call the others")
	return []
var _full := 0                                                   # notches there were a moment ago
var _parried := 0
func _shield(me: Node) -> void:                                   # what he has understood: seen from what he does
	var a: RefCounted = me.arts
	if a.up and a.notches > 0: _done("shield")
	if not a.up and _full >= 2 and a.notches < _full and a.cool.skill1 > 0.0: _done("letgo")
	if a.parried > _parried: _done("parry")
	_full = a.notches; _parried = a.parried
func _lesson(me: Node, thumb: bool) -> Array:                       # one thing at a time: hold it, let go, and only then in time
	var a: RefCounted = me.arts; var foe: bool = a.coming() < 2.0
	if not Set.taught("shield") and not a.up and (foe or play.phase == "fight" and play.since > 2.0): return _say("shield", "Hold the shield. It stops everything in front" if thumb else "Hold 1. The shield stops everything in front")
	if not Set.taught("shield") and a.up: return _say("shield", "Keep holding. Every blow lights a notch")
	if not Set.taught("letgo") and a.up: return _say("letgo", "Now let go" if a.notches >= 3 else "Take another blow")
	if Set.taught("letgo") and not Set.taught("parry") and not a.up and foe: return _say("parry", "Raise it just before the blow lands")
	return []
func _say(k: String, t: String) -> Array: now = k; return [t, k]
