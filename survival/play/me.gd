extends RefCounted
## The player of this machine: walking, the big button, doing things, meters, pockets, building. Nothing waits for the line: what I do I see at once, the host only says what comes of it. Fighting: play/fight.gd. Falling: play/defeat.gd. What one sees of a blow: play/show.gd. What clothes do: play/body.gd.
##   target   what the big button means now: {} or {"t": Thing, "b": Beast, "f": friend's id, "verb", "word", "icon" (kind), "v" (line of the verb), "need" (a tool that is missing, then it is only a hint), "item"}
##   meters   {"hunger" "health" "mind"} 0..most(name)      pockets      doing {}      using {} or {"kind", "on", "secs"} eating, oiling, laying a trap: takes a moment, a blow or a step breaks it off     placing {} or {"kind", "recipe", "p", "turn", "ok"}
##   fight (play/fight.gd): breath, blows, guard, step, load      skills {id}  skill(key, or_) a number out of what I have learnt, learn(id) has(id) swear(path)   lasts {id: seconds} (Body.LASTS)   creases 0..3      tags() pay(n) money      throw_pack()
##   use(i) what a tap on pocket i does, word(i) what that is called      let_go(i, all)      make(id), can(id) -> "" "missing" "bench"      last  the pocket touched last; gift() -> the pocket Give takes from      worn_thin(stack) it will not last long      oiled_with() -> oil on what is in the hand, oil() its numbers
##   flags()  lights()   what the others and my own glass need to know of me
const Pockets := preload("res://play/pockets.gd")
const WORDS := {"pick": "Pick", "take": "Take", "open": "Open", "chop": "Chop", "mine": "Mine", "dig": "Dig", "feed": "Add fuel", "roast": "Roast", "cook": "Cook", "craft": "Make", "plant": "Plant", "lie": "Sleep", "sit": "Sit", "knock": "Knock", "look": "Look", "fit": "Repair", "light": "Light it", "wake": "Wake", "heal": "Heal", "give": "Give", "build": "Build", "hit": "Hit", "talk": "Talk", "wear": "Lift", "lift": "Lift up", "ring": "Ring", "set": "Set", "pull": "Pull", "gift": "Give", "pluck": "Pull", "lay": "Lay", "kneel": "Kneel", "blow": "Blow", "rap": "Knock", "push": "Push", "enter": "Go down", "hide": "Hide"}
const POSE := {"roast": "feed", "fit": "craft", "light": "feed", "heal": "wake", "wear": "lift", "talk": "give", "gift": "give", "ring": "knock", "set": "plant", "pull": "pick", "pluck": "pick", "take": "pick", "cook": "open", "look": "open", "lay": "open", "enter": "open", "hide": "open"}
const FOLK := ["ring", "pull", "enter", "set", "hide", "light_coat"]        # of things that belong to the folk and the ruin: game.folk.did(verb, thing)
const Fight := preload("res://play/fight.gd")
const Defeat := preload("res://play/defeat.gd")
const Show := preload("res://play/show.gd")
const Body := preload("res://play/body.gd")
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
var oils := {}                                                  # what stands on my blades: item -> [oil, hits left]
var using := {}
var last := -1
var fx: RefCounted = Show.new()
var defeat: RefCounted = Defeat.new()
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
var _push := Vector3.ZERO                                       # m/s: I am being pushed
var _knows := {}                                                # calls that PEOPLE may have by now
var _along := 1.0
var _went := 0.0                                                # m/s I really got on
var _after := {}                                                # what was done last, to go on with the next one while the button is held

func setup(g: Node, who_: String) -> void:
	game = g; world = g.world; data = g.data; who = who_; person = data.person(who); pockets = Pockets.new(data, int(data.hands.slots) + int(person.get("more_slots", 0))); fight = Fight.new(); fight.setup(self); skills = {}; active = []; paths = []; counts = {}; creases = 0; lasts = {}; down = {}; oils = {}; using = {}; last = -1; doing = {}; _push = Vector3.ZERO; fx.setup(g); defeat.setup(g, self, g.host); pockets.news.connect(_news)
	var s: Dictionary = data.day.meters.start; for k: String in meters: meters[k] = float(s[k]) * most(k) / 100.0
	if not world.changed.is_connected(_saw): world.changed.connect(_saw)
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
func _saw(t: RefCounted, _was: String, how: Dictionary) -> void:      # a plank has found somebody
	if how.get("verb", "") != "spring" or t.p.distance_to(p) > 40.0: return
	var d := Vector3(how.get("dx", 0.0), 0, how.get("dz", 1.0)); snd("plank|knock", t.p, 1.2); fx.flash(t.p + Vector3.UP * 0.7, 0.7, "trap"); fx.dust(t.p, 6, 1.2); fx.line(t.p + Vector3.UP * 0.1 - d * 0.5, t.p + Vector3.UP * 1.3 + d * 0.3, "wood", 0.25, 0.3); game.country.shake(t, d.x, d.z, 1.5)
	if how.get("by", "") == game.link.me and how.get("foe", false): game.event("trapped"); _mine_trap = true
var _mine_trap := false
func habit(what: String, n := 1) -> void:                        # game.event tells every event here: some are done often enough to become a skill
	counts[what] = int(counts.get(what, 0)) + n
	for id: String in data.skills.get("skills", {}): var h: Dictionary = data.skills.skills[id].get("habit", {}); if h and h.event == what and counts[what] >= int(h.count): learn(id)
func tags() -> int: return pockets.count("tag")
func pay(n: int) -> bool:
	if tags() < n: return false
	pockets.take("tag", n); return true
func oiled_with() -> String: var q: Variant = oils.get(pockets.hand()); return q[0] if q and q[1] > 0 else ""
func oil() -> Dictionary: var o := oiled_with(); return data.item(o).get("oil", {}) if o != "" else {}
func oil_used() -> void:
	var q: Variant = oils.get(pockets.hand()); if q == null: return
	q[1] -= 1; if q[1] <= 0: oils.erase(pockets.hand()); snd("thin|no", null, 0.5)
