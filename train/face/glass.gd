extends RefCounted
## The glass of the running game: hull, steam, hearts, friends, the way through the fight, purse; the two buttons with a picture of what they would do now; one hint at a time beside them; who is out of the picture; goods with their pictures; what a stranger says; the last page.
## Nothing lies over the crew: bars and words along the upper edge, thumbs below. Pictures instead of words wherever one can name them.
##   draw()   tick(dt)   goods(kind, n, amount) -> [picture, name, line]   gives(list of "does", cost) -> [[picture, "+25"], ...]   unlock_pic(id)
const Run := preload("res://play/run.gd")
const Pen := preload("res://face/pen.gd")
const INK := Pen.INK; const CREAM := Pen.CREAM; const RED := Pen.RED; const GOLD := Pen.GOLD
const JOBS := {"take": "v_take", "load": "v_load", "seat": "v_aim", "lift_gun": "v_lift", "set_gun": "v_set", "coal": "v_coal", "mend": "v_mend", "wind_helper": "v_wind", "fix_gun": "v_whack", "uncouple": "v_unhook", "hook": "v_hook", "haul": "v_haul", "ready": "v_go"}
const LEARN := {"take": "take", "load": "load", "seat": "fire", "coal": "coal", "mend": "mend", "lift_gun": "lift_gun", "set_gun": "set_gun", "hook": "hook", "wind_helper": "wind", "ready": "ready", "fix_gun": "whack"}      # job -> the word of "did" after which its name is no longer written on the button
const HARM := {"ram": "bumpkin", "gnaw": "burr", "fork": "fork", "egg": "egg", "fire": "fire", "gate": "gate", "bale": "bale", "zap": "zap", "beam": "beam", "boiler": "boiler", "reel": "aunt", "straw": "aunt", "gulp": "gulp"}
const FOE := {"bumpkin": "bumpkin", "burr": "burr", "stilter": "fork", "pufferhen": "egg", "lightfinger": "coin", "gatecrasher": "gate", "bale": "bale", "bellwether": "doorbell", "wirewalker": "zap", "aunt_thresher": "aunt", "signal": "v_aim"}
const DEED := {"fire": "v_bang", "load": "v_load", "mend": "v_mend", "coal": "v_coal", "swing": "v_shovel", "fall_off": "v_haul", "idle": "door"}
var f: Control
var game: Node
var S: RefCounted
var pen: RefCounted
var data: RefCounted
var W: Dictionary
var _hull := 1.0                                                  # as shown: the pale part runs after what was lost
var _bump := 0.0                                                  # the purse jumps
var _coins := 0
var _act := ["", 0.0]                                             # picture on the big button and since when
func _init(face: Control) -> void: f = face; game = f.game; S = f.S; pen = f.pen; data = game.data; W = f.W
func tick(dt: float) -> void:
	var k := clampf(S.hull / maxf(S.full, 1.0), 0.0, 1.0); _hull = k if k > _hull else move_toward(_hull, k, dt * 0.35); _bump = maxf(0.0, _bump - dt * 4.0); var n: int = game.keep.cogs if S.phase == "home" else S.coins; if n != _coins: _coins = n; _bump = 1.0
	_act[1] += dt; boss = null
	for q: Object in game.foes.all: if q.boss and not q.dead: boss = q
# ------------------------------------------------------------------ what a thing is called and how it looks
func unlock_pic(id: String) -> String: return {"start_kit": "lunch", "gun_widemouth": "widemouth", "trinkets_warm": "drawer_warm", "trinkets_cold": "drawer_cold", "trinkets_rich": "drawer_rich", "coal_1": "chute", "helper_1": "bowtie", "hull_1": "plates", "hull_2": "belly", "shelf_1": "washline", "shop_1": "lint"}.get(id, id.get_slice("_", 1))
func goods(kind: String, n: int, many: int) -> Array:
	var q: Dictionary
	match kind:
		"trinket": var k: String = data.id("trinkets", n); q = data.trinket(k); return [k, q.name, q.line if many != 2 else W.goods.twice]
		"ammo": var k: String = data.id("ammo", n); q = data.ammo(k); return [k, q.name, q.line]
		"gun": var k: String = data.id("guns", n); q = data.gun(k); return [k, q.name, q.line]
		"wagon": var k: String = data.id("wagons", n); q = data.d.train.wagons[k]; return [k, q.name, q.line]
		"mend": return ["v_mend", W.goods.mend, ""]
		"unlock": var k: String = data.id("unlocks", n); q = data.d.depot.unlocks[k]; return [unlock_pic(k), q.name, q.line]
		"express": return ["engine", W.goods.express, W.goods.express_line]
	return []
