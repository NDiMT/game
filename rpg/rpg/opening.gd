extends Node3D
## The first six minutes where no thumb helps: in the coffin, out of it, the mourners (scene "beginning"), and the eye that goes into the sky (scene "look_up", rpg/ui/sky.gd). places/graveyard.gd hands see() and tick() on to here.
const Ground := preload("res://dark/places/graveyard/ground.gd")
const Coffin := preload("res://dark/places/graveyard/coffin.gd")
const BODY := "res://dark/people/person.gd"
const U := Vector3.UP
const LYING := Vector3(0, 0.335, 0.70)                           # the eye, from the middle of the grave
const SITTING := Vector3(0, 1.05, 0.20)
const OUT := Vector3(0.98, 0, 1.62)                              # where he stands when he has climbed out
## the hands on his own body: [middle of the fist, where the thumb points, where the back of the grip looks], body standing, front = +z
const HANDS := {
	"laid": {"r": [Vector3(-0.045, 1.10, 0.150), Vector3(0.75, 0.55, 0.25), Vector3(0.55, -0.80, 0.25)], "l": [Vector3(0.045, 1.05, 0.175), Vector3(-0.75, 0.55, 0.25), Vector3(-0.55, -0.80, 0.25)]},
	"ready": {"r": [Vector3(-0.075, 1.47, 0.175), Vector3(0.95, 0.10, 0.30), Vector3(0.0, 1.0, 0.45)], "l": [Vector3(0.070, 1.08, 0.165), Vector3(-0.75, 0.55, 0.25), Vector3(-0.55, -0.80, 0.25)]},
	"knock": {"r": [Vector3(-0.050, 1.50, 0.285), Vector3(0.95, 0.10, 0.10), Vector3(0.0, 1.0, 0.25)], "l": [Vector3(0.070, 1.08, 0.165), Vector3(-0.75, 0.55, 0.25), Vector3(-0.55, -0.80, 0.25)]},
	"push": {"r": [Vector3(-0.185, 1.42, 0.265), Vector3(0.90, -0.15, 0.10), Vector3(0.0, -0.30, 1.0)], "l": [Vector3(0.150, 1.40, 0.225), Vector3(-0.90, -0.05, 0.10), Vector3(0.0, -0.25, 1.0)]}}
static var now: Node3D                                            # that of the place he is in
var world: Node
var c := Vector3.ZERO                                             # the middle of the grave, on the ground
var coffin: Node3D
var body: Node3D
var _on := false                                                  # my eye, not his
var t := 0.0
var _beat := -1
var _since := 0.0
var _n := 0
var _knock := 9.0
var _blow := []                                                   # when the hammer falls
var _jolt := 0.0
var _push := 0.0                                                  # how far the lid is up, 0..1
var _over := -1.0                                                 # s since it went over the edge
var _sit := 0.0
var _climb := 0.0
var _yaw := 0.0
var _pitch := 0.0
var _hand := {}
var _lamp := -1
var _shook := Vector3.ZERO
var _fov := 56.0
var _skins := {}                                                  # his own skin with a fist, with flat hands

static func set_up(world_: Node) -> void:                          # places/graveyard.gd ready()
	if world_.bare: return
	if is_instance_valid(now) and now.world == world_: now.free()
	now = load("res://rpg/opening.gd").new(); now.world = world_; world_.view.add_child(now); now._begin()
func _begin() -> void:
	c = Ground.middle(world.room); coffin = Coffin.new(); add_child(coffin); coffin.position = c; coffin.setup(world.view._d.build.stone); coffin.lid(PI * 0.97, 1.0)
func _sound(n: String, at := Vector3.INF, db := 0.0, o := {}) -> void:
	var m := world.get_parent(); var s: Node = m.get("sound") if m else null
	if s: if at.is_finite(): s.say(n, at, db, o) 
	else: s.say(n, null, db, o)
