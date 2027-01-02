extends Node
## A run on this machine: the room one is in, the next one in the making, heroes, monsters, and the talk with the others (net/link.gd).
## The screens and the sounds listen to the signals below, and read phase, spec, offers, count, door, gold, me, others, cards, pings, boss(). What they may call: take give refuse ping use.
signal feel(kind: String, strength: float)                      # "step" "swing" "dodge" "miss" "land" "hurt" "block" "hit" "kill" "death" "grow" "bite" "monster" "wake" "clear" "door" "smash" "boom" "wave" "card" "gold" "behind"
signal said(text: String)                                      # one short line for the screen
signal number(place: Vector3, amount: int, how: String)        # my own hits: how is "" "crit" "block"
signal hurt_from(place: Vector3, dmg: float)                    # where it came from, for a mark at the edge
signal threat(place: Vector3, side: float, secs: float)         # a blow meant for me begins where I do not see it: side = radians to the right of where I look (PI = behind me), it falls in secs
signal got(id: String, from: String)                            # something new in my kit; from: a friend's name or ""
signal news(kind: String, args: Array)                          # every event of the line, after the game has dealt with it
signal dropped(d: Dictionary)                                    # something of mine fell on the floor: {key, id, p, rare} (game/drops.gd)
signal entered                                                 # a new room

const Link := preload("res://net/link.gd")
const Pack := preload("res://net/pack.gd")
const Room := preload("res://world/room.gd")
const Solid := preload("res://world/solid.gd")
const Nav := preload("res://world/nav.gd")
const View := preload("res://world/view.gd")
const Run := preload("res://game/run.gd")
const Table := preload("res://game/table.gd")
const Player := preload("res://game/player.gd")
const Other := preload("res://game/other.gd")
const Host := preload("res://game/host.gd")
const Signs := preload("res://art/signs.gd")
const Fx := preload("res://art/fx.gd")
const Spells := preload("res://art/spells.gd")
const Shots := preload("res://game/shots.gd")
const Zones := preload("res://game/zones.gd")
const Items := preload("res://game/items.gd")
const Packs := preload("res://game/packs.gd")
const Loot := preload("res://game/loot.gd")
const Book := preload("res://game/book.gd")
const Hero := preload("res://art/hero.gd")
const Events := preload("res://game/events/events.gd")
const Drops := preload("res://game/drops.gd")
const PINGS := ["help", "here", "loot", "run"]

var look: Node
var input: Node
var link: RefCounted
var cls := "knight"
var called := ""                                               # the player's own name, may be empty
var me: Node
var host: RefCounted                                           # game/host.gd, only used while this machine decides
var others := {}                                               # id -> game/other.gd
var monsters := {}                                             # id -> game/monster.gd
var seed_ := 0
var path := []
var spec := {}
var offers := []                                                # what the boards say; doors 1..n
var room := {}
var solid: RefCounted
var nav: RefCounted
var view: Node3D
var fx: Node3D
var phase := ""
var since := 0.0
var door := 0
var count := 0.0
var gold: int: get = _gold                                      # my own
var cards := {}                                                # what lies before me: {why, list: [Items.card() + price], shop: bool}; {} = nothing
var due := []                                                  # what else is owed to me: [{why, luck}]
var pings := []                                                # [{from, kind, p, t}], newest last, 5 s each
var threats := []                                              # such blows under way, for a mark at the edge: [{id, p, side, left, all, seen}], kept up to date
var tally := {"kills": 0, "rooms": 0, "falls": 0, "time": 0.0, "teeth": 0, "new": []}      # of this run
var events: RefCounted = Events.new(self)                       # encounters without a fight, and a friend one may find there (game/events)
var gaze: Variant = null                                         # where one looks from while it is not out of the hero's eyes (the hero page of the pause)
var fallen: RefCounted = Drops.new(self)                         # what lies on the floor for me, and the weapons on the smith's wall (game/drops.gd)
var drops: Array: get = _drops                                   # the list itself: [{key, id, p, seen}]
var wall := []                                                   # the forge: [{id, p, price, sold}], my own three
var straw: Node3D = null                                        # start room: the straw man (game/straw.gd)
var statues := []                                              # start room: [{cls, p, node}]
var used := {}                                                 # things of this room I have used up
var last_blow := ""                                            # who hurt me last
var shots: Node3D
var zones: Node3D
var waves := []                                                # shocks that run over the floor: {p, t, speed, far, dmg, who, done}
var bare: RefCounted                                           # tests: a maker of empty pictures
var den := {}                                                  # a large place: who lives where, what clears it (game/packs.gd plan); {} in a small room
var task := {}                                                 # there: {kind "packs roots key", words (five at most), left, all (0: unknown)}, else {}
var marks := []                                                # where to: [{kind "root key pack door", p, side (radians to the right of where I look), far (m), seen}], for marks at the edge of the picture
var running := 0.0                                             # 0..1: he runs, because nobody fights him
var stay := 0.0                                                # s in this place
var _calm_t := 0.0
var _life_was := 0.0
var _marks_t := 0.0
var _full := {}                                                # monster -> what the host last said about it in full
var ticks := 0
var dt := 0.0
var _later := []                                               # [s, what]
var _claims := {}                                              # monster id -> [id, damage, x, z, bits, heat]
var _kills := {}
var _spiked := {}
var _broken := {}                                              # thing -> when
var carried := {}                                              # skull id -> carrier id
var _next := {}                                                # {path, room, solid, nav, view, done}
var _bridge := []                                              # [old room, door, new room] of the last passage
var _world := []                                               # last snapshot of the host, in case he goes
var _dead := {}                                                # monster -> when. It must not come back from an old snapshot; but if the host still has it later, it lives
var _shut0 := false
var _use_again := 0
var worst := 0.0                                               # longest frame while a room was prepared, ms

func setup(look_: Node, input_: Node, link_: RefCounted) -> void:
	look = look_; input = input_; link = link_; name = "Play"
	link.state_fn = _state; link.event.connect(_heard); link.seated.connect(_seated); link.left.connect(_left); link.decides.connect(_decides)
	fx = bare.figure() if bare else Fx.new(); look.world.add_child(fx)
	shots = Shots.new(); shots.play = self; look.world.add_child(shots); zones = Zones.new(); zones.play = self; look.world.add_child(zones)
	me = Player.new(); add_child(me); me.setup(self); host = Host.new(self); input.on = true

func begin(run_seed: int) -> void:                              # the host starts a run
	seed_ = run_seed; host.second.clear(); _enter([], true); host.enter()
func again() -> void: if link.is_host() and phase in ["over", "won"]: begin(randi() % 1000000)

