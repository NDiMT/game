extends "res://dark/ui/page.gd"
## What one sees while playing in the dark look; ui/hud.gd hands everything on to it. The middle third stays free.
##   upper left   who I am, life as a spine of twelve bones (iron on them = guard), gold, then the friends       upper right   the way: a candle a room, the crown at its end
##   upper middle   the name and life of what is big, else what somebody said       lower corners   thumbs (core/input.gd says where)       the edge   embers grow where a blow is coming from, blood where one came from
## cards.gd and over.gd (pause, book, end) lie above it. taken() of all three tells the input which fingers are not for the hero.
const Look := preload("res://core/look.gd")
const Run := preload("res://game/run.gd")
const Items := preload("res://game/items.gd")
const Names := preload("res://dark/ui/names.gd")
const Teach := preload("res://dark/ui/teach.gd")
const Backdrop := preload("res://dark/ui/backdrop.gd")
const Find := preload("res://dark/ui/find.gd")
const BONES := 12
const CALL := {"help": ["HELP", Kit.BLOOD], "here": ["HERE", Kit.GOLD], "loot": ["LOOT", Kit.GOLD], "run": ["RUN", Kit.EMBER]}
var play: Node
var input: Node
var cards: Control
var over: Control
var teach: RefCounted
var _say := []                                                  # [words, s left, tint, sign]
var _numbers := []                                              # {p, n, how, t, x}
var _from := []                                                 # [place, t, how hard]
var _hit := 0.0
var _title := 0.0
var _was := 1.0                                                 # life as it was a moment ago, for the bones that have just gone
var _ready_ := {"skill1": 9.0, "skill2": 9.0}                    # s since it came back
var _glad := 0.0
var _gold := 0.0
var _code := 0.0
var _grab := false                                              # the mouse was ours
var _boss := ""
var _boss_was := 1.0
var _boss_t := 0.0

func _stance() -> String: return str(play.me.arts.stance) if play.me.arts and "stance" in play.me.arts else str(play.cls)      # what he holds now
func setup(play_: Node) -> void:
	play = play_; input = play.input; start(play.look); Backdrop.clear(); input.left = Set.v.left; input.calls = true
	var top: Node = look.get_parent(); var args: Dictionary = top.args if top and top.get("args") is Dictionary else {}
	if args.has("dpr"): Kit.dpr = float(args.dpr)
	if args.has("shot") or args.has("bot"): Set.on = false
	if not args.has("cls") and Set.v.cls != "": play.cls = Set.v.cls
	if play.called == "": play.called = Set.v.name
	Set.apply(look, input)
	cards = preload("res://dark/ui/cards.gd").new(); add_child(cards); cards.setup(self); over = preload("res://dark/ui/over.gd").new(); add_child(over); over.setup(self); teach = Teach.new(); teach.setup(play)
	play.said.connect(func(t: String) -> void: say(t)); play.feel.connect(_felt); play.entered.connect(func() -> void: _title = 3.2; _say = []; _numbers.clear(); if play.step() == 0: Set.v.cls = play.cls)
	play.number.connect(_number); play.hurt_from.connect(func(p: Vector3, n: float) -> void: if p != Vector3.ZERO: _from.append([p, 0.0, n]))
	play.got.connect(func(id: String, from: String) -> void: var c: Dictionary = Items.card(id) if not Find.Gear.is_gear(id) else Find.Gear.card(id); var was: Array = play.fallen.last; var paid := " The old one: %d gold" % was[2] if was and was[0] == id and was[2] > 0 else ""; say(("%s gives you: " % from if from else "") + c.name + ("." if paid else "") + paid, Kit.ink(c.rare), Kit.of(c, 28)))
	input.called.connect(play.ping)
func say(t: String, tint := Kit.BONE, sign := "") -> void: _say = [t, 2.2 + t.length() * 0.03, tint, sign]
func _felt(k: String, s: float) -> void:
	if k in ["hit", "kill"]: _hit = 1.0
	if k == "gold": _gold = 1.0
	if k == "grow": _glad = s
func _number(p: Vector3, n: int, how: String) -> void:             # few: what falls on the same spot in the same moment becomes one
	if how == "block": for o: Dictionary in _numbers: if o.how == "block" and o.t < 0.6 and o.p.distance_to(p) < 3.0: return                       # said once is enough
	for o: Dictionary in _numbers: if o.t < 0.14 and o.p.distance_to(p) < 1.2 and o.how != "block" and how != "block": o.n += n; o.t = 0.0; o.how = "crit" if how == "crit" else o.how; return
	_numbers.append({"p": p, "n": n, "how": how, "t": 0.0, "x": randf_range(-10, 10)})
	if _numbers.size() > 6: _numbers.pop_front()

func _process(dt: float) -> void:
	super(dt)
	if play == null or play.room.is_empty(): return
	var me: Node = play.me; _hit = maxf(0.0, _hit - dt * 6.0); _title -= 0.0 if cards.wants() else dt; _glad = maxf(0.0, _glad - dt); _gold = maxf(0.0, _gold - dt * 2.0); _boss_t += dt; _notched = maxf(0.0, _notched - dt * 3.0); _lost[2] = maxf(0.0, _lost[2] - dt * 1.8); _code = _code + dt if play.step() == 0 else 0.0
	if _say and not cards.wants(): _say[1] -= dt; if _say[1] <= 0.0: _say = []
	for n in _numbers: n.t += dt
	for f in _from: f[1] += dt
	_numbers = _numbers.filter(func(n): return n.t < 0.75); _from = _from.filter(func(f): return f[1] < 1.1)
	var l := clampf(me.life / maxf(1.0, me.most), 0.0, 1.0); _was = l if l > _was else move_toward(_was, l, dt * (0.18 if _was - l < 0.3 else 0.5))
	for s: String in _ready_: _ready_[s] = 0.0 if me.arts and me.arts.left(s) > 0.0 else _ready_[s] + dt
	# whose finger is it
	input.taken = taken() + cards.taken() + over.taken(); input.loose = cards.wants() or over.mode != ""; input.calls = play.link.seats.size() > 1 and me.alive()
	if input.loose:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; _grab = true
	elif _grab and not input.touch: _grab = false; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var held := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if _held and not held and not input.loose: over.show_page("pause")              # the browser let the mouse go: Esc
	_held = held
	if input.pressed("back"):
		if cards.wants(): cards.fold()
		elif over.mode == "": over.show_page("pause")
