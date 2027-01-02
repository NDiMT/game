extends RefCounted
## How the crew moves: every act of data/ids.json as a pose at a time, each of the four in his own way. crew.gd mixes, swings and draws them.
##   fill(o, who, K, act, t, w, x)   writes the pose into o (N numbers, names below). t: s since the act began   w: where he is in his step (radians)   x: {full, gun, speed, fear, idle, to (the gun in his own space) ...}
## Lengths are metres of the mesh (before his size), +z ahead, his left is +x. Angles in degrees. Hands and feet are places; knees and elbows bend by themselves.
## Cartoon rules: a blow is seen on the first frame, its wind-up is at most two; after it comes too far, then back. A pose is held strong and left quickly.
enum {LEAN, TURN, ROLL, BOW, TWIST, LOW, AHEAD, SIDE, NOD, LOOK, TILT, JAW, LX, LY, LZ, RX, RY, RZ, LW, RW, AX, AY, AZ, BX, BY, BZ, AP, BP, JUMP, SQ, LID, BROW, PX, PY, TOOL, TX, TY, TZ, TA, TB, TC, GL, GR, HANG, PROP, SHRUG, N}
## LEAN TURN ROLL hips; BOW TWIST chest on top of it; NOD (+ down) LOOK TILT head; L. R. hands, LW RW wrists bent back; A. B. left and right foot, AP BP toes down; JUMP off the ground; SQ + flat, - long
## LID -1 wide, 0 as always, 1 shut; BROW -1 angry, 1 worried; TOOL 0 on his back 1 shovel 2 hammer 3 hammer in the left; T. where it is (its stick along y, blade up), TA to his left, TB how far it lies forward, TC round itself; GL GR hands on it; HANG hands go with the chest; PROP 1 a cup in his right hand
static func s_(a: float, b: float, x: float) -> float: var t := clampf((x - a) / (b - a), 0.0, 1.0); return t * t * (3.0 - 2.0 * t)
static func back_(x: float) -> float: x = clampf(x, 0.0, 1.0) - 1.0; return 1.0 + 2.9 * x * x * x + 1.9 * x * x        # arrives, goes too far, comes back
static func bell(a: float, b: float, c: float, d: float, x: float) -> float: return s_(a, b, x) * (1.0 - s_(c, d, x))
static func L(o: PackedFloat32Array, x: float, y: float, z: float, w := 0.0) -> void: o[LX] = x; o[LY] = y; o[LZ] = z; o[LW] = w
static func R(o: PackedFloat32Array, x: float, y: float, z: float, w := 0.0) -> void: o[RX] = -x; o[RY] = y; o[RZ] = z; o[RW] = w
static func feet(o: PackedFloat32Array, k: Dictionary, wide: float, l: float, r: float) -> void: o[AX] = k.leg.x + wide; o[BX] = -k.leg.x - wide; o[AY] = k.foot; o[BY] = k.foot; o[AZ] = l; o[BZ] = r; o[AP] = 0.0; o[BP] = 0.0
static func tool_(o: PackedFloat32Array, a: float, y: float, r: float, pitch: float, spin := 90.0) -> void: o[TOOL] = 1.0; var q := deg_to_rad(a); o[TX] = sin(q) * r; o[TY] = y; o[TZ] = cos(q) * r; o[TA] = a; o[TB] = pitch; o[TC] = spin; o[GL] = 1.0; o[GR] = 1.0

static func mirror(o: PackedFloat32Array) -> void:                # the same with the other hand: what he works with is on the side of the eye
	for i: int in [TURN, ROLL, TWIST, SIDE, LOOK, TILT, PX]: o[i] = -o[i]
	for q: Array in [[LX, RX, -1.0], [LY, RY, 1.0], [LZ, RZ, 1.0], [LW, RW, 1.0], [AX, BX, -1.0], [AY, BY, 1.0], [AZ, BZ, 1.0], [AP, BP, 1.0], [GL, GR, 1.0]]: var v: float = o[q[0]]; o[q[0]] = o[q[1]] * q[2]; o[q[1]] = v * q[2]
	if o[TOOL] == 2.0: o[TOOL] = 3.0
static func fill(o: PackedFloat32Array, who: String, k: Dictionary, act: String, t: float, w: float, x: Dictionary) -> void:
	o.fill(0.0); o[HANG] = 1.0; stand(o, who, k, w, x)
	match act:
		"run": run(o, who, k, w, x)
		"idle", "carry", "talk", "sit": habit(o, who, k, x.idle, w, x)
	if x.full or x.gun: hold(o, who, k, w, x)
	match act:
		"take": take(o, who, k, t, x)
		"load": load_(o, who, k, t, x)
		"aim": aim(o, who, k, t, w, x)
		"fire": aim(o, who, k, t, w, x); fire(o, who, k, t)
		"swing": swing(o, who, k, t)
		"coal": coal(o, who, k, t, x.get("side", 1.0))
		"lift": lift(o, who, k, t)
		"wind": wind(o, who, k, t)
		"mend":
			mend(o, who, k, t)
			if x.get("side", 0.0) > 0.0: mirror(o)
		"duck": duck(o, who, k, t, x)
		"knocked": knocked(o, who, k, t)
		"dazed": dazed(o, who, k, t)
		"fall_off": fall(o, who, k, t)
		"handcar": pump(o, who, k, t)
		"haul": haul(o, who, k, t)
		"cheer": cheer(o, who, k, t, x)
		"wave": wave(o, who, k, t)
		"talk": o[JAW] = 14.0 + 14.0 * sin(t * 17.0); o[NOD] += 5.0 * sin(t * 9.0)
		"sit": o[LOW] = k.hip * 0.55; feet(o, k, 0.08, 0.55, 0.50); o[AP] = -50.0; o[BP] = -50.0
	if x.fear > 0.02 and act in ["idle", "run", "carry", "aim", "duck"]: fear(o, who, k, x.fear, w, x, act)