func worn_thin(s: Variant) -> bool: return s != null and s[2] > 0.0 and s[2] < 0.2 * pockets.fresh(s[0], 1, 0.0)[2]
func worn_now() -> Dictionary:
	var o := {}; for w: String in Pockets.SLOTS: if w != "hand": o[w] = pockets.on(w)
	return o
func snd(names: String, at: Variant = null, loud := 1.0) -> void:    # "slam|fall": the first of them that SOUND has
	var l := names.split("|"); for n: String in l: if game.sound.NAMES.has(n): game.sound.play(n, at, loud); return
	game.sound.play(l[l.size() - 1], at, loud)
func nudge(w: Vector3) -> void: if game.eye.has_method("nudge"): game.eye.nudge(w)
func shoved(w: Vector3) -> void: _push += w / 0.14               # metres, gone in a moment
func tell_of(b: Object) -> Dictionary: var l: Array = data.beast(b.kind).get("tells", []); var n: Variant = b.get("tell"); return l[clampi(n if n is int else 0, 0, l.size() - 1)] if l else {}
func ring(r: Dictionary, sound: String) -> void:                 # clapper, saucer: all near ones stop for a moment, everything further off has heard it
	snd(sound, p); fx.ring(p, float(r.within), "sound", 0.5, 0.18); game.ask(["hush", p.x, p.z, float(r.within), float(r.pause), float(r.heard)])
func felled(kind: String) -> void:
	game.event("down:" + kind); if lasts.has("last_off"): lasts.erase("last_off"); meters.health = 15.0; snd("learn", p); fx.ring(p, 1.6, "catch", 0.4, 0.2)      # Last One Off: who fells something in these seconds stays up
func flags() -> int:
	var F := Body.FLAG; return (F.down if dead else 0) | (F.lies if lies else 0) | (F.sits if sits else 0) | (F.mercy if mercy > 0.0 else 0) | (F.soft if has("soft_foot") else 0) | (F.guards if fight.guarding or fight.braced else 0) | (F.borrowed if lasts.has("borrowed_light") else 0) | (F.ember if oiled_with() == "ember_oil" else 0) | (F.kneels if doing.get("verb", "") == "kneel" and not doing.get("go", true) else 0) | (F.stands if lasts.has("last_off") else 0) | (F.lamp if lamp() else 0)
func lamp() -> bool: return pockets.on("off") == "hand_lamp" and pockets.worn.off[2] > 0.2 and (game.time.dark(world.clock) > 0.3 or _under())
func lights() -> Array:                                          # only on my own glass: a faint ring for who has learnt to see in the dark
	return [[p + Vector3.UP * 1.2, float(skill("sees_in_dark", 6)) * 0.75]] if has("night_eyes") and lit <= 0.0 and not dead else []
func _under() -> bool: return game.has_method("under") and game.under(p)
func worn_by(w: String, by: float) -> void:
	var s: Variant = pockets.worn[w]; var thin := worn_thin(s); if s and s[0] == "hand_lamp": return      # a lamp burns, it does not wear
	if pockets.wear(w, by): _broke()
	elif worn_thin(s) and not thin: snd("thin|no", null, 0.8); game.event("thin", s[0])      # nothing breaks without a sign
func show_act(names: String, secs: float, at: Variant = null, from := -1.0) -> void:      # "heavy|hit": the first that PEOPLE have; from: begin there, so many seconds before the blow lands
	if names == "": fig.stop(); acts += 1; act_no = 0; return
	for n: String in names.split("|"): if game.people.ACTS.has(n): _show(n, secs, at); break
	if from >= 0.0 and "t" in fig: fig.t = maxf(0.0, secs * game.people.HIT - from)
func record() -> Array: return [data.no("axe") * 0 + game.who_no(who), p.x, p.z, pockets.write(), meters.hunger, meters.health, meters.mind, known.keys(), dead, [skills.keys(), active, paths, counts, creases, lasts.duplicate(), oils.duplicate(true)]]
func restore(x: Variant) -> void:
	if not x is Array or x.size() < 9: return
	p = game.on_land(float(x[1]), float(x[2])); pockets.read(x[3]); meters.hunger = float(x[4]); meters.health = float(x[5]); meters.mind = float(x[6]); for k: Variant in x[7]: known[str(k)] = true
	if x.size() > 9 and x[9] is Array and x[9].size() >= 5:
		var q: Array = x[9]; for s: Variant in q[0]: skills[str(s)] = true
		active = q[1].duplicate(); paths = q[2].duplicate(); counts = q[3].duplicate(); creases = clampi(int(q[4]), 0, 3); if q.size() > 5: lasts = q[5].duplicate()
		if q.size() > 6 and q[6] is Dictionary: oils = q[6].duplicate(true)
	if x[8]: defeat.fall("fall")
func line(k: String) -> String: var l: Array = person.get("says", {}).get(k, []); return l[game.turn(k) % l.size()] if l else ""
func remark(k: String) -> void:                                 # once per kind of thing and day
	var d: int = game.time.day(world.clock); if _said.get(k, 0) != d and line(k) != "": _said[k] = d; game.say(line(k))

# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	var inp: Node = game.input; fight.tick(dt); fx.tick(dt); mercy -= dt
	for l: String in lasts.keys():
		lasts[l] -= dt; if lasts[l] <= 0.0: lasts.erase(l); _over(l)
	lit = game.light_at(p); bench = bench_near()
	if bench: for r: Dictionary in data.recipes: if r.at != "": known[r.id] = true
	_meters(dt); _using(dt)
	if dead: target = {}; defeat.lying(dt)
	else: _find()
	if lies and inp.move.length() > 0.5: lies = false            # a push gets him up
	var m: Vector2 = inp.move if not lies and not defeat.stuck() and not lasts.has("held") else Vector2.ZERO; var tapped: bool = _taps()
	if m.length() > 0.1: goal = null; sits = false; if doing and not inp.held("act") or doing.get("go", false): stop()
	if doing:
		_do(dt); if doing and not doing.get("go", false): m = Vector2.ZERO
	elif not dead: _buttons(tapped)
	_walk(dt, m); _place()
	_rec -= dt; if _rec < 0.0: _rec = 20.0; game.keep_me()
	fig.p = p; fig.yaw = yaw; fig.speed = v.length() if fight.dash == Vector3.ZERO else 0.0; fig.hold(pockets.hand() if not dead else ""); fig.wear(worn_now()); fig.lie(lies); fig.ghost(dead); _tells_figure()
	var eyes: Variant = target.t.p + Vector3.UP * 0.5 if target.has("t") and target.t else null
	if fight.foe: eyes = fight.foe.p + Vector3.UP * 0.6
	fig.look(eyes)
	game.country.glow(target.t if target.has("t") and not target.has("need") and placing.is_empty() else null)