var _held := false

# ------------------------------------------------------------------ the picture
func _seen(p: Vector3) -> Vector2: return look.cam.unproject_position(p) / Kit.k
func _side(p: Vector3) -> float: var d: Vector3 = p - play.me.p; return wrapf(atan2(d.x, -d.z) + play.me.yaw, -PI, PI)      # to the right of where I look
func _rim(a: float, r: Rect2) -> Vector2:                            # where a ray from the middle meets the frame r; a = 0 up, clockwise
	var d := Vector2(sin(a), -cos(a)); var h := r.size * 0.5; var k := minf(h.x / maxf(0.001, absf(d.x)), h.y / maxf(0.001, absf(d.y))); return r.get_center() + d * k
func _draw() -> void:
	first()
	if play == null or play.room.is_empty() or over.mode != "": last(); return
	var s: Rect2 = Kit.safe(look); var a := Kit.art(look); var m := (a * 0.5).round(); var me: Node = play.me
	if not input.loose: _people(s, a); _hits()
	if not input.loose: _tags(s)
	_pings(s); _marks(s); _edges(a); _loot(s, a)
	if me.alive() and not input.loose: _aim(m)
	_me(s)
	if not input.loose or a.x > 520: _way(s)
	_middle(s, a, m)
	if thumbs(): _thumbs(s)
	else: _keys(s)
	if input.wheel: _wheel()
	last()
func thumbs() -> bool: return input.touch or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())

func _aim(m: Vector2) -> void:
	var c := Kit.EMBER.lerp(Kit.BONE, 1.0 - _hit); var d := 3.0 + roundf(_hit * 3.0)
	Kit.fill(self, Rect2(m - Vector2.ONE, Vector2(3, 3)), Color(0, 0, 0, 0.7)); Kit.fill(self, Rect2(m, Vector2.ONE), c)
	for q: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, 1), Vector2(0, -1)]:
		var r := Rect2(m + q * d, Vector2.ONE).expand(m + q * (d + 2.0) + Vector2.ONE * 0.0); r = Rect2(Vector2(minf(m.x + q.x * d, m.x + q.x * (d + 2)), minf(m.y + q.y * d, m.y + q.y * (d + 2))), Vector2(absf(q.x) * 2 + 1, absf(q.y) * 2 + 1))
		if q.y >= 0.0 or _hit > 0.0: Kit.fill(self, r.grow(1), Color(0, 0, 0, 0.45)); Kit.fill(self, r, c)

func _me(s: Rect2) -> void:
	var me: Node = play.me; var p := s.position; var l := clampf(me.life / maxf(1.0, me.most), 0.0, 1.0); var low: bool = l < 0.3 and me.alive()
	var beat := 0.5 + 0.5 * sin(_t * 7.0); if low: Kit.glow(self, p + Vector2(20, 20), 40, Color(Kit.BLOOD, 0.20 + 0.25 * beat))
	Kit.mid(self, "ring38", p + Vector2(19, 19)); Kit.mid(self, Kit.icon("c:" + (play.cls if not me.skull else "skull"), 24), p + Vector2(19, 18))
	var x := p.x + 41.0; var full := l * BONES; var gone := _was * BONES
	Kit.fill(self, Rect2(x - 3, p.y + 9, BONES * 11 + 5, 3), Color(0, 0, 0, 0.55)); Kit.fill(self, Rect2(x - 3, p.y + 10, BONES * 11 + 4, 1), Color("3a2c24"))
	for i in BONES:
		var n := "bone:full" if full >= i + 0.5 or (i == 0 and l > 0.0) else "bone:hurt" if gone > i + 0.25 else "bone:gone"; var q := Vector2(x + i * 11, p.y + 3)
		Kit.pic(self, n, q, Color(1.0, 0.62 + 0.3 * beat, 0.55 + 0.3 * beat) if low and n == "bone:full" else Color.WHITE if n != "bone:gone" else Color(1, 1, 1, 0.75))
	var plates := ceili(minf(me.guard, 60.0) / 5.0) if me.guard > 0.5 else 0
	for i in plates: Kit.pic(self, "bone:guard", Vector2(x + i * 11, p.y + 3))
	var y := p.y + 21.0; Kit.pic(self, "d:gold@14", Vector2(x - 2, y)); Kit.text(self, str(play.gold), Vector2(x + 15, y + 11), Kit.GOLD.lerp(Color.WHITE, _gold))
	y += 21.0 if play.others.is_empty() else 23.0
	for o: Node in play.others.values(): y += _friend(o, Vector2(p.x, y))
	# the letters of the door, as long as one stands before it
	if play.step() == 0 and play.link.code != "" and play.phase != "over": _letters(s)

