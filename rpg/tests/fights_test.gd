extends SceneTree
## The laws of a fight: tools/gd.sh 58 -s tests/fights_test.gd     solid bodies, edges that hold, crowds one can read, blows from behind that are announced, the dead soldier's shield. Prints OK or FAIL for each.
const World := preload("res://tools/sim_world.gd")
const Parts := preload("res://tools/sim_parts.gd")
const Play := preload("res://game/play.gd")
const Input_ := preload("res://core/input.gd")
const Table := preload("res://game/table.gd")
const Run := preload("res://game/run.gd")
const Book := preload("res://game/book.gd")
const Eyes := preload("res://tools/sim_eyes.gd")
const DT := 1.0 / 30.0
var play: Node
var input: Node
var look: Node
var bad := 0
var heard := []

func ok(what: String, yes: bool, more := "") -> void:
	if not yes: bad += 1
	print("OK   " if yes else "FAIL ", what, "  ", more)
func run_(s: float, each := Callable()) -> void:
	for i in roundi(s / DT):
		World.clock += roundi(DT * 1000); play.tick(DT); if each.is_valid(): each.call()
func room(shape: String, cls := "knight") -> void:               # a run that begins with this shape, emptied
	for sd in range(1, 4000):                                        # the second room is a small one
		var o: Array = Run.offers(sd, [1])
		for i in o.size():
			if o[i].shape != shape: continue
			play.cls = cls; play.begin(sd); play._enter([1, i + 1], true); play.host.enter(); play.me.life = 9999.0; play.me.most = 9999.0; play.cards = {}; play.due.clear()
			for m in play.monsters.values(): m.free()
			play.monsters.clear(); play.host.waves = []; play.host.set_phase("fight"); play.host._wave_t = -999.0; input.move = Vector2.ZERO; return
	print("no run begins with ", shape); bad += 1
func put(kind: String, p: Vector3, state := "idle") -> Node:
	p.y = play.solid.floor_at(p); var m: Node = play.host._new(kind, p, 0.0, "", 1.0); m.enter(state); return m
func hero(p: Vector3, yaw := 0.0) -> void: p.y = play.solid.floor_at(p); play.me.place(p, yaw); play.me.pitch = 0.0; play.me.v = Vector3.ZERO; play.me._thrown = 0.0; play.me._shove = Vector3.ZERO
func middle() -> Vector3:                                        # an open place
	var i: Rect2 = play.room.inner; var c := Vector3(i.get_center().x, 0, i.get_center().y); var l: Array = play.host.places(); l = l.filter(func(q): return play.solid.fits(q, 1.6) and absf(q.y) < 0.1); l.sort_custom(func(a, b): return a.distance_to(c) < b.distance_to(c)); return l[0]
func middle_of_pit() -> Vector3:
	var r: Dictionary = play.room; var c: Vector2 = play.room.inner.get_center(); var best := Vector3.INF
	for i in r.hgt.size(): if r.hgt[i] < -50.0: var q := Vector3((i % r.w + 0.5) * 1.5, 0, (i / r.w + 0.5) * 1.5); if best == Vector3.INF or Vector2(q.x, q.z).distance_to(c) < Vector2(best.x, best.z).distance_to(c): best = q
	return best
func flat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
func tap(n: String) -> void: input.press(n); input.release(n)

func _initialize() -> void: _all.call_deferred()
func _all() -> void:
	Book.on = false; look = Parts.Look.new(); root.add_child(look); input = Input_.new(); input.look = look; root.add_child(input); input.set_process(false); input.set_process_input(false)
	var link := Parts.SimLink.new(); link.open(Parts.Line.new("p0", 0, 0, 0), "TEST", true); link.poll(DT)
	play = Play.new(); play.bare = Parts.Bare.new(); root.add_child(play); play.setup(look, input, link); play.threat.connect(func(p, side, s): heard.append([p, side, s]))
	seed(5)
	_bodies(); _edges(); _crowd(); _behind(); _hollow(); _ends(); _floors()
	print("FIGHTS bad ", bad); quit(bad)

