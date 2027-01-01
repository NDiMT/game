extends RefCounted
## The player of this machine: walking, the big button, doing things, blows, meters, pockets, making and building, dying. Nothing waits for the line: what I do I see at once, the host only says what comes of it.
##   target   what the big button means now: {} or {"t": Thing, "b": Beast, "f": friend's id, "verb", "word", "icon" (kind), "v" (line of the verb), "need" (a tool that is missing, then it is only a hint), "item"}
##   meters   {"hunger" "health" "mind"} 0..most(name)      pockets      doing {}      placing {} or {"kind", "recipe", "p", "turn", "ok"}
##   fight (play/fight.gd): breath, blows, guard, step, load      skills {id}  skill(key, or_) a number out of what I have learnt, learn(id) has(id) swear(path) lasts {id: seconds}   creases 0..3      tags() pay(n) money      throw_pack()
##   use(i) what a tap on pocket i does, word(i) what that is called      let_go(i, all)      make(id), can(id) -> "" "missing" "bench"      say(text)
const Pockets := preload("res://play/pockets.gd")
const WORDS := {"pick": "Pick", "take": "Take", "open": "Open", "chop": "Chop", "mine": "Mine", "dig": "Dig", "feed": "Add fuel", "roast": "Roast", "cook": "Cook", "craft": "Make", "plant": "Plant", "lie": "Sleep", "sit": "Sit", "knock": "Knock", "look": "Look", "fit": "Repair", "light": "Light it", "wake": "Wake", "heal": "Heal", "give": "Give", "build": "Build", "hit": "Hit", "talk": "Talk", "wear": "Lift", "lift": "Lift up", "ring": "Ring", "set": "Set", "pull": "Pull"}
const Fight := preload("res://play/fight.gd")
const R := 0.32                                                 # m, my width
var game: Node
var world: RefCounted
var data: RefCounted
var fig: RefCounted                                             # people's figure
var who := "odile"
var person := {}
var pockets: Pockets
var meters := {"hunger": 85.0, "health": 100.0, "mind": 90.0}
var p := Vector3.ZERO
var yaw := 0.0
var v := Vector3.ZERO
var dead := false
var lies := false
var sits := false
var target := {}
var doing := {}                                                 # {the target ..., "on" (seconds), "secs", "struck", "go" (walking there)}
var goal: Variant = null                                        # Vector3: walking there by itself
var placing := {}
var fight: RefCounted
var skills := {}                                                # learnt: id -> true (data/skills.json)
var active: Array = []                                          # the two on the buttons
var paths: Array = []                                           # whom I have given my word
var counts := {}                                                # deeds and habits: event -> how often
var creases := 0                                                # each fall leaves one: 10 health less, 3 at most
var down := {}                                                  # {"t" seconds left, "by", "p"}
var oiled := []                                                 # [oil, hits left]
var known := {}                                                 # recipes learnt for good
var acts := 0                                                   # counts up with each act, so that the line can say "a new one"
var act_no := 0
var act_secs := 0.0
var dark := 0.0                                                 # seconds in full darkness
var lit := 1.0                                                  # light where I stand
var token := ""
var bench := false
var _look := 0.0
var _hitwait := 0.0
var _step := 0.0
var _rec := 10.0
var _ghost: MultiMeshInstance3D
var _said := {}
var _after := {}                                                # what was done last, to go on with the next one while the button is held

func setup(g: Node, who_: String) -> void:
	game = g; world = g.world; data = g.data; who = who_; person = data.person(who); pockets = Pockets.new(data, int(data.hands.slots) + int(person.get("more_slots", 0))); fight = Fight.new(); fight.setup(self); skills = {}; active = []; paths = []; counts = {}; creases = 0; lasts = {}; down = {}; pockets.news.connect(_news)
	var s: Dictionary = data.day.meters.start; for k: String in meters: meters[k] = float(s[k]) * most(k) / 100.0
	p = game.country.start(); fig = game.people.make(who); dead = false; dark = 0.0
func drop() -> void:
	if fig: game.people.drop(fig); fig = null
	if _ghost: game.picture.drop(_ghost); _ghost = null
func most(k: String) -> float: return float(person.get(k, 100)) * (float(rule("mind_most", 1.0)) if k == "mind" else 1.0) - (10.0 * creases if k == "health" else 0.0)
func rule(k: String, or_: Variant) -> Variant:                  # of the person, else of the paths I walk
	for w: String in paths: var r: Dictionary = data.skills.get("paths", {}).get(w, {}).get("rules", {}); if r.has(k): return r[k]
	return person.get("rules", {}).get(k, or_)
func skill(k: String, or_: Variant) -> Variant:                 # a number out of "does" of what I have learnt
	for s: String in skills: var d: Dictionary = data.skills.get("skills", {}).get(s, {}).get("does", {}); if d.has(k): return d[k]
	return or_
func learn(id: String) -> void:
	var q: Dictionary = data.skills.get("skills", {}).get(id, {}); if q.is_empty() or skills.has(id): return
	skills[id] = true; if q.kind == "active" and active.size() < 2: active.append(id)
	game.sound.play("learn"); game.say("%s. %s" % [q.name, q.line]); game.event("learnt", id); game.keep_me()
