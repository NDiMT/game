extends Control
## What one sees while playing, drawn at art resolution. Placeholder for INTERFACE: life as teeth, the count at a door, the way so far, thumbs, names.
const Files := preload("res://core/files.gd")
const Input_ := preload("res://core/input.gd")
const Run := preload("res://game/run.gd")
const Items := preload("res://game/items.gd")
const Look := preload("res://core/look.gd")
var _d: Control                                                 # with look=dark everything is done by dark/ui/hud.gd
const PAYS := {"skill": "A new trick", "item": "Something useful", "weapon": "A weapon", "trade": "What have you got", "pray": "Make a deal"}
var play: Node
var look: Node
var input: Node
var _say := ""
var _say_t := 0.0
var _hit := 0.0
var _title := 0.0
var _numbers := []                                             # [place, text, colour, t, drift]
var _from := []                                                # [place, t]: where it hurt from
var _boxes := []                                               # [Rect2, what to do], of the frame that is drawn

func setup(play_: Node) -> void:
	if Look.dark: set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; _d = load("res://dark/ui/hud.gd").new(); add_child(_d); _d.setup(play_); return
	play = play_; look = play.look; input = play.input; set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE
	play.said.connect(func(t): _say = t; _say_t = 3.0); play.feel.connect(func(k, _s): if k in ["hit", "kill"]: _hit = 1.0)
	play.entered.connect(func(): _title = 2.6)
	look.heard.connect(_heard)
	play.number.connect(func(p, n, how): _numbers.append([p, str(n), how, 0.0, randf_range(-9, 9)]); if _numbers.size() > 14: _numbers.pop_front())
	play.hurt_from.connect(func(p, _n): if p != Vector3.ZERO: _from.append([p, 0.0]))
	play.got.connect(func(id, from): _say = ("%s: " % from if from else "") + Items.card(id).name; _say_t = 2.5)
## A tap on a card, or 1 2 3 4 and 0 while cards lie there. True: it was for them
func _heard(e: InputEvent) -> void:
	if play == null or play.cards.is_empty(): return
	if (e is InputEventScreenTouch and e.pressed) or (e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED):
		var p: Vector2 = look.to_art(e.position)
		for b in _boxes: if b[0].has_point(p): b[1].call(); return
	elif e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.physical_keycode - KEY_1
		if k >= 0 and k < play.cards.list.size(): play.take(k); input.clear.call_deferred()
		elif e.physical_keycode == KEY_0: play.refuse()
func _process(dt: float) -> void:
	if _d: return
	_say_t -= dt; _hit = maxf(0.0, _hit - dt * 6.0); _title -= dt; queue_redraw()
	for n in _numbers: n[3] += dt
	for f in _from: f[1] += dt
	_numbers = _numbers.filter(func(n): return n[3] < 0.7); _from = _from.filter(func(f): return f[1] < 0.8)

