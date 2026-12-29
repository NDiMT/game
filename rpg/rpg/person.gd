extends Node3D
## Somebody who can be spoken to: stands where the story puts him, turns his head to whoever comes near and his body when he is spoken to. What he looks like says people/people.gd CAST, the body is dark/people/person.gd.
const Hero := preload("res://art/hero.gd")
const Story := preload("res://rpg/story.gd")
const MAKER := "res://people/people.gd"
const BODY := "res://dark/people/person.gd"                     # a living body; people.gd CAST says how each of them looks
const OLD := {"knight": 0, "ranger": 1, "mage": 2, "cleric": 3}
static var _round := 90000                                       # numbers for world/solid.gd, away from the things of a room
var who := ""
var world: Node
var body: Node3D = null
var alive := false
var p := Vector3.ZERO
var home := 0.0                                                 # the yaw he goes back to; 0 looks along -z
var yaw := 0.0
var at := ""                                                    # his spot
var act := ""
var mood := "calm"
var num := 0
var _t := 0.0

func setup(world_: Node, who_: String) -> void:                   # makes the figure; put() says where
	world = world_; who = who_; name = "Person_" + who; _round += 1; num = _round; _t = float(hash(who) % 100) * 0.1
	var d := Story.person(who)
	if world.bare: body = world.bare.figure()
	elif spare.has(who): body = spare[who]; spare.erase(who); alive = true; add_child(body); _wake_body(); return
	elif ResourceLoader.exists(BODY): body = load(BODY).new(); alive = true
	else: body = Hero.new()
	add_child(body)
	if alive: var c: Dictionary = load(MAKER).CAST.get(who, {"look": {"body": int(d.get("body", "man") == "woman"), "face": hash(who) % 4}, "wears": "linen"}); body.make(c.look, c.wears)
	else: var c: String = OLD.keys()[hash(who) % 4]; body.setup(OLD[c], c)
## The bodies of everybody in the story are made once, under the loading screen (dark/warm.gd), and wait here between two places: a face takes 20 ms, a phone 100
static var spare := {}
static func make_ahead(who_: String, home_: Node) -> void:
	if spare.has(who_) or not ResourceLoader.exists(BODY): return
	var d := Story.person(who_); var b: Node3D = load(BODY).new(); b.visible = false; home_.add_child(b)
	var c: Dictionary = load(MAKER).CAST.get(who_, {"look": {"body": int(d.get("body", "man") == "woman"), "face": hash(who_) % 4}, "wears": "linen"}); b.make(c.look, c.wears); home_.remove_child(b); spare[who_] = b
func give_back() -> void:                                        # his place is thrown away, he is not
	if not alive or spare.has(who) or body == null: return
	body._fresh = 0; remove_child(body); spare[who] = body; body = null
func _wake_body() -> void:
	body._fresh = 0; body.visible = true; body.say(false); body.mood("calm"); body.sit(false); body.idle(""); body.look_at_point(Vector3.INF)
func put(spot: String, at_: Vector3, yaw_: float, solid: RefCounted) -> void:      # stands there at once: nobody sees it
	stop(); at = spot; p = at_; home = yaw_; yaw = yaw_; position = p; rotation.y = yaw + PI; _solid = solid; _body()
func gone(solid: RefCounted) -> void: stop(); _hide(); at = ""; if solid: solid.folk.erase(num)
func _hide() -> void:
	if alive: body._fresh = 0                                     # dark/heroes/hero.gd takes one who is suddenly hidden for dead and leaves his bones
	visible = false
func _body() -> void: if _solid: _solid.folk[num] = [p.x, p.z, 0.32, p.y, p.y + 1.8, num]
func face() -> Vector3: return position + Vector3.UP * (float(body.get("eyes")) if body and body.get("eyes") != null else 1.55 * (body._size if alive else 1.0))

