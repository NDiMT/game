extends "res://dark/ui/pages.gd"
## Things, wherever one looks at them: the bag with the living figure, the merchant's table, the smith's anvil. A tap shows a thing, a second tap on it does what it is there for (wear it, drink it, buy it, forge it).
##   at the left what there is      in the middle he himself, or the merchant (he stands there anyway)      at the right the thing one has touched, its button under the right thumb
const Story := preload("res://rpg/story.gd")
const Rules := preload("res://rules/rules.gd")
const Craft := preload("res://rules/craft.gd")
const Trade := preload("res://rules/trade.gd")
const Gear := preload("res://game/gear.gd")
const Find := preload("res://dark/ui/find.gd")
const Stand := preload("res://dark/ui/stand.gd")
const KINDS := [["all", "p:bag"], ["weapon", "w:sword"], ["armour", "a:chest:oath"], ["flask", "t:red_flask"], ["thing", "t:letter"]]
var hud: Control
var play: Node
var stand: Node3D
var who := ""                                                   # whose shop
var side_ := "buy"                                              # buy sell forge
var kind_ := "all"
var sel := ""                                                   # key of the thing one looks at
var _no := ["", 0.0]                                             # why not, and how long it is said
var _said := ["", 0.0]                                           # what the merchant says to it
var _glad_ := 0.0
var _drag := {}

func r_() -> RefCounted: return play.rules
# ------------------------------------------------------------------ what there is: {key, id (its picture), n, rare, name, e entry, price, at worn}
func _of_bag(e: Dictionary) -> Dictionary:
	var gear := Gear.is_gear(e.id); return {"key": "b%d" % e.u, "id": e.get("s", e.id) if Kit.has("t:%s@28" % e.get("s", "")) else e.id, "n": int(e.n), "rare": Gear.look(e.id).rare if gear else 2 if Craft.worn(e.id) else 0, "name": r_().name_of(e), "e": e, "price": -1, "at": r_().worn_at(e.u)}
func _kind(e: Dictionary) -> String: var s: String = r_().slot_of(e); return "weapon" if s == "weapon" else "armour" if s != "" else "flask" if Craft.thing(e.id).get("kind", "") in ["flask", "stuff"] else "thing"
func bag_cells(kind := "all") -> Array:
	var l: Array = r_().bag.filter(func(e: Dictionary) -> bool: return kind == "all" or _kind(e) == kind).map(_of_bag); var order := {"weapon": 0, "armour": 1, "flask": 2, "thing": 3}
	l.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: var a: int = order[_kind(p.e)] * 100 + (0 if p.at != "" else 50) - int(p.rare); var b: int = order[_kind(q.e)] * 100 + (0 if q.at != "" else 50) - int(q.rare); return a < b if a != b else p.e.u < q.e.u); return l
func shop_cells() -> Array:
	if side_ == "buy": return Trade.stock(r_(), who, r_().level).map(func(x: Dictionary) -> Dictionary: var gear := Gear.is_gear(x.id); return {"key": "s" + x.key, "id": x.id, "n": int(x.n), "rare": Gear.look(x.id).rare if gear else 0, "name": Gear.name(x.id) if gear else str(Craft.thing(x.id).name), "e": {}, "price": int(x.price), "at": ""})
	var l := bag_cells()
	if side_ == "forge": return l.filter(func(c: Dictionary) -> bool: return Gear.is_gear(c.e.id))
	l = l.filter(func(c: Dictionary) -> bool: return Trade.offer(c.e, r_().skill("craft")) > 0 and c.at == "" and (not Trade.smith(who) or Gear.is_gear(c.e.id) or c.e.id == "iron")); for c: Dictionary in l: c.price = Trade.offer(c.e, r_().skill("craft"))
	return l
func _find_(l: Array) -> Dictionary:
	for c: Dictionary in l: if c.key == sel: return c
	return {}

# ------------------------------------------------------------------ what a tap does: one to look, the next to do it
func act(c: Dictionary) -> Array:                                  # [word, call, does it go] the first thing one can do with it
	if c.is_empty(): return []
	if mode_() == "shop":
		if side_ == "buy": return ["Buy", _buy.bind(c), r_().gold >= c.price]
		if side_ == "sell": return ["Sell", _sell.bind(c), true]
		return ["Temper", _temper.bind(c), Craft.can_temper(r_(), c.e.u, true) == ""]
	var s: String = r_().slot_of(c.e); var t: Dictionary = Craft.thing(c.e.id)
	if s == "weapon": return [] if c.at != "" and int(r_().sets[r_().hand].w) == int(c.e.u) else ["Take in hand", _wear.bind(c, r_().hand), true]
	if s != "": return ["Take off", _off.bind(s), true] if c.at != "" else ["Wear", _wear.bind(c, -1), true]
	if t.get("kind", "") == "flask" and not t.get("throws", false): return ["Dip the blade" if t.get("oil", false) else "Drink", _drink.bind(c), true]
	return []