func step() -> int: return path.size()
func now() -> int: return link.now()
func world_clock() -> float: return (link.now() if link.is_host() or not link.peers.has(link.host) else link.shown(link.host)) * 0.001      # s, the same for everybody who sees the same moment
func after(s: float, what: Callable) -> void: _later.append([s, what])
func _gold() -> int: return me.kit.gold if me else 0
func _drops() -> Array: return fallen.list
func near_drop() -> Dictionary: return fallen.near()
func seat(id: String) -> int: return maxi(0, link.seats.find(id))
func late() -> float: return 1.0 if phase not in ["fight", "calm"] or spec.kind == "boss" else 1.0 + maxf(0.0, stay - Table.HUNT) / 60.0 if den else 1.0 if phase != "fight" else 1.0 + maxf(0.0, since - Table.TOO_LONG) / 45.0      # a fight that drags on: whoever is left grows weak
func company() -> float: return Table.company([cls] + others.values().filter(func(o): return link.seats.has(o.id)).map(func(o): return o.cls))      # who I am in this with, see Table

# ------------------------------------------------------------------ rooms
func _make(p: Array) -> Dictionary:
	var t := Time.get_ticks_usec(); var s: Dictionary = Run.chain(seed_, p)[-1]; var r := Room.make(s); var ev: Node3D = events.plan(s, r); var so := Solid.new(r); if ev: ev.walls(so)
	var v: Node3D = bare.view(r) if bare else View.new()
	look.world.add_child(v); v.setup(r); if ev: v.add_child(ev)
	worst = maxf(worst, (Time.get_ticks_usec() - t) / 1000.0)
	return {"path": p, "spec": s, "room": r, "solid": so, "nav": Nav.new(so), "view": v, "event": ev, "done": false}

func prepare(k: int) -> void:                                   # the room behind door k, in the background
	var p := path + [k]
	if _next.get("path") == p: return
	if _next: _next.view.queue_free()
	_next = _make(p)
func ready_for(k: int) -> bool: prepare(k); return _next.done
func unstuck() -> bool:                                         # the way out opens only when nothing new stops the picture behind it (dark/warm.gd). host.gd asks before a door opens
	var w: Node = load("res://dark/warm.gd").now if bare == null and load("res://core/look.gd").dark else null; if w == null or not w.stuck(step()): return true
	if stay - _creak > 6.0 or stay < _creak: _creak = stay; said.emit("The door is stuck. Push")
	return false
var _creak := -9.0

func _build(budget: int) -> void:
	if _next.is_empty() or _next.done: return
	var t := Time.get_ticks_usec()
	if _next.view.step(budget) and (_next.event == null or _next.event.build()): _next.done = _next.nav.step(maxi(500, budget - (Time.get_ticks_usec() - t)))
	worst = maxf(worst, (Time.get_ticks_usec() - t) / 1000.0)

func go_on(k: int) -> void: _enter(path + [k], false); host.enter()       # host

func _enter(p: Array, fresh: bool) -> void:
	var melted: int = fallen.leave(); wall = []
	var last := {"room": room, "view": view}; var follows: bool = not fresh and not room.is_empty() and p.size() == path.size() + 1 and p.slice(0, -1) == path
	if _next.get("path") != p or fresh:
		if _next: _next.view.queue_free()
		_next = _make(p)
	var n := _next; _next = {}
	if not n.done: n.view.step(); n.nav.step()
	path = p; spec = n.spec; room = n.room; solid = n.solid; nav = n.nav; view = n.view; den = Packs.plan(room); task = {}; marks = []; _full.clear(); _calm_t = 0.0; stay = 0.0; running = 0.0; offers = Run.offers(seed_, path).map(Run.sign)
	shots.clear(); zones.clear(); waves.clear(); _later.clear(); _claims.clear(); _kills.clear(); _broken.clear(); _spiked.clear(); used.clear(); pings.clear(); threats.clear(); statues.clear(); straw = null; _moves.clear(); _stands.clear(); _fell = Vector3.INF; _lit = -1
	if cards.get("shop", false): cards = {}
	if fresh: fallen.begin()
	elif melted: after(3.4, func(): said.emit("What you left melts: %d gold" % melted); feel.emit("gold", 0.6))
	for m in monsters.values(): m.queue_free()
	monsters.clear(); _dead.clear(); carried.clear(); _bridge = []; _shut0 = false
	if follows: _bridge = [last.room, p[-1], room]
	var d0 := Room.door(room, 0); var by := (seat(link.me) - 1.5) * 0.7
	if follows and (me.alive() or me.skull) and Room.passage_at(last.room, me.p.x, me.p.z) == p[-1]:
		var c := Room.carry(last.room, p[-1], room, me.p); me.p = c[0]; me.safe = c[0]; me.turn_world(c[1])
	else: me.place(Room.from_door(d0, Vector3(by, 0, 2.0 if follows else -1.6)), Room.yaw_out(d0) + PI)
	if fresh:
		cards = {}; due.clear(); tally = {"kills": 0, "rooms": 0, "falls": 0, "time": 0.0, "teeth": 0, "new": []}; me.hurt_by = {}; me.hurt_how = {}; me.dealt_by = {}; me.far_sum = Vector2.ZERO; me.become(cls); me.grow(1.0)
		if not path.is_empty():                                          # late: what the others have found by now, as far as cards can say it
			for i in ceili(path.size() * 0.75): due.append({"why": ["skill", "item", "weapon"][i % 3], "luck": 1})
			me.kit.earn(6 * path.size())
	elif follows and me.skull: me.grow(0.4)
	if last.view: last.view.visible = false; last.view.queue_free()
	look.theme(spec.floor); view.activate(); view.light.tick(0.0, me.p)
	if not bare: for i in mini(offers.size(), room.doors.size() - 1):
		var d: Dictionary = room.doors[i + 1]; var s := Signs.make(offers[i], d.id); s.position = Room.from_door(d, Vector3(0, 2.72, -0.62)); s.rotation = Vector3(0.16, Room.yaw_out(d), 0); s.visible = false
		view.add_child(s); s.rotation_order = EULER_ORDER_YXZ; view.set_meta("sign%d" % d.id, s)
	if follows: view.door(0, true); solid.shut[0] = false
	if spec.kind == "start": _statues(d0)
	phase = ""; since = 0.0; count = 0.0; door = 0; me.arts.enter(); me.kit.tell("enter"); events.enter(n.event)
	if den: _look_about(); after(1.6, func(): if phase in ["calm", "fight"] and task: said.emit(task.words))
	entered.emit()

var arms := {}                                                 # friend -> what he holds
var _moves := []                                               # [node, act, s, s in all]: lids and doors of things that take a moment
func _quietly() -> void:                                        # what lives without a fight
	if straw: straw.tick(dt)
	for s in statues: s.node.visible = s.cls != cls and s.p.distance_to(me.p) > 0.75; s.node.pose(0.0, 0.0, 0.0, dt)
	_cleared_away()
	for m in _moves.duplicate():
		m[2] += dt
		if not is_instance_valid(m[0]): _moves.erase(m); continue
		m[0].act(m[1], clampf(m[2] / m[3], 0.0, 1.0)); if m[2] >= m[3]: _moves.erase(m)
	var hold := [me.kit.weapon.id, link.seats.size()]
	if hold != _told: _told = hold; link.tell("arm", [me.kit.weapon.id])
	var t: int = _near_thing().get("id", -1) if phase == "clear" and me.alive() else -1
	if t != _lit:
		if view.things.has(_lit): view.things[_lit].act("lift", 0.0)
		_lit = t; if view.things.has(t): view.things[t].act("lift", 1.0)
