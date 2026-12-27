extends "res://tests/knight_test.gd"
## Nobody waits for a blow: tools/gd.sh 58 -s tests/quick_test.gd      ms from the press to what it does for all weapons (plain at most 150, heavy 250, what flies: the same frame), how even they go on when held, what a second of it is worth; the bows: how the string follows the thumb. Prints OK or FAIL for each.
const HEAVY := ["mace", "bell", "greatsword", "mace2"]
const F := 1.0 / 60.0
var m: Node
func go(s: float, each := Callable()) -> void:
	for i in roundi(s / F):
		World.clock += roundi(F * 1000); play.since = 0.0; m.rest = 99.0; m.hp = 90000.0; m.most = 90000.0; play.me.p = home; m.p = home + Vector3(0, 0, -far); play.tick(F); m.v = Vector3.ZERO; if each.is_valid() and each.call(): return
var far := 2.0
var worth := 0.0
var home := Vector3.ZERO
func rate(s: float, thumb: Callable) -> float: worth = 0.0; go(s, thumb); return worth / s
func all_() -> void:
	small(); play.number.connect(func(_p, n, _h): worth += n); var Items := preload("res://game/items.gd")
	for cls: String in Table.CLASSES:
		play.me.become(cls); play.cls = cls
		for fam: String in Items.families(cls):
			m = foe("slime", -2.0); home = play.me.p; far = 2.0 if Items.WEAPONS[fam].has("reach") else 5.0; m.enter("idle"); play.me.take("w:%s:-:0" % fam); var a: RefCounted = play.me.arts; go(1.6); if a.has_method("bow") and a.bow(): _bow(fam, a); continue
			var t := [0.0]; var flies: bool = not Items.WEAPONS[fam].has("reach"); var had: int = a.count; worth = 0.0; input.press("attack")
			go(2.0, func(): t[0] += F * 1000.0; return a.count > had if flies else worth > 0.0)
			if flies: t[0] -= F * 1000.0                                      # it left within that very frame
			var most := 0.0 if flies else 250.0 if fam in HEAVY else 150.0; var gaps := []; var last := [a.count, 0.0]
			go(7.0, func() -> bool:
				last[1] += F
				if a.count > last[0]: last[0] = a.count; gaps.append(snappedf(last[1], 0.001)); last[1] = 0.0
				return false)
			if gaps.size() < 2: gaps = [0.0, 9.0, 0.0]
			gaps = gaps.slice(1); var steady := rate(12.0, Callable()); input.release("attack"); go(1.5); var line := "%.0f ms, held: one every %.2f to %.2f s, %.0f damage a second" % [t[0], gaps.min(), gaps.max(), steady]
			ok("%s: %s" % [cls, fam], t[0] <= most + 0.5 and gaps.max() - gaps.min() < 0.05 + (0.25 if cls == "knight" else 0.0) * gaps.min(), line)
	_finger(); _things()
func full_(a: RefCounted) -> bool:                               # the thumb that always pulls to the end
	if not input.attack: input.press("attack")
	elif a.drawn >= 1.0: input.release("attack")
	return false
var _n := 0
func taps_(every: float) -> bool:
	_n += 1; var k := _n % roundi(every / F)
	if k == 0: input.press("attack")
	elif k == 4: input.release("attack")
	return false