func gives(l: Array, cost := 0) -> Array:
	var o := []; if cost: o.append(["coin", "-%d" % cost])
	for d: Array in l:
		match d[0]:
			"coins": o.append(["coin", "%+d" % int(d[1])])
			"coins_share": o.append(["coin", "-50%"])
			"cogs": o.append(["cog", "%+d" % int(d[1])])
			"hull": o.append(["engine", "%+d" % int(d[1])])
			"hearts": o.append(["heart", "%+d" % int(d[1])])
			"ammo": o.append([str(d[1]), "x%d" % int(d[2])])
			"ammo_any": o.append(["pincushion", "x%d" % int(d[2])]); o.append(["hotcoal", "x%d" % int(d[2])])
			"trinket": o.append(["lunch", ""])
			"polish": o.append(["lucky_ticket", "+50%"])
			"gulp": o.append(["gulp", "closer"])
			"mount_taken": o.append(["piano", ""])
			"after": o.append_array(gives(d[2]))
			"friend": o.append(["small_gulp", ""])
			"next_fight": o.append(["hard", ""]); o.append(["lunch", "x2"])
			"odds":
				for q: Array in d[1]:
					if o: o.append(["", "or"])
					o.append_array(gives(q[1]))
	return o
# ------------------------------------------------------------------ the whole glass
func draw() -> void:
	var w: Vector2 = f.w; var last: bool = S.phase in ["over", "won"]
	if S.phase == "map" and f.page == "": f.way.draw(); return
	if not last: _train(); _purse(w); pen.end()
	if last and f.page == "": _last(w)
	if not last: _stands(w); pen.end(); _arrows(w); _stranger(); _top(w); _numbers(); if f.page == "": _buttons(w)
func _train() -> void:
	var x: float = f.safe; var k := clampf(S.hull / maxf(S.full, 1.0), 0.0, 1.0); var low := k < 0.25; var fight: bool = S.phase == "fight"
	pen.part("bar", Rect2(x + 18, 9, 172, 26)); if _hull > k: pen.part("fill", Rect2(x + 30, 14, 155.0 * _hull, 15), Color(CREAM, 0.9))
	if k > 0.01: pen.part("fill", Rect2(x + 30, 14, maxf(11.0, 155.0 * k), 15), Pen.GREEN if k > 0.5 else GOLD if k > 0.25 else RED)
	pen.pic("engine", Vector2(x + 18, 23), 40.0 * (1.0 + (0.12 * sin(pen.t * 14.0) if low else 0.0)), Color.WHITE, pen.live(1.0, 3.0) if low else 0.0); pen.say(str(ceili(S.hull)), Vector2(x + 180, 22), 14, CREAM, 1.0, true, 1.0)
	if fight:
		var b: Dictionary = data.d.rules.boiler; var hot: float = (float(b.hot_from) + S.stat("hot_from")) / 100.0; var red := float(b.red_from) / 100.0; var heat: String = S.heat(); var x1 := x + 30; var l := 104.0
		pen.part("bar", Rect2(x + 18, 37, 126, 24)); pen.rect(Rect2(x1 + l * hot, 42.5, l * (red - hot), 12), Color(GOLD, 0.45)); pen.rect(Rect2(x1 + l * red, 42.5, l * (1.0 - red), 12), Color(RED, 0.75)); if S.boiler > 3.0: pen.part("fill", Rect2(x1, 42, maxf(11.0, l * S.boiler / 100.0), 13), {"cold": Pen.ICE, "warm": Color("#f2832b"), "hot": GOLD, "red": RED}[heat])
		pen.pic("fire" if heat != "cold" else "v_coal", Vector2(x + 18, 48), {"cold": 30.0 + 4.0 * sin(pen.t * 9.0), "warm": 27.0, "hot": 32.0, "red": 36.0 + 3.0 * sin(pen.t * 20.0)}[heat], Color.WHITE, pen.live(2.0, 3.0))
	if not fight: return
	var me: RefCounted = game.me; var ouch: bool = f.hurt[1] > 0.0; for i in int(data.d.rules.crew.hearts): pen.pic("heart" if i < me.hearts else "heart0", Vector2(x + 14 + i * 22, 75), 21.0 + (3.0 * sin(pen.t * 20.0) if ouch and i == me.hearts else 0.0))
	if ouch: var a := clampf(f.hurt[1] * 3.0, 0.0, 1.0); pen.pic(HARM.get(f.hurt[0], "v_bang"), Vector2(x + 140, 76), 34.0 + 12.0 * maxf(0.0, f.hurt[1] - 1.5), Color(1, 1, 1, a), pen.live(3.0, 5.0)); pen.say(str(W.harm_by.get(f.hurt[0], "")), Vector2(x + 161, 77), 16, Color(CREAM, a), 0.0)
	var y := 112.0
	for id: String in game.players:                              # the others: face and hearts
		if id == game.link.me: continue
		var q: Dictionary = game.players[id]; var all := int(data.d.rules.crew.hearts); pen.pic(q.who, Vector2(x + 17, y), 40, Color.WHITE if not q.off else Color(0.5, 0.45, 0.6)); if q.off: pen.pic("v_haul", Vector2(x + 51, y), 28, Color.WHITE, pen.live(5.0, 6.0))
		elif q.hearts < all: pen.pic("heart", Vector2(x + 48, y + 3), 20.0 + (3.0 * sin(pen.t * 14.0) if q.hearts < 2 else 0.0)); pen.say(str(q.hearts), Vector2(x + 48, y + 3), 15, CREAM)      # how many are left, only once one is gone
		y += 40.0
