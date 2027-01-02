extends RefCounted
## What stands on the glass while one plays: three glasses (health, hunger, mind) that show their state by themselves, the clock of the day, the pockets along the lower edge, the big button and, when something means me, those of the fight. Each is a sheet of its own and only painted anew when it has changed.
const WARN := {"health": 35.0, "hunger": 30.0, "mind": 50.0}
const SIGN := {"chop": "axe", "mine": "pick", "dig": "spade", "pick": "u_palm", "take": "u_palm", "open": "b_chest", "feed": "s_burning", "roast": "skewer", "cook": "b_pot", "craft": "u_mend", "lie": "u_moon", "sit": "b_stool", "up": "u_up", "knock": "u_door", "rap": "u_door", "look": "u_eye", "fit": "crank", "light": "torch", "wake": "salts", "heal": "poultice", "build": "u_mend", "talk": "u_bubble", "wear": "pack", "lift": "u_palm", "ring": "u_bell", "set": "u_palm", "pull": "u_palm", "pluck": "u_palm", "gift": "u_palm", "give": "u_palm", "lay": "b_ring_laid", "kneel": "b_ring_laid", "blow": "s_burning", "push": "u_palm", "enter": "u_drop", "hide": "u_eye", "hit": "s_gap"}
var face: Node
var game: Node
var k: RefCounted
var mark := [Vector3.ZERO, 0.0]
var bar: Control
var gauges: Control
var clock: Control
var thumb: Control
var chips: Control
var news: Control
var live: Control
var mates: Control
var two := false                                                # pockets in two rows
var pitch := 46.0
var bar_top := 340.0
var bar_r := Rect2()
var shown: Array = []                                           # recipes held out at the left edge: [id, seconds]
var _pc := -1
var _ps := ""
var _past := {}
func sheets(_hud: Control) -> void:
	live = face.glass(_live); gauges = face.glass(_gauges); mates = face.glass(_mates); clock = face.glass(_clock); bar = face.glass(_bar); thumb = face.glass(_thumb); chips = face.glass(_chips); news = face.glass(_news)
func all() -> Array: return [thumb, bar, gauges, chips, clock, mates] if game.state in ["play", "over"] else []
func loaded() -> void: shown = []; _past = {}
func tick(dt: float) -> void:
	mark[1] -= dt; var on: bool = game.state == "play" and game.me != null and game.me.fig != null; var free: bool = on and face.page == ""; var loose: bool = on and (face.page == "" or face.page in face.LOOSE)
	_see(bar, loose, _bar_sig); _see(gauges, on and loose and face.page != "pack", _gauges_sig); _see(clock, loose and face.page != "pack", _clock_sig); _see(thumb, free, _thumb_sig); _see(news, loose and not face.rows.is_empty(), _news_sig); _see(live, free, _live_sig); _see(mates, loose and face.page != "pack" and game.players.size() > 1, _mates_sig)
	if free: _hold_out(dt); _first(dt)
	var a: float = 1.0 - clampf(game.dusk_, 0.0, 1.0); if a != gauges.modulate.a: for c: Control in [bar, gauges, clock, thumb, chips, news, live, mates]: c.modulate.a = a
	_see(chips, free and not shown.is_empty() and game.me.placing.is_empty() and not game.me.fight.ring, _chips_sig)
## The first minute: a hand shows where the left thumb walks, until it has; then the big button breathes when it means something, until it was used. Kept with the world, so never twice.
var _steps := 0.0
func _first(dt: float) -> void:
	if not face.mine.has("walked"): _steps += dt if game.me.v.length() > 0.8 else 0.0; if _steps > 0.7: face.mine.walked = 1
	if not face.mine.has("acted") and not game.me.doing.is_empty(): face.mine.acted = 1
func _see(s: Control, on: bool, f: Callable) -> void:
	if on: s.full(); s.look(f.call())
	else: s.empty()
