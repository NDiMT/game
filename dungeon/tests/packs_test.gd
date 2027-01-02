extends SceneTree
## Large places: tools/gd.sh 58 -s tests/packs_test.gd     who lives there, how they wake, call, lose you and go home, the three ways to clear one, how much of it travels, what a fight costs. Prints OK or FAIL for each. ms=1: only the last
const World := preload("res://tools/sim_world.gd")
const Parts := preload("res://tools/sim_parts.gd")
const Play := preload("res://game/play.gd")
const Input_ := preload("res://core/input.gd")
const Table := preload("res://game/table.gd")
const Run := preload("res://game/run.gd")
const Room := preload("res://world/room.gd")
const Packs := preload("res://game/packs.gd")
const Book := preload("res://game/book.gd")
const Pack := preload("res://net/pack.gd")
const Bot := preload("res://game/bot.gd")
const DT := 1.0 / 30.0
var play: Node
var input: Node
var look: Node
var bad := 0

func ok(what: String, yes: bool, more := "") -> void:
	if not yes: bad += 1
	print("OK   " if yes else "FAIL ", what, "  ", more)
func run_(s: float, each := Callable()) -> void:
	for i in roundi(s / DT): World.clock += roundi(DT * 1000); play.tick(DT); if each.is_valid(): each.call()
func enter(shape: String, task := "packs", at := 4, seed_ := 1) -> void:      # a place as the run would describe it
	var spec := {"shape": shape, "seed": seed_, "kind": "fight", "step": at, "floor": 0, "at": at, "exits": 3, "lead": "hollow", "waves": [], "pay": "", "luck": 0, "purse": 0, "risk": 1, "dark": false, "large": true, "task": task}
	var past: Array = [{"shape": "start", "seed": 1, "kind": "start", "step": 0, "floor": 0, "at": 0, "exits": 3, "lead": "", "waves": [], "pay": "", "luck": 0, "purse": 0, "risk": 0, "dark": false}]
	for i in at: past.append(spec)
	play.seed_ = 900000 + seed_; var path := []; for i in at: path.append(1)
	Run._known[str(play.seed_, path)] = past; play._next = {}; play._enter(path, true); play.host.enter(); play.me.life = 9999.0; play.me.most = 9999.0; input.move = Vector2.ZERO
func hero(p: Vector3, yaw := 0.0) -> void: p.y = play.solid.floor_at(p); play.me.place(p, yaw); play.me.v = Vector3.ZERO
func pack(i: int) -> Array: return play.monsters.values().filter(func(m): return m.pack_ == i and m.hp > 0.0)
func first(but := []) -> int:                                    # the first place somebody lives in
	for i in play.den.packs.size(): if not pack(i).is_empty() and not but.has(i): return i
	return -1
func up(l: Array) -> int: return l.filter(func(m): return m.aware()).size()
func alone(keep: Array) -> void: for m in play.monsters.values(): if not keep.has(m.pack_): play.monsters.erase(m.id); m.free()

func _initialize() -> void: _all.call_deferred()
func _all() -> void:
	Book.on = false; look = Parts.Look.new(); root.add_child(look); input = Input_.new(); input.look = look; root.add_child(input); input.set_process(false); input.set_process_input(false)
	var link := Parts.SimLink.new(); link.open(Parts.Line.new("p0", 0, 0, 0), "TEST", true); link.poll(DT)
	play = Play.new(); play.bare = Parts.Bare.new(); root.add_child(play); play.setup(look, input, link); play.begin(1); seed(5)
	if not OS.get_cmdline_user_args().has("ms=1"): _course(); _traps(); _people(); _wakes(); _home(); _ends(); _travels()
	_costs(); print("PACKS bad ", bad); quit(bad)
func big() -> Array: return Room.shapes_for("fight").filter(func(s): return Packs.large(s))

