extends RefCounted
## The rules that only one machine runs: phases of a room, waves, doors, who carries whom, claimed blows. Everybody else sees the results in world().
## Phases: "calm" nobody has noticed the party | "fight" | "clear" the doors can be chosen | "go" a door is open, the party walks in | "shut" it falls to | "over" | "won"
const Table := preload("res://game/table.gd")
const Room := preload("res://world/room.gd")
const Run := preload("res://game/run.gd")
const Pack := preload("res://net/pack.gd")
const Packs := preload("res://game/packs.gd")
const Foes := preload("res://rules/foes.gd")
const LONGEST := 24.0                                          # s until the next wave comes even if the last one still stands

var play: Node
var phase := "clear"
var since := 0.0                                               # s in the phase
var door := 0                                                  # chosen, or leaned towards while counting
var count := 0.0                                               # s left until it opens, 0 = nobody counts
var waves := []
var carried := {}                                              # skull id -> [carrier id, s]
var smashed := []
var second := {}                                               # floors on which the one who is alone has come back already
var fresh := {}                                                # hero -> s: where he was, for noticing
var waves_sprung := false
var _alone := 0.0
var _next := 1
var _hold := 0.0
var _wave_t := 0.0
var _up := []
var _up_at := -1
var _spiked := {}
var _views := {}                                               # hero -> where he looks, a little calmer than he does
var _crowd_t := 0.0
var dug := 0                                                   # how often somebody had to be fetched out of a hole, for tests
var place_t := 0.0                                              # s in this place, whatever the phase was
var _called := {}                                              # packs that have called already, or came because they were called
var _calls := []                                               # [s, pack, place, how far it is heard]
var _quiet_t := 0.0                                            # s in which nobody is awake
var _den_t := 0.0
var _said := 0                                                 # messages, so that sleepers take turns on the line
var _feet := {}                                                # hero -> [where he was, s]
var _heard_t := 0.0
var _fallen := []                                              # who will get up again: [s, kind, place, yaw]
var rng := RandomNumberGenerator.new()

func _init(play_: Node) -> void: play = play_

func set_phase(s: String) -> void: phase = s; since = 0.0; play.phase_is(s)

func enter() -> void:                                          # the party has just come into play.spec
	var spec: Dictionary = play.spec; carried.clear(); smashed.clear(); _spiked.clear(); count = 0.0; door = 0; _up_at = -1; _wave_t = 0.0; _views.clear(); _fallen.clear()
	waves = _all_waves(); waves_sprung = false; place_t = 0.0; _called.clear(); _calls.clear(); _feet.clear(); _quiet_t = 0.0; play.events.host_enter()
	rng.seed = hash([spec.seed, "wave"]); _next = spec.step * 1000 + 1
	if play.den: _next += Packs.LATER; _populate(); set_phase("calm"); return
	if waves.is_empty(): set_phase("clear"); return
	spawn(waves.pop_front(), true); set_phase("calm")
func _more(w: Dictionary) -> Dictionary:                         # a wave for as many as are here
	var more: float = Table.CROWD + 0.38 * (_players() - 1) + 0.2 * play.spec.floor; var o := {}
	for kind in w: o[kind] = maxi(1, roundi(w[kind] * more)) if kind != "it" and not String(kind).contains(":") else 1
	return o
func _all_waves() -> Array:                                      # what would be too many at once comes in two halves
	var o := []; var most := Table.AT_ONCE + 2 * _players()
	for w in play.spec.waves:
		var m: Dictionary = _more(w); var n := 0; for k in m: n += m[k]
		if n <= most or m.has("it"): o.append(m); continue
		var a := {}; var b := {}
		for k in m: var h: int = ceili(m[k] / 2.0); a[k] = h; if m[k] > h: b[k] = m[k] - h
		o.append(a); o.append(b)
	return o
func _players() -> int: return maxi(1, play.link.seats.size())

func take_over(w: Array) -> void:                              # the old host is gone; w is the last thing he said
	phase = Pack.text(w[2]); since = Pack.num(w[3]); door = Pack.whole(w[4]); count = 0.0; smashed = Pack.list(w[8]).duplicate(); _wave_t = 0.0; _up_at = -1
	waves = _all_waves(); waves = waves.slice(maxi(0, waves.size() - Pack.whole(w[9])))
	waves_sprung = true; place_t = 0.0; _called.clear(); _calls.clear(); _feet.clear(); _quiet_t = 0.0
	rng.randomize(); _next = maxi(play.spec.step * 1000 + (Packs.LATER if play.den else 0), (play.monsters.keys() + play._dead.keys()).reduce(func(a, b): return maxi(a, b), 0)) + 30
	carried.clear(); _fallen.clear(); _views.clear()
	for m in play.monsters.values(): m.blow = {}; m.doomed = false; m.bearer = m.on(Table.ON.key); m.enter("idle" if (m.aware() if play.den else phase != "calm") else "sleep"); if m.has_method("resume"): m.resume()

