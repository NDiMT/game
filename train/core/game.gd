extends Node
## One running game and who does what in which order. Everything else is reached from here.
##   data args keep link input pic(ture; null with blank=1) face sound eye   S (play/state.gd) deck (core/deck.gd) host me foes shells crew train land fx
##   state     "title" "wait" (for the door) "play"        players   id -> {who p yaw speed act actn act_t held hearts off gun at aim name}; me is in it too
##   ask(verb, args) -> bool    my hands do something to the train: seen at once, the host hears it, and if somebody was quicker he says no (me.refused)
##   say(kind, args, to)        everybody hears it, I at once: "fx" [word, ...] "throw" "shot" "bat" "give"
##   happen(word, arg)          for the face, the sound, the tests: signal happened       stop(s) everything that flies or runs stands still for a moment
##   alone(who) open_(who) -> code   join(code, who)   go_on(who)   leave()
##   count() players   crew_p() where those on board stand   mount_p(no) gun_p(i)   dist speed (as shown)   rebuild()
## A frame: link, input, host or what the host says, me, foes, shells, crew, train, land, fx, eye, face. Parts offer what ARCHITECTURE.md lists.
signal happened(word: String, arg: Variant)
const Link := preload("res://net/link.gd")
const Pack := preload("res://net/pack.gd")
const LETTERS := "ABCDEFGHJKLMNPQRSTUVWXYZ"
var data: RefCounted
var args := {}
var keep: RefCounted
var link := Link.new()
var input: Node
var pic: Node
var picture: Node                                               # picture.gd or none.gd: never null
var face: Node
var sound: Node
var S: RefCounted = preload("res://play/state.gd").new()
var deck: RefCounted = preload("res://core/deck.gd").new()
var eye: RefCounted = preload("res://core/eye.gd").new()
var host: RefCounted
var me: RefCounted
var foes: Node
var shells: Node
var crew: Node
var train: Node
var land: Node
var fx: Node
var state := "title"
var players := {}
var dist := 0.0
var speed := 0.0
var time := 0.0
var heavy := {}
var _stop := 0.0
var _pending: Array = []                                        # [number of the event, verb, args]
var _last: Variant = null
var _phase := "home"
func setup() -> void:
	S.data = data; S.car_of = deck.car_at; host = preload("res://play/host.gd").new(self); me = preload("res://play/me.gd").new(self); link.event.connect(_heard); link.seated.connect(_seated); link.left.connect(_left); link.decides.connect(_decides); link.changed.connect(func() -> void: happen("link", link.status)); link.state_fn = _mine
	_scene(); _stage()
func _stage() -> void:                                           # the four on the platform, to choose one of them
	var i := 0; for w: String in data.d.crew.crew: var q := _player("stage_" + w); q.who = w; q.p = Vector3(-4.2 + 2.8 * i, 1.2, 3.4); i += 1
func _scene() -> void:                                           # what stands behind the title: the train at the depot
	S.cars = [[0, 0.0, 0.0, 0], [1, 0.0, 0.0, 0]]; S.phase = "home"; S.stands = []; S.dist = 0.0; S.plat = 0.0; dist = 0.0; rebuild(); host._first_guns()
func is_host() -> bool: return link.host == link.me or link.status == "off"
func count() -> int: return clampi(players.size(), 1, 4)
func happen(w: String, a: Variant = null) -> void: happened.emit(w, a)
func say(kind: String, a: Array, to := "") -> void: link.tell(kind, a, to)
func stop(s: float) -> void: _stop = maxf(_stop, s)
func rebuild() -> void: deck.build(data, S.kinds(), S.phase in ["home", "stop"] and S.speed < 0.05 and absf(S.plat - S.dist) < 0.2)
func mount_p(no: int) -> Vector3: return deck.mounts.get(data.id("mounts", no), deck.mounts.tail).p
func gun_p(i: int) -> Vector3: return mount_p(S.guns[i][1]) if i < S.guns.size() and S.guns[i][1] >= 0 else Vector3(0, -50, 0)
func crew_p() -> Array: return players.values().filter(func(q: Dictionary) -> bool: return not q.off).map(func(q: Dictionary) -> Vector3: return q.p)
# ------------------------------------------------------------------ coming and going
func alone(who: String) -> void:
	_new(who); link.open(preload("res://net/offline.gd").new(), "", true)
	if keep.best.runs == 0 and (not keep.dry or args.has("before")): host.start(); host.travel(1)      # whoever has never played is on the rolling train at once; the depot and the map come after his first fight
func open_(who: String) -> String:
	var c := ""; for i in 4: c += LETTERS[randi() % LETTERS.length()]
	_new(who); link.open(_line(), args.get("host", c) if str(args.get("host", "1")).length() == 4 else c, true); state = "wait"; return link.code
