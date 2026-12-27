extends RefCounted
## A player for tests, with a human's limits: sees the monsters as they were a quarter of a second ago, turns at a human's speed, aims a little beside, misses dodges.
## bot=walk in the address or tools/sim.gd. opts: skill 0.6..1.4 (1 = average), pick "random" | "good" | "id+id+..." (cards it wants), green true = a beginner on a touch screen: late, aims badly, never dodges or steps aside, loot false = leaves lying what falls and buys nothing
## way, a knight only: "" now and then blocks, parries, bashes | "plain" never touches the shield | "good" parries half of what comes and bashes after it, holds nothing up | "turtle" only holds the shield, lets go whenever that is a bash, never swings, never dodges | "tap" the same, but raises it again and again | "mash" tap with the sword's button held all the time | "neck" turtle who dodges out of blows (for the card brace) | "pulse" fights, dodges and leaps as always, but raises the shield in an even rhythm instead of looking | "burst" the same, but raises it only when all five are lit
const Table := preload("res://game/table.gd")
const Room := preload("res://world/room.gd")
const Items := preload("res://game/items.gd")
var play: Node
var skill := 1.0
var pick := "random"
var green := false
var loot := true
var way := ""
var late := 0.25                                               # s between seeing and doing
var _past := []                                                # [clock, {id: [p, state, t, wind, what, yaw, to]}]
var _seen := {}
var _t := 0.0
var _half := false
var _dt := 0.0
var _err := Vector2.ZERO
var _idle := 0.0                                               # s in which nobody lost anything: a tomb may stand between
var _all := 0.0
var _wait := 0.0                                               # s until it has read the cards
var _stuck := 0.0
var _last := Vector3.ZERO
var _side := 1.0
var _side_t := 0.0
var _judged := {}                                              # attack -> will it react?
var _hold := 0.0                                               # s the shield stays up
var _target := 0
var _door_t := 0.0
var _room := -1
var _look := 0.0
var _go := 0
var rng := RandomNumberGenerator.new()

func _init(p: Node, o := {}) -> void:
	play = p; skill = o.get("skill", 1.0); pick = o.get("pick", "random"); green = o.get("green", false); way = o.get("way", ""); loot = o.get("loot", true); late = 0.25 / clampf(skill, 0.7, 1.3); rng.seed = o.get("seed", Time.get_ticks_usec())
	if green: skill = 0.45; late = 0.45

func drive(input: Node, dt: float) -> void:
	_t += dt; _half = not _half; _dt += dt
	if _half and _t > 1.0: return                                  # it thinks 15 times a second
	dt = _dt; _dt = 0.0; input.move = Vector2.ZERO
	if play.room.is_empty(): return
	if play.nav: play.nav.step()
	_remember(); var me: Node = play.me
	if play.step() != _room: _room = play.step(); _look = rng.randf_range(1.0, 3.0); _door_t = 0.0; _judged.clear(); _go = 0
	_err = _err.lerp(Vector2(rng.randfn(), rng.randfn()) * deg_to_rad(16.0 / skill), minf(1.0, dt * 2.5))
	if not play.cards.is_empty() and (play.phase != "fight" or me.waiting): _cards(dt)
	else: _wait = rng.randf_range(2.0, 5.0)                                                    # reads three cards
	if me.waiting: return
	if me.skull or not me.held.is_empty(): _as_skull(input, dt); return
	if _hold > 0.0:
		_hold -= dt
		if _hold <= 0.0 or _let_go(): _hold = 0.0; input.release("skill1")
	var m := _choose(); var fight: bool = play.phase in ["calm", "fight"]
	if fight and way in ["turtle", "tap", "mash", "neck"]: _turtle(input, m, dt); return
	if fight and way in ["pulse", "burst"]: _pulse(input, dt)
	if fight and not green and _avoid(input, dt): return
	if _friend(input, dt): return
	if fight and Room.passage_at(play.room, me.p.x, me.p.z) >= 0: _walk(input, Room.from_door(Room.door(play.room, 0), Vector3(0, 0, -1.6)), 0.4, dt, true, true); return
	if fight and not m.is_empty():
		if play.phase == "calm" and _look > 0.0: _look -= dt; _aim(input, m.p, dt); return
		if play.den and not m.up and (me.p.distance_to(m.p) > 9.0 or not play.solid.sees(me.eye(), m.mid)): input.release("attack"); _walk(input, m.p, 0.3, dt, false, true); return      # a long way through the dark
		_fight(input, m, dt)
	elif fight: input.release("attack")
	else: input.release("attack"); input.release("skill1"); _onwards(input, dt)

