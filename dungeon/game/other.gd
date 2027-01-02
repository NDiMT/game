extends Node3D
## A friend: what his machine says, shown a moment later and without jumps.
const Pack := preload("res://net/pack.gd")
const Hero := preload("res://art/hero.gd")
const Skull := preload("res://art/skull.gd")
const Table := preload("res://game/table.gd")
const Gear := preload("res://game/gear.gd")
var play: Node
var id := ""
var seat := 0
var p := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var life := 100
var most := 100
var where := -1                                                # number of the room he is in
var mode := 0                                                  # 0 on his feet, 1 a skull, 2 waiting
var cls := "knight"
var bits := 0                                                  # as in player.gd
var guard := 0
var cls_shown := ""
var called := ""
var body: Node3D
var skull: Node3D
var _deed := -1
var _speed := 0.0
var cone: Variant = null                                       # the light of his lantern (play.echo)
var _worn := []                                                # what he wears, as it came

func setup(play_: Node, id_: String, seat_: int) -> void:
	play = play_; id = id_; seat = seat_; visible = false
	skull = play.bare.figure() if play.bare else Skull.new(); add_child(skull); skull.setup(seat); skull.visible = false; dress(cls)
func dress(c: String) -> void:                                   # another class: another body
	if c == cls_shown: return
	cls = c; cls_shown = c
	if body: body.queue_free()
	body = play.bare.figure() if play.bare else Hero.new(); add_child(body); body.setup(seat, cls); _worn = []

func alive() -> bool: return mode == 0 and where == play.step()
func arm() -> Vector3: return body.anchors.arm.global_position
func forward() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))

## s: [older, newer, k] of player states as play.gd packs them: [room, class, name, state of game/player.gd]
func show_state(s: Array, dt: float) -> void:
	var a := Pack.list(Pack.at(s[0], 0), 4); var b := Pack.list(Pack.at(s[1], 0), 4)
	if a.is_empty() or b.is_empty(): return
	var room := Pack.whole(b[0]); called = Pack.text(b[2], 12); dress(Table.CLASSES[clampi(Pack.whole(b[1]), 0, 3)])
	if room != play.step() and room != play.step() - 1:
		where = room
		if room != play.step() + 1: visible = false                         # one room ahead: my own machine is about to follow
		return
	if Pack.whole(a[0]) != room: a = b
	var x := Pack.list(a[3], 10); var y := Pack.list(b[3], 10)
	if x.is_empty() or y.is_empty(): return
	var k: float = s[2]; var from := Pack.vec(x); var to := Pack.vec(y)
	if from.distance_to(to) > 4.0: from = to
	var q := from.lerp(to, k); var turn := 0.0
	if room != play.step():                                            # still says the old room: the passage is the same one
		var c: Array = play.bring(q)
		if c.is_empty(): visible = false; where = room; return
		q = c[0]; turn = c[1]; room = play.step()
	if where != room or not visible or p.distance_to(q) > 5.0: p = q
	var was := p; where = room; visible = true
	p = p.lerp(q, minf(1.0, dt * 30.0)); yaw = lerp_angle(Pack.num(x[3]) * 0.01, Pack.num(y[3]) * 0.01, minf(k, 1.0)) + turn; pitch = lerpf(Pack.num(x[4]), Pack.num(y[4]), minf(k, 1.0)) * 0.01
	life = Pack.whole(y[5]); most = maxi(1, Pack.whole(y[6])); mode = Pack.whole(y[7]); bits = Pack.whole(Pack.at(y, 10)); guard = Pack.whole(Pack.at(y, 11))
	var d := Pack.whole(y[8]); var what := Pack.text(y[9], 10)
	if d != _deed:
		if _deed >= 0 and what != "": body.act(what); play.echo(self, what); if what == "bite": skull.bite()
		_deed = d
	var vel := (p - was) / maxf(dt, 0.001); _speed = lerpf(_speed, Vector2(vel.x, vel.z).length(), minf(1.0, dt * 12.0))
	position = p; rotation.y = yaw + PI
	if mode != 0 and body.visible: body.act("shielddn")
	body.visible = mode == 0 and bits & 16 == 0 and (p + Vector3.UP * 1.6).distance_to(play.look.cam.position) > 0.62; skull.visible = mode == 1
	if mode == 0:
		body.arm(play.arms.get(id, "")); body.carry(play.carries(id) != ""); if body.has_method("gauge"): body.gauge(Pack.num(Pack.at(y, 12)) * 0.01)
		var on := Pack.list(Pack.at(y, 13)); if on != _worn and body.has_method("wear"): _worn = on; body.wear(Gear.unpacked(on))
		body.pose(_speed, vel.dot(Vector3(cos(yaw), 0, -sin(yaw))) / 6.0, pitch, dt)
	elif mode == 1:
		var by: String = play.carried_by(id)
		if by == play.link.me: position = play.me.cam.global_transform * Vector3(-0.42, -0.42, -0.6); rotation.y = play.me.yaw + PI + 0.5       # under one's own arm
		elif by != "" and play.others.has(by): position = play.others[by].arm() - Vector3.UP * 0.12
