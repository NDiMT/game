extends "res://dark/ui/hud.gd"
## What one sees while playing. Nothing stands there that does not matter now: three bars come when they are not full, the compass is a thin line of brass, words go again.
##   upper left  life stamina magic, the purse when it changes      upper middle  compass (tap: what to do), names of places, what has happened      upper right  bag and pause      lower corners  thumbs
## Threats at the rim, numbers and the card of a found thing are those of Dead Party below (dark/ui/hud.gd). talk.gd lies above it (where the cards were), then bag.gd's pages through over.gd.
const Story := preload("res://rpg/story.gd")
const Arms := preload("res://rules/arms.gd")
const Craft := preload("res://rules/craft.gd")
const TALK := preload("res://rpg/ui/talk.gd")
const OVER := preload("res://rpg/ui/over.gd")
const SIGNS := {"talk": "p:talk", "way": "p:door", "open": "p:chest", "read": "t:letter", "thing": "p:hand"}
const MAGIC := {"shield": "s:knight1", "leap": "s:knight2", "snare": "s:ranger1", "volley": "s:ranger2", "ring": "s:mage1", "fireball": "s:mage2", "circle": "s:cleric1", "light": "s:cleric2"}
const HUE := {"life": Color("c8392c"), "stamina": Color("9fb05a"), "magic": Color("5f92dc")}
const SWAP := [128, 168, 20]                                     # the small button, as in core/input.gd THUMBS
const HOLD := 0.22
var _news := []                                                 # [[words, font, sign, s left, s in all]]: things that have happened, one after the other
var _bar := {"life": 0.0, "stamina": 0.0, "magic": 0.0}           # how much of each is to be seen
var _goal := ""
var _goal_t := 0.0                                              # s the words of the quest still stand there
var _paid := 0
var _purse_t := 0.0
var _spread := {}                                               # the finger on SWAP: {f, from, at, t}
var _slow := false
func setup(play_: Node) -> void:
	super(play_); for s: Control in [cards, over]: remove_child(s); s.queue_free()
	cards = TALK.new(); add_child(cards); over = OVER.new(); add_child(over); over.setup(self); cards.setup(self); _paid = int(play.rules.gold)
	play.shown.connect(func(kind: String, id: String) -> void:
		if kind == "end": over.show_page("part" if id == "part" else "done")
		elif kind == "shop": over.trade(id))
	play.tale.quest_moved.connect(func(id: String, n: int) -> void: news(play.tale.text(str(Story.stage(id, n).get("name", ""))) if id == "main" and n < play.tale.DONE else str(Story.quest(id).get("name", id.capitalize())), "head", "Done" if n >= play.tale.DONE else "Begun" if n <= 1 else ""); _goal_t = 0.0)
	play.rules.changed.connect(_ruled)
	for f: String in ["serif", "small", "say", "aside", "caps", "caps2", "head"]: Kit._cast(f)                   # letters are cast while it is still dark
func _ruled(what: String) -> void:
	if what == "level": news("Level %d" % play.rules.level, "head", "A star waits for you")
	elif what.begins_with("skill "): var id := what.substr(6); news("%s %d" % [id.capitalize(), play.rules.skill(id)], "caps", "")
func news(t: String, font := "caps", under := "") -> void:
	if _news and _news[-1][0] == t: return
	if _news.size() > 3: _news.pop_front()
	_news.append([t, font, under, 3.4 if font == "head" else 2.2, 3.4 if font == "head" else 2.2])
func say(t: String, tint := Kit.BONE, sign := "") -> void:
	if t.contains(" is now ") or play and play.task and t == str(play.task.get("words", "")): return      # said better elsewhere
	super(t, tint, sign)
