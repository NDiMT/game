extends Node3D
## A friend: a skeleton in the armour he died in. Looks along +z, stands on his origin. Same calls as art/hero.gd:
##   setup(seat, cls)   arm(id) = weapon id of game/items.gd   pose(speed, side, look_up, dt) every frame   act(name) = the deeds of ARCHITECTURE.md   carry(on)   capsules() for light.bodies
##   wear({helm chest hands feet: id or ""}, now) armour (dark/heroes/armour.gd), read a piece a frame unless now
##   anchors: head, hand_r, hand_l, arm (where a friend's skull is carried)
## A deed is a list of keys [share of its length, how it gets there (<1 fast first, >1 fast last), {channel: goal}] in dark/heroes/deeds.gd; what a key does not name goes back to rest.
const Rig := preload("res://dark/hands/rig.gd")
const Arm := preload("res://dark/hands/arm.gd")
const Deeds := preload("res://dark/heroes/deeds.gd")
const Look := preload("res://dark/heroes/looks.gd")
const Light := preload("res://dark/light.gd")
const Armour := preload("res://dark/heroes/armour.gd")
const CLASSES := ["knight", "ranger", "mage", "cleric"]
const FIRST := {"knight": "w:sword:-:0", "ranger": "w:bow:-:0", "mage": "w:wand:-:0", "cleric": "w:censer:-:0"}
const GRIP := Vector3(0.052, -0.086, 0.03)                      # from the wrist to the middle of what the right hand holds, as the model was made
const HOLD := Basis(Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0))      # how a weapon (grip +y, shoots -z) lies in the hand as it was made
var mat: ShaderMaterial
var anchors := {}
var cls := "knight"
var arm_id := ""
var weapon: Node3D
var shield: Node3D
var tall := 1.8
var rig: RefCounted
var worn := {}
var _seat := 0
var _dress := false                                             # armour on its way: its pieces are read one a frame
var _mesh: MeshInstance3D
var _r: Node3D; var _l: Node3D                                  # the fists: grip along +y, what shoots along -z
var _t := randf() * 9.0
var _walk := 0.0; var _speed := 0.0; var _hurt := 0.0; var _side := 0.0
var _acts := []                                                 # [name, seconds, length, keys]
var _carries := false; var _up := false; var _block := 0.0; var _away := false; var _draw := 0.0; var _pull := 0.0; var _fresh := 0
var _cl := 0.0; var _clv := 0.0; var _sw := 0.0; var _swv := 0.0; var _yaw := 0.0; var _hem := 0.0      # cloth: how far it blows back and aside, on springs
var _cur := {}                                                  # the goals of this frame, by channel

func setup(seat: int, cls_: String) -> void:
	Light.begin(); for c in get_children(): c.queue_free()
	_seat = seat; cls = cls_ if cls_ in CLASSES else "knight"; mat = Look.material(cls)
	rig = Rig.new("heroes/" + cls, mat); _mesh = MeshInstance3D.new(); _mesh.mesh = rig.mesh; _mesh.material_override = mat; _mesh.custom_aabb = AABB(Vector3(-1.3, -0.3, -1.3), Vector3(2.6, 3.0, 2.6)); add_child(_mesh)
	_r = _place("handr", GRIP, HOLD); _l = _place("handl", GRIP * Vector3(-1, 1, 1), HOLD); anchors = {"hand_r": _r, "hand_l": _l}
	anchors.head = _place("head", Vector3(0, 0.16, 0.02)); anchors.arm = _place("chest", Vector3(0.33, 0.02, 0.17))
	shield = null; weapon = null; _acts = []; _take(FIRST[cls]); _dress = not worn.is_empty()
func wear(w: Dictionary, now := false) -> void:
	if w == worn and not now: return
	worn = w.duplicate(); _dress = true
	if now: while _dress: _clothe()
func _clothe() -> void:
	if not Armour.ready("heroes/" + cls, worn): return
	_dress = false; _mesh.mesh = Armour.figure("heroes/" + cls, worn); Armour.dress(mat, worn, Look.DYE[cls][0])
