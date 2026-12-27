extends SceneTree
## Encounters: tools/gd.sh 58 -s tests/events_test.gd     where they come in a run, and each of them played to every way out, alone and by two with 120 ms between them. Prints OK or FAIL for each
const World := preload("res://tools/sim_world.gd")
const Parts := preload("res://tools/sim_parts.gd")
const Play := preload("res://game/play.gd")
const Input_ := preload("res://core/input.gd")
const Run := preload("res://game/run.gd")
const Room := preload("res://world/room.gd")
const List := preload("res://game/events/list.gd")
const Signs := preload("res://dark/things/signs.gd")
const Bot := preload("res://game/bot.gd")
const Book := preload("res://game/book.gd")
const DT := 1.0 / 30.0
var men := []                                                  # play.gd of each machine, the host first
var bad := 0
var runs := 0
var lines := []                                                # what was said on each machine

func ok(what: String, yes: bool, more := "") -> void:
	if not yes: bad += 1
	print("OK   " if yes else "FAIL ", what, "  ", more)
func run_(s: float, each := Callable()) -> void:
	for i in roundi(s / DT):
		World.clock += roundi(DT * 1000)
		for m in men: m.tick(DT)
		if each.is_valid(): each.call()
func open(n: int) -> void:
	for m in men: var l: Node = m.look; var i: Node = m.input; m.close(); l.queue_free(); i.queue_free()
	men.clear(); lines.clear(); World.bus.clear()
	for k in n:
		var look := Parts.Look.new(); root.add_child(look); var input := Input_.new(); input.look = look; root.add_child(input); input.set_process(false); input.set_process_input(false)
		var link := Parts.SimLink.new(); link.open(Parts.Line.new("p%d" % k, 120.0 if n > 1 else 0.0, 25.0 if n > 1 else 0.0, 0.03 if n > 1 else 0.0), "TEST", k == 0); var t := 0
		while link.status != "in" and t < 400: t += 1; World.clock += 33; link.poll(DT); for m in men: m.link.poll(DT)
		var play := Play.new(); play.bare = Parts.Bare.new(); root.add_child(play); play.setup(look, input, link); input.on = false; for s in link.seats: play._seated(s)
		lines.append([]); play.said.connect(func(x: String) -> void: lines[k].append(x)); men.append(play)
		if k == 0: play.begin(1)
	run_(2.0)
func enter(e: String, shape := "", sd := 1, floor_ := 0) -> Node3D:      # everybody stands in such a room
	runs += 1; var start: Dictionary = Run.chain(1, [])[0]; var s := start.duplicate()
	s.merge({"shape": shape if shape != "" else List.SHAPES[e][0], "seed": sd, "kind": "encounter", "event": e, "step": 1, "at": 3, "floor": floor_, "exits": 3, "pay": List.PAY[e], "luck": 2, "mood": List.MOOD[e]}, true)
	s.exits = Room.doors_of(s.shape); var h: Node = men[0]; h.seed_ = 800000 + runs; Run._known[str(h.seed_, [1])] = [start, s]; h._next = {}; h._enter([1], true); h.host.enter(); run_(1.2)
	for m in men: m.me.most = 5000.0; m.me.life = 5000.0; m.me.kit.gold = 0; m.cards = {}; m.due.clear(); m.me.kit.ids.clear()
	for l in lines: l.clear()
	return h.events.scene
func stand(m: Node, l: Vector3) -> void:                         # m goes to a place given in the scene's own space and looks at its middle
	var s: Node3D = m.events.scene; var p: Vector3 = m.solid.resolve(s.to(l), 0.36); p.y = m.solid.floor_at(p); m.me.place(p, atan2(p.x - s.at.x, p.z - s.at.z)); m.me.v = Vector3.ZERO
func use(m: Node) -> String: var w: String = m.use_words(); m._use_again = 0; m.use(); run_(0.5); return w
func agree(e: String) -> bool:                                   # everybody believes the same after a moment
	run_(0.7); var a: Array = men[0].events.scene.state(); if e == "giant": a = [a[0], a[3]]
	for m in men: var b: Array = m.events.scene.state(); if (b if e != "giant" else [b[0], b[3]]) != a or m.phase != men[0].phase: return false
	return true
