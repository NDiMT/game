extends Node
## The hero of this machine: walks, looks, strikes, falls, dies. Nobody else moves him; the others get state().
## Feel: quick start and stop, weight from the head (steps, landing, leaning), a short burst for the dodge. What he can do: game/heroes/<class>.gd (arts), what he carries: game/kit.gd (kit).
const Room := preload("res://world/room.gd")
const Table := preload("res://game/table.gd")
const Hands := preload("res://art/hands.gd")
const Pack := preload("res://net/pack.gd")
const Kit := preload("res://game/kit.gd")
const Book := preload("res://game/book.gd")
const Gear := preload("res://game/gear.gd")
const H := Table.HERO
const Arms := preload("res://rules/arms.gd")
const Flasks := preload("res://game/flasks.gd")
const STANCES := ["knight", "ranger", "mage", "cleric"]
const SWAP := 0.35                                             # s in which one cannot strike after taking up another thing

var play: Node                                                 # game/play.gd
var input: Node
var cam: Camera3D
var hands: Node3D
var kit: RefCounted
var arts: RefCounted                                          # the stance of what he holds now
var rules: RefCounted = null                                   # rules/rules.gd, the hero in numbers; null in the rooms of Dead Party
var stances := {}                                              # stance -> game/heroes/*.gd, one of each for good: notches and snares outlast a swap
var fists := false                                             # nobody has given him his weapon yet: no blow, no spell, bare hands
var fights := 0                                                # how many there have been
var p := Vector3.ZERO                                          # feet
var yaw := 0.0                                                 # 0 looks along -z
var pitch := 0.0
var v := Vector3.ZERO
var life := H.life: set = _lives
var most := H.life
var guard := 0.0                                               # goes before life, melts
var skull := false
var waiting := false                                           # came in the middle of a fight: looks over a friend's shoulder until the next door
var deed := 0                                                  # counts what the others must see; what it was is in deed_kind
var deed_kind := "swing"
var ground := true
var safe := Vector3.ZERO                                       # where he stood before he fell
var held := {}                                                 # swallowed: {by: monster id, t: s left}
var unseen := 0.0                                              # s in which no monster cares
var halo := 0.0                                                # s in which the next blow misses
var rising := 0.0                                              # s of a skull in a circle that raises
var _worn := -1                                                # what the hands have been told of the armour
var passed := {}                                               # whom this dodge has gone through already
var dealt_by := {}                                             # what of mine did how much, for the end and for tests
var far_sum := Vector2.ZERO                                    # metres times damage, damage
var hurt_how := {}                                             # the same by its move, for tests
var hurt_by := {}                                              # kind -> life lost to it in this run, for the end and for tests
var lying := 0.0                                               # s as a skull
var warded := false                                             # the last blow ended on the shield
var _refused := -1                                             # the room in which he has refused to die
var _bob := 0.0
var _dodge := 0.0
var _dodges := 1.0                                             # how many are ready
var _short := 1.0                                              # how much of its way this one goes
var _dodge_dir := Vector3.ZERO
var _wants := 0.0
var _looks := 0.0                                              # s since the player turned his head himself
var _fly := {}                                                 # {from, to, t, all, high, then}
var _shove := Vector3.ZERO
var _thrown := 0.0                                             # s in which he has no say in where he goes: only then, and in a dodge, an edge lets him over
var _mercy := 0.0
var _swing := 0.0
var _dip := 0.0
var _dip_v := 0.0
var _roll := 0.0
var _fov := 0.0
var _shake := 0.0
var _stop := 0.0                                               # the hands stand still for a moment when a blow lands
var _eye: float = H.eye
var _step_y := 0.0                                              # smooths stairs
var _spin := 0.0

func setup(play_: Node) -> void:
	play = play_; input = play.input; cam = play.look.cam; become(play.cls)

func become(cls: String) -> void:                               # take a class: everything begins anew
	play.cls = cls; rules = play.get("rules"); if rules and not rules.has_method("stance"): rules = null
	if rules and not rules.changed.is_connected(_ruled): rules.changed.connect(_ruled)
	stances = {}; kit = Kit.new(self, cls); if rules == null: kit.take("w:%s:-:0" % Book.start(cls))
	flasks = Flasks.new(self) if rules else null
	for s: String in STANCES if rules else [cls]: stance_of(s)
	arts = stances[cls]; fit(); life = most; guard = 0.0; fights = 0; _refused = -1; _loaf = 0.0
	for h: Node in _hands.values(): h.queue_free()
	_hands = {}; hands = null; _take_hands(cls); do("switch")
func stance_of(s: String) -> RefCounted:
	if not stances.has(s): var a: RefCounted = load("res://game/heroes/%s.gd" % s).new(); a.stance = s; a.setup(self); stances[s] = a
	return stances[s]
var _hands := {}                                               # stance -> the hands that hold things that way; made once, then only shown and hidden
func _take_hands(s: String) -> void:
	if hands: hands.visible = false; hands.process_mode = Node.PROCESS_MODE_DISABLED
	var fresh := not _hands.has(s); if fresh: _hands[s] = play.bare.figure() if play.bare else Hands.new(); cam.add_child(_hands[s]); _hands[s].setup(s)
	hands = _hands[s]; hands.process_mode = Node.PROCESS_MODE_INHERIT; hands.visible = alive() and not fists; hands.show_hands(true); _worn = -1; hands.act("switch")