func _remember() -> void:
	var s := {}
	for m in play.monsters.values(): if m.hp > 0.0 and not m.doomed: s[m.id] = {"id": m.id, "p": m.p, "mid": m.p + Vector3.UP * (m.up + m.k.h * (0.5 if m.k.h < 2.0 else 0.6)), "state": m.state, "at": m.blow.get("at", 0), "what": m.blow.get("what", ""), "from": m.blow.get("from", m.p), "to": m.blow.get("to", m.p), "r": m.k.r, "kind": m.kind, "vel": m.vel, "yaw": m.yaw, "hp": m.hp, "bag": m.on(Table.ON.bag), "guard": m.guards(), "up": m.aware() and m.kind != "grave", "key": m.on(Table.ON.key) or m.bearer}
	_past.append([_t, s])
	while _past.size() > 1 and _past[1][0] <= _t - late: _past.pop_front()
	_seen = _past[0][1]

# ------------------------------------------------------------------ whom, and how
func _far() -> bool: return play.me.kit.cls in ["ranger", "mage"] or play.me.kit.weapon.has("speed")
func _reach() -> float:
	var w: Dictionary = play.me.kit.weapon
	return w.reach - 0.3 if w.has("reach") else w.beam - 1.0 if w.has("beam") else w.range - 1.0 if w.has("range") else 15.0
func _choose() -> Dictionary:
	var best := {}; var bd := INF; var me: Node = play.me; var task: String = play.den.get("task", ""); var busy: bool = task != "" and _seen.values().any(func(s): return s.up and s.p.distance_to(me.p) < 20.0)
	for s in _seen.values():
		if not play.monsters.has(s.id) or (busy and not s.up and s.p.distance_to(me.p) > 5.0): continue
		if task == "roots" and not busy and s.kind != "grave" or task == "key" and not busy and not s.key: if s.p.distance_to(me.p) > 7.0: continue
		var d: float = s.p.distance_to(me.p) - (2.5 if s.id == _target else 0.0) - (3.0 if s.kind in ["watcher", "imp"] and _far() else 0.0) - (6.0 if s.bag else 0.0)
		if s.kind == "it" and _seen.values().any(func(o): return o.kind == "grave"): d += 30.0 if hash(play.link.me) % 4 != 1 or play.link.seats.size() < 3 else -5.0
		if s.kind == "grave": d -= 4.0
		if absf(s.p.y - me.p.y) > 1.3 and not _far(): d += 3.0
		if d < bd: bd = d; best = s
	_target = best.get("id", 0)
	return best

func _fight(input: Node, m: Dictionary, dt: float) -> void:
	var me: Node = play.me; var d: Vector3 = m.p - me.p; var far := Vector2(d.x, d.z).length(); var reach := _reach(); var sees: bool = play.solid.sees(me.eye(), m.mid)
	var lead: Vector3 = m.mid + m.vel * minf(far / float(me.kit.weapon.get("speed", 60.0)), 0.5) * 0.6
	var by := _aim(input, lead if sees else m.p, dt)
	_side_t -= dt
	if _side_t <= 0.0: _side_t = rng.randf_range(0.7, 2.0); _side = -_side
	if _far():
		var want := 6.5 if me.kit.weapon.get("range", 99.0) > 12.0 and not me.kit.weapon.has("beam") else reach * 0.7
		if m.kind in ["it", "clerk"]: want = maxf(want, 8.0) if reach > 10.0 else want
		if _idle > 5.0: want = 2.5                                        # nothing comes of standing here: closer
		if not sees or far > minf(want + 4.0, reach) or _idle > 5.0 and far > want: _walk(input, m.p, 0.5, dt)
		else:
			var y := -1.0 if far < want - 1.5 else 0.6 if far > want + 1.5 else 0.0
			input.move = Vector2(_side * 0.85, y).limit_length(1.0); _mind_the_edge(input)
	elif far > reach * 0.85 + m.r or not sees: _walk(input, m.p, 0.3, dt)
	else: input.move = Vector2(_side * (0.5 if not m.guard else 0.9), 0.0 if far > 1.4 else -0.4); _mind_the_edge(input)
	var on: bool = sees and by < (0.16 + m.r / maxf(far, 1.0)) and far - m.r < reach + (0.2 if not _far() else 0.0)
	var all: float = _seen.values().reduce(func(a, s): return a + s.hp, 0.0)
	_idle = 0.0 if absf(all - _all) > 0.5 else _idle + dt; _all = all
	_attack(input, on, far, dt); _skills(input, m, far, by, sees)

