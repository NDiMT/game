extends "res://dark/ui/pages.gd"
## What stands before the game: pause (with friends the world goes on), the book, and the end of a run. mode: "" "pause" "book" "end"
const Run := preload("res://game/run.gd")
var hud: Control
var play: Node
var mode := ""
var _held := 0                                                  # when the world was stopped
var _since := 0.0
func setup(hud_: Control) -> void: hud = hud_; play = hud.play; input = hud.input; start(hud.look)
func show_page(m: String) -> void:
	if mode == m: return
	var was := mode; mode = m; at = ""; _since = 0.0
	if was == "": input.clear(); input.on = false
	if m == "" : input.on = true
	if was == "" and m != "end" and play.link.seats.size() < 2: look.get_parent().set_process(false); _held = Time.get_ticks_msec()      # alone: everything stands still
	if m in ["", "end"] and _held > 0:
		var gone := Time.get_ticks_msec() - _held; _held = 0; look.get_parent().set_process(true)
		for q: Node in play.monsters.values(): if q.get("blow") is Dictionary and q.blow.has("at"): q.blow.at += gone                        # a blow that was under way comes as late as it would have
func back() -> void:
	if mode == "book": show_page("pause")
	elif mode == "pause": show_page("")
func missed(_p: Vector2) -> void: pass
func named() -> void: play.called = Set.v.name
func taken() -> Array: return [Rect2(Vector2.ZERO, look.art)] if mode != "" else []
func _process(dt: float) -> void:
	super(dt); deaf = mode == ""
	if play == null: return
	if play.phase in ["over", "won"]:
		if mode in ["", "pause", "book"] and play.since > 1.6: show_page("end")
	elif mode == "end": show_page("")
	if mode != "": _since += dt
func leave() -> void:                                               # back to the door
	var top := look.get_parent(); if _held > 0: _held = 0; top.set_process(true)
	if top.has_method("leave"): top.leave(); return
	top.play = null; top.hud = null; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; input.clear(); input.taken = []; input.loose = false; input.called.disconnect(play.ping); play.close(); top.call("_menu", ""); hud.queue_free()
func _draw() -> void:
	first()
	match mode:
		"pause": _pause()
		"book": dark(0.72); corner(back); book(Kit.safe(look))
		"end": _end()
	last()

func _pause() -> void:
	dark(0.62); var s: Rect2 = Kit.safe(look); var bh := maxf(u(44), 32.0); var w := minf(s.size.x, 470.0); var x := roundf(look.art.x * 0.5 - w * 0.5); var a := floorf(w * 0.36); var alone: bool = play.link.seats.size() < 2
	var r := Rect2(x + a + 14, s.position.y, w - a - 14, s.size.y); Kit.hang(self, Rect2(r.position + Vector2(0, 7), r.size - Vector2(0, 7))); Kit.rod(self, r.position.x - 5, r.position.y, r.size.x + 10, "iron"); settings(Rect2(r.position + Vector2(16, 18), r.size - Vector2(32, 36)))
	var y := s.position.y + 14; Kit.text(self, "Stopped" if alone else "Not stopped", Vector2(x, y), Color.WHITE, "caps"); y += 16
	Kit.block(self, "They are good at waiting" if alone else "The others go on without you", Vector2(x, y), a + 8, Kit.DIM); y += 22 if Kit.lines("They are good at waiting" if alone else "The others go on without you", a + 8).size() > 1 else 8
	button("on", Rect2(x, y, a, bh), "Go on", show_page.bind(""), "", true); y += bh + 4; button("book", Rect2(x, y, a, bh), "The book", show_page.bind("book")); y += bh + 4; button("leave", Rect2(x, y, a, bh), "Leave", leave); y += bh + 8
	if play.link.code != "": Kit.text(self, "Your letters: " + play.link.code, Vector2(x, y + 10), Kit.GOLD); y += 18
	var n := 0; var c := floori(a / 30.0)                                       # what one carries
	for id: String in play.me.kit.ids:
		var q := Vector2(x + n % c * 30, y + n / c * 30); if q.y + 28 > s.end.y: break
		Kit.pic(self, Kit.of({"id": id}, 28), q); n += 1

func _end() -> void:
	var k := clampf(_since * 1.4, 0.0, 1.0); dark(0.80 * k); var s: Rect2 = Kit.safe(look); var m := roundf(look.art.x * 0.5); var won: bool = play.phase == "won"; var tight: bool = look.art.y < 270; var tint := Color(1, 1, 1, k); var bh := maxf(u(46), 32.0); var t: Dictionary = play.tally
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
	var b: float = look.art.y - maxf(u(8), look.art.y - s.end.y) - bh
	if play.link.is_host(): button("again", Rect2(m - 126, b, 122, bh), "Again", play.again, "", true)
	else: Kit.text(self, "%s says when" % play.name_of(play.link.host), Vector2(m - 65, b + bh * 0.5 + 5), Kit.BONE, "serif", 1)
	button("leave", Rect2(m + 4, b, 122, bh), "Leave", leave)
