extends Node
## One running game: the world, everybody in it, and who does what in which order. Everything else is reached from here; nobody keeps the state of somebody else.
##   args data time world link input country picture people creatures face sound mystery folk eye me host keep players
##   players   id on the line -> {"who" (of people.json), "name", "p" Vector3, "yaw", "speed", "dead", "lies", "health", "hand" (item), "fig", "token"}; me is in it too
##   state     "title" "build" (the land is being made) "join" (waiting for the host) "play" "over"
##   new_world(who) go(id, who) open_door() join(code, who) leave() pause(on)      ask(args) to the host     later(sec, call)     light_at(p) 0 dark .. 1      nearest(p) -> [id, place] of the living or []
##   events for face, people, sound, mystery:   happened(what, arg):  "dark" "hand" "woke" "slept" "made" "died" "broke" "part" "joined" "left" "over" "no" "learnt" "skill" "outcome" "caught" "guarded" "dodged" "pack_off" "pack_on" "tree_falls" "ate_slop"      dusk_ 0..1 the dark of an outcome
const World := preload("res://core/world.gd")
const Clock := preload("res://core/clock.gd")
const Pack := preload("res://net/pack.gd")
const Link := preload("res://net/link.gd")
const Pockets := preload("res://play/pockets.gd")
const LETTERS := "ABCDEFGHJKLMNPRSTUVWXYZ"
signal happened(what: String, arg: Variant)
var args := {}
var data: RefCounted
var time: RefCounted
var world: RefCounted
var link: RefCounted
var input: Node
var country: Node
var picture: Node
var people: Node
var creatures: Node
var face: Node
var sound: Node
var mystery: Node
var folk: Node
var eye: RefCounted = preload("res://play/eye.gd").new()
var me: RefCounted = preload("res://play/me.gd").new()
var host: RefCounted = preload("res://play/host.gd").new()
var keep: RefCounted
var pockets_rule: RefCounted                                    # empty pockets that know how stacks are made
var players := {}
var state := "title"
var who := "odile"
var paused := false
var rate := 1.0                                                 # the clock runs faster while all sleep
var heavy := {}                                                 # worst ms of each part since the last look
var _later: Array = []
var _my := ""
var _guest := false
var _got := false
var _early: Array = []
var _save := 30.0
var _part := ""
var _turns := {}
var _differ := {}
var _sumat := 0
var _bell := 0.0
var _pages := 0

func setup(a: Dictionary) -> void:
	args = a; pockets_rule = Pockets.new(data); link = Link.new(); link.event.connect(_event); link.left.connect(_left); link.decides.connect(_decides); link.changed.connect(_line); link.parcel.got.connect(_parcel); link.state_fn = _state
func title(q := {}) -> void:                                    # the land behind the title: the newest world, or a new one, so that going on needs no waiting
	_make(int(q.get("seed", args.get("seed", str(randi() & 0xffffff)))), "title")
func _make(s: int, st: String) -> void:
	_clean(); world = World.new(); time = Clock.new(); time.setup(data.day, s); country.setup(s, data, people.pic); world.setup(data, time, country); world.seed_ = s; country.world = world; world.changed.connect(_changed); world.said.connect(_said); world.learnt.connect(_learnt); state = st
func _clean() -> void:
	for k: String in players: if players[k].fig and players[k].fig != me.fig: people.drop(players[k].fig)
	me.drop(); players.clear(); creatures.all.clear(); _later.clear(); _part = ""; rate = 1.0; _differ.clear(); _got = false; if country.pic: country.clear()
	if picture: picture.hurt = 0.0; picture.mind = 0.0; picture.fires([], [])

# ------------------------------------------------------------------ worlds
func new_world(who_: String, name_ := "") -> void:
	who = who_; if state != "title" or not world.log_.is_empty() or world.clock > 0.0: _make(randi() & 0xffffff, "build")
	world.id = "%08x%04x" % [randi(), randi() & 0xffff]; world.name = name_; _guest = false; state = "build"; _alone()
func go(id: String, who_ := "") -> bool:
	var q := World.open(keep.read(id)); if q.is_empty(): return false
	if who_ != "": who = who_
	if state != "title" or world.seed_ != q[3]: _make(q[3], "build")
	world.load_(q); _guest = false; state = "build"; _alone(); return true
