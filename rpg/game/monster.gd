extends Node3D
## One monster on every machine. The host thinks for it (think), the others show what the host's snapshots say. What it looks like: art/visuals.gd.
## A blow is an event with a moment: begin("name") tells everybody when it falls; each machine then asks only its own hero whether it hits him,
## at the place and time he sees it. So a dodge that looks right is right.
## Own behaviour: game/monsters/<kind>.gd extends this file and overrides
##   quiet(dt)   what it does while nobody has been noticed        think(dt)   awake (host only; helpers prey turn_to walk_to begin may_strike)
##   told()      the wind-up begins (every machine)                  strikes()   the moment of the blow (every machine, asks only its own hero)
##   sweeps(s)   every frame while the blow lasts (every machine)     landed()    the blow is over (host)
##   takes(from, bits, dmg)  factor for a hit from there, asked by whoever hits        died_here()  host: what is left behind
## With "crowd" in its line it takes turns: come close only while `turn`, else wait_for(prey, dt)
const Table := preload("res://game/table.gd")
const Pack := preload("res://net/pack.gd")
const Visuals := preload("res://art/visuals.gd")
const Packs := preload("res://game/packs.gd")
const Foes := preload("res://rules/foes.gd")
const CALL := {"wind": 1.6, "reach": 0.0, "arc": 0.0, "dmg": 0.0, "dur": 0.2, "after": 0.4, "leap": 0.0}
const RISE := 0.7                                              # s of coming up; nobody hits it, it hits nobody
const RISES := {"it": 3.6, "clerk": 1.5, "grave": 1.3, "boulder": 1.1, "watcher": 1.0, "hollow": 1.1}      # who takes his time, the first time; whoever rises once more is quick about it
const AGAIN := 0.42                                            # so much of that then
const REELS := 256                                             # bit in marks: somebody has parried it
const HURRIES := 128                                           # bit in marks beside those of Table.ON: this rise is a quick one (so that all machines agree)
const SPLIT := 1024                                             # bit in marks: its armour is split, more gets through
const BIG := 1.15                                              # an elite is so much larger, body and picture
const STATES := ["sleep", "idle", "walk", "wind", "strike", "after", "rise", "stun", "pace", "flee", "open", "guard"]      # pace: walks and has noticed nobody; guard: behind its shield. Only append: the number travels

var play: Node
var id := 0
var kind := ""
var rule := ""                                                 # of an elite, see Table.RULES
var k: Dictionary                                              # its line of Table.MONSTERS
var p := Vector3.ZERO
var yaw := 0.0                                                 # 0 looks along -z, as heroes do
var up := 0.0                                                  # m over the floor
var hp := 1.0
var most := 1.0
var state := "idle"
var t := 0.0                                                   # s in the state
var vel := Vector3.ZERO                                        # as seen on this machine, for leading a shot
var visual: Node3D
var blow := {}                                                 # the attack under way, on every machine: {what, at (my clock, ms), from, to, yaw, wind, dur, after, x, done, hit, over}
var marks := 0                                                 # what one sees on it, Table.ON
var doomed := false                                            # my hits have killed it, the host does not know yet
var fire_by_me := 0.0
# host only
var v := Vector3.ZERO                                          # pushes
var target := ""
var rest := 0.0                                                # s until it may strike again
var stay := 0.0                                                # s it is stunned or open
var burn := 0.0
var burn_d := 0.0
var burn_by := ""
var slow := 0.0
var ice := 0.0
var rot := 0.0
var split := 0.0                                               # s its armour is split
var bound := 0.0                                               # s it cannot walk
var cold := 0
var gone := false                                              # its death has been told
var tired := 0.0                                               # s until it can be stunned or frozen again
var suspicious := 0.0                                          # 0..1, at 1 it has seen somebody
var wake_in := -1.0
var bag := {}                                                  # hero id -> gold it has stolen
var fear := {}                                                 # hero id -> threat
var turn := false                                              # of a crowd: it is its turn to come close and strike (host._crowd)
var turn_t := 0.0                                              # s it has had it, or has waited for it
var slot := Vector3.INF                                        # where it waits meanwhile
var _stands := false
# in a large place (game/packs.gd): whom it belongs to and what it does there
var level := 1                                                 # how strong (rules/foes.gd), where the rules count
var entry := {}                                                # its pack in story/places.json
var pack_ := -1
var habit := ""
var home := Vector3.ZERO
var post := 0.0                                                # where it looks at home
var bearer := false                                            # it has the key
var lost_t := 0.0                                              # s since it saw anybody
var told_ := 0                                                 # host._line: what the line was told last, and when
var told_at := 0
var _ear := Vector3.INF
var _ear_t := 0.0
var _eye_t := 0.0
var _there := false                                            # patrol: on the way to the other end
var _pause := 0.0
var _lamp := -1
var _way := Vector3.INF
var _way_t := 0.0
var _burn_t := 0.0
var _call_t := 4.0
var _calls := 0                                                # a loud one is hoarse after four
# one's own guess of what the host will say
var _debt := 0.0
var _debt_at := 0
var _nudge := Vector3.ZERO
var _still := 0.0
var wide := 0.0                                                # s it still reels from a parry and takes more
var _mute := 0                                                 # my clock until which its blows do not count for me: I have just stunned it