## What everybody has to know: [seed, path, phase, s in it, door, s left, carried, monsters, smashed, waves to come, encounter and friend (game/events/events.gd)]
func world() -> Array:
	var c := {}; _said += 1
	for s in carried: c[s] = carried[s][0]
	return [play.seed_, play.path, phase, since, door, count, c, play.monsters.values().filter(func(m): return m.hp > 0.0).map(_line), smashed, waves.size(), play.events.state()]
func _line(m: Node) -> Variant:                                 # who sleeps on as he was is only his number seven times out of eight: the others keep what they heard last (play._sync)
	var a: Array = m.pack(); var same: int = hash([a[2], a[3], a[4], a[5], a[6], a[8], a[9]])
	if same != m.told_: m.told_ = same; m.told_at = play.now()
	return m.id if play.den and play.now() - m.told_at > 1200 and (_said + m.id) % 8 else a

## Those on their feet, as this machine sees them: [{id, p, yaw, bits (player.gd)}]. A cardboard double counts as one of them.
func heroes() -> Array:
	if _up_at == play.ticks: return _up
	_up_at = play.ticks; _up = []
	if play.me.alive(): _up.append({"id": play.link.me, "p": play.me.p, "yaw": play.me.yaw, "bits": play.me.bits()})
	for h in play.others.values():
		if h.alive(): _up.append({"id": h.id, "p": h.p, "yaw": h.yaw, "bits": h.bits})
	for z in play.zones.list.values(): if z.kind == "decoy": _up.append({"id": z.id, "p": z.p, "yaw": 0.0, "bits": 2})
	_up.append_array(play.events.up()); return _up
func _real(l: Array) -> Array: return l.filter(func(h): return not h.id.contains("."))

func tick(dt: float) -> void:
	since += dt; _wave_t += dt; _crowd(dt)
	for m in play.monsters.values(): if m.hp > 0.0: m.host_tick(dt)
	_spikes(); _lost(dt); _again(dt); play.events.host_tick(dt)
	_carry(dt); place_t += dt
	var up := _real(heroes())
	match "den" if play.den and phase in ["calm", "fight"] else phase:
		"den": _den(dt)
		"calm", "fight":
			var alive := _fallen.size()
			for m in play.monsters.values(): alive += 1 if m.hp > 0.0 and m.kind != "grave" else 0
			if phase == "fight" and since > Table.TOO_LONG: waves.clear()
			if phase == "fight" and not waves.is_empty() and ((alive <= 1 and _wave_t > 1.2) or (_wave_t > LONGEST and alive <= 2 + _players())): spawn(waves.pop_front(), false); _wave_t = 0.0; play.link.tell("wave", [])
			elif alive == 0 and waves.is_empty() and _wave_t > 0.4: cleared()
			elif phase == "calm" and alive == 0: _wave_t = 1.0; set_phase("fight")
		"clear": _doors(dt, up)
		"go":
			var inside := 0
			for h in up: inside += 1 if Room.passage_at(play.room, h.p.x, h.p.z) == door and Room.to_door(Room.door(play.room, door), h.p).z > 0.5 else 0
			_hold = _hold + dt if inside > 0 else 0.0
			if inside > 0 and (inside == up.size() or _hold > 7.0): set_phase("shut")
			elif since > 30.0: set_phase("clear")                              # nobody went: the door may be chosen again
		"shut":
			if since > 0.45 and play.ready_for(door): play.go_on(door)
	var late: Array = play.others.values().filter(func(o): return o.mode == 2 and play.link.seats.has(o.id)).map(func(o): return o.id)
	if play.me.waiting: late.append(play.link.me)
	_alone = _alone + dt if up.is_empty() and phase not in ["over", "won"] and not late.is_empty() else 0.0
	if play.den and phase == "calm" and not late.is_empty() and not up.is_empty(): for id in late: play.link.tell("enter", [id])      # nobody fights: a good moment to climb down
	if _alone > 1.5: _alone = 0.0; for id in late: play.link.tell("enter", [id])       # nobody is left on his feet: whoever only watched comes in now
	elif up.is_empty() and late.is_empty() and phase not in ["over", "won"] and play.link.seats.size() > 0 and play.everybody_fell():
		if play.link.seats.size() == 1 and not second.has(play.spec.floor):
			if play.me.lying > 2.2: second[play.spec.floor] = true; play.link.tell("grow", [play.link.me, 0.5, play.me.p]); _breath()
		elif play.me.lying > 1.2 or not play.me.skull: set_phase("over")

