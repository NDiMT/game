extends RefCounted
## My own body: nobody else decides where it is, what it holds and whether it was hit. All sizes and times: data/rules.json crew shovel hands.
##   target    what the big button means now: {job (data/ids.json jobs), p, label, ...} or {}      find() looks for it     hurt(how, from)   heal(n)   push(v)
##   at        number of the gun I hold, -1; aim its angle (0 = +x, PI/2 = +z = near side); drawn: the thumb has pulled     mark()  where the next shot would go: [from, to, foe or null]
##   held      ammunition in my hands, newest last     gun   a gun on my shoulder, -1     hearts   off  s until I am back on the train, 0 = on it
##   pack() read(player, a, b, k) show_(player)   what travels of a body
##   refused(verb, args) the host said no     given(ammo, from)     near_blow(how, place)     phase(now, was)
## ACTS: data/ids.json acts. act_(name) starts one: seen in the same frame.
const Pack := preload("res://net/pack.gd")
const Run := preload("res://play/run.gd")
const Deck := preload("res://core/deck.gd")
const GIVEUP := 0.28                                            # a press a little too early still counts
var game: Node
var data: RefCounted
var R: Dictionary
var S: RefCounted
var who := "gaskell"
var p := Vector3(0.9, 1.2, 1.1)
var v := Vector3.ZERO
var yaw := PI / 2
var held: Array = []
var gun := -1
var at := -1
var aim := 0.0
var drawn := false
var hearts := 5
var off := 0.0
var act := "idle"
var actn := 0
var act_t := 0.0
var target := {}
var progress := 0.0                                             # 0..1 of a job that is held
var safe := 0.0
var goal: Variant = null                                        # tests and bots: walk there
var last_harm := ""
var _busy := 0.0                                                # s until the hands are free
var _do := Callable()                                           # what happens when they are
var _do_at := 0.0
var _early := 0.0
var _coaled := -9.0
var _fresh := false
var _rest := {}                                                 # gun -> when it can fire again
var _want := false                                              # let go too early: it fires as soon as it can
var _empty := 0.0                                               # just fired the last shot: no lifting by mistake
var _swing := -1.0                                              # s into the swing
var _swang := 0.0
var _cut := {}                                                  # whom this swing has hit
var _push := Vector3.ZERO
var _burnt := 0.0
var _was_feat := 99.0
var _hold := 0.0
var _beside := 1.0                                              # on which side of the gun I stand
func _init(g: Node) -> void: game = g; data = g.data; S = g.S; R = data.d.rules
func is_(k: String, or_: Variant = 1.0) -> Variant: return data.who(who).is.get(k, or_)
func begin(w: String) -> void: who = w; p = Vector3(0.7 + randf() * 0.5, 1.2, 1.1); v = Vector3.ZERO; held = []; gun = -1; at = -1; hearts = int(R.crew.hearts); off = 0.0; _busy = 0.0; _do = Callable(); target = {}; _rest.clear(); act_("idle"); game.eye.jump()
func act_(a: String) -> void: act = a; actn = (actn + 1) % 120; act_t = 0.0
func name_() -> String: return str(data.who(who).name)
func carries() -> int: return int(is_("carries", 1))
func hands(k: String) -> float: return float(R.hands[k])
func facing() -> Vector3: return Vector3(sin(yaw), 0, cos(yaw))
func turn_to(q: Vector3) -> void: var d := q - p; if Vector2(d.x, d.z).length() > 0.05: yaw = atan2(d.x, d.z)
func push(d: Vector3) -> void: _push += d
func snd(n: String, q: Variant = null, k := 1.0) -> void: game.sound.play(n, q if q is Vector3 else p, k)
# ------------------------------------------------------------------ a frame
func tick(dt: float, _slow: float) -> void:
	var inp: Node = game.input; act_t += dt; safe = maxf(0.0, safe - dt); _empty = maxf(0.0, _empty - dt); _swang = maxf(0.0, _swang - dt); _early = maxf(0.0, _early - dt)
	if off > 0.0: _away(dt); return
	if _busy > 0.0:
		_busy -= dt; _do_at -= dt
		if _do_at <= 0.0 and _do.is_valid(): var c := _do; _do = Callable(); c.call()
	_walk(dt, inp); _dangers(dt); if off > 0.0: return
	if S.phase in ["over"]: target = {}; at = -1; return
	if inp.pressed("swing"): _swing_()
	_swinging(dt)
	target = find() if at < 0 else {"job": "seat", "gun": at, "p": game.gun_p(at)}
	if inp.pressed("act"): _early = GIVEUP; drawn = false
	if at >= 0: _gunning(dt, inp); return
	if _hold > 0.0 or progress > 0.0: _holding(dt, inp)
	elif _early > 0.0 and target and _busy <= 0.0: _early = 0.0; _begin(inp)