func _purse(w: Vector2) -> void:
	var x: float = w.x - f.safe - 60.0; var s := str(_coins); var l: float = pen.wide(s, 21.0); pen.say(s, Vector2(x, 31), 21.0 + 7.0 * _bump, GOLD if _bump > 0.3 else CREAM, 1.0); pen.pic("cog" if S.phase == "home" else "coin", Vector2(x - l - 19.0, 30), 29.0 + 7.0 * _bump)
	if f.btn.has("pause"): f.pill("pause")
func _top(w: Vector2) -> void:                                    # the middle of the upper edge: one thing at a time
	var c := w.x * 0.5; var busy: bool = f.note[1] > 0.0
	if S.phase == "fight":
		if boss: var k := clampf((boss.hp - boss.soft) / boss.life, 0.0, 1.0); pen.part("bar", Rect2(c - 130, 12, 290, 26)); pen.part("fill", Rect2(c - 104, 17, maxf(11.0, 258.0 * k), 15), RED); pen.pic("aunt", Vector2(c - 132, 27), 52, Color.WHITE, pen.live(4.0, 2.0))
		else:                                                     # the line through this fight: a sleeper for every wave, she is on it
			var n: int = maxi(1, data.d.fights.fights[data.id("fights", S.fight[0])].waves.size() + (1 if S.fight[3] else 0)); var z := 22.0; var l: float = z * n; var x0: float = w.x - f.safe - 156.0 - l; pen.along("crayon", Vector2(x0 - 6, 31), Vector2(x0 + l + 4, 31), 6.0, INK)      # beside the purse: in the middle stand the foes of the far side
			for i in n: var p := Vector2(x0 + z * (i + 0.5), 31); pen.pic("stick_knob", p, 11, GOLD if i < S.fight[2] else Color(Pen.PALE, 0.9))
			var k: float = clampf(S.fight[2], 0, n); _rail = lerpf(_rail, k, 0.06) if absf(_rail - k) < 2.0 else k; pen.pic("start", Vector2(x0 + l + 13, 24), 24); pen.pic("engine", Vector2(x0 + z * (_rail - 0.5) + 2.0, 25), 24, Color.WHITE, pen.live(6.0))
	if busy: return
	if f.shown[3] > 0.0: _card(w, f.shown[0], f.shown[1], f.shown[2]); return
	var t: Array = game.me.target.get("stand", []); if t and t[1] not in ["go", "crew", "sign", "shed"]:
		var g := goods(t[1], t[4], t[5]); if g: _card(w, g[0], g[1] + (" x%d" % t[5] if t[1] == "ammo" else " +%d" % t[5] if t[1] == "mend" else ""), g[2], t[6], "cog" if t[1] == "unlock" else "coin"); return
	if S.phase == "loot" and S.stands.any(func(q: Array) -> bool: return not q[7] and q[1] != "ammo"): pen.say(W.pages.one, Vector2(c, 34), 24, GOLD)
	elif S.phase == "home" and game.link.code and f.page == "" and game.count() < 2: f.ticket(Vector2(c, 36), W.pages.share)
var boss: Object = null
var _rail := 0.0
func _card(w: Vector2, picture: String, name_: String, line: String, price := 0, in_ := "coin", top := 6.0) -> void:
	var l: float = maxf(pen.wide(name_, 20.0) + (54.0 if price else 0.0), pen.wide(line, 15.0, false)); var all := l + 78.0; var x := clampf(w.x * 0.5 - all * 0.5, f.safe + 202.0, w.x - f.safe - 150.0 - all); pen.part("card", Rect2(x, top, all, 58)); pen.pic(picture, Vector2(x + 34, top + 29), 50, Color.WHITE, pen.live(7.0)); var y := top + (18.0 if line else 29.0)
	pen.say(name_, Vector2(x + 64, y), 20, INK, 0.0, true, 0.0); if line: pen.say(line, Vector2(x + 64, top + 40), 15, INK, 0.0, false, 0.0)
	if price: pen.pic(in_, Vector2(x + all - 50, y), 20); pen.say(str(price), Vector2(x + all - 36, y), 18, INK if price <= _coins else RED, 0.0, true, 0.0)
