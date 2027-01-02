extends Node
## One running game: the world, everybody in it, and who does what in which order. Everything else is reached from here; nobody keeps the state of somebody else.
##   args data time world link input country picture people creatures face sound mystery folk eye me host keep players
##   players   id on the line -> {"who" (of people.json), "name", "p" Vector3, "yaw", "speed", "dead", "lies", "health", "hand" (item), "fig", "token"}; me is in it too
##   state     "title" "build" (the land is being made) "join" (waiting for the host) "play" "over"
##   new_world(who) go(id, who) open_door() join(code, who) leave() pause(on)      ask(args) to the host     later(sec, call)     light_at(p) 0 dark .. 1      nearest(p) -> [id, place] of the living or []
##   events for face, people, sound, mystery:   happened(what, arg):  "dark" "hand" "woke" "slept" "made" "died" "broke" "part" "joined" "left" "over" "no" "learnt" "skill" "outcome" "host" "caught" "guarded" "dodged" "pack_off" "pack_on" "tree_falls" "ate_slop"      dusk_ 0..1 the dark of an outcome
const World := preload("res://core/world.gd")
const Clock := preload("res://core/clock.gd")
const Pack := preload("res://net/pack.gd")
const Link := preload("res://net/link.gd")
const Pockets := preload("res://play/pockets.gd")
const Body := preload("res://play/body.gd")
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
var eye: RefCounted = preload("res://core/eye.gd").new()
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
var _load: Array = []                                           # what is known of a world is laid on it when the land stands: a thing needs the height of its place
func _lay() -> void:
	var q := _load; _load = []; world.load_(q)
	if state == "join": _got = true; var l := _early; _early = []; for e: Array in l: _event(e[0], "c", e[1])
var _early: Array = []
var _save := 30.0
var _part := ""
var _turns := {}
var _differ := {}
var _sumat := 0
var _bell := 0.0
var parts: Array = []                                           # [name, node] of every folder that is loaded (main.gd): see hook()
var mine := {}                                                  # what a part keeps for the player of this machine: mine["folk"] = ...; goes with him through saves, joining and a new host
var _mine := 0
var shine: Array = []                                          # the parts' lights of this frame: [[Vector3, reach], ...]
var _hooks := {}                                                # name of a hook -> [[part, Callable], ...]
var making: Node
var ruin: Node

func setup(a: Dictionary) -> void:
	args = a; pockets_rule = Pockets.new(data); link = Link.new(); link.event.connect(_event); link.left.connect(_left); link.decides.connect(_decides); link.changed.connect(_line); link.parcel.got.connect(_parcel); link.state_fn = _state
## Parts MAY have:  setup(game) entering a world   tick(dt) everybody   think(dt) host   heard(who, ask) -> bool host, before play/host.gd   took_over() I am the host from now on   seen(word, args) -> Variant link event "m"   lights() -> [[Vector3, reach], ...]   warm(pic) -> [nodes]   prepare() -> false while there is more to do
func hook(n: String) -> Array:
	if not _hooks.has(n): _hooks[n] = parts.filter(func(q: Array) -> bool: return q[1].has_method(n)).map(func(q: Array) -> Array: return [q[0], Callable(q[1], n)])
	return _hooks[n]
const OWN := ["mystery", "folk", "making", "ruin"]              # their setup(game) and tick(dt) are called here; the older parts have their own places in the frame
func under(p: Vector3) -> bool: return p.x > World.HALF          # below ground: the ruin lies beside the island, x + 400
func title(q := {}) -> void:                                    # the land behind the title: the newest world, or a new one, so that going on needs no waiting
	_make(int(q.get("seed", args.get("seed", str(randi() & 0xffffff)))), "title")
func _make(s: int, st: String) -> void:
	_clean(); world = World.new(); time = Clock.new(); time.setup(data.day, s); country.setup(s, data, people.pic); world.setup(data, time, country); world.seed_ = s; country.world = world; world.changed.connect(_changed); world.said.connect(_said); world.learnt.connect(_learnt); state = st
