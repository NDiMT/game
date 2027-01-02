extends Node
## The crew, drawn. Keeps:  setup(game)  prepare()  pose(dt) (draws everybody of game.players, and Mr Spare)  colours(who) -> [Color, ...]      talk(id, s) moves his mouth for so long
## What a player p tells: who p yaw speed act actn (another number = the act began anew) act_t held [ammo numbers] gun (carried) at (gun he aims) aim hearts off safe. yaw 0 looks to +z; act: data/ids.json acts.
## moves.gd says how a pose of each act looks; here it is mixed with the one before (never a jump), then body, head, hat, scarf swing after by themselves, eyes look at what comes, blink, and 24 bones are made of it. Meshes: crew/make/crew.py.
## To look at all acts at once: godot --path . crew/tests/sheet.tscn (head of sheet.gd).
const Mesh_ := preload("res://core/mesh.gd")
const Fig := preload("res://picture/fig.gd")
const M := preload("res://crew/moves.gd")
enum {HIP, CHEST, HEAD, HL, HR, FL, FR, EL, ER, KL, KR, JAW, HAT, LID, X0, X1, X2, PUP, SL, SR, LL, LR, BL, BR}
const K := {                                                    # size; hip: how high, how far back; up: chest over it; head on the chest, its size; eyes (height, ahead) in the head, open: how far the lids are up; sh shoulder, leg (left one); arm, shin: how long; foot over the ground, size; top: where hands hold something over the head; step, lift, hop of the run, pace: steps to the metre
	"gaskell": {"size": 1.25, "hip": 0.62, "back": 0.04, "up": 0.24, "head": Vector3(0, 0.72, 0.11), "big": 1.30, "eye": Vector3(0, 0.135, 0.275), "open": 128.0, "sh": Vector3(0.42, 0.24, 0.02), "leg": Vector3(0.22, -0.10, 0), "arm": 0.84, "shin": 0.58, "foot": 0.14, "fs": 1.05, "top": 2.24, "step": 0.56, "lift": 0.40, "hop": 0.24, "pace": 2.9},
	"oona": {"size": 1.28, "hip": 0.80, "back": -0.04, "up": 0.24, "head": Vector3(0, 0.98, 0.08), "big": 1.34, "eye": Vector3(0, 0.100, 0.118), "open": 118.0, "sh": Vector3(0.28, 0.16, 0), "leg": Vector3(0.13, -0.12, 0), "arm": 0.78, "shin": 0.76, "foot": 0.05, "fs": 1.05, "top": 2.40, "step": 0.66, "lift": 0.42, "hop": 0.14, "pace": 2.5},
	"pim": {"size": 1.40, "hip": 0.44, "back": 0.0, "up": 0.20, "head": Vector3(0, 0.40, 0.05), "big": 1.16, "eye": Vector3(0, 0.107, 0.315), "open": 118.0, "sh": Vector3(0.36, 0.08, 0.06), "leg": Vector3(0.19, -0.14, 0), "arm": 0.66, "shin": 0.44, "foot": 0.07, "fs": 1.15, "top": 1.84, "step": 0.40, "lift": 0.30, "hop": 0.20, "pace": 4.3},
	"tipple": {"size": 1.34, "hip": 0.70, "back": 0.0, "up": 0.38, "head": Vector3(0, 0.45, 0.0), "big": 1.0, "eye": Vector3(0, 0.245, 0.335), "open": 120.0, "sh": Vector3(0.48, 0.04, 0.05), "leg": Vector3(0.15, -0.10, 0), "arm": 0.70, "shin": 0.66, "foot": 0.05, "fs": 1.0, "top": 1.98, "step": 0.34, "lift": 0.34, "hop": 0.07, "pace": 4.6}}
const LEAST := {"take": 0.34, "load": 0.34, "swing": 0.42, "coal": 0.56, "lift": 0.1, "wind": 0.5, "duck": 0.9, "knocked": 0.50, "cheer": 1.8, "wave": 2.9, "mend": 0.29, "haul": 0.3, "fire": 0.3}      # an act is played so long even when the rules are done with it sooner
const FADE := {"swing": 0.035, "fire": 0.02, "load": 0.045, "take": 0.04, "knocked": 0.03, "mend": 0.03, "coal": 0.06, "run": 0.10, "idle": 0.14, "duck": 0.05, "aim": 0.08, "fall_off": 0.05}
const AWAY := Vector3(0, -300, 0)
var game: Node
var pic: Node
var spare: RefCounted = preload("res://crew/spare.gd").new()
var _f := {}                                                    # id -> Soul
class Soul:                                                      # what the eyes keep of one of them
	var fig := Fig.new(0.45, 0.5, 1.0); var raw := ""; var actn := -1; var act := "idle"; var t := 0.0; var mix := 1.0; var fade := 0.1
	var o := PackedFloat32Array(); var d := PackedFloat32Array(); var was := PackedFloat32Array(); var legs := PackedFloat32Array()      # the pose wanted, shown, before; the legs of a run
	var sq := 0.0; var sqv := 0.0; var lean := Vector2.ZERO; var leanv := Vector2.ZERO; var flop := Vector2.ZERO; var flopv := Vector2.ZERO; var slow := 0.0; var slowyaw := 0.0
	var w := randf() * 6.0; var breath := randf() * 9.0; var yaw := 0.0; var side := 1.0; var idle := 0.0; var fear := 0.0; var fear_ := 0.0; var fear_t := 0.0; var look := 0.0; var blink := randf() * 3.0; var eyes := Vector2.ZERO
	var held := 0; var got := 1.0; var fly := 1.0; var tool := Transform3D(); var tool_t := 1.0; var tool_k := 0; var steam := 0.5; var foot := 0.0; var talk := 0.0; var p := Vector3.INF; var hop := 1.0; var hop_p := Vector3.ZERO; var cart := 9.0; var cart_p := Vector3.ZERO; var out := 0.0
	var tail := [Vector3.INF, Vector3.INF]
	func _init() -> void: for a: PackedFloat32Array in [o, d, was, legs]: a.resize(M.N)