# ------------------------------------------------------------------ on his feet
static func stand(o: PackedFloat32Array, who: String, k: Dictionary, w: float, x: Dictionary) -> void:
	var s := sin(x.breath * 2.4); var hip: float = k.hip; var sh: float = k.sh.x; feet(o, k, 0.05, 0.08, -0.05); o[SQ] = 0.018 * s
	match who:
		"gaskell": L(o, sh + 0.20, hip + 0.10, 0.06, -70); R(o, sh + 0.20, hip + 0.10, 0.06, -70); o[SHRUG] = 0.02 * s; o[LEAN] = -3.0; o[BOW] = 4.0; o[NOD] = -6.0; o[ROLL] = 1.5 * sin(x.breath * 1.2); feet(o, k, 0.10, 0.10, -0.04)      # fists on the hips, wide
		"oona": L(o, 0.16, hip - 0.02, -0.34); R(o, 0.16, hip + 0.02, -0.34); o[LEAN] = 4.0; o[BOW] = -6.0; o[NOD] = -2.0; o[TILT] = 3.0 * s; feet(o, k, 0.0, 0.05, 0.03)                                    # hands behind her back, inspecting
		"pim": L(o, 0.10, hip + 0.16, 0.50, 20); R(o, 0.10, hip + 0.16, 0.50, 20); o[ROLL] = 5.0 * sin(x.breath * 1.9); o[SIDE] = 0.03 * sin(x.breath * 1.9); o[NOD] = -10.0; o[LOOK] = 16.0 * sin(x.breath * 0.7); feet(o, k, 0.03, 0.06, 0.0)      # paws together, rocks
		"tipple": L(o, 0.34, hip + 0.28, 0.44, -10); R(o, 0.10, hip + 0.02, -0.42); o[LEAN] = -3.0; o[NOD] = 2.0 * s; feet(o, k, -0.05, 0.02, -0.02); o[AP] = 0.0; o[JUMP] = 0.02 * maxf(0.0, sin(x.breath * 4.8))                          # the towel over one arm, the other behind him

static func run(o: PackedFloat32Array, who: String, k: Dictionary, w: float, x: Dictionary) -> void:
	var s := sin(w); var c := cos(w); var v: float = clampf(x.speed / 4.5, 0.25, 1.25); var z: float = k.step * v; var up: float = k.lift * minf(v, 1.0); var a2 := absf(s); var hip: float = k.hip; var sh: float = k.sh.x
	o[AX] = k.leg.x * 0.8; o[BX] = -k.leg.x * 0.8; o[AZ] = s * z; o[BZ] = -s * z; o[AY] = k.foot + maxf(c, 0.0) * up; o[BY] = k.foot + maxf(-c, 0.0) * up
	o[AP] = 42.0 * maxf(c, 0.0) * (0.5 - 0.5 * s) - 22.0 * maxf(s, 0.0); o[BP] = 42.0 * maxf(-c, 0.0) * (0.5 + 0.5 * s) - 22.0 * maxf(-s, 0.0)
	var fly := 1.0 - a2; o[JUMP] = k.hop * fly * fly * v; o[SQ] = (0.10 * a2 - 0.05) * v      # lands flat, flies long
	match who:
		"gaskell":                                               # stamps: throws herself from foot to foot, fists like pistons
			o[LEAN] = 12.0 * v; o[ROLL] = -9.0 * c * v; o[SIDE] = -0.05 * c; o[TURN] = 13.0 * s; o[TWIST] = -24.0 * s; o[NOD] = -10.0; o[TILT] = 6.0 * c; o[BOW] = 6.0
			L(o, sh + 0.10, hip + 0.30 - 0.16 * s, 0.14 - s * 0.46, 10); R(o, sh + 0.10, hip + 0.30 + 0.16 * s, 0.14 + s * 0.46, 10); o[JAW] = 6.0; o[BROW] = -0.35
		"oona":                                                  # like a bicycle: flat forward, the neck arrives first, wings laid back
			o[LEAN] = 34.0 * v; o[BOW] = 8.0; o[NOD] = -34.0 * v; o[AHEAD] = -0.10; o[LOW] = 0.05; o[ROLL] = 3.0 * c; o[TWIST] = 5.0 * s; o[PY] = 0.2
			L(o, sh + 0.34, hip + 0.30 + 0.05 * s, -0.52, -40); R(o, sh + 0.34, hip + 0.30 - 0.05 * s, -0.52, -40); o[HANG] = 0.3; o[JAW] = 3.0 + 9.0 * maxf(0.0, sin(w * 2.0))
		"pim":                                                   # scurries, paws out ahead: he runs into things
			o[LEAN] = 6.0 * v; o[ROLL] = 9.0 * c * v; o[TURN] = 10.0 * s; o[NOD] = -12.0; o[LOOK] = 9.0 * sin(w * 0.5); o[TILT] = -6.0 * c
			L(o, 0.24 + 0.05 * c, hip + 0.30 + 0.09 * s, 0.60, 55); R(o, 0.24 - 0.05 * c, hip + 0.30 - 0.09 * s, 0.60, 55); o[JAW] = 12.0
		"tipple":                                                # minces: bolt upright, little steps, knees high
			o[LEAN] = -7.0 * v; o[BOW] = 3.0; o[ROLL] = 3.5 * c; o[TWIST] = 9.0 * s; o[NOD] = 0.0; o[TILT] = 5.0 * c; o[AY] += 0.06 * maxf(c, 0.0); o[BY] += 0.06 * maxf(-c, 0.0)
			L(o, 0.34, hip + 0.30 + 0.02 * s, 0.44, -10); R(o, sh + 0.30, hip + 0.20 + 0.04 * s, -0.12 - 0.10 * s, 60)

static func hold(o: PackedFloat32Array, who: String, k: Dictionary, w: float, x: Dictionary) -> void:      # something large over the head; Oona balances it, Mr Tipple serves it, Pim cannot see past it
	var s := sin(w) * (1.0 if x.speed > 0.6 else 0.25); var two: bool = x.n > 1; var top: float = k.top
	if x.gun:                                                    # a whole gun: knees give, everybody uses both hands
		L(o, 0.34, top - 0.05, 0.06, 75); R(o, 0.34, top - 0.05, 0.06, 75); o[LOW] += 0.10 * k.hip / 0.62; o[ROLL] = 6.0 * s; o[LEAN] *= 0.3; o[HANG] = 0.25; o[NOD] = 12.0; o[BROW] = 0.7; o[JAW] = 14.0; o[AX] += 0.08; o[BX] -= 0.08; return
	match who:
		"gaskell": L(o, 0.38, top + 0.02 * s, -0.02, 75); R(o, 0.38, top - 0.02 * s, -0.02, 75); o[LEAN] *= 0.5; o[HANG] = 0.5; o[NOD] = -2.0
		"oona": o[LEAN] *= 0.25; o[BOW] = -2.0; o[NOD] = 0.0; o[LOOK] *= 0.4; o[TILT] = -o[ROLL] + 3.0 * s; L(o, k.sh.x + 0.52, k.hip + 0.52 + 0.16 * s, 0.05, 50); R(o, k.sh.x + 0.52, k.hip + 0.52 - 0.16 * s, 0.05, 50); o[HANG] = 0.7; o[LID] = -0.5; o[PY] = 0.9
		"pim": L(o, 0.40, top - 0.04 + 0.03 * s, -0.02, 75); R(o, 0.40, top - 0.04 - 0.03 * s, -0.02, 75); o[LEAN] = (4.0 if not two else -3.0) + 3.0 * s; o[HANG] = 0.4; o[NOD] = -4.0; o[LOW] += 0.04 if two else 0.0
		"tipple": R(o, k.sh.x + 0.26, top + 0.02 * s, 0.04, 88); L(o, 0.30, k.hip + 0.30, 0.44, -10); o[HANG] = 0.5; o[ROLL] += 3.0; o[LID] = 0.25

