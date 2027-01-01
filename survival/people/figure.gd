extends RefCounted
## One of the people: where he is, what he does, and from that the place of each bone. Made by people.gd, which writes the bones down for the shader (pose() -> out, 12 numbers a bone).
## The game sets p yaw speed every frame and calls what stands below; each call is cheap when nothing changed.
const Acts := preload("res://people/acts.gd")
const Gear := preload("res://people/gear.gd")
enum {HIP, CHEST, HEAD, UAL, FAL, HAL, GRL, UAR, FAR_, HAR, GRR, THL, SHL, FTL, THR, SHR, FTR, EYL, EYR, LIL, LIR, BRL, BRR, MOU, TAIL, PACK, HAT, HAIR, BONES}
const HIT := 0.45
const REACH := ["pick", "pluck", "feed", "open", "plant", "give", "knock"]
const LOUD := {"chop": 1.0, "mine": 1.0, "hit": 1.0, "dig": 0.6, "knock": 0.3}
# manner of walking: length of a round of two steps (m) at a walk and at a run, how wide the feet stand, how high they lift, how much he bobs, how far the arms swing, lean, sway of the hips, back bent at rest, head against it, knees bent
const MANNER := {
	"odile": {"walk": 1.35, "run": 2.5, "wide": 0.07, "lift": 0.07, "bob": 0.018, "arms": 0.45, "lean": 0.05, "sway": 0.010, "back": -0.03, "neck": 0.05, "knees": 0.010, "tilt": 0.05},
	"barnaby": {"walk": 1.15, "run": 2.05, "wide": 0.115, "lift": 0.11, "bob": 0.035, "arms": 0.8, "lean": 0.24, "sway": 0.022, "back": 0.13, "neck": -0.10, "knees": 0.022, "tilt": 0.0},
	"tuva": {"walk": 1.15, "run": 2.1, "wide": 0.15, "lift": 0.15, "bob": 0.045, "arms": 1.0, "lean": 0.12, "sway": 0.035, "back": 0.03, "neck": 0.03, "knees": 0.025, "tilt": 0.0},
	"lucian": {"walk": 1.30, "run": 2.45, "wide": 0.06, "lift": 0.19, "bob": 0.028, "arms": 0.55, "lean": 0.02, "sway": 0.012, "back": 0.30, "neck": -0.30, "knees": 0.030, "tilt": -0.10}}
# how the hands rest when there is nothing in them
const IDLE := {
	"odile": {"rp": [-.30, -.60, .46], "rf": [-.9, -.35, .15], "rt": [-.1, .3, 1], "lp": [-.26, -.66, .42], "lf": [-.9, -.3, .15], "lt": [-.1, .3, 1], "g": [.4, .4, 0]},
	"barnaby": {"rp": [.20, -.90, .12], "rf": [0, -1, .15], "rt": [-.3, .1, 1], "lp": [.02, -.30, .34], "lf": [-.8, .4, .1], "lt": [.2, .8, .6], "g": [.35, .9, 0]},
	"tuva": {"rp": [.34, -.56, -.02], "rf": [-.9, -.4, .35], "rt": [-.3, .5, 1], "lp": [.34, -.56, -.02], "lf": [-.9, -.4, .35], "lt": [-.3, .5, 1], "g": [.9, .9, 0]},
	"lucian": {"rp": [-.26, -.22, .40], "rf": [-.5, .6, .2], "rt": [-.2, .4, -.6], "lp": [-.10, -.66, -.42], "lf": [-.9, -.2, -.1], "lt": [0, .6, .5], "g": [.6, .5, 0]}}
# hands with something in them: way of Gear.HOLD
const CARRY := {
	"one": {"rp": [.20, -.80, .30], "rf": [-.05, -.9, .5], "rt": [-.05, .55, 1], "g": [1, .3, 0]},
	"spade": {"rp": [.22, -.62, .34], "rf": [-.1, -.1, 1], "rt": [.05, 1, .05], "g": [1, .3, 0]},
	"up": {"rp": [.24, -.22, .62], "rf": [-.1, .1, 1], "rt": [.05, 1, .18], "g": [1, .3, 0]},
	"staff": {"rp": [.34, -.42, .44], "rf": [-.1, .05, 1], "rt": [.03, 1, .06], "g": [1, .3, 0]},
	"heavy": {"rp": [.16, -.34, .36], "rf": [.0, .8, .5], "rt": [.30, .70, -.66], "g": [1, .3, 0]},
	"small": {"rp": [.18, -.80, .30], "rf": [-.05, -.8, .6], "rt": [-.1, .3, 1], "g": [1, .3, 0]},
	"sling": {"rp": [.16, -.90, .14], "rf": [-.05, -1, .12], "rt": [-.25, .1, 1], "g": [1, .3, 0]},
	"tray": {"rp": [-.10, -.50, .62], "rf": [-.55, .0, .85], "rt": [-.2, 1, 0], "lp": [-.10, -.50, .62], "lf": [-.55, .0, .85], "lt": [-.2, 1, 0], "g": [.35, .35, 0]}}
const OFF := {"lamp": {"lp": [.12, -.34, .66], "lf": [-.2, -.2, 1], "lt": [-.9, .3, 0]}, "shield": {"lp": [.20, -.66, .36], "lf": [-.5, -.6, .7], "lt": [-.1, .6, .8]}}
const READY := {"rp": [.20, -.40, .42], "rf": [-.1, -.6, .8], "rt": [0, .75, .7], "lp": [.10, -.32, .55], "lf": [-.2, .1, 1], "lt": [-.8, .5, 0]}
const MOODS := {
	"cold": {"h": [0, -.03, 0], "c": [.16, 0, 0], "d": [.10, 0, 0], "rp": [-.42, -.26, .40], "rf": [-1, .25, -.2], "rt": [0, .7, .5], "lp": [-.36, -.36, .46], "lf": [-1, .2, -.1], "lt": [0, .7, .5], "g": [.4, .4, 0], "e": [0, .3, .1]},
	"hungry": {"c": [.20, 0, 0], "d": [.05, 0, .05], "rp": [-.34, -.66, .40], "rf": [-.95, -.2, 0], "rt": [0, .4, 1], "g": [.1, .2, 0], "e": [0, .6, .25]},
	"afraid": {"h": [0, -.07, -.02], "c": [.08, 0, 0], "rp": [-.10, -.10, .46], "rf": [-.2, 1, .1], "rt": [-.8, 0, -.5], "lp": [-.10, -.16, .48], "lf": [-.2, 1, .1], "lt": [-.8, 0, -.5], "g": [.5, .5, 0], "e": [.2, 1, -.35]},
	"hurt": {"h": [0, -.03, 0], "c": [.16, 0, -.14], "d": [.06, 0, .08], "lp": [-.34, -.58, .34], "lf": [-.95, -.1, -.1], "lt": [0, .5, .9], "g": [.3, .3, 0], "e": [.15, .5, .45]},
	"tired": {"h": [0, -.03, 0], "c": [.20, 0, 0], "d": [.20, 0, 0], "rp": [.12, -.95, .18], "lp": [.12, -.95, .18], "e": [.1, -.2, .5]},
	"warm": {"h": [0, -.02, -.02], "c": [.14, 0, 0], "d": [.04, 0, 0], "rp": [-.02, -.30, .74], "rf": [-.1, .55, 1], "rt": [-1, .1, 0], "lp": [-.02, -.30, .74], "lf": [-.1, .55, 1], "lt": [-1, .1, 0], "g": [.1, .1, 0], "e": [0, .1, .35]}}