func _bodies() -> void:
	room("nave")
	for kind in Table.KINDS:                                         # walk at it for three seconds, then stand in it
		if kind == "bats": continue
		var c := middle(); for m in play.monsters.values(): m.free()
		play.monsters.clear(); var m := put(kind, c + Vector3(0, 0, -3.4)); m.ice = 99.0; m.rest = 99.0; m.bag = {}; hero(c); input.move = Vector2(0, 1); var least := [9.0]
		run_(2.0, func(): least[0] = minf(least[0], flat(play.me.p, m.p)); m.ice = 99.0)
		var l := flat(play.me.p, m.p); var got: Array = play.blow(play.me.eye(), play.me.forward(), {"reach": 2.7, "arc": 46.0, "dmg": 1.0}); input.move = Vector2.ZERO
		ok("%s: walking at it one stays out and the sword still reaches" % kind, least[0] > Table.near(m.k) - 0.12 and got.has(m), "%.2f m from its middle, body %.2f" % [l, m.k.r])
		hero(m.p + Vector3(0.1, 0, 0.1)); run_(0.4, func(): m.ice = 99.0)
		ok("%s: put into it one is pushed out" % kind, flat(play.me.p, m.p) > Table.touch(m.k) - 0.05, "%.2f m" % flat(play.me.p, m.p))
	for kind in ["hound", "boulder", "it"]:                             # run over, dodging or not
		for dodge in [false, true]:
			var c := middle(); for m in play.monsters.values(): m.free()
			play.monsters.clear(); var m := put(kind, c + Vector3(0, 0, -5.0)); hero(c); m.yaw = PI; m.rest = 99.0
			m.begin({"hound": "charge", "boulder": "roll", "it": "leap"}[kind], c + Vector3(0, 0, 0.3 if kind == "it" else 2.5), [0]); var inside := [0.0, 0.0]
			run_(m.k.moves[{"hound": "charge", "boulder": "roll", "it": "leap"}[kind]].wind - 0.1); if dodge: tap("dodge")
			run_(1.6, func():
				inside[0] = inside[0] + DT if flat(play.me.p, m.p) < m.k.r and m.up < 0.5 else 0.0; inside[1] = maxf(inside[1], inside[0]))
			ok("%s runs over a hero%s: nobody stays inside" % [kind, " who dodges" if dodge else ""], inside[1] < 0.2 and flat(play.me.p, m.p) > Table.touch(m.k) - 0.08, "longest %.2f s, then %.2f m" % [inside[1], flat(play.me.p, m.p)])