func mode_() -> String: return ""
func _touch(c: Dictionary) -> void:
	if sel != c.key: sel = c.key; _no[1] = 0.0; play.feel.emit("tick", 0.5); return
	var a := act(c); if a: a[1].call()
func _sound(k: String, s := 1.0) -> void: play.feel.emit(k, s)
func _refuse(t: String) -> void: _no = [t, 2.4]; _sound("poor", 0.6)
func _wear(c: Dictionary, to: int) -> void: if r_().wear(int(c.e.u), to): _sound("wear", float(c.rare)); _glad_ = 1.0
func _off(s: String) -> void: r_().unwear(s); _sound("switch", 0.6)
func _drink(c: Dictionary) -> void:
	if hud.drink(play, c.e.id): _glad_ = 1.0
	else: _refuse("Not now. You are well enough")
func _buy(c: Dictionary) -> void:
	var no: String = Trade.buy(r_(), who, r_().level, c.key.substr(1)); if no != "": _refuse(no); _says("poor"); return
	_sound("gold"); _glad_ = 1.0; _says("bought")
func _sell(c: Dictionary) -> void:
	var no: String = Trade.sell(r_(), who, int(c.e.u)); if no != "": _refuse(no); return
	_sound("gold"); _says("sold")
func _temper(c: Dictionary) -> void:
	var no: String = Craft.temper(r_(), int(c.e.u), true); if no != "": _refuse(no); return
	_sound("temper"); _glad_ = 1.0
func _break(c: Dictionary) -> void:
	var no: String = Craft.break_(r_(), int(c.e.u), true); if no != "": _refuse(no); return
	_sound("temper", 0.6)
func _says(when: String) -> void: var l := Story.barks(who, when).filter(func(b: Dictionary) -> bool: return play.tale.test(b.get("if", ""))); if l: _said = [play.tale.text(str(l[randi() % l.size()].say)), 4.0]

# ------------------------------------------------------------------ the picture
func _tick(dt: float) -> void: _no[1] = maxf(0.0, _no[1] - dt); _said[1] = maxf(0.0, _said[1] - dt); _glad_ = maxf(0.0, _glad_ - dt * 1.8)
func _tabs(s: Rect2, l: Array, on: String) -> float:                 # [[id, word, call]]: words of brass in a row, a hair under the one that is open; where they end
	var h := maxf(u(44), 32.0); var x := s.position.x + h + u(8)
	for t: Array in l:
		var w := Kit.wide(t[1], "caps") + u(26); var r := Rect2(x, s.position.y, w, h); var lit: bool = t[0] == on or hot("tab:" + t[0]) or pressed("tab:" + t[0]); Kit.text(self, t[1], Vector2(r.get_center().x, r.get_center().y + Kit.high("caps") * 0.35), Color(1.12, 1.1, 1.06) if lit else Color(0.72, 0.70, 0.68), "caps", 1)
		if t[0] == on: Kit.hair(self, x + u(6), r.get_center().y + u(13), w - u(12)); Kit.stud(self, Vector2(r.get_center().x, r.get_center().y + u(13.5)), u(2.6))
		spot("tab:" + t[0], r, t[2]); x += w
	return x
