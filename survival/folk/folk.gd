extends Node
## Eaves and the four who live there: figures with hours, talks out of data/folk.json, barks, shop, lessons, the sentence that is given away, errands. Rites: folk/rites.gd (folk.rites). How they look and move: folk/figures.gd. What stands over heads: folk/words.gd.
## Everybody runs his own talk (an answer within the frame); others near by see the line over the speaker. What the world must remember are facts, written by the host (heard).
##   setup(game)  tick(dt)  think(dt) host  heard(who, ask) host  seen(word, args)  lights()      home(who) -> bool is he there now      where() -> Vector3 the one I talk with      did(verb, thing) -> bool: "pull" a hat, "set" the soup down
##   open(thing) -> bool a talk begins    next() the next line    close()    go(node)    now {"name" "who" "say" [speaker, line] "more" "choices" [[text, ok, callable, hint], ...] "at"  and at the table "shop" {...}}    buy(item) sell(item, n) ransom(i) -> bool
##   is_(word) -> bool a word of "if"     do_(word) a word of "does"     state(errand) "none" "running" "done" "failed"     camp_cold() no fire on the height these two dusks     heads() mute   see words.gd
##   facts: f:<word>  e:<errand>  owes:<token>   and the host's own: spoke_day  shut:<who> [day he is back, how often]  sworn:<token> [who, folk, key]  shop {day spent sold bought most}  table [stacks]  soup [day, token]  cold_until  gate [day, ids]  hat_back day  lent
## Asks: ["folk", "met"|"buy"|"sell"|"ransom"|"soup"|"spilt"|"struck"|"tug"|"sworn"|"sorry"|"free"|"paid"|"errand", ...]
const Figures := preload("res://folk/figures.gd")
const Words := preload("res://folk/words.gd")
const Rites := preload("res://folk/rites.gd")
const WHO := ["captain", "sevens", "hush", "mark"]
var game: Node
var now := {}
var at: Object = null
var mute := false
var figs: RefCounted = Figures.new()
var words: RefCounted = Words.new()
var rites: RefCounted = Rites.new()
var stand := {}                                                 # who -> [Vector3, yaw] under his eaves, when somebody has been near enough to know
var ring: Dictionary: get = _ring
var _who := ""
var _say: Array = []
var _node := {}
var _name := ""
var _shop := ""                                                 # "" "goods" "resold"
var _line: Array = []
var _half := 0                                                  # whose "a pleasure" comes next
var _pend := {}                                                 # what I have just bought, until the fact comes
var _slow := 0.0
var _home := {}
var _world: RefCounted
var _did := [null, "", 0]
var _swung := false
var _bowl: Node = null
var bodies := {}                                                # who -> a thing that only world.near() knows
var _walk := {}                                                 # going round to the front of somebody
var _soup := {"hand": false, "blows": 0, "steps": 0, "health": 0.0, "said": ""}
var _places: Array = []                                         # nodes of the five places round the lamp post
# the host's own
var _half_sec := 0.0
var _bark := 6.0
var _row := 0
var _tug := 0.0
var _near := 0.0
var _long := 0.0
var _kept := {}                                                 # who has stood in the square this evening

func F() -> Dictionary: return game.data.folk
func setup(g: Node) -> void:
	game = g; close(); stand.clear(); bodies.clear(); _home.clear(); _pend.clear(); _slow = 0.0; _tug = 0.0; _near = 0.0; _long = 0.0; _kept.clear(); _row = 0
	var pic: Node = g.picture if g.people.pic else null; figs.setup(pic); words.setup(pic.hud if pic else null, g); rites.setup(g, pic)
	for o: RefCounted in figs.all.values(): o.up = 0.0; o.want = 0.0; o.p = Vector3.ZERO; o.lose(false)
	if "Looks" in g.country: g.country.Looks._l["hat_down"] = []      # the hats are the figures' own
	if _world != g.world: _world = g.world; _world.learnt.connect(_learnt)
	var gave: Variant = g.world.fact("sworn:" + g.keep.token()); if gave is Array and gave.size() == 3: _forget(gave[2])
	var d: Dictionary = g.data.thing("hat_down"); for v: Dictionary in d["do"]: v.word = "Pull"
	if "_centres" in g.country and g.country.places.has("eaves"): var c: Vector3 = g.country.places.eaves[0]; g.country._centres.append([c.x, c.z, 2.95])
	_stand(); if "_centres" in g.country: for w: String in stand: var f: Vector3 = stand[w][0]; var y: float = stand[w][1]; for k: float in [0.2, 1.7]: g.country._centres.append([f.x + sin(y) * k, f.z + cos(y) * k, 1.65])      # no high grass where one stands and talks (only the undergrowth reads this now)
func warm(pic: Node) -> Array: return rites.warm(pic)
func lights() -> Array: return rites.lights()
func heads() -> Array: return words.heads()
func fact(k: String, or_: Variant = null) -> Variant: return game.world.fact(k, or_)
func day() -> int: return game.time.day(game.world.clock)
func part() -> String: return game.time.part(game.world.clock)
func token() -> String: return game.keep.token()

# ------------------------------------------------------------------ hours
func gone_mark() -> bool: return fact("f:hat_lost") != null and day() < int(fact("hat_back", 999999))
func home(who: String) -> bool:
	if day() < int(F().eaves.get("wakes_on_day", 2)) or part() == "night": return false
	var s: Variant = fact("shut:" + who); if s is Array and s and day() < int(s[0]): return false
	return not (who == "mark" and gone_mark())
