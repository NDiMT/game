extends RefCounted
## The fighting half of the player of this machine (play/me.gd owns it as me.fight): breath, blows, the held blow, guard, step aside, stagger, load. All numbers: data/arms.json (fight, families, load). Active skills: play/skills.gd. What one sees of it: play/show.gd.
##   breath 0..most_breath()    ring  the fight buttons are open (something that means me is near)    guarding    charge 0..1 (the held blow)    braced   the spear stands    stun  seconds I cannot act    burden() -> "light" "laden" "groaning"
##   strike(beast or null, any)      step(stick)     me.bitten() asks  safe()  and  guard(harm, from, shove, id, tell) -> share of the harm that comes through        skill(i) uses the i-th of me.active      foe  whom the next blow means (marked on the ground)
## How a blow goes: the press starts it within the same frame; it lands `lands` seconds later (arms.json), the next one can follow after `every`. Still held when it would land: the arm stays up and the blow grows (heavy). A press in the last 0.35 s of a blow is remembered. The step breaks off any blow that has not landed.
## On the line: beast [id, harm, dx, dz, shove, edge, family, oil, x, z, push, marks]   stagger [id, shove, x, z, secs]    (creatures.heard; what it does not take: play/host.gd)
const Skills := preload("res://play/skills.gd")
const MEMORY := 0.35                                            # s a press is remembered
const FEEL := {                                                 # family -> [step into the blow (m), stop of a hit (s), shake, nudge of the eye (m)]
	"fists": [0.35, 0.03, 0.25, 0.05], "spear": [0.25, 0.045, 0.35, 0.08], "axe": [0.4, 0.055, 0.5, 0.11], "maul": [0.3, 0.095, 0.95, 0.2], "knife": [0.5, 0.03, 0.25, 0.05], "sling": [0.0, 0.0, 0.2, 0.05]}
var me: RefCounted
var game: Node
var data: RefCounted
var skills: RefCounted
var breath := 100.0
var ring := false
var guarding := false
var braced := false
var charge := 0.0
var stun := 0.0
var behind := 0.0                                               # seconds in which my next blow counts as from behind
var dash := Vector3.ZERO                                        # m/s while stepping aside or lunging: the legs are not asked
var drift := Vector3.ZERO                                       # m/s of a step into the blow, on top of the legs
var foe: Object = null
var every := {}                                                 # skill -> seconds until it can be used again
var stepped := 9.0                                              # seconds since I stepped aside
var now := 0.0
var opened := {}                                                # beast -> when I last stepped out of its blow
var alight := {}                                                # beast -> when my ember oil last set it on fire
var struck := {}                                                # beast -> seconds since I struck it: who falls soon after was mine
var tally := {"blows": 0, "hits": 0, "caught": 0, "steps": 0, "staggers": 0}      # for tests
var _b := {}                                                    # the blow under way {"t", "lands", "every", "a", "fam", "id", "up", "weak", "n"}
var _asked := -1.0                                              # a press that waits
var _wait := 0.0                                                # until the next blow can begin
var _commit := 0.0                                              # open to a counter blow
var _hold := 0.0                                                # the stop of a hit
var _chain := 0
var _chain_t := 0.0
var _dash_t := 0.0
var _safe := 0.0
var _step_wait := 0.0
var _rest := 0.0
var _guard_t := 0.0
var _no_catch := 0.0                                            # seconds until a press can be a catch again
var _caught := false
var _rested := 0.0                                              # how long the big button has rested
var _poise := 0.0
var _poise_t := 0.0
var _mercy := 0.0
var _ring_t := 0.0
var _load := 0.0
var _load_of := -1
var _heart := 0.0
func setup(m: RefCounted) -> void: me = m; game = m.game; data = m.data; breath = most_breath(); skills = Skills.new(); skills.setup(self)
func F() -> Dictionary: return data.arms.get("fight", {})
func most_breath() -> float: return float(F().get("stamina", 100)) if me.meters.hunger >= float(F().get("hungry_below", 30)) else float(F().get("hungry_most", 70))
## What the hand does: the item's own numbers over those of its family over bare hands
func arm() -> Dictionary: return data.blow(me.pockets.hand())
func fam(a: Dictionary) -> String: return str(a.get("family", "fists"))
func burden() -> String:
	if _load_of != me.pockets.changed: _load_of = me.pockets.changed; _load = me.pockets.weight(float(me.rule("heavy_weight", 1.0)), float(me.rule("heavy_from", 999.0)))
	var l: Dictionary = data.arms.get("load", {}); return "light" if _load <= float(l.get("light", 45)) else "laden" if _load <= float(l.get("laden", 90)) else "groaning"