func _news(k: String, n: int) -> void:
	if n > 0: known["had:" + k] = true
	game.news(k, n)
func has(id: String) -> bool: return skills.has(id)
func swear(path: String) -> void:                                # one path; its rules() count from now on. PEOPLE: the sentence he gives for it (people.json "words")
	if paths.is_empty(): paths.append(path); var l: Array = data.skills.get("paths", {}).get(path, {}).get("skills", []); if l.size() > 2: learn(l[2])
	game.event("sworn", path); game.keep_me()
## What lasts a while: me.lasts.warm = 40.0 (seconds, runs down by itself, saved with me)
var lasts := {}
var mercy := 0.0                                                # seconds in which no beast means me
func habit(what: String, n := 1) -> void:                        # game.event tells every event here: some are done often enough to become a skill
	counts[what] = int(counts.get(what, 0)) + n
	for id: String in data.skills.get("skills", {}): var h: Dictionary = data.skills.skills[id].get("habit", {}); if h and h.event == what and counts[what] >= int(h.count): learn(id)
func tags() -> int: return pockets.count("tag")
func pay(n: int) -> bool:
	if tags() < n: return false
	pockets.take("tag", n); return true
func oil() -> Dictionary: return data.item(oiled[0]).get("oil", {}) if oiled and oiled[1] > 0 and pockets.hand() == oiled[2] else {}
func oil_used() -> void: if oiled: oiled[1] -= 1
func worn_by(w: String, by: float) -> void: if pockets.wear(w, by): _broke()
func show_act(n: String, secs: float, at: Variant) -> void:
	if n == "": fig.stop(); acts += 1; act_no = 0; return
	_show(n, secs, at)
func record() -> Array: return [data.no("axe") * 0 + game.who_no(who), p.x, p.z, pockets.write(), meters.hunger, meters.health, meters.mind, known.keys(), dead, [skills.keys(), active, paths, counts, creases, lasts]]
func restore(x: Variant) -> void:
	if not x is Array or x.size() < 9: return
	p = game.on_land(float(x[1]), float(x[2])); pockets.read(x[3]); meters.hunger = float(x[4]); meters.health = float(x[5]); meters.mind = float(x[6]); for k: Variant in x[7]: known[str(k)] = true
	if x.size() > 9 and x[9] is Array and x[9].size() >= 5:
		var q: Array = x[9]; for s: Variant in q[0]: skills[str(s)] = true
		active = q[1].duplicate(); paths = q[2].duplicate(); counts = q[3].duplicate(); creases = clampi(int(q[4]), 0, 3); if q.size() > 5: lasts = q[5].duplicate()
	if x[8]: fall("fall")
func line(k: String) -> String: var l: Array = person.get("says", {}).get(k, []); return l[game.turn(k) % l.size()] if l else ""
func remark(k: String) -> void:                                 # once per kind of thing and day
	var d: int = game.time.day(world.clock); if _said.get(k, 0) != d and line(k) != "": _said[k] = d; game.say(line(k))

# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	var inp: Node = game.input; fight.tick(dt); mercy -= dt; for l: String in lasts.keys(): lasts[l] -= dt; if lasts[l] <= 0.0: lasts.erase(l)
	lit = game.light_at(p); bench = bench_near()
	if bench: for r: Dictionary in data.recipes: if r.at != "": known[r.id] = true
	_meters(dt)
	if dead: target = {}; _lying(dt)
	else: _find()
	var m: Vector2 = inp.move if not lies else Vector2.ZERO; var tapped: bool = _taps()
	if m.length() > 0.1: goal = null; sits = false; if doing and not inp.held("act") or doing.get("go", false): stop()
	if doing:
		_do(dt); if doing and not doing.get("go", false): m = Vector2.ZERO
	elif not dead: _buttons(tapped)
	_walk(dt, m); _place()
	_rec -= dt; if _rec < 0.0: _rec = 20.0; game.keep_me()
	fig.p = p; fig.yaw = yaw; fig.speed = v.length(); fig.hold(pockets.hand() if not dead else ""); var on := {}; for w: String in Pockets.SLOTS: if w != "hand": on[w] = pockets.on(w)
	fig.wear(on); fig.lie(lies); fig.ghost(dead)
	fig.look(target.t.p + Vector3.UP * 0.5 if target.has("t") and target.t else null)
	game.country.glow(target.t if target.has("t") and not target.has("need") and placing.is_empty() else null)