func setup(g: Node) -> void: game = g; pic = g.pic; spare.setup(g)
func colours(who: String) -> Array: return (game.data.who(who).colours as Array).map(func(s: String) -> Color: return Color(s))
func talk(id: String, s: float) -> void: if _f.has(id): _f[id].talk = s
func _mesh(w: String) -> ArrayMesh: return Mesh_.get_("crew/mesh/" + w)
func prepare() -> bool:
	for w: String in K: _mesh(w); _mesh(w + "_low")
	for w: String in ["shovel", "hammer", "cup", "lump", "ring", "handcar", "spare"]: _mesh(w)
	return true
func pose(dt: float) -> void:
	if pic == null: return
	for id: String in _f.keys(): if not game.players.has(id): _f.erase(id)
	for id: String in game.players:
		if not _f.has(id): _f[id] = Soul.new()
		_one(game.players[id], _f[id], dt, id == game.link.me)
	spare.pose(dt)
# ------------------------------------------------------------------ what he is at
func _begin(f: Soul, act: String, q: Dictionary) -> void:
	if act == "coal" and game.S.phase == "fight":                # the rules say "coal" for three jobs; the eye tells them apart
		var fb: Dictionary = game.deck.place("firebox"); if fb and fb.p.distance_to(q.p) > 2.2: act = "wind" if game.S.spare and game.deck.mounts.has("l2") and game.deck.mounts.l2.p.distance_to(q.p) < 1.6 else "lift"
	if f.act == "handcar" and act != "handcar" and f.p.is_finite(): f.hop = 0.0; f.hop_p = f.p; f.cart = 0.0; f.cart_p = f.p      # from the car on to the train in one leap
	f.was = f.d.duplicate(); for i: int in [M.TURN, M.TA, M.LOOK]: f.was[i] = wrapf(f.was[i], -180.0, 180.0)
	f.act = act; f.t = 0.0; f.fade = FADE.get(act, 0.10); f.mix = 0.0; f.sqv += {"load": 2.0, "take": 2.0, "knocked": 4.0, "idle": 0.8}.get(act, 0.0)
	if act == "knocked": f.out = 1.3
func _act(q: Dictionary, f: Soul, dt: float) -> void:
	f.t += dt; var a: String = q.act
	if q.actn != f.actn or a != f.raw:
		var calm: bool = a in ["idle", "run", "carry"] and q.actn == f.actn or a == "idle"; f.actn = q.actn; f.raw = a
		if not calm: _begin(f, a, q); return
	if f.act == a:
		if a == "wave" and game.state != "play" and f.t > 3.1: f.t = 0.0
	elif a in ["idle", "run", "carry"]:
		var least: float = LEAST.get(f.act, 0.0); if f.act in ["cheer", "wave"] and q.speed > 0.6: least = 0.0
		if f.t >= least: _begin(f, a, q)
	if f.act == "knocked" and f.t > 0.5 and game.S.phase == "over": _begin(f, "dazed", q); f.fade = 0.2
