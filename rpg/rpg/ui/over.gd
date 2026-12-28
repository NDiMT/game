extends "res://dark/ui/over.gd"
## Pause, options, the journal and the second death. The pages of Dead Party stand in until the interface of UNBURIED is made (PLAN.md): modes "" "pause" "set" "book" (the journal) "end" (dead) "done" (the chapter is over).
const Story := preload("res://rpg/story.gd")
const Save := preload("res://rpg/save.gd")
var _copied := 0.0
func leave() -> void: play.save_now(); super()
func _process(dt: float) -> void: super(dt); _copied = maxf(0.0, _copied - dt)
func show_page(m: String) -> void:
	if m == "pause" and mode == "": play.save_now()
	super(m)
func _draw() -> void:
	if mode == "book": first(); dark(0.72); corner(back); _journal(Kit.safe(look)); last()
	elif mode == "done": first(); _done(); last()
	else: super()
func _done() -> void:                                             # effect end:chapter
	dark(minf(1.0, _since * 0.7)); var s: Rect2 = Kit.safe(look); var a := Kit.art(look); var bh := maxf(u(46), 32.0)
	Kit.text(self, "Here ends the first chapter", Vector2(roundf(a.x * 0.5), roundf(a.y * 0.45)), Color.WHITE, "caps", 1); button("leave", Rect2(roundf(a.x * 0.5) - 61, s.end.y - bh - 6, 122, bh), "Leave", func() -> void: look.get_parent().leave())
func _journal(s: Rect2) -> void:
	var th := maxf(u(44), 34.0); var x := s.position.x + th + 14.0; var w := s.end.x - x; var y := s.position.y + 22.0; var tale: RefCounted = play.tale; var ids: Array = tale.quests.keys(); var on: String = tale.watch()
	Kit.text(self, "Journal", Vector2(x, y), Color.WHITE, "caps"); y += 24.0
	ids.sort_custom(func(p: String, q: String) -> bool: return int(tale.stage(p) >= tale.DONE) * 2 - int(p == on) < int(tale.stage(q) >= tale.DONE) * 2 - int(q == on))
	for id: String in ids:
		if y > s.end.y - 30.0: break
		var over: bool = tale.stage(id) >= tale.DONE; var top := y; Kit.text(self, str(Story.quest(id).get("name", id.capitalize())), Vector2(x, y), Kit.ASH if over else Kit.GOLD if id == on else Kit.BONE); y += Kit.line()
		var l: Array = Story.lines(Story.quest(id).get("ends", [{}])[tale.ends.get(id, 0)].get("journal")) if over and int(tale.ends.get(id, -1)) >= 0 else Story.lines(Story.stage(id, tale.stage(id)).get("journal")) if not over else []
		for t: String in l: y += Kit.line() * Kit.block(self, tale.text(t), Vector2(x + 10, y), w - 14, Kit.DIM)
		for g: Dictionary in tale.goals(id): Kit.mid(self, "way:done" if g.done else "way:now", Vector2(x + 14, y - 4)); y += Kit.line() * Kit.block(self, g.say, Vector2(x + 26, y), w - 34, Kit.ASH if g.done else Kit.BONE)
		if not over: spot("q:" + id, Rect2(x, top - 12, w, maxf(y - top + 4, 30)), func() -> void: play.watch(id))
		y += 9.0
	if ids.is_empty(): Kit.text(self, "Nothing is written here yet", Vector2(x, y), Kit.DIM)
	if Save.where() == "" and s.size.x > 300: button("copy", Rect2(s.end.x - 170, s.position.y, 170, th), "Copy my game" if _copied <= 0.0 else "Copied", func() -> void: play.save_now(); DisplayServer.clipboard_set(Save.code()); _copied = 2.0)
func _end() -> void:
	var k := clampf(_since * 1.4, 0.0, 1.0); dark(0.80 * k); var s: Rect2 = Kit.safe(look); var a := Kit.art(look); var m := roundf(a.x * 0.5); var y := roundf(a.y * 0.42); var bh := maxf(u(46), 32.0)
	Kit.text(self, "Dead Again", Vector2(m, y), Color(1, 1, 1, k), "black", 1); Kit.text(self, Names.by(play.last_blow), Vector2(m, y + 22), Color(Kit.BONE, k), "serif", 1)
	if _since > 0.8: button("again", Rect2(m - 126, s.end.y - bh - 6, 122, bh), "Get up", func() -> void: look.get_parent().wake(), "", true); button("leave", Rect2(m + 4, s.end.y - bh - 6, 122, bh), "Leave", func() -> void: look.get_parent().leave())
