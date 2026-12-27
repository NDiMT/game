extends SceneTree
## Whole runs with bots, without pictures, as fast as it goes:   tools/gd.sh 58 -s tools/sim.gd -- cls=knight,mage runs=5 seed=1
##   cls=a[,b..] one player each   floors=1   lag= jitter= (ms one way) loss= (0..1)   teeth=0 (what is unlocked)   skill=1 (bots: 0.6 bad .. 1.4 good)   pick=random|good|id+id+..   loot=0 (takes nothing from the floor, buys nothing)   secs=1500 (longest run)   kit=id+id+w:mace:-:1 (what one begins with)
##   late=<s> the last one comes later   quit=<s> the host goes   hop=<s> somebody leaves and somebody else comes every so often   agree=1 checks that all believe the same   v=1 talks   eyes=1 counts what a player would see (tools/sim_eyes.gd)
##   from=9 kits=/x.runs   begins behind the door of the King of floor 1 (18: of floor 2) with what the winners written down there carried (tools/tune.mjs keep=)   floors=2 ends after floor 2
##   way=turtle|tap|mash|neck|pulse|burst|plain|good   how a knight uses the shield (game/bot.gd)
##   green=1  a beginner on a touch screen: late, aims badly, never dodges   until=2 ends well when so many rooms are done   (floors= counts from the top: floors=1 ends with the first King)
## Prints one line RUN {json} for each run; tools/tune.mjs adds them up.
const World := preload("res://tools/sim_world.gd")
const Parts := preload("res://tools/sim_parts.gd")
const Play := preload("res://game/play.gd")
const Input_ := preload("res://core/input.gd")
const Bot := preload("res://game/bot.gd")
const Book := preload("res://game/book.gd")
const Run := preload("res://game/run.gd")
const Eyes := preload("res://tools/sim_eyes.gd")
var a := {}
var men := []                                                  # [{id, cls, play, input, look, link, bot}]
var runs := 0
var seed_ := 1
var t := 0.0
var _n := 0
var log := {}
var _quiet := 0.0
var _calmest := 0.0
var _room := -1
var _room_t := 0.0
var _phase := ""
var _bad := []
var _wall := 0
var DT := 1.0 / 30.0
var eyes: RefCounted
var bank := {}                                                 # party -> [[kit.pack(), ...] of a run that was won, ...]

func _initialize() -> void:
	for s in OS.get_cmdline_user_args(): var k := s.split("=", true, 1); a[k[0]] = k[1] if k.size() > 1 else "1"
	Book.on = false; Book._read().teeth = int(a.get("teeth", "0")); seed_ = int(a.get("seed", "1")); DT = 1.0 / float(a.get("fps", "30")); _wall = Time.get_ticks_msec()
	if a.has("kits"):
		for l in FileAccess.get_file_as_string(a.kits).split("\n"):
			if not l.begins_with("RUN "): continue
			var r: Dictionary = JSON.parse_string(l.substr(4)); if r.end != "won": continue
			if not bank.has(r.cls): bank[r.cls] = []
			bank[r.cls].append(range(r.kits.size()).map(func(i): return r.kits["p%d" % i]))

func add(i: int, cls: String) -> void:
	var m := {"id": "p%d" % _n, "cls": cls}; _n += 1
	m.look = Parts.Look.new(); root.add_child(m.look); m.input = Input_.new(); m.input.look = m.look; root.add_child(m.input); m.input.set_process(false); m.input.set_process_input(false)
	m.link = Parts.SimLink.new(); m.play = null; men.append(m)
	m.link.open(Parts.Line.new(m.id, float(a.get("lag", "0")), float(a.get("jitter", "0")), float(a.get("loss", "0"))), "SIMU", i == 0)
func ready_man(m: Dictionary) -> void:                           # as main.gd does it
	m.play = Play.new(); m.play.bare = Parts.Bare.new(); m.play.cls = m.cls; root.add_child(m.play); m.play.setup(m.look, m.input, m.link); m.input.on = false; m.play.called = m.id
	for s in m.link.seats: m.play._seated(s)
	m.bot = Bot.new(m.play, {"skill": float(a.get("skill", "1")), "pick": a.get("pick", "random"), "green": a.has("green"), "way": a.get("way", ""), "loot": a.get("loot", "1") == "1", "seed": hash([seed_, m.id])}); m.input.bot = m.bot
	m.play.news.connect(_news.bind(m)); m.play.got.connect(func(id, _f): log.picks.append(m.id + ":" + id); _calmest = maxf(_calmest, _quiet); _quiet = 0.0); m.play.dropped.connect(func(d): log.found[d.rare] += 1); m.play.number.connect(func(_p, n, _h): log.dealt[m.id] = log.dealt.get(m.id, 0) + n)
	if m.link.is_host():
		m.play.begin(seed_)
		if a.has("from"):
			var p := []; for i in int(a.from) + 1: p.append(1 + hash([seed_, i]) % Run.offers(seed_, p).size())
			m.play._enter(p, false); m.play.host.enter()
	for id in str(a.get("kit", "")).split("+", false): m.play.me.take(id)