func _bow(fam: String, a: RefCounted) -> void:
	var w: Dictionary = play.me.kit.weapon; var said := [0]; var t := [0.0]; var shot := [""]; var n: int = a.count
	var hear := func(k, _s): said[0] += int(k == "full")
	play.feel.connect(hear)
	var fired := func() -> void: for s in play.shots.list: shot[0] = s.kind
	play.shots.clear(); input.press("attack"); go(F); var first: float = a.drawn; go(2.0, func(): t[0] += F; return a.drawn >= 1.0); t[0] = (t[0]) * 1000.0
	ok("%s: the string moves in the frame of the press, full after %.0f ms" % [fam, t[0]], first > 0.0 and absf(t[0] - w.pull * 1000.0) < 20.0, "%.2f in the first frame" % first)
	go(3.0); ok("%s: held it stays full, nothing flies, said once" % fam, a.drawn == 1.0 and a.count == n and said[0] == 1 and a.gauge() == 1.0, "said %d" % said[0]); ok("%s: a little slower only then" % fam, a.speed() >= 0.85 and a.speed() < 1.0)
	input.turn(Vector2(0.02, 0.0)); go(F); ok("%s: one looks around with it" % fam, a.drawn == 1.0 and a.count == n)
	input.release("attack"); play.shots.clear(); shot[0] = ""; t[0] = 0.0; go(1.0, func(): t[0] += F * 1000.0; return a.count > n); t[0] -= F * 1000.0; fired.call(); ok("%s: %.0f ms from letting go to the arrow, a great one" % [fam, t[0]], t[0] < 1.0 and shot[0] == "pierce" and a.drawn == 0.0, shot[0])
	go(1.0); n = a.count; play.shots.clear(); input.press("attack"); input.release("attack"); t[0] = 0.0; go(1.0, func(): t[0] += F * 1000.0; return a.count > n); fired.call(); ok("%s: a tap within one frame shoots, %.0f ms" % [fam, t[0] - F * 1000.0], t[0] - F * 1000.0 < 1.0 and shot[0] == "arrow", shot[0])
	go(1.0); n = a.count; input.press("attack"); go(0.07); input.release("attack"); go(F); ok("%s: a tap of 70 ms shoots when it lets go" % fam, a.count == n + 1)
	go(0.12); input.press("attack"); go(0.05); input.release("attack"); go(F); var soon: bool = a.count == n + 2; go(w.every + 0.1); ok("%s: a tap a little too early is remembered" % fam, not soon and a.count == n + 2)
	go(1.0); var one := worth; input.press("attack"); go(0.05); input.release("attack"); go(0.6); one = worth - one; go(1.0); var half := worth; input.press("attack"); go(w.pull * 0.6); input.release("attack"); go(0.6); half = worth - half; go(1.0); var all := worth; full_(a); go(w.pull + 0.1); input.release("attack"); go(0.6); all = worth - all
	ok("%s: tap %.0f, more than half %.0f, full %.0f" % [fam, one, half, all], one < half and half < all and all / one > w.full * 0.8 and one < w.dmg * 1.35)
	go(1.0); for how: String in ["dodge", "skill1", "skill2"]:
		play.me.arts.cool = {"skill1": 0.0, "skill2": 0.0}; play.me._dodges = 1.0; n = a.count; input.press("attack"); go(w.pull + 0.1); tap(how); var low := [1.0]; go(1.6 + w.pull, func(): low[0] = minf(low[0], a.drawn); return false)
		ok("%s: %s while drawn: the string eases, no arrow, and it goes on by itself" % [fam, how], a.count == n and low[0] < 0.4 and a.drawn == 1.0, "down to %.2f" % low[0]); input.release("attack"); go(1.0)
	n = a.count; input.press("attack"); go(w.pull + 0.1); input.clear(); go(0.3); ok("%s: a finger lost to a pause: the string is slack and nothing flies" % fam, a.drawn == 0.0 and a.count == n); go(1.0)
	n = a.count; input.press("attack"); go(w.pull + 0.1); a.stop(); input.clear(); ok("%s: dead: slack at once" % fam, a.drawn == 0.0); go(0.5); ok("%s: and nothing flies afterwards" % fam, a.count == n)
	n = a.count; _n = 0; var quick := rate(24.0, taps_.bind(0.3 if w.every <= 0.3 else w.every)); var often: float = (a.count - n) / 24.0; input.release("attack"); go(1.5); n = a.count; var pulled := rate(24.0, full_.bind(a)); var rare: float = (a.count - n) / 24.0; input.release("attack"); go(1.5)
	ok("ranger: %s: taps %.0f a second (one every %.2f s), full pulls %.0f (one every %.2f s): %+.0f %%" % [fam, quick, 1.0 / often, pulled, 1.0 / rare, (pulled / quick - 1.0) * 100.0], pulled / quick > 1.07 and pulled / quick < 1.23); play.feel.disconnect(hear)