func _walk(dt: float, inp: Node) -> void:
	var m: Vector2 = inp.move; if goal is Vector3: var d: Vector3 = game.deck.way(p, goal) - p; d.y = 0.0; m = Vector2(d.x, -d.z).limit_length(1.0) if d.length() > 0.12 else Vector2.ZERO; if m == Vector2.ZERO: goal = null
	if at >= 0 and m.length() > 0.3 and not inp.held("act"): leave_gun()
	if at >= 0 or _hold > 0.0 or progress > 0.0 or (_busy > 0.0 and act in ["load", "coal"]):
		if (_hold > 0.0 or progress > 0.0) and m.length() > 0.5: _hold = 0.0; progress = 0.0; act_("idle")
		else: m = Vector2.ZERO
	var run := float(R.crew.run) * float(is_("run")) * (float(is_("carry_run")) * float(R.crew.carry_run) / float(R.crew.run) if held else 1.0) * (0.62 if gun >= 0 else 1.0) * (0.75 if _swing >= 0.0 else 1.0)
	var want := Vector3(m.x, 0, -m.y) * run; v = v.lerp(want, 1.0 - exp(-dt * (16.0 if want.length() > v.length() else 20.0))); var to := p + (v + _push) * dt; _push *= exp(-dt * 9.0)
	if S.feat and data.id("features", S.feat[0]) == "curve": var k: float = (game.dist + 2.0 - S.feat[1]) / (S.feat[2] - S.feat[1]); if k > 0.0 and k < 1.0 and at < 0: to.z += S.feat[3] * float(data.d.fights.features.curve.slide) * sin(k * PI) * dt
	for id: String in game.players:                              # two bodies are not in one place: each gives way a little
		var q: Dictionary = game.players[id]; if id == game.link.me or q.off: continue
		var o: Vector3 = to - q.p; o.y = 0.0; var l := o.length(); if l < 0.9: to += (o / l if l > 0.02 else Vector3(1 if id < game.link.me else -1, 0, 0.3)) * (0.9 - l) * minf(1.0, dt * 7.0)
	p = game.deck.walk(to, float(R.crew.radius)); p.y = Deck.Y
	if want.length() > 0.4 and _swing < 0.0: yaw = lerp_angle(yaw, atan2(want.x, want.z), 1.0 - exp(-dt * 18.0))
	if at < 0 and _busy <= 0.0 and _hold == 0.0 and progress == 0.0 and _swing < 0.0 and act_t > 0.25: var a := "run" if v.length() > 0.7 else "idle"; if act != a: act = a