func setup(play_: Node, id_: int, kind_: String, at: Vector3, yaw_: float, rule_ := "") -> void:
	play = play_; id = id_; kind = kind_; k = folk(); p = at; yaw = yaw_; most = k.hp; hp = most; _way_t = 0.0; rule = rule_; up = k.get("fly", 0.0); rest = 0.3 + fmod(id * 0.37, 1.0)
	if rule != "": k = k.duplicate(true); k.r *= BIG; k.h *= BIG; if k.has("near"): k.near *= BIG
	if rule == "loud": k.moves["call"] = CALL
	visual = play.bare.figure() if play.bare else picture(); add_child(visual); visual.scale = Vector3.ONE * k.get("size", 1.0) * (BIG if rule != "" else 1.0)
	if visual.has_method("rule") and rule != "": visual.rule(rule)
	home = at; post = yaw_; _eye_t = fmod(id * 0.031, 0.15)
	if play.den: pack_ = Packs.pack_of(id); if pack_ >= play.den.packs.size(): pack_ = -1
	if play.me.rules:
		var l: Array = play.place.all("packs"); if pack_ >= 0 and pack_ < l.size(): entry = l[pack_]
		level = Foes.level(play.here, entry.get("id", ""))
	if pack_ >= 0: habit = play.den.packs[pack_].habit; if "habit" in visual: visual.habit = habit
	begins(); _show(0.0)
## What the rules call it: the same name after every loading, or it would teach and pay twice
func foe() -> Dictionary:
	if _foe.is_empty(): _foe = {"id": "%s/%s/%d" % [play.get("here"), entry.get("id", "x"), (id % 1000 - 1) % Packs.EACH if not entry.is_empty() else id % 1000], "kind": kind, "level": level, "elite": rule != "", "again": 0, "luck": Foes.place(str(play.get("here"))).get("luck", 0.0)}
	_foe.again = int(get("again") == true); return _foe
var _foe := {}
var idle_for := 0.0                                             # host: s since anything happened with it
func begins() -> void: pass
func folk() -> Dictionary: return Table.MONSTERS[kind]
func picture() -> Node3D: return Visuals.make(k.get("look", kind), id)
func manner() -> Array: return []                                # what the picture shows instead of the state: [name, k]
func share() -> float: return 1.9 if entry.get("id", "") == "verger" else 1.0      # the nave is his                                # of the life its kind has
func lies() -> bool: return false                                # in the earth: nobody sees it, nothing hits it

func guards() -> bool: return false                              # it is behind its shield now
func aware() -> bool: return not state in ["sleep", "pace"]
func low() -> float: return p.y + up
func middle() -> Vector3: return p + Vector3.UP * (up + k.h * 0.5)
func forward() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func on(bit: int) -> bool: return marks & bit > 0
func enter(s: String) -> void:
	state = s; t = 0.0
	if s == "rise" and (play.link == null or play.link.is_host()): hurries = _rose; _rose = true
var hurries := false
var _rose := false
func rise_time() -> float: return maxf(minf(RISE, RISES.get(kind, RISE)), RISES.get(kind, RISE) * (AGAIN if hurries else 1.0))
func move_of(n: String) -> Dictionary: return k.moves[n]
func harm(n: String) -> float:
	if play.me.rules: return Foes.harm(kind, n, level, rule != "") * (0.5 if unarmed else 1.0) * (0.75 if on(Table.ON.rot) else 1.0)
	return k.moves[n].dmg * Table.harder(play.spec.at, play.spec.floor, maxi(1, play.link.seats.size())) * play.company() * (1.25 if rule != "" else 1.0) * (0.75 if on(Table.ON.rot) else 1.0)

# ------------------------------------------------------------------ the host
func host_tick(dt: float) -> void:
	t += dt; rest -= dt; tired -= dt; wide -= dt; if aware(): _call_t -= dt
	_suffer(dt)
	if hp <= 0.0: return
	v = v.move_toward(Vector3.ZERO, dt * 26.0)
	if v.length() > 0.1: _walk(v * dt)
	if _thrown > 0.0: _thrown -= dt; _knocks()
	if state == "rise":
		if t > rise_time(): enter("idle")
	elif state in ["stun", "open"]:
		stay -= dt
		if stay <= 0.0: enter("idle")
	elif ice > 0.0: pass
	elif not blow.is_empty(): _attack_tick()
	elif flee_t > 0.0 and k.speed > 0.0 and k.get("tough", 0.0) < 0.8: _runs(dt)
	elif not aware() and _look_t > 0.0 and k.speed > 0.0 and suspicious < 1.0: _looks(dt)
	elif not aware(): _unaware(dt)
	elif rule == "loud" and _call_t < 0.0 and _calls < 4: _calls += 1; _call_t = 11.0; begin("call", p)
	else: think(dt * (0.55 if slow > 0.0 else 1.0))
	_apart(dt); _fall(dt)
	marks = int(burn > 0.0) | (2 if slow > 0.0 else 0) | (4 if ice > 0.0 else 0) | (8 if rot > 0.0 else 0) | (16 if bound > 0.0 else 0) | (32 if not aware() and suspicious > 0.15 else 0) | (64 if not bag.is_empty() else 0) | (Table.ON.key if bearer else 0) | (HURRIES if hurries else 0) | (REELS if wide > 0.0 else 0) | (SPLIT if split > 0.0 else 0)