func leave() -> bool:                                            # through a door on their own feet: nothing here may hold them
	var h: Node = men[0]; var from: int = h.step(); var d: Dictionary = Room.door(h.room, 1)
	for t in 40:
		for m in men:
			if m.step() != from: continue
			var inside: bool = m.phase in ["go", "shut"]; m.me.place(Room.from_door(d, Vector3(0, 0, 2.0 if inside else -1.0)), 0.0)
		run_(0.25); if men.all(func(m): return m.step() == from + 1): return true
	return false
func fight_out() -> bool:                                        # until nobody stands
	for t in 60:
		for m in men[0].monsters.values(): if m.hp > 0.0: m.struck(1.0e5, Vector3.ZERO, "p0")
		run_(0.3); if men.all(func(m): return m.phase == "clear"): return true
	return false
func seed_of(good: bool) -> int:
	var sd := 1; while (hash([sd, "eyes"]) % 3 != 0) != good: sd += 1
	return sd

func _initialize() -> void: _all.call_deferred()
func _all() -> void:
	Book.on = false; seed(5); _offers(); _places()
	for n in [1, 2]: open(n); var w := "alone: " if n == 1 else "two: "; _chains(w); _giant(w); _well(w); _past(w)
	_gone_host(); _bots(); print("EVENTS bad ", bad); quit(bad)

func _offers() -> void:
	var per := {}; var twice := 0; var beside := 0; var rows := 0; var shown := 0; var met := 0; var third := 0; var tells := 0
	for sd in 60:
		var path := []; var seen := []; var floors := [0, 0, 0]; var was := false; var rng := RandomNumberGenerator.new(); rng.seed = sd
		for i in 24:
			var o: Array = Run.offers(sd, path); var ev := o.filter(func(d): return d.kind == "encounter").map(func(d): return d.event)
			for j in ev.size(): if ev.find(ev[j]) != j: beside += 1
			if i == 2 and ev.is_empty() and seen.is_empty(): third += 1
			for d in o.map(Run.sign): if d.kind == "encounter": tells += int(d.has("event") or d.pay != "" or d.has("mood") or d.lead != "")
			var k := -1; for j in o.size(): if o[j].kind == "encounter": k = j      # somebody who loves them
			if k < 0 or was: k = rng.randi() % o.size()
			var d: Dictionary = o[k]; path.append(k + 1); if d.kind == "encounter": twice += int(seen.has(d.event)); seen.append(d.event); floors[d.floor] += 1; rows += int(was); met += 1
			was = d.kind not in ["fight", "elite", "boss"]
		for f in 3: per[floors[f]] = per.get(floors[f], 0) + 1
	ok("never the same twice in a run, never two of a kind side by side, never after another quiet room", twice == 0 and beside == 0 and rows == 0, "%d %d %d" % [twice, beside, rows])
	ok("the first floor has one at its first quiet step at the latest, two a floor at most", third == 0 and per.keys().all(func(n): return n <= 2), "encounters a floor %s, met %.1f a run" % [per, met / 60.0])
	ok("the sign says nothing", tells == 0); ok("and has an eye", Signs.FACES.find("encounter") == 17)