func _friend(o: Node, p: Vector2) -> float:
	var name_: String = o.called if o.called != "" else o.cls.capitalize(); var here: bool = o.where == play.step(); var help: bool = o.mode == 1; var beat := 0.5 + 0.5 * sin(_t * 6.0)
	if help: Kit.glow(self, p + Vector2(9, 9), 24, Color(Kit.BLOOD, 0.3 + 0.3 * beat))
	Kit.pic(self, "c:%s@18" % ("skull" if help else o.cls), p, Color.WHITE if here or help else Color(0.6, 0.6, 0.65)); var w := Kit.text(self, name_, p + Vector2(22, 9), Kit.BLOOD if help else Kit.BONE if here else Kit.ASH)
	if help: Kit.text(self, "HELP", p + Vector2(22 + w + 6, 9), Kit.BLOOD.lerp(Color.WHITE, beat * 0.6))
	else:
		Kit.fill(self, Rect2(p.x + 22, p.y + 13, 42, 4), Color(0, 0, 0, 0.8)); Kit.fill(self, Rect2(p.x + 23, p.y + 14, 40, 2), Color("33262a"))
		var k := clampf(float(o.life) / maxf(1.0, o.most), 0.0, 1.0); Kit.fill(self, Rect2(p.x + 23, p.y + 14, roundf(40 * k), 2), Kit.BLOOD if k < 0.3 else Kit.BONE); if o.guard > 0: Kit.fill(self, Rect2(p.x + 23, p.y + 14, minf(40, o.guard * 0.7), 1), Kit.COLD)
	if here:
		var a := _side(o.p); var at := p + Vector2(22 + w + 6 + (Kit.wide("HELP") + 6 if help else 0), 9)
		if absf(a) > 0.6: Kit.mid(self, "way:%d@15" % (posmod(roundi(a / TAU * 16.0), 16)), at + Vector2(7, -4)); at.x += 17
		if not help: Kit.text(self, "%d m" % roundi(o.p.distance_to(play.me.p)), at, Kit.DIM)
	else: Kit.text(self, "waits" if o.mode == 2 else "elsewhere", p + Vector2(22 + w + 6, 9), Kit.DIM)
	return 26.0

func _letters(s: Rect2) -> void:
	if input.wheel: return
	var code: String = play.link.code; var n: int = play.link.seats.size(); var w := 0.0
	for ch in code: w += Kit.wide(ch, "caps") + 4
	var r := Rect2(s.end.x - 128, s.position.y + 40, 128, 62); Kit.nine(self, "plate", r); Kit.text(self, "Your letters", r.position + Vector2(64, 17), Kit.DIM, "serif", 1); var x := r.position.x + 64 - w * 0.5
	for ch in code: x += Kit.text(self, ch, Vector2(x, r.position.y + 37), Color.WHITE, "caps") + 5
	Kit.text(self, "%d of 4 are here" % n if n > 1 else "Tell the others", r.position + Vector2(64, 54), Kit.BONE, "serif", 1)

func _way(s: Rect2) -> void:
	var at: int = play.spec.get("at", 0); var n: int = Run.ROOMS; var y := s.position.y + 2; var hold := u(40); var x := s.end.x - hold; var r := Rect2(x, s.position.y, hold, maxf(hold, 24))
	Kit.mid(self, "p:hold@20", r.get_center(), Color(1, 1, 1, 1.0 if hot("pause") else 0.8)); spot("pause", r.grow(u(4)), func() -> void: over.show_page("pause"))
	x -= 20.0; Kit.pic(self, "c:king@18", Vector2(x, y), Color.WHITE if at >= n else Color(0.62, 0.58, 0.60))
	if at >= n: Kit.glow(self, Vector2(x + 9, y + 9), 20, Color(Kit.EMBER, 0.3))
	for i in range(n - 1, 0, -1):
		x -= 11.0
		if Run.COURSE[i - 1] == "forge": _anvil(Vector2(x + 1, y + 4), i - at); continue
		Kit.pic(self, "way:done" if i < at else "way:now" if i == at else "way:next", Vector2(x, y + 4)); if i == at: Kit.glow(self, Vector2(x + 6, y + 7), 13, Color(Kit.EMBER, 0.22 + 0.06 * sin(_t * 9.0)))
	var todo: Dictionary = play.task if play.get("task") else {}
	if todo and not input.loose:                                      # what clears this place, for as long as it is not done
		var c: int = todo.get("left", 0); var t: String = todo.words + ("" if todo.kind == "key" or c < 2 else ": %d left" % c if todo.kind == "roots" else ": %d packs" % c)
		Kit.text(self, t, Vector2(s.end.x - hold - 2, y + 31), Color(Kit.GOLD, 0.7 if play.phase == "fight" else 1.0), "serif", 2); return
	var left := n - at; if not input.loose and (play.phase in ["clear", "calm", ""] or _title > 0.0): Kit.text(self, "The King is here" if left == 0 else "Next: the King" if left == 1 else "%d rooms to the King" % left, Vector2(s.end.x - hold - 2, y + 31), Kit.DIM, "serif", 2)

func _anvil(p: Vector2, to: int) -> void:                         # a step at the smith's: -1 behind us, 0 here, 1 to come
	var c := Color(0.36, 0.33, 0.33) if to < 0 else Color("ffb45a") if to == 0 else Color("c08a52")
	if to == 0: Kit.glow(self, p + Vector2(5, 3), 13, Color(Kit.EMBER, 0.22 + 0.06 * sin(_t * 9.0)))
	for q: Rect2 in [Rect2(0, 0, 10, 2), Rect2(2, 2, 7, 1), Rect2(4, 3, 3, 2), Rect2(2, 5, 7, 2)]: Kit.fill(self, Rect2(p + q.position, q.size), c)
