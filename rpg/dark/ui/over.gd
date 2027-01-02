extends "res://dark/ui/pages.gd"
## What stands before the game: pause = the hero and what he wears (with friends the world goes on), settings, the book, and the end of a run. mode: "" "pause" "set" "book" "end"
const Run := preload("res://game/run.gd")
const Find := preload("res://dark/ui/find.gd")
const Stand := preload("res://dark/ui/stand.gd")
var hud: Control
var play: Node
var mode := ""
var _held := 0                                                  # when the world was stopped
var _since := 0.0
var stand: Node3D                                                # the figure on the hero page
var piece := ""                                                 # the slot one looks at there
func setup(hud_: Control) -> void: hud = hud_; play = hud.play; input = hud.input; start(hud.look)
func show_page(m: String) -> void:
	if mode == m: return
	var was := mode; mode = m; at = ""; _since = 0.0
	if was == "": input.clear(); input.on = false
	if m == "" : input.on = true
	if m == "pause" and was != "pause": piece = ""
	if (m == "pause") != (stand != null): _figure(m == "pause")
	if was == "" and m != "end" and play.link.seats.size() < 2: _hold(true); _held = Time.get_ticks_msec()      # alone: everything stands still
	if m in ["", "end"] and _held > 0:
		var gone := Time.get_ticks_msec() - _held; _held = 0; _hold(false)
		for q: Node in play.monsters.values(): if q.get("blow") is Dictionary and q.blow.has("at"): q.blow.at += gone                        # a blow that was under way comes as late as it would have
func _hold(yes: bool) -> void:
	var top := look.get_parent()
	if top.has_method("hold"): top.hold(yes)
	else: top.set_process(not yes)
func back() -> void:
	if mode in ["book", "set"]: show_page("pause")
	elif mode == "pause" and piece != "": piece = ""
	elif mode == "pause": show_page("")
func missed(_p: Vector2) -> void: pass
func named() -> void: play.called = Set.v.name
func taken() -> Array: return [Rect2(Vector2.ZERO, Kit.art(look))] if mode != "" else []
func _process(dt: float) -> void:
	super(dt); deaf = mode == ""
	if play == null: return
	if play.phase in ["over", "won"]:
		if mode in ["", "pause", "set", "book"] and play.since > 1.6: show_page("end")
	elif mode == "end": show_page("")
	if mode != "": _since += dt
func leave() -> void:                                               # back to the door
	var top := look.get_parent(); if _held > 0: _held = 0; _hold(false)
	top.leave()
func _draw() -> void:
	first()
	match mode:
		"pause": _pause()
		"set": _options()
		"book": dark(0.72); corner(back); book(Kit.safe(look))
		"end": _end()
	last()

func _figure(on: bool) -> void:                                      # he stands in the dark somewhere under the floor, and one looks at him from there
	if on: stand = Stand.new(); stand.setup(play)
	else: stand.leave(); stand = null
func _exit_tree() -> void: if stand: stand.leave(); stand = null
func _worn(slot: String) -> String:
	if slot == "weapon": return play.me.kit.weapon.id
	var w: Variant = play.me.kit.get("worn"); return str(w.get(slot, "")) if w is Dictionary else ""
func _sets() -> Dictionary: return play.me.kit.sets() if play.me.kit.has_method("sets") else {}

func _options() -> void:
	dark(0.66); corner(back); var s: Rect2 = Kit.safe(look); var w := minf(s.size.x - 2.0 * (maxf(u(44), 34.0) + 10.0), 330.0); var r := Rect2(roundf(Kit.art(look).x * 0.5 - w * 0.5), s.position.y, w, s.size.y)
	Kit.hang(self, Rect2(r.position + Vector2(0, 7), r.size - Vector2(0, 7))); Kit.rod(self, r.position.x - 5, r.position.y, r.size.x + 10, "iron"); settings(Rect2(r.position + Vector2(16, 18), r.size - Vector2(32, 36)))