# ------------------------------------------------------------------ pockets
func _bar_sig() -> String:
	var P: RefCounted = game.me.pockets
	if P.changed != _pc:
		_pc = P.changed; var t := PackedStringArray()
		for s: Variant in P.slots.slice(0, P.own()) + [P.worn.hand, P.worn.off, P.worn.pack]: t.append("-" if s == null else "%s%d.%d" % [s[0], s[1], int(24.0 * s[2] / maxf(1.0, face.fresh(s[0])))])
		_ps = "|".join(t)
	var pop := 0; for q: int in face.pops.values(): if Time.get_ticks_msec() - q < 280: pop = Time.get_ticks_msec()
	return "%s %s %s %s %d %d %d %d" % [_ps, face.hot, face.pressed, face.drag.get("from", ""), pop, game.me.gift() if game.me.target.get("verb", "") == "gift" else -1, face.sel if face.page == "item" else -1, int(game.world.clock * 0.1)] + str(int(8.0 * game.me.using.on / game.me.using.secs) if game.me.using else -1) + face.page + game.me.fight.burden()
func _bar(s: Control) -> void:
	var me: RefCounted = game.me; var P: RefCounted = me.pockets; var n: int = P.own(); var l: float = k.safe[0] + 8.0; var r: float = k.w.x - k.safe[2] - 118.0; var h: float = k.w.y - maxf(k.safe[3] * 0.6, 4.0)
	pitch = minf(46.0, (r - l) / (n + 2.25)); two = pitch < 43.0; var cols := n
	if two: pitch = 46.0; cols = ceili(n / 2.0)
	var wide := (cols + (2.25 if not two else 1.25)) * pitch; var x := l; if k.w.x > 1000.0: x = l + (r - l - wide) * 0.5
	if two: x = maxf(l, minf(x, (k.w.x - wide) * 0.5))
	var rows := 2 if two else 1; bar_top = h - rows * pitch; bar_r = Rect2(x, bar_top, wide, rows * pitch); var gift: int = me.gift() if me.target.get("verb", "") == "gift" else -1
	for i in n: _pocket(s, i, Rect2(x + (i % cols) * pitch, bar_top + i / cols * pitch, pitch - 2.5, pitch - 2.5), i == gift or i == face.sel and face.page == "item")
	var hx := x + cols * pitch + pitch * 0.25; s.slot("hand", Rect2(hx, bar_top, pitch - 2.5, pitch - 2.5), P.worn.hand, func() -> void: me.let_go_worn("hand"), {"kind": "slot_hand", "ghost": "u_palm", "pops": true})
	if me.oiled_with() != "": s.pic(me.oiled_with(), Rect2(hx - 2, bar_top - 2, 20, 20))
	var pr := Rect2(hx, bar_top + pitch, pitch - 2.5, pitch - 2.5) if two else Rect2(hx + pitch, bar_top, pitch - 2.5, pitch - 2.5); var b: String = me.fight.burden()
	s.slot("pack", pr, P.worn.pack, face.p.bag.tap_pack, {"kind": "slot_hand", "ghost": "pack"}); if b != "light": s.pic("u_drop" if b == "laden" else "u_warn", Rect2(pr.end - Vector2(19, 19), Vector2(20, 20)))
	if me.using and me.using.i < n: var q: Rect2 = Rect2(x + (me.using.i % cols) * pitch, bar_top + me.using.i / cols * pitch, pitch - 2.5, pitch - 2.5); s.arc(q.get_center(), pitch * 0.40, 0.0, me.using.on / me.using.secs, k.GOLD, 4.0)
func _pocket(s: Control, i: int, r: Rect2, on: bool) -> void: s.slot("slot%d" % i, r, game.me.pockets.slots[i], face.p.bag.tap.bind(i), {"kind": "slot_on" if on or face.drag and face.hot == "slot%d" % i else "slot", "pops": true})
# ------------------------------------------------------------------ three glasses
func _gauges_sig() -> Array:
	var me: RefCounted = game.me; var o := [me.creases, face.hot, face.pressed, face.page, me.lasts.keys(), game.making.young.is_empty()]; for m: String in me.meters: o.append(int(me.meters[m])); if me.meters[m] < WARN[m]: o.append(int(face.beat * 7.0))
	for l: String in me.lasts: o.append(int(me.lasts[l] * (1.0 if me.lasts[l] > 20.0 else 4.0)))
	return o