class Thumb extends Input_:                                     # a real finger on the glass, on a button that lies at 400, 150
	func _at(p: Vector2) -> Vector2: return p
	func _art() -> Vector2: return Vector2(422, 195)
	func place(n: String) -> Vector2: return Vector2(400, 150) if n == "attack" else Vector2(-99, -99)
	func radius(_n: String) -> float: return 27.0
	func pull() -> String: return ""
func _finger() -> void:
	play.me.become("ranger"); play.cls = "ranger"; m = foe("slime", -2.0); home = play.me.p; far = 5.0; var a: RefCounted = play.me.arts; var h := Thumb.new(); h.on = true; h._down = input._down; h._once = input._once; go(1.0)
	var touch := func(down: bool, lost := false): var e := InputEventScreenTouch.new(); e.index = 1; e.position = Vector2(402, 152); e.pressed = down; e.canceled = lost; h._input(e)
	var n: int = a.count; var yaw: float = play.me.yaw; touch.call(true); go(F); var at_once: bool = a.drawn > 0.0
	for i in 30: var d := InputEventScreenDrag.new(); d.index = 1; d.position = Vector2(402 - i * 2, 152); h._input(d); input.turn(h.take_look()); go(F)
	ok("a thumb on the button, dragged: he turns and the string goes on back", at_once and a.drawn == 1.0 and absf(angle_difference(play.me.yaw, yaw)) > 0.15 and a.count == n, "turned %.2f, drawn %.2f" % [angle_difference(yaw, play.me.yaw), a.drawn])
	touch.call(false); go(F); ok("lifted far from the button: the arrow leaves", a.count == n + 1 and a.drawn == 0.0); play.me.yaw = yaw; go(1.0)
	n = a.count; touch.call(true); go(0.6); touch.call(false, true); input.cuts += h.cuts; go(0.4); ok("a touch the phone takes away: slack, and nothing flies", a.count == n and a.drawn == 0.0 and h.cuts == 1); var e := InputEventScreenTouch.new(); e.index = 7; h.calls = true; h.wheel = {"from": Vector2.ZERO, "at": Vector2.ZERO, "t": 0.0, "thumb": true}; h._fingers[7] = ["wheel"]; h._input(e); ok("the hand to call the others still lets go", h.wheel.is_empty()); h.free()
func _things() -> void:                                          # what changes the string
	for id in ["", "cheapstring", "onearrow", "quiver"]:
		play.me.become("ranger"); play.cls = "ranger"; m = foe("slime", -2.0); home = play.me.p; far = 5.0; var a: RefCounted = play.me.arts; if id != "": play.me.take(id)
		go(1.0); var t := [0.0]; if id == "quiver": a.gift = 3
		input.press("attack"); go(2.0, func(): t[0] += F * 1000.0; return a.drawn >= 1.0); input.release("attack"); go(F); var big: int = a.fulls; go(1.5); input.press("attack"); go(5.0); ok("%s: held it waits" % id, a.drawn == 1.0); input.release("attack"); go(1.5)
		var n: int = a.count; var pulled := rate(24.0, full_.bind(a)); var c: int = a.count - n; input.release("attack"); go(1.5); _n = 0; var quick := rate(24.0, taps_.bind(0.3)); input.release("attack"); go(1.5)
		ok("%s: full after %.0f ms, one every %.2f s, %.0f a second; taps %.0f" % [id if id != "" else "nothing", t[0], 24.0 / maxf(c, 1), pulled, quick], big == 1 and c > 10 and (t[0] < 90.0) == (id in ["cheapstring", "quiver"]))
	var a2: RefCounted = play.me.arts; a2.gift = 3; for i in 3: input.press("attack"); go(0.12); input.release("attack"); go(0.6)
	ok("three taps use what a kill gave", a2.gift == 0)
	for id in ["cheapstring", "onearrow"]:
		play.me.become("ranger"); play.me.take("w:crossbow:-:0"); play.me.take(id); var a: RefCounted = play.me.arts; go(1.0); var n: int = a.count; input.press("attack"); go(6.0); input.release("attack"); ok("crossbow, %s: goes on shooting" % id, a.count - n >= 4, "%d in 6 s" % (a.count - n)); go(1.5)