## What stars of the hero do to it (rules/stars.json "hook")
var flee_t := 0.0                                              # s it runs from him: "scare", "panic"
var _thrown := 0.0                                             # s it flies from a heavy blow and falls over the next: "skittles"
var _look_at := Vector3.ZERO                                   # something has broken or landed there: "lure"
var _look_t := 0.0
var hushed := false                                            # dies without a sound: "silent"
var unarmed := false                                           # a parry has thrown its weapon away: "disarm"
func go_and_look(q: Vector3, s := 6.0) -> void: if kind != "grave" and not lies() and not aware(): _look_at = play.solid.resolve(q, k.r); _look_t = s
func _looks(dt: float) -> void:
	_look_t -= dt
	if walk_to(_look_at, minf(k.speed * 0.8, 2.4), dt, true, "pace"): enter("sleep"); _look_t = minf(_look_t, 2.0)
func _runs(dt: float) -> void:
	flee_t -= dt; var h: Vector3 = play.me.p; var d := Vector3(p.x - h.x, 0, p.z - h.z); d = d.normalized() if d.length() > 0.1 else forward()
	yaw = rotate_toward(yaw, atan2(-d.x, -d.z), dt * 8.0); if state != "flee": enter("flee")
	_walk(d * maxf(2.2, k.speed * 1.25) * dt)
	if flee_t <= 0.0: enter("idle")
func _knocks() -> void:                                          # it falls over the next one, and both lie
	for m: Node in play.monsters.values():
		if m == self or m.hp <= 0.0 or m.lies() or m.kind == "grave" or m.p.distance_to(p) > k.r + m.k.r + 0.35: continue
		_thrown = 0.0; for o: Node in [self, m]: if o.k.get("tough", 0.0) < 0.8 and o.state != "open": if not o.aware(): play.host.wake(o)
		for o: Node in [self, m]: if o.k.get("tough", 0.0) < 0.8 and o.hp > 0.0: o.halt("stun", 1.4)
		play.flash("slam", m.p, m.p, 1.0); return
func pinned(dir: Vector3) -> void:                              # nailed to the wall behind it, if there is one: "pin"
	if k.get("tough", 0.0) >= 0.8 or k.has("fly"): return
	var a := middle(); var f: float = play.solid.ray(a, a + dir.normalized() * 4.0); if f >= 1.0: return
	var q: Vector3 = play.solid.move(p, dir.normalized() * maxf(0.0, 4.0 * f - k.r), k.r * 0.75); if play.solid.floor_at(q) > -4.0: p = q
	bound = 3.0; if blow.is_empty() or state == "wind": halt("stun", 1.5)
func _fall(dt: float) -> void:
	var f: float = play.solid.floor_at(p)
	if k.has("fly"): p.y = lerpf(p.y, f, minf(1.0, dt * 6.0)) if absf(f) < 50.0 else p.y; return
	p.y = f if f >= p.y else maxf(f, p.y - 9.0 * dt)
	if p.y < -4.0: hp = 0.0; play.host.died(self, "")

func _suffer(dt: float) -> void:                                # what is on it
	burn = maxf(0.0, burn - dt); slow = maxf(0.0, slow - dt); ice = maxf(0.0, ice - dt); rot = maxf(0.0, rot - dt); split = maxf(0.0, split - dt); bound = maxf(0.0, bound - dt)
	if burn > 0.0:
		_burn_t -= dt
		if _burn_t <= 0.0:
			_burn_t = 0.5; if play.me.hook("panic") and hp > 0.0 and aware(): flee_t = 0.7; _lights()
			hp -= burn_d * 0.5; if hp <= 0.0: play.host.died(self, burn_by)

func _unaware(dt: float) -> void:
	if wake_in >= 0.0:
		wake_in -= dt
		if wake_in < 0.0: enter(wakes()); rest = maxf(rest, 0.5)
		return
	if play.den: _at_home(dt); return
	var s: Dictionary = play.host.noticed(self)
	if s.is_empty(): suspicious = maxf(0.0, suspicious - dt * 0.5)
	else:
		suspicious += dt / (0.45 + s.far * 0.11) * (0.55 if s.sly else 1.0)
		if suspicious > 0.35 and state == "pace": enter("sleep")
		if suspicious > 0.5: turn_to(s.p, dt, 2.0)
		if suspicious >= 1.0 or s.far < 1.4: play.host.wake(self); return
	quiet(dt)