const FORGOTTEN := 13.0                                         # s without a blow given or taken
func _lost(dt: float) -> void:                                  # no fight hangs on one that sits where nobody gets at it: it digs itself in and comes up elsewhere
	if phase != "fight": return
	for m in play.monsters.values():
		if play.den and m.lost_t > 0.5: continue                              # it goes home by itself
		if m.hp <= 0.0 or not m.aware() or m.k.speed <= 0.0 or m.kind == "it" or not m.blow.is_empty(): m.idle_for = 0.0; continue
		m.idle_for += dt * (4.0 if Room.passage_at(play.room, m.p.x, m.p.z) >= 0 else 1.0)
		if m.idle_for > 1.0 and heroes().any(func(h): return h.p.distance_to(m.p) < 9.0 and absf(h.p.y - m.p.y) < 1.2 and play.solid.sees(h.p + Vector3.UP * 1.5, m.middle())): m.idle_for = 1.0      # one can get at it
		if m.idle_for > FORGOTTEN:
			var l := places().filter(func(q): return heroes().all(func(h): return h.p.distance_to(q) > 4.0) and heroes().any(func(h): return play.nav.reach(q, h.p)))
			m.idle_for = 0.0; if l.is_empty(): continue
			l.sort_custom(func(a, b): return _away(a) < _away(b)); m.p = l[0]; m.v = Vector3.ZERO; m.enter("rise"); dug += 1; m.fear.clear()

# ------------------------------------------------------------------ a large place: packs with habits (game/packs.gd)
func _populate() -> void:
	var who: Array = Packs.fill(play.den, play.spec, _players()); var first := _next - Packs.LATER; var far: Vector3 = Vector3.INF
	var d0: Dictionary = play.room.doors[0]; var way_in := Vector3(d0.x, d0.y, d0.z); var taken := []
	if play.den.key: far = play.den.key[0]
	for i in who.size():
		var home: Dictionary = play.den.packs[i]
		for j in who[i].size():
			var s: PackedStringArray = who[i][j].split(":"); var r: float = Table.MONSTERS[s[0]].r * (1.15 if s.size() > 1 else 1.0); var p := _stand(home, j, r, taken); taken.append([p, r])
			var yaw := rng.randf() * TAU
			if home.habit in ["feed", "pray"] and p.distance_to(home.at) > 0.3: yaw = atan2(p.x - home.at.x, p.z - home.at.z)      # round what they eat, or before whom they kneel
			elif home.habit == "guard": yaw = atan2(p.x - way_in.x, p.z - way_in.z) + rng.randf_range(-0.7, 0.7)
			_next = first + i * Packs.EACH + j; _new(s[0], p, yaw, s[1] if s.size() > 1 else "", 2.2 if s.size() > 1 else 1.0).enter("sleep")
	_next = first + Packs.LATER
	for p in play.den.roots: var q := _stand({"at": p, "habit": "root"}, 0, 0.7, taken); taken.append([q, 0.7]); _new("grave", q, rng.randf() * TAU, "", 0.8).enter("idle")
	if play.den.task == "key":                                         # the strongest one near the place of the key, else the one farthest in
		var best: Node = null; var bd := -INF
		for m in play.monsters.values():
			var d: float = m.most * 0.02 - (m.p.distance_to(far) if far != Vector3.INF else -m.p.distance_to(way_in) * 0.7) - (9.0 if m.k.has("fly") else 0.0)
			if m.kind not in ["bats", "slimelet", "imp"] and d > bd: bd = d; best = m
		if best == null: best = play.monsters.values()[-1]
		best.bearer = true; best.most = roundf(best.most * (2.4 if best.rule == "" and best.kind != "clerk" else 1.1)); best.hp = best.most
func _stand(home: Dictionary, j: int, r: float, taken: Array) -> Vector3:      # room for one more of a pack
	var at: Vector3 = home.at; at.y = play.solid.floor_at(at); var best: Vector3 = play.solid.resolve(at, r); var turn := rng.randf() * TAU
	var d0: Dictionary = play.room.doors[0]; var door_ := Vector3(d0.x, d0.y, d0.z)                    # nobody lives in the way in
	for k in 40:
		var far := 0.0 if k == 0 and (j == 0 or home.habit == "root") else 1.2 + r + 0.09 * k
		if home.habit == "feed" and k == 0: far = 1.1 + r
		var a := turn + j * 2.4 + k * 0.9; var p := at + Vector3(cos(a), 0, sin(a)) * far; p.y = play.solid.floor_at(p)
		if absf(p.y - at.y) < 0.6 and play.solid.fits(p, r + (0.1 if k < 25 else 0.0)) and taken.all(func(t): return t[0].distance_to(p) > t[1] + r + 0.25) and (far < 0.5 or play.nav.clear(at, p, 0.3)) and p.distance_to(door_) > 8.0: return p
	return best

