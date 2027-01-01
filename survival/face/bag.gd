extends RefCounted
## Pockets, pack, chest, somebody else's pack, pot, farm bed, ring on the ground, and the card of one thing. Everything can be tapped, and dragged from anywhere to anywhere; dragged onto the land it lies there.
##   stack_at(spot) -> what lies there      dropped(from, to, place, inside a page)      tap(long, i) a pocket      tap_pack(long)      facts(kind, against) -> [[words, tone], ...] the real differences in few words
const LEFT := ["head", "body", "hands"]
const RIGHT := ["hand", "off", "feet"]
const GHOST := {"head": "thatch_hat", "body": "jerkin", "hands": "hide_gloves", "off": "lid", "feet": "hide_boots", "hand": "axe", "pack": "pack"}
var face: Node
var game: Node
var k: RefCounted
var look := ""                                                  # what the right board of the pack page tells of
func opened(n: String, _t: Object) -> void: if n == "pack": look = ""
func sig() -> Array:
	var t: Object = face.thing; var P: RefCounted = game.me.pockets; var o := [Array(game.me.meters.values()).map(func(v: float) -> int: return int(v)) if face.page == "pack" else 0, P.changed if face.page != "item" else _kinds(), look, face.p.hud.bar_top, int(face.beat * 4.0) if face.page in ["pot", "bed"] else int(game.world.clock * 0.1)]
	if t: o.append(t.kind); o.append(str(t.d.get("bag", t.d.get("in", []))) + str(t.d.get("muck", "")))
	if face.page == "pot" and t and t.kind == "ring_laid": o.append(str(game.folk.ring))
	return o
func _kinds() -> String: var s: Variant = _at(face.sel); return "-" if s == null else "%s%d" % [s[0], s[1]]
func _at(i: int) -> Variant: var l: Array = game.me.pockets.slots; return l[i] if i >= 0 and i < l.size() else null
func _bag() -> Array: return face.thing.d.get("bag", []) if face.thing else []
func _open() -> Object: return face.thing if face.page in ["chest", "pot", "bed"] else null
# ------------------------------------------------------------------ fingers
func stack_at(n: String) -> Variant:
	var P: RefCounted = game.me.pockets; if game.state != "play" or game.me.dead: return null
	if n.begins_with("slot"): return _at(int(n.substr(4)))
	if n.begins_with("worn_"): return P.worn.get(n.substr(5))
	if n in ["hand", "pack"]: return P.worn[n]
	if n.begins_with("in"):
		var i := int(n.substr(2)); var l: Array = _bag(); if face.page == "chest": return [game.data.kind(l[i][0]), l[i][1], l[i][2], l[i][3]] if i < l.size() and l[i] else null
		if face.page == "pot": var q := _three(); return [q[i], 1, 0.0, 0.0] if i < q.size() and q[i] != "" else null
	return null
func worn_of(n: String) -> String: return n.substr(5) if n.begins_with("worn_") else n if n in ["hand", "pack"] else ""
func _line(s: Array) -> Array: return [game.data.no(s[0]), s[1], s[2], s[3]]
func give(i: int, n := 999, place := -1) -> void:                # into what stands open
	var t := _open(); var s: Variant = _at(i); if t == null or s == null: return
	if face.page == "pot" and t.kind == "ring_laid": if game.folk.ring_put(place if place >= 0 else _three().find(""), i) == false: face.no(); return
	if face.page == "pot":
		if t.kind != "pot" or not game.data.item(s[0]).has("pot"): face.no(); return
		n = 1
	if face.page == "bed":
		var feeds: bool = game.data.item(s[0]).get("feeds_bed", false); if not feeds and (t.kind != "farm_bed" or not game.data.item(s[0]).get("bed", false)) or feeds and int(t.d.get("muck", 0)) >= int(t.def.muck.uses): face.no(); return
		n = 1
	var q: Variant = game.me.pockets.cut(i, n); if q: game.ask(["in", t.id, _line(q), place]); game.sound.play("drop" if face.page != "bed" else "dig", t.p, 0.7)
	if face.page == "pot" and _three().filter(func(a: String) -> bool: return a != "").size() >= 2 and t.kind == "pot": face.p.hud.mark[1] = 0.0
func out(i: int, n := 999) -> void:
	var t: Object = face.thing; if t == null: return
	if t.kind == "ring_laid" and face.page == "pot": game.ask(["out", t.id, i]); return
	game.ask(["out", t.id, i, n]); game.sound.play("take", null, 0.7)