var _told := []
var _lit := -1

func _statues(d: Dictionary) -> void:                            # who one wants to be: four of them stand there, "use" takes one
	for i in 4:
		var n: Node3D = bare.figure() if bare else Hero.new(); view.add_child(n); n.setup(i, Table.CLASSES[i])
		n.position = Room.from_door(d, Vector3([-3.7, -1.6, 1.6, 3.7][i], 0, [-4.4, -5.2, -5.2, -4.4][i])); n.position.y = solid.floor_at(n.position); n.rotation.y = Room.yaw_out(d) + PI
		statues.append({"cls": Table.CLASSES[i], "p": n.position, "node": n})
	for q in [Vector3(0, 0, -7.4), Vector3(0, 0, -6.6), Vector3(1.0, 0, -8.2), Vector3(-1.0, 0, -8.2)]:
		var at := Room.from_door(d, q); at.y = solid.floor_at(at)
		if absf(at.y) < 1.0 and solid.fits(at, 0.7): straw = preload("res://game/straw.gd").new(); view.add_child(straw); straw.setup(self, at, Room.yaw_out(d) + PI); break

func bring(p: Vector3) -> Array:                                # a place in the last room's passage, seen from this one: [place, turn] or []
	return Room.carry(_bridge[0], _bridge[1], _bridge[2], p) if _bridge and Room.passage_at(_bridge[0], p.x, p.z) == _bridge[1] else []

func phase_is(s: String) -> void:                               # the picture and the walls follow the phase, on every machine
	if s == phase: return
	var was := phase; phase = s
	match s:
		"calm": pass
		"over", "won": tally.teeth += 10 if s == "won" else 0; tally.new = Book.home(tally.teeth, s == "won")
		"fight":
			_close_entry(); view.bars(true)
			if was != "": feel.emit("wake", 1.0)
		"clear":
			if was in ["fight", "calm"]: feel.emit("clear", 1.0); fallen.cleared(_fell)
			view.bars(false)
			for i in range(1, room.doors.size()): if view.has_meta("sign%d" % i): view.get_meta("sign%d" % i).visible = true
			if me.waiting: _late_in()
			elif me.skull: me.grow(0.4)
		"go": view.bars(false); view.door(door, true); solid.shut[door] = false; prepare(door); feel.emit("door", 1.0)
		"shut":
			solid.shut[door] = true; view.door(door, false); feel.emit("door", 0.6)
			if me.alive() and Room.passage_at(room, me.p.x, me.p.z) != door: me.place(Room.from_door(Room.door(room, door), Vector3((seat(link.me) - 1.5) * 0.6, 0, 1.2)), Room.yaw_out(Room.door(room, door)))

func _close_entry() -> void:                                    # nobody stays behind in the passage
	if _shut0: return
	_shut0 = true; solid.shut[0] = true; view.door(0, false)
	var d: Dictionary = Room.door(room, 0); var q := Room.to_door(d, me.p)
	if absf(q.x) < 1.6 and q.z > -0.9 and me.alive(): me.p = Room.from_door(d, Vector3(clampf(q.x, -0.8, 0.8), 0, -0.95))       # nor in the door itself

# ------------------------------------------------------------------ every frame
func tick(dt_: float) -> void:
	dt = dt_; ticks += 1; link.poll(dt)
	if link.status != "in" or not _sync(): return
	since += dt; stay += dt; tally.time += dt
	for l in _later.duplicate():
		l[0] -= dt
		if l[0] <= 0.0: _later.erase(l); l[1].call()
	_hurry(); me.tick(dt); fallen.tick(dt); _quietly(); _marks(dt); events.tick(dt); shots.tick(dt); zones.tick(dt); _shocks(dt); _spikes()
	if not _claims.is_empty(): link.tell("hits", _claims.values(), Link.HOST); _claims = {}
	if link.is_host():
		host.tick(dt)
		if room.is_empty(): return
		phase_is(host.phase); since = host.since; door = host.door; count = host.count; carried = {}
		for s in host.carried: carried[s] = host.carried[s][0]
	for id in others: others[id].show_state(link.around(id), dt) if link.peers.has(id) and not link.around(id).is_empty() else null
	for m in monsters.values(): if m.hp > 0.0: m.every_tick(dt)
	if not _shut0 and phase in ["calm", "clear"] and Room.to_door(Room.door(room, 0), me.p).z < -2.5 and others.values().all(func(o): return o.where != step() or Room.to_door(Room.door(room, 0), o.p).z < -1.2): _close_entry()
	if phase == "clear" and door > 0 and count > 0.0: prepare(door)
	_threats(); _build(4000)
	if input.pressed("use"): use()
	if cards.is_empty() and not due.is_empty() and (me.waiting or phase != "fight" and me.alive()): _deal()    # who has to wait chooses meanwhile
	for g in pings: g.t += dt
	pings = pings.filter(func(g): return g.t < 5.0)
	input.show_use = usable() != ""
	view.light.tick(dt, me.eye() if gaze == null else gaze)

func _state(_room: int) -> Variant:
	if room.is_empty(): return [null, null]
	var w: Variant = null
	if link.is_host(): w = host.world()
	return [[step(), Table.CLASSES.find(cls), called, me.state()], w]

func _sync() -> bool:                                           # what the host says becomes true here. False while there is no room yet
	if link.is_host(): return not room.is_empty()
	var n := Pack.list(Pack.at(link.newest(link.host), 1), 10)
	if n.is_empty(): return not room.is_empty()
	_world = n
	var p := Pack.list(n[1]).filter(func(x): return x is int and x > 0 and x < 4)
	if p.size() > 60: return false
	if room.is_empty() or p != path or Pack.whole(n[0]) != seed_:
		var first := room.is_empty(); var same := Pack.whole(n[0]) == seed_
		seed_ = Pack.whole(n[0]); _enter(p, not same or first)
		if first:
			if Pack.text(n[2]) in ["fight", "shut", "go"]: me.waiting = true; me.hands.visible = false
			for x in Pack.list(n[8]): _smash(Pack.whole(x), false)
		elif same and me.waiting: me.grow(1.0)
	door = Pack.whole(n[4]); count = Pack.num(n[5]); since = Pack.num(n[3])
	var gone := Pack.list(n[8])                                           # somebody may have told only half of us before he left
	for x in gone: if not _broken.has(x): _smash(Pack.whole(x), true)
	for x in _broken: if now() - _broken[x] > 2500 and not gone.has(x): _broken[x] = now(); link.tell("smash", [x], Link.HOST)
	phase_is(Pack.text(n[2], 8)); carried = {}; events.hear(Pack.at(n, 10))
	var c := Pack.dict(n[6])
	for s in c: if s is String and c[s] is String: carried[s] = c[s]
	# monsters, a moment later
	var a: Array = link.around(link.host)
	var old := Pack.list(Pack.at(a[0], 1), 10); var new := Pack.list(Pack.at(a[1], 1), 10)
	if new.is_empty() or Pack.list(new[1]) != path or Pack.whole(new[0]) != seed_: return true
	if old.is_empty() or Pack.list(old[1]) != path: old = new
	var was := {}; var here := {}
	for x in Pack.list(old[7]): if Pack.list(x, 9): was[x[0]] = x
	for x in Pack.list(new[7]):
		if x is int: x = _full.get(x)                                        # sleeps on as it was
		elif Pack.list(x, 9): _full[x[0]] = x
		if not Pack.list(x, 9) or not x[0] is int or now() - _dead.get(x[0], -9999) < 2500: continue
		here[x[0]] = true
		if not monsters.has(x[0]):
			var w := Pack.whole(x[1]); var kind: String = Table.KINDS[clampi(w % 32, 0, Table.KINDS.size() - 1)]
			add_monster(x[0], kind, Vector3(Pack.num(x[2]), Pack.num(x[3]), Pack.num(x[4])), Pack.num(x[5]) * 0.01, Table.RULES[clampi(w / 32, 0, Table.RULES.size() - 1)]).hp = Pack.num(x[8])
		var m: Node = monsters[x[0]]
		if Pack.num(x[8]) < m.hp - 0.5: m.settled(m.hp - Pack.num(x[8])); m.visual.hurt()
		m.guest_tick(was.get(x[0], x), x, a[2], dt)
	for id in monsters.keys():
		if not here.has(id): fallen.gone(monsters[id]); monsters[id].fall(); monsters.erase(id)
	return true