# ------------------------------------------------------------------ work
static func take(o: PackedFloat32Array, who: String, k: Dictionary, t: float, _x: Dictionary) -> void:
	var d := 1.0 - s_(0.05, 0.15, t); var u := bell(0.10, 0.17, 0.22, 0.34, t); var h: float = k.hip / 0.62      # dives in, comes up too high
	o[LEAN] += 46.0 * d - 10.0 * u; o[BOW] += 18.0 * d; o[LOW] += 0.17 * h * d; o[NOD] += -18.0 * d + 6.0 * u; o[JUMP] += 0.10 * u; o[SQ] += 0.16 * d - 0.14 * u
	for i in 2: var q := LX if i == 0 else RX; var g := 1.0 - 2.0 * i; o[q] = lerpf(o[q], g * 0.22, d); o[q + 1] = lerpf(o[q + 1], 0.42, d); o[q + 2] = lerpf(o[q + 2], 0.74, d)
	o[HANG] *= 1.0 - d; o[JAW] = 12.0 * d
	if who == "oona": o[AZ] = -0.45 * d; o[AY] += 0.34 * d; o[AP] = 60.0 * d      # on one leg
	elif who == "pim": o[AY] += 0.16 * d; o[BY] += 0.16 * d; o[AZ] = -0.30 * d; o[BZ] = -0.34 * d; o[JUMP] += 0.16 * d      # falls in head first

static func load_(o: PackedFloat32Array, who: String, k: Dictionary, t: float, x: Dictionary) -> void:
	var d := bell(0.0, 0.07, 0.17, 0.34, t); var hit := exp(-maxf(t - 0.07, 0.0) * 14.0) * s_(0.03, 0.07, t); var to: Vector3 = x.to; var h: float = k.hip / 0.62
	o[AHEAD] -= d * clampf(0.95 - to.z, 0.0, 0.5)               # not into the barrel
	match who:
		"gaskell":                                               # both fists, and her whole weight behind them
			o[LEAN] = 26.0 * d; o[BOW] = 14.0 * d; o[LOW] += 0.20 * d; o[NOD] = -6.0 * d; o[SQ] += 0.20 * hit; o[JAW] = 26.0 * d; o[BROW] = -1.0 * d
			for i in 2: var q := LX if i == 0 else RX; o[q] = lerpf(o[q], (0.16 - 0.32 * i) + to.x * 0.5, d); o[q + 1] = lerpf(o[q + 1], to.y + 0.10, d); o[q + 2] = lerpf(o[q + 2], minf(to.z, 0.95), d)
			o[AZ] = 0.34 * d; o[BZ] = -0.34 * d; o[BP] = 40.0 * d
		"oona":                                                  # a curt bow, and it slides off her cap
			o[LEAN] = 10.0 * d; o[BOW] = 22.0 * d; o[NOD] = 46.0 * d; o[AHEAD] -= 0.14 * d; o[SQ] += 0.10 * hit; L(o, k.sh.x + 0.40, k.hip + 0.55, -0.44 * d); R(o, k.sh.x + 0.40, k.hip + 0.55, -0.44 * d); o[BZ] = -0.50 * d; o[BY] += 0.30 * d; o[BP] = 60.0 * d; o[LID] = 0.6 * d
		"pim":                                                   # jumps on it
			var j := bell(0.0, 0.06, 0.12, 0.26, t); o[JUMP] += 0.44 * j; o[AY] += 0.10 * j; o[BY] += 0.10 * j; o[LEAN] = 48.0 * d; o[NOD] = -24.0 * d; o[SQ] += 0.22 * hit - 0.14 * j; o[JAW] = 30.0 * d; o[AZ] = -0.30 * j; o[BZ] = -0.36 * j; o[AP] = 50.0 * j; o[BP] = 50.0 * j
			for i in 2: var q := LX if i == 0 else RX; o[q] = lerpf(o[q], (0.14 - 0.28 * i) + to.x * 0.5, d); o[q + 1] = lerpf(o[q + 1], to.y, d); o[q + 2] = lerpf(o[q + 2], 0.66, d)
		"tipple":                                                # serves it
			o[LEAN] = 24.0 * d; o[BOW] = 14.0 * d; o[SQ] += 0.08 * hit; R(o, lerpf(k.sh.x + 0.26, 0.05, d), lerpf(k.top, to.y + 0.05, d), 0.2 + 0.55 * d, 88.0 - 120.0 * d); L(o, 0.10, k.hip + 0.05, -0.42); o[AZ] = 0.22 * d; o[BZ] = -0.20 * d; o[LID] = 0.9 * d
	o[HANG] *= 1.0 - d; o[LOW] += 0.0 * h

static func aim(o: PackedFloat32Array, who: String, k: Dictionary, t: float, w: float, x: Dictionary) -> void:      # beside and behind his gun (x.to: its breech as he sees it)
	var to: Vector3 = x.to; var s := signf(to.x + 0.001); var near := LX if s > 0.0 else RX; var off := RX if s > 0.0 else LX; var in_ := 1.0 - exp(-t * 18.0); var sway := sin(x.breath * 2.0); var h: float = k.hip / 0.62
	o[HANG] = 0.0; o[near] = to.x - s * 0.08; o[near + 1] = to.y + 0.04; o[near + 2] = to.z; o[LW if s > 0.0 else RW] = 40.0; o[TURN] = s * 10.0; o[BROW] = -0.6; o[LOOK] = s * 6.0; o[BOW] = 0.0; o[ROLL] = 0.0; o[TILT] = s * 8.0
	feet(o, k, 0.10, 0.26 if s > 0.0 else -0.28, -0.28 if s > 0.0 else 0.26)
	match who:
		"gaskell": o[LEAN] = 16.0; o[LOW] = 0.06; o[off] = to.x - s * 0.34; o[off + 1] = to.y - 0.06; o[off + 2] = to.z - 0.16; o[NOD] = -2.0; o[SHRUG] = 0.05                                     # leans on it with her shoulder
		"oona": o[LEAN] = 8.0; o[BOW] = 6.0; o[NOD] = 2.0 + 2.0 * sway; o[off] = -s * (k.sh.x + 0.16); o[off + 1] = k.hip + 0.98; o[off + 2] = 0.42; o[LW if s < 0.0 else RW] = 50.0; o[LID] = -0.35; o[NOD] = -4.0      # one wing raised: wait for it ...
		"pim": o[LEAN] = 14.0; o[JUMP] = 0.10; o[AP] = 34.0; o[BP] = 34.0; o[off] = to.x - s * 0.36; o[off + 1] = to.y + 0.02; o[off + 2] = to.z - 0.05; o[NOD] = -8.0; o[LOOK] = s * 14.0 * sin(x.breath * 1.3)                    # on his toes, or he sees nothing at all
		"tipple": o[LEAN] = 2.0; o[BOW] = 4.0; o[off] = -s * 0.10; o[off + 1] = k.hip + 0.05; o[off + 2] = -0.42; o[NOD] = 4.0; o[LID] = 0.35; feet(o, k, -0.04, 0.10, -0.12)                                     # one hand, the other behind him
	o[LOW] += 0.04 * h * (1.0 - in_); o[SQ] += 0.08 * (1.0 - in_)

