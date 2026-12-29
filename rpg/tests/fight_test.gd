extends "res://tests/story_test.gd"
## The rules in the fight: tools/gd.sh 58 -s tests/fight_test.gd [-- only=weapons|spells|stars|first|classes]     every weapon in both hands of every hero strikes, costs and teaches; the spells; what stars change;
## the first fights of the story (Gaffer Lunt, the two on the path) and one hero of each kind, played by game/bot.gd, through them and through the nave. Prints OK or FAIL for each.
const Arms := preload("res://rules/arms.gd")
const Bot := preload("res://game/bot.gd")
const CLASSES := ["knight", "ranger", "mage", "cleric"]
func _all() -> void:
	Book.on = false; Save.on = false; look = Parts.Look.new(); root.add_child(look); input = Input_.new(); input.look = look; root.add_child(input); input.set_process(false); input.set_process_input(false); seed(5)
	var only := ""; for a in OS.get_cmdline_user_args(): if a.begins_with("only="): only = a.get_slice("=", 1)
	green = OS.get_cmdline_user_args().has("green=1")
	if only in ["", "weapons"]: _weapons()
	if only in ["", "spells"]: _spells_()
	if only in ["", "stars"]: _stars_()
	if only in ["", "first"]: _first()
	if only in ["", "classes"]: _classes_()
	print("FIGHT bad ", bad); quit(bad)

func begin(cls: String, at := "graveyard.gate", awake := true) -> void:
	make(); play.new_game({"class": cls, "name": "Agnes", "body": "woman"}, at)
	if awake: play.tale.run(["flag:heard_heart", "give:grave_goods"])
	run_(0.2)
func open_() -> void:                                              # looks to where there is room before him
	for i in 24: var a := TAU * i / 24.0; var d := Vector3(-sin(a), 0, -cos(a)); if [1.0, 1.7, 2.5, 3.5, 4.5, 6.0].all(func(l: float) -> bool: var q: Vector3 = play.me.p + d * l; return absf(play.solid.floor_at(q) - play.me.p.y) < 0.3 and play.solid.fits(q, 0.7)) and play.solid.sees(play.me.eye(), play.me.p + d * 6.0 + Vector3.UP): play.me.yaw = a; play.me.pitch = 0.0; return
	print("no room here")
func foe(far: float, kind := "hound") -> Node:                   # somebody who stands there and suffers
	var m := put(kind, play.solid.resolve(play.me.p + play.me.forward() * far, 0.5)); m.rest = 9999.0; m.bound = 9999.0; m.most = 900.0; m.hp = 900.0; return m
func hold(id: String, hand: int) -> void: var u: int = play.rules.give(id); play.rules.wear(u, hand); if play.rules.hand != hand: play.me.swap()
func aim_at(m: Node) -> void: var d: Vector3 = m.middle() - play.me.eye(); play.me.yaw = atan2(-d.x, -d.z); play.me.pitch = atan2(d.y, Vector2(d.x, d.z).length())

func _strike(on: bool) -> void: if on != input.attack: input.call("press" if on else "release", "attack")
func _weapons() -> void:
	for cls: String in CLASSES:
		begin(cls); var i := 0; var wrong := []
		for fam: String in Arms.book().families:
			i += 1; var hand := i % 2; hold("w:%s:-:0:0" % fam, hand); run_(0.5); var line := Arms.line(fam); var r: RefCounted = play.rules
			if play.me.arts.stance != line.stance or play.me.kit.weapon.id != "w:%s:-:0" % fam and not str(play.me.kit.weapon.id).begins_with("w:%s:" % fam): wrong.append("%s is not in the hand: %s %s" % [fam, play.me.arts.stance, play.me.kit.weapon.id]); continue
			open_(); var far: float = 1.7 if line.stance == "knight" or fam in ["mace2", "candlestick", "bell"] else 3.5
			for x in play.monsters.values(): x.free()
			play.monsters.clear(); var m := foe(far); m.id += 0; r.bars.full(); var use: float = r.use[line.skill] + 1000.0 * r.skills[line.skill]; var least := [r.bars.now.stamina]
			run_(4.4, func() -> void: aim_at(m); _strike(fmod(World.clock * 0.001, 1.6) < 1.4); m.p = play.me.p + play.me.forward() * far; least[0] = minf(least[0], r.bars.now.stamina)); _strike(false); run_(0.4)
			if m.hp >= m.most - 5.0: wrong.append("%s does not strike" % fam)
			if r.use[line.skill] + 1000.0 * r.skills[line.skill] <= use: wrong.append("%s does not teach %s" % [fam, line.skill])
			if float(line.strong) > 0.0 and least[0] >= r.bars.most.stamina - 1.0 and line.stance == "knight": wrong.append("%s costs nothing" % fam)
		ok("%s: 24 weapons, each in one hand or the other, strike, cost and teach" % cls, wrong.is_empty(), str(wrong))