func camp_cold() -> bool: return day() < int(fact("cold_until", 0))
func _stand() -> void:                                          # the roofs say where; the folk stand under the front of them
	if stand.size() == 4 or not game.country.places.has("eaves"): return
	var c: Vector3 = game.country.places.eaves[0]
	for w: String in WHO:
		if stand.has(w): continue
		var t: Object = game.world.at(c, 16.0, "roof_" + w); if t == null: continue
		var d: Vector3 = c - t.p; d.y = 0.0; d = d.normalized(); var far: float = {"captain": 3.45, "sevens": 2.95, "hush": 2.95, "mark": 2.45}[w]; var p: Vector3 = game.on_land(t.p.x + d.x * far, t.p.z + d.z * far); stand[w] = [p, atan2(d.x, d.z)]; var o: RefCounted = figs.all[w]; o.place(p, atan2(d.x, d.z)); o.yaw = o.home; o.up = 1.0 if home(w) else 0.0; _body(w, t)
	if stand.size() == 4 and figs.pic and _places.is_empty():
		var b := PackedFloat32Array(); var M := Figures.M
		for i in 5: var a := i * TAU / 5.0 + 0.3; var q: Vector3 = game.on_land(c.x + sin(a) * 2.1, c.z + cos(a) * 2.1); b.append_array(M.one(Transform3D(Basis(Vector3.UP, a), q - Vector3(0, 0.02, 0)), Color.WHITE if i < 4 else Color(1.18, 1.12, 1.05), Color(i * 0.2, 0, 0, 0)))
		_places.append(figs.pic.put(M.get_("folk/mesh/place"), b, "thing", true, M.get_("folk/mesh/place", 1)))
		_bowl = figs.pic.put(M.get_("folk/mesh/bowl"), PackedFloat32Array(), "thing", true, M.get_("folk/mesh/bowl", 1)); figs.pic.show_(_bowl, false); _places.append(_bowl)
	elif _places: var b := PackedFloat32Array(); for i in 5: var a := i * TAU / 5.0 + 0.3; var q: Vector3 = game.on_land(c.x + sin(a) * 2.1, c.z + cos(a) * 2.1); b.append_array(Figures.M.one(Transform3D(Basis(Vector3.UP, a), q - Vector3(0, 0.02, 0)), Color.WHITE, Color(i * 0.2, 0, 0, 0))); figs.pic.set_buf(_places[0], b)
## Whom one talks to stands before the roof, not in its middle: a body of his own on every machine, known to world.near() alone (it is in no log and is never sent)
## The morning after the soup was eaten and ever since: a washed bowl at Hush's step, with a bit of red in it
func _bowl_back() -> bool:
	var d: Variant = fact("f:soup_eaten"); if d == null or day() <= int(d) or not stand.has("hush"): return false
	var s: Array = stand.hush; var q: Vector3 = s[0] + Vector3(0.95, 0, 0.35).rotated(Vector3.UP, s[1]); figs.pic.set_buf(_bowl, Figures.M.one(Transform3D(Basis(Vector3.UP, s[1]), game.on_land(q.x, q.z)), Color.WHITE)); return true
func _body(w: String, roof: Object) -> void:
	var b: Object = roof.get_script().new(); b.id = roof.id; b.chunk = roof.chunk; b.kind = roof.kind; b.turn = roof.turn; b.p = stand[w][0]; b.size = 1.0; b.def = roof.def.duplicate(true); b.def.solid = 0.34 if w != "sevens" else 0.5; b.def.tall = 1.9; b.def.talk_ = roof.def["do"].duplicate(true); bodies[w] = b; game.world._enter(b)
	if w == "sevens": var c: Object = b.get_script().new(); c.id = roof.id; c.chunk = roof.chunk; c.kind = roof.kind; c.p = stand[w][0] + Vector3(sin(stand[w][1]), 0, cos(stand[w][1])) * 0.95; c.size = 1.0; c.def = b.def.duplicate(true); c.def.solid = 0.75; c.def.tall = 1.0; bodies.table = c; game.world._enter(c)
func _here(w: String) -> void:
	for k: String in [w, "table"] if w == "sevens" else [w]:
		if not bodies.has(k): continue
		var on: bool = home(w); var d: Dictionary = bodies[k].def; if on == d["do"].is_empty(): d["do"] = bodies[k].def.talk_.duplicate() if on else []; if k != "table": d.solid = (0.34 if w != "sevens" else 0.5) if on else 0.0
func where() -> Vector3: return stand[_who][0] + Vector3.UP * (1.0 if _who == "captain" else 0.3) if stand.has(_who) else at.p if at else game.me.p

func tick(dt: float) -> void:
	_slow -= dt; var me: RefCounted = game.me
	if _slow < 0.0:
		_slow = 0.5; var c: Vector3 = game.country.places.eaves[0] if game.country.places.has("eaves") else Vector3.ZERO; if me.p.distance_to(c) < 75.0: _stand()
		for n: Node in _places: figs.pic.show_(n, me.p.distance_to(c) < 50.0 and (n != _bowl or _bowl_back()))
		for w: String in WHO: _hours(w); _here(w)
	for w: String in stand: _gaze(w, dt)
	figs.tick(dt, game.eye.at); words.tick(dt); rites.tick(dt); _carry(dt); _struck(); _walks(dt)
	if game.args.has("close") and stand.has(game.args.close): var s: Array = stand[game.args.close]; game.eye._y = s[1] + float(game.args.get("side", "0.45")); game.eye.show_(s[0] + Vector3.UP * 1.05, 1.0, float(game.args.get("m", "5")), 14.0)      # tools: close=hush side=0.4 m=5
	if at and me.v.length() < 0.2 and me.doing.is_empty(): me.face_to(where())
	if at and (at.gone or where().distance_to(me.p) > 5.5 or me.dead or not home(_who)): close()
func _hours(w: String) -> void:
	var o: RefCounted = figs.all[w]; var h := home(w); var first := not _home.has(w); o.lose(w == "mark" and gone_mark())
	if first: o.want = 1.0 if h else 0.0; o.up = o.want
	elif h != _home[w]:
		var wait := WHO.find(w) * 0.7 + 0.2; game.later(wait, func() -> void: o.want = 1.0 if h else 0.0; if stand.has(w): game.sound.play("hat_up" if h else "hat_down", o.p))
	_home[w] = h; if w == "sevens": o.cups = 5 if fact("f:cup_harold") != null or fact("f:cup_irene") != null else 4
	if w == "hush": o.like = 1.0 if fact("f:soup_eaten") != null or me_sworn("smallhours") else 0.45 if fact("f:met_hush") != null else 0.15
func me_sworn(path: String) -> bool: return game.me.paths.has(path)
func _gaze(w: String, _dt: float) -> void:
	var o: RefCounted = figs.all[w]; if at and _who == w: o.look(game.me.p); return
	var n: Array = game.nearest(o.p); var c: Vector3 = game.country.places.eaves[0]; o.look(n[1] if n and n[1].distance_to(o.p) < 7.0 else c if part() == "dusk" else null)
	if w == "mark" and n.is_empty() == false and n[1].distance_to(o.p) >= 7.0 and part() != "dusk": o.look(o.p + Vector3(sin(o.home + 0.5 * sin(o.t * 0.21)), 0, cos(o.home + 0.5 * sin(o.t * 0.21))) * 4.0)

