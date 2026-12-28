extends "res://tools/party.gd"
## Friends as one sees them over the line, in what they have put on:   STEP=30 TIME=170 tools/shot.sh tools/friends.tscn 844x390 dpr=1 pixels=1 out=/x cls=knight,ranger,mage,cleric wear="oath.3,king.4,star.2" arms="w:chakram:fire:3:7,w:orb:-:4:9,w:mace2:frost:2:4" [path=1,1] [far=3.2] [play=8] [pull=1] [path=1: needed when he would stand before a wall]
##   /x_0.png they stand before one, /x_1.png they strike, /x_2.png .. (play=s) all fight as bots, a picture every play/4 s
const Gear := preload("res://game/gear.gd")
const Set_ := preload("res://dark/ui/set.gd")
var _n := 0
var _stage := 0
func _ready() -> void:
	Set_.on = false; Set_._read = true; Set_.v.taught = ["look", "walk", "hit", "dodge", "skill", "skull", "door", "call", "shield", "letgo", "parry"]; super(); a.secs = "999"; _go_on.call_deferred()
func _process(dt: float) -> void: super(dt)
func _wait(s: float) -> void: var till := t + s; while t < till: await get_tree().process_frame
func _snap() -> void:
	RenderingServer.render_loop_enabled = true; for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw; var i: Image = men[0].look.picture(); i.save_png("%s_%d.png" % [a.out, _n]); _n += 1; RenderingServer.render_loop_enabled = false; print("PIC ", _n - 1, " ", men[0].play.others.values().map(func(o): return [o.cls, o.visible, o.body.n.worn if "n" in o.body and "worn" in o.body.n else "-"]))
class Still extends RefCounted:
	func drive(_i, _d) -> void: pass
func _go_on() -> void:
	RenderingServer.render_loop_enabled = false
	while men.is_empty() or men.any(func(m): return m.play == null): await get_tree().process_frame
	await _wait(2.0); var w: PackedStringArray = str(a.get("wear", "")).split(",", false); var g: PackedStringArray = str(a.get("arms", "")).split(",", false); var bots := []
	for i in men.size():
		var m: Dictionary = men[i]; bots.append(m.bot); m.input.bot = null; m.bot = Still.new()
		if i > 0 and i <= w.size(): var q := w[i - 1].split("."); for s: String in Gear.PARTS: m.play.me.kit.wear("a:%s:%s:%s:%d" % [s, q[0], q[1], 70 + i])
		if i > 0 and i <= g.size() and g[i - 1] != "-": m.play.me.kit.take(g[i - 1])
		m.play.me.fit()
		if i > 0 and i <= g.size(): m.play.link.tell("arm", [m.play.me.kit.weapon.id])
	if not a.has("play"):                                            # nobody disturbs the picture
		men[0].play.host.waves = []; men[0].play.host._wave_t = -999.0
		for m in men: for q in m.play.monsters.values(): q.free()
		for m in men: m.play.monsters.clear()
		men[0].play.host.set_phase("clear"); men[0].play.cards = {}; men[0].play.due.clear()
	var me: Node = men[0].play.me; var l: Array = men[0].play.host.places().filter(func(q): return range(1, 6).all(func(k): var z: Vector3 = q + Vector3(0, 0, -k); return men[0].play.solid.fits(z, 1.4) and absf(men[0].play.solid.floor_at(z) - q.y) < 0.1))
	me.place(l[int(a.get("place", "0")) % l.size()], 0.0); me.pitch = -0.08; var far := float(a.get("far", "3.2"))
	for i in range(1, men.size()): var p: Vector3 = me.p + Vector3((i - men.size() * 0.5) * 1.35, 0, -far - 0.25 * (i % 2)); men[i].play.me.place(p, PI + (i - men.size() * 0.5) * 0.25)
	await _wait(1.6); await _snap()
	if a.has("pull"):                                                # bows from the side: pulled, let go, the next arrow, a picture every 0.1 s
		for i in range(1, men.size()): men[i].play.me.yaw = PI * 0.62; men[i].input.press("attack")
		for k in 8: await _snap()
		for i in range(1, men.size()): men[i].input.release("attack")
		for k in 6: await _snap()
		get_tree().quit(); return
	for i in range(1, men.size()): men[i].play.me.yaw = 0.35 * (i - 2) + 0.6; men[i].input.press("attack")
	await _wait(0.45); await _snap()
	for i in range(1, men.size()): men[i].input.release("attack")
	if a.has("play"):
		for i in men.size(): men[i].bot = bots[i]; men[i].input.bot = bots[i]
		for k in 4: await _wait(float(a.play) / 4.0); await _snap()
	get_tree().quit()