## The hero: he turns in the middle, what he wears hangs around him, and on the cloth to the right stands what one has touched; else his sets and the small things he carries
func _pause() -> void:
	var s: Rect2 = Kit.safe(look); var a := Kit.art(look); var alone: bool = play.link.seats.size() < 2; var bh := maxf(u(44), 30.0); var y0 := s.position.y
	Kit.text(self, Names.CLASS[play.cls].name, Vector2(s.position.x, y0 + 15), Color.WHITE, "caps"); var x := s.position.x + Kit.wide(Names.CLASS[play.cls].name, "caps") + 14.0
	Kit.pic(self, "d:gold@14", Vector2(x, y0 + 4)); x += 17.0 + Kit.text(self, str(play.gold), Vector2(x + 17, y0 + 15), Kit.GOLD) + 14.0
	Kit.text(self, ("Stopped" if alone else "Not stopped. The others go on") + ("" if play.link.code == "" else "    Your letters: " + play.link.code), Vector2(x, y0 + 15), Kit.DIM)
	# below: where to
	var by := s.end.y - bh; var side := clampf(roundf(s.size.x * 0.29), 150.0, 206.0); var b := [["on", "Go on", show_page.bind("")], ["set", "Options", show_page.bind("set")], ["book", "Book", show_page.bind("book")], ["leave", "Leave", leave]]; var room := s.size.x - side - 10.0; var bw := floorf(room / 4.0)
	for i in 4: button(b[i][0], Rect2(s.position.x + i * bw, by, bw - 5, bh), b[i][1], b[i][2], "", i == 0)
	# the five
	var top := y0 + 24.0; var high := by - top - 6.0; var f := maxf(1.0, floorf(minf(48.0, high / 3.0 - 6.0))); var mid := s.position.x + roundf(room * 0.5); var row := floorf(high / 3.0); var nw := mid - s.position.x - f - 58.0
	for q: Array in [["helm", 0, 0], ["chest", 0, 1], ["hands", 0, 2], ["weapon", 1, 0], ["feet", 1, 2]]:
		var slot: String = q[0]; var id := _worn(slot); var left: bool = q[1] == 0; var r := Rect2(s.position.x if left else s.position.x + room - 6.0 - f, top + q[2] * row + floorf((row - f) * 0.5), f, f); var on := piece == slot; var tx := r.end.x + 7.0 if left else r.position.x - 7.0; var al := 0 if left else 2
		if id != "": Find.face(self, id, r, 1.0 if on or hot(slot) else 0.0)
		else: Kit.nine(self, "slot", r); Kit.nine(self, "frame:iron", r, 16, Color(0.5, 0.5, 0.55))
		if on: Kit.nine(self, "frame:gold", r.grow(2))
		var n: PackedStringArray = Kit.lines(Find.Gear.name(id) if id != "" else Find.EMPTY[slot], nw).slice(0, 3); var ty := r.get_center().y + 5.0 - (n.size() - 1) * Kit.line() * 0.5
		for t in n: Kit.text(self, t, Vector2(tx, ty), Kit.ink(Find.Gear.look(id).rare) if id != "" else Kit.ASH, "serif", al); ty += Kit.line()
		spot(slot, r.merge(Rect2(tx - (0.0 if left else maxf(nw, 0.0)), r.position.y, maxf(nw, 0.0), f)), func() -> void: piece = "" if piece == slot else slot)
	if stand: stand.at = Vector2(mid, 0.0)
	var c := Rect2(s.end.x - side, y0, side, s.size.y); Kit.hang(self, Rect2(c.position + Vector2(0, 7), c.size - Vector2(0, 7))); Kit.rod(self, c.position.x - 5, c.position.y, side + 10, Find.Gear.look(_worn(piece)).rare if piece != "" and _worn(piece) != "" else "iron")
	if piece != "": _about(c, _worn(piece))
	else: _all(c)
func _about(c: Rect2, id: String) -> void:                            # one of the five
	var x := c.position.x + 12.0; var w := c.size.x - 22.0; var y := c.position.y + 27.0; var ln := float(Kit.line())
	if id == "": Kit.block(self, Find.EMPTY[piece] + ". Something down there wears yours", Vector2(x, y), w, Kit.DIM); return
	var rare: int = Find.Gear.look(id).rare; y += ln * Kit.block(self, Find.Gear.name(id), Vector2(x, y), w, Kit.ink(rare), 0, 2); Kit.text(self, Find.kind(id), Vector2(x, y), Kit.DIM); y += ln + 5.0
	for t in Find.said(id): if Find.Gear.look(id).slot == "weapon" or t != Find.Gear.SETS[Find.Gear.look(id).set].name: y += ln * Kit.block(self, t, Vector2(x, y), w, Kit.BONE)
	var k: Dictionary = Find.Gear.card(id)
	if str(k.get("dry", "")) != "": y += 3.0; y += ln * Kit.block(self, k.dry, Vector2(x, y), w, Kit.ASH)
	if Find.Gear.look(id).slot != "weapon": y += 6.0; _one_set(Find.Gear.look(id).set, x, y, w, c.end.y - 14.0)
func _one_set(key: String, x: float, y: float, w: float, foot: float, short := false) -> float:
	var d: Dictionary = Find.Gear.SETS[key]; var n: int = _sets().get(key, 0); var ln := float(Kit.line()); Kit.text(self, d.name, Vector2(x, y), Kit.GOLD if n > 1 else Kit.BONE); y += ln
	Find.pips(self, Vector2(x, y - 7), n); Kit.text(self, "%d of 4" % n, Vector2(x + 38, y), Kit.DIM); y += ln
	for q: Array in [[2, d.two], [4, d.four]]:
		if short and (n < q[0] and not (q[0] == 2 and n < 2) and not (q[0] == 4 and n >= 2) or q[0] == 2 and n >= 4): continue
		var l := Kit.lines("%d: %s" % q, w); if y + (l.size() - 1) * ln > foot: break
		for t in l: Kit.text(self, t, Vector2(x, y), Kit.GOLD if n >= q[0] else Kit.ASH); y += ln
	return y + 5.0