# ------------------------------------------------------------------ the talk
func open(t: Object) -> bool:
	_who = t.def.get("folk", ""); var f: Dictionary = F().get("talk", {}).get(_who, {}); if f.is_empty(): return false
	_stand(); if not home(_who): game.say(_nobody()); return false
	if not _before(t): return false
	at = t; _shop = ""; words.drop(_who); game.ask(["folk", "met", _who])
	for g: Array in f.greet:
		if g[0] != "" and not is_(g[0]): continue
		var k: String = "once:" + _who + g[1]; if g.size() > 2 and g[2] == "once" and game.me.counts.has(k): continue
		if g.size() > 2: game.me.counts[k] = 1
		go(g[1], g[1] in ["hello", "sworn"] and not game.me.counts.has("knows:" + _who)); game.me.remark(_who); return true
	at = null; return false
## One talks to a front, not to a roof: who comes from behind is walked round first, then it opens by itself
func _before(t: Object) -> bool:
	if not stand.has(_who) or _walk.get("tried", false): _walk = {}; return true
	var f: Vector3 = stand[_who][0]; var y: float = stand[_who][1]; var d: Vector3 = game.me.p - f; d.y = 0.0; var far := 2.6 if _who == "sevens" else 2.1; var on := Vector3(sin(y), 0, cos(y))
	if d.length() < far + 0.9 and d.length() > far - 0.3 and d.normalized().dot(on) > 0.72: return true
	var q := f + on * far + on.rotated(Vector3.UP, PI / 2) * (0.35 if d.dot(on.rotated(Vector3.UP, PI / 2)) > 0.0 else -0.35); _walk = {"t": t, "q": q, "secs": 0.0}; game.me.goal = game.on_land(q.x, q.z); return false
func _walks(dt: float) -> void:
	if _walk.is_empty() or _walk.has("tried"): return
	_walk.secs += dt; var d: Vector3 = _walk.q - game.me.p; d.y = 0.0
	if d.length() > 0.45 and _walk.secs < 2.5:
		if game.me.goal == null and _walk.secs > 0.1: _walk = {}      # he went somewhere else
		return
	var t: Object = _walk.t; _walk = {"tried": true}; game.me.goal = null; game.page("talk", t); _walk = {}; if at: game.me.face_to(where())
func _nobody() -> String:
	if _who == "mark" and gone_mark(): return "No hat. Only a ring in the grass where it used to be."
	return "Nobody. Only a hat on the ground." if part() == "night" or day() < 2 else "The roof is shut. Something under it is drying."
func close() -> void:
	if at and _node.get("say", []) and is_("fact:struck_" + _who): game.ask(["folk", "sorry", _who])
	now = {}; _say = []; at = null; _shop = ""; _node = {}
func go(n: String, knows := false) -> void:
	_node = F().talk[_who].nodes.get(n, {}); if _node.is_empty(): close(); return
	for d: String in _node.get("does", []): do_(d)
	_shop = ""; _say = _node.get("say", []).duplicate()
	if knows: game.me.counts["knows:" + _who] = 1; var l: String = F().knows[_who].get(game.me.who, ""); if l != "": _say = [_cut(l)]      # once: he has heard of this one
	next()
func _cut(l: String) -> Array: return [l[0], l.substr(3)] if l.length() > 3 and l[1] == ":" else [_who, l]      # "h: ..." is Harold
func next() -> void:
	if _say.is_empty(): return
	var s: Array = _say.pop_front(); s = [s[0], str(s[1]).replace("{when}", "This evening" if gate_day() <= day() and part() != "night" else "Tomorrow evening")]; _voice(s)
	var n: Dictionary = F().people[_who]; _name = n.get("speakers", {}).get(s[0], n.name); now = {"name": _name, "who": _who, "say": s, "more": not _say.is_empty(), "choices": [], "at": figs.head(_who)}; if _say.is_empty(): _choices()
func _voice(s: Array) -> void:
	figs.all[_who].say(0.7 + s[1].length() * 0.045, s[0]); game.sound.play("say_" + _who, where()); if not game.link.peers.is_empty(): game.link.tell("m", ["folk", _who, s[0], s[1]])      # who stands by sees it too
func _choices() -> void:
	if _shop != "": _goods(); return
	var l: Array = now.choices
	for c: Dictionary in _node.get("choices", []):
		if not c.get("if", []).all(func(w: String) -> bool: return is_(w)): continue
		if c.has("teach"): _lesson(c.teach); continue
		if c.get("does", []).any(func(d: String) -> bool: return d.begins_with("swear:")): _word(c); continue
		var dear: bool = c.get("does", []).any(func(d: String) -> bool: return d.begins_with("take:") and not is_("has:" + d.trim_prefix("take:")))
		l.append([c.text, not dear, _pick.bind(c), ""])
	if l.is_empty(): l.append(["Good day.", true, close, ""])
func _pick(c: Dictionary) -> void:
	var out := false
	for d: String in c.get("does", []):
		if d == "close": out = true
		elif d == "give:soup_tin":
			if not _tin(): return                                # no hand free: he says so and the talk stays
		else: do_(d)
	if out: close()
	elif _shop != "": _goods()
	elif c.has("to"): go(c.to)
	else: close()
## A lesson: gone when known; pale when it cannot be paid or the deed is missing, then with the deed under it
func price_of(id: String) -> int:
	var s: Dictionary = game.data.skills.skills.get(id, {}); var p := float(s.get("price", 0)); var l: Dictionary = game.me.person.get("leaning", {})
	if s.get("path", "") == "longgrass" and fact("f:mark_free") != null: return 0
	if l.get("path", "") == s.get("path", "-"): p = ceilf(p * float(l.get("price", 1.0)))
	if p > 0.0 and s.get("path", "") == "smallhours" and fact("f:soup_cold") != null: p += 2.0
	return int(p)
func deed_done(s: Dictionary) -> bool:
	var d: Dictionary = s.get("deed", {}); if d.is_empty(): return true
	if int(game.me.counts.get(d.id, 0)) >= int(d.get("count", 1)): return true
	for k: String in d.get("or", {}): if int(game.me.counts.get(k, 0)) >= int(d["or"][k]): return true
	return false