func _does(k: String, or_: Variant) -> Variant: return data.arms.get("load", {}).get(burden() + "_does", {}).get(k, or_)
func slow() -> float:                                           # what is left of my pace
	var n := float(_does("speed", 1.0)); if stun > 0.0: return 0.0
	if guarding: n *= float(F().guard.slows)
	if braced: n *= 0.3
	elif not _b.is_empty(): n *= 0.45 if fam(_b.a) != "maul" else 0.25
	elif _wait > 0.0: n *= 0.7
	return n
func spend(n: float) -> void: breath = maxf(0.0, breath - n); _rest = float(F().get("back_after", 0.7))
func swinging() -> bool: return _commit > 0.0 or not _b.is_empty() and not braced
func busy() -> bool: return not _b.is_empty() or guarding or stun > 0.0 or _dash_t > 0.0 or _wait > 0.1

func tick(dt: float) -> void:
	now += dt
	_wait -= dt; _rest -= dt; _safe -= dt; _step_wait -= dt; _poise_t -= dt; _ring_t -= dt; behind -= dt; _no_catch -= dt; _commit -= dt; _mercy -= dt; _hold -= dt; _chain_t -= dt; _asked -= dt; stepped += dt; stun = maxf(0.0, stun - dt)
	_rested = 0.0 if game.input.held("strike") else _rested + dt; drift = Vector3.ZERO
	for k: String in every: every[k] -= dt
	_felled(dt)
	if _poise_t < 0.0: _poise = 0.0
	if _rest < 0.0 and not guarding and _b.is_empty(): breath += float(_does("back_per_sec", F().get("back_per_sec", 22))) * dt
	breath = minf(breath, most_breath())
	if _dash_t > 0.0:
		_dash_t -= dt; if _dash_t <= 0.0: dash = Vector3.ZERO; me.v *= 0.2
	var inp: Node = game.input
	if game.creatures.foes(me.p, float(F().touch.ring_opens)): _ring_t = float(F().touch.ring_closes_after)
	ring = _ring_t > 0.0 and me.placing.is_empty() and not me.dead
	if me.dead or me.lies: _off(); foe = null; me.fx.mark(null); return
	skills.tick(dt); _pulse(dt)
	if inp.pressed("step") and stun <= 0.0: step(inp.move)
	_set_guard(inp.held("guard") and can_guard() and stun <= 0.0 and _b.is_empty() and _dash_t <= 0.0); _guard_t += dt
	for i in 2: if inp.pressed("skill%d" % (i + 1)) and i < me.active.size() and stun <= 0.0: skills.use(me.active[i])
	if not _b.is_empty(): _swinging(0.0 if _hold > 0.0 else dt)
	elif _asked > 0.0 and _wait < 0.0: _asked = -1.0; strike()
	_look()
func _off() -> void: _b = {}; charge = 0.0; braced = false; _set_guard(false)
func _pulse(dt: float) -> void:                                 # little breath or little life is heard
	_heart -= dt
	if _heart < 0.0 and (me.meters.health < 25.0 or ring and breath < 12.0): _heart = 1.0; me.snd("heart", null, 0.7)
func _look() -> void:                                            # whom would a blow mean now: three small strokes under him. Only in a fight
	foe = aim(arm()) if ring and not guarding else null; if foe and _b.is_empty() == false and _b.id >= 0: foe = game.creatures.all.get(_b.id)
	me.fx.mark(foe.p if foe else null, maxf(0.5, float(data.beast(foe.kind).get("size", 1.0)) * 0.6) if foe else 0.6)
func can_guard() -> bool: return maxf(float(arm().get("guard", 0.0)), 0.0 if arm().get("two", false) else float(data.item(me.pockets.on("off")).get("guard", 0.0))) > 0.0
func _set_guard(on: bool) -> void:
	if on == guarding: return
	if on: _caught = _no_catch <= 0.0                            # may this press still be a catch
	else: _no_catch = float(F().guard.get("catch_every", 0.8))
	guarding = on; _guard_t = 0.0; if on: me.stop(); me.show_act("guard", 60.0, null)
	else: me.show_act("", 0.1, null)

