extends RefCounted
## The drawer at the left edge: seven groups, the recipes of one as pictures, below what the one under the finger needs. What can be made glows; one touch makes it. A long touch only looks. Buildings are then dragged to their place on the land. On a bench an eighth group mends.
const SIGNS := {"tools": "axe", "fire": "b_campfire", "camp": "b_chest", "parts": "cord", "wear": "thatch_hat", "arms": "spear", "oils": "ember_oil", "mend": "u_mend"}
var face: Node
var game: Node
var k: RefCounted
var group := "tools"
var sel := ""
var _tip := ""
var _made := ["", -9.0]
func opened(n: String, t: Object) -> void:
	if n != "make": return
	sel = ""; var l: Array = game.making.lit; if t != null and mends(): group = "mend" if not worn_out().is_empty() else group
	if group == "mend" and not mends() or not groups().has(group): group = "tools"
	for g: String in groups(): if not l.any(func(id: String) -> bool: return game.data.recipe(id).group == group) and l.any(func(id: String) -> bool: return game.data.recipe(id).group == g): group = g
func groups() -> Array:
	var o := []; for g: Dictionary in game.data.groups: if of(g.id): o.append(g.id)
	if mends(): o.append("mend")
	return o
func of(g: String) -> Array: return game.data.recipes.filter(func(r: Dictionary) -> bool: return r.group == g and game.making.shown(r))
func mends() -> bool: return game.me.bench and not worn_out().is_empty()
func worn_out() -> Array:                                       # [[where, i, stack, needs], ...]
	var o := []; var P: RefCounted = game.me.pockets
	for w: String in P.worn: var c: Dictionary = game.making.Rules.mend(P.worn[w], game.data); if c: o.append(["worn", w, P.worn[w], c])
	for i in P.slots.size(): var c: Dictionary = game.making.Rules.mend(P.slots[i], game.data); if c: o.append(["slot", i, P.slots[i], c])
	return o
func sig() -> Array: return [game.me.pockets.changed, group, sel, game.me.bench, int(face.beat * 20.0) if face.beat - _made[1] < 0.5 else 0, face.p.hud.two, face.p.hud.bar_top]
func art(r: Dictionary) -> String: return r.makes if k.has(r.makes) else "b_" + str(r.makes)
func tell(_pre: String, id: String) -> void:                     # a long touch: only look
	if game.data.recipe(id).is_empty(): return
	if face.page != "make": face.open("make")
	group = game.data.recipe(id).group; sel = id
func now(id: String) -> void:
	var r: Dictionary = game.data.recipe(id); sel = id
	if game.making.can(id) != "": face.no(); return
	if game.me.make(id): _made = [id, face.beat]; if r.get("builds", false): face.close()
func draw(s: Control) -> void:
	var low: float = face.p.hud.bar_top - 6.0; var x: float = k.safe[0] + 6.0; var y: float = maxf(6.0, k.safe[1] * 0.6); var gs := groups(); var h := low - y; var gh := minf(46.0, (h - 16.0) / maxi(7, gs.size()))
	var r := Rect2(x, y, 372, h); s.panel(r)
	for i in gs.size():
		var g: String = gs[i]; var q := Rect2(x + 8, y + 8 + i * gh, 48, gh - 3); var on: bool = g == group; s.spot("g_" + g, q, func() -> void: group = g; sel = ""); s.nine("slot_on" if on else "slip", q, 11.0, Color.WHITE if on else Color(1, 1, 1, 0.9 if s.hot("g_" + g) else 0.55))
		s.pic(SIGNS[g], Rect2(q.get_center() - Vector2(19, 19), Vector2(38, 38)), Color(1, 1, 1, 1.0 if on else 0.8)); var ready_: bool = game.making.lit.any(func(id: String) -> bool: return game.data.recipe(id).group == g)
		if ready_ and not on: s.dot(Vector2(q.end.x - 6, q.position.y + 7), 4.5, k.INK); s.dot(Vector2(q.end.x - 6, q.position.y + 7), 3.4, k.GOLD)
	var gx := x + 64.0; var low_h := 92.0;  var l: Array = worn_out() if group == "mend" else of(group); var rows := ceili((l.size() + (1 if group == "camp" and game.me.has("lay_ring") else 0)) / 5.0); var c := minf(60.0, (h - low_h - 16.0) / maxi(rows, 3)); var gy := y + 10.0
	for i in l.size():
		var q := Rect2(gx + (i % 5) * 60.0, gy + i / 5 * c, 56, c - 4)
		if group == "mend": _mend(s, l[i], q, i); continue
		var id: String = l[i].id; var can: String = game.making.can(id); var n := "r_" + id; var lit := can == ""; s.spot(n, q, now.bind(id) if lit else func() -> void: sel = id)
		if lit: s.pic("glow", q.grow(9), Color(1.0, 0.7, 0.3, 0.35))
		s.nine("slot_on" if lit else "slot", q.grow(-1.5) if s.down(n) else q, 11.0, Color(1, 1, 1, 1.0 if lit else 0.75)); var b := minf(q.size.x, q.size.y) + 2.0; s.pic(art(l[i]), Rect2(q.get_center() - Vector2(b, b) / 2, Vector2(b, b)), Color.WHITE if lit else Color(0.62, 0.58, 0.72, 0.85) if can == "missing" else Color(0.34, 0.28, 0.44, 0.85))
		if can == "bench": s.pic("b_bench", Rect2(q.end - Vector2(24, 23), Vector2(23, 23)))
		if id == sel: s.nine("halo", q.grow(4), 20.0, Color(1, 0.9, 0.6, 0.0)); s.flat(Rect2(q.position.x + 10, q.end.y - 2.5, q.size.x - 20, 2.5), k.CREAM)
		if _made[0] == id and face.beat - _made[1] < 0.45: var t: float = (face.beat - _made[1]) / 0.45; s.pic("halo", q.grow(6 + 26 * t), Color(1, 0.85, 0.5, 1.0 - t))
	if group == "camp" and game.me.has("lay_ring"):              # not a recipe but a skill: three things in a ring
		var q := Rect2(gx + (l.size() % 5) * 60.0, gy + l.size() / 5 * c, 56, c - 4); s.slot("r_ring", q, ["b_ring_laid"], func() -> void: face.close(); game.me.lay_ring(), {"kind": "slot_on"}); s.pic("s_lay_ring", Rect2(q.end - Vector2(24, 24), Vector2(24, 24)))
	var end := gy + maxi(rows, 1) * c + 4.0; _below(s, Rect2(gx, end, 298, y + h - end - 8.0))
