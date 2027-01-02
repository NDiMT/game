extends "res://dark/ui/page.gd"
## The pages the door and the pause have in common: settings and the book of things found.
const Names := preload("res://dark/ui/names.gd")
const Items := preload("res://game/items.gd")
const Book := preload("res://game/book.gd")
var input: Node
var tab := 0
var leaf := 0
var chosen_ := ""

func corner(what: Callable) -> void:                               # the way back, upper left
	var s: Rect2 = Kit.safe(look); var w := maxf(u(44), 34.0); button("back", Rect2(s.position.x, s.position.y, w, w), "", what, "p:back@20")
func dark(k := 0.6) -> void: Kit.fill(self, Rect2(Vector2.ZERO, Kit.art(look)), Color(0.015, 0.012, 0.02, k))

func settings(r: Rect2) -> void:                                     # six lines, each a thumb high
	var h := floorf(minf(r.size.y / 6.0, maxf(u(44), 30.0) * 1.25)); var y := r.position.y
	for o: Array in [["sound", "Sound"], ["music", "Music"], ["sense", "Look speed"]]:
		Kit.text(self, o[1], Vector2(r.position.x, y + h * 0.5 + 5)); var v: int = Set.v[o[0]]; var step := floorf(minf((r.size.x - 86) / 6.0, 30.0))
		for i in 6:
			var q := Rect2(r.end.x - step * (6 - i), y, step, h); var lit: bool = i <= v and (i > 0 or o[0] == "sense" or v > 0); if i == v and lit: Kit.glow(self, q.get_center() - Vector2(0, 4), 13, Color(Kit.EMBER, 0.35))
			if i == 0 and o[0] != "sense": Kit.text(self, "off", q.get_center() + Vector2(0, 5), Kit.EMBER if v == 0 else Kit.ASH, "serif", 1)
			else: Kit.mid(self, "way:now" if lit else "way:next", q.get_center())
			if hot(o[0] + str(i)): Kit.fill(self, Rect2(q.position.x + 3, q.end.y - 5, step - 6, 1), Kit.GOLD)
			spot(o[0] + str(i), q, func() -> void: Set.put(o[0], i, look, input))
		y += h
	var g := roundf(r.size.x * 0.5); g = maxf(g, 104.0)
	for o: Array in [["hand", "Attack with", "Left thumb" if Set.v.left else "Right thumb"], ["picture", "Picture", {"auto": "Quality: auto", "high": "Quality: high", "middle": "Quality: middle", "low": "Quality: low"}[Set.v.picture]], ["name", "They call you", Set.v.name]]:
		Kit.text(self, o[1], Vector2(r.position.x, y + h * 0.5 + 5)); var q := Rect2(r.end.x - g, y + 1, g, h - 2); Kit.nine(self, "plate:gold" if hot(o[0]) else "plate", q); Kit.text(self, o[2], q.get_center() + Vector2(0, 5), Kit.GOLD, "serif", 1); spot(o[0], q, _turn.bind(o[0]))
		if o[0] == "picture": var z := Rect2(r.position.x + 56, y + 1, q.position.x - r.position.x - 60, h - 2); Kit.nine(self, "plate:gold" if hot("pixels") else "plate", z); Kit.text(self, Set.PIXELS[Set.v.pixels], z.get_center() + Vector2(0, 5), Kit.GOLD, "serif", 1); spot("pixels", z, _turn.bind("pixels"))
		y += h
func _turn(k: String) -> void:
	match k:
		"hand": Set.put("left", not Set.v.left, look, input)
		"picture": Set.put("picture", Set.PICTURE[(Set.PICTURE.find(Set.v.picture) + 1) % 4], look, input)
		"pixels": Set.put("pixels", (Set.v.pixels + 1) % 3, look, input)
		"name": Set.put("name", Set.NAMES[(Set.NAMES.find(Set.v.name) + 1) % Set.NAMES.size()], look, input); named()
func named() -> void: pass

func _of(t: int) -> Array:                                            # the ids on one leaf of the book
	if t == 5: return Items.WEAPONS.keys().map(func(w: String) -> String: return "w:" + w)
	var cls: String = ["knight", "ranger", "mage", "cleric", ""][t]; return Items.ALL.keys().filter(func(i: String) -> bool: var f: Variant = Items.ALL[i].get("for", ""); return f == cls if f is String else (cls != "" and cls == f[0]))