func words(t: String, p: Vector2, c := 3, big := false, mid := false, back := true) -> void:
	var f := Files.font("Jacquard24" if big else "Jersey10"); var s := 43 if big else 19; var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	if mid: p.x = roundf(p.x - w * 0.5)
	if back: draw_rect(Rect2(p + Vector2(-4, -12 if not big else -30), Vector2(w + 7, 16 if not big else 40)), look.pal[0])
	draw_string(f, p.round(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, look.pal[c])

func _draw() -> void:
	if play == null or play.room.is_empty(): return
	var a := Vector2(look.art); var me: Node = play.me; var c: Array = look.pal
	# life: a row of teeth
	var n := 12; var full := ceili(clampf(me.life / me.most, 0, 1) * n)
	draw_rect(Rect2(5, 4, n * 8 + 3, 13), c[0])
	for i in n:
		var r := Rect2(7 + i * 8, 6, 7, 9 if i % 3 != 1 else 8)
		if i < full: draw_rect(r, c[3]); draw_rect(Rect2(r.position + Vector2(1, r.size.y - 2), Vector2(5, 1)), c[2])
		else: draw_rect(Rect2(r.position, Vector2(7, 3)), c[1])
	# the way so far, and how far it is
	var at: int = play.spec.at; var x := a.x - 8.0 - Run.ROOMS * 9
	draw_rect(Rect2(x - 3, 4, Run.ROOMS * 9 + 6, 11), c[0])
	for i in range(1, Run.ROOMS + 1):
		var q := Vector2(x + (i - 1) * 9 + 1, 7)
		if i == Run.ROOMS: draw_rect(Rect2(q - Vector2(1, 1), Vector2(8, 7)), c[3] if at >= i else c[2]); draw_rect(Rect2(q + Vector2(1, 1), Vector2(1, 2)), c[0]); draw_rect(Rect2(q + Vector2(4, 1), Vector2(1, 2)), c[0]); draw_rect(Rect2(q + Vector2(1, 4), Vector2(4, 1)), c[0])
		else: draw_rect(Rect2(q, Vector2(5, 5)), c[3] if i <= at else c[1])
		if i == at: draw_rect(Rect2(q + Vector2(1, 7), Vector2(3, 1)), c[3])
	if play.link.code != "": words(play.link.code, Vector2(a.x * 0.5, 15), 2, false, true)
	# friends
	for o in play.others.values():
		if o.where != play.step() or not o.visible or play.carried_by(o.id) == play.link.me: continue
		var h: Vector3 = o.p + Vector3.UP * (2.05 if o.mode == 0 else 0.65)
		if look.cam.is_position_behind(h): continue
		var q: Vector2 = look.cam.unproject_position(h); words(o.called if o.called != "" else "friend", q, 3 if o.mode == 0 else 2, false, true)
		draw_rect(Rect2(q.round() + Vector2(-10, 4), Vector2(20, 2)), c[0]); draw_rect(Rect2(q.round() + Vector2(-10, 4), Vector2(20.0 * o.life / o.most, 2)), c[3])
	var m := (a * 0.5).round()
	if me.alive(): for d in [Vector2(-3, 0), Vector2(3, 0), Vector2(0, -3), Vector2(0, 3)]: draw_rect(Rect2(m + d * (1.0 + _hit), Vector2.ONE), c[3])
	if play.phase == "clear" and play.count > 0.0: words("%d" % ceili(play.count), Vector2(m.x, a.y * 0.3), 3, true, true)
	if me.skull: words("A friend can carry you" if play.link.seats.size() > 1 else "One more time", Vector2(m.x, a.y - 16), 3, false, true)
	elif me.waiting: words("You get in at the next door", Vector2(m.x, a.y - 16), 3, false, true)
	elif play.usable() not in ["", "drop"]: words(play.use_words(), Vector2(m.x, a.y * 0.72), 3, false, true)
	if play.phase == "over": words("Dead again", Vector2(m.x, m.y - 10), 3, true, true)
	if play.phase == "won": words("You have your bodies back", Vector2(m.x, m.y - 10), 3, true, true)
	if _say_t > 0.0: words(_say, Vector2(m.x, 38), 3, false, true)
	if guard_on(): draw_rect(Rect2(8, 18, minf(me.guard, 60.0) * 1.5, 2), c[2])
	words("%d" % play.gold, Vector2(9, 33), 2)
	for u in _numbers:
		if look.cam.is_position_behind(u[0]): continue
		var q: Vector2 = look.cam.unproject_position(u[0]) + Vector2(u[4], -26.0 * sqrt(u[3])); words(u[1], q, 2 if u[2] == "block" else 3, false, true, u[2] == "crit")
	for f in _from:
		var d: Vector3 = f[0] - me.p; var t: float = atan2(d.x, -d.z) + me.yaw; draw_arc(m, a.y * 0.3, t - PI * 0.5 - 0.22, t - PI * 0.5 + 0.22, 8, c[3], 3.0 - f[1] * 2.5)
	var b: Node = play.boss()
	if b and play.phase == "fight":
		var w := 150.0; draw_rect(Rect2(m.x - w * 0.5 - 2, 20, w + 4, 7), c[0]); draw_rect(Rect2(m.x - w * 0.5, 22, w * clampf(b.hp / b.most, 0, 1), 3), c[3])
	for g in play.pings:
		if not look.cam.is_position_behind(g.p): words(g.kind, look.cam.unproject_position(g.p), 3, false, true)
	_boxes = []
	if input.touch: _thumbs(c)
	else:
		for i in 2: var s := "skill%d" % (i + 1); var k: float = me.arts.left(s) if me.arts else 0.0; words(str(i + 1), Vector2(a.x - 34 + i * 16, a.y - 8), 3 if k <= 0.0 else 1)
	if not play.cards.is_empty(): _cards(a, c)

func _thumbs(c: Array) -> void:
	if input.stick: draw_arc(input.stick[0], Input_.REACH, 0, TAU, 32, c[2], 1.0); draw_circle(input.stick[1], 9, c[3], false, 1.0)
	else: draw_arc(Vector2(56, look.art.y - 52), Input_.REACH, 0, TAU, 32, c[2], 1.0)
	for n in Input_.BUTTONS:
		if n == "use" and not input.show_use: continue
		var p: Vector2 = input.place(n); var r: float = Input_.BUTTONS[n][2]; var down: bool = input.held(n)
		if down: draw_circle(p, r, c[3])
		draw_arc(p, r, 0, TAU, 40, c[3], 1.0); draw_arc(p, r + 1, 0, TAU, 40, c[0], 1.0)
		if n.begins_with("skill") and play.me.arts:
			var k: float = play.me.arts.left(n)
			if k > 0.0: draw_arc(p, r - 3, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - k), 30, c[2], 3.0)
		words({"attack": "hit", "skill1": "1", "skill2": "2", "dodge": "roll", "use": "take"}[n], p + Vector2(0, 5), 0 if down else 3, false, true, false)