func tap(long: bool, i: int) -> void:
	var me: RefCounted = game.me; var s: Variant = _at(i); if s == null: if face.page == "item": face.page = ""
	if s == null: return
	me.last = i; if long: face.page = "item" if face.page in ["", "item"] else face.page; face.sel = i; look = s[0]; return
	if me.target.get("verb", "") == "gift": return               # the hand is held out: it is only chosen
	if _open(): give(i); return
	if face.page == "pack": look = s[0]
	if face.page == "item": face.page = ""; face.sel = -1
	if me.word(i) == "": face.page = "item" if face.page == "" else face.page; face.sel = i; return
	me.use(i)
func tap_pack(long: bool) -> void:
	if not long: face.toggle("pack") if face.page in ["", "pack"] else face.open("pack")
	elif game.me.pockets.worn.pack: game.me.throw_pack()
func dropped(from: String, to: String, at: Vector2, inside: bool) -> void:
	var me: RefCounted = game.me; var P: RefCounted = me.pockets; if stack_at(from) == null or from == to: return
	var w := worn_of(from); var v := worn_of(to)
	if from.begins_with("in"):
		if to == "" and inside: return
		out(int(from.substr(2))); return
	if from.begins_with("slot"):
		var i := int(from.substr(4)); var s: Array = _at(i)
		if to.begins_with("slot"): _put(i, int(to.substr(4))); return
		if v != "" and game.data.item(s[0]).get("slot", "") == v: P.put_on(i); _fit(); game.sound.play("open", null, 0.6); return
		if v != "": return
		if to.begins_with("in"): give(i, 999, int(to.substr(2))); return
		if inside and _open(): give(i); return
		if not inside: lay(P.cut(i), at)
		return
	if w == "" or v != "" or to == "" and inside: return
	if w == "pack": me.throw_pack(); return
	if to == "": lay(P.take_off(w), at); _fit(); return
	if not to.begins_with("slot"): return
	var j := int(to.substr(4))
	if _at(j) == null: P.slots[j] = P.take_off(w); _fit()
	elif game.data.item(_at(j)[0]).get("slot", "") == w: P.put_on(j); _fit()
	else: me.let_go_worn(w)
func _fit() -> void: for r: Array in game.me.pockets.fit(): game.me._lay(r)
func _put(i: int, j: int) -> void:                              # onto its like: together; else they change places
	var P: RefCounted = game.me.pockets; if j >= P.slots.size(): return
	var a: Array = P.slots[i]; var b: Variant = P.slots[j]; var most: int = P.most(a[0])
	if b and b[0] == a[0] and b[1] < most and absf(a[2] - b[2]) < 0.5: var n := mini(a[1], most - b[1]); var c: Array = P.cut(i, n); b[3] = (b[3] * b[1] + c[3] * n) / (b[1] + n); b[1] += n; P.changed += 1
	else: P.swap(i, j)
	game.sound.play("tap", null, 0.3)
func lay(s: Variant, at: Vector2) -> void:                      # where the finger let go, as far as an arm throws
	if s == null: return
	var me: RefCounted = game.me; var g: Variant = game.eye.ground(game.picture, game.country, at); var d := Vector2(sin(me.yaw), cos(me.yaw)) * 1.0
	if g is Vector3: d = (Vector2(g.x, g.z) - Vector2(me.p.x, me.p.z)).limit_length(2.6)
	game.ask(["drop", _line(s), me.p.x + d.x, me.p.z + d.y]); game.sound.play("drop", me.p)
func sort() -> void:                                            # alike together, tools first, then food, then the rest; the pockets stay pockets
	var P: RefCounted = game.me.pockets; var n: int = P.own(); var l: Array = P.slots.slice(n).filter(func(s: Variant) -> bool: return s != null); var order := ["tool", "arm", "wear", "care", "oil", "food", "part", "raw"]
	for i in range(l.size()): for j in range(l.size() - 1, i, -1): if l[i][0] == l[j][0] and l[i][1] < P.most(l[i][0]) and absf(l[i][2] - l[j][2]) < 0.5: var c := mini(l[j][1], P.most(l[i][0]) - l[i][1]); l[i][3] = (l[i][3] * l[i][1] + l[j][3] * c) / (l[i][1] + c); l[i][1] += c; l[j][1] -= c; if l[j][1] <= 0: l.remove_at(j)
	l.sort_custom(func(a: Array, b: Array) -> bool: return [order.find(game.data.item(a[0]).get("kind", "")), a[0]] < [order.find(game.data.item(b[0]).get("kind", "")), b[0]]); for i in P.slots.size() - n: P.slots[n + i] = l[i] if i < l.size() else null
	P.changed += 1; game.sound.play("page", null, 0.6)