func add_monster(id: int, kind: String, p: Vector3, yaw: float, rule := "") -> Node:
	var own := "res://game/monsters/%s.gd" % ("riser" if kind == "hollow" and me.rules else kind)      # the dead of this town are no soldiers
	var m: Node = load(own if ResourceLoader.exists(own) else "res://game/monster.gd").new()
	look.world.add_child(m); m.setup(self, id, kind, p, yaw, rule); monsters[id] = m
	return m

# ------------------------------------------------------------------ what happens
func _heard(from: String, what: String, a: Array) -> void:
	if room.is_empty() and what != "again": return
	match what:
		"hits", "steal", "grab", "drop", "chest":
			if link.is_host(): host.heard(from, what, a)
		"atk":
			var m: Variant = monsters.get(Pack.whole(Pack.at(a, 0)))
			if m != null and a.size() >= 9 and m.hp > 0.0: m.heard_attack(a, link.when(from, Pack.num(a[5])))
		"halt":
			var m: Variant = monsters.get(Pack.whole(Pack.at(a, 0)))
			if m != null: m.heard_halt(Pack.text(Pack.at(a, 1), 8), Pack.num(Pack.at(a, 2), 0.9))
		"dead": _dies(Pack.whole(Pack.at(a, 0)), Pack.text(Pack.at(a, 1), 40), Pack.at(a, 2) == true, Pack.at(a, 3) == true)
		"grow":
			if Pack.at(a, 0) == link.me and me.skull: me.grow(clampf(Pack.num(Pack.at(a, 1), 0.4), 0.1, 1.0), null if Pack.at(a, 2) == null else Pack.vec(a[2]))
		"smash": _smash(Pack.whole(Pack.at(a, 0)), true)
		"act": events.asked(from, a)
		"deed": events.deed(from, a)
		"fell":
			if from != link.me and others.has(from): said.emit("%s fell apart" % name_of(from))
			elif from == link.me: tally.falls += 1
		"clear":
			if spec.kind != "treasure": _paid()
			else: me.kit.earn(16); me.kit.tell("clear")
		"cast":
			var kind := Pack.text(Pack.at(a, 1), 10)
			if a.size() >= 8 and zones.list.size() < 60: zones.add({"id": Pack.text(a[0], 20), "kind": kind, "p": Pack.vec(a[2]), "r": clampf(Pack.num(a[3]), 0.1, 12.0), "life": clampf(Pack.num(a[4]), 0.1, 30.0), "stick": Pack.text(a[5], 40), "num": clampf(Pack.num(a[6]), 0.0, 40.0), "flags": Pack.whole(a[7]), "by": from})
		"zend": zones.drop(Pack.text(Pack.at(a, 0), 20))
		"fx": if from != link.me and a.size() >= 4: flash(Pack.text(a[0], 10), Pack.vec(a[1]), Pack.vec(a[2]), clampf(Pack.num(a[3]), 0.1, 12.0))
		"arm": arms[from] = Pack.text(Pack.at(a, 0), 30)
		"enter": if Pack.at(a, 0) == link.me and me.waiting: _late_in()
		"mend":
			var c := Pack.vec(Pack.at(a, 0))
			if me.p.distance_to(c) < Pack.num(Pack.at(a, 1)) + 0.5: var got: float = me.heal(clampf(Pack.num(Pack.at(a, 2)), 0.0, 60.0), from != link.me); flash("heal", me.p, me.p, 1.0); if me.rules and from == link.me: me.rules.healed(got)
		"gold": if Pack.at(a, 0) == link.me: me.kit.earn(clampi(Pack.whole(Pack.at(a, 1)), 0, 200)); feel.emit("gold", 1.0); said.emit("It gives it back, with interest")
		"say": said.emit(Pack.text(Pack.at(a, 0), 40))
		"ping": pings.append({"from": from, "kind": PINGS[clampi(Pack.whole(Pack.at(a, 0)), 0, 3)], "p": Pack.vec(Pack.at(a, 1)), "t": 0.0}); feel.emit("card", 0.4)
		"gift": if Pack.at(a, 0) == link.me: _gift(from, Pack.text(Pack.at(a, 1), 24))
	news.emit(what, a)

func name_of(id: String) -> String: return others[id].called if others.has(id) and others[id].called != "" else "A friend"

func _smash(id: int, loud: bool) -> void:
	if not view.things.has(id): return
	var t: Dictionary = room.things[id]; var p := Vector3(t.x, t.y, t.z)
	if not Room.THINGS[t.kind].has("hp"): return
	view.smash(id); solid.remove(id); _broken[id] = now()
	if link.is_host() and not host.smashed.has(id): host.smashed.append(id)
	if not loud: return
	fx.burst(p + Vector3.UP * 0.5, 14); feel.emit("smash", 1.0)
	if link.is_host(): host.noise(p, 26.0 if t.kind == "keg" else 7.0, 1.7 if t.kind == "keg" else 0.4)
	if t.kind == "urn" and hash([seed_, step(), id]) % 3 == 0: me.kit.earn(2); _coins(p + Vector3.UP * 0.4, 5); feel.emit("gold", 0.5)
	elif t.kind == "urn" and hash([seed_, step(), id, link.me]) % 1000 < Drops.URN * 1000: fallen.spill(p, 1, 0.0, "urn%d" % id)
	if t.kind == "keg":
		view.light.add(p + Vector3.UP, 9.0, 0.45); fx.burst(p + Vector3.UP, 24, 9.0); look.flash = maxf(look.flash, 0.35); feel.emit("boom", 1.0)
		shake_near(p, 1.0); flash("nova", p, p, 3.6)
		if me.p.distance_to(p) < 3.2: me.hurt(20.0, p)
		if link.is_host():
			for m in monsters.values():
				var d: Vector3 = m.p - p
				if m.hp > 0.0 and d.length() < 3.8: m.struck(70.0 * (Host.Foes.LIFE * Host.Foes.grown(m.level) if me.rules else Table.tougher(1, spec.at, spec.floor)), Vector3(d.x, 0, d.z).normalized() * 2.0, "", Table.HEAVY | Table.FIRE)
		for o in room.things:                                            # and the next one
			if o.kind == "keg" and view.things.has(o.id) and Vector3(o.x, o.y, o.z).distance_to(p) < 3.2: after(0.18, _smash.bind(o.id, true))