# ------------------------------------------------------------------ one of them
func _one(q: Dictionary, f: Soul, dt: float, mine: bool) -> void:
	var b: Dictionary = K[q.who]; var s := minf(dt, 0.02); _act(q, f, dt); var go: bool = q.speed > 0.6 and q.at < 0 and not q.off
	f.breath += dt; f.w += dt * q.speed * b.pace * (1.0 if not go or q.speed > 2.5 else 1.25); f.talk = maxf(0.0, f.talk - dt); f.idle = f.idle + dt * (1.0 if game.state == "play" else 0.45) if f.act == "idle" and not go and q.held.is_empty() and q.gun < 0 else 0.0; f.out = maxf(0.0, f.out - dt)
	# which way he looks: who walks away from the eye shows his profile, not only his hat
	f.yaw = lerp_angle(f.yaw, q.yaw, 1.0 - exp(-dt * 20.0)); var off_ := sin(f.yaw); if absf(off_) > 0.3: f.side = signf(off_)
	var far := smoothstep(0.15, 0.85, -cos(f.yaw)); var work: bool = f.act in ["aim", "fire", "swing", "coal", "load", "mend", "lift", "wind", "haul"]; var yaw: float = f.yaw - (f.side * 0.55 if f.act == "coal" else 0.0 if work else far * f.side * 0.42)
	# springs: the body leans into a start and out of a stop, the head and all that hangs comes after
	f.slow = lerpf(f.slow, q.speed if go else 0.0, 1.0 - exp(-dt * 9.0)); f.slowyaw = lerp_angle(f.slowyaw, f.yaw, 1.0 - exp(-dt * 10.0)); var push := Vector2(clampf(((q.speed if go else 0.0) - f.slow) * 4.2, -20.0, 14.0), clampf(angle_difference(f.slowyaw, f.yaw) * 16.0 * minf(f.slow, 1.0), -14.0, 14.0))
	f.leanv += ((push - f.lean) * 240.0 - f.leanv * 17.0) * s; f.lean += f.leanv * s; var n := 1 if dt <= 0.02 else 2; for i in n: f.flopv += ((-f.leanv * 0.055 - f.flop) * 170.0 - f.flopv * 9.0) * s; f.flop += f.flopv * s
	f.sqv += (-f.sq * 340.0 - f.sqv * 15.0) * s; f.sq += f.sqv * s
	if absf(push.x) > 9.0 and f.foot <= 0.0 and q.p.y > 1.0: f.foot = 0.4; for i in 2: pic.born(q.p + Vector3(randf_range(-0.2, 0.2), 0.08, 0.1), Vector3(-sin(f.yaw) * signf(push.x), 0.35, -cos(f.yaw) * signf(push.x)) * randf_range(0.8, 1.6), pic.SMOKE, randf_range(0.20, 0.30), 0.40, pic.smoke, 0.0, 3.0, 0.3, randf() * 6.0)
	f.foot -= dt
	_feel(q, f, dt); var x := {"full": not q.held.is_empty(), "n": q.held.size(), "gun": q.gun >= 0, "speed": q.speed if go else 0.0, "fear": f.fear, "idle": f.idle, "breath": f.breath, "side": -f.side, "to": Vector3(0, 0.95, 0.7)}
	var size: float = b.size; var hop := Vector3.ZERO; if f.hop < 1.0: f.hop = minf(1.0, f.hop + dt / 0.42); hop = (f.hop_p - q.p) * (1.0 - f.hop) + Vector3(0, 2.2 * sin(f.hop * PI), 0)
	var at: Vector3 = q.p + hop; var turn := Basis(Vector3.UP, yaw); var gun := _gun_near(q, f); if gun.is_finite(): x.to = (turn.inverse() * (gun - at)) / size; x.to = Vector3(clampf(x.to.x, -0.75, 0.75), x.to.y, clampf(x.to.z, 0.35, 1.0))
	# the pose, and out of the one before
	M.fill(f.o, q.who, b, f.act if not (go and f.act == "idle") else "run", f.t, f.w, x); var o := f.o
	if go and f.act in ["take", "load", "swing", "cheer", "wave", "duck", "knocked"] and not (f.act == "swing" and q.who == "pim"):      # the hands do one thing and the feet another
		M.stand(f.legs, q.who, b, f.w, x); M.run(f.legs, q.who, b, f.w, x); for i: int in [M.AX, M.AY, M.AZ, M.BX, M.BY, M.BZ, M.AP, M.BP]: o[i] = f.legs[i]
		o[M.JUMP] += f.legs[M.JUMP]
	f.mix = minf(1.0, f.mix + dt / maxf(f.fade, 0.01)); var m := f.mix * f.mix * (3.0 - 2.0 * f.mix); var d := f.d
	if m >= 1.0: for i in M.N: d[i] = o[i]
	else: for i in M.N: d[i] = f.was[i] + (o[i] - f.was[i]) * m
	if f.mix > 0.35: d[M.PROP] = o[M.PROP]; d[M.TOOL] = o[M.TOOL]
	if f.talk > 0.0: d[M.JAW] = maxf(d[M.JAW], 12.0 + 12.0 * sin(f.breath * 22.0))
	_look(q, f, b, yaw, far, work, dt)
	var root := Transform3D(turn.scaled(Vector3.ONE * size), at + Vector3(0, maxf(0.0, d[M.JUMP]) * size, 0)); if f.act == "fall_off": root.basis = turn * Fig.R(f.t * 330.0, 0, f.t * 160.0) * size; root.origin.y += 0.6
	if f.hop < 1.0: root.basis = turn * Fig.R(360.0 * M.s_(0.1, 0.9, f.hop), 0, 0) * size; root.origin.y += 0.5 * sin(f.hop * PI)
	if q.p.y > 1.0 and not q.off and f.hop >= 1.0 and game.state == "play" and game.train.has_method("lean"): root = game.train.lean(q.p) * root      # the wagon gives way after a shot
	_bones(q.who, b, f, root, dt); _show(q, f, b, root, yaw, go, mine, dt); f.p = at