func _walk(dt: float, m: Vector2) -> void:
	var w := Vector3.ZERO; var fast: float = 4.6 * float(person.get("speed", 1.0)) * (1.15 if dead else 1.0) * (0.75 if meters.health < 20.0 and not dead else 1.0) * (fight.slow() * float(data.item(pockets.on("feet")).get("speed", 1.0)) if not dead else 1.0)
	if m.length() > 0.05: w = game.eye.dir(m) * fast
	elif goal is Vector3:
		var d: Vector3 = goal - p; d.y = 0.0; if d.length() < 0.12 or (_look > 1.2 and v.length() < 0.4): goal = null
		else: w = d.normalized() * minf(fast, d.length() * 8.0)
	_look = _look + dt if goal else 0.0
	if fight.dash: w = fight.dash; v = w
	var face: bool = not fight.busy()
	v = v.lerp(w, 1.0 - exp(-dt * 16.0)); if v.length() < 0.05: v = Vector3.ZERO; return
	if fight.guarding: var b: Object = fight.aim({"reach": 7.0}); if b: face_to(b.p)
	if face: yaw = lerp_angle(yaw, atan2(v.x, v.z), 1.0 - exp(-dt * 14.0))
	var q := p + v * dt; if not dead: q = world.slide(q, R)
	if not game.country.walk_at(q.x, q.z): q = Vector3(q.x, 0, p.z) if game.country.walk_at(q.x, p.z) else Vector3(p.x, 0, q.z) if game.country.walk_at(p.x, q.z) else p
	p = Vector3(q.x, game.country.height_at(q.x, q.z), q.z); _step += v.length() * dt; if _step > 1.5 and not dead: _step = 0.0; game.sound.play("step", p, 0.35)
func face_to(a: Vector3) -> void: if Vector2(a.x - p.x, a.z - p.z).length() > 0.05: yaw = atan2(a.x - p.x, a.z - p.z)

# ------------------------------------------------------------------ what the big button means
func reach(t: Object) -> float: return float(data.hands.reach) + float(t.def.solid) * t.size
func tool_for(need: String) -> int:                             # -2 none, -1 it is in the hand (or none is needed), else the pocket
	if need == "": return -1
	var does: String = data.item(need).get("does", need); if data.item(pockets.hand()).get("does", "") == does: return -1
	for i in pockets.slots.size(): if pockets.slots[i] and data.item(pockets.slots[i][0]).get("does", "") == does: return i
	return -2
func verbs(t: Object) -> Array:                                 # all that I could do with it, the sensible one first; each like target
	var o := []; var base: String = t.def.get("base", t.kind)
	for q: Dictionary in t.def["do"]:
		var e := {"t": t, "verb": q.verb, "v": q, "word": WORDS.get(q.verb, q.verb.capitalize()), "icon": base}
		if q.has("only") and not q.only.has(game.time.part(world.clock)): continue
		match q.verb:
			"feed":
				var f := fuel_for(t); if t.def.has("grows_"): f = "muck" if pockets.count("muck") and int(t.d.get("muck", 0)) == 0 else ""
				if f == "": if not t.def.has("grows_"): e.need = "fuel"
				if f == "" and t.def.has("grows_"): continue
				e.item = f; if t.def.has("fire") and world.fuel(t) > 0.85 * float(t.def.fire.most): continue
			"roast": var r := roast(); if r == "" or world.fuel(t) <= 0.0: continue
			"cook": if t.kind != "pot": continue
			"take": if base == "pot" and t.kind != "pot:ready": continue
			"plant":
				var c := ""; for k: String in t.def.get("grows_", {}): if pockets.count(k): c = k
				if t.kind != "farm_bed" or c == "": continue
				e.item = c
			"pick": if t.kind == "farm_bed": continue
			"lie": if base == "bed_roll" and game.time.part(world.clock) not in ["dusk", "night"]: continue
			_ when int(q.strikes) > 0 and tool_for(q.tool) == -2:
				if q.verb == "dig": continue                     # not worth a word
				e.need = q.tool
		if q.verb == "roast" and o and o[-1].verb == "feed" and world.fuel(t) > 0.35 * float(t.def.fire.most): o.insert(o.size() - 1, e)
		else: o.append(e)
	o.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return not a.has("need") and b.has("need")); return o
func fuel_for(t: Object) -> String:                              # the poorest thing that burns and that the fire takes
	var takes: Array = t.def.get("fire", {}).get("takes", []); var l := []
	for s: Variant in pockets.slots: if s and (takes.has(s[0]) if takes else float(data.item(s[0]).get("fuel", 0)) >= 9.0 and not data.item(s[0]).has("food")): l.append(s[0])
	l.sort_custom(func(a: String, b: String) -> bool: return absf(float(data.item(a).fuel) - 30.0) < absf(float(data.item(b).fuel) - 30.0)); return l[0] if l else ""
func roast() -> String:
	for s: Variant in pockets.slots: if s and data.item(s[0]).has("roast"): return s[0]
	return ""
func _find() -> void:
	target = {}; if lies: target = {"verb": "up", "word": "Get up", "icon": "bed_roll"}; return
	if placing: target = {"verb": "build", "word": WORDS.build, "icon": placing.kind}; return
	if doing: target = doing; return
	var best := INF; var fwd := Vector3(sin(yaw), 0, cos(yaw))
	for f: String in game.players:
		if f == game.link.me: continue
		var o: Dictionary = game.players[f]; var l: float = o.p.distance_to(p); if l > 2.4: continue
		var e := {}
		if o.dead and pockets.count("salts"): e = {"f": f, "verb": "wake", "word": WORDS.wake, "icon": "salts", "v": {"time": 3.0}}
		elif o.dead: e = {"f": f, "verb": "lift", "word": WORDS.lift, "icon": "salts", "v": {"time": 5.0}}
		elif not o.dead and o.health < 60.0 and pockets.count("poultice"): e = {"f": f, "verb": "heal", "word": WORDS.heal, "icon": "poultice"}
		if e and l - 1.0 < best: best = l - 1.0; target = e
	for t: Object in world.near(p, 4.6):
		if t.def["do"].is_empty(): continue
		var d: Vector3 = t.p - p; d.y = 0.0; var l: float = d.length() - float(t.def.solid) * t.size; if l > float(data.hands.reach) + 0.4: continue
		var score: float = l - 0.5 * fwd.dot(d.normalized()); var e: Array = verbs(t); if e.is_empty(): continue
		if e[0].has("need"): score += 50.0
		elif e[0].verb in ["dig", "knock", "sit"]: score += 3.0
		elif e[0].verb == "feed" and world.fuel(t) > 0.5 * float(t.def.get("fire", {}).get("most", 1)): score += 1.5
		if score < best: best = score; target = e[0]
