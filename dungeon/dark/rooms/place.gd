extends RefCounted
## Where a room lies and what its mood is: of(spec) -> settings, the same on every machine. Three places (nave cistern archive), each with its ramp (dark/tex/ramp_<place>.png.bin), stone, light and one rare strong colour.
const NAMES := ["nave", "cistern", "archive"]
## which place stands at the 1st .. 9th room of a floor whose own place is 0: its own most of the time, the others in between
const ORDER := [0, 0, 1, 0, 2, 0, 1, 2, 0]
const MOODS := ["moon", "fire", "hole", "candle"]
const FIRE := Color(1.0, 0.47, 0.165); const CANDLE := Color(1.0, 0.58, 0.24)
const ALL := {
	"nave": {"ramp": "nave", "stone": Vector3(0.150, 0.160, 0.175), "mossy": 0.0, "soot": 0.10, "ember": 0.0, "wet": 0.05, "moon": Color(0.40, 0.62, 1.0) * 2.4, "ambient": Color(0.018, 0.030, 0.052), "own": Color(0.70, 0.86, 1.0) * 1.15, "fog": Color(0.008, 0.015, 0.027), "thick": 0.016, "fire": FIRE, "candle": CANDLE,
		"accent": Color(0.36, 0.60, 1.0), "abyss": Color(0.020, 0.045, 0.085), "dye": Vector3(0.40, 0.030, 0.036)},
	"cistern": {"ramp": "cistern", "stone": Vector3(0.105, 0.135, 0.115), "mossy": 0.13, "soot": 0.0, "ember": 0.0, "wet": 0.30, "moon": Color(0.46, 0.86, 0.66) * 1.9, "ambient": Color(0.015, 0.035, 0.028), "own": Color(0.74, 1.0, 0.88) * 1.15, "fog": Color(0.008, 0.021, 0.016), "thick": 0.024, "fire": Color(1.0, 0.52, 0.18), "candle": Color(1.0, 0.62, 0.26),
		"accent": Color(0.42, 1.0, 0.26), "abyss": Color(0.030, 0.090, 0.030), "dye": Vector3(0.075, 0.13, 0.07)},
	"archive": {"ramp": "archive", "stone": Vector3(0.190, 0.165, 0.145), "mossy": -0.5, "soot": 0.75, "ember": 0.55, "wet": -0.6, "moon": Color(1.0, 0.80, 0.60) * 1.5, "ambient": Color(0.040, 0.026, 0.019), "own": Color(1.0, 0.76, 0.56) * 1.2, "fog": Color(0.022, 0.014, 0.010), "thick": 0.022, "fire": Color(1.0, 0.38, 0.12), "candle": Color(1.0, 0.58, 0.24),
		"accent": Color(1.0, 0.26, 0.05), "abyss": Color(0.200, 0.045, 0.008), "dye": Vector3(0.10, 0.075, 0.055)}}

const Room := preload("res://world/room.gd")
## the large places have their own stone and light, wherever they lie
const LOOKS := {"nave": 0, "drains": 1, "books": 2}
static func of(spec: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new(); rng.seed = hash([spec.get("seed", 0), spec.shape, "place"]); var kind: String = spec.get("kind", "fight"); var at: int = spec.get("at", 1)
	var n: int = (int(spec.get("floor", 0)) + ORDER[posmod(at - 1, 9)]) % 3 if kind != "start" else 0
	if kind == "boss": n = int(spec.get("floor", 0)) % 3
	if kind == "forge": n = 2                                           # warm stone, black with soot, on every floor
	if spec.has("place"): n = maxi(0, NAMES.find(spec.place))          # tools
	var s: Dictionary = Room.shapes().get(spec.shape, {}); if s.get("big", false): n = LOOKS.get(s.look, 0)
	var p: Dictionary = ALL[NAMES[n]].duplicate(); p.name = NAMES[n]; p.n = n; p.kind = kind; p.seed = rng.randi()
	p.mood = spec.get("mood", MOODS[(at + int(spec.get("floor", 0)) + rng.randi_range(0, 1)) % 4] if kind in ["fight", "elite"] else {"start": "moon", "shrine": "hole", "merchant": "candle", "treasure": "candle", "boss": "hole", "forge": "candle"}.get(kind, "moon"))
	p.end = spec.get("end", "apse" if p.mood in ["candle", "hole"] else ["win0", "win1", "win2"][(at + n) % 3])
	p.dir = Vector3(rng.randf_range(-0.12, 0.12), -0.92, 0.32).normalized() if p.mood == "hole" else Vector3(rng.randf_range(-0.10, 0.14), -0.52, 0.86).normalized()
	p.moon *= {"moon": 1.0, "hole": 0.8, "fire": 0.45, "candle": 0.45}[p.mood]; p.ambient *= {"candle": 2.3, "hole": 1.4 if p.name == "archive" else 1.0}.get(p.mood, 1.0)
	if p.mood == "candle": p.own *= 1.2
	if kind == "forge": p.moon *= 0.2; p.ambient *= 0.42; p.own *= 0.75; p.ember = 0.08; p.wet = -0.3; p.fire = Color(1.0, 0.44, 0.13)
	p.sky = s.get("sky", "")
	if s.get("big", false):
		p.mood = "moon" if p.name != "archive" else "fire"; p.dir = Vector3(rng.randf_range(-0.10, 0.10), -0.52, 0.86).normalized(); p.moon = ALL[p.name].moon * (1.25 if p.name != "archive" else 0.7); p.ambient = ALL[p.name].ambient * 1.8; p.end = spec.get("end", "win0" if p.name == "nave" else "win1")
	if s.get("big", false): p.thick *= 0.4 if s.look == "drains" else 0.6
	if s.get("look", "") == "drains": p.wet = 0.55
	if p.sky == "moon": p.dir = Vector3(-0.29, -0.42, 0.86).normalized(); p.moon = Color(0.46, 0.66, 1.0) * 2.5; p.ambient = Color(0.030, 0.046, 0.076); p.fog = Color(0.014, 0.024, 0.042); p.thick = 0.012; p.mossy = 0.16; p.wet = -0.04; p.stone = Vector3(0.165, 0.172, 0.185)
	elif p.sky == "rain": p.dir = Vector3(0.30, -0.72, 0.62).normalized(); p.moon = Color(0.44, 0.60, 0.80) * 1.35; p.ambient = Color(0.040, 0.054, 0.068); p.fog = Color(0.018, 0.026, 0.034); p.thick = 0.020; p.mossy = 0.20; p.wet = 0.20; p.stone = Vector3(0.150, 0.160, 0.165)
	return p
