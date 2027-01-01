extends RefCounted
## Somebody of Eaves speaks: his name, one line, then what one can answer, all in the lower half (the two of them stand in the upper). And their table: what they sell, what they buy.
var face: Node
var game: Node
var k: RefCounted
var _line := ""
var _t := 0.0
var _sel := -1
var _way := 0                                                   # 0 they sell, 1 they buy
func opened(n: String, _o: Object) -> void: if n == "talk": _line = ""; _way = 0; _sel = -1
func tick(dt: float) -> void:
	if face.page != "talk": return
	var n: Dictionary = game.folk.now; if n.is_empty(): face.page = ""; face.thing = null; return
	var l: String = str(_said(n)[1]); _t += dt * 62.0
	if l != _line: _line = l; _t = 0.0
func _said(n: Dictionary) -> Array: return n.shop.line if n.has("shop") and n.shop.get("line", []) else n.get("say", ["", ""])
func sig() -> Array: var n: Dictionary = game.folk.now; return [mini(int(_t), _line.length()), _line, str(n.get("choices", []).map(func(c: Array) -> Array: return [c[0], c[1]])), n.get("more", false), _way, _sel, game.me.pockets.changed, str(n.get("shop", {}).get("sells", [])) + str(n.get("shop", {}).get("purse", 0)) + str(n.get("shop", {}).get("mine", []))]
func draw(s: Control) -> void:
	var n: Dictionary = game.folk.now; if n.is_empty(): return
	if n.has("shop"): _shop(s, n); return
	var l: Array = n.choices; var w := minf(640.0, k.w.x - k.safe[0] - k.safe[2] - 24.0); var cols := 2 if l.size() > 2 else 1; var rows := ceili(float(l.size()) / cols); var ch := 62.0 if l.any(func(c: Array) -> bool: return c.size() > 3 and str(c[3]) != "") else 44.0; var text: String = _line; var ls: Array = k.lines(text, w - 48.0, 18); var h := 42.0 + ls.size() * 22.0 + (0.0 if n.more else rows * ch + 8.0); h = minf(maxf(h, 96.0), k.w.y * 0.60); var r := Rect2((k.w.x - w) / 2, k.w.y - maxf(k.safe[3], 6.0) - h, w, h); s.panel(r)
	_name(s, r, n.name); _typed(s, ls, r.position + Vector2(24, 24))
	if n.more or int(_t) < text.length(): s.pic("u_play", Rect2(r.end.x - 36, r.end.y - 32, 20, 20), Color(1, 1, 1, 0.5 + 0.5 * sin(_t * 0.1))); s.spot("more", Rect2(Vector2.ZERO, k.w), _next)
	if n.more: return
	for i in l.size():
		var q := Rect2(r.position.x + 12 + (i % cols) * (w - 24) / cols, r.end.y - 8 - (rows - i / cols) * ch, (w - 24) / cols - 4, ch - 4); var t: String = l[i][0]; var price := ""; var at := t.rfind("   "); if at > 0 and t.substr(at + 3).strip_edges().is_valid_int(): price = t.substr(at + 3).strip_edges(); t = t.left(at)
		var hint: String = str(l[i][3]) if l[i].size() > 3 else ""; var on: bool = l[i][1]; s.pill("say%d" % i, q, "", l[i][2] if on else face.no, {"off": not on}); var tw := q.size.x - 28.0 - (46.0 if price != "" else 0.0); var two: bool = hint != ""
		if k.wide(t, 15) > tw and not two: var tl: Array = k.lines(t, tw, 13); for j in mini(2, tl.size()): s.say(tl[j], Vector2(q.position.x + 14, q.get_center().y + (j - 0.5 * (mini(2, tl.size()) - 1)) * 14.0), 13, {"c": k.CREAM if on else k.DIM, "w": tw})
		else: s.say(t, Vector2(q.position.x + 14, q.get_center().y - (16.0 if two else 0.0)), 15, {"c": k.CREAM if on else k.DIM, "w": tw})
		if two: var hl: Array = k.lines(hint, tw, 12); for j in mini(2, hl.size()): s.say(hl[j], Vector2(q.position.x + 14, q.get_center().y + 3 + j * 14.0), 12, {"c": k.GOLD, "w": tw})
		if price != "": s.pic("tag", Rect2(q.end.x - 50, q.get_center().y - 13, 26, 26)); s.say(price, Vector2(q.end.x - 22, q.get_center().y), 15, {"c": k.GOLD if on else k.BAD})
func _next() -> void:                                          # first the line is all there, then it goes on
	if int(_t) < _line.length(): _t = 9999.0
	else: game.folk.next()
func _name(s: Control, r: Rect2, t: String) -> void: var w: float = k.wide(t, 19, "head") + 30.0; s.nine("pill", Rect2(r.position.x + 16, r.position.y - 15, w, 32), 14.0); s.say(t, Vector2(r.position.x + 16 + w / 2, r.position.y + 1), 19, {"f": "head", "at": 1, "c": k.GOLD})
func _typed(s: Control, l: Array, at: Vector2) -> void:
	var left := int(_t); for i in l.size(): if left > 0: s.say(l[i].left(left), at + Vector2(0, 11 + i * 22), 18); left -= l[i].length() + 1