# ------------------------------------------------------------------ thumbs
func _learnt(d: String) -> bool: return f.known.has(d)
func _buttons(w: Vector2) -> void:
	var me: RefCounted = game.me; var inp: Node = game.input; var a: Array = f.act_at(); var b: Array = f.swing_at(); var on: bool = inp.held("act"); var job: String = me.target.get("job", ""); var gun: bool = me.at >= 0; var word: String = me.label() if not gun else W.buttons.aim if not on else W.buttons.fire
	if inp.stick: pen.pic("stick_base", inp.stick[0] / f.u, 104); pen.pic("stick_knob", inp.stick[1] / f.u, 50)
	elif inp.finger and not _learnt("take") and S.phase != "map": pen.pic("stick_base", Vector2(f.safe + 92, w.y - 84), 104, Color(1, 1, 1, 0.8)); pen.pic("stick_knob", Vector2(f.safe + 92 + 22.0 * sin(pen.t * 3.0), w.y - 84), 50); pen.say(W.first.move, Vector2(f.safe + 92, w.y - 20), 17)
	if me.off > 0.0: pen.pic("v_haul", a[0], 92, Color.WHITE, sin(pen.t * 4.0) * 8.0); pen.say(str(ceili(me.off)), a[0], 34); pen.say(W.warn.off, Vector2(a[0].x - 62, a[0].y + 4), 18, CREAM, 1.0); return
	var p := "" if word == "" else ("v_bang" if on else "v_aim") if gun else str(JOBS.get(job, "v_take"))
	if me.target.has("ammo"): p = data.id("ammo", me.target.ammo)
	elif me.target.has("bun"): p = "v_eat"
	elif me.target.has("nest"): p = "henhouse"
	elif me.target.has("friend"): p = "v_pass"
	elif me.target.has("stand"): var s: Array = me.target.stand; p = {"go": "v_go", "crew": "v_swap", "sign": "tick", "shed": "tick", "express": "tick"}.get(s[1], "v_buy" if s[6] > 0 else "v_take")
	if p != _act[0]: _act = [p, 0.0]
	var pop := 1.0 + 0.22 * maxf(0.0, 1.0 - _act[1] * 7.0); var r: float = a[1] * (0.92 if on else 1.0); pen.pic("disc_idle" if p == "" else "disc_red" if gun and on else "disc_gold", a[0], r * 2.14)
	var new_: bool = p != "" and not _learnt(LEARN.get(job, "take") if not gun else "fire"); if p: pen.pic(p, a[0] - Vector2(0, 9.0 if new_ else 0.0), (62.0 if new_ else 74.0) * pop * r / a[1], Color.WHITE, pen.live(8.0) if not on else pen.live(8.0, 3.0))
	if new_ or job in ["lift_gun", "uncouple"]: pen.say(word, a[0] + Vector2(0, 33), 17 if word.length() < 7 else 14, CREAM)
	if gun: var wait: float = me.ready_in(); if wait > 0.0: f.draw_arc(a[0] * f.u, r * 0.98 * f.u, -PI / 2, -PI / 2 + TAU, 36, INK, 10.0 * f.u, true); f.draw_arc(a[0] * f.u, r * 0.98 * f.u, -PI / 2, -PI / 2 + TAU * (1.0 - wait), 36, CREAM, 6.0 * f.u, true)
	if me.progress > 0.0: f.draw_arc(a[0] * f.u, r * 0.98 * f.u, -PI / 2, -PI / 2 + TAU, 36, INK, 11.0 * f.u, true); f.draw_arc(a[0] * f.u, r * 0.98 * f.u, -PI / 2, -PI / 2 + TAU * me.progress, 36, Pen.GREEN, 7.0 * f.u, true)
	var need := _need_swing(); pen.pic("disc_red" if need and fmod(pen.t, 0.24) < 0.15 else "disc_cream", b[0], b[1] * (1.9 if me._swing >= 0.0 else 2.14)); pen.pic("v_shovel", b[0] - Vector2(0, 0.0), 52, Color.WHITE, -60.0 * clampf(me._swing * 5.0, 0.0, 1.0) if me._swing >= 0.0 else pen.live(9.0))
	if gun and on and inp.finger: var d: Vector2 = inp.drag.limit_length(96.0); if d.length() > 8.0: for i in 4: pen.pic("stick_knob", a[0] + d * (0.25 * (i + 1)), 12.0 + 6.0 * i if i < 3 else 36.0)
	_hint(w, a[0], b[0], job, gun, on, need)