static func fire(o: PackedFloat32Array, who: String, k: Dictionary, t: float) -> void:      # thrown back on the first frame, then comes back too far
	var e := exp(-maxf(t - 0.05, 0.0) * 8.5) * s_(-0.02, 0.028, t); var after := bell(0.16, 0.28, 0.34, 0.60, t); var j := bell(0.0, 0.04, 0.07, 0.24, t)
	o[AHEAD] -= 0.40 * e - 0.05 * after; o[SQ] += 0.12 * after - 0.12 * e; o[LID] = maxf(o[LID], 1.0 - s_(0.10, 0.18, t)) - 0.9 * bell(0.14, 0.2, 0.3, 0.5, t); o[JAW] = maxf(o[JAW], 40.0 * e)
	for q: int in [LX, RX]: o[q + 1] += 0.20 * e; o[q + 2] -= 0.34 * e
	match who:
		"gaskell": o[LEAN] -= 34.0 * e - 9.0 * after; o[BOW] -= 14.0 * e; o[NOD] += 16.0 * e; o[BZ] -= 0.34 * e; o[AZ] -= 0.14 * e; o[AP] = -36.0 * e
		"oona": o[LEAN] -= 26.0 * e - 7.0 * after; o[BOW] -= 30.0 * e; o[NOD] -= 24.0 * e - 14.0 * after; o[JUMP] += 0.16 * j; o[AZ] += 0.30 * e; o[AY] += 0.24 * e; o[RX] -= 0.36 * e; o[LX] += 0.36 * e; o[LY] += 0.2 * e; o[RY] += 0.2 * e; o[BROW] = 1.0
		"pim": o[LEAN] -= 64.0 * e - 8.0 * after; o[JUMP] += 0.50 * j; o[AZ] += 0.55 * e; o[BZ] += 0.50 * e; o[AY] += 0.34 * e; o[BY] += 0.28 * e; o[AP] = -50.0 * e; o[BP] = -50.0 * e; o[NOD] += 20.0 * e       # it throws him off his feet, every time
		"tipple": o[LEAN] -= 18.0 * e - 5.0 * after; o[ROLL] += 9.0 * sin(t * 42.0) * e; o[AZ] += 0.26 * e; o[AP] = -44.0 * e; o[NOD] -= 20.0 * e

static func swing(o: PackedFloat32Array, who: String, k: Dictionary, t: float) -> void:      # it hits at once: two frames to wind up, across by .14, too far by .22
	var y: float = k.hip * 0.95; var u := s_(0.025, 0.14, t); var over := s_(0.13, 0.22, t); var home := s_(0.26, 0.42, t); var b: float = k.hip / 0.62; o[BROW] = -1.0; o[HANG] = 0.0; var hit := bell(0.05, 0.09, 0.12, 0.2, t)
	match who:
		"gaskell":                                               # with her hip, flat and wide, and it carries her round
			var a := lerpf(112.0, -84.0, u) - 34.0 * over + 62.0 * home; o[TURN] = a * 0.55; o[TWIST] = a * 0.35; o[LEAN] = 14.0 * (1.0 - home); o[ROLL] = -10.0 * u + 10.0 * home; o[LOW] = 0.10 * u * (1.0 - home); o[SQ] = 0.12 * hit; o[JAW] = 34.0 * (1.0 - home); o[LOOK] = -a * 0.5
			feet(o, k, 0.16, 0.34 - 0.30 * u, -0.34 + 0.72 * u); o[BY] += 0.16 * hit; tool_(o, a, y + 0.08, 0.66, 84.0)
		"oona":                                                  # a fencer: on one leg, neck long the other way, as if she stamped a ticket
			var a := lerpf(100.0, -70.0, u) - 24.0 * over + 40.0 * home; o[TURN] = a * 0.45; o[TWIST] = a * 0.3; o[LEAN] = 24.0 * u * (1.0 - home); o[BOW] = -12.0; o[NOD] = -20.0; o[LOOK] = -a * 0.62; o[JAW] = 30.0 * (1.0 - home); tool_(o, a, y + 0.20, 0.60, 80.0 - 14.0 * u)
			feet(o, k, 0.0, 0.42 * u, -0.10 - 0.54 * u * (1.0 - home)); o[BY] += 0.44 * u * (1.0 - home); o[BP] = 62.0 * u * (1.0 - home); o[GL] = 1.0 - u; o[LX] = k.sh.x + 0.5; o[LY] = k.hip + 0.70; o[LZ] = -0.30
		"pim":                                                   # the shovel is heavier than he: once all the way round
			var a := lerpf(80.0, -300.0, s_(0.02, 0.25, t)) - 60.0 * s_(0.24, 0.40, t); o[TURN] = a - 20.0; o[TWIST] = 20.0; o[LEAN] = -12.0; o[JUMP] = 0.16 * bell(0.04, 0.12, 0.2, 0.3, t); o[SQ] = -0.10 * hit; o[LOOK] = -24.0; o[JAW] = 34.0; o[LID] = -0.8; tool_(o, a, y + 0.10, 0.74, 88.0)
			for i in 2: var q := deg_to_rad(a - 20.0 + 180.0 * i); var f := AX if i == 0 else BX; o[f] = cos(q) * 0.24; o[f + 2] = -sin(q) * 0.24; o[f + 1] += 0.10 * o[JUMP]
		"tipple":                                                # one hand, a backhand; the other stays where a steward keeps it
			var a := lerpf(-96.0, 78.0, u) + 30.0 * over - 50.0 * home; o[TURN] = a * 0.42; o[TWIST] = a * 0.2; o[LEAN] = -4.0 + 10.0 * u; o[SQ] = 0.06 * hit - 0.06 * over; o[LID] = 0.55; o[NOD] = -10.0; tool_(o, a, y + 0.28 + 0.34 * over * (1.0 - home), 0.66, 82.0 - 34.0 * over); o[GL] = 0.0; o[TILT] = -10.0 * u
			L(o, 0.10, k.hip + 0.05, -0.42); feet(o, k, 0.0, -0.20 + 0.10 * u, 0.24 + 0.10 * u); o[AP] = 40.0 * u * (1.0 - home)
	o[LY] += 0.0 * b