func _place(b: String, p: Vector3, way := Basis()) -> Node3D: var n := Node3D.new(); add_child(n); rig.hang(b, n, p, way); return n
func arm(id: String) -> void: if id != arm_id and id != "": _take(id)
func _take(id: String) -> void:
	arm_id = id; if weapon: weapon.queue_free()
	if shield: shield.queue_free(); shield = null
	weapon = Arm.new(); var f: String = Arm.parse(id)[0]; (_l if f in Arm.LEFT else _r).add_child(weapon); weapon.setup(id, _seat);
	if f in ["skulls", "orb"]: weapon.reparent(self, false)
	if cls == "knight": shield = Arm.new(); _l.add_child(shield); shield.setup("shield:%d" % mini(weapon.grade, 3), _seat)
	mat.set_shader_parameter("spell", Look.SPELL.get(cls, Look.SPELL.knight))

func gauge(k: float) -> void:                                      # 0..1 what he has gathered; with a bow: how far he has pulled the string
	if shield: shield.gauge = k
	_pull = k if weapon and weapon.fam in ["bow", "longbow"] else 0.0
func act(n: String) -> void:
	var hard := 1.0
	if n.begins_with("bash"): hard = 0.75 + n.substr(4).to_int() * 0.16; n = "bash"
	if n in ["throw", "bash", "swing", "swing2", "heavy", "leap"]: _up = false      # nobody says "shielddn": the shield is down again as soon as something else is done
	match n:
		"shieldup": _up = true
		"shielddn": _up = false
		"hurt": _hurt = 1.0; rig.kick("chest", Vector3(-0.30, 0.2, 0.1)); rig.kick("head", Vector3(-0.40, 0.1, 0.2)); _clv += 3.0
		_:
			var f: String = weapon.fam if weapon else "sword"; var d: Array = Deeds.find(n, f, cls)
			if d.is_empty(): return
			if n in ["arrow", "pierce", "volley"]: _pull = 0.0; if n != "volley" and f in ["bow", "longbow"]: _draw = maxf(_draw, 0.45)        # even a quick arrow comes from a string one has seen
			if n == "throw": _away = true
			if n == "catch": _away = false
			if n == "censer" and f == "bell": weapon.clap = 1.0
			_acts = _acts.filter(func(a): return a[0] == "dodge" and n != "dodge"); _acts.append([n, 0.0, d[0] * hard, d[1]])
func carry(on: bool) -> void: _carries = on

static func way(up: Vector3, fwd: Vector3) -> Quaternion: var z := up.normalized(); var y := -(fwd - z * fwd.dot(z)).normalized(); return Basis(y.cross(z), y, z).get_rotation_quaternion()
static func mix(a: Variant, b: Variant, u: float) -> Variant:
	if a is Array: return [(a[0] as Vector3).lerp(b[0], u), (a[1] as Quaternion).slerp(b[1], u)]
	return (a as Vector3).lerp(b, u)
func _grip(e: Array) -> Array: return [e[0], way(e[1], e[2])] if e.size() == 3 else e
func _goal(ch: String, k: Dictionary) -> Variant: return (_grip(k[ch]) if k[ch] is Array else k[ch]) if k.has(ch) else _cur[ch]
func _keys(k: float, keys: Array) -> void:                       # from what the body does anyway -> key after key -> back to it
	var i := 0
	while i < keys.size() and k >= keys[i][0]: i += 1
	var t0: float = keys[i - 1][0] if i > 0 else 0.0; var t1: float = keys[i][0] if i < keys.size() else 1.0; var u := clampf((k - t0) / maxf(t1 - t0, 0.001), 0.0, 1.0)
	u = pow(u, float(keys[i][1])) if i < keys.size() else smoothstep(0.0, 1.0, u); var a: Dictionary = keys[i - 1][2] if i > 0 else {}; var b: Dictionary = keys[i][2] if i < keys.size() else {}; var out := {}
	for ch: String in _cur: if a.has(ch) or b.has(ch): out[ch] = mix(_goal(ch, a), _goal(ch, b), u)
	for ch: String in out: _cur[ch] = out[ch]