func _gauges(s: Control) -> void:
	var me: RefCounted = game.me; var x: float = k.safe[0] + 8.0; var y: float = maxf(6.0, k.safe[1]); var b := 50.0
	for m: String in ["health", "hunger", "mind"]:
		var t: float = me.meters[m] / me.most(m); var low: bool = me.meters[m] < WARN[m]; var beat: float = absf(sin(int(face.beat * 7.0) / 7.0 * 5.0)) if low else 0.0; glassed(s, m, Rect2(x, y, b, b).grow(beat * 2.0), t, beat); x += b + 3.0
		if m == "health" and me.creases: s.pic("s_crease", Rect2(x - 20, y + 32, 18, 18)); if me.creases > 1: s.say(str(me.creases), Vector2(x - 3, y + 44), 11, {"at": 2, "shade": 1.0})
	x += 8.0
	for l: String in me.lasts: if k.has("s_" + l): s.pic("knob_off", Rect2(x, y + 2, 38, 38), Color(1, 1, 1, 0.9)); s.pic("s_" + l, Rect2(x + 5, y + 7, 28, 28)); s.arc(Vector2(x + 19, y + 21), 17.0, 0.0, clampf(me.lasts[l] / maxf(1.0, _long_of(l)), 0.0, 1.0), k.GOLD, 2.6); x += 40.0
	s.knob("make", Vector2(k.safe[0] + 34.0, y + 82.0), 25.0, {"pic": "u_mend", "scale": 1.15, "f": func() -> void: face.open("make"), "kind": "knob" if game.making.young.is_empty() else "knob_go"})
var _longs := {}
func _long_of(l: String) -> float: _longs[l] = maxf(_longs.get(l, 1.0), game.me.lasts[l]); return _longs[l]
## The level of what is in it is the whole truth: no numbers. Health a heart, hunger a bowl of soup, mind a lamp in which the water rises.
func glassed(s: Control, m: String, r: Rect2, t: float, glow := 0.0) -> void:
	if glow > 0.0: s.pic("glow", r.grow(r.size.x * 0.35), Color(1.0, 0.25, 0.2, 0.55 * glow))
	match m:
		"health": s.pic("heart_in", r, Color(0.16, 0.07, 0.14, 0.82)); s.part("heart_in", r, lerpf(0.86, 0.12, t), 1.0); s.pic("heart_out", r); s.pic("heart_rim", r)
		"hunger": s.pic("bowl_in", r, Color(0.2, 0.11, 0.10, 0.82)); s.part("bowl_in", r, lerpf(0.88, 0.36, t), 1.0); s.pic("bowl_out", r); s.pic("bowl_rim", r)
		"mind": s.pic("globe_in", r); s.part("globe_water", r, lerpf(0.10, 0.82, t), 1.0); s.pic("globe_out", r); s.pic("globe_rim", r)
# ------------------------------------------------------------------ the day
func _clock_sig() -> Array: return [int(fposmod(game.world.clock, 480.0) * 0.5), game.time.day(game.world.clock), face.hot, face.pressed, face.code, game.link.status]
func _clock(s: Control) -> void:
	var y: float = maxf(4.0, k.safe[1]); var c := Vector2(k.w.x - k.safe[2] - 42.0, y + 36.0); var a := fposmod(game.world.clock, 480.0) / 480.0 * TAU
	s.pic("dial", Rect2(c - Vector2(36, 36), Vector2(72, 72))); s.pic("hand", Rect2(c - Vector2(36, 36), Vector2(72, 72)), Color(1, 1, 1), a); s.say(str(game.time.day(game.world.clock)), c, 19, {"at": 1, "f": "head", "shade": 0.8})
	if game.time.is_deep(game.time.day(game.world.clock)): s.pic("u_moon", Rect2(c + Vector2(14, 14), Vector2(20, 20)))
	s.knob("pause", c + Vector2(-60, -16), 17.0, {"pic": "u_pause", "scale": 1.0, "f": func() -> void: face.open("pause"); game.pause(true)}); s.knob("map", c + Vector2(-102, -16), 17.0, {"pic": "u_map", "scale": 1.35, "f": func() -> void: face.open("map")})
	if face.code != "": s.soft(Rect2(c.x - 158, y + 46, 92, 18), Color(0.09, 0.05, 0.14, 0.5)); s.pic("u_door", Rect2(c.x - 158, y + 44, 22, 22)); s.say(face.code, Vector2(c.x - 132, y + 55), 15, {"f": "head", "c": k.GOLD})
