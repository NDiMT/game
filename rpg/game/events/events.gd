extends RefCounted
## What play.gd and host.gd ask about encounters: the scene of this room (or none), and the friend one may have found in one. play.events
const List := preload("res://game/events/list.gd")
const Pack := preload("res://net/pack.gd")
const Ally := preload("res://game/events/ally.gd")
const SCENES := {"chains": preload("res://game/events/chains.gd"), "giant": preload("res://game/events/giant.gd"), "well": preload("res://game/events/well.gd"), "forge": preload("res://game/events/forge.gd")}      # the forge is no encounter, but it is built like one
const SOUNDS := ["chain", "rattle", "hollow_groan", "hollow_draw", "hollow_die", "coin", "clang", "drip", "step_water", "wet", "tread", "boulder_curl", "boulder_crash", "clerk_breath", "slime_heave", "slime_burst", "it_breath", "swing", "hit"]
var play: Node
var scene: Node3D = null
var ally: Node3D = null
func _init(p: Node) -> void: play = p

# ------------------------------------------------------------------ rooms
func plan(s: Dictionary, r: Dictionary) -> Node3D:                # play._make: a scene for a room in the making, or none
	if not SCENES.has(s.get("event", "")): return null
	var n: Node3D = SCENES[s.event].new(); n.name = "Event"; n.plan(play, s, r); return n
func enter(n: Node3D) -> void:
	scene = n
	if scene: while not scene.build(): pass
	if scene:
		var s: Variant = play.get_parent().get("sound"); if s is Node: s.want(SOUNDS, true)
		scene.enter()
func host_enter() -> void:                                       # who came along comes along; on the next floor he does not
	if ally == null: return
	if ally.floor_ != play.spec.floor: play.link.tell("deed", [play.step(), "stays"]); return
	ally.follow()
func befriend(p: Vector3, yaw: float) -> void:                    # host
	_drop(); ally = Ally.new(); play.look.world.add_child(ally); ally.setup(play, p, yaw)
func _drop() -> void:
	if ally: ally.leave(); ally = null

# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	if scene: scene.tick(dt); if play.phase == "go" and scene: scene.over()
	if ally: ally.tick(dt)
func host_tick(dt: float) -> void:
	if scene: scene.host_tick(dt)
	if ally: ally.host_tick(dt)
func state() -> Array: return [scene.state() if scene else null, ally.state() if ally else null]
func hear(x: Variant) -> void:                                   # a guest: what the host's last snapshot says
	var l := Pack.list(x, 2)
	if l.is_empty(): return
	if scene and l[0] is Array: scene.hear(l[0])
	var a := Pack.list(l[1], 6)
	if a.is_empty(): _drop(); return
	if ally == null: befriend(Pack.vec(a), Pack.num(a[3]) * 0.01); ally.visible = true
	ally.hear(a)
func up() -> Array: return ally.up() if ally else []              # host.heroes(): he counts as one more to strike at while he fights

# ------------------------------------------------------------------ hands
func _near() -> Dictionary: return scene.near() if scene and play.phase == "clear" and play.me.alive() else {}
func icon() -> String: return _near().get("icon", "")
func words() -> String: return _near().get("words", "")
func use() -> bool:
	var n := _near()
	if n.is_empty(): return false
	if n.has("no"): scene.say(n.no)
	else: scene.ask(n.ask)
	return true
func blow(eye: Vector3, flat: Vector3, w: Dictionary) -> void: if scene: scene.blow(eye, flat, w)

# ------------------------------------------------------------------ the line
func asked(from: String, a: Array) -> void: if scene and play.link.is_host() and Pack.whole(Pack.at(a, 0), -1) == play.step(): scene.asked(from, a.slice(1))
func deed(from: String, a: Array) -> void:
	if a.size() < 2 or Pack.whole(a[0], -1) != play.step(): return
	if a[1] is String and a[1] == "stays":
		if ally: play.said.emit("\"This is my floor,\" he says"); sound("rattle", ally.p)
		_drop(); return
	if scene: scene.deed(from, a.slice(1))
func bot(b: RefCounted, input: Node, dt: float) -> bool: return scene != null and play.phase == "clear" and scene.bot(b, input, dt)
func sound(n: String, p: Vector3, db := 0.0, rate := 1.0) -> void:
	var s: Variant = play.get_parent().get("sound") if play.get_parent() else null
	if s is Node: s.say(n, p, db, {"rate": rate, "gap": 0.08})