func _course() -> void:
	var fights := [99, 0]; var larges := [99, 0]; var two := 0; var last := 0; var n := 0
	for sd in 40:
		var path := []; var f := 0; var l := 0; var calm := 0; var rng := RandomNumberGenerator.new(); rng.seed = sd
		for i in Run.ROOMS: var o: Array = Run.offers(sd, path); var k := rng.randi_range(1, o.size()); path.append(k); var d: Dictionary = o[k - 1]; var q: bool = not d.kind in ["fight", "elite", "boss"]; f += int(d.kind in ["fight", "elite"]); l += int(d.large); calm = calm + 1 if q else 0; two += int(calm > 1); last += int(d.kind == "boss" and i == Run.ROOMS - 1); n += 1
		fights = [mini(fights[0], f), maxi(fights[1], f)]; larges = [mini(larges[0], l), maxi(larges[1], l)]
	ok("a floor: 4 to 5 fights, 3 of them in large places, never two quiet ones after each other, the King last", fights[0] >= 4 and fights[1] <= 5 and larges == [3, 3] and two == 0 and last == 40 and Run.COURSE.size() == Run.ROOMS, "fights %s large %s" % [fights, larges])
	ok("said in five words", Packs.WORDS.values().all(func(w): return w.split(" ").size() <= 5))

## Ground from which no way leads on: a hero who drops in there stays there
func _traps() -> void:
	for s in big():
		var worst := 0; var where := ""
		for sd in 3:
			enter(s, "packs", 4, sd); var n: RefCounted = play.nav; n.step(); var f: PackedInt32Array = n.field(n.near(Room.from_door(Room.door(play.room, 1), Vector3(0, 0, -1.6)))); var a: int = n.near(Room.from_door(Room.door(play.room, 0), Vector3(0, 0, -1.6))); var from := {a: true}; var ring := [a]; var shut := []
			while not ring.is_empty():
				var next := []
				for i: int in ring:
					if f[i] >= 1 << 30: shut.append(i)
					for j: int in [i - 1, i + 1, i - n.w, i + n.w]: if not from.has(j) and n.open[j] and n.hgt[j] - n.hgt[i] < 0.5: from[j] = true; next.append(j)
				ring = next
			if shut.size() > worst: worst = shut.size(); where = "%d cells about %s" % [worst, n.place(shut[0])]
		ok("%s: no hole without a way out" % s, worst == 0, where)

func _people() -> void:
	for s in big():
		var n := []; var wrong := []; var kinds := []
		for i in 6:
			enter(s, ["packs", "roots", "key"][i % 3], 1 + i, i + 1); var l: Array = play.monsters.values(); var roots := l.filter(func(m): return m.kind == "grave").size(); n.append(l.size() - roots); var by := {}
			var start: Vector3 = Room.from_door(Room.door(play.room, 0), Vector3(0, 0, -1.6))
			for m in l:
				by[m.pack_] = by.get(m.pack_, []) + [m.kind]
				if not play.solid.fits(m.p, m.k.r * 0.9): wrong.append(m.kind + " in a wall")
				if not play.nav.reach(start, m.p): wrong.append(m.kind + " out of reach")
				if m.p.distance_to(start) < 7.0: wrong.append("%s at the door %.1f" % [m.kind, m.p.distance_to(start)])
				for o in l: if o.id > m.id and o.p.distance_to(m.p) < (o.k.r + m.k.r) * 0.9: wrong.append("in each other")
			kinds.append(by.values().map(func(x): return JSON.stringify(x)).reduce(func(a, b): a[b] = true; return a, {}).size())
			if roots != (3 if play.den.task == "roots" else 0): wrong.append("%d roots" % roots)
			if l.filter(func(m): return m.bearer).size() != int(play.den.task == "key"): wrong.append("bearers")
		ok("%s: 8 to 14 live there, each where one can stand and get to" % s, n.min() >= 8 and n.max() <= 14 and wrong.is_empty(), "%s %s, %d..%d different packs" % [n, wrong.slice(0, 5), kinds.min(), kinds.max()])