func _purse(s: Rect2, n: int, words := "") -> void: var h := maxf(u(44), 32.0); var y := s.position.y + h * 0.5; var w := Kit.wide(str(n), "say"); Kit.text(self, str(n), Vector2(s.end.x, y + Kit.high("say") * 0.35), Kit.GOLD, "say", 2); Kit.mid(self, "d:gold@24", Vector2(s.end.x - w - 16, y)); if words != "": Kit.text(self, words, Vector2(s.end.x - w - 34, y + Kit.high() * 0.35), Kit.DIM, "serif", 2)
func _grid(r: Rect2, l: Array, none: String) -> void:
	var c := clampf(float(u(54)), 40.0, 62.0); var cols := maxi(1, floori(r.size.x / c)); c = floorf(minf(r.size.x / cols, c * 1.15)); var rows := maxi(1, floori(r.size.y / c)); var per := cols * rows; var leaves := 1
	if l.is_empty(): Kit.block(self, none, r.position + Vector2(u(6), Kit.line("aside") * 1.4), r.size.x - u(12), Kit.DIM, 0, 4, "aside"); return
	if l.size() > per: per -= 1; leaves = ceili(float(l.size()) / per)
	leaf = clampi(leaf, 0, leaves - 1)
	for i in mini(per, l.size() - leaf * per):
		var d: Dictionary = l[leaf * per + i]; var q := Rect2(r.position + Vector2(i % cols, i / cols) * c, Vector2(c - 4, c - 4)); var m := q.get_center(); var on: bool = d.key == sel; var dear: bool = mode_() == "shop" and side_ == "buy" and d.price > r_().gold
		Kit.fill(self, q, Color(Kit.INK, 0.72)); if d.rare > 0: Kit.glow(self, m, c * 0.55, Color(Kit.hue(d.rare), 0.16 + 0.07 * d.rare))
		if on: Kit.glow(self, m, c * 0.8, Color(Kit.EMBER, 0.30 + 0.3 * _glad_))
		var edge := Color(Kit.GOLD, 1.0) if on else Color(Kit.hue(d.rare), 0.5) if d.rare > 0 else Color(Kit.BONE, 0.16); for y: float in [q.position.y, q.end.y - 1]: Kit.hair(self, q.position.x, y, q.size.x, edge, not on)
		if on: for x: float in [q.position.x, q.end.x - 1]: Kit.fill(self, Rect2(x, q.position.y, 1, q.size.y), edge)
		Kit.mid(self, Kit.thing(d.id, int(c) - 10), m, Color(0.55, 0.55, 0.6) if dear else Color.WHITE)
		if d.at != "": Kit.stud(self, q.position + Vector2(6, 6), 5.0, Kit.INK); Kit.stud(self, q.position + Vector2(6, 6), 3.6, Kit.GOLD if d.at != "second" or r_().hand == 1 else Kit.BONE)
		elif Gear.is_gear(str(d.e.get("id", d.id))) and side_ != "forge": var up: int = Gear.against(str(d.e.get("id", d.id)), play.me.kit).up; if up > 0: _up(q.position + Vector2(q.size.x - 8, 9), up)
		if d.n > 1: Kit.text(self, str(d.n), q.end - Vector2(4, 4), Kit.BONE, "serif", 2)
		spot("c:" + d.key, Rect2(q.position, Vector2(c, c)), _touch.bind(d))
	if leaves > 1: var q := Rect2(r.position + Vector2(per % cols, per / cols) * c, Vector2(c - 4, c - 4)); button("leaf", q, "", func() -> void: leaf = (leaf + 1) % leaves); Kit.text(self, "%d of %d" % [leaf + 1, leaves], q.get_center() + Vector2(0, 5), Kit.GOLD, "small", 1)