func split(i: int) -> void:
	var P: RefCounted = game.me.pockets; var s: Variant = _at(i); if s == null or s[1] < 2: return
	var j: int = P.slots.find(null); if j < 0: face.no(); return
	P.slots[j] = P.cut(i, s[1] / 2); P.changed += 1; game.sound.play("tap")
func alike() -> void:                                           # into the chest what it already holds some of
	var t: Object = face.thing; var P: RefCounted = game.me.pockets; var has := {}; for q: Variant in _bag(): if q: has[game.data.kind(q[0])] = true
	var l := []; for i in P.slots.size(): if P.slots[i] and has.has(P.slots[i][0]): l.append(_line(P.cut(i)))
	if l: game.ask(["ins", t.id, l]); game.sound.play("drop", t.p)
	else: face.no()
# ------------------------------------------------------------------ what a thing does, in few words; against: what one has on there now
func facts(kind: String, against := "") -> Array:
	var D: RefCounted = game.data; var i: Dictionary = D.item(kind); var a: Dictionary = D.item(against); var o := []
	var cmp := func(x: float, y: float, more := true) -> int: return 0 if against == "" or absf(x - y) < 0.001 else 1 if (x > y) == more else -1
	if i.has("harm") or i.get("slot", "") == "hand":
		var b: Dictionary = D.blow(kind); var c: Dictionary = D.blow(against); o.append(["Hits %d" % int(b.harm), cmp.call(float(b.harm), float(c.harm))]); o.append([("Quick" if b.every <= 0.52 else "Slow" if b.every >= 0.8 else "Steady") + ", " + ("long reach" if b.reach >= 2.1 else "short reach" if b.reach <= 1.5 else "arm's reach"), cmp.call(float(b.reach), float(c.reach))])
		if float(b.get("guard", 0)) > 0.0: o.append(["Guards %d%%" % int(100 * b.guard), cmp.call(float(b.guard), float(c.get("guard", 0)))])
	elif i.has("guard"): o.append(["Guards %d%%" % int(100 * i.guard), cmp.call(float(i.guard), float(a.get("guard", 0)))])
	if i.has("does"): o.append([{"chop": "Fells trees", "mine": "Breaks stone", "dig": "Digs"}.get(i.does, str(i.does).capitalize()), 0])
	if float(i.get("stops", 0)) > 0.0: o.append(["Stops %d%%" % int(100 * i.stops), cmp.call(float(i.stops), float(a.get("stops", 0)))])
	if i.has("light"): o.append(["Light for %d min" % maxi(1, roundi(float(i.get("burn_time", 60)) / 60.0)), 0])
	if i.has("more_slots"): o.append(["%d places" % int(i.more_slots), cmp.call(float(i.more_slots), float(a.get("more_slots", 0)))])
	if float(i.get("poise", 0)) >= 8.0: o.append(["Keeps you standing" if i.poise >= 20 else "Steadies you", 0])
	if float(i.get("speed", 1)) != 1.0: o.append(["Fast feet" if i.speed > 1.0 else "Heavy feet", 1 if i.speed > 1.0 else -1])
	if float(i.get("quiet", 1)) < 1.0: o.append(["Quiet", 1])
	if float(i.get("loud", 1)) > 1.05: o.append(["Loud", -1])
	if float(i.get("warm", 0)) > 0.0: o.append(["Warm", 0])
	if i.get("burns", false): o.append(["Burns well. Sadly", -1])
	for f: String in i.get("fools", {}): o.append(["Fools the " + f if f != "hand" else "The Hand hesitates", 1])
	if i.has("food"):
		var w := []; for q in 3: if int(i.food[q]) != 0: o.append(["%+d" % int(i.food[q]), 1 if i.food[q] > 0 else -1, ["hunger", "health", "mind"][q]])
	if i.has("heals"): o.append(["Heals %d" % int(i.heals), 1])
	if i.has("wakes_friend"): o.append(["Wakes who is down", 1])
	if i.has("fuel") and i.get("kind", "") in ["raw", "part"]: o.append(["Burns " + ("long" if i.fuel >= 40 else "a while" if i.fuel >= 14 else "briefly"), 0])
	if i.has("oil"): o.append(["For a blade", 0])
	if i.has("weight") or D.load_of(kind) >= 4.0: o.append(["Heavy", -1])
	return o