var who := "odile"
var p := Vector3.ZERO
var yaw := 0.0
var speed := 0.0
var item := ""
var worn := {}
var looks: Variant = null
var feels := ""
var lies := false
var dead := false
var name := ""                                                  # of the act
var secs := 1.0
var t := 0.0
var at: Variant = null
var see := true
var k_ := {}                                                    # joints (people.gd)
var m_ := {}
var row := 0
var tier := 0                                                   # 0 fine 1 coarse
var land: Object = null                                         # country: height_at(x, z)
var world: Object = null
var family := "fists"
var hold_: Array = []                                           # Gear.HOLD of the item
var way := ""
var off := ""                                                   # "" "shield" "lamp"
var warm_at: Variant = null                                     # a fire near by
var deep := 0.0                                                 # low mind, 0..1
var heavy_ := 0.0                                               # bent by the load: 0 .5 1
var glow := 0.0
var wet := 0.0
var talk := 0.0
var page: RefCounted = null                                     # people/page.gd: he stands on a page of the interface, not in the land
var rows: Array = []                                            # of the bones of what he holds there
var family_of := Callable()
var out := PackedFloat32Array()
var tool := Transform3D()                                       # where the thing in the right, left hand is now
var tool2 := Transform3D()
var flame_at := Vector3.ZERO
var mouth_at := Vector3.ZERO
var head_at := Vector3.ZERO
var hand_at := Vector3.ZERO
var changed := true                                             # other clothes: people.gd puts the mesh together
var faint: RefCounted = null                                    # his body while he goes about as an Absent
var fading := 1.0
var act_ := {}
var loud := -1.0                                                # seconds to the next blow, for whoever wants to shake something

var _b := Acts.rest()
var _a := Acts.rest()
var _o := Acts.rest()
var _last := ""
var _from := ""
var _fw := 0.0                                                  # how much of the act is in the body
var _old := Acts.rest()                                         # the pose at the moment the act began, so that nothing jumps
var _mix := 1.0
var _n := 0
var _vel := Vector3.ZERO
var _was := Vector3.INF
var _ph := 0.0
var _fp := [Vector3.ZERO, Vector3.ZERO]
var _fy := [0.0, 0.0]
var _ff := [Vector3.ZERO, Vector3.ZERO]
var _ffy := [0.0, 0.0]
var _ft := [1.0, 1.0]                                           # 1 = stands
var _fl := [0.0, 0.0]                                           # lift and pitch now
var _fpi := [0.0, 0.0]
var _jolt := Vector3.ZERO
var _time := 0.0
var _blink := 2.0
var _lid := 0.0
var _hy := 0.0
var _hp := 0.0
var _ey := 0.0
var _ep := 0.0
var _fid := ""
var _fid_t := 0.0
var _fid_wait := 5.0
var _tail := Vector2.ZERO
var _tailv := Vector2.ZERO
var _yaw_was := 0.0
var _turn := 0.0
var _alert := 0.0
var _mouth := 0.0
var _seat := 0.0
var _tall := 0.0
var _lay := 0.0
var _gone := 0.0
var _rand := 0.37
var _idle := Acts.rest()
var _mood_now := ""
var _moodp := Acts.rest()
var _moodw := 0.0
static var eye := Vector3(0, 99, 0)                               # the camera: heads lean back a little to it, else one sees only hats
static var _sets := {}
static func _pre(key: String, d: Dictionary, base: PackedVector3Array) -> PackedVector3Array:
	if not _sets.has(key): _sets[key] = Acts._put(base, d)
	return _sets[key]

func setup(w: String, joints: Dictionary, n: int) -> void:
	who = w; row = n; m_ = MANNER.get(w, MANNER.odile); k_ = joints; out.resize(BONES * 12); _idle = Acts._put(Acts.rest(), IDLE.get(w, {})); _rand = fmod(n * 0.618 + 0.2, 1.0); _fid_wait = 3.0 + 4.0 * _rand
func _next() -> float: _rand = fmod(_rand * 7.13 + 0.317, 1.0); return _rand

# ------------------------------------------------------------------ what the game says
func act(n: String, s := 0.5, a: Variant = null) -> void:
	if n == "": stop(); return
	var k := n; _from = name
	if n == "hit" or n == "heavy": k = ("heavy_" if name == "raise" or n == "heavy" else "hit_") + family; _n += 1; _alert = 4.0
	elif n == "raise": k = "raise_" + family; _alert = 4.0
	elif n == "guard": k = "guard_shield" if off == "shield" else "guard"; _alert = 4.0
	elif n == "brace": k = "raise_spear" if family == "spear" else "guard_shield" if off == "shield" else "guard"; _alert = 4.0
	elif n == "step" or n == "stagger" or n == "catch": _alert = 4.0
	elif n == "sit": _seat = _find_seat(); k = "sit" if _seat > 0.2 else "sit_low"
	elif n == "pick" and a is Vector3: _tall = _how_tall(a); k = "pluck" if _tall > 0.55 else "pick"
	if k.begins_with("hit_") and _n % 2 == 0 and Acts.ACTS.has(k + "2"): k += "2"
	_old = _o.duplicate(); _mix = 0.0; name = n; _last = k; act_ = Acts.get_(k); if act_.is_empty(): act_ = Acts.get_("pick")
	secs = maxf(s, 0.05); t = 0.0; at = a; _fid = ""; _fid_wait = 5.0
func stop() -> void:
	if name == "": return
	_old = _o.duplicate(); _mix = 0.0; name = ""; act_ = {}
func hold(k: String) -> void:
	if k == item: return
	item = k; hold_ = Gear.HOLD.get(k, [0.0, "one", 0.0]) if k != "" else []; way = "" if k == "" else "spade" if k == "spade" else hold_[1]; family = _family(k); changed = true
func _family(k: String) -> String: return family_of.call(k) if family_of.is_valid() else "fists" if k == "" else "axe"
func wear(w: Dictionary) -> void:
	for k: String in w: if worn.get(k, "") != w[k]: worn = w.duplicate(); changed = true; break
	off = "" if worn.get("off", "") == "" else "lamp" if worn.off == "hand_lamp" else "shield"
