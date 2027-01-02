extends RefCounted
## How a found thing is shown, the same everywhere: beside a drop, at the wall of the forge, on the hero page.
##   card(page, id, kit, at, price, beat) a small card, `at` its upper left corner; tall(id, ..) how high it will be      face(page, id, rect, lit) only the picture in its frame      kind(id) "Epic helmet"
const Kit := preload("res://dark/ui/kit.gd")
const Gear := preload("res://game/gear.gd")
const WHAT := {"weapon": "weapon", "helm": "helmet", "chest": "armour", "hands": "gloves", "feet": "boots"}
const EMPTY := {"weapon": "Bare hands", "helm": "No helmet", "chest": "No armour", "hands": "No gloves", "feet": "No boots"}
const W := 206.0
static func kind(id: String) -> String: var l := Gear.look(id); return "%s %s" % [str(Gear.RARE[l.rare]).capitalize(), WHAT.get(l.slot, "thing")]
static func face(c: CanvasItem, id: String, r: Rect2, lit := 0.0, tint := Color.WHITE) -> void:
	var rare: int = Gear.look(id).rare; Kit.nine(c, "slot", r); Kit.glow(c, r.get_center(), r.size.x * (0.62 + 0.15 * lit), Color(Kit.hue(rare), 0.26 + 0.05 * rare + 0.25 * lit)); Kit.mid(c, Kit.of({"id": id}, int(r.size.x) - 8), r.get_center(), tint); Kit.rim(c, r, rare, tint)
static func said(id: String) -> PackedStringArray: return "·".join(PackedStringArray(Gear.lines(id))).replace(" · ", "·").split("·", false)      # one thing it does, one line
static func _rows(id: String) -> Array:                            # [name lines, what it does, one row each]
	var l := []; for t in said(id): for x in Kit.lines(t, W - 18.0): l.append([x, l.size()])
	return [Kit.lines(Gear.name(id), W - 74.0).slice(0, 2), l.slice(0, 6)]
static func tall(id: String, price := -1, short := false) -> float:
	if short: return 46.0
	var r := _rows(id); return 42.0 + r[1].size() * Kit.line() + 5.0 + (17.0 if price >= 0 else 0.0)
static func card(c: CanvasItem, id: String, kit: RefCounted, at: Vector2, price := -1, gold := 0, a := 1.0, beat := 0.0, short := false) -> Rect2:
	var rare: int = Gear.look(id).rare; var r := Rect2(at.round(), Vector2(W, tall(id, price, short))); var see := Color(1, 1, 1, a); var rows := _rows(id); var ln := float(Kit.line())
	Kit.glow(c, r.get_center(), W * 0.62, Color(0, 0, 0, 0.5 * a)); Kit.fill(c, r.grow(-3), Color(0.01, 0.01, 0.012, 0.9 * a)); Kit.nine(c, "plate", r, 16, Color(1, 1, 1, 0.93 * a)); Kit.fill(c, Rect2(r.position + Vector2(4, 4), Vector2(W - 8, 36)), Color(Kit.hue(rare), (0.13 + 0.03 * rare) * a)); Kit.rim(c, r, rare, see)
	face(c, id, Rect2(r.position + Vector2(6, 5), Vector2(35, 35)), 0.0, see)
	var n: PackedStringArray = rows[0]; var y := r.position.y + (17 if n.size() == 1 else 16)
	for t in n: Kit.text(c, t, Vector2(r.position.x + 47, y), Color(Kit.ink(rare), a)); y += ln
	if n.size() == 1: Kit.text(c, kind(id), Vector2(r.position.x + 47, y), Color(Kit.DIM, a), "small")
	Kit.arrow(c, Vector2(r.end.x - 17, r.position.y + 22), Gear.against(id, kit).up, beat)
	if short: return r                                              # no time to read: what it is, and whether it is better
	y = r.position.y + 42 + ln - 3
	for q: Array in rows[1]: Kit.text(c, q[0], Vector2(r.position.x + 10, y), Color(Kit.BONE, a)); y += ln
	if price >= 0: Kit.pic(c, "d:gold@14", Vector2(r.position.x + 9, r.end.y - 20)); Kit.text(c, str(price), Vector2(r.position.x + 27, r.end.y - 8), Color(Kit.GOLD if gold >= price else Kit.BLOOD, a)); Kit.text(c, "You have %d" % gold, Vector2(r.end.x - 10, r.end.y - 8), Color(Kit.DIM, a), "serif", 2)
	return r
## The set a piece belongs to, for the hero page: name, how many of it are worn, what two and four of them give
static func pips(c: CanvasItem, p: Vector2, n: int, most := 4) -> void:
	for i in most: Kit.fill(c, Rect2(p.x + i * 8, p.y, 6, 6), Color(0, 0, 0, 0.8)); Kit.fill(c, Rect2(p.x + 1 + i * 8, p.y + 1, 4, 4), Kit.GOLD if i < n else Color("3a342e"))