# ------------------------------------------------------------------ the big button
func _flat(q: Vector3) -> float: return Vector2(q.x - p.x, q.z - p.z).length()
func find() -> Dictionary:
	var best := [{}, INF]; var reach := float(R.crew.reach); var d: RefCounted = game.deck; var at_stop: bool = S.phase in ["home", "stop"]
	var add := func(job: String, q: Vector3, r: float, rank: float, more := {}) -> void:
		var l := _flat(q); if l > r or l + rank >= best[1]: return
		best[1] = l + rank; best[0] = {"job": job, "p": q}; best[0].merge(more)
	if gun >= 0:
		var used: Array = S.used(); for n: String in d.mounts: if not used.has(n): add.call("set_gun", d.mounts[n].p, 1.7, 0.0, {"mount": n})
		return best[0]
	for i: int in S.guns.size():
		var g: Array = S.guns[i]; if g[1] < 0: continue
		var q: Vector3 = mount(i).p; var l: int = g[2].size(); var holds := int(data.gun(data.id("guns", g[0])).holds); var busy: bool = game.players.values().any(func(x: Dictionary) -> bool: return x.at == i)
		if g[3] > 0.0: add.call("fix_gun", q, 1.4, -0.2, {"gun": i}); continue
		if held and l < holds: add.call("load", q, 1.45, -0.9 - (0.3 if l == 0 else 0.0), {"gun": i})
		elif l > 0 and not busy: add.call("seat", q, 1.45, 0.1, {"gun": i})
		elif l == 0 and held.is_empty() and _empty <= 0.0 and not busy: add.call("lift_gun", q, 1.0, 1.2, {"gun": i})
	for h: Array in S.holes: add.call("mend", Vector3(h[1], p.y, h[2]), 1.0, 0.15, {"hole": h[0]})
	for h: Array in S.hooks: if absf(h[2] - p.x) < float(data.d.fights.hook.window) and p.z * h[3] > 0.35: add.call("hook", Vector3(h[2], p.y, h[3] * 2.4), 3.4, -2.6, {"hook": h[0]})
	for s: Array in S.stands: if s[7] == 0 and (s[1] != "go" or at_stop): add.call("ready" if s[1] == "go" else "take", Vector3(s[2], p.y, s[3]), 1.25, 0.0 if s[1] != "go" else 0.3, {"stand": s})
	if held.size() < carries():
		for q: Dictionary in d.places:
			if str(q.what).begins_with("bin"): add.call("take", q.p, 1.4, 0.0, {"ammo": data.no("ammo", "doorknob")})
			elif str(q.what).begins_with("special"):
				var k := int(str(q.what).right(1)) - 1; if k < S.stock.size() and S.stock[k][1] > 0: add.call("take", q.p, 1.3, 0.0, {"ammo": S.stock[k][0], "place": k})
			elif q.what == "nest" and S.cars.size() > q.car and S.cars[q.car][3] > 0: add.call("take", q.p, 1.3, 0.0, {"nest": q.car})
	for q: Dictionary in d.places: if q.what == "bun" and S.cars.size() > q.car and S.cars[q.car][3] > 0 and hearts < int(R.crew.hearts): add.call("take", q.p, 1.3, 0.0, {"bun": q.car})
	if S.phase == "fight":
		if S.boiler < 92.0: for w: String in ["firebox", "coal"]: var q: Dictionary = d.place(w); add.call("coal", q.p, 1.1, 0.3 if S.boiler < 70.0 else 0.9)
		if S.spare and S.spare[0] < float(R.helper.wound_s) * 0.85 and d.mounts.has("l2"): add.call("wind_helper", d.mounts.l2.p, 1.3, 0.2)
		for c in range(2, S.cars.size()): if S.cars[c][1] >= float(R.wagon.broken_at): add.call("uncouple", Vector3(d.cars[c].x1 + 0.35, p.y, 0), 1.0, 0.1, {"car": c})
	if p.x < d.tail() + 1.5: for id: String in game.players: var q: Dictionary = game.players[id]; if id != game.link.me and q.off and game.link.seats.has(id): add.call("haul", p, 1.0, -0.5, {"seat": game.link.seats.find(id)})
	if held: for id: String in game.players: var q: Dictionary = game.players[id]; if id != game.link.me and not q.off and q.held.is_empty() and q.gun < 0: add.call("load", q.p, 1.0, 0.0, {"friend": id})
	return best[0]

func special(k: int) -> Vector3: return game.deck.place("special%d" % (k + 1)).p
func mount(i: int) -> Dictionary: return game.deck.mounts.get(data.id("mounts", S.guns[i][1]), game.deck.mounts.tail)
func label() -> String:
	if target.is_empty(): return ""
	if target.has("bun"): return "EAT"
	if target.has("friend"): return "PASS"
	if target.has("stand"):
		match target.stand[1]:
			"go": return "GO!"
			"crew": return "SWAP"
			"unlock": return "BUY"
		return "BUY" if target.stand[6] > 0 else "TAKE"
	return str(data.d.words.buttons.get(target.job, ""))