func look(a: Variant) -> void: looks = a
func mood(m: String) -> void: feels = m
func mind(k: float) -> void: deep = smoothstep(0.35, 0.05, k)     # what is left of it; deep: 0 clear .. 1 gone
func burden(b: String) -> void: heavy_ = 0.0 if b == "light" else 0.5 if b == "laden" else 1.0
func say(s: float) -> void: talk = s
func lie(on: bool) -> void: lies = on
func ghost(on: bool) -> void: dead = on
func hurt(dx: float, dz: float) -> void: _jolt = Vector3(dx, 0, dz) * 0.22; glow = 1.0; if name == "" or name == "sit": act("stagger", 0.35)
func hand() -> Vector3: return hand_at if hand_at else p + Vector3.UP
func head() -> Vector3: return head_at if head_at else p + Vector3.UP * 1.7
func mouth() -> Vector3: return mouth_at if mouth_at else p + Vector3.UP * 1.5
func flame() -> Variant: return (flame_at if flame_at else hand() + Vector3.UP * 0.6) if item == "torch" and not dead else null
func still() -> bool: return _vel.length() < 0.25
func _find_seat() -> float:
	if world: for o: Object in world.near(p, 0.5): if o.kind.begins_with("stool") or o.kind == "suitcase" or o.kind == "pack_down": return 0.46
	return 0.14
func _how_tall(a: Vector3) -> float:
	if world: for o: Object in world.near(a, 0.4): return float(o.def.get("tall", 0.3)) * o.size
	return a.y - p.y + 0.2

# ------------------------------------------------------------------ every frame
func tick(dt: float) -> void:
	_time += dt; t += dt; _alert -= dt; talk -= dt; glow = move_toward(glow, 0.0, dt * 4.0); _mix = minf(1.0, _mix + dt / 0.11)
	if name != "" and not act_.hold and t > secs: if name != "sit": stop()
	if _was == Vector3.INF or _was.distance_squared_to(p) > 9.0: _was = p; _vel = Vector3.ZERO; _plant()
	if dt > 0.0: var v := (p - _was) / dt; v.y = 0.0; _vel = _vel.lerp(v, minf(1.0, dt * 14.0)); _was = p
	_turn = lerpf(_turn, angle_difference(_yaw_was, yaw) / maxf(dt, 0.001), minf(1.0, dt * 8.0)); _yaw_was = yaw
	_jolt = _jolt.lerp(Vector3.ZERO, minf(1.0, dt * 9.0)); _lay = move_toward(_lay, 1.0 if lies else 0.0, dt * 1.6); _gone = move_toward(_gone, 1.0 if dead else 0.0, dt * 1.5)
func _plant() -> void:
	for i in 2: _fp[i] = _rest_foot(i, Vector3.ZERO); _fy[i] = yaw; _ft[i] = 1.0; _fl[i] = 0.0; _fpi[i] = 0.0
func _rest_foot(i: int, o: Vector3) -> Vector3:                  # o: out, up, forward
	var s := 1.0 if i == 0 else -1.0; var q := p + Basis(Vector3.UP, yaw) * Vector3(s * (float(m_.wide) + o.x), 0, o.z); q.y = _ground(q); return q
func _ground(q: Vector3) -> float: return p.y if land == null else p.y + clampf(land.height_at(q.x, q.z) - land.height_at(p.x, p.z), -0.35, 0.35)
## The feet: each stands fast on the land while he goes over it; then it goes to where he will be
func _feet(dt: float, v: float, run: float) -> void:
	if v > 0.25 and _lay < 0.1:
		var round_ := lerpf(m_.walk, m_.run, run) * clampf(0.45 + v * 0.16 if v < 3.5 else 1.0, 0.5, 1.0); var duty := lerpf(0.60, 0.34, run); _ph = fposmod(_ph + v * dt / round_, 1.0); var dir := _vel / v; var ahead := duty * round_ * 0.5; var lift: float = float(m_.lift) * lerpf(0.8, 1.35, run)
		for i in 2:
			var h := fposmod(_ph + 0.5 * i, 1.0)
			if h < duty:
				if _ft[i] < 1.0: _ft[i] = 1.0; _fp[i].y = _ground(_fp[i])
				_fl[i] = 0.0; var e := h / duty; _fpi[i] = -0.35 * (1.0 - smoothstep(0.0, 0.18, e)) * (1.0 - run * 0.6) + lerpf(0.55, 0.9, run) * smoothstep(0.62, 1.0, e)
			else:
				var s := (h - duty) / (1.0 - duty); if _ft[i] >= 1.0: _ff[i] = _fp[i]; _ffy[i] = _fy[i]; _ft[i] = 0.0
				var left := (1.0 - h) * round_ / v; var to := _rest_foot(i, Vector3(-float(m_.wide) * 0.45 * run, 0, 0)) + _vel * left + dir * ahead; var g := s * s * (3.0 - 2.0 * s); _fp[i] = _ff[i].lerp(to, g); _fy[i] = lerp_angle(_ffy[i], yaw, g)
				_fl[i] = sin(PI * minf(1.0, s * lerpf(1.0, 1.15, run))) * lift; _fpi[i] = lerpf(lerpf(0.55, 1.15, run), -0.35, smoothstep(0.1, 0.8, s)); _ft[i] = s * 0.99
		return
	var o := [_o[Acts.FL], _o[Acts.FR]]
	for i in 2:
		if _ft[i] < 1.0:                                        # he stands now: put it down
			var to := _rest_foot(i, o[i]); _ft[i] = minf(1.0, _ft[i] + dt / 0.17); var g: float = _ft[i]; _fp[i] = _fp[i].lerp(to, minf(1.0, dt * 16.0 + g * g * 0.5)); _fy[i] = lerp_angle(_fy[i], yaw, minf(1.0, g + 0.1)); _fl[i] = lerpf(_fl[i], sin(PI * g) * 0.06, 0.5); _fpi[i] = lerpf(_fpi[i], 0.0, minf(1.0, dt * 14.0))
			if _ft[i] >= 1.0: _fp[i] = to; _fy[i] = yaw; _fl[i] = 0.0; _fpi[i] = 0.0
		elif _ft[1 - i] >= 0.5 or name != "":
			var to := _rest_foot(i, o[i]); if _fp[i].distance_squared_to(to) > (0.0016 if name != "" else 0.010) or absf(angle_difference(_fy[i], yaw)) > 0.6: _ft[i] = 0.0