func _clean() -> void:
	for k: String in players: if players[k].fig and players[k].fig != me.fig: people.drop(players[k].fig)
	me.drop(); players.clear(); creatures.all.clear(); _later.clear(); _part = ""; rate = 1.0; _differ.clear(); _got = false; _load = []; if country.pic: country.clear()
	if picture: picture.hurt = 0.0; picture.mind = 0.0; picture.fires([], [])

# ------------------------------------------------------------------ worlds
func new_world(who_: String, name_ := "") -> void:
	who = who_; if state != "title" or not world.log_.is_empty() or world.clock > 0.0: _make(randi() & 0xffffff, "build")
	world.id = "%08x%04x" % [randi(), randi() & 0xffff]; world.name = name_; _guest = false; state = "build"; _alone()
func go(id: String, who_ := "") -> bool:
	var q := World.open(keep.read(id)); if q.is_empty(): return false
	if who_ != "": who = who_
	if state != "title" or world.seed_ != q[3]: _make(q[3], "build")
	_load = q; _guest = false; state = "build"; _alone(); return true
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
	keep_me()                                                     # never a world that is newer than the pockets in it: what lies in the chest would be in the hand as well
	if is_host(): world.tell("beasts", creatures.save())
	keep.write(world, time.day(world.clock), who); _save = 30.0
func keep_me() -> void:
	if state != "play": return
	ask(["me", keep.token(), me.record()]); var h := hash(Pack.encode(mine)); if h != _mine: _mine = h; ask(["mine", keep.token(), mine])
func pause(on: bool) -> void: paused = on
func still() -> bool: return paused and link.peers.is_empty()   # alone the world waits; with friends it goes on
func is_host() -> bool: return link.is_host() or not _guest and link.status != "in"
func who_no(w: String) -> int: return maxi(0, data.ids.get("people", data.people.keys()).find(w))
func who_of(n: int) -> String: var l: Array = data.ids.get("people", data.people.keys()); return l[clampi(n, 0, l.size() - 1)]
func _enter() -> void:                                          # the land stands: in
	_my = link.me; me.setup(self, who); players = {_my: {"who": who, "name": "", "p": me.p, "yaw": 0.0, "speed": 0.0, "dead": false, "lies": false, "health": 100.0, "hand": "", "fig": me.fig, "token": keep.token()}}
	var m: Variant = world.fact("q:" + keep.token()); mine = m.duplicate(true) if m is Dictionary else {}; _mine = hash(Pack.encode(mine)); me.restore(world.fact("p:" + keep.token())); creatures.setup(self); if is_host(): creatures.load_(world.fact("beasts"))
	host.setup(self); if "below" in country: country.below = ruin
	for h: Array in hook("setup"): if h[0] in OWN: h[1].call(self)
	eye.jump(me.p); input.clear(); input.on = true; state = "play" if world.fact("over") == null else "over"; _part = time.part(world.clock); for id: String in link.peers: _seat(id)
	if world.clock < 1.0: me.remark("start")
	if world.clock < 1.0 and is_host() and not args.has("hour") and not args.has("at"): me.lies = true                 # a world begins with closed eyes; it is over after two seconds or at the first push of the stick
	happened.emit("joined", _my); link.tell("hello", [who_no(who), keep.token()]); save()

# ------------------------------------------------------------------ the line
const HANDS := ["in", "ins", "out", "drop", "give", "gift", "bag", "pack", "build", "plant", "sow", "feed", "fell", "lost", "folk", "rite", "do"]      # something goes out of a pocket or into one
func ask(a: Array) -> void:
	link.tell("do", a, Link.HOST); if a and a[0] in HANDS and me: me._rec = minf(me._rec, 0.05)
var _pockets := -1
func _pockets_told() -> void:                                   # the host's picture of my pockets is never old: who pulls the plug after giving something away must not find it again
	if me.pockets.changed != _pockets: _pockets = me.pockets.changed; me._rec = minf(me._rec, 3.0)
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
	if id != link.me: _guest = true; keep_me(); return            # he may not have heard what the old one still knew
	if not _guest: return
	_guest = false; world.n += 1000; host.setup(self); creatures._n += 1000
	for h: Array in hook("took_over"): h[1].call()
	happened.emit("host", id)
