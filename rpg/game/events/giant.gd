extends "res://game/events/scene.gd"
## A giant asleep on what he was given. Six things lie about him: each is worth something to everybody and each is a noise. What a noise leaves behind stays, the rest of it dies away: patience is worth a piece or two.
## Who runs near him or strikes something is heard as well. At 1 he gets up, and then what lies there has to be earned.
const Shape := preload("res://dark/events/shape.gd")
const Sleeper := preload("res://dark/events/sleeper.gd")
const PIECES := [                                                # what, where, gold, a card [why, luck], how loud
	{"look": "pile", "at": Vector3(-1.75, 0, 1.25), "gold": 9, "loud": 0.12}, {"look": "cup", "at": Vector3(1.55, 0, 1.55), "gold": 7, "loud": 0.10}, {"look": "pile", "at": Vector3(2.15, 0, 0.25), "gold": 9, "loud": 0.12},
	{"look": "idol", "at": Vector3(-2.2, 0, 0.0), "gold": 0, "card": ["item", 1.0], "loud": 0.19}, {"look": "cup", "at": Vector3(0.25, 0, 2.15), "gold": 7, "loud": 0.10}, {"look": "crownlet", "at": Vector3(-0.72, 0.42, 1.02), "gold": 0, "card": ["item", 2.0], "loud": 0.32}]
const WORDS := {"pile": "Take the coins", "cup": "Take the cup", "idol": "Take the little god", "crownlet": "Take the crown"}
const FADES := 0.085                                            # of the noise in the air, a second
const UP := 1.7
var taken := 0                                                  # one bit each
var stays := 0.0
var air := 0.0
var how := 0                                                    # 0 sleeps, 1 gets up, 2 has got up
var giant: Node3D
var _nodes: Array[Node3D] = []
var _t := 0.0
var _feet := {}
var _most := 0.0
var _lift := -1

func radius() -> float: return 2.5
func walls(so: RefCounted) -> void: super(so); wall(Vector3(0, 0, -0.25), 1.42, 0.6); wall(Vector3(0, 0, -0.75), 1.0, 2.2, -2)
func build() -> bool:
	if giant: return true
	if play.bare:
		giant = play.bare.figure(); add_child(giant); giant.setup(5)
		for q in PIECES: var f: Node3D = play.bare.figure(); add_child(f); _nodes.append(f)
		return true
	giant = Sleeper.new(); giant.setup(5, 1.12); giant.position = Vector3(0, 0.26, -0.72); add_child(giant); giant.add_to_group("dark_bodies")
	var h := Shape.body("hoard", 64.0, 0.0); h.position.z = -0.25; add_child(h)
	for i in PIECES.size(): var q: Dictionary = PIECES[i]; var n := Shape.body(q.look, 64.0, 0.0); n.position = q.at; n.rotation.y = i * 1.3; add_child(n); _nodes.append(n)
	return true
func enter() -> void: lamp(Vector3(-1.1, 1.0, 2.0), Color(1.0, 0.62, 0.24), 3.6, 4.6, false); lamp(Vector3(1.5, 0.8, 0.9), Color(1.0, 0.62, 0.24), 2.4, 3.8, false)
func noise() -> float: return stays + air
func count() -> int: return range(PIECES.size()).reduce(func(n, i): return n + (taken >> i & 1), 0)
func state() -> Array: return [taken, roundi(stays * 100), roundi(air * 100), how]
func hear(s: Array) -> void:
	if s.size() < 4: return
	var w := Pack.whole(s[0]) & 63
	for i in PIECES.size(): if w >> i & 1: _gone(i)
	taken = taken | w; stays = clampf(Pack.num(s[1]) * 0.01, 0.0, 3.0); air = clampf(Pack.num(s[2]) * 0.01, 0.0, 3.0); _be(maxi(how, clampi(Pack.whole(s[3]), 0, 2)))
func _be(h: int) -> void:
	if h == how: return
	how = h; _t = 0.0
	if how == 1: sound("boulder_curl", at, 3.0, 0.7); play.feel.emit("monster", 1.0); play.shake_near(at, 0.8)
	if how == 2: solid.remove(-2); if giant: giant.visible = false
