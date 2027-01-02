extends RefCounted
## Plays by itself through the same buttons as a player: for the tests (bot=1) and for seeing whether a run can be won. skill 0..1 (skill=0.6): how long it thinks and how well it aims.
var game: Node
var skill := 0.7
var did := {}
var spent := {}                                                # s with each work
var _rng := RandomNumberGenerator.new()
var _wait := 0.0
var _job := {}
var _t := 0.0
var _stuck := 0.0
var _was := Vector3.ZERO
var _aimed := 0.0
var _last := ""
var _long := 0.0
var _again := 0.0
var _way := Vector3.ZERO
var _way_to := Vector3.INF
var _way_t := 0.0
func setup(g: Node, a: Dictionary) -> void:
	game = g; _rng.seed = int(a.get("botseed", "1")); skill = float(a.get("skill", "0.7")); game.happened.connect(_heard)
func _heard(w: String, x: Variant) -> void:
	if w == "did": did[x] = did.get(x, 0) + 1
	elif w in ["hurt", "off"]: did[w] = did.get(w, 0) + 1
func drive(inp: Node, dt: float) -> void:
	_t += dt; inp.release("act") if inp.held("act") and _hold() else null; inp.release("swing"); inp.move = Vector2.ZERO
	if game.state != "play" or game.link.status != "in": return
	var me: RefCounted = game.me; var S: RefCounted = game.S; if me.off > 0.0: return
	match S.phase:
		"home", "stop": _stop(inp, dt); return
		"map": _vote(); return
		"loot": _loot(inp, dt); return
		"over", "won": return
	_wait -= dt; if _swat(inp): return
	if me.at >= 0: spent.gun = spent.get("gun", 0.0) + dt; _gun(inp, dt); return
	if me._hold > 0.0 or me.progress > 0.0: inp.press("act"); return
	if _wait > 0.0: spent.wait = spent.get("wait", 0.0) + dt; return
	if S.feat and game.data.id("features", S.feat[0]) == "beam": var x: float = S.feat[1] - game.dist - me.p.x; if x > -0.5 and x < 7.0 and _rng.randf() < 0.9: return
	_again -= dt; if _again <= 0.0 or _job.is_empty(): _job = _think(); _again = 0.12      # nobody thinks sixty times a second
	spent[_job.get("job", "nothing")] = spent.get(_job.get("job", "nothing"), 0.0) + dt; if _job.is_empty(): return
	if _job.job == _last: _long += dt
	else: _last = _job.job; _long = 0.0
	if _long > 3.0 and game.args.has("why"): _long = 0.0; print("BOT long at ", _job, " me ", me.p, " target ", me.target, " held ", me.held, " gun ", me.gun)
	_to(inp, _job.p, dt, _job)
func _hold() -> bool: return not (game.me._hold > 0.0 or game.me.progress > 0.0 or game.me.at >= 0)
func _swat(inp: Node) -> bool:
	var me: RefCounted = game.me; if me._swang > 0.0 or _wait > 0.0: return false
	for t: Dictionary in game.foes.throws: if me._flat(t.b) < 1.5 and t.flight - t.t < 0.26 and _rng.randf() < 0.25 + 0.5 * skill: _press(inp, "swing", 0.25); return true
	for f: Object in game.foes.all: if not f.dead and f.kind != "signal" and me._flat(f.at()) - f.r() < me.reach_() - 0.15 and f.p.y < 2.4 and (f.aboard() or f.act == "blow"): _press(inp, "swing", 0.45 - 0.25 * skill); return true
	for f: Array in game.S.fires: if me._flat(Vector3(f[1], 0, f[2])) < 1.3 and me.at < 0: _press(inp, "swing", 0.3); return true
	for i: int in game.S.guns.size(): if game.S.guns[i][1] >= 0 and game.S.guns[i][3] > 0.0 and me._flat(me.mount(i).p) < 1.4: _press(inp, "swing", 0.3); return true
	return false