func _later(a: String, secs: float, at_: float, c: Callable) -> void: act_(a); _busy = secs; _do_at = secs * at_; _do = c
func _begin(inp: Node) -> void:
	var t := target; turn_to(t.p)
	match t.job:
		"take":
			if t.has("stand"): _stand(t.stand); return
			if t.has("bun"): if game.ask("eat", [t.bun]): heal(2); snd("eat"); act_("take")
			if t.has("bun"): return
			if t.has("nest"): _nest(t.nest); return
			if t.has("place") and not game.ask("take", [t.place]): return
			held.append(int(t.ammo)); _later("take", hands("take"), 1.0, Callable()); snd("take"); game.fx.pop(t.p + Vector3(0, 0.9, 0), ammo_colour(t.ammo), 3); game.happen("did", "take")
		"load":
			if t.has("friend"): var a: int = held.pop_back(); game.say("give", [a], t.friend); act_("load"); snd("take"); return
			var a: int = held.pop_back(); var g: int = t.gun; if not game.ask("load", [g, a]): held.append(a); snd("no"); return
			_later("load", hands("load") * 0.62, 0.9, func() -> void: if held.is_empty(): _catch_gun(g)); game.train.loaded(g); game.fx.loaded(game.gun_p(g)); snd("load", game.gun_p(g)); game.eye.nudge(Vector3(0, -0.05, 0)); game.happen("did", "load")
		"seat": _catch_gun(t.gun); _gunning(0.0, inp)
		"lift_gun": _hold = hands("lift_gun"); act_("coal"); _what = t
		"set_gun": var g := gun; if game.ask("set", [g, data.no("mounts", t.mount)]): gun = -1; _later("load", hands("set_gun") * 0.6, 1.0, Callable()); snd("clank"); game.train.loaded(g); game.eye.nudge(Vector3(0, -0.12, 0)); game.fx.dust(t.p); game.happen("did", "set_gun")
		"coal": _coaled = game.time; _later("coal", hands("coal"), 0.6, func() -> void: game.ask("coal", [float(R.boiler.shovelful) * float(is_("coal")) * maxf(1.0, _coal())]); game.fx.coal(); snd("coal"); game.eye.nudge(Vector3(0.06, 0, 0)); game.happen("did", "coal"))
		"mend", "uncouple", "haul": _hold = hands(t.job); act_("mend" if t.job != "haul" else "haul"); _what = t
		"wind_helper": _later("coal", hands("wind_helper"), 0.9, func() -> void: game.ask("wind", []); snd("wind"); game.happen("did", "wind"))
		"fix_gun": _swing_()
		"hook": if game.ask("hook", [t.hook]): act_("haul"); _busy = hands("hook"); snd("hook"); game.fx.hooked(t.p); game.happen("did", "hook")
		"ready": game.ask("stand", [t.stand[0]]); act_("wave"); snd("whistle"); game.happen("did", "ready")
var _what := {}
func _coal() -> float:
	var s := 1.0; for u: int in S.unlocks: for x: Array in data.d.depot.unlocks[data.id("unlocks", u)].does: if x[0] == "coal": s = maxf(s, float(x[1]))
	return s
func _nest(c: int) -> void:
	if not game.ask("eat", [c]): return
	var l: Array = S.stock.map(func(q: Array) -> int: return q[0]); held.append(l[randi() % l.size()] if l else data.no("ammo", "hotcoal")); act_("take"); snd("cluck")
func ammo_colour(n: int) -> Color: return Color(str(data.ammo(data.id("ammo", n)).colour))
func _stand(s: Array) -> void:
	match s[1]:
		"unlock":
			var id: String = data.id("unlocks", s[4]); var need: String = data.d.depot.unlocks[id].get("needs", "")
			if game.keep.unlocks.has(id) or game.keep.cogs < s[6] or (need != "" and not game.keep.unlocks.has(need)): snd("no"); act_("idle"); game.happen("poor", s); return
			game.keep.buy(id, int(s[6])); game.ask("hello", [s[4]]); snd("buy"); game.fx.pop(Vector3(s[2], 2.0, s[3]), Color("#ffd35a"), 14); game.happen("bought", id)
		"crew": game.happen("crew")
		_:
			if s[6] > S.coins: snd("no"); game.happen("poor", s)
			else: game.ask("stand", [s[0]]); act_("take"); snd("take")