func _next() -> Dictionary:                                      # the button is still down: the nearest one of the same sort, its pieces first
	if _after.is_empty(): return {}
	var best := INF; var o := {}
	for t: Object in world.near(p, 7.0):
		var l: float = t.p.distance_to(p); var ok: bool = t.def.get("lies", false) and (l < 3.5 or _after.verb == "take") and pockets.room(t.kind); if not ok and t.def.get("base", "") != _after.base: continue
		for e: Dictionary in verbs(t): if (ok or e.verb == _after.verb) and not e.has("need") and l - (3.0 if ok else 0.0) < best: best = l - (3.0 if ok else 0.0); o = e; break
	return o
func _buttons(tapped: bool) -> void:
	var inp: Node = game.input
	if inp.pressed("strike"):
		if placing: placing = {}; return
		strike(); return
	if inp.pressed("pack"): throw_pack(); return
	if fight.busy(): return
	if inp.pressed("act") and not tapped:
		if target.is_empty(): _after = {}; return
		begin(target, true)
	elif inp.held("act") and placing.is_empty() and goal == null: var n := _next(); if n: begin(n)

# ------------------------------------------------------------------ doing
func begin(e: Dictionary, asked := false) -> void:
	if e.has("need"): if asked: game.need(e); game.sound.play("no")
	if e.has("need"): return
	if e.verb == "up": lies = false; return
	if e.verb == "build": _build(); return
	sits = false; doing = e.duplicate(); doing.on = 0.0; doing.struck = false; doing.go = true; doing.by = asked; if e.has("t"): doing.was = e.t.kind
	_after = {"verb": e.verb, "base": e.t.def.get("base", e.t.kind)} if e.has("t") else {}; _do(0.0)
func stop() -> void: doing = {}; fig.stop(); goal = null
func _show(n: String, secs: float, at: Variant) -> void: var l: Array = game.people.ACTS; var k := n if l.has(n) else "pick"; fig.act(k, secs, at); acts += 1; act_no = l.find(k); act_secs = secs
func _do(dt: float) -> void:
	var t: Object = doing.get("t"); var f: String = doing.get("f", ""); var b: Object = doing.get("b")
	if t and (t.gone or t.kind != doing.was) or f != "" and not game.players.has(f) or b and (b.act == "die" or not game.creatures.all.has(b.id)): stop(); return
	var at: Vector3 = t.p if t else game.players[f].p if f != "" else b.p; var near := reach(t) - 0.25 if t else 1.6 if f != "" else _reach() - 0.3
	if doing.go:
		var d := at - p; d.y = 0.0; if d.length() > near: goal = at - d.normalized() * (near - 0.3); doing.wait = doing.get("wait", 0.0) + dt; if doing.wait > 4.0: stop()
		if d.length() > near: return
		goal = null; doing.go = false; v = Vector3.ZERO; face_to(at)
		if b: stop(); strike(b); return
		var q: Dictionary = doing.get("v", {})
		if int(q.get("strikes", 0)) > 0:
			var i := tool_for(q.tool); if i >= 0: pockets.put_on(i); game.sound.play("open", null, 0.5)
			doing.secs = float(data.hands.strike_every); _show(doing.verb, doing.secs, at)
		else: doing.secs = maxf(0.16, float(q.get("time", 0.4))); _show({"roast": "feed", "fit": "craft", "light": "feed", "heal": "wake", "wear": "lift", "talk": "give", "ring": "knock", "set": "build", "pull": "pick", "take": "pick", "cook": "open", "look": "open"}.get(doing.verb, doing.verb), doing.secs, at)
		if t and int(q.get("strikes", 0)) == 0 and doing.verb in ["pick", "take"]: game.country.shake(t, 0.3, 0.1, 0.7)
	doing.on += dt
	if int(doing.get("v", {}).get("strikes", 0)) > 0:
		if not doing.struck and doing.on >= doing.secs * game.people.HIT: doing.struck = true; _blow(t)
		if doing and doing.on >= doing.secs:
			if not game.input.held("act") and doing.by or t.gone or tool_for(doing.v.tool) == -2: stop(); return
			doing.on = 0.0; doing.struck = false
			if tool_for(doing.v.tool) >= 0: pockets.put_on(tool_for(doing.v.tool))
			_show(doing.verb, doing.secs, at)
	elif doing.on >= doing.secs: var e := doing; stop(); _done(e)