# ------------------------------------------------------------------ on foot
## walk_to(a spot of this place or a point, metres a second, what then: Callable)   leave(exit id or "" the one towards where the story wants him, pace, s to wait first)   follow(on, pace) walks two metres behind the hero   stop()
## world.gd uses them by itself when the story gives somebody another spot; places/*.gd see() may call them for a led scene. Who walks can be stopped with a word.
const AMBLE := 1.15
const WALK := 1.45
const HURRY := 2.3
const RUN := 3.4
var goal := Vector3.INF
var pace := WALK
var v := 0.0                                                    # m a second now
var after := false                                              # follows the hero
var going := {}                                                 # {way, door, t}: he leaves the place
var _then := Callable()
var _solid: RefCounted
var _next := Vector3.INF
var _ask := 0.0
var _wait := 0.0
var _stuck := 0.0
var _side := 0.0
var _glance := 0.0
var _turn_to := NAN
func walking() -> bool: return goal.is_finite() or after or not going.is_empty()
func stop() -> void: goal = Vector3.INF; after = false; going = {}; v = 0.0; _then = Callable(); _wait = 0.0; _stuck = 0.0
func walk_to(to: Variant, pace_ := WALK, then := Callable(), wait := 0.0) -> bool:
	var q: Vector3 = to if to is Vector3 else world.place.at(str(to)); if not q.is_finite(): return false
	stop(); if to is String: at = to; home = world.place.turn(to, yaw)
	else: home = NAN
	goal = q; pace = pace_; _then = then; _ask = 0.0; _wait = wait; return true
func follow(on := true, pace_ := HURRY) -> void: stop(); after = on; pace = pace_; home = NAN
func leave(way := "", pace_ := WALK, wait := 0.0) -> bool:
	var w: Dictionary = world.place.ways.get(way, {}) if way != "" else world.toward(world.spot_of(who).get_slice(".", 0), true); if w.is_empty(): return false
	stop(); var q: Vector3 = world._way_at(w); var d := -1
	if w.letter != "": d = world.Place.number(w.letter); q = world.Room.from_door(world.Room.door(world.room, d), Vector3(0, 0, -0.75))
	goal = q; pace = pace_; _ask = 0.0; _wait = wait; at = ""; home = NAN; going = {"way": w.id, "door": d, "in": false}; return true
func _went(dt: float) -> float:                                  # one step; says how fast
	if after:
		var d: Vector3 = world.me.p - p; if d.length() > 2.6 or goal.is_finite() and d.length() > 1.9: goal = world.me.p
		else: goal = Vector3.INF
	if world.with == self: _wait = maxf(_wait, 0.4)              # somebody speaks to him
	_wait -= dt; var want := 0.0; var to := goal
	if goal.is_finite() and _wait <= 0.0:
		_ask -= dt; var straight: bool = going.get("in", false)
		if straight: _next = goal
		elif _ask <= 0.0 or not _next.is_finite(): _ask = randf_range(0.14, 0.22); _next = world.nav.toward(p, goal, 0.34)
		to = _next; var d := Vector3(to.x - p.x, 0, to.z - p.z); var left := Vector2(goal.x - p.x, goal.z - p.z).length()
		if going and going.door >= 0 and left < 2.6: world.lets_out(going.door)      # it is open before he is there
		if left < (0.8 if going and not straight else 0.12) or left < 0.45 and v < 0.1 and _stuck > 1.0: _there(); return v
		if d.length() < 0.02 and left > 0.5: _stuck += dt; _ask = 0.0      # no way from here
		d = d.normalized() + _round_others(d.normalized(), left); var y := atan2(-d.x, -d.z); var off := absf(angle_difference(yaw, y))
		yaw = rotate_toward(yaw, y, dt * lerpf(3.0, 6.5, clampf(off, 0.0, 1.0))); want = pace * clampf(1.25 - off * 0.9, 0.0, 1.0) * (1.0 if after or going else clampf(left / 0.9, 0.22, 1.0))
	v = move_toward(v, want, dt * (3.2 if want > v else 5.0))
	if v < 0.01: return 0.0
	var was := p; var f := Vector3(-sin(yaw), 0, -cos(yaw)) * v * dt; _solid.but = num; p = _solid.move(p, f, 0.26); _solid.but = 0
	var fl: float = _solid.floor_at(p); if absf(fl) < 50.0: p.y = move_toward(p.y, fl, dt * 4.0)
	var made := Vector2(p.x - was.x, p.z - was.z).length(); _stuck = _stuck + dt if made < v * dt * 0.3 else maxf(0.0, _stuck - dt * 2.0)
	if _stuck > 0.8 and _side == 0.0: _side = 1.0 if randf() < 0.5 else -1.0
	elif _stuck <= 0.0: _side = 0.0
	if _stuck > 5.0: p = goal if not world._sees(goal) and not world._sees(p) else p; _there(); return 0.0      # better wrong than walking against a wall for ever
	position = p; _body(); return made / maxf(dt, 0.001)