func tell(s: Control, kind: String, r: Rect2, most := 6, big := false) -> float:      # a name, its sentence, its facts; -> how low it came
	var D: RefCounted = game.data; var i: Dictionary = D.item(kind); s.say(D.name(kind), r.position + Vector2(0, 11), 19, {"f": "head", "w": r.size.x}); var y := r.position.y + 25.0; var line := str(i.get("line", ""))
	if line != "": y += s.para(line, Vector2(r.position.x, y), r.size.x, 13, {"c": k.DIM}) + 3.0
	var P: RefCounted = game.me.pockets; var w: String = i.get("slot", ""); var on: String = P.on(w) if w != "" and P.on(w) != kind else ""; var x := r.position.x; var n := 0
	for f: Array in facts(kind, on):
		if n >= most: break
		var c: Color = [k.BAD, k.CREAM, k.GOOD][f[1] + 1]; var wide: float = k.wide(f[0], 13) + (22.0 if f.size() > 2 else 0.0) + 12.0; if x + wide > r.end.x + 8.0 and x > r.position.x: x = r.position.x; y += 20.0
		if y > r.end.y - 14.0: break
		if big and f.size() > 2: face.p.hud.glassed(s, f[2], Rect2(x - 2, y - 2, 26, 26), 0.75); s.say(f[0], Vector2(x + 28, y + 11), 18, {"c": c})
		if big and f.size() < 3: s.dot(Vector2(x + 4, y + 11), 3.0, c); s.say(f[0], Vector2(x + 14, y + 11), 15, {"c": c})
		if big: y += 24.0; n += 1; continue
		if f.size() > 2: face.p.hud.glassed(s, f[2], Rect2(x - 2, y, 20, 20), 0.75); s.say(f[0], Vector2(x + 20, y + 10), 13, {"c": c})
		else: s.say(f[0] + ("," if false else ""), Vector2(x, y + 10), 13, {"c": c})
		x += wide; n += 1
	y += 20.0 if n > 0 and not big else 4.0; var for_ := uses(kind); x = r.position.x - 3.0
	if for_ and y + 30.0 <= r.end.y + 6.0: for id: String in for_: if x + 30.0 <= r.end.x: s.pic(id, Rect2(x, y, 30, 30)); x += 31.0
	return y
func uses(kind: String) -> Array:                               # what one could make of it, as pictures
	var o := []; for q: Dictionary in game.data.recipes: if q.needs.has(kind) and game.making.shown(q) and o.size() < 7: o.append(face.p.make.art(q))
	return o
# ------------------------------------------------------------------ pages
func draw(s: Control) -> void:
	match face.page:
		"item": _card(s)
		"pack": _pack(s)
		"chest": _chest(s)
		"pot": _pot(s)
		"bed": _bed(s)
func _board(w: float, h: float) -> Rect2: var low: float = face.p.hud.bar_top - 8.0; h = minf(h, low - 6.0); var r := Rect2((k.w.x - w) / 2, low - h, w, h); return r
func _card(s: Control) -> void:
	var i: int = face.sel; var q: Variant = _at(i); if q == null: face.page = ""; return
	var at: Rect2 = face.p.hud.bar.spots.get("slot%d" % i, Rect2(k.px / 2, Vector2.ONE)); var x: float = at.get_center().x / k.u; var w: String = game.me.word(i); var fs := facts(q[0]).size(); var h := 92.0 + (18.0 if str(game.data.item(q[0]).get("line", "")) != "" else 0.0) + 20.0 * ceilf(fs / 2.5) + (34.0 if uses(q[0]) else 0.0); var r := Rect2(clampf(x - 125.0, k.safe[0] + 6.0, k.w.x - k.safe[2] - 256.0), face.p.hud.bar_top - h - 8.0, 250, h); s.panel(r)
	tell(s, q[0], Rect2(r.position + Vector2(16, 9), Vector2(218, h - 62)), 6); var y := r.end.y - 52.0; x = r.position.x + 9.0; var wide := 232.0 - (48.0 if q[1] > 1 else 0.0) - 50.0
	if w != "": s.pill("use", Rect2(x, y, wide, 43), w, func() -> void: face.page = ""; game.me.use(i), {"go": true}); x += wide + 4.0
	else: s.pill("use", Rect2(x, y, wide, 43), "Keep", func() -> void: face.page = ""); x += wide + 4.0
	if q[1] > 1: s.pill("split", Rect2(x, y, 44, 43), "", split.bind(i), {"icon": "u_split"}); x += 48.0
	s.pill("dropall", Rect2(x, y, 46, 43), "", func() -> void: game.me.let_go(i); face.page = "", {"icon": "u_drop"})