func _event(from: String, kind: String, a: Array) -> void:
	match kind:
		"hello":
			if state not in ["play", "over"] and from != link.me: return
			var q := _seat(from) if state != "join" else {}; if q and a.size() > 1: q.who = who_of(Pack.whole(a[0])); q.token = Pack.text(a[1], 24); if q.fig and from != link.me and q.fig.who != q.who: people.drop(q.fig); q.fig = null
			if is_host() and from != link.me and not link.parcel.busy() and a.size() == 2 and not q.get("has", false): q.has = true; save(); link.parcel.send(from, "all", world.pack()); happened.emit("joined", from)
			elif from != link.me and a.size() == 2 and state == "play" and not is_host(): happened.emit("joined", from)
		"c" when state == "join" and not _got: _early.append([from, a])      # the world is still on its way
		"c": if from != link.me and world and (from == link.host or from == link.me) and a.size() == 4: world.apply(Pack.whole(a[0]), a[1], a[2], Pack.dict(a[3]))
		"do": if is_host() and state in ["play", "over"]: world.writes = true; _asked(from, a)      # the line may have made me the host a moment before it says so
		"part": if is_host() and a: link.parcel.send(from, "part", world.part(Pack.whole(a[0])))
		"got":
			for s: Variant in Pack.list(a[0]): var q: Array = host.stack(s); if q: _into(q, on_land(Pack.num(a[1]), Pack.num(a[2])) + Vector3.UP * 0.5)
		"wake": if a.size() >= 5 and (me.dead or from == link.host): me.wake(Pack.num(a[0]), Pack.num(a[1]), Pack.num(a[2]), Pack.num(a[3]), Pack.num(a[4])); state = "play"
		"healed": me.meters.health = minf(me.meters.health + clampf(Pack.num(a[0]), 0.0, 60.0), me.most("health"))
		"bite": if a.size() >= 6 and state == "play":
			var l := [Pack.text(a[0]), clampf(Pack.num(a[1]), 0.0, 90.0), on_land(Pack.num(a[2]), Pack.num(a[3])), Pack.whole(a[4]), clampf(Pack.num(a[5]), 0.0, 99.0), Pack.whole(a[6]) if a.size() > 6 else 0, Pack.num(a[7]) if a.size() > 7 else 0.0]
			var f := Callable(me, "bitten"); f.callv(l.slice(0, mini(l.size(), f.get_argument_count())))
		"fell": if a.size() == 4 and me.dead: _outcome(Pack.text(a[0]), Pack.num(a[1]), Pack.num(a[2]), Pack.num(a[3]))
		"pack": var s: Array = host.stack(a[0]); if s: me.got_pack(s, Pack.list(a[1]).map(func(x: Variant) -> Variant: var q: Array = host.stack(x) if x is Array else []; return q if q else null))
		"breath": if a.size() == 4 and on_land(Pack.num(a[1]), Pack.num(a[2])).distance_to(me.p) < Pack.num(a[3]): me.fight.breath += clampf(Pack.num(a[0]), 0.0, 100.0); sound.play("shout", on_land(Pack.num(a[1]), Pack.num(a[2])))
		"back": var r: Dictionary = data.recipe(Pack.text(a[0])); for k: String in r.get("needs", {}): me.gain([me.pockets.fresh(k, int(r.needs[k]), world.clock)])
		"no": happened.emit("no", a)
		"m": if a and state == "play": for h: Array in hook("seen"): h[1].call(Pack.text(a[0]), a.slice(1))
		"over": state = "over"; happened.emit("over", a[0]); save()
		"lips": if from != link.me and a and players.has(from) and players[from].fig and players[from].p.distance_to(me.p) < 20.0: _mumbles(players[from].fig, players[from].who, players[from].p, clampi(Pack.whole(a[0]), 0, 200))
		"say": if from != link.me: happened.emit("say", [from, Pack.text(a[0], 80)])
func _asked(from: String, a: Array) -> void:
	if a.is_empty() or not players.has(from): return
	if a[0] is String and a[0] == "mine" and a.size() == 3: world.tell("q:" + Pack.text(a[1], 24), Pack.dict(a[2])); return
	for h: Array in hook("heard"): if h[1].call(from, a) == true: return
	host.heard(from, a)
