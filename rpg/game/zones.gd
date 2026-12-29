extends Node3D
## Places that do something for a while: circles, fires, snares, rains, warnings. Told once ("cast"), then every machine runs them:
## whoever made one hurts the monsters in it, everybody looks after his own hero.
##   add({id, kind, p, r, life, by, stick ("" | hero id | "m<monster>"), num, flags})      flags: 1 thick air, 2 early rising, 4 ends with a blast, 8 pulls, 16 freezes
const Spells := preload("res://art/spells.gd")
const T := preload("res://game/table.gd")
const EVERY := {"circle": 0.5, "fire": 0.45, "frost": 0.5, "volley": 0.2, "trap": 0.05, "snare": 9.9, "light": 1.4, "decoy": 9.9, "smoke": 9.9, "warn": 9.9}
var play: Node
var list := {}
var _n := 0

func new_id() -> String: _n += 1; return "%s.%d" % [play.link.me.right(6), _n]
func add(z: Dictionary) -> void:
	if list.has(z.id): drop(z.id)
	z.t = 0.0; z.tick = 0.0 if z.kind in ["volley", "trap", "fire"] else 0.3; z.mine = z.by == play.link.me; z.last = z.p
	z.node = play.bare.figure() if play.bare else Spells.zone(z.kind, z.r)
	add_child(z.node); z.node.position = z.p; list[z.id] = z
func drop(id: String) -> void:
	if not list.has(id): return
	var z: Dictionary = list[id]; list.erase(id)
	if is_instance_valid(z.node): z.node.gone()
func clear() -> void: for id in list.keys(): drop(id)
func warn(p: Vector3, r: float, s: float) -> String:            # a place where something will fall in s seconds; only on this machine
	var id := new_id(); add({"id": id, "kind": "warn", "p": p, "r": r, "life": s, "by": "", "stick": "", "num": 0.0, "flags": 0}); return id

func tick(dt: float) -> void:
	_now += dt; if _hot.size() > 200: _hot.clear()
	for id in list.keys():
		if not list.has(id): continue
		var z: Dictionary = list[id]; z.t += dt; z.tick -= dt
		if z.stick != "": _follow(z)
		z.node.position = z.p; z.node.age(clampf(z.t / z.life, 0.0, 1.0))
		_for_me(z, dt)
		if z.mine and z.tick <= 0.0: z.tick = EVERY.get(z.kind, 9.9); _tick(z)
		if z.t >= z.life:
			if z.mine: _over(z)
			drop(id)

func _follow(z: Dictionary) -> void:
	if z.stick.begins_with("m"):
		var m: Variant = play.monsters.get(int(z.stick.substr(1)))
		if m != null and m.hp > 0.0: z.p = z.p.move_toward(m.p, 0.15)
	elif z.stick == play.link.me: z.p = play.me.p
	elif play.others.has(z.stick): z.p = play.others[z.stick].p

func inside(z: Dictionary, p: Vector3, more := 0.0) -> bool: return Vector2(p.x - z.p.x, p.z - z.p.z).length() < z.r + more and absf(p.y - z.p.y) < 2.2
func _all(z: Dictionary) -> Array: return play.monsters.values().filter(func(m): return m.hp > 0.0 and not m.doomed and m.state != "rise" and inside(z, m.p, m.k.r * 0.6))

## Two fires of one hand on the same floor burn no hotter than the hotter of them, two smokes heal no more than one: else he dodges in circles and wins
var _hot := {}                                                  # kind and monster -> [zone, num, until]
var _now := 0.0
func _burns(z: Dictionary) -> Array: return _all(z).filter(_hottest.bind(z))
func _hottest(m: Node, z: Dictionary) -> bool:
	var k := "%s%d" % [z.kind, m.id]; var e: Array = _hot.get(k, ["", 0.0, 0.0])
	if e[0] != z.id and _now < e[2] and e[1] >= z.num: return false
	_hot[k] = [z.id, z.num, _now + EVERY[z.kind] + 0.1]; return true
func _best(z: Dictionary, p: Vector3) -> bool: return not list.values().any(func(o): return o.id != z.id and o.kind == z.kind and o.by == z.by and inside(o, p) and (o.num > z.num or o.num == z.num and o.t < z.t))

func _for_me(z: Dictionary, dt: float) -> void:
	var me: Node = play.me
	match z.kind:
		"circle", "smoke":
			if me.alive() and inside(z, me.p) and _best(z, me.p): var got: float = me.heal(z.num * dt * T.DEEP_HEAL[clampi(play.spec.floor, 0, 2)] * ((0.62 if z.kind == "circle" else 0.5) if z.mine else 0.7 if me.life < me.most * 0.6 else 0.28), true); if z.mine and z.kind == "circle" and me.rules: me.rules.healed(got)      # meant for the others, above all for who needs it
			elif me.skull and z.flags & 2 and inside(z, me.p):
				me.rising += dt
				if me.rising > 2.0: me.rising = 0.0; play.link.tell("grow", [play.link.me, 0.45, me.p])

func _of(stance: String) -> float: return me_().stance_of(stance).cast_up()      # what a spell of his is worth now, whatever he holds
func me_() -> Node: return play.me
func _tick(z: Dictionary) -> void:                              # only the maker
	var me: Node = play.me
	match z.kind:
		"circle": for m in _all(z): me.strike(m, 5.5 * _of("cleric"), Vector3.ZERO, T.FIRE | (T.FROST if z.flags & 1 else 0), "circle")
		"fire": for m in _burns(z): me.strike(m, z.num, Vector3.ZERO, T.FIRE, "fireball")
		"frost": for m in _burns(z): me.strike(m, z.num, Vector3.ZERO, T.FROST | (T.FIRE if me.kit.has("allburns") else 0), "ring")
		"volley": for m in _burns(z): me.strike(m, z.num, Vector3.ZERO, (T.FROST if z.flags & 16 else 0), "volley")
		"light":
			if z.t > 0.8: me.stance_of("cleric").flash_light(z.p + Vector3.UP * 1.2, z.p, true)
		"trap":
			var l := _all(z)
			if z.t < 0.1 or l.is_empty(): return
			if z.flags & 8: for m in play.monsters.values(): if m.hp > 0.0 and m.p.distance_to(z.p) < 5.5: me.strike(m, 4.0, (m.p - z.p).normalized() * 1.5, T.PULL | T.HOLD, "snare")
			for m in l: me.strike(m, 10.0, Vector3.ZERO, T.HOLD, "snare")
			play.link.tell("zend", [z.id]); play.cast("snare", z.p, z.r, 3.0, "", 0.0, z.flags)

func _over(z: Dictionary) -> void:
	var me: Node = play.me
	match z.kind:
		"circle": if z.flags & 4: me.area(z.p, z.r + 0.8, 55.0 * _of("cleric"), T.HEAVY, "circle", "nova")
		"snare": if z.flags & 4: me.area(z.p, 3.0, 38.0 * _of("ranger"), T.HEAVY, "snare", "burst")
		"decoy": me.area(z.p, 3.2, 40.0, T.HEAVY, "dodge", "burst")