## Nothing of all this: the stars, and the first minutes in the coffin
func bare() -> bool: return play.reading == "sky" or play.scene != null and play.scene.id == "beginning"
func thumbs() -> bool: return super()
func _process(dt: float) -> void:
	super(dt); if play == null or play.room.is_empty(): return
	if bare(): input.taken = [Rect2(Vector2.ZERO, Kit.art(look))] if play.reading == "sky" else cards.taken() + over.taken()
	var now_: Dictionary = {"life": play.me.life, "stamina": play.rules.bars.now.stamina, "magic": play.rules.bars.now.magic} if play.me.rules else {"life": play.me.life}
	for k: String in now_:
		var most: float = maxf(1.0, play.me.most if k == "life" else play.rules.bars.most[k]); var full: bool = now_[k] >= most - 0.6; _bar[k] = move_toward(_bar[k], 0.0 if full else 1.0, dt * (0.9 if full else 7.0))
	if not cards.wants() and over.mode == "":
		if _news: _news[0][3] -= dt; if _news[0][3] <= 0.0: _news.pop_front()
		var g: String = str(play.task.get("words", "")) if play.task else ""
		if g != _goal: _goal = g; _goal_t = 7.0 if g != "" else 0.0
		elif _goal_t > 0.0 and _news.is_empty() and _title <= 0.0: _goal_t -= dt
	if int(play.rules.gold) != _paid: _paid = int(play.rules.gold); _purse_t = 3.0; _gold = 1.0
	_purse_t = maxf(0.0, _purse_t - dt); _spreading(dt)

func _draw() -> void:
	first()
	if play == null or play.room.is_empty() or over.mode != "" or bare() or input.loose or play.reading != "": last(); return
	var s: Rect2 = Kit.safe(look); var a := Kit.art(look); var m := (a * 0.5).round(); var me: Node = play.me
	_hits(); _tags(s); _goals(s, a); _edges(a); _loot(s, a)
	if me.alive() and not me.fists: _aim(m)
	_me(s); _corner(s); _top(s, a, m)
	if thumbs(): _thumbs(s)
	else: _keys(s)
	if _spread and _spread.t > HOLD: _ring_of(s, a)
	last()

# ------------------------------------------------------------------ upper left
static func bar(c: Control, r: Rect2, k: float, was: float, col: Color, a: float, beat := 0.0) -> void:      # a groove of ink between two pins of brass
	Kit.fill(c, r.grow(1), Color(Kit.INK, 0.80 * a)); Kit.fill(c, r, Color(0.13, 0.11, 0.12, 0.85 * a)); var w := roundf(r.size.x * clampf(k, 0.0, 1.0)); var v := roundf(r.size.x * clampf(was, 0.0, 1.0)); var h := floorf(r.size.y * 0.4)
	if v > w: Kit.fill(c, Rect2(r.position.x + w, r.position.y, v - w, r.size.y), Color("e8cf9a", 0.85 * a))
	if w > 0.0: Kit.fill(c, Rect2(r.position, Vector2(w, r.size.y)), Color(col.darkened(0.25), a)); Kit.fill(c, Rect2(r.position, Vector2(w, h)), Color(col.lightened(0.18 + 0.25 * beat), a)); Kit.fill(c, Rect2(r.position.x + w - 1, r.position.y, 1, r.size.y), Color(col.lightened(0.55), a))
	for x: float in [r.position.x - 2.0, r.end.x + 2.0]: Kit.stud(c, Vector2(x, r.get_center().y), r.size.y * 0.5 + 2.5, Color(Kit.INK, a)); Kit.stud(c, Vector2(x, r.get_center().y), r.size.y * 0.5 + 1.2, Color(Kit.GOLD, a))
func _me(s: Rect2) -> void:
	var me: Node = play.me; var x := s.position.x + 5.0; var y := s.position.y + u(5); var l := clampf(me.life / maxf(1.0, me.most), 0.0, 1.0); var low: bool = l < 0.3 and me.alive(); var beat := 0.5 + 0.5 * sin(_t * 7.0)
	var h := {"life": maxf(u(8), 5.0), "stamina": maxf(u(6), 4.0), "magic": maxf(u(6), 4.0)}
	if low: Kit.glow(self, Vector2(x + u(60), y + 4), u(110), Color(Kit.BLOOD, 0.16 + 0.20 * beat))
	for k: String in ["life", "stamina", "magic"]:
		if _bar[k] <= 0.0: continue
		var most: float = me.most if k == "life" else play.rules.bars.most[k]; var now_: float = me.life if k == "life" else play.rules.bars.now[k]
		bar(self, Rect2(x, y, u(clampf(most * 1.45, 96.0, 210.0)), h[k]), now_ / maxf(1.0, most), _was if k == "life" else 0.0, HUE[k], _bar[k], beat if low and k == "life" else 0.0); y += h[k] + u(6)
	if _purse_t > 0.0 and not play.me.kit == null: var c := clampf(_purse_t * 2.0, 0.0, 1.0); Kit.pic(self, "d:gold@14", Vector2(x - 2, y - 2), Color(1, 1, 1, c)); Kit.text(self, str(play.rules.gold), Vector2(x + 15, y + 9), Color(Kit.GOLD.lerp(Color.WHITE, _gold), c))