## The living figure stands in the middle of the glass, with what he wears around him; left what is in the pack, right what it all does
func _pack(s: Control) -> void:
	var me: RefCounted = game.me; var P: RefCounted = me.pockets; var low: float = face.p.hud.bar_top - 8.0; var n: int = P.size() - P.own(); var own: int = P.own(); var x: float = k.safe[0] + 6.0; var y := 6.0; var c: float = k.w.x / 2
	var lw := 204.0; var side := minf(96.0, c - x - lw - 34.0); var h := low - y; var r := Rect2(x, y, lw, h if n > 0 else 84.0); s.panel(r, "panel"); var rows := ceili(n / 4.0); var b := minf(46.0, (h - 74.0) / maxi(3, rows))
	s.slot("worn_pack", Rect2(x + 10, y + 9, 44, 44), P.worn.pack, tap_pack.bind(true), {"kind": "slot_hand", "ghost": "pack"}); var load_: String = me.fight.burden(); s.say({"light": "Light", "laden": "Laden", "groaning": "Groaning"}[load_], Vector2(x + 62, y + 20), 15, {"c": [k.GOOD, k.GOLD, k.BAD][["light", "laden", "groaning"].find(load_)]})
	s.pic("tag", Rect2(x + 60, y + 30, 22, 22)); s.say(str(me.tags()), Vector2(x + 84, y + 42), 15); if n > 0: s.pill("sort", Rect2(x + lw - 56, y + 9, 46, 44), "", sort, {"icon": "u_sort", "isize": 24.0})
	for i in n: s.slot("slot%d" % (own + i), Rect2(x + 10 + (i % 4) * 46.5, y + 60 + i / 4 * b, 44, b - 2), P.slots[own + i], tap.bind(own + i), {"pops": true})
	if n == 0: s.say("No pack. Two hands, some pockets.", Vector2(x + lw / 2, y + 68), 11, {"at": 1, "c": k.DIM})
	var step := minf(64.0, (h - 10.0) / 3.3); var top := y + maxf(6.0, (h - step * 3.0) / 2.0)
	for j in 2:
		for i in 3: var w: String = [LEFT, RIGHT][j][i]; var q := Rect2(c + (-side - 24.0 if j == 0 else side - 24.0), top + i * step, 48, 48); s.slot("worn_" + w, q, P.worn[w], _off.bind(w), {"kind": "slot_hand", "ghost": GHOST[w]})
	var rx: float = k.w.x - k.safe[2] - 6.0 - lw; var q := Rect2(rx, y, lw, h); s.panel(q, "panel2"); var m := look
	if m != "" and not game.data.item(m).is_empty(): s.pic("glow", Rect2(q.get_center().x - 60, q.position.y - 2, 120, 104), Color(1, 0.7, 0.4, 0.22)); s.pic(face.art(m), Rect2(q.get_center().x - 42, q.position.y + 6, 84, 84)); tell(s, m, Rect2(q.position + Vector2(14, 88), Vector2(lw - 28, h - 144)), 9, true)
	else: _all(s, q)
	s.pill("book", Rect2(rx + 9, q.end.y - 52, (lw - 24) / 2, 44), "", func() -> void: face.open("book"), {"icon": "u_book", "isize": 34.0}); s.pill("map2", Rect2(rx + 13 + (lw - 24) / 2, q.end.y - 52, (lw - 24) / 2, 44), "", func() -> void: face.open("map"), {"icon": "u_map", "isize": 34.0})
func _off(w: String) -> void:                                   # the first touch tells of it, the second takes it off
	var on: String = game.me.pockets.on(w); if on == "": return
	if look == on: game.me.let_go_worn(w); look = ""
	else: look = on