func awake() -> int: return play.monsters.values().reduce(func(n, m): return n + int(m.hp > 0.0 and m.kind != "grave" and (m.aware() or m.wake_in >= 0.0)), 0)
func full(more := 1) -> bool: return awake() + more > Table.AWAKE + 3 * (_players() - 1)      # so many at once and not more
func mates(m: Node) -> Array: return [m] if m.pack_ < 0 else play.monsters.values().filter(func(o): return o.hp > 0.0 and o.pack_ == m.pack_)

func _den(dt: float) -> void:
	var up := 0; var left := _fallen.size(); var roots := 0; var key := false
	for m in play.monsters.values():
		if m.hp <= 0.0: continue
		if m.kind == "grave": roots += 1; continue
		left += 1; up += int(m.aware() or m.wake_in >= 0.0); key = key or m.bearer
	var task: String = play.den.task
	if left == 0 and roots == 0 or task == "roots" and roots == 0 or task == "key" and not key:
		if not _over: _over = true; _wave_t = 0.0
		if _wave_t > 0.5:
			if left > 0: play.link.tell("say", ["The rest fall over"])
			cleared(); _over = false
		return
	_over = false; _quiet_t = 0.0 if up > 0 else _quiet_t + dt
	if up > 0 and phase == "calm": set_phase("fight")
	elif phase == "fight" and _quiet_t > 1.2: set_phase("calm")
	for c in _calls.duplicate():
		c[0] -= dt
		if c[0] <= 0.0: _calls.erase(c); _answer(c[1], c[2], c[3])
	_den_t -= dt
	if _den_t > 0.0: return
	_den_t = 0.2; _steps(); _losing(0.2)
	if place_t > Table.HUNT and fmod(place_t, 6.0) < 0.2 and not heroes().is_empty(): _answer(-1, heroes()[0].p, 999.0)      # it takes too long: now they come
func _losing(dt: float) -> void:                                 # who has not seen anybody for a while goes home
	for m in play.monsters.values():
		if m.hp <= 0.0 or not m.aware() or m.kind == "grave" or not m.blow.is_empty() or m.state in ["rise", "stun", "open"]: continue
		var near := heroes().any(func(h): var d: float = h.p.distance_to(m.p); return not h.bits & 1 and (d < 7.0 or d < maxf(15.0, m.k.sight * 1.8) and play.solid.sees(m.middle(), h.p + Vector3.UP * 1.4)))
		m.lost_t = 0.0 if near else m.lost_t + dt * (2.0 if m.p.distance_to(m.home) > 26.0 else 1.0)
		if m.lost_t > (5.0 if place_t < Table.HUNT else 60.0) and _fallen.is_empty(): m.give_up()
func _steps() -> void:                                           # whoever runs is heard
	_heard_t += 0.2
	for h in _real(heroes()):
		var was: Array = _feet.get(h.id, [h.p, 0.0]); var v: float = Vector2(h.p.x - was[0].x, h.p.z - was[0].z).length() / 0.2; var s: float = clampf(was[1] + (0.2 if v > 6.2 and v < 11.0 else -0.2), 0.0, 0.8)
		if s >= 0.6: noise(h.p, 7.0, 0.16)
		_feet[h.id] = [h.p, s]
## A noise at p, heard r metres far, more behind each other's back than through sleep: near ones wake, others lift their heads towards it. k: how much it matters
func noise(p: Vector3, r: float, k := 1.0) -> void:
	if play.den.is_empty() or phase not in ["calm", "fight"]: return
	for m in play.monsters.values():
		if m.hp <= 0.0 or m.aware() or m.wake_in >= 0.0: continue
		var far: float = m.p.distance_to(p) / Table.EARS.get(m.kind, 1.0) / (0.75 if m.habit == "sleep" else 1.0)
		if far < r: m.hears(p, (1.0 - far / r) * k)
func _answer(from: int, p: Vector3, r: float) -> void:             # the nearest pack that hears the call comes, and calls nobody itself
	if from >= 0 and not play.monsters.values().any(func(m): return m.hp > 0.0 and m.pack_ == from and m.aware()): return      # they were quick with the one who called
	var best: Node = null; var bd := r
	for m in play.monsters.values():
		if m.hp <= 0.0 or m.aware() or m.wake_in >= 0.0 or m.pack_ < 0 or m.lies() or (_called.has(m.pack_) and r < 900.0): continue
		var d: float = m.p.distance_to(p) / Table.EARS.get(m.kind, 1.0)
		if d < bd: bd = d; best = m
	if best == null or full(mates(best).size()): return
	_called[best.pack_] = true; wake(best); for m in mates(best): m.lost_t = -8.0      # they know where to