func _mates_sig() -> Array:
	var o := []; for id: String in game.players: if id != game.link.me: var q: Dictionary = game.players[id]; o.append_array([q.who, int(q.health), q.dead, q.get("name", "")])
	return o
func _mates(s: Control) -> void:
	var y: float = maxf(4.0, k.safe[1]) + 84.0; var x: float = k.w.x - k.safe[2] - 12.0
	for id: String in game.players:
		if id == game.link.me: continue
		var q: Dictionary = game.players[id]; var t: float = clampf(float(q.health) / float(game.data.person(q.who).get("health", 100)), 0.0, 1.0); glassed(s, "health", Rect2(x - 24, y, 24, 24), 0.0 if q.dead else t, 0.6 if q.dead else 0.0); var nm: String = game.data.person(q.who).name; s.soft(Rect2(x - 28 - k.wide(nm, 13), y + 4, k.wide(nm, 13), 15), Color(0.09, 0.05, 0.14, 0.6)); s.say(nm, Vector2(x - 28, y + 12), 13, {"at": 2, "shade": 1.0, "c": k.BAD if q.dead else k.CREAM}); y += 26.0
# ------------------------------------------------------------------ the right thumb
## In peace: the big button does the sensible thing, the small one hits. In a fight the big one strikes (hold: harder), guard left of it, step above, skills further out. core/input.gd finds them by these names.
func _thumb_sig() -> Array:
	var me: RefCounted = game.me; var f: RefCounted = me.fight; var t: Dictionary = me.target; var inp: Node = game.input
	return [me.dead, f.ring, t.get("word", ""), t.get("icon", ""), t.get("need", ""), t.get("item", ""), me.pockets.hand(), me.placing.is_empty(), me.placing.get("ok", true), f.helps() if f.ring else false, int(f.breath / 2.0), int(f.charge * 20.0), int(f.every.get(me.active[0], 0.0)) if me.active.size() > 0 else 0, int(f.every.get(me.active[1], 0.0)) if me.active.size() > 1 else 0, inp.held("act"), inp.held("strike"), inp.held("guard"), inp.held("step"), face.pressed, int(30.0 * me.doing.get("on", 0.0) / maxf(0.01, me.doing.get("secs", 1.0))) if me.doing and not me.doing.get("go", true) else -1, ceili(me.down.get("t", 0.0)) if me.dead else 0]
