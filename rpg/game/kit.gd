extends RefCounted
## What one hero carries and what it does to his numbers. Lives on his own machine only.
##   wear(id) puts a weapon or a piece of armour on and gives back the id taken off ("" = nothing); weapon the dictionary of game/gear.gd weapon(), worn {helm chest hands feet: id or ""}, sets() {set: how many}
##   With the rules (me.rules) the bag is there: dress(weapon, worn) puts here what is in the hand and on the body, and what stars and gift do comes on top (rules.kit()).
##   take(id) lose(id) has(id) n(id)   s(stat) = sum of all "add" of that stat   vs(monster, far) = damage factor of all conditions   tell(when, ...) runs the "on" lines
const Items := preload("res://game/items.gd")
const T := preload("res://game/table.gd")
const Gear := preload("res://game/gear.gd")
const Powers := preload("res://game/powers.gd")
var me: Node                                                   # game/player.gd
var cls := "knight"
var ids: Array[String] = []
var weapon: Dictionary
var worn := {"helm": "", "chest": "", "hands": "", "feet": ""}
var pow: RefCounted                                            # game/powers.gd: what the things worn do at the moment of a blow
var changes := 0                                               # counts what others must see
var gold := 0
var next := 0.0                                                # more for the next blow
var quick := [0.0, 0.0]                                        # s left, how much
var _scar := 0.0                                                # what a shrine took of one's life, for good
var _add := {}
var _vs := {}
var _on := {}                                                  # when -> [line, ...]
var _has := {}                                                  # what one carries and what the stars do, for has()

func _init(me_: Node, cls_: String) -> void: me = me_; cls = cls_; pow = Powers.new(self); weapon = Items.weapon("w:%s:-:0" % Items.FIRST[cls]); _count()
func has(id: String) -> bool: return _has.has(id)
func n(id: String) -> int: return ids.count(id)
func s(stat: String) -> float: return _add.get(stat, 0.0) + (_scar if stat == "life" else 0.0)
func full(id: String) -> bool: return n(id) >= int(Items.ALL.get(id, {}).get("stack", 1))
func skills() -> Array: return ids.filter(func(i): return Items.ALL[i].has("slot"))

func take(id: String) -> void:
	if Gear.is_gear(id): wear(id); return
	elif Items.ALL.has(id) and not full(id): ids.append(id)
	_count()
func wear(id: String) -> String:
	var old: String
	if id.begins_with("w:"): old = weapon.id; weapon = Gear.weapon(id)
	else: var p: Dictionary = Gear.piece(id); old = worn[p.slot]; worn[p.slot] = p.id
	changes += 1; _count(); return old
func dress(w: Dictionary, on_: Dictionary) -> bool:              # what the rules say is in the hand and on the body. Is it another weapon?
	var other: bool = w.id != weapon.id or w.get("t", 0) != weapon.get("t", 0); weapon = w; var was := worn.duplicate()
	for s in worn: worn[s] = on_.get(s, "")
	if other or was != worn: changes += 1
	_count(); return other
func sets() -> Dictionary:
	var o := {}
	for k in worn: if worn[k] != "": var s: String = Gear.piece(worn[k]).set; o[s] = o.get(s, 0) + 1
	return o
func lose(id: String) -> void: ids.erase(id); _count()

func _count() -> void:
	_add.clear(); _vs.clear(); _on.clear(); _has.clear(); var stars: Dictionary = me.rules.kit() if me.rules else {}
	for id in ids: _has[id] = true; _line(Items.ALL[id])
	for id in stars.get("has", []): if not _has.has(id): _has[id] = true; _line(Items.ALL.get(id, {}))
	if stars: _line({"add": stars.add, "vs": stars.vs}); for when in stars.on: for l in stars.on[when]: _line({"on": {when: l}})
	for k in weapon.get("traits", []): _line(Gear.TRAITS[k])
	_add["crit"] = _add.get("crit", 0.0) + weapon.get("crit", 0.0)
	for k in worn: if worn[k] != "": var p: Dictionary = Gear.piece(worn[k]); _line(p); _add["hide"] = _add.get("hide", 0.0) + p.hide
	var all := sets()
	for k in all: if all[k] >= 2: var x: Dictionary = Gear.SETS[k]; _line({"add": x.get("add2", {}), "vs": x.get("vs2", {}), "on": x.get("on2", {})})
	pow.refresh(all); for k in stars.get("pow", []): pow.has[k] = true
	if weapon.has("unaware"): _vs["unaware"] = _vs.get("unaware", 0.0) + weapon.unaware