func quiet(_dt: float) -> void: pass                             # its habit
## A large place: looks about seven times a second, turns to what it hears, walks its round, comes back when it has lost you
func _at_home(dt: float) -> void:
	_eye_t -= dt; _ear_t -= dt
	if _eye_t <= 0.0:
		_eye_t += 0.15; var s: Dictionary = play.host.noticed(self)
		if s.is_empty(): suspicious = maxf(0.0, suspicious - 0.15 * 0.25)
		elif s.far > 3.5 and play.host.full(2): suspicious = minf(suspicious, 0.6)          # enough of them are up already
		else:
			suspicious += 0.15 / (0.45 + s.far * 0.11) * (0.55 if s.sly else 1.0); _ear = s.p; _ear_t = 1.0
			if suspicious >= 1.0 or s.far < 1.4: play.host.wake(self); return
	if suspicious > 0.35 and _ear_t > 0.0:                            # lifts its head
		if state == "pace": enter("sleep")
		turn_to(_ear, dt, 2.2); return
	if kind == "grave" or k.speed <= 0.0: return
	var d: Dictionary = play.den.packs[pack_] if pack_ >= 0 else {}
	if habit == "patrol" and d.to != Vector3.INF: _round(d, dt); return
	if Vector2(p.x - home.x, p.z - home.z).length() > (2.6 if kind == "imp" else 0.7): walk_to(home, minf(k.speed * 0.7, 2.6), dt, true, "pace"); return
	if kind != "imp" and state == "pace": enter("sleep")
	if habit in ["guard", "feed", "pray"] and kind not in ["watcher", "hollow", "imp"]: turn_to(p + Vector3(-sin(post), 0, -cos(post)), dt, 1.5)
	quiet(dt)
func _round(d: Dictionary, dt: float) -> void:                    # the first of them leads, the others stay behind him in a row
	var first: Node = self; for m in play.monsters.values(): if m.pack_ == pack_ and m.hp > 0.0 and not m.aware() and m.id < first.id: first = m
	if first == self:
		if _pause > 0.0: _pause -= dt; if state == "pace": enter("sleep"); yaw += sin(t * 1.3) * dt * 0.7; return
		var q: Vector3 = d.to if _there else d.at
		if Vector2(p.x - q.x, p.z - q.z).length() < 1.4 or t > 60.0: _there = not _there; _pause = 2.8; if state == "pace": enter("sleep"); return
		walk_to(q, 1.5, dt, true, "pace"); return
	_there = first._there; var gap: float = Vector2(p.x - first.p.x, p.z - first.p.z).length(); var n := 0; for m in play.monsters.values(): n += int(m.pack_ == pack_ and m.hp > 0.0 and not m.aware() and m.id < id)
	if gap > 1.3 + n * 1.5 + 0.4 * int(state != "pace"): walk_to(first.p if gap > 5.0 or not play.nav.clear(p, first.p, 0.3) else p + (first.p - p).normalized() * 2.0, 1.7 if gap < 6.0 else 2.6, dt, true, "pace")
	elif state == "pace": enter("sleep")
func hears(q: Vector3, k_: float) -> void:
	if kind == "grave": return
	suspicious += k_; _ear = q; _ear_t = 2.5
	if suspicious < 1.0: return
	if play.host.full(2) and k_ < 0.5: suspicious = 0.8
	else: play.host.wake(self)
func give_up() -> void: lost_t = 0.0; suspicious = 0.3; _ear_t = 0.0; target = ""; turn = false; slot = Vector3.INF; fear.clear(); play.host._called.erase(pack_); enter("pace")
func wakes() -> String: return "idle"                            # the state it wakes into

func think(dt: float) -> void:                                  # plain: sees, waits for its turn, comes, strikes
	var h: Dictionary = prey()
	if h.is_empty(): _idle(); return
	var far := Vector2(h.p.x - p.x, h.p.z - p.z).length(); var n: String = k.moves.keys()[0]; var a: Dictionary = k.moves[n]
	turn_to(h.p, dt, 5.0)
	if not turn: wait_for(h, dt); return
	if far < a.reach + a.leap * 0.6 and absf(h.p.y - p.y) < 1.2 and may_strike() and play.solid.sees(middle(), h.p + Vector3.UP): begin(n)
	elif far > Table.near(k) + 0.25: walk_to(about(h, h.p), k.speed, dt)
	else: _idle()

## Not its turn: it stands where the hero sees it, 3 to 5 m away, and looks at him
func wait_for(h: Dictionary, dt: float, as_ := "idle") -> void:
	turn_to(h.p, dt, 5.0); var q := slot
	if q == Vector3.INF:                                          # no room for it there: not in his way, at least
		var d := Vector3(p.x - h.p.x, 0, p.z - h.p.z)
		if d.length() < 3.0: q = p + d.normalized() * 1.5
		elif d.length() > 6.5: q = h.p
		else: _stands = true
	var far := Vector2(q.x - p.x, q.z - p.z).length() if q != Vector3.INF else 0.0
	if far < 0.35: _stands = true
	elif far > 1.0: _stands = false
	if _stands:
		if state != as_: enter(as_)
	else: walk_to(about(h, q), k.speed * clampf(far * 0.7, 0.55, 1.5), dt, false); turn_to(h.p, dt, 5.0)
## On the way to q, but round the hero and not through him
func about(h: Dictionary, q: Vector3) -> Vector3:
	var a := Vector2(p.x - h.p.x, p.z - h.p.z); var b := Vector2(q.x - h.p.x, q.z - h.p.z)
	if b.length() < 0.5:                                          # to him: come into his view first
		var off: float = wrapf(atan2(-a.x, -a.y) - h.yaw, -PI, PI)
		if absf(off) < 0.95 or a.length() < 0.5 or a.length() > 9.0: return q
		b = Vector2(-sin(h.yaw + signf(off) * 0.7), -cos(h.yaw + signf(off) * 0.7)) * 2.8
	var w := a.angle_to(b)
	if absf(w) < 0.8 or a.length() < 0.2: return q if b.length() > 0.5 else h.p
	var c := a.normalized().rotated(signf(w) * 0.75) * clampf(lerpf(a.length(), b.length(), 0.4), Table.near(k) + 0.7, 6.0)
	return Vector3(h.p.x + c.x, h.p.y, h.p.z + c.y)