func _thumb(s: Control) -> void:
	var me: RefCounted = game.me; var f: RefCounted = me.fight; var big := Vector2(k.w.x - k.safe[2] * 0.8 - 62.0, k.w.y - maxf(k.safe[3], 4.0) - 60.0); var R := 46.0; var inp: Node = game.input
	if me.dead:
		if game.players.size() > 1 and me.down: s.pill("letgo", Rect2(big.x - 62, big.y - 2, 108, 44), "Let go", func() -> void: me.down.t = minf(me.down.get("t", 0.0), 0.5), {"no": true})
		return
	var hand: String = me.pockets.hand(); var arm := hand if hand != "" and k.has(hand) else "s_gap"
	if f.ring:
		var help: bool = f.helps(); var n := "act" if help else "strike"; var on: bool = inp.held(n); s.knob(n, big, R, {"kind": "knob" if help else "knob_hit", "held": on, "pic": _sign(me.target) if help else arm, "text": me.target.word if help else "", "size": 15.0})
		if f.charge > 0.0: s.arc(big, R + 3.0, 0.0, f.charge, k.GOLD, 6.0)
		_breath(s, big, R + 3.0 if f.charge <= 0.0 else R + 9.0)
		s.knob("guard", big + Vector2(-82, 24) if k.w.y - big.y - 24 > 32 else big + Vector2(-82, 20), 31.0, {"pic": me.pockets.on("off") if k.has(me.pockets.on("off")) and me.pockets.on("off") != "hand_lamp" else "lid", "held": inp.held("guard"), "off": f.breath <= 5.0}); s.knob("step", big + Vector2(-34, -84), 31.0, {"pic": "u_step", "held": inp.held("step"), "off": f.breath <= 9.0})
		for i in me.active.size():
			var id: String = me.active[i]; var left: float = f.every.get(id, 0.0); var c := big + (Vector2(-104, -46) if i == 0 else Vector2(36, -96)); s.knob("skill%d" % (i + 1), c, 27.0, {"pic": "s_" + id, "off": left > 0.0, "scale": 1.3, "dim": 0.35 if left > 0.0 else 1.0})
			if left > 0.0: s.say(str(ceili(left)), c, 19, {"at": 1, "f": "head", "shade": 1.0}); s.arc(c, 25.0, 0.0, clampf(left / maxf(1.0, float(game.data.skills.skills[id].does.get("every", 8))), 0.0, 1.0), Color(k.CREAM, 0.5), 3.0)
		return
	var t: Dictionary = me.target; var can: bool = not t.is_empty() and not t.has("need"); var placing: bool = not me.placing.is_empty(); var bad: bool = placing and not me.placing.get("ok", true)
	s.knob("act", big, R, {"kind": "knob_off" if bad or not can else "knob_go" if placing else "knob", "pic": "" if t.is_empty() else _sign(t), "held": inp.held("act"), "dim": 0.55 if t.has("need") or bad else 1.0, "lift": -5.0 if t else 0.0, "scale": 1.05}); if t.is_empty(): s.pic("u_palm", Rect2(big - Vector2(20, 20), Vector2(40, 40)), Color(1, 1, 1, 0.22))
	if t.has("need"): s.pic("b_chest" if t.need == "room" else t.need if k.has(t.need) else "log", Rect2(big + Vector2(12, -44), Vector2(34, 34))); s.pic("u_x", Rect2(big + Vector2(32, -46), Vector2(16, 16)), Color(1.0, 0.45, 0.35))
	elif t.get("item", "") != "" and k.has(t.item) and t.verb in ["feed", "gift", "give"]: s.pic(t.item, Rect2(big + Vector2(10, -46), Vector2(36, 36)))
	if t: s.soft(Rect2(big.x - k.wide(t.word, 15) / 2, big.y + R - 22, k.wide(t.word, 15), 15), Color(0.09, 0.05, 0.14, 0.6)); s.say(t.word, big + Vector2(0, R - 14.0), 15, {"at": 1, "shade": 1.0, "w": 78.0})
	if me.doing and not me.doing.get("go", true) and me.doing.get("secs", 0.0) > 0.5: s.arc(big, R + 3.0, 0.0, clampf(me.doing.on / me.doing.secs, 0.0, 1.0), k.GOLD, 5.0)
	else: _breath(s, big, R + 3.0)
	s.knob("strike", big + Vector2(-34, -84) if not two else big + Vector2(-30, -86), 27.0, {"kind": "knob_hit" if not placing else "knob_off", "pic": "u_x" if placing else arm, "held": inp.held("strike"), "scale": 1.2 if not placing else 0.9, "a": 0.92})
func _breath(s: Control, c: Vector2, r: float) -> void:
	var m: float = game.me.fight.most_breath(); var b: float = game.me.fight.breath; if b >= m - 0.5: return
	s.arc(c, r, 0.0, 1.0, Color(k.INK, 0.55), 4.5); s.arc(c, r, 0.0, clampf(b / 100.0, 0.0, 1.0), Color("9fe8d8") if b > 25.0 else k.BAD, 4.5)
func _sign(t: Dictionary) -> String:
	var v: String = t.get("verb", ""); if v in ["take", "gift", "build", "wake", "heal"]: var a: String = face.art(str(t.get("icon", ""))); if a != "": return a
	if v == "pick" and t.has("t") and t.t: var g: Array = t.get("v", {}).get("gives", []); if g and k.has(str(g[0][0])): return g[0][0]
	if v == "plant": return "root"
	if v == "enter" and str(t.get("word", "")) == "Go up": return "u_up"
	return SIGN.get(v, "u_palm")