func _lie_down() -> void:                                         # his own body: what he sees of himself
	_on = true; t = 0.0; coffin.lid(0.0); _hand = HANDS.laid.duplicate(true); _yaw = 0.0; _pitch = deg_to_rad(47)
	body = load(BODY).new(); var lay := Node3D.new(); lay.basis = Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)); lay.position = c + Vector3(0, 0.235, -0.97); add_child(lay); lay.add_child(body)
	var l: Dictionary = world.tale.made.get("look", {}).duplicate() if world.tale.made.get("look") is Dictionary else {"body": 1 if str(world.tale.made.get("body", "man")) == "woman" else 0, "face": 0}; l.hair = ""; l.beard = 0; l.tall = 1.0; body.make(l, "linen"); _fists()
	_lamp = world.view.light.lamp(c + Vector3(0.24, 0.48, 0.10), Color(1.0, 0.56, 0.24), 0.0, 1.6, false, 0.5, false); world.me.p = c + OUT; world.look.fade = 1.0
func _fists() -> void:                                            # knuckles to knock with, flat hands to push with
	var F: GDScript = body.Flesh; var l: Dictionary = body.look.duplicate(); l.cap = false
	for k: String in ["knock", "push"]: l.fists = Vector2(1.12, 0.3) if k == "knock" else Vector2(0.10, 0.10); body.skin.mesh = F.body(l, body._bare, true, 0.14); _headless(body.skin); _skins[k] = body.skin.mesh
	body.hair.visible = false
static func _headless(m: MeshInstance3D) -> void:
	if m.mesh == null: return
	var o := ArrayMesh.new()
	for k in m.mesh.get_surface_count():
		var a: Array = m.mesh.surface_get_arrays(k); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var keep := PackedInt32Array()
		for i in range(0, ix.size(), 3): if maxf(v[ix[i]].y, maxf(v[ix[i + 1]].y, v[ix[i + 2]].y)) < 1.50: keep.append_array([ix[i], ix[i + 1], ix[i + 2]])
		if keep.is_empty(): continue
		a[Mesh.ARRAY_INDEX] = keep; o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, m.mesh.surface_get_format(k) & ~((1 << Mesh.ARRAY_MAX) - 1))
	m.mesh = o

# ------------------------------------------------------------------ what the scene asks for
func see(scene: String, beat: int) -> float:
	if scene == "look_up": return _stars(beat)
	if scene != "beginning": return 0.0
	_beat = beat; _since = 0.0
	match beat:
		0: _lie_down(); _blow = [1.05, 1.75, 2.75, 3.35]; return 3.9
		5: return 1.5
		11: _over = 0.0; _push = 1.0; _sound("stuck", c, 2.0); return 7.6
		14: _go_away(); return 8.4
	return 0.0
func _go_away() -> void:                                          # faster than people leave a funeral; the Dean last, and she looks back
	var l := {"tobit": [0.0, 2.3], "josse": [0.6, 1.95], "odo": [1.3, 1.6], "wenna": [2.0, 1.45]}
	for w: String in l: if world.people.has(w): world.people[w].leave("to_town", l[w][1], l[w][0])
	if not world.people.has("dean"): return
	var d: Node3D = world.people.dean
	d.walk_to(world.place.at("dean_stands") + Vector3(1.9, 0, -3.4), 1.35, func() -> void: d.home = atan2(d.p.x - world.me.p.x, d.p.z - world.me.p.z); world.after(1.9, func() -> void: if is_instance_valid(d) and d.at == "": d.leave("to_town", 1.25)), 1.7)
func _scene_on() -> bool: return world.scene != null and world.scene.id == "beginning"

## The sky for the first time: up into it, the eight figures, one star, down again
func _stars(beat: int) -> float:
	if beat == 1: _seen.sky = true; _page = Sky_.open(world, true); return 7.0
	if beat == 5: world.after(4.0, func() -> void: if is_instance_valid(_page): _page.close()); return 5.6
	return 0.0
func _choose() -> void:                                            # scene beat 4: the page itself asks; the scene waits until a star is lit
	var s: RefCounted = world.scene; if s == null or s.id != "look_up" or not s.hand or s.hand.how != "drag": return
	s.hand = {}
	if not is_instance_valid(_page): s.next(); return
	if Rules_.all().any(func(q: Dictionary) -> bool: return world.rules.why_not(q.id) == ""): _page.asked = true; _page.chosen.connect(func(_id: String) -> void: s.next(), CONNECT_ONE_SHOT)
	else: _page.lesson_over(); _page.gone.connect(s.next, CONNECT_ONE_SHOT)
var _page: Control
const Sky_ := preload("res://rpg/ui/sky.gd")
const Rules_ := preload("res://rules/stars.gd")