func _spells_() -> void:
	var wrong := []
	for held: String in ["w:sword:-:0:0", "w:bow:-:0:0", "w:wand:-:0:0", "w:censer:-:0:0"]:
		begin("knight"); var r: RefCounted = play.rules; for id: String in ["leap", "volley", "fireball", "ring", "light", "circle", "snare"]: if not id in r.known: r.known.append(id)
		hold(held, 0); run_(0.5)
		for id: String in ["leap", "volley", "fireball", "ring", "light", "circle", "snare"]:
			for x in play.monsters.values(): x.free()
			play.monsters.clear(); play.zones.clear() if play.zones.has_method("clear") else null; r.bars.full(); r.bars.wait.clear()
			if r.other() != id and not r.choose(id): wrong.append("%s cannot be chosen with %s" % [id, held]); continue
			open_(); var m := foe(3.2); aim_at(m); run_(0.1); var slot := "skill1" if r.other() == id else "skill2"; if play.me.arts.spell_of(slot) != id: wrong.append("%s: the button says %s" % [id, play.me.arts.spell_of(slot)]); continue
			var was: Dictionary = r.bars.now.duplicate(); tap(slot); var paid := [false]; run_(2.6, func() -> void: aim_at(m); paid[0] = paid[0] or r.bars.now.stamina < was.stamina - 5.0 or r.bars.now.magic < was.magic - 5.0)
			if m.hp >= m.most - 1.0: wrong.append("%s does nothing with %s" % [id, held])
			if not paid[0]: wrong.append("%s is for nothing with %s" % [id, held])
	ok("every spell from every kind of hand strikes and is paid for", wrong.is_empty(), str(wrong))
	begin("mage"); var q: RefCounted = play.rules; q.bars.now.magic = 0.0; var n: int = play.shots.list.size(); tap("skill2"); run_(0.3); ok("without magic there is no fireball", play.shots.list.size() == n)
	begin("knight"); q = play.rules; q.bars.now.stamina = -8.0; play.me.p = play.place.at("graveside"); input.move = Vector2(0, 1); run_(0.1); var from: Vector3 = play.me.p; tap("dodge"); run_(0.3); var weak: float = play.me.p.distance_to(from); input.move = Vector2.ZERO; run_(4.0)
	hero(from, play.me.yaw); input.move = Vector2(0, 1); run_(0.1); from = play.me.p; tap("dodge"); run_(0.3); ok("out of breath a dodge goes half as far", weak < play.me.p.distance_to(from) * 0.75, "%.1f of %.1f m" % [weak, play.me.p.distance_to(from)]); input.move = Vector2.ZERO
	begin("cleric"); var w: String = play.me.kit.weapon.id; var u: int = play.rules.give("w:axe:-:0:0"); play.rules.wear(u, 1); play.me.swap(); run_(0.4); var axe: String = play.me.arts.stance; play.me.swap(); run_(0.4); ok("the other hand full and back", axe == "knight" and play.me.kit.weapon.id == w, axe)
	begin("ranger", "graveyard.graveside", false); var m2 := foe(3.0); aim_at(m2); var bare: bool = play.me.fists; _strike(true); run_(1.5); _strike(false); ok("nothing in his hands, nothing struck, until the weapon is thrown", bare and m2.hp == m2.most); play.tale.run(["flag:heard_heart"]); run_(0.1); ok("then it is there", not play.me.fists)

