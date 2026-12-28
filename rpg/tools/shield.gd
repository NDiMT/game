extends "res://tools/old.gd"
## The knight's shield, eight moments of the running game, by the game's own rules and clock:   STEP=30 TIME=170 tools/shot.sh tools/shield.tscn 844x390 out=/x.png [only=rest,up,blow,parry,break,empty,full,bash,heavy,throw,straw,lesson] [hud=1] [path=1] [touch=1] [seed=5]      one sheet, 2 wide
class Clock extends "res://net/link.gd":
	var ms := 1000.0
	func now() -> int: return int(ms)
var _pics: Array[Image] = []; var _names := []
var _hand := false
const DT := 1.0 / 30.0
func _ready() -> void:
	super(); args.merge({"shot": "", "at": "1e9", "dpr": "1"}); link = Clock.new(); link.changed.connect(_changed); _hand = true; _run.call_deferred()
func _process(dt: float) -> void: if not _hand: super(dt)
func _step() -> void: link.ms += DT * 1000.0; super._process(DT)
func go_(s: float) -> void: for i in roundi(s / DT): _step()
func look_(n: int) -> void: for i in n: _step(); await get_tree().process_frame
func snap(n := "~") -> void: await RenderingServer.frame_post_draw; var i: Image = look.picture(); i.convert(Image.FORMAT_RGB8); _pics.append(i); _names.append(n); print("PIC ", _pics.size(), " notches ", play.me.arts.notches, " word ", play.me.arts.word())
func until(f: Callable, most := 60) -> void:
	for i in most: _step(); await get_tree().process_frame; if f.call(): return
	print("NEVER")
func _foe(kind: String, z: float, x := 0.0) -> Node:
	var p: Vector3 = play.me.p + play.me.forward() * z + Vector3(cos(play.me.yaw), 0, -sin(play.me.yaw)) * x; p.y = play.solid.floor_at(p); var m: Node = play.host._new(kind, p, play.me.yaw + PI, "", 1.0); m.hp = 900.0; m.most = 900.0; m.enter("idle"); m.rest = 99.0; return m
func _clean() -> void:
	for m in play.monsters.values(): m.free()
	play.monsters.clear(); hud._d._numbers.clear(); play.cards = {}; play.due.clear()