func _hint(w: Vector2, a: Vector2, b: Vector2, job: String, gun: bool, on: bool, need: bool) -> void:      # one at a time, when it can be done this moment, until it has been done once; before that an arrow shows the place
	if S.phase not in ["fight", "loot"]: return
	var me: RefCounted = game.me; var h := ""; var at := a; var there: Variant = null; var d: RefCounted = game.deck
	if S.phase == "loot": if _learnt("picked") or not need: return
	if S.phase == "loot": h = "pick"; at = b
	elif need and not _learnt("swat"): h = "swing"; at = b
	elif gun and not _learnt("fire"): h = "aim"
	elif job == "mend" and not _learnt("mend"): h = "mend"
	elif job == "coal" and not _learnt("coal") and (_learnt("fire") or S.heat() == "cold"): h = "coal"
	elif job == "load" and not _learnt("load"): h = "load"
	elif job == "take" and me.target.has("ammo") and not _learnt("take"): h = "take"
	elif gun: pass
	elif me.held and not _learnt("load"): there = _nearest(me, range(S.guns.size()).filter(func(i: int) -> bool: return S.guns[i][1] >= 0).map(func(i: int) -> Vector3: return game.gun_p(i) + Vector3(0, 2.1, 0)))
	elif me.held.is_empty() and not _learnt("take"): there = _nearest(me, d.places.filter(func(q: Dictionary) -> bool: return str(q.what).begins_with("bin")).map(func(q: Dictionary) -> Vector3: return q.p + Vector3(0, 1.5, 0)))
	elif S.holes and not _learnt("mend") and _learnt("fire"): there = Vector3(S.holes[0][1], 2.2, S.holes[0][2])
	elif S.heat() == "cold" and not _learnt("coal"): there = d.place("firebox").p + Vector3(0, 2.0, 0)
	if there != null: pen.pic("foe_arrow", game.picture.on_glass(there) / f.u - Vector2(0, 8.0 + 9.0 * absf(sin(pen.t * 4.0))), 30, GOLD, 90.0)
	if h == "": return
	var t: String = W.first[h]; var l: float = pen.wide(t, 21.0); var p := Vector2(at.x - (at.x - b.x) - 62.0 - l * 0.5 - 30.0, w.y - 34.0) if at == a else Vector2(b.x - 84.0 - l * 0.5, w.y - 30.0)
	if at == a and h == "aim" and on: p.y -= 20.0
	pen.part("swash", Rect2(p.x - l * 0.5 - 20, p.y - 17, l + 40, 34), Color(1, 1, 1, 0.92)); pen.say(t, p, 21, CREAM, 0.5, true, 0.0); pen.pic("point", Vector2(p.x + l * 0.5 + 30.0 if at == b else at.x - 84.0, p.y - (4.0 if at == b else 58.0)) + Vector2(3.0 * sin(pen.t * 6.0), 0), 44, GOLD, -50.0 if at == b else -14.0)
func _nearest(me: RefCounted, l: Array) -> Variant:
	var o: Variant = null
	for p: Vector3 in l: if o == null or me._flat(p) < me._flat(o): o = p
	return o
func _need_swing() -> bool:
	var me: RefCounted = game.me; if S.phase == "loot": return S.stands.any(func(q: Array) -> bool: return not q[7] and me._flat(Vector3(q[2], 0, q[3])) < 2.0)
	return me.off <= 0.0 and (game.foes.all.any(func(q: Object) -> bool: return not q.dead and q.aboard() and q.p.distance_to(me.p) < 2.2) or game.foes.throws.any(func(t: Dictionary) -> bool: return t.b.distance_to(me.p) < 1.9 and t.flight - t.t < 0.5))