func _edges() -> void:
	room("chasm"); var i: Rect2 = play.room.inner; var fell := 0; var near := 0
	for tries in 60:
		var p := Vector3.ZERO
		while true:
			p = Vector3(randf_range(i.position.x, i.end.x), 0, randf_range(i.position.y, i.end.y))
			if absf(play.solid.floor_at(p)) < 3.0 and play.solid.fits(Vector3(p.x, play.solid.floor_at(p), p.z), 0.4) and range(8).any(func(a): return play.solid.floor_at(p + Vector3(cos(a * TAU / 8), 0, sin(a * TAU / 8)) * 1.0) < -50.0): break
		hero(p, randf() * TAU)
		for k in 6:
			input.move = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized(); play.me.yaw = randf() * TAU
			run_(0.5); near += 1; if play.me.p.y < -1.5: fell += 1; break
	ok("walking about at the edge of a pit one never falls", fell == 0, "%d falls in %d walks" % [fell, near])
	var down := 0; var all := 0
	for tries in 200:
		var p := Vector3(randf_range(i.position.x, i.end.x), 0, randf_range(i.position.y, i.end.y)); if absf(play.solid.floor_at(p)) > 3.0 or not play.solid.fits(Vector3(p.x, play.solid.floor_at(p), p.z), 0.4): continue
		var yaw := randf() * TAU; var d := Vector3(-sin(yaw), 0, -cos(yaw)); if play.solid.floor_at(p + d * 1.2) > -50.0 or play.solid.floor_at(p + d * 2.4) > -50.0: continue
		hero(p, yaw); input.move = Vector2(0, 1); play.me._dodges = 1.0; tap("dodge"); all += 1; var seen := [false]; run_(1.2, func(): if play.me.p.y < -1.5: seen[0] = true)
		down += int(seen[0])
	input.move = Vector2.ZERO; ok("a dodge into the pit still falls", all > 3 and down > all / 2, "%d of %d" % [down, all])
	var again := 0; var times := 0                                 # keeps walking on into the pit after it has put him back
	for tries in 400:
		var p := Vector3(randf_range(i.position.x, i.end.x), 0, randf_range(i.position.y, i.end.y)); if absf(play.solid.floor_at(p)) > 3.0 or not play.solid.fits(Vector3(p.x, play.solid.floor_at(p), p.z), 0.4): continue
		var yaw := randf() * TAU; var d := Vector3(-sin(yaw), 0, -cos(yaw)); if play.solid.floor_at(p + d * 1.2) > -50.0 or play.solid.floor_at(p + d * 2.4) > -50.0: continue
		hero(p, yaw); input.move = Vector2(0, 1); play.me._dodges = 1.0; tap("dodge"); var n := [0, false]
		run_(3.0, func(): var deep: bool = play.me.p.y < -1.5; n[0] += int(deep and not n[1]); n[1] = deep)
		if n[0] > 0: times += 1; again += n[0] - 1
	input.move = Vector2.ZERO; ok("who has fallen comes back on firm ground and does not fall twice", times > 3 and again == 0, "%d more falls after %d" % [again, times])
	var over := [0.0]; var stays := 0; var from := middle_of_pit(); var stands: Array = play.host.places().filter(func(q): return flat(q, from) > 6.5 and flat(q, from) < 12.0); stands.shuffle()
	for q: Vector3 in stands.slice(0, 8):
		hero(q); var w: Node = put("watcher", from); w.p.y = 0.0; w.hp = 9999.0; over[0] = 0.0
		run_(12.0, func(): play.me.life = 9999.0; if play.solid.floor_at(w.p) < -50.0: over[0] += DT)
		stays += int(over[0] > 5.0); w.free(); play.monsters.clear()
	ok("what flies does not stay over the pit, out of reach", stands.size() > 3 and stays == 0, "%d of %d" % [stays, mini(8, stands.size())])