func _lesson(id: String) -> void:
	var s: Dictionary = game.data.skills.skills.get(id, {}); if s.is_empty() or s.get("later", false) or game.me.skills.has(id): return
	var price := price_of(id); var did_: bool = deed_done(s); var ok: bool = game.me.tags() >= price and (not s.get("word", false) or game.me.paths.has(s.path)) and did_ and not is_("owes")
	now.choices.append([s.name + ("   %d" % price if price else ""), ok, _teach.bind(id, price), s.deed.line if s.has("deed") and not did_ else s.get("line", "")])
func _teach(id: String, price: int) -> void:
	if game.me.skills.has(id) or not game.me.pay(price): return
	if price == 0 and fact("f:mark_free") != null and game.data.skills.skills[id].path == "longgrass": game.ask(["folk", "free"])
	game.me.learn(id); game.sound.play("learn"); _say = [[_who, game.data.skills.skills[id].get("say", "")]]; next()
## The word that is given: one of three of his own sentences. From then on the teacher has it
func _word(c: Dictionary) -> void:
	var says: Dictionary = game.me.person.get("says", {})
	for k: String in game.me.person.get("words", []):
		var l: Array = says.get(k, []); if l.is_empty(): continue
		now.choices.append(["\"" + str(l[0]) + "\"", true, _give.bind(c, k, str(l[0])), ""])
func _give(c: Dictionary, key: String, _text: String) -> void:
	for d: String in c.does: if d.begins_with("swear:"): game.me.swear(d.trim_prefix("swear:"))
	game.ask(["folk", "sworn", _who, game.me.who, key]); _forget(key); game.later(3.0, func() -> void: game.me.remark("sworn")); go(c.get("to", ""))
func _forget(key: String) -> void:
	var p: Dictionary = game.me.person.duplicate(); p.says = p.get("says", {}).duplicate(); p.says[key] = []; game.me.person = p

# ------------------------------------------------------------------ the table of the Sevens. One thing of each a day, 20 tags a day and 8 for each more of us
func _today() -> Dictionary:                                    # their book of today, whoever has written in it last
	var s: Variant = fact("shop"); var d := day(); if s is Dictionary and int(s.get("day", 0)) == d: return s
	var most := ""; if s is Dictionary and int(s.get("day", 0)) == d - 1: var n := 0; for k: String in s.get("bought", {}): if int(s.bought[k]) > n: n = int(s.bought[k]); most = k
	return {"day": d, "spent": 0, "sold": {}, "bought": {}, "most": most}
func asks_for() -> String: var l: Array = F().shop.asks.of; return l[absi(hash([game.world.seed_, day()])) % l.size()]
func purse() -> int: var l: Array = F().shop.purse; return maxi(0, int(l[clampi(game.players.size() - 1, 0, l.size() - 1)]) - int(_today().spent))
func price(item: String) -> int:
	for g: Array in F().shop.sells: if g[0] == item:
		var off := 0.0; var on := 0.0; var t: Dictionary = game.me.person.get("leaning", {}).get("trade", {}); off += float(t.get("sells", 0)); if game.me.pockets.on("head") == "good_hat": off -= 1.0
		for q: Array in [["f:cup_harold", "h"], ["f:cup_irene", "i"]]: if fact(q[0]) != null: if g[2] == q[1]: off -= 1.0
		else: on += 1.0
		if is_("owes"): on += 1.0
		return maxi(2, int(g[1]) + int(maxf(off, -2.0)) + int(on))
	return 0
func pays(item: String) -> float:                               # for one piece
	var b: Dictionary = F().shop.buys; if not b.has(item): return 0.0
	var p := float(b[item]) * float(game.me.person.get("leaning", {}).get("trade", {}).get("buys", 1.0)); if asks_for() == item: p *= 2.0
	if _today().most == item: p *= 0.5
	var own := price(item); return minf(p, own - 1.0) if own else p
func left(item: String) -> int: return 0 if _today().sold.has(item) or _pend.get(item, 0) == day() else 1
func _goods() -> void:
	var l := []; var b := []; var p: RefCounted = game.me.pockets; var mine := []
	if _shop == "resold": for i in table().size(): mine.append(table()[i] + [cost(i)])
	else:
		for g: Array in F().shop.sells: l.append([g[0], price(g[0]), left(g[0]), g[2]])
		for k: String in F().shop.buys: b.append([k, pays(k), p.count(k)])
	now.shop = {"sells": l, "buys": b, "purse": purse(), "asks": asks_for(), "mine": mine, "line": _line if _line else now.say}
	# the same as plain answers, for a page that knows no table yet
	now.choices = []
	for i in mine.size(): now.choices.append(["%s   %d" % [game.data.name(mine[i][0]), mine[i][4]], game.me.tags() >= mine[i][4], ransom.bind(i), ""])
	if not mine:
		for g: Array in l: if now.choices.size() < 7 and g[2] > 0: now.choices.append(["%s   %d" % [game.data.name(g[0]), g[1]], game.me.tags() >= g[1], buy.bind(g[0]), ""])
	now.choices.append(["Good evening.", true, close, ""])
func _said(s: Array) -> void: _line = s; now.say = s; now.name = F().people.sevens.speakers.get(s[0], now.name); _voice(s); _goods()
func _pleasure() -> Array: var l: Array = F().shop.sold; _half += 1; return l[_half % l.size()]
func buy(item: String) -> bool:
	var p := price(item); if p <= 0 or left(item) <= 0 or game.me.tags() < p: game.sound.play("no"); return false
	if not game.me.pockets.room(item): _said(["i", "Put something down first, dear. We can wait. We do nothing else."]); return false
	game.me.pay(p); _pend[item] = day(); game.ask(["folk", "buy", item, p]); game.sound.play("coins"); _said(_pleasure()); return true
func sell(item: String, n := 1) -> bool:
	if F().shop.refuses.has(item): _said(F().shop.refusal); return false
	if item == "ticket": _said(["h", "No. Hold on to that. ...Lovely evening."]); return false
	var u := pays(item); n = mini(n, game.me.pockets.count(item)); var get_ := int(floorf(u * n + 0.001)); if u <= 0.0 or n <= 0: game.sound.play("no"); return false
	if get_ <= 0: _said(["i", "Bring some more of them, dear. We cannot break a tag."]); return false
	if purse() <= 0: _said(["h", "That is all the brass for today. Ask Irene. No, do not ask Irene."]); return false
	get_ = mini(get_, purse()); n = mini(n, ceili(get_ / u - 0.001)); var l: Array = game.me.pockets.take(item, n); game.ask(["folk", "sell", item, get_, l.map(game.me.pockets._w)]); game.sound.play("coins"); _said(_pleasure()); return true