# ------------------------------------------------------------------ whom
const WIDE := {"skulk": 0.6, "thatcher": 1.1, "attendant": 0.8, "clinker": 0.4}      # how far from his middle his side is (m)
func _size(b: Object) -> float: return WIDE.get(b.kind, float(data.beast(b.kind).get("size", 0.6)) * 0.34)
func _calm(b: Object) -> bool: return not game.creatures.foes(b.p, 0.5).has(b) and data.beast(b.kind).get("role", "") in ["herd", "uncanny", "thief"]      # one does not hit these by mistake
## The foe I lean towards: with the stick within 120 degrees of it, without it any, the near ones and those before me first. any: also who means nobody harm
func aim(a: Dictionary, any := false) -> Object:
	var m: Vector2 = game.input.move; var led: bool = m.length() > 0.2; var fwd: Vector3 = game.eye.dir(m).normalized() if led else Vector3(sin(me.yaw), 0, cos(me.yaw)); var q: Dictionary = F().aim; var far := a.has("shot")
	var cone := cos(deg_to_rad(float(q.sling_cone if far else q.cone) * 0.5)); var best := INF; var o: Object = null; var most := float(a.reach) + float(q.beyond_reach)
	for b: Object in game.creatures.near(me.p, most + 1.5):
		if not any and _calm(b): continue
		var d: Vector3 = b.p - me.p; d.y = 0.0; var l := d.length() - _size(b); if l > most: continue
		var on := fwd.dot(d.normalized()); if led and on < cone and not (l < 0.7): continue
		var s := l - on * (1.1 if not far else 3.0); if b.act == "wind": s -= 0.3
		if s < best: best = s; o = b
	return o

# ------------------------------------------------------------------ blows
func strike(b: Object = null, any := false) -> void:
	if me.dead or stun > 0.0 or _dash_t > 0.0: _asked = MEMORY; return
	if not _b.is_empty() or _wait > 0.0: _asked = MEMORY; return
	var a := arm(); var f := fam(a); if ring: _ring_t = float(F().touch.ring_closes_after)
	if a.has("shot") and me.pockets.count(a.shot) == 0: game.say("No stones."); game.sound.play("no"); _wait = 0.4; return
	if me.pockets.hand() == "soup_tin": game.say("My hands are full of soup."); game.sound.play("no"); _wait = 0.5; return
	_set_guard(false); me.use_stop(); if b == null: b = aim(a, any)
	var tired := breath < float(a.sta); var k := float(data.item(me.pockets.on("off")).get("slows_strike", 1.0)) / (float(F().empty_slow) if tired else 1.0); if tired: me.snd("empty", null, 0.7)
	_chain = _chain + 1 if _chain_t > 0.0 else 0; _b = {"t": 0.0, "a": a, "fam": f, "id": b.id if b else -1, "up": false, "weak": float(F().get("empty_harm", 0.5)) if tired else 1.0, "lands": float(a.get("lands", 0.12)) * k, "every": float(a.every) * k, "n": _chain}; charge = 0.0; braced = false; tally.blows += 1
	_commit = _b.lands + 0.25; if b: me.face_to(b.p)
	me.show_act("hit", _b.lands / game.people.HIT, b.p if b else null); me.snd("sling_hum|swing" if f == "sling" else "swing_%s|swing" % f, null, 0.6 if f != "maul" else 0.8)