func _gun_near(q: Dictionary, f: Soul) -> Vector3:                # the breech of the gun he is at, or of the nearest when he loads one
	if q.at >= 0: return game.gun_p(q.at) + Vector3(0, 1.06, 0) - Vector3(cos(q.aim), 0, sin(q.aim)) * 0.42
	if f.act != "load" or f.t > 0.4: return Vector3.INF
	var best := 1.9; var o := Vector3.INF; for i: int in game.S.guns.size(): var p: Vector3 = game.gun_p(i); var l := Vector2(p.x - q.p.x, p.z - q.p.z).length(); if l < best: best = l; o = p + Vector3(0, 1.22, 0)
	return o
func _feel(q: Dictionary, f: Soul, dt: float) -> void:            # what frightens him just now
	f.fear_t -= dt
	if f.fear_t <= 0.0:
		f.fear_t = 0.12; f.fear_ = 0.0; var S: RefCounted = game.S
		if S.phase == "fight" and not q.off:
			if S.hull < S.full * 0.25: f.fear_ = 0.75
			elif q.hearts <= 1: f.fear_ = 0.55
			for g: Object in game.foes.all:
				if g.dead: continue
				var l: float = (g.at() - q.p).length() - g.r(); if g.boss and l < 9.0: f.fear_ = maxf(f.fear_, 0.6)
				if g.act == "wind" and l < 2.6: f.fear_ = 1.0
			for g: Dictionary in game.foes.throws: if Vector2(g.b.x - q.p.x, g.b.z - q.p.z).length() < 1.4: f.fear_ = 1.0
	f.fear = move_toward(f.fear, f.fear_, dt * (9.0 if f.fear_ > f.fear else 2.2))
func _look(q: Dictionary, f: Soul, _b: Dictionary, yaw: float, far: float, work: bool, dt: float) -> void:
	var d := f.d; var want: float = d[M.LOOK]; var eye := Vector2(d[M.PX], d[M.PY]); var calm: bool = f.act in ["idle", "run", "carry"]
	if game.state == "play" and (calm and f.idle < 2.6 or f.act == "aim"):
		var best := 13.0; var to := Vector3.ZERO; for g: Object in game.foes.all: if not g.dead: var l: float = (g.at() - q.p).length(); if l < best: best = l; to = g.at() - q.p
		if best < 13.0: var a := rad_to_deg(angle_difference(yaw, atan2(to.x, to.z))); if absf(a) < 120.0: want += clampf(a, -58.0, 58.0) * (0.75 if f.act != "run" else 0.3); eye.x += clampf(a / 70.0, -1.0, 1.0)
	if f.act not in ["fall_off", "knocked", "dazed", "handcar"] and f.hop >= 1.0: want += (-sin(yaw) * 30.0 - far * f.side * 34.0) * (0.35 if work else 1.0)
	if game.state != "play": d[M.NOD] -= 15.0; want *= 0.5; eye = eye * 0.5 + Vector2(0, 0.35)      # on the title they look at whoever holds the phone
	f.look = lerpf(f.look, clampf(want, -84.0, 84.0), 1.0 - exp(-dt * 16.0)); d[M.LOOK] = f.look; f.eyes = f.eyes.lerp(eye.limit_length(1.0), 1.0 - exp(-dt * 24.0))
	f.blink -= dt; if f.blink < 0.0: f.blink = randf_range(1.6, 4.6) if randf() > 0.2 else 0.24
	if f.blink < 0.11 and d[M.LID] > -0.7: d[M.LID] = 1.0