func _alone() -> void: world.writes = true; link.close(); link.open(load("res://net/offline.gd").new(), "", true)
func line_() -> RefCounted:                                    # what we speak through: the page's room, or server/relay.js
	var t: RefCounted
	if OS.has_feature("web") and not args.has("relay") and load("res://net/room.gd").here(): t = load("res://net/room.gd").new()
	else: var u: String = args.get("relay", ProjectSettings.get_setting("game/relay", "")); if u == "": return null
	if t == null: t = load("res://net/relay.gd").new(); t.url = args.get("relay", ProjectSettings.get_setting("game/relay", ""))
	return load("res://net/fault.gd").new(t, float(args.get("lag", "0")), float(args.get("jitter", "0")), float(args.get("loss", "0"))) if args.has("lag") or args.has("loss") else t
func open_door(code_ := "") -> String:                          # my world, and friends may come -> the code, or "" when there is no line here
	var t := line_(); if t == null: return ""
	var c := code_.to_upper(); while c.length() < 4: c += LETTERS[randi() % LETTERS.length()]
	link.close(); link.open(t, c, true); return c
func join(code_: String, who_: String) -> bool:
	var t := line_(); if t == null: return false
	who = who_; _clean(); _guest = true; state = "join"; _got = false; _early = []; link.close(); link.open(t, code_.to_upper().strip_edges(), false); return true
func leave() -> void:
	if state in ["play", "over"]: keep_me(); save()
	link.poll(0.0); link.close(); paused = false; input.on = false; title({"seed": world.seed_})
func save() -> void:
	if state not in ["play", "over"] or world.id == "": return
	if is_host(): world.tell("beasts", creatures.save())
	keep.write(world, time.day(world.clock), who); _save = 30.0
func keep_me() -> void: if state == "play": ask(["me", keep.token(), me.record()])
func pause(on: bool) -> void: paused = on
func still() -> bool: return paused and link.peers.is_empty()   # alone the world waits; with friends it goes on
func is_host() -> bool: return link.is_host() or not _guest and link.status != "in"
func who_no(w: String) -> int: return maxi(0, data.ids.get("people", data.people.keys()).find(w))
func who_of(n: int) -> String: var l: Array = data.ids.get("people", data.people.keys()); return l[clampi(n, 0, l.size() - 1)]
func _enter() -> void:                                          # the land stands: in
	_my = link.me; me.setup(self, who); players = {_my: {"who": who, "name": "", "p": me.p, "yaw": 0.0, "speed": 0.0, "dead": false, "lies": false, "health": 100.0, "hand": "", "fig": me.fig, "token": keep.token()}}
	me.restore(world.fact("p:" + keep.token())); creatures.setup(self); if is_host(): creatures.load_(world.fact("beasts"))
	host.setup(self); mystery.setup(self); folk.setup(self); eye.jump(me.p); input.clear(); input.on = true; state = "play" if world.fact("over") == null else "over"; _part = time.part(world.clock); for id: String in link.peers: _seat(id)
	if world.clock < 1.0: me.remark("start")
	happened.emit("joined", _my); link.tell("hello", [who_no(who), keep.token()]); save()

# ------------------------------------------------------------------ the line
func ask(a: Array) -> void: link.tell("do", a, Link.HOST)
func _line() -> void:
	if _my != "" and link.me != _my and players.has(_my): players[link.me] = players[_my]; players.erase(_my); _my = link.me
	if link.status == "failed":
		if state == "join": face.say_("failed", link.why); title({"seed": world.seed_} if world else {})
		elif not _guest: var w: String = link.why; _alone(); face.say_("failed", w)
	elif link.status == "in" and state == "join": link.tell("hello", [who_no(who), keep.token()], Link.HOST)
func _seat(id: String) -> Dictionary:
	if not players.has(id): players[id] = {"who": "odile", "name": "", "p": country.start(), "yaw": 0.0, "speed": 0.0, "dead": false, "lies": false, "health": 100.0, "hand": "", "fig": null, "token": "", "act": 0}
	return players[id]
func _left(id: String) -> void:
	if not players.has(id): return
	if players[id].fig: people.drop(players[id].fig)
	players.erase(id); happened.emit("left", id)
func _decides(id: String) -> void:
	if state in ["join", "title", "build"]: return
	if world: world.writes = id == link.me
	if id == link.me and _guest: _guest = false; world.n += 1000; host.setup(self); creatures._n += 1000; happened.emit("host", id)
	elif id != link.me: _guest = true; keep_me()                  # he may not have heard what the old one still knew