func _crowd() -> void:
	for where in ["open", "corner"]:
		room("nave"); var c := middle(); var yaw := 0.0
		if where == "corner":
			var i: Rect2 = play.room.inner; c = play.solid.resolve(Vector3(i.position.x + 0.7, 0, i.end.y - 0.7), 0.34); yaw = atan2(c.x - i.get_center().x, c.z - i.get_center().y)
		hero(c, yaw); var l := []
		for j in 7:
			var a := yaw + (j - 3) * 0.35; l.append(put(["slime", "hollow", "slimelet"][j % 3], play.solid.resolve(c + Vector3(-sin(a), 0, -cos(a)) * (4.5 + j % 3), 0.7)))
		var n := {"f": 0.0, "in": 0.0, "all": 0.0, "most": 0, "mix": 0.0, "pairs": 0.0, "near": 0.0}
		run_(3.0); if OS.get_cmdline_user_args().has("v"): for z in 6: run_(1.0); print(play.me.p, " ", play.me.yaw, " ", l.map(func(m): return "%s %s turn %s %.1f rest %.1f slot %s far %.1f off %.1f" % [m.kind, m.state, m.turn, m.turn_t, m.rest, m.slot != Vector3.INF, flat(m.p, c), Eyes.off(c, yaw, m.p)]))
		run_(12.0, func():
			n.f += 1; var s := 0
			for a in l:
				s += int(a.state in ["wind", "strike"]); n.all += 1; n["in"] += float(Eyes.off(play.me.p, play.me.yaw, a.p) < Eyes.WIDE + 5.0); if flat(a.p, play.me.p) < 2.6: n.near += 1
				for b in l: if a.id < b.id: n.pairs += 1; n.mix += float(flat(a.p, b.p) < (a.k.r + b.k.r) * 0.85)
			n.most = maxi(n.most, s))
		ok("%s: seven stand where one sees them" % where, n["in"] / n.all > 0.9, "%.0f%% in view, %.1f of 7 closer than 2.6 m" % [100.0 * n["in"] / n.all, n.near / n.f])
		ok("%s: at most two strike" % where, n.most <= 2, str(n.most)); ok("%s: they do not stand in each other" % where, n.mix / n.pairs < 0.02, "%.1f%%" % (100.0 * n.mix / n.pairs))
		if where == "corner":
			play.me._dodges = 1.0; input.move = Vector2(0, 1); tap("dodge"); run_(1.2); input.move = Vector2.ZERO
			ok("out of the corner by one dodge and a second of running", flat(play.me.p, c) > 2.5, "%.1f m" % flat(play.me.p, c))

func _behind() -> void:
	room("nave"); var c := middle(); hero(c); heard.clear(); var m := put("hound", c + Vector3(0.6, 0, 4.0)); m.yaw = 0.0; m.rest = 99.0; m.begin("snap", c + Vector3(0, 0, 1.5)); run_(0.1)
	ok("a blow from behind is announced with its side", heard.size() == 1 and absf(heard[0][1]) > 2.5 and heard[0][2] > 0.3 and play.threats.size() == 1, str(heard)); run_(1.0); ok("and the mark goes away", play.threats.is_empty())
	heard.clear(); hero(c); m.p = c + Vector3(0, 0, -3.0); m.yaw = PI; m.begin("snap", c + Vector3(0, 0, -1.4)); run_(0.1); ok("one before my eyes is not", heard.is_empty())

func _hollow() -> void:
	room("nave"); var c := middle(); hero(c); var m := put("hollow", c + Vector3(0, 0, -2.0)); m.yaw = PI; m.rest = 99.0; run_(0.3); var was: float = m.hp
	play.me.strike(m, 20.0, Vector3(0, 0, -1), 0); run_(0.1); ok("the shield takes a blow from the front", was - m.hp < 5.0, "%.0f of 20" % (was - m.hp))
	play.me.strike(m, 20.0, Vector3(0, 0, -1), Table.HEAVY); run_(0.1); was = m.hp; ok("a heavy one opens it", m.state == "open", m.state)
	play.me.strike(m, 20.0, Vector3(0, 0, -1), 0); run_(0.1); ok("and then it hurts", was - m.hp > 15.0, "%.0f of 20" % (was - m.hp))
	run_(2.0); was = m.hp; for i in 40: play.me.strike(m, 20.0, Vector3(0, 0, -1), 0); run_(0.1); if m.state == "open": break
	ok("many light ones open it as well", m.state == "open", "after %.0f life" % (was - m.hp))
	for fire in [false, true]:
		var back := 0; var twice := 0
		for i in 24:
			for x in play.monsters.values(): x.free()
			play.monsters.clear(); var q := put("hollow", c + Vector3(0, 0, -2.0)); q.rest = 99.0; run_(0.05); q.struck(500.0, Vector3.ZERO, "p0", Table.FIRE if fire else 0); run_(4.4)
			if not play.monsters.is_empty(): back += 1; var y: Node = play.monsters.values()[0]; y.struck(500.0, Vector3.ZERO, "p0", 0); run_(3.4); twice += int(not play.monsters.is_empty())
		ok("burned they stay down" if fire else "some get up again, once", (back == 0 if fire else back > 3 and back < 16) and twice == 0, "%d of 24, twice %d" % [back, twice])