func bite(to: String, b: Object, harm: float, shove := 10.0, tell := -1) -> void:       # the blow as the beast means it; whether it reaches him he decides himself
	if players.has(to): var n: Variant = b.get("tell"); link.tell("bite", [b.kind, harm, b.p.x, b.p.z, b.id, shove, tell if tell >= 0 else int(n) if n is int else 0, b.yaw], to)
var _stop := 0.0
func stop(secs: float) -> void: _stop = maxf(_stop, secs)        # the stop of a hit: for so long everybody's limbs hardly move; only for the eyes, the world goes on
var dusk_ := 0.0
var _dark_for := 0.0
func dark(secs: float, then := Callable(), line := "") -> void:   # the glass goes dark, then() in the middle of it (going through a door, down the stairs), and light again
	_dark_for = maxf(_dark_for, secs); if line != "": face.told(line, secs)
	if then.is_valid(): later(minf(0.65, secs * 0.6), then)
func _outcome(id: String, x: float, z: float, gone: float) -> void:            # a few seconds of dark with one sentence, and one wakes somewhere else
	for o: Dictionary in data.defeat.get("outcomes", []):
		if o.id != id: continue
		_dark_for = minf(float(o.wait.coop if players.size() > 1 else o.wait.alone), 15.0 if players.size() > 1 else 5.0); face.told(o.seen, _dark_for); sound.play("under"); later(maxf(0.8, _dark_for - 1.0), me.outcome.bind(o, x, z, gone)); later(maxf(0.8, _dark_for - 1.0), func() -> void: eye.jump(me.p)); later(_dark_for + 2.5, func() -> void: me.remark(o.get("says", "")))
func _into(s: Array, from: Vector3) -> void: me.gain([s]); for i in mini(3, s[1]): country.fly(s[0], from, me.fig.hand, sound.play.bind("take", null, 0.5) if i == 0 else Callable(), i * 0.07)
func _parcel(from: String, name_: String, b: PackedByteArray) -> void:
	if from != link.host: return
	if name_ == "all" and state == "join":
		var q := World.open(b); if q.is_empty(): return
		_make(q[3], "join"); world.writes = false; _load = q
	elif name_ == "part" and world: world.heal(b)
func _said(a: Array) -> void: if not link.peers.is_empty(): link.tell("c", a)
func _state(room: int) -> Variant:
	if state not in ["play", "over"] or me.fig == null: return null
	var s := [me.p.x, me.p.z, me.yaw, me.v.length(), _flags(), me.act_no, me.acts & 255, me.act_secs, data.no(me.pockets.hand()) if me.pockets.hand() != "" else 0, roundi(me.meters.health), _no(me, "head"), _no(me, "body"), _no(me, "off"), _no(me, "hands"), _no(me, "feet"), _no(me, "pack"), _mien()]
	if not link.is_host(): return [s]
	var l := []; for i in 4: var ks: Array = world.sums.keys(); if ks: _sumat = (_sumat + 1) % ks.size(); l.append([ks[_sumat], world.sums[ks[_sumat]] & 0x7fffffff])
	return [s, world.n, world.clock, rate, l, creatures.state(me.p, room - Pack.encode([s, l]).size() - 60)]
func _flags() -> int: return me.flags() if me.has_method("flags") else (1 if me.dead else 0) + (2 if me.lies else 0) + (4 if me.sits else 0) + (8 if me.mercy > 0.0 else 0)      # play/body.gd FLAG
const MOODS := ["", "cold", "hungry", "afraid", "hurt", "tired"]
const LOADS := ["light", "laden", "groaning"]
func _mien() -> int:                                            # how I look to the others, one number: mood (3 bits), load (2), what is left of my mind in 15ths (4), I am in a talk (1)
	var mood: String = "hurt" if me.meters.health < 25.0 else "afraid" if me.dark > 0.5 else "hungry" if me.meters.hunger < 15.0 else "tired" if me.fight.breath < 25.0 else ""
	return MOODS.find(mood) | maxi(0, LOADS.find(me.fight.burden())) << 3 | clampi(roundi(me.meters.mind / maxf(1.0, me.most("mind")) * 15.0), 0, 15) << 5 | (512 if folk and not folk.now.is_empty() else 0)