func _middle(s: Rect2, a: Vector2, m: Vector2) -> void:
	var me: Node = play.me; var y := s.position.y + (2.0 if a.x >= 520 else 24.0); var b: Node = play.boss()      # small pictures: below the life, there is no room beside it
	if b and play.phase == "fight":
		var k := clampf(b.hp / maxf(1.0, b.most), 0.0, 1.0); var n: String = Names.monster(b); if n != _boss: _boss = n; _boss_was = k; _boss_t = 0.0
		_boss_was = maxf(k, move_toward(_boss_was, k, get_process_delta_time() * 0.3)); var w := Kit.size("bar").x; var x := roundf(m.x - w * 0.5)
		Kit.pic(self, "bar", Vector2(x, y)); Kit.fill(self, Rect2(x + 12, y + 6, roundf((w - 24) * _boss_was), 4), Color("d9b98a")); Kit.part(self, "molten", Rect2(0, 0, roundf((w - 24) * k), 5), Rect2(x + 12, y + 6, roundf((w - 24) * k), 5)); y += 17; Kit.text(self, n, Vector2(m.x, y + 13), Color.WHITE, "caps", 1); y += 17
	elif _title > 0.0 and play.step() > 0 and not cards.wants():
		var c := Color(1, 1, 1, clampf(_title, 0.0, 1.0) * clampf((3.2 - _title) * 4.0, 0.0, 1.0)); var kind: String = {"fight": Names.MON.get(play.spec.lead, "Company"), "elite": Names.MON.get(play.spec.lead, "Trouble"), "shrine": "A Shrine", "merchant": "A Merchant", "treasure": "A Chest", "forge": "The Forge", "boss": "The King Below"}.get(play.spec.kind, "")
		Kit.text(self, kind, Vector2(m.x, y + 14), c, "caps", 1); y += 20
	if play.link.why == "lost" and play.link.status != "in": Kit.tag(self, "The line is dead. You go on alone", Vector2(m.x, y + 16), Kit.BONE); y += 20
	elif _late() > 2.5: Kit.tag(self, "Waiting for the others%s" % ".".repeat(1 + int(_t * 2.0) % 3), Vector2(m.x, y + 16), Kit.DIM); y += 20
	if _say and not cards.wants():                                     # over the cards stands their own title
		var c: Color = _say[2]; c.a = clampf(_say[1] * 3.0, 0.0, 1.0); var w := Kit.wide(_say[0]) + 16; var x := roundf(m.x - w * 0.5 + (15 if _say[3] != "" else 0)); if w > 190: y = maxf(y, s.position.y + 36)                # a long one goes under what stands in the corners
		Kit.nine(self, "tag", Rect2(x, y + 3, w, 19), 9, Color(1, 1, 1, c.a)); Kit.text(self, _say[0], Vector2(x + 8, y + 17), c)
		if _say[3] != "": Kit.pic(self, _say[3], Vector2(x - 30, y - 1), Color(1, 1, 1, c.a))
		y += 22
	if play.phase == "clear" and play.count > 0.0: Kit.text(self, str(ceili(play.count)), Vector2(m.x, y + 34), Color.WHITE, "big", 1); Kit.text(self, "The door opens", Vector2(m.x, y + 50), Kit.BONE, "serif", 1)
	# below: what the hands could do, or what one has to wait for
	var foot := s.end.y - 8.0; var t := ""; var tint := Kit.BONE; var learn: Array = teach.next(get_process_delta_time())
	if me.skull: t = "You are a skull. A friend can carry you" if play.link.seats.size() > 1 else "Down to the skull. Up you get"
	elif me.waiting: t = "They are fighting. You get in at the next door"
	if t != "": Kit.tag(self, t, Vector2(m.x, foot), tint); foot -= 22
	var use: String = play.use_words() if me.alive() else ""
	if use != "" and not thumbs() and _found == "": var w := Kit.wide(use) + 16.0; Kit.key(self, "E", Vector2(m.x - w * 0.5 - 6, a.y * 0.70)); Kit.tag(self, use, Vector2(m.x + 8, a.y * 0.70 + 5), Kit.GOLD)
	if learn and not input.loose and not input.wheel and _found == "":
		var w := Kit.wide(learn[0]) + 34.0; var r := Rect2(roundf(m.x - w * 0.5), a.y * 0.70 - 40 if not thumbs() else a.y * (0.66 if a.x >= 520 else 0.54), w, 32)
		if _stance() == "ranger" and me.arts and me.arts.bow(): r.position.y = roundf(a.y * 0.23)      # below, the hand pulls the string: that must be seen
		Kit.nine(self, "plate", r); Kit.text(self, learn[0], r.position + Vector2(w * 0.5, 21), Kit.BONE, "serif", 1)
