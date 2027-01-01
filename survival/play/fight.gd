extends RefCounted
## The fighting half of the player of this machine (play/me.gd owns it as me.fight): breath, blows, the held blow, guard, step aside, stagger, load, the active skills. All numbers: data/arms.json (fight, families, load) and data/skills.json.
##   breath 0..most_breath()    ring  the fight buttons are open (something that means me is near)    guarding    charge 0..1 (the held blow)    stun  seconds I cannot act    burden() -> "light" "laden" "groaning"
##   strike(beast or null)      bitten() in me.gd asks  safe()  and  guard(harm, from, shove, id) -> share of the harm that comes through        skill(i) uses the i-th of me.active
## On the line: beast [id, harm, dx, dz, shove, edge]   stagger [id, shove]. A light blow lands at people.HIT of its time; while the button stays down past that the arm stays up and the blow grows.
var me: RefCounted
var game: Node
var data: RefCounted
var breath := 100.0
var ring := false
var guarding := false
var charge := 0.0
var stun := 0.0
var behind := 0.0                                               # seconds in which my next blow counts as from behind
var dash := Vector3.ZERO                                        # m/s while stepping aside
var every := {}                                                 # skill -> seconds until it can be used again
var _dash_t := 0.0
var _safe := 0.0
var _step_wait := 0.0
var _rest := 0.0
var _wait := 0.0
var _swing := {}                                                # {"t", "b" (numbers of the weapon), "id", "up"}
var _again := false
var _guard_t := 0.0
var _no_catch := 0.0                                            # seconds until a press can be a catch again
var _caught := false
var _rested := 0.0                                              # how long the big button has rested
var stepped := 9.0                                              # seconds since I stepped aside
var _poise := 0.0
var _poise_t := 0.0
var _ring_t := 0.0
var _load := 0.0
var _load_of := -1
func setup(m: RefCounted) -> void: me = m; game = m.game; data = m.data; breath = most_breath()
func F() -> Dictionary: return data.arms.get("fight", {})
func most_breath() -> float: return float(F().get("stamina", 100)) if me.meters.hunger >= float(F().get("hungry_below", 30)) else float(F().get("hungry_most", 70))
## What the hand does: the item's own numbers over those of its family over bare hands
func arm() -> Dictionary: return data.blow(me.pockets.hand())
func burden() -> String:
	if _load_of != me.pockets.changed: _load_of = me.pockets.changed; _load = me.pockets.weight(float(me.rule("heavy_weight", 1.0)), float(me.rule("heavy_from", 999.0)))
	var l: Dictionary = data.arms.get("load", {}); return "light" if _load <= float(l.get("light", 45)) else "laden" if _load <= float(l.get("laden", 90)) else "groaning"
func _does(k: String, or_: Variant) -> Variant: return data.arms.get("load", {}).get(burden() + "_does", {}).get(k, or_)
func slow() -> float: return float(_does("speed", 1.0)) * (float(F().guard.slows) if guarding else 1.0) * (0.55 if _swing else 1.0) * (0.0 if stun > 0.0 else 1.0)
func spend(n: float) -> void: breath = maxf(0.0, breath - n); _rest = float(F().get("back_after", 0.7))
func swinging() -> bool: return not _swing.is_empty()
func busy() -> bool: return not _swing.is_empty() or guarding or stun > 0.0 or _dash_t > 0.0

func tick(dt: float) -> void:
	_wait -= dt; _rest -= dt; _safe -= dt; _step_wait -= dt; _poise_t -= dt; _ring_t -= dt; behind -= dt; _no_catch -= dt; stepped += dt; _rested = 0.0 if game.input.held("strike") else _rested + dt; stun = maxf(0.0, stun - dt)
	for k: String in every: every[k] -= dt
	if _poise_t < 0.0: _poise = 0.0
	if _rest < 0.0 and not guarding: breath += float(_does("back_per_sec", F().get("back_per_sec", 22))) * dt
	breath = minf(breath, most_breath())
	if _dash_t > 0.0: _dash_t -= dt; if _dash_t <= 0.0: dash = Vector3.ZERO
	var inp: Node = game.input; var foes: Array = game.creatures.foes(me.p, float(F().touch.ring_opens))
	if foes: _ring_t = float(F().touch.ring_closes_after)
	ring = _ring_t > 0.0 and me.placing.is_empty() and not me.dead
	if me.dead or me.lies: _swing = {}; _set_guard(false); return
	if inp.pressed("step") and stun <= 0.0: step(inp.move)
	_set_guard(inp.held("guard") and stun <= 0.0 and _swing.is_empty() and _dash_t <= 0.0); _guard_t += dt
	for i in 2: if inp.pressed("skill%d" % (i + 1)) and i < me.active.size() and stun <= 0.0: skill(me.active[i])
	if _swing: _swinging(dt)
	elif _again and _wait < 0.0: _again = false; strike()