## What he does with nothing to do, walking included -> _b
func _base(dt: float, v: float, run: float) -> void:
	var go := clampf(v / 1.6, 0.0, 1.0); var m := m_; var l := _b; var a := _idle; var busy := way != "" or off != ""
	for j in Acts.N: l[j] = a[j]
	if busy:
		if way != "": var c := _pre(way, CARRY[way], a); for j in [Acts.RP, Acts.RF, Acts.RT, Acts.G]: l[j] = c[j]
		if way == "tray": var c := _pre(way, CARRY[way], a); for j in [Acts.LP, Acts.LF, Acts.LT]: l[j] = c[j]
		if off != "": var c := _pre(off, OFF[off], a); for j in [Acts.LP, Acts.LF, Acts.LT]: l[j] = c[j]; l[Acts.G].y = 1.0
		elif way != "" and who in ["odile", "lucian"]: l[Acts.LP] = Vector3(.15, -.92, .10); l[Acts.LF] = Vector3(-.05, -1, .12); l[Acts.LT] = Vector3(-.25, .1, 1)
	if _alert > 0.0 and v < 2.0 and way != "tray":              # somebody means him: ready
		var w := minf(1.0, _alert) * 0.9; var r := _pre("ready", READY, Acts.rest()); l[Acts.H].y -= 0.05 * w; l[Acts.C] += Vector3(0.12, -0.18, 0) * w
		if way in ["", "one", "small"]: l[Acts.RP] = l[Acts.RP].lerp(r[Acts.RP], w); l[Acts.RF] = l[Acts.RF].lerp(r[Acts.RF], w); l[Acts.RT] = l[Acts.RT].lerp(r[Acts.RT], w); l[Acts.G].x = 1.0
		if off == "" : l[Acts.LP] = l[Acts.LP].lerp(r[Acts.LP], w); l[Acts.LF] = l[Acts.LF].lerp(r[Acts.LF], w); l[Acts.LT] = l[Acts.LT].lerp(r[Acts.LT], w)
		l[Acts.FL].z = 0.09 * w; l[Acts.FR].z = -0.09 * w; l[Acts.FL].x = 0.03; l[Acts.FR].x = 0.03
	elif _moodw > 0.01 and _mood_now != "":
		var w := _moodw * (1.0 - 0.6 * go); var r := _moodp; l[Acts.H] = l[Acts.H].lerp(r[Acts.H], w); l[Acts.C] = r[Acts.C] * w; l[Acts.D] = r[Acts.D] * w; l[Acts.E] = r[Acts.E] * w; l[Acts.G] = l[Acts.G].lerp(r[Acts.G], w * (0.0 if busy else 1.0))
		if way == "": for j in [Acts.RP, Acts.RF, Acts.RT]: l[j] = l[j].lerp(r[j], w)
		if off == "" and way != "tray": for j in [Acts.LP, Acts.LF, Acts.LT]: l[j] = l[j].lerp(r[j], w)
		if _mood_now == "cold": var s := sin(_time * 47.0) * 0.012 * w; l[Acts.H].x += s * 0.5; l[Acts.C].z += s * 1.6; l[Acts.RP].x += s; l[Acts.LP].x -= s; l[Acts.E].x += 0.10 * maxf(0.0, sin(_time * 61.0)) * w; l[Acts.H].y += 0.02 * maxf(0.0, sin(_time * 1.1) - 0.7)
		elif _mood_now == "afraid": l[Acts.C].y += 0.18 * sin(_time * 1.7 + sin(_time * 0.7) * 2.0) * w; var s := sin(_time * 39.0) * 0.006 * w; l[Acts.RP].y += s; l[Acts.LP].y -= s
		elif _mood_now == "warm":
			var r2 := 0.5 + 0.5 * sin(_time * 0.55 + row)
			if r2 > 0.72: var u := sin(_time * 13.0) * 0.05; var q := smoothstep(0.72, 0.8, r2); l[Acts.RP] = l[Acts.RP].lerp(Vector3(-.30, -.34 + u, .56), q); l[Acts.LP] = l[Acts.LP].lerp(Vector3(-.30, -.34 - u, .56), q); l[Acts.RF] = l[Acts.RF].lerp(Vector3(-.1, .9, .5), q); l[Acts.LF] = l[Acts.LF].lerp(Vector3(-.1, .9, .5), q)
		elif _mood_now == "tired": l[Acts.C].x += 0.05 * sin(_time * 1.3)
	# breath
	var br := sin(_time * (1.5 if _alert <= 0.0 else 3.4) + row); l[Acts.C].x += 0.014 * br; l[Acts.H].y += 0.004 * br - float(m.knees); l[Acts.RP].y += 0.010 * br; l[Acts.LP].y += 0.010 * br
	if go > 0.01:
		var c0 := cos(_ph * TAU); var s0 := sin(_ph * TAU); var A: float = float(m.arms); var top := lerpf(0.30, 0.42, run); l[Acts.H].y += cos((_ph - top) * 2.0 * TAU) * float(m.bob) * lerpf(0.7, 1.25, run) * go - 0.025 * run; l[Acts.H].x += s0 * float(m.sway) * go; l[Acts.HR] += Vector3(float(m.lean) * lerpf(0.35, 1.0, run), -c0 * 0.16 * A, -s0 * float(m.sway) * 2.2) * go; l[Acts.C] += Vector3(0.05 * run, c0 * 0.30 * A, s0 * float(m.sway) * 1.4) * go; l[Acts.D].y -= c0 * 0.14 * A * go; l[Acts.D].x -= float(m.lean) * 0.6 * run
		var w := smoothstep(0.1, 0.9, go) * (1.0 if _mood_now == "" or _moodw < 0.3 else 0.55); var wr := lerpf(0.36, 0.52, run) * A
		if way in ["", "one", "small", "sling"]:
			var keep := 1.0 if way == "" else 0.65; var to := Vector3(.17, lerpf(-.90, -.66, run), lerpf(.08, .22, run) + wr * c0 * keep); l[Acts.RP] = l[Acts.RP].lerp(to, w * keep)
			if way == "": l[Acts.RF] = l[Acts.RF].lerp(Vector3(-.1, lerpf(-1.0, -.35, run), lerpf(.2 + .3 * c0, 1.0, run)), w); l[Acts.RT] = l[Acts.RT].lerp(Vector3(-.3, lerpf(.15, .8, run), 1.0 - .5 * run), w); l[Acts.G].x = lerpf(l[Acts.G].x, lerpf(.35, .9, run), w)
		elif way in ["staff", "spade"]: l[Acts.RP].z += 0.10 * c0 * go; l[Acts.RT].z += 0.16 * c0 * go + 0.35 * run
		elif way == "up": l[Acts.RP].y += 0.02 * c0 * go
		if off == "" and way != "tray": var to := Vector3(.17, lerpf(-.90, -.66, run), lerpf(.08, .22, run) - wr * c0); l[Acts.LP] = l[Acts.LP].lerp(to, w); l[Acts.LF] = l[Acts.LF].lerp(Vector3(-.1, lerpf(-1.0, -.35, run), lerpf(.2 - .3 * c0, 1.0, run)), w); l[Acts.LT] = l[Acts.LT].lerp(Vector3(-.3, lerpf(.15, .8, run), 1.0 - .5 * run), w); l[Acts.G].y = lerpf(l[Acts.G].y, lerpf(.35, .9, run), w)
	elif _fid != "":                                           # one of his own small things
		var a_: Dictionary = Acts.get_(_fid); _fid_t += dt; var q := _fid_t / 2.8
		if q >= 1.0: _fid = ""; _fid_wait = 5.0 + 7.0 * _next()
		else:
			Acts.at(a_, q, _a); var w := smoothstep(0.0, 0.1, q) * (1.0 - smoothstep(a_.out, 1.0, q)); for j in Acts.N: if not (way != "" and j in [Acts.RP, Acts.RF, Acts.RT]) and not (off != "" and j in [Acts.LP, Acts.LF, Acts.LT]): l[j] = l[j].lerp(_a[j], w)
	elif _alert <= 0.0 and name == "" and _moodw < 0.1 and talk <= 0.0 and not lies and not dead:
		_fid_wait -= dt; if _fid_wait < 0.0 and way != "tray": _fid = who + ("1" if _next() > 0.5 else "2"); _fid_t = 0.0; if not Acts.ACTS.has(_fid): _fid = ""; _fid_wait = 9.0
	if talk > 0.0 and name == "" and v < 1.0:                   # his hands speak too
		var s := sin(_time * 5.3) * sin(_time * 1.9 + row); var w := minf(1.0, talk * 2.0) * 0.8; if way == "": l[Acts.RP] = l[Acts.RP].lerp(Vector3(.02, -.36 + .14 * s, .55), w); l[Acts.RF] = l[Acts.RF].lerp(Vector3(-.2, .5 + .3 * s, .9), w); l[Acts.RT] = l[Acts.RT].lerp(Vector3(.4, .9, -.1), w); l[Acts.G].x = lerpf(l[Acts.G].x, 0.15, w)
		l[Acts.D] += Vector3(0.06 * sin(_time * 4.1), 0, 0.05 * sin(_time * 2.3)) * w
	if heavy_ > 0.0: l[Acts.C].x += 0.20 * heavy_ + 0.06; l[Acts.D].x -= 0.14 * heavy_; l[Acts.H].y -= 0.04 * heavy_; l[Acts.HR].z += sin(_ph * TAU) * 0.05 * heavy_ * go
	if deep > 0.0: var w := deep; l[Acts.RP] += Vector3(.10, .05 + .05 * sin(_time * 0.9), .02 * sin(_time * 0.7)) * w; l[Acts.LP] += Vector3(.10, .05 + .05 * sin(_time * 0.8 + 2.0), .0) * w; l[Acts.H].y += 0.02 * sin(_time * 0.8) * w; l[Acts.D].z += 0.12 * sin(_time * 0.6) * w; l[Acts.C].z += 0.05 * sin(_time * 0.5 + 1.0) * w; l[Acts.E].z -= 0.22 * w; l[Acts.E].y += 0.3 * w

