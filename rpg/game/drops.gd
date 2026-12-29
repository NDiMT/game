extends RefCounted
## What monsters, chests and urns leave on the floor for the hero of this machine alone. Each machine rolls for itself from seed, step, monster and player: nothing travels.
##   list = play.drops   [{key, id, p, seen, t, node}]      fell(monster) spill(place, n, luck, what)      near() -> the one whose card shows, or {}      at_wall() -> the same for the forge's weapons (play.wall)
##   take() wears the near one, the old one melts      buy() a weapon from the wall      leave() the room is left: what lies there melts      wish() for bots: the best one still lying about, or {}
const Gear := preload("res://game/gear.gd")
const Room := preload("res://world/room.gd")
const Foes := preload("res://rules/foes.gd")
const Loot := preload("res://rules/loot.gd")
const APART := 1.25                                             # metres between two of them
const NEAR := 2.3
## how often each kind leaves something, before the number of players; whoever has a rule, and the Executioner, always does
const CHANCE := {"slime": 0.12, "slimelet": 0.04, "bats": 0.06, "imp": 0.18, "hound": 0.15, "watcher": 0.18, "boulder": 0.26, "clerk": 1.0, "hollow": 0.12, "grave": 0.0, "it": 1.0}
const URN := 0.07
var play: Node
var list := []
var total := {"fell": 0, "worn": 0, "melted": 0, "gold": 0, "bought": 0}      # of this run, for the end and for tests
var last := []                                                  # [id put on, id melted or "", gold for it], for the line on the screen
var _had := {}                                                  # keys of this room that have been rolled for
var _gone := {}                                                 # a monster that vanished before one heard of its death: id -> what one needs to know
var _here := 0                                                  # so many fell in this room
var _near := {}
var _wall := -1

func _init(play_: Node) -> void: play = play_
func begin() -> void: total = {"fell": 0, "worn": 0, "melted": 0, "gold": 0, "bought": 0}; list.clear(); last = []

# ------------------------------------------------------------------ falling
func _rng(key: Variant) -> RandomNumberGenerator: var g := RandomNumberGenerator.new(); g.seed = hash([play.seed_, play.path, play.link.me, "drop", key]); return g
static func chance(kind: String, rule: String, players: int) -> float: return 1.0 if rule != "" or CHANCE.get(kind, 0.25) >= 1.0 else CHANCE.get(kind, 0.25) / (0.55 + 0.45 * maxi(1, players))      # more friends, more monsters: everybody still finds as much
func gone(m: Node) -> void: _gone[m.id] = {"id": m.id, "kind": m.kind, "rule": m.rule, "p": m.p, "mid": m.middle()}
func late(id: int) -> void: if _gone.has(id): _fell(_gone[id]); _gone.erase(id)
func fell(m: Node) -> void: _fell({"id": m.id, "kind": m.kind, "rule": m.rule, "p": m.p, "mid": m.middle()})
func _fell(m: Dictionary) -> void:
	if _had.has(m.id) or play.me.rules: return                      # a hollow that got up again has given what it had; the rules pay by the place (lay)
	var g := _rng(m.id); var luck := _luck(); _had[m.id] = true
	if g.randf() >= chance(m.kind, m.rule, play.link.seats.size()): return
	if m.kind == "it": _several(m.p, m.mid, 3, luck + 1.2, g, m.id, 3); return
	_several(m.p, m.mid, 1, luck + (1.6 if m.rule != "" or m.kind == "clerk" else 0.0), g, m.id)
# ------------------------------------------------------------------ with the rules (SYSTEMS.md 6): what lies there follows from the place, the foe and the seed of the game, however often one loads
func lay(m: Node) -> void:                                      # it lies: what it had
	var foe: Dictionary = m.foe(); play.me.rules.killed(foe); gives(play.me.rules.loot(foe), m.p, "", m.middle())
func gives(o: Dictionary, p: Vector3, _what := "", from: Variant = null) -> void:      # {gold, things: [[id, n]]}: gold and small things go into the bag, what one can wear lies there
	if o.is_empty(): return
	if int(o.get("gold", 0)) > 0: play.me.kit.gold += int(o.gold); total.gold += int(o.gold); play._coins(p + Vector3.UP * 0.7, 3 + int(o.gold)); play.feel.emit("gold", 0.6)
	var gear := []
	for t: Array in o.get("things", []):
		if Gear.is_gear(str(t[0])): gear.append(str(t[0]))
		elif play.get("tale"): play.tale.run(["give:%s%s" % [t[0], "*%d" % int(t[1]) if int(t[1]) > 1 else ""]])
		else: play.me.rules.give(str(t[0]), int(t[1]))
	for id: String in gear: put(id, p, from if from is Vector3 else p + Vector3.UP * 0.7)