func ready_hands() -> void:                                    # both sets are made beforehand, so that a swap makes nothing (a place asks for it while it is dark)
	if rules == null: return
	for s: Dictionary in rules.sets:
		var e: Dictionary = rules.entry(s.w); if e.is_empty(): continue
		var k := Arms.stance(Arms.fam_of(e.id)); if not _hands.has(k): var now_: Node = hands; _take_hands(k); hands.visible = false; hands.process_mode = Node.PROCESS_MODE_DISABLED; hands = now_; hands.visible = alive() and not fists; hands.process_mode = Node.PROCESS_MODE_INHERIT
func _ruled(what: String) -> void:                             # the rules have changed something
	match what:
		"all", "worn", "stars": refit()
		"life": fit()
		"level": play.feel.emit("level", 1.0)
func refit() -> void:                                            # what he holds, wears and has lit is what the rules say
	if rules == null: return
	var on_ := {}; for s: String in kit.worn: on_[s] = rules.entry(rules.worn[s]).get("id", "")
	var other: bool = kit.dress(rules.weapon(), on_); var s: String = rules.stance()
	if arts != stance_of(s): arts.stop(); arts = stance_of(s); arts.swing = SWAP; _take_hands(s); do("switch")
	elif other: arts.stop(); arts.swing = SWAP; hands.act("switch"); do("switch")
	fit()
func swap() -> bool:                                             # the other hand full: weapon and spell together
	if rules == null or fists or not alive() or not held.is_empty() or not _fly.is_empty() or not rules.swap(): return false
	play.feel.emit("swap", 1.0); return true
func hook(n: String) -> bool: return rules != null and rules.hook(n)      # does a star or a gift say so?
func taught(skill: String) -> float: return rules.power(skill) if rules else 1.0
func sooner(slot: String, s: float) -> void:                    # a wait gets shorter
	arts.cool[slot] = maxf(0.0, arts.cool[slot] - s); if rules: var id: String = arts.spell_of(slot); if rules.bars.wait.has(id): rules.bars.wait[id] = maxf(0.0, rules.bars.wait[id] - s)
func _lives(x: float) -> void: life = x; if rules: rules.bars.now.life = x      # one life, in two books
func fit() -> void:                                              # after the kit has changed
	if rules: most = rules.bars.most.life; life = clampf(rules.bars.now.life, 1.0 if alive() else 0.0, most); return
	var was := most; most = roundf(Table.LIFE[kit.cls] * maxf(0.3, 1.0 + kit.s("life"))); life = clampf(life + maxf(0.0, most - was), 1.0 if alive() else 0.0, most)
func take(id: String) -> void: kit.take(id); fit(); do("switch"); if id.begins_with("w:"): hands.act("switch")

func place(at: Vector3, yaw_: float) -> void: p = at; yaw = yaw_; v = Vector3.ZERO; safe = at; _step_y = 0.0; _fly = {}; held = {}
func turn_world(yaw_by: float) -> void: yaw = wrapf(yaw + yaw_by, -PI, PI); v = v.rotated(Vector3.UP, yaw_by); _dodge_dir = _dodge_dir.rotated(Vector3.UP, yaw_by); _shove = _shove.rotated(Vector3.UP, yaw_by)
func forward() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))
func aim() -> Vector3: return Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
func eye() -> Vector3: return cam.global_position if skull else p + Vector3.UP * H.eye
func alive() -> bool: return not skull and not waiting
func dodging() -> bool: return _dodge > 0.0
func safe_now() -> bool: return _dodge > 0.0 or not _fly.is_empty()

## bits: 1 monsters do not see him, 2 they like him, 4 they notice late, 8 the shield is up, 16 swallowed, 32 skulls in his arm wake quicker
func bits() -> int: return int(unseen > 0.0) | (2 if kit.s("taunt") > 0.0 else 0) | (4 if kit.s("sly") > 0.0 else 0) | (8 if arts.has_method("raised") and arts.raised() else 0) | (16 if not held.is_empty() else 0) | (32 if kit.has("smelling") else 0)
func state() -> Array: return [p.x, p.y, p.z, roundi(yaw * 100), roundi(pitch * 100), roundi(life), roundi(most), 1 if skull else 2 if waiting else 0, deed, deed_kind, bits(), roundi(guard), roundi(arts.gauge() * 100.0), Gear.packed(kit.worn)]
func do(kind: String) -> void: deed = (deed + 1) % 1000; deed_kind = kind

func tick(dt: float) -> void:
	var l: Vector2 = input.take_look()
	yaw = wrapf(yaw - l.x, -PI, PI); pitch = clampf(pitch + l.y, -1.4, 1.4); _looks = 0.0 if l.length() > 0.003 else _looks + dt
	if waiting: _watch(dt); return
	if rules: _by_the_rules(dt)
	if skull: _lie(dt); return
	if _worn != kit.changes: _worn = kit.changes; if hands.has_method("wear"): hands.wear(kit.worn)
	unseen = maxf(0.0, unseen - dt); halo = maxf(0.0, halo - dt); _mercy = maxf(0.0, _mercy - dt); guard = maxf(0.0, guard - dt * 2.0); kit.tick(dt)
	if not held.is_empty(): _in_mouth(dt); return
	if not _fly.is_empty(): _flying(dt)
	else: _walk(dt)
	if p.y < -4.5: _drown()
	var o: int = Room.passage_at(play.room, p.x, p.z)
	if o >= 0 and play.solid.shut.get(o, false) and play.phase != "shut":            # on the wrong side of a door that has closed: it pushes one in
		var d: Dictionary = Room.door(play.room, o); p = Room.from_door(d, Vector3(0, 0, -0.95)); _fly = {}
	arts.tick(dt)
	_head(dt, l, Vector2(v.x, v.z).length() if ground and _fly.is_empty() else 0.0, input.move.x)

