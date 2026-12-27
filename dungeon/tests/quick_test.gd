extends "res://tests/knight_test.gd"
## Nobody waits for a blow: tools/gd.sh 58 -s tests/quick_test.gd      ms from the press to what it does for all weapons (plain at most 150, heavy 250, what flies: the same frame), how even they go on when held, what a second of it is worth; the ranger's great arrow. Prints OK or FAIL for each.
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
			m = foe("slime", -2.0); home = play.me.p; far = 2.0 if Items.WEAPONS[fam].has("reach") else 5.0; m.enter("idle"); play.me.take("w:%s:-:0" % fam); var a: RefCounted = play.me.arts; var bow: bool = Items.WEAPONS[fam].has("rest"); go(1.6)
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
			if bow:
				var full := func() -> bool:
					if a.great(): tap("attack")
					return false
				line += ", with a breath each %.0f" % rate(12.0, full); input.release("attack"); go(1.0)
			ok("%s: %s" % [cls, fam], t[0] <= most + 0.5 and gaps.max() - gaps.min() < 0.05 + (0.25 if cls == "knight" else 0.0) * gaps.min(), line)
	_ranger()
func _ranger() -> void:
	play.me.become("ranger"); play.cls = "ranger"; m = foe("slime", -2.0); home = play.me.p; far = 5.0; var a: RefCounted = play.me.arts; var pierce := [0, 0]; var said := [0]; play.feel.connect(func(k, _s): said[0] += int(k == "full"))
	var fly := func() -> bool: pierce[0] += play.shots.list.filter(func(s): return s.kind == "pierce").size(); return pierce[0] > 0
	go(1.2); tap("attack"); go(0.1, fly); ok("the first arrow after a breath is a great one", pierce[0] == 1)
	go(0.5); pierce[0] = 0; tap("attack"); go(0.1, fly); ok("too early it is a plain one", pierce[0] == 0); said[0] = 0; go(0.8); ok("nothing is said before the breath is over", said[0] == 0 and a.gauge() < 1.0); go(0.15); ok("after 0.9 s it says so, once, and shows it", said[0] == 1 and a.gauge() == 1.0); go(1.0); ok("and only once", said[0] == 1)
	var n: int = a.count; input.press("attack"); go(0.1); input.release("attack"); go(0.1); tap("attack"); go(0.3); ok("a tap that comes a little early still shoots", a.count == n + 2, "%d" % (a.count - n))
	a.gift = 3; n = 0; input.press("attack"); go(1.0); input.release("attack"); ok("what a kill gave is used in the rain", a.gift == 0)
	for id in ["cheapstring", "onearrow"]:
		play.me.become("ranger"); a = play.me.arts; play.me.take(id); go(1.0); n = a.count; input.press("attack"); go(4.0); input.release("attack"); ok("%s goes on shooting" % id, a.count - n >= 5, "%d in 4 s" % (a.count - n)); go(1.5)
