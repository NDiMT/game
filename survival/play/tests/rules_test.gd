extends SceneTree
## tools/gd.sh 58 -s play/tests/rules_test.gd --fixed-fps 60 -- dry=1 blank=1 new=1 seed=5 [only=brace]     every rule of body, blows, skills, traps and defeat, in the real game without a window
var main: Node
var game: Node
var me: RefCounted
var at := Vector3.ZERO
var ok_ := 0
var bad := 0
var told := {}
var packs := 0
const Duel := preload("res://play/tests/duel_test.gd")
func _initialize() -> void: main = load("res://main.tscn").instantiate(); root.add_child(main); _go()
func ok(what: String, yes: bool, more: Variant = "") -> void:
	if yes: ok_ += 1
	else: bad += 1; print("BAD  ", what, "  ", more)
func run(secs: float) -> void:
	for i in maxi(1, roundi(secs * 60.0)): await process_frame
func _go() -> void:
	for i in 4000:
		await process_frame
		if main.game and main.game.state == "play": break
	game = main.game; me = game.me; var d: Object = Duel.new(); d.main = main; d.game = game; at = d.place(); game.input.bot = self; game.happened.connect(func(w: String, a: Variant) -> void: told[w] = a)
	game.world.changed.connect(func(t: RefCounted, _w: String, _h: Dictionary) -> void: if t.kind == "pack_down": packs += 1)
	var only: String = main.args.get("only", "")
	for m: Dictionary in get_script().get_script_method_list():
		if not m.name.begins_with("t_") or only != "" and not m.name.contains(only): continue
		fresh(); var b := bad; await call(m.name); game.creatures.all.clear(); if bad == b: print("ok   ", m.name.trim_prefix("t_"))
	print("RULES ", ok_, " ok, bad ", bad); quit(1 if bad else 0)
func drive(_i: Node, _dt: float) -> void:
	me.dark = -50.0
	if freeze: for b: Object in game.creatures.all.values(): b.mem.pause = 9.0
var freeze := true
var free := false
func fresh(hour := 13.0) -> void:
	game.creatures.all.clear(); for t: Object in game.world.near(at, 14.0): game.world.remove(t)
	game.world.clock = game.time.at_hour(game.time.at(1, "dawn"), hour); me.up(200.0, 80.0, 90.0); me.creases = 0; me.mercy = 0.0; me.meters.health = me.most("health"); me.p = at; me.yaw = 0.0; me.v = Vector3.ZERO; me.pockets.empty(); me.stop(); me.using = {}; me.placing = {}; me.defeat.held = {}
	for w: String in me.pockets.worn: me.pockets.worn[w] = null
	me.pockets.fit(); me.skills.clear(); me.active.clear(); me.lasts.clear(); me.oils.clear(); me.counts.clear(); me.fight = me.Fight.new(); me.fight.setup(me); told.clear(); game.input.clear(); game.input.move = Vector2.ZERO; freeze = true; free = false; me._said.clear()
	me.lies = false; me.sits = false
func hold(k: String, w := "hand") -> void: me.pockets.worn[w] = me.pockets.fresh(k, 1, game.world.clock); me.pockets.fit()
func foe(z := 1.6, k := "skulk", x := 0.0) -> Object: var b: Object = game.creatures.spawn(k, game.on_land(at.x + x, at.z + z)); b.yaw = PI; b.life = 1000.0; b.most = 1000.0; b.mem.pause = 9.0; b.cross = game.link.me; b.flags |= 32; return b
func tap(n: String) -> void: game.input.press(n); game.input.release(n)
func bite(from: Vector3, tell := 0, kind := "skulk", harm := 16.0, shove := 10.0, id := -1) -> float: var h: float = me.meters.health; me.bitten(kind, harm, from, id, shove, tell, atan2(me.p.x - from.x, me.p.z - from.z)); return h - me.meters.health
func stick(d: Vector3) -> Vector2: var q := d.rotated(Vector3.UP, -game.eye.yaw); return Vector2(q.x, -q.z)