func _places() -> void:
	for e: String in List.ALL:
		for shape: String in List.SHAPES[e]:
			var why := ""
			for sd in 8:
				var p: Object = Play.new(); var r := Room.make({"shape": shape, "seed": sd, "kind": "encounter", "event": e, "step": 3, "exits": 3}); var n: Node3D = p.events.plan({"event": e, "seed": sd}, r); var so: RefCounted = load("res://world/solid.gd").new(r); n.walls(so); var nav: RefCounted = load("res://world/nav.gd").new(so); nav.step()
				var from := Room.from_door(Room.door(r, 0), Vector3(0, 0, -1.6)); var need: float = n.radius()
				for d in r.doors: if Vector2(d.x - n.at.x, d.z - n.at.z).length() < need + 0.9: why = "seed %d: in the way of door %d" % [sd, d.id]
				for d in r.doors: if d.id > 0 and not nav.reach(from, Room.from_door(d, Vector3(0, 0, -1.6))): why = "seed %d: no way to door %d" % [sd, d.id]
				for i in 8: if so.floor_at(n.at + Vector3(sin(i * TAU / 8), 0, cos(i * TAU / 8)) * need) != n.at.y: why = "seed %d: not level" % sd
				if e == "giant": for q in n.PIECES: var a := Vector3(q.at.x, 0, q.at.z).normalized() * 2.9; if not nav.reach(from, n.to(a)): why = "seed %d: nobody gets at the %s" % [sd, q.look]
				if e == "well": for k in n.STONES: if not nav.reach(from, n.bowl(k)): why = "seed %d: nobody gets at %s" % [sd, k]
				for t in r.things: if r.things[t.id] != t: why = "numbers of things"
				n.free(); p.host = null; p.free()
			ok("%s fits into %s" % [e, shape], why == "", why)

func _chains(w: String) -> void:
	var a: Node = men[0]; var b: Node = men[-1]
	var s := enter("chains", "", seed_of(true)); stand(b, Vector3(1.2, 0, 1.2)); stand(a, Vector3(-1.2, 0, 1.2)); run_(0.6)
	ok(w + "he begs, with his eyes on the floor", lines.all(func(l): return l.any(func(x): return x.contains("to the floor"))))
	var one := use(a); var mid: Array = b.events.scene.state()
	if a == b: stand(a, Vector3(1.2, 0, 1.2)); run_(0.2)
	var two := use(b); run_(2.6); ok(w + "two chains, one by one, and he walks with them", one == "Break a chain" and two == "Break the last chain" and mid.slice(0, 2) == [1, 0] and men.all(func(m): return m.events.ally != null) and agree("chains") and a.phase == "clear", "%s / %s" % [one, two])
	var ally: Node = a.events.ally; stand(a, Vector3(0, 0, 4.0)); run_(3.0); ok(w + "he keeps close", ally.p.distance_to(a.me.p) < 5.0 and men.all(func(m): return m.events.ally.p.distance_to(ally.p) < 0.8))
	s.fight([["hollow", s.to(Vector3(0, 0, 3.0)), 0.0, "", 30.0]]); var hurt := false; var foe: Node = a.monsters.values()[0]; var most: float = foe.most
	run_(14.0, func(): for m in men: m.me.life = 5000.0); hurt = foe.hp < most - 20.0; ok(w + "he fights beside them", hurt and ally.struck > 2, "%d blows, %d of %d life" % [ally.struck, most - foe.hp, most])
	ok(w + "and that ends", fight_out()); ok(w + "he comes along into the next room", leave() and men.all(func(m): return m.events.ally != null) and ally.p.distance_to(a.me.p) < 9.0)
	enter("well", "", 1, 1); run_(0.6); ok(w + "and stays behind on the next floor", men.all(func(m): return m.events.ally == null))
	s = enter("chains", "", seed_of(false)); stand(a, Vector3(-1.2, 0, 1.2)); run_(0.4); var throat: bool = lines[0].any(func(x): return x.contains("throat")); use(a); stand(a, Vector3(1.2, 0, 1.2)); run_(0.3); use(a); run_(2.4)
	ok(w + "one who looks at you is no friend", throat and men.all(func(m): return m.events.ally == null and m.phase == "fight" and m.monsters.size() == 1) and agree("chains")); var out := fight_out(); ok(w + "he had something on him", out and men.all(func(m): return m.due.size() + int(not m.cards.is_empty()) == 1), str(men.map(func(m): return m.due)))
	for good in [true, false]:
		enter("chains", "", seed_of(good)); stand(b, Vector3(0, 0, 1.5)); run_(0.3); b.blow(b.me.eye(), b.me.forward(), {"reach": 2.5, "arc": 42.0, "dmg": 22.0}); run_(1.0)
		ok(w + "a blow ends the %s" % ("honest one" if good else "other one"), men.all(func(m): return m.events.scene.how == 3 and m.phase == "clear" and m.due.size() + int(not m.cards.is_empty()) == (0 if good else 1) and m.me.kit.gold >= 8) and agree("chains"))
	ok(w + "the doors work", leave())
	enter("chains"); ok(w + "one may walk past him", leave())