func _event(from: String, kind: String, a: Array) -> void:
	match kind:
		"hello":
			if state not in ["play", "over"] and from != link.me: return
			var q := _seat(from) if state != "join" else {}; if q and a.size() > 1: q.who = who_of(Pack.whole(a[0])); q.token = Pack.text(a[1], 24); if q.fig and from != link.me and q.fig.who != q.who: people.drop(q.fig); q.fig = null
			if is_host() and from != link.me and not link.parcel.busy() and a.size() == 2 and not q.get("has", false): q.has = true; save(); link.parcel.send(from, "all", world.pack()); happened.emit("joined", from)
			elif from != link.me and a.size() == 2 and state == "play" and not is_host(): happened.emit("joined", from)
		"c" when state == "join" and not _got: _early.append([from, a])      # the world is still on its way
		"c": if from != link.me and world and (from == link.host or from == link.me) and a.size() == 4: world.apply(Pack.whole(a[0]), a[1], a[2], Pack.dict(a[3]))
		"do": if is_host() and state in ["play", "over"]: world.writes = true; host.heard(from, a)      # the line may have made me the host a moment before it says so
		"part": if is_host() and a: link.parcel.send(from, "part", world.part(Pack.whole(a[0])))
		"got":
			for s: Variant in Pack.list(a[0]): var q: Array = host.stack(s); if q: _into(q, on_land(Pack.num(a[1]), Pack.num(a[2])) + Vector3.UP * 0.5)
		"wake": if a.size() >= 5 and (me.dead or from == link.host): me.wake(Pack.num(a[0]), Pack.num(a[1]), Pack.num(a[2]), Pack.num(a[3]), Pack.num(a[4])); state = "play"
		"healed": me.meters.health = minf(me.meters.health + clampf(Pack.num(a[0]), 0.0, 60.0), me.most("health"))
		"bite": if a.size() == 6 and state == "play": me.bitten(Pack.text(a[0]), clampf(Pack.num(a[1]), 0.0, 90.0), on_land(Pack.num(a[2]), Pack.num(a[3])), Pack.whole(a[4]), clampf(Pack.num(a[5]), 0.0, 99.0))
		"fell": if a.size() == 4 and me.dead: _outcome(Pack.text(a[0]), Pack.num(a[1]), Pack.num(a[2]), Pack.num(a[3]))
		"pack": var s: Array = host.stack(a[0]); if s: me.got_pack(s, Pack.list(a[1]).map(func(x: Variant) -> Variant: var q: Array = host.stack(x) if x is Array else []; return q if q else null))
		"breath": if a.size() == 4 and on_land(Pack.num(a[1]), Pack.num(a[2])).distance_to(me.p) < Pack.num(a[3]): me.fight.breath += clampf(Pack.num(a[0]), 0.0, 100.0); sound.play("shout", on_land(Pack.num(a[1]), Pack.num(a[2])))
		"back": var r: Dictionary = data.recipe(Pack.text(a[0])); for k: String in r.get("needs", {}): me.gain([me.pockets.fresh(k, int(r.needs[k]), world.clock)])
		"no": happened.emit("no", a)
		"m": if a and state == "play": mystery.seen(Pack.text(a[0]), a.slice(1))
		"over": state = "over"; happened.emit("over", a[0]); save()
		"say": if from != link.me: happened.emit("say", [from, Pack.text(a[0], 80)])
func bite(to: String, b: Object, harm: float, shove := 10.0) -> void: if players.has(to): link.tell("bite", [b.kind, harm, b.p.x, b.p.z, b.id, shove], to)
var dusk_ := 0.0
var _dark_for := 0.0
func _outcome(id: String, x: float, z: float, gone: float) -> void:            # a few seconds of dark with one sentence, and one wakes somewhere else
	for o: Dictionary in data.defeat.get("outcomes", []):
		if o.id != id: continue
		_dark_for = minf(float(o.wait.coop if players.size() > 1 else o.wait.alone), 15.0 if players.size() > 1 else 5.0); face.told(o.seen, _dark_for); sound.play("under"); later(maxf(0.8, _dark_for - 1.0), me.outcome.bind(o, x, z, gone)); later(maxf(0.8, _dark_for - 1.0), func() -> void: eye.jump(me.p)); later(_dark_for + 2.5, func() -> void: me.remark(o.get("says", "")))