## What the Filch has sold them of ours (defeat "resold"): four tenths of its price, 12 for the lot at most, half of that for who asks nicely
func table() -> Array: return fact("table", []).map(func(s: Variant) -> Array: return [game.data.kind(s[0]), s[1], s[2], s[3]] if s is Array and s.size() == 4 else ["muck", 1, 0.0, 0.0])
func worth(k: String, n: int) -> float:
	for g: Array in F().shop.sells: if g[0] == k: return float(g[1]) * n
	var i: Dictionary = game.data.item(k); return (float(F().shop.buys[k]) if F().shop.buys.has(k) else 6.0 if i.get("slot", "") != "" else 0.5) * n
func cost(i: int) -> int:
	var l := table(); var sum := 0.0; for s: Array in l: sum += maxf(1.0, worth(s[0], s[1]) * 0.4)
	return maxi(1, int(floorf(maxf(1.0, worth(l[i][0], l[i][1]) * 0.4) * minf(1.0, 12.0 / maxf(sum, 0.1)) * (0.5 if fact("f:resold_half") != null else 1.0))))
func ransom(i: int) -> bool:
	var l := table(); if i >= l.size() or game.me.tags() < cost(i): game.sound.play("no"); return false
	if not game.me.pockets.room(l[i][0]): _said(["i", "Your arms are full, dear. It will still be here."]); return false
	var c := cost(i); game.me.pay(c); game.sound.play("coins"); game.ask(["folk", "ransom", i, fact("table", [])[i], c]); _said(["h", "Sold. Again."] if l.size() > 1 else ["i", "There. That was all of it. Mind the birds."]); return true

# ------------------------------------------------------------------ words of the data
func state(e: String) -> String: return str(fact("e:" + e, "none"))
func is_(w: String) -> bool:
	if w == "noword": return game.me.paths.is_empty()
	if w == "owes": return fact("owes:" + token()) != null
	if w.begins_with("day>="): return day() >= int(w.substr(5))
	if w.begins_with("tags>="): return game.me.tags() >= int(w.substr(6))
	var q := w.split(":"); if q.size() < 2: return false
	match q[0]:
		"fact": return fact("f:" + q[1]) != null
		"nofact": return fact("f:" + q[1]) == null
		"has": return game.me.pockets.count(q[1]) >= (int(q[2]) if q.size() > 2 else 1)
		"skill": return game.me.skills.has(q[1])
		"noskill": return not game.me.skills.has(q[1])
		"word": return game.me.paths.has(q[1])
		"errand": return state(q[1]) == (q[2] if q.size() > 2 else "running")
		"who": return game.me.who == q[1]
		"near": return game.me.person.get("leaning", {}).get("path", "") == q[1]
		"hour": return part() == q[1]
	return false
func do_(w: String) -> void:
	var q := w.split(":"); var n := int(q[2]) if q.size() > 2 and q[2].is_valid_int() else 1
	match q[0]:
		"teach": game.me.learn(q[1])
		"swear": game.me.swear(q[1])
		"fact": game.ask(["folk", "fact", q[1]])
		"errand": game.ask(["folk", "errand", q[1], q[2] if q.size() > 2 else "running"]); if q.size() > 2: game.me.remark("errand_done")
		"take": game.me.pockets.take(q[1], n)
		"give": game.me.gain([game.me.pockets.fresh(q[1], n, game.world.clock)])
		"shop": _shop = "resold" if q.size() > 1 else "goods"; _line = []
		"pay": if game.me.pay(4): game.ask(["folk", "paid"])

# ------------------------------------------------------------------ hot soup, in both hands
const HOT := 75.0
func _tin() -> bool:
	var p: RefCounted = game.me.pockets; var n := 0; for w: String in ["hand", "off"]: if p.worn[w]: n += 1
	if p.slots.count(null) < n: game.say("My hands are full."); return false
	for w: String in ["hand", "off"]: if p.worn[w]: p.add(p.take_off(w))
	p.worn.hand = ["soup_tin", 1, game.world.clock + HOT, 0.0]; p.changed += 1; _soup = {"hand": true, "blows": 0, "steps": 0, "health": game.me.meters.health, "said": ""}; game.me.remark("soup_tin"); return true
func warm_left() -> float: return float(game.me.pockets.worn.hand[2]) - game.world.clock if game.me.pockets.hand() == "soup_tin" else 0.0
func _carry(dt: float) -> void:
	var me: RefCounted = game.me; var p: RefCounted = me.pockets; var has: bool = p.hand() == "soup_tin"
	if not has:
		var i := -1; for k in p.slots.size(): if p.slots[k] and p.slots[k][0] == "soup_tin": i = k
		if i >= 0 and not _soup.hand: p.put_on(i); _soup.hand = true; _soup.blows = 0; _soup.steps = 0; _soup.health = me.meters.health; return
		if i >= 0: me._lay(p.cut(i))                             # something else in the hand: it is set down, not pocketed
		if _soup.hand: _soup.hand = false; _offer(false)
		return
	_soup.hand = true; var w: float = warm_left(); var fire := false
	for t: Object in game.world.lights(): if t.p.distance_to(me.p) < 3.0 and float(t.def.light.get("warm", 0)) > 0.0 and game.world.fuel(t) > 0.0: fire = true
	if fire and w < HOT - 4.0: p.worn.hand[2] = game.world.clock + HOT; if w < 40.0: words.add("me", func() -> Vector3: return game.me.p + Vector3.UP * 2.2, "Hot again.")
	if w > 20.0 and w < 21.0 and _soup.said != "cool": _soup.said = "cool"; game.say("It is getting cold. Any fire would do.")
	if w < 0.0 and _soup.said != "cold": _soup.said = "cold"; game.say("Cold. Any fire warms it again.")
	if w > 40.0: _soup.said = ""
	if me.meters.health < _soup.health - 3.0: _soup.blows += 1; if _soup.blows < 2: game.say("It slopped. Once more and it is gone.")
	_soup.health = me.meters.health
	if me.fight.stepped < dt * 1.5 and _soup.get("hop", 9.0) > 0.3: _soup.steps += 1; _soup.hop = 0.0; if _soup.steps < 2: game.say("It slopped. Once more and it is gone.")
	_soup.hop = float(_soup.get("hop", 9.0)) + dt
	if _soup.blows + _soup.steps >= 2 or me.dead: p.worn.hand = null; p.changed += 1; _soup.hand = false; _offer(false); game.country.pop(me.p + Vector3.UP * 0.6, 8, "e2703a"); game.sound.play("splash"); game.ask(["folk", "spilt"]); if not me.dead: game.say("The soup is on the grass. All of it. Ask her again, today."); return
	_offer(part() == "dusk" and w > 0.0 and state("soup") == "running" and not camp_cold())