var _over := false

# ------------------------------------------------------------------ a crowd that can be read
## Who has "crowd" in its line takes turns: per hero two come close and strike, the others stand before him in an arc, 3 to 5 m off, far enough from each other. slot = where.
const RING := 3.7                                               # m from the hero to the skin of those who wait
func _crowd(dt: float) -> void:
	_crowd_t -= dt
	if _crowd_t > 0.0: return
	_crowd_t = 0.2; var by := {}
	for h in heroes(): _views[h.id] = lerp_angle(_views.get(h.id, h.yaw), h.yaw, 0.35); by[h.id] = []
	for m in play.monsters.values():
		if m.hp <= 0.0 or not m.aware() or not m.k.get("crowd", false): continue
		m.turn_t += 0.2
		if by.has(m.target): by[m.target].append(m)
		else: m.turn = false; m.slot = Vector3.INF
	for h in heroes():
		var l: Array = by[h.id]
		if l.is_empty(): continue
		for m in l: if m.turn and m.turn_t > 8.0 and m.blow.is_empty(): m.turn = false; m.turn_t = 0.0      # it does not get there: another one
		while l.filter(func(m): return m.turn).size() < Table.TURNS:
			var best: Node = null; var bd := INF
			for m in l:
				if m.turn or m.state in ["stun", "open", "rise"]: continue
				var d: float = h.p.distance_to(m.p) - m.turn_t * 1.2 + (0.0 if sees_it(h.id, m) else 3.0) + (2.0 if m.rest > 0.5 else 0.0)
				if d < bd: bd = d; best = m
			if best == null: break
			best.turn = true; best.turn_t = 0.0; best.slot = Vector3.INF
		_arc(h, l.filter(func(m): return not m.turn))
func _arc(h: Dictionary, l: Array) -> void:
	var view: float = _views[h.id]; var kept := []; var lost := []
	for m in l:                                                       # whoever stands well stays
		var off := _off(h.p, view, m.slot) if m.slot != Vector3.INF else 9.0; var far: float = h.p.distance_to(m.slot) - m.k.r if m.slot != Vector3.INF else 0.0
		if off < 0.85 and far > 2.7 and far < 5.6 and _room_for(m, m.slot, h, kept): kept.append(m)
		else: lost.append(m)
	lost.sort_custom(func(a, b): return _turned(h.p, view, a.p) < _turned(h.p, view, b.p))
	for i in lost.size():
		var m: Node = lost[i]; m.slot = Vector3.INF; var want := (float(i) + 0.5) / lost.size() * 1.5 - 0.75
		for far in [RING, RING + 1.5, RING - 0.8]:
			for more in [0.0, 0.25, -0.25, 0.5, -0.5, 0.8, -0.8]:
				var a := view + clampf(want + more, -0.85, 0.85); var q: Vector3 = h.p + Vector3(-sin(a), 0, -cos(a)) * (far + m.k.r); q.y = play.solid.floor_at(q)
				if _room_for(m, q, h, kept): m.slot = q; break
			if m.slot != Vector3.INF: break
		if m.slot != Vector3.INF: kept.append(m)
func _room_for(m: Node, q: Vector3, h: Dictionary, kept: Array) -> bool:
	return absf(q.y - h.p.y) < 1.4 and kept.all(func(o): return o.slot.distance_to(q) > m.k.r + o.k.r + 0.45) and play.solid.fits(q, m.k.r * 0.8 + 0.15) and play.solid.sees(h.p + Vector3.UP * 1.5, q + Vector3.UP)
func _turned(p: Vector3, yaw: float, q: Vector3) -> float: return wrapf(atan2(p.x - q.x, p.z - q.z) - yaw, -PI, PI)
func _off(p: Vector3, yaw: float, q: Vector3) -> float: return absf(_turned(p, yaw, q))
## A little further round the hero, for those who cannot stand still
func beside(m: Node, h: Dictionary, turn: float) -> Vector3:
	var d: Vector3 = (m.slot - h.p).rotated(Vector3.UP, turn); var q: Vector3 = h.p + d; q.y = play.solid.floor_at(q)
	return q if _off(h.p, _views.get(h.id, h.yaw), q) < 0.85 and absf(q.y - m.slot.y) < 0.5 and play.solid.fits(q, m.k.r + 0.1) and play.monsters.values().all(func(o): return o == m or o.hp <= 0.0 or o.p.distance_to(q) > m.k.r + o.k.r + 0.3) else m.slot