func _holding(dt: float, inp: Node) -> void:                    # mending, unhooking, hauling in, lifting: as long as the button is down
	var full := hands(_what.job); if not inp.held("act") or _flat(_what.p) > 2.2: _hold = 0.0; progress = 0.0; act_("idle"); return
	_hold = maxf(0.0, _hold - dt); var was := progress; progress = 1.0 - _hold / full; if _what.job == "mend" and floori(progress * 4.0) > floori(was * 4.0) and progress < 1.0: snd("knock"); game.fx.pop(_what.p + Vector3(0, 0.2, 0), Color("#c89a5a"), 2); act_("mend")
	if _hold > 0.0: return
	progress = 0.0; act_("idle"); var w := _what
	match w.job:
		"mend": if game.ask("mend", [w.hole]): snd("mended"); game.fx.mended(w.p); game.eye.nudge(Vector3(0, -0.06, 0)); game.happen("did", "mend")
		"uncouple": game.ask("uncouple", [w.car]); snd("clank")
		"haul": game.ask("haul", [w.seat]); snd("hook")
		"lift_gun": if game.ask("lift", [w.gun]): gun = w.gun; snd("lift"); act_("carry"); game.happen("did", "lift_gun")
# ------------------------------------------------------------------ at the gun
func _catch_gun(i: int) -> void:
	if i >= S.guns.size() or S.guns[i][1] < 0 or game.players.values().any(func(x: Dictionary) -> bool: return x.at == i and x.seat != game.link.seats.find(game.link.me)): return
	at = i; var m := mount(i); drawn = false; _beside = 1.0 if (p - m.p).dot(Deck.dir(m.mid + PI / 2)) >= 0.0 else -1.0; _want = false; _fresh = game.input.held("act"); aim = game.train.angle(i) if absf(angle_difference(game.train.angle(i), m.mid)) < m.half else m.mid; act_("aim"); v = Vector3.ZERO
func leave_gun() -> void: at = -1; _want = false; game.input.aim_from = Vector2.ZERO; act_("idle")
func arc(i: int, a: float) -> float: var m := mount(i); return m.mid + clampf(angle_difference(m.mid, a), -m.half, m.half)
func spec() -> Dictionary: return data.gun(data.id("guns", S.guns[at][0]))
func _gunning(dt: float, inp: Node) -> void:
	if at >= S.guns.size() or S.guns[at][1] < 0: leave_gun(); return
	var m := mount(at); var mz: Vector3 = m.p; inp.aim_from = game.picture.on_glass(mz + Vector3(0, 0.5, 0)) if game.pic else Vector2.ZERO
	if S.guns[at][3] > 0.0: leave_gun(); return
	if S.guns[at][2].is_empty(): _empty = 1.2; leave_gun(); return
	if inp.held("act") and inp.dragged and inp.drag.length() > 6.0: drawn = true; aim = lerp_angle(aim, _helped(arc(at, atan2(inp.drag.y / 0.78, inp.drag.x))), 1.0 - exp(-dt * 34.0) if dt > 0.0 else 1.0)
	elif not _want: var f: Object = nearest(at); if f: aim = lerp_angle(aim, arc(at, _lead(mz, f)), 1.0 - exp(-dt * 22.0))
	yaw = PI / 2 - aim; var b := mz - Deck.dir(aim) * 0.8 + Deck.dir(aim + PI / 2) * 0.62 * _beside; b = game.deck.walk(b, 0.3); p = p.lerp(Vector3(b.x, Deck.Y, b.z), 1.0 - exp(-dt * 22.0)); p += _push * dt
	var up: bool = inp.released("act"); if up and _fresh and not drawn: _fresh = false; return      # the press that took the gun is not a shot, unless one drew with it
	if up: _fresh = false; _want = true; if not drawn: var f: Object = nearest(at); if f: aim = arc(at, _lead(mz, f))
	if _want and game.time >= _rest.get(at, 0.0): _want = false; fire()