## Bodies are solid: it gives way to its like, to walls and, if it stands too close, to heroes. Heroes do the same on their own machines (player.gd _bodies)
func _apart(dt: float) -> void:
	if not blow.is_empty() or state == "rise" or ice > 0.0 or k.speed <= 0.0: return
	var s := Vector3.ZERO; var fast := 2.4
	for m in play.monsters.values():
		if m == self or m.hp <= 0.0 or k.has("fly") != m.k.has("fly") or absf(m.p.y - p.y) > 1.5: continue
		var d := Vector3(p.x - m.p.x, 0, p.z - m.p.z); var l := d.length(); var r: float = k.r + m.k.r + 0.3
		if l < r: s += (d / l if l > 0.01 else Vector3(cos(id), 0, sin(id))) * (r - l) * clampf(m.k.r / k.r, 0.3, 1.0)
	if aware(): for h in play.host.heroes():
		if absf(h.p.y - p.y) > 1.5: continue
		var d := Vector3(p.x - h.p.x, 0, p.z - h.p.z); var l := d.length(); var r := Table.near(k)
		if l < r: s += (d / l if l > 0.01 else -forward()) * (r - l); if l < Table.touch(k): fast = 6.0
	if not k.has("fly"): var q: Vector3 = play.solid.resolve(p, k.r); s += Vector3(q.x - p.x, 0, q.z - p.z)
	if s.length() > 0.02: _walk(s.limit_length(fast * (1.0 - 0.7 * k.get("tough", 0.0)) * dt))
func _idle() -> void: if state != "idle": enter("idle")

func prey() -> Dictionary:                                      # {id, p, yaw, bits}: the nearest hero on his feet, but not a new one every moment
	var best := {}; var bd := INF
	for h in play.host.heroes():
		if h.bits & 17: continue
		var d: float = h.p.distance_to(p) - (2.0 if h.id == target else 0.0) - (5.0 if h.bits & 2 else 0.0) - fear.get(h.id, 0.0)
		if d < bd: bd = d; best = h
	target = best.get("id", "")
	return best
func may_strike() -> bool: return rest <= 0.0 and play.host.turn_for(self) and (rest < -PATIENCE or play.host.sees_it(target, self))
const PATIENCE := 2.6                                          # s it waits to be looked at before it strikes from the side or from behind

func turn_to(q: Vector3, dt: float, speed := 5.0) -> void: yaw = rotate_toward(yaw, atan2(p.x - q.x, p.z - q.z), dt * speed)

func walk_to(q: Vector3, speed: float, dt: float, face := true, as_ := "walk") -> bool:       # true when there
	if state != as_: enter(as_)
	if bound > 0.0: return false
	if k.has("fly"):
		var d := Vector3(q.x - p.x, 0, q.z - p.z)
		if d.length() < 0.15: return true
		if face: turn_to(q, dt, 6.0)
		_walk(d.normalized() * minf(speed * dt, d.length())); return false
	_way_t -= dt
	if _way_t <= 0.0 or Vector2(_way.x - p.x, _way.z - p.z).length() < 0.2: _way = play.nav.toward(p, q, k.r * 0.7); _way_t = 0.22
	var d := Vector3(_way.x - p.x, 0, _way.z - p.z)
	if d.length() < 0.05: return true
	if face and Vector2(q.x - p.x, q.z - p.z).length() > 2.5: turn_to(_way, dt, 6.0)
	_walk(d.normalized() * minf(speed * dt, d.length()))
	return false

func _walk(s: Vector3) -> void:
	if k.has("fly"):
		var a := Vector3(p.x, p.y + 1.6, p.z); var b: Vector3 = play.solid.move(a, s, 0.3); p.x = b.x; p.z = b.z; return
	var q: Vector3 = play.solid.move(p, s, k.r * 0.75)
	if play.solid.floor_at(q) > -4.0 or v.length() > 3.0: p = q      # only a push sends one into a pit

## Tells everybody: this blow falls in `wind` seconds. to: where it carries it; x: whatever the move needs (places, directions)
func begin(what: String, to: Variant = null, x: Array = [], dur := -1.0, quicker := 1.0) -> void:
	var a: Dictionary = k.moves[what]; var far: float = a.leap
	if to == null:                                                # up to him, not into him
		for h in play.host.heroes(): var d := Vector3(h.p.x - p.x, 0, h.p.z - p.z); if d.dot(forward()) > 0.0 and (d - forward() * d.dot(forward())).length() < Table.touch(k): far = minf(far, maxf(0.0, d.length() - Table.touch(k) - 0.2))
	var q: Vector3 = p + forward() * far if to == null else to
	if to == null: q = play.solid.move(p, q - p, k.r * 0.75); q.y = p.y; if play.solid.floor_at(q) < -4.0 and not k.has("fly"): q = p
	if bound > 0.0: q = p
	var w := int(a.wind * 1000.0 * quicker * (1.35 if slow > 0.0 else 1.0))
	play.link.tell("atk", [id, what, p, q, roundi(yaw * 100), play.now() + w, w, roundi((a.dur if dur < 0.0 else dur) * 1000.0), x])