func _press(inp: Node, b: String, wait: float) -> void: inp.press(b); _wait = wait * _rng.randf_range(0.7, 1.4)
func _think() -> Dictionary:
	var me: RefCounted = game.me; var S: RefCounted = game.S; var l: Array = []; var mates: Array = game.players.values().filter(func(q: Dictionary) -> bool: return q.p != me.p and not q.off)
	var only: String = str(game.args.get("only", "")) if S.phase == "fight" else ""      # only=coal,swat: in a fight nothing but this (none: he stands still), to try what a lazy player gets
	var add := func(p: Vector3, worth: float, job: String, more := {}) -> void:
		if only and job not in only.split(","): return
		var d: float = me._flat(p); for q: Dictionary in mates: if Vector2(q.p.x - p.x, q.p.z - p.z).length() < d and job not in ["swat", "load", "seat"]: worth *= 0.35
		var o := {"p": p, "w": worth / (1.0 + d * 0.16), "job": job}; o.merge(more); l.append(o)
	if me.gun >= 0:
		var best := -1.0; var m := ""; for n: String in game.deck.mounts: if not S.used().has(n): var k: float = _need(n) - me._flat(game.deck.mounts[n].p) * 0.05; if k > best: best = k; m = n
		return {"p": game.deck.mounts[m].p, "job": "set"} if m else {}
	for f: Object in game.foes.all: if not f.dead and f.aboard(): add.call(f.p, 5.0, "swat")
	for f: Array in S.fires: add.call(Vector3(f[1], 1.2, f[2]), 3.2, "swat")
	for h: Array in S.holes: add.call(Vector3(h[1], 1.2, h[2]), 1.5 + (1.0 - S.hull / S.full) * 3.0 if me.held.is_empty() else 0.6, "mend")
	if me._coaled + 1.2 < game.time and S.boiler < 32.0: add.call(game.deck.place("firebox").p, 2.4, "coal")
	if S.spare and S.spare[0] < 5.0: add.call(game.deck.mounts.l2.p, 2.0, "wind")
	for h: Array in S.hooks: if h[2] > me.p.x - 1.0 and h[2] < me.p.x + 5.0: add.call(Vector3(h[2] - 0.5, 1.2, h[3] * 1.45), 1.8, "hook")
	for t: Dictionary in game.foes.throws: if t.flight - t.t > 0.3: add.call(t.b, 2.2 * skill, "bat")
	for i: int in S.guns.size():
		var g: Array = S.guns[i]; if g[1] < 0 or (i > 0 and game.args.has("onegun")): continue
		var n: String = game.data.id("mounts", g[1]); var need := _need(n); var taken: bool = game.players.values().any(func(q: Dictionary) -> bool: return q.at == i); var p: Vector3 = game.deck.mounts[n].p
		if g[3] > 0.0: add.call(p, 2.6, "whack"); continue
		if me.held and g[2].size() < 2: add.call(p, 2.4 + need, "load")
		elif g[2] and need > 0.0 and not taken: add.call(p, 3.0 + need, "seat")
		elif g[2].is_empty() and me.held.is_empty() and need == 0.0:
			for m: String in game.deck.mounts: if not S.used().has(m) and _need(m) > 1.0 and not S.guns.any(func(q: Array) -> bool: return q != g and q[1] >= 0 and signf(game.deck.mounts[game.data.id("mounts", q[1])].p.z) == signf(game.deck.mounts[m].p.z)): add.call(p, 1.2 + _need(m) * 0.5, "lift"); break
	if me.held.size() < me.carries():
		for b: String in ["bin", "bin2"]: add.call(game.deck.place(b).p + Vector3(0, 0, signf(me.p.z + 0.01) * 0.75), 1.5, "take")
		for k in S.stock.size(): if S.stock[k][1] > 0: add.call(me.special(k) + Vector3(0, 0, signf(me.p.z + 0.01) * 0.8 if k < 2 else 0.7), 1.9, "take")
	if me._coaled + 1.2 < game.time and S.boiler < 50.0: add.call(game.deck.place("firebox").p, 0.5, "coal")
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.w > b.w); return l[0] if l else {}
func _need(n: String) -> float:                                  # how many a gun on that mount could hit
	var m: Dictionary = game.deck.mounts[n]; var s := 0.0
	for f: Object in game.foes.all:
		if f.dead or f.aboard(): continue
		var d: Vector3 = f.at() - m.p; if absf(angle_difference(m.mid, atan2(d.z, d.x))) < m.half and Vector2(d.x, d.z).length() < 23.0: s += 1.5 if f.act in ["wind", "blow"] or f.boss or f.kind == "bale" else 0.2 if f.shut() else 0.7
	return minf(s, 4.0)
