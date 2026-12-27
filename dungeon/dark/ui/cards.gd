extends "res://dark/ui/page.gd"
## What lies before me after a room: relics on cloth, hung from the metal of their worth. The world goes on behind them; in a fight they are out of sight.
## A tap lifts one, a second tap (or Take) has it; Give hands it to a friend; Leave them pays a little. Keys: 1 2 3, Enter, G, 0, Esc puts them aside. A merchant is the same with prices.
const Names := preload("res://dark/ui/names.gd")
var hud: Control
var play: Node
var sel := -1
var folded := false
var _list: Variant = null
var _in := 0.0                                                  # s since they were laid out
var _poor := 0.0

func setup(hud_: Control) -> void: hud = hud_; play = hud.play; start(hud.look)
func wants() -> bool: return play != null and not play.cards.is_empty() and not folded and hud.over.mode == "" and (play.phase != "fight" or play.me.waiting)
func fold() -> void: folded = true; sel = -1
func _process(dt: float) -> void:
	super(dt); _in += dt; _poor = maxf(0.0, _poor - dt)
	var l: Variant = play.cards.get("why") if play and play.cards else null
	if l == null: folded = false; sel = -1; _list = null
	elif not is_same(_list, play.cards.list): _list = play.cards.list; sel = -1; _in = 0.0; folded = false
	deaf = not wants() and not folded; if sel >= 0 and play and play.cards and sel >= play.cards.list.size(): sel = -1
func pick(i: int) -> void:
	if i >= play.cards.list.size(): return
	if sel == i: take()
	else: sel = i
func take() -> void:
	if sel < 0: return
	var c: Dictionary = play.cards.list[sel]
	if c.has("price") and play.gold < c.price: _poor = 1.0; return
	play.take(sel); sel = -1; hud.input.clear.call_deferred()
func give(id: String) -> void: if sel >= 0: play.give(sel, id); sel = -1
func leave() -> void: play.refuse(); sel = -1
func missed(_p: Vector2) -> void: pass
func back() -> void: fold()
func _keyed(e: InputEventKey) -> void:
	if e.echo: return
	var k: int = e.physical_keycode - KEY_1
	if folded: folded = e.physical_keycode != KEY_TAB
	elif k >= 0 and k < play.cards.list.size(): pick(k)
	elif e.physical_keycode == KEY_0: leave()
	elif e.physical_keycode == KEY_TAB: fold()
	elif e.physical_keycode == KEY_G: for o: Node in _friends().slice(0, 1): give(o.id)
	elif e.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE] and at == "" and sel >= 0: take()
	else: super(e)
func _friends() -> Array: return play.others.values().filter(func(o: Node) -> bool: return o.where == play.step()) if not play.cards.get("shop", false) else []

func _draw() -> void:
	first()
	if play and not play.cards.is_empty() and hud.over.mode == "":
		var s: Rect2 = Kit.safe(look)
		if wants(): _shop(s) if play.cards.shop else _table(s)
		elif folded and play.phase != "fight": _chip(s)
	last()
func _chip(s: Rect2) -> void:                                       # put aside: a small thing at the edge that waits
	var w := maxf(u(44), 40.0); var r := Rect2(s.end.x - w, s.position.y + 42, w, w); Kit.glow(self, r.get_center(), w * 0.8, Color(Kit.GOLD, 0.22 + 0.1 * sin(_t * 3.0))); Kit.ring(self, r.get_center(), w); Kit.mid(self, Kit.of(play.cards.list[0], 28), r.get_center()); spot("open", r, func() -> void: folded = false)
	if not hud.thumbs(): Kit.key(self, "Tab", Vector2(r.position.x - 22, r.get_center().y))
func _head(m: float, y: float, w: float) -> void:
	var t: String = Names.DOOR.get(play.cards.why, "Yours"); var h: String = Names.HOW.get(play.cards.why, "")
	if Kit.art(look).x < 520: Kit.text(self, t, Vector2(Kit.safe(look).end.x - 4, y), Color.WHITE, "caps", 2); return      # beside the life
	Kit.text(self, t, Vector2(m, y), Color.WHITE, "caps", 1)
	if Kit.art(look).y > 270: Kit.text(self, h, Vector2(m, y + 15), Kit.DIM, "serif", 1)