# ------------------------------------------------------------------ what lies there to be had
func _stands(w: Vector2) -> void:
	if S.phase not in ["home", "stop", "loot"]: return
	var signs := []; var mine: Array = game.me.target.get("stand", []); var off: float = S.plat - game.dist if S.phase != "loot" else 0.0; var l := []
	for s: Array in S.stands: if not s[7] and not (s[1] == "unlock" and S.unlocks.has(s[4])): l.append(s)
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[3] < b[3])
	for s: Array in l:
		var near: bool = not mine.is_empty() and mine[0] == s[0]
		match s[1]:
			"go":
				if not near: var p := _on(Vector3(s[2], 3.9, s[3])); pen.pic("v_go", p + Vector2(0, -6.0 + 3.0 * sin(pen.t * 5.0)), 44, Color.WHITE, pen.live(10.0, 2.0))
				continue
			"crew":
				if not near: pen.pic("v_swap", _on(Vector3(s[2] + off, 3.2, s[3])), 40, Color.WHITE, pen.live(11.0))
				continue
			"sign", "shed": signs.append([s, near]); continue
		var g := goods(s[1], s[4], s[5]); if g.is_empty(): continue
		var p := _on(Vector3(s[2] + off, 2.55 if S.phase != "home" else 3.0, s[3])); var z: float = (74.0 if S.phase == "loot" else 60.0) + (12.0 if near else 0.0); var up := 4.0 * sin(pen.t * 2.4 + s[0] * 1.7)
		if S.phase == "home" and not near: z = 46.0
		if S.phase == "loot": p.y -= 34.0 * clampf(2.2 - game.me._flat(Vector3(s[2], 0, s[3])), 0.0, 1.0)      # makes room for who comes near
		if S.phase == "loot" or s[5] == 2 and s[1] == "trinket": pen.pic("shine", p + Vector2(0, up), z * 1.9, Color(GOLD if s[5] != 2 or s[1] != "trinket" else Color.WHITE, 0.85), pen.t * 24.0)
		var real: bool = S.phase != "loot"; if real: p = _on(Vector3(s[2] + off, 1.6, s[3])) if s[1] != "unlock" else _on(Vector3(s[2] + off, 1.2, s[3] + 1.1)) - Vector2(0, 30); z = 30.0      # the thing itself stands there
		else: pen.pic(g[0], p + Vector2(0, up), z, Color.WHITE, pen.live(s[0]) if near else 0.0)
		if s[1] == "ammo" and s[5] > 1: pen.say("x%d" % s[5], p + Vector2(z * 0.45, z * 0.34 + up), 17, CREAM)
		elif s[1] == "mend": pen.say("+%d" % s[5], p + Vector2(z * 0.45, z * 0.34 + up), 17, CREAM)
		if s[6]: _price(p + Vector2(0, z * 0.5 + 15.0), s[6], "cog" if s[1] == "unlock" else "coin", s[6] <= _coins)
		if s[1] == "express": pen.pic("tick" if s[5] else "cross", p + Vector2(20, 14), 24)
	if signs: _signs(signs, off, w)
func _on(p: Vector3) -> Vector2: return game.picture.on_glass(p) / f.u
func _price(p: Vector2, n: int, picture: String, can: bool) -> void:
	var l: float = pen.wide(str(n), 18.0); pen.part("pill_cream" if can else "card_dark", Rect2(p.x - l * 0.5 - 21, p.y - 13, l + 40, 27)); pen.pic(picture, Vector2(p.x - l * 0.5 - 5, p.y), 21); pen.say(str(n), Vector2(p.x + 9, p.y), 18, INK if can else Color("#ff9a8a"), 0.5, true, 0.0)
func _signs(l: Array, off: float, w: Vector2) -> void:      # boards with the words of the choice and, in pictures, what it takes and gives; side by side however long the words are
	var o := []; var all := 0.0
	for e: Array in l:
		var s: Array = e[0]; var q: Dictionary = data.d.map.shed.choose_one[s[4]] if s[1] == "shed" else _stranger_().choices[s[4]]; var g := gives(q.does, int(q.get("cost", 0))); var wide := 0.0; for x: Array in g: wide += (34.0 if x[0] else 0.0) + (pen.wide(x[1], 16.0) + 5.0 if x[1] else 0.0)
		var z := maxf(wide, pen.wide(q.text, 18.0)) + 26.0; var p := _on(Vector3(s[2] + off, 1.0, s[3])) + Vector2(0, 56); o.append({"board": _on(Vector3(s[2] + off, 2.74, s[3])), "x": p.x, "y": p.y, "foot": p.x, "z": z, "wide": wide, "g": g, "text": q.text, "near": e[1], "can": int(q.get("cost", 0)) <= S.coins}); all += z + 6.0
	o.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.foot < b.foot)
	for n in 12: for i in o.size() - 1: var gap: float = (o[i].z + o[i + 1].z) * 0.5 + 6.0 - (o[i + 1].x - o[i].x); if gap > 0.0: o[i].x -= gap * 0.5; o[i + 1].x += gap * 0.5
	var left := INF; var right := -INF; for q: Dictionary in o: left = minf(left, q.x - q.z * 0.5); right = maxf(right, q.x + q.z * 0.5)
	var push := maxf(0.0, f.safe - left) - maxf(0.0, right - w.x + f.safe)
	for q: Dictionary in o:
		var p := Vector2(q.x + push, minf(q.y, w.y - 128.0) - (4.0 if q.near else 0.0)); var r := Rect2(p.x - q.z * 0.5, p.y - 34, q.z, 68); pen.pic("tail", Vector2(clampf(q.foot, r.position.x + 20, r.end.x - 20), r.position.y - 5), 22, Color.WHITE, 180.0); pen.part("card_gold" if q.near else "card", r)
		pen.say(q.text, Vector2(p.x, p.y - 17), 18, INK if q.can else Color("#9a7a8a"), 0.5, true, 0.0); var x: float = p.x - q.wide * 0.5
		var main: Array = q.g.filter(func(e: Array) -> bool: return e[0] != "" and not str(e[1]).begins_with("-")); pen.pic(main[0][0] if main else "unknown", q.board, 48 if q.near else 42)
		for g: Array in q.g:
			if g[0]: pen.pic(g[0], Vector2(x + 16, p.y + 12), 31); x += 34.0
			if g[1]: pen.say(g[1], Vector2(x, p.y + 13), 16, INK if q.can or g[0] != "coin" else RED, 0.0, true, 0.0); x += pen.wide(g[1], 16.0) + 5.0
