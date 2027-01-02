extends "res://tests/fights_test.gd"
## The skeleton of the RPG: tools/gd.sh 58 -s tests/story_test.gd     the two languages, a conversation, doors between two places, a chest, a pack, scenes, a save written and read again. Prints OK or FAIL for each.
const RWorld := preload("res://rpg/world.gd")
const Tale := preload("res://rpg/tale.gd")
const Story := preload("res://rpg/story.gd")
const Save := preload("res://rpg/save.gd")
const Room := preload("res://world/room.gd")
func make() -> void:
	if play: play.close(); play = null
	var link := Parts.SimLink.new(); link.open(load("res://net/offline.gd").new(), "", true); link.poll(DT); input.clear()
	play = RWorld.new(); play.bare = Parts.Bare.new(); root.add_child(play); play.setup(look, input, link)
func walk_to(p: Vector3, most := 8.0) -> bool:                     # as a thumb would: turns there and goes; false when he does not arrive
	for i in int(most / DT):
		var d: Vector3 = p - play.me.p; if Vector2(d.x, d.z).length() < 0.35: input.move = Vector2.ZERO; return true
		play.me.yaw = atan2(-d.x, -d.z); input.move = Vector2(0, 1); run_(DT)
	input.move = Vector2.ZERO; return false
func look_at_(p: Vector3) -> void: var d: Vector3 = p - play.me.p; play.me.yaw = atan2(-d.x, -d.z)
func by_door(l: String) -> Vector3: return Room.from_door(Room.door(play.room, play.Place.number(l)), Vector3(0, 0, -1.6))
func through(l: String, most := 6.0) -> void:                    # up to a door, wait until it opens, and on
	walk_to(by_door(l)); var d := Room.door(play.room, play.Place.number(l)); var was: String = play.here; run_(0.4)
	play.me.yaw = Room.yaw_out(d); input.move = Vector2(0, 1); for i in int(most / DT): run_(DT); if play.here != was: break
	run_(1.2); input.move = Vector2.ZERO
func use_() -> void: play._use_again = 0; run_(0.2); tap("use"); run_(0.1)
func _all() -> void:
	Book.on = false; Save.on = false; look = Parts.Look.new(); root.add_child(look); input = Input_.new(); input.look = look; root.add_child(input); input.set_process(false); input.set_process_input(false); seed(5)
	_words(); _world(); _again_()
	print("STORY bad ", bad); quit(bad)

func _words() -> void:
	var t := Tale.new(); t.rules = load("res://rpg/bag.gd").new(); t.rules.gold = 25; t.run(["flag:a", "give:key*2", "quest:dig=2", "like:hob+3", "like:hob-1", "gold:+5", "skill:blade+7"])
	for q: Array in [["", true], ["flag:a", true], ["!flag:a", false], ["flag:b | flag:a & gold>=30", true], ["flag:a & gold>30", false], ["quest:dig", true], ["quest:dig=2", true], ["quest:dig>=3", false], ["quest:other=0", true], ["has:key>=2", true], ["has:key>=3", false], ["like:hob>=2", true], ["like:hob>=3", false], ["skill:blade>=7", true], ["done:dig", false], ["class:knight", true]]:
		if t.test(q[0]) != q[1]: ok("condition " + q[0], false)
	t.run(["quest:dig=1"]); ok("a quest never goes back", t.stage("dig") == 2); t.run(["done:dig", "flag:-a", "take:key*2"]); ok("done, cleared, taken", t.test("done:dig & !flag:a & !has:key"))
	ok("a need in words", Tale.need("skill:shadow>=25") == "[Shadow 25]", Tale.need("skill:shadow>=25"))
	var j: Dictionary = JSON.parse_string(JSON.stringify(t.save())); var u := Tale.new(); u.load_(j); ok("the tale survives JSON", JSON.stringify(u.save()) == JSON.stringify(t.save()))
	# every condition and effect of the written story is understood
	var bad_ := []; Story.read()
	for f: String in Story.raw: _scan(Story.raw[f], bad_, f)
	for id: String in Story.all("talk"): _scan(Story.talk(id), bad_, id)
	ok("every condition and effect in story/ is understood", bad_.is_empty(), str(bad_.slice(0, 8)))
	var lost := []; for id: String in Story.all("person"): for q: Dictionary in Story.person(id).get("talk", []): if Story.talk(str(q.talk)).is_empty(): lost.append(q.talk)
	print("     conversations people point to that are not written yet: ", lost)