func _line(i: Dictionary) -> void:                              # {add vs on} of an item, a trait, a piece, a set
	for k in i.get("add", {}): _add[k] = _add.get(k, 0.0) + i.add[k]
	for k in i.get("vs", {}): _vs[k] = _vs.get(k, 0.0) + i.vs[k]
	for k in i.get("on", {}):
		if not _on.has(k): _on[k] = []
		_on[k].append(i.on[k])

func haste() -> float: return 1.0 + s("haste") + (float(me.flasks.coat.get("haste", 0.0)) if me.rules else 0.0) + (quick[1] if quick[0] > 0.0 else 0.0) + pow.haste()
func cool() -> float: return maxf(0.45, 1.0 - s("cool"))
func area() -> float: return 1.0 + s("area")

func power(src: String) -> float:                               # of a blow, before one knows whom it meets
	var x: float = 1.0 + s("dmg") + s(src) + pow.power(src)
	if has("wallet"): x += minf(gold, 40) * 0.01
	if has("choir"): x += 0.1 * (1 + me.play.friends_near(me.p, 9.0))
	if has("lastbreath") and me.life < me.most * 0.26: x *= 2.0
	return x

func vs(m: Node, far: float) -> float:
	var x: float = 1.0 + pow.vs(m)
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
			"low": yes = m.hp < m.most * 0.35
			"big": yes = m.rule != "" or m.k.r > 0.7
			"near": yes = far < 3.4
			"alone": yes = not me.play.monsters.values().any(func(o): return o != m and o.hp > 0.0 and o.p.distance_to(m.p) < 6.0)
			"far": x += _vs[k] * clampf((far - 4.0) / 9.0, 0.0, 1.0); continue
		if yes: x += _vs[k]
	if has("homework"): x += 0.12 * (int(m.on(1)) + int(m.on(2)) + int(m.on(4)) + int(m.on(8)) + int(m.on(16)) + int(m.state == "stun"))
	return x

func bits() -> int:                                             # what chance adds to one hit
	var b: int = pow.bits(); var often := clampf(weapon.get("every", 0.4) / 0.4, 0.3, 1.0)      # what hits eight times a second is no luckier for it
	for l in _on.get("hit", []): if l.has("bits") and randf() < l.bits[0] * often: b |= l.bits[1]
	return b

func tell(when: String) -> void:
	if when == "enter": me.came_in()
	pow.told(when)
	if when == "kill" and me.play._kills: var m: Variant = me.play.monsters.get(me.play._kills.keys()[-1]); if m != null: pow.kill(m)      # play.killed has just written down whom
	for l in _on.get(when, []):
		if when == "hit" and l.has("bits"): continue                # those are asked before the blow
		for what in l:
			var x: Variant = l[what]
			match what:
				"heal": if when == "kill": pow.mend(x)
				else: me.heal(x)
				"guard": me.guard = maxf(me.guard, minf(me.guard + x, 40.0))
				"next": next = maxf(next, x)
				"nova": me.area(me.p, x[0], x[1], x[2], "item", "nova")
				"cool": for slot in (["skill1", "skill2"] if x[0] == "both" else [x[0]]): me.sooner(slot, x[1] * (clampf(weapon.get("every", 0.4) / 0.4, 0.3, 1.5) if when == "hit" else 1.0))
				"quick": if quick[0] <= 0.0 or x[1] >= quick[1]: quick = x.duplicate()
				"gold": earn(x)
var _bits := 0.0                                                # a purse may hold less than one
func earn(g: float) -> void: _bits += g * (1.0 + (s("gold") if g > 0 else 0.0)); var w := floori(_bits + 0.001); _bits -= w; gold = maxi(0, gold + w)
func tick(dt: float) -> void: pow.tick(dt); quick[0] = maxf(0.0, quick[0] - dt)

## For somebody whose machine had to begin again, and for tests
func pack() -> Array: return [cls, ids.duplicate(), weapon.id, gold, worn.duplicate()]