func _wears(g: RefCounted, n: int) -> void:
	g.mood(MOODS[mini(n & 7, 5)])
	if g.has_method("burden"): g.burden(LOADS[mini(n >> 3 & 3, 2)])
	if g.has_method("mind"): g.mind((n >> 5 & 15) / 15.0)
	if g.has_method("say") and n & 512 and fmod(Time.get_ticks_msec() / 1000.0, 3.0) < 0.05: g.say(1.2)
func _no(m: RefCounted, w: String) -> int: return data.no(m.pockets.on(w)) if m.pockets.worn[w] else 0
func _hear(dt: float) -> void:                                  # where the others are now, and what the host's world says
	for id: String in link.peers:
		var two: Array = link.around(id); if two.is_empty(): continue
		var a := Pack.list(Pack.list(two[0])[0] if two[0] is Array and two[0] else null, 16); var b := Pack.list(Pack.list(two[1])[0] if two[1] is Array and two[1] else null, 16); if b.is_empty(): continue
		if a.is_empty(): a = b
		if not b.all(func(x: Variant) -> bool: return x is int or x is float): continue
		var q := _seat(id); var f: float = two[2]; if q.fig == null: q.fig = people.make(q.who)
		if absf(a[0] - b[0]) + absf(a[1] - b[1]) > 8.0: a = b
		q.p = on_land(lerpf(a[0], b[0], f), lerpf(a[1], b[1], f)); q.yaw = lerp_angle(a[2], b[2], clampf(f, 0.0, 1.0)); q.speed = b[3]; q.dead = bool(int(b[4]) & 1); q.lies = bool(int(b[4]) & 2); q.mercy = bool(int(b[4]) & 8); q.flags = int(b[4]); q.health = float(b[9]); q.hand = data.kind(b[8]) if b[8] else ""
		var on := {"head": data.kind(b[10]), "body": data.kind(b[11]), "off": data.kind(b[12]), "hands": data.kind(b[13]), "feet": data.kind(b[14]), "pack": data.kind(b[15])}; q.worn = on
		var g: RefCounted = q.fig; g.p = q.p; g.yaw = q.yaw; g.speed = q.speed; g.hold(q.hand if not q.dead else ""); g.wear(on); g.lie(q.lies); g.ghost(q.dead); _wears(g, int(b[16]) if b.size() > 16 else 480)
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
		"out": if how.has("x"): country.fly(t.kind, Vector3(how.x, t.p.y + 0.8, how.z), func() -> Vector3: return t.p)
		"feed": sound.play("fire", t.p)
		"build": if not mine: sound.play("build", t.p)
		"drop", "plant": if not mine: sound.play(verb if verb == "drop" else "dig", t.p)
		"grow": if was.contains("pot:"): sound.play("ready", t.p)
func happened_(what: String, arg: Variant = null) -> void: happened.emit(what, arg)
func event(what: String, arg: Variant = null) -> void: happened.emit(what, arg); me.habit(what)
func died(by: String) -> void:
	happened.emit("died", by); link.tell("m", ["down", who])
func news(kind: String, n: int) -> void: if face: face.news(kind, n)
func need(e: Dictionary) -> void: me._full() if e.need == "room" else say("I need something to burn." if e.need == "fuel" else "I need %s for that." % ("an axe" if e.need == "axe" else "a " + e.need))
func say(t: String) -> void:                                    # I remark something: words, mouth and a mumble
	if t == "" or face == null: return
	face.say_("me", t); _mumbles(me.fig, me.who, me.p, t.length()); if state == "play" and not link.peers.is_empty(): link.tell("lips", [t.length()])
func _mumbles(fig: RefCounted, w: String, p: Vector3, long_: int) -> void:
	if fig and fig.has_method("say"): fig.say(clampf(long_ * 0.06, 0.8, 3.0))
	sound.play("say_" + w, p)