func _into(s: Array, from: Vector3) -> void: me.gain([s]); for i in mini(3, s[1]): country.fly(s[0], from, me.fig.hand, sound.play.bind("take", null, 0.5) if i == 0 else Callable(), i * 0.07)
func _parcel(from: String, name_: String, b: PackedByteArray) -> void:
	if from != link.host: return
	if name_ == "all" and state == "join":
		var q := World.open(b); if q.is_empty(): return
		_make(q[3], "join"); world.writes = false; world.load_(q); _got = true; var l := _early; _early = []; for e: Array in l: _event(e[0], "c", e[1])
	elif name_ == "part" and world: world.heal(b)
func _said(a: Array) -> void: if not link.peers.is_empty(): link.tell("c", a)
func _state(room: int) -> Variant:
	if state not in ["play", "over"] or me.fig == null: return null
	var s := [me.p.x, me.p.z, me.yaw, me.v.length(), (1 if me.dead else 0) + (2 if me.lies else 0) + (4 if me.sits else 0) + (8 if me.mercy > 0.0 else 0), me.act_no, me.acts & 255, me.act_secs, data.no(me.pockets.hand()) if me.pockets.hand() != "" else 0, roundi(me.meters.health), _no(me, "head"), _no(me, "body"), _no(me, "off"), _no(me, "hands"), _no(me, "feet"), _no(me, "pack")]
	if not link.is_host(): return [s]
	var l := []; for i in 4: var ks: Array = world.sums.keys(); if ks: _sumat = (_sumat + 1) % ks.size(); l.append([ks[_sumat], world.sums[ks[_sumat]] & 0x7fffffff])
	return [s, world.n, world.clock, rate, l, creatures.state(me.p, room - Pack.encode([s, l]).size() - 60)]
func _no(m: RefCounted, w: String) -> int: return data.no(m.pockets.on(w)) if m.pockets.worn[w] else 0
func _hear(dt: float) -> void:                                  # where the others are now, and what the host's world says
	for id: String in link.peers:
		var two: Array = link.around(id); if two.is_empty(): continue
		var a := Pack.list(Pack.list(two[0])[0] if two[0] is Array and two[0] else null, 16); var b := Pack.list(Pack.list(two[1])[0] if two[1] is Array and two[1] else null, 16); if b.is_empty(): continue
		if a.is_empty(): a = b
		if not b.all(func(x: Variant) -> bool: return x is int or x is float): continue
		var q := _seat(id); var f: float = two[2]; if q.fig == null: q.fig = people.make(q.who)
		if absf(a[0] - b[0]) + absf(a[1] - b[1]) > 8.0: a = b
		q.p = on_land(lerpf(a[0], b[0], f), lerpf(a[1], b[1], f)); q.yaw = lerp_angle(a[2], b[2], clampf(f, 0.0, 1.0)); q.speed = b[3]; q.dead = bool(int(b[4]) & 1); q.lies = bool(int(b[4]) & 2); q.mercy = bool(int(b[4]) & 8); q.health = float(b[9]); q.hand = data.kind(b[8]) if b[8] else ""
		var g: RefCounted = q.fig; g.p = q.p; g.yaw = q.yaw; g.speed = q.speed; g.hold(q.hand if not q.dead else ""); g.wear({"head": data.kind(b[10]), "body": data.kind(b[11]), "off": data.kind(b[12]), "hands": data.kind(b[13]), "feet": data.kind(b[14]), "pack": data.kind(b[15])}); g.lie(q.lies); g.ghost(q.dead)
		if int(b[6]) != int(q.get("act", 0)): q.act = int(b[6]); g.act(people.ACTS[clampi(int(b[5]), 0, people.ACTS.size() - 1)], clampf(b[7], 0.1, 5.0))
		elif int(b[4]) & 4 and g.name != "sit": g.act("sit", 9999.0)
		if id == link.host and two[1].size() >= 6:
			var w: Array = two[1]; var c := Pack.num(w[2]); rate = clampf(Pack.num(w[3], 1.0), 1.0, 8.0); if absf(c - world.clock) > 3.0: world.clock = c - 0.01
			else: world.clock += clampf(c - world.clock, -0.3, 0.3) * minf(1.0, dt * 2.0)
			creatures.take(Pack.list(two[0][5] if two[0] is Array and two[0].size() > 5 else []), Pack.list(w[5]), f); _compare(Pack.list(link.newest(id)))