## All bones -> out (rows of 3 x 4 numbers, of the world)
func pose(dt: float) -> void:
	var v := _vel.length(); var run := smoothstep(2.2, 3.9, v); if _gone > 0.5: v = 0.0
	var want := feels if feels != "" else "warm" if warm_at is Vector3 and v < 0.3 and name == "" and not lies else ""; if lies or dead: want = ""
	if want != _mood_now and _moodw <= 0.01: _mood_now = want; if want != "": _moodp = _pre("mood_" + want, MOODS.get(want, {}), _idle)
	_moodw = move_toward(_moodw, 1.0 if want == _mood_now and want != "" else 0.0, dt * 3.0)
	_base(dt, v, run); var o := _o; var w := 0.0; var q := 0.0; var l := _b
	if not act_.is_empty():
		if act_.hold: q = clampf(t / act_.secs if act_.secs > 0.0 else t / 0.5, 0.0, 1.0); w = 1.0
		elif act_.loop > 0.0: q = fmod(t, act_.loop) / act_.loop; w = clampf((secs - t) / 0.15, 0.0, 1.0)
		else:
			q = clampf(t / secs, 0.0, 1.0); if name == "heavy": var z := t - HIT * secs; q = clampf(0.13 + z * 2.1, 0.0, 0.13) if z < 0.0 else 0.13 + 0.87 * minf(1.0, z / (0.55 * secs))      # the arm is up already; it lands at HIT
			w = 1.0 - smoothstep(act_.out, 1.0, q)
		Acts.at(act_, q, _a); if act_.hold and act_.from: w = q; Acts.at(act_, 1.0, _a)
		if name == "raise": _a[Acts.RP] += Vector3(sin(_time * 41.0), sin(_time * 37.0), 0) * 0.006 * minf(1.0, t)
		if _a[Acts.H].y < -1.0: _a[Acts.H].y = 0.15 - float(k_.hip[1])      # on the ground
		if name == "sit": _a[Acts.H].y = _seat - float(k_.hip[1]) + 0.05; _sit_more()
		for j in Acts.N: o[j] = l[j].lerp(_a[j], w)
		if v > 0.6 and name != "step": o[Acts.H].y = lerpf(o[Acts.H].y, l[Acts.H].y, 0.6); o[Acts.HR] = o[Acts.HR].lerp(l[Acts.HR], 0.6)      # legs that walk keep their hips
	else: for j in Acts.N: o[j] = l[j]
	if _mix < 1.0: var f := _mix * _mix * (3.0 - 2.0 * _mix); for j in Acts.N: o[j] = _old[j].lerp(o[j], f)
	if _lay > 0.0: _lying(o)
	if _gone > 0.0: _floating(o, _gone)
	_feet(dt, v, run); _bones(dt, v, run, q, w)
func _sit_more() -> void:                                       # what one does sitting: each his own way, hands to the fire
	_a[Acts.C].z += 0.03 * sin(_time * 0.6); _a[Acts.C].x += 0.02 * sin(_time * 1.3)
	if warm_at is Vector3 and sin(_time * 0.31 + row * 1.7) > 0.1: var r := _pre("mood_warm", MOODS.warm, _idle); for j in [Acts.RP, Acts.RF, Acts.RT, Acts.LP, Acts.LF, Acts.LT, Acts.G]: _a[j] = r[j]
	if who == "odile": _a[Acts.C].x -= 0.10
	elif who == "tuva": _a[Acts.FL].x += 0.10; _a[Acts.FR].x += 0.10
	elif who == "lucian": _a[Acts.FR] = Vector3(-0.10, 0.02, 0.36); _a[Acts.FL] = Vector3(0.02, 0.0, 0.30)
func _lying(o: PackedVector3Array) -> void:
	var s: PackedVector3Array = _pre("sleep_" + who, SLEEP.get(who, SLEEP.odile), Acts.rest()); var f := smoothstep(0.0, 1.0, _lay); var kn := sin(f * PI)
	for j in Acts.N: o[j] = o[j].lerp(s[j], f)
	o[Acts.H].y = lerpf(o[Acts.H].y, (0.16 if who == "barnaby" else 0.30) - float(k_.hip[1]), f); o[Acts.C].x += 0.5 * kn + 0.02 * sin(_time * 1.1) * f; o[Acts.M].x = maxf(o[Acts.M].x, smoothstep(0.1, 0.5, f))
