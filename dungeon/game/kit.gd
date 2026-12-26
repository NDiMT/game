extends RefCounted
## What one hero carries and what it does to his numbers. Lives on his own machine only.
##   take(id) lose(id) has(id) n(id)   s(stat) = sum of all "add" of that stat   vs(monster, far) = damage factor of all conditions   tell(when, ...) runs the "on" lines
const Items := preload("res://game/items.gd")
const T := preload("res://game/table.gd")
var me: Node                                                   # game/player.gd
var cls := "knight"
var ids: Array[String] = []
var weapon: Dictionary
var gold := 0
var next := 0.0                                                # more for the next blow
var quick := [0.0, 0.0]                                        # s left, how much
var _scar := 0.0                                                # what a shrine took of one's life, for good
var _add := {}
var _vs := {}
var _on := {}                                                  # when -> [line, ...]

func _init(me_: Node, cls_: String) -> void: me = me_; cls = cls_; weapon = Items.weapon("w:%s:-:0" % Items.FIRST[cls]); _count()
func has(id: String) -> bool: return ids.has(id)
func n(id: String) -> int: return ids.count(id)
func s(stat: String) -> float: return _add.get(stat, 0.0) + (_scar if stat == "life" else 0.0)
func full(id: String) -> bool: return n(id) >= int(Items.ALL.get(id, {}).get("stack", 1))
func skills() -> Array: return ids.filter(func(i): return Items.ALL[i].has("slot"))

func take(id: String) -> void:
	if id.begins_with("w:"): weapon = Items.weapon(id)
	elif Items.ALL.has(id) and not full(id): ids.append(id)
	_count()
func lose(id: String) -> void: ids.erase(id); _count()

func _count() -> void:
	_add.clear(); _vs.clear(); _on.clear()
	for id in ids:
		var i: Dictionary = Items.ALL[id]
		for k in i.get("add", {}): _add[k] = _add.get(k, 0.0) + i.add[k]
		for k in i.get("vs", {}): _vs[k] = _vs.get(k, 0.0) + i.vs[k]
		for k in i.get("on", {}):
			if not _on.has(k): _on[k] = []
			_on[k].append(i.on[k])
	if weapon.has("unaware"): _vs["unaware"] = _vs.get("unaware", 0.0) + weapon.unaware

func haste() -> float: return 1.0 + s("haste") + (quick[1] if quick[0] > 0.0 else 0.0)
func cool() -> float: return maxf(0.45, 1.0 - s("cool"))
func area() -> float: return 1.0 + s("area")

func power(src: String) -> float:                               # of a blow, before one knows whom it meets
	var x := 1.0 + s("dmg") + s(src)
	if has("wallet"): x += minf(gold, 40) * 0.01
	if has("choir"): x += 0.1 * (1 + me.play.friends_near(me.p, 9.0))
	if has("lastbreath") and me.life < me.most * 0.26: x *= 2.0
	return x

func vs(m: Node, far: float) -> float:
	var x := 1.0
	for k in _vs:
		var yes := false
		match k:
			"stun": yes = m.state in ["stun", "open"] or m.on(T.ON.ice)
			"slow": yes = m.on(T.ON.slow) or m.on(T.ON.ice)
			"held": yes = m.on(T.ON.held)
			"burn": yes = m.on(T.ON.burns)
			"unaware": yes = not m.aware()
			"away": yes = m.aware() and m.forward().dot((me.p - m.p).normalized()) < 0.35
			"full": yes = m.hp >= m.most
			"far": x += _vs[k] * clampf((far - 4.0) / 9.0, 0.0, 1.0); continue
		if yes: x += _vs[k]
	if has("homework"): x += 0.12 * (int(m.on(1)) + int(m.on(2)) + int(m.on(4)) + int(m.on(8)) + int(m.on(16)) + int(m.state == "stun"))
	return x

func bits() -> int:                                             # what chance adds to one hit
	var b := 0
	for l in _on.get("hit", []): if l.has("bits") and randf() < l.bits[0]: b |= l.bits[1]
	return b

func tell(when: String) -> void:
	for l in _on.get(when, []):
		for what in l:
			var x: Variant = l[what]
			match what:
				"heal": me.heal(x)
				"guard": me.guard = maxf(me.guard, minf(me.guard + x, 40.0))
				"next": next = maxf(next, x)
				"nova": me.area(me.p, x[0], x[1], x[2], "item", "nova")
				"cool": for slot in (["skill1", "skill2"] if x[0] == "both" else [x[0]]): me.arts.cool[slot] = maxf(0.0, me.arts.cool[slot] - x[1])
				"quick": quick = x.duplicate()
				"gold": earn(x)
var _bits := 0.0                                                # a purse may hold less than one
func earn(g: float) -> void: _bits += g * (1.0 + (s("gold") if g > 0 else 0.0)); var w := floori(_bits + 0.001); _bits -= w; gold = maxi(0, gold + w)
func tick(dt: float) -> void: quick[0] = maxf(0.0, quick[0] - dt)

## For somebody whose machine had to begin again, and for tests
func pack() -> Array: return [cls, ids.duplicate(), weapon.id, gold]