## The monster one would hit: nearest to the middle of the view within reach (m) and angle (degrees to each side)
func aimed(eye: Vector3, dir: Vector3, reach: float, angle: float) -> Node:
	var best: Node = null; var bd := INF
	for m in monsters.values():
		if m.hp <= 0.0 or m.doomed or m.state == "rise": continue
		var d: Vector3 = m.middle() - eye; var l := Vector2(d.x, d.z).length()
		if l - m.k.r > reach: continue
		var a := rad_to_deg(Vector2(d.x, d.z).angle_to(Vector2(dir.x, dir.z))) if l > 0.4 else 0.0
		if absf(a) > angle + rad_to_deg(atan2(m.k.r, maxf(l, 0.5))): continue
		var s := absf(a) * 0.05 + l
		if s < bd and solid.sees(eye, m.middle()): bd = s; best = m
	return best

func blow(eye: Vector3, dir: Vector3, w: Dictionary) -> Array:      # a swing of this machine's hero: finds what it meets, shows it at once, claims it
	var o := []; var flat := Vector3(dir.x, 0, dir.z).normalized()
	if straw: var d: Vector3 = straw.p - eye; d.y = 0; if d.length() < w.reach + 0.3 and (w.arc >= 180.0 or rad_to_deg(d.angle_to(flat)) < w.arc + 12.0): straw.hit(0.35)
	events.blow(eye, flat, w)
	for m in monsters.values():
		var d: Vector3 = m.p - eye; d.y = 0; var l := d.length()
		if m.hp <= 0.0 or m.doomed or m.state == "rise" or l - m.k.r > w.reach or absf(m.middle().y - eye.y) > 2.4: continue
		if l > 0.8 and w.arc < 180.0 and rad_to_deg(d.angle_to(flat)) > w.arc + rad_to_deg(atan2(m.k.r, l)): continue
		if not solid.sees(eye, m.middle()): continue
		o.append(m); me.strike(m, w.dmg, flat, int(w.get("bits", 0)), w.get("src", "attack"))
	for id in view.things.keys():
		var t: Dictionary = room.things[id]
		if not Room.THINGS[t.kind].has("hp"): continue
		var d := Vector3(t.x - eye.x, 0, t.z - eye.z)
		if d.length() < w.reach and absf(t.y + 0.5 - eye.y) < 2.0 and (d.length() < 0.7 or rad_to_deg(d.angle_to(flat)) < w.arc): link.tell("smash", [id])
	return o

func claim(m: Node, n: int, dir: Vector3, bits: int, hot: float) -> void:      # goes to the host at the end of the frame
	if not _claims.has(m.id): _claims[m.id] = [m.id, 0, 0.0, 0.0, 0, 1.0 + hot]
	var c: Array = _claims[m.id]; c[1] += n; c[4] |= bits
	if Vector2(dir.x, dir.z).length() > Vector2(c[2], c[3]).length(): c[2] = snappedf(dir.x, 0.01); c[3] = snappedf(dir.z, 0.01)

func killed(m: Node) -> void:                                    # by me; once, as soon as I can know it
	if _kills.has(m.id): return
	_kills[m.id] = true; tally.kills += 1; me.kit.tell("kill"); feel.emit("kill", 1.0)
	if me.kit.has("quiver") and "gift" in me.arts: me.arts.gift = 3
	if me._hid.has(m.id) and me.hook("vanish"): me.unseen = 4.0      # Never Here
	if me._hid.has(m.id) and me.hook("scare"): for o: Node in monsters.values(): if o != m and o.hp > 0.0 and not o.lies() and o.p.distance_to(m.p) < 6.0: if not o.aware(): host.wake(o); o.flee_t = 3.0      # Stories Travel
	if m.kind == "hollow" and me.hook("staydown"): me.rules.healed(me.heal(me.most * 0.04))      # Let Them Lie

func _dies(id: int, by: String, frozen: bool, away: bool) -> void:
	_dead[id] = now()
	if not monsters.has(id):
		if not away: fallen.late(id)
		return
	var m: Node = monsters[id]; m.hp = 0.0
	if not away:
		fallen.fell(m); if me.rules and m.kind != "grave": fallen.lay(m)
		fx.burst(m.middle(), 10); if me.rules == null: me.kit.earn(m.k.get("purse", 0) * 0.4 * (2.0 if m.rule != "" else 1.0) / (0.55 + 0.45 * maxi(1, link.seats.size())))
		if by == link.me: killed(m)
		else: feel.emit("kill", 0.6)
		if frozen: flash("shatter", m.middle(), m.middle(), 1.0)
		if frozen and by == link.me and me.kit.has("glassware"): me.area(m.p, 3.2, 40.0, Table.FROST, "ring", "burst")
		if me.rules == null: _coins(m.middle(), 3 + int(m.k.get("purse", 0) * 0.5))
		_fell = m.p
	else: said.emit("It got away with the gold")
	m.fall(); monsters.erase(id)

# ------------------------------------------------------------------ a large place: what to do, where to, and quicker on one's feet
func _hurry() -> void:                                          # 1.5 s without a fight and a thumb all the way up: he runs, until somebody asleep is close before him
	var l: float = me.life + me.guard; var busy := l < _life_was - 0.5; _life_was = l; var hush := false
	for m in monsters.values():
		if m.hp <= 0.0 or m.kind == "grave": continue
		var d: float = m.p.distance_to(me.p)
		if m.aware(): busy = busy or d < 15.0
		elif d < 9.0 and in_view(m.p): hush = true
	_calm_t = 0.0 if busy or not me.alive() else _calm_t + dt
	running = move_toward(running, 1.0 if _calm_t > 1.5 and not hush and me.ground and input.move.y > 0.75 and input.move.length() > 0.9 and not me.dodging() and not me.sprints and me.arts.speed() > 0.95 else 0.0, dt * 3.0)
	if running <= 0.0 or not me.held.is_empty() or not me.ground or me.dodging(): return
	var was: Vector3 = me.p; me.p = me._off_the_edge(solid.move(was, me._held_off(Vector3(me.v.x, 0, me.v.z) * (Table.RUN - 1.0) * running * dt), Table.HERO.r), was)