func _all(s: Control, r: Rect2) -> void:                        # all he has on, added up
	var me: RefCounted = game.me; var person: Dictionary = me.person; s.say(person.name, r.position + Vector2(14, 20), 19, {"f": "head"}); s.say(str(person.trade).capitalize(), r.position + Vector2(14, 38), 13, {"c": k.DIM, "w": r.size.x - 26}); var y := r.position.y + 54.0; var open_ := 1.0; var warm := 0.0; var loud := 1.0
	for w: String in me.pockets.worn: if w != "hand" and me.pockets.worn[w]: var i: Dictionary = game.data.item(me.pockets.on(w)); open_ *= 1.0 - float(i.get("stops", 0)); warm += float(i.get("warm", 0)); loud *= float(i.get("loud", 1)) * float(i.get("quiet", 1))
	var b: Dictionary = game.data.blow(me.pockets.hand()); var l := [["spear", "Hits %d" % int(b.harm)], ["lid", "Stops %d%%" % roundi(100 * (1.0 - open_))]]; if absf(loud - 1.0) > 0.1: l.append(["s_soft_foot", "Loud" if loud > 1.1 else "Quiet"])
	if warm > 0.0: l.append(["s_burning", "Warm" if warm < 0.6 else "Very warm"])
	for i in 3: var m: String = ["health", "hunger", "mind"][i]; face.p.hud.glassed(s, m, Rect2(r.position.x + 12 + i * 58, y, 50, 50), me.meters[m] / me.most(m))
	y += 60.0
	for q: Array in l: s.pic(q[0], Rect2(r.position.x + 12, y, 30, 30)); s.say(q[1], Vector2(r.position.x + 48, y + 15), 15, {"w": r.size.x - 58}); y += 33.0
func _chest(s: Control) -> void:
	var t: Object = face.thing; if t == null: face.close(); return
	var n: int = maxi(game.making.holds(t), _bag().size()); var cols := 6; var rows := ceili(float(n) / cols); var b := 48.0; var r := _board(cols * b + 20.0 + 62.0, rows * b + 48.0); s.panel(r); b = minf(b, (r.size.y - 48.0) / rows); s.say(game.data.name(t.kind), r.position + Vector2(18, 21), 19, {"f": "head"}); var l: Array = _bag()
	for i in n: var q: Variant = l[i] if i < l.size() else null; s.slot("in%d" % i, Rect2(r.position + Vector2(10 + (i % cols) * 48.0, 38 + i / cols * b), Vector2(46, b - 2)), [game.data.kind(q[0]), q[1], q[2], q[3]] if q else null, out.bind(i), {})
	var x := r.end.x - 60.0; s.pill("alike", Rect2(x, r.position.y + 38, 50, 46), "", alike, {"icon": "u_sort", "isize": 26.0, "off": l.is_empty()}); s.pill("all", Rect2(x, r.position.y + 88, 50, 46), "", _everything, {"icon": "u_up", "isize": 26.0, "off": l.is_empty()})
	if t.kind == "pack_down": s.pill("wear", Rect2(r.end.x - 130, r.position.y + 2, 120, 34), "Put it on", func() -> void: game.ask(["do", t.id, "wear"]); face.close(), {"go": true, "size": 13.0})
	else: s.knob("no", Vector2(r.end.x - 20, r.position.y + 18), 14.0, {"pic": "u_x", "f": face.close, "scale": 1.0})
func _three() -> Array:
	var t: Object = face.thing; var l := ["", "", ""]; if t == null: return l
	if t.kind == "ring_laid": var q: Dictionary = game.folk.ring if game.folk.ring is Dictionary else {}; var a: Array = q.get("in", []); for i in mini(3, a.size()): l[i] = str(a[i]) if a[i] else ""
	else: var a: Array = t.d.get("in", []); for i in mini(3, a.size()): l[i] = game.data.kind(a[i])
	return l
func knows(d: String) -> bool: return game.me.rule("sees_dish", false) or face.mine.get("dishes", {}).has(d)
func event(what: String, arg: Variant) -> void:
	if what == "ate" and arg is String and game.data.item(arg).has("dish"): var q: Dictionary = face.mine.get("dishes", {}); q[arg] = 1; face.mine.dishes = q
