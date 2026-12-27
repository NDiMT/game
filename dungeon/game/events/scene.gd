extends Node3D
## One encounter in a room, on every machine. The host decides (asked, host_tick) and keeps `state()`, which travels with his snapshots; what happens once ("deed") goes over the line and everybody gives himself what it is worth.
## An own one overrides: RADIUS, plan2 build enter2 tick host_tick state hear near asked deed blow bot
const Room := preload("res://world/room.gd")
const Pack := preload("res://net/pack.gd")
const SOFT := ["urn", "keg", "cover", "coffin", "bones", "candles", "spikes", "wheel"]      # these make room for it
var play: Node
var spec := {}
var room := {}
var at := Vector3.ZERO                                          # its middle; the node stands there and faces the way in with +z
var solid: RefCounted
var clock := 0.0
var _told := {}

func radius() -> float: return 2.2
func plan(play_: Node, s: Dictionary, r: Dictionary) -> void:   # before the walls are asked about: where it stands
	play = play_; spec = s; room = r; at = place(r, radius()); var d: Dictionary = r.doors[0]
	position = at; rotation.y = atan2(d.x - at.x, d.z - at.z)
	r.things = r.things.filter(func(t): return not t.kind in SOFT or Vector2(t.x - at.x, t.z - at.z).length() > radius() + 0.7)
	for i in r.things.size(): r.things[i].id = i                       # a thing's number is its place in the list
	r.liked = r.liked.filter(func(q): return Vector2(q[0] - at.x, q[2] - at.z).length() > radius() + 0.6)
static func place(r: Dictionary, q: float) -> Vector3:           # the best free piece of level floor: away from the doors, near the middle, with little to clear away
	var best := Vector3.INF; var bv := -INF; var c: Vector2 = r.inner.get_center()
	for ix in roundi(r.inner.size.x / 0.75) + 1:
		for iz in roundi(r.inner.size.y / 0.75) + 1:
			var p := Vector2(r.inner.position.x + ix * 0.75, r.inner.position.y + iz * 0.75); var h := Room.height(r, p.x, p.y); var ok := absf(h) < 3.0
			for i in 24:
				if not ok: break
				var a := (i % 12) * TAU / 12.0; var w := p + Vector2(cos(a), sin(a)) * (q + 0.5 if i < 12 else q * 0.5); ok = absf(Room.height(r, w.x, w.y) - h) < 0.02
			if not ok: continue
			var v := -p.distance_to(c) * 0.35; var door_ := 99.0
			for d in r.doors: door_ = minf(door_, p.distance_to(Vector2(d.x, d.z)))
			if door_ < q + 2.0: v -= 20.0
			v += minf(door_, 7.0)
			for t in r.things:
				var far := p.distance_to(Vector2(t.x, t.z)) - q
				if far < 0.7: v -= 0.3 if t.kind in ["bones", "candles", "spikes"] else 1.0 if t.kind in SOFT else 60.0
			if v > bv: bv = v; best = Vector3(p.x, h, p.y)
	return best if best.is_finite() else Vector3(c.x, 0, c.y)
func walls(so: RefCounted) -> void: solid = so
func wall(l: Vector3, r: float, h: float, id := -1) -> void:     # a round body that stops whoever walks and shoots; id below -1: solid.remove(id) takes it away again
	var p := to(l)
	for i in solid._tiles(Rect2(p.x, p.z, 0, 0).grow(r + 0.7)):
		if not solid._rounds.has(i): solid._rounds[i] = []
		solid._rounds[i].append([p.x, p.z, r, at.y, at.y + h, id])
func to(l: Vector3) -> Vector3: return at + Basis(Vector3.UP, rotation.y) * l      # from the scene's own space into the room

func build() -> bool: return true                                # makes a part of its pictures; true when all are there
func enter() -> void: pass
func tick(dt: float) -> void: clock += dt
func host_tick(_dt: float) -> void: pass
func state() -> Array: return []
func hear(_s: Array) -> void: pass
func near() -> Dictionary: return {}                            # what "use" would do from where I stand: {ask: [..], words, icon: a word of play.usable()}
func asked(_from: String, _a: Array) -> void: pass               # host
func deed(_from: String, _a: Array) -> void: pass                # everybody
func blow(_eye: Vector3, _flat: Vector3, _w: Dictionary) -> void: pass      # my own hero has struck
func over() -> void: pass                                        # a door has opened
func bot(_b: RefCounted, _input: Node, _dt: float) -> bool: return false

# ------------------------------------------------------------------ for the scenes
const Glow := preload("res://dark/things/glow.gd")
func lamp(l: Vector3, c: Color, strength: float, reach: float, haze := true) -> int:      # a light of its own, so that one sees from the door what this is about
	return Glow.lamp(play.view.light, to(l), c, strength, reach, 0.6, haze) if not play.bare else 0
func dim(id: int, s: float) -> void: if not play.bare: Glow.power(play.view.light, id, s)
func ask(a: Array) -> void: play.link.tell("act", [play.step()] + a, play.Link.HOST)
func tell(a: Array) -> void: play.link.tell("deed", [play.step()] + a)
func say(t: String, once := "") -> void:
	if once != "" and _told.has(once): return
	_told[once] = true; play.said.emit(t)
func sound(n: String, p: Vector3, db := 0.0, rate := 1.0) -> void: play.events.sound(n, p, db, rate)
func far(p: Vector3) -> float: return Vector2(p.x - play.me.p.x, p.z - play.me.p.z).length() if play.me.alive() else 99.0
func gold(n: int, p: Vector3) -> void: play.me.kit.earn(n); play._coins(p, mini(12, n)); play.feel.emit("gold", 1.0); sound("coin", p)
func owe(why: String, luck: float) -> void: play.due.append({"why": why, "luck": luck}); play._raise(why, luck)
func fight(l: Array) -> void:                                    # host: it comes to blows after all. l: [[kind, place, yaw, rule, how much more life], ...]
	var h: RefCounted = play.host
	if h.phase != "clear": return
	h.count = 0.0; h.door = 0; h._wave_t = 0.0; h.waves_sprung = true
	for w: Array in l: var p: Vector3 = play.solid.resolve(w[1], play.Table.MONSTERS[w[0]].r); p.y = play.solid.floor_at(p); h._new(w[0], p, w[2], w[3], w[4]).enter("rise")
	h.set_phase("fight"); play.link.tell("wake", [0])
func go(b: RefCounted, input: Node, p: Vector3, dt: float, slow := 1.0) -> bool:      # a bot walks there; true when he can use it
	if far(p) < 1.55: b._aim(input, p + Vector3.UP * 0.8, dt); return true
	b._walk(input, p, 0.3, dt); input.move *= slow; return false