func _wakes() -> void:
	var one := 0; var all := 0; var called := 0; var asleep := 0; var most := [0]
	for s in big():
		for i in 3:
			enter(s, "packs", 6, i + 3); play.me.unseen = 999.0; hero(play.den.packs[-1].at); run_(1.0); all += 1; asleep += int(up(play.monsters.values()) == 0)
			var i0: int = first(); var a: Array = pack(i0); a[0].struck(1.0, Vector3.ZERO, "p0"); run_(1.6); one += int(up(pack(first())) == pack(first()).size() and up(play.monsters.values()) == pack(first()).size())
			for m in pack(first()): m.lost_t = -99.0
			run_(3.5); var more := up(play.monsters.values()) - pack(first()).size(); called += int(more > 0); run_(10.0, func(): most[0] = maxi(most[0], play.host.awake()))
	ok("one wakes, and only its pack with it", one == all and asleep == all, "%d of %d" % [one, all]); ok("a call brings the next pack, sometimes, and never a third", called > 0 and most[0] <= Table.AWAKE + 1, "%d of %d calls, at most %d awake" % [called, all, most[0]])
	enter(big()[0], "packs", 6, 3); play.me.unseen = 999.0; var m: Node = pack(first())[0]; play.host.noise(m.p + Vector3(6, 0, 0), 26.0, 1.7); run_(1.5); var near := up(pack(first())); enter(big()[0], "packs", 6, 3); play.me.unseen = 999.0; m = pack(first())[0]; play.host.noise(m.p + Vector3(15, 0, 0), 26.0, 1.7); run_(0.3); ok("a keg wakes who is near, others lift their heads", near > 0 and up(pack(first())) == 0 and m.suspicious > 0.1, "%d, %.2f" % [near, m.suspicious])
	var walk := 0; enter(big()[0], "packs", 6, 3)
	for i in 5: play.me.unseen = 0.0; m = pack(first())[0]; alone([first()]); hero(m.p - m.forward() * 5.0); run_(1.0); walk += up(play.monsters.values())
	ok("behind their backs one can stand", walk == 0, str(walk))
	var round_ := false; var far := 0.0
	for s in big():
		enter(s, "packs", 6, 3); play.me.unseen = 999.0
		for i in play.den.packs.size(): if play.den.packs[i].habit == "patrol" and not pack(i).is_empty(): var w: Node = pack(i)[0]; var from: Vector3 = w.p; run_(20.0); far = maxf(far, w.p.distance_to(from)); round_ = true; break
	ok("a patrol walks its round", round_ and far > 6.0, "%.0f m" % far)

func _home() -> void:
	var back := 0; var all := 0; var calm := 0; var where := []
	for s in big():
		enter(s, "packs", 4, 2); var one := first(); alone([one]); play.me.unseen = 0.0; var l := pack(one); if l.any(func(m): return m.kind == "boulder"): continue
		hero(play.den.packs[-1].at); play.me.unseen = 999.0; l[0].struck(1.0, Vector3.ZERO, "p0"); run_(4.0); play.me.unseen = 999.0; run_(45.0); all += 1
		var d: Dictionary = play.den.packs[one]; var off: Array = l.filter(func(m): return is_instance_valid(m) and m.hp > 0.0).map(func(m): return minf(m.p.distance_to(m.home), 0.0 if d.habit == "patrol" and not m.aware() else 99.0)); back += int(off.max() < 3.0); calm += int(play.phase == "calm"); where.append(off)
	ok("whoever loses you goes home, and it is quiet again", back == all and calm == all, "%d and %d of %d %s" % [back, calm, all, where])