func page(n: String, t: Object = null) -> void: if n != "talk" or folk.open(t): face.open(n, t)
func tapped(p: Vector3) -> void: face.mark(p)
func turn(k: String) -> int: _turns[k] = _turns.get(k, randi() % 3) + 1; return _turns[k]
func later(sec: float, f: Callable) -> void: _later.append([sec, f])
func on_land(x: float, z: float) -> Vector3: x = clampf(x, -199.0, 199.0) if x < World.HALF else clampf(x, 201.0, 599.0); z = clampf(z, -199.0, 199.0); return Vector3(x, country.height_at(x, z), z)
func nearest(p: Vector3) -> Array:
	var best := INF; var o := []; for k: String in players: if not players[k].dead and not players[k].get("mercy", false) and (players[k].fig or k == link.me): var l: float = players[k].p.distance_squared_to(p); if l < best: best = l; o = [k, players[k].p]
	return o
func light_at(p: Vector3) -> float:                              # 1 in the middle of a light, 0 at its edge and beyond
	var o := 0.0 if time.part(world.clock) == "night" or under(p) else 1.0
	if o > 0.0: return o
	for t: Object in world.lights(): var r: float = world.reach(t); if r > 0.0: o = maxf(o, 1.0 - t.p.distance_to(p) / r)
	for q: Array in shine: o = maxf(o, 1.0 - q[0].distance_to(p) / maxf(q[1], 0.01))
	for k: String in players: if players[k].hand == "torch": o = maxf(o, 1.0 - players[k].p.distance_to(p) / float(data.item("torch").light))
	return o

# ------------------------------------------------------------------ every frame
var _t0 := 0
func _tell(k: String) -> void: var t := Time.get_ticks_usec(); heavy[k] = maxf(heavy.get(k, 0.0), (t - _t0) / 1000.0); _t0 = t
func tick(dt: float) -> void:
	_t0 = Time.get_ticks_usec(); dt = minf(dt, 0.1); link.poll(dt); _tell("net"); input.poll(dt)
	match state:
		"title", "build", "join":
			var t := Time.get_ticks_usec(); var done: bool = world == null or country.build()
			while not done and state != "title" and Time.get_ticks_usec() - t < 14000: done = country.build()      # nothing moves meanwhile, so it may take more of each frame
			if not done: _tell("land"); return
			if world and country.ready_:
				if _load: _lay()
				var from: Vector3 = country.start() if state != "build" else on_land(country.start().x, country.start().z); var r: Variant = world.fact("p:" + keep.token()); if r is Array and r.size() > 2: from = on_land(r[1], r[2])
				if state == "title": eye.yaw += dt * 0.02; eye._y = eye.yaw
				eye.at = from + Vector3.UP * 0.7; var w: Dictionary = face.view() if state == "title" and face.has_method("view") else {}      # face.view() -> {"at", "yaw", "pitch" (degrees), "far", "clock"}: whoever sets the title's scene says from where it is seen, and when
				picture.see(w.get("at", eye.at), w.get("yaw", eye.yaw), deg_to_rad(w.get("pitch", eye.PITCH if state != "title" else 30.0)), w.get("far", eye.far), eye.FOV); country.around(w.get("at", from), dt); _light(w.get("clock", time.at(1, "dusk") - 20.0) if state == "title" else world.clock)
				if country.full() and (state == "build" and link.status == "in" or state == "join" and _got): _enter()
			_tell("land"); people.tick(dt); return
	_tell("bot"); shine.clear(); for h: Array in hook("lights"): for q: Variant in h[1].call(): if q is Array and q.size() >= 2 and q[1] > 0.0: shine.append(q)
	if me.has_method("lights"): shine.append_array(me.lights())
	for k: String in players: if k != link.me and players[k].fig and int(players[k].get("flags", 0)) & 1216: var r: float = Body.light(self, players[k]); if r > 0.0: shine.append([players[k].p + Vector3.UP * 1.1, r])
	if not still():
		if is_host(): world.tick(dt * rate)
		else: world.tick(dt * rate)
		_tell("world"); _hear(dt); _tell("friends")
		for i in range(_later.size() - 1, -1, -1): _later[i][0] -= dt; if _later[i][0] <= 0.0: var f: Callable = _later[i][1]; _later.remove_at(i); f.call()
		if state == "play": _pockets_told(); me.tick(dt); _tell("me")
		var q: Dictionary = players[link.me]; q.p = me.p; q.yaw = me.yaw; q.dead = me.dead; q.lies = me.lies; q.mercy = me.mercy > 0.0; q.health = me.meters.health; q.hand = me.pockets.hand(); q.flags = _flags(); q.speed = me.v.length(); q.worn = {"head": me.pockets.on("head"), "body": me.pockets.on("body"), "off": me.pockets.on("off"), "hands": me.pockets.on("hands"), "feet": me.pockets.on("feet"), "pack": me.pockets.on("pack")}
		if is_host():
			world.writes = true
			if state == "play": host.tick(dt); _tell("host"); creatures.think(dt); _tell("creatures")
			for h: Array in hook("think"): if h[0] != "creatures": h[1].call(dt); _tell(h[0])
			rate = 4.0 if players.values().all(func(x: Dictionary) -> bool: return x.lies or x.dead) and players.values().any(func(x: Dictionary) -> bool: return x.lies) else 1.0
		_stop -= dt; var seen := dt if _stop <= 0.0 else dt * 0.06
		creatures.pose(seen); _tell("creatures"); people.tick(seen); _tell("people")
		for h: Array in hook("tick"): if h[0] in OWN: h[1].call(dt); _tell(h[0])
		var part: String = time.part(world.clock); if part != _part: _part = part; happened.emit("part", part); sound.play({"dusk": "dusk", "dawn": "dawn"}.get(part, ""), null) if part in ["dusk", "dawn"] else null; _save = minf(_save, 0.7)      # the save a moment later: everybody has something to do in this frame
		_save -= dt; if _save < 0.0: save(); _tell("save")
	else: input.taps.clear()
	eye.tick(dt, self); sound.ear(me.p); country.around(me.p, dt); _tell("country"); _light(world.clock); _tell("light")
	_bell -= dt; if _bell < 0.0: _bell = 1.0; sound.bed(country.land_at(me.p.x, me.p.z), time.hour(world.clock), time.weather(world.clock), 1.0 - me.lit)