# ------------------------------------------------------------------ what the rules want to know every frame, and what they do to him
var sprints := false                                           # DODGE held on after the dodge, and there is breath for it
var _phase := ""
var _loaf := 0.0                                               # what still comes of a healing (the Almoner's gift)
var _stood := 0.0
var _near_t := 0.0
var _slips := {}                                               # monster -> how near he has come to it without being noticed
func _by_the_rules(dt: float) -> void:
	var f := _unarmed(); if f != fists: fists = f; hands.visible = alive() and not f; if not f: hands.show_hands(true); hands.act("switch"); do("switch")
	if fists: hands.visible = false
	rules.tick(dt, {"fight": play.fallen.danger(), "up": arts.has_method("raised") and arts.raised()})
	if rules.bars.now.life > life: life = rules.bars.now.life
	if play.phase != _phase: _phase = play.phase; fights += int(_phase == "fight")
	if skull: return
	if _loaf > 0.0: var x := minf(_loaf, maxf(_loaf * 0.4, 0.5) * dt); _loaf -= x; life = minf(most, life + x)
	var still := Vector2(v.x, v.z).length() < 0.5
	if still: _stood += dt
	elif _stood > 0.35: _stood = 0.0; rules.moved()
	else: _stood = 0.0
	if rules.unnoticed() and not play.monsters.values().any(func(m: Node) -> bool: return m.aware()): unseen = maxf(unseen, 0.2)      # nobody notices him; whoever already has does not forget him
	_near_t -= dt; if _near_t <= 0.0: _near_t = 0.2; _slipping()
	if input.pressed("swap"): swap()
	flasks.tick(dt); _play_dead(dt)
var flasks: RefCounted                                          # game/flasks.gd
func drink(id: String) -> bool: return flasks != null and flasks.drink(id)
func throw(id: String) -> bool: return flasks != null and flasks.hurl(id)
var _dead_t := 0.0
var _faked := -1                                              # the fight in which he has done it
var _down := false
func _play_dead(dt: float) -> void:                              # Old Habit: USE held in a fight. Whoever moves or strikes is alive after all
	if _down:
		_mercy = maxf(_mercy, 0.1); unseen = maxf(unseen, 0.3); _eye = lerpf(_eye, 0.35, minf(1.0, dt * 8.0))
		if input.move.length() > 0.4 or input.attack or input.pressed("dodge"): _down = false
		return
	_dead_t = _dead_t + dt if hook("playdead") and play.phase == "fight" and input.held("use") else 0.0
	if _dead_t > 0.5 and _faked != fights and rules.bars.pay("dead"): _faked = fights; _dead_t = 0.0; _down = true; for m: Node in play.monsters.values(): if m.aware() and m.hp > 0.0 and m.k.get("tough", 0.0) < 0.8: m.give_up()
func _unarmed() -> bool:                                         # until somebody has thrown him what he was buried with (flag heard_heart, graveyard)
	var t: RefCounted = play.get("tale"); return t != null and play.here == "graveyard" and t.stage("main") < 2 and not t.test("flag:heard_heart")
func _slipping() -> void:                                        # was near one who never knew, and is away again
	for m: Node in play.monsters.values():
		var d: float = m.p.distance_to(p)
		if m.hp <= 0.0 or m.aware() or m.kind == "grave" or m.state == "rise": _slips.erase(m.id); continue
		if d < 6.0: _slips[m.id] = minf(d, _slips.get(m.id, 9.0))
		elif d > 9.0 and _slips.has(m.id): var near: float = _slips[m.id]; _slips.erase(m.id); play.fallen.gives(rules.passed(m.foe(), near), m.p, "slip%d" % m.id)
func _arrive() -> void: if rules: rules.arrive(); ready_hands()
func came_in() -> void: _slips.clear(); _loaf = 0.0; _arrive(); _stood = 0.0; for a: RefCounted in stances.values(): if a != arts: a.enter()      # another place (kit.tell "enter")