func t_same_frame() -> void:
	hold("axe"); foe(); tap("strike"); await run(0.02); ok("the arm moves in the next frame", me.fig.name == "hit", me.fig.name)
func t_light_and_every() -> void:
	hold("axe"); var b := foe(); tap("strike"); await run(0.3); var l: float = 1000.0 - b.life; ok("a blow lands", l > 10.0, l); ok("breath is spent", me.fight.breath < 95.0)
	for i in 120: tap("strike"); await process_frame
	ok("not faster than every", me.fight.tally.blows <= 2 + ceili(2.0 / 0.55), me.fight.tally)
func t_heavy() -> void:
	hold("maul"); var b := foe(1.3); var c := foe(-1.5); game.input.press("strike"); await run(1.2); ok("held: not yet struck", b.life == 1000.0, b.life); game.input.release("strike"); await run(0.3); ok("released: lands harder than a light one", 1000.0 - b.life > 50.0, 1000.0 - b.life); ok("the ground carries it all round", c.life < 1000.0)
func t_one_on_the_point() -> void:
	hold("spear"); var b := foe(1.7); var c := foe(1.9, "skulk", 0.5); tap("strike"); await run(0.4); ok("a point finds one", (b.life < 1000.0) != (c.life < 1000.0), [b.life, c.life]); fresh(); hold("axe"); b = foe(1.4, "skulk", -0.5); c = foe(1.4, "skulk", 0.5); tap("strike"); await run(0.4); ok("a sweep finds two", b.life < 1000.0 and c.life < 1000.0, [b.life, c.life])
func t_back() -> void:
	hold("knife"); var b := foe(1.0); tap("strike"); await run(0.3); var front: float = 1000.0 - b.life; fresh(); hold("knife"); b = foe(1.0); b.yaw = 0.0; tap("strike"); await run(0.3); var back: float = 1000.0 - b.life; ok("a knife from behind counts 2.5", back > front * 2.2, [front, back])
func t_brace() -> void:
	hold("spear"); var b := foe(6.0); game.input.press("strike"); await run(0.6); ok("the spear stands", me.fight.braced); freeze = false; var t := 0.0
	while t < 2.0 and b.life >= 1000.0: b.mem.pause = 9.0; b.yaw = PI; b.speed = 5.0; b.p = b.p + Vector3(0, 0, -5.0 / 60.0); t += 1.0 / 60.0; await process_frame
	var trot: float = 1000.0 - b.life; ok("who trots up is pricked, no more", trot > 15.0 and trot < 40.0, trot)
	fresh(); hold("spear"); b = foe(5.0); game.input.press("strike"); await run(0.6); ok("it stands again", me.fight.braced); freeze = false; b.mem.erase("pause"); b.prey = game.link.me; told.erase("impaled")
	var l: Array = game.data.beast("skulk").tells; var n := 0; for i in l.size(): if l[i].id == "leap": n = i
	var hour: float = game.world.clock; game.world.clock = game.time.at_hour(game.time.at(1, "dawn"), 23.0)      # by day they run away
	game.creatures.set_act(b, "wind", n); var was: float = me.meters.health; t = 0.0
	while t < 2.5 and b.life >= 1000.0: t += 1.0 / 60.0; await process_frame
	game.world.clock = hour; ok("a real leap of its own mind impales itself", 1000.0 - b.life > 60.0, [1000.0 - b.life, b.act, t]); ok("told", told.has("impaled")); ok("and does not bite", is_equal_approx(me.meters.health, was), [was, me.meters.health])