const SLEEP := {
	"odile": {"h": [0, 0, .05], "hr": [-1.50, 0, 0], "c": [0, 0, 0], "d": [0, 0, 0], "rp": [-.52, -.30, .30], "rf": [-.8, .6, -.1], "rt": [0, .2, 1], "lp": [-.56, -.38, .34], "lf": [-.8, .6, -.1], "lt": [0, .2, 1], "g": [.2, .2, 0], "m": [1, 0, 0], "fl": [-.03, .05, .72], "fr": [-.03, .05, .72], "e": [0, 0, 1]},
	"barnaby": {"h": [0, 0, .05], "hr": [-1.45, .0, -1.15], "c": [.05, 0, 0], "d": [.05, 0, 0], "rp": [-.30, -.35, .55], "rf": [-.6, .2, .6], "rt": [0, .8, .3], "lp": [-.45, -.30, .50], "lf": [-.6, .2, .6], "lt": [0, .8, .3], "g": [.6, .6, 0], "m": [1, 0, 0], "fl": [.16, .12, .36], "fr": [.20, .05, .28], "e": [.12, .2, 1]},
	"tuva": {"h": [0, 0, .05], "hr": [-1.50, .10, 0], "c": [-.05, 0, 0], "d": [0, .5, 0], "rp": [.92, .35, -.10], "rf": [.9, .5, 0], "rt": [0, .8, .2], "lp": [.45, -.80, .10], "lf": [0, -1, 0], "lt": [0, .1, 1], "g": [.3, .3, 0], "m": [1, 0, 0], "fl": [.16, .16, .60], "fr": [.10, .0, .34], "e": [.35, -.1, 1]},
	"lucian": {"h": [0, 0, .05], "hr": [-1.50, 0, 0], "c": [-.25, 0, 0], "d": [.25, 0, 0], "rp": [-.55, .62, .30], "rf": [-.5, .8, -.1], "rt": [-.6, -.3, -.6], "lp": [.20, -.85, .15], "lf": [-.1, -1, 0], "lt": [0, 0, 1], "g": [.15, .2, 0], "m": [1, 0, 0], "fl": [0, .06, .78], "fr": [-.10, .16, .74], "e": [0, .6, 1]}}
func _floating(o: PackedVector3Array, f: float) -> void:
	var s := sin(_time * 1.5 + row); var b := _vel * Basis(Vector3.UP, yaw); var back := clampf(b.z * 0.09, -0.3, 0.45)
	o[Acts.H] = o[Acts.H].lerp(Vector3(0, 0.16 + 0.05 * s, 0), f); o[Acts.HR] = o[Acts.HR].lerp(Vector3(back, 0, 0), f); o[Acts.C] = o[Acts.C].lerp(Vector3(0.10, 0.06 * s, 0.05 * sin(_time * 0.9)), f)
	o[Acts.M].x = f; o[Acts.FL] = o[Acts.FL].lerp(Vector3(-0.02, 0.10 + 0.05 * s, -0.16 - back * 0.9), f); o[Acts.FR] = o[Acts.FR].lerp(Vector3(-0.01, 0.16 - 0.04 * s, -0.24 - back * 0.8), f)
	o[Acts.E] = o[Acts.E].lerp(Vector3(0, 0.5, 0.1), f)
	if name == "": o[Acts.RP] = o[Acts.RP].lerp(Vector3(.22, -.60 + .05 * s, .42 - back * 0.5), f); o[Acts.RF] = o[Acts.RF].lerp(Vector3(0, -.6, .8), f); o[Acts.LP] = o[Acts.LP].lerp(Vector3(.22, -.55 - .05 * s, .42 - back * 0.5), f); o[Acts.LF] = o[Acts.LF].lerp(Vector3(0, -.6, .8), f); o[Acts.G] = o[Acts.G].lerp(Vector3(.3, .3, 0), f)

func _w(i: int, b: Basis, j: Array, at_: Vector3) -> void:       # the bone i: turned by b, its joint (bind place j) now at at_
	var o := at_ - b * Vector3(j[0], j[1], j[2]); var n := i * 12
	out[n] = b.x.x; out[n + 1] = b.y.x; out[n + 2] = b.z.x; out[n + 3] = o.x; out[n + 4] = b.x.y; out[n + 5] = b.y.y; out[n + 6] = b.z.y; out[n + 7] = o.y; out[n + 8] = b.x.z; out[n + 9] = b.y.z; out[n + 10] = b.z.z; out[n + 11] = o.z