func _offer(on: bool) -> void:                                   # the big button at the strange fire: only for who stands there with hot soup
	var d: Dictionary = game.data.thing("late_camp"); var l: Array = d.get("do", []); var has: bool = not l.is_empty() and l[0].verb == "set"; if on == has: return
	for k: String in ["late_camp", "late_camp:lit", "late_camp:emptied"]:
		var e: Dictionary = game.data.thing(k); if e.get("name", "") == "": continue
		if on: e["do"].push_front({"verb": "set", "word": "Set down", "tool": "", "time": 1.0, "strikes": 0, "gives": [], "left": "="})
		elif e["do"] and e["do"][0].verb == "set": e["do"].pop_front()

# ------------------------------------------------------------------ what hands do here
func did(verb: String, t: Object) -> bool:
	if t == null or _did[0] == t and _did[1] == verb and Time.get_ticks_msec() - _did[2] < 600: return t != null
	var mine: bool = verb == "pull" and t.kind == "hat_down" or verb == "set" and t.def.get("base", "") == "late_camp"
	if not mine: return game.ruin.did(verb, t) if game.ruin else false
	_did = [t, verb, Time.get_ticks_msec()]
	if verb == "pull": game.ask(["folk", "tug", t.d.get("w", "mark")]); figs.all[t.d.get("w", "mark")].tug(); game.sound.play("no", t.p); game.me.remark("hat_down")
	else:
		if warm_left() <= 0.0: game.say("Cold. That would be an insult."); return true
		game.me.pockets.worn.hand = null; game.me.pockets.changed += 1; _soup.hand = false; _offer(false); game.ask(["folk", "soup"]); game.sound.play("drop", t.p); game.me.remark("errand_done")
	return true
func _struck() -> void:                                         # a swing that means one of them
	var me: RefCounted = game.me; var s: bool = me.fight.swinging(); if s == _swung: return
	_swung = s; if not s or game.creatures.near(me.p, 3.5): return
	for w: String in stand:
		if not home(w): continue
		var d: Vector3 = stand[w][0] - me.p; d.y = 0.0; if d.length() < 2.3 and d.normalized().dot(Vector3(sin(me.yaw), 0, cos(me.yaw))) > 0.55:
			game.later(0.22, func() -> void: if home(w): figs.all[w].hit(d.normalized().x, d.normalized().z); game.sound.play("splash", stand[w][0]); game.ask(["folk", "struck", w, d.normalized().x, d.normalized().z])); return

# ------------------------------------------------------------------ what everybody sees and hears
func seen(word: String, a: Array) -> void:
	if rites.seen(word, a) or a.size() < 1: return
	var w := str(a[0])
	match word:
		"folk", "bark":
			if not stand.has(w) or a.size() < 3 or at and _who == w or not home(w): return
			figs.all[w].say(0.7 + str(a[2]).length() * 0.045, str(a[1])); game.sound.play("say_" + w, stand[w][0], 0.7); words.add(w, figs.head.bind(w), str(a[2]), 15.0)
		"tug": if figs.all.has(w): figs.all[w].tug()
		"fallen": if stand.has(w) and a.size() > 2: figs.all[w].hit(float(a[1]), float(a[2])); game.country.pop(stand[w][0] + Vector3.UP * 0.9, 10, "9fd0e4"); game.sound.play("hat_down", stand[w][0])
		"square": if a[0] is Array and a[0].has(game.link.me): game.event("gate"); game.me.remark("errand_done")
func _learnt(key: String, value: Variant) -> void:
	if game.state != "play": return
	if key == "shop": _pend.clear()
	if now.has("shop") and key in ["shop", "table"]: _goods.call_deferred()
	if key == "e:soup" and value == "failed" or key == "f:hat_lost" and value != null: if fact("soup", ["", ""])[1] == token() or key == "f:hat_lost" and _in_square(game.me.p): game.me.remark("errand_late")
	if key == "f:hat_lost" and value != null and stand.has("mark"): game.country.pop(stand.mark[0] + Vector3.UP * 0.4, 8, "f2b632")
func _in_square(p: Vector3) -> bool: return game.country.places.has("eaves") and p.distance_to(game.country.places.eaves[0]) < 30.0