## Channels: r l = [place of the grip, way of the weapon's upright, way it points] in the chest's space as the model was made; hp place of the hips, h c n turns of hips, chest, head; fr fl feet; b the body as a whole
func pose(speed: float, side: float, look_up: float, dt: float) -> void:
	if _dress: _clothe()
	_t += dt; _fresh += 1; _since = 0.0; _speed = lerpf(_speed, speed, minf(1.0, dt * 10.0)); _side = lerpf(_side, side, minf(1.0, dt * 8.0)); var r := rig; r.rest(); var f: String = weapon.fam
	var w := clampf(_speed / 5.0, 0.0, 1.0); var still := 1.0 - minf(1.0, w * 3.0); var per := lerpf(0.92, 0.56, w); _walk = fposmod(_walk + dt / per * minf(1.0, _speed * 1.2), 1.0)
	var br := sin(_t * 1.5); var br2 := sin(_t * 0.75 + 1.0); var s := sin(_walk * TAU); var c2 := cos(_walk * TAU * 2.0)
	var home: Dictionary = Deeds.STAND.get(f, Deeds.STAND.sword); var st: Dictionary = Deeds.FEET[cls]
	_cur = {"r": _grip(home.r), "l": _grip(home.l), "hp": Vector3(0.012 * br2 * still, -0.020 + 0.004 * br * still, 0.0), "h": st.h, "c": home.get("c", Vector3.ZERO), "n": home.get("n", Vector3.ZERO), "fr": st.fr, "fl": st.fl, "b": Vector3.ZERO, "j": Vector3.ZERO}
	# breathing out of habit; the weight goes from one foot to the other
	_cur.c += Vector3(0.018 * br, 0.03 * br2, 0.0) * still; _cur.n += Vector3(-0.012 * br + 0.03 * sin(_t * 0.41), 0.16 * sin(_t * 0.37) * sin(_t * 0.23 + 1.0), 0.02 * br2) * still
	for h: String in ["r", "l"]: _cur[h] = [_cur[h][0] + Vector3(0, 0.006 * br, 0.004 * br2) * still, _cur[h][1]]
	if w > 0.02: _run(w, s, c2, per, home)
	_cur.n += Vector3(-look_up * 0.65, 0, 0); _cur.c += Vector3(-look_up * 0.25, 0, 0)
	_block = move_toward(_block, 1.0 if _up else 0.0, dt * 7.0)
	if _block > 0.0: _blend(Deeds.BLOCK, smoothstep(0.0, 1.0, _block))
	var bow := f in ["bow", "longbow"]; var shot := bow and _acts.any(func(a): return a[0] in ["arrow", "pierce"] and a[1] < 0.10); var far := Arm.back(_pull) if bow else 0.0; _draw = lerpf(_draw, far, 1.0 - exp(-dt * (16.0 if far > _draw else 60.0 if shot else 9.0)))
	var quick := 26.0; var loaded := not (f == "knives" and false)
	for a in _acts:
		a[1] += dt; var k := clampf(a[1] / a[2], 0.0, 1.0); _keys(k, a[3]); quick = 60.0
		match a[0]:
			"arrow", "pierce", "volley": loaded = k > (0.52 if bow and a[0] != "volley" else 0.62) or (a[0] == "volley" and k < 0.3); if f == "crossbow": weapon.cock = clampf(k * 1.4 - 0.35, 0.0, 1.0)
			"knife": loaded = k < 0.32 or k > 0.7
			"blink": _mesh.scale = Vector3(1.0 - 0.85 * sin(PI * k), 1.0 + 0.35 * sin(PI * k), 1.0 - 0.85 * sin(PI * k))
			"bite": _cur.j += Vector3(0.6 * sin(PI * k), 0, 0)
			"grow": _grow(k)
	_acts = _acts.filter(func(a): return a[1] < a[2])
	if bow and _draw > 0.01 and not shot: _blend(Deeds.drawn(_draw, look_up), smoothstep(0.0, 0.30, _draw)); quick = maxf(quick, 40.0)
	if _carries: _cur.l = _grip([Vector3(0.24, 1.13, 0.24), Vector3(-0.75, 0.25, 0.6), Vector3(-0.3, -0.75, 0.3)])
	# cloth hangs on springs: it is blown back by the run, swings on after a turn, and never quite rests
	var yaw := global_rotation.y if is_inside_tree() else 0.0; var spin := clampf(angle_difference(_yaw, yaw) / maxf(dt, 0.001), -6.0, 6.0); _yaw = yaw; var h := minf(dt, 0.03)
	var twist: float = (_cur.c as Vector3).y + (_cur.h as Vector3).y; var tv := clampf((twist - _hem) / maxf(dt, 0.001), -9.0, 9.0); _hem = twist
	_clv += ((0.55 * w + 0.05 * sin(_t * 1.1) + 0.05 * sin(_t * 2.3) + 0.10 * absf(s) * w - _cl) * 60.0 - _clv * 7.0) * h; _cl += _clv * h; _swv += ((-spin * 0.09 - tv * 0.05 - _side * 0.35 + 0.02 * sin(_t * 0.9) - _sw) * 55.0 - _swv * 6.0) * h; _sw += _swv * h; _cl = clampf(_cl, -0.4, 1.4); _sw = clampf(_sw, -0.8, 0.8)
	_drape(w, s)
	r.shift("hips", _cur.hp + _cur.b); r.turn("hips", _cur.h); r.turn("chest", _cur.c); r.turn("head", _cur.n); r.turn("jaw", Vector3(0.04 + 0.03 * maxf(0.0, sin(_t * 0.6)) + 0.05 * w, 0, 0) + _cur.j)
	if f == "greatsword" and _block <= 0.02 and not _away and not _acts.any(func(a): return a[0] in ["bash", "parry", "aside", "throw", "catch"]):      # both fists on the grip
		var g: Array = _cur.r; var q: Quaternion = g[1]; _cur.l = [(g[0] as Vector3) - q * Vector3(0, 0, 0.21), q]; if shield: shield.scale = Vector3.ONE * 0.001
	elif shield: shield.scale = Vector3.ONE
	var cj: Vector3 = r.joint[r.names.chest]
	for i in 2:
		var sd := -1.0 if i == 0 else 1.0; var n: String = "rl"[i]; var g: Array = _cur[n]; var q: Quaternion = g[1]; var p: Vector3 = g[0]; var out := Vector3(sd * 0.75, -0.75, -0.55)
		if p.y > 1.45: out = Vector3(sd * 1.0, 0.1, -0.3)
		r.reach("arm" + n, "fore" + n, "hand" + n, p - cj - q * (GRIP * Vector3(-sd, 1, 1)), q, out, "chest")
		var a: Array = _foot(_cur["f" + n], sd); r.reach("leg" + n, "shin" + n, "foot" + n, a[0], a[1], Vector3(sd * 0.22, 0.0, 1.0), "", Vector3(0, 0, 1))
	r.pose(dt, 24.0 if not _acts.is_empty() else 14.0, quick)
	if bow: weapon.charge = 0.0 if _pull < 1.0 else lerpf(weapon.charge, 0.32, 1.0 - exp(-dt * 5.0)) if weapon.charge > 0.0 else 1.0
	weapon.draw = _draw if bow else 0.0; weapon.loaded = loaded
	if f == "skulls": weapon.position = Vector3(0.0, 1.55 + 0.03 * sin(_t * 1.6), 0.30); weapon.rotation.y = PI
	match f:
		"orb": weapon.position = weapon.position.lerp(_r.position + Vector3(0.0, 0.26 + 0.015 * sin(_t * 1.9), 0.04), minf(1.0, dt * 12.0)); weapon.rotation.y = PI
		"lantern", "icon": weapon.open = move_toward(weapon.open, 1.0 if _acts.any(func(a): return a[0] in ["bolt", "bead", "light"]) else 0.0, dt * 4.0); weapon.flare = maxf(weapon.flare, weapon.open)
		"chakram": loaded = not _acts.any(func(a): return a[0] in ["knife", "arrow", "pierce"] and a[1] > 0.30 * a[2] and a[1] < 0.72 * a[2]); weapon.loaded = loaded; weapon.spin = fmod(weapon.spin + dt * (20.0 if not _acts.is_empty() else 0.6), TAU)
		"repeater": var sh: Array = _acts.filter(func(a): return a[0] in ["arrow", "pierce"]); var kk: float = fposmod(sh[0][1], 0.07) / 0.07 if sh and sh[0][1] < 0.36 else 1.0; weapon.cock = kk; weapon.pump = sin(PI * kk); weapon.loaded = kk > 0.8
	if bow and (_draw > 0.02 or _acts.any(func(a): return a[0] in ["arrow", "pierce"])): var to := Basis.from_euler(Vector3(look_up, PI, 0.0)); weapon.basis = weapon.basis.slerp(_l.basis.orthonormalized().inverse() * to * Basis(Vector3.BACK, 0.25), minf(1.0, dt * 20.0)).orthonormalized()
	elif not f in ["skulls", "orb"]: weapon.basis = weapon.basis.slerp(Basis(), minf(1.0, dt * 14.0)).orthonormalized()
	weapon.pose(dt); if shield: shield.visible = not _away and not _carries; shield.pose(dt)
	if is_inside_tree() and weapon.TIP.has(f): _cut(f, dt)
	if weapon.lit() > 0.0 and is_inside_tree(): mat.set_shader_parameter("own_at", weapon.tip()); mat.set_shader_parameter("own", weapon.colour() * weapon.lit())
	if _hurt > 0.0: _hurt = maxf(0.0, _hurt - dt * 4.0); mat.set_shader_parameter("hurt", _hurt * _hurt)