func _tells_figure() -> void:                                    # words PEOPLE may have by now: the bent back, the face
	if _knows.is_empty(): _knows = {"burden": fig.has_method("burden"), "mind": fig.has_method("mind")}
	if _knows.burden: fig.burden(fight.burden())
	if _knows.mind: fig.mind(meters.mind / maxf(1.0, most("mind")))
	fig.mood("hurt" if meters.health < 25.0 else "afraid" if fight.ring and meters.health < 50.0 or dark > 0.5 else "hungry" if meters.hunger < 15.0 else "tired" if fight.breath < 25.0 else "cold" if lasts.has("wet") and game.time.part(world.clock) == "night" else "")
func _over(l: String) -> void:                                   # something that lasted is over
	if l == "last_off" and not dead and meters.health <= 1.0: pockets_down(); defeat.fall("any"); game.died("any")
	elif l == "borrowed_light": snd("rite_light|fire", p, 0.5)
func _walk(dt: float, m: Vector2) -> void:
	var w := Vector3.ZERO; var fast: float = 4.6 * float(person.get("speed", 1.0)) * (1.15 if dead else 1.0) * (0.75 if meters.health < 20.0 and not dead else 1.0)
	if not dead: fast *= fight.slow() * float(data.item(pockets.on("feet")).get("speed", 1.0)) * (0.5 if using else 1.0) * (0.9 if lasts.has("wet") else 1.0)
	if m.length() > 0.05: w = game.eye.dir(m) * fast
	elif goal is Vector3:
		var d: Vector3 = goal - p; d.y = 0.0; if d.length() < 0.12 or (_look > 1.2 and _went < 0.4): goal = null
		else: w = d.normalized() * minf(fast, d.length() * 8.0)
	_look = _look + dt if goal else 0.0
	if fight.dash: w = fight.dash; v = w
	v = v.lerp(w, 1.0 - exp(-dt * 16.0)); if v.length() < 0.05: v = Vector3.ZERO
	if fight.guarding:
		var b: Object = fight.aim({"reach": 7.0}); if b: var d: Vector3 = b.p - p; yaw = lerp_angle(yaw, atan2(d.x, d.z), 1.0 - exp(-dt * 20.0))
	elif m.length() > 0.2: yaw = lerp_angle(yaw, atan2(w.x, w.z), 1.0 - exp(-dt * 10.0))
	elif v and not fight.busy(): yaw = lerp_angle(yaw, atan2(v.x, v.z), 1.0 - exp(-dt * 14.0))
	var go: Vector3 = v + fight.drift + _push; _push *= exp(-dt * 11.0); if _push.length() < 0.2: _push = Vector3.ZERO
	if not dead and fight.dash == Vector3.ZERO: go += _apart()
	if defeat.stuck(): v = Vector3.ZERO; _push = Vector3.ZERO; return
	if go.length() < 0.02: _went = 0.0; return
	var q := p + go * dt; if not dead: q = world.slide(q, R)
	if not game.country.walk_at(q.x, q.z):                       # along the edge of water, hedge or wall, on the side that is nearer to where one wants to go; the last one taken first, so nobody trembles
		var w_ := go * dt; q = p
		for a: float in [0.45, 0.9, 1.3, 1.55]:
			for s_: float in [_along, -_along]:
				var c := p + w_.rotated(Vector3.UP, a * s_) * maxf(0.35, cos(a)); if q == p and game.country.walk_at(c.x, c.z): q = c; _along = s_
			if q != p: break
		if q == p and not game.country.walk_at(p.x, p.z):        # squeezed into something between two solid things: out of it, the shortest way
			for r: float in [0.25, 0.5, 0.9, 1.4, 2.0]:
				for i in 12: var c := p + Vector3(cos(i * TAU / 12.0), 0, sin(i * TAU / 12.0)) * r; if q == p and game.country.walk_at(c.x, c.z): q = p.move_toward(c, 4.0 * dt + 0.02)
				if q != p: break
	_went = lerpf(_went, Vector2(q.x - p.x, q.z - p.z).length() / maxf(dt, 0.001), 0.35); p = Vector3(q.x, game.country.height_at(q.x, q.z), q.z); _step += v.length() * dt; if _step > 1.5 and not dead: _step = 0.0; game.sound.play("step", p, 0.35 * minf(1.4, Body.loud(game, game.players.get(game.link.me, {}))))