func _all(c: Rect2) -> void:                                          # nothing touched: the sets he has begun, and what he carries
	var x := c.position.x + 12.0; var w := c.size.x - 22.0; var y := c.position.y + 27.0; var k := _sets(); var l := k.keys(); l.sort_custom(func(p: String, q: String) -> bool: return k[p] > k[q]); var ids: Array = play.me.kit.ids; var rows := ceili(ids.size() / floorf(w / 30.0)); var foot := c.end.y - 14.0 - minf(rows * 30.0, c.size.y * 0.45)
	if l.is_empty(): y += Kit.line() * Kit.block(self, "You wear nothing but yourself", Vector2(x, y), w, Kit.DIM)
	for key: String in l.slice(0, 3): if y + Kit.line() < foot: y = _one_set(key, x, y, w, foot, true)
	var n := 0; var per := floori(w / 30.0); y = maxf(y - 6.0, c.end.y - 12.0 - rows * 30.0) if y < c.end.y - 12.0 - rows * 30.0 else y - 6.0
	for id: String in ids:
		var q := Vector2(x + n % per * 30, y + n / per * 30); if q.y + 26 > c.end.y - 4: break
		Kit.pic(self, Kit.of({"id": id}, 28), q); n += 1

func _end() -> void:
	var k := clampf(_since * 1.4, 0.0, 1.0); dark(0.80 * k); var s: Rect2 = Kit.safe(look); var m := roundf(Kit.art(look).x * 0.5); var won: bool = play.phase == "won"; var tight: bool = Kit.art(look).y < 270; var tint := Color(1, 1, 1, k); var bh := maxf(u(46), 32.0); var t: Dictionary = play.tally
	var y := s.position.y + (30.0 if tight else 44.0) + maxf(0.0, roundf((s.size.y - bh - 170.0) * 0.4)); if won: Kit.glow(self, Vector2(m, y), 150, Color(Kit.GOLD, 0.35 * k))
	Kit.text(self, "Alive Again" if won else "Dead Again", Vector2(m, y), tint, "black", 1); y += 20
	var where := "Room %d of %s. " % [maxi(1, play.spec.at), Names.PLACE[clampi(play.spec.floor, 0, 2)]] if play.step() > 0 else ""
	Kit.text(self, "You have your bodies back. Try to keep them" if won else where + Names.by(play.last_blow), Vector2(m, y), Color(Kit.BONE, k), "serif", 1); y += 14 if tight else 20
	var q := [[Kit.icon("nightlight", 28), str(t.rooms), "rooms"], [Kit.icon("c:skull", 24), str(t.kills), "killed"], [Kit.icon("tooth", 28), "+%d" % t.teeth, "teeth"], [Kit.icon("borrowed", 28), "%d:%02d" % [int(t.time) / 60, int(t.time) % 60], "minutes"]]; var w := 100.0; var x := m - w * 2
	if _since > 0.5:
		for i in 4: var c := Vector2(roundf(x + w * i + w * 0.5), y + 16); Kit.nine(self, "plate", Rect2(c.x - 47, y, 94, 48)); if Kit.has(q[i][0]): Kit.mid(self, q[i][0], c + Vector2(-31, 2)); 
		for i in 4: var c := Vector2(roundf(x + w * i + w * 0.5), y + 16); Kit.text(self, q[i][1], c + Vector2(13, 7), Color.WHITE, "caps", 1); Kit.text(self, q[i][2], c + Vector2(0, 26), Kit.DIM, "serif", 1)
	y += 54
	if _since > 1.0 and t.new:
		var n: int = mini(t.new.size(), 4); var c := "New down there: " + ", ".join(t.new.slice(0, 2).map(func(i: String) -> String: return (Items.ALL.get(i, Items.WEAPONS.get(i, {})) as Dictionary).get("name", ""))) + (" and more" if t.new.size() > 2 else ""); var ww := Kit.wide(c); Kit.glow(self, Vector2(m, y + 14), 120, Color(Kit.GOLD, 0.14)); Kit.text(self, c, Vector2(m + n * 15, y + 19), Kit.GOLD, "serif", 1)
		for i in n: var id: String = t.new[i]; Kit.pic(self, Kit.icon(id if Items.ALL.has(id) else "w:" + id, 28), Vector2(m + n * 15 - ww * 0.5 - (n - i) * 30, y))
	var b: float = Kit.art(look).y - maxf(u(8), Kit.art(look).y - s.end.y) - bh
	if play.link.is_host(): button("again", Rect2(m - 126, b, 122, bh), "Again", play.again, "", true)
	else: Kit.text(self, "%s says when" % play.name_of(play.link.host), Vector2(m - 65, b + bh * 0.5 + 5), Kit.BONE, "serif", 1)
	button("leave", Rect2(m + 4, b, 122, bh), "Leave", leave)