func _to(inp: Node, p: Vector3, dt: float, job: Dictionary) -> void:
	var me: RefCounted = game.me; var d: Vector3 = p - me.p; d.y = 0.0; var near: bool = me.target and me.target.get("job", "") in {"load": ["load"], "seat": ["seat"], "take": ["take"], "mend": ["mend"], "coal": ["coal"], "lift": ["lift_gun"], "set": ["set_gun"], "hook": ["hook"], "wind": ["wind_helper"], "stand": ["take", "ready"], "go": ["ready"]}.get(job.job, [])
	if near and (job.job != "take" or d.length() < 1.3) and (job.job != "set" or d.length() < 1.0) and (job.job not in ["stand", "go"] or d.length() < 1.0): inp.press("act"); _again = 0.0; _wait = _rng.randf_range(0.10, 0.34) * (1.5 - skill); return
	if d.length() < (0.9 if job.job in ["swat", "whack"] else 0.2):
		if job.job == "whack": _press(inp, "swing", 0.4)
		return
	_way_t -= dt; if _way_t <= 0.0 or p.distance_to(_way_to) > 0.3 or me.p.distance_to(_way) < 0.25: _way = game.deck.way(me.p, p); _way_to = p; _way_t = 0.2      # the dear part of a bot
	d = _way - me.p; d.y = 0.0
	_stuck = _stuck + dt if me.p.distance_to(_was) < 0.02 else 0.0; _was = me.p; if _stuck > 0.5: d = Vector3(_rng.randf_range(-1, 1), 0, _rng.randf_range(-1, 1)); if _stuck > 0.9: _stuck = 0.0
	inp.move = Vector2(d.x, -d.z).normalized()
func _gun(inp: Node, dt: float) -> void:
	var me: RefCounted = game.me; var f: Object = me.nearest(me.at)
	if f == null: _aimed += dt; inp.release("act"); if _aimed > 0.8: _aimed = 0.0; inp.move = Vector2(0, 1 if me.p.z > 0.0 else -1); inp._up.clear()
	if f == null: return
	if not inp.held("act"):
		if _wait <= 0.0 and me.ready_in() < 0.3: inp.press("act"); _aimed = 0.0
		return
	_aimed += dt; var d: Vector3 = f.at() + f.vel * 0.2 - me.mount(me.at).p; var a := atan2(d.z, d.x) + sin(_t * 5.0) * 0.10 * (1.0 - skill); inp.drag = Vector2(cos(a), sin(a) * 0.78) * 60.0; inp.dragged = true
	if f.shut() and _aimed < 5.0: return                          # wait till it opens its gate
	if _aimed > 0.16 + 0.30 * (1.0 - skill): inp.release("act"); _wait = 0.05 + 0.15 * (1.0 - skill)
func _vote() -> void:
	var S: RefCounted = game.S; if S.t < 1.5 or S.votes.any(func(v: Array) -> bool: return v[0] == game.link.seats.find(game.link.me)) or not S.run: return
	var Run: GDScript = game.face.Run; var ways: Array = Run.ways(game.data, S.run).filter(func(k: int) -> bool: return k > S.run[1]); var m: Array = Run.map_(game.data, S.run[0]); var best := -9.0; var to: int = ways[0]
	for k: int in ways: var w: float = {"shop": 2.0 if S.coins > 30 else 0.5, "shed": 2.5 if S.hull < S.full * 0.7 else 1.0, "stranger": 1.2, "hard": 1.5 if S.hull > 80.0 else -1.0, "fight": 1.0}.get(m[k].kind, 1.0) + _rng.randf() * 0.6; if w > best: best = w; to = k
	game.ask("vote", [game.link.seats.find(game.link.me), to])
func _loot(inp: Node, dt: float) -> void:
	for s: Array in game.S.stands: if s[7] == 0 and _wait <= 0.0: _to(inp, Vector3(s[2], 1.2, s[3]), dt, {"job": "stand"}); _wait -= dt; return
	_wait -= dt
var _stay := 0.0
func _stop(inp: Node, dt: float) -> void:
	var S: RefCounted = game.S; _wait -= dt; if S.speed > 0.05 or _wait > 0.0: return
	var l: Array = S.stands.filter(func(s: Array) -> bool: return s[7] == 0 and s[1] not in ["go", "crew", "express"] and (s[6] <= S.coins and not (s[1] == "mend" and S.hull > S.full - 10.0) if s[1] != "unlock" else s[6] <= game.keep.cogs and not S.unlocks.has(s[4]) and game.data.id("unlocks", s[4]) != "hull_2"))
	if S.phase == "home" and game.players.size() < int(game.args.get("mates", "1")): return      # mates=4: leaves when everybody is there
	_stay += dt; if game.link.seats.find(game.link.me) != 0 and S.phase == "stop": l = []
	if l and _stay < 25.0: l.sort_custom(func(a: Array, b: Array) -> bool: return game.me._flat(Vector3(a[2], 0, a[3])) < game.me._flat(Vector3(b[2], 0, b[3]))); _to(inp, Vector3(l[0][2], 1.2, l[0][3]), dt, {"job": "stand"}); return
	for s: Array in S.stands: if s[1] == "go" and not game.host._ready.has(game.link.me): _to(inp, Vector3(s[2], 1.2, s[3]), dt, {"job": "go"}); if inp.held("act"): _stay = 0.0; _wait = 3.0