func _apart() -> Vector3:                                        # bodies have width: a beast is not walked through, but one can squeeze past
	var o := Vector3.ZERO
	for b: Object in game.creatures.near(p, 2.2):
		if b.act == "hide": continue
		var d: Vector3 = p - b.p; d.y = 0.0; var l := d.length(); var r: float = R + fight._size(b) * 0.95; if l < r and l > 0.01: o += d / l * (r - l) * 9.0
	for k: String in game.players:                              # nor do friends stand in each other (one who walks may still squeeze past)
		if k == game.link.me or game.players[k].dead or v.length() > 0.5: continue
		var d: Vector3 = p - game.players[k].p; d.y = 0.0; var l := d.length(); if l > 0.62: continue
		if l < 0.02: var a := (hash(k) % 628) * 0.01; d = Vector3(cos(a), 0, sin(a)) if game.link.me > k else Vector3(-cos(a), 0, -sin(a)); l = 1.0
		o += d / l * 1.4
	return o.limit_length(4.0)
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
		var e := {"t": t, "verb": q.verb, "v": q, "word": q.get("word", WORDS.get(q.verb, q.verb.capitalize())), "icon": base}
		if q.has("only") and not q.only.has(game.time.part(world.clock)): continue
		match q.verb:
			"feed":
				var f := fuel_for(t); if t.def.has("grows_"): f = "muck" if pockets.count("muck") and int(t.d.get("muck", 0)) == 0 else ""
				if f == "": if not t.def.has("grows_"): e.need = "fuel"
				if f == "" and t.def.has("grows_"): continue
				e.item = f; if t.def.has("fire") and world.fuel(t) > 0.85 * float(t.def.fire.most): continue
			"roast": var r := roast(); if r == "" or world.fuel(t) <= 0.0: continue
			"cook": if t.kind != "pot": continue
			"take":
				if base == "pot" and t.kind != "pot:ready": continue
				if t.def.get("lies", false) and not pockets.room(t.kind): e.need = "room"      # nothing one could not carry is offered as if one could
			"plant":
				var c := ""; for k: String in t.def.get("grows_", {}): if pockets.count(k): c = k
				if t.kind != "farm_bed" or c == "": continue
				if game.get("making") and game.making.has_method("make"): c = ""
				e.item = c
			"pick": if t.kind == "farm_bed": continue
			"set" when base == "plank_set": if int(t.d.get("up", 1)) > 0: continue
			"lie": if base == "bed_roll" and game.time.part(world.clock) not in ["dusk", "night"]: continue
			_ when int(q.strikes) > 0 and tool_for(q.tool) == -2:
				if q.verb == "dig": continue                     # not worth a word
				e.need = q.tool
		if q.verb == "roast" and o and o[-1].verb == "feed" and world.fuel(t) > 0.35 * float(t.def.fire.most): o.insert(o.size() - 1, e)
		else: o.append(e)
	o.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return not a.has("need") and b.has("need"))
	if t.kind == "house" and o.size() > 1 and o[0].verb == "knock" and not o[1].has("need") and (_knocked.has(t.id) or tool_for("pick") == -1): o.reverse()      # one knocks first; then, or with the pick already in the hand, one looks what it is made of
	return o
var _knocked := {}
const FUEL := ["log", "cone", "muck", "char", "twigs", "thatch", "hide", "cord", "plank", "resin"]
func fuel_for(t: Object) -> String:                              # the poorest thing that burns and that the fire takes
	var takes: Array = t.def.get("fire", {}).get("takes", []); var l := []
	for s: Variant in pockets.slots: if s and (takes.has(s[0]) if takes else float(data.item(s[0]).get("fuel", 0)) >= 9.0 and not data.item(s[0]).has("food")): l.append(s[0])
	for k: String in FUEL: if k in l: return k                # wood first: what something better is made of burns last
	return l[0] if l else ""
func roast() -> String:
	for s: Variant in pockets.slots: if s and data.item(s[0]).has("roast"): return s[0]
	return ""
func _find() -> void:
	target = {}; if defeat.stuck(): target = {"verb": "push", "word": WORDS.push, "icon": "clinker_heap"}; return
	if lies: target = {"verb": "up", "word": "Get up", "icon": "bed_roll"}; return
	if placing: target = {"verb": "build", "word": WORDS.build, "icon": placing.kind}; return
	if doing: target = doing; return
	var best := INF; var fwd := Vector3(sin(yaw), 0, cos(yaw))
	for f: String in game.players:
		if f == game.link.me: continue
		var o: Dictionary = game.players[f]; var l: float = o.p.distance_to(p); if l > 2.4: continue
		var e := {}
		if o.dead and pockets.count("salts"): e = {"f": f, "verb": "wake", "word": WORDS.wake, "icon": "salts", "v": {"time": 3.0}}
		elif o.dead: e = {"f": f, "verb": "lift", "word": WORDS.lift, "icon": "salts", "v": {"time": float(data.defeat.get("down", {}).get("friends", {}).get("lift_bare", {}).get("time", 5)) + float(data.defeat.get("down", {}).get("friends", {}).get("lift_bare", {}).get("longer_each_time_today", 3)) * defeat.lifts(f)}}
		elif not o.dead and o.health < 60.0 and pockets.count("poultice"): e = {"f": f, "verb": "heal", "word": WORDS.heal, "icon": "poultice"}
		if e and l - 1.0 < best: best = l - 1.0; target = e
	var open: Object = game.creatures.asks(p) if game.creatures.has_method("asks") else null      # an arm is held out and waits
	if open and gift() >= 0: target = {"b": open, "verb": "gift", "word": WORDS.gift, "icon": pockets.slots[gift()][0], "v": {"time": 0.35}}; return
	if game.creatures.has_method("offers"): var q: Dictionary = game.creatures.offers(game.link.me, p); if q: best = 0.6; target = {"b": q.b, "verb": q.verb, "word": q.get("word", "Pull"), "icon": q.get("icon", q.b.kind), "v": {"time": float(q.get("time", 1.0))}, "with": true}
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
	if defeat.stuck():
		if inp.pressed("act") or inp.pressed("strike"): defeat.push()
		return
	if inp.pressed("strike"):
		if placing: placing = {}; return
		strike(); return
	if inp.pressed("pack"): throw_pack(); return
	if fight.busy(): return
	if inp.pressed("act") and not tapped:
		if target.is_empty(): _after = {}; return
		begin(target, true)
	elif inp.held("act") and placing.is_empty() and goal == null: var n := _next(); if n: begin(n)
## Which pocket Give takes one piece from: the one touched last; else the first raw thing. Never the last ticket unasked
func gift() -> int:
	if last >= 0 and last < pockets.slots.size() and pockets.slots[last]: return last
	for i in pockets.slots.size(): if pockets.slots[i] and data.item(pockets.slots[i][0]).get("kind", "") == "raw": return i
	for i in pockets.slots.size(): if pockets.slots[i] and (pockets.slots[i][0] != "ticket" or pockets.slots[i][1] > 1): return i
	return -1

