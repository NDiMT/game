extends "res://game/monster.gd"
## A late riser: somebody of this town, dead without a star, on the way down to it. No soldier and no malice: slow, barefoot, both hands out in front, and whoever stands in between gets what a bad dream would do to him.
##   "lunge" both hands reach for you, a stumble long        "chop" both fists from over the head: slow, and it hurts
## What the story says of a pack ("does") is done here: "climbs out" (lies in the earth till it is called: Gaffer Lunt), "help each other out" (the two on the path), "sit" (the pews). dark/hollow/riser.gd is the picture.
const FOLK := {"r": 0.36, "h": 1.75, "hp": 120.0, "speed": 2.2, "sight": 7.0, "purse": 3, "crowd": true, "near": 1.45, "moves": {
	"lunge": {"wind": 0.74, "reach": 1.35, "arc": 34.0, "dmg": 11.0, "dur": 0.24, "after": 0.9, "leap": 1.6},
	"chop": {"wind": 1.0, "reach": 1.55, "arc": 40.0, "dmg": 16.0, "dur": 0.16, "after": 1.25, "leap": 0.5}}}
const LUNT := {"body": 0, "face": 3, "mix": [5, 0.4], "age": 1.0, "hair": "", "haircol": 7, "beard": 3, "skin": 7, "tall": 0.97}
const LEAST := 14.0                                              # Gaffer Lunt never takes more than leaves you this
const CLIMB := 3.4                                              # s a first climb takes
const POLITE := [["climb", 0.0, 3.4], ["wait", 3.4, 4.2], ["bow", 4.2, 5.4], ["help", 5.4, 9.2], ["bow", 9.6, 10.8], ["go", 11.4, 99.0]]
var again := false                                              # it has fallen once already
var part := ""                                                 # "lunt" "polite" "sits" or ""
var up_t := -1.0                                                # polite: s since the two have begun
var _n := 0
var _bark_t := 0.0
func folk() -> Dictionary: return FOLK
func picture() -> Node3D: var n: Node3D = load("res://dark/hollow/riser.gd").new(); n.setup(id, 1.0); n.add_to_group("dark_bodies"); return n
func begins() -> void:
	_n = id; var d := str(entry.get("does", "")); part = "lunt" if d.begins_with("climbs out") else "polite" if d.begins_with("help each other") else "sits" if d.begins_with("sit") else ""
	k = k.duplicate(); k.speed *= 0.86 + fmod(id * 0.37, 0.3)
	if part == "lunt":
		k.speed = 1.25; k.moves = k.moves.duplicate(true); k.moves.lunge.wind = 1.25; k.moves.lunge.leap = 0.9; k.moves.chop.wind = 1.6; k.moves.lunge.after = 1.5; k.moves.chop.after = 1.7; if visual.has_method("named"): visual.named(LUNT, 0)
	if "habit" in visual: visual.habit = habit
	if part in ["lunt", "polite"] and not play.bare: _mouth = visual.mouth(id); play.view.add_child(_mouth); _mouth.position = p; _mouth.rotation.y = yaw; _mouth.visible = false
var _mouth: MeshInstance3D                                    # where he came out; it stays open
var _clods := 0.0
func _digs(dt: float) -> void:                                   # the turf gives, clods fly while he climbs
	if _mouth == null: return
	_mouth.visible = true; _mouth.scale = Vector3.ONE * move_toward(_mouth.scale.x if _clods > 0.0 else 0.35, 1.0, dt * 1.6); _clods += dt
	if fmod(_clods, 0.35) < dt and _clods < 2.6: play.fx.throw("clay", _mouth.position + Vector3.UP * 0.15, 5, Vector3.UP * 2.2, 1.6, 0.05, 1.2); play.fx.throw("dust", _mouth.position + Vector3.UP * 0.2, 1, Vector3.UP * 0.4, 0.5, 0.4, 1.2)
func share() -> float: return 0.85 if part == "lunt" else 1.0      # of the life of his kind: he is weak, not brittle, or nobody would see what the shield, the bow or the bell can do
func lies() -> bool: return part in ["lunt", "polite"] and up_t < 0.0 and not aware()      # in the earth yet: nothing to hit
func low() -> float: return super() - 3.0 * int(lies())
func middle() -> Vector3: return super() + Vector3.DOWN * 3.0 * int(lies())
func harm(n: String) -> float:
	var x := super(n); return minf(x * 0.5, maxf(0.0, play.me.life - LEAST)) if part == "lunt" else x
func wakes() -> String: return "rise" if lies() else "idle"
func rise_time() -> float: return CLIMB if part == "lunt" or up_t >= 0.0 else 1.6
func says(when: String, gap := 6.0) -> void:                     # one of the lines of story/barks.json, over its head
	if _bark_t > 0.0 or not play.has_method("bark"): return
	_bark_t = gap + randf() * 4.0; if play.bark("hollow", when, self) and visual.has_method("speaks"): visual.speaks(1.6)