func _table(s: Rect2) -> void:
	var l: Array = play.cards.list; var n := l.size(); var slim: bool = Kit.art(look).y < 240; var gap := 13.0 if not slim else 11.0; var w := floorf(minf(128.0 if Kit.art(look).y > 330 or slim else 116.0 if Kit.art(look).x > 600 else 108.0, (s.size.x - 8.0) / n - gap)); var m := roundf(Kit.art(look).x * 0.5); var bh := maxf(u(44), 28.0)
	var room: float = Kit.art(look).y - s.position.y - bh - 26 - (15 if Kit.art(look).y > 270 else 0) - 6; var big := 56 if room > 150 else 40; var most := 0; var many := 0
	for c in l: many = maxi(many, Kit.lines(c.name, w - 16).size()); most = maxi(most, Kit.lines(c.text, w - 18).size())
	var ln := float(Kit.line()); var h := minf(room, 14.0 + big + 8 + many * ln + 4 + most * ln + 6 + ln + 14); var y := s.position.y + 22 + (15 if Kit.art(look).y > 270 else 0) + maxf(0.0, roundf((room - h) * 0.4)); var x := roundf(m - (n * (w + gap) - gap) * 0.5)
	Kit.glow(self, Vector2(m, y + h * 0.5), (n * (w + gap)) * 0.62, Color(0, 0, 0, 0.55)); _head(m, y - (24 if Kit.art(look).y > 270 else 10), w * n)
	if slim: h = minf(room, 15.0 + big + 10 + most * ln + 16)
	for i in n:
		var c: Dictionary = l[i]; var k := clampf(_in * 3.2 - i * 0.28, 0.0, 1.0); k = 1.0 - pow(1.0 - k, 3.0); var up := sel == i; var on := up or hot("card%d" % i); var r := Rect2(x + i * (w + gap), roundf(y - (1.0 - k) * (y + h + 20) - (4 if up else 0)), w, h)
		var dim := Color.WHITE if sel < 0 or up else Color(0.55, 0.55, 0.6); var light := Color(Kit.LIGHT[c.rare]); if up: Kit.glow(self, r.get_center(), h * 0.85, Color(light, 0.30))
		Kit.hang(self, Rect2(r.position + Vector2(0, 7), r.size - Vector2(0, 7)), Kit.CLOTH[c.rare], dim * (Color(1.18, 1.18, 1.2) if on else Color.WHITE)); Kit.rod(self, r.position.x - 5, r.position.y, w + 10, Kit.RARE[c.rare])
		var q := Vector2(r.position.x + (roundf(w * 0.5) if not slim else 10.0 + big * 0.5), r.position.y + 15 + big * 0.5); Kit.glow(self, q, big * 0.95, Color(light, (0.16 + 0.11 * c.rare) * (1.0 + 0.12 * sin(_t * 2.0 + i)))); Kit.mid(self, Kit.of(c, big), q, dim)
		if slim: _slim(r, c, big, light, dim, i); continue
		var ty := r.position.y + 15 + big + 16; ty += ln * Kit.block(self, c.name, Vector2(q.x, ty), w - 16, light.lerp(Color.WHITE, 0.25) * dim, 1, 2) + 3
		var left := floori((r.end.y - 28 - ty) / ln) + 1; Kit.block(self, c.text, Vector2(q.x, ty), w - 18, Kit.BONE * dim, 1, maxi(1, left)); Kit.text(self, Names.whose(c.id, play.cls, c), Vector2(q.x, r.end.y - 14), Kit.DIM * dim, "serif", 1)
		if not hud.thumbs(): Kit.key(self, str(i + 1), Vector2(q.x, r.end.y + 1))
		spot("card%d" % i, r, pick.bind(i))
	_foot(m, maxf(y + h + (13 if not hud.thumbs() else 4), 0), bh, s)
func _slim(r: Rect2, c: Dictionary, big: int, light: Color, dim: Color, i: int) -> void:      # no room for a pile: name and owner stand beside the picture
	var x := r.position.x + 12 + big + 6; var w := r.end.x - 7 - x; var ln := Kit.line(); var y := r.position.y + 25
	y += ln * Kit.block(self, c.name, Vector2(x, y), w, light.lerp(Color.WHITE, 0.25) * dim, 0, 2); Kit.block(self, Names.whose(c.id, play.cls, c), Vector2(x, y + 2), w, Kit.DIM * dim, 0, 2)
	Kit.block(self, c.text, Vector2(r.get_center().x, r.position.y + 15 + big + 21), r.size.x - 14, Kit.BONE * dim, 1, 4)
	spot("card%d" % i, r, pick.bind(i))