## Does this hero have it before his eyes?
func sees_it(id: String, m: Node) -> bool:
	for h in heroes(): if h.id == id: return id.contains(".") or (_off(h.p, h.yaw, m.p) < 0.82 and play.solid.sees(h.p + Vector3.UP * 1.5, m.middle()))
	return true

## A dead soldier who is not done yet
func comes_back(m: Node) -> void: if not _over: _fallen.append([Table.UP_AGAIN, m.kind, m.p, m.yaw, m.rule, m.foe().duplicate() if play.me.rules else {}, m.entry, m.level])
func _again(dt: float) -> void:
	for f in _fallen.duplicate():
		f[0] -= dt
		if f[0] > 0.0: continue
		_fallen.erase(f)
		if phase == "fight" or play.den and phase == "calm":
			var m := _new(f[1], f[2], f[3], "", 0.5); m.again = true; m._foe = f[5]; m.entry = f[6]
			if f[7] != m.level: m.most = roundf(m.most * Foes.grown(f[7]) / Foes.grown(m.level)); m.hp = m.most; m.level = f[7]      # as strong as the pack it belonged to
			m.enter("rise"); m.rest = 0.8

func _breath() -> void:                                         # whoever comes back alone gets a moment
	for m in play.monsters.values(): if m.hp > 0.0: m.struck(0.0, (m.p - play.me.p).normalized() * 3.0, "", Table.HEAVY | Table.STUN | Table.LONG)

func cleared() -> void:
	for m in play.monsters.values():
		if m.hp <= 0.0: continue
		if play.den: m.hp = 0.0; m.gone = true; play.link.tell("dead", [m.id, "", false])      # what held them up is gone
		else: m.hp = 0.0; died(m, "")
	_fallen.clear(); _calls.clear(); play.link.tell("clear", [waves_sprung])
	for id in play.link.seats: play.link.tell("grow", [id, 0.4, null])       # those who stand ignore it
	if play.spec.step >= Run.ROOMS * Run.FLOORS: set_phase("won")
	else: set_phase("clear")

func _doors(dt: float, up: Array) -> void:                       # the party chooses by walking up
	if up.is_empty(): return
	var at := {}
	for h in up:
		for d in play.room.doors:
			if d.id == 0: continue
			var q := Room.to_door(d, h.p)
			if absf(q.x) < 1.7 and q.z > -2.4 and q.z < 0.8 and absf(q.y) < 1.0: at[d.id] = at.get(d.id, 0) + 1
	var best := 0
	for id in at: if best == 0 or at[id] > at[best]: best = id
	if best == 0: count = 0.0; door = 0; return
	if best != door: door = best; count = 0.0
	if at[best] == up.size(): count = minf(count, 0.6) if count > 0.0 else 0.6
	elif at[best] * 2 >= up.size(): count = count if count > 0.0 else 6.0
	else: count = 0.0; return
	count -= dt
	if count <= 0.0 and not play.unstuck(): count = 0.05; return
	if count <= 0.0: count = 0.0; _hold = 0.0; set_phase("go")

func _spikes() -> void:
	if phase not in ["calm", "fight"]: return
	for t in play.room.things:
		if t.kind != "spikes": continue
		if play.spike(t) < 1.0: _spiked.erase(t.id); continue
		if _spiked.has(t.id): continue
		_spiked[t.id] = true
		for m in play.monsters.values():
			if m.hp > 0.0 and not m.k.has("fly") and m.aware() and absf(m.p.x - t.x) < 0.8 and absf(m.p.z - t.z) < 0.8 and absf(m.p.y - t.y) < 0.6: m.struck(30.0, Vector3.ZERO, "")

# ------------------------------------------------------------------ monsters
func places() -> Array:                                         # where one can stand, spread over the room: first those the shape likes
	var o: Array = play.room.liked.map(func(a): return Vector3(a[0], a[1], a[2]))
	var doors: Array = play.room.doors.map(func(d): return Vector3(d.x, d.y, d.z))
	for tries in 400:
		if o.size() >= 24: break
		var i: Rect2 = play.room.inner; var p := Vector3(rng.randf_range(i.position.x + 1, i.end.x - 1), 0, rng.randf_range(i.position.y + 1, i.end.y - 1)); p.y = play.solid.floor_at(p)
		if absf(p.y) < 20.0 and play.solid.fits(p, 0.8) and doors.all(func(d): return d.distance_to(p) > 5.0) and o.all(func(q): return q.distance_to(p) > 1.6) and play.nav.reach(p, Vector3(doors[0].x, doors[0].y, doors[0].z)): o.append(p)
	return o