func _ends() -> void:                                             # no fight goes on for ever
	room("nave"); var c := middle(); hero(c); put("slime", c + Vector3(0, 0, -6.0)).rest = 99.0; play.host.waves = [{"slime": 2}, {"slime": 2}]; play.host._wave_t = 0.0
	run_(1.0); var before: int = play.host.waves.size(); play.host.since = Table.TOO_LONG + 45.0; run_(0.1); ok("after %d s what has not come yet stays away and every blow counts for more" % Table.TOO_LONG, absf(play.late() - 2.0) < 0.1 and before == 2 and play.host.waves.is_empty() and play.monsters.size() == 1, "%d waves, then %d" % [before, play.host.waves.size()])
	room("nave"); hero(c); var m: Node = play.host._new("slime", c + Vector3(0, 0, -6.0), 0.0, "loud", 1.0); m.enter("idle"); m.rest = 9999.0; var n := [0, ""]
	run_(80.0, func(): play.me.life = 9999.0; var w: String = m.blow.get("what", ""); n[0] += int(w == "call" and n[1] != "call"); n[1] = w; for x in play.monsters.values(): if x != m: play.monsters.erase(x.id); x.free())
	ok("a loud one is hoarse after four calls", n[0] == 4, "%d calls in 80 s" % n[0])

## Deeper down: every room behind every door is made of what exists, the King has an order for each of his parts, the first rooms are gentle
func _floors() -> void:
	var wrong := []; var elites := [0, 0, 0]; var rooms := [0, 0, 0]; var seen := [{}, {}, {}]; var rng := RandomNumberGenerator.new(); rng.seed = 3
	for sd in 60:
		var path := []
		while true:
			var o: Array = Run.offers(sd, path)
			if o.is_empty(): break
			for d in o:
				rooms[d.floor] += 1; elites[d.floor] += int(d.kind == "elite")
				for w in d.waves + ([d.ambush] if d.has("ambush") else []):
					for what in w:
						var q := String(what).split(":"); if not Table.READY.has(q[0]) or (q.size() > 1 and not Table.RULES.has(q[1])) or w[what] < 1: wrong.append(what)
				if d.kind in ["fight", "elite"] and not d.large: seen[d.floor][JSON.stringify(d.waves)] = true
			path.append(rng.randi_range(1, o.size()))
		if path.size() != Run.ROOMS * Run.FLOORS: wrong.append("the run ends after %d rooms" % path.size())
	ok("every room of every floor can be filled", wrong.is_empty(), str(wrong.slice(0, 4)))
	ok("a deeper floor has its own fights", seen[1].keys().all(func(x): return not seen[0].has(x)) and seen[2].keys().all(func(x): return not seen[1].has(x)), "%d %d %d kinds of them" % [seen[0].size(), seen[1].size(), seen[2].size()])
	ok("and more elites", float(elites[1]) / rooms[1] > float(elites[0]) / rooms[0], "%.2f %.2f %.2f of the doors" % [float(elites[0]) / rooms[0], float(elites[1]) / rooms[1], float(elites[2]) / rooms[2]])
	var known: Array = Table.MONSTERS.it.moves.keys(); var strange := []
	for f in Table.KING:
		if f.has("order") and f.order.size() != 3: strange.append("parts")
		for part in f.get("order", []): for w in part: if not known.has(String(w).trim_suffix("2").trim_suffix("+")): strange.append(w)
	ok("the King knows his orders", Table.KING.size() == Run.FLOORS and strange.is_empty(), str(strange))
	ok("the first rooms are gentle", Table.harder(1, 0) < Table.harder(4, 0) * 0.6 and Table.harder(2, 0) < Table.harder(4, 0) * 0.7 and Table.harder(1, 1) > Table.harder(8, 0))