## the shovel held level, and so on: where the tool is
func _bones(who: String, b: Dictionary, f: Soul, root: Transform3D, dt: float) -> void:
	var g := f.fig; var d := f.d; var R := Fig.R; var sq := clampf(1.0 - d[M.SQ] - f.sq, 0.6, 1.45)
	var rest := Vector3(0, b.hip + b.up, b.back); var hip := Transform3D(Fig.R(d[M.LEAN] + f.lean.x, d[M.TURN], d[M.ROLL] + f.lean.y) * Fig.sq(sq), Vector3(d[M.SIDE], (b.hip - d[M.LOW]) * lerpf(1.0, sq, 0.5), b.back + d[M.AHEAD]))
	var ch := hip * Transform3D(Fig.R(d[M.BOW], d[M.TWIST], -d[M.ROLL] * 0.5), Vector3(0, b.up, 0)); var nod: float = d[M.NOD] - (d[M.LEAN] + f.lean.x + d[M.BOW]) * 0.6 + f.flop.x * 0.8; var tilt: float = d[M.TILT] - d[M.ROLL] * 0.3 - f.flop.y * 0.8; var hd: Transform3D
	if who == "tipple":                                          # his face is on his belly: he looks with all of himself
		ch = ch * Transform3D(Fig.R(nod * 0.35, d[M.LOOK] * 0.62, tilt * 0.5), Vector3.ZERO); var pop := maxf(0.0, f.sqv * 0.02) + maxf(0.0, d[M.NOD] * -0.006) * float(f.act == "cheer")
		if f.act == "cheer" and d[M.NOD] < -3.0: hd = Transform3D(Fig.R(-18, 0, 20), Vector3(d[M.RX] + 0.02, d[M.RY] - 0.02, d[M.RZ]))      # the lid is in his hand
		else: hd = ch * Transform3D(Fig.R(f.flop.x * 0.5 + 3.0 * sin(f.w * 2.0) * minf(f.slow, 1.0), 0, f.flop.y * 0.5 - 6.0 * pop), b.head + Vector3(0, pop + 0.02 * absf(sin(f.w)) * minf(f.slow, 1.0), 0))
	else: hd = ch * Transform3D(Fig.R(nod, d[M.LOOK] - d[M.TURN] * 0.0, tilt) * b.big, b.head + Vector3(0, 0, 0.10 * clampf(f.slow * 0.2, 0.0, 1.0) if who == "oona" else 0.0))
	g.bone(HIP, hip); g.bone(CHEST, ch); g.bone(HEAD, hd); var shr := Vector3(0, d[M.SHRUG], 0); g.p(SL, ch * (b.sh + shr)); g.p(SR, ch * (b.sh * Vector3(-1, 1, 1) + shr)); g.p(LL, hip * b.leg); g.p(LR, hip * (b.leg * Vector3(-1, 1, 1)))
	# what he holds, then the hands on it
	var t := Transform3D(Basis(), Vector3(d[M.TX], d[M.TY], d[M.TZ])); var k := int(d[M.TOOL] + 0.5); var hl := Vector3(d[M.LX], d[M.LY], d[M.LZ]); var hr := Vector3(d[M.RX], d[M.RY], d[M.RZ]); var h: float = d[M.HANG]
	if h > 0.0: hl = hl.lerp(ch * (hl - rest), h); hr = hr.lerp(ch * (hr - rest), h)
	if k == 1: t.basis = Fig.R(d[M.TB], d[M.TA], 0) * Basis(Vector3.UP, deg_to_rad(d[M.TC])); hl = hl.lerp(t * Vector3(0, 0.12, 0), d[M.GL]); hr = hr.lerp(t * Vector3(0, -0.40, 0), d[M.GR])
	elif k == 3: t = Transform3D(Fig.R(d[M.TB], 0, 0) * 1.25, hl); hr = hr.lerp(t * Vector3(0, 0.12, 0), d[M.GR])
	elif k == 2: t = Transform3D(Fig.R(d[M.TB], 0, 0) * 1.25, hr); hl = hl.lerp(t * Vector3(0, 0.12, 0), d[M.GL])
	else: t = ch * Transform3D(Fig.R(-14, 0, 152) * 0.9, Vector3(0.14, 0.24, -0.50 if who != "tipple" else -0.56))
	if k != f.tool_k: f.tool_k = k; f.tool_t = 0.0 if k < 2 else 1.0
	f.tool_t = minf(1.0, f.tool_t + dt / 0.08); f.tool = t if f.tool_t >= 1.0 else f.tool.interpolate_with(t, clampf(dt * 40.0, 0.0, 1.0))
	for i in 2:
		var side := 1.0 - 2.0 * i; var p := hl if i == 0 else hr; var a := g.t[SL + i].origin; var far := p - a; var most: float = b.arm * 1.18; if far.length() > most and k == 0 and f.held == 0 and f.fly >= 1.0: p = a + far.normalized() * most
		g.p(HL + i, p); g.bend(EL + i, SL + i, HL + i, b.arm, Vector3(side, -0.6, -0.25) if p.y < a.y + 0.5 else Vector3(side, 0.0, -0.3)); var y := (p - g.t[EL + i].origin).normalized(); var z := Vector3(1, 0, 0.3).cross(y).normalized(); g.bone(HL + i, Transform3D(Basis(y.cross(z), y, z) * Fig.R(d[M.LW + i], 0, 0), p))
		var q := Vector3(d[M.AX + 3 * i], d[M.AY + 3 * i], d[M.AZ + 3 * i]); g.bone(FL + i, Transform3D(Fig.R(d[M.AP + i], side * (14.0 if who != "tipple" else 24.0) + d[M.TURN] * 0.25, 0) * b.fs, q)); g.bend(KL + i, LL + i, FL + i, b.shin, Vector3(side * 0.35, 0, 1))
	# the face
	var e := ch if who == "tipple" else hd; var lid: float = d[M.LID]; var open: float = b.open; open = lerpf(open, 4.0, clampf(lid, 0.0, 1.0)) + 34.0 * clampf(-lid, 0.0, 1.0); g.bone(LID, e * Transform3D(Fig.R(-open, 0, 0), b.eye)); g.bone(PUP, e * Transform3D(Basis(), b.eye + Vector3(f.eyes.x * 0.038, f.eyes.y * 0.036, 0.0)))
	var brow: float = d[M.BROW]; var jaw: float = maxf(0.0, d[M.JAW]); var flop := f.flop; var out_ := f.out
	match who:
		"gaskell":
			for i in 2: var side := 1.0 - 2.0 * i; g.bone(BL + i, e * Transform3D(Fig.R(0, side * 16.0, -side * (18.0 * brow + (4.0 if brow == 0.0 else 0.0))), b.eye + Vector3(side * 0.17, 0.195 + 0.03 * maxf(0.0, brow) + 0.05 * maxf(0.0, -lid) - 0.02 * maxf(0.0, -brow), 0.085)))
			g.bone(JAW, hd * Transform3D(Fig.R(jaw, 0, 0), Vector3(0, -0.15, 0.17))); g.bone(HAT, hd * Transform3D(Fig.R(-18.0 + flop.x * 0.9, 0, -8.0 - flop.y), Vector3(0.02, 0.215 + clampf(f.sqv * 0.02, 0.0, 0.25) + 0.5 * out_ * out_ * float(f.act == "knocked"), -0.05))); g.bone(X0, hd * Transform3D(Fig.R(flop.x, 0, flop.y * 1.5), Vector3(0, 0.035 - 0.006 * jaw * 0.1, 0.425))); _scarf(f, root, ch * Vector3(-0.10, 0.40, -0.34), 0.40, X2, X1, dt)
		"oona":
			g.p(X0, ch * Vector3(0, 0.72, -0.04 - 0.10 * clampf(f.slow * 0.2, 0.0, 1.0))); g.bone(JAW, hd * Transform3D(Fig.R(5.0 + jaw, 0, 0), Vector3(0, -0.05, 0.12))); g.bone(HAT, hd * Transform3D(Fig.R(-8.0 + flop.x * 0.7, 0, -flop.y * 0.8), Vector3(0, 0.155 + clampf(f.sqv * 0.02, 0.0, 0.25) + 0.5 * out_ * out_ * float(f.act == "knocked"), -0.03)))
			var wt: Transform3D = ch * Transform3D(Fig.R(6.0 - flop.x * 2.2, -12, 18.0 - flop.y * 3.0 + 7.0 * sin(f.w) * minf(f.slow, 1.0)) * 0.82, Vector3(-0.30, -0.24, 0.36)); if d[M.PROP] > 1.0: wt = Transform3D(Fig.R(-38, 0, 0) * 0.95, g.t[HL].origin + Vector3(0, 0.10, 0.10))
			g.bone(X1, wt); g.p(BR, (ch * Vector3(0, 0.1, 0.3) + wt.origin) * 0.5 + Vector3(0.0, -0.14, 0.14)); _scarf(f, root, ch * Vector3(-0.06, 0.34, -0.20), 0.46, BL, X2, dt)
		"pim":
			var sniff: float = sin(f.breath * 26.0) * 3.0 * float(fmod(f.breath, 2.3) < 0.5 or f.idle > 2.6); g.bone(X0, hd * Transform3D(Fig.R(sniff * 2.0, 0, sniff) * (1.0 + 0.02 * sniff), Vector3(0, -0.03 + 0.006 * sniff, 0.49))); g.bone(JAW, hd * Transform3D(Fig.R(jaw, 0, 0), Vector3(0, -0.17, 0.26)))
			var hat: Transform3D = hd * Transform3D(Fig.R(-10.0 + flop.x * 1.2, 0, -flop.y * 1.4 + 4.0 * sin(f.w) * minf(f.slow, 1.0)), Vector3(0, 0.15 + 0.03 * absf(cos(f.w)) * minf(f.slow, 1.0) + clampf(f.sqv * 0.02, 0.0, 0.3) + 0.4 * out_ * out_ * float(f.act == "knocked"), -0.02)); g.bone(HAT, hat); var fl := floorf(pic.t * 12.0); g.bone(X1, hat * Transform3D(Fig.R(-46.0 * clampf(f.slow * 0.3, 0.0, 1.0) + 10.0 * sin(fl * 1.7), 0, 14.0 * sin(fl * 2.6)) * (0.0001 if out_ > 0.0 else 1.25 + 0.30 * sin(fl * 2.1)), Vector3(0, 0.40, 0.45)))
		"tipple":
			for i in 2: var side := 1.0 - 2.0 * i; g.bone(BL + i, e * Transform3D(Fig.R(0, side * 20.0, -side * (20.0 * brow + 6.0)), b.eye + Vector3(side * 0.195, 0.200 + 0.05 * maxf(0.0, brow) + 0.06 * maxf(0.0, -lid) + 0.02 * clampf(lid, 0.0, 1.0), 0.07)))
			g.bone(JAW, ch); g.bone(HAT, hd); g.bone(X0, ch * Transform3D(Fig.R(clampf(-flop.x * 3.0 - d[M.LEAN] * 0.4, -70.0, 70.0) + 5.0 * sin(f.w) * minf(f.slow, 1.0), 0, 0), Vector3(0, 0.24, 0))); var el := g.t[EL].origin.lerp(g.t[HL].origin, 0.55); var al := (g.t[HL].origin - g.t[EL].origin).normalized(); g.bone(X1, Transform3D(Basis(al, Vector3.UP.slide(al).normalized(), al.cross(Vector3.UP.slide(al).normalized())) * Fig.R(clampf(flop.x * 2.0 + 10.0 * sin(f.w) * minf(f.slow, 1.0), -50.0, 50.0), 0, 0), el))
			if absf(al.y) > 0.8: g.bone(X1, Transform3D(Fig.R(0, 90, 0), el))