func _stranger_() -> Dictionary: return data.d.encounters.encounters.get(Run.map_(data, S.run[0])[S.run[1]].enc, {"choices": []}) if S.run else {"choices": []}
func _stranger() -> void:                                         # who lives here, and the one sentence he has
	var k := ""; var says := ""
	if S.phase == "home":
		if f.phase_t > 6.0 or f.page != "" or game.link.code: return
		k = "dobbin"; says = W.stops.home.says
	elif S.phase == "stop":
		if S.speed > 0.6 and absf(S.plat - S.dist) > 6.0: return
		var n: Dictionary = Run.map_(data, S.run[0])[S.run[1]]
		match n.kind:
			"shop": k = "lint"; says = W.stops.shop.says
			"shed": k = "rivet"; says = W.stops.shed.says
			_: k = n.enc; says = str(_stranger_().get("says", ""))
	else: return
	if f.speech[1] > 0.0: says = f.speech[0]
	elif S.phase == "stop" and k not in ["lint", "rivet"] and not S.stands.any(func(q: Array) -> bool: return q[1] == "sign" and not q[7]): says = ""
	var talk: bool = says != "" and (f.speech[1] > 0.0 or S.phase != "stop" or k not in ["lint", "rivet"] or S.t < 9.0); if not talk and S.phase == "home": return
	var at: Vector2 = f.w * 0.5 + Vector2(-134, 0); at.y = f.w.y - 46.0; var l: float = pen.wide(says, 18.0) if talk else 0.0; var two: bool = l > 226.0; if two: l = l * 0.5 + 26.0
	if talk: var r := Rect2(at.x + 60, at.y - (34 if two else 24), l + 32, 60 if two else 42); pen.pic("tail", Vector2(r.position.x - 1, at.y + 2), 24, Color.WHITE, 62.0); pen.part("card", r); f.lines(says, Vector2(r.get_center().x, r.get_center().y - (11.0 if two else 0.0)), 18, l + 6.0, INK, 0.0, true)
	pen.pic(k, at, 88.0 + (2.0 * sin(pen.t * 11.0) if f.speech[1] > 2.5 else 0.0), Color.WHITE, 1.2 * sin(pen.t * 1.7))
# ------------------------------------------------------------------ over the world
func _arrows(w: Vector2) -> void:                                 # who is out of the picture: his face on a point that shows where
	if S.phase != "fight": return
	var n := 0
	for q: Object in game.foes.all:
		if q.dead or q.aboard() or n > 5 or (q.soft >= q.hp and q.soft > 0.0): continue
		var p: Vector2 = _on(q.at() + Vector3(0, q.size * 0.5, 0)); if Rect2(Vector2.ZERO, w).grow(-6.0).has_point(p): continue
		var hot: bool = q.act in ["wind", "blow"]; n += 1; _edge(w, p, FOE.get(q.kind, "bumpkin"), RED if hot else GOLD, 1.25 + 0.15 * sin(pen.t * 18.0) if hot else 1.0)
	for id: String in game.players:
		var q: Dictionary = game.players[id]; if id == game.link.me or q.off: continue
		var p := _on(q.p + Vector3(0, 1.0, 0)); if not Rect2(Vector2.ZERO, w).has_point(p): _edge(w, p, q.who, Pen.ICE, 1.0)
		elif game.time - f.since.get(id, -9.0) < 2.5: pen.say(data.who(q.who).name, _on(q.p + Vector3(0, 2.7, 0)), 17, Pen.ICE)