func join(code: String, who: String) -> void: _new(who); link.open(_line(), code.to_upper(), false); state = "wait"
func go_on(who: String) -> void:
	var a: Array = keep.run(); if a.is_empty() or not S.unpack(a): alone(who); return
	_new(who, false); host.again(); _phase = S.phase; link.open(preload("res://net/offline.gd").new(), "", true); happen("phase", S.phase)
func can_play_together() -> bool: return _line() != null
func _line() -> RefCounted:
	var t: RefCounted = null; var R := preload("res://net/room.gd"); var url: String = args.get("relay", ProjectSettings.get_setting("game/relay", ""))
	if url != "": t = preload("res://net/relay.gd").new(); t.url = url
	elif R.here(): t = R.new()
	else: t = preload("res://net/relay.gd").new(); t.url = "ws://127.0.0.1:1"
	return preload("res://net/fault.gd").new(t, float(args.get("lag", "0")), float(args.get("jitter", "0")), float(args.get("loss", "0"))) if args.has("lag") or args.has("loss") else t
func _new(who: String, scene := true) -> void:
	link.close(); players.clear(); _pending.clear(); _last = null; foes.clear(); shells.clear(); S.unlocks = keep.unlocks.map(func(u: String) -> int: return data.no("unlocks", u)).filter(func(n: int) -> bool: return n >= 0)
	if scene: _scene(); host.enter("home")
	me.begin(who); state = "play"; _phase = S.phase; happen("begin", who)
func leave() -> void:
	if is_host(): link.hand_over()
	link.close(); state = "title"; players.clear(); foes.clear(); shells.clear(); _scene(); host.enter("home"); S.stands = []; _stage(); happen("title")
func _player(id: String) -> Dictionary:
	if not players.has(id): players[id] = {"safe": 0.0, "who": "gaskell", "p": Vector3(0.6, 1.2, 0), "yaw": 0.0, "speed": 0.0, "act": "idle", "actn": 0, "act_t": 0.0, "held": [], "hearts": 5, "off": false, "gun": -1, "at": -1, "aim": 0.0, "seat": 0}
	return players[id]
func _seated(id: String) -> void: _player(id); happen("came", id)
func _left(id: String) -> void: players.erase(id); happen("went", id)
func _decides(id: String) -> void:
	_player(link.me); state = "play"; happen("host", id)
	if id == link.me:
		if players.size() > 1 or _last != null: host.took_over()
		_pending.clear()
	else: ask("hello", keep.unlocks.map(func(u: String) -> int: return data.no("unlocks", u)) + [str(keep.best.runs)])
	_last = null
# ------------------------------------------------------------------ what is done to the train
var tally := {"asked": {}, "no": {}, "got": {}}                 # for tools/coop.mjs: what I asked, what was refused, what I as the host got from whom
func ask(verb: String, a: Array) -> bool:
	if is_host(): return _do(link.me, verb, a)
	if not S.apply(link.me, verb, a): return false
	tally.asked[verb] = tally.asked.get(verb, 0) + 1; _pending.append([link._n, verb, a]); link.tell("ask", [verb, a], Link.HOST); return true
func _do(who: String, verb: String, a: Array) -> bool:
	var hook: Array = []
	if verb == "hook": for h: Array in S.hooks: if h[0] == int(a[0]): hook = h
	if not S.apply(who, verb, a): return false
	host.heard(who, verb, a); if hook: host.got_hook(hook[1], hook[4], who)
	if verb == "stand" and S.phase in ["loot", "stop"]: _store()
	return true
func _heard(from: String, kind: String, a: Array) -> void:
	match kind:
		"ask": if is_host() and a.size() == 2 and a[0] is String and a[1] is Array: var k: String = from + ":" + a[0]; tally.got[k] = tally.got.get(k, 0) + 1; if not _do(from, a[0], a[1]): say("no", [a[0], a[1]], from)
		"no": tally.no[a[0]] = tally.no.get(a[0], 0) + 1; me.refused(a[0], a[1])
		"throw": if a.size() >= 10: foes.throw_(a[0], a[1], a[2], Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8]), a[9])
		"shot": if from != link.me and a.size() >= 5: shells.show_(from, a)
		"bat": if from != link.me and a.size() >= 2: shells.batted(from, a)
		"give": me.given(a[0], from)
		"fx": if a and a[0] is String: _fx(from, a[0], a.slice(1))
func _fx(from: String, w: String, a: Array) -> void:
	match w:
		"kill": shells.killed(a)
		"blow": me.near_blow(a[1], Vector3(a[2], 1.2, a[3])); var f: Object = foes.get_(int(a[0])); if f: f.sqv += 14.0
		"hearts": me.heal(int(a[0]))
		"haul": if int(a[0]) == link.seats.find(link.me): me.hauled()
		"boiler": me.near_blow("boiler", Vector3(2.5, 1.2, me.p.z * 0.5))
	fx.event(from, w, a); happen(w, a)
func landed(q: Dictionary) -> void:                              # a fork, an egg, comes down: each asks only for himself
	me.near_blow(q.how, q.b); fx.event("", "landed", [q.how, q.b.x, q.b.y, q.b.z])