# ------------------------------------------------------------------ what one can make now and never has: held out at the left edge, one touch makes it
func _hold_out(dt: float) -> void:
	if game.making == null: return
	shown = shown.filter(func(q: Array) -> bool: q[1] -= dt; return q[1] > 0.0 and q[0] in game.making.young)
	for id: String in game.making.young: if shown.size() < 3 and not _past.has(id): _past[id] = true; shown.append([id, 75.0, face.beat]); game.sound.play("page", null, 0.5)
func _chips_sig() -> Array: return [shown.map(func(q: Array) -> String: return q[0]), face.hot, face.pressed, int(face.beat * 20.0) if shown.any(func(q: Array) -> bool: return face.beat - q[2] < 1.2) else int(face.beat * 3.0)]
func _chips(s: Control) -> void:
	var x: float = k.safe[0] + 9.0; var y: float = maxf(6.0, k.safe[1]) + 116.0
	for q: Array in shown:
		var r: Dictionary = game.data.recipe(q[0]); var t: float = clampf((face.beat - q[2]) * 2.5, 0.0, 1.0); var b := 48.0; var at := Rect2(x - (1.0 - t) * 60.0, y, b, b); var g := 0.35 + 0.25 * sin(face.beat * 3.0) + (1.0 - clampf(face.beat - q[2], 0.0, 1.0)) * 0.6
		s.pic("glow", at.grow(20), Color(1.0, 0.72, 0.3, g)); s.slot("new_" + q[0], at, [r.makes if k.has(r.makes) else "b_" + str(r.makes)], func() -> void: face.p.make.now(q[0]), {"kind": "slot_on"}); var nm: String = game.data.name(r.makes); s.soft(Rect2(x + b + 5, y + b / 2 - 8, k.wide(nm, 13) + 3, 16), Color(0.09, 0.05, 0.14, 0.62)); s.say(nm, Vector2(x + b + 6, y + b / 2), 13, {"shade": 1.0}); y += b + 5.0
# ------------------------------------------------------------------ what has just come into the pockets
func _news_sig() -> Array: return [face.rows.map(func(r: Array) -> String: return "%s%d%d" % [r[0], r[1], int(clampf(r[2], 0.0, 0.4) * 20.0)]), bar_top]
func _news(s: Control) -> void:
	var n: int = face.rows.size(); var x: float = bar_r.get_center().x - n * 29.0; for r: Array in face.rows: var a := clampf(r[2] * 2.5, 0.0, 1.0); var at := Rect2(x, bar_top - 44.0 - (1.0 - a) * 10.0, 36, 36); s.pic("glow", at.grow(8), Color(0.08, 0.04, 0.12, 0.55 * a)); s.pic(face.art(r[0]), at, Color(1, 1, 1, a)); s.say("+%d" % r[1], at.end - Vector2(-3, 9), 15, {"at": 1, "shade": 1.0, "c": Color(k.CREAM, a)}); x += 58.0
# ------------------------------------------------------------------ what moves with the land: stick, tap, breath over the head, where one is called
func _live_sig() -> Array:
	var me: RefCounted = game.me; var o: Array = game.input.stick.duplicate(); if mark[1] > 0.0: o.append(mark[1])
	if me.fight.ring and me.fight.breath < me.fight.most_breath() - 0.5: o.append(face.pic.on_glass(me.p + Vector3.UP * 2.1).round()); o.append(int(me.fight.breath))
	if me.placing: o.append_array([face.pic.on_glass(me.placing.p).round(), me.placing.get("ok", false), int(face.beat * 15.0) if not me.placing.get("fixed", false) else 0])
	if _shows_stick() or _shows_act(): o.append(int(face.beat * 20.0))
	if me.dead: o.append(int(face.beat * 4.0))
	elif me.dark > 0.3: o.append(int(face.beat * 12.0))
	return o