func _run() -> void:
	var Set: GDScript = load("res://dark/ui/set.gd"); Set.on = false; Set._read = true; Set.v.taught = ["look", "walk", "hit", "dodge", "skill", "skull", "door", "call", "shield", "letgo", "parry"]
	seed(3); args.merge({"alone": "1", "cls": "knight", "seed": args.get("seed", "5")}); _go("alone", ""); await get_tree().process_frame
	while play == null: link.ms += 20.0; link.poll(DT); await get_tree().process_frame
	input.touch = args.get("touch", "1") == "1"; look.hud.visible = args.get("hud", "1") == "1"; var want := str(args.get("only", "rest,up,blow,break,parry,full,bash,throw")).split(","); var me: Node = play.me; go_(0.5)
	if "straw" in want or "lesson" in want:
		var s: Node3D = play.straw; me.place(s.p + Vector3(sin(s.rotation.y), 0, cos(s.rotation.y)) * 2.3, 0.0); var d: Vector3 = s.p - me.p; me.yaw = atan2(-d.x, -d.z); me.pitch = -0.06
		if "straw" in want: go_(0.6); await until(func(): return s.state == "wind" and s.t > 0.9); await look_(2); await snap()
		if "lesson" in want:
			for k in ["shield", "letgo", "parry"]: Set.v.taught.erase(k)
			var turn_ := func(at: float) -> void: await until(func(): return s.state == "wind" and s.t > at, 200)
			go_(1.2); await turn_.call(0.3); await look_(2); await snap(); input.press("skill1"); go_(0.4); await look_(2); await snap(); await until(func(): return me.arts.notches < 2, 90); await look_(3); await snap(); input.release("skill1"); go_(0.3); await look_(2); await snap()
			input.attack = true; input.press("attack"); await until(func(): return Set.taught("shield"), 200); input.attack = false; input.release("attack"); go_(1.0); await turn_.call(0.5); await look_(2); await snap(); await turn_.call(1.08); input.press("skill1"); await until(func(): return me.arts.parried > 0, 30); await look_(3); await snap(); input.release("skill1"); await look_(5); await snap(); go_(0.4); await look_(2); await snap()
	if want.has("rest") or want.has("bash") or want.has("up") or want.has("blow") or want.has("parry") or want.has("throw") or want.has("break") or want.has("full") or want.has("empty") or want.has("heavy"):
		var p := []; for x in str(args.get("path", "1")).split(","): p.append(int(x))
		play._enter(p, false); play.host.enter(); play.host.waves = []; play.host._wave_t = -999.0; go_(0.3); _clean(); play.host.set_phase("fight"); me.life = me.most; me.most = 9999.0; me.life = 9999.0; var l: Array = play.host.places(); l = l.filter(func(q): return play.solid.fits(q, 1.4) and absf(play.solid.floor_at(q + Vector3(0, 0, -3)) - q.y) < 0.1 and play.solid.fits(q + Vector3(0, 0, -3), 1.2)); me.place(l[int(args.get("place", "0")) % l.size()], 0.0); me.pitch = -0.07; me.most = 145.0; me.life = 120.0
		var a: RefCounted = me.arts; var m := _foe(str(args.get("foe", "slime")), 2.4); var w: String = m.k.moves.keys()[0]; var wind: float = m.k.moves[w].wind
		for k in 30: me.life = 120.0; m.v = Vector3.ZERO; if k % 10 == 0: go_(0.1)
		if "rest" in want: await look_(3); await snap("rest")
		input.press("skill1"); go_(0.4); if "up" in want: await look_(3); await snap("up")
		var blow := func(z := 2.3): m.p = me.p + me.forward() * z; m.v = Vector3.ZERO; m.enter("idle"); m.rest = 99.0; m.yaw = me.yaw + PI; m.begin(w, me.p, [0]); go_(wind - 0.1)
		if "blow" in want: await blow.call(); await until(func(): return a.notches < 2, 30); await look_(2); await snap("blow"); go_(0.7)
		if "break" in want: a.notches = 0; await blow.call(); await until(func(): return a.broken > 0, 30); await look_(int(args.get("after", "7"))); await snap("break"); go_(2.4)
		if "empty" in want: a.notches = 0; await look_(5); await snap("empty")
		if "full" in want: a.notches = 5; await look_(8); await snap("full")
		if "bash" in want:
			for q: Array in [[2.4, -1.5], [2.6, 1.6], [3.6, 0.2], [4.6, -1.9]]: _foe("slime", q[0], q[1])
			a.notches = 5; await look_(2); input.release("skill1"); await look_(int(args.get("after", "7"))); await snap("bash"); go_(1.0)
		else: input.release("skill1"); go_(0.8)
		if "parry" in want:
			_clean(); a.enter(); a.cool.skill1 = 0.0; m = _foe(str(args.get("foe", "slime")), 2.2); go_(0.6); m.begin(w, me.p, [0]); go_(wind - 0.17); input.press("skill1"); await until(func(): return a.parried > 0, 20); await look_(3); await snap("parry"); go_(0.8); input.release("skill1"); go_(0.8)
		if "heavy" in want: _clean(); a.enter(); a.cool.skill1 = 0.0; m = _foe("boulder", 3.4); go_(0.6); m.begin("drop", me.p, [0]); go_(m.k.moves.drop.wind - 0.7); await look_(3); await snap("heavy"); go_(1.5)
		if "throw" in want:
			_clean(); me.take("ricochet"); m = _foe("slime", 5.0); _foe("slime", 6.0, 1.8); _foe("slime", 7.0, -1.2); go_(0.8); hud._d._say = []; a.cool.skill1 = 0.0; input.press("skill1"); go_(0.3); a.notches = 3; a.won = 0.6; await look_(2); input.release("skill1"); await look_(4); await snap("throw")
	if not "~" in _names:
		var by: Array[Image] = []
		for n in ["rest", "up", "blow", "break", "parry", "empty", "full", "bash", "heavy", "throw"]: if n in _names: by.append(_pics[_names.find(n)])
		_pics = by
	var wd := _pics[0].get_width() + 4; var h := _pics[0].get_height() + 4; var two := mini(2, _pics.size()); var o := Image.create(wd * two, h * ceili(_pics.size() / float(two)), false, Image.FORMAT_RGB8)
	for k in _pics.size(): o.blit_rect(_pics[k], Rect2i(0, 0, wd, h), Vector2i(k % two * wd, k / two * h))
	o.save_png(str(args.get("out", "/tmp/x.png"))); get_tree().quit()