func _gone(i: int) -> void: if i < _nodes.size(): _nodes[i].visible = false
func tick(dt: float) -> void:
	super(dt); _t += dt; var n := clampf(noise(), 0.0, 1.0)
	if how == 0 and play.phase == "clear":
		if far(at) < 6.5: say("He was paid to carry it. He has stopped carrying", "seen")
		if n > 0.38 and _most <= 0.38: say("His breath stops. It goes on"); sound("clerk_breath", at, 5.0, 0.7)
		if n > 0.72 and _most <= 0.72: say("One eye is open. It counts"); sound("boulder_curl", at, -3.0, 0.8)
		_most = n if n > _most else move_toward(_most, n, dt * 0.2)
		if fposmod(clock, 5.4) < dt and n < 0.72: sound("clerk_breath", at + Vector3.UP * 1.5, 2.0, 0.62)
	if play.bare: return
	if how < 2: giant.stir = n; giant.set_state("sit" if how == 0 else "up", clampf(_t / UP, 0.0, 1.0))
	var l := _piece()
	if l != _lift: _lift = l
	for i in _nodes.size(): _nodes[i].position.y = move_toward(_nodes[i].position.y, PIECES[i].at.y + (0.07 + 0.02 * sin(clock * 3.0) if i == _lift else 0.0), dt * 0.5)
func host_tick(dt: float) -> void:
	air = maxf(0.0, air - FADES * dt)
	if how == 1 and _t > UP:
		_be(2)
		if play.phase == "clear": tell(["up"]); fight([["boulder", to(Vector3(0, 0, 1.0)), rotation.y + PI, "armoured", 2.0]]); for m in play.monsters.values(): m.enter("idle"); m.rest = 0.8
	if how != 0 or play.phase != "clear": return
	for h: Dictionary in play.host._real(play.host.heroes()):             # feet
		var was: Vector3 = _feet.get(h.id, h.p); _feet[h.id] = was.lerp(h.p, minf(1.0, dt * 5.0)); var v := was.distance_to(h.p) * 5.0
		if h.p.distance_to(at) < 6.5 and v > 3.6: air += dt * 0.10 * (v / 5.2)
	air = minf(air, 1.2)
	if noise() >= 1.0: _be(1); tell(["wakes"])

func _piece() -> int:
	var best := -1; var bd := 1.75
	for i in PIECES.size(): var d := far(to(PIECES[i].at)) - (0.35 if i == 5 else 0.0); if not taken >> i & 1 and d < bd: bd = d; best = i
	return best
func near() -> Dictionary:
	var i := _piece() if how != 1 else -1
	return {"ask": ["take", i], "words": WORDS[PIECES[i].look], "icon": "trade"} if i >= 0 else {}
func asked(from: String, a: Array) -> void:
	match Pack.text(Pack.at(a, 0), 8):
		"take":
			var i := clampi(Pack.whole(Pack.at(a, 1)), 0, PIECES.size() - 1)
			if taken >> i & 1 or how == 1 or play.phase != "clear": return
			taken |= 1 << i
			if how == 0: stays += PIECES[i].loud; air += PIECES[i].loud * 1.3
			tell(["got", i, from])
		"loud": if how == 0: air += 0.35
func deed(_from: String, a: Array) -> void:
	match Pack.text(Pack.at(a, 0), 8):
		"got":
			var i := clampi(Pack.whole(Pack.at(a, 1)), 0, PIECES.size() - 1); var q: Dictionary = PIECES[i]; var p := to(q.at) + Vector3.UP * 0.3
			_told["got%d" % i] = true; taken |= 1 << i; _gone(i); sound("coin", p, 3.0, 0.8 if q.loud > 0.15 else 1.0)
			if q.loud > 0.15: sound("clang", p, -8.0, 0.7)
			if giant and how == 0 and not play.bare: giant.jerk = 1.0
			if q.gold > 0: gold(q.gold, p)
			if q.has("card"): owe(q.card[0], q.card[1])
			if i == 5 and how == 0: say("It is warm. He has been wearing it in his sleep")
		"wakes": say("He remembers what he was paid for")
		"up": sound("boulder_crash", at)
func blow(_eye: Vector3, _flat: Vector3, _w: Dictionary) -> void: if how == 0 and far(at) < 6.0 and not _told.has("blow%d" % int(clock * 2.0)): _told["blow%d" % int(clock * 2.0)] = true; ask(["loud"])
func over() -> void: if how == 0 and count() > 0: say("He will count it in the morning", "left")

func bot(b: RefCounted, input: Node, dt: float) -> bool:
	if how == 1: return true
	if b._door_t > 30.0 or how == 2 and count() == PIECES.size() or how == 0 and (stays > 0.36 or noise() > 0.8): return false
	var best := -1; var bd := INF
	for i in PIECES.size(): var d := far(to(PIECES[i].at)) + hash([play.link.me, i]) % 3; if not taken >> i & 1 and d < bd: bd = d; best = i
	if best < 0: return false
	if go(b, input, to(PIECES[best].at + Vector3(PIECES[best].at.x, 0, PIECES[best].at.z).normalized() * 0.8), dt, 0.6) and (how == 2 or air < 0.2) and b.rng.randf() < 0.12: b._tap(input, "use")
	return true