func t_guard() -> void:
	hold("spear"); hold("lid", "off"); await run(0.1); game.input.press("guard"); await run(0.5); ok("guards", me.fight.guarding); var h := bite(at + Vector3(0, 0, 1.0)); ok("the lid stops most of it", h < 4.5, h); await run(0.1); me.fight.breath = 100.0
	h = bite(at + Vector3(0, 0, -1.0)); ok("not from behind", h > 10.0, h); fresh(); hold("spear"); hold("lid", "off"); await run(0.1); me.fight.breath = 3.0; game.input.press("guard"); await run(0.5); me.fight.breath = 3.0; h = bite(at + Vector3(0, 0, 1.0)); ok("without breath the guard breaks", h > 6.0 and me.fight.stun > 0.5, [h, me.fight.stun])
	fresh(); await run(0.1); game.input.press("guard"); await run(0.4); ok("bare hands guard nothing much", float(me.fight.arm().get("guard", 0)) > 0.0 or not me.fight.guarding)
func t_catch() -> void:
	hold("spear"); hold("saucer", "off"); await run(0.1); var b := foe(1.2); game.input.press("guard"); await run(0.12); var h := bite(b.p, 0, "skulk", 16.0, 10.0, b.id); ok("caught: nothing comes through", h == 0.0, h); ok("counted", me.fight.tally.caught == 1); await run(0.05); ok("he staggers", b.stun > 0.3, b.stun)
	game.input.release("guard"); await run(0.1); game.input.press("guard"); await run(0.1); me.fight.breath = 100.0; bite(b.p); ok("hammering the guard does not catch again so soon", me.fight.tally.caught == 1, me.fight.tally)
func t_lid_has_no_guard_with_two_hands() -> void:
	hold("lid", "off"); me.pockets.slots[0] = me.pockets.fresh("maul", 1, 0.0); me.pockets.put_on(0); ok("two hands on the maul: the lid goes", me.pockets.on("off") == "" and me.pockets.hand() == "maul", [me.pockets.on("off"), me.pockets.hand()]); me.pockets.slots[5] = me.pockets.fresh("lid", 1, 0.0); me.pockets.put_on(5); ok("and the other way round", me.pockets.on("off") == "lid" and me.pockets.hand() == "")
func t_step() -> void:
	hold("axe"); await run(0.1); game.input.move = stick(Vector3(1, 0, 0)); tap("step"); await run(0.1); var h := bite(at + Vector3(0, 0, 0.6)); ok("nothing finds who steps", h == 0.0, h); game.input.move = Vector2.ZERO; await run(0.4); var m: float = me.p.distance_to(at); ok("2.5 m", m > 1.9 and m < 3.2, m); ok("told dodged", told.has("dodged"))
	var n: int = me.fight.tally.steps
	for i in 90: game.input.move = stick(Vector3(sin(i), 0, cos(i))); tap("step"); await process_frame
	ok("no endless stepping", me.fight.tally.steps - n <= 4, me.fight.tally.steps - n)
func t_reach_and_arc() -> void: ok("out of reach", bite(at + Vector3(0, 0, 4.0)) == 0.0); var h: float = me.meters.health; me.bitten("skulk", 16.0, at + Vector3(0, 0, 1.0), -1, 10.0, 0, 0.0); ok("he bites the other way", me.meters.health == h or float(game.data.beast("skulk").tells[0].get("arc", 360)) >= 330.0)
func t_stagger_and_mercy() -> void:
	me.meters.health = 80.0; for i in 3: bite(at + Vector3(0, 0, 1.0), 0, "skulk", 2.0, 20.0)
	ok("poise gone: stagger", me.fight.stun > 0.3, me.fight.stun); var n: int = me.fight.tally.staggers; await run(0.9); for i in 4: bite(at + Vector3(0, 0, 1.0), 0, "skulk", 1.0, 20.0)
	ok("not at once again", me.fight.tally.staggers == n, me.fight.tally)