func _giant(w: String) -> void:
	var a: Node = men[0]; var b: Node = men[-1]; var s := enter("giant"); var got := []
	for i in [1, 4]: stand(b if i == 4 else a, s.PIECES[i].at * 1.35); run_(0.5); got.append(use(b if i == 4 else a)); run_(3.0)
	ok(w + "two cups, quietly", got == ["Take the cup", "Take the cup"] and men.all(func(m): return m.me.kit.gold == 14) and s.how == 0 and agree("giant"), "noise %.2f, %s" % [s.noise(), got]); ok(w + "and out with them", leave() and lines.all(func(l): return l.any(func(x): return x.contains("in the morning"))))
	s = enter("giant"); var n := 0
	for i in 6: if s.how == 0: stand(a, s.PIECES[i].at * (1.35 if i < 5 else 1.9)); run_(0.2); n += int(use(a) != ""); 
	run_(3.0); ok(w + "in a hurry he wakes before one has it all", s.how == 2 and n < 6 and men.all(func(m): return m.phase == "fight" and m.monsters.size() == 1 and m.monsters.values()[0].kind == "boulder") and agree("giant"), "%d pieces" % n)
	ok(w + "he can be beaten and pays", fight_out() and men.all(func(m): return m.due.size() + int(not m.cards.is_empty()) >= 1))
	for i in 6: if not s.taken >> i & 1: stand(a, s.PIECES[i].at * (1.35 if i < 5 else 1.9)); run_(0.2); use(a)
	ok(w + "then the rest is free", s.count() == 6 and a.phase == "clear" and agree("giant"), str(s.state()))
	s = enter("giant"); n = 0
	for i in [1, 4, 0, 2, 3, 5]:
		if s.how != 0: break
		stand(a, s.PIECES[i].at * (1.35 if i < 5 else 1.9)); run_(6.0); n += int(use(a) != "" and s.how == 0)
	ok(w + "with patience five are to be had, or the crown and three", n == 5 or n == 4, "%d pieces, noise %.2f" % [n, s.noise()])
	s = enter("giant"); stand(a, Vector3(0, 0, 4.0)); run_(0.3); var quiet: float = s.noise(); for i in 2: a.blow(a.me.eye(), a.me.forward(), {"reach": 2.5, "arc": 42.0, "dmg": 22.0}); run_(0.7)
	ok(w + "he hears a sword", s.noise() > quiet + 0.4, "%.2f %.2f" % [quiet, s.noise()]); run_(9.0); ok(w + "and forgets it", s.noise() < 0.1 and s.how == 0); ok(w + "one may walk past him too", leave())

func _well(w: String) -> void:
	var a: Node = men[0]; var b: Node = men[-1]; var s := enter("well"); a.me.kit.gold = 30; a.me.kit.ids.append("wallet")
	stand(a, Vector3(sin(-0.62), 0, cos(-0.62)) * 1.9); run_(0.4); var words := use(a); run_(0.6)
	ok(w + "gold for something you find", words == "Give 25 gold" and a.me.kit.gold == 5 and a.due.size() + int(not a.cards.is_empty()) == 1 and s.gifts == 1 and (a == b or b.due.is_empty() and b.cards.is_empty()) and agree("well"), words)
	stand(a, Vector3(sin(-0.62), 0, cos(-0.62)) * 1.9); run_(1.0); use(a); ok(w + "not without gold", s.gifts == 1 and lines[0].any(func(x): return x.contains("less")))
	if a != b: stand(b, Vector3(sin(0.62), 0, cos(0.62)) * 1.9); run_(0.4); var l0: float = b.me.life; words = use(b); run_(0.6); ok(w + "blood from the other", words.begins_with("Bleed") and b.me.life < l0 - 1000.0 and b.due.size() + int(not b.cards.is_empty()) == 1 and s.gifts == 2 and s.how == 0 and agree("well"), words)
	ok(w + "it says when it is full", lines.all(func(l): return l.any(func(x): return x.contains("full"))) and s.how == 0)
	a.due.clear(); a.cards = {}; stand(a, Vector3(0, 0, -1.9)); run_(1.0); words = use(a); run_(0.3); var paid: bool = a.me.kit.ids.is_empty() and a.due.size() + int(not a.cards.is_empty()) == 1; run_(2.2)
	ok(w + "one gift too many is taken too, and then it runs over", words.begins_with("Give ") and paid and s.how == 2 and men.all(func(m): return m.phase == "fight" and m.monsters.size() >= 3) and agree("well"), words)
	ok(w + "they can be sent back", fight_out()); a.fallen.leave(); run_(0.1); ok(w + "it wants nothing more", a.use_words() == "" and leave())
	enter("well"); a.me.life = 1200.0; a.me.most = 5000.0; stand(a, Vector3(sin(0.62), 0, cos(0.62)) * 1.9); run_(1.0); use(a); ok(w + "it never takes the last of anybody", a.me.life > 1100.0 and a.events.scene.gifts == 0); ok(w + "one may walk past it", leave())

