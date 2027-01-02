extends "res://game/events/scene.gd"
## A well that somebody looks out of. It takes blood (life, now), gold, or the last thing you found, and gives back something better. With every gift the water stands higher:
## it has room for one from each of you. One more is taken too, and then it runs over, with everybody who is in it.
const Shape := preload("res://dark/events/shape.gd")
const GOLD := 25
const BLOOD := 0.35                                             # of all one's life
const STONES := {"blood": 0.62, "gold": -0.62, "thing": PI}      # where its bowls stand, round the rim
const UP := 1.6
var gifts := 0
var how := 0                                                    # 0 thirsty, 1 runs over, 2 dry
var _t := 0.0
var _full := 0.0
var _gulp := 0.0
var _water: MeshInstance3D
var _mat: ShaderMaterial
var _asked_at := -9.0
var _made := false

func radius() -> float: return 2.4
func walls(so: RefCounted) -> void: super(so); wall(Vector3.ZERO, 1.22, 0.95)
func build() -> bool:
	if _made: return true
	_made = true
	if play.bare: return true
	add_child(Shape.body("well", 64.0, 0.35)); _water = MeshInstance3D.new(); var d := PlaneMesh.new(); d.size = Vector2(1.72, 1.72); _water.mesh = d; _mat = Shape.Look.shader("events/water"); _water.material_override = _mat; add_child(_water); return true
var _lamp := 0
func enter() -> void: _lamp = lamp(Vector3(0, 0.75, 0), Color(0.22, 0.9, 0.72), 3.0, 4.2); lamp(Vector3(0.4, 2.4, 1.5), Color(0.62, 0.86, 1.0), 2.8, 4.4)
func room_for() -> int: return maxi(1, play.link.seats.size())
func state() -> Array: return [gifts, how]
func hear(s: Array) -> void: if s.size() >= 2: gifts = maxi(gifts, clampi(Pack.whole(s[0]), 0, 9)); _be(maxi(how, clampi(Pack.whole(s[1]), 0, 2)))
func _be(h: int) -> void:
	if h == how: return
	how = h; _t = 0.0
	if how == 1: sound("slime_heave", at, 4.0, 0.6); play.feel.emit("monster", 1.0); play.shake_near(at, 0.6)
	if how == 2: sound("slime_burst", at, 2.0, 0.7); play.fx.burst(at + Vector3.UP, 22, 6.0)
func tick(dt: float) -> void:
	super(dt); _t += dt; _gulp = maxf(0.0, _gulp - dt * 0.7)
	if far(at) < 5.5 and how == 0 and play.phase == "clear": say("Something down there says please. Politely", "seen")
	if fposmod(clock, 3.7) < dt and how < 2: sound("drip", at, 3.0, 0.8)
	if play.bare: return
	_full = lerpf(_full, 0.0 if how == 2 else 1.12 if how == 1 else minf(1.0, float(gifts) / room_for()) * 0.92, minf(1.0, dt * (1.3 if how != 1 else 3.0)))
	_water.position.y = 0.30 + 0.60 * _full + 0.008 * sin(clock * 1.7) + 0.05 * _gulp * sin(clock * 17.0); _mat.set_shader_parameter("full", clampf(_full, 0.0, 1.0)); _mat.set_shader_parameter("gulp", _gulp); dim(_lamp, 0.4 if how == 2 else 3.0 + 1.0 * sin(clock * 0.9) + 6.0 * _gulp)
func host_tick(_dt: float) -> void:
	if how == 1 and _t > UP:
		_be(2); tell(["over"]); var l := []
		for i in 2 + room_for(): var a := i * TAU / (2 + room_for()) + 0.4; l.append(["slime" if i % 3 != 1 else "hollow", at + Vector3(sin(a), 0, cos(a)) * 2.2, a + PI, "", 1.0])
		fight(l)

func bowl(k: String) -> Vector3: return to(Vector3(sin(STONES[k]), 0, cos(STONES[k])) * 1.75)
func can(k: String) -> bool: return play.me.life > play.me.most * BLOOD + 4.0 if k == "blood" else play.me.kit.gold >= GOLD if k == "gold" else not play.me.kit.ids.is_empty()
func near() -> Dictionary:
	if how != 0 or far(at) > 2.9 or clock - _asked_at < 0.9: return {}
	var best := ""; var bd := INF
	for k: String in STONES: if far(bowl(k)) < bd: bd = far(bowl(k)); best = k
	var o := {"ask": ["give", best], "icon": {"blood": "pray", "gold": "trade", "thing": "open"}[best]}
	o.words = "Bleed %d" % roundi(play.me.most * BLOOD) if best == "blood" else "Give %d gold" % GOLD if best == "gold" else "Give %s" % (play.Items.card(play.me.kit.ids[-1]).name if can(best) else "what you found")
	if not can(best): o.no = {"blood": "It is polite. It will not take the last of you", "gold": "It can hear that you have less", "thing": "You have found nothing yet"}[best]
	return o
func asked(from: String, a: Array) -> void:
	var k := Pack.text(Pack.at(a, 1), 8)
	if how != 0 or play.phase != "clear" or not STONES.has(k): return
	gifts += 1; tell(["give", k, from, gifts]); if gifts > room_for(): _be(1)
func deed(_from: String, a: Array) -> void:
	match Pack.text(Pack.at(a, 0), 8):
		"give":
			var k := Pack.text(Pack.at(a, 1), 8); var n := Pack.whole(Pack.at(a, 3)); if not STONES.has(k): return
			gifts = maxi(gifts, n); _gulp = 1.0; sound("step_water", at, 6.0, 0.6); sound("wet", at, 2.0, 0.7); play.fx.burst(at + Vector3.UP * 0.9, 10, 3.0)
			if Pack.at(a, 2) == play.link.me: _pay(k)
			if n == room_for(): say("It is full. It says there is always room" if k != "blood" else "It is full, it says, and looks at your other arm", "full")
			elif n > room_for(): say("It has had enough. They have not", "enough")
		"over": say("They come up to thank you", "over")
func _pay(k: String) -> void:
	_asked_at = clock; var me: Node = play.me
	match k:
		"blood": me.life = maxf(1.0, me.life - me.most * BLOOD); play.feel.emit("hurt", 0.6); owe("skill", 2.0)
		"gold": me.kit.gold = maxi(0, me.kit.gold - GOLD); play._coins(at + Vector3.UP, 8); sound("coin", at); owe("item", 2.0)
		"thing": if not me.kit.ids.is_empty(): me.kit.lose(me.kit.ids[-1]); me.fit(); owe("item", 3.0)

func bot(b: RefCounted, input: Node, dt: float) -> bool:
	if how == 1: return true
	if how == 2 or gifts >= room_for() or _told.has("mine") or b._door_t > 16.0: return false
	var k := "gold" if can("gold") else "blood" if play.me.life > play.me.most * 0.72 else ""
	if k == "": return false
	if go(b, input, bowl(k), dt) and near().get("ask", []) == ["give", k] and b.rng.randf() < 0.12: _told.mine = true; b._tap(input, "use")
	return true