func t_load() -> void:
	ok("light", me.fight.burden() == "light"); hold("trunk", "pack"); for i in me.pockets.slots.size(): me.pockets.slots[i] = ["log", 10, 0.0, 0.0]
	me.pockets.changed += 1; ok("groaning", me.fight.burden() == "groaning", me.pockets.weight()); ok("no step", not me.fight.can_step()); tap("pack"); await run(0.1); ok("the pack is off", me.pockets.on("pack") == "" and game.world.at(at, 3.0, "pack_down") != null); ok("lighter", me.fight.burden() != "groaning" or me.pockets.weight() > 90.0, me.pockets.weight())
	await run(0.3); var t: Object = game.world.at(at, 3.0, "pack_down"); if t: me.begin({"t": t, "verb": "wear", "v": t.def["do"][0], "word": "", "icon": ""}, true); await run(1.5); ok("and on again", me.pockets.on("pack") == "trunk", me.pockets.on("pack"))
func t_hunger_makes_short_of_breath() -> void: me.meters.hunger = 10.0; await run(0.1); ok("most breath 70", me.fight.breath <= 70.1, me.fight.breath)
func t_tired_blow() -> void: hold("axe"); var b := foe(); me.fight.breath = 1.0; tap("strike"); await run(0.15); ok("slower", b.life == 1000.0); await run(0.5); ok("and half", b.life < 1000.0 and 1000.0 - b.life < 20.0, 1000.0 - b.life)
func t_swing_takes() -> void: hold("axe"); var h1 := bite(at + Vector3(0, 0, 1.0)); fresh(); hold("axe"); foe(); tap("strike"); await run(0.03); var h2 := bite(at + Vector3(0, 0, 1.0)); ok("hit in my own swing costs more", h2 > h1 * 1.2, [h1, h2])
func t_sling() -> void:
	hold("sling"); me.pockets.slots[0] = ["stone", 10, 0.0, 0.0]; var b := foe(8.0); tap("strike"); await run(1.2); ok("the stone finds him", b.life < 1000.0, b.life); ok("one stone less", me.pockets.count("stone") == 9); me.pockets.empty(); tap("strike"); await run(0.5); ok("without stones nothing", me.fight.tally.blows == 1)
	fresh(); hold("sling"); me.pockets.slots[0] = ["stone", 10, 0.0, 0.0]; b = foe(8.0); game.world.put("tuliptree:old", at + Vector3(0, 0, 4.0), 0.0, {}); tap("strike"); await run(1.2); ok("a tree catches it", b.life == 1000.0, b.life)
func t_oils() -> void:
	hold("knife"); me.pockets.slots[0] = ["ember_oil", 1, 0.0, 0.0]; me.use(0); await run(0.5); ok("oiling takes its time", me.oiled_with() == ""); await run(1.0); ok("then it is on", me.oiled_with() == "ember_oil", me.oils); var b := foe(1.0); tap("strike"); await run(0.3); ok("one use of fifteen", absf(me.oils.knife[1] - 14.0) < 0.1, me.oils); ok("it shines for friends", me.flags() & 128 != 0); hold("axe"); ok("only on that blade", me.oiled_with() == "")
func t_use_is_broken_off() -> void:
	me.meters.health = 40.0; me.pockets.slots[0] = ["poultice", 2, 0.0, 0.0]; me.use(0); await run(0.5); bite(at + Vector3(0, 0, 1.0)); await run(1.5); ok("hit: nothing used", me.pockets.count("poultice") == 2 and me.meters.health < 40.0, me.pockets.count("poultice")); me.use(0); await run(1.8); ok("in peace it heals", me.meters.health > 40.0 and me.pockets.count("poultice") == 1, me.meters.health)
func t_plank() -> void:
	me.pockets.slots[0] = ["rude_plank", 2, 8.0, 0.0]; me.use(0); await run(1.3); var t: Object = game.world.at(at, 3.0, "plank_set"); ok("it lies", t != null); if t == null: return
	ok("armed by me", str(t.d.get("by", "")) == game.link.me, t.d); var b := foe(5.0); b.p = t.p; await run(0.3); ok("35 for who steps on it", 1000.0 - b.life >= 20.0, 1000.0 - b.life); ok("sprung", int(t.d.up) == 0); ok("told", told.has("trapped")); ok("his stagger", b.stun > 0.0)
	game.creatures.all.clear(); var v: Array = me.verbs(t); ok("it can be set again", v.any(func(e: Dictionary) -> bool: return e.verb == "set"), v.size()); for e: Dictionary in v: if e.verb == "set": me.begin(e, true)
	await run(2.5); ok("it is", int(t.d.up) == 1, t.d)