static func coal(o: PackedFloat32Array, who: String, k: Dictionary, t: float, side: float) -> void:      # dig .12, heave, off the blade at .30, follow through
	var dig := 1.0 - s_(0.10, 0.20, t); var th := s_(0.16, 0.31, t); var end := s_(0.40, 0.56, t); var h: float = k.hip / 0.62; var a := (lerpf(84.0, -6.0, th) + 10.0 * end) * side; o[AHEAD] = -0.30; var p := lerpf(132.0, 66.0, th) - 22.0 * bell(0.26, 0.34, 0.40, 0.52, t)
	o[HANG] = 0.0; o[TURN] = a * 0.6; o[TWIST] = a * 0.3; o[LEAN] = 30.0 * dig + 20.0 * th * (1.0 - end); o[LOW] = (0.16 * dig + 0.04) * h; o[BOW] = 14.0 * dig; o[NOD] = -14.0; o[LOOK] = -a * 0.3; feet(o, k, 0.12, 0.30, -0.28); o[BP] = 40.0 * th * (1.0 - end); o[JAW] = 22.0 * th * (1.0 - end); o[SQ] = 0.14 * dig - 0.10 * bell(0.2, 0.28, 0.34, 0.44, t); tool_(o, a, lerpf(0.52, 0.66, th) * h, 0.46 + 0.10 * th, p, 0.0)
	match who:
		"gaskell": o[SIDE] = side * (-0.14 * dig + 0.12 * th * (1.0 - end)); o[ROLL] = -12.0 * side * th * (1.0 - end); o[BROW] = -0.8      # her hip does it
		"oona": o[BY] += 0.34 * th * (1.0 - end); o[BZ] -= 0.3 * th * (1.0 - end); o[LID] = 0.5 * th      # will not look at the dirt
		"pim": o[JUMP] = 0.20 * bell(0.2, 0.28, 0.32, 0.42, t); o[LID] = -0.6
		"tipple": o[LEAN] *= 0.5; o[LID] = 0.5

static func lift(o: PackedFloat32Array, who: String, k: Dictionary, t: float) -> void:      # a whole gun: squats, strains, trembles
	var j := sin(t * 60.0) * s_(0.1, 0.5, t); var h: float = k.hip / 0.62; feet(o, k, 0.18, 0.12, 0.08); o[HANG] = 0.0; o[LOW] = (0.24 - 0.10 * s_(0.2, 0.6, t)) * h; o[LEAN] = 24.0 - 14.0 * s_(0.2, 0.6, t); o[ROLL] = 1.6 * j; o[NOD] = -22.0; o[JAW] = 30.0; o[LID] = 1.0 if t > 0.15 else 0.0; o[BROW] = -1.0
	L(o, 0.34, 0.40 * h + 0.2 * s_(0.2, 0.6, t), 0.66); R(o, 0.34, 0.40 * h + 0.2 * s_(0.2, 0.6, t), 0.66); o[SQ] = 0.10 - 0.12 * s_(0.2, 0.6, t)
	if who == "tipple": o[LID] = 0.4

static func wind(o: PackedFloat32Array, who: String, k: Dictionary, t: float) -> void:      # turning the key in Mr Spare's back
	var a := t * 15.0; var h: float = k.hip / 0.62; o[HANG] = 0.0; feet(o, k, 0.08, 0.24, -0.20); o[LEAN] = 14.0 + 5.0 * sin(a); o[ROLL] = 8.0 * cos(a); o[NOD] = -6.0; L(o, -0.16 * cos(a), 0.95 * h + 0.16 * sin(a), 0.62); R(o, -0.16 * cos(a), 0.95 * h - 0.16 * sin(a), 0.62); o[JAW] = 8.0
	if who == "pim": o[JUMP] = 0.12 * maxf(0.0, sin(a))

static func mend(o: PackedFloat32Array, who: String, k: Dictionary, t: float) -> void:      # a blow every quarter of the work: it falls as the act begins
	var u := fmod(t, 0.275); var up := s_(0.05, 0.17, u) * (1.0 - s_(0.215, 0.27, u)); var hit := exp(-u * 20.0); var h: float = k.hip / 0.62; o[HANG] = 0.0; o[LOW] = 0.26 * h; feet(o, k, 0.12, 0.30, -0.34); o[BP] = 55.0; o[BY] += 0.04
	o[LEAN] = 38.0 - 22.0 * up; o[BOW] = 14.0 - 12.0 * up; o[NOD] = -12.0 - 8.0 * up; o[SQ] = 0.10 * hit - 0.06 * up; o[BROW] = -0.7; o[JAW] = 14.0 * up; o[LID] = 0.9 * hit; L(o, 0.24, 0.14, 0.62); R(o, 0.20 + 0.16 * up, 0.34 * h + 0.95 * h * up, 0.66 - 0.44 * up); o[TOOL] = 2.0; o[TB] = 84.0 - 116.0 * up
	match who:
		"pim": o[GL] = 1.0; o[JUMP] = 0.16 * up                     # both paws, and leaves the floor
		"oona": o[NOD] = -12.0 + 26.0 * hit; o[LX] = 0.5; o[LY] = k.hip + 0.5; o[LZ] = -0.2
		"tipple": o[LEAN] = 30.0 - 10.0 * up; o[RY] = 0.34 * h + 0.5 * h * up; o[LID] = 0.5; L(o, 0.34, k.hip + 0.12, 0.40, -10)

static func duck(o: PackedFloat32Array, who: String, k: Dictionary, t: float, x: Dictionary) -> void:
	var d := back_(t / 0.12) * (1.0 - s_(0.50, 0.62, t)); var up := bell(0.52, 0.64, 0.7, 0.9, t); var h: float = k.hip / 0.62; o[LOW] += 0.34 * h * d; o[LEAN] = lerpf(o[LEAN], 34.0, d); o[NOD] = lerpf(o[NOD], 16.0, d); o[SQ] += 0.24 * d - 0.10 * up; o[LID] = maxf(o[LID], 0.9 * d); o[BROW] = 1.0; o[AX] += 0.12 * d; o[BX] -= 0.12 * d; o[HANG] *= 1.0 - 0.8 * d
	if not x.full and not x.gun: o[LX] = lerpf(o[LX], 0.20, d); o[LY] = lerpf(o[LY], k.top * 0.62, d); o[LZ] = lerpf(o[LZ], 0.30, d); o[RX] = lerpf(o[RX], -0.20, d); o[RY] = lerpf(o[RY], k.top * 0.62, d); o[RZ] = lerpf(o[RZ], 0.30, d)      # hands over the head
	else: o[LY] -= 0.46 * h * d; o[RY] -= 0.46 * h * d
	if who == "oona": o[BOW] += 46.0 * d; o[NOD] += 40.0 * d      # the whole neck goes down