func chest(id: String, p: Vector3, hard := false) -> void:       # a chest of the place: what it holds besides what the story has put there
	var h: String = play.here; var pl: Dictionary = Foes.place(h); gives(Loot.chest(play.me.rules, h + "/" + id, int(pl.level), float(pl.luck), hard), p)
func _luck() -> float: return 0.35 * float(play.spec.get("luck", 0)) + play.me.kit.s("luck") * 0.6
func spill(p: Vector3, n: int, luck: float, what: Variant) -> void: if not _had.has(what): _had[what] = true; _several(p, p + Vector3.UP * 0.7, n, luck + _luck(), _rng(what), what)
func cleared(p: Vector3) -> void:                               # nobody without luck is lost: a fight that gave nothing gives one thing at its end
	if _here == 0 and play.spec.get("kind", "") in ["fight", "elite"] and not _had.has("last"): spill(p if p.is_finite() else play.me.p, 1, 0.3, "last")
func _several(p: Vector3, from: Vector3, n: int, luck: float, g: RandomNumberGenerator, what: Variant, least := 0) -> void:
	if play.me.rules:                                                # gear:N of the story, an urn: the same find at the same spot
		var pl: Dictionary = Foes.place(str(play.here)); for i in n: put(Loot.gift(play.me.rules, "%s %d %d %d" % [play.here, roundi(p.x), roundi(p.z), i], int(pl.level), least), p, from)
		return
	var had := []
	for i in n:
		var id := ""
		for k in 12:                                                   # not twice the same place on the body
			id = Gear.roll(g, play.cls, "", luck, _level(), [], play.me.kit)
			if not had.has(str(Gear.look(id).slot)): break
		if least > 0 and i == n - 1 and not list.slice(-i if i else list.size()).any(func(d: Dictionary) -> bool: return Gear.look(d.id).rare >= least):
			for k in 60: id = Gear.roll(g, play.cls, "", luck + 0.1 * k, _level(), [], play.me.kit); if Gear.look(id).rare >= least: break
			if Gear.look(id).rare < least: var q := id.split(":"); q[3] = str(least); id = ":".join(q)
		had.append(str(Gear.look(id).slot)); put(id, p, from, str(what) + ":" + str(i))
func _level() -> int: return int(play.spec.get("floor", 0))
func put(id: String, p: Vector3, from: Variant = null, key := "") -> Dictionary:
	var at := spot(p); var d := {"key": key if key != "" else str(list.size()), "id": id, "p": at, "seen": false, "t": 0.0, "node": null, "rare": int(Gear.look(id).rare)}
	list.append(d); total.fell += 1; _here += 1
	if play.bare == null and play.Fx.Look.dark:
		var n: Node3D = load("res://dark/things/drop.gd").make(id); n.position = at; n.rotation.y = atan2(play.me.p.x - at.x, play.me.p.z - at.z); play.view.add_child(n); d.node = n
		if from is Vector3: n.fly(from)
	play.feel.emit("drop", d.rare); play.dropped.emit(d)
	return d

## A place for it: on firm floor one can walk to, apart from the others, from doors, from spikes and from what one uses
func spot(p: Vector3) -> Vector3:
	var me: Vector3 = play.me.p; var turn := fmod(absf(p.x * 7.3 + p.z * 3.1), TAU)
	for far: float in [0.0, 1.3, 2.0, 2.8, 3.8, 5.0, 6.5, 8.5]:
		var n := 1 if far == 0.0 else 10
		for i in n: var q := p + Vector3(cos(turn + i * TAU / n), 0, sin(turn + i * TAU / n)) * far; if _good(q, me, far): q.y = play.solid.floor_at(q); return q
	for far: float in [1.3, 2.2, 3.2, 4.4, 0.0]:                         # it died where nobody comes: it lies before the hero
		for i in 10: var q := me + Vector3(cos(play.me.yaw + PI * 0.5 + i * TAU / 10), 0, -sin(play.me.yaw + PI * 0.5 + i * TAU / 10)) * far; if _good(q, me, 0.0): q.y = play.solid.floor_at(q); return q
	return Vector3(me.x, play.solid.floor_at(me), me.z) if play.solid.floor_at(me) > -50.0 else play.me.safe
func _good(q: Vector3, me: Vector3, far: float) -> bool:
	var y: float = play.solid.floor_at(q)
	if y < -50.0 or y > 50.0 or (far > 0.0 and y > q.y + 2.4): return false
	q.y = y
	if not play.solid.fits(q, 0.42) or list.any(func(d: Dictionary) -> bool: return d.p.distance_to(q) < APART): return false
	if Room.passage_at(play.room, q.x, q.z) >= 0: return false
	for d in play.room.doors: if Vector2(d.x - q.x, d.z - q.z).length() < 1.6: return false
	for t in play.room.things: if t.kind in ["spikes", "stall", "shrine", "chest"] and Vector2(t.x - q.x, t.z - q.z).length() < (1.0 if t.kind == "spikes" else 1.5): return false
	return play.nav.reach(me if play.me.alive() else play.me.safe, q)

# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	_near = {}; _wall = -1; var me: Node = play.me; var best := 9.0
	for d: Dictionary in list: d.t += dt
	if me.alive() and me.held.is_empty():
		var hot := danger(); var wide := 0.62 if hot else 1.45
		for d: Dictionary in list:
			var s := _reach(d.p, wide)
			if d.t > 0.45 and s < best: best = s; _near = d
		var l: Array = play.wall
		for i in l.size():
			if l[i].get("sold", false): continue
			var q: Vector3 = l[i].p; q.y = me.p.y; var s := _reach(q, 1.0); if s > 8.0: continue
			s -= 0.4
			if s < best: best = s; _near = {}; _wall = i
	if _near and not _near.seen: _near.seen = true; play.feel.emit("found", _near.rare)
	for d: Dictionary in list: if is_instance_valid(d.node): d.node.act("near", 1.0 if is_same(d, _near) else 0.0)
func danger() -> bool: return play.phase == "fight" and play.monsters.values().any(func(m: Node) -> bool: return m.hp > 0.0 and m.aware() and m.p.distance_to(play.me.p) < 8.0)
func _reach(p: Vector3, wide: float) -> float:                    # smaller is closer to hand; 9 = out of it
	var d: float = Vector2(p.x - play.me.p.x, p.z - play.me.p.z).length()
	if d > NEAR or absf(p.y - play.me.p.y) > 1.3: return 9.0
	var a := absf(play.side_of(p)) if d > 0.55 else 0.0; return 9.0 if a > wide else d + a * 0.9
func near() -> Dictionary: return _near
func at_wall() -> Dictionary: return play.wall[_wall] if _wall >= 0 and _wall < play.wall.size() else {}

# ------------------------------------------------------------------ taking, buying, leaving
func pick(id: String) -> void:                                   # into the bag; on, if it is better than what he wears there or the place is empty. A weapon is only taken up: which one he fights with he says himself
	var r: RefCounted = play.me.rules; var slot: String = Gear.look(id).slot; var better: bool = slot != "weapon" and Loot.better(r, id); var second: bool = slot == "weapon" and r.sets[1].w == 0
	var u: int = r.give(id); if better: r.wear(u)
	play.Book.see(id); last = [id, "", 0]; play.got.emit(id, ""); play.feel.emit("wear" if better or second else "card", Gear.look(id).rare)
	if play.has_method("keep"): play.keep(1.0)
func wear(id: String) -> int:                                    # puts it on; what the old one was worth
	if play.me.rules: pick(id); return 0
	var me: Node = play.me; var old: String = me.kit.wear(id); var g: int = Gear.melt(old) if old != "" else 0; me.fit(); me.do("switch")
	if id.begins_with("w:") and me.hands.has_method("act"): me.hands.act("switch")
	play.Book.see(id); last = [id, old, g]; if g: me.kit.gold += g; total.gold += g; total.melted += 1
	play.got.emit(id, ""); return g
func take(d := {}) -> bool:
	if d.is_empty(): d = _near
	if d.is_empty() or not list.has(d): return false
	list.erase(d); _near = {}; total.worn += 1; if is_instance_valid(d.node): d.node.take()
	wear(d.id); if play.me.rules == null: play.feel.emit("wear", d.rare)
	return true
func buy() -> bool:
	var w := at_wall(); if w.is_empty(): return false
	if play.me.kit.gold < int(w.price): play.said.emit("%d gold short" % (int(w.price) - play.me.kit.gold)); play.feel.emit("poor", 1.0); return false
	play.me.kit.gold -= int(w.price); w.sold = true; _wall = -1; total.bought += 1; wear(w.id); play.feel.emit("wear", Gear.look(w.id).rare); return true
func leave() -> int:                                             # the door shuts behind him
	var g := 0; for d: Dictionary in list: g += Gear.melt(d.id); total.melted += 1; if is_instance_valid(d.node): d.node.queue_free()
	var n := list.size(); list.clear(); _had.clear(); _gone.clear(); _here = 0; _near = {}; _wall = -1
	if g: play.me.kit.gold += g; total.gold += g
	return g if n else 0
func wish() -> Dictionary:                                       # what a bot should go for
	var best := {}; for d: Dictionary in list: if int(Gear.against(d.id, play.me.kit).up) > 0 and (best.is_empty() or d.p.distance_to(play.me.p) < best.p.distance_to(play.me.p)): best = d
	return best