func _walk(dt: float) -> void:
	var w: Vector2 = input.move if play.phase != "over" else Vector2.ZERO
	var fast: float = H.speed * (1.0 + kit.s("move")) * arts.speed()
	if sprints: sprints = input.held("dodge") and w.y > 0.3 and arts.speed() > 0.95
	if sprints and _dodge <= 0.0: sprints = rules.bars.pay("sprint", dt); if sprints: fast *= Table.RUN
	var goal := (forward() * w.y + Vector3(cos(yaw), 0, -sin(yaw)) * w.x) * fast * (0.9 if w.y < -0.3 else 1.0)
	var flat := Vector3(v.x, 0, v.z)
	_thrown = maxf(0.0, _thrown - dt); var before := p
	flat = flat.move_toward(goal, dt * (52.0 if goal.length() > 0.1 else 38.0) * (1.0 if ground else 0.35))
	var many := 2.0 if kit.has("twice") else 1.0
	_dodges = minf(many, _dodges + dt * (1.0 + kit.s("ready")) / H.dodge_wait)
	_wants = 0.22 if input.pressed("dodge") else maxf(0.0, _wants - dt)                 # a thumb that was a little early is not ignored
	if _wants > 0.0 and _dodges >= 1.0 and _dodge <= 0.0:
		_wants = 0.0
		_dodge_dir = goal.normalized() if goal.length() > 0.4 else -forward(); _dodge = H.dodge; _dodges -= 1.0; passed.clear(); _shouldered.clear(); _past = 0.0
		_short = 1.0 if rules == null or rules.bars.pay("dodge") else 0.5; sprints = rules != null      # out of breath: half a dodge
		_leap = _over_edge(_dodge_dir); hands.act("dodge"); do("dodge"); play.feel.emit("dodge", 1.0); kit.tell("dodge"); arts.dodged(_dodge_dir)
	if _dodge > 0.0: _dodge -= dt; flat = _dodge_dir * H.dodge_speed * _short * arts.dodge_far() * clampf(_dodge / H.dodge + 0.35, 0.0, 1.0); arts.dodging(dt)
	v.x = flat.x; v.z = flat.z; _shove = _shove.move_toward(Vector3.ZERO, dt * 30.0)
	var s: RefCounted = play.solid
	p = s.move(p, _held_off((v + _shove) * dt), H.r); _bodies(dt)
	for o in play.others.values():                                  # friends give way to each other a little, nobody blocks a door
		if o.alive():
			var d := Vector3(p.x - o.p.x, 0, p.z - o.p.z); var gap := d.length()
			if gap < 0.95 and absf(o.p.y - p.y) < 1.5: p = s.resolve(p + (d / gap if gap > 0.05 else Vector3(cos(yaw), 0, -sin(yaw))) * (0.95 - gap) * minf(1.0, dt * 9.0), H.r)
	if _thrown <= 0.0 and not (_leap and _dodge > 0.0): p = _off_the_edge(p, before)      # also in the air: a stair beside a pit is no way into it
	var f: float = s.floor_at(p)
	if ground and f < p.y and f > p.y - 0.4: _step_y += p.y - f; p.y = f; v.y = 0.0     # down the stairs without hopping
	elif f >= p.y - 0.001:
		if f > p.y + 0.02 and ground: _step_y -= f - p.y
		if not ground and v.y < -4.0: _dip_v += v.y * 0.09; hands.act("land"); play.feel.emit("land", clampf(-v.y / 10.0, 0.2, 1.0))
		p.y = f; v.y = 0.0; ground = true
	else: ground = false; v.y -= 24.0 * dt; p.y += v.y * dt
	if ground and f > -4.0: if s.fits(p, H.r + 0.25) and (not _pits or [Vector3(0.7, 0, 0), Vector3(-0.7, 0, 0), Vector3(0, 0, 0.7), Vector3(0, 0, -0.7)].all(func(d): return s.floor_at(p + d) > -50.0)): safe = p

## Monsters are solid. Walking brings him no closer than Table.near: from there he sees whom he fights; past his shoulder he may squeeze by.
func _solid(m: Node) -> bool: return m.hp > 0.0 and not m.lies() and not m.doomed and (m.state != "rise" or m.kind == "it") and m.low() < p.y + 1.5 and m.low() + m.k.h > p.y + 0.3 and not (m.k.has("fly") and m.state == "strike")
func _near_to(m: Node, d: Vector3, l: float) -> float: var r := Table.touch(m.k); return lerpf(r + 0.08, Table.near(m.k), smoothstep(0.2, 0.75, -d.dot(forward()) / maxf(l, 0.01)))
func _held_off(step: Vector3) -> Vector3:
	if _dodge > 0.0: return step
	for m in play.monsters.values():
		if not _solid(m): continue
		var d := Vector3(p.x - m.p.x, 0, p.z - m.p.z); var l := d.length(); var r := _near_to(m, d, l)
		if l > r + 0.6 or l < 0.05: continue
		var in_ := -step.dot(d / l); var may := maxf(0.0, l - r)
		if in_ > may: step += d / l * (in_ - may)
	return step
func _bodies(dt: float) -> void:                                 # out of whoever has come too close: at once if they touch, gently if he is only too near to be seen
	for m in play.monsters.values():
		if not _solid(m): continue
		var d := Vector3(p.x - m.p.x, 0, p.z - m.p.z); var l := d.length(); var r := Table.touch(m.k)
		if l >= maxf(r, _near_to(m, d, l)): continue
		if _dodge > 0.0:
			_shoulder(m)
			if kit.has("ram"): if l < r and _dodge < dt * 1.5 and _past < 0.25: _dodge += dt; _past += dt                  # through, and out on the other side
			if kit.has("ram") and _dodge > dt: continue
		if l >= r:
			if _dodge <= 0.0: p = play.solid.move(p, d / l * minf(_near_to(m, d, l) - l, dt * 2.2), H.r)
			continue
		var out := d / l if l > 0.02 else -forward(); var way: Vector3 = m.blow.to - m.blow.from if m.state == "strike" else Vector3.ZERO; way.y = 0.0
		if way.length() > 2.5: var w := way.normalized(); var side := d - w * d.dot(w); out = side.normalized() if side.length() > 0.04 else Vector3(-w.z, 0, w.x) * (1.0 if m.id % 2 else -1.0)      # whoever is run over ends beside it, not before it
		var was := p; p = play.solid.move(p, out * minf(r - l + 0.02, dt * 15.0), H.r)
		if p.distance_to(was) < 0.01: p = play.solid.move(p, -out * dt * 15.0 if way.length() > 2.5 else Vector3(-out.z, 0, out.x) * dt * 9.0, H.r)      # a wall behind him: the other way