func spawn(w: Dictionary, quiet: bool) -> void:
	var l := places(); var n := 0; var d0: Dictionary = play.room.doors[0]
	if not quiet: l.sort_custom(func(a, b): return _away(a) > _away(b))
	for what in w:
		var s := String(what).split(":"); var kind := s[0]                    # "hound:armoured" is an elite
		for i in w[what]:
			var p: Vector3 = l[n % l.size()] + Vector3(n / l.size() * 0.4, 0, 0); n += 1
			if kind == "it" and play.room.has("boss"): p = Vector3(play.room.boss[0], play.room.boss[1], play.room.boss[2]); n -= 1
			var yaw := rng.randf() * TAU
			if quiet: yaw = atan2(p.x - d0.x, p.z - d0.z) + PI + rng.randf_range(-1.9, 1.9)      # most have their back to the way in
			_new(kind, p, yaw, s[1] if s.size() > 1 else "", 4.4 if s.size() > 1 else 1.0).enter("sleep" if quiet else "rise")
func _new(kind: String, p: Vector3, yaw: float, rule: String, more: float) -> Node:
	var m: Node = play.add_monster(_next, kind, p, yaw, rule); _next += 1
	if play.me.rules: m.most = roundf(Foes.life(kind, m.level) * more * m.share())      # by the level of the place; an elite's "more" comes from who puts it there
	else: m.most = roundf(m.k.hp * more * Table.tougher(_players(), play.spec.at, play.spec.floor) * (1.0 if play.den.is_empty() else Table.ROAM))
	m.hp = m.most
	return m
func born(kind: String, p: Vector3, from: Node, share := 1.0) -> Node:      # out of another one, at once
	if phase == "clear": return null
	var q: Vector3 = play.solid.move(from.p, Vector3(p.x - from.p.x, 0, p.z - from.p.z), 0.3); q.y = play.solid.floor_at(q)      # never through a wall
	if absf(q.y) > 20.0: q = from.p
	var m := _new(kind, q, from.yaw, "", share); m.enter("rise"); m.t = 0.35; return m
func _away(p: Vector3) -> float:
	var d := 99.0
	for h in heroes(): d = minf(d, h.p.distance_to(p))
	var seen := heroes().any(func(h): return _off(h.p, h.yaw, p) < 0.8)
	return (d if d < 12.0 else 12.0 - d * 0.1) + (3.0 if seen else 0.0)      # far enough, not at the other end, and rather before one's eyes than behind one's back

func noticed(m: Node) -> Dictionary:                             # whom does it see or hear? {p, far, sly} or {}
	var o := {}; var bd := INF; var sight: float = m.k.sight * (Table.EYES.get(m.habit, 1.0) if m.habit != "" else 1.0)
	for h in heroes():
		if h.bits & 1 or Room.passage_at(play.room, h.p.x, h.p.z) >= 0: continue
		var d: Vector3 = h.p - m.p; var far := d.length()
		if far < bd and (far < 1.6 or (far < sight and d.normalized().dot(m.forward()) > 0.45 and play.solid.sees(m.p + Vector3.UP * m.k.h * 0.8, h.p + Vector3.UP * 1.4))): bd = far; o = {"p": h.p, "far": far, "sly": h.bits & 4 > 0}
	return o

func wake(first: Node) -> void:                                 # it goes round: whoever is far away hears it a little later
	if play.den:                                                     # only its own pack, and once it calls for the next
		if phase == "calm": set_phase("fight")
		if first.aware(): return
		play.link.tell("wake", [first.id]); var n := 0
		for m in mates(first): if not m.aware() and m.wake_in < 0.0: m.wake_in = 0.05 if m == first else 0.3 + 0.35 * n + m.p.distance_to(first.p) * 0.05; n += 1
		if first.pack_ >= 0 and not _called.has(first.pack_): _called[first.pack_] = true; _calls.append([2.4, first.pack_, first.p, Table.CALLS.get(first.kind, 8.0)])
		return
	if phase == "calm": set_phase("fight"); _wave_t = 0.0; play.link.tell("wake", [first.id])
	for m in play.monsters.values():
		if not m.aware() and m.wake_in < 0.0: m.wake_in = 0.05 if m == first else 0.25 + m.p.distance_to(first.p) * 0.07

func turn_for(m: Node) -> bool:                                  # they do not all strike at once: two on one hero, and one more than there are heroes
	if m.kind in ["it", "clerk", "grave"]: return true
	var n := 0; var on := 0
	for o in play.monsters.values():
		if o != m and o.hp > 0.0 and o.kind != "grave" and not o.blow.is_empty() and play.now() < o.blow.at + o.blow.dur * 1000.0: n += 1; on += int(o.target == m.target)
	return on < Table.TURNS and n < _real(heroes()).size() + 1