func t_plank_friend() -> void: me.bitten("plank", 4.0, at + Vector3(0, 0, 0.3)); ok("a friend: four and a seat", me.fight.stun > 1.0 and me.most("health") - me.meters.health < 5.0)
func t_friends_are_not_hurt() -> void: me.bitten("nudge", 0.0, at + Vector3(0, 0, 1.0)); ok("no harm", me.meters.health == me.most("health")); await run(0.3); ok("a push", me.p.distance_to(at) > 0.1, me.p.distance_to(at))
func t_thin_before_broken() -> void:
	hold("axe"); var s: Array = me.pockets.worn.hand; var full: float = s[2]; s[2] = full * 0.2 + 0.5; me.worn_by("hand", 1.0); ok("a sign first", told.get("thin", "") == "axe"); ok("seen", me.worn_thin(s)); s[2] = 1.0; me.worn_by("hand", 1.0); ok("then it breaks", me.pockets.worn.hand == null and told.has("broke"))
func t_clothes() -> void: var h1 := bite(at + Vector3(0, 0, 1.0)); fresh(); hold("slate_vest", "body"); var h2 := bite(at + Vector3(0, 0, 1.0)); ok("slates stop some", h2 < h1 * 0.85, [h1, h2]); ok("louder", me.Body.loud(game, {"worn": me.worn_now(), "speed": 4.0}) >= 1.0)
func t_lamp() -> void: hold("hand_lamp", "off"); ok("not by day", not me.lamp()); fresh(23.0); hold("hand_lamp", "off"); ok("by night", me.lamp()); me.pockets.worn.off[2] = 0.3; await run(0.5); ok("empty, not broken", me.pockets.on("off") == "hand_lamp" and not me.lamp()); me.pockets.slots[0] = ["resin", 2, 0.0, 0.0]; me.use(0); await run(1.2); ok("filled", me.lamp(), me.pockets.worn.off)
# ------------------------------------------------------------------ skills
func t_s_stand_fast() -> void:
	hold("spear"); hold("lid", "off"); me.skills.stand_fast = true; var b := foe(1.2); await run(0.1); game.input.press("guard"); await run(0.6); me.fight.breath = 40.0; var i := 0; var l: Array = game.data.beast("skulk").tells; for k in l.size(): if l[k].id == "leap": i = k
	var kind := "skulk"; if l[i].id != "leap": ok("somebody leaps", false, l)
	bite(b.p, i, kind, 16.0, 10.0, b.id); await run(0.05); ok("he sits down", b.stun > 1.0, b.stun)