# ------------------------------------------------------------------ doing
func begin(e: Dictionary, asked := false) -> void:
	if e.has("need"): if asked: game.need(e); game.sound.play("no")
	if e.has("need"): return
	if e.verb == "up": lies = false; return
	if e.verb == "build": _build(); return
	sits = false; doing = e.duplicate(); doing.on = 0.0; doing.struck = false; doing.go = true; doing.by = asked; if e.has("t"): doing.was = e.t.kind
	_after = {"verb": e.verb, "base": e.t.def.get("base", e.t.kind)} if e.has("t") and e.verb != "enter" else {}; _do(0.0)      # a door is gone through once, however long the thumb stays
func stop() -> void: doing = {}; fig.stop(); goal = null
var _full_at := -99.0
func _full() -> void:                                           # said once, then only the small sound
	if world.clock < _full_at: _full_at = -99.0
	if world.clock - _full_at > 25.0: _full_at = world.clock; game.say(line("full"))
func _show(n: String, secs: float, at: Variant) -> void: var l: Array = game.people.ACTS; var k := n if l.has(n) else "pick"; fig.act(k, secs, at); acts += 1; act_no = l.find(k); act_secs = secs
func _do(dt: float) -> void:
	var t: Object = doing.get("t"); var f: String = doing.get("f", ""); var b: Object = doing.get("b")
	if t and (t.gone or t.kind != doing.was) or f != "" and not game.players.has(f) or b and (b.act == "die" or not game.creatures.all.has(b.id)): stop(); return
	var at: Vector3 = t.p if t else game.players[f].p if f != "" else b.p; var near := reach(t) - 0.25 if t else 1.6 if f != "" else _reach() * 0.9 if not doing.has("with") and doing.verb != "gift" else 1.9
	if doing.go:
		var d := at - p; d.y = 0.0; if d.length() > near: goal = at - d.normalized() * (near - 0.3); doing.wait = doing.get("wait", 0.0) + dt; if doing.wait > 2.5: stop(); return
		if d.length() > near and not (doing.wait > 0.5 and _went < 0.8 and t and d.length() < near + 0.9 and int(doing.get("v", {}).get("strikes", 0)) == 0): return      # something low between us: one leans over it
		goal = null; doing.go = false; v = Vector3.ZERO; face_to(at)
		if b and doing.verb == "hit": stop(); strike(b); return
		var q: Dictionary = doing.get("v", {})
		if int(q.get("strikes", 0)) > 0:
			var i := tool_for(q.tool); if i >= 0: pockets.put_on(i); game.sound.play("open", null, 0.5)
			doing.secs = float(data.hands.strike_every); _show(doing.verb, doing.secs, at); _whoosh()
		else: doing.secs = maxf(0.16, float(q.get("time", 0.4)) * (float(skill("use_time", 1.0)) if doing.verb in ["take", "pick", "open", "wear"] else 1.0)); _show(POSE.get(doing.verb, doing.verb), doing.secs, at)
		if doing.verb == "kneel": snd("rite|open", p, 0.5)
		if t and int(q.get("strikes", 0)) == 0 and doing.verb in ["pick", "take", "pull"]: game.country.shake(t, 0.3, 0.1, 0.7)
	doing.on += dt * (0.06 if fight._hold > 0.0 else 1.0)          # a blow that bites stands still for a moment
	if int(doing.get("v", {}).get("strikes", 0)) > 0:
		if not doing.struck and doing.on >= doing.secs * game.people.HIT: doing.struck = true; _blow(t)
		if doing and doing.on >= doing.secs:
			if not game.input.held("act") and doing.by or t.gone or tool_for(doing.v.tool) == -2: stop(); return
			doing.on = 0.0; doing.struck = false
			if tool_for(doing.v.tool) >= 0: pockets.put_on(tool_for(doing.v.tool))
			_show(doing.verb, doing.secs, at); _whoosh()
	elif doing.on >= doing.secs: var e := doing; stop(); _done(e)
func _whoosh() -> void: if doing.verb in ["chop", "mine"]: snd("swing_axe|swing", null, 0.22)
func _blow(t: Object) -> void:                                   # chop, mine, dig: the same weight as in a fight, and one hears how much is left
	var d: Vector3 = (t.p - p); d.y = 0.0; d = d.normalized(); var verb: String = doing.verb; var s := float(person.get("strong", 1.0)) if verb in ["chop", "mine"] else 1.0; var tall: float = t.def.tall * t.size; var at: Vector3 = p + d * maxf(0.5, p.distance_to(t.p) - float(t.def.solid) * t.size - 0.05) + Vector3.UP * (clampf(tall * 0.3, 0.3, 1.05) if verb != "dig" else 0.1)
	if verb == "chop" and has("clean_cut") and randf() < float(skill("tree_double", 0.0)): s *= 2.0; fx.flash(at, 0.5, "catch"); fx.burst(at, -d, "catch", 6); snd("catch", t.p, 0.4)
	var last_: bool = t.life - s <= 0.01; var near_: bool = t.life - s * 2.0 <= 0.01; var hue: String = {"chop": "wood", "mine": "stone", "dig": "earth"}.get(verb, "leaf")
	snd(verb + ("_last|" + verb if last_ else ""), t.p, 1.3 if last_ else 1.0); game.country.shake(t, d.x, d.z, (1.0 if t.size < 1.3 else 0.7) * (1.5 if last_ else 1.0)); game.country.pop(at, 9 if last_ else 4, {"chop": "e8b878", "mine": "c0b8cc", "dig": "9a7050"}.get(verb, "c0b080"))
	fx.chips(at, -d, hue, 14 if last_ else 7); nudge(d * (0.13 if last_ else 0.05)); game.eye.shake = maxf(game.eye.shake, 0.7 if last_ else 0.3); fight._stop({"chop": 0.05, "mine": 0.06}.get(verb, 0.03) + (0.05 if last_ else 0.0))
	if verb == "chop" and near_ and not last_ and tall > 2.0 and game.sound.NAMES.has("creak"): snd("creak", t.p, 0.6)
	if last_: fx.dust(t.p, 5, 1.1 if tall < 2.0 else 1.5)
	meters.hunger += float(data.day.meters.hunger_work_extra); worn_by("hand", 1.0); game.ask(["hit", t.id, verb, s, d.x, d.z]); if last_: game.event("gives", t.def.get("base", t.kind))