func _attack(input: Node, on: bool, far: float, dt: float) -> void:
	var k: RefCounted = play.me.kit
	if k.weapon.has("pull"):                                      # pulls for rows, giants, what is far and what comes; quick taps for one who is near or nearly dead
		var a: RefCounted = play.me.arts; _tap_t -= dt; var weak: bool = _seen.get(_target, {"hp": 99.0}).hp < a.dmg() * 1.2; var pulls: bool = a.eager() or _great() and far > 3.0 or far > 8.0 or not on
		if input.held("attack"):
			if on and (a.drawn >= 1.0 or not pulls or weak): input.release("attack"); _tap_t = rng.randf_range(0.05, 0.15)
		elif _tap_t <= 0.0:
			if pulls: input.press("attack")
			else: _tap(input, "attack"); _tap_t = k.weapon.every / k.haste() - 0.02
		return
	if not on: input.release("attack")
	elif not input.held("attack"): input.press("attack")

func _great() -> bool:                                           # one of the big ones, or two in a row
	var me: Node = play.me; var t: Dictionary = _seen.get(_target, {}); if t.is_empty(): return false
	var d: Vector3 = t.p - me.p; d.y = 0.0; var l := d.length(); d /= maxf(l, 0.1)
	return t.kind in ["boulder", "clerk", "it", "grave"] or t.guard or _seen.values().any(func(s): var q: Vector3 = s.p - me.p; q.y = 0.0; return s.id != t.id and q.length() < 16.0 and q.dot(d) > 1.0 and (q - d * q.dot(d)).length() < 0.6)

func _let_go() -> bool:                                          # it would be a bash, and somebody is there who deserves it
	var a: Variant = play.me.arts
	return a.get("up") == true and a.earned() and _near(play.me.p, 3.4) > 0 and (a.won > 0.0 or a.coming() > 0.3)
var _tap_t := 0.0
func _turtle(input: Node, m: Dictionary, dt: float) -> void:       # behind the shield, whatever happens, towards whoever is next
	var a: Variant = play.me.arts; _tap_t -= dt
	var hits: bool = way == "mash" and not m.is_empty() and m.p.distance_to(play.me.p) < 3.4 + m.r
	if not hits: input.release("attack")
	elif not input.held("attack"): input.press("attack")
	if way == "neck" and a.notches < 3 and a.coming() < 0.45: _step(input, Vector3(cos(play.me.yaw), 0, -sin(play.me.yaw)) * _side); _tap(input, "dodge")
	if not input.held("skill1"):
		if _tap_t <= 0.0 and (not way in ["tap", "mash"] or a._dull <= 0.0): input.press("skill1"); _tap_t = 0.34
	elif a.up and a.word()[0] == "LET GO" and _near(play.me.p, 3.6) > 0 or way in ["tap", "mash"] and _tap_t <= 0.0: input.release("skill1"); _tap_t = 0.1 if way == "turtle" else 0.37
	if m.is_empty(): return
	if not m.up and m.p.distance_to(play.me.p) < 5.0 and play.link.is_host() and play.monsters.has(m.id): play.host.wake(play.monsters[m.id])      # he comes to be hit, not to stand beside sleepers
	_aim(input, m.p, dt); if m.p.distance_to(play.me.p) > 1.8 + m.r: _walk(input, m.p, 0.3, dt, false, false)