func _attack_tick() -> void:                                    # states follow the clock of the blow, on every machine
	var s: float = (play.now() - blow.at) / 1000.0
	state = "wind" if s < 0.0 else "strike" if s < blow.dur else "after"
	t = s + blow.wind if s < 0.0 else s if s < blow.dur else s - blow.dur
	if s >= 0.0 and blow.from != blow.to: var q: Vector3 = blow.from.lerp(blow.to, _pace(minf(s / blow.dur, 1.0))); if k.moves[blow.what].get("through", false) or not _into_somebody(q): p.x = q.x; p.z = q.z
	if s >= blow.dur and not blow.over:
		blow.over = true
		if play.link.is_host():
			turn = false; turn_t = 0.0
			if blow.what != "call": landed()
			elif play.monsters.size() < Table.AT_ONCE + 2 + 2 * play.link.seats.size(): play.host.spawn({"slimelet": 1, "bats": 1}, false)
	if not blow.is_empty() and s > blow.dur + k.moves[blow.what].after: blow = {}; enter("idle")
func _into_somebody(q: Vector3) -> bool:                         # a lunge ends in front of whoever stands in its way
	for h in ([play.me] if play.me.alive() else []) + play.others.values():
		if not h.alive() or absf(h.p.y - p.y) > 1.5: continue
		var l := Vector2(h.p.x - q.x, h.p.z - q.z).length()
		if l < Table.touch(k) + 0.1 and l < Vector2(h.p.x - p.x, h.p.z - p.z).length(): return true
	return false
func _pace(u: float) -> float: return u
func landed() -> void: rest = maxf(rest, 0.5)

## The blow is off, or it lies open for a while: everybody must know at once
func halt(s: String, secs: float) -> void: play.link.tell("halt", [id, s, secs])
func heard_halt(s: String, secs: float) -> void: blow = {}; enter(s if s in STATES else "stun"); stay = secs; _mute = 0

func struck(dmg: float, dir: Vector3, by: String, bits := 0, hot := 1.0) -> void:       # host: a claimed hit; the hitter has counted everything in already
	if hp <= 0.0 or state == "rise": return
	var tough: float = maxf(k.get("tough", 0.0), 0.3 if rule != "" else 0.0); var unseen_: bool = not aware()
	hp -= dmg; idle_for = 0.0; lost_t = minf(lost_t, 0.0)
	fear[by] = minf(6.0, fear.get(by, 0.0) + dmg * 0.02)
	v += dir * clampf(2.6 / k.r * (dmg / 45.0 + (1.6 if bits & Table.HEAVY else 0.0)), 0.3, 9.0) * (1.0 - tough) * (-1.6 if bits & Table.PULL else 1.0)
	if bits & Table.FIRE: burn = 3.0; burn_d = maxf(burn_d if burn > 0.0 else 0.0, (3.0 + dmg * 0.09) * hot); burn_by = by
	if bits & Table.ROT: rot = 5.0
	if bits & 4096: split = 6.0                                   # Gear.SPLIT
	if bits & Table.HEAVY and tough < 0.8 and by == play.link.me and play.me.hook("skittles"): _thrown = 0.45; v *= 1.35
	if bits & Table.HOLD: bound = 3.0 * (1.0 - tough * 0.6)
	if burn > 0.0 and bits & (Table.FROST | Table.FREEZE) and play.me.hook("putout"): burn = 0.0; if by == play.link.me and play.me.rules.put_out(foe()) > 0.0: play.flash("heal", play.me.p, play.me.p, 0.6)      # Banked Fire
	if bits & Table.FROST: slow = 2.6; cold += 1
	if ice > 0.0 and dmg >= 20.0: ice = 0.0
	if (bits & Table.FREEZE or cold >= 6) and tired <= 0.0:
		cold = 0; slow = 3.0
		if tough < 0.8: ice = (9.0 if by == play.link.me and play.me.hook("longice") else 2.0) * (1.0 - tough); tired = ice + 2.5; if not blow.is_empty() and state == "wind" and hp > 0.0: halt("stun", 0.2)
	if bits & Table.STUN and tired <= 0.0 and tough < 0.8 and hp > 0.0 and state != "open": var s := (1.7 if bits & Table.LONG else 0.9) * (1.0 - tough); tired = s + 2.0; halt("stun", s)
	if bits & Table.REEL and hp > 0.0 and state != "open": wide = 1.8 if tough < 0.5 else 1.2; tired = wide + 1.0; halt("stun", wide)      # parried: however tough
	if hp <= 0.0: play.host.died(self, by, unseen_)
	else:
		felt(dmg, by, bits)
		if unseen_: play.host.wake(self)
func _lights() -> void: for m: Node in play.monsters.values(): if m != self and m.hp > 0.0 and m.burn <= 0.0 and not m.lies() and m.p.distance_to(p) < k.r + m.k.r + 0.4: m.struck(2.0, Vector3.ZERO, burn_by, Table.FIRE); return
func felt(_dmg: float, _by: String, _bits: int) -> void: pass     # host: it lives and it hurt
func died_here() -> void: pass

