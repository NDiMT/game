extends RefCounted
## What is drunk, dipped into and thrown, carried out (what each one is: rules/things.json, how many there are: rules). play.me.flasks; nothing here without the rules.
##   drink(id) dip(id) hurl(id) -> bool: false = there is none, or it would do nothing now
const Craft := preload("res://rules/craft.gd")
const T := preload("res://game/table.gd")
const BITS := {"FIRE": T.FIRE, "FROST": T.FROST, "HEAVY": T.HEAVY, "STUN": T.STUN, "HOLD": T.HOLD, "ROT": T.ROT, "SPARK": T.STUN}
var _me: WeakRef
var _due := []                                                 # [s, effects]
var _flow := []                                                # [life a second, s left]
var coat := {}                                                 # what the weapon was dipped in: {bits steal haste n}
var _back := {}                                                # where he was, for Second Thoughts
func _init(me: Node) -> void: _me = weakref(me)
func _m() -> Node: return _me.get_ref()
func _none(id: String) -> bool: var r: RefCounted = _m().rules; return r == null or r.count(id) < 1 or not _m().alive()
func drink(id: String) -> bool:
	var me := _m(); if _none(id): return false
	if Craft.thing(id).get("oil", false): return dip(id)
	var e: Dictionary = Craft.thing(id).get("now", {})
	if e.has("life") and me.life >= me.most - 1.0 or e.has("magic") and me.rules.bars.now.magic >= me.rules.bars.most.magic - 1.0 or e.has("stamina") and me.rules.bars.tireless > 2.0: return false      # nobody pours it away
	var l: Array = Craft.drink(me.rules, id); if l.is_empty(): return false
	_due.append_array(l.map(func(x: Array) -> Array: return x.duplicate())); me.do("drink"); me.play.feel.emit("drink", 1.0); return true
func dip(id: String) -> bool:
	if _none(id): return false
	var d := Craft.dip(_m().rules, id); if d.is_empty(): return false
	coat = d; coat.b = BITS.get(str(d.get("bits", "")), 0); _m().hands.act("switch"); _m().play.feel.emit("drink", 0.7); return true
func hurl(id: String) -> bool:
	var me := _m(); if _none(id): return false
	var o := Craft.throw(me.rules, id); if o.is_empty(): return false
	me.arts.shoot({"kind": "knife", "speed": 13.0, "range": 16.0, "drop": 9.0, "dmg": 0.0, "src": "item", "end": func(p: Vector3, _m2: Node) -> void: _breaks(o, p)}); return true
func _breaks(o: Dictionary, p: Vector3) -> void:
	var me := _m(); if me == null: return
	var play: Node = me.play; var f: float = play.solid.floor_at(p); var q := Vector3(p.x, f if f > -4.0 and f < 50.0 else p.y, p.z); play.flash("burst", q, q, o.get("r", 2.0) * 0.6, true)
	if o.has("lure") or o.has("hook"):
		for m: Node in play.monsters.values():
			if m.hp <= 0.0 or m.p.distance_to(q) > o.get("lure", o.get("r", 2.0)): continue
			if o.has("hook") and m.aware(): m.give_up()
			elif o.has("lure"): m.go_and_look(q, o.s)
	elif o.has("cast"): play.cast(str(o.cast), q, o.r, o.s, "", 4.0, 0)
	else: me.area(q, o.r, o.get("dmg", 5), BITS.get(str(o.get("bits", "")), 0), "item", "burst")
func tick(dt: float) -> void:
	var me := _m(); if not me.alive(): _due.clear(); _flow.clear(); return
	for d: Array in _due.duplicate(): d[0] -= dt; if d[0] <= 0.0: _due.erase(d); _does(d[1])
	for f: Array in _flow.duplicate(): f[1] -= dt; me.heal(f[0] * dt, true); if f[1] <= 0.0: _flow.erase(f)
	if _back: _back.t -= dt; if _back.t <= 0.0: var b := _back; _back = {}; if b.here == me.play.get("here"): me.place(b.p, b.yaw); me.life = maxf(me.life, b.life); me.play.look.flash = 0.6
func _does(e: Dictionary) -> void:
	var me := _m(); var r: RefCounted = me.rules; var now: Dictionary = e.get("now", {}); var s: float = maxf(0.4, e.get("over", 0.4))
	if now.has("life"): _flow.append([now.life * me.most / s, s])
	for b: String in ["stamina", "magic"]: if now.has(b): r.bars.now[b] = minf(r.bars.most[b], r.bars.now[b] + now[b] * r.bars.most[b])
	var f: Dictionary = e.get("for", {})
	if f.has("tireless"): r.bars.tireless = maxf(r.bars.tireless, f.tireless)
	if f.has("unseen"): me.unseen = maxf(me.unseen, f.unseen)
	if f.has("again"): _back = {"t": f.again, "p": me.p, "yaw": me.yaw, "life": me.life, "here": me.play.get("here")}
func on_blow() -> Dictionary:                                    # what the coat adds to one plain blow
	if coat.is_empty(): return {}
	var c := coat; c.n -= 1; if c.n <= 0: coat = {}
	return c