# ------------------------------------------------------------------ the host
func took_over() -> void: _row = 0; _near = 0.0; _long = 0.0
func _tell(k: String, v: Variant) -> void: game.world.tell(k, v)
func _got(who: String, l: Array) -> void: var p: Vector3 = game.players[who].p; game.host.say(who, "got", [l, p.x, p.z])
func _tags(n: int) -> Array: return [game.data.no("tag"), n, 0.0, 0.0]
func heard(who: String, a: Array) -> bool:
	if rites.heard(who, a) or game.ruin and game.ruin.heard(who, a): return true      # before MAKING: the shelf down there is no chest like others
	if a.size() < 2 or not a[0] is String or a[0] != "folk" or not game.players.has(who): return false
	var tok: String = game.players[who].token; var d := day(); var x: Variant = a[2] if a.size() > 2 else null
	match str(a[1]):
		"met": if fact("spoke_day") == null: _tell("spoke_day", d)
		"fact": if x is String and x.length() < 24: _tell("f:" + x, 1); if x == "resold_half": pass
		"errand":
			if not x is String or not F().errands.has(x) or a.size() < 4: return true
			_tell("e:" + x, str(a[3])); if x == "soup" and str(a[3]) == "running": _tell("soup", [d, tok])
		"sorry": if x is String: _tell("f:struck_" + x, null)
		"free": _tell("f:mark_free", null)
		"paid": _tell("owes:" + tok, null)
		"sworn": if a.size() == 5: _tell("sworn:" + tok, [str(a[3]), str(x), str(a[4])])
		"tug": game.link.tell("m", ["tug", str(x)])
		"buy":
			if not x is String or a.size() < 4: return true
			var s := _today().duplicate(true); var p := clampi(int(a[3]), 2, 99); if s.sold.has(x) or not F().shop.sells.any(func(g: Array) -> bool: return g[0] == x): _got(who, [_tags(p)]); return true      # a friend was quicker: the brass comes back
			s.sold[x] = 1; _tell("shop", s); var q: Array = game.pockets_rule.fresh(x, 1, game.world.clock); _got(who, [[game.data.no(x), 1, q[2], q[3]]])
		"sell":
			if not x is String or a.size() < 5 or not a[4] is Array: return true
			var s := _today().duplicate(true); var p := clampi(int(a[3]), 0, purse()); var n := 0; for q: Variant in a[4]: if q is Array and q.size() == 4: n += int(q[1])
			if p <= 0 or not F().shop.buys.has(x) or p > float(F().shop.buys[x]) * n * 2.6: _got(who, a[4]); return true
			s.spent = int(s.spent) + p; s.bought[x] = int(s.bought.get(x, 0)) + n; _tell("shop", s); _got(who, [_tags(p)])
		"ransom":
			var l: Array = fact("table", []).duplicate(true); var i := int(x); if i < 0 or i >= l.size() or a.size() < 5 or l[i] != a[3]: _got(who, [_tags(clampi(int(a[4]) if a.size() > 4 else 0, 0, 12))] if a.size() > 4 and int(a[4]) > 0 else []); return true
			_got(who, [l[i]]); l.remove_at(i); _tell("table", l if l else null); if l.is_empty(): _tell("f:resold", null); _tell("f:resold_half", null)
		"soup":
			if state("soup") != "running": return true
			_tell("e:soup", "done"); _tell("f:soup_eaten", d); _tell("owes:" + tok, null); var g := []; for q: Array in F().errands.soup.done.gives: g.append([game.data.no(q[0]), int(q[1]), 0.0, 0.0])
			_got(who, g)
		"spilt": if state("soup") == "running": _tell("e:soup", "none")
		"struck":
			if not x is String or not home(x) or a.size() < 5: return true
			var s: Variant = fact("shut:" + x, [0, 0]); var n := int(s[1]) + 1; _tell("shut:" + x, [d + mini(n, 2), n]); _tell("f:struck_" + x, 1); game.link.tell("m", ["fallen", x, float(a[3]), float(a[4])])
			var l: Array = F().talk[x].nodes.struck.say[0]; game.link.tell("m", ["bark", x, l[0], l[1]])
	return true
## The evening on which the square must be held: day 3, or the day after somebody first spoke here, whichever is later
func gate_day() -> int: return maxi(3, int(fact("spoke_day", day())) + 1)
func think(dt: float) -> void:
	rites.think(dt); _gate(dt); _half_sec -= dt; if _half_sec > 0.0: return
	_half_sec = 0.5; var d := day(); var p := part()
	_hats(); _barks(0.5)
	# the soup: until the end of that day's dusk
	var s: Variant = fact("soup"); if s is Array and state("soup") in ["running", "none"] and (d > int(s[0]) or p == "night"):
		_tell("soup", null); _tell("e:soup", "failed"); _tell("f:soup_cold", 1); _tell("cold_until", int(s[0]) + 3)
	if fact("f:soup_eaten") != null and p == "night": _feeder(d)
	if fact("f:soup_eaten") != null and p == "dusk" and d >= int(fact("f:soup_salts", fact("f:soup_eaten"))) + 3 and game.country.places.has("late_camp"):      # the camp on the height has salts again
		_tell("f:soup_salts", d); var camp: Vector3 = game.country.places.late_camp[0]; var q: Vector3 = game.on_land(camp.x + 1.5, camp.z + 1.3); game.world.put("salts", q, 0.0, {"s": [1, 0.0, 0.0]})
	# what the thief has sold them lies on their table from the next morning
	if game.country.places.has("sevens"):
		for t: Object in game.world.near(game.country.places.sevens[0], 3.2): if t.kind in ["pack_down", "dropped_bag"] and (t.kind == "pack_down" or t.d.get("to", "") == "sevens") and (t.d.get("to", "") == "sevens" or game.world.clock - t.when < 3.0):
			var l: Array = fact("table", []).duplicate(true); if t.d.has("k"): l.append(t.d.k)
			for q: Variant in t.d.get("bag", []): if q is Array: l.append(q)
			_tell("table", l); _tell("table_day", d); game.world.remove(t)
	if fact("table") != null and fact("f:resold") == null and d > int(fact("table_day", 0)) and d >= 2: _tell("f:resold", 1)
	# Old Mark's hat hangs in the Skulk Larder
	if fact("f:hat_lost") != null and fact("hat_back") == null and game.country.places.has("larder"): var t: Object = game.world.at(game.country.places.larder[0], 6.0, "larder"); if t and t.kind != "larder": _tell("hat_back", d + 1); _tell("f:hat_found", 1)
	if fact("hat_back") != null and d >= int(fact("hat_back")) and fact("f:hat_back") == null: _tell("f:hat_back", 1); _tell("f:mark_free", 1)
func _hats() -> void:                                           # a hat on the ground can be pulled at: a thing of the world, while nobody is under it
	if stand.size() < 4:
		if game.players.values().any(func(q: Dictionary) -> bool: return _in_square(q.p)): _stand()
		return
	for w: String in WHO:
		var t: Object = null; for o: Object in game.world.near(stand[w][0], 1.0): if o.kind == "hat_down": t = o
		var lies: bool = not home(w) and not (w == "mark" and gone_mark()) and int(fact("shut:" + w, [0, 0])[0]) <= day()
		if lies and t == null: game.world.put("hat_down", stand[w][0], 0.0, {"w": w})
		elif not lies and t: game.world.remove(t)
func _feeder(d: int) -> void:                                   # each third night somebody feeds a fire while nobody looks
	if d % 3 != 0 or int(fact("fed", 0)) == d or game.time.into(game.world.clock) < 20.0: return
	for t: Object in game.world.lights():
		if t.def.get("base", "") not in ["campfire", "firepit"] or game.world.fuel(t) <= 1.0 or game.under(t.p): continue
		if game.players.values().any(func(q: Dictionary) -> bool: return q.p.distance_to(t.p) < 3.0): continue
		_tell("fed", d); game.world.alter(t, {"when": game.world.clock, "d": {"f": minf(float(t.def.light.most), game.world.fuel(t) + 60.0)}}, {"verb": "feed"}); return