# ------------------------------------------------------------------ when it goes wrong, and when it does not
static func knocked(o: PackedFloat32Array, who: String, k: Dictionary, t: float) -> void:
	var e := 1.0 - s_(0.12, 0.44, t); var j := bell(0.0, 0.08, 0.12, 0.34, t); var fl := sin(t * 40.0); var land := bell(0.30, 0.36, 0.38, 0.50, t); o[HANG] = 0.6; o[LEAN] = -52.0 * e + 16.0 * land; o[BOW] = -16.0 * e; o[NOD] = 26.0 * e; o[JUMP] = 0.42 * j; o[SQ] = -0.14 * j + 0.24 * land; o[JAW] = 42.0 * e; o[LID] = 1.0; o[BROW] = 1.0; o[TILT] = 14.0 * fl * e
	L(o, k.sh.x + 0.5, k.hip + 0.5 + 0.2 * fl * e, 0.34 * e); R(o, k.sh.x + 0.5, k.hip + 0.5 - 0.2 * fl * e, 0.34 * e); o[AZ] = 0.60 * e; o[BZ] = 0.42 * e; o[AY] += 0.34 * e; o[BY] += 0.16 * e; o[AP] = -46.0 * e; o[BP] = -30.0 * e
	if who == "tipple": o[ROLL] = 16.0 * fl * e      # rings like a bell
static func dazed(o: PackedFloat32Array, who: String, k: Dictionary, t: float) -> void:      # it is over: sits down where he is
	var d := back_(t / 0.35); var h: float = k.hip / 0.62; o[HANG] = 0.4; o[LOW] = (k.hip - 0.24) * d; feet(o, k, 0.16, 0.52 * d, 0.46 * d); o[AP] = -62.0 * d; o[BP] = -62.0 * d; o[LEAN] = -10.0 + 6.0 * sin(t * 1.8); o[ROLL] = 9.0 * sin(t * 2.3); o[TILT] = 14.0 * sin(t * 2.3 + 0.8); o[NOD] = 6.0; o[LID] = 0.55; o[BROW] = 1.0; o[JAW] = 14.0
	L(o, k.sh.x + 0.12, 0.10 * h + 0.06, -0.16); R(o, k.sh.x + 0.12, 0.10 * h + 0.06, -0.16)
	if who == "tipple": o[LID] = 0.9
static func fall(o: PackedFloat32Array, who: String, k: Dictionary, t: float) -> void:
	var f := sin(t * 34.0); var g := cos(t * 34.0); o[HANG] = 1.0; o[LID] = -1.0; o[BROW] = 1.0; o[JAW] = 46.0; o[LEAN] = -14.0; L(o, k.sh.x + 0.42, k.hip + 0.62 + 0.34 * f, 0.1 * g); R(o, k.sh.x + 0.42, k.hip + 0.62 - 0.34 * f, -0.1 * g); o[AZ] = 0.42 * f; o[BZ] = -0.42 * f; o[AY] += 0.16; o[BY] += 0.16; o[SQ] = -0.10
	if who == "oona": o[LX] = k.sh.x + 0.66; o[RX] = -o[LX]; o[NOD] = -30.0                     # remembers that she is a goose; too late
	elif who == "tipple": L(o, 0.10, k.hip, -0.4); R(o, k.sh.x + 0.2, k.top - 0.1, 0.1); o[JAW] = 0.0; o[LID] = 0.6; o[AZ] = 0.0; o[BZ] = 0.0; o[LEAN] = 0.0      # falls as he stands, one hand up: good day
static func pump(o: PackedFloat32Array, who: String, k: Dictionary, t: float) -> void:      # the lever goes up and down; the floor of the car is his ground
	var c := sin(t * 9.0); var h: float = k.hip / 0.62; o[HANG] = 0.0; feet(o, k, 0.06, 0.02, -0.16); var y := 0.66 + 0.30 * c; L(o, 0.18, y, 0.44); R(o, 0.18, y, 0.44); o[LEAN] = 22.0 - 20.0 * c; o[LOW] = (0.10 - 0.10 * c) * h; o[SQ] = -0.05 * c; o[NOD] = -14.0 + 8.0 * c; o[BROW] = -0.7; o[JAW] = 12.0 - 10.0 * c; o[LID] = 0.3 - 0.3 * c
	if who == "pim": o[JUMP] = 0.26 * maxf(0.0, c)               # it lifts him
	elif who == "tipple": o[LX] = 0.3; o[LY] = k.hip + 0.28; o[LZ] = 0.34; o[LW] = -10.0; o[NOD] = 0.0      # one hand will do
static func haul(o: PackedFloat32Array, _who: String, k: Dictionary, t: float) -> void:      # hand over hand
	var a := t * 11.0; var h: float = k.hip / 0.62; o[HANG] = 0.0; o[LEAN] = -20.0 + 5.0 * sin(a * 2.0); feet(o, k, 0.10, 0.46, 0.24); o[AP] = -24.0; o[BP] = -18.0; o[LOW] = 0.14 * h; L(o, 0.06, (0.70 + 0.08 * cos(a)) * h, 0.52 + 0.28 * sin(a)); R(o, 0.06, (0.70 - 0.08 * cos(a)) * h, 0.52 - 0.28 * sin(a)); o[TWIST] = 16.0 * sin(a); o[BROW] = -0.8; o[JAW] = 20.0; o[NOD] = 4.0