func _up(p: Vector2, n: int) -> void: for i in mini(n, 2): var y := p.y + i * 5.0; for g: Array in [[1.6, Color(Kit.INK, 0.95)], [0.0, Color("86d765")]]: draw_colored_polygon(PackedVector2Array([Vector2(p.x, y - 5 - g[0]), Vector2(p.x + 5.5 + g[0], y + 1.5 + g[0] * 0.7), Vector2(p.x - 5.5 - g[0], y + 1.5 + g[0] * 0.7)]), g[1])
## The thing itself: no box round it, ink behind it
func _thing(r: Rect2, c: Dictionary, bh: float) -> void:
	var id: String = str(c.e.get("id", c.id)); var gear := Gear.is_gear(id); var x := r.position.x; var w := r.size.x; var y := r.position.y; var big := 56.0; var ln := float(Kit.line()); var foot := r.end.y - bh - u(12)
	Kit.glow(self, Vector2(x + big * 0.5, y + big * 0.5), big * 0.85, Color(Kit.hue(c.rare), 0.30 + 0.25 * _glad_)); Kit.mid(self, Kit.thing(c.id, 56), Vector2(x + big * 0.5, y + big * 0.5))
	var nl := Kit.lines(c.name, w - big - u(10), "caps"); var ny := y + big * 0.5 - (nl.size() - 1) * Kit.line("caps") * 0.5 - (Kit.line("small") * 0.25 if gear else -Kit.high("caps") * 0.35)
	for t in nl.slice(0, 3): Kit.text(self, t, Vector2(x + big + u(8), ny), Color(1.1, 1.1, 1.1), "caps"); ny += Kit.line("caps")
	var tempered := int(c.e.get("t", 0)); if gear: Kit.text(self, Find.kind(id), Vector2(x + big + u(8), ny - Kit.line("caps") + Kit.line("small")), Kit.ink(c.rare), "small")
	y += big + u(10); Kit.hair(self, x, y, w, Color(Kit.GOLD, 0.5)); y += ln + u(1)
	if gear:
		if c.at == "" and side_ != "forge": var up: int = Gear.against(id, play.me.kit).up; Kit.text(self, "Better than yours" if up > 0 else "Worse than yours" if up < 0 else "As good as yours", Vector2(x, y), Color("9fdc80") if up > 0 else Color("e88a72") if up < 0 else Kit.DIM); y += ln
		if tempered > 0 and y < foot: Kit.text(self, "Tempered " + ["once", "twice", "three times"][mini(tempered, 3) - 1], Vector2(x, y), Kit.GOLD); y += ln
		for t in Find.said(id):
			for row in Kit.lines(t, w): if y < foot: Kit.text(self, row, Vector2(x, y), Kit.BONE); y += ln
	var words: String = str(Craft.thing(str(c.e.get("s", id))).get("words", "")) if not gear or c.e.has("s") else ""
	if words != "": for row in Kit.lines(play.tale.text(words), w, "aside"): if y < foot + ln * 0.5: Kit.text(self, row, Vector2(x, y + 2), Color("c9cfdc"), "aside"); y += Kit.line("aside")
func _why(r: Rect2, y: float) -> void: if _no[1] > 0.0: var t: String = _no[0]; Kit.text(self, t, Vector2(r.get_center().x, y), Color(Kit.BLOOD.lerp(Color.WHITE, 0.25), clampf(_no[1] * 3.0, 0.0, 1.0)), "serif", 1)

func _bag(s: Rect2, a: Vector2) -> void:
	var h := maxf(u(44), 32.0); var top := s.position.y + h + u(8); var foot := s.end.y; var dw := clampf(s.size.x * 0.31, u(190), u(270)); var gx := s.position.x + h + u(6); var gw := clampf(s.size.x * 0.36, u(160), u(290)); var bh := maxf(u(50), 34.0)
	Kit.shade(self, Rect2(0, 0, gx + gw + u(50), a.y), 0.90, 0.0, true); Kit.shade(self, Rect2(s.end.x - dw - u(60), 0, dw + u(60) + a.x - s.end.x, a.y), 0.0, 0.90, true)
	var many: bool = r_().bag.size() > 9; if not many: kind_ = "all"; gw += h; gx -= h
	var kh := minf(h, (foot - top) / KINDS.size())
	for i in KINDS.size() if many else 0:
		var k: Array = KINDS[i]; var q := Rect2(s.position.x, top + i * kh, h, kh); var on: bool = kind_ == k[0]; if on: Kit.glow(self, q.get_center(), h * 0.62, Color(Kit.EMBER, 0.34)); Kit.stud(self, Vector2(q.end.x + 1, q.get_center().y), u(2.6))
		Kit.mid(self, Kit.icon(k[1], int(minf(28, kh - 6))), q.get_center(), Color.WHITE if on or hot("k:" + k[0]) else Color(0.55, 0.54, 0.58)); spot("k:" + k[0], q, func() -> void: kind_ = k[0]; leaf = 0; sel = "")
	_grid(Rect2(gx, top, gw, foot - top), bag_cells(kind_), "Nothing of the kind"); stand.at.x = roundf((gx + gw + s.end.x - dw) * 0.5) + u(4)
	spot("him", Rect2(gx + gw, top, s.end.x - dw - gx - gw, foot - top), func() -> void: sel = "")
	var r := Rect2(s.end.x - dw, top, dw, foot - top); var c := _find_(bag_cells()); _purse(s, r_().gold)
	if c.is_empty(): _hero(r, bh); return
	_thing(r, c, bh); var act_ := act(c); _why(r, r.end.y - bh - u(5))
	if act_: button("do", Rect2(r.position.x, r.end.y - bh, dw, bh), act_[0], act_[1], "", true)
	elif c.at != "": Kit.text(self, "In your hand", Vector2(r.get_center().x, r.end.y - bh * 0.35), Kit.DIM, "aside", 1)
	if r_().slot_of(c.e) == "weapon" and c.at == "" and int(r_().sets[1 - r_().hand].w) != int(c.e.u) and r_().bag.filter(func(e: Dictionary) -> bool: return r_().slot_of(e) == "weapon").size() > 1: button("belt", Rect2(r.position.x, r.end.y - bh * 2 - u(6), dw, bh), "Keep at the belt", _wear.bind(c, 1 - r_().hand))