func _blow(t: Object) -> void:
	var d: Vector3 = (t.p - p).normalized(); var s := float(person.get("strong", 1.0)) if doing.verb in ["chop", "mine"] else 1.0; var at: Vector3 = t.p + Vector3(0, minf(1.0, t.def.tall * 0.4), 0)
	game.sound.play(doing.verb, t.p); game.country.shake(t, d.x, d.z, 1.0 if t.size < 1.3 else 0.7); game.country.pop(at, 4, {"chop": "e8b878", "mine": "c0b8cc", "dig": "9a7050"}.get(doing.verb, "c0b080")); game.eye.shake = 0.35
	meters.hunger += float(data.day.meters.hunger_work_extra); game.ask(["hit", t.id, doing.verb, s, d.x, d.z]); if pockets.wear("hand", 1.0): _broke()
func _broke() -> void: game.sound.play("break"); game.say(line("broke") if line("broke") != "" else "It broke."); game.event("broke")
func _done(e: Dictionary) -> void:
	var t: Object = e.get("t")
	match e.verb:
		"feed": var i: String = e.item; if pockets.count(i) == 0: return
		else: pockets.take(i, 1); game.ask(["feed", t.id, i, float(rule("fuel_gain", 1.0))]); game.sound.play("feed", t.p); game.country.fly(i, fig.hand(), func() -> Vector3: return t.p + Vector3.UP * 0.3)
		"roast": _roast(roast())
		"plant": var i: String = e.item; if pockets.count(i): pockets.take(i, 1); game.ask(["plant", t.id, i]); game.sound.play("dig", t.p)
		"craft": game.page("make", t)
		"cook": game.page("pot", t)
		"open" when t.def.has("holds"): game.page("chest", t); game.sound.play("open", t.p)
		"lie" when t.def.get("base", "") == "bed_roll": lies = true; p = t.p; yaw = t.turn; game.sound.play("page")
		"sit": sits = true; p = t.p; fig.act("sit", 9999.0)
		"lift": game.ask(["wake", e.f, 0])
		"talk": game.page("talk", t)
		"wake": if pockets.count("salts"): pockets.take("salts", 1); game.ask(["wake", e.f, 1]); meters.health -= float(rule("salts_cost_health", 10))
		"heal": if pockets.count("poultice"): pockets.take("poultice", 1); game.ask(["heal", e.f, 25.0])
		"knock", "look", "fit", "light", "lie": game.ask(["myst", t.id, e.verb])
		_: game.sound.play("take" if t.def.get("lies", false) else e.verb, t.p); if e.v.has("mind"): meters.mind += float(rule("flower_mind", e.v.mind)) if t.kind == "flower" else float(e.v.mind)
	if e.verb in ["pick", "take", "open"] and not (t.def.has("holds") and e.verb == "open"): game.ask(["do", t.id, e.verb]); remark(t.def.get("base", t.kind))
	if t and t.def.get("lies", false) and not pockets.room(t.kind): game.say("My pockets are full.")
func _roast(i: String) -> void:
	if i == "" or pockets.count(i) == 0: return
	var s: Array = pockets.take(i, 1); var r: String = data.item(i).roast; gain([pockets.fresh(r, 1, world.clock)]); game.sound.play("cook"); if s.is_empty(): return

# ------------------------------------------------------------------ blows
func _reach() -> float: return float(fight.arm().reach)
func strike(b: Object = null) -> void:                          # the strike button; or a tap on a beast: there first
	if b and b.p.distance_to(p) > _reach() + 0.2: doing = {"b": b, "verb": "hit", "word": WORDS.hit, "icon": b.kind, "go": true, "on": 0.0, "struck": false, "by": true}; return
	if doing: stop()
	fight.strike(b)
func hurt(harm: float, dx: float, dz: float, by: String) -> void:
	if dead: return
	var stops := 0.0
	if by != "hunger": for w: String in ["head", "body", "hands", "feet"]: var i: Dictionary = data.item(pockets.on(w)); if i.has("stops"): stops += float(i.stops); worn_by(w, harm)
	stops = minf(stops, float(fight.F().get("most_stops", 0.7)))
	meters.health -= harm * (1.0 - stops); fig.hurt(dx, dz); game.picture.hurt = 1.0; game.eye.shake = 1.0; game.sound.play("hurt", p); lies = false; if doing: stop()
	remark("hurt"); if meters.health <= 0.0: die(by)
func bitten(kind: String, harm: float, from: Vector3, id := -1, shove := 10.0) -> void:   # the host says a blow falls there; whether it reaches me is for me to say
	if dead or mercy > 0.0: return
	if p.distance_to(from) > float(data.beast(kind).get("reach", 1.5)) + 0.7: if fight.stepped < 0.8: game.event("dodged"); game.ask(["open", id])
	if p.distance_to(from) > float(data.beast(kind).get("reach", 1.5)) + 0.7: return
	if fight.safe(): game.event("dodged"); game.ask(["open", id]); return
	if fight.swinging(): harm *= float(fight.F().get("swing_takes", 1.3))
	var through: float = fight.guard(harm, from, shove, id); if through <= 0.0: return
	var d := (p - from).normalized(); game.sound.play("bite", p); hurt(harm * through, d.x, d.z, kind)