func t_s_gap() -> void: hold("axe"); me.skills.gap = true; me.active = ["gap"]; var b := foe(1.2); var c := foe(1.2, "skulk", 0.5); tap("skill1"); await run(0.4); ok("both go back", b.p.distance_to(at) > 1.4 and c.p.distance_to(at) > 1.4, [b.p.distance_to(at), c.p.distance_to(at)]); ok("little harm", 1000.0 - b.life < 8.0); ok("and sit", b.stun > 0.0); var s: float = me.fight.breath; tap("skill1"); await run(0.1); ok("not twice", me.fight.breath >= s - 1.0)
func t_s_all_hands() -> void: me.skills.all_hands = true; me.active = ["all_hands"]; me.fight.breath = 30.0; var b := foe(4.0); tap("skill1"); await run(0.1); ok("alone: breath", me.fight.breath > 50.0, me.fight.breath); ok("teeth find you", b.cross == game.link.me, b.cross); ok("a pause", b.mem.get("pause", 0.0) > 0.5, b.mem)
func t_s_last_off() -> void:
	me.skills.last_off = true; me.meters.health = 5.0; bite(at + Vector3(0, 0, 1.0), 0, "skulk", 30.0); ok("stands", not me.dead and me.lasts.has("last_off")); hold("axe"); me.fight.stun = 0.0; var b := foe(1.2); b.life = 5.0; await run(0.1); tap("strike"); await run(0.6); ok("who fells something stays up", not me.dead and me.meters.health >= 14.0, [me.meters.health, b.act, me.lasts])
	me.meters.health = 5.0; bite(at + Vector3(0, 0, 1.0), 0, "skulk", 30.0); ok("once a day", me.dead); me.down = {}; fresh(); me.skills.last_off = true; me.meters.health = 5.0; bite(at + Vector3(0, 0, 1.0), 0, "skulk", 30.0); await run(6.3); ok("six seconds, then down", me.dead); me.down = {}
func t_s_soft_foot() -> void: hold("axe"); var b := foe(1.4, "thatcher"); b.cross = ""; b.flags = 0; me.strike(b); await run(0.4); var h1: float = 1000.0 - b.life; fresh(); hold("axe"); me.skills.soft_foot = true; b = foe(1.4, "thatcher"); b.cross = ""; b.flags = 0; me.strike(b); await run(0.4); ok("unseen: double", 1000.0 - b.life > h1 * 1.8, [h1, 1000.0 - b.life]); ok("quieter", me.Body.loud(game, {"worn": {}, "speed": 4.0, "flags": me.flags()}) < 0.7)
func t_s_trapwright() -> void: me.skills.trapwright = true; me.pockets.slots[0] = ["rude_plank", 2, 8.0, 0.0]; me.use(0); await run(0.65); var t: Object = game.world.at(at, 3.0, "plank_set"); ok("half the time", t != null); if t: var b := foe(5.0); b.p = t.p; await run(0.3); ok("means it more", 1000.0 - b.life >= 30.0, 1000.0 - b.life); ok("keeps", float(t.d.u) == 8.0, t.d)
func t_s_sounding() -> void: me.skills.sounding = true; me.active = ["sounding"]; foe(12.0); game.world.put("hopkin_hole", at + Vector3(9, 0, 0), 0.0, {}); tap("skill1"); await run(0.1); ok("finds both", me.fight.skills.found.size() >= 2, me.fight.skills.found.size()); await run(1.0)
func t_s_hare_turn() -> void: hold("knife"); me.skills.hare_turn = true; var b := foe(2.0); await run(0.1); game.input.move = stick(Vector3(0, 0, 1)); tap("step"); await run(0.15); ok("safe", me.fight.safe()); await run(0.3); game.input.move = Vector2.ZERO; ok("through him", me.p.z > b.p.z, me.p.z - b.p.z); b.yaw = atan2(me.p.x - b.p.x, me.p.z - b.p.z); tap("strike"); await run(0.3); ok("the next comes from behind", 1000.0 - b.life > 20.0, 1000.0 - b.life)
func t_s_night_eyes() -> void: fresh(23.0); me.lit = 0.0; ok("none before", me.lights().is_empty()); me.skills.night_eyes = true; ok("a faint ring", me.lights().size() == 1); ok("the dark waits longer", float(me.skill("dark_grace", 0)) == 4.0)
func t_s_iron_belly() -> void:
	me.pockets.slots[0] = ["slop", 5, 0.0, 9999.0]; for i in 3: me.eat(0); await run(0.1)
	ok("three regrets teach", me.has("iron_belly"), me.counts); var h: float = me.meters.health; me.eat(0); ok("no more harm", me.meters.health >= h, [h, me.meters.health])
func t_s_clean_cut() -> void:
	for i in 20: game.event("tree_falls")
	ok("twenty trees", me.has("clean_cut"))