# ------------------------------------------------------------------ upper right
func _corner(s: Rect2) -> void:
	var d := maxf(u(44), 32.0); var p := Rect2(s.end.x - d, s.position.y, d, d); var b := Rect2(p.position - Vector2(d, 0), p.size); var c := 0.55 if play.phase == "fight" else 0.92
	_sign("pause", p, "p:hold", c); spot("pause", p, func() -> void: over.show_page("pause"))
	_sign("bag", b, "p:bag", c); spot("bag", b, func() -> void: over.show_page("bag"))
	if play.rules.stars > 0 or play.rules.ups > 0: _star(Vector2(b.end.x - d * 0.22, b.position.y + d * 0.26), u(6), c)
func _star(p: Vector2, r: float, a: float) -> void:                  # a point nobody has spent
	var k := 0.75 + 0.25 * sin(_t * 3.0); Kit.glow(self, p, r * 2.6, Color(Kit.COLD, 0.55 * k * a)); for q: Vector2 in [Vector2(1, 0.24), Vector2(0.24, 1)]: Kit.stud(self, p, r * 0.5, Color(1, 1, 1, a)); self.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r * q.y), p + Vector2(r * q.x, 0), p + Vector2(0, r * q.y), p + Vector2(-r * q.x, 0)]), Color(0.92, 0.96, 1.0, a))
func _sign(id: String, r: Rect2, n: String, c: float) -> void: var on := hot(id) or pressed(id); Kit.glow(self, r.get_center(), r.size.x * 0.55, Color(Kit.EMBER, 0.35) if on else Color(Kit.INK, 0.5 * c)); Kit.mid(self, Kit.icon(n, 24), r.get_center(), Color(1, 1, 1, 1.0 if on else c))