func _pot(s: Control) -> void:
	var t: Object = face.thing; if t == null: face.close(); return
	var ring: bool = t.kind == "ring_laid"; var three := _three(); var r := _board(430, 196); s.panel(r); var y := r.position.y + 18.0; s.say(game.data.name(t.def.get("base", t.kind)), Vector2(r.position.x + 20, y + 4), 19, {"f": "head"}); s.knob("no", Vector2(r.end.x - 20, r.position.y + 18), 14.0, {"pic": "u_x", "f": face.close, "scale": 1.0})
	var hot: bool = t.kind == "pot:cooking"; var done: bool = t.kind == "pot:ready"; s.pic("b_ring_laid" if ring else "b_pot", Rect2(r.position + Vector2(44, 84 if ring else 76), Vector2(150, 110)) if ring else Rect2(r.position + Vector2(62, 74), Vector2(118, 118)))
	if hot: for i in 3: var a: float = fposmod(face.beat * 0.5 + i * 0.33, 1.0); s.pic("glow", Rect2(r.position + Vector2(96 + i * 16 + 6 * sin(face.beat * 2 + i), 66 - 40 * a), Vector2(26, 26) * (1.0 + a)), Color(1, 0.95, 0.9, 0.5 * (1.0 - a)))
	if not hot and not done: for i in 3: s.slot("in%d" % i, Rect2(r.position + Vector2(36 + i * 58, 40 if i != 1 else 32), Vector2(52, 52)), [three[i], 1, 0.0, 0.0] if three[i] != "" else null, out.bind(i), {"kind": "slot_on" if i == three.find("") else "slot", "ghost": "u_plus"})
	s.pic("u_play", Rect2(r.position + Vector2(224, 92), Vector2(30, 30)), Color(1, 1, 1, 0.7)); var at := Rect2(r.position + Vector2(286, 44), Vector2(96, 96)); var l := three.filter(func(a: String) -> bool: return a != "")
	if ring: _ring(s, r, l); return
	if hot or done:
		var d: String = str(t.d.get("dish", "slop")); var seen: bool = done or knows(d); s.pic("glow", at.grow(14), Color(1, 0.75, 0.35, 0.35 if done else 0.15)); s.pic(d, at, Color.WHITE if seen else Color(0.12, 0.08, 0.16, 0.9)); if not seen: s.say("?", at.get_center(), 34, {"at": 1, "f": "head"})
		if hot: var e: Array = t.d.get("end", [game.world.clock]); var all := float(game.data.item(d).get("time", 20)); s.arc(at.get_center(), 56.0, 0.0, 1.0, Color(k.INK, 0.5), 5.0); s.arc(at.get_center(), 56.0, 0.0, clampf(1.0 - (float(e[0]) - game.world.clock) / all, 0.0, 1.0), k.GOLD, 5.0)
		else: s.pill("take", Rect2(r.position + Vector2(262, 142), Vector2(146, 44)), game.data.name(d), func() -> void: game.ask(["do", t.id, "take"]); face.close(), {"go": true}); return
		s.say(game.data.name(d) if seen else "Something is happening", Vector2(at.get_center().x, r.end.y - 30), 15, {"at": 1, "w": 160.0}); return
	if l.is_empty(): s.say("Three things. Then hope.", Vector2(at.get_center().x, r.end.y - 34), 15, {"at": 1, "c": k.DIM, "w": 168.0}); s.pic("slop", at, Color(0.16, 0.11, 0.2, 0.7)); return
	var have := []; for q: Variant in game.me.pockets.slots: if q and game.data.item(q[0]).has("pot") and not have.has(q[0]): have.append(q[0])
	var g: Array = game.making.Rules.guess(l, game.data, have); var n := mini(3, g.size())
	s.pic("glow", at.grow(16), Color(1, 0.7, 0.45, 0.30))
	for i in n: var d: String = g[i][0]; var z := 84.0 if i == 0 else 46.0; var q := Rect2(at.position + Vector2(-8, 4), Vector2(z, z)) if i == 0 else Rect2(r.position + Vector2(372, 44 + (i - 1) * 50), Vector2(z, z)); s.pic(d, q, Color(1, 1, 1, 0.95) if knows(d) else Color(0.13, 0.09, 0.17, 0.9)); if not knows(d): s.say("?", q.get_center(), 25 if i == 0 else 19, {"at": 1, "f": "head"})
	s.say(("Maybe " + game.data.name(g[0][0])) if g and knows(g[0][0]) else "Maybe food", Vector2(at.get_center().x, r.end.y - 34), 15, {"at": 1, "w": 168.0})
