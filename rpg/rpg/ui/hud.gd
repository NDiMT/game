extends "res://dark/ui/hud.gd"
## The hud of UNBURIED on that of Dead Party: life, thumbs, threats and numbers as there; the way of rooms gives place to what the quest wants, names of people and places, things said in passing, and conversations (talk.gd, where the cards were).
const Story := preload("res://rpg/story.gd")
const TALK := preload("res://rpg/ui/talk.gd")
const OVER := preload("res://rpg/ui/over.gd")
const SIGNS := {"talk": "p:friends", "way": "p:run", "open": "p:lock", "read": "w:tome", "thing": "p:here"}
var _news := []                                                 # [words, s left]: a quest has moved
func setup(play_: Node) -> void:
	super(play_); for s: Control in [cards, over]: remove_child(s); s.queue_free()
	cards = TALK.new(); add_child(cards); over = OVER.new(); add_child(over); over.setup(self); cards.setup(self)
	play.shown.connect(func(kind: String, _id: String) -> void: if kind == "end": over.show_page("done"))
	play.tale.quest_moved.connect(func(id: String, n: int) -> void: _news = [str(Story.quest(id).get("name", id.capitalize())) + (": done" if n >= play.tale.DONE else ""), 3.6])
func _process(dt: float) -> void: super(dt); if _news and not cards.wants(): _news[1] -= dt; if _news[1] <= 0.0: _news = []
func _letters(_s: Rect2) -> void: pass
func _way(s: Rect2) -> void:                                        # pause, and in one line what to do
	var hold := u(40); var r := Rect2(s.end.x - hold, s.position.y, hold, maxf(hold, 24)); Kit.mid(self, "p:hold@20", r.get_center(), Color(1, 1, 1, 1.0 if hot("pause") else 0.8)); spot("pause", r.grow(u(4)), func() -> void: over.show_page("pause"))
	if input.loose or not play.task: return
	var w := minf(s.size.x * 0.34, 210.0); var y := s.position.y + 14.0
	for t in Kit.lines(play.task.words, w).slice(0, 2): Kit.text(self, t, Vector2(r.position.x - 6, y), Color(Kit.GOLD, 0.55 if play.phase == "fight" else 0.95), "serif", 2); y += Kit.line()
func _middle(s: Rect2, a: Vector2, m: Vector2) -> void:
	super(s, a, m); if cards.wants(): return
	var y := s.position.y + (52.0 if a.x >= 520 else 70.0) + (18.0 if _say else 0.0)
	if _title > 0.0 and play.place and play.phase != "fight": var c := clampf(_title, 0.0, 1.0) * clampf((3.2 - _title) * 4.0, 0.0, 1.0); Kit.text(self, play.place.say(), Vector2(m.x, y), Color(1, 1, 1, c), "caps", 1); y += 22.0
	if _news: var c := clampf(_news[1] * 2.0, 0.0, 1.0); Kit.glow(self, Vector2(m.x, y), 70, Color(Kit.GOLD, 0.10 * c)); Kit.text(self, _news[0], Vector2(m.x, y + 2), Color(Kit.GOLD, c), "serif", 1)
func _tags(s: Rect2) -> void:
	super(s)
	for b: Dictionary in play.barks:                                 # said in passing, over his head
		var p: Node3D = play.people.get(b.who); if p == null or not p.visible or p.p.distance_to(play.me.p) > 13.0: continue
		var at: Vector3 = p.face() + Vector3.UP * 0.42; if look.cam.is_position_behind(at): continue
		var q := _seen(at); var l := Kit.lines(b.line, 190.0); var y := maxf(q.y - (l.size() - 1) * Kit.line(), s.position.y + 58.0); var c := clampf(b.t * 3.0, 0.0, 1.0)
		for t in l: Kit.tag(self, t, Vector2(clampf(q.x, s.position.x + 100, s.end.x - 100), y), Color(Kit.BONE, c)); y += Kit.line() + 3
	if _news.is_empty() and _title <= 0.0 and play.near and play.near.see != "" and play.usable() != "loot":
		var h: Vector3 = play.near.p + Vector3.UP * (2.05 if play.near.kind == "person" else 1.35); if play.barks.any(func(b: Dictionary) -> bool: return b.who == play.near.id) or look.cam.is_position_behind(h): return
		var q := _seen(h); Kit.text(self, play.near.see, Vector2(clampf(q.x, s.position.x + 60, s.end.x - 60), clampf(q.y, s.position.y + 60, s.end.y - 60)), Color.WHITE, "caps", 1)
func _medal(n: String, p: Vector2, r: float, down: bool) -> void:
	var k: String = play.usable(); if n != "use" or not SIGNS.has(k): super(n, p, r, down); return
	var d := Kit.ring(self, p, r * 2.0, Color(1.35, 1.2, 1.0) if down else Color.WHITE); Kit.mid(self, Kit.icon(SIGNS[k], int(d * 0.8)), p + Vector2(0, int(down)))
