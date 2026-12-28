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
	elif ResourceLoader.exists(BODY): body = load(BODY).new(); alive = true
	else: body = Hero.new()
	add_child(body)
	if alive: var c: Dictionary = load(MAKER).CAST.get(who, {"look": {"body": int(d.get("body", "man") == "woman"), "face": hash(who) % 4}, "wears": "linen"}); body.make(c.look, c.wears)
	else: var c: String = OLD.keys()[hash(who) % 4]; body.setup(OLD[c], c)
func put(spot: String, at_: Vector3, yaw_: float, solid: RefCounted) -> void:
	at = spot; p = at_; home = yaw_; yaw = yaw_; position = p; rotation.y = yaw + PI
	if solid: solid.remove(num); solid.add(num, p, 0.34, 1.8)
func gone(solid: RefCounted) -> void: if solid: solid.remove(num)
func face() -> Vector3: return p + Vector3.UP * (float(body.get("eyes")) if body and body.get("eyes") != null else 1.55)
func tick(dt: float) -> void:
	_t += dt; var me: Node = world.me; var d: Vector3 = me.p - p; var far := d.length(); var spoken: bool = world.with == self
	var to := atan2(-d.x, -d.z); var off := absf(angle_difference(home, to))
	yaw = rotate_toward(yaw, to if spoken or far < 2.2 and off < 1.9 else home, dt * (3.4 if spoken else 1.6)); rotation.y = yaw + PI
	if alive: body.look_at_point(me.eye() if far < 7.0 and absf(angle_difference(yaw, to)) < 1.3 else Vector3.INF); body.pose(0.0, dt)
	else: body.pose(0.0, 0.0, 0.0, dt)
func says(on: bool, mood_ := "calm", act_ := "") -> void:
	mood = mood_; act = act_
	if alive: body.say(on); body.mood({"sad": "sorrow", "afraid": "fear", "angry": "anger", "wry": "dry", "stern": "anger"}.get(mood, mood)); if act != "": body.act({"give": "offer", "laugh": "nod", "listen": "nod"}.get(act, act))