func takes(from: Vector3, bits: int, dmg: float) -> float:
	var x := 1.0
	if on(Table.ON.rot): x *= 1.25
	if marks & REELS: x *= 1.4
	if marks & SPLIT: x *= 1.25
	if on(Table.ON.ice) and dmg >= 20.0: x *= 1.5
	if rule == "armoured" and not marks & SPLIT and state not in ["stun", "open"] and not on(Table.ON.ice) and aware() and in_front(from, 80.0): x *= 0.6 if bits & Table.HEAVY else 0.35
	return x
func in_front(q: Vector3, deg: float) -> bool: return in_arc(q, p, forward(), 99.0, deg)

## [id, kind + 32 * rule, x, y, z, yaw, state, tenths of a second in it, hp, marks, most]
func pack() -> Array: return [id, Table.KINDS.find(kind) + 32 * Table.RULES.find(rule), p.x, p.y, p.z, roundi(yaw * 100), STATES.find(state), int(minf(t, 60.0) * 10), ceili(hp), marks, ceili(most)]

# ------------------------------------------------------------------ everybody
func heard_attack(a: Array, at_ms: float) -> void:              # "atk": [id, what, from, to, yaw, clock, wind, dur, x]
	var what := Pack.text(a[1], 12)
	if not k.moves.has(what): return
	blow = {"what": what, "at": at_ms, "from": Pack.vec(a[2]), "to": Pack.vec(a[3]), "yaw": Pack.num(a[4]) * 0.01, "wind": Pack.num(a[6]) * 0.001, "dur": maxf(0.05, Pack.num(a[7]) * 0.001), "x": Pack.list(a[8]), "done": false, "hit": false, "over": false}
	if "how" in visual: visual.how = HOW.get(what, what)
	told(); play.beware(self)
func meant_for_me() -> bool:                                    # would this blow reach my hero if he stood still?
	var a: Dictionary = k.moves[blow.what]
	if a.dmg <= 0.0 or not play.me.alive(): return false
	if a.reach <= 0.0: return blow.x.is_empty() or not blow.x[0] is String or blow.x[0] == play.link.me
	var d: Vector3 = blow.to - blow.from; d.y = 0; var q: Vector3 = play.me.p - blow.from; q.y = 0
	return (q - d * (clampf(q.dot(d) / d.length_squared(), 0.0, 1.0) if d.length() > 0.05 else 0.0)).length() < a.reach + 0.6
func told() -> void: pass

func guest_tick(a: Array, b: Array, f: float, dt: float) -> void:   # between two snapshots of the host
	var x := Vector3(Pack.num(a[2]), Pack.num(a[3]), Pack.num(a[4])); var y := Vector3(Pack.num(b[2]), Pack.num(b[3]), Pack.num(b[4]))
	hp = Pack.num(b[8]); most = maxf(Pack.num(Pack.at(b, 10)), hp); marks = Pack.whole(Pack.at(b, 9)); hurries = marks & HURRIES > 0
	if blow.is_empty():
		var here := p; p = x.lerp(y, f) if x.distance_to(y) < 3.0 else y; if _struck: _struck = false; _nudge += (here - p).limit_length(1.6)      # its blow ended elsewhere there: it slides, it does not jump
		yaw = lerp_angle(Pack.num(a[5]) * 0.01, Pack.num(b[5]) * 0.01, minf(f, 1.0))
		var s: String = STATES[clampi(Pack.whole(b[6]), 0, STATES.size() - 1)]
		if s in ["wind", "strike", "after"]: s = "idle"
		if s != state and play.now() > _mute: enter(s); t = Pack.num(b[7]) * 0.1; stay = 0.9
		else: t += dt
	else:
		yaw = lerp_angle(yaw, blow.yaw, 0.3); p.y = y.y; _struck = true; _attack_tick()
var _struck := false

func every_tick(dt: float) -> void:
	if not blow.is_empty():
		var s: float = (play.now() - blow.at) / 1000.0
		if s >= 0.0 and not blow.done:
			blow.done = true
			if blow.what == "call": play.feel.emit("wave", 1.0)
			elif _counts(): strikes()
		if not blow.is_empty() and s >= 0.0 and s < blow.dur + dt and _counts(): sweeps(s)
	if doomed or _debt > 0.0:
		if play.now() - _debt_at > 1500: _debt = 0.0; doomed = false          # the host saw it differently
	_nudge = _nudge.lerp(Vector3.ZERO, minf(1.0, dt * 7.0)); _still = maxf(0.0, _still - dt)
	_show(dt)
func _counts() -> bool: return hp > 0.0 and not doomed and play.now() > _mute and not on(Table.ON.ice)

func strikes() -> void:                                         # the moment of the blow: does it hit the hero of this machine?
	var a: Dictionary = k.moves[blow.what]; var dir := Vector3(-sin(blow.yaw), 0, -cos(blow.yaw)); var end: Vector3 = blow.to
	_loud(end)
	if hits_me(blow.from - dir * 0.3, dir, a.reach + a.leap + 0.3, a.arc) and end.distance_to(play.me.p) < a.reach + 0.5: hurt_me(blow.what)