const BLOWS := ["swing", "swing2", "heavy", "slam", "poke", "toll", "knife"]
var _last_tip := Vector3.INF
func _cut(f: String, dt: float) -> void:                          # the light a blade leaves in the air, while it is fast
	var t: Vector3 = weapon.tip(); var v := t.distance_to(_last_tip) / maxf(dt, 0.001) if _last_tip != Vector3.INF else 0.0; _last_tip = t
	if v < 12.0 or v > 70.0 or not _acts.any(func(a): return a[0] in BLOWS): return
	var glow: Vector3 = weapon.colour() * 1.4
	get_tree().call_group("fx", "arc", self, weapon.global_transform * ((weapon.TIP[f] as Vector3) * 0.4), t, Color(1.6, 1.7, 1.8) if weapon.elem == "-" else Color(0.6 + glow.x, 0.6 + glow.y, 0.6 + glow.z))
func _blend(k: Dictionary, u: float) -> void: for ch: String in k: _cur[ch] = mix(_cur[ch], _goal(ch, k), u)

func _run(w: float, s: float, c2: float, per: float, home: Dictionary) -> void:          # he runs like somebody who remembers his weight
	var long := clampf(_speed * per * 0.30, 0.0, 0.42); var aside := clampf(_side * 6.0 / maxf(_speed, 0.5), -1.0, 1.0); var dir := Vector3(-aside, 0, sqrt(1.0 - aside * aside))
	for i in 2:
		var n: String = "fr" if i == 0 else "fl"; var p := fposmod(_walk + 0.5 * i, 1.0); var z: float; var y := 0.0; var tip := 0.0
		if p < 0.56: var u := p / 0.56; z = lerpf(1.0, -1.0, u); tip = -0.35 * (1.0 - smoothstep(0.0, 0.18, u)) + 0.75 * smoothstep(0.68, 1.0, u); y = 0.05 * smoothstep(0.68, 1.0, u)
		else: var u := (p - 0.56) / 0.44; z = -cos(PI * u); y = 0.05 * (1.0 - u) + 0.17 * sin(PI * minf(1.0, u * 1.05)) * (0.6 + 0.4 * w); tip = 0.75 * (1.0 - smoothstep(0.0, 0.5, u)) - 0.35 * smoothstep(0.5, 1.0, u)
		var side_ := -1.0 if i == 0 else 1.0; _cur[n] = (_cur[n] as Vector3).lerp(Vector3(side_ * -0.035, 0, 0), minf(1.0, w * 3.0)); _cur[n] += dir * z * long + Vector3(0, y * w, 0); _tip[i] = tip * w
	_cur.hp += Vector3(0.014 * s, -0.045 - 0.028 * c2, 0.0) * w; _cur.h = (_cur.h as Vector3).lerp(Vector3.ZERO, w) + Vector3(0.10 + 0.02 * c2, -0.16 * s, 0.05 * s) * w; _cur.c += Vector3(0.14 + 0.03 * c2, 0.30 * s, -0.04 * s - _side * 0.25) * w; _cur.n += Vector3(-0.20, -0.14 * s, _side * 0.10) * w
	var a: float = home.get("swing", 1.0)
	_cur.r = [_cur.r[0] + Vector3(0.0, 0.02 * c2 + 0.015, -0.10 * s * a) * w, _cur.r[1] * Quaternion(Vector3.RIGHT, 0.12 * s * a * w)]; _cur.l = [_cur.l[0] + Vector3(0.0, 0.02 * c2 + 0.015, 0.10 * s * a) * w, _cur.l[1] * Quaternion(Vector3.RIGHT, -0.12 * s * a * w)]