func _set_guard(on: bool) -> void:
	if on == guarding: return
	if on: _caught = _no_catch <= 0.0                            # may this press still be a catch
	else: _no_catch = float(F().guard.get("catch_every", 0.8))
	guarding = on; _guard_t = 0.0; if on: me.stop(); me.show_act("guard", 60.0, null)
	else: me.show_act("", 0.1, null)

# ------------------------------------------------------------------ blows
func aim(a: Dictionary) -> Object:                              # the nearest foe in reach before me; where the stick points if it points, else any
	var fwd: Vector3 = game.eye.dir(game.input.move) if game.input.move.length() > 0.2 else Vector3(sin(me.yaw), 0, cos(me.yaw)); var free: bool = game.input.move.length() <= 0.2; var cone := cos(deg_to_rad(float(F().aim.cone) * 0.5)); var best := INF; var o: Object = null
	for b: Object in game.creatures.near(me.p, float(a.reach) + float(F().aim.beyond_reach)):
		var d: Vector3 = b.p - me.p; d.y = 0.0; var l := d.length(); if not free and fwd.dot(d.normalized()) < cone: continue
		if l < best: best = l; o = b
	return o
func strike(b: Object = null) -> void:
	if me.dead or stun > 0.0 or _dash_t > 0.0: return
	if _swing or _wait > 0.0: _again = true; return
	var a := arm(); _ring_t = float(F().touch.ring_closes_after); guarding = false
	if a.has("shot") and me.pockets.count(a.shot) == 0: game.say("No stones."); game.sound.play("no"); _wait = 0.4; return
	if b == null: b = aim(a)
	if b: me.face_to(b.p)
	var tired: bool = breath < float(a.sta); _swing = {"t": 0.0, "a": a, "id": b.id if b else -1, "up": false, "weak": float(F().get("empty_harm", 0.5)) if tired else 1.0, "secs": float(a.every) * float(data.item(me.pockets.on("off")).get("slows_strike", 1.0)) / (float(F().empty_slow) if tired else 1.0)}; charge = 0.0
	me.show_act("hit", _swing.secs, b.p if b else null); game.sound.play("swing", null, 0.6)
func _swinging(dt: float) -> void:
	var s: Dictionary = _swing; s.t += dt; var at: float = s.secs * game.people.HIT; var held: bool = game.input.held("strike") and not s.get("one", false); var t: Dictionary = F().touch
	if stun > 0.0: _swing = {}; charge = 0.0; return
	if s.up:                                                    # the arm is up and the blow grows
		charge = clampf((s.t - float(t.heavy_from)) / (float(t.heavy_full) - float(t.heavy_from)), 0.0, 1.0)
		if held and s.t < 3.0: return
		if s.t >= float(t.heavy_from): _land(s, charge)
		else: _land(s, -1.0)
		me.show_act("hit", s.secs * 0.6, null); _done(s, float(s.a.heavy.get("time", 0.7)) if s.t >= float(t.heavy_from) else s.secs * 0.55); return
	if s.t < at: return
	if held: s.up = true; me.show_act("raise", 9.0, null); return
	_land(s, -1.0); _done(s, s.secs - at)