func _compare(w: Array) -> void:
	if w.size() < 6 or Pack.whole(w[1]) != world.n: return
	for q: Variant in Pack.list(w[4]):
		if not q is Array or q.size() != 2: continue
		if (world.sums.get(q[0], 0) & 0x7fffffff) == q[1]: _differ.erase(q[0]); continue
		_differ[q[0]] = _differ.get(q[0], 0) + 1; if _differ[q[0]] == 30: _differ[q[0]] = -300; print("HEAL chunk ", q[0]); link.tell("part", [q[0]], Link.HOST)

# ------------------------------------------------------------------ what happens in the world
func _learnt(_k: String, _v: Variant) -> void: pass
func _changed(t: RefCounted, was: String, how: Dictionary) -> void:
	country.show_(t); if state != "play" or t.p.distance_to(me.p) > 40.0: return
	var verb: String = how.get("verb", ""); var mine: bool = how.get("who", "") == link.me; var dx: float = how.get("dx", 0.0); var dz: float = how.get("dz", 0.0)
	match verb:
		"chop", "mine", "dig":
			if not mine and not how.get("end", false): country.shake(t, dx, dz); sound.play(verb, t.p)
			if how.get("end", false):
				if mine and verb == "chop" and data.thing(was).get("falls", false): event("tree_falls")
				if verb == "chop" and data.thing(was).get("falls", false): country.fall(was, t.p, t.turn, t.size, dx, dz); sound.play("fall", t.p)
				else: country.pop(t.p + Vector3.UP * 0.4, 8, "c0b8cc" if verb == "mine" else "9a7050"); sound.play("break", t.p)
		"out": country.fly(t.kind, Vector3(how.x, t.p.y + 0.8, how.z), func() -> Vector3: return t.p)
		"feed": sound.play("fire", t.p)
		"build": if not mine: sound.play("build", t.p)
		"drop", "plant": if not mine: sound.play(verb if verb == "drop" else "dig", t.p)
		"grow": if was.contains("pot:"): sound.play("ready", t.p)
func happened_(what: String, arg: Variant = null) -> void: happened.emit(what, arg)
func event(what: String, arg: Variant = null) -> void: happened.emit(what, arg); me.habit(what)
func died(by: String) -> void:
	happened.emit("died", by); link.tell("m", ["down", who])
func news(kind: String, n: int) -> void: if face: face.news(kind, n)
func need(e: Dictionary) -> void: say("I need something to burn." if e.need == "fuel" else "I need %s for that." % ("an axe" if e.need == "axe" else "a " + e.need))
func say(t: String) -> void: if t != "" and face: face.say_("me", t)
func page(n: String, t: Object = null) -> void: if n != "talk" or folk.open(t): face.open(n, t)
func tapped(p: Vector3) -> void: face.mark(p)
func turn(k: String) -> int: _turns[k] = _turns.get(k, randi() % 3) + 1; return _turns[k]
func later(sec: float, f: Callable) -> void: _later.append([sec, f])
func on_land(x: float, z: float) -> Vector3: x = clampf(x, -199.0, 199.0); z = clampf(z, -199.0, 199.0); return Vector3(x, country.height_at(x, z), z)
func nearest(p: Vector3) -> Array:
	var best := INF; var o := []; for k: String in players: if not players[k].dead and not players[k].get("mercy", false): var l: float = players[k].p.distance_squared_to(p); if l < best: best = l; o = [k, players[k].p]
	return o
func light_at(p: Vector3) -> float:                              # 1 in the middle of a light, 0 at its edge and beyond
	var o := 0.0 if time.part(world.clock) == "night" else 1.0
	if o > 0.0: return o
	for t: Object in world.lights(): var r: float = world.reach(t); if r > 0.0: o = maxf(o, 1.0 - t.p.distance_to(p) / r)
	for k: String in players: if players[k].hand == "torch": o = maxf(o, 1.0 - players[k].p.distance_to(p) / float(data.item("torch").light))
	return o