func _scan(x: Variant, bad_: Array, where: String) -> void:
	if x is Array: for y: Variant in x: _scan(y, bad_, where)
	if not x is Dictionary: return
	for k: Variant in x:
		if k in ["if", "need"] and x[k] is String: for a: String in x[k].split("|"): for b: String in a.split("&"): if b.strip_edges() != "" and Tale.parse(b.strip_edges()).is_empty(): bad_.append(where + ": " + b)
		if k in ["do", "then", "loot"]: for e: Variant in Story.lines(x[k]): if Tale.order(str(e)).is_empty(): bad_.append(where + ": " + str(e))
		_scan(x[k], bad_, where)

func _world() -> void:
	make(); play.new_game({"name": "Agnes", "body": "woman", "class": "knight"}, "test_yard.gate"); run_(0.5)
	ok("he stands in the first place", play.here == "test_yard" and play.phase == "calm" and play.people.has("hob") and play.monsters.size() == 1, "%s, %d monsters" % [play.phase, play.monsters.size()])
	play.me.life = 9999.0; play.me.most = 9999.0
	# a door that is shut says why
	var heard_ := []; play.said.connect(func(t: String) -> void: heard_.append(t)); through("B", 1.0); ok("a barred door says so and stays shut", play.here == "test_yard" and heard_.has("Barred. Ask the man."), str(heard_))
	# the man
	var hob: Node3D = play.people.hob; walk_to(hob.p + Vector3(-0.2, 0, 1.6)); look_at_(hob.p); run_(0.3); ok("one can speak to him", play.usable() == "talk" and play.use_words() == "Talk", play.usable())
	use_(); ok("he speaks, by body and name", play.talk != null and play.talk.line == "You walk well for a dead woman, Agnes.", play.talk.line if play.talk else "")
	play.talk.tap(); ok("choices: one is grey, with its need", play.talk.choices.size() == 4 and not play.talk.choices[2].ok and play.talk.choices[2].need == "[Shadow 25]")
	play.talk.pick(2); ok("a grey one cannot be taken", play.talk.choices.size() == 4); play.talk.pick(1); play.talk.tap(); play.talk.tap(); ok("asked once, gone", play.talk != null and play.talk.choices.size() == 3)
	play.talk.pick(0); play.talk.tap(); ok("yes: a flag, a quest, the talk is over", play.talk == null and play.tale.test("flag:hob_said_yes & quest:test=1")); run_(0.6)
	ok("the compass knows the way out", play.marks.size() == 1 and play.task.get("words", "") == "Go down and look", str(play.marks))
	through("B"); ok("through the door of the house, into the cellar", play.here == "test_cellar" and play.phase == "calm" and Room.passage_at(play.room, play.me.p.x, play.me.p.z) < 0, "%s %s" % [play.here, play.me.p])
	ok("going through a way out does what the way says", play.tale.test("flag:went_down"))
	# the chest
	var c: Vector3 = play.place.at("chest"); walk_to(c + Vector3(1.6, 0, 0)); look_at_(c); var g: int = play.gold; run_(0.2); ok("a chest", play.usable() == "open", play.usable()); use_(); run_(1.0)
	ok("gold, a find, the quest goes on", play.gold == g + 12 and play.fallen.list.size() == 1 and play.tale.stage("test") == 2, "%d gold, %d on the floor" % [play.gold - g, play.fallen.list.size()])
	c = play.place.at("lamp"); walk_to(c + Vector3(-1.0, 0, 0)); look_at_(c); run_(0.2); use_(); ok("a thing that is there because of the flag", play.rules.count("lamp") == 1)
	through("A"); ok("out by the other door, behind the yard", play.here == "test_yard" and play.me.p.z < 16.0, "%s %s" % [play.here, play.me.p]); run_(0.5)
	# the pack
	var m: Node = play.monsters.values()[0]; m.host_tick(0.0); play.claim(m, 9000, Vector3.ZERO, 0, 0.0); run_(3.0); ok("the pack lies: remembered, and it has done something", play.tale.test("flag:hounds_dead") and play.tale.has_note("test_yard", "won", "hounds"), "%d alive" % play.monsters.size())
	walk_to(play.place.at("well")); run_(0.3); ok("a place one walks into", play.tale.test("flag:felt_cold"))
	hob = play.people.hob; walk_to(Vector3(play.me.p.x, 0, hob.p.z)); walk_to(hob.p + Vector3(-1.5, 0, 0.6)); look_at_(hob.p); run_(0.3); use_(); play.talk.tap(); run_(0.2); ok("told him: done, paid, liked", play.tale.test("done:test & like:hob>=1") and play.gold >= g + 22, str(play.tale.quests))
	if play.talk: play.talk.leave()
	# a scrap, a led scene, a rest
	var pages := []; play.shown.connect(func(k: String, id: String) -> void: pages.append(k + id)); c = play.place.at("slab"); walk_to(c + Vector3(-1.2, 0, 0)); look_at_(c); run_(0.2); use_(); ok("a page to read", pages == ["scraptest_slab"] and play.tale.scraps == ["test_slab"], str(pages))
	Story.put("scene", "t", {"beats": [{"who": "hob", "say": "Now."}, {"hand": true, "word": "Push", "how": "tap", "times": 2}, {"if": "flag:never", "say": "No"}, {"do": ["flag:scene_ran", "go:test_cellar.lamp"]}, {"wait": 0.2}]})
	play.tale.run(["scene:t"]); play.scene.tap(); play.scene.once(); var half: float = play.scene.hand.done; play.scene.once(); run_(2.5); ok("a led scene: a line, a hand, an effect, and off to another spot", half == 0.5 and play.scene == null and play.tale.test("flag:scene_ran") and play.here == "test_cellar", "%s" % play.here)