func dress(m: Dictionary) -> void:                              # what somebody who comes from the floor above carries, and the King's thanks
	m.dressed = true
	var who: String = a.get("cls", "knight"); if not bank.has(who): who = m.cls                       # nobody has won like that: as one who won alone
	if not bank.has(who): return
	var l: Array = bank[who]; var k: Array = l[seed_ % l.size()][int(m.id.substr(1)) if who.contains(",") else 0]; var me: Node = m.play.me
	me.become(m.cls); for id in k[1]: me.take(id)
	me.take(k[2]); me.kit.gold = int(k[3]) + 60; me.life = me.most * 0.9; m.play.cards = {}; m.play.due.assign([{"why": "item", "luck": 3}, {"why": "skill", "luck": 2}])
func remove(m: Dictionary) -> void:
	men.erase(m); m.link.close(); m.play.close(); m.input.queue_free(); m.look.queue_free()

func start() -> void:
	World.bus.clear(); men.clear(); _n = 0; World.clock = 0; seed(seed_); t = 0.0; _room = -1; _phase = ""; _quiet = 0.0; _calmest = 0.0; _bad = []; eyes = Eyes.new() if a.has("eyes") else null
	log = {"seed": seed_, "cls": a.get("cls", "knight"), "picks": [], "rooms": [], "deaths": [], "dealt": {}, "doors": [], "forge": {}, "purse": {}, "found": [0, 0, 0, 0, 0], "from": int(a.get("from", "0"))}
	var c: PackedStringArray = a.get("cls", "knight").split(","); for i in c.size() - (1 if a.has("late") else 0): add(i, c[i])

func _news(kind: String, args: Array, m: Dictionary) -> void:
	if kind == "fell" and m.link.is_host(): log.deaths.append([m.play.step(), args[0], m.play.spec.kind, m.play.spec.lead])
	if kind in ["dead", "wake", "hits", "clear", "atk", "cast", "chest"] and m == men[0]: _calmest = maxf(_calmest, _quiet); _quiet = 0.0

func _process(_d: float) -> bool:
	if men.is_empty():
		if runs >= int(a.get("runs", "1")): return true
		runs += 1; start()
	var stop := Time.get_ticks_msec() + 200
	while Time.get_ticks_msec() < stop and not men.is_empty():
		if not turn(): break
	return false

func turn() -> bool:
	t += DT; World.clock += roundi(DT * 1000.0)
	for m in men:
		if m.play == null:
			m.link.poll(DT)
			if m.link.status == "in": ready_man(m)
			continue
		if a.has("from") and not m.has("dressed") and m.play.path.size() > int(a.from): dress(m)
		m.bot.drive(m.input, DT); m.play.tick(DT)
		if eyes: eyes.look(m.play, m.id, DT)
	var p: Node = men[0].play
	if p == null or p.room.is_empty(): return true
	_quiet += DT; _people()
	if p.step() != _room:
		if _room >= 0: log.rooms[-1].append(snappedf(_room_t, 0.1)); log.doors.append([p.path[-1], p.spec.kind, p.spec.pay, p.spec.risk])
		_room = p.step(); _room_t = 0.0; _calmest = maxf(_calmest, _quiet); _quiet = 0.0; log.rooms.append([p.spec.kind, p.spec.shape, p.spec.lead, 0.0, 0.0, roundi(p.me.life / p.me.most * 100)])
	_room_t += DT
	if p.spec.kind == "forge" and p.events.scene and men.all(func(m): return m.play and m.play.step() == _room): log.forge[str(_room)] = [p.events.scene.knelt.size(), men.reduce(func(n, m): return n + m.play.wall.filter(func(w): return w.sold).size(), 0), snappedf(_room_t, 0.1), men.map(func(m): return m.play.wall.map(func(w): return w.id))]
	if p.spec.kind == "forge" and not log.purse.has(str(_room)): log.purse[str(_room)] = p.me.kit.gold
	if p.phase == "fight": log.rooms[-1][3] += DT
	if a.has("until") and p.phase == "clear" and p.step() >= int(a.until): finish("won"); return false
	if p.phase == "clear" and _phase in ["fight", "calm"]: log.rooms[-1][4] = _room_t; if p.spec.at == Run.ROOMS and p.spec.floor + 1 >= int(a.get("floors", "1")): finish("won"); return false
	_phase = p.phase
	if p.phase in ["over", "won"]: finish(p.phase); return false
	if t > float(a.get("secs", "1500")):
		if a.has("map"): _map(p)
		finish("stuck"); return false
	if a.has("v") and fmod(t, float(a.v)) < DT: for m in men: if m.play: print("%6.1f %s %s step %d %s/%s p %s life %d cool %s due %d cards %s | %s" % [t, m.id, m.play.phase, m.play.step(), m.play.spec.kind, m.play.spec.shape, m.play.me.p.snapped(Vector3.ONE * 0.1), m.play.me.life, m.play.me.arts.cool.values().map(func(x): return snappedf(x, 0.1)), m.play.due.size(), m.play.cards.get("why", "-"), " ".join(m.play.monsters.values().map(func(x): return "%s:%s:%d@%d,%d" % [x.kind, x.state, x.hp, x.p.x, x.p.z]))])
	if a.has("agree") and fmod(t, 1.0) < DT: _agree()
	return true