# ------------------------------------------------------------------ every frame
var _t0 := 0
func _tell(k: String) -> void: var t := Time.get_ticks_usec(); heavy[k] = maxf(heavy.get(k, 0.0), (t - _t0) / 1000.0); _t0 = t
func tick(dt: float) -> void:
	_t0 = Time.get_ticks_usec(); dt = minf(dt, 0.1); link.poll(dt); _tell("net"); input.poll(dt)
	match state:
		"title", "build", "join":
			if world and not country.build(): _tell("land"); return
			if world and country.ready_:
				var from: Vector3 = country.start() if state != "build" else on_land(country.start().x, country.start().z); var r: Variant = world.fact("p:" + keep.token()); if r is Array and r.size() > 2: from = on_land(r[1], r[2])
				if state == "title": eye.yaw += dt * 0.02; eye._y = eye.yaw
				eye.at = from + Vector3.UP * 0.7; picture.see(eye.at, eye.yaw, deg_to_rad(eye.PITCH if state != "title" else 30.0), eye.far, eye.FOV); country.around(from, dt); _light(time.at(1, "dusk") - 20.0 if state == "title" else world.clock)
				if country.full() and (state == "build" and link.status == "in" or state == "join" and _got): _enter()
			_tell("land"); people.tick(dt); return
	_tell("bot")
	if not still():
		if is_host(): world.tick(dt * rate)
		else: world.tick(dt * rate)
		_tell("world"); _hear(dt); _tell("friends")
		for i in range(_later.size() - 1, -1, -1): _later[i][0] -= dt; if _later[i][0] <= 0.0: var f: Callable = _later[i][1]; _later.remove_at(i); f.call()
		if state == "play": me.tick(dt); _tell("me")
		var q: Dictionary = players[link.me]; q.p = me.p; q.yaw = me.yaw; q.dead = me.dead; q.lies = me.lies; q.mercy = me.mercy > 0.0; q.health = me.meters.health; q.hand = me.pockets.hand()
		if is_host():
			world.writes = true
			if state == "play": host.tick(dt); _tell("host"); creatures.think(dt); mystery.think(dt); folk.think(dt)
			rate = 4.0 if players.values().all(func(x: Dictionary) -> bool: return x.lies or x.dead) and players.values().any(func(x: Dictionary) -> bool: return x.lies) else 1.0
		creatures.pose(dt); _tell("creatures"); people.tick(dt); _tell("people"); mystery.tick(dt); folk.tick(dt); _tell("mystery")
		var part: String = time.part(world.clock); if part != _part: _part = part; happened.emit("part", part); sound.play({"dusk": "dusk", "dawn": "dawn"}.get(part, ""), null) if part in ["dusk", "dawn"] else null; save()
		_save -= dt; if _save < 0.0: save(); _tell("save")
	else: input.taps.clear()
	eye.tick(dt, input, picture, me.p, me.v); sound.ear(me.p); country.around(me.p, dt); _tell("country"); _light(world.clock); _tell("light")
	_bell -= dt; if _bell < 0.0: _bell = 1.0; sound.bed(country.land_at(me.p.x, me.p.z), time.hour(world.clock), time.weather(world.clock), 1.0 - me.lit)
func _light(c: float) -> void:
	if picture == null: return
	picture.day(c, time); var l := []
	for t: Object in world.lights(): var r: float = world.reach(t); if r > 0.0 and t.p.distance_to(eye.at) < 34.0: l.append([t.p + Vector3.UP * minf(1.3, t.def.tall), r])
	for k: String in players: if players[k].fig and players[k].fig.flame() is Vector3: l.append([players[k].fig.flame(), float(data.item("torch").light)])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0].distance_squared_to(eye.at) < b[0].distance_squared_to(eye.at)); var walls := []
	if l: for t: Object in world.near(l[0][0], 12.0): if t.def.solid > 0.0 and not t.def.has("light"): walls.append([Vector2(t.p.x, t.p.z), t.def.solid * t.size, t.p.y + t.def.tall * t.size])
	if l: for k: String in players: if not players[k].dead and players[k].hand != "torch": walls.append([Vector2(players[k].p.x, players[k].p.z), 0.25, players[k].p.y + 1.7])
	picture.fires(l.slice(0, 4), walls); _dark_for -= get_process_delta_time(); dusk_ = move_toward(dusk_, 1.0 if _dark_for > 0.0 else 0.0, get_process_delta_time() * 1.6); picture.fade = dusk_