func _again_() -> void:
	ok("what lay on the floor lies there still", play.fallen.list.size() == 1); play.me.p = play.place.at("lamp") + Vector3(-1, 0, 0); run_(0.3); ok("it can be written down", play.save_now()); var s: String = JSON.stringify(Save.read()); var code := Save.code(); var gold: int = play.gold; var at: Vector3 = play.me.p
	ok("the letters to copy give the same game", JSON.stringify(Save.from_code(code)) == s and Save.from_code("UB1.99.nonsense").is_empty(), "%d letters" % code.length())
	make(); play.old_game(Save.read()); run_(0.5)
	ok("the next day: same place, purse, quests, bag", play.here == "test_cellar" and play.me.p.distance_to(at) < 0.3 and play.gold == gold and play.tale.test("done:test & has:lamp & flag:hounds_dead") and play.tale.made.name == "Agnes", "%s %d" % [play.here, play.gold])
	ok("the chest stays open, the find lies there", play.fallen.list.size() == 1 and play._offers().all(func(o: Dictionary) -> bool: return o.kind != "chest" and o.id != "lamp"))
	play.go("test_yard.gate"); run_(2.0); ok("the pack stays dead", play.here == "test_yard" and play.monsters.is_empty(), "%s, %d" % [play.here, play.monsters.size()])
	for i in 2: play.me.life = 1.0; play.me.hurt(500.0, play.me.p + Vector3.RIGHT); run_(1.5)
	run_(1.5); ok("death ends in the page that wakes him", play.phase == "over" and not play.save_now())