func _pulse(input: Node, dt: float) -> void:
	_tap_t -= dt; var a: Variant = play.me.arts; if play.me.kit.has("secondsword"): return
	if input.held("skill1") and (a.up and a.earned() or _tap_t <= 0.0): input.release("skill1")
	elif not input.held("skill1") and a.ready("skill1") and a._dull <= 0.0 and (way == "pulse" or a.notches > 4) and _near(play.me.p, 5.0 if way == "pulse" else 3.4) > 0: input.press("skill1"); _tap_t = 0.3
func _near(p: Vector3, r: float) -> int: return _seen.values().filter(func(s): return s.p.distance_to(p) < r).size()
func _tap(input: Node, n: String) -> void: input.press(n); input.release(n)
func _skills(input: Node, m: Dictionary, far: float, by: float, sees: bool) -> void:
	var me: Node = play.me; var a: RefCounted = me.arts
	if rng.randf() > (0.12 if m.guard else 0.06) or not sees or play.phase == "calm": return                                                     # a thumb is not always ready
	var near := _near(me.p, 4.2); var bunch := _near(m.p, 3.2)
	if a.ready("skill1") and _hold <= 0.0:
		match me.kit.cls:
			"knight":
				if me.kit.has("secondsword") and by < 0.3 and far < 3.4: _tap(input, "skill1"); return
				if not me.kit.has("secondsword") and not way in ["plain", "pulse", "burst"] and by < 0.3 and (a.notches > 4 and far < 3.0 or me.kit.has("sixshields") and far < 11.0): input.press("skill1"); _hold = 0.15; return      # all lit: gives them back
			"ranger": if by < 0.4 and far < 11.0 and (bunch > 1 or far < 5.0 or m.kind in ["hound", "it", "clerk", "imp"]): _tap(input, "skill1"); return
			"mage": if near > 1 or (near > 0 and far < 2.8) or (me.kit.has("toss") and bunch > 1 and by < 0.3 and far < 12.0): _tap(input, "skill1"); return
			"cleric": if (me.life < me.most * 0.75 or near > 1 or play.others.values().any(func(o): return o.alive() and o.life < o.most * 0.6 and o.p.distance_to(me.p) < 4.0)): _tap(input, "skill1"); return
	if a.ready("skill2"):
		match me.kit.cls:
			"knight": if far < 8.0 and by < 0.3 and (bunch > 1 or far > 3.0 or m.guard or m.kind in ["watcher", "clerk", "it"]): _tap(input, "skill2")
			"ranger": if by < 0.25 and far < 18.0 and (bunch > 1 or m.hp > 60.0): _tap(input, "skill2")
			"mage": if by < 0.2 and far > 2.5 and far < 18.0 and (bunch > 1 or m.guard or m.hp > 40.0): _tap(input, "skill2")
			"cleric": if _near(me.p, 8.5) > 1 or m.guard and far < 7.0 or m.kind in ["it", "clerk"]: _tap(input, "skill2")