## Nothing touched: he himself, and what waits for him: a level that has not been used, a star that has not been lit
func _hero(r: Rect2, bh: float) -> void:
	var x := r.position.x; var w := r.size.x; var y := r.position.y + Kit.line("head") * 0.85; var made: Dictionary = play.tale.made; var rl := r_(); Kit.text(self, str(made.get("name", "")), Vector2(x, y), Color(1.1, 1.1, 1.1), "head"); y += Kit.line() * 1.05
	Kit.text(self, "%s, level %d" % [str(Rules.classes()[rl.cls].name), rl.level], Vector2(x, y), Kit.DIM); y += u(9); hud.bar(self, Rect2(x + 3, y, w - 6, maxf(u(4), 3.0)), rl.level_part(), 0.0, Kit.GOLD, 1.0); y += u(12)
	if rl.ups > 0:
		var gain: Dictionary = {"life": 10, "stamina": 12, "magic": 12}; y += Kit.line(); Kit.text(self, "You have grown. Where?", Vector2(x, y), Kit.BONE, "aside"); y += u(8); var qh := minf(bh, (r.end.y - y) / 3.0 - u(4))
		for k: String in ["life", "stamina", "magic"]:
			var q := Rect2(x, y, w, qh); button("up:" + k, q, "", func() -> void: if rl.pick(k): _sound("grow"); _glad_ = 1.0); var on := hot("up:" + k) or pressed("up:" + k); Kit.stroke(self, q, 0.7, u(12)); Kit.hair(self, x, q.end.y, w, Color(Kit.GOLD, 0.9 if on else 0.35)); var m := q.get_center().y; hud.bar(self, Rect2(x + u(8), m - 3, u(30), 6), 1.0, 0.0, hud.HUE[k], 1.0)
			Kit.text(self, k.capitalize(), Vector2(x + u(50), m + Kit.high("caps") * 0.35), Color.WHITE, "caps"); Kit.text(self, "%d + %d" % [int(rl.most()[k]), gain[k]], Vector2(q.end.x - u(6), m + Kit.high() * 0.35), Kit.GOLD, "serif", 2); y += qh + u(4)
		return
	for k: String in ["life", "stamina", "magic"]:
		y += Kit.line() + u(3); var most: float = rl.bars.most[k]; var now_: float = play.me.life if k == "life" else rl.bars.now[k]; Kit.text(self, k.capitalize(), Vector2(x, y), Kit.BONE); Kit.text(self, "%d of %d" % [roundi(now_), roundi(most)], Vector2(x + w, y), Kit.DIM, "serif", 2); y += u(6); hud.bar(self, Rect2(x + 3, y, w - 6, maxf(u(5), 4.0)), now_ / maxf(1.0, most), 0.0, hud.HUE[k], 1.0); y += u(7)
	if rl.stars > 0 and stars_there(): button("stars", Rect2(x, r.end.y - bh, w, bh), "Light a star", open_stars, "", true)
func stars_there() -> bool: return ResourceLoader.exists("res://rpg/ui/sky.gd")
func open_stars() -> void: pass