# ------------------------------------------------------------------ the line
func _mine(_room: int) -> Variant: return [me.pack(), S.pack() if link.is_host() else null, foes.pack() if link.is_host() else null]
func _listen() -> void:
	var h: String = link.host; if h == "" or h == link.me or not link.peers.has(h): return
	var l: Array = link.around(h); if l.size() < 3: return
	var n: Variant = link.newest(h)
	if n != _last and n is Array and n.size() >= 3 and n[1] is Array:
		_last = n; var had: int = S.stands.size(); S.unpack(n[1]); var ack: int = link.peers[h].acked; _pending = _pending.filter(func(q: Array) -> bool: return q[0] > ack); for q: Array in _pending: S.apply(link.me, q[1], q[2])
		if had != S.stands.size(): happen("stands")
	if l[0] is Array and l[1] is Array and l[0].size() >= 3 and l[1].size() >= 3 and l[0][1] is Array and l[1][1] is Array and l[0][2] is Array and l[1][2] is Array:
		var k: float = l[2]; dist = lerpf(Pack.num(Pack.at(l[0][1], 8)), Pack.num(Pack.at(l[1][1], 8)), k); foes.see(l[0][2], l[1][2], k)
func _friends(dt: float) -> void:
	for id: String in link.seats: _player(id).seat = link.seats.find(id)
	for id: String in players.keys():
		if not link.seats.has(id): players.erase(id); continue
		var q: Dictionary = players[id]; q.act_t += dt
		if id == link.me: me.show_(q); continue
		var l: Array = link.around(id); if l.size() < 3 or not l[0] is Array or not l[1] is Array: continue
		me.read(q, l[0][0], l[1][0], l[2])
	for id: String in link.seats:                                 # two of the same: whoever came later takes the next one
		if id == link.me: break
		if players.has(id) and players[id].who == me.who and link.peers.has(id) and link.peers[id].snaps: var l: Array = data.d.crew.crew.keys(); var taken := players.keys().filter(func(x: String) -> bool: return x != link.me).map(func(x: String) -> String: return players[x].who); for w: String in l: if not taken.has(w): me.who = w; happen("who", w); break
func _ms(k: String, t: int) -> int: var n := Time.get_ticks_usec(); heavy[k] = maxf(heavy.get(k, 0.0), (n - t) / 1000.0); return n
func tick(dt: float) -> void:
	dt = minf(dt, 0.1); var t := Time.get_ticks_usec(); link.poll(dt); input.poll(dt); t = _ms("line", t)
	var still: bool = state == "play" and face.page == "pause" and count() == 1 and link._t != null and link.code == ""; var w := 0.0 if still else dt
	_stop = maxf(0.0, _stop - dt); var q := w * (0.06 if _stop > 0.0 else 1.0); var wq := q if count() == 1 else w      # alone the short stop holds the foes too
	time += w; picture.run(q)
	if state == "play" and link.status == "in":
		if is_host():
			host.tick(wq); foes.think(wq); dist = S.dist
		else: _listen()
		speed = S.speed; if S.phase != _phase: var was := _phase; _phase = S.phase; _phased(was)
		if S.phase == "fight" and time - _stored > 4.0: _store()
		t = _ms("host", t); rebuild(); _friends(w); me.tick(w, q); t = _ms("me", t)
	elif state != "play": speed = S.speed; dist = S.dist; for y: Dictionary in players.values(): y.act_t = fmod(y.act_t + w, 3.2); y.act = "wave" if y.who == face.who else "idle"
	foes.pose(q); shells.tick(q); t = _ms("foes", t); crew.pose(q); t = _ms("crew", t); train.pose(q); t = _ms("train", t); land.tick(q); t = _ms("land", t); fx.tick(q); t = _ms("fx", t); eye.tick(w, self); picture.flush(); t = _ms("eye", t)
func _phased(was: String) -> void:
	me.phase(S.phase, was); happen("phase", S.phase)
	if S.phase in ["over", "won"] and S.run: _pay()
	_store()
func _pay() -> void:                                             # the cogs of this run, once, in whatever page of his it ended
	if not keep.dry: keep.open()
	if int(keep.best.get("paid", 0)) == int(S.run[0]): return
	keep.best.paid = S.run[0]; keep.best.runs += 1; keep.best.far = maxi(keep.best.far, host.column()); if S.phase == "won": keep.best.won += 1
	var n := int(S.cogs * (float(data.d.depot.express.cogs) if host.express() else 1.0)); S.cogs = maxi(n, int(data.d.depot.cogs.at_least_first_run)) if keep.best.runs <= 1 else n; keep.earn(S.cogs); keep.keep_run([])
var _stored := 0.0
func _store() -> void: if S.run and S.phase in ["map", "fight", "loot", "stop"]: _stored = time; keep.keep_run(S.pack())      # so a page that is closed comes back to where it was, and closing it undoes nothing