static func V(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
static func _frame(b: Basis, s: float, f: Vector3, th: Vector3) -> Basis:      # a hand whose fingers go to f and thumb to th
	var z := Vector3(th.x * s, th.y, th.z).normalized(); var y := Vector3(-f.x * s, -f.y, -f.z); y = (y - z * y.dot(z)).normalized(); if y.is_zero_approx(): y = Vector3.UP
	return b * Basis(y.cross(z), y, z)
var _e1 := Vector3.ZERO                                         # elbow or knee of the last _two()
var _b1 := Basis()
var _b2 := Basis()
func _two(a: Vector3, c: Vector3, l1: float, l2: float, pole: Vector3, back: float) -> Vector3:      # two bones from a to c, bent towards pole -> where the end really is
	var d := c - a; var l := d.length(); var n := d / maxf(l, 0.0001); l = clampf(l, absf(l1 - l2) + 0.03, (l1 + l2) * 0.992); var x := (l1 * l1 - l2 * l2 + l * l) / (2.0 * l); var h := sqrt(maxf(0.0, l1 * l1 - x * x)); var u := (pole - n * pole.dot(n)).normalized()
	var e := a + n * x + u * h; var end := a + n * l; _e1 = e; var y1 := (a - e) / l1; var y2 := (e - end) / l2; var side := (n.cross(u)).normalized() * back; _b1 = Basis(side, y1, side.cross(y1)); _b2 = Basis(side, y2, side.cross(y2)); return end
func _bones(dt: float, v: float, run: float, q: float, w: float) -> void:
	var o := _o; var k := k_; var root := Basis(Vector3.UP, yaw); var base := p + _jolt; var reach := 0.0
	var hb := root * Basis.from_euler(o[Acts.HR]); var hl := V(k.hip) + o[Acts.H]; var hp := base + root * hl
	var c := o[Acts.C]; var flat := 1.0 - _lay; c.x += float(m_.back) * flat; var aim := 0.0
	if (name == "hit" or name == "chop" or name == "mine") and at is Vector3: aim = clampf((0.75 - (at.y - p.y)) * 0.25, 0.0, 0.25) * w; c.x += aim
	var cb := hb * Basis.from_euler(c); var cp := hp + hb * (V(k.chest) - V(k.hip))
	# head: the back's bend is taken back by the neck, then it looks
	var ly := 0.0; var lp := 0.0; var to: Variant = looks; var hc := cp + cb * (V(k.head) - V(k.chest))
	if to is Vector3 and flat > 0.9: var d: Vector3 = (to - hc - Vector3(0, 0.2, 0)) * (root * Basis(Vector3.UP, o[Acts.HR].y + c.y + o[Acts.D].y)); if d.length() > 0.3: ly = clampf(atan2(d.x, d.z), -1.5, 1.5); lp = clampf(-atan2(d.y, Vector2(d.x, d.z).length()), -0.6, 0.75); if absf(atan2(d.x, d.z)) > 2.2: ly = 0.0; lp = 0.0
	var much := 0.35 if name != "" and w > 0.3 else 1.0; var s1 := minf(1.0, dt * 7.0); _hy = lerpf(_hy, ly * 0.72 * much, s1); _hp = lerpf(_hp, lp * 0.6 * much, s1); _ey = lerpf(_ey, clampf(ly - _hy, -0.5, 0.5), minf(1.0, dt * 22.0)); _ep = lerpf(_ep, clampf(lp - _hp, -0.35, 0.35), minf(1.0, dt * 22.0))
	var de := o[Acts.D]; var un := clampf(-(c.x + o[Acts.HR].x) * 0.55, -0.7, 0.5) * flat; if page == null and flat > 0.5: var ev := eye - hc; if ev.y > 2.0: un -= (0.26 if name == "" else 0.14) * (0.45 + 0.55 * clampf(Vector2(ev.x, ev.z).normalized().dot(Vector2(sin(yaw), cos(yaw))), -0.8, 1.0))
	var hdb := cb * Basis.from_euler(Vector3(clampf(de.x + _hp + un + float(m_.neck) * flat * 0.5, -0.9, 0.9), de.y + _hy, de.z + float(m_.tilt) * flat * (1.0 - run)))
	_w(HIP, hb, k.hip, hp); _w(CHEST, cb, k.chest, cp); _w(HEAD, hdb, k.head, hc); head_at = hc + hdb * (Vector3(0, float(k.crown), 0) - Vector3(0, float(k.head[1]), 0))
	_face(dt, hdb, hc)
	# arms
	var sh := V(k.sh); var ua: float = k.ua; var fa: float = k.fa; var al := ua + fa; var hs: float = k.hand; var gr := o[Acts.G]; if way != "": gr.x = maxf(gr.x, 0.35 if way == "tray" else 1.0)
	if off != "": gr.y = 1.0
	if name in REACH and at is Vector3: reach = smoothstep(0.12, 0.40, q) * (1.0 - smoothstep(0.50, 0.68, q))
	var rs := cp + cb * (Vector3(-sh.x, sh.y, sh.z) - V(k.chest)); var rb := _frame(cb, -1.0, o[Acts.RF], o[Acts.RT]); var rt := rs + cb * (Vector3(-o[Acts.RP].x, o[Acts.RP].y, o[Acts.RP].z) * al)
	if reach > 0.01:
		var goal: Vector3 = at + Vector3(0, clampf(_tall * 0.6, 0.06, 0.9) if name == "pick" else 0.15 if name in ["feed", "plant"] else 0.5 if name == "open" else 1.0, 0); var d := goal - rs; if d.length() < al * 2.2: d = d.limit_length(al + 0.10); rt = rt.lerp(rs + d - d.normalized() * 0.13 * hs, reach * 0.85)
	var pole := cb * Vector3(-0.62, -0.55, -0.55); var wr := _two(rs, rt, ua, fa, pole, 1.0); _w(UAR, _b1, [-sh.x, sh.y, sh.z], rs); _w(FAR_, _b2, [-sh.x, sh.y - ua, sh.z], _e1); var wj := [-sh.x, sh.y - al, sh.z]; _w(HAR, rb, wj, wr)
	var gj := Vector3(0.0, -0.092 * hs, 0.0); _w(GRR, rb * Basis(Vector3.BACK, lerpf(0.55, -0.75, gr.x)), [wj[0] + gj.x, wj[1] + gj.y, wj[2]], wr + rb * gj); var palm := wr + rb * (Vector3(0.034, -0.112, 0.004) * hs); hand_at = palm
	var up := rb.z; var edge := -rb.y; var grip: float = hold_[0] if hold_ else 0.0
	if way == "spade": tool = Transform3D(Basis(edge, -up, edge.cross(-up)), palm); tool.origin += up * grip; up = -up
	elif way == "tray": tool = Transform3D(root, palm)
	else: tool = Transform3D(Basis(edge, up, edge.cross(up)), palm - up * grip)
	if way == "sling" and not (name in ["hit", "raise"]): var dn := Vector3(_tail.y * 0.5, -1, 0.0) + root.z * clampf(-v * 0.10 + 0.1 * sin(_ph * TAU), -0.5, 0.2); dn = dn.normalized(); var sx := root.x; tool = Transform3D(Basis(sx, dn, sx.cross(dn)).orthonormalized(), palm - dn * grip)
	elif way == "sling" and name == "raise": var z := _time * 15.0; var dn := root * Vector3(sin(z), 0.22, cos(z)).normalized(); var sx := dn.cross(Vector3.UP).normalized(); tool = Transform3D(Basis(sx, dn, sx.cross(dn)), palm - dn * grip)
	flame_at = tool.origin + tool.basis.y * 0.66
	var ls := cp + cb * (sh - V(k.chest)); var lb := _frame(cb, 1.0, o[Acts.LF], o[Acts.LT]); var lt := ls + cb * (o[Acts.LP] * al); var on := o[Acts.M].y if off == "" and way not in ["", "small", "up", "tray", "sling"] else 0.0
	if on > 0.01: var s := o[Acts.M].z; var lt2 := palm + rb.z * s - rb * (Vector3(-0.034, -0.112, 0.004) * hs); lt = lt.lerp(lt2, on); lb = lb.slerp(rb, on); gr.y = lerpf(gr.y, 1.0, on)
	if reach > 0.01 and name in ["open", "plant"]: lt = lt.lerp(rt + root * Vector3(0.24, 0, 0), reach * 0.8)
	pole = cb * Vector3(0.62, -0.55, -0.55); var wl := _two(ls, lt, ua, fa, pole, 1.0); _w(UAL, _b1, k.sh, ls); _w(FAL, _b2, [sh.x, sh.y - ua, sh.z], _e1); var wk := [sh.x, sh.y - al, sh.z]; _w(HAL, lb, wk, wl); _w(GRL, lb * Basis(Vector3.BACK, lerpf(-0.55, 0.75, gr.y)), [wk[0], wk[1] + gj.y, wk[2]], wl + lb * gj)
	var pl := wl + lb * (Vector3(-0.034, -0.112, 0.004) * hs)
	if off == "lamp": var lx := root * Basis(Vector3.RIGHT, 0.10 * sin(_time * 2.1) * (0.4 + v * 0.3)); tool2 = Transform3D(lx, pl - lx.y * 0.40)
	elif off == "shield": tool2 = Transform3D(Basis(lb.y, lb.z, lb.x), pl + lb.x * 0.125 - lb.z * (0.5 if worn.off == "saucer" else 0.31))
	if way == "tray": tool.origin = (palm + pl) * 0.5 + root * Vector3(0, -0.04, 0.03)
	# legs
	var th := V(k.th); var tl: float = k.tl; var sl: float = k.sl; var ah := th.y - tl - sl; var free := o[Acts.M].x; var flatf := absf(o[Acts.HR].x) > 0.8
	for i in 2:
		var s := 1.0 if i == 0 else -1.0; var hj := hp + hb * (Vector3(th.x * s, th.y, th.z) - V(k.hip)); var pi_: float = _fpi[i]; var fb := Basis(Vector3.UP, _fy[i] + s * 0.16) * Basis(Vector3.RIGHT, pi_); var foot: Vector3 = _fp[i] + Vector3(0, _fl[i], 0); var ank := foot + Vector3(0, ah, 0) + Basis(Vector3.UP, _fy[i]) * Vector3(0, 0.10 * maxf(0.0, sin(pi_)), 0.05 * sin(maxf(0.0, pi_)))
		if free > 0.0:
			var fo: Vector3 = o[Acts.FL] if i == 0 else o[Acts.FR]; var a2 := base + root * Vector3(s * (float(m_.wide) + fo.x), fo.y + ah, fo.z); ank = ank.lerp(a2, free); fb = fb.slerp((hb * Basis(Vector3.RIGHT, 0.35) if flatf else Basis(Vector3.UP, yaw + s * 0.2) * Basis(Vector3.RIGHT, 0.75 * _gone)).orthonormalized(), free); if free > 0.5: _ft[i] = 0.5; _fp[i] = base + root * Vector3(s * (float(m_.wide) + fo.x), 0, fo.z)
		var kn := root * Vector3(s * 0.24, 0.0, 1.0) if not flatf else hb * Vector3(s * 0.25, 0.1, 1.0)
		var en := _two(hj, ank, tl, sl, kn, -1.0)
		if en.distance_squared_to(ank) > 0.0009 and free < 0.5: fb = Basis(Vector3.UP, _fy[i] + s * 0.16) * Basis(Vector3.RIGHT, minf(1.0, pi_ + en.distance_to(ank) * 3.0))
		_w(THL if i == 0 else THR, _b1, [th.x * s, th.y, th.z], hj); _w(SHL if i == 0 else SHR, _b2, [th.x * s, th.y - tl, th.z], _e1); _w(FTL if i == 0 else FTR, fb, [th.x * s, ah, th.z], en)
	# what hangs: cape or coat tails, pack, hat, hair. Under water (low mind) it floats
	var want := Vector2(clampf(v * 0.13 + absf(_turn) * 0.02, 0.0, 0.75) + (0.05 * sin(_ph * 2.0 * TAU) if v > 0.5 else 0.015 * sin(_time * 1.3)), clampf(-_turn * 0.06, -0.35, 0.35) + 0.02 * sin(_time * 0.9)); want = want.lerp(Vector2(0.55 + 0.20 * sin(_time * 0.9), 0.20 * sin(_time * 0.6)), deep); if _gone > 0.0: want.x = maxf(want.x, 0.25 * _gone)
	want.x += c.x * 0.0 - (o[Acts.HR].x + c.x) * 0.75 * flat; if _lay > 0.3: want = Vector2.ZERO
	_tailv += ((want - _tail) * 70.0 - _tailv * (11.0 - 5.0 * deep)) * minf(dt, 0.03); _tail += _tailv * minf(dt, 0.03); _tail = _tail.clamp(Vector2(-1.1, -0.6), Vector2(1.1, 0.6))
	var tj := [0.0, sh.y + 0.03, -0.09]; _w(TAIL, cb * Basis.from_euler(Vector3(_tail.x, 0, _tail.y)), tj, cp + cb * (V(tj) - V(k.chest)))
	var bounce := sin(_ph * 2.0 * TAU) * 0.05 * minf(1.0, v * 0.4); var pj := [0.0, sh.y - 0.16, -0.14]; _w(PACK, cb * Basis(Vector3.RIGHT, bounce), pj, cp + cb * (V(pj) - V(k.chest)) + cb.y * bounce * 0.3)
	var hj2 := [0.0, float(k.crown) - 0.16, 0.0]; _w(HAT, hdb * Basis.from_euler(Vector3(-_tailv.x * 0.012, 0, _tailv.y * 0.02)), hj2, hc + hdb * (V(hj2) - V(k.head)) + Vector3(0, deep * (0.05 + 0.03 * sin(_time * 0.8)), 0))
	var hj3 := [0.0, float(k.head[1]) + 0.10, 0.10]; _w(HAIR, hdb * Basis.from_euler(Vector3(-0.10 * _mouth - _tail.x * 0.25 - deep * (0.5 + 0.15 * sin(_time * 1.1)), 0, _tail.y * 0.4)), hj3, hc + hdb * (V(hj3) - V(k.head)))
func _face(dt: float, b: Basis, hc: Vector3) -> void:
	var e := _o[Acts.E]; _blink -= dt; if _blink < 0.0: _blink = 1.6 + 3.8 * _next() if _next() > 0.2 else 0.25
	var shut := 1.0 if _blink < 0.11 and deep < 0.7 else 0.0; var lid := clampf(maxf(shut, e.z), -0.4, 1.0); _lid = lerpf(_lid, lid, minf(1.0, dt * 30.0)); var open := e.x
	if talk > 0.0: open = maxf(open, clampf(0.35 + 0.65 * sin(_time * 21.0) * sin(_time * 7.7 + 1.0) + 0.2 * sin(_time * 33.0), 0.0, 1.0))
	_mouth = lerpf(_mouth, open, minf(1.0, dt * 26.0)); var ey: Array = k_.eye; var hj := V(k_.head)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0; var j := [ey[0] * s, ey[1], ey[2]]; var at_ := hc + b * (V(j) - hj); _w(EYL + i, b * Basis.from_euler(Vector3(_ep, _ey, 0)), j, at_)
		var wink := 1.0 if _fid == "odile1" and i == 1 and _fid_t > 0.7 and _fid_t < 2.2 else _lid; _w(LIL + i, b * Basis(Vector3.RIGHT, wink * float(k_.shut)), j, at_)
		var bj := [ey[0] * s, ey[1] + 0.07, ey[2]]; _w(BRL + i, b * Basis(Vector3.BACK, s * 0.30 * maxf(0.0, -e.y)), bj, hc + b * (V(bj) - hj + Vector3(0, 0.022 * e.y, 0)))
	var mj: Array = k_.mouth; mouth_at = hc + b * (V(mj) - hj); _w(MOU, b * Basis.from_scale(Vector3(1.0 - 0.25 * _mouth, 0.22 + 1.1 * _mouth, 1.0)), mj, mouth_at)