# ------------------------------------------------------------------ upper middle
func _way(_s: Rect2) -> void: pass
func _marks(_s: Rect2) -> void: pass
const WIDE := 1.35                                              # what the line shows to each side, rad
func _top(s: Rect2, a: Vector2, m: Vector2) -> void:
	var w := roundf(clampf(a.x * 0.33, u(170), u(300))); var y := s.position.y + u(13); var fight: bool = play.phase == "fight"; var b: Node = play.boss() if fight else null; var c := 0.95
	Kit.glow(self, Vector2(m.x, y), w * 0.5, Color(Kit.INK, 0.30)); Kit.hair(self, m.x - w * 0.5, y + u(8), w, Color(Kit.GOLD, 0.75 * c)); Kit.stud(self, Vector2(m.x, y + u(8.5)), u(2.6), Color(Kit.GOLD, c))
	for i in 24:                                                     # eight winds, and a tick between
		var t := wrapf(i * TAU / 24.0 + play.me.yaw, -PI, PI); if absf(t) > WIDE: continue
		var x := roundf(m.x + t / WIDE * w * 0.5); var f := c * smoothstep(1.0, 0.72, absf(t) / WIDE)
		if i % 6 == 0: Kit.text(self, ["N", "E", "S", "W"][i / 6], Vector2(x, y + u(5)), Color(1.1, 1.1, 1.1, f), "caps2", 1)
		else: Kit.fill(self, Rect2(x, y + u(8) - (4 if i % 3 == 0 else 2), 1, 4 if i % 3 == 0 else 2), Color(Kit.BONE, 0.65 * f))
	if fight:
		for q: Node in play.monsters.values():
			if q.hp <= 0.0 or q.p.distance_to(play.me.p) > 26.0: continue
			var t := _side(q.p); var x := m.x + clampf(t / WIDE, -1.0, 1.0) * w * 0.5; Kit.stud(self, Vector2(x, y + u(8.5)), u(3.6), Color(Kit.INK, 0.9)); Kit.stud(self, Vector2(x, y + u(8.5)), u(2.6), Kit.BLOOD)
	for g: Dictionary in play.marks:
		if g.get("kind", "") != "goal": continue
		var t := _side(g.p); var k := clampf(t / WIDE, -1.0, 1.0); var p := Vector2(roundf(m.x + k * w * 0.5), y + u(8.5)); var away := absf(t) > WIDE; Kit.glow(self, p, u(13), Color(Kit.EMBER, 0.45 + 0.12 * sin(_t * 3.0))); Kit.stud(self, p, u(6.2), Color(Kit.INK, 0.95)); Kit.stud(self, p, u(4.8), Color("ffd277"))
		if away: var d := signf(t); for i in 2: var x := p.x + d * u(9 + i * 5); self.draw_colored_polygon(PackedVector2Array([Vector2(x, p.y - u(3.5)), Vector2(x + d * u(4), p.y), Vector2(x, p.y + u(3.5))]), Color(Kit.GOLD, 0.9 - 0.4 * i))
	spot("way", Rect2(m.x - w * 0.5, s.position.y, w, u(34)), func() -> void: _goal_t = 6.0)
	y += u(28)
	if b:                                                           # what is big has a name and a bar of its own
		var k := clampf(b.hp / maxf(1.0, b.most), 0.0, 1.0); var n: String = Names.monster(b); if n != _boss: _boss = n; _boss_was = k
		_boss_was = maxf(k, move_toward(_boss_was, k, get_process_delta_time() * 0.3)); Kit.text(self, n, Vector2(m.x, y + u(8)), Color.WHITE, "caps", 1); y += u(16); bar(self, Rect2(m.x - w * 0.5, y, w, maxf(u(5), 4.0)), k, _boss_was, HUE.life, 1.0); y += u(14)
	if _title > 0.0 and not fight and play.place: var c1 := clampf(_title, 0.0, 1.0) * clampf((3.2 - _title) * 4.0, 0.0, 1.0); Kit.text(self, play.place.say(), Vector2(m.x, y + u(18)), Color(1.1, 1.1, 1.1, c1), "head", 1); y += u(30)
	elif _news:
		var q: Array = _news[0]; var c2 := clampf(q[3] * 2.5, 0.0, 1.0) * clampf((q[4] - q[3]) * 5.0, 0.0, 1.0); var big: bool = q[1] == "head"; var ww := Kit.wide(q[0], q[1]); var y1 := y + (u(18) if big else u(13))
		if big: Kit.stroke(self, Rect2(m.x - ww * 0.5 - u(44), y - u(2), ww + u(88), u(46) if q[2] != "" else u(28)), 0.45 * c2, u(44)); for d: float in [-1.0, 1.0]: Kit.stud(self, Vector2(m.x + d * (ww * 0.5 + u(14)), y1 - Kit.high("head") * 0.33), u(3), Color(Kit.GOLD, c2))
		Kit.text(self, q[0], Vector2(m.x, y1), Color(1.1, 1.1, 1.1, c2), q[1], 1); if q[2] != "": Kit.text(self, q[2], Vector2(m.x, y1 + Kit.line("serif") + u(1)), Color(Kit.BONE, c2), "serif", 1); y += u(18)
		y += u(30) if big else u(20)
	elif _goal_t > 0.0 and _goal != "":
		var c3 := clampf(_goal_t, 0.0, 1.0) * clampf((7.0 - _goal_t) * 4.0, 0.0, 1.0) * (0.6 if fight else 1.0); var l := Kit.lines(_goal, minf(a.x * 0.44, u(330)), "serif"); var ww := 0; for t in l: ww = maxi(ww, Kit.wide(t))
		Kit.stroke(self, Rect2(m.x - ww * 0.5 - u(26), y - u(3), ww + u(52), l.size() * Kit.line() + u(6)), 0.5 * c3, u(30)); for t in l: Kit.text(self, t, Vector2(m.x, y + Kit.line() * 0.78), Color(Kit.BONE, c3), "serif", 1); y += Kit.line()
		y += u(6)
	if _say:
		var c4: Color = _say[2]; c4.a = clampf(_say[1] * 3.0, 0.0, 1.0); var ww := Kit.wide(_say[0]); var i := 0.0 if _say[3] == "" else 34.0; y += u(4); Kit.stroke(self, Rect2(m.x - (ww + i) * 0.5 - u(24), y, ww + i + u(48), Kit.line() + u(8)), 0.62 * c4.a, u(26)); if i > 0.0: Kit.mid(self, _say[3], Vector2(m.x - (ww + i) * 0.5 + 14, y + Kit.line() * 0.5 + u(4)), Color(1, 1, 1, c4.a))
		Kit.text(self, _say[0], Vector2(m.x + i * 0.5, y + u(4) + Kit.line() * 0.78), c4, "serif", 1)