# ------------------------------------------------------------------ what lies there, and what hangs on the smith's wall
var _found := ""                                                 # the id whose card stands there
var _card_at := Vector2.INF
var _short := false                                              # with enemies near only its head is shown
var _card_t := 0.0
var _card_n := 0                                                 # its price or -1
func _loot(s: Rect2, a: Vector2) -> void:                          # one small card between the thumbs, low; it leaves the middle and whoever stands there free
	var d: Dictionary = play.fallen.near(); var w: Dictionary = play.fallen.at_wall(); var id: String = d.get("id", w.get("id", "")); var dt := get_process_delta_time()
	if input.loose or not play.me.alive() or input.wheel: id = ""
	if id != "" and id != _found: _found = id; _card_n = int(w.price) if d.is_empty() else -1; _card_t = minf(_card_t, 0.4); _card_at = Vector2.INF
	if id == "" and play.fallen.last and play.fallen.last[0] == _found: _card_t = 0.0                    # it is his now
	_card_t = move_toward(_card_t, 1.0 if id != "" else 0.0, dt * 7.0)
	if _card_t <= 0.0: _found = ""; return
	var short: bool = not d.is_empty() and play.fallen.danger() or _card_t < 1.0 and _short; _short = short; var h := Find.tall(_found, _card_n, short); var lo: float = s.position.x + (u(150) if thumbs() and not input.left else u(236) if thumbs() else 0.0); var hi: float = s.end.x - (u(236) if thumbs() and not input.left else u(150) if thumbs() else 0.0) - Find.W
	if hi < lo: hi = roundf((hi + lo) * 0.5); lo = hi
	var q := Vector2(a.x * 0.5, a.y)
	if id != "": var p: Vector3 = d.p + Vector3.UP * 0.5 if d else Vector3(w.p.x, play.me.p.y + 1.35, w.p.z); if not look.cam.is_position_behind(p): q = _seen(p)
	var to := Vector2(clampf(q.x - Find.W * 0.5, lo, hi), s.end.y - h - 2.0 if d else clampf(q.y + 26.0, s.position.y + 60.0, s.end.y - h - 2.0)); _card_at = to if not _card_at.is_finite() else _card_at.lerp(to, minf(1.0, dt * 10.0)) if id != "" else _card_at
	var r := Find.card(self, _found, play.me.kit, _card_at + Vector2(0, roundf(10.0 * (1.0 - _card_t))), _card_n, play.gold, _card_t, 0.5 + 0.5 * sin(_t * 6.0), short)
	if not thumbs() and id != "": Kit.key(self, "E", Vector2(r.position.x - 14, r.position.y + 14)); Kit.text(self, play.use_words(), Vector2(r.position.x - 26, r.position.y + 18), Kit.GOLD, "serif", 2)
func _tags(s: Rect2) -> void:                                       # what the smith wants, under each thing on his wall
	for w: Dictionary in play.wall:
		if w.get("sold", false) or play.fallen.at_wall() == w: continue
		var p := Vector3(w.p.x, play.me.p.y + 0.95, w.p.z); var far: float = p.distance_to(play.me.p)
		if far > 9.0 or look.cam.is_position_behind(p): continue
		var q := _seen(p); if not s.grow(-20).has_point(q) or thumbs() and q.y > s.end.y - u(170) and absf(q.x - (s.position.x if input.left else s.end.x)) < u(240): continue
		var t := str(int(w.price)); var x := roundf(q.x - (Kit.wide(t) + 17) * 0.5); Kit.nine(self, "tag", Rect2(x - 7, roundf(q.y) - 14, Kit.wide(t) + 31, 19), 9); Kit.pic(self, "d:gold@14", Vector2(x, q.y - 12)); Kit.text(self, t, Vector2(x + 17, q.y), Kit.GOLD if play.gold >= int(w.price) else Kit.BLOOD); Kit.fill(self, Rect2(x - 1, roundf(q.y) + 4, Kit.wide(t) + 18, 1), Kit.hue(Find.Gear.look(w.id).rare))
func _late() -> float:                                             # s since the one who decides was heard
	var l: RefCounted = play.link; return (l.now() - l.peers[l.host].last) * 0.001 if l.peers.has(l.host) else 0.0

func _people(s: Rect2, a: Vector2) -> void:
	for o: Node in play.others.values():
		if o.where != play.step() or play.carried_by(o.id) == play.link.me: continue
		var h: Vector3 = o.p + Vector3.UP * (2.1 if o.mode == 0 else 0.6); var behind: bool = look.cam.is_position_behind(h); var q := _seen(h); var name_: String = o.called if o.called != "" else o.cls.capitalize(); var help: bool = o.mode == 1
		if not behind and Rect2(Vector2.ZERO, a).grow(-6).has_point(q):
			if not o.visible: continue
			q.y = maxf(q.y, s.position.y + 30); Kit.text(self, name_ if not help else "HELP", q, Kit.BLOOD if help else Color(Kit.BONE, 0.85), "serif", 1)
			if not help: var w := roundf(26.0 * clampf(float(o.life) / maxf(1, o.most), 0, 1)); Kit.fill(self, Rect2(roundf(q.x) - 14, roundf(q.y) + 4, 28, 3), Color(0, 0, 0, 0.75)); Kit.fill(self, Rect2(roundf(q.x) - 13, roundf(q.y) + 5, w, 1), Kit.BONE)
			else: Kit.mid(self, "way:8@15", q + Vector2(0, 11 + roundf(sin(_t * 6.0) * 2.0)))
		elif help or o.p.distance_to(play.me.p) > 7.0:                         # out of sight: at the edge
			var t := _side(o.p); var e := _rim(t, Rect2(s.position + Vector2(20, 78), s.size - Vector2(40, 78 + 26))); Kit.mid(self, Kit.icon("c:skull" if help else "c:" + o.cls, 18), e); Kit.mid(self, "way:%d@15" % posmod(roundi(t / TAU * 16.0), 16), e + Vector2(sin(t), -cos(t)) * 17.0)
			if help: Kit.text(self, "HELP", e + Vector2(0, 22), Kit.BLOOD.lerp(Color.WHITE, 0.3 + 0.3 * sin(_t * 6.0)), "serif", 1)