func _swinging(dt: float) -> void:
	var s: Dictionary = _b; s.t += dt; var t: Dictionary = F().touch; var b: Object = game.creatures.all.get(s.id)
	if stun > 0.0: _off(); return
	if s.has("lunge"):                                          # the knife flies with the whole body
		s.lunge -= dt; if b and b.p.distance_to(me.p) < 0.75 + _size(b): dash = Vector3.ZERO; s.lunge = minf(s.lunge, 0.0)
		if s.lunge <= 0.0: dash = Vector3.ZERO; _dash_t = 0.0; _land(s, s.c); _end(float(s.a.heavy.time))
		return
	if b and (s.t < s.lands - 0.05 or s.up): var d: Vector3 = b.p - me.p; me.yaw = lerp_angle(me.yaw, atan2(d.x, d.z), 1.0 - exp(-dt * (14.0 if not s.up else 7.0))) if not s.up or game.input.move.length() < 0.2 else me.yaw
	if s.up:
		charge = clampf((s.t - float(t.heavy_from)) / (float(t.heavy_full) - float(t.heavy_from)), 0.0, 1.0); var spear: bool = s.fam == "spear"
		if game.input.move.length() > 0.2: var d: Vector3 = game.eye.dir(game.input.move); me.yaw = lerp_angle(me.yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 6.0))
		if spear and charge > 0.0 and not braced: braced = true; me.show_act("brace|raise", 9.0, null); me.snd("guard", null, 0.4)
		if braced: _rest = maxf(_rest, 0.1); var r := _runs_in(); if r: impale(r); return
		if game.input.held("strike") and s.t < 3.3: return
		braced = false; if s.t < float(t.heavy_from): charge = 0.0; _release(s, -1.0)
		else: _release(s, charge)
		return
	if b and s.lands > 0.05: var d: Vector3 = b.p - me.p; d.y = 0.0; var want: float = d.length() - _size(b) - float(s.a.reach) * 0.72; var most: float = FEEL.get(s.fam, FEEL.fists)[0]; if want > 0.0 and s.fam != "sling": drift = d.normalized() * minf(want, most) / s.lands
	if s.t < s.lands: return
	if game.input.held("strike"): s.up = true; me.show_act("raise", 9.0, null); return
	_land(s, -1.0); _end(s.every - s.lands)
func _release(s: Dictionary, c: float) -> void:
	if c < 0.0: me.show_act("hit", 0.1, null); _land(s, -1.0); _end(s.every - s.lands); return
	me.show_act("heavy|hit", float(s.a.heavy.get("time", 0.7)), null, 0.06); me.snd("swing_%s|swing" % s.fam, null, 0.9)
	if s.fam == "knife":
		s.lunge = 0.15; s.c = c; var b: Object = game.creatures.all.get(s.id)
		if b: me.face_to(b.p)
		dash = Vector3(sin(me.yaw), 0, cos(me.yaw)) * lerpf(1.2, 2.5, c) / 0.15; _dash_t = 0.2; return
	_land(s, c); _end(float(s.a.heavy.get("time", 0.7)))
func _end(rest: float) -> void: _b = {}; charge = 0.0; braced = false; _wait = rest; _commit = minf(rest, 0.25); _chain_t = rest + 0.3
func _land(s: Dictionary, c: float) -> void:                    # c < 0: a light blow; 0..1 how much of a held one
	var a: Dictionary = s.a; var h: Dictionary = a.get("heavy", {}); var heavy := c >= 0.0; var k := func(n: String) -> float: return lerpf(1.0, float(h.get(n, 1.0)), c) if heavy else 1.0
	spend(float(a.sta) * k.call("sta") * float(data.item(me.pockets.on("hands")).get("strike_sta", 1.0))); var oil: Dictionary = me.oil()
	var harm: float = float(a.harm) * k.call("harm") * float(me.person.get("strong", 1.0)) * float(s.weak) + float(oil.get("adds", 0)); var shove: float = float(a.shove) * k.call("shove"); var edge := minf(float(oil.get("edge", 1.0)), float(a.get("edge", 1.0)))
	var how := {"fam": s.fam, "item": me.pockets.hand()}; if heavy and c > 0.5: how.heavy = true
	if oil: how.oil = me.oiled_with()
	if s.fam == "sling": _throw(s, harm, shove, edge, how, heavy); return
	var fwd := Vector3(sin(me.yaw), 0, cos(me.yaw)); var ground: bool = heavy and s.fam == "maul"; var arc := 50.0 if heavy and s.fam == "axe" else maxf(40.0, float(a.arc)); var half := cos(deg_to_rad(arc * 0.5)); var reach := float(a.reach) + 0.15; var l: Array = []
	for b: Object in game.creatures.near(me.p, maxf(reach, 2.4) + 1.2):
		var d: Vector3 = b.p - me.p; d.y = 0.0; var far: float = d.length() - _size(b); if b.id != s.id and _calm(b): continue
		if ground and far < 2.2 or far < reach and (d.normalized().dot(fwd) > half or far < 0.25 and d.normalized().dot(fwd) > 0.0): l.append([far if b.id != s.id else -1.0, b])
	l.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	if not ground and (float(a.arc) < 60.0 or heavy and s.fam == "axe"): l = l.slice(0, 1)      # a point and an overhead blow find one
	for i in l.size(): _hit(l[i][1], harm * (1.0 if i == 0 or ground else 0.8), shove, edge, a, how.duplicate(), c)
	var feel: Array = FEEL.get(s.fam, FEEL.fists)
	if s.fam == "maul": var at: Vector3 = me.p + fwd * (1.1 if not ground else 0.9); me.fx.crack(at, me.yaw, 1.7 if ground else 1.0); me.fx.dust(at, 7 if ground else 4, 1.3); if ground: me.fx.ring(at, 2.2, "push", 0.4, 0.2)
	if s.fam == "maul": game.eye.shake = maxf(game.eye.shake, 0.7 if ground else 0.4); me.snd("slam|fall", me.p, 0.8)
	if l: me.worn_by("hand", 1.0); me.oil_used(); tally.hits += 1; _stop(feel[1] + (0.03 if heavy else 0.0)); game.eye.shake = maxf(game.eye.shake, feel[2] + (0.3 if heavy else 0.0)); me.nudge(fwd * feel[3] * (1.6 if heavy else 1.0))
	else: _missed(s, heavy)
	if a.has("rings") and a.rings.get("every", "") == "heavy" and heavy: me.ring(a.rings, "clang|bell")
	if s.fam in ["axe", "maul"]: _friends(fwd, half, reach)