# ------------------------------------------------------------------ in the world
func _goals(s: Rect2, _a: Vector2) -> void:                           # a small light over what the quest wants, when one looks that way
	for g: Dictionary in play.marks:
		if g.get("kind", "") != "goal": continue
		var at: Vector3 = g.p + Vector3.UP * 1.55; var far: float = at.distance_to(play.me.p); if far < 3.2 or look.cam.is_position_behind(at): continue
		var q := _seen(at); if not s.grow_individual(-20, -u(70), -20, -20).has_point(q): continue
		var c := (0.45 if play.phase == "fight" else 0.9) * clampf((far - 3.2) * 0.6, 0.0, 1.0); q.y += 1.5 * sin(_t * 2.4); Kit.glow(self, q, u(15), Color(Kit.EMBER, 0.30 * c)); Kit.stud(self, q, u(5.4), Color(Kit.INK, c)); Kit.stud(self, q, u(4), Color("ffd277", c))
		if far > 9.0: Kit.text(self, "%d m" % roundi(far), q + Vector2(0, u(18)), Color(Kit.BONE, 0.85 * c), "small", 1)
func _tags(s: Rect2) -> void:
	for b: Dictionary in play.barks:                                 # said in passing, over his head
		var p: Node3D = play.people.get(b.who); if p == null or not p.visible or p.p.distance_to(play.me.p) > 13.0: continue
		var at: Vector3 = p.face() + Vector3.UP * 0.34; if look.cam.is_position_behind(at): continue
		var q := _seen(at); var l := Kit.lines(b.line, u(250)); var c := clampf(b.t * 3.0, 0.0, 1.0); var y := clampf(q.y - (l.size() - 1) * Kit.line(), s.position.y + u(84), s.end.y - u(120)); var ww := 0; for t in l: ww = maxi(ww, Kit.wide(t))
		var x := clampf(q.x, s.position.x + ww * 0.5 + 8, s.end.x - ww * 0.5 - 8); Kit.stroke(self, Rect2(x - ww * 0.5 - u(16), y - Kit.line() * 0.95, ww + u(32), l.size() * Kit.line() + u(5)), 0.55 * c, u(18))
		for t in l: Kit.text(self, t, Vector2(x, y), Color(Kit.BONE, c), "serif", 1); y += Kit.line()
	if play.near and play.near.see != "" and play.usable() != "loot":
		var h: Vector3 = play.near.p + Vector3.UP * (2.02 if play.near.kind == "person" else 1.35); if play.barks.any(func(b: Dictionary) -> bool: return b.who == play.near.id) or look.cam.is_position_behind(h): return
		var q := _seen(h); Kit.text(self, play.near.see, Vector2(clampf(q.x, s.position.x + 60, s.end.x - 60), clampf(q.y, s.position.y + u(78), s.end.y - u(110))), Color.WHITE, "caps", 1)

# ------------------------------------------------------------------ thumbs
func _place_swap() -> Vector2: var s: Rect2 = Kit.safe(look); return Vector2(s.position.x + u(SWAP[0]) if input.left else s.end.x - u(SWAP[0]), s.end.y - u(SWAP[1])).round()
func can_swap() -> bool: return play.me.rules != null and not play.me.fists and play.me.alive() and (int(play.rules.sets[1 - play.rules.hand].w) != 0 or not things().is_empty())
func _thumbs(s: Rect2) -> void:
	var me: Node = play.me; var far: float = input.reach(); var ghost := 0.35 if Set.taught("walk") else 0.75
	if input.stick: Kit.mid(self, "base%d" % [60, 72, 88][clampi(roundi((far * 2.2 - 60) / 14.0), 0, 2)], input.stick[0], Color(1, 1, 1, 0.8)); Kit.mid(self, "knob%d" % [30, 36, 44][clampi(roundi((far - 26) / 9.0), 0, 2)], input.stick[1])
	elif me.alive() or me.skull: var p := Vector2(s.position.x + u(84) if not input.left else s.end.x - u(84), s.end.y - u(74)); Kit.mid(self, "base60", p, Color(1, 1, 1, ghost)); Kit.mid(self, "knob30", p, Color(1, 1, 1, ghost))
	if not me.alive() or play.scene != null: return                  # in a led scene there is only what the scene asks for (talk.gd _hint)
	for n: String in input.THUMBS:
		if n == "swap" or n == "use" and not input.show_use or me.fists and n in ["attack", "skill1", "skill2"]: continue
		var p: Vector2 = input.place(n).round(); var r: float = input.radius(n); if n == "use": Kit.glow(self, p, r * 1.7, Color(Kit.GOLD, 0.35 + 0.12 * sin(_t * 5.0)))
		_medal(n, p, r, input.held(n))
		if n == "use": var t: String = play.use_words(); var w := Kit.wide(t, "caps"); var x := clampf(p.x, w * 0.5 + u(20), Kit.art(look).x - w * 0.5 - u(20)); Kit.stroke(self, Rect2(x - w * 0.5 - u(18), p.y - r - u(27), w + u(36), u(22)), 0.6, u(20)); Kit.text(self, t, Vector2(x, p.y - r - u(11)), Color.WHITE, "caps", 1)
	if can_swap():
		var p := _place_swap(); var r := maxf(float(u(SWAP[2])), 15.0); var e: Dictionary = play.rules.entry(play.rules.sets[1 - play.rules.hand].w); var d := Kit.ring(self, p, r * 2.0, Color(1.3, 1.15, 0.95) if _spread else Color(0.85, 0.85, 0.88)); Kit.mid(self, Kit.arm(Arms.weapon(e), int(d * 0.74)) if e else _first_thing(int(d * 0.72)), p, Color(0.92, 0.92, 0.95)); spot("swap", Rect2(p - Vector2.ONE * u(24), Vector2.ONE * u(48)), func() -> void: pass)
	_whisper()