func died(m: Node, by: String, unseen := false) -> void:
	if m.gone: return
	m.gone = true
	if play.den:
		for o in play.monsters.values(): if not m.hushed and o != m and o.hp > 0.0 and not o.aware() and not o.lies() and o.wake_in < 0.0 and o.p.distance_to(m.p) < (6.0 if o.pack_ == m.pack_ else 3.5) and (o.habit != "sleep" or not unseen) and play.solid.sees(o.middle(), m.middle()): wake(o); break
		if m.bearer: play.link.tell("say", ["That was the one"])
	elif unseen and phase == "calm":                                    # nobody has seen it: the room sleeps on
		for o in play.monsters.values():
			if o != m and o.hp > 0.0 and not o.aware() and o.p.distance_to(m.p) < 4.5 and play.solid.sees(o.middle(), m.middle()): wake(o); break
	elif phase == "calm": wake(m)
	if m.burn > 0.0:                                                  # fire looks for the next one
		for o in play.monsters.values(): if o != m and o.hp > 0.0 and o.p.distance_to(m.p) < 3.2: o.struck(4.0, Vector3.ZERO, m.burn_by, Table.FIRE); break
	for id in m.bag: play.link.tell("gold", [id, ceili(m.bag[id] * 1.5)])
	play.link.tell("dead", [m.id, by, m.on(Table.ON.ice) or m.ice > 0.0]); m.died_here()
	if m.rule == "splitting": for i in 2: born(m.kind, m.p + Vector3(cos(m.yaw + PI * i), 0, sin(m.yaw + PI * i)) * 0.9, m, 0.9)
func root_gone() -> void: for m in play.monsters.values(): if m.kind == "it": m.root_gone()
func chest() -> void:                                           # somebody has opened it, and it was not alone
	if phase != "clear" or not play.spec.has("ambush") or waves_sprung: return
	waves_sprung = true; spawn(_more(play.spec.ambush), false); _wave_t = 0.0; set_phase("fight"); play.link.tell("wake", [0])
func vanish(m: Node) -> void: m.hp = 0.0; m.gone = true; play.link.tell("dead", [m.id, "", false, true])

# ------------------------------------------------------------------ what the others claim
func heard(from: String, what: String, a: Array) -> void:
	match what:
		"hits":                                                          # [[monster, damage, push x, push z, bits, heat of its fire], ...]
			for h in a:
				h = Pack.list(h, 6)
				if h.is_empty(): continue
				var m: Variant = play.monsters.get(Pack.whole(h[0]))
				if m == null: continue
				if from == play.link.me: m.settled(Pack.num(h[1]))
				if play.den and _heard_t > 0.25: _heard_t = 0.0; noise(m.p, 8.0, 0.3)
				if m.hp <= 0.0: continue
				if m.kind == "grave": for o in play.monsters.values(): if o.kind == "it": o.root_hit(from, Pack.num(h[1]))
				m.struck(clampf(Pack.num(h[1]), 0.0, 1500.0), Vector3(Pack.num(h[2]), 0, Pack.num(h[3])).limit_length(2.0), from, Pack.whole(h[4]), clampf(Pack.num(h[5], 1.0), 0.0, 4.0))
		"chest": chest()
		"steal":
			var m: Variant = play.monsters.get(Pack.whole(Pack.at(a, 0))); var g := clampi(Pack.whole(Pack.at(a, 1)), 0, 99)
			if m != null and m.hp > 0.0:
				m.bag[from] = m.bag.get(from, 0) + g
				if m.rule == "thieving": m.hp = minf(m.most, m.hp + m.most * 0.08)
		"grab":
			var s := Pack.text(Pack.at(a, 0), 40)
			if not carried.has(s) and play.carries(from) == "" and play.link.seats.has(s) and s != from: carried[s] = [from, 0.0]
		"drop":
			for s in carried.keys(): if carried[s][0] == from: carried.erase(s)

func _carry(dt: float) -> void:
	for s in carried.keys():
		var c: Array = carried[s]; var on := false; var p := Vector3.ZERO; var quick := false
		for h in heroes(): if h.id == c[0]: on = true; p = h.p; quick = h.bits & 32 > 0
		if not on or not play.link.seats.has(s) or not play.is_skull(s): carried.erase(s); continue
		c[1] += dt * (2.0 if quick else 1.0)
		if c[1] >= Table.CARRY: carried.erase(s); play.link.tell("grow", [s, 0.7 if quick else 0.4, p])