func _missed(s: Dictionary, heavy: bool) -> void:
	game.event("missed"); 
	if s.fam == "maul": s.every += 0.35; _step_wait = maxf(_step_wait, 0.5)      # time to think about it
	if heavy and s.fam == "maul": me.remark("heavy_miss")
func _friends(fwd: Vector3, half: float, reach: float) -> void:   # a wide swing finds their patience, never their life
	for f: String in game.players:
		if f == game.link.me or game.players[f].dead: continue
		var d: Vector3 = game.players[f].p - me.p; d.y = 0.0; if d.length() < reach - 0.1 and d.normalized().dot(fwd) > half: game.link.tell("bite", ["nudge", 0.0, me.p.x, me.p.z, -1, 0.0], f); me.snd("guard", game.players[f].p, 0.5)
func _from_behind(b: Object, d: Vector3) -> bool: return behind > 0.0 or Vector3(sin(b.yaw), 0, cos(b.yaw)).dot(d) > 0.3
func _unseen(b: Object) -> bool: return me.has("soft_foot") and b.act in ["", "eat", "sleep"] and not struck.has(b.id) and not game.creatures.foes(b.p, 0.5).has(b) and b.speed < 2.0
func _hit(b: Object, harm: float, shove: float, edge: float, a: Dictionary, how: Dictionary, c := -1.0) -> void:
	var d: Vector3 = b.p - me.p; d.y = 0.0; d = d.normalized(); var at: Vector3 = b.p + Vector3.UP * clampf(float(data.beast(b.kind).get("size", 0.8)) * 0.55, 0.25, 1.4) - d * _size(b); var hue := "flesh"; var loud := "hit_flesh|hit"
	if _from_behind(b, d) and not how.has("far"): harm *= float(a.get("behind", 1.2)); how.back = true; hue = "back"; loud = "hit_back|hit"; behind = 0.0
	if _unseen(b): harm *= float(me.skill("unseen", 2.0)); how.unseen = true; hue = "back"; loud = "hit_back|hit"
	harm *= float(a.get("extra", {}).get(b.kind, 1.0))
	if float(data.beast(b.kind).get("hide", 0.0)) * edge > 0.3 and hue == "flesh": hue = "stone"; loud = "hit_hard|hit"      # the eye and the ear say: wrong tool
	if c > 0.5: loud = "hit_heavy|hit"
	me.fx.burst(at, d, hue, 6 if hue == "flesh" else 9); me.fx.flash(at, 0.55 if c < 0.5 else 0.9, hue); if how.has("oil"): me.fx.burst(at, d, {"ember_oil": "ember", "brine": "brine", "yawn_oil": "yawn"}.get(how.oil, "flesh"), 5)
	game.creatures.flinch(b.id, d.x, d.z); me.snd(loud, b.p); struck[b.id] = 0.0
	var push := 0.0; var heavy: Dictionary = a.get("heavy", {})
	if c > 0.3: push = {"fists": 1.2, "axe": 0.5, "maul": 1.1, "knife": 0.3, "spear": 0.6}.get(how.fam, 0.4) * c
	if c > 0.3 and a.has("pulls"): push = -minf(1.8, maxf(0.0, b.p.distance_to(me.p) - 1.1))
	elif heavy.is_empty(): push = 0.0
	var marks := " ".join(["brace", "back", "heavy", "unseen"].filter(func(k: String) -> bool: return how.has(k)))
	var oil: String = how.get("oil", "")
	if oil == "ember_oil" and b.kind != "attendant":             # it catches on a blow well placed (it lies, missed, looks away, or the blow was a held one), and once in 6 s: hammering with it only cuts a little deeper
		var earned: bool = b.flags & 1 != 0 or now - float(opened.get(b.id, -99.0)) < 1.2 or how.has("back") or how.has("heavy") or b.act == "sleep"
		if not earned or float(alight.get(b.id, -99.0)) > now - 6.0: oil = ""
		else: alight[b.id] = now
	_ring_t = float(F().touch.ring_closes_after); game.event("struck", b.kind); game.ask(["beast", b.id, harm, d.x, d.z, shove, edge, how.fam, oil, me.p.x, me.p.z, push, marks])