## His head is turned to what matters, once and gently; a thumb on the glass takes it back at once
var _seen := {}
var _lead := []                                                    # [where, s left, yaw it was set to]
func _heads(dt: float) -> void:
	if _on or world.talk != null or world.scene != null or world.reading != "": return
	if not _seen.has("lunt") and world.monsters.size() > 0 and world.tale.test("quest:main=1 & flag:heard_heart"): _seen.lunt = true; _lead = [world.place.at("lunt") + U * 1.0, 1.7, world.me.yaw]
	elif not _seen.has("risers") and _seen.has("sky") and world.tale.test("quest:main=2"): _seen.risers = true; _lead = [world.place.at("risers") + U * 1.0, 1.7, world.me.yaw]
	if _lead.is_empty(): return
	var d: Vector3 = _lead[0] - world.me.eye(); _lead[1] -= dt; if _lead[1] <= 0.0 or absf(angle_difference(world.me.yaw, _lead[2])) > 0.05: _lead = []; return
	var k := 1.0 - exp(-dt * 4.0); world.me.yaw = lerp_angle(world.me.yaw, atan2(-d.x, -d.z), k); world.me.pitch = lerpf(world.me.pitch, atan2(d.y, Vector2(d.x, d.z).length()), k); _lead[2] = world.me.yaw

func tick(dt: float) -> void:
	_choose(); _heads(dt)
	if not _on: return
	world.me.hands.show_hands(false); t += dt; _since += dt; _knock += dt; var s: RefCounted = world.scene if _scene_on() else null; var beat: int = s._i if s else 99; var hand: Dictionary = s.hand if s else {}
	if beat != _beat: _beat = beat; _since = 0.0; _n = 0
	if beat in [14, 15, 16]: world._people_t = maxf(world._people_t, 0.4)      # the story still thinks them at the grave: nobody sends them back
	# hammer, knocks
	while _blow and t > _blow[0]:
		var k: int = 4 - _blow.size(); _blow.pop_front(); _sound("bash" if k < 2 else "creak", c + Vector3(0.3, 0.5, 0.6 if k % 2 else -0.6), 1.0 if k < 2 else -3.0); if k < 2: _jolt = 1.0
	_jolt = maxf(0.0, _jolt - dt * 7.0)
	if s and s._n > _n or beat in [5, 9] and _since < dt * 1.5 and _knock > 0.25: _n = s._n; _knock = 0.0; _sound("stuck", c + Vector3(0.1, 0.5, 0.4), 3.0); _sound("step_wood", c, 2.0)
	# the lid
	if hand and hand.get("word", "") == "PUSH":
		var d: float = hand.done * 3.0; var st := floorf(d); var fr := d - st; var want := (st + smoothstep(0.0, 1.0, clampf(fr * 1.5, 0.0, 1.0))) / 3.0; if want > _push + 0.002 and fr < 0.2 and _since > 0.2: _sound("creak", c, -2.0, {"gap": 0.5})
		_push = lerpf(_push, want, 1.0 - exp(-dt * 9.0))
	var a := deg_to_rad(27.0) * _push + deg_to_rad(0.5) * _push * sin(t * 9.0); var slip := 0.0
	if _over >= 0.0:
		var was := _over; _over += dt; var k := clampf(_over / 0.95, 0.0, 1.0); a = lerpf(a, PI * 0.97, k * k * k); slip = smoothstep(0.62, 1.0, k); if was < 0.93 and _over >= 0.93: _sound("fall", c + Vector3(-0.8, 0, 0), 2.0); _sound("land", c, 2.0); _shook = Vector3(0, 0.02, 0)
	coffin.lid(a, slip, 0.006 * _jolt); var shade := 0.78 + 0.22 * sin(t * 1.7) * sin(t * 0.9 + 1.0); var gl := clampf((t - 0.5) * 1.2, 0.0, 1.0) * shade; coffin.glow(5.5 * gl * (1.0 - clampf(_push * 2.0, 0.0, 1.0)))
	world.view.light.power(_lamp, (0.30 * gl + 0.5 * _push) * (1.0 if _over < 0.0 else maxf(0.0, 1.0 - _over)))
	# sitting up
	if _over > 3.0: _sit = minf(1.0, _sit + dt / 2.6)
	var sk := smoothstep(0.0, 1.0, _sit)
	if hand and hand.get("word", "") == "CLIMB OUT": _climb = maxf(_climb, hand.done * 0.85)
	elif beat >= 17: _climb = minf(1.0, _climb + dt * 1.2)
	var ck := smoothstep(0.0, 1.0, _climb); var high: float = world.me.eye().y - world.me.p.y; var out: Vector3 = c + OUT + U * high
	var eye := (c + LYING).lerp(c + SITTING, sk) + Vector3(0, 0.05, 0.10) * sin(sk * PI); eye = eye.lerp(out, ck) + Vector3(0, 0.22, 0) * sin(ck * PI)
	eye += Vector3(sin(t * 1.1) * 0.002, sin(t * 1.9) * 0.003, 0) + _shook; _shook = _shook.lerp(Vector3.ZERO, 1.0 - exp(-dt * 9.0)); if _jolt > 0.0: eye.y -= 0.004 * _jolt
	world.me.p = eye - U * high                                        # so that they look at his eyes
	# where he looks
	var aim := Vector2(0.0, deg_to_rad(47)); var pace := 2.2; var wide := 60.0
	if _push > 0.05 and _over < 0.0: aim = Vector2(deg_to_rad(-16) * _push, deg_to_rad(47 + 4 * _push))
	if _over >= 0.0:
		aim = Vector2(deg_to_rad(-10), deg_to_rad(57)); if _over > 1.6: aim = Vector2(deg_to_rad(12), deg_to_rad(52))
		if _over > 2.9: aim = Vector2(0.0, deg_to_rad(lerpf(44, 9, sk))); pace = 3.4
	if beat >= 11 and _sit >= 1.0:
		pace = 1.5; aim = Vector2(0.0, deg_to_rad(9.0)); wide = 64.0; var who: Node3D = null
		if world.talk and world.talk.line != "" and world.people.has(world.talk.who): who = world.people[world.talk.who]
		elif beat in [15, 16] and world.people.has("nettie"): who = world.people.nettie
		elif beat == 14: aim = Vector2(deg_to_rad(10), deg_to_rad(0)); wide = 54.0
		if who: var d: Vector3 = who.face() - eye; aim = Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()) - 0.07); pace = 3.0; wide = clampf(50.0 - d.length() * 5.5, 28.0, 48.0)
	_yaw = lerp_angle(_yaw, aim.x, 1.0 - exp(-dt * pace)); _pitch = lerpf(_pitch, aim.y, 1.0 - exp(-dt * pace)); _fov = lerpf(_fov, wide, 1.0 - exp(-dt * 1.6))
	world.look.cam.position = eye; world.look.cam.rotation = Vector3(_pitch, _yaw, 0.03 * sin(sk * PI)); world.look.fov = _fov
	_arms(dt, beat, hand, a)
	if t < 1.4: world.look.fade = 1.0 - clampf((t - 0.4) * 1.2, 0.0, 1.0)
	if s == null and _climb >= 1.0: _rise()