func guard_on() -> bool: return play.me.guard > 0.5
func _cards(a: Vector2, c: Array) -> void:                       # three of them, in the middle, the thumbs stay free
	var l: Array = play.cards.list; var w := floorf(minf(104.0, (a.x - 18.0) / maxf(1.0, l.size()) - 4.0)); var h := 96.0; var gap := 6.0 if l.size() < 5 else 4.0
	for k in l: h = maxf(h, 24.0 + 13.0 * (_lines(k.name, w - 8).size() + _lines(k.text, w - 8).size() + (1 if k.has("price") else 0)))      # everything can be read
	h = minf(h, 154.0); var y := 44.0 if h < 110.0 else 21.0; var x := roundf((a.x - (w + gap) * l.size() + gap) * 0.5)
	words(PAYS.get(play.cards.why, ""), Vector2(a.x * 0.5, y - 6), 3, false, true)
	for i in l.size():
		var k: Dictionary = l[i]; var r := Rect2(x + i * (w + gap), y, w, h); var dear: bool = k.has("price") and play.gold < k.price
		draw_rect(r.grow(1), c[0]); draw_rect(r, c[1]); draw_rect(r, c[3] if k.rare > 1 else c[2], false, 1.0); _wrap(k.name, r.position + Vector2(5, 14), w - 8, 3, 2)
		_wrap(k.text, r.position + Vector2(5, 14 + 13 * _lines(k.name, w - 8).size() + 4), w - 8, 2 if dear else 3, 9)
		if k.has("price"): words("%d" % k.price, r.position + Vector2(5, h - 5), 2 if dear else 3, false, false)
		_boxes.append([r, play.take.bind(i)])
		if not play.cards.shop and play.link.seats.size() > 1 and k.kind != "deal": var q := Rect2(r.position + Vector2(0, h + 3), Vector2(w, 15)); draw_rect(q, c[0]); words("give", q.position + Vector2(w * 0.5, 12), 2, false, true, false); _boxes.append([q, play.give.bind(i)])
	var o := Rect2(a.x * 0.5 - 34, y + h + (3 if play.cards.shop else 20), 68, 16); draw_rect(o, c[0]); words("done" if play.cards.shop else "no, gold", o.position + Vector2(34, 12), 2, false, true, false); _boxes.append([o, play.refuse])
func _lines(t: String, w: float) -> Array:
	var f := Files.font("Jersey10"); var o := [""]
	for s in t.split(" "):
		var n: String = (o[-1] + " " + s).strip_edges()
		if f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x > w and o[-1] != "": o.append(s)
		else: o[-1] = n
	return o
func _wrap(t: String, p: Vector2, w: float, col: int, most: int) -> void:
	var l := _lines(t, w)
	for i in mini(l.size(), most): words(l[i], p + Vector2(0, i * 13), col, false, false, false)