func _shows_stick() -> bool: return not face.mine.has("walked") and not game.me.dead and game.input.stick.is_empty() and game.input.finger
func _shows_act() -> bool: return face.mine.has("walked") and not face.mine.has("acted") and not game.me.target.is_empty() and not game.me.target.has("need")
func _live(s: Control) -> void:
	var me: RefCounted = game.me; var u: float = k.u; var i: Array = game.input.stick
	if _shows_stick(): var c := Vector2(k.safe[0] + 120.0, bar_top - 92.0); var t: float = fposmod(face.beat * 0.45, 1.0); var a: float = sin(t * PI); s.arc(c, 44.0, 0.0, 1.0, Color(1.0, 0.9, 0.72, 0.6), 2.5); s.pic("knob", Rect2(c + Vector2(28.0 * smoothstep(0.1, 0.6, t), 0) - Vector2(23, 23), Vector2(46, 46)), Color(1, 1, 1, a)); s.pic("u_palm", Rect2(c + Vector2(28.0 * smoothstep(0.1, 0.6, t), 0) - Vector2(10, 4), Vector2(44, 44)), Color(1, 1, 1, a))
	if _shows_act() and thumb.spots.has("act"): var r: Rect2 = thumb.spots.act; var t: float = fposmod(face.beat * 0.8, 1.0); s.pic("halo", Rect2(r.position / u, r.size / u).grow(6.0 + 26.0 * t), Color(1, 0.8, 0.4, 1.0 - t))
	if i: var R: float = game.input.REACH * game.input.unit() / u; var a: Vector2 = i[0] / u; s.dot(a, R + 6.0, Color(0.1, 0.06, 0.16, 0.20)); s.arc(a, R + 6.0, 0.0, 1.0, Color(1.0, 0.9, 0.72, 0.38), 2.0); s.pic("knob", Rect2(i[1] / u - Vector2(23, 23), Vector2(46, 46)), Color(1, 1, 1, 0.85))
	if me.placing:                                              # where it will stand: a ring, and until a finger has moved it a hand that shows that one can
		var at: Vector2 = face.pic.on_glass(me.placing.p) / u; var c: Color = k.GOOD if me.placing.get("ok", false) else k.BAD; s.arc(at, 30.0, 0.0, 1.0, Color(c, 0.9), 2.5); for q: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: s.dot(at + q * 37.0, 2.6, c)
		if not me.placing.get("fixed", false): s.pic("u_palm", Rect2(at + Vector2(6.0 + 9.0 * sin(face.beat * 3.0), 12), Vector2(34, 34)))
	if mark[1] > 0.0: s.arc(face.pic.on_glass(mark[0]) / u, 8.0 + 22.0 * (0.6 - mark[1]), 0.0, 1.0, Color(1, 0.9, 0.6, mark[1]), 2.5)
	if me.fight.ring and me.fight.breath < me.fight.most_breath() - 0.5: var q: Vector2 = face.pic.on_glass(me.p + Vector3.UP * 2.1) / u; var t: float = me.fight.breath / 100.0; s.bar(Rect2(q.x - 25, q.y, 50, 4.5), clampf(t, 0.0, 1.0), Color("9fe8d8") if t > 0.25 else k.BAD)
	if me.dead:
		if game.players.size() < 2 or me.down.is_empty(): return
		var c := Vector2(k.w.x / 2, k.w.y * 0.26); s.soft(Rect2(c.x - 130, c.y - 24, 260, 50), Color(0.09, 0.05, 0.14, 0.6)); s.say("Down. A friend can lift you.", c - Vector2(0, 10), 18, {"at": 1, "shade": 1.0}); s.say(str(ceili(me.down.get("t", 0.0))), c + Vector2(0, 14), 19, {"at": 1, "f": "head", "c": k.GOLD})
	elif me.dark > 0.3: var c := Vector2(k.w.x / 2, k.w.y * (0.22 if face.note[1] <= 0.0 else 0.10)); var g := 0.5 + 0.5 * sin(face.beat * 9.0); s.pic("glow", Rect2(c - Vector2(60, 60), Vector2(120, 120)), Color(1.0, 0.45, 0.2, 0.35 * g)); s.pic("torch", Rect2(c - Vector2(28, 28), Vector2(56, 56))); if face.note[1] <= 0.0: s.say("Light. Now.", c + Vector2(0, 40), 19, {"at": 1, "f": "head", "c": k.BAD, "shade": 1.0})