func _past(w: String) -> void:                                   # nonsense from the line changes nothing and breaks nothing
	var s := enter("giant"); var a: Node = men[0]
	for x: Array in [[], [1], [1, "take"], [1, "take", "x"], [1, "take", 99], [9, "take", 1], ["a", 5], [1, 7, 7], [1, "loud", {}]]: a.events.asked("p0", x); a.events.deed("p0", x)
	for x: Variant in [null, 5, [], [1, 2], [[1], [2]], [["a", "b", "c", "d"], ["a", 1, 2, 3, 4, 5]]]: if men.size() > 1: men[1].events.hear(x)
	run_(0.4); ok(w + "nonsense is not heard", s.phase_ok() if s.has_method("phase_ok") else men.all(func(m): return m.events.ally == null))
func _gone_host() -> void:                                       # the host leaves with a freed man in the room
	open(2); var a: Node = men[0]; var b: Node = men[1]; enter("chains", "", seed_of(true)); stand(a, Vector3(-1.2, 0, 1.2)); run_(0.3); use(a); stand(a, Vector3(1.2, 0, 1.2)); run_(0.3); use(a); run_(3.0)
	var l: Node = a.look; var i: Node = a.input; men = [b]; a.close(); l.queue_free(); i.queue_free(); run_(6.0); var was: Vector3 = b.events.ally.p if b.events.ally else Vector3.INF; b.me.place(Room.from_door(Room.door(b.room, 1), Vector3(1.2, 0, -2.6)), 0.0); run_(4.0)
	ok("the host goes: the friend stays and walks with whoever is left", b.link.is_host() and b.events.ally != null and b.events.ally.p.distance_to(b.me.p) < 4.5 and b.events.scene.how == 2, "phase %s host %s ally %s was %s me %s %s" % [b.phase, b.link.is_host(), b.events.ally.p if b.events.ally else null, was, b.me.p, b.events.scene.state()]); ok("and the doors still work", leave())
func _bots() -> void:                                            # nobody hangs
	for n in [1, 2]:
		open(n); var worst := 0.0; var done := {}
		for e: String in List.ALL:
			for sd in 3:
				enter(e, "", sd + 1); var t := 0.0; for m in men: m.me.most = 150.0; m.me.life = 150.0; m.me.kit.gold = 40; m.input.bot = Bot.new(m, {"seed": sd + 7})
				var what := ""
				while men[0].path.size() == 1 and t < 90.0: what = str(men[0].events.scene.state()); run_(0.2, func(): for m in men: m.input.bot.drive(m.input, DT); m.me.life = maxf(m.me.life, 60.0)); t += 0.2
				worst = maxf(worst, t); done[e] = done.get(e, []) + [what]; for m in men: m.input.bot = null; m.input.release("attack")
		ok("bots, %d of them: they do something and go on" % n, worst < 88.0, "longest %.0f s, %s" % [worst, done])