func _throw(s: Dictionary, harm: float, shove: float, edge: float, how: Dictionary, heavy: bool) -> void:
	me.pockets.take(s.a.shot, 1); me.worn_by("hand", 1.0); me.oil_used(); me.snd("sling_go|swing", me.p); me.nudge(-Vector3(sin(me.yaw), 0, cos(me.yaw)) * 0.06); how.far = true
	var b: Object = game.creatures.all.get(s.id); var from: Vector3 = me.p + Vector3.UP * 1.5; var speed := float(s.a.get("speed", 20)) * (1.25 if heavy else 1.0); var to: Vector3
	if b: var secs0: float = b.p.distance_to(me.p) / speed; to = b.p + Vector3(sin(b.yaw), 0, cos(b.yaw)) * b.speed * secs0 * 0.85 + Vector3.UP * float(data.beast(b.kind).get("size", 0.6)) * 0.5
	else: to = me.p + Vector3(sin(me.yaw), 0.0, cos(me.yaw)) * float(s.a.reach); to.y = game.country.height_at(to.x, to.z)
	to = _way_to(from, to); var secs := clampf(to.distance_to(from) / speed, 0.05, 1.2); var id: int = s.id; var a: Dictionary = s.a; var kind: String = s.a.shot; var c := 1.0 if heavy else -1.0
	me.fx.shot(kind, from, to, secs); game.later(secs, func() -> void:
		var q: Object = game.creatures.all.get(id); var hit: bool = q != null and q.act != "die" and Vector2(q.p.x - to.x, q.p.z - to.z).length() < 0.55 + _size(q) * 1.5
		if hit: tally.hits += 1; _hit(q, harm, shove, edge, a, how, c); _stop(0.03)
		else: me.fx.dust(to, 2); me.snd("drop", to, 0.6); game.event("missed")
		if not hit or randf() < 0.5: game.ask(["drop", [data.no(kind), 1, 0.0, 0.0], to.x, to.z]))
func _way_to(from: Vector3, to: Vector3) -> Vector3:              # trees and walls catch a stone
	var d := to - from; var l := Vector2(d.x, d.z).length(); if l < 0.5: return to
	var best := 1.0
	for t: Object in game.world.near((from + to) * 0.5, l * 0.5 + 1.0):
		var r: float = float(t.def.solid) * t.size; if r <= 0.0: continue
		var q := Vector2(t.p.x - from.x, t.p.z - from.z); var u := Vector2(d.x, d.z) / l; var k := q.dot(u); if k < 0.6 or k > l: continue
		if absf(q.cross(u)) < r and lerpf(from.y, to.y, k / l) < t.p.y + float(t.def.tall) * t.size: best = minf(best, maxf(0.05, (k - r) / l))
	return from + d * best

# ------------------------------------------------------------------ the spear that stands
func _runs_in() -> Object:                                       # who comes at the point now
	var fwd := Vector3(sin(me.yaw), 0, cos(me.yaw))
	for b: Object in game.creatures.near(me.p, float(arm().reach) + 0.9):
		if _calm(b): continue
		var d: Vector3 = b.p - me.p; d.y = 0.0; var on := fwd.dot(d.normalized()); var comes: bool = b.speed > 2.4 and Vector3(sin(b.yaw), 0, cos(b.yaw)).dot(-d.normalized()) > 0.6
		if on > 0.8 and comes and d.length() - _size(b) < float(arm().reach) + 0.1: return b
	return null