static func cheer(o: PackedFloat32Array, who: String, k: Dictionary, t: float, x: Dictionary) -> void:
	var e := 1.0 - s_(1.5, 1.8, t); var c := sin(t * 11.0); var top: float = k.top; var j := maxf(0.0, c) * e; o[BROW] = 0.6; o[LID] = 0.9 * e * float(fmod(t, 1.1) > 0.3); o[HANG] = 0.3
	match who:
		"gaskell":                                               # the shovel over her head, both feet stamp
			o[JUMP] = 0.14 * j; o[SQ] = 0.12 * (1.0 - j) * e - 0.10 * j; o[JAW] = 34.0 * e; o[LEAN] = -8.0 * e; o[NOD] = -18.0 * e; o[AY] += 0.26 * maxf(0.0, -c) * e; o[AX] += 0.10; o[BX] -= 0.10
			if not x.full: o[TOOL] = 1.0 if e > 0.3 else 0.0; o[TX] = 0.0; o[TY] = top + 0.16 * j; o[TZ] = 0.10; o[TA] = 90.0; o[TB] = 90.0 + 10.0 * c; o[GL] = 1.0; o[GR] = 1.0
		"oona":                                                  # she nods. Once. Then the wings go off by themselves
			var f := s_(0.45, 0.6, t) * e; o[NOD] = 34.0 * bell(0.10, 0.2, 0.25, 0.4, t) - 26.0 * f; o[JAW] = 30.0 * f * maxf(0.0, sin(t * 16.0)); o[JUMP] = 0.16 * f * maxf(0.0, sin(t * 22.0)); o[LID] = 0.9 * bell(0.1, 0.2, 0.3, 0.45, t)
			for i in 2: var q := LX if i == 0 else RX; var g := 1.0 - 2.0 * i; o[q] = lerpf(o[q], g * (k.sh.x + 0.60), f); o[q + 1] = lerpf(o[q + 1], k.hip + 0.66 + 0.42 * sin(t * 22.0), f); o[q + 2] = lerpf(o[q + 2], 0.0, f)
		"pim":                                                   # jumps and turns, and faces the wrong way at the end
			o[JUMP] = 0.44 * absf(sin(t * 7.0)) * e; o[TURN] = 360.0 * s_(0.2, 0.75, t) + 360.0 * s_(0.9, 1.45, t); o[SQ] = (0.16 - 0.34 * absf(sin(t * 7.0))) * e; L(o, 0.44, top * 0.98, 0.08); R(o, 0.44, top * 0.98, 0.08); o[JAW] = 30.0 * e; o[AY] += 0.12 * absf(sin(t * 7.0)) * e; o[LID] = 0.0
			if e < 0.5: stand(o, who, k, 0.0, x)
			o[AZ] = 0.0; o[BZ] = 0.0
			var r := deg_to_rad(o[TURN]); for q: int in [AX, BX, LX, RX]: var a := o[q]; var b := o[q + 2]; o[q] = a * cos(r) + b * sin(r); o[q + 2] = b * cos(r) - a * sin(r)
		"tipple":                                                # lifts his lid
			var f := bell(0.15, 0.35, 0.9, 1.2, t); o[LEAN] = 30.0 * bell(0.3, 0.5, 0.7, 1.0, t); R(o, lerpf(k.sh.x + 0.1, 0.30, f), lerpf(k.hip + 0.3, top + 0.02, f), 0.16, 40); o[HANG] = 1.0; L(o, 0.10, k.hip + 0.05, -0.42); o[NOD] = -60.0 * f; o[LID] = 0.8 * f; o[JUMP] = 0.06 * j * (1.0 - f)
static func wave(o: PackedFloat32Array, who: String, k: Dictionary, t: float) -> void:      # chosen on the title, or: off we go
	var c := sin(t * 10.0); var u := s_(0.0, 0.16, t) * (1.0 - s_(2.5, 2.9, t)); o[BROW] = 0.5
	match who:
		"gaskell": o[LX] = lerpf(o[LX], 0.58 + 0.20 * c, u); o[LY] = lerpf(o[LY], k.top - 0.04, u); o[LZ] = lerpf(o[LZ], 0.16, u); o[ROLL] = -7.0 * u; o[TILT] = 8.0 * c * u; o[JAW] = 24.0 * u; o[JUMP] = 0.05 * maxf(0.0, c) * u
		"oona": o[RX] = lerpf(o[RX], -0.20, u); o[RY] = lerpf(o[RY], k.hip + 1.12, u); o[RZ] = lerpf(o[RZ], 0.34, u); o[NOD] = 12.0 * bell(0.25, 0.35, 0.45, 0.6, t); o[LEAN] = -4.0; o[BOW] = -8.0 * u; o[LID] = 0.5 * u      # salutes
		"pim": o[TURN] = 30.0 * sin(t * 2.6); L(o, 0.50 + 0.14 * c, k.top - 0.10, 0.12); R(o, 0.50 - 0.14 * c, k.top - 0.10, 0.12); o[JUMP] = 0.22 * absf(sin(t * 7.0)); o[SQ] = 0.10 - 0.24 * absf(sin(t * 7.0)); o[JAW] = 24.0      # waves at everybody, wherever they are
		"tipple": var b := bell(0.15, 0.45, 1.0, 1.4, t); o[LEAN] = 36.0 * b; o[BOW] = 10.0 * b; R(o, lerpf(0.10, k.sh.x + 0.42, b), k.hip + 0.16, lerpf(-0.42, 0.20, b), 50); o[BZ] = -0.34 * b; o[LID] = 0.8 * b      # bows

static func fear(o: PackedFloat32Array, who: String, k: Dictionary, f: float, w: float, x: Dictionary, act: String) -> void:
	var j := sin(x.breath * 62.0) * f; o[LID] = lerpf(o[LID], -1.0, f); o[BROW] = lerpf(o[BROW], 1.0, f); o[SIDE] += 0.014 * j; o[TILT] += 2.0 * j; o[JAW] = maxf(o[JAW], 16.0 * f + 4.0 * j); o[SHRUG] += 0.08 * f
	if act == "aim": return
	o[LOW] += 0.08 * f * k.hip / 0.62
	if x.full or x.gun: return
	if act == "run":                                             # arms in the air
		var a := x.breath as float * 26.0; var g := s_(0.5, 0.9, f); for i in 2: var q := LX if i == 0 else RX; var s := 1.0 - 2.0 * i; o[q] = lerpf(o[q], s * (k.sh.x + 0.22 + 0.08 * sin(a + i)), g); o[q + 1] = lerpf(o[q + 1], k.top - 0.06 + 0.12 * sin(a + i * 2.0), g); o[q + 2] = lerpf(o[q + 2], 0.10, g)
		o[HANG] = 0.5; o[JAW] = maxf(o[JAW], 30.0 * g); return
	o[LEAN] -= 12.0 * f; o[AZ] += 0.10 * f; match who:                # back, and hide behind what there is
		"gaskell": L(o, lerpf(o[LX], 0.16, f), lerpf(o[LY], k.hip + 0.46, f), 0.52 * f); R(o, lerpf(-o[RX], 0.16, f), lerpf(o[RY], k.hip + 0.40, f), 0.52 * f)
		"oona": o[BOW] -= 22.0 * f; o[NOD] += 26.0 * f; L(o, 0.44, k.hip + 0.40, 0.30 * f); R(o, 0.44, k.hip + 0.40, 0.30 * f)
		"pim": L(o, 0.17, k.hip + 0.42, 0.52, 10); R(o, 0.17, k.hip + 0.42, 0.52, 10); o[NOD] += 20.0 * f
		"tipple": R(o, 0.20, k.hip + 0.52, 0.56, 60); o[ROLL] += 3.0 * j