var _tip := [0.0, 0.0]
func _foot(off: Vector3, sd: float) -> Array:                      # the ankle over a flat foot, or one that rolls over its toes
	var i := 0 if sd < 0.0 else 1; var t: float = _tip[i]; _tip[i] = lerpf(_tip[i], 0.0, 0.2); var q := Quaternion(Vector3.UP, sd * 0.16) * Quaternion(Vector3.RIGHT, t); return [Vector3(sd * 0.11, 0.085 + 0.09 * maxf(0.0, t), -0.02) + off, q]
func _drape(w: float, s: float) -> void:
	var r := rig; var c := _cl; var a := _t * 2.1; var fold := 0.03 * sin(a) * (1.0 - w)
	r.turn("cape", Vector3(0.05 + c * 0.55 + fold, 0, _sw * 0.45)); r.turn("cape2", Vector3(c * 0.55 + 0.05 * sin(a - 0.8), 0, _sw * 0.6)); r.turn("cape3", Vector3(c * 0.45 + 0.07 * sin(a - 1.7 - 2.0 * w * s), 0, _sw * 0.6))
	r.turn("plume", Vector3(c * 0.6 + 0.04 * sin(a + 1.0), 0, _sw * 0.8)); r.turn("plume2", Vector3(c * 0.8 + 0.08 * sin(a), 0, _sw * 0.9))
	r.turn("skf", Vector3(-0.06 - 0.24 * w * absf(s) - 0.10 * w + fold, 0, _sw * 0.4 - (_cur.h as Vector3).z)); r.turn("skf2", Vector3(0.05 + 0.42 * w + 0.05 * sin(a - 0.9), 0, _sw * 0.4))
	# robes: each half goes with its leg, the back trails
	var fr: Vector3 = _cur.fr; var fl: Vector3 = _cur.fl; r.turn("robr", Vector3(-fr.z * 0.62 - 0.02 * w, 0, -maxf(0.0, -fr.x) * 0.5 + _sw * 0.3)); r.turn("robl", Vector3(-fl.z * 0.62 - 0.02 * w, 0, maxf(0.0, fl.x) * 0.5 + _sw * 0.3)); r.turn("robb", Vector3(maxf(-minf(fr.z, fl.z) * 0.75, 0.0) + c * 0.12, 0, _sw * 0.4)); r.turn("robb2", Vector3(c * 0.35 + 0.05 * sin(a - 1.0), 0, _sw * 0.4))
	r.turn("hang", Vector3(-(_cur.h as Vector3).x - c * 0.35 + 0.04 * sin(a), 0, _sw * 1.2 + 0.10 * w * s)); r.turn("hang2", Vector3(-c * 0.3, 0, _sw * 0.8)); r.turn("quiver", Vector3(0.02 * w * s, 0, 0.05 * w * s + _sw * 0.2))
	r.turn("sleever", Vector3(0, 0, 0)); r.turn("sleevel", Vector3(0, 0, 0))