func _barks(dt: float) -> void:
	_bark -= dt; if _bark > 0.0 or stand.is_empty(): return
	var l := WHO.filter(func(w: String) -> bool: var n: Array = game.nearest(stand[w][0]) if stand.has(w) else []; return home(w) and n and n[1].distance_to(stand[w][0]) < 13.0); if l.is_empty(): _bark = 2.0; return
	_bark = randf_range(9.0, 17.0); _row += 1; var w: String = l[_row % l.size()]; var given := []
	for k: String in game.world.facts: if k.begins_with("sworn:"): var v: Variant = fact(k); if v is Array and v.size() == 3 and v[1] == w: given.append(v)
	if given and randf() < 0.45: var g: Array = given[randi() % given.size()]; var q: Array = game.data.person(g[0]).get("says", {}).get(g[2], []); if q: game.link.tell("m", ["bark", w, w if w != "sevens" else "h", str(q[0])]); return
	var b: Array = F().barks[w]
	if w == "sevens": var i := (randi() % (b.size() / 2)) * 2; for k in 2: var s: String = b[i + k]; game.later(k * 2.6, func() -> void: game.link.tell("m", ["bark", w, s[0], s.substr(3)]))
	else: game.link.tell("m", ["bark", w, w, b[randi() % b.size()]])

# ------------------------------------------------------------------ the square at dusk
## Skulks come for the hats once. Who stands within 12 m of the lamp post holds them; the Captain holds one by standing there. They tug at Old Mark's: six seconds without being struck and it is theirs
func _gate(dt: float) -> void:
	var g: Variant = fact("gate"); var d := day(); var p := part()
	if g == null:
		if p == "dusk" and d >= gate_day() and fact("spoke_day") != null and state("gate") not in ["done", "failed"] and game.country.places.has("eaves") and game.time.left(game.world.clock) > 20.0: _gate_on(d)
		return
	if not g is Array or g.size() < 2: return
	if int(g[0]) != d or p != "dusk": _gate_end(_tug < 6.0 and (_near > 0.35 * _long or _all_down(g[1]) and _near > 0.0)); return
	var c: Vector3 = game.country.places.eaves[0]; _long += dt; var here := false
	for who: String in game.players: var q: Dictionary = game.players[who]; if not q.dead and q.p.distance_to(c) < 12.0: here = true; _kept[who] = float(_kept.get(who, 0.0)) + dt
	if here: _near += dt
	if not stand.has("mark"): return
	var hat: Vector3 = stand.mark[0]; var cap: Vector3 = stand.captain[0]; var n := 0; var pulls := false
	for id: int in g[1]:
		var b: Object = game.creatures.all.get(id); n += 1; if b == null or b.act == "die": continue
		if n == 1:                                               # the Captain holds this one: it walks up to him and cannot get past
			var by: bool = b.p.distance_to(cap) < 2.6; if by and "held" in b: b.held = maxf(float(b.held), 0.5)
			if by and b.act in ["", "eat"]: b.goal = null; b.wait = 2.0
			elif not by: b.goal = cap
			continue
		if b.act != "": continue
		if b.p.distance_to(hat) < 2.3: pulls = true; b.goal = hat; b.wait = 0.6
		else: var near_: Array = game.nearest(b.p); if near_.is_empty() or near_[1].distance_to(b.p) > 4.5: b.goal = hat
	if pulls:
		var was := _tug; _tug += dt; if int(was / 1.2) != int(_tug / 1.2): game.link.tell("m", ["tug", "mark"])
		if _tug >= 6.0: _gate_end(false)
	else: _tug = maxf(0.0, _tug - dt * 0.5)
func _all_down(l: Array) -> bool: return l.all(func(id: int) -> bool: var b: Object = game.creatures.all.get(id); return b == null or b.act == "die")
func _gate_on(d: int) -> void:
	_stand(); var c: Vector3 = game.country.places.eaves[0]; var e: Dictionary = F().errands.gate; var n := int(e.skulks_by_players[clampi(game.players.size() - 1, 0, 3)]); var ids := []; var a := float(absi(hash([game.world.seed_, d])) % 628) * 0.01; _tug = 0.0; _near = 0.0; _long = 0.0; _kept.clear()
	for i in n:
		var q := c; for k in 12: q = game.on_land(c.x + sin(a + i * 0.35 + k * 0.5) * 25.0, c.z + cos(a + i * 0.35 + k * 0.5) * 25.0); if game.country.walk_at(q.x, q.z): break
		var b: Object = game.creatures.spawn("skulk", q); ids.append(b.id); b.goal = c
	_tell("gate", [d, ids]); _tell("gate_on", d); game.link.tell("m", ["bark", "captain", "captain", "Attention. All hands to the square. Mind the hats."]); game.sound.play("howl", c)
func _gate_end(held: bool) -> void:
	var g: Array = fact("gate"); _tell("gate", null); _tell("gate_on", null); _tell("e:gate", "done" if held else "failed"); _tug = 0.0; var c: Vector3 = stand.captain[0] if stand.has("captain") else game.country.places.eaves[0]
	if held:
		_tell("f:gate_held", 1); var d: Vector3 = (game.country.places.eaves[0] - c).normalized(); for q: Array in F().errands.gate.done.gives: game.host.lay([q[0], int(q[1]), game.pockets_rule.fresh(q[0], 1, 0.0)[2], 0.0], c + d * 1.3 + Vector3(randf() - 0.5, 0, randf() - 0.5) * 0.8)
		game.link.tell("m", ["square", _kept.keys().filter(func(w: String) -> bool: return _kept[w] > 10.0)]); game.link.tell("m", ["bark", "captain", "captain", "All hats accounted for. Carry on. Carry ON."])
	else: _tell("f:hat_lost", 1)
	for id: int in g[1]: var b: Object = game.creatures.all.get(id); if b and b.act != "die": b.goal = b.p + (b.p - c).normalized() * 30.0

# ------------------------------------------------------------------ for the page with three places (MAKING) and who wants to know what a ring answers
func _ring() -> Dictionary: return rites.page()
func ring_start(p: Vector3) -> void: rites.start(p)
func ring_put(slot: int, pocket: int) -> bool: return rites.lay(slot, pocket)
func ring_lay() -> void: rites.kneel()
func rite_word(id: int) -> String: return rites.word_of(game.world.get_(id))
func hides(p: Vector3) -> bool: return game.ruin.hides(p) if game.ruin else false