func _look_about() -> void:                                      # what is left to do, from what this machine sees of the monsters
	var roots := []; var key: Node = null; var by := {}
	for m in monsters.values():
		if m.hp <= 0.0: continue
		if m.kind == "grave": roots.append(m); continue
		if m.bearer or m.on(Table.ON.key): key = m
		var i: int = m.pack_ if m.pack_ >= 0 else -m.id; if not by.has(i) or m.p.distance_to(me.p) < by[i].p.distance_to(me.p): by[i] = m
	marks = []; var kind: String = den.task
	match kind:
		"roots": task = {"kind": kind, "words": Packs.WORDS.roots if roots.size() != 1 else "One root left", "left": roots.size(), "all": den.roots.size()}; for m in roots: _mark("root", m.p + Vector3.UP * 1.4)
		"key": task = {"kind": kind, "words": Packs.WORDS.key, "left": int(key != null), "all": 1}; if key: _mark("key", key.middle())
		_:
			var n: int = by.keys().filter(func(i): return i >= 0).size()                      # a robber or one who was called is no pack
			task = {"kind": kind, "words": Packs.WORDS.packs if n > 1 else "The last ones", "left": mini(by.size(), maxi(1, n)), "all": 0}; var l := by.values(); l.sort_custom(func(a, b): return a.p.distance_to(me.p) < b.p.distance_to(me.p))
			if l.size() > 2: l = l.slice(0, 1) if _calm_t > 5.0 else []                  # the nearest ones, when nothing has happened for a while
			for m in l: _mark("pack", m.middle())
func _mark(kind: String, p: Vector3) -> void: marks.append({"kind": kind, "p": p, "side": 0.0, "far": 0.0, "seen": false})
func _rare(id: String) -> int: return clampi(int(id.get_slice(":", 3)), 0, 4)
func _marks(dt_: float) -> void:
	_marks_t -= dt_
	if _marks_t <= 0.0:
		_marks_t = 0.25; marks = []
		if den and phase in ["calm", "fight"]: _look_about()
		else:
			task = {}
			if den and phase == "clear": for d in room.doors: if d.id > 0: _mark("door", Room.from_door(d, Vector3(0, 1.6, 0)))
			if den and phase == "clear":                              # what still lies about behind a wall: the three best
				var l := drops.duplicate(); l.sort_custom(func(a, b): return _rare(a.id) > _rare(b.id))
				for d in l.slice(0, 3): _mark("loot", d.p); marks[-1].rare = _rare(d.id)
	for m in marks: m.side = side_of(m.p); m.far = m.p.distance_to(me.p); m.seen = absf(m.side) < 0.8 and solid.sees(me.p + Vector3.UP * 1.5, m.p)

func smash_near(p: Vector3, r: float) -> void:
	for id in view.things.keys():
		var t: Dictionary = room.things[id]
		if Room.THINGS[t.kind].has("hp") and Vector2(t.x - p.x, t.z - p.z).length() < r and absf(t.y - p.y) < 2.0: link.tell("smash", [id])
func side_of(q: Vector3) -> float: return -wrapf(atan2(me.p.x - q.x, me.p.z - q.z) - me.yaw, -PI, PI)      # radians to the right of where I look
func in_view(q: Vector3, r := 0.0) -> bool: return absf(side_of(q)) < 0.86 + atan2(r, maxf(1.0, me.p.distance_to(q))) and solid.sees(me.p + Vector3.UP * 1.5, q + Vector3.UP * 1.2)
func beware(m: Node) -> void:                                    # a wind-up has begun
	var left: float = (m.blow.at - now()) * 0.001
	if left < 0.12 or m.blow.has("told") or not me.alive() or not m.meant_for_me() or in_view(m.p, m.k.r): return
	m.blow.told = true; threats.append({"id": m.id, "p": m.p, "side": side_of(m.p), "left": left, "all": left, "seen": false})
	threat.emit(m.p, side_of(m.p), left); feel.emit("behind", clampf(1.2 - m.p.distance_to(me.p) / 14.0, 0.3, 1.0))
func _threats() -> void:                                        # also for whoever turns his back or walks into it while it winds up
	for m in monsters.values(): if not m.blow.is_empty() and m.hp > 0.0: beware(m)
	for t in threats.duplicate():
		t.left -= dt; var m: Variant = monsters.get(t.id)
		if t.left <= 0.0 or m == null or m.hp <= 0.0 or m.blow.is_empty(): threats.erase(t); continue
		t.p = m.p; t.side = side_of(m.p); t.seen = in_view(m.p, m.k.r)

func shake_near(p: Vector3, k: float) -> void: me.shake(k * clampf(1.2 - me.p.distance_to(p) / 12.0, 0.0, 1.0))
func flash(kind: String, from: Vector3, to: Vector3, size: float, share := false) -> void:
	if not bare: Spells.flash(self, kind, from, to, size)
	if share and not link.peers.is_empty(): link.tell("fx", [kind, from, to, size])
func cast(kind: String, p: Vector3, r: float, s: float, stick := "", num := 0.0, flags := 0) -> void: link.tell("cast", [zones.new_id(), kind, p, r, s, stick, num, flags])
func steal(m: Node, n: int) -> void:                             # it has its hand in my purse
	var g := mini(me.kit.gold, n)
	if g > 0: me.kit.gold -= g; link.tell("steal", [m.id, g], Link.HOST); said.emit("It has your gold")
func friends_near(p: Vector3, r: float) -> int: return others.values().filter(func(o): return o.alive() and o.p.distance_to(p) < r).size()
func friend_in_sight(eye: Vector3, dir: Vector3, far: float) -> Node:
	var best: Node = null; var ba := 24.0
	for o in others.values():
		var d: Vector3 = o.p + Vector3.UP - eye
		if o.alive() and d.length() < far and rad_to_deg(d.angle_to(dir)) < ba and solid.sees(eye, o.p + Vector3.UP): ba = rad_to_deg(d.angle_to(dir)); best = o
	return best
func boss() -> Node:                                             # what deserves a long bar: IT, else an elite
	for m in monsters.values(): if m.kind == "it": return m
	for m in monsters.values(): if (m.rule != "" or m.kind == "clerk") and m.aware(): return m
	return null

## What a friend's deed throws, so that one sees it fly. It hurts nobody here: his machine does that
const ECHO := {"arrow": ["arrow", 36.0, 1.0], "pierce": ["pierce", 44.0, 1.0], "knife": ["knife", 25.0, 0.45], "bolt": ["bolt", 24.0, 1.2], "fireball": ["fireball", 19.0, 1.6], "bead": ["bead", 21.0, 1.2], "throw": ["shield", 21.0, 0.7], "censer": ["ember", 17.0, 0.55]}
func echo(o: Node, what: String) -> void:
	if not ECHO.has(what): return
	var e: Array = ECHO[what]; var held := str(arms.get(o.id, "")); var fam := held.get_slice(":", 1); var f := Vector3(-sin(o.yaw) * cos(o.pitch), sin(o.pitch), -cos(o.yaw) * cos(o.pitch))
	if fam == "lantern" and what == "bolt" and not bare:
		var c: Vector3 = o.body.n.weapon.shine() if o.body.n.get("weapon") else Vector3(0.35, 0.65, 1.0); o.cone = load("res://dark/magic/spells.gd").beam(o.cone, view, o.p + Vector3.UP * 1.25 + f * 0.5, f, 6.8, 24.0, Color(c.x, c.y, c.z), 0.55); return
	if what == "bolt" and fam == "orb": e = ["orb", 17.0, 0.45]
	if what == "knife" and fam == "chakram": e = ["chakram", 21.0, 0.62]
	shots.fire({"kind": e[0], "speed": e[1], "life": e[2], "from": o.p + Vector3.UP * 1.35 + f * 0.6, "dir": f, "show": true, "arm": held, "bits": Table.ELEMENTS.get(held.get_slice(":", 2), 0)})