# ------------------------------------------------------------------ not being hit
func _avoid(input: Node, dt: float) -> bool:                      # true: this is all it does now
	var me: Node = play.me; var now_: float = play.now()
	for z in play.zones.list.values():
		if z.kind != "warn" or not play.zones.inside(z, me.p, 0.4) or z.t < late: continue
		var out: Vector3 = me.p - z.p; out.y = 0; out = out.normalized() if out.length() > 0.2 else Vector3(cos(me.yaw), 0, -sin(me.yaw))
		_step(input, out)
		if z.life - z.t < 0.3 and _will("w" + z.id, 0.6): _tap(input, "dodge")
		input.release("attack"); return true
	for w in play.waves:
		if w.done or w.t < 0.0: continue
		var d: float = me.p.distance_to(w.p); var in_: float = (d - 1.4) / w.speed - w.t
		if d < w.far and in_ > 0.0 and in_ < 0.1 and _will("r%d" % w.get_or_add("n", rng.randi()), 0.62): _tap(input, "dodge")
	for s in play.shots.list:
		if not s.foe or s.gone or s.t < late: continue
		var to: Vector3 = me.p + Vector3.UP - s.p; var f: Vector3 = s.v.normalized(); var along := to.dot(f); var off := (to - f * along).length()
		if along > 0.0 and along < 7.0 and off < 1.1:
			if _shield() and _hold <= 0.0 and _will("b%d" % s.node.get_instance_id(), 0.45) and (along < s.speed * 0.21 if way == "good" or _will("p%d" % s.node.get_instance_id(), 0.3) else me.arts.notches > 0): input.press("skill1"); _hold = 0.8; return false
			if not _will("s%d" % s.node.get_instance_id(), 0.8): continue
			var side := Vector3(-f.z, 0, f.x); if side.dot(to) > 0.0: side = -side
			_step(input, -side if not _free(me.p - side * -1.2) else side)
			if along < s.speed * 0.2 and _will("d%d" % s.node.get_instance_id(), 0.5): _tap(input, "dodge")
			return true
	for s in _seen.values():
		if s.state != "wind" or not play.monsters.has(s.id): continue
		var m: Node = play.monsters[s.id]
		if m.blow.is_empty() or m.blow.at != s.at: continue
		var a: Dictionary = m.k.moves[s.what]; var left: float = (s.at - now_) / 1000.0
		if a.reach <= 0.0: continue
		if s.what in ["stomp", "forms", "leap", "swallow"] and s.what != "swallow": continue
		var line: Vector3 = s.to - s.from; line.y = 0; var danger := false; var side := Vector3.ZERO
		if s.what in ["charge", "roll", "dive", "swallow"]:
			var f: Vector3 = line.normalized() if line.length() > 0.3 else Vector3(-sin(s.yaw), 0, -cos(s.yaw)); var to: Vector3 = me.p - s.from; to.y = 0; var along := to.dot(f); var off: Vector3 = to - f * along
			danger = along > -0.5 and along < maxf(line.length(), a.get("far", 0.0)) + 1.5 and off.length() < a.reach + 0.6
			side = off.normalized() if off.length() > 0.15 else Vector3(-f.z, 0, f.x) * _side
		else: danger = s.to.distance_to(me.p) < a.reach + 0.6; side = (me.p - s.from); side.y = 0; side = side.normalized()
		if not danger: continue
		var blind: bool = not play.in_view(s.p, s.r)                 # hears it, does not see it
		var key := "%d:%d" % [s.id, s.at]
		if _shield() and not s.what in ["swallow"] and _hold <= 0.0 and not blind:
			var early: bool = way != "good" and me.arts.notches > 0 and not Table.hard(m) and _will("k" + key, 0.5)
			if left < 0.21 if _will("p" + key, 0.5 if way == "good" else 0.2) else early and left < 0.6: input.press("skill1"); _hold = left + 0.4; _aim(input, s.p, dt); return true      # in the last moment to parry, or only so that it is stopped
		if _hold > 0.0: _aim(input, s.p, dt); return true
		if left < 0.16 and _will(key, 0.45 if blind else 0.68): _step(input, side if _free(me.p + side * 2.0) else -side); _tap(input, "dodge"); return false
		if left < 0.45 and s.what in ["charge", "roll", "swallow", "lunge"] and _will("a" + key, 0.4 if blind else 0.75): _step(input, side if _free(me.p + side * 2.0) else -side); return true
	return false
func _shield() -> bool: return play.me.kit.cls == "knight" and not way in ["plain", "pulse", "burst"] and not play.me.kit.has("secondsword") and play.me.arts.ready("skill1")
func _will(key: String, chance: float) -> bool:                  # decided once for every attack
	if not _judged.has(key): _judged[key] = rng.randf() < 1.0 - (1.0 - chance) / skill
	return _judged[key]
func _free(p: Vector3) -> bool: var f: float = play.solid.floor_at(p); return f > play.me.p.y - 1.5 and play.solid.fits(Vector3(p.x, play.me.p.y, p.z), 0.3)
func _step(input: Node, dir: Vector3) -> void: var s := dir.rotated(Vector3.UP, -play.me.yaw); input.move = Vector2(s.x, -s.z).limit_length(1.0)
func _mind_the_edge(input: Node) -> void:
	var me: Node = play.me; var w: Vector3 = (me.forward() * input.move.y + Vector3(cos(me.yaw), 0, -sin(me.yaw)) * input.move.x).normalized()
	if play.solid.floor_at(me.p + w * 0.9) < me.p.y - 1.5: input.move = -input.move; _side = -_side