func _round_others(d: Vector3, left: float) -> Vector3:            # keeps out of the way of others and of the hero, to the right as people do
	var r := Vector3(-d.z, 0, d.x); var o := r * _side * 0.9
	if left < 0.8: return o
	for q: Array in _solid.folk.values() + [[world.me.p.x, world.me.p.z, 0.4, 0.0, 0.0, 0]]:
		if q[5] == num: continue
		var e := Vector3(q[0] - p.x, 0, q[1] - p.z); var far := e.length(); if far > 1.5 or far < 0.01 or e.dot(d) < 0.0: continue
		var s := e.dot(r); o += r * (-1.0 if s > 0.0 else 1.0) * (1.5 - far) * (0.9 if absf(s) < 0.7 else 0.2)
	return o
func _there() -> void:                                           # he has come where he wanted to be
	if going:
		if going.door >= 0 and not going["in"] and world.lets_out(going.door): going["in"] = true; goal = world.Room.from_door(world.Room.door(world.room, going.door), Vector3(0, 0, 3.6)); return
		var w: Dictionary = going; gone(_solid); world.left(who, w); return
	goal = Vector3.INF; _stuck = 0.0; var c := _then; _then = Callable(); if c.is_valid(): c.call()
func tick(dt: float) -> void:
	_t += dt; var me: Node = world.me; var d: Vector3 = me.p - p; var far := d.length(); var spoken: bool = world.with == self or world.reading == "shop" and world.dealing == who; var to := atan2(-d.x, -d.z)
	var went := _went(dt) if walking() or v > 0.0 else 0.0; if not visible: return
	if not goal.is_finite() and v < 0.05 or _wait > 0.0:
		var h := home if is_finite(home) else yaw; var off := absf(angle_difference(h, to))
		var t := to if spoken or far < 2.2 and off < 1.9 else h; yaw = rotate_toward(yaw, t, dt * (3.4 if spoken else 1.9 if absf(angle_difference(yaw, t)) < 1.2 else 3.2))
	rotation.y = yaw + PI; _glance -= dt; if _glance < -2.5 and went > 0.3: _glance = randf_range(1.0, 2.2)      # who walks looks where he goes, and at one now and then
	var sees_: bool = far < 7.0 and absf(angle_difference(yaw, to)) < 1.3 and (went < 0.3 or _glance > 0.0)
	if alive: body.look_at_point(me.eye() if sees_ or spoken else eyes_on); body.pose(went / body._size, dt)
	else: body.pose(went, 0.0, 0.0, dt)
var eyes_on := Vector3.INF                                         # where he looks when nobody is near: places may set it
func says(on: bool, mood_ := "calm", act_ := "") -> void:
	mood = mood_; act = act_
	if alive: body.say(on); body.mood({"sad": "sorrow", "afraid": "fear", "angry": "anger", "wry": "dry", "stern": "anger"}.get(mood, mood)); if act != "": body.act({"give": "offer", "listen": "nod"}.get(act, act))