func _shop(s: Rect2, a: Vector2) -> void:
	var h := maxf(u(44), 32.0); var smith := Trade.smith(who); var top := s.position.y + h + u(8); var dw := clampf(s.size.x * 0.31, u(190), u(270)); var gw := clampf(s.size.x * 0.40, u(210), u(330)); var bh := maxf(u(50), 34.0)
	Kit.shade(self, Rect2(0, 0, s.position.x + gw + u(60), a.y), 0.93, 0.0, true); Kit.shade(self, Rect2(s.end.x - dw - u(130), 0, u(150), a.y), 0.0, 0.84, true); Kit.fill(self, Rect2(s.end.x - dw + u(20), 0, a.x - s.end.x + dw - u(20), a.y), Color(Kit.INK, 0.84))
	var l := shop_cells(); var turn_ := func(t: String) -> void: side_ = t; leaf = 0; sel = ""; _no[1] = 0.0
	_tabs(s, [["buy", "Buy", turn_.bind("buy")], ["sell", "Sell", turn_.bind("sell")]] + ([["forge", "Temper", turn_.bind("forge")]] if smith else []), side_); _purse(s, r_().gold)
	_grid(Rect2(s.position.x, top, gw, s.end.y - top), l, {"buy": "The table is empty until tomorrow", "sell": "You have nothing that would interest anybody", "forge": "Bring iron, and something worth it"}[side_])
	var r := Rect2(s.end.x - dw, top, dw, s.end.y - top); var c := _find_(l); var mx := (s.position.x + gw + r.position.x) * 0.5 + u(4); var name_ := Story.name_of(who); var purse: int = int(r_().shop(who).purse)
	Kit.shade(self, Rect2(0, a.y - u(170), a.x, u(170)), 0.0, 0.88)
	if _said[1] > 0.0:
		var rows := Kit.lines(_said[0], r.position.x - s.position.x - gw - u(24), "say"); var y := s.end.y - u(26) - Kit.line("small") - rows.size() * Kit.line("say"); for t in rows: y += Kit.line("say"); Kit.text(self, t, Vector2(mx, y), Color(Kit.BONE, clampf(_said[1] * 2.0, 0.0, 1.0)), "say", 1)
	Kit.text(self, name_, Vector2(mx, s.end.y - Kit.line("small") - u(4)), Color.WHITE, "caps", 1); Kit.text(self, "can pay %d" % purse, Vector2(mx, s.end.y - u(3)), Kit.DIM, "small", 1)
	if c.is_empty(): return
	_thing(r, c, bh * (2.0 if smith and side_ == "sell" else 1.0) + Kit.line()); var act_ := act(c); var by := r.end.y - bh; var gear := Gear.is_gear(str(c.e.get("id", c.id)))
	if side_ == "forge":
		var t := int(c.e.get("t", 0))
		if t < Craft.STEPS.size():
			var st: Dictionary = Craft.STEPS[t]; var have: int = r_().count("iron"); var ok: bool = have >= int(st.iron); var y := by - u(8); Kit.mid(self, Kit.icon("t:iron", 28), Vector2(r.position.x + 14, y - 5)); Kit.text(self, "%d iron" % st.iron, Vector2(r.position.x + 32, y), Kit.BONE if ok else Kit.BLOOD); Kit.text(self, "of your %d" % have if ok else "you have %d" % have, Vector2(r.position.x + 38 + Kit.wide("%d iron" % st.iron), y), Kit.DIM, "small"); Kit.text(self, str(int(st.gold)), Vector2(r.end.x, y), Kit.GOLD if r_().gold >= int(st.gold) else Kit.BLOOD, "serif", 2); Kit.mid(self, "d:gold@14", Vector2(r.end.x - Kit.wide(str(int(st.gold))) - 10, y - 5))
	else: var y := by - u(8) - (bh + u(6) if smith and side_ == "sell" and gear else 0.0); Kit.text(self, "Offered" if side_ == "sell" else "Price", Vector2(r.position.x, y), Kit.DIM); Kit.text(self, str(int(c.price)), Vector2(r.end.x, y), Kit.GOLD if side_ == "sell" or r_().gold >= c.price else Kit.BLOOD, "say", 2); Kit.mid(self, "d:gold@14", Vector2(r.end.x - Kit.wide(str(int(c.price)), "say") - 10, y - 5))
	if smith and side_ == "sell" and gear: button("break", Rect2(r.position.x, by - bh - u(6), dw, bh), "Break for %d iron" % Craft.iron_of(r_(), c.e), _break.bind(c))
	if _no[1] > 0.0: Kit.stroke(self, Rect2(r.position.x - 10, by, dw + 20, bh), 0.8); _why(r, by + bh * 0.6)
	elif act_: button("do", Rect2(r.position.x, by, dw, bh), act_[0], act_[1], "", act_[2])
func _heard(e: InputEvent) -> void:                                 # a finger on him turns him
	super(e)
	if stand and stand.on:
		if e is InputEventScreenDrag and _down.get(e.index, "") == "him": stand.turn += e.relative.x / look.uipx * 0.014
		elif e is InputEventMouseMotion and pressed("him"): stand.turn += e.relative.x / look.uipx * 0.014