# ------------------------------------------------------------------ friends, doors, things
func _as_skull(input: Node, dt: float) -> void:
	var m := _choose(); input.release("attack")
	if m.is_empty(): return
	_aim(input, m.p + Vector3.UP * 0.5, dt); if m.p.distance_to(play.me.p) < 2.2 or not play.me.held.is_empty(): input.press("attack")
func _friend(input: Node, dt: float) -> bool:
	var me: Node = play.me
	if play.carries(play.link.me) != "": return false                 # goes on fighting with him in the arm
	for o in play.others.values():
		if o.mode != 1 or o.where != play.step() or play.carried_by(o.id) != "" or play.phase not in ["calm", "fight"]: continue
		if me.life < me.most * 0.2 or o.p.distance_to(me.p) > 14.0 or _near(o.p, 2.0) > 2: continue
		var closer: bool = play.others.values().any(func(q): return q.id != o.id and q.alive() and q.p.distance_to(o.p) < me.p.distance_to(o.p) - 0.5)
		if closer: continue
		if o.p.distance_to(me.p) < 1.7:
			if rng.randf() < 0.1: _tap(input, "use")
		else: _walk(input, o.p, 1.3, dt); return true
	return false

func _cards(dt: float) -> void:
	_wait -= dt
	if _wait > 0.0: return
	_wait = rng.randf_range(0.8, 1.8); var me: Node = play.me; var l: Array = play.cards.list
	if play.cards.why == "trade":
		var can := range(l.size()).filter(func(i): return l[i].price <= me.kit.gold)
		if me.life < me.most * 0.55: for i in can: if l[i].id == "!heal": play.take(i); return
		can = can.filter(func(i): return l[i].id != "!heal" and l[i].kind != "weapon")
		if can: play.take(can[rng.randi() % can.size()])
		else: play.refuse()
		return
	if play.cards.why == "pray":
		var want := "!pray" if me.life < me.most * 0.5 else "!blood"
		for i in l.size(): if l[i].id == want: play.take(i); return
		play.take(rng.randi() % l.size()); return
	var best := rng.randi() % l.size()
	if pick != "random":
		var wish := pick.split("+"); var bv := -1.0
		for i in l.size():
			var v: float = l[i].rare * 0.5 + rng.randf() * 0.4 + (10.0 if wish.has(l[i].id) else 0.0) + (0.3 if l[i].kind == "item" else 0.0)
			if v > bv: bv = v; best = i
	if l[best].kind == "weapon":                                     # keeps what it has when nothing is better
		for i in l.size(): if l[i].rare > l[best].rare: best = i
		if l[best].rare < me.kit.weapon.rare: play.refuse(); return
	play.take(best)

## What a door is worth to this party now: everybody knows the same, so everybody comes to the same answer
func worth(o: Dictionary) -> float:
	var life: float = play.me.life / play.me.most; var n := 1
	for q in play.others.values(): life += clampf(float(q.life) / q.most, 0.0, 1.0); n += 1
	life /= n; var x: float = {"skill": 3.0, "item": 2.8, "weapon": 1.9, "gold": 1.4, "life": 6.0 * (1.0 - life), "": 0.0, "?": 2.6}[o.pay]
	x += {"shrine": 4.5 * (1.0 - life) + 0.8, "merchant": 4.0 * (1.0 - life) + 1.8, "treasure": 3.5, "forge": 3.0, "encounter": 3.2, "elite": 1.8, "unknown": 0.4}.get(o.kind, 0.0)
	return x - o.risk * (0.25 + 2.4 * (1.0 - life))
func _door() -> int:
	var best := 1; var bv := -INF
	for i in play.offers.size():
		var v := worth(play.offers[i]) + (hash([play.seed_, play.path, i]) % 100) * 0.006
		if v > bv: bv = v; best = i + 1
	return best