func _done(_s: Dictionary, rest: float) -> void: _swing = {}; charge = 0.0; _wait = rest
func _land(s: Dictionary, c: float) -> void:                    # c < 0: a light blow; 0..1 how much of a held one
	var a: Dictionary = s.a; var h: Dictionary = a.heavy; var heavy := c >= 0.0; var k := func(n: String) -> float: return lerpf(1.0, float(h.get(n, 1.0)), c) if heavy else 1.0
	spend(float(a.sta) * k.call("sta") * float(data.item(me.pockets.on("hands")).get("strike_sta", 1.0))); var strong := float(me.person.get("strong", 1.0)); var oil: Dictionary = me.oil()
	var harm: float = float(a.harm) * k.call("harm") * strong * float(s.get("weak", 1.0)) + float(oil.get("adds", 0)); var shove: float = float(a.shove) * k.call("shove"); var edge := float(oil.get("edge", a.get("edge", 1.0))); var l: Array = []
	if a.has("shot"): _throw(s, harm, shove, edge); return
	var fwd := Vector3(sin(me.yaw), 0, cos(me.yaw)); var half := cos(deg_to_rad(maxf(40.0, float(a.arc)) * 0.5)); var reach := float(a.reach) + 0.35; var all: bool = heavy and a.get("family", "") == "maul"
	for b: Object in game.creatures.near(me.p, maxf(reach, 2.4) + 0.5):
		var d: Vector3 = b.p - me.p; d.y = 0.0; var far: float = d.length() - float(data.beast(b.kind).get("size", 0.6)) * 0.3
		if all and far < 2.2 or far < reach and (b.id == s.id or d.normalized().dot(fwd) > half): l.append(b)
	if l.size() > 1 and float(a.arc) < 60.0 and not all: l = l.filter(func(b: Object) -> bool: return b.id == s.id) if s.id >= 0 else l.slice(0, 1)
	for b: Object in l: _hit(b, harm, shove, edge, a)
	if heavy and l: game.eye.shake = 0.9
	if l: me.worn_by("hand", 1.0); me.oil_used()
func _hit(b: Object, harm: float, shove: float, edge: float, a: Dictionary) -> void:
	var d: Vector3 = (b.p - me.p).normalized(); var back: bool = behind > 0.0 or Vector3(sin(b.yaw), 0, cos(b.yaw)).dot(d) > 0.35; if back: harm *= float(a.get("behind", 1.3)); behind = 0.0
	harm *= float(a.get("extra", {}).get(b.kind, 1.0)); game.creatures.flinch(b.id, d.x, d.z); game.sound.play("hit", b.p); game.eye.shake = maxf(game.eye.shake, 0.5); game.country.pop(b.p + Vector3.UP * 0.5, 4 if not back else 8, "ffe0b0"); game.ask(["beast", b.id, harm, d.x, d.z, shove, edge])
func _throw(s: Dictionary, harm: float, shove: float, edge: float) -> void:
	me.pockets.take(s.a.shot, 1); me.worn_by("hand", 1.0); var b: Object = game.creatures.all.get(s.id); var to: Vector3 = b.p + Vector3.UP * 0.5 if b else me.p + Vector3(sin(me.yaw), 0.0, cos(me.yaw)) * float(s.a.reach) * 0.8
	var secs := clampf(to.distance_to(me.p) / float(s.a.get("speed", 20)), 0.08, 1.0); var id: int = s.id; var a: Dictionary = s.a; var kind: String = s.a.shot
	game.country.fly(kind, me.fig.hand(), func() -> Vector3: return to); game.later(secs, func() -> void:
		var q: Object = game.creatures.all.get(id)
		if q and Vector2(q.p.x - to.x, q.p.z - to.z).length() < 1.1: _hit(q, harm, shove, edge, a)
		else: game.ask(["drop", [data.no(kind), 1, 0.0, 0.0], to.x, to.z]))

# ------------------------------------------------------------------ out of the way
func step(m: Vector2) -> void:
	var s: Dictionary = F().step; var cost := float(s.sta) * float(_does("step_sta", 1.0)) * float(me.rule("step_sta", 1.0)); if _step_wait > 0.0 or me.dead or _does("step", true) == false or breath < cost * 0.5: if not me.dead: game.sound.play("no", null, 0.4)
	if _step_wait > 0.0 or me.dead or _does("step", true) == false or breath < cost * 0.5: return
	if me.has("hare_turn") and every.get("hare_turn", 0.0) <= 0.0 and m.length() > 0.2:      # at a foe: through him
		var at: Vector3 = game.eye.dir(m).normalized(); if game.creatures.foes(me.p, 4.0).any(func(b: Object) -> bool: return (b.p - me.p).normalized().dot(at) > 0.8): _step_wait = float(s.every); skill("hare_turn"); return
	var own: Dictionary = data.item(me.pockets.on("feet")).get("step", {}); var d: Vector3 = game.eye.dir(m).normalized() if m.length() > 0.2 else -Vector3(sin(me.yaw), 0, cos(me.yaw)); if own.get("always", "") == "left": d = Vector3(cos(me.yaw), 0, -sin(me.yaw))
	spend(cost); _go(d, float(own.get("metres", s.metres)), float(s.secs), float(s.safe)); _step_wait = float(s.every)