func _scarf(f: Soul, root: Transform3D, from: Vector3, l: float, mid: int, end: int, dt: float) -> void:      # two links that trail in the wind of the train and of his own running
	var a := root * from; l *= root.basis.y.length(); var wind := Vector3(-clampf(game.speed * 0.10, 0.0, 1.4), -0.55, -0.15) - root.basis.z.normalized() * minf(f.slow * 0.22, 1.0); var t: float = pic.t * 9.0
	for i in 2:
		var to := a + wind.normalized() * l + Vector3(0, 0.10 * sin(t - i * 1.6), 0.07 * sin(t * 0.7 - i)) * minf(1.0, 0.2 + game.speed * 0.08); var p: Vector3 = f.tail[i]; if not p.is_finite() or p.distance_to(a) > l * 2.5: p = to
		p = p.lerp(to, 1.0 - exp(-dt * (13.0 - 4.0 * i))); p = a + (p - a).limit_length(l * 1.15); f.tail[i] = p; f.fig.p(mid if i == 0 else end, root.affine_inverse() * p); a = p
# ------------------------------------------------------------------ on to the picture
func _show(q: Dictionary, f: Soul, b: Dictionary, root: Transform3D, yaw: float, go: bool, mine: bool, dt: float) -> void:
	var g := f.fig; var d := f.d; var flash := 0.85 if f.act == "knocked" and f.t < 0.09 else 0.5 if q.safe and fmod(f.breath, 0.24) > 0.12 and not q.off else 0.0; var size: float = b.size; var own := root.basis.orthonormalized(); var still := f.act in ["handcar", "fall_off"]
	pic.figure(_mesh(q.who + ("_low" if pic.tier == 2 or pic.tier == 1 and not mine and game.players.size() > 2 else "")), g, root, Color.WHITE, Color(0, flash, 0))
	if f.tool_k >= 2: pic.draw(_mesh("hammer"), root * f.tool)
	elif q.gun < 0 and not still: pic.draw(_mesh("shovel"), root * f.tool)
	if f.act == "coal" and f.t < 0.31: pic.draw(_mesh("lump"), root * f.tool * Transform3D(Fig.R(90, 40, 0) * 1.15, Vector3(0, 0.76, 0.14)))
	elif f.act == "coal" and f.t < 0.42: var k := (f.t - 0.31) / 0.11; pic.draw(_mesh("lump"), Transform3D(own * Fig.R(k * 300.0, 0, 40), root * Vector3(0, 1.0 + 0.25 * sin(k * PI), 1.15 + 0.9 * k)))
	if d[M.PROP] > 0.5 and d[M.PROP] < 1.5: pic.draw(_mesh("cup"), root * Transform3D(Fig.R(-22.0 * float(d[M.LID] > 0.8), 0, 0) * 1.15, g.t[HR].origin + Vector3(0, 0.10, 0.06))); if d[M.PROP] > 1.0003: var s: Vector3 = root * (g.t[CHEST] * Vector3(0, 0.36, 0.90)); var c: Vector3 = root * (g.t[HR].origin + Vector3(0, 0.18, 0.06)); pic.dab((s + c) * 0.5, c - s, 0.09, Color("#a8562a"), 0.3)
	# what he carries, large
	if q.held.size() > f.held: f.got = 0.0
	if f.act == "load" and q.held.size() < f.held: f.fly = 0.0
	f.held = q.held.size(); f.got = minf(1.0, f.got + dt / 0.22); f.fly = minf(1.0, f.fly + dt / 0.13); var up: Vector3
	match q.who:
		"oona": up = g.t[HAT] * Vector3(0, 0.27, 0) + Vector3(0, 0.29, 0)
		"tipple": up = g.t[HR].origin + Vector3(0, 0.38, 0.08)
		_: up = (g.t[HL].origin + g.t[HR].origin) * 0.5 + Vector3(0, 0.31, 0.0)
	var tip := own * Fig.R(f.flop.x * 1.4, 20, -f.flop.y * 1.4 + (5.0 * sin(f.w) if go else 0.0)); var y := 0.0
	for i in q.held.size():
		var n: Variant = q.held[i]; if not n is int: continue
		var p: Vector3 = root * up + Vector3(0, y, 0) + own * Vector3(-f.flop.y, 0, f.flop.x) * 0.012 * i; var last: bool = i == q.held.size() - 1
		if last and f.got < 1.0: var k := M.back_(f.got); p = (root * Vector3(0, 0.45, 0.95)).lerp(p, k); pic.draw(game.train.ammo_mesh(n), Transform3D(tip * Fig.R((1.0 - f.got) * -240.0, 0, 0) * (0.82 + 0.3 * sin(f.got * PI)), p))
		else: pic.draw(game.train.ammo_mesh(n), Transform3D(tip * 0.82, p))
		y += 0.57
	if q.gun >= 0 and q.gun < game.S.guns.size(): game.train.gun(q.gun, Transform3D(Basis(Vector3.UP, yaw - PI / 2) * Fig.R(0, 0, f.flop.x + 4.0 * sin(f.w)), root * Vector3(0, b.top - 0.02 - d[M.LOW], 0.04)), 0.0)
	_air(q, f, b, root, go, dt)
	if f.act == "handcar" or f.cart < 0.9: _car(f, q, size, dt)
	if mine and game.state == "play" and not q.off: var z: Vector3 = q.p; z.y = 1.225 if z.y > 1.0 else z.y; pic.draw(_mesh("ring"), Transform3D(Basis.from_scale(Vector3(1.05, 1, 1.05)), z), Color.WHITE, Color.BLACK, false)