func _pings(s: Rect2) -> void:
	for g: Dictionary in play.pings:
		var c: Array = CALL.get(g.kind, CALL.here); var n: String = "p:%s@26" % g.kind if g.kind != "loot" else Kit.icon("d:gold", 24); var fade := clampf(5.0 - g.t, 0.0, 1.0); var pop := maxf(0.0, 1.0 - g.t * 3.0); var q := _seen(g.p); var tint := Color(1, 1, 1, fade); var who: String = play.name_of(g.from) if g.from != play.link.me else ""
		if look.cam.is_position_behind(g.p) or not Rect2(s.position + Vector2(14, 40), (s.size - Vector2(28, 60)).max(Vector2.ONE)).has_point(q): var t := _side(g.p); q = _rim(t, Rect2(s.position + Vector2(24, 80), (s.size - Vector2(48, 108)).max(Vector2.ONE))); Kit.mid(self, "way:%d@15" % posmod(roundi(t / TAU * 16.0), 16), q + Vector2(sin(t), -cos(t)) * 22.0, tint)
		Kit.glow(self, q - Vector2(0, 8), 24 + pop * 26, Color(c[1], 0.45 * fade)); Kit.mid(self, n, q - Vector2(0, 8), tint); Kit.text(self, c[0] if who == "" else "%s: %s" % [who, c[0]], q + Vector2(0, 17), Color(c[1], fade), "serif", 1)

func _marks(s: Rect2) -> void:                                       # the way to what is to be done, or to the last of them: play.marks (play.gd): kind "pack" is the last of them, the rest are goals
	var l: Variant = play.get("marks")
	if not l is Array or input.loose: return
	var near: Array = l.duplicate(); near.sort_custom(func(x, y): return x.far < y.far); var had: Array[Rect2] = []; var calm: float = 0.6 if play.phase == "fight" else 1.0       # in a fight they step back
	for g: Dictionary in near:
		var at: Vector3 = g.p + Vector3.UP * 1.5; var foe: bool = str(g.get("kind", "")) == "pack"; var loot: bool = str(g.get("kind", "")) == "loot"; var tint: Color = Kit.BLOOD if foe else Kit.hue(int(g.get("rare", 0))) if loot else Kit.GOLD; var q := _seen(at); var frame := Rect2(s.position + Vector2(24, 74), (s.size - Vector2(48, 104)).max(Vector2.ONE)); var far: float = at.distance_to(play.me.p); var see := Color(1, 1, 1, 0.9 * calm)
		if g.get("seen", false) and far < (14.0 if foe else 99.0 if loot else 4.0): continue                       # he stands before one's eyes
		if not look.cam.is_position_behind(at) and frame.has_point(q):
			if had.any(func(r): return r.has_point(q)): continue
			if far > 6.0: Kit.glow(self, q, 12, Color(tint, 0.3 * calm)); Kit.mid(self, "way:8@15", q - Vector2(0, 8 + roundf(1.5 * sin(_t * 4.0))), see); had.append(Rect2(q - Vector2(14, 20), Vector2(28, 26)))
			continue
		var t := _side(at); q = _rim(t, frame); var up := Vector2(sin(t), -cos(t))
		if thumbs(): q = _off_thumbs(q, s, absf(t) > 2.3)
		var words := q - up * 14.0 + Vector2(0, 4); var here := Rect2(q + up * 3.0 - Vector2(8, 8), Vector2(16, 16)).merge(Rect2(words - Vector2(14, 10), Vector2(28, 13)))
		if had.any(func(r): return r.intersects(here)): continue                                     # the nearer one lies the same way
		had.append(here); Kit.glow(self, q, 20, Color(tint, (0.40 + 0.12 * sin(_t * 5.0)) * calm)); Kit.mid(self, "way:%d@15" % posmod(roundi(t / TAU * 16.0), 16), q + up * 3.0, see)
		Kit.text(self, "%d m" % roundi(far), words, Color(tint.lerp(Color.WHITE, 0.4), calm), "small", 1)
func _off_thumbs(q: Vector2, s: Rect2, below: bool) -> Vector2:      # out from under the thumbs: along the edge it stands at
	var r: bool = q.x > s.get_center().x; var wide := u(214 if r != input.left else 140); var high := u(196 if r != input.left else 130)
	if q.y < s.end.y - high or (q.x < s.end.x - wide if r else q.x > s.position.x + wide): return q
	return Vector2(s.end.x - wide if r else s.position.x + wide, q.y) if below else Vector2(q.x, s.end.y - high)

func _hits() -> void:
	for n: Dictionary in _numbers:
		if look.cam.is_position_behind(n.p): continue
		var q := _seen(n.p) + Vector2(n.x, -10.0 - 20.0 * sqrt(n.t)); var c := clampf((0.75 - n.t) * 5.0, 0.0, 1.0)
		if n.how == "crit": Kit.text(self, str(n.n), q, Color(1, 1, 1, c), "caps", 1)
		else: Kit.text(self, str(n.n) if n.how != "block" else "blocked", q, Color(Kit.COLD if n.how == "block" else Kit.BONE, c), "serif", 1)