func _leaps(b: Object) -> bool: return b.act == "bite" and str(me.tell_of(b).get("id", "")) == "leap" and b.t < 0.4      # in the air; the mind carries it then, its speed says nothing
func impale(b: Object) -> void:
	var a := arm(); var h: Dictionary = a.heavy; spend(float(a.sta) * float(h.sta) * 0.6); me.face_to(b.p); var oil: Dictionary = me.oil(); var how := {"fam": "spear", "item": me.pockets.hand(), "brace": true, "heavy": true}; if oil: how.oil = me.oiled_with()
	var full: bool = _leaps(b) or b.kind == "thatcher" and b.speed > 3.5; if not full: how.erase("brace")      # only who really charges pays it all; who trots up is merely pricked
	me.show_act("heavy|hit", 0.5, b.p, 0.04); _hit(b, float(a.harm) * (float(h.harm) if full else 1.3) * float(me.person.get("strong", 1.0)) + float(oil.get("adds", 0)), float(a.shove) * (float(h.shove) * 2.0 if full else 1.3), minf(float(oil.get("edge", 1.0)), float(a.edge)), a, how, 1.0)
	me.worn_by("hand", 2.0); me.oil_used(); _stop(0.1); game.eye.shake = maxf(game.eye.shake, 0.9); game.event("impaled", b.kind); tally.hits += 1; _end(0.45 if full else 0.8)
func _stop(secs: float) -> void:                                 # the world of the eyes holds its breath for a moment
	_hold = maxf(_hold, secs); if game.has_method("stop"): game.stop(secs)
func _felled(dt: float) -> void:
	for id: int in struck.keys():
		struck[id] += dt; var b: Object = game.creatures.all.get(id)
		if b and b.act == "die" and struck[id] < 6.0: struck.erase(id); game.event("felled", b.kind); _stop(0.09); me.fx.flash(b.p + Vector3.UP * 0.5, 0.9, "flesh"); me.fx.dust(b.p, 5, 1.2); me.nudge((b.p - me.p).normalized() * 0.12); me.felled(b.kind)
		elif b == null or struck[id] > 20.0: struck.erase(id)

# ------------------------------------------------------------------ out of the way
func step_cost() -> float: return float(F().step.sta) * float(_does("step_sta", 1.0)) * float(me.rule("step_sta", 1.0))
func can_step() -> bool: return _step_wait <= 0.0 and not me.dead and str(_does("step", true)) != "false" and breath >= step_cost() * 0.5 and not me.lasts.has("held")
func step(m: Vector2) -> void:
	var s: Dictionary = F().step; if me.dead or _step_wait > 0.0: return
	if not can_step(): me.snd("empty|no", null, 0.5); me.remark("laden" if str(_does("step", true)) == "false" else "tired"); return
	if me.has("hare_turn") and every.get("hare_turn", 0.0) <= 0.0 and m.length() > 0.2:      # at a foe: through him
		var at: Vector3 = game.eye.dir(m).normalized(); if game.creatures.foes(me.p, 4.0).any(func(b: Object) -> bool: return (b.p - me.p).normalized().dot(at) > 0.8): _step_wait = float(s.every); skills.use("hare_turn"); return
	var own: Variant = data.item(me.pockets.on("feet")).get("step", {}); var o: Dictionary = own if own is Dictionary else {}; var d: Vector3 = game.eye.dir(m).normalized() if m.length() > 0.2 else -Vector3(sin(me.yaw), 0, cos(me.yaw)); if o.get("always", "") == "left": d = Vector3(cos(me.yaw), 0, -sin(me.yaw))
	spend(step_cost()); go(d, float(o.get("metres", s.metres)), float(s.secs), float(s.safe)); _step_wait = float(s.every); tally.steps += 1; game.event("stepped")
func go(d: Vector3, metres: float, secs: float, safe_: float) -> void:
	_off(); _wait = minf(_wait, secs); _asked = -1.0; me.stop(); me.use_stop(); stepped = 0.0; dash = d * metres / secs; _dash_t = secs; _safe = safe_; me.show_act("step", secs, null); me.snd("dodge|step", me.p, 0.8); me.fx.dust(me.p, 3, 0.8); if me.lasts.has("burning"): me.lasts.erase("burning"); me.snd("splash", me.p, 0.4)