func t_s_quick_hands() -> void:
	for i in 40: game.event("made", "cord")
	ok("forty things", me.has("quick_hands")); ok("faster", float(me.skill("make_time", 1.0)) == 0.5)
func t_s_lay_ring() -> void:
	me.active = ["lay_ring"]; tap("skill1"); await run(0.1); ok("without the skill nothing", me.placing.is_empty())
	await run(1.1); me.skills.lay_ring = true; tap("skill1"); await run(0.1); ok("a ring looks for its place", me.placing.get("kind", "") == "ring_laid", me.placing)
	tap("act"); await run(0.3); var t: Object = game.world.at(me.p, 3.2, "ring_laid"); ok("it lies there", t != null and me.placing.is_empty()); if t == null: return
	for k: String in ["stone", "twigs", "grass"]: me.pockets.slots[0] = [k, 1, 0.0, 0.0]; me.pockets.slots[1] = null; game.folk.rites.lay(9, 0); await run(0.15)
	ok("three things in it", t.d.get("in", []).size() == 3, t.d); var id: int = t.id
	game.ask(["do", id, "take"]); await run(0.3); var n := 0; for s: Variant in me.pockets.slots: if s and s[0] in ["stone", "twigs", "grass"]: n += 1
	ok("who takes it up gets all three back", n == 3 and game.world.get_(id) == null, n)
	for i in 2: me.yaw += PI; me.lay_ring(); await run(0.1); tap("act"); await run(0.3); me.p += Vector3(4.0, 0, 0)
	ok("one empty ring each", game.world.things.values().filter(func(o: Object) -> bool: return o.kind == "ring_laid").size() == 1)
	me.p -= Vector3(4.0, 0, 0); t = game.world.things.values().filter(func(o: Object) -> bool: return o.kind == "ring_laid")[0]; me.p = t.p + Vector3(0, 0, 1.2)
	for k: String in ["stone", "twigs", "grass"]: me.pockets.slots[0] = [k, 1, 0.0, 0.0]; game.folk.rites.lay(9, 0); await run(0.15)
	var was: String = str(t.d); game.folk.rites.kneel(); ok("he kneels", me.doing.get("verb", "") == "kneel", me.doing); await run(game.folk.rites.kneel_secs() + 0.6); ok("and the place answers", t.gone or str(t.d) != was, t.d)
func t_s_say_word() -> void: me.skills.say_word = true; me.active = ["say_word"]; tap("skill1"); await run(0.1); ok("spoken", me.fight.every.get("say_word", 0.0) > 0.0)
# ------------------------------------------------------------------ defeat
func fall(by: String, hour: float, day := 2, where: Variant = null) -> String:
	game.world.clock = game.time.at_hour(game.time.at(day, "dawn"), hour); me.mercy = 0.0; if where is Vector3: me.p = game.on_land(where.x, where.z)
	told.clear(); me.die(by)
	for i in 700:
		if told.has("outcome"): break
		await process_frame
	return str(told.get("outcome", ""))
func land(n: String) -> Vector3:
	for i in 3000: var a := i * 2.4; var r := 2.0 * sqrt(i); var q: Vector3 = game.on_land(cos(a) * r, sin(a) * r); if game.country.land_at(q.x, q.z) == n and game.country.walk_at(q.x, q.z): return q
	return at