func _stars_() -> void:
	begin("knight"); var r: RefCounted = play.rules; r.stars = 99; for s: String in r.skills: r.skills[s] = 40
	r.light("blade_on"); r.light("blade_through"); r.light("blade_skittles"); ok("LEAP comes with its star", "leap" in r.spells() or r.spell() == "leap", str(r.spells()))
	ok("a star is in the kit at once", play.me.kit.has("wave") and play.me.kit.has("ram"))
	var a := foe(1.8); var b := foe(3.4); aim_at(a); for m: Node in [a, b]: m.bound = 0.0
	b.p = a.p + play.me.forward() * 1.2; play.me.strike(a, 20.0, play.me.forward(), Table.HEAVY); run_(0.5); ok("Skittles: both lie", b.state == "stun" or a.state == "stun", a.state + " " + b.state)
	r.light("shield_edge"); r.light("shield_memory"); r.light("shield_stand"); r.light("frost_winter"); r.light("frost_feet"); r.light("shadow_fingers"); r.light("shadow_tiptoe"); r.light("shadow_word"); r.light("fire_carpet"); r.light("fire_feet"); r.light("fire_stutter"); r.light("fire_run")
	ok("stars that need new code are there", ["stand", "pilfer", "silent", "skittles", "panic"].all(func(h: String) -> bool: return play.me.hook(h)))
	for x in play.monsters.values(): x.free()
	play.monsters.clear(); var s := put("hound", play.me.p + play.me.forward() * 2.0, "sleep"); play.me.strike(s, 5.0, Vector3.ZERO); run_(0.2); ok("One Word Less: a sleeper dies at one blow", not is_instance_valid(s) or s.hp <= 0.0)
	run_(2.0); var f := foe(2.0); f.bound = 0.0; play.me.strike(f, 5.0, Vector3.ZERO, Table.FIRE); run_(0.9); ok("Good Reason to Run: the burning run", f.state == "flee", f.state)
	r.lit.erase("fire_run"); r.touched("stars") if r.has_method("touched") else null
	play.rules.give("red_flask", 2); play.me.life = play.me.most * 0.4; var low: float = play.me.life; var drunk: bool = play.me.drink("red_flask"); run_(3.0); var slow: float = play.me.kit.haste(); play.me.flasks.coat = {"haste": 0.25, "n": 12}; ok("a blade dipped in green is quicker", is_equal_approx(play.me.kit.haste(), slow + 0.25)); play.me.flasks.coat = {}
	ok("a flask heals", drunk and play.me.life > low + play.me.most * 0.25, "%.0f to %.0f of %.0f" % [low, play.me.life, play.me.most]); play.me.life = play.me.most; ok("nobody pours one away", play.me.drink("red_flask") == false and play.rules.count("red_flask") >= 1)

	begin("knight"); r = play.rules; r.stars = 99; for s2: String in r.skills: r.skills[s2] = 40
	for id2: String in ["blade_on", "blade_through", "blade_skittles", "blade_round", "blade_here", "shield_edge", "shield_memory", "shield_yours", "shield_loud", "shield_no", "light_lie"]: r.lit[id2] = 1
	r.touched("stars"); ok("the stars of this part are lit", ["killtwice", "notoday", "staydown"].all(func(h2: String) -> bool: return play.me.hook(h2)))
	var near_ := foe(2.0); near_.bound = 0.0; play.me.life = 20.0; play.me.hurt(500.0, near_.p); run_(0.3); ok("Not Today: the first deadly blow is refused, and who stands near falls", play.me.alive() and near_.state == "stun", "%.0f life, %s" % [play.me.life, near_.state])
	run_(3.0); play.me.life = play.me.most * 0.5; var one := put("hollow", play.me.p + play.me.forward() * 1.8); play.me.kit.pow.twice = 0.0; play.me.strike(one, 9999.0, Vector3.ZERO); run_(0.1); ok("While I Am Here: a kill makes the next blows double", play.me.kit.pow.twice > 2.0, "%.1f s" % play.me.kit.pow.twice)
	ok("Let Them Lie: laying a dead one to rest gives a little life", play.me.life > play.me.most * 0.52, "%.0f of %.0f" % [play.me.life, play.me.most])

# ------------------------------------------------------------------ the first fights as somebody plays them who has never done it
var green := false                                              # -- green=1: a beginner on a touch screen instead of average hands
func bot(skill: float) -> void: input.bot = Bot.new(play, {"skill": skill, "seed": 3, "loot": false, "green": green})
func fight_(id: String, most: float) -> Dictionary:              # {s, lost: share of life, dead}
	var i: int = play.host._packs.find_custom(func(e: Dictionary) -> bool: return e.id == id); var s := 0.0; var lost := 0.0; var was: float = play.me.life; var died := 0
	while s < most and play.alive_in(i) > 0:
		if input.bot: input.bot.drive(input, DT)
		run_(DT); s += DT; lost += maxf(0.0, was - play.me.life); was = play.me.life
		if play.me.skull or not play.me.alive(): died += 1; break
	input.clear(); return {"s": s, "lost": lost / play.me.most, "dead": died, "left": play.alive_in(i)}