var _leap := false                                             # this dodge goes straight into a pit; one along its edge does not
func _over_edge(d: Vector3) -> bool: return [1.0, 1.7, 2.4].all(func(l): return play.solid.floor_at(p + d * l) < -50.0) or play.solid.floor_at(p + d * 0.5) < -50.0 and [1.2, 2.0].all(func(l): return play.solid.floor_at(p + d.rotated(Vector3.UP, 0.4) * l) < -50.0 and play.solid.floor_at(p + d.rotated(Vector3.UP, -0.4) * l) < -50.0)
var _past := 0.0
var _shouldered := {}
func _shoulder(m: Node) -> void:                                 # a dodge pushes the lighter ones aside: there is a way out of every corner
	if _shouldered.has(m.id) or m.k.get("tough", 0.0) >= 0.5: return
	_shouldered[m.id] = true; var d: Vector3 = m.p - p; d.y = 0; var side := d - _dodge_dir * d.dot(_dodge_dir)
	side = side.normalized() if side.length() > 0.05 else Vector3(-_dodge_dir.z, 0, _dodge_dir.x)
	play.claim(m, 0, (side + _dodge_dir * 0.3).normalized() * 1.3, Table.HEAVY, 0.0)
	if not play.link.is_host(): m._nudge += side * 0.8
## Nobody walks into a pit: it holds him like a wall. A blow, a push or a dodge may still send him down.
func _off_the_edge(q: Vector3, from: Vector3) -> Vector3:
	if _pits_of != play.path.size() + play.seed_ * 100: _pits_of = play.path.size() + play.seed_ * 100; _pits = play.room.hgt.has(Room.PIT)
	if not _pits or play.solid.floor_at(from) < -50.0: return q
	var a := Vector2(q.x, q.z); var tx := floori(a.x / Room.TILE); var tz := floori(a.y / Room.TILE); var r: Dictionary = play.room
	for i in 2:
		for z in range(tz - 1, tz + 2):
			for x in range(tx - 1, tx + 2):
				if x < 0 or z < 0 or x >= r.w or z >= r.h or r.hgt[z * r.w + x] > -50.0: continue
				var b := Rect2(x * Room.TILE, z * Room.TILE, Room.TILE, Room.TILE); var n := a.clamp(b.position, b.end); var l := a.distance_to(n)
				if l >= EDGE: continue
				if l > 0.001: a = n + (a - n) / l * EDGE
				else: a = Vector2(from.x, from.z); break
	var o: Vector3 = play.solid.resolve(Vector3(a.x, q.y, a.y), H.r)
	return o if play.solid.floor_at(o) > -50.0 else from
const EDGE := 0.16
var _pits := true
var _pits_of := -1
## A place to land on that nobody else stands on, on my side of whoever stands there
func beside(q: Vector3) -> Vector3:
	for i in 3:
		for m in play.monsters.values():
			if m.hp <= 0.0 or m.doomed or m.k.has("fly") or absf(m.p.y - q.y) > 1.5: continue
			var d := Vector3(q.x - m.p.x, 0, q.z - m.p.z); var r := Table.near(m.k)
			if d.length() >= r - 0.05: continue
			var mine := Vector3(p.x - m.p.x, 0, p.z - m.p.z); var way := d.normalized() if d.length() > r * 0.5 else mine.normalized() if mine.length() > 0.1 else -forward()
			var o: Vector3 = play.solid.resolve(Vector3(m.p.x, q.y, m.p.z) + way * r, H.r); var f: float = play.solid.floor_at(o)
			if absf(f - q.y) < 1.5: q = Vector3(o.x, f, o.z)
	return q

func fly(to: Vector3, secs: float, high: float, then: Callable) -> void: _fly = {"from": p, "to": to, "t": 0.0, "all": secs, "high": high, "then": then}
func _flying(dt: float) -> void:
	_fly.t += dt; var k: float = minf(1.0, _fly.t / _fly.all); p = _fly.from.lerp(_fly.to, k); p.y += sin(PI * k) * _fly.high; v = Vector3.ZERO; ground = false
	if k >= 1.0:
		var then: Callable = _fly.then; _fly = {}; p.y = maxf(p.y, play.solid.floor_at(p)); ground = true; _dip_v -= 1.2; play.feel.emit("land", 1.0); then.call()

func push(dir: Vector3, own := false) -> void:
	if not own: dir *= maxf(0.0, 1.0 - kit.s("firm")); if dir.length() < 0.3: return
	_shove = (_shove + dir).limit_length(11.0); if not own: _thrown = 0.45
func shake(k: float) -> void: _shake = maxf(_shake, k)
func _drown() -> void:                                          # out again, on his feet and still: whoever came back in the air and moving fell again at once
	place(safe, yaw); ground = true; _shove = Vector3.ZERO; _thrown = 0.0; _dodge = 0.0; _leap = false; play.look.fade = 0.8; hurt(Table.DROWN, Vector3.ZERO, true)