func _shop(s: Control, n: Dictionary) -> void:
	var q: Dictionary = n.shop; var w := minf(700.0, k.w.x - k.safe[0] - k.safe[2] - 16.0); var cols := int((w - 24) / 66.0); var l: Array = q.get("mine", []).map(func(m: Array) -> Array: return [m[0], m[-1], 1, "", m]) + q.get("sells", []) if _way == 0 else q.get("buys", []).filter(func(m: Array) -> bool: return m[2] > 0) + q.get("buys", []).filter(func(m: Array) -> bool: return m[2] <= 0)
	var rows := maxi(1, ceili(float(l.size()) / cols)); var all_: float = k.w.y - maxf(k.safe[3], 6.0) - 22.0; var step := minf(80.0, (all_ - 132.0) / rows); var h := 56.0 + rows * step + 76.0; var r := Rect2((k.w.x - w) / 2, k.w.y - maxf(k.safe[3], 6.0) - h, w, h); s.panel(r); _name(s, r, n.name); var x := r.position.x + 14.0; var y := r.position.y + 54.0; var b := minf(60.0, step - 20.0)
	for i in 2: var on := i == _way; s.pill("way%d" % i, Rect2(r.end.x - 300 + i * 122, r.position.y + 7, 118, 42), ["They sell", "They buy"][i], func() -> void: _way = i; _sel = -1, {"go": on, "size": 15})
	s.knob("no", Vector2(r.end.x - 27, r.position.y + 28), 18.0, {"pic": "u_x", "f": game.folk.close, "scale": 1.0}); s.pic("tag", Rect2(x + 4, r.position.y + 21, 28, 28)); s.say(str(game.me.tags()), Vector2(x + 36, r.position.y + 35), 19, {"f": "head", "c": k.GOLD})
	if _way == 1: s.say("They have %d left today" % int(q.get("purse", 0)), Vector2(x + 72, r.position.y + 35), 13, {"c": k.DIM})
	for i in l.size():
		var m: Array = l[i]; var at := Rect2(x + (i % cols) * 66.0, y + i / cols * step, 62, b); var look := func() -> void: _sel = -1 if _sel == i else i
		if _way == 0: var can: bool = int(m[2]) > 0 and game.me.tags() >= int(m[1]); s.slot("buy%d" % i, at, [m[0]], look, {"kind": "slot_hand" if m.size() > 4 else "slot_on" if can else "slot", "dim": 1.0 if int(m[2]) > 0 else 0.25}); _price(s, at, str(int(m[1])) if int(m[2]) > 0 else "gone", can)
		else: s.slot("sell%d" % i, at, [m[0], m[2], 0.0, 0.0] if m[2] > 0 else [m[0]], look, {"kind": "slot_on" if m[2] > 0 else "slot", "dim": 1.0 if m[2] > 0 else 0.3}); _price(s, at, str(int(m[1])) if float(m[1]) >= 1.0 else "%d for 1" % roundi(1.0 / maxf(0.01, float(m[1]))), m[2] > 0)
		if _way == 1 and q.get("asks", "") == m[0]: s.pic("u_heart", Rect2(at.end.x - 20, at.position.y - 4, 24, 24))
		if i == _sel: s.flat(Rect2(at.position.x + 12, at.end.y - 4, at.size.x - 24, 2.5), k.CREAM)
	var f := Rect2(r.position.x + 12, r.end.y - 78, w - 24, 68)
	if _sel < 0 or _sel >= l.size(): s.para(_line.left(int(_t)), f.position + Vector2(8, 14), f.size.x - 16, 18); return
	s.nine("slip", f, 14.0); var m: Array = l[_sel]; face.p.bag.tell(s, m[0], Rect2(f.position + Vector2(12, 3), Vector2(f.size.x - 290, 62)), 5)
	var deal := func(all: bool) -> void:
		if _way == 0 and m.size() > 4: game.folk.ransom(_sel)
		elif _way == 0: game.folk.buy(m[0])
		else: game.folk.sell(m[0], int(m[2]) if all else 1 if float(m[1]) >= 1.0 else ceili(1.0 / maxf(0.01, float(m[1]))))
		if _way == 0: _sel = -1
	if _way == 0: s.pill("deal", Rect2(f.end.x - 148, f.position.y + 11, 138, 46), "Buy  %d" % int(m[1]) if int(m[2]) > 0 else "Gone today", deal.bind(false), {"go": true, "icon": "tag", "off": int(m[2]) <= 0 or game.me.tags() < int(m[1])})
	elif int(m[2]) > 0: s.pill("deal", Rect2(f.end.x - 270, f.position.y + 11, 126, 46), "Sell one" if float(m[1]) >= 1.0 else "Sell %d" % ceili(1.0 / maxf(0.01, float(m[1]))), deal.bind(false), {"go": true, "off": int(q.get("purse", 0)) <= 0}); s.pill("dealall", Rect2(f.end.x - 138, f.position.y + 11, 128, 46), "Sell all %d" % int(m[2]), deal.bind(true), {"off": int(q.get("purse", 0)) <= 0 or int(m[2]) < 2})
func _price(s: Control, at: Rect2, t: String, can: bool) -> void: var w: float = k.wide(t, 13); s.pic("tag", Rect2(at.get_center().x - w / 2 - 11, at.end.y, 18, 18)); s.say(t, Vector2(at.get_center().x + 9, at.end.y + 9), 13, {"at": 1, "c": k.GOLD if can else k.DIM})