func _medal(n: String, p: Vector2, r: float, down: bool) -> void:
	var me: Node = play.me; var most := int(r * 1.6)
	match n:
		"use":
			var k: String = play.usable(); if not SIGNS.has(k): super(n, p, r, down); return
			var d := Kit.ring(self, p, r * 2.0, Color(1.35, 1.2, 1.0) if down else Color.WHITE); Kit.mid(self, Kit.icon(SIGNS[k], int(d * 0.8)), p + Vector2(0, int(down)))
		"skill1", "skill2":
			if me.rules == null: super(n, p, r, down); return
			var id: String = me.arts.spell_of(n); if id == "": return
			var d := Kit.ring(self, p, r * 2.0, Color(1.35, 1.2, 1.0) if down else Color.WHITE); var k: float = me.arts.left(n); var poor: bool = k <= 0.0 and not me.arts.ready(n); if down: p.y += 1
			Kit.mid(self, Kit.icon(MAGIC.get(id, "s:knight1"), int(d * 0.8)), p, Color(0.62, 0.62, 0.7) if k > 0.0 else Color(0.42, 0.42, 0.48) if poor else Color.WHITE)
			if k > 0.0:
				Kit.pie(self, p, d * 0.5 - 4.0, k, Color(0.02, 0.02, 0.03, 0.66)); if me.arts.secs(n) > 0.95: Kit.text(self, str(ceili(me.arts.secs(n))), p + Vector2(0, Kit.high() * 0.35), Kit.BONE, "serif", 1)
			elif _ready_[n] < 0.45: Kit.glow(self, p, d * (0.6 + _ready_[n]), Color(Kit.GOLD, 0.8 - _ready_[n] * 1.7))
			if n == "skill1": if id == "shield": _guard(p, d)
			if n == "skill1": _word(p, d)
		_: super(n, p, r, down)
func _guard(p: Vector2, d: float) -> void: if play.me.arts.stance == "knight" or play.me.arts.spell_of("skill1") == "shield": super(p, d)
func _word(p: Vector2, d: float, w: Array = play.me.arts.word()) -> bool:
	if w.is_empty(): return false
	var t: String = w[0]; var k: int = w[1]; if t.length() == 1: return super(p, d, w)
	var beat := 0.5 + 0.5 * sin(_t * 16.0); var c := Color(0.9, 0.9, 0.9) if k == 0 else Color.WHITE if k == 1 else Color.WHITE.lerp(Color(1.4, 1.3, 1.2), beat); if k == 2: Kit.glow(self, p, d * (0.85 + 0.15 * beat), Color(Kit.EMBER, 0.45 + 0.3 * beat))
	var ww := Kit.wide(t, "caps2"); var x := clampf(p.x, ww * 0.5 + 4, Kit.art(look).x - ww * 0.5 - 4); Kit.stroke(self, Rect2(x - ww * 0.5 - u(9), p.y - u(9), ww + u(18), u(18)), 0.75, u(8)); Kit.text(self, t, Vector2(x, p.y + Kit.high("caps2") * 0.35), c, "caps2", 1); return true
