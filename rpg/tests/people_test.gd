extends "res://tests/story_test.gd"
## People of the RPG: tools/gd.sh 58 -s tests/people_test.gd     they walk, leave by a door, speak one at a time; kneeling, dying, getting up. Prints OK or FAIL for each.
func _all() -> void:
	Book.on = false; Save.on = false; look = Parts.Look.new(); root.add_child(look); input = Input_.new(); input.look = look; root.add_child(input); input.set_process(false); input.set_process_input(false); seed(5)
	make(); play.new_game({"name": "Ansel", "class": "knight"}, "graveyard.graveside"); run_(1.0); play.scene = null; if play.talk: play.speak_id("")
	_walks(); _barks(); _dies(); _sill(); print("PEOPLE bad ", bad); quit(bad)
func _walks() -> void:
	var here_: Array = play.people.values().filter(func(p: Node) -> bool: return p.visible).map(func(p: Node) -> String: return p.who); ok("people stand in the graveyard", here_.size() >= 5, str(here_))
	play.tale.run("quest:main=1"); play._settle(); var least := 9.0; var side := 0.0; var was := {}
	for i in 240:
		run_(0.1); var l: Array = play.people.values().filter(func(p: Node) -> bool: return p.visible)
		for p: Node in l: if was.has(p.who): side = maxf(side, Vector2(was[p.who].x, was[p.who].z).distance_to(Vector2(p.p.x, p.p.z)))
		for p: Node in l: was[p.who] = p.p
		for a: Node in l: for b: Node in l: if a != b and (a.walking() or b.walking()): least = minf(least, a.p.distance_to(b.p))
	var left_: Array = play.people.values().filter(func(p: Node) -> bool: return p.visible).map(func(p: Node) -> String: return p.who)
	ok("the mourners walk out by the gate", left_ == ["nettie"], str(left_)); ok("nobody jumps", side < 0.45, "%.2f m in 0.1 s" % side); ok("nobody walks through another", least > 0.2, "%.2f m" % least); ok("the gate is shut again", not play._ajar.size())
func _barks() -> void:
	var said_ := []; play.barked.connect(func(w: String, l: String, _at: Vector3) -> void: said_.append([play.stay, w, l])); play._greeted.clear(); play._hush = 0.0; play.barks = []
	var most := 0; var n: Node = play.people.nettie; play.me.p = n.p + Vector3(0, 0, 3.0); play.me.yaw = 0.0
	for i in 200: run_(0.1); most = maxi(most, play.barks.size())
	ok("somebody says something in passing", said_.size() > 0, str(said_)); ok("one at a time", most <= 1)
	said_.clear(); play._greeted.clear(); play._hush = 0.0; play.barks = []; play.me.yaw = PI; run_(2.0); ok("nobody speaks behind one's back", said_.is_empty(), str(said_))
func _dies() -> void:
	play.go_now("town.chapel"); run_(0.5); play.rules.gold = 200; play.tale.run("rest"); run_(3.0); ok("he knelt", play.tale.knelt.size() == 4 and play.tale.knelt[0] == "town", str(play.tale.knelt)); var at: Vector3 = play.me.p
	play.tale.run("give:red_flask"); var bag_: int = play.rules.bag.size(); play.go_now("nave.front_door"); run_(1.0); play._open_chest({"id": "offering", "at": "box", "loot": ["gold:+18"]}); run_(0.5); var gold: int = play.rules.gold
	for i in 3: play.me.life = 1.0; play.me.hurt(500.0, play.me.p + Vector3.RIGHT); run_(1.6)
	ok("he is dead", play.phase == "over"); play.rise(); run_(2.0)
	ok("he gets up where he knelt", play.here == "town" and play.me.p.distance_to(at) < 1.0 and play.me.alive(), "%s %s" % [play.here, play.me.p]); ok("whole", play.me.life >= play.me.most - 0.1 and play.phase != "over")
	ok("the undertaker takes a tenth", play.rules.gold == gold - mini(40, ceili(gold / 10.0)), "%d of %d" % [play.rules.gold, gold]); ok("everything kept", play.rules.bag.size() >= bag_ and play.tale.has_note("nave", "open", "offering"))
	var t := Tale.new(); t.load_(JSON.parse_string(JSON.stringify(play.tale.save()))); ok("and it is in the save", str(t.knelt) == str(play.tale.knelt) or t.knelt.size() == 4, str(t.knelt))
func _sill() -> void:                                            # he stands on the sill already while the place behind is still being made: the door must take him through all the same
	play.tale.run("give:cathedral_key"); play.go_now("town.big_door"); run_(0.3); var R: GDScript = load("res://world/room.gd"); var d: Dictionary = {}
	for x: Dictionary in play.room.doors: if play.place.way(x.id).get("to", "") == "nave": d = x
	ok("the cathedral has a door", not d.is_empty()); if d.is_empty(): return
	play._shut(d.id); play.me.p = R.from_door(d, Vector3(0, 0, 0.5)); run_(2.0); play.me.p = R.from_door(d, Vector3(0, 0, 2.0)); run_(1.5); ok("through the great door from the sill", play.here == "nave", play.here)
	var p: Vector3 = play.place.at("bell"); ok("the bell stands on its hole", not play.tale.test("flag:bell_down") and play.solid.resolve(p + Vector3(-0.9, 0, -1.8), 0.35).distance_to(p + Vector3(-0.9, 0, -1.8)) > 0.05)