func _edges(a: Vector2) -> void:
	var r := Rect2(Vector2.ZERO, a).grow(-23)
	for f: Array in _from: var t := _side(f[0]); var k := posmod(roundi(t / TAU * 16.0), 16); var q := _rim(k * TAU / 16.0, r); var c := clampf(1.1 - f[1], 0.0, 1.0); Kit.glow(self, q, 52, Color(Kit.BLOOD, 0.45 * c)); Kit.mid(self, "wound:%d@44" % k, q, Color(1, 1, 1, c))
	for w: Dictionary in play.threats:
		if w.seen: continue
		var t: float = w.side; var k := posmod(roundi(t / TAU * 16.0), 16); var near := clampf(1.0 - w.left / maxf(0.05, w.all), 0.0, 1.0); var q := _rim(k * TAU / 16.0, r.grow(roundf(8.0 * (1.0 - near)))); var beat := 0.75 + 0.25 * sin(_t * (12.0 + near * 24.0))
		Kit.glow(self, q, 34 + near * 40, Color(Kit.EMBER, (0.25 + 0.5 * near) * beat)); Kit.mid(self, "threat:%d@44" % k, q, Color(1, 1, 1, 0.45 + 0.55 * near))

# ------------------------------------------------------------------ thumbs and keys
func _thumbs(s: Rect2) -> void:
	var me: Node = play.me; var far: float = input.reach()
	if input.stick: Kit.mid(self, "base%d" % [60, 72, 88][clampi(roundi((far * 2.2 - 60) / 14.0), 0, 2)], input.stick[0]); Kit.mid(self, "knob%d" % [30, 36, 44][clampi(roundi((far - 26) / 9.0), 0, 2)], input.stick[1])
	if not input.stick and (me.alive() or me.skull): var p := Vector2(s.position.x + u(84) if not input.left else s.end.x - u(84), s.end.y - u(74)); Kit.mid(self, "base60", p, Color(1, 1, 1, 0.55)); Kit.mid(self, "knob30", p, Color(1, 1, 1, 0.6))
	if not me.alive() or input.loose: return
	for n: String in input.THUMBS:
		var p: Vector2 = input.place(n).round(); var r: float = input.radius(n); var down: bool = input.held(n)
		if n == "use" and not input.show_use and not input.calls or input.wheel and n != "use": continue
		if n == "use" and input.show_use: Kit.glow(self, p, r * 1.7, Color(Kit.GOLD, 0.35 + 0.12 * sin(_t * 5.0)))
		_medal(n, p, r, down)
		if n == "use" and input.show_use: var t: String = play.use_words(); var w := Kit.wide(t) + 16.0; Kit.tag(self, t, Vector2(clampf(p.x, w * 0.5 + 2, Kit.art(look).x - w * 0.5 - 2), p.y - r - 7), Kit.GOLD)
func _medal(n: String, p: Vector2, r: float, down: bool) -> void:
	var me: Node = play.me; var d := Kit.ring(self, p, r * 2.0, Color(1.35, 1.2, 1.0) if down else Color.WHITE); var most := int(d * 0.80); var dim := Color.WHITE; var id := ""; if down: p.y += 1
	match n:
		"attack":
			id = Kit.arm(me.kit.weapon, most) if me.held.is_empty() else Kit.icon("c:skull", most); if me.arts and "drawn" in me.arts and me.arts.drawn > 0.0: Kit.mid(self, id, p); _pulled(p, d, me.arts.drawn); return
		"dodge": id = Kit.icon("s:%s0" % _stance(), most)
		"use": id = {"grab": Kit.icon("c:skull", most), "drop": Kit.icon("c:skull", most), "class": Kit.icon("c:" + str(play._near_statue().get("cls", "knight")), most), "start": Kit.icon("w:" + me.kit.weapon.fam, most), "trade": Kit.icon("d:gold", most), "pray": Kit.icon("d:life", most), "loot": Kit.of({"id": play.fallen.near().get("id", "")}, most), "buy": Kit.of({"id": play.fallen.at_wall().get("id", "")}, most), "open": "p:lock@26"}.get(play.usable(), "p:help@26" if most >= 26 else "p:help@20"); if play.usable() == "": dim = Color(1, 1, 1, 0.75)
		_:
			var s: String = "s:%s%s" % [_stance(), n[-1]]; id = Kit.icon(s, most); var k: float = me.arts.left(n) if me.arts else 0.0
			if k > 0.0: dim = Color(0.62, 0.62, 0.7)
			Kit.mid(self, id, p, dim)
			if k > 0.0:
				Kit.pie(self, p, d * 0.5 - 4.0, k, Color(0.02, 0.02, 0.03, 0.66)); var t := -PI * 0.5 + TAU * (1.0 - k); Kit.fill(self, Rect2((p + Vector2(cos(t), sin(t)) * (d * 0.5 - 3.0)).round() - Vector2.ONE, Vector2(3, 3)), Kit.EMBER)
				if me.arts.cool[n] > 0.95: Kit.text(self, str(ceili(me.arts.cool[n])), p + Vector2(0, 5), Kit.BONE, "serif", 1)
			elif _ready_[n] < 0.45: Kit.glow(self, p, d * (0.6 + _ready_[n]), Color(Kit.GOLD, 0.8 - _ready_[n] * 1.7))
			if n == "skill1" and me.arts: _guard(p, d); if _word(p, d): return
			if me.arts and int(me.arts.charges.get(n, 0)) > 1: Kit.text(self, str(int(me.arts.charges[n])), p + Vector2(d * 0.36, d * 0.42), Kit.GOLD, "serif", 1)
			return
	Kit.mid(self, id, p, dim)
