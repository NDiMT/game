extends RefCounted
## How a found thing is shown, the same everywhere: beside a drop, at the wall of the forge, on the hero page.
##   card(page, id, kit, at, price, beat) a small card, `at` its upper left corner; tall(id, ..) how high it will be      face(page, id, rect, lit) only the picture in its frame      kind(id) "Epic helmet"
const Kit := preload("res://dark/ui/kit.gd")
const Gear := preload("res://game/gear.gd")
const WHAT := {"weapon": "weapon", "helm": "helmet", "chest": "armour", "hands": "gloves", "feet": "boots"}
const EMPTY := {"weapon": "Bare hands", "helm": "No helmet", "chest": "No armour", "hands": "No gloves", "feet": "No boots"}
const W := 212.0
static func kind(id: String) -> String: var l := Gear.look(id); return "%s %s" % [str(Gear.RARE[l.rare]).capitalize(), WHAT.get(l.slot, "thing")]
static func face(c: CanvasItem, id: String, r: Rect2, lit := 0.0, tint := Color.WHITE) -> void:
	var rare: int = Gear.look(id).rare; Kit.nine(c, "slot", r); Kit.glow(c, r.get_center(), r.size.x * (0.62 + 0.15 * lit), Color(Kit.hue(rare), 0.26 + 0.05 * rare + 0.25 * lit)); Kit.mid(c, Kit.of({"id": id}, int(r.size.x) - 8), r.get_center(), tint); Kit.rim(c, r, rare, tint)
static func said(id: String) -> PackedStringArray: return "·".join(PackedStringArray(Gear.lines(id))).replace(" · ", "·").split("·", false)      # one thing it does, one line
static func _rows(id: String) -> Array:                            # [name lines, what it does, one row each]
	var l := []; for t in said(id): for x in Kit.lines(t, W - 24.0): l.append([x, l.size()])
	var n := Kit.lines(Gear.name(id), W - 80.0, "caps"); var f := "caps"; if n.size() > 2: f = "serif"; n = Kit.lines(Gear.name(id), W - 80.0, f)      # a long name in the smaller hand, whole
	return [n.slice(0, 3), l.slice(0, 4), f]
static func tall(id: String, price := -1, short := false) -> float:
	if short: return 50.0
	var r := _rows(id); return 54.0 + r[1].size() * Kit.line() + 6.0 + (20.0 if price >= 0 else 0.0)
## What lies there: no box, a stroke of ink between two hairs of brass
static func card(c: CanvasItem, id: String, kit: RefCounted, at: Vector2, price := -1, gold := 0, a := 1.0, beat := 0.0, short := false) -> Rect2:
	var rare: int = Gear.look(id).rare; var r := Rect2(at.round(), Vector2(W, tall(id, price, short))); var see := Color(1, 1, 1, a); var rows := _rows(id); var ln := float(Kit.line()); var up: int = Gear.against(id, kit).up
	Kit.stroke(c, r.grow_individual(16, 0, 16, 0), 0.86 * a, 26.0); for y: float in [r.position.y, r.end.y - 1]: Kit.hair(c, r.position.x, y, W, Color(Kit.hue(rare) if rare > 0 else Kit.GOLD, 0.8 * a))
	var m := r.position + Vector2(29, 25); Kit.glow(c, m, 40.0, Color(Kit.hue(rare), (0.22 + 0.06 * rare + 0.08 * beat) * a)); Kit.mid(c, Kit.thing(id, 40), m, see)
	var n: PackedStringArray = rows[0]; var f: String = rows[2]; var ch := float(Kit.line(f)); var y := r.position.y + 25.0 - (n.size() - 1) * ch * 0.5 + (Kit.high(f) * 0.35 if n.size() > 1 else -1.0)
	for t in n: Kit.text(c, t, Vector2(r.position.x + 54, y), Color(1.08, 1.08, 1.08, a) if f == "caps" else Color(Kit.GOLD, a), f); y += ch
	if n.size() == 1: Kit.text(c, kind(id), Vector2(r.position.x + 54, y - 1), Color(Kit.ink(rare), a), "small")
	if up != 0: Kit.arrow(c, Vector2(r.end.x - 13, r.position.y + 24), up, beat)
	if short: return r                                              # no time to read: what it is, and whether it is better
	y = r.position.y + 50 + ln * 0.8
	for q: Array in rows[1]: Kit.text(c, q[0], Vector2(r.position.x + 10, y), Color(Kit.BONE, a)); y += ln
	if price >= 0: Kit.pic(c, "d:gold@14", Vector2(r.position.x + 9, r.end.y - 20)); Kit.text(c, str(price), Vector2(r.position.x + 27, r.end.y - 8), Color(Kit.GOLD if gold >= price else Kit.BLOOD, a)); Kit.text(c, "You have %d" % gold, Vector2(r.end.x - 10, r.end.y - 8), Color(Kit.DIM, a), "small", 2)
	return r
## The set a piece belongs to, for the hero page: name, how many of it are worn, what two and four of them give
static func pips(c: CanvasItem, p: Vector2, n: int, most := 4) -> void:
	for i in most: Kit.fill(c, Rect2(p.x + i * 8, p.y, 6, 6), Color(0, 0, 0, 0.8)); Kit.fill(c, Rect2(p.x + 1 + i * 8, p.y + 1, 4, 4), Kit.GOLD if i < n else Color("3a342e"))