func _grow(k: float) -> void:                                     # the bones find each other from below; the armour comes last
	for p: Array in [["legr", 0.0], ["legl", 0.06], ["robr", 0.05], ["robl", 0.08], ["robb", 0.1], ["skf", 0.2], ["chest", 0.16], ["cape", 0.36], ["armr", 0.42], ["arml", 0.48]]: var u := smoothstep(p[1], p[1] + 0.34, k); rig.size(p[0], Vector3.ONE * maxf(0.02, u))
	var h := smoothstep(0.0, 0.62, k); _cur.hp += Vector3(0, -0.62 * (1.0 - h), 0); rig.size("head", Vector3.ONE / maxf(0.02, smoothstep(0.16, 0.50, k))); _cur.n += Vector3(0.7 * (1.0 - h), 0.5 * (1.0 - h), 0)

var _since := 0.0                                               # nobody moves it: then it stands there by itself (the four one can choose from)
func _process(dt: float) -> void:
	_since += dt
	if _since > 0.25 and is_visible_in_tree(): pose(0.0, 0.0, 0.0, dt); _since = 0.3; _fresh = 0
func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and rig and is_inside_tree():
		if is_visible_in_tree(): _fresh = 0
		elif _fresh > 20:                                              # it, or the node that carries it (art/hero.gd), has just been hidden while the place is still there: he has died
			var h: Node3D = self if not visible else get_parent() as Node3D
			if h and h.get_parent() and (not h.get_parent() is Node3D or (h.get_parent() as Node3D).is_visible_in_tree()) and not ("mode" in h.get_parent() and int(h.get_parent().mode) != 1): _fresh = 0; leave(h.get_parent())      # game/other.gd also hides him when he is swallowed or the eye is inside him