func _air(q: Dictionary, f: Soul, b: Dictionary, root: Transform3D, go: bool, dt: float) -> void:      # steam, dust, sweat and stars: small
	f.steam -= dt * (1.0 + 3.0 * f.fear + (4.0 if f.act in ["knocked", "fire", "swing"] else 0.0) + (1.0 if go else 0.0))
	if q.who == "tipple" and f.steam < 0.0: f.steam = randf_range(0.5, 0.9); var s: Vector3 = root * (f.fig.t[CHEST] * Vector3(0, 0.42, 0.88)); pic.born(s, Vector3(-game.speed * 0.05, 1.3, 0) + root.basis.z.normalized() * 0.7, pic.SMOKE, 0.30, 0.62, pic.smoke, -0.6, 2.0, 0.5, randf() * 6.0)
	if q.who == "gaskell" and go and q.speed > 3.0:
		var n := floorf(f.w / PI + 0.5); if int(n) != int(floorf((f.w - dt * q.speed * b.pace) / PI + 0.5)): pic.born(q.p + Vector3(0, 0.07, 0.05), Vector3(0, 0.4, 0) - root.basis.z.normalized() * 0.5, pic.SMOKE, 0.20, 0.34, pic.smoke, 0.0, 3.0, 0.3, randf() * 6.0)
	var hd: Vector3 = root * (f.fig.t[HEAD] * Vector3(0, 0.25, 0))
	if f.fear > 0.45 and not q.off: for i in 2: var k := fmod(f.breath * 1.7 + i * 0.5, 1.0); var s := 1.0 - 2.0 * i; var v := Vector3(s * (0.42 + 0.50 * k), 0.16 + 0.55 * k - 0.9 * k * k, 0.1); pic.dab(hd + v, Vector3(s * 0.15, 0.16 - 0.28 * k, 0).normalized() * 0.28, 0.13, Color("#c9f4ff"), float(i))
	if f.act == "dazed" or f.act == "knocked" and f.t > 0.2: for i in 3: var a := f.breath * 4.0 + i * TAU / 3.0; pic.air(hd + Vector3(cos(a) * 0.55, 0.30 + 0.06 * sin(a * 2.0), sin(a) * 0.38), 0.34, pic.STAR, Color("#ffd84a"), i * 3.0, 0.3, a)