func _loot(input: Node, dt: float) -> bool:                      # puts on what is better, if there is time; the rest melts by itself
	if not loot or play.phase != "clear" or _door_t > 24.0: return false
	var d: Dictionary = play.fallen.wish()
	if d.is_empty(): return false
	if Vector2(d.p.x - play.me.p.x, d.p.z - play.me.p.z).length() > 1.1: _walk(input, d.p, 0.7, dt); return true
	_aim(input, d.p + Vector3.UP * 0.4, dt)
	if play.usable() == "loot" and rng.randf() < 0.2: _tap(input, "use")
	return true
func _onwards(input: Node, dt: float) -> void:
	var me: Node = play.me; _door_t += dt
	if play.room.doors.size() < 2: return
	if Room.passage_at(play.room, me.p.x, me.p.z) == 0: _walk(input, Room.from_door(Room.door(play.room, 0), Vector3(0, 0, -2.8)), 0.3, dt, true); return
	if play.events.bot(self, input, dt): return
	if _loot(input, dt): return
	if play.phase == "clear" and play.spec.kind in ["merchant", "shrine", "treasure"] and _door_t < 14.0:
		for t in play.room.things:
			if t.kind in ["stall", "shrine", "chest"] and not play.used.has(t.id):
				if Vector2(t.x - me.p.x, t.z - me.p.z).length() < 2.2:
					if rng.randf() < 0.1: _tap(input, "use")
				else: _walk(input, Vector3(t.x, t.y, t.z), 1.9, dt)
				return
	if play.phase == "clear" and (not play.cards.is_empty() or not play.due.is_empty()) and _door_t < 12.0: return      # reads first
	if _go == 0 or _go >= play.room.doors.size(): _go = _door()
	var k: int = play.door if play.door > 0 and (play.phase != "clear" or _door_t > 6.0) else _go
	var d: Dictionary = Room.door(play.room, k)
	if play.phase == "clear": _walk(input, Room.from_door(d, Vector3(0, 0, -1.3)), 0.6, dt)
	elif play.phase in ["go", "shut"]:
		var q := Room.to_door(d, me.p)
		if q.z < -1.2 or absf(q.x) > 0.8 and q.z < 0.3: _walk(input, Room.from_door(d, Vector3(0, 0, -0.7)), 0.15, dt)
		else: _walk(input, Room.from_door(d, Vector3(0, 0, 2.6)), 0.3, dt, true)

func _aim(input: Node, p: Vector3, dt: float) -> float:            # turns towards a place as a hand does; returns how far off it still is
	var me: Node = play.me; var d: Vector3 = p - me.eye(); var flat := Vector2(d.x, d.z).length()
	var yaw: float = wrapf(atan2(-d.x, -d.z) + _err.x - me.yaw, -PI, PI); var pitch: float = clampf(atan2(d.y, maxf(flat, 0.4)), -1.2, 1.2) + _err.y * 0.6 - me.pitch
	var g := minf(9.0 * dt, 0.8); input.turn(Vector2(-clampf(yaw * g, -6.5 * dt, 6.5 * dt), clampf(pitch * g, -4.0 * dt, 4.0 * dt)))      # g: on a slow machine (films) it would swing past
	return absf(wrapf(atan2(-d.x, -d.z) - me.yaw, -PI, PI))
func _walk(input: Node, goal: Vector3, near: float, dt: float, straight := false, look := false) -> void:
	var me: Node = play.me
	if Vector2(goal.x - me.p.x, goal.z - me.p.z).length() < near: return
	var way: Vector3 = goal if straight else play.nav.toward(me.p, goal)
	var s: Vector3 = way - me.p; s.y = 0; _step(input, s.normalized())
	if look or _seen.is_empty() or play.phase not in ["calm", "fight"]: _aim(input, me.eye() + s, dt)
	_stuck = _stuck + dt if me.p.distance_to(_last) < 1.2 * dt else maxf(0.0, _stuck - dt * 2.0)
	if _stuck > 0.6: input.move = Vector2(_side, 0.4); if _stuck > 1.1: _stuck = 0.0; _side = -_side
	_last = me.p