func ready_in() -> float: return clampf((_rest.get(at, 0.0) - game.time) / maxf(0.05, S.pause(at)), 0.0, 1.0) if at >= 0 else 0.0
func _lead(from: Vector3, f: Object) -> float: var q: Vector3 = f.at(); var t := (q - from).length() / maxf(float(spec().speed) if at >= 0 else 30.0, 1.0); q += f.vel * minf(t, 0.6); return atan2(q.z - from.z, q.x - from.x)
func nearest(i: int) -> Object:                                 # the foe a tap would mean: in the arc and in reach, one that can be hurt before one behind a gate
	var m := mount(i); var best := INF; var o: Object = null; var far := float(data.gun(data.id("guns", S.guns[i][0])).reach)
	for f: Object in game.foes.all:
		if f.dead or f.aboard() or f.act == "leave" or (f.soft >= f.hp and f.soft > 0.0): continue
		var d: Vector3 = f.at() - m.p; var l := Vector2(d.x, d.z).length(); if l > far + f.r() or absf(angle_difference(m.mid, atan2(d.z, d.x))) > m.half + 0.06: continue
		var k := l + (14.0 if f.shut() else 0.0) - (3.0 if f.act in ["wind", "blow"] else 0.0) + (2.0 if f.kind == "signal" else 0.0); if k < best: best = k; o = f
	return o
func _helped(a: float) -> float:                                # a thumb is not a mouse: near enough is there
	var h := deg_to_rad(float(spec().help_aim_deg)); var from: Vector3 = mount(at).p; var best := h; var o := a
	for f: Object in game.foes.all:
		if f.dead or f.aboard() or _flat(f.at()) > float(spec().reach) + 2.0: continue
		var q := _lead(from, f); var l := absf(angle_difference(a, q)); if l < best: best = l; o = lerp_angle(a, q, 0.85)
	return o
func mark() -> Array: var z: Array = spec().muzzle; var from: Vector3 = mount(at).p + Deck.dir(aim) * float(z[0]) + Vector3(0, float(z[1]), 0); return [from, from + Deck.dir(aim) * float(spec().reach)]
func fire() -> void:
	var g: Array = S.guns[at]; var l: Array = g[2][0].duplicate(); var first: bool = l[1] >= S.shots_of(at); var hot: String = S.heat(); var mods: Dictionary = game.shells.mods(l[0], first, hot); var i := at
	if not game.ask("fire", [i]): return
	_rest[i] = game.time + S.pause(i); var d := Deck.dir(aim); var s: Dictionary = data.gun(data.id("guns", g[0])); var seed_ := randi() & 0xffff
	game.shells.fire(mount(i).p, g[0], l[0], aim, seed_, true, mods, i); game.say("shot", [i, l[0], aim, seed_, 1 if mods.echo else 0]); act_("fire"); push(-d * float(s.recoil) * 9.0)
	game.eye.nudge(-d * (0.34 if s.pellets < 2 else 0.5) * (1.0 + float(s.recoil))); game.eye.punch(0.5); game.eye.shake = maxf(game.eye.shake, 0.38 + float(s.recoil) * 0.3); game.happen("did", "fire")
# ------------------------------------------------------------------ the shovel
func _swing_() -> void:
	if _swang > 0.0 or off > 0.0 or gun >= 0: return
	if at >= 0: leave_gun()
	_hold = 0.0; progress = 0.0; _busy = 0.0; _do = Callable(); _swing = 0.0; _swang = float(R.shovel.again); _cut = {}; act_("swing"); snd("swing"); var far := reach_() + 0.9; var best := far; var q: Variant = null
	for f: Object in game.foes.all: if not f.dead: var l: float = _flat(f.at()) - f.r(); if l < best: best = l; q = f.at()
	for t: Dictionary in game.foes.throws: if _flat(t.b) < 1.5 and t.flight - t.t < 0.6: q = game.foes.get_(t.foe).p if game.foes.get_(t.foe) else t.a; break
	if q is Vector3: turn_to(q)
	game.fx.swipe(p, yaw, reach_()); _swinging(0.0); push(facing() * 2.6)