func _below(s: Control, r: Rect2) -> void:                       # name, its sentence, and the needs with what is missing plain to see
	s.nine("slip", r, 13.0); var id := sel; if id == "" and face.hot.begins_with("r_"): id = face.hot.substr(2)
	if group == "mend": s.say("Mend", r.position + Vector2(14, 18), 19, {"f": "head"}); s.para("Half the price, more than half its life.", r.position + Vector2(14, 34), r.size.x - 24, 13, {"c": k.DIM}); return
	if id == "": var l: Array = of(group); for q: Dictionary in l: if game.making.can(q.id) == "": id = q.id; break
	if id == "" and of(group): id = of(group)[0].id
	if id == "":
		var g: String = ""; for q: Dictionary in game.data.groups: if q.id == group: g = q.name
		s.say(g, r.position + Vector2(14, r.size.y / 2), 19, {"f": "head"}); return
	var q: Dictionary = game.data.recipe(id); var can: String = game.making.can(id); var tall := r.size.y > 140.0; var z := minf(r.size.y - 74.0, 104.0); var tw := r.size.x - 20.0 - (z if tall else 0.0); var y := r.position.y + 15.0
	if tall: s.pic("glow", Rect2(r.end.x - z - 18, r.position.y - 4, z + 24, z + 24), Color(1.0, 0.7, 0.4, 0.28)); s.pic(art(q), Rect2(r.end.x - z - 6, r.position.y + 6, z, z))
	s.say(game.data.name(q.makes) + ("  ×%d" % q.n if int(q.n) > 1 else ""), Vector2(r.position.x + 12, y), 19, {"f": "head", "w": tw}); y += 11.0; var line := str(q.get("line", ""))
	if tall:
		y += s.para(line, Vector2(r.position.x + 12, y), tw, 13, {"c": k.DIM}) + 2.0; var n := 0
		for f: Array in face.p.bag.facts(str(q.makes)): if f.size() < 3 and n < 3 and y < r.end.y - 62: s.say(f[0], Vector2(r.position.x + 12, y + 8), 13); y += 16.0; n += 1
	else: s.say(line, Vector2(r.position.x + 12, y + 8), 13, {"c": k.DIM, "w": tw})
	y = r.end.y - 46.0; var x := r.position.x + 8.0
	for n: String in q.needs:
		var have: int = game.me.pockets.count(n); var need: int = int(q.needs[n]); var ok := have >= need; s.nine("slot", Rect2(x, y, 40, 40), 10.0, Color(1, 1, 1, 1.0) if ok else Color(1.0, 0.55, 0.5)); s.pic(n, Rect2(x + 2, y + 1, 36, 36), Color(1, 1, 1, 1.0 if ok else 0.55)); s.say("%d/%d" % [mini(have, 99), need], Vector2(x + 44, y + 21), 15, {"c": k.GOOD if ok else k.BAD}); x += 48.0 + k.wide("%d/%d" % [mini(have, 99), need], 15) + 5.0
	if can == "bench": s.pic("b_bench", Rect2(r.end.x - 44, y, 40, 40)); s.pic("u_warn", Rect2(r.end.x - 20, y - 2, 20, 20))
func _mend(s: Control, m: Array, q: Rect2, i: int) -> void:
	var ok: bool = game.me.pockets.has(m[3]); var n: String = m[3].keys()[0]; s.slot("mend%d" % i, q, [m[2][0], 1, m[2][2], 0.0], func() -> void: game.making.mend(m[0], m[1]), {"kind": "slot_on" if ok else "slot", "dim": 1.0 if ok else 0.6}); s.pic(n, Rect2(q.position + Vector2(-2, -3), Vector2(24, 24))); s.say("%d/%d" % [game.me.pockets.count(n), m[3][n]], q.position + Vector2(22, 9), 11, {"c": k.GOOD if ok else k.BAD, "shade": 1.0})