## Down, not dead (data/defeat.json): a friend can lift me; else what is fitting happens and I wake somewhere
func die(by: String) -> void:
	if dead: return
	if pockets.worn.pack: throw_pack()
	fall(by); game.died(by); game.keep_me()
func fall(by: String) -> void:
	dead = true; meters.health = 0.0; lies = false; placing = {}; stop(); game.sound.play("die"); var d: Dictionary = data.defeat.get("down", {}); var alone: bool = not game.players.keys().any(func(k: String) -> bool: return k != game.link.me and not game.players[k].dead)
	down = {"t": float(d.get("alone", {}).get("secs", 4)) if alone else float(d.get("friends", {}).get("secs", 60)), "by": by, "p": p, "salts": alone and pockets.count("salts") > 0}
func _lying(dt: float) -> void:
	if down.is_empty(): return
	if p.distance_to(down.p) > 20.0: p = down.p + (p - down.p).limit_length(20.0); p.y = game.country.height_at(p.x, p.z)
	down.t -= dt; if down.salts and down.t < 2.0:
		pockets.take("salts", 1); for b: Object in game.creatures.near(p, 3.0): var d: Vector3 = (b.p - p).normalized(); game.ask(["beast", b.id, 0.0, d.x * 6.0, d.z * 6.0, 99.0, 1.0])
		up(30.0, meters.hunger, meters.mind); return
	if not game.input.held("act"): down.free = true                # a thumb still on the button from before does not count
	elif down.has("free") and game.players.size() > 1: down.t -= dt * 60.0          # let go: one second
	if down.t <= 0.0: game.ask(["fell", down.by, down.p.x, down.p.z, pockets.on("pack") != ""]); down = {}
func up(health: float, hunger: float, mind: float) -> void:
	dead = false; down = {}; dark = -float(data.defeat.get("time", {}).get("mercy", {}).get("dark", 30)); mercy = float(data.defeat.get("time", {}).get("mercy", {}).get("foes", 10)); meters.health = minf(health, most("health")); meters.hunger = clampf(hunger, 0.0, most("hunger")); meters.mind = clampf(mind, 0.0, most("mind")); game.sound.play("wake"); game.event("woke"); game.keep_me()
func wake(x: float, z: float, health: float, hunger: float, mind: float) -> void: p = game.on_land(x, z); up(health, maxf(meters.hunger, hunger), maxf(meters.mind, mind))
## What an outcome of data/defeat.json does to me; the host has chosen it and says where I lie -> what goes to where "lost.to" says
func outcome(o: Dictionary, x: float, z: float, gone := 0.0) -> void:
	if not dead: return                                         # somebody has lifted me meanwhile
	var w: Dictionary = o.wake; p = game.on_land(x, z); creases = mini(3, creases + 1); var l := []; var ours := func(f: Callable, most_ := 999) -> void: for i in pockets.slots.size(): if pockets.slots[i] and most_ > 0 and f.call(pockets.slots[i][0]): var s: Variant = pockets.cut(i, most_); most_ -= s[1]; l.append(s)
	var food := func(k: String) -> bool: return data.item(k).has("dish") or k.begins_with("roast_") or k in ["meat", "scrap"]
	match o.id:
		"sorted": for s: String in ["hand", "off"]: if pockets.worn[s]: l.append(pockets.take_off(s))
		"tucked_in":
			for k: String in ["hand_lamp", "lens", "knife", "fish_knife", "hatpin", "axe"]: if l.is_empty(): ours.call(func(q: String) -> bool: return q == k, 1)
		"larder": ours.call(food)
		"ringed": ours.call(func(q: String) -> bool: return q in ["berries", "petals", "root"])
		"built_in": ours.call(func(q: String) -> bool: return q == "stone", 6); ours.call(func(q: String) -> bool: return data.item(q).get("kind", "") == "tool", 1)
		"resold": if pockets.size() == pockets.own(): for i in range(0, pockets.slots.size(), 2): if pockets.slots[i]: l.append(pockets.cut(i))
	var to: String = o.lost.to if o.get("lost") is Dictionary else ""; if l and to not in ["", "eaten"]: game.ask(["lost", to, l.map(pockets._w), p.x, p.z])
	up(float(w.health), meters.hunger + float(w.hunger) if float(w.hunger) < 0.0 else maxf(meters.hunger, float(w.hunger)), meters.mind + float(w.mind)); meters.hunger = maxf(meters.hunger - 0.2 * gone, minf(meters.hunger, 10.0)); meters.mind = maxf(meters.mind, 25.0); game.event("outcome", o.id)
func throw_pack() -> void:                                       # off the back, onto the ground, with all that is in it
	var q: Array = pockets.off_pack(); if q.is_empty(): game.sound.play("no"); return
	stop(); game.ask(["pack", pockets._w(q[0]), q[1].map(pockets._w), p.x - sin(yaw) * 0.5, p.z - cos(yaw) * 0.5]); game.sound.play("drop", p); game.event("pack_off")
func got_pack(s: Array, l: Array) -> void:
	if pockets.worn.pack: throw_pack()
	for r: Array in pockets.on_pack(s, l): _lay(r)
	game.sound.play("open", p); game.event("pack_on")