## Turns a little towards whom the blade could reach, and steps closer
func reach_for(reach: float) -> void:
	var dt: float = play.dt; var t: Node = play.aimed(eye(), aim(), reach + 1.6, 32.0)
	if t == null: return
	var d: Vector3 = t.p - p; var help := 1.0 if _looks > 0.15 else 0.35                 # his own hand comes first
	yaw = rotate_toward(yaw, atan2(-d.x, -d.z), dt * 1.8 * help)
	if t.k.h > 1.9 and absf(d.y) < 1.0 and _looks > 0.15: pitch = move_toward(pitch, clampf(atan2(t.k.h * 0.62 - H.eye, Vector2(d.x, d.z).length()), 0.0, 0.5), dt * 0.5)      # a tall one: up to where it bites
	if Vector2(d.x, d.z).length() > Table.near(t.k) + 0.1 and input.move.y > -0.3 and arts.swing > 0.0: p = _off_the_edge(play.solid.move(p, _held_off(forward() * 2.6 * dt), H.r), p)

# ------------------------------------------------------------------ giving
## One hit of this hero: everything that changes it, shown here at once, claimed at the end of the frame. dir: the push, longer = harder
func strike(m: Node, dmg: float, dir: Vector3, bits_ := 0, src := "attack", echo := false) -> int:
	if m.hp <= 0.0 or m.doomed or m.state == "rise" or m.lies(): return 0
	var spell := src if arts.OWN.has(src) else ""; if spell != "": src = arts.OWN[spell]; if rules: dmg *= rules.power(Arms.spell(spell).skill)      # a spell counts under its button, and learns by its own skill
	elif rules: dmg *= rules.power()
	var hid: bool = not m.aware(); if hid: _hid[m.id] = true
	if rules and src == "attack" and not echo and flasks.coat: var c: Dictionary = flasks.on_blow(); bits_ |= int(c.get("b", 0)); if c.has("steal"): heal(most * c.steal * 0.25)
	var d: float = dmg * kit.power(src) * kit.vs(m, m.p.distance_to(p)); var how := ""
	if src == "attack":
		if kit.next > 0.0: d *= 1.0 + kit.next; kit.next = 0.0; how = "crit"
		if not echo: bits_ |= kit.bits()
	if kit.has("verdict") and m.state == "stun": d *= 1.5
	if not m.aware(): d *= Table.UNAWARE; how = "crit"
	if randf() < kit.s("crit") and dmg > 1.0: d *= 2.0 + kit.s("luckier"); how = "crit"
	var k: float = m.takes(p, bits_, d)
	if k > 1.2: how = "crit"
	elif k < 0.7: how = "block"
	d = maxf(1.0, d * k * play.late()); var n := roundi(d); dealt_by[src] = dealt_by.get(src, 0) + n; far_sum += Vector2(m.p.distance_to(p) * n, n)
	if bits_ & Table.HEAVY and dir == Vector3.ZERO: var out: Vector3 = m.p - p; out.y = 0.0; dir = out.normalized() * 0.7      # light and words push too, when they are heavy
	dir *= 1.0 + kit.s("push")
	if hid and hook("silent") and m.k.get("tough", 0.0) < 0.5 and m.rule == "" and m.kind not in ["it", "clerk", "grave", "boulder"]: n = ceili(m.hp); m.hushed = true; play.host._heard_t = 0.0      # One Word Less
	if bits_ & Table.FIRE: m.fire_by_me = 1.0 + kit.s("fire")
	if rules and m.kind != "grave": rules.hit(m.foe(), minf(n, m.hp) / maxf(1.0, m.most), {"skill": Arms.spell(spell).skill, "unseen": hid} if spell != "" else {"unseen": hid})
	m.shown_hit(n, dir, bits_); play.claim(m, n, dir, bits_, kit.s("fire"))
	play.number.emit(m.middle() + Vector3.UP * m.k.h * 0.4, n, how); play.feel.emit("hit", clampf(d / 40.0, 0.2, 1.0)); _stop = maxf(_stop, 0.045 if d < 30.0 else 0.08)
	if d > 30.0: shake(clampf(d / 150.0, 0.15, 0.5))
	play.flash("crit" if how == "crit" else "block" if how == "block" else "hit", m.middle() - (m.p - p).normalized() * m.k.r * 0.8, m.middle(), clampf(d / 40.0, 0.4, 1.5))
	if kit.has("casket") and bits_ & Table.FIRE or (kit.has("casket") and m.on(Table.ON.burns)): heal(minf(d * 0.12, 5.0), true, true)
	if bits_ & Table.SPARK and not echo:
		var from: Vector3 = m.middle(); var seen := {m.id: true}
		for i in 2:
			var q: Node = play.shots.nearest(from, 5.0, seen)
			if q == null: break
			seen[q.id] = true; play.flash("spark", from, q.middle(), 1.0, true); strike(q, dmg * 0.4, Vector3.ZERO, bits_ & ~(Table.SPARK | Table.HEAVY | Table.STUN), "item", true); from = q.middle()
	if src == "attack" and not echo: kit.pow.landed(m, n)
	if m.doomed: play.killed(m)
	return n

var _hid := {}                                                  # whom he struck without having been noticed

## Everybody within r of a place. Returns whom it met.
func area(at: Vector3, r: float, dmg: float, bits_: int, src: String, show := "burst") -> Array:
	var o := []; play.flash(show, at, at, r, true)
	for m in play.monsters.values():
		if m.hp <= 0.0 or m.doomed or Vector2(m.p.x - at.x, m.p.z - at.z).length() > r + m.k.r * 0.7 or absf(m.p.y - at.y) > 2.6: continue
		if not play.solid.sees(at + Vector3.UP * 0.8, m.middle()): continue
		var d: Vector3 = m.p - at; d.y = 0; o.append(m); strike(m, dmg, d.normalized() if d.length() > 0.2 else forward(), bits_, src)
	play.smash_near(at, r * 0.8)
	return o

