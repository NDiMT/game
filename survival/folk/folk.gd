extends Node
## STAND-IN of FRAME that works: a talk out of data/folk.json. Everybody runs his own talk (an answer within the frame); what the world must remember are facts: ask(["fact", key, value]) -> world.fact("f:" + key).
##   setup(game)   tick(dt)   think(dt) host: errands, gate, who is home        open(thing) -> bool a talk begins       now {"name", "say" [who, line], "choices" [[text, ok, callable]]} empty = nobody talks       next() the next line       close()
##   is_(word) -> bool a word of "if"     do_(word) a word of "does"     state(errand) "none" "running" "done" "failed"
## Still to do (whoever gets the folk): hats and roofs as figures, hours (home at night), barks, buying, asks of the day, errands that really run, debts, the sworn sentence said back.
var game: Node
var now := {}
var _who := ""
var _say: Array = []
var _node := {}
var _shop := false
var at: Object = null
func setup(g: Node) -> void: game = g; close()
func tick(_dt: float) -> void: if at and (at.gone or at.p.distance_to(game.me.p) > 6.5 or game.me.dead): close()
func think(_dt: float) -> void: pass
func open(t: Object) -> bool:
	_who = t.def.get("folk", ""); var f: Dictionary = game.data.folk.get("talk", {}).get(_who, {}); if f.is_empty(): return false
	if game.time.part(game.world.clock) == "night": game.say("Nobody. Only a hat on the ground."); return false
	at = t
	for g: Array in f.greet: 
		if g[0] != "" and not is_(g[0]): continue
		if g.size() > 2 and g[2] == "once": if game.me.counts.has("once:" + _who + g[1]): continue
		if g.size() > 2: game.me.counts["once:" + _who + g[1]] = 1
		go(g[1]); return true
	return false
func close() -> void: now = {}; _say = []; at = null; _shop = false
func go(n: String) -> void:
	_node = game.data.folk.talk[_who].nodes.get(n, {}); if _node.is_empty(): close(); return
	for d: String in _node.get("does", []): do_(d)
	_shop = false; _say = _node.get("say", []).duplicate(); next()
func next() -> void:
	if _say.is_empty(): return
	var s: Array = _say.pop_front(); game.sound.play("paper")
	var n: Dictionary = game.data.folk.people[_who]; s = [s[0], str(s[1]).replace("{when}", "This evening" if game.time.day(game.world.clock) >= 3 else "Tomorrow evening")]; now = {"name": n.get("speakers", {}).get(s[0], n.name), "say": s, "more": not _say.is_empty(), "choices": []}
	if _say.is_empty(): _choices()
func _choices() -> void:
	var l: Array = now.choices; if _shop: _goods(); return
	for c: Dictionary in _node.get("choices", []):
		if not c.get("if", []).all(func(w: String) -> bool: return is_(w)): continue
		if c.has("teach"): _lesson(c.teach); continue
		var dear := ""; for d: String in c.get("does", []): if d.begins_with("take:") and not is_("has:" + d.trim_prefix("take:")): dear = d
		l.append([c.text, dear == "", _pick.bind(c)])
	if l.is_empty(): l.append(["Good day.", true, close])
func _pick(c: Dictionary) -> void:
	var out := false; for d: String in c.get("does", []): if d == "close": out = true
	else: do_(d)
	if out: close()
	elif _shop: _goods()
	elif c.has("to"): go(c.to)
	else: close()
func _lesson(id: String) -> void:
	var s: Dictionary = game.data.skills.skills.get(id, {}); if s.is_empty() or game.me.skills.has(id): return
	var price := int(s.get("price", 0)); var ok: bool = game.me.tags() >= price and (not s.get("word", false) or game.me.paths.has(s.path)) and not s.has("deed")
	now.choices.append([s.name + ("   %d" % price if price else ""), ok, func() -> void:
		game.me.pay(price); game.me.learn(id); _say = [[_who, s.get("say", s.line)]]; next()])
func _goods() -> void:                                          # STAND-IN: seven of their goods, the cheap ones first
	_shop = true; now.choices = []; var l: Array = game.data.folk.shop.sells.duplicate(); l.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1])
	for g: Array in l: if now.choices.size() < 7: now.choices.append(["%s   %d" % [game.data.name(g[0]), g[1]], game.me.tags() >= int(g[1]), func() -> void: if game.me.pay(int(g[1])): game.me.gain([game.me.pockets.fresh(g[0], 1, game.world.clock)]); _goods()])
	now.choices.append(["Good evening.", true, close])
func state(e: String) -> String: return str(game.world.fact("e:" + e, "none"))
func is_(w: String) -> bool:
	if w == "noword": return game.me.paths.is_empty()
	if w == "owes": return game.world.fact("owes:" + game.keep.token()) != null
	if w.begins_with("day>="): return game.time.day(game.world.clock) >= int(w.substr(5))
	if w.begins_with("tags>="): return game.me.tags() >= int(w.substr(6))
	var q := w.split(":"); if q.size() < 2: return false
	match q[0]:
		"fact": return game.world.fact("f:" + q[1]) != null
		"nofact": return game.world.fact("f:" + q[1]) == null
		"has": return game.me.pockets.count(q[1]) >= (int(q[2]) if q.size() > 2 else 1)
		"skill": return game.me.skills.has(q[1])
		"noskill": return not game.me.skills.has(q[1])
		"word": return game.me.paths.has(q[1])
		"errand": return state(q[1]) == (q[2] if q.size() > 2 else "running")
		"who": return game.me.who == q[1]
		"hour": return game.time.part(game.world.clock) == q[1]
	return false
func do_(w: String) -> void:
	var q := w.split(":"); var n := int(q[2]) if q.size() > 2 and q[2].is_valid_int() else 1
	match q[0]:
		"teach": game.me.learn(q[1])
		"swear": game.me.swear(q[1])
		"fact": game.ask(["fact", "f:" + q[1], 1])
		"errand": game.ask(["fact", "e:" + q[1], q[2] if q.size() > 2 else "running"])
		"take": game.me.pockets.take(q[1], n)
		"give": game.me.gain([game.me.pockets.fresh(q[1], n, game.world.clock)])
		"shop": _shop = true
		"pay": game.ask(["fact", "owes:" + game.keep.token(), null])