## The first time: one word at the one button that would help now, gone for good when it has been used
func _whisper() -> void:
	var me: Node = play.me; if input.move.length() > 0.5: Set.teach("walk")
	if me.fists or input.bot: return
	for n: String in ["attack", "skill1", "dodge", "skill2"]:
		if input.held(n) and play.phase == "fight": Set.teach("b:" + n)
	if play.phase != "fight" or play.since < 0.8: return
	for n: String in ["attack", "skill1", "dodge", "skill2"]:
		if Set.taught("b:" + n): continue
		if n == "dodge" and me.life >= me.most: continue
		var t: String = {"attack": "Hold", "dodge": "Dodge"}.get(n, str(Arms.spell(me.arts.spell_of(n)).get("name", "")) if me.rules else ""); if t == "": continue
		var p: Vector2 = input.place(n); var r: float = input.radius(n); var beat := 0.5 + 0.5 * sin(_t * 5.0); var ww := Kit.wide(t, "head"); Kit.glow(self, p, r * (1.5 + 0.25 * beat), Color(Kit.EMBER, 0.30 + 0.25 * beat)); var x := p.x - r - u(14) if not input.left else p.x + r + u(14)
		if n in ["attack", "skill1"]: x = clampf(p.x, ww * 0.5 + 6, Kit.art(look).x - ww * 0.5 - 6); Kit.text(self, t, Vector2(x, p.y - r - u(8)), Color.WHITE.lerp(Color(1.12, 1.1, 1.05), beat), "head", 1)
		else: Kit.text(self, t, Vector2(x, p.y + Kit.high("head") * 0.35), Color.WHITE.lerp(Color(1.12, 1.1, 1.05), beat), "head", 0 if input.left else 2)
		return
func _keys(s: Rect2) -> void:
	if not play.me.alive(): return
	var use: String = play.use_words(); if use != "" and _found == "": var a := Kit.art(look); var w := Kit.wide(use, "caps") + 26.0; Kit.stroke(self, Rect2(a.x * 0.5 - w * 0.5 - 14, a.y * 0.70 - 14, w + 28, 28), 0.6); Kit.key(self, "E", Vector2(a.x * 0.5 - w * 0.5 + 8, a.y * 0.70)); Kit.text(self, use, Vector2(a.x * 0.5 - w * 0.5 + 24, a.y * 0.70 + 5), Color.WHITE, "caps")
	if play.me.fists: return
	var x := s.end.x - 20.0; for k: Array in [["dodge", "Space"], ["skill2", "2"], ["skill1", "1"]]: _medal(k[0], Vector2(x, s.end.y - 40), 19.0, input.held(k[0])); Kit.key(self, k[1], Vector2(x, s.end.y - 9)); x -= 46.0
	if can_swap(): var e: Dictionary = play.rules.entry(play.rules.sets[1 - play.rules.hand].w); Kit.ring(self, Vector2(x, s.end.y - 40), 38.0); if e: Kit.mid(self, Kit.arm(Arms.weapon(e), 28), Vector2(x, s.end.y - 40)); Kit.key(self, "Q", Vector2(x, s.end.y - 9))

# ------------------------------------------------------------------ SWAP: a tap changes hands; held, a ring opens: the spells of this hand and the flasks, while the world goes at a quarter
func things() -> Array:                                            # [[kind, id, n]]
	var o := []; var r: RefCounted = play.rules
	for id: String in r.spells(): if r.spells().size() > 1: o.append(["spell", id, 0])
	for id: String in ["red_flask", "blue_flask", "green_flask", "soup", "still", "again"]: var n: int = r.count(id); if n > 0: o.append(["flask", id, n])
	return o.slice(0, 7)
func _first_thing(most: int) -> String: var l := things(); return "p:bag@20" if l.is_empty() else Kit.icon(MAGIC.get(l[0][1], "s:knight1"), most) if l[0][0] == "spell" else Kit.thing(l[0][1], most)
func _spots_of() -> Array:                                         # where each lies: an arc towards the middle of the screen
	var l := things(); var o := []; var far := maxf(u(92), 62.0); var step := minf(0.56, 2.9 / maxf(1.0, l.size() - 1)); var mid_ := -PI * 0.86; var c := _place_swap()
	for i in l.size():
		var t := mid_ + (i - (l.size() - 1) * 0.5) * -step; if input.left: t = PI - t
		o.append([l[i], (c + Vector2(cos(t), sin(t)) * far).round()])
	return o