func heal(x: float, own := false, fire := false) -> float:      # own: the giver has counted his bonus already. Returns what was really gained
	if not alive() or (kit.has("casket") and not fire): return 0.0
	if not own: x *= 1.0 + kit.s("heal")
	var over := maxf(0.0, life + x - most); var was := life; life = minf(most, life + x); if rules and x < most * 0.9: _loaf = minf(_loaf + rules.longer(life - was), most * 0.3)
	if over > 0.0 and kit.has("plate"):
		_plate += over
		if _plate > 6.0:
			var m: Node = play.shots.nearest(eye(), 9.0); var n := _plate; _plate = 0.0               # first: the blow may heal again
			if m: play.flash("spark", eye() - Vector3.UP * 0.3, m.middle(), 0.6, true); strike(m, n * 2.0, Vector3.ZERO, 0, "item")
	return life - was
var _plate := 0.0

# ------------------------------------------------------------------ taking
## Says whether it reached him. deep: nothing helps. who: the monster, shot: what it threw
func hurt(dmg: float, from: Vector3, deep := false, who: Node = null, shot := {}) -> bool:
	warded = false
	if not alive() or play.phase == "over" or (who and who.doomed): return false
	if not deep:
		if safe_now(): play.feel.emit("miss", 1.0); return false
		if halo > 0.0: halo = 0.0; play.flash("block", eye(), from, 1.0, true); play.feel.emit("block", 0.6); return false
		if arts.block(from, who, shot, dmg): warded = true; return true
		dmg *= arts.soft; arts.soft = 1.0
		if kit.pow.saves(): return false
	dmg = maxf(dmg * (1.0 - Gear.TOUGHEST), kit.pow.eased(dmg) * (1.0 - minf(Gear.TOUGHEST, kit.s("hide")))); if _mercy > 0.0 and not deep: dmg *= 0.5
	if dmg <= 0.0: return false
	_mercy = Table.MERCY; var by: String = who.kind if who else "the floor"
	var g := minf(guard, dmg); guard -= g; dmg -= g; life -= dmg; hurt_by[by] = hurt_by.get(by, 0.0) + dmg; play.last_blow = by; var how := by + ("." + str(who.blow.get("what", shot.get("kind", "?"))) if who else ""); hurt_how[how] = hurt_how.get(how, 0.0) + dmg
	do("hurt"); hands.act("hurt"); shake(1.0); play.look.pain = minf(1.0, play.look.pain + 0.25 + dmg * 0.012)
	if from != Vector3.ZERO: _roll += 0.06 * signf((from - p).dot(Vector3(cos(yaw), 0, -sin(yaw))))
	play.feel.emit("hurt", dmg / 30.0); play.hurt_from.emit(from, dmg)
	if rules: rules.bars.hurt(); if who: rules.wounded(who.foe(), minf(dmg, life + dmg))
	kit.tell("hurt"); kit.pow.hurt(dmg + g, who)
	if life <= 0.0:
		if kit.pow.dies(): life = most * 0.3; _mercy = 1.0; play.look.flash = 0.5; return true
		var n: int = fights if rules else play.step()
		if kit.has("opinion") and _refused != n:
			_refused = n; life = most * 0.35; _mercy = 1.0; play.look.flash = 0.6; play.said.emit("No")
			var hard_ := hook("notoday"); area(p, 5.0 if hard_ else 3.5, 20.0, Table.HEAVY | (Table.STUN | Table.LONG if hard_ else 0), "item", "nova")
			if hard_ and "notches" in arts: arts.light(5)
		else: die()
	return true

func die() -> void:
	if kit.has("lastword"): area(p, 5.0, 160.0, Table.HEAVY, "item", "burst")
	arts.stop(); life = 0.0; guard = 0.0; skull = true; lying = 0.0; rising = 0.0; held = {}; _fly = {}; _dodge = 0.0; _eye = H.eye; v = forward() * 2.0 + Vector3.UP * 2.0; _spin = 7.0; hands.show_hands(false); hands.visible = false
	cam.position = p + Vector3.UP * H.eye; play.feel.emit("death", 1.0); play.link.tell("fell", [play.last_blow])

func grow(share: float, at: Variant = null) -> void:             # the body comes back
	if at is Vector3: p = at
	if waiting or skull: p = beside(p)
	skull = false; waiting = false; life = maxf(1.0, most * share); _mercy = 1.0; hands.visible = true; hands.show_hands(true); v = Vector3.ZERO; p.y = maxf(p.y, play.solid.floor_at(p)); pitch = 0.0; play.look.flash = 0.5; do("grow"); play.feel.emit("grow", 1.0)