## In a fight the big button strikes, except: a fallen friend, an open arm, a dropped pack or a dying fire is at hand, no blow is on its way, and the thumb has rested
func helps() -> bool:
	var t: Dictionary = me.target; if t.is_empty() or _rested < 0.6 and not game.input.held("act"): return false
	if not (t.verb in ["lift", "wake", "wear", "give"] or t.verb == "feed" and game.world.fuel(t.t) < 20.0): return false
	return game.creatures.near(me.p, 4.0).all(func(b: Object) -> bool: return b.act != "wind" or not me.tell_of(b).get("harm", 1))
func safe() -> bool: return _safe > 0.0
func guard(harm: float, from: Vector3, shove: float, id: int, tell := {}) -> float:      # -> what comes through, 0..1
	_ring_t = float(F().touch.ring_closes_after); var g: Dictionary = F().guard; var d: Vector3 = (from - me.p); d.y = 0.0; d = d.normalized(); var off: Dictionary = data.item(me.pockets.on("off")) if not arm().get("two", false) else {}; var fwd := Vector3(sin(me.yaw), 0, cos(me.yaw)); var at: Vector3 = me.p + Vector3.UP * 1.0 + d * 0.5
	if braced and d.dot(fwd) > 0.7 and tell.get("id", "") in ["leap", "turn"]: var b: Object = game.creatures.all.get(id); if b: impale(b); return 0.0
	if guarding and str(tell.get("guard", true)) != "false" and d.dot(fwd) > cos(deg_to_rad(float(g.arc) * 0.5)):
		if _caught and _guard_t < float(off.get("catch_secs", g.catch_secs)):
			_no_catch = 0.0; _caught = false; tally.caught += 1; game.ask(["stagger", id, float(g.catch_shove), me.p.x, me.p.z]); me.snd("catch", me.p); me.fx.burst(at, d, "catch", 12); me.fx.flash(at, 0.8, "catch"); me.fx.ring(at - Vector3.UP * 0.9, 0.9, "catch", 0.22, 0.1); me.show_act("catch|guard", 0.3, null); _stop(0.08); game.eye.shake = maxf(game.eye.shake, 0.4); game.event("caught"); me.remark("caught_blow")
			if off.has("rings"): me.ring(off.rings, "ting|bell")
			return 0.0
		var cost: float = harm * float(g.sta_per_harm) * float(off.get("guard_sta", 1.0)) * float(me.skill("guard_sta", 1.0)); var stops := clampf(maxf(float(arm().get("guard", 0.0)), float(off.get("guard", 0.0))) + float(me.skill("guard_plus", 0.0)) + (0.1 if me.lasts.has("all_hands") else 0.0), 0.0, 0.97)
		me.snd("guard", me.p); me.fx.burst(at, d, "guard", 6); me.nudge(-d * 0.12); _stop(0.04); game.event("guarded"); me.shoved(-d * 0.35)
		if off.has("guard"): me.worn_by("off", harm * 0.2)
		var runs: Dictionary = data.skills.get("skills", {}).get("stand_fast", {}).get("does", {}).get("runs_into_it", {}) if me.has("stand_fast") else {}
		if runs and runs.tells.has(tell.get("id", "")): game.ask(["stagger", id, 0.0, me.p.x, me.p.z, float(runs.big_stagger if float(data.beast(_kind(id)).get("size", 1.0)) > 1.5 else runs.stagger)])      # he sits down, I do not
		if breath >= cost or runs: spend(minf(cost, breath)); return 1.0 - stops
		breath = 0.0; stagger(float(g.broken_stagger)); me.snd("empty|no", me.p); return 0.7
	_poise += shove; _poise_t = float(F().poise_back_after)
	if _poise > me.Body.poise(data, me.worn_now()) and _mercy <= 0.0 and not me.lasts.has("last_off"): _poise = 0.0; stagger(float(F().get("my_stagger", 0.8)))
	return 1.0
func _kind(id: int) -> String: var b: Object = game.creatures.all.get(id); return b.kind if b else ""
func stagger(secs: float) -> void: stun = maxf(stun, secs); _mercy = secs + float(F().get("mercy", 1.2)); _off(); _wait = 0.0; _asked = -1.0; me.stop(); me.use_stop(); me.show_act("stagger", secs, null); tally.staggers += 1; game.event("staggered")
func skill(id: String) -> void: skills.use(id)
