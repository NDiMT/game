extends RefCounted
## Where a room lies and what its mood is: of(spec) -> settings, the same on every machine. Three places (nave cistern archive), each with its ramp (dark/tex/ramp_<place>.png.bin), stone, light and one rare strong colour.
const NAMES := ["nave", "cistern", "archive"]
## which place stands at the 1st .. 9th room of a floor whose own place is 0: its own most of the time, the others in between
const ORDER := [0, 0, 1, 0, 2, 0, 1, 2, 0]
const MOODS := ["moon", "fire", "hole", "candle"]
const FIRE := Color(1.0, 0.47, 0.165); const CANDLE := Color(1.0, 0.58, 0.24)
const ALL := {
	"nave": {"ramp": "nave", "stone": Vector3(0.150, 0.160, 0.175), "mossy": 0.0, "soot": 0.10, "ember": 0.0, "wet": 0.05, "moon": Color(0.40, 0.62, 1.0) * 2.5, "ambient": Color(0.018, 0.030, 0.055), "own": Color(0.62, 0.80, 1.0) * 0.62, "fog": Color(0.006, 0.012, 0.023), "thick": 0.016, "fire": FIRE, "candle": CANDLE,
		"accent": Color(0.36, 0.60, 1.0), "abyss": Color(0.020, 0.045, 0.085), "dye": Vector3(0.40, 0.030, 0.036)},
	"cistern": {"ramp": "cistern", "stone": Vector3(0.105, 0.135, 0.115), "mossy": 0.13, "soot": 0.0, "ember": 0.0, "wet": 0.30, "moon": Color(0.34, 0.74, 0.76) * 2.1, "ambient": Color(0.013, 0.031, 0.037), "own": Color(0.62, 0.90, 0.92) * 0.60, "fog": Color(0.005, 0.014, 0.015), "thick": 0.018, "fire": Color(1.0, 0.52, 0.18), "candle": Color(1.0, 0.62, 0.26),
		"accent": Color(0.42, 1.0, 0.26), "abyss": Color(0.030, 0.090, 0.030), "dye": Vector3(0.075, 0.13, 0.07)},
	"archive": {"ramp": "archive", "stone": Vector3(0.190, 0.165, 0.145), "mossy": -0.5, "soot": 0.75, "ember": 0.55, "wet": -0.6, "moon": Color(0.56, 0.72, 1.0) * 2.0, "ambient": Color(0.018, 0.024, 0.042), "own": Color(0.78, 0.86, 1.0) * 0.56, "fog": Color(0.010, 0.010, 0.015), "thick": 0.018, "fire": Color(1.0, 0.38, 0.12), "candle": Color(1.0, 0.58, 0.24),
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
	p.end = spec.get("end", "apse" if p.mood == "hole" or p.mood == "candle" and (at + n) % 2 else ["win0", "win1", "win2"][(at + n) % 3])
	p.dir = Vector3(rng.randf_range(-0.12, 0.12), -0.92, 0.32).normalized() if p.mood == "hole" or p.end == "apse" else Vector3(rng.randf_range(-0.07, 0.07), -0.52, 0.86).normalized()
	p.moon *= {"moon": 1.0, "hole": 1.2, "fire": 0.9, "candle": 1.1 if p.end == "apse" else 0.85}[p.mood]
	if kind == "forge": p.moon *= 0.5; p.ember = 0.08; p.wet = -0.3; p.fire = Color(1.0, 0.44, 0.13)
	p.sky = s.get("sky", "")
	if s.get("big", false):
		p.mood = "moon" if p.name != "archive" else "fire"; p.dir = Vector3(rng.randf_range(-0.10, 0.10), -0.52, 0.86).normalized(); p.moon = ALL[p.name].moon * 1.25; p.ambient = ALL[p.name].ambient * {"drains": 1.8, "nave": 2.6}.get(s.look, 1.5); p.end = spec.get("end", "win0" if p.name == "nave" else "win1")
	if s.get("big", false): p.thick *= 0.4 if s.look == "drains" else 0.6
	if s.get("look", "") == "drains": p.wet = 0.55
	if p.sky == "moon": p.dir = Vector3(-0.29, -0.42, 0.86).normalized(); p.moon = Color(0.42, 0.63, 1.0) * 2.4; p.ambient = Color(0.030, 0.050, 0.090); p.fog = Color(0.009, 0.017, 0.032); p.thick = 0.012; p.mossy = 0.16; p.wet = -0.04; p.stone = Vector3(0.165, 0.172, 0.185)
	elif p.sky == "rain": p.dir = Vector3(0.30, -0.72, 0.62).normalized(); p.moon = Color(0.42, 0.60, 0.84) * 1.7; p.ambient = Color(0.036, 0.054, 0.077); p.fog = Color(0.011, 0.017, 0.024); p.thick = 0.020; p.mossy = 0.20; p.wet = 0.20; p.stone = Vector3(0.150, 0.160, 0.165)
	p.merge(s.get("air", {}), true)                                       # a hand-made place may set any of these itself (places/*.gd "air")
	return p