func _car(f: Soul, q: Dictionary, size: float, dt: float) -> void:      # the handcar: its floor under his feet, the lever at his hands; left alone it rolls back
	var p: Vector3 = f.p if f.act == "handcar" and f.p.is_finite() else f.cart_p; var c := sin(f.t * 9.0) if f.act == "handcar" else 0.3
	if f.act != "handcar": f.cart += dt; p.x -= f.cart * f.cart * 7.0
	var g: RefCounted = _carts.get_or_add(f, Fig.new(0.1, 0.7, 1.0)); var w: float = pic.t * 9.0; g.bone(0, Transform3D()); g.bone(1, Transform3D(Fig.R(28.0 * c - 2.0, 0, 0), Vector3(0, 1.02, 0))); g.bone(2, Transform3D(Fig.R(rad_to_deg(w), 0, 0), Vector3(0, 0.23, 0.66))); g.bone(3, Transform3D(Fig.R(rad_to_deg(w), 0, 0), Vector3(0, 0.23, -0.66)))
	var t := Basis(Vector3.UP, PI / 2) * size; pic.figure(_mesh("handcar"), g, Transform3D(t * Fig.R(1.5 * sin(w * 2.0), 0, 0), p + t * Vector3(0, -0.42 + 0.02 * absf(sin(w)), 0.80)))
var _carts := {}