func _edge(w: Vector2, p: Vector2, picture: String, col: Color, k: float) -> void:
	var c := w * 0.5; var d := (p - c).normalized(); var t := minf((c.x - 30.0) / maxf(absf(d.x), 0.01), (c.y - (30.0 if d.y > 0.0 else 74.0)) / maxf(absf(d.y), 0.01)); var q := c + d * t
	pen.pic("foe_arrow", q + d * 17.0 * k, 26.0 * k, col, rad_to_deg(d.angle())); pen.pic(picture, q - d * 5.0, 34.0 * k, Color.WHITE, pen.live(q.x))
func _numbers() -> void:                                          # BAM!, +12 and the like: fx says what and where
	for q: Array in game.fx.shown: var t: float = q[2]; var a := clampf((0.9 - t) * 4.0, 0.0, 1.0); pen.say(q[0], _on(q[1]) - Vector2(0, 46.0 * (1.0 - exp(-t * 4.0))), q[4] * 1.15 * (1.0 + 0.5 * maxf(0.0, 1.0 - t * 8.0)), Color(q[3], a))
# ------------------------------------------------------------------ the last page
func _last(w: Vector2) -> void:
	var won: bool = S.phase == "won"; var c := w.x * 0.5; var t: float = f.phase_t; var k := clampf(t * 4.0, 0.0, 1.0); var big := 1.0 + 1.2 * (1.0 - k) * (1.0 - k); var y := 52.0
	pen.rect(Rect2(0, 0, w.x, 104), Color(INK, 0.62 * k)); pen.rect(Rect2(0, w.y - 148, w.x, 148), Color(INK, 0.72 * k)); var s: String = W.shout.won if won else W.shout.lost; var l: float = pen.wide(s, 48.0)
	pen.pic("aunt" if won else "gulp", Vector2(c - l * 0.5 - 50, y - 4), 92.0 * big, Color(1, 1, 1, k), pen.live(1.0, 3.0) if won else 6.0 * sin(pen.t * 5.0)); pen.say(s, Vector2(c + 8, y - 12), 48.0 * big, Color(GOLD if won else Color("#c8a6f0"), k)); if t > 0.5: pen.say(f.end_[0], Vector2(c + 8, y + 28), 17, CREAM, 0.5, false)
	var o: Array = f.deeds.honours(game); var n := o.size(); var bw := minf(196.0, (w.x - f.safe * 2.0) / maxf(n, 1))
	for i in n:
		var a := clampf((t - 0.8 - i * 0.3) * 4.0, 0.0, 1.0); if a <= 0.0: continue
		var q: Array = o[i]; var x := c + (i - (n - 1) * 0.5) * bw; var r := Rect2(x - bw * 0.5 + 4, w.y - 136 + 30.0 * (1.0 - a), bw - 8, 72); pen.part("card_gold" if q[0] == game.link.me and n > 1 else "card", r, Color(1, 1, 1, a)); pen.pic(q[1], Vector2(r.position.x + 36, r.position.y + 34), 62, Color(1, 1, 1, a), pen.live(i)); pen.pic(DEED[q[2]], Vector2(r.position.x + 62, r.position.y + 57), 27, Color(1, 1, 1, a))
		var tx := r.position.x + 80.0; var room := r.size.x - 90.0; var d: String = W.deeds[q[2]]; if d.contains("%d"): d = d % q[3]
		var nm: String = data.who(q[1]).name; pen.say(nm, Vector2(tx, r.position.y + 22), minf(19.0, 19.0 * room / pen.wide(nm, 19.0)), Color(INK, a), 0.0, true, 0.0); pen.say(d, Vector2(tx, r.position.y + 46), minf(16.0, 16.0 * room / pen.wide(d, 16.0, false)), Color(INK, a), 0.0, false, 0.0)
	var e := clampf((t - 1.2 - n * 0.3) * 3.0, 0.0, 1.0); if e <= 0.0: return
	var bad: bool = f.end_[1] != "" and not won; var cx := c - 110.0 if bad else c + 6.0; var cy := w.y - 34.0; pen.pic("cog", Vector2(cx - 40, cy), 42, Color(1, 1, 1, e), pen.t * 30.0); pen.say("+%d" % roundi(S.cogs * clampf((t - 1.5) * 0.9, 0.0, 1.0)), Vector2(cx - 12, cy), 32, Color(GOLD, e), 0.0)
	if bad: var b: String = str(W.blame) % W.harm_by.get(f.end_[1], ""); var bl: float = pen.wide(b, 18.0); var bx := c + 90.0; var by := cy; pen.pic(HARM.get(f.end_[1], "v_bang"), Vector2(bx - bl * 0.5 - 8, by), 40, Color(1, 1, 1, e), pen.live(5.0, 3.0)); pen.say(b, Vector2(bx + 20, by), 18, Color(CREAM, e), 0.5)
