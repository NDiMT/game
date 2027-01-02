extends Node
## Foes on a clean field, as the game draws them, to look at: tools/shot.sh foes/tools/sheet.tscn 1266x585 kinds=bumpkin,burr acts=run,wind:.8,stun t=.3 yaw=near|far|<degrees> far=9 out=/x.png      (one row per kind, one column per act)
##   end=.1,.3,.6  how they fall to pieces at these seconds      step=1 a strip over time of one act: times=0,.1,.2      pitch= low=1
class D extends RefCounted:
	func tail() -> float: return -7.0
	func nose() -> float: return 9.0
class St extends RefCounted:
	var feat := []
class G extends Node:
	var S := St.new(); var pic: Node; var data: RefCounted; var deck := D.new(); var foes: Node; var speed := 0.0; var time := 0.0; var host: Object = null
	func count() -> int: return 1
	func is_host() -> bool: return true
	func landed(_q: Dictionary) -> void: pass
	func gun_p(_i: int) -> Vector3: return Vector3(2, 1.2, 0)
var a := {}; var pic: Node; var g: G; var l: Array = []; var n := 0; var t := 0.0
func _ready() -> void:
	for s: String in OS.get_cmdline_user_args(): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1)
	pic = load("res://picture/picture.gd").new(); add_child(pic); pic.setup({"tier": a.get("tier", "high"), "shot": "1"}); pic.day(float(a.get("hour", "12"))); g = G.new(); add_child(g); g.pic = pic; g.data = load("res://core/data.gd").new(); g.foes = load("res://foes/foes.gd").new(); add_child(g.foes); g.foes.setup(g); g.foes.looks.prepare()
	var ground := load("res://core/mesh.gd").get_("land/mesh/ground") as ArrayMesh; if ground and a.get("ground", "1") == "1": pic.put(ground, load("res://core/mesh.gd").one(Transform3D()), "ground")
	pic.warm_begin()
func _f(s: String) -> float: return float(s)
func _make() -> void:
	var ks: PackedStringArray = str(a.get("kinds", "bumpkin,burr,stilter,pufferhen,lightfinger,gatecrasher,bale,bellwether,wirewalker")).split(","); var acts: PackedStringArray = str(a.get("acts", "run")).split(","); var ends: PackedFloat64Array = [] if not a.has("end") else Array(str(a.end).split(",")).map(_f); var cols := ends.size() if ends else acts.size(); var gapx := float(a.get("gapx", "2.6")); var gapz := float(a.get("gapz", "3.2")); var one: bool = a.has("line")
	for i in ks.size(): for j in cols:
		var no: int = 100 + g.data.no("bosses", ks[i]) if g.data.d.foes.bosses.has(ks[i]) else g.data.no("foes", ks[i]); var f: Object = g.foes._add(1 + l.size(), no, a.has("gold")); var c := i * cols + j
		f.side = {"near": 1, "far": -1, "front": 2, "back": 0, "air": 3}.get(a.get("side", "far"), -1); f.p = Vector3((c - (ks.size() * cols - 1) * 0.5) * gapx, 0, 0) if one else Vector3((j - (cols - 1) * 0.5) * gapx, 0, (i - (ks.size() - 1) * 0.5) * gapz); if f.def.get("lane", "") == "wire": f.p.y = 3.0
		f.was = f.p; var q: PackedStringArray = (acts[0] if ends else acts[j]).split(":"); f.act = q[0]; f.t = float(q[1]) if q.size() > 1 else 0.3; f.run = float(a.get("run", "1.0")) + j * float(a.get("drun", "0.7")); f.aim = f.p + Vector3(0, 1.2, 4 if f.side == -1 else -4); f.life = float(f.def.life); f.hp = f.life
		if a.has("st"): f.st[a.st] = 9.0
		if a.has("took"): f.took = int(a.took)
		if ends: f.set_meta("end", ends[j])
		l.append(f)
func _process(dt: float) -> void:
	pic.tick(dt); pic.see(Vector3(float(a.get("x", "0")), float(a.get("y", "1")), float(a.get("z", "0"))), deg_to_rad(float(a.get("yaw", "0"))), deg_to_rad(float(a.get("pitch", "38"))), float(a.get("far", "12")), 38.0); pic.fires([])
	if n == 0: if not pic.warm(): return
	n += 1; if n == 3: _make()
	if n < 4: return
	pic.run(0.016)
	for f: Object in l:
		var s: float = f.t; var r: float = f.run; if f.has_meta("end"): _end(f)
		else: f.was = f.p; f.sqv = 0.0
		for k in (12 if n < 8 and not f.has_meta("end") else 1): g.foes.looks.foe(f, Vector3.ZERO, 0.03) if not f.dead else null
		f.t = s; f.run = r
	if a.has("clock") and n == 20:                              # clock=1  how long one of each takes to pose, in thousandths of a second
		for f: Object in l:
			var o := Time.get_ticks_usec(); for i in 200: g.foes.looks.foe(f, Vector3.ZERO, 0.0)
			print("CLOCK %s %s %.3f ms" % [f.kind, f.act, (Time.get_ticks_usec() - o) / 200000.0]); pic.run(0.0)
	if g.foes.looks.has_method("tick"): g.foes.looks.tick(0.0)
	pic.flush()
	if n == 24: await RenderingServer.frame_post_draw; pic.picture().save_png(a.get("out", "/tmp/sheet.png")); print("SHEET ", pic.stats()); get_tree().quit()
func _end(f: Object) -> void:
	if f.dead: return
	for i in 12: g.foes.looks.foe(f, Vector3.ZERO, 0.03)
	f.dead = true; g.foes.looks.end(f, Vector3(0.3, 0, -1 if f.side == -1 else 1), "shot"); g.foes.looks._ends[-1].t = f.get_meta("end")
