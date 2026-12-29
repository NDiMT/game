extends "res://tests/story_test.gd"
## Can a player walk to it?  tools/gd.sh 58 -s tests/reach_test.gd     from where he comes in, in graveyard, town and nave, to every thing and chest that story/places.json puts there (with the key of his own house). Prints OK or FAIL for each.
const AT := {"graveyard": "graveside", "town": "gate", "nave": "front_door"}
func _all() -> void:
	Book.on = false; Save.on = false; look = Parts.Look.new(); root.add_child(look); input = Input_.new(); input.look = look; root.add_child(input); input.set_process(false); input.set_process_input(false); seed(5)
	for here: String in AT:
		make(); play.new_game({"name": "Agnes", "body": "woman", "class": "knight"}, "graveyard.graveside"); play.tale.run(["quest:main=2", "give:house_key"]); play.go(here + "." + AT[here]) if here != "graveyard" else play.go("graveyard.gate"); run_(1.0); for i in 40: if play.here != here or not play.place.at(str(Story.place(here).things[0].at)).is_finite(): OS.delay_msec(50); run_(0.25)
		_from = play.me.p
		var seen := {}; var d: Dictionary = Story.place(here)
		for l: String in ["things", "chests", "scraps", "people"]:
			for q: Variant in d.get(l, []): if q is Dictionary and str(q.get("at", "")) != "" and not str(q.at).contains(".") : seen[str(q.at)] = "%s %s" % [l, q.get("id", q.get("who", ""))]
		for s: String in seen: _reach(here, s, seen[s])
	_first_look(); _thumb(); print("REACH bad ", bad); quit(bad)
var _from := Vector3.ZERO
func _reach(here: String, s: String, what: String) -> void:
	var from := _from; var to: Vector3 = play.place.at(s)
	if not to.is_finite(): ok("%s: %s stands somewhere" % [here, what], false, s); return
	play.monsters.clear(); play.me.p = from; play.me.life = 9999.0; var last := from; var still := 0.0; var l := 99.0; var t := 0.0
	while t < 60.0 and still < 5.0:
		var d: Vector3 = to - play.me.p; l = Vector2(d.x, d.z).length()
		if l < 1.9 and absf(d.y) < 1.6: break
		var w: Vector3 = play.nav.toward(play.me.p, to, 0.4); var g: Vector3 = w - play.me.p
		if Vector2(g.x, g.z).length() < 0.05: g = d
		play.me.yaw = atan2(-g.x, -g.z); input.move = Vector2(0, 1); run_(0.1); t += 0.1
		if still > 0.6: input.move = Vector2(-1 if int(t) % 8 < 4 else 1, -0.4); run_(0.7); t += 0.7      # somebody sits in the way: round him
		if play.here != here: break
		if play.me.p.distance_to(last) > 0.4: last = play.me.p; still = 0.0
		else: still += 0.1
	input.move = Vector2.ZERO; ok("%s: %s" % [here, what], l < 1.9 and play.here == here, "%s at %s, stands at %s, %.1f m short, way %s" % [s, to, play.me.p, l, play.nav.reach(play.me.p, to)])
class Thumb extends Input_:                                     # a finger on a glass of 422 x 195
	func _at(p: Vector2) -> Vector2: return p
	func _art() -> Vector2: return Vector2(422, 195)
	func place(_n: String) -> Vector2: return Vector2(-99, -99)
	func radius(_n: String) -> float: return 0.0
	func reach() -> float: return 26.0
func _thumb() -> void:                                          # put down a moment before the talk is over: the game forgets it, but as soon as it moves he walks
	var h := Thumb.new(); h.on = true; h.look = look; var e := InputEventScreenTouch.new(); e.index = 1; e.position = Vector2(60, 120); e.pressed = true; h._input(e); h.clear()
	for i in 12: var d := InputEventScreenDrag.new(); d.index = 1; d.position = Vector2(60, 120 - i * 3); h._input(d)
	ok("a thumb that lay there before the talk was over still walks", h.move.y > 0.8, str(h.move))
	h.clear(); var d := InputEventScreenDrag.new(); d.index = 1; d.position = Vector2(61, 87); h._input(d); ok("a thumb held forward through a door goes on walking behind it", h.move.y > 0.8, str(h.move))
	e = InputEventScreenTouch.new(); e.index = 1; e.position = d.position; h.clear(); h._input(e); h._input(d); ok("lifted meanwhile: he stands", h.move.length() < 0.1, str(h.move)); h.free()
func _first_look() -> void:                                     # through the gate at a slant: the first thing he sees is the town, not its wall
	make(); play.new_game({"name": "Agnes", "body": "woman", "class": "knight"}, "graveyard.graveside"); play.tale.run("quest:main=2"); play.go("graveyard.gate"); run_(1.0); for i in 40: if play.here != "graveyard" or play.phase != "calm": OS.delay_msec(50); run_(0.25)
	var d := Room.door(play.room, play.Place.number("A")); walk_to(by_door("A")); play.me.yaw = Room.yaw_out(d) + 0.7; input.move = Vector2(0.65, 0.75); for i in 400: run_(0.05); if play.here == "town": break
	input.move = Vector2.ZERO; run_(1.6); var in_: float = Room.yaw_out(Room.door(play.room, play.Place.number("I"))) + PI
	ok("the first look into the town goes up the lane", play.here == "town" and absf(angle_difference(play.me.yaw, in_)) < 0.12 and absf(play.me.p.x - Room.door(play.room, play.Place.number("I")).x) < 0.2, "%s, %.2f off, stands at %s" % [play.here, angle_difference(play.me.yaw, in_), play.me.p])
	for k in 7:                                                  # straight on from any place in the gateway: nothing stands in it
		var x: float = play.Room.door(play.room, play.Place.number("I")).x + (k - 3) * 0.3; play.me.p = Vector3(x, 0, 66.6); play.me.yaw = in_; input.move = Vector2(0, 1); run_(1.6); input.move = Vector2.ZERO
		ok("the gateway is free %.1f m from its middle" % ((k - 3) * 0.3), play.me.p.z < 62.5, str(play.me.p))