func _shocks(dt_: float) -> void:                                # rings that run over the floor: be further away, higher, or in the middle of a dodge
	for w in waves.duplicate():
		var was: float = w.t; w.t += dt_
		if w.t < 0.0: continue
		if was <= 0.0 or not w.has("node"): w.node = bare.figure() if bare else Spells.zone("ring", w.far); view.add_child(w.node); w.node.position = w.p; shake_near(w.p, 0.6)
		var r: float = 1.4 + w.speed * w.t; w.node.reach(r); var d := Vector2(me.p.x - w.p.x, me.p.z - w.p.z).length()
		if not w.done and absf(d - r) < 0.4 and d < w.far and absf(me.p.y - w.p.y) < 0.5: w.done = true; var m: Variant = monsters.get(w.who); if m != null: me.hurt(w.dmg, w.p, false, m)
		if r > w.far: w.node.gone(); waves.erase(w)

func spike(t: Dictionary) -> float:                              # 0 down, up to 0.99 a warning, 1 up
	var u := fposmod(world_clock() + t.id * 0.9, Table.SPIKES.every)
	return 1.0 if u < Table.SPIKES.up else 0.0 if u < Table.SPIKES.every - Table.SPIKES.warn else 0.99 * (u - Table.SPIKES.every + Table.SPIKES.warn) / Table.SPIKES.warn
func _spikes() -> void:
	for t in room.things:
		if t.kind != "spikes" or not view.things.has(t.id): continue
		var k := spike(t) if phase in ["calm", "fight"] else 0.0; view.things[t.id].act("up", 1.0 if k >= 1.0 else k * 0.18)
		if k < 1.0: _spiked.erase(t.id)
		elif not _spiked.has(t.id) and me.alive() and me.ground and absf(me.p.x - t.x) < 0.75 and absf(me.p.z - t.z) < 0.75 and absf(me.p.y - t.y) < 0.6: _spiked[t.id] = true; me.hurt(Table.SPIKES.dmg * (0.6 if me.rules else Table.harder(spec.at, spec.floor)), Vector3(t.x, t.y, t.z))

# ------------------------------------------------------------------ what a room pays, each player for himself
var _stands: Array[Node] = []                                   # one for each of `due`, the oldest first (and one for the open cards)
var _fell := Vector3.INF                                       # where the last of them died
func _coins(p: Vector3, n: int) -> void: if not bare: fx.throw("gold", p, clampi(n, 0, 14), Vector3.UP * 2.6, 1.5, 0.06, 2.6)
func _raise(slot: String, luck: float) -> void:                  # what the room pays stands on its floor, for me alone, until I took it or left it
	if bare or not Fx.Look.dark: return
	var to: Vector3 = me.forward(); var p: Vector3 = me.p + to * 2.6
	for q: Vector3 in [_fell, me.p + to * 2.6, me.p + to.rotated(Vector3.UP, 0.7) * 2.2, me.p + to.rotated(Vector3.UP, -0.7) * 2.2, me.p + to * 1.4]:
		if q.is_finite() and q.distance_to(me.p) < 9.0 and q.distance_to(me.p) > 1.2 and solid.fits(q, 0.35) and absf(solid.floor_at(q) - me.p.y) < 1.2 and not _stands.any(func(s): return is_instance_valid(s) and s.position.distance_to(q) < 0.9): p = q; break
	var n: Node3D = load("res://dark/things/loot.gd").make({"slot": slot, "rare": clampi(roundi(luck), 0, 2)}); p.y = solid.floor_at(p); n.position = p; n.rotation.y = atan2(me.p.x - p.x, me.p.z - p.z); view.add_child(n)
	if slot in ["life", "gold"]: _coins(p + Vector3.UP * 0.8, 12 if slot == "gold" else 0); n.act("lift", 1.0); get_tree().create_timer(1.1).timeout.connect(func(): if is_instance_valid(n): n.take())
	else: _stands.append(n)
func _cleared_away() -> void:                                    # taken, given away or refused
	while _stands.size() > due.size() + int(not cards.is_empty() and not cards.shop): var n: Variant = _stands.pop_front(); if is_instance_valid(n): n.take()
	if not cards.is_empty() and _stands and is_instance_valid(_stands[0]): _stands[0].act("lift", 1.0)
func _paid() -> void:
	if spec.pay != "": _raise(spec.pay, spec.luck)
	tally.rooms += 1; tally.teeth += {"elite": 3, "boss": 10}.get(spec.kind, 1); me.kit.tell("clear"); me.heal(me.most * 0.08, true); me.kit.earn(spec.purse)
	match spec.pay:
		"life": me.heal(me.most * 0.45, true, true); flash("heal", me.p, me.p, 1.0)
		"gold": me.kit.earn(26 + 10 * spec.luck + 12 * spec.floor); feel.emit("gold", 1.0)
		"": pass
		_: due.append({"why": spec.pay, "luck": spec.luck})
	if spec.get("large", false): due.append({"why": "item" if spec.pay != "item" else "skill", "luck": spec.luck})      # a large place is worth two
	if spec.kind == "boss": due.append({"why": "skill", "luck": 2}); _raise("skill", 2.0); me.heal(me.most * 0.5, true, true)
func _rng(what: Variant) -> RandomNumberGenerator: var g := RandomNumberGenerator.new(); g.seed = hash([seed_, path, link.me, what, me.kit.ids.size()]); return g
func _deal() -> void:
	var d: Dictionary = due.pop_front(); var l := Loot.cards(d.why, me.kit, _rng(due.size()), d.luck)
	if l.is_empty(): me.kit.earn(20); return
	cards = {"why": d.why, "list": l, "shop": false}; feel.emit("card", 1.0)

func take(i: int) -> void:                                       # one of the cards
	if cards.is_empty() or i < 0 or i >= cards.list.size(): return
	var c: Dictionary = cards.list[i]
	if c.has("price"):
		if me.kit.gold < c.price: said.emit("Not enough gold"); return
		me.kit.gold -= c.price; cards.list.remove_at(i)
	elif not cards.shop: cards = {}
	if c.kind == "deal": _bargain(c.id)
	else: _have(c.id, "")
	if not cards.is_empty() and cards.list.is_empty(): cards = {}
func refuse() -> void:                                           # none of them: a little gold for it
	if not cards.is_empty() and not cards.shop: me.kit.earn(12); feel.emit("gold", 0.6)
	cards = {}