var _walls: Array = []
var _walls_t := 0.0
func _light(c: float) -> void:
	if picture == null: return
	if "below" in picture: picture.below = move_toward(float(picture.below), 1.0 if under(eye.at) else 0.0, get_process_delta_time() * 1.5)
	picture.day(c, time); var l := []
	for t: Object in world.lights(): var r: float = world.reach(t); if r > 0.0 and t.p.distance_to(eye.at) < 34.0: l.append([t.p + Vector3.UP * minf(1.3, t.def.tall), r])
	for k: String in players: if players[k].fig and players[k].fig.flame() is Vector3: l.append([players[k].fig.flame(), float(data.item("torch").light)])
	for q: Array in shine: if q[0].distance_to(eye.at) < 40.0: l.append(q)
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0].distance_squared_to(eye.at) < b[0].distance_squared_to(eye.at))
	_walls_t -= get_process_delta_time(); if _walls_t < 0.0:      # what stands round the three nearest fires: four times a second is enough
		_walls_t = 0.25; var had := {}; _walls = []
		for i in mini(3, l.size()): for t: Object in world.near(l[i][0], 12.0): if t.def.solid > 0.0 and not t.def.has("light") and not had.has(t.id): had[t.id] = true; _walls.append([Vector2(t.p.x, t.p.z), t.def.solid * t.size, t.p.y + t.def.tall * t.size])
	var walls := _walls.duplicate(); if l: for k: String in players: if not players[k].dead and players[k].hand != "torch": walls.append([Vector2(players[k].p.x, players[k].p.z), 0.25, players[k].p.y + 1.7])
	picture.fires(l.slice(0, 8), walls); _dark_for -= get_process_delta_time(); dusk_ = move_toward(dusk_, 1.0 if _dark_for > 0.0 else 0.0, get_process_delta_time() * 1.6); picture.fade = dusk_