func sweeps(_s: float) -> void: pass
func _loud(at: Vector3) -> void: play.feel.emit("monster", clampf(1.0 - at.distance_to(play.me.p) / 14.0, 0.0, 1.0))
func hits_me(from: Vector3, dir: Vector3, reach: float, arc: float) -> bool: return play.me.alive() and in_arc(play.me.p, from, dir, reach, arc) and absf(play.me.p.y - p.y) < 1.4
func hurt_me(what: String, shove := 0.0) -> bool:
	if blow.is_empty() or blow.hit: return false
	blow.hit = true; var got: bool = play.me.hurt(harm(what), p, false, self)
	if got:
		if shove > 0.0: var d: Vector3 = play.me.p - p; d.y = 0; play.me.push(d.normalized() * shove)
		if rule == "thieving": play.steal(self, 8)
	return got
## For charges: am I in the way of its body now?
func body_meets_me(r: float) -> bool: return play.me.alive() and Vector2(play.me.p.x - p.x, play.me.p.z - p.z).length() < r + 0.4 and absf(play.me.p.y - p.y) < 1.5

static func in_arc(q: Vector3, from: Vector3, dir: Vector3, reach: float, arc: float) -> bool:
	var d := Vector3(q.x - from.x, 0, q.z - from.z); var l := d.length()
	return l < reach and (arc >= 180.0 or l < 0.7 or rad_to_deg(acos(clampf(d.dot(dir) / l, -1.0, 1.0))) < arc)

func shown_hit(n: float, dir: Vector3, bits: int) -> void:       # my own hit, at once, whatever the line is like
	visual.hurt(dir); _still = 0.05 if n < 30.0 else 0.09; _debt += n; _debt_at = play.now()
	var tough: float = k.get("tough", 0.0)
	if not play.link.is_host(): _nudge += (dir * (0.25 + (0.7 if bits & Table.HEAVY else 0.0)) * (1.0 - tough) * (-1.0 if bits & Table.PULL else 1.0)).limit_length(1.2)
	if bits & (Table.STUN | Table.FREEZE) and tough < 0.8 and state != "open" and not play.link.is_host() and play.now() > _mute + 1800: _mute = play.now() + int(700 * (1.0 - tough)); enter("stun"); stay = 0.7
	if _debt >= hp and not play.link.is_host(): doomed = true; enter("stun")
func settled(n: float) -> void: _debt = maxf(0.0, _debt - n)       # the host has answered

const SHOWN := {"pace": "walk", "flee": "walk", "open": "stun", "guard": "idle"}      # what a picture may not know
const HOW := {"snap": "bite", "charge": "", "eye": "", "hop": "", "dive": "", "snatch": "", "lunge": "", "call": "next"}      # names of moves in the pictures
func _show(dt: float) -> void:
	position = p + _nudge + Vector3.UP * up; rotation.y = yaw + PI
	if (on(Table.ON.key) or bearer) and not play.bare:                 # whoever carries the key glows
		if _lamp < 0: _lamp = play.view.light.add(position + Vector3.UP * (k.h + 0.3), 3.2)
		play.view.light.move(_lamp, position + Vector3(-sin(yaw), 0, -cos(yaw)) * (k.r + 0.25) + Vector3.UP * k.h * 0.75)
	if "fly" in visual: visual.fly = up; visual.visible = middle().distance_to(play.look.cam.global_position) > minf(k.r, 0.7) + 0.2 and play.me.held.get("by", 0) != id      # not with its belly over the glass
	var ice_: bool = on(Table.ON.ice) and visual.get("_hurt") in [null, 0.0]              # frozen it stands still, but the light of the blow goes out first
	if visual.is_processing() == ice_ and visual.has_method("step"): visual.set_process(not ice_)
	if visual.has_method("mark"): visual.mark(marks)
	if _still > 0.0 or ice_: return
	var len_: float = {"wind": blow.get("wind", 1.0), "strike": blow.get("dur", 0.2), "after": k.moves[blow.what].after if blow else 1.0, "rise": rise_time(), "stun": 0.9, "open": 1.8}.get(state, 0.0)
	var own := manner(); if own: visual.set_state(own[0], clampf(own[1], 0.0, 1.0))
	else: visual.set_state("idle" if state == "sleep" and habit in ["guard", "patrol"] else SHOWN.get(state, state), clampf(t / len_, 0.0, 1.0) if len_ > 0.0 else t)
	if "guard" in visual: visual.guard = move_toward(visual.guard, 1.0 if guards() else 0.0, dt * 5.0)
	if "how" in visual and (state == "flee" or visual.how == "flee"): visual.how = "flee" if state == "flee" else ""
	if state == "open" and visual.has_method("opened"): visual.opened(clampf(t / len_, 0.0, 1.0))
	if visual.has_method("loot"): visual.loot(1.0 if on(Table.ON.bag) else 0.0)
	if dt > 0.0: vel = vel.lerp((p - _was) / dt, minf(1.0, dt * 6.0)); _was = p
	if vel.length() > 14.0: vel = Vector3.ZERO
var _was := Vector3.ZERO

func fall() -> void:                                            # dead: leave the picture to fall apart by itself
	if _lamp >= 0: play.view.light.remove(_lamp); _lamp = -1
	hp = 0.0; visual.reparent(get_parent(), is_inside_tree()); visual.set_process(true); visual.die(); queue_free()