func _card(id: String) -> Dictionary: return Items.card("w:%s:-:0" % id.substr(2) if id.begins_with("w:") else id)
func book(s: Rect2) -> void:
	var th := maxf(u(44), 34.0); var x := s.position.x + th + 8; var side := 150.0 if Kit.art(look).x > 520 else 132.0; var g := Rect2(s.position.x + 2, s.position.y + th + 8, s.size.x - side - 14, s.end.y - s.position.y - th - 10)
	for i in 6:
		var q := Rect2(x + i * (th + 4), s.position.y, th, th); Kit.nine(self, "plate:gold" if i == tab or hot("tab%d" % i) else "plate", q); Kit.mid(self, Kit.icon(["c:knight", "c:ranger", "c:mage", "c:cleric", "d:gold", "w:sword"][i], 30 if th > 38 else 24), q.get_center(), Color.WHITE if i == tab else Color(0.6, 0.6, 0.62)); spot("tab%d" % i, q, func() -> void: tab = i; leaf = 0; chosen_ = "")
	var l := _of(tab); var c := 34.0; var cols := floori(g.size.x / c); var rows := maxi(1, floori(g.size.y / c)); var per := cols * rows; var leaves := ceili(float(l.size()) / per); if leaves > 1: per -= 1; leaves = ceili(float(l.size()) / per)
	leaf = clampi(leaf, 0, leaves - 1); var found := 0; for id: String in l: if Book.seen(id.trim_prefix("w:")): found += 1
	for i in mini(per, l.size() - leaf * per):
		var id: String = l[leaf * per + i]; var q := Rect2(g.position + Vector2(i % cols, i / cols) * c, Vector2(c - 2, c - 2)); var seen := Book.seen(id.trim_prefix("w:")); var open := Book.open(id.trim_prefix("w:")); if chosen_ == "" and seen: chosen_ = id
		var rare: int = _card(id).rare if seen else 0; Kit.nine(self, "slot", q); if id == chosen_: Kit.glow(self, q.get_center(), 22, Color(Color(Kit.LIGHT[rare]), 0.5))
		Kit.mid(self, Kit.icon(id, 28), q.get_center(), Color.WHITE if seen else Color(0.24, 0.22, 0.26) if open else Color(0.0, 0.0, 0.0, 0.5)); if not open: Kit.mid(self, "p:lock@20", q.get_center(), Color(0.75, 0.75, 0.8))
		if id == chosen_ or hot(id): Kit.nine(self, "frame:gold", q, 9)
		spot(id, q, func() -> void: chosen_ = id)
	if leaves > 1: var q := Rect2(g.position + Vector2(cols - 1, rows - 1) * c, Vector2(c - 2, c - 2)); Kit.nine(self, "plate:gold" if hot("leaf") else "plate", q); Kit.text(self, "%d/%d" % [leaf + 1, leaves], q.get_center() + Vector2(0, 5), Kit.GOLD, "serif", 1); spot("leaf", q, func() -> void: leaf = (leaf + 1) % leaves)
	# the thing itself
	var p := Rect2(s.end.x - side, s.position.y, side, s.size.y); Kit.hang(self, Rect2(p.position + Vector2(0, 7), p.size - Vector2(0, 7))); Kit.rod(self, p.position.x - 5, p.position.y, side + 10, "bronze"); var m := Vector2(roundf(p.get_center().x), p.position.y)
	if chosen_ != "":
		var k := _card(chosen_); var bare := chosen_.trim_prefix("w:"); var seen := Book.seen(bare); var rare: int = k.rare if seen else 0; Kit.glow(self, m + Vector2(0, 50), 52, Color(Color(Kit.LIGHT[rare]), 0.35)); Kit.mid(self, Kit.icon(chosen_, 56), m + Vector2(0, 50), Color.WHITE if seen else Color(0.08, 0.07, 0.09)); var y := 96.0
		if seen: y += Kit.line() * Kit.block(self, k.name, m + Vector2(0, y), side - 20, Color(Kit.LIGHT[rare]).lerp(Color.WHITE, 0.25), 1) + 4; y += Kit.line() * Kit.block(self, k.text, m + Vector2(0, y), side - 22, Kit.BONE, 1); Kit.block(self, Names.whose(k.id, "knight", k), m + Vector2(0, y + 6), side - 20, Kit.DIM, 1)
		elif Book.open(bare): Kit.block(self, "Not found yet. It is down there somewhere", m + Vector2(0, y), side - 22, Kit.DIM, 1)
		else: Kit.block(self, "Opens when you have brought home %d teeth" % int(Items.ALL.get(bare, Items.WEAPONS.get(bare, {})).get("lock", 0)), m + Vector2(0, y), side - 22, Kit.DIM, 1)
	else: Kit.block(self, "Nothing found yet. Go and look", m + Vector2(0, 60), side - 22, Kit.DIM, 1)
	Kit.text(self, "%d of %d found" % [found, l.size()], Vector2(m.x, p.end.y - 34), Kit.BONE, "serif", 1); Kit.text(self, "%d teeth at home" % Book.teeth(), Vector2(m.x, p.end.y - 19), Kit.GOLD, "serif", 1)