# ------------------------------------------------------------------ nobody has disturbed it yet
func _unaware(dt: float) -> void:
	_bark_t -= dt
	if wake_in >= 0.0: super(dt); return
	match part:
		"lunt": pass                                                  # until it is called
		"polite": _politely(dt)
		"sits":
			if suspicious > 0.0: suspicious = maxf(0.0, suspicious - dt * 0.12)
			if suspicious >= 1.0: play.host.wake(self); return
			var h: Vector3 = play.me.p; var d := Vector2(h.x - p.x, h.z - p.z).length()
			if play.me.alive() and d < 0.75: play.host.wake(self)      # sat upon
			elif d < 5.0: says("idle", 14.0)
		_: super(dt)
func hears(q: Vector3, k_: float) -> void:
	if part in ["lunt", "polite"]: return
	if part == "sits": k_ *= 1.4
	super(q, k_)
func _politely(dt: float) -> void:                               # the first climbs out, bows, gives the other a hand; they thank each other and go down the hill
	var j := (id - 1) % Packs.EACH; var other: Node = play.monsters.get(id + (1 if j == 0 else -1)); var h: Vector3 = play.me.p; var d := Vector2(h.x - p.x, h.z - p.z).length()
	if up_t < 0.0:
		if d < 13.0 and not play.quiet() and play.tale.test(entry.get("if", "")): up_t = 0.0
		return
	up_t += dt
	if play.me.alive() and not play.quiet() and up_t > 3.4 + 3.8 * j and (d < 1.5 or d < 2.6 and up_t > 11.4 and absf(angle_difference(yaw, atan2(p.x - h.x, p.z - h.z))) < 0.6): says("see"); play.host.wake(self); return      # in the way
	if up_t < 11.4:
		if other != null: turn_to(other.p, dt, 3.0)
		if state != "sleep": enter("sleep")
		return
	if up_t > 14.0: says("idle", 16.0)
	var gate: Vector3 = play.place.at("gate")
	if not gate.is_finite() or Vector2(gate.x - p.x, gate.z - p.z).length() < 1.6: play.host.vanish(self); return      # down the hill, and nobody was hurt
	var q := gate + Vector3(0.7 * (j * 2 - 1), 0, 0)
	if up_t > 11.4 + j * 0.8: walk_to(q, 1.15, dt, true, "pace")
func manner() -> Array:                                          # what the picture shows while it is unaware: [state, k]
	if aware() or state == "pace": return []
	if part == "sits": return ["sit" if play.place.at(str(entry.get("at", "")) + "_1").is_finite() else "kneel", 1.0]      # no bench, then on their knees
	if lies(): return ["buried", 0.0]
	if part != "polite": return []
	var j := (id - 1) % Packs.EACH
	if j == 0: for s: Array in POLITE: if up_t >= s[1] and up_t < s[2]: var u: float = (up_t - s[1]) / (s[2] - s[1]); return ["rise", u] if s[0] == "climb" else [s[0], u] if s[0] in ["bow", "help"] else []
	if j == 1: return ["buried", 0.0] if up_t < 5.8 else ["rise", (up_t - 5.8) / 3.6] if up_t < 9.4 else ["bow", (up_t - 9.8) / 1.2] if up_t > 9.8 and up_t < 11.0 else []
	return []
func _show(dt: float) -> void:
	if "step_" in visual: visual.step_ = dt                        # the poses go by the time of the game, not by the clock on the wall: a slow phone sees every blow coming
	super(dt); visible = not lies()
	if visible and (state == "rise" or up_t >= 0.0): _digs(dt)
	if visual.has_method("looks"): visual.looks(play.me.eye() if aware() and play.me.alive() else Vector3.INF)

# ------------------------------------------------------------------ and now somebody is in between
func enter(s: String) -> void:
	var was := state; super(s)
	if s == "idle" and was == "rise" and part == "lunt": rest = 2.2      # he looks about first
func think(dt: float) -> void:
	_bark_t -= dt; var h: Dictionary = prey()
	if h.is_empty(): _idle(); return
	if t < 0.1 and _bark_t <= 0.0: says("see", 9.0)
	if not turn: wait_for(h, dt); return
	var far := Vector2(h.p.x - p.x, h.p.z - p.z).length(); turn_to(h.p, dt, 3.2)
	if may_strike() and absf(h.p.y - p.y) < 1.2 and play.solid.sees(middle(), h.p + Vector3.UP):
		var n := "chop" if far < 1.9 and _n % 3 == 0 else "lunge" if far < 3.1 and play.nav.clear(p, h.p, 0.3) else ""
		if n != "": _n += 1; yaw = atan2(p.x - h.p.x, p.z - h.p.z); begin(n); return
	if far > Table.near(k) + 0.25: walk_to(about(h, h.p), k.speed, dt)
	else: _idle()
func landed() -> void: rest = randf_range(1.2, 1.9) if part == "lunt" else randf_range(1.0, 1.9)
func died_here() -> void:
	if part in ["", "sits"] and not again and not play.me.hook("staydown") and burn <= 0.0 and ice <= 0.0 and level >= 3 and hash([id, play.spec.seed]) % 4 == 0: play.host.comes_back(self)
	says("won", 0.0)