func reach_() -> float: return float(R.shovel.reach) * float(is_("shovel_reach"))
func _swinging(dt: float) -> void:
	if _swing < 0.0: return
	_swing += dt; if _swing > float(R.shovel.time): _swing = -1.0; act_("idle"); return
	if _swing > float(R.shovel.bat_window): return
	var r := reach_(); var l: Array = []; var harm := float(R.shovel.harm) * float(is_("shovel_harm")); var f0 := facing()
	for f: Object in game.foes.all:
		if f.dead or _cut.has(f.id) or f.kind == "signal" or f.act == "leap" and f.t < 0.25: continue
		var d: Vector3 = f.at() - p; var h := d.y; d.y = 0.0; if d.length() - f.r() > r or h > 2.6 or (d.length() > 0.5 and f0.angle_to(d) > deg_to_rad(float(R.shovel.arc)) * 0.5): continue
		_cut[f.id] = true; l.append(f.id); game.shells.swatted(f, harm, d.normalized())
	if l: var d := f0 * float(R.shovel.shove); game.ask("swat", [harm, d.x, d.z] + l); game.stop(0.055); game.eye.nudge(f0 * 0.16); game.eye.shake = maxf(game.eye.shake, 0.35); game.happen("did", "swat")
	for t: Dictionary in game.foes.throws.duplicate(): if not _cut.has(-t.id) and _flat(t.b) < r + 0.3 and t.flight - t.t < float(R.shovel.bat_window) + 0.08: _cut[-t.id] = true; game.shells.bat(t); game.ask("bat", [t.id]); game.stop(0.08); game.eye.nudge(f0 * 0.3); game.eye.shake = maxf(game.eye.shake, 0.5); game.happen("did", "bat")
	for f: Array in S.fires.duplicate(): if not _cut.has("f%d" % f[0]) and _flat(Vector3(f[1], 0, f[2])) < r + 0.35: _cut["f%d" % f[0]] = true; if game.ask("douse", [f[0]]): game.fx.doused(Vector3(f[1], 1.3, f[2])); snd("hiss"); game.happen("did", "douse")
	for i: int in S.guns.size(): if S.guns[i][1] >= 0 and S.guns[i][3] > 0.0 and not _cut.has("g%d" % i) and _flat(mount(i).p) < r + 0.4: _cut["g%d" % i] = true; game.ask("whack", [i]); game.fx.spark(mount(i).p + Vector3(0, 0.7, 0)); snd("clank"); game.train.loaded(i); game.happen("did", "whack")
	if S.phase == "loot": for s: Array in S.stands: if s[7] == 0 and not _cut.has("s") and _flat(Vector3(s[2], 0, s[3])) < r: _cut["s"] = true; game.ask("stand", [s[0]])
# ------------------------------------------------------------------ being hurt
func _dangers(dt: float) -> void:
	if S.phase != "fight": return
	_burnt = maxf(0.0, _burnt - dt)
	for f: Array in S.fires.duplicate():
		if _flat(Vector3(f[1], 0, f[2])) > float(R.fire.size) * 0.5 + 0.2: continue
		if bool(is_("walks_out_fire", false)):
			if game.ask("douse", [f[0]]): game.fx.doused(Vector3(f[1], 1.3, f[2])); snd("hiss")
		elif _burnt <= 0.0: _burnt = float(R.fire.hurts_crew_every); hurt("fire", Vector3(f[1], 0, f[2])); break
	if S.feat and data.id("features", S.feat[0]) == "beam":
		var x: float = S.feat[1] - game.dist
		if _was_feat > p.x and x <= p.x and _was_feat < 90.0:
			if v.length() > 1.6 and at < 0: hurt("beam", p + Vector3(1, 0, 0))
			else: act_("duck")
		_was_feat = x
	else: _was_feat = 99.0
func near_blow(how: String, q: Vector3) -> void:
	if off > 0.0 or _flat(q) > (2.1 if how == "reel" else 1.5 if how == "bale" else 1.05): return
	if _swing >= 0.0 and how in ["fork", "egg", "straw"]: return
	hurt(how, q)
func hurt(how: String, from: Vector3) -> void:
	var n := int(R.harm_to_crew.get(how, 0)); if n == 0 or safe > 0.0 or off > 0.0 or S.phase != "fight": return
	hearts -= n; safe = float(R.crew.after_hit_safe); last_harm = how; var d := p - from; d.y = 0.0; push((d.normalized() if d.length() > 0.05 else Vector3(-1, 0, 0)) * 7.0); leave_gun(); _busy = 0.0; _hold = 0.0; progress = 0.0; act_("knocked")
	snd("ouch"); game.eye.shake = 0.8; game.picture.hurt = 1.0; game.fx.pop(p + Vector3(0, 1.2, 0), Color("#ff5a4a"), 6); game.stop(0.05); game.happen("hurt", how); if hearts <= 0: _fall()