func _ring(s: Control, r: Rect2, l: Array) -> void:
	var q: Dictionary = game.folk.ring if game.folk.ring is Dictionary else {}; s.pic("s_lay_ring", Rect2(r.position + Vector2(292, 26), Vector2(86, 86)), Color(1, 1, 1, 1.0 if l.size() == 3 else 0.35)); var w := str(q.get("word", "")); s.say("“%s”" % w if w != "" else "Three things, in the right place." if l.size() < 3 else "Mind your knees.", Vector2(r.position.x + 334, r.position.y + 128), 15, {"at": 1, "w": 168.0, "c": k.DIM if w == "" else k.GOLD})
	s.pill("kneel", Rect2(r.position + Vector2(262, 142), Vector2(146, 44)), "Kneel", func() -> void: game.folk.ring_lay(); face.close(), {"go": true, "off": l.size() < 3, "icon": "s_lay_ring"})
func _first(c: String) -> void: for j in game.me.pockets.slots.size(): if _at(j) and _at(j)[0] == c: give(j); return
func _everything() -> void: for i in _bag().size(): if _bag()[i]: game.ask(["out", face.thing.id, i, 999])
func _bed(s: Control) -> void:
	var t: Object = face.thing; if t == null: face.close(); return
	var r := _board(388, 196); s.panel(r); s.say(game.data.name("farm_bed"), r.position + Vector2(20, 22), 19, {"f": "head"}); s.knob("no", Vector2(r.end.x - 20, r.position.y + 18), 14.0, {"pic": "u_x", "f": face.close, "scale": 1.0}); s.pic("b_farm_bed", Rect2(r.position + Vector2(16, 40), Vector2(140, 140))); var muck := int(t.d.get("muck", 0)); var most := int(t.def.muck.uses)
	for i in most: s.pic("muck", Rect2(r.position + Vector2(36 + i * 32, 150), Vector2(30, 30)), Color.WHITE if i < muck else Color(0.14, 0.1, 0.18, 0.8))
	var P: RefCounted = game.me.pockets; var x := r.position.x + 172.0
	if t.kind == "farm_bed":
		var i := 0; for c: String in t.def.get("grows_", t.def.get("grows", {})):
			var have: int = P.count(c); var q := Rect2(x + i * 66, r.position.y + 46, 58, 58); s.slot("sow_" + c, q, [c, have, 0.0, 0.0] if have else null, _first.bind(c), {"kind": "slot_on" if have else "slot", "ghost": c, "count": true}); s.say("×%d" % int(t.def.get("grows_", t.def.get("grows", {}))[c][1]), Vector2(q.get_center().x, q.end.y + 12), 15, {"at": 1, "c": k.GOOD if have else k.DIM}); i += 1
	else:
		var c: String = str(t.d.get("g", "berries")); var ripe: bool = t.kind == "farm_bed:ripe"; var q := Rect2(x + 54, r.position.y + 38, 84, 84); s.pic("glow", q.grow(10), Color(0.6, 0.9, 0.4, 0.3)); s.pic(c, q); var e: Array = t.d.get("end", [game.world.clock]); var g: Dictionary = t.def.get("grows_", t.def.get("grows", {})); var all := float(g.get(c, [300])[0]) * (1.0 if muck > 0 else 2.0)
		if not ripe: s.arc(q.get_center(), 48.0, 0.0, 1.0, Color(k.INK, 0.5), 5.0); s.arc(q.get_center(), 48.0, 0.0, clampf(1.0 - (float(e[0]) - game.world.clock) / all, 0.02, 1.0), k.GOOD, 5.0)
	var mk: int = P.count("muck"); s.pill("muck", Rect2(x, r.end.y - 54, 196, 44), "Muck  %d" % mk, _first.bind("muck"), {"icon": "muck", "off": mk == 0 or muck >= most, "go": mk > 0 and muck < most})
func tick(_dt: float) -> void:                                 # the pack page: the eye comes near, he turns to us
	if face.page != "pack" or game.state != "play": return
	var me: RefCounted = game.me; game.eye.show_(me.p + Vector3(0, 0.86, 0), 0.25, 5.4, 16.0); if me.v.length() < 0.2 and me.doing.is_empty() and me.using.is_empty(): me.yaw = lerp_angle(me.yaw, game.eye.yaw, 0.15)