func _broke() -> void: game.sound.play("break"); game.say(line("broke") if line("broke") != "" else "It broke."); game.event("broke")
func _done(e: Dictionary) -> void:
	var t: Object = e.get("t"); var base: String = t.def.get("base", t.kind) if t else ""
	if e.has("with"): game.ask(["with", e.b.id, e.verb]); snd("take", e.b.p); return
	if e.verb == "knock": _knocked[t.id] = true
	if t and e.verb in FOLK and base != "plank_set" and game.folk and game.folk.has_method("did"): game.folk.did(e.verb, t); return
	match e.verb:
		"gift":
			var i := gift(); if i < 0: return
			var s: Variant = pockets.cut(i, 1); if s: game.ask(["gift", e.b.id, s[0]]); game.sound.play("give", p); game.country.fly(s[0], fig.hand(), func() -> Vector3: return e.b.p + Vector3.UP * 1.2)
		"kneel": game.ask(["rite", t.id])
		"lay": game.page("pot", t); game.sound.play("open", t.p)
		"feed": var i: String = e.item; if pockets.count(i) == 0: return
		else: pockets.take(i, 1); game.ask(["feed", t.id, i, float(rule("fuel_gain", 1.0))]); game.sound.play("feed", t.p); game.country.fly(i, fig.hand(), func() -> Vector3: return t.p + Vector3.UP * 0.3)
		"roast": _roast(roast())
		"plant": if e.get("item", "") == "": game.page("bed", t)
		else: var i: String = e.item; if pockets.count(i): pockets.take(i, 1); game.ask(["plant", t.id, i]); game.sound.play("dig", t.p)
		"craft": game.page("make", t)
		"cook": game.page("pot", t)
		"set" when base == "plank_set": game.ask(["do", t.id, "set"]); game.sound.play("build", t.p)
		"open" when t.def.has("holds"): game.page("chest", t); game.sound.play("open", t.p)
		"lie" when base == "bed_roll": lies = true; p = t.p; yaw = t.turn; game.sound.play("page")
		"sit": sits = true; p = t.p; fig.act("sit", 9999.0)
		"lift": game.ask(["wake", e.f, 0])
		"talk": game.page("talk", t)
		"wake": if pockets.count("salts"): pockets.take("salts", 1); game.ask(["wake", e.f, 1]); meters.health = maxf(1.0, meters.health - float(rule("salts_cost_health", 10)))
		"heal": if pockets.count("poultice"): pockets.take("poultice", 1); game.ask(["heal", e.f, 25.0])
		"knock", "look", "fit", "light", "lie", "pull": game.ask(["myst", t.id, e.verb])
		_: game.sound.play("take" if t.def.get("lies", false) else e.verb, t.p); if e.v.has("mind"): meters.mind += float(rule("flower_mind", e.v.mind)) if t.kind == "flower" else float(e.v.mind)
	if e.verb in ["pick", "take", "open", "wear"] and not (t.def.has("holds") and e.verb == "open"): game.ask(["do", t.id, e.verb]); remark(base); if e.verb == "pick": fx.burst(t.p + Vector3.UP * 0.35, Vector3.UP, "leaf", 4); game.country.shake(t, 0.5, 0.2, 0.8); nudge((t.p - p).normalized() * 0.02)
	if t and t.def.get("lies", false) and not pockets.room(t.kind): _full()
func _roast(i: String) -> void:
	if i == "" or pockets.count(i) == 0: return
	var s: Array = pockets.take(i, 1); var r: String = data.item(i).roast; gain([pockets.fresh(r, 1, world.clock)]); game.sound.play("cook"); if s.is_empty(): return

# ------------------------------------------------------------------ blows
func _reach() -> float: return float(fight.arm().reach)
func strike(b: Object = null) -> void:                          # the strike button; or a tap on a beast: there first
	if b and b.p.distance_to(p) - fight._size(b) > _reach() + 0.2: doing = {"b": b, "verb": "hit", "word": WORDS.hit, "icon": b.kind, "go": true, "on": 0.0, "struck": false, "by": true}; return
	if doing: stop()
	fight.strike(b, b != null)
func hurt(harm: float, dx: float, dz: float, by: String) -> void:
	if dead: return
	var stops := 0.0; var w := worn_now()
	if by not in ["hunger", "burning", "hand"]:
		stops = Body.stops(data, w); for k: String in ["head", "body", "hands", "feet"]: if data.item(pockets.on(k)).has("stops"): worn_by(k, harm)
	meters.health -= harm * (1.0 - stops); fig.hurt(dx, dz); game.picture.hurt = 1.0; game.eye.shake = 1.0; game.sound.play("hurt", p); lies = false; sits = false; if doing: stop()
	use_stop(); nudge(Vector3(dx, 0, dz) * 0.2); fx.burst(p + Vector3.UP * 0.9, Vector3(dx, 0.3, dz), "back", 5); defeat.held = {}
	remark("hurt"); if meters.health <= 0.0: die(by)