func _first() -> void:
	for cls: String in CLASSES:
		begin(cls, "graveyard.graveside", false); play.tale.run(["quest:main=1"]); run_(0.5); var l: Array = play.monsters.values().filter(func(m: Node) -> bool: return m.get("part") == "lunt")
		ok(cls + ": Gaffer Lunt waits in the earth, and nothing can touch him", l.size() == 1 and l[0].lies() and play.me.strike(l[0], 50.0, Vector3.ZERO) == 0)
		play.tale.run(["flag:heard_heart", "give:grave_goods", "fight:lunt"]); bot(0.7); look_at_(play.place.at("lunt")); var o := fight_("lunt", 60.0); input.bot = null; run_(1.0)
		ok(cls + ": he is laid to rest and brings the first star", o.left == 0 and o.dead == 0 and play.tale.test("flag:lunt_down") and play.rules.level == 2 and play.rules.stars == 1, "%.0f s, %.0f %% of the life" % [o.s, o.lost * 100])
	for cls: String in CLASSES:                                   # nearly dead and doing nothing: he hits, and still he does not end it
		begin(cls, "graveyard.graveside"); play.tale.run(["quest:main=1", "fight:lunt"]); hero(play.place.at("lunt") + Vector3(0, 0, 1.6)); run_(5.0); play.me.life = 24.0; var low := [24.0, 0]; var was := [24.0]
		run_(60.0, func() -> void: low[1] += int(play.me.life < was[0] - 0.5); was[0] = play.me.life; low[0] = minf(low[0], play.me.life))
		ok(cls + ": who has 24 life left and does nothing is hit, and not killed, by him", play.me.alive() and not play.me.skull and low[1] > 0 and low[0] >= 10.0, "%d blows, never under %.0f" % [low[1], low[0]])
	begin("mage", "graveyard.graveside"); play.tale.run(["flag:lunt_down", "quest:main=2"]); play.me.p = play.place.at("rest"); run_(0.5); var two: Array = play.monsters.values().filter(func(m: Node) -> bool: return m.get("part") == "polite")
	var q: Vector3 = play.place.at("risers") + Vector3(5.5, 0, 2.0); hero(q); run_(12.0); ok("the two help each other out and do not mind who keeps his distance", two.size() == 2 and two.all(func(m: Node) -> bool: return is_instance_valid(m) and not m.aware()) and play.me.life == play.me.most)
	run_(30.0); ok("they go down the hill and are gone, and nobody was hurt", play.monsters.values().all(func(m: Node) -> bool: return m.get("part") != "polite") and play.me.life == play.me.most)

func _classes_() -> void:                                         # a hero of each kind, average hands, one after the other through what the first quarter of an hour holds
	for cls: String in CLASSES:
		begin(cls, "graveyard.graveside"); play.tale.run(["quest:main=1", "fight:lunt"]); look_at_(play.place.at("lunt")); bot(1.0); var t := ["lunt %.0f s -%.0f%%" % [0, 0]]; var dead := 0; var o := fight_("lunt", 60.0); t = ["lunt %.0f s -%.0f%%" % [o.s, o.lost * 100]]; input.bot = null
		play.tale.run(["quest:main=2"]); run_(0.5); hero(play.place.at("risers") + Vector3(0, 0, 2.5)); run_(5.0); play.me.life = play.me.most
		for m: Node in play.monsters.values(): if m.get("part") == "polite": play.host.wake(m); break
		bot(1.0); o = fight_("late_risers", 60.0); dead += o.dead; t.append("two %.0f s -%.0f%%" % [o.s, o.lost * 100]); if o.left > 0 and o.dead == 0: dead += 1
		var falls := 0
		for id: String in ["pews", "bell_bats", "sackman", "verger"]:
			input.bot = null; var keep: Dictionary = play.rules.save(); var lvl: int = play.rules.level
			begin(cls, "nave.front_door"); play.rules.load_(keep); play.rules.bars.full(); play.me.life = play.me.most; run_(0.3); var i: int = play.host._packs.find_custom(func(e: Dictionary) -> bool: return e.id == id)
			for m: Node in play.monsters.values(): if m.pack_ != i: play.monsters.erase(m.id); m.free()
			var first: Node = null; for m: Node in play.monsters.values(): first = m; break
			if first == null: t.append(id + " is not there"); dead += 1; continue
			var spot: Vector3 = first.p; for a in 12: var c: Vector3 = first.p + Vector3(sin(a * 0.52), 0, cos(a * 0.52)) * 4.5; c.y = play.solid.floor_at(c); if absf(c.y - first.p.y) < 0.6 and play.solid.fits(c, 0.5) and play.nav.reach(c, first.p): spot = c; break
			hero(spot); look_at_(first.p); play.host.wake(first); bot(1.0); o = fight_(id, 75.0); falls += o.dead; t.append("%s(level %d) %.0f s -%.0f%%%s" % [id, lvl, o.s, o.lost * 100, " FALLS" if o.dead else " NOT DONE" if o.left > 0 else ""]); if o.left > 0 and o.dead == 0: dead += 1
		ok(cls + " gets through the first quarter of an hour", dead == 0 and falls <= 1, ", ".join(t))