func _arms(dt: float, beat: int, hand: Dictionary, a: float) -> void:
	if body == null or not body.visible: return
	if _sit >= 0.55: body._fresh = 0; body.visible = false; return      # hero.gd takes one who is suddenly hidden for dead
	var to: Dictionary = HANDS.laid; var pace := 6.0
	if beat in [4, 5, 6, 7, 8, 9]: to = HANDS.ready
	if _knock < 0.09 or _knock > 0.20 and _knock < 0.28: to = HANDS.knock; pace = 40.0
	elif _knock < 0.5: pace = 22.0
	if beat == 10 or _over >= 0.0 and _over < 0.5: to = HANDS.push.duplicate(true); to.r[0].z += sin(a) * 0.52; to.l[0].z += sin(a) * 0.20; pace = 12.0
	body.skin.mesh = _skins.push if beat >= 10 or beat < 4 else _skins.knock
	for k: String in ["r", "l"]: for i in 3: _hand[k][i] = (_hand[k][i] as Vector3).lerp(to[k][i], 1.0 - exp(-dt * pace))
	body._stand = _hand; body.pose(0.0, dt)
func _rise() -> void:                                             # from here on he is himself again
	world.me.hands.show_hands(true)
	_on = false; world.me.p = c + OUT; world.me.yaw = _yaw; world.me.pitch = _pitch; world.look.fov = 56.0; world.view.light.remove(_lamp); coffin.glow(0.0); if body: body._fresh = 0; body.get_parent().queue_free(); body = null