func _foot(m: float, y: float, bh: float, s: Rect2) -> void:
	var b := []; var shop: bool = play.cards.shop; y = minf(y, Kit.art(look).y - bh - 3)
	if sel >= 0:
		var c: Dictionary = play.cards.list[sel]; b.append(["take", "Buy" if shop else "Do it" if c.kind == "deal" else "Take", take, true])
		if c.kind != "deal": for o: Node in _friends(): b.append(["give" + o.id, "To " + (o.called if o.called != "" else o.cls.capitalize()), give.bind(o.id), false, Kit.icon("c:" + o.cls, 24)])
	b.append(["leave", "Done" if shop else "Refuse, 12 gold" if play.cards.why == "pray" else "Or 12 gold", leave, false])
	var w := []; var all := 0.0; var faces := false
	for t in 2:                                                       # too many words for the picture: friends are shown by their faces
		w = []; all = 0.0; faces = t == 1
		for o: Array in b: var q := maxf(Kit.wide("to") + 42.0, u(44)) if faces and o.size() > 4 else maxf(Kit.wide(o[1], "caps") + 26.0, u(60)); w.append(q); all += q + 6
		if all <= s.size.x: break
	var x := roundf(m - all * 0.5 + 3)
	for i in b.size():
		var face: bool = faces and b[i].size() > 4; button(b[i][0], Rect2(x, y, w[i], bh), "" if face else b[i][1], b[i][2], "", b[i][3])
		if face: var q := x + roundf((w[i] - Kit.wide("to") - 28) * 0.5); Kit.text(self, "to", Vector2(q, y + bh * 0.5 + 4), Kit.GOLD); Kit.mid(self, b[i][4], Vector2(q + Kit.wide("to") + 16, y + bh * 0.5))
		x += w[i] + 6

func _shop(s: Rect2) -> void:
	var l: Array = play.cards.list; var n := l.size(); var m := roundf(Kit.art(look).x * 0.5); var bh := maxf(u(44), 28.0); var tight: bool = Kit.art(look).y < 270; var big := 40 if tight else 56; var f := big + 12.0; var gap := 8.0; var y := s.position.y + (20.0 if tight else 38.0) + maxf(0.0, roundf((s.size.y - (20.0 if tight else 38.0) - f - 38 - 56 - bh) * 0.6))
	var x := roundf(m - (n * (f + gap) - gap) * 0.5); var wide := maxf(n * (f + gap) + 22, 300); Kit.hang(self, Rect2(m - wide * 0.5, y - 4, wide, f + 34)); Kit.rod(self, m - wide * 0.5 - 5, y - 11, wide + 10, "bronze"); _head(m, y - (24 if not tight else 9), wide)
	for i in n:
		var c: Dictionary = l[i]; var r := Rect2(x + i * (f + gap), y + 6, f, f); var up := sel == i; var dear: bool = play.gold < c.price; var tint := Color(0.5, 0.5, 0.55) if dear else Color.WHITE; Kit.nine(self, "slot", r); Kit.glow(self, r.get_center(), f * (0.75 if up else 0.55), Color(Color(Kit.LIGHT[c.rare]), 0.42 if up else 0.18)); Kit.mid(self, Kit.of(c, big), r.get_center(), tint); Kit.nine(self, "frame:" + Kit.RARE[c.rare], r.grow(1 if up else 0))
		var pw := Kit.wide(str(c.price)) + 17; var red := dear and (not up or _poor <= 0.0 or fmod(_poor, 0.3) > 0.15); Kit.pic(self, "d:gold@14", Vector2(r.get_center().x - pw * 0.5, r.end.y + 1)); Kit.text(self, str(c.price), Vector2(r.get_center().x - pw * 0.5 + 17, r.end.y + 13), Kit.BLOOD if red else Kit.GOLD); spot("card%d" % i, Rect2(r.position, r.size + Vector2(0, 16)), pick.bind(i))
		if not hud.thumbs(): Kit.key(self, str(i + 1), r.position + Vector2(4, 4))
	y += f + 38
	if sel >= 0:
		var c: Dictionary = l[sel]; var w := 270.0; var k := Kit.lines(c.text, w - 24).size(); var r := Rect2(m - w * 0.5, y, w, 36 + Kit.line() * k); Kit.nine(self, "plate", r); Kit.text(self, c.name, r.position + Vector2(12, 18), Color(Kit.LIGHT[c.rare]).lerp(Color.WHITE, 0.25)); Kit.text(self, Names.whose(c.id, play.cls, c), Vector2(r.end.x - 12, r.position.y + 18), Kit.DIM, "serif", 2); Kit.block(self, c.text, r.position + Vector2(12, 34), w - 24); y += r.size.y + 4
	else: Kit.tag(self, "You have %d gold" % play.gold, Vector2(m, y + 15), Kit.GOLD); y += 26
	_foot(m, y, bh, s)