func _on_ring() -> Array:
	var best := []; var by := float(u(34)); for q: Array in _spots_of(): var d: float = q[1].distance_to(_spread.at); if d < by: by = d; best = q[0]
	return best
func _ring_of(_s: Rect2, a: Vector2) -> void:
	var on := _on_ring(); Kit.fill(self, Rect2(Vector2.ZERO, a), Color(Kit.INK, 0.35 * minf(1.0, (_spread.t - HOLD) * 6.0)))
	for q: Array in _spots_of():
		var it: Array = q[0]; var h := on == it; var p: Vector2 = q[1]; if h: Kit.glow(self, p, u(44), Color(Kit.EMBER, 0.55))
		var d := Kit.ring(self, p, maxf(u(46), 36.0) + (4.0 if h else 0.0), Color(1.3, 1.15, 0.95) if h else Color.WHITE); Kit.mid(self, Kit.icon(MAGIC.get(it[1], "s:knight1") if it[0] == "spell" else "t:" + it[1], int(d * 0.8)), p, Color.WHITE)
		if it[2] > 0: Kit.text(self, str(it[2]), p + Vector2(d * 0.36, d * 0.44), Kit.GOLD, "serif", 1)
		if it[0] == "spell" and it[1] == play.rules.spell(): Kit.stud(self, p + Vector2(0, d * 0.5 + 3), 3.5)
	if on: var t: String = str(Arms.spell(on[1]).name) if on[0] == "spell" else str(Craft.thing(on[1]).name); Kit.text(self, t, Vector2(a.x * 0.5, a.y * 0.44), Color.WHITE, "head", 1)
func _heard(e: InputEvent) -> void:
	super(e); if deaf or look == null or play == null or play.room.is_empty() or not is_visible_in_tree(): return
	if e is InputEventScreenTouch:
		var p := Kit.to_art(look, e.position)
		if e.pressed and _spread.is_empty() and over.mode == "" and not input.loose and not bare() and can_swap() and p.distance_to(_place_swap()) < u(25): _spread = {"f": e.index, "from": p, "at": p, "t": 0.0}
		elif not e.pressed and _spread and _spread.f == e.index:
			var q := _spread; if q.t < HOLD: _spread = {}; _slowly(false); if not e.canceled: play.me.swap()
			else: var on := _on_ring() if not e.canceled else []; _spread = {}; _slowly(false); if on: _taken(on)
	elif e is InputEventScreenDrag and _spread and _spread.f == e.index: _spread.at = Kit.to_art(look, e.position)
	elif e is InputEventKey and e.pressed and not e.echo and not input.loose and over.mode == "" and not bare():
		if e.keycode == KEY_Q and can_swap(): play.me.swap()
		elif e.keycode in [KEY_I, KEY_TAB]: over.show_page("bag")
		elif e.keycode == KEY_J: over.show_page("journal")
func _taken(q: Array) -> void:
	if q[0] == "spell": play.rules.choose(q[1])
	else: drink(play, q[1])
## Until the hero can drink by himself (game/player.gd drink()): shares of the bars at once
static func drink(w: Node, id: String) -> bool:
	if w.me.has_method("drink"): return w.me.drink(id)
	var l: Array = Craft.drink(w.rules, id); if l.is_empty(): return false
	var o: Dictionary = l[0][1].get("now", {})
	for k: String in o:
		if k == "life": w.me.heal(w.me.most * float(o[k]))
		else: w.rules.bars.now[k] = minf(w.rules.bars.most[k], w.rules.bars.now[k] + w.rules.bars.most[k] * float(o[k]))
	w.feel.emit("grow", 0.6); return true
func _spreading(dt: float) -> void:
	if _spread.is_empty(): return
	if input.loose or over.mode != "" or not can_swap(): _spread = {}; _slowly(false); return
	_spread.t += dt / maxf(0.05, Engine.time_scale); if _spread.t > HOLD and things(): _slowly(true)
func _slowly(on: bool) -> void: if on != _slow: _slow = on; Engine.time_scale = 0.25 if on else 1.0
func _exit_tree() -> void: _slowly(false)