# ------------------------------------------------------------------ meters
func _meters(dt: float) -> void:
	var r: Dictionary = data.day.meters; var part: String = game.time.part(world.clock); game.picture.hurt = maxf(0.0, game.picture.hurt - dt * 2.0)
	if dead: return
	meters.hunger += float(r.hunger_per_sec) * float(rule("hunger_rate", 1.0)) * dt * (0.4 if lies else 1.0); if meters.hunger <= 0.0: meters.hunger = 0.0; meters.health += float(r.starving_health_per_sec) * dt; if meters.health <= 0.0: die("hunger"); return
	var q: Dictionary = r.mind_per_sec; var m := 0.0; var full_dark: bool = part == "night" and lit <= 0.0
	if part == "night": m = float(q.dark) * float(rule("dark_mind", 1.0)) if full_dark else float(q.night_by_light) * float(rule("night_mind", 1.0)) * float(skill("night_mind", 1.0))
	else: m = float(q[part])
	for f: String in game.players: if f != game.link.me and game.players[f].p.distance_to(p) < 6.0: m += float(q.ghost_near) if game.players[f].dead else float(q.friend_within_6m); break
	if sits: m += 0.08
	if lies: m += float(rule("bed_mind", 1.0)); meters.health += 0.5 * dt; if part == "day" or part == "dawn" and game.time.into(world.clock) > 2.0: lies = false; if creases > 0 and _fire(): creases -= 1
	meters.mind += m * dt; game.picture.mind = smoothstep(50.0, 5.0, meters.mind)
	if pockets.hand() == "torch" and game.time.dark(world.clock) > 0.3: if pockets.wear("hand", dt): _broke()
	dark = dark + dt if full_dark or dark < 0.0 else maxf(0.0, dark - dt * 3.0)      # the thing in the dark: one is warned, then it grasps
	if full_dark and dark > 0.0 and dark - dt <= 0.0: game.event("dark"); game.sound.play("dark"); remark("dark")
	if dark > float(data.day.fire.dark_grace) + float(skill("dark_grace", 0.0)): dark -= float(data.beast("hand").get("every", 4.0)); game.sound.play("hand"); game.event("hand"); hurt(float(data.beast("hand").get("harm", 40)), 0.0, 1.0, "hand")
	if pockets.rot(world.clock): game.sound.play("rot", null, 0.5)
	for k: String in meters: meters[k] = clampf(meters[k], 0.0, most(k))

# ------------------------------------------------------------------ pockets, making, building
func gain(l: Array) -> void: for s: Array in l: var r: Variant = pockets.add(s); if r: _lay(r)
func _lay(s: Array) -> void: game.ask(["drop", [data.no(s[0]), s[1], s[2], s[3]], p.x + sin(yaw) * 0.9 + randf() * 0.4, p.z + cos(yaw) * 0.9 + randf() * 0.4])
func let_go(i: int, every := true) -> void: var s: Variant = pockets.cut(i, 999 if every else 1); if s: _lay(s); game.sound.play("drop", p)
func let_go_worn(w: String) -> void:
	var s: Variant = pockets.take_off(w); for r: Array in pockets.fit(): _lay(r)
	if s: var r: Variant = pockets.add(s); if r: _lay(r)
func word(i: int) -> String:
	var s: Variant = pockets.slots[i] if i < pockets.slots.size() else null; if s == null: return ""
	var d: Dictionary = data.item(s[0]); if d.has("slot"): return "Hold" if d.slot == "hand" else "Wear"
	if d.has("roast") and _fire(): return "Roast"
	if d.has("places") or d.has("plant") and not d.has("food"): return "Put down"
	return "Eat" if d.has("food") else "Use" if d.get("kind", "") in ["care", "oil"] else ""
func _fire() -> Object:
	for t: Object in world.near(p, 3.0): if t.def.get("light", {}).get("cooks", false) and world.fuel(t) > 0.0: return t
	return null
func use(i: int) -> void:
	if dead or i >= pockets.slots.size() or pockets.slots[i] == null: return
	var k: String = pockets.slots[i][0]; var d: Dictionary = data.item(k)
	match word(i):
		"Hold", "Wear": pockets.put_on(i); for r: Array in pockets.fit(): _lay(r)
		"Roast": face_to(_fire().p); _show("feed", 0.4, null); _roast(k)
		"Eat": eat(i)
		"Put down": var at := p + Vector3(sin(yaw), 0, cos(yaw)) * 1.3; if game.host.fits(d.get("places", d.get("plant", "")), at): pockets.cut(i, 1); game.ask(["sow", k, at.x, at.z]); _show("plant", 0.5, at); game.sound.play("dig", at)
		else: game.sound.play("no")
		"Use" when d.has("oil"): if data.item(pockets.hand()).has("harm"): pockets.cut(i, 1); oiled = [k, int(fight.F().get("oil_hits", 15)) * int(data.item(pockets.hand()).get("oil_times", 1)), pockets.hand()]; _show("craft", 1.0, null); game.sound.play("cook")
		else: game.sound.play("no")
		"Use": if k == "poultice": pockets.cut(i, 1); meters.health += float(d.heals); _show("eat", 0.6, null); game.sound.play("wake", null, 0.5)
	if word(i) in ["Hold", "Wear"]: game.sound.play("open", null, 0.6)