func _ends() -> void:
	for task in ["packs", "roots", "key"]:
		enter(big()[0], task, 4, 2); play.me.unseen = 999.0; hero(play.den.packs[-1].at); run_(0.5); var words: String = play.task.words; var marks: int = play.marks.size(); var there: int = play.monsters.size()
		for m in play.monsters.values(): if m.hp > 0.0 and (task == "packs" or m.kind == "grave" or m.bearer): m.struck(99999.0, Vector3.ZERO, "p0")
		run_(1.0); if task == "packs": for k in 6: run_(3.0); for m in play.monsters.values(): if m.hp > 0.0 and m.state != "rise": m.struck(99999.0, Vector3.ZERO, "p0")
		run_(0.5); ok("%s: done, and the doors open" % task, play.phase == "clear" and play.monsters.is_empty() and (marks > 0 or task == "packs"), "\"%s\", %d marks, %d were there, now %s %d, %d marks to the doors" % [words, marks, there, play.phase, play.monsters.size(), play.marks.size()])
	enter(big()[1], "packs", 4, 2); for m in play.monsters.values(): if m.pack_ > first([first()]): play.monsters.erase(m.id); m.free()
	play.me.unseen = 999.0; run_(1.0); ok("a mark leads to the last ones", play.marks.size() == 2 and play.marks[0].kind == "pack" and play.marks[0].far > 1.0, str(play.marks.map(func(m): return [m.kind, snappedf(m.side, 0.1), roundi(m.far)])))
	play.host.place_t = Table.HUNT + 1.0; play.me.unseen = 0.0; run_(25.0); ok("after %d s they come by themselves" % Table.HUNT, up(play.monsters.values()) > 0 or play.monsters.is_empty())

func _travels() -> void:
	enter(big()[0], "roots", 6, 2); play.me.unseen = 999.0; hero(play.den.packs[-1].at); var b := []; run_(4.0); run_(4.0, func(): b.append(Pack.encode(play.host.world()).size())); b.sort(); var quiet: int = b[b.size() / 2]; var worst: int = b[-1]; for m in play.monsters.values(): m.enter("idle")
	var full: int = Pack.encode(play.host.world()).size(); ok("who sleeps hardly travels", quiet < 220 and full < 700, "%d monsters: %d bytes asleep (at most %d), %d all awake; %d fit" % [play.monsters.size(), quiet, worst, full, 2900])
	var w: Array = Pack.decode(Pack.encode(play.host.world())); enter(big()[0], "key", 6, 2); play.me.unseen = 999.0; run_(1.0); w = play.host.world(); var n: int = play.monsters.size(); play.host.take_over(w); run_(1.0); ok("another machine goes on with it", play.monsters.size() == n and up(play.monsters.values()) == 0 and play.monsters.values().filter(func(m): return m.bearer).size() == 1 and play.phase == "calm", play.phase)

func _costs() -> void:                                            # one machine, no pictures: what the rules cost with a bot in the middle of it
	var bot := Bot.new(play, {"seed": 3})
	for s in big():
		var us := []; var hot := []; var most := 0; enter(s, "packs", 6, 5); play.nav.step(); input.on = false; var t0 := 0.0
		while t0 < 60.0 and play.phase in ["calm", "fight"]:
			t0 += DT; World.clock += roundi(DT * 1000); bot.drive(input, DT); play.me.life = 9999.0; var t := Time.get_ticks_usec(); play.tick(DT); t = Time.get_ticks_usec() - t; us.append(t); var n: int = play.host.awake(); most = maxi(most, n); if n >= 4: hot.append(t)
		us.sort(); hot.sort(); if hot.is_empty(): hot = [0]
		ok("%s: ms a frame" % s, us[us.size() / 2] < 4000, "half under %.2f, 99 of 100 under %.2f, worst %.1f | four and more awake: half under %.2f, 95 of 100 under %.2f | at most %d awake, %.0f s" % [us[us.size() / 2] / 1000.0, us[int(us.size() * 0.99)] / 1000.0, us[-1] / 1000.0, hot[hot.size() / 2] / 1000.0, hot[int(hot.size() * 0.95)] / 1000.0, most, t0])
	input.move = Vector2.ZERO