func heal(n: int) -> void: hearts = mini(int(R.crew.hearts), hearts + n); game.happen("healed")
func _fall() -> void:
	if gun >= 0: game.ask("spill", [gun])
	gun = -1; held = []; at = -1; off = data.by(R.fall.handcar_s, game.count()); act_("fall_off"); snd("fall"); game.fx.fell(p); game.happen("off")
func hauled() -> void: off = minf(off, 0.3)
func _away(dt: float) -> void:
	off -= dt; var d: RefCounted = game.deck; var k := clampf(off / 4.0, 0.0, 1.0); var to := Vector3(d.tail() - 2.0 - 9.0 * k, 0.4, 0.0); target = {}
	if act == "fall_off" and act_t < 0.7: p += Vector3(-6.0, 3.0 - act_t * 11.0, signf(p.z + 0.01) * 5.0) * dt; return
	if act != "handcar": act_("handcar"); p = to - Vector3(6, 0, 0)
	p = p.lerp(to, 1.0 - exp(-dt * 2.0)); yaw = PI / 2
	if off <= 0.0: off = 0.0; hearts = int(R.fall.hearts_back); p = Vector3(d.tail() + 0.7, 1.2, 0); safe = 1.5; act_("cheer"); snd("back"); game.happen("back")
func phase(now: String, _was: String) -> void:
	if now in ["map", "home"]: if gun >= 0: game.ask("spill", [gun])
	if now in ["home"]: held = []; gun = -1; hearts = int(R.crew.hearts); off = 0.0; leave_gun()
	if now in ["map", "loot", "won"]: act_("cheer" if now != "map" else "idle"); off = minf(off, 1.0)
	if now == "over": leave_gun(); act_("knocked")
func refused(verb: String, a: Array) -> void:                   # somebody was quicker: nothing that was in my hands is lost
	match verb:
		"load":
			if held.size() < carries(): held.append(int(a[1]))
			else: game.ask("load", a)
		"take": if held: held[-1] = data.no("ammo", "doorknob")
		"lift": gun = -1
		"set": gun = int(a[0])
		"stand": snd("no"); game.happen("poor", [])
func given(n: int, _from: String) -> void: held.append(n); held = held.slice(-maxi(2, carries())); snd("take"); act_("take")
# ------------------------------------------------------------------ what travels of me
func pack() -> Array: return [p.x, p.z, yaw, v.length(), (1 if off > 0.0 else 0) | (2 if safe > 0.0 else 0), data.no("acts", act), actn, held.slice(0, 2), hearts, gun, at, aim, data.no("crew", who), p.y]
func show_(q: Dictionary) -> void:
	q.who = who; q.p = p; q.yaw = yaw; q.speed = v.length(); q.off = off > 0.0; q.safe = safe > 0.0; q.held = held; q.hearts = hearts; q.gun = gun; q.at = at; q.aim = aim; q.act_t = act_t; q.act = act; q.actn = actn
func read(q: Dictionary, a: Variant, b: Variant, k: float) -> void:
	if not a is Array or not b is Array or a.size() < 14 or b.size() < 14: return
	var n := func(x: Variant) -> float: return Pack.num(x)
	q.p = Vector3(lerpf(n.call(a[0]), n.call(b[0]), k), lerpf(n.call(a[13]), n.call(b[13]), k), lerpf(n.call(a[1]), n.call(b[1]), k)); q.yaw = lerp_angle(n.call(a[2]), n.call(b[2]), k); q.speed = n.call(b[3]); var f := Pack.whole(b[4]); q.off = f & 1 == 1; q.safe = f & 2 == 2
	if q.actn != b[6]: q.actn = b[6]; q.act_t = 0.0; q.act = data.id("acts", Pack.whole(b[5]))
	elif q.act_t > 0.25: q.act = data.id("acts", Pack.whole(b[5]))
	q.held = Pack.list(b[7]); q.hearts = Pack.whole(b[8]); q.gun = Pack.whole(b[9]); q.at = Pack.whole(b[10]); q.aim = lerp_angle(n.call(a[11]), n.call(b[11]), k); q.who = data.id("crew", Pack.whole(b[12]))