## The host says a blow falls there, from that place, in that direction; whether it reaches me is for me to say. tell = which of the beast's blows (creatures.json tells)
func bitten(kind: String, harm: float, from: Vector3, id := -1, shove := 10.0, tell := 0, yaw_ := INF) -> void:
	if kind == "nudge":                                           # a friend's wide swing: I am pushed, not hurt
		if not dead: var e := p - from; e.y = 0.0; _push += e.normalized() * 2.2; snd("guard", p, 0.4)
		return
	if kind == "plank":
		if not dead and mercy <= 0.0: meters.health = maxf(1.0, meters.health - harm); fight.stagger(1.2); game.eye.shake = 1.0; _push += Vector3(sin(yaw), 0, cos(yaw)) * -4.0; remark("plank_hit")
		return
	if dead or mercy > 0.0: return
	var k: Dictionary = data.beast(kind); var l: Array = k.get("tells", []); var q: Dictionary = l[clampi(tell, 0, l.size() - 1)] if l else {}; var d := p - from; d.y = 0.0; var far := d.length(); d = d.normalized() if far > 0.01 else Vector3(sin(yaw), 0, cos(yaw))
	var past: bool = far > float(q.get("reach", k.get("reach", 1.5))) + 0.5 or yaw_ != INF and far > 0.6 and Vector3(sin(yaw_), 0, cos(yaw_)).dot(d) < cos(deg_to_rad(float(q.get("arc", 360.0)) * 0.5 + 12.0))
	if past or fight.safe() and str(q.get("step", true)) != "false":
		if fight.stepped < 0.9: game.event("dodged"); game.ask(["open", id]); fight.opened[id] = fight.now; fx.line(p + Vector3.UP * 0.9 - d * 0.3, p + Vector3.UP * 0.9 + d.cross(Vector3.UP) * 0.9, "blade", 0.14, 0.05)
		return
	if fight.swinging(): harm *= float(fight.F().get("swing_takes", 1.3))
	var through: float = fight.guard(harm, from, shove, id, q); if through <= 0.0: return
	_push += d * clampf(shove * 0.1, 0.5, 7.0) * (0.3 if through < 1.0 else 1.0)
	if through < 1.0 and harm * through < 2.0: meters.health -= harm * through; if meters.health <= 0.0: die(kind)
	if through < 1.0 and harm * through < 2.0: return              # what a good guard lets through is no scream
	game.sound.play("bite", p); hurt(harm * through, d.x, d.z, kind)
## Down, not dead (play/defeat.gd)
func pockets_down() -> void: if pockets.worn.pack: throw_pack()
func die(by: String) -> void:
	if dead: return
	if lasts.has("last_off"): meters.health = 1.0; return
	if by not in ["hunger", "hand"] and defeat.stands(): return
	pockets_down(); defeat.fall(by); game.died(by); game.keep_me()
func up(health: float, hunger: float, mind: float) -> void:
	dead = false; down = {}; stop(); dark = -float(data.defeat.get("time", {}).get("mercy", {}).get("dark", 30)); mercy = float(data.defeat.get("time", {}).get("mercy", {}).get("foes", 10)); fight.stun = 0.0; fight.breath = fight.most_breath(); lasts.erase("burning")
	meters.health = minf(health, most("health")); meters.hunger = clampf(hunger, 0.0, most("hunger")); meters.mind = clampf(mind, 0.0, most("mind")); game.sound.play("wake"); game.event("woke"); game.keep_me(); show_act("wake", 1.0)
func wake(x: float, z: float, health: float, hunger: float, mind: float) -> void:
	if not dead: return
	p = game.on_land(x, z); up(health, maxf(meters.hunger, hunger), maxf(meters.mind, mind)); remark("lifted")
func outcome(o: Dictionary, x: float, z: float, gone := 0.0) -> void: defeat.outcome(o, x, z, gone)
func throw_pack() -> void:                                       # off the back, onto the ground, with all that is in it
	var q: Array = pockets.off_pack(); if q.is_empty(): game.sound.play("no"); return
	stop(); game.ask(["pack", pockets._w(q[0]), q[1].map(pockets._w), p.x - sin(yaw) * 0.5, p.z - cos(yaw) * 0.5]); game.sound.play("drop", p); fx.dust(p - Vector3(sin(yaw), 0, cos(yaw)) * 0.5, 5); nudge(Vector3.DOWN * 0.05); counts.pack_lost = true; game.event("pack_off")
func got_pack(s: Array, l: Array) -> void:
	if pockets.worn.pack: throw_pack()
	for r: Array in pockets.on_pack(s, l): _lay(r)
	counts.erase("pack_lost"); game.sound.play("open", p); game.event("pack_on")

# ------------------------------------------------------------------ meters
func _meters(dt: float) -> void:
	var r: Dictionary = data.day.meters; var part: String = game.time.part(world.clock); game.picture.hurt = maxf(0.0, game.picture.hurt - dt * 2.0)
	if dead: return
	meters.hunger += float(r.hunger_per_sec) * float(rule("hunger_rate", 1.0)) * dt * (0.4 if lies else 1.0); if meters.hunger <= 0.0: meters.hunger = 0.0; meters.health += float(r.starving_health_per_sec) * dt; if meters.health <= 0.0: die("hunger"); return
	var q: Dictionary = r.mind_per_sec; var m := 0.0; var full_dark: bool = part == "night" and lit <= 0.0 and not _under()
	if part == "night": m = float(q.dark) * float(rule("dark_mind", 1.0)) if full_dark else float(q.night_by_light) * float(rule("night_mind", 1.0)) * float(skill("night_mind", 1.0))
	else: m = float(q[part])
	for f: String in game.players: if f != game.link.me and game.players[f].p.distance_to(p) < 6.0: m += float(q.ghost_near) if game.players[f].dead else float(q.friend_within_6m); break
	if sits: m += 0.08
	if lies: m += float(rule("bed_mind", 1.0)); meters.health += 0.5 * dt; if part == "day" or part == "dawn" and game.time.into(world.clock) > (4.0 if game.time.day(world.clock) == 1 else 2.0): lies = false; if creases > 0 and _fire(): creases -= 1
	meters.mind += m * dt; game.picture.mind = smoothstep(50.0, 5.0, meters.mind)
	if lasts.has("burning"): meters.health -= 3.0 * dt; if fmod(lasts.burning, 0.25) < dt: fx.burst(p + Vector3.UP * 0.9, Vector3.UP, "ember", 2)
	if lasts.has("burning") and meters.health <= 0.0: die("burning"); return
	if lamp(): pockets.worn.off[2] = maxf(0.1, pockets.worn.off[2] - dt); if pockets.worn.off[2] <= 0.11: game.say("The lamp is out."); snd("torch_out|no", p)
	if oiled_with() == "ember_oil" and not fight.ring: oils[pockets.hand()][1] -= dt * 0.02       # it burns whether one strikes or not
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
	if dead or i >= pockets.slots.size() or pockets.slots[i] == null or fight.stun > 0.0: return
	var k: String = pockets.slots[i][0]; var d: Dictionary = data.item(k); last = i; if using: use_stop(); return
	match word(i):
		"Hold", "Wear":
			fight._off(); pockets.put_on(i); for r: Array in pockets.fit(): _lay(r)
			game.sound.play("open", null, 0.6)
		"Roast": face_to(_fire().p); _show("feed", 0.4, null); _roast(k)
		"Eat": _start(i, 1.1 if d.has("dish") else 0.6, "eat", eat.bind(i))
		"Put down": _start(i, 1.0 * (float(skill("trap_time", 1.0)) if data.thing(d.get("places", "")).has("trap") or k == "snare" else 1.0), "plant", _put_down.bind(i))
		"Use" when d.has("oil"): if data.item(pockets.hand()).has("harm"): _start(i, float(d.get("use_time", 1.2)), "craft", _oil.bind(i))
		else: game.say("There is nothing in my hand to oil."); game.sound.play("no")
		"Use" when d.has("resin_gives"): pass
		"Use" when k == "poultice" and meters.health < most("health") - 1.0: _start(i, float(d.get("use_time", 1.5)), "eat", _heal.bind(i))
		"Use": game.sound.play("no")
		_: if k == "resin" and pockets.on("off") == "hand_lamp": _start(i, 0.8, "craft", _fill.bind(i))