func give(i: int, to := "") -> void:                             # instead of taking one: a friend gets it. Not his class: it becomes something as good for him
	if cards.is_empty() or cards.shop or i < 0 or i >= cards.list.size(): return
	if not others.has(to):
		to = ""; var bd := INF
		for o in others.values(): if o.where == step() and o.p.distance_to(me.p) < bd: bd = o.p.distance_to(me.p); to = o.id
	if to == "": return
	link.tell("gift", [to, cards.list[i].id], to); said.emit("For %s" % name_of(to)); cards = {}
func _gift(from: String, id: String) -> void:
	if not Items.fits(id, cls) or me.kit.full(id):
		var c := Items.card(id); var l := Loot.cards(c.kind if c.kind in ["skill", "item", "weapon"] else "item", me.kit, _rng(id), float(c.rare), 1)
		if l.is_empty(): me.kit.earn(20); return
		id = l[0].id
	_have(id, name_of(from))
func _have(id: String, from: String) -> void:
	me.take(id); Book.see(id); got.emit(id, from); feel.emit("card", 1.0)
	if from != "": said.emit("%s gives you %s" % [from, Items.card(id).name])
func _bargain(id: String) -> void:
	match id:
		"!heal": me.heal(me.most * 0.5, true, true); flash("heal", me.p, me.p, 1.0)
		"!pray": me.heal(me.most * 0.25, true, true); flash("heal", me.p, me.p, 1.0)
		"!blood": me.kit._scar -= 0.2; me.fit(); due.append({"why": "item", "luck": 3})
		"!coin": me.kit.gold = 0; me.heal(me.most, true, true); due.append({"why": "skill", "luck": 1})
		"!limb": me.kit.lose(me.kit.ids[-1]); me.fit(); due.append({"why": "item", "luck": 1}); due.append({"why": "skill", "luck": 1})

func ping(kind: String, at: Variant = null) -> void:             # help here loot run
	var p: Vector3
	if at is Vector3: p = at
	else: var e: Vector3 = me.eye(); var d: Vector3 = me.aim() * 24.0; p = e + d * solid.ray(e, e + d, false)
	link.tell("ping", [maxi(0, PINGS.find(kind)), p])

# ------------------------------------------------------------------ skulls in arms
func carried_by(skull: String) -> String: return carried.get(skull, "")
func carries(id: String) -> String:
	for s in carried: if carried[s] == id: return s
	return ""
func is_skull(id: String) -> bool: return me.skull if id == link.me else others.has(id) and others[id].mode == 1
func _late_in() -> void:
	if phase == "fight" and not cards.is_empty(): due.push_front({"why": cards.why, "luck": 1}); cards = {}      # no cards in front of the eyes of one who has to fight
	me.place(Room.from_door(Room.door(room, 0), Vector3(0, 0, -1.4)), me.yaw); me.grow(1.0)
func everybody_fell() -> bool: return link.seats.all(func(id): return is_skull(id) or (others.has(id) and others[id].mode == 2)) and link.seats.any(is_skull)
func usable() -> String:                                        # what "use" would do now: "" "grab" "drop" "class" "start" "trade" "pray" "open"
	if not me.alive(): return ""
	if carries(link.me) != "": return "drop"
	if _near_skull() != "": return "grab"
	if events.icon() != "": return events.icon()
	if not fallen.near().is_empty(): return "loot"
	if not fallen.at_wall().is_empty(): return "buy"
	if phase in ["clear", "go"]:
		var s := _near_statue()
		if not s.is_empty(): return "class" if s.cls != cls else "start" if Items.families(cls).filter(func(w): return Book.open(w)).size() > 1 else ""
		var t := _near_thing()
		if not t.is_empty(): return {"stall": "trade", "shrine": "pray", "chest": "open"}[t.kind]
	return ""
func use_words() -> String: return events.words() if usable() == events.icon() and usable() != "" else {"grab": "Take the skull", "drop": "Put it down", "class": "Be the %s" % _near_statue().get("cls", ""), "start": "Another weapon", "trade": "Trade", "pray": "Kneel", "open": "Open", "loot": "Wear it" if not str(fallen.near().get("id", "")).begins_with("w:") else "Take it", "buy": "Buy it"}.get(usable(), "")
func _near_statue() -> Dictionary:
	for s in statues: if s.p.distance_to(me.p) < 1.7: return s
	return {}
func _near_thing() -> Dictionary:
	for t in room.things: if t.kind in ["stall", "shrine", "chest"] and not used.has(t.id) and Vector2(t.x - me.p.x, t.z - me.p.z).length() < 2.4 and absf(t.y - me.p.y) < 1.2: return t
	return {}
func _near_skull() -> String:
	for id in others:
		var o: Node = others[id]
		if o.mode == 1 and o.where == step() and carried_by(id) == "" and o.p.distance_to(me.p) < 1.9: return id
	return ""
func use() -> void:
	if now() < _use_again: return                    # the answer takes a moment to come: a second tap must not undo the first
	if usable() != "": _use_again = now() + 600
	if usable() == events.icon() and events.use(): return
	match usable():
		"loot": fallen.take()
		"buy": fallen.buy()
		"grab": link.tell("grab", [_near_skull()], Link.HOST)
		"drop": link.tell("drop", [], Link.HOST)
		"class": me.become(_near_statue().cls); flash("take", me.p, me.p, 1.0); feel.emit("card", 1.0)
		"start": var w := Book.next_start(cls); me.become(cls); said.emit(Items.WEAPONS[w].name)
		"trade": if cards.is_empty(): cards = {"why": "trade", "list": Loot.goods(me.kit, _rng("shop"), spec.floor), "shop": true}; used[_near_thing().id] = true
		"pray":
			var t := _near_thing()
			if cards.is_empty(): used[t.id] = true; cards = {"why": "pray", "list": Loot.deals(me.kit, _rng("deal")), "shop": false}; if view.things.has(t.id): _moves.append([view.things[t.id], "used", 0.0, 1.2])
		"open": var t := _near_thing(); used[t.id] = true; if view.things.has(t.id): _moves.append([view.things[t.id], "open", 0.0, 0.55]); feel.emit("card", 1.0); fallen.spill(Vector3(t.x, t.y, t.z), 2, 1.0, "chest%d" % t.id); _paid(); link.tell("chest", [], Link.HOST)

# ------------------------------------------------------------------ people
func _seated(id: String) -> void:
	if id == link.me or others.has(id): return
	var o := Other.new(); look.world.add_child(o); o.setup(self, id, seat(id)); others[id] = o; said.emit("Somebody climbs down")
func _left(id: String) -> void:
	if others.has(id): said.emit("%s is gone" % name_of(id)); others[id].queue_free(); others.erase(id)
func _decides(id: String) -> void:
	if id == link.me and not room.is_empty() and _world: host.take_over(_world); phase = host.phase
	for s in link.seats: if s != link.me: _seated(s)

func close() -> void:
	link.close(); input.on = false
	for n in [view, fx, shots, zones] + others.values() + monsters.values(): if is_instance_valid(n): n.queue_free()
	if _next: _next.view.queue_free()
	me.hands.queue_free(); queue_free()