func _go(d: Vector3, metres: float, secs: float, safe_: float) -> void:
	_swing = {}; charge = 0.0; _set_guard(false); me.stop(); stepped = 0.0; dash = d * metres / secs; _dash_t = secs; _safe = safe_; me.show_act("step", secs, null); game.sound.play("step", me.p, 0.8); game.country.pop(me.p + Vector3.UP * 0.1, 3, "d8c8a0")
## In a fight the big button strikes, except: a fallen friend, a dropped pack or a dying fire is at hand, no blow is on its way, and the thumb has rested
func helps() -> bool:
	var t: Dictionary = me.target; if t.is_empty() or _rested < 0.6 and not game.input.held("act"): return false
	if not (t.verb in ["lift", "wake", "wear"] or t.verb == "feed" and game.world.fuel(t.t) < 20.0): return false
	return game.creatures.near(me.p, 4.0).all(func(b: Object) -> bool: return b.act != "wind")
func safe() -> bool: return _safe > 0.0
func guard(harm: float, from: Vector3, shove: float, id: int) -> float:      # -> what comes through, 0..1
	_ring_t = float(F().touch.ring_closes_after); var g: Dictionary = F().guard; var d: Vector3 = (from - me.p).normalized(); var off: Dictionary = data.item(me.pockets.on("off"))
	if guarding and d.dot(Vector3(sin(me.yaw), 0, cos(me.yaw))) > cos(deg_to_rad(float(g.arc) * 0.5)):
		if _caught and _guard_t < float(off.get("catch_secs", g.catch_secs)): _no_catch = 0.0; game.ask(["stagger", id, float(g.catch_shove)]); game.sound.play("catch", me.p); game.country.pop(me.p + Vector3.UP + d * 0.5, 8, "fff0c0"); game.event("caught"); return 0.0
		var cost: float = harm * float(g.sta_per_harm) * float(off.get("guard_sta", 1.0)) * float(me.skill("guard_sta", 1.0)); var stops := clampf(maxf(float(arm().get("guard", 0.0)), float(off.get("guard", 0.0))) + float(me.skill("guard_plus", 0.0)), 0.0, 0.97); game.sound.play("guard", me.p); game.event("guarded")
		if off: me.worn_by("off", harm * 0.2)
		if breath >= cost: spend(cost); return 1.0 - stops
		breath = 0.0; stagger(float(g.broken_stagger)); return 0.7
	_poise += shove; _poise_t = float(F().poise_back_after); var bears := float(F().my_poise); for w: String in me.pockets.worn: bears += float(data.item(me.pockets.on(w)).get("poise", 0))
	if _poise > bears: _poise = 0.0; stagger(float(F().get("my_stagger", 0.8)))
	return 1.0
func stagger(secs: float) -> void: stun = maxf(stun, secs); _swing = {}; charge = 0.0; guarding = false; me.stop(); me.show_act("stagger", secs, null)

# ------------------------------------------------------------------ active skills: data/skills.json "does". What is not handled here goes out as  happened("skill", id)  for whoever builds it (rites, creatures)
func skill(id: String) -> void:
	var q: Dictionary = data.skills.get("skills", {}).get(id, {}); var d: Dictionary = q.get("does", {}); if q.is_empty() or every.get(id, 0.0) > 0.0 or breath < float(d.get("sta", 0)): game.sound.play("no"); return
	every[id] = float(d.get("every", 1)); spend(float(d.get("sta", 0)))
	match id:
		"gap":
			me.show_act("hit", 0.35, null); for b: Object in game.creatures.near(me.p, float(d.reach) + 0.6): var e: Vector3 = (b.p - me.p).normalized(); if e.dot(Vector3(sin(me.yaw), 0, cos(me.yaw))) > 0.3: game.ask(["beast", b.id, float(d.harm), e.x * float(d.push), e.z * float(d.push), float(d.shove), 1.0]); game.creatures.flinch(b.id, e.x, e.z)
			game.eye.shake = 0.8
		"hare_turn": _go(Vector3(sin(me.yaw), 0, cos(me.yaw)) if game.input.move.length() < 0.2 else game.eye.dir(game.input.move).normalized(), float(d.metres), 0.32, float(d.safe)); behind = float(d.behind_for)
		"all_hands": me.show_act("cheer", 0.8, null); game.link.tell("breath", [float(d.friends_sta), me.p.x, me.p.z, float(d.within)]); if game.players.size() < 2: breath += float(d.alone.own_sta)
	game.event("skill", id)