func leave(where: Node = null) -> Node3D:                                            # what was worn falls where he stood; the skull goes its own way
	var f := preload("res://dark/heroes/remains.gd").new(); var home := get_tree().get_first_node_in_group("world"); (home if home else where if where else get_parent()).add_child(f); f.global_transform = global_transform; f.take(self, cls, _seat); return f

const SOLID := [["head", Vector3(0, 1.60, 0.03), Vector3(0, 1.70, 0.02), 0.12], ["chest", Vector3(0, 1.14, 0), Vector3(0, 1.40, 0), 0.17], ["hips", Vector3(0, 0.80, 0), Vector3(0, 1.04, 0), 0.16], ["armr", Vector3(-0.195, 1.42, 0), Vector3(-0.255, 1.145, -0.04), 0.06], ["forer", Vector3(-0.255, 1.145, -0.04), Vector3(-0.265, 0.84, 0.04), 0.05], ["arml", Vector3(0.195, 1.42, 0), Vector3(0.255, 1.145, -0.04), 0.06], ["forel", Vector3(0.255, 1.145, -0.04), Vector3(0.265, 0.84, 0.04), 0.05],
	["legr", Vector3(-0.095, 0.93, 0), Vector3(-0.105, 0.5, 0.025), 0.07], ["shinr", Vector3(-0.105, 0.5, 0.025), Vector3(-0.11, 0.06, -0.02), 0.055], ["legl", Vector3(0.095, 0.93, 0), Vector3(0.105, 0.5, 0.025), 0.07], ["shinl", Vector3(0.105, 0.5, 0.025), Vector3(0.11, 0.06, -0.02), 0.055]]
func capsules() -> Array:                                         # for light.bodies
	var out := []; if rig == null or not visible: return out
	var g := global_transform; var all := SOLID + (Look.WIDE.get(cls, []) as Array)
	for c: Array in all: if rig.has(c[0]): var i: int = rig.names[c[0]]; var t: Transform3D = g * (rig.at(c[0]) as Transform3D); var j: Vector3 = rig.joint[i]; out.append([t * ((c[1] as Vector3) - j), t * ((c[2] as Vector3) - j), float(c[3])])
	return out