# ------------------------------------------------------------------ nothing to do: each has a habit
const FIRST := 2.6
const EVERY := 6.5
static func habit(o: PackedFloat32Array, who: String, k: Dictionary, idle: float, w: float, x: Dictionary) -> void:
	if idle < FIRST or x.full or x.gun or x.fear > 0.3: return
	var t := fmod(idle - FIRST, EVERY); var n := int((idle - FIRST) / EVERY) % 2
	match who:
		"gaskell":                                               # plants the shovel and leans on it; taps her foot; or a yawn with the whole body
			if n == 0:
				var u := bell(0.0, 0.25, 3.6, 4.0, t); var tap := maxf(0.0, sin(t * 11.0)) * u * s_(0.5, 0.7, t); if u > 0.02: o[TOOL] = 1.0; o[TX] = -0.40; o[TY] = 1.02; o[TZ] = 0.36; o[TA] = 90.0; o[TB] = 168.0; o[TC] = 90.0
				R(o, 0.40, 1.44, 0.36, 60); L(o, lerpf(o[LX], -0.24, u), lerpf(o[LY], 1.40, u), lerpf(o[LZ], 0.40, u), 60); o[HANG] = 1.0 - u; o[LEAN] = 9.0 * u; o[ROLL] = 9.0 * u; o[SIDE] = -0.08 * u; o[TILT] = 10.0 * u; o[AP] = -26.0 * tap; o[AZ] = 0.26 * u; o[LID] = 0.5 * u
				if u < 0.5: o[RX] = lerpf(-k.sh.x - 0.20, o[RX], u * 2.0); o[RY] = lerpf(k.hip + 0.10, o[RY], u * 2.0); o[RZ] = lerpf(0.06, o[RZ], u * 2.0)
			else:
				var a := bell(0.0, 0.7, 1.5, 1.9, t); o[LEAN] = -14.0 * a; o[BOW] = -10.0 * a; o[NOD] = -20.0 * a; o[JAW] = 44.0 * a; o[LID] = a; o[SQ] = -0.10 * a; o[LX] = lerpf(o[LX], k.sh.x + 0.34, a); o[LY] = lerpf(o[LY], k.top - 0.20, a); o[RX] = lerpf(o[RX], -0.16, a); o[RY] = lerpf(o[RY], k.hip + 0.92, a); o[RZ] = lerpf(o[RZ], 0.60, a); o[AP] = 24.0 * a; o[BP] = 24.0 * a
		"oona":                                                  # holds up the watch, taps it, looks at you, taps it again
			if n == 0:
				var u := bell(0.0, 0.2, 3.4, 3.7, t); var tap := pow(maxf(0.0, sin(t * 13.0)), 3.0) * bell(0.5, 0.6, 1.3, 1.4, t) + pow(maxf(0.0, sin(t * 13.0)), 3.0) * bell(2.2, 2.3, 3.0, 3.1, t); L(o, lerpf(o[LX], 0.18, u), lerpf(o[LY], k.hip + 0.34, u), lerpf(o[LZ], 0.52, u), 20); R(o, lerpf(-o[RX], 0.02, u), lerpf(o[RY], k.hip + 0.50, u), lerpf(o[RZ], 0.62 - 0.12 * tap, u), 0); o[PROP] = 2.0 * float(u > 0.3)
				o[NOD] = lerpf(o[NOD], 26.0, u) - 34.0 * bell(1.4, 1.5, 2.1, 2.2, t); o[LID] = 0.55 * bell(1.45, 1.55, 2.0, 2.1, t); o[BOW] = 6.0 * u; o[BP] = -20.0 * maxf(0.0, sin(t * 9.0)) * u
			else:                                                # the head goes left, right, left: a station full of latecomers
				var a := 52.0 * (s_(0.1, 0.16, t) - 2.0 * s_(0.8, 0.88, t) + 2.0 * s_(1.5, 1.58, t) - s_(2.3, 2.4, t)); o[LOOK] = a; o[TILT] = a * 0.12; o[SQ] -= 0.05 * bell(0.0, 0.2, 2.2, 2.4, t); o[JAW] = 12.0 * bell(1.55, 1.6, 1.7, 1.75, t)
		"pim":                                                   # smells something; or falls asleep standing, and was not asleep at all
			if n == 0:
				var u := bell(0.0, 0.3, 2.3, 2.7, t); o[NOD] = lerpf(o[NOD], -34.0, u) + 5.0 * sin(t * 24.0) * u * float(sin(t * 5.0) > 0.0); o[LOOK] = 46.0 * sin(t * 1.9) * u; o[AP] = 30.0 * u; o[BP] = 30.0 * u; o[JUMP] = 0.05 * u; o[LEAN] = 9.0 * u; o[LID] = 0.5 * u; L(o, 0.20, k.hip + 0.32, 0.44, 50); R(o, 0.20, k.hip + 0.32, 0.44, 50)
			else:
				var u := s_(0.2, 2.0, t) * (1.0 - s_(2.55, 2.62, t)); var up := bell(2.56, 2.64, 2.8, 3.2, t); o[ROLL] = 24.0 * u; o[SIDE] = 0.10 * u; o[TILT] = 16.0 * u; o[NOD] = 18.0 * u - 16.0 * up; o[LID] = s_(0.1, 0.9, t) * (1.0 - s_(2.55, 2.6, t)) - up; o[JAW] = 10.0 * (0.5 + 0.5 * sin(t * 4.0)) * u + 26.0 * up; o[JUMP] = 0.20 * up; o[SQ] = -0.16 * up; L(o, lerpf(0.10, 0.40, u), lerpf(k.hip + 0.16, k.hip - 0.10, u), 0.30); R(o, lerpf(0.10, 0.40, u), lerpf(k.hip + 0.16, k.hip - 0.10, u), 0.30)
		"tipple":                                                # tea is served: out of himself
			if n == 0:
				var u := bell(0.0, 0.25, 3.9, 4.3, t); var pour := bell(0.45, 0.7, 1.5, 1.75, t); var sip := bell(2.1, 2.4, 3.1, 3.4, t); R(o, lerpf(-o[RX], 0.04, u), lerpf(o[RY], k.hip + 0.22 + 0.36 * sip, u), lerpf(o[RZ], 0.90 - 0.06 * sip, u), 70.0); o[HANG] = 1.0 - u; o[LEAN] = 30.0 * pour - 20.0 * sip; o[BOW] = 16.0 * pour; o[PROP] = float(u > 0.3) + pour * 0.001; o[LID] = 0.6 * pour + 0.95 * sip; o[AHEAD] = -0.06 * pour; o[JUMP] = 0.05 * sip
			else:                                                # wipes a spot off the train
				var u := bell(0.0, 0.3, 2.4, 2.8, t); o[LEAN] = 26.0 * u; o[LX] = lerpf(o[LX], 0.10 + 0.22 * sin(t * 12.0), u); o[LY] = lerpf(o[LY], 0.62, u); o[LZ] = lerpf(o[LZ], 0.74, u); o[LID] = 0.3 * u; o[TILT] = 8.0 * sin(t * 3.0) * u