func swallowed(by: int) -> void: arts.stop(); held = {"by": by, "t": 3.0, "tick": 0.0, "bit": 0.0}; _fly = {}; _dodge = 0.0; play.said.emit("Bite it"); play.feel.emit("hurt", 1.0)
func _in_mouth(dt: float) -> void:                               # in ITs mouth: strike from inside, it spits you out sooner
	var m: Variant = play.monsters.get(held.by); held.t -= dt; held.tick -= dt; _swing = maxf(0.0, _swing - dt)
	if m == null or m.hp <= 0.0 or held.t <= 0.0:
		held = {}
		if m != null: p = play.solid.move(m.p, m.forward() * 3.0, H.r); p.y = play.solid.floor_at(p); push(m.forward() * 9.0); _mercy = 0.8
		return
	p = m.p; p.y = m.p.y + 1.6; v = Vector3.ZERO
	if held.tick <= 0.0: held.tick = 0.5; life -= 3.0; play.look.pain = maxf(play.look.pain, 0.5); if life <= 0.0: p = play.solid.move(m.p, m.forward() * 2.5, H.r); p.y = play.solid.floor_at(p); die(); return
	if (input.attack or input.pressed("dodge")) and _swing <= 0.0: _swing = 0.35; hands.act("swing"); strike(m, 26.0, Vector3.ZERO, 0, "item"); held.t -= 0.25; shake(0.4)
	cam.position = m.p + Vector3.UP * m.k.h * 0.5 + m.forward() * m.k.r * 0.75; cam.rotation = Vector3(pitch * 0.5, yaw, sin(held.t * 9.0) * 0.05)

func _lie(dt: float) -> void:                                    # a skull: rolls to rest, looks about, bites
	lying += dt; rising = maxf(0.0, rising - dt * 0.3)
	var by: String = play.carried_by(play.link.me)
	var at := p + Vector3.UP * H.skull_eye
	if by != "" and play.others.has(by):
		var o: Node = play.others[by]; at = o.arm(); p = play.solid.resolve(Vector3(o.p.x, o.p.y, o.p.z), 0.3); v = Vector3.ZERO
	else:
		v.y -= 20.0 * dt; p = play.solid.move(p, v * dt, 0.18); p.y += v.y * dt
		var f: float = play.solid.floor_at(p)
		if f < -50.0: p = safe; v = Vector3.ZERO
		elif p.y < f: p.y = f; v.y = -v.y * 0.35 if v.y < -1.5 else 0.0; v.x *= 0.6; v.z *= 0.6
	_spin = move_toward(_spin, 0.0, dt * 9.0); _swing = maxf(0.0, _swing - dt)
	if input.attack and _swing == 0.0: _swing = 0.6; do("bite"); play.feel.emit("bite", 1.0); play.blow(at, aim(), {"reach": 1.7, "arc": 65.0, "dmg": 11.0 * (5.0 if kit.has("polish") else 1.0), "src": "bite"})
	cam.position = cam.position.lerp(at, minf(1.0, dt * 20.0)); cam.rotation = Vector3(pitch + sin(_spin * 1.4) * 0.5 * minf(_spin, 1.0), yaw, sin(_spin * 2.0) * minf(_spin, 1.0))
	play.look.pain = move_toward(play.look.pain, 0.42, dt)

func _watch(dt: float) -> void:                                  # over the shoulder of a friend
	for o in play.others.values():
		if o.where == play.step():
			var back := Vector3(sin(yaw), 0, cos(yaw)) * 1.8; var from: Vector3 = o.p + Vector3.UP * 1.9; var k: float = play.solid.ray(from, from + back)
			cam.position = cam.position.lerp(from + back * k * 0.9, minf(1.0, dt * 9.0)); cam.rotation = Vector3(pitch, yaw, 0); p = o.p; hands.visible = false
			return

func _head(dt: float, turn: Vector2, speed: float, side: float) -> void:
	_bob += dt * (speed * 1.9 if speed > 0.3 else 0.0)
	if speed > 0.3 and fposmod(_bob, PI) < dt * speed * 1.9: play.feel.emit("step", speed / H.speed)
	_dip_v += (-_dip * 190.0 - _dip_v * 19.0) * minf(dt, 0.03); _dip += _dip_v * minf(dt, 0.03)
	_step_y = lerpf(_step_y, 0.0, minf(1.0, dt * 13.0)); _shake = maxf(0.0, _shake - dt * 5.0); _stop = maxf(0.0, _stop - dt)
	_roll = lerpf(_roll, -side * 0.016 + turn.x * 0.12, minf(1.0, dt * 9.0)); if not _down: _eye = lerpf(_eye, H.eye, minf(1.0, dt * 6.0))
	_fov = lerpf(_fov, 7.0 if _dodge > 0.0 or not _fly.is_empty() else 1.5 * speed / H.speed, minf(1.0, dt * 11.0)); play.look.fov = 60.0 + _fov - (hands.narrow if "narrow" in hands else 0.0)      # a drawn bow looks closer
	var w := clampf(speed / H.speed, 0.0, 1.0)
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	cam.position = p + Vector3.UP * (_eye + _step_y + _dip - absf(sin(_bob)) * 0.045 * w - (0.16 * sin(PI * _dodge / H.dodge) if _dodge > 0.0 else 0.0)) + right * cos(_bob) * 0.02 * w
	cam.rotation = Vector3(pitch + _dip * 0.35 + 0.02 * _shake * sin(_shake * 40.0), yaw, _roll + 0.03 * _shake * sin(_shake * 31.0))
	if hands.has_method("gauge"): hands.gauge(arts.gauge())
	hands.move(speed, _bob, turn, v.y if not ground else 0.0, dt * (0.12 if _stop > 0.0 else 1.0))
	play.look.pain = move_toward(play.look.pain, 0.25 * clampf(1.0 - life / most * 3.0, 0.0, 1.0), dt * 1.3)