func _people() -> void:                                          # who comes and goes
	if a.has("late") and t > float(a.late) and not log.has("late"): log.late = true; add(9, a.cls.split(",")[-1])
	if a.has("quit") and t > float(a.quit) and not log.has("quit"): log.quit = true; remove(men[0])
	if a.has("hop") and fmod(t, float(a.hop)) < DT and t > 5.0:
		if men.size() > 1 and randf() < 0.55: remove(men[randi() % men.size()])
		if men.size() < 4 and randf() < 0.6: add(9, ["knight", "ranger", "mage", "cleric"][randi() % 4])
		log.hops = log.get("hops", 0) + 1

func _agree() -> void:                                          # does everybody live in the same world? Asked once a second, with patience for the line
	var h: Dictionary = {}; for m in men: if m.play and m.link.is_host(): h = m
	if h.is_empty() or men.any(func(m): return m.play == null): return
	for m in men:
		if m == h or m.play.room.is_empty(): continue
		var off := []
		if m.play.path != h.play.path: off.append("path")
		elif m.play.phase != h.play.phase: off.append("phase " + m.play.phase + "/" + h.play.phase)
		else:
			var mine: Array = m.play.monsters.keys(); var his: Array = h.play.monsters.values().filter(func(x): return x.hp > 0.0).map(func(x): return x.id); mine.sort(); his.sort()
			if mine != his: off.append("monsters")
			if m.play.view.things.size() != h.play.view.things.size(): off.append("things")
			for x in m.play.monsters.values(): if h.play.monsters.has(x.id) and x.p.distance_to(h.play.monsters[x.id].p) > 5.0: off.append("place"); break
		if m.link.seats != h.link.seats: off.append("seats")
		m.off = m.get("off", 0) + 1 if off else 0; log.asked = log.get("asked", 0) + 1; log.differ = log.get("differ", 0) + int(not off.is_empty()); log.longest = maxi(log.get("longest", 0), m.off)
		if m.off == 4: _bad.append("%.0fs %s: %s" % [t, m.id, ",".join(off)])

func _map(p: Node) -> void:                                      # map=1: the room as the monsters know it, when a run hangs. h hero, digits half metres of height, . closed
	var n: RefCounted = p.nav; print(p.room.things.map(func(o): return [o.kind, snappedf(o.x, 0.1), snappedf(o.z, 0.1)]), p.solid.shut)
	for z in n.h:
		var l := ""
		for x in n.w:
			var i: int = z * n.w + x; var c := "#" if absf(n.hgt[i]) > 50 else str(roundi(n.hgt[i] * 2)) if n.open[i] else "."
			if n.place(i).distance_to(Vector3(p.me.p.x, 0, p.me.p.z)) < 0.5: c = "h"
			for m in p.monsters.values(): if Vector2(n.place(i).x - m.p.x, n.place(i).z - m.p.z).length() < 0.5: c = "M"
			l += c
		print("%5.1f " % (z * 0.75), l)

func finish(how: String) -> void:
	var p: Node = men[0].play; log.end = how; log.time = roundi(t); log.step = p.step(); log.calmest = snappedf(_calmest, 0.1); log.bad = _bad; log.teeth = p.tally.teeth
	log.rooms[-1].append(snappedf(_room_t, 0.1)); log.where = [p.phase, p.spec.kind, p.spec.shape, p.spec.lead, p.monsters.values().map(func(m): return m.kind + ":" + m.state)]
	log.hurt = {}; log.kits = {}; log.by = {}; log.far = {}; log.biggest = 0; log.left = p.monsters.values().map(func(m): return ceili(m.hp)).reduce(func(x, y): return x + y, 0)
	for m in men:
		if m.play == null: continue
		for k in m.play.me.hurt_how: log.hurt[k] = roundi(log.hurt.get(k, 0) + m.play.me.hurt_how[k])
		log.kits[m.id] = m.play.me.kit.pack(); log.by[m.id] = m.play.me.dealt_by; log.far[m.id] = snappedf(m.play.me.far_sum.x / maxf(1.0, m.play.me.far_sum.y), 0.1); log.biggest = maxi(log.biggest, m.link.biggest)
	log.gear = {}; for m in men: if m.play: log.gear[m.id] = m.play.fallen.total
	if eyes: eyes.n.dug = p.host.dug; log.eyes = eyes.n
	log.wall = Time.get_ticks_msec() - _wall; _wall = Time.get_ticks_msec(); print("RUN ", JSON.stringify(log)); seed_ += 1
	for m in men.duplicate(): remove(m)