func _guard(p: Vector2, d: float) -> void:                            # five notches round the button of him who gathers: what the shield shows
	if _stance() != "knight" or play.me.kit.has("secondsword"): return
	var n := roundi(play.me.arts.gauge() * 5.0); if n > _notches: _notched = 1.0
	if n < _notches: _lost = [n, _notches, 1.0]
	_notches = n; if n > 0: Kit.glow(self, p, d * (0.6 + 0.05 * n + 0.2 * _notched), Color(Kit.EMBER, 0.10 + 0.07 * n + 0.3 * _notched))
	for i in 5:
		var t := -PI * 0.5 + (i - 2) * 0.46; var out := Vector2(cos(t), sin(t)); var q := (p + out * (d * 0.5 + 4.0)).round(); var on := i < n; var big := 4.0 if on else 3.0
		if on: Kit.glow(self, q, 11 + 8 * _notched, Color(Kit.EMBER, 0.6))
		Kit.fill(self, Rect2((q - Vector2.ONE * (big + 2) * 0.5).round(), Vector2.ONE * (big + 2)), Color(0.02, 0.015, 0.015, 0.9)); Kit.fill(self, Rect2((q - Vector2.ONE * big * 0.5).round(), Vector2.ONE * big), Color("ffb24a") if on and n < 5 else Color("fff0c8") if on else Color("4a3c36"))
		if _lost[2] > 0.0 and i >= _lost[0] and i < _lost[1]: var f: Vector2 = (q + Vector2(out.x * 6.0, 26.0 * (1.0 - _lost[2])) * (1.0 - _lost[2])).round(); Kit.glow(self, f, 18 * _lost[2], Color(Kit.BLOOD, _lost[2])); Kit.fill(self, Rect2(f - Vector2(2, 2), Vector2(4, 4)), Color(1.0, 0.35 + 0.5 * _lost[2], 0.25, _lost[2]))      # it has gone out: falls off the ring
func _pulled(p: Vector2, d: float, k: float) -> void:                 # the string: a ring that closes, and then what to do
	Kit.glow(self, p, d * (0.55 + 0.25 * k), Color(Kit.EMBER, 0.35 * k)); var full := k >= 1.0
	for i in 40:
		var t := -PI * 0.5 + TAU * i / 40.0; var q := (p + Vector2(cos(t), sin(t)) * (d * 0.5 + 4.0)).round(); var on := i < k * 40.0
		Kit.fill(self, Rect2(q - Vector2(2, 2), Vector2(5, 5)), Color(0.02, 0.015, 0.015, 0.85)); if on: Kit.fill(self, Rect2(q - Vector2.ONE, Vector2(3, 3)), Color("fff0c8") if full else Color("ffb24a"))
	if full: _word(p, d, ["LET GO", 2])
func _word(p: Vector2, d: float, w: Array = play.me.arts.word()) -> bool:      # what this button is good for now
	if w.is_empty(): return false
	var t: String = w[0]; var k: int = w[1]; var beat := 0.5 + 0.5 * sin(_t * 16.0); var c := Kit.BONE if k == 0 else Kit.GOLD if k == 1 else Kit.EMBER.lerp(Color.WHITE, 0.35 + 0.65 * beat)
	if t.length() == 1: Kit.glow(self, p, d * 0.42, Color(0, 0, 0, 0.75)); Kit.text(self, t, p + Vector2(0, 11), Color.WHITE, "big", 1); return true
	if k == 2: Kit.glow(self, p, d * (0.85 + 0.15 * beat), Color(Kit.EMBER, 0.45 + 0.3 * beat))
	var font := "caps" if k == 2 and Kit.wide(t, "caps") < d + 34 else "serif"; var wide := Kit.wide(t, font) + 12.0; var h := 21.0 if font == "caps" else 17.0
	var at := Vector2(clampf(p.x, wide * 0.5 + 2, Kit.art(look).x - wide * 0.5 - 2), p.y); Kit.nine(self, "tag", Rect2(roundf(at.x - wide * 0.5), roundf(at.y - h * 0.5), wide, h), 9); Kit.text(self, t, at + Vector2(0, 6 if font == "caps" else 4), c, font, 1); return true
var _notches := 0
var _notched := 0.0
var _lost := [0, 0, 0.0]                                       # which went out, and how lately
func _keys(s: Rect2) -> void:                                        # mouse and keyboard: small, in the corner
	if not play.me.alive() or input.loose: return
	var x := s.end.x - 20.0
	for k: Array in [["dodge", "Space"], ["skill2", "2"], ["skill1", "1"]]: _medal(k[0], Vector2(x, s.end.y - 40), 19.0, input.held(k[0])); Kit.key(self, k[1], Vector2(x, s.end.y - 9)); x -= 46.0
	if input.calls and not input.show_use: _medal("use", Vector2(x, s.end.y - 40), 19.0, false); Kit.key(self, "E", Vector2(x, s.end.y - 9))
func _wheel() -> void:
	var w: Dictionary = input.wheel; if w.t < 0.16 and input.pull() == "": return
	var on: String = input.pull(); var ways: Dictionary = input.WAYS if w.thumb else input.FULL; var far := float(u(82)) if w.thumb else 62.0; far = maxf(far, 60.0); var d := clampf(u(54), 40, 60)
	for k: String in ways:
		var t: float = ways[k]; if input.left and w.thumb: t = PI - t
		var p: Vector2 = (w.from + Vector2(cos(t), sin(t)) * far).round(); var h := k == on; if h: Kit.glow(self, p, d, Color(CALL[k][1], 0.6))
		var q := Kit.ring(self, p, d + (6 if h else 0), Color(1.3, 1.15, 0.95) if h else Color.WHITE); Kit.mid(self, "p:%s@26" % k if k != "loot" else Kit.icon("d:gold", 24), p - Vector2(0, 3)); Kit.text(self, CALL[k][0], p + Vector2(0, q * 0.5 - 1), CALL[k][1] if h else Kit.BONE, "serif", 1)
	if not w.thumb: Kit.text(self, "Call the others", w.from + Vector2(0, 5), Kit.DIM, "serif", 1)