func t_d_larder() -> void: me.pockets.slots[0] = ["roast_meat", 2, 0.0, 9999.0]; me.pockets.slots[1] = ["log", 2, 0.0, 0.0]; var o: String = await fall("skulk", 22.0, 2); ok("hung in the larder", o == "larder", o); ok("supper gone, logs not", me.pockets.count("roast_meat") == 0 and me.pockets.count("log") == 2); ok("dawn", game.time.part(game.world.clock) == "dawn", game.time.part(game.world.clock)); ok("a crease", me.creases == 1 and me.most("health") < 80.0 + 30.0); ok("alive", not me.dead and me.meters.health >= 10.0, me.meters); await run(2.5); var n: int = game.creatures.near(me.p, 8.0).filter(func(x: Object) -> bool: return x.act == "sleep").size(); ok("two sleep here", n >= 2, n)
func t_d_ringed() -> void:
	for i in 3: game.creatures.spawn("thatcher", game.on_land(at.x + 9 + i * 2, at.z + 9))
	me.pockets.slots[0] = ["berries", 5, 0.0, 9999.0]; var o: String = await fall("thatcher", 13.0, 2); ok("the herd", o == "ringed", o); ok("berries gone", me.pockets.count("berries") == 0)
func t_d_built_in() -> void:
	game.world.put("clinker_heap:two", at + Vector3(4, 0, 4), 0.0, {}); hold("pick"); me.pockets.slots[0] = ["stone", 10, 0.0, 0.0]; var o: String = await fall("clinker", 13.0, 2); ok("built in", o == "built_in", o); ok("the pick is theirs", me.pockets.hand() != "pick"); ok("stuck", me.defeat.stuck()); var p: Vector3 = me.p; game.input.move = Vector2(1, 0); await run(0.5); ok("no way out", me.p.distance_to(p) < 0.05); game.input.move = Vector2.ZERO
	for i in 6: tap("act"); await run(0.1)
	ok("six pushes", not me.defeat.stuck(), me.defeat.held)
func t_d_tucked_in() -> void: hold("axe"); var o: String = await fall("hand", 23.0, 2); ok("tucked in", o == "tucked_in", o); ok("the shiny thing", me.pockets.hand() == "", me.pockets.hand()); ok("a cot cracked", game.world.things.values().any(func(t: Object) -> bool: return t.kind == "cot:cracked")); ok("dawn", game.time.part(game.world.clock) == "dawn")
func t_d_spoon_fed() -> void: game.world.tell("owes:" + game.keep.token(), null); var o: String = await fall("hunger", 13.0, 2, land("honeygrass")); ok("fed by folk, or sold", o in ["spoon_fed", "resold", "late_blanket"], o)
func t_d_late_blanket() -> void: var q := land("clatter"); var o: String = await fall("skulk", 20.5, 3, q); ok("a stranger's fire", o in ["late_blanket", "larder"], o)
func t_d_resold() -> void: packs = 0; hold("pack", "pack"); me.pockets.slots[0] = ["log", 2, 0.0, 0.0]; var o: String = await fall("fall", 13.0, 1); ok("a day's outcome", o in ["resold", "spoon_fed"], o); ok("the pack is not on me", me.pockets.on("pack") == ""); ok("but somewhere", packs > 1, packs)
func t_d_three_times() -> void:
	for i in 4: var o: String = await fall("skulk", 13.0, 2); ok("something fits %d" % i, o != "", o); ok("alive %d" % i, not me.dead)
	ok("three creases at most", me.creases == 3, me.creases)
func t_d_salts() -> void: me.pockets.slots[0] = ["salts", 1, 0.0, 0.0]; me.die("skulk"); await run(4.5); ok("up by himself", not me.dead and me.pockets.count("salts") == 0 and not told.has("outcome"), me.dead); me.creases = 0
func t_d_lifted() -> void: me.die("skulk"); await run(0.5); var p: Vector3 = me.p; game._event(game.link.me, "wake", [p.x, p.z, 15.0, 10.0, 10.0]); ok("lifted where he lay", not me.dead and me.meters.health == 15.0 and me.p.distance_to(p) < 1.0, me.meters)
func t_save() -> void: me.oils.axe = ["brine", 7]; me.skills.gap = true; me.lasts.still = 5.0; var r: Array = me.record(); me.oils.clear(); me.skills.clear(); me.restore(r); ok("oils and skills are kept", me.oils.get("axe", [])[1] == 7 and me.has("gap") and me.lasts.has("still"))