## Something in hand takes its time: one walks slowly meanwhile, a blow, a step or being hit breaks it off and nothing is lost
func _start(i: int, secs: float, pose: String, done_: Callable) -> void:
	secs *= float(skill("use_time", 1.0)) if pose in ["eat", "craft"] else 1.0; if doing: stop()
	using = {"kind": pockets.slots[i][0], "i": i, "on": 0.0, "secs": secs, "done": done_}; _show(pose, secs, null)
func _using(dt: float) -> void:
	if using.is_empty(): return
	var s: Variant = pockets.slots[using.i] if using.i < pockets.slots.size() else null
	if dead or s == null or s[0] != using.kind: using = {}; return
	if int((using.on + dt) * 4.0) != int(using.on * 4.0) and using.on > 0.1 and data.item(using.kind).has("food"): game.country.pop(fig.mouth(), 2, "d8b070")      # crumbs: one sees that he eats
	using.on += dt; if using.on >= using.secs: var f: Callable = using.done; using = {}; f.call()
func use_stop() -> void: if using: using = {}; fig.stop()
func _put_down(i: int) -> void:
	var k: String = pockets.slots[i][0]; var d: Dictionary = data.item(k); var at := p + Vector3(sin(yaw), 0, cos(yaw)) * 1.3
	if not game.host.fits(d.get("places", d.get("plant", "")), at): game.sound.play("no"); return
	var s: Variant = pockets.cut(i, 1); game.ask(["sow", k, at.x, at.z, yaw, s[2], 1 if has("trapwright") else 0]); game.sound.play("dig", at); fx.dust(at, 3, 0.7)
func _oil(i: int) -> void:
	var h: Dictionary = data.item(pockets.hand()); if not h.has("harm"): return
	var k: String = pockets.cut(i, 1)[0]; oils[pockets.hand()] = [k, int(fight.F().get("oil_hits", 15)) * int(h.get("oil_times", 1))]; snd("oil|cook", p); fx.burst(fig.hand(), Vector3.UP, {"ember_oil": "ember", "brine": "brine", "yawn_oil": "yawn"}.get(k, "flesh"), 8); game.event("oiled", k)
func _heal(i: int) -> void: var d: Dictionary = data.item(pockets.cut(i, 1)[0]); meters.health = minf(most("health"), meters.health + float(d.heals)); game.sound.play("wake", null, 0.5); fx.ring(p, 0.8, "leaf", 0.5, 0.12)
func _fill(i: int) -> void: pockets.cut(i, 1); pockets.worn.off[2] = minf(float(data.item("hand_lamp").burn_time), pockets.worn.off[2] + float(data.item("hand_lamp").resin_gives)); snd("oil|feed", p)
func eat(i: int) -> void:
	var s: Variant = pockets.cut(i, 1); if s == null: return
	var d: Dictionary = data.item(s[0]); var g := 1.0 if not d.has("dish") else float(rule("dish_gain", 1.0)); var bad: bool = d.food[1] < 0 or d.food[2] < 0
	meters.hunger += float(d.food[0]) * g; meters.health += float(d.food[1]) * (float(skill("bad_food_health", 1.0)) if d.food[1] < 0 else 1.0); meters.mind += float(d.food[2]) * (float(skill("bad_food_mind", rule("bad_food_mind", 1.0))) if d.food[2] < 0 else 1.0); for k: String in meters: meters[k] = minf(meters[k], most(k))
	_show("eat", 0.3, null); game.sound.play("eat", p); remark(s[0]); game.event("ate", s[0]); if bad and has("iron_belly"): game.event("iron_belly")
	if s[0] == "slop": game.event("ate_slop")
	if meters.health <= 0.0: die(s[0])
func shown(r: Dictionary) -> bool: return not r.has("shows") or known.has("had:" + str(r.shows))      # recipes appear when one has once held what they are about
func can(id: String) -> String: var r: Dictionary = data.recipe(id); return "bench" if r.at != "" and not known.has(id) and not bench_near() else "" if pockets.has(r.needs) else "missing"
func bench_near() -> bool: return world.at(p, 4.0, "bench") != null
func make(id: String) -> bool:
	if game.get("making") and game.making.has_method("make"): return game.making.make(id)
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
func lay_ring() -> void:                                         # the skill: a ring before me that looks for its place, or the one that lies here already
	if dead or lies or not has("lay_ring"): return
	var t: Object = world.at(p, 3.2, "ring_laid"); if t: stop(); game.page("pot", t); return
	if placing.get("kind", "") == "ring_laid": placing = {}; return
	stop(); placing = {"kind": "ring_laid", "recipe": "", "p": p + Vector3(sin(yaw), 0, cos(yaw)) * 1.8, "turn": game.eye.yaw, "ok": false}
func _build() -> void:
	if not placing.ok: game.sound.play("no"); return
	if placing.recipe != "":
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