func eat(i: int) -> void:
	var s: Variant = pockets.cut(i, 1); if s == null: return
	var d: Dictionary = data.item(s[0]); var g := 1.0 if not d.has("dish") else float(rule("dish_gain", 1.0)); meters.hunger += float(d.food[0]) * g; meters.health += float(d.food[1]); meters.mind += float(d.food[2]) * (float(rule("bad_food_mind", 1.0)) if d.food[2] < 0 else 1.0); for k: String in meters: meters[k] = minf(meters[k], most(k))
	_show("eat", 0.6, null); game.sound.play("eat", p); remark(s[0]); if s[0] == "slop": game.event("ate_slop")
	if meters.health <= 0.0: die(s[0])
func shown(r: Dictionary) -> bool: return not r.has("shows") or known.has("had:" + str(r.shows))      # recipes appear when one has once held what they are about
func can(id: String) -> String: var r: Dictionary = data.recipe(id); return "bench" if r.at != "" and not known.has(id) and not bench_near() else "" if pockets.has(r.needs) else "missing"
func bench_near() -> bool: return world.at(p, 4.0, "bench") != null
func make(id: String) -> bool:
	if dead or can(id) != "": game.sound.play("no"); return false
	var r: Dictionary = data.recipe(id)
	if r.get("builds", false): placing = {"kind": r.makes, "recipe": id, "p": p + Vector3(sin(yaw), 0, cos(yaw)) * 1.8, "turn": game.eye.yaw, "ok": false}; stop(); return true
	for k: String in r.needs: pockets.take(k, int(r.needs[k]))
	_show("craft", float(r.time) * float(skill("make_time", 1.0)), null); game.sound.play("craft"); var d: Dictionary = data.item(r.makes); game.later(minf(0.5, float(r.time) * 0.5), func() -> void: gain([pockets.fresh(r.makes, int(r.n), world.clock)]); game.event("made", r.makes); if d.get("slot", "") == "hand" and pockets.worn.hand == null: for i in pockets.slots.size(): if pockets.slots[i] and pockets.slots[i][0] == r.makes: pockets.put_on(i); break)
	return true
func _place() -> void:
	if placing.is_empty(): if _ghost: game.picture.drop(_ghost); _ghost = null
	if placing.is_empty(): return
	if not placing.get("fixed", false): placing.p = game.on_land(p.x + sin(yaw) * 1.8, p.z + cos(yaw) * 1.8)
	placing.ok = game.host.fits(placing.kind, placing.p) and p.distance_to(placing.p) < 7.0
	if game.country.pic == null: return
	var q: Dictionary = game.country.Looks.layers(placing.kind)[0]; if _ghost == null: _ghost = game.picture.put(q.mesh, game.country.M.one(Transform3D()), "ghost")
	_ghost.multimesh.set_instance_transform(0, Transform3D(Basis(Vector3.UP, placing.turn).scaled(Vector3.ONE * q.size), placing.p)); _ghost.multimesh.set_instance_color(0, Color(0.45, 1.0, 0.55) if placing.ok else Color(1.0, 0.25, 0.2))
func _build() -> void:
	if not placing.ok: game.sound.play("no"); return
	var r: Dictionary = data.recipe(placing.recipe); if not pockets.has(r.needs): placing = {}; return
	for k: String in r.needs: pockets.take(k, int(r.needs[k]))
	face_to(placing.p); _show("build", 0.7, placing.p); game.sound.play("build", placing.p); game.ask(["build", placing.kind, placing.p.x, placing.p.z, placing.turn, placing.recipe]); game.event("made", placing.kind); placing = {}; _after = {}

# ------------------------------------------------------------------ a finger on the land
func _taps() -> bool:
	var inp: Node = game.input; if inp.taps.is_empty(): return false
	var at: Vector2 = inp.taps.pop_back(); inp.taps.clear(); if lies: lies = false; return true
	var g: Variant = game.eye.ground(game.picture, game.country, at)
	if placing: if g is Vector3: placing.fixed = true; placing.p = g
	if placing: return true
	if dead: goal = g; return true
	var best: float = 46.0 * inp.unit(); var e := {}
	for b: Object in game.creatures.near(p, 22.0): var l: float = game.picture.on_glass(b.p + Vector3.UP * 0.5).distance_to(at); if l < best: best = l; e = {"b": b, "verb": "hit", "word": WORDS.hit, "icon": b.kind}
	if g is Vector3: for t: Object in world.near(g, 4.5):
		if t.def["do"].is_empty() or t.def.tall <= 0.0: continue
		var a: Vector2 = game.picture.on_glass(t.p); var b: Vector2 = game.picture.on_glass(t.p + Vector3.UP * t.def.tall * t.size * 0.8); var l := at.distance_to(Geometry2D.get_closest_point_to_segment(at, a, b)); if l < best: var q := verbs(t); if q: best = l; e = q[0]
	stop(); goal = null
	if e: begin(e, true)
	elif g is Vector3: goal = g; game.tapped(g)
	return true
