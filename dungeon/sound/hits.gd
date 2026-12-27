extends "res://sound/forge.gd"
## Recipes: steps, cloth, steel, bone, wood, stone, magic, things and the place. make("hit", 2) -> the third variant of "hit". ALL[name] = how many variants.
## Rule of thumb from real ones: a blow is a click (2 ms), a body (under 300 Hz, 80 to 200 ms) and what breaks or rings after it (grains, uneven overtones); nothing is a pure tone.
var ALL := {
	"step_stone": 5, "step_water": 4, "step_wood": 4, "scuff": 3, "land": 2, "cloth": 3, "swing": 4, "swing_big": 2, "swing_small": 3,
	"hit": 5, "hit_big": 3, "clang": 4, "block": 4, "bash": 2, "crack": 3, "wet": 4, "whirl": 1, "catch": 2, "hurt": 3, "fall": 2, "skull": 2, "bite": 3, "grow": 1,
	"bow": 4, "bow_big": 2, "creak": 2, "strain": 2, "stuck": 3, "trap": 1, "rain": 1, "bolt": 4, "fire": 2, "boom": 2, "burn": 1, "frost": 1, "shatter": 2, "spark": 3, "censer": 3, "bell": 1, "circle": 1, "light": 1, "slam": 2,
	"coin": 3, "paper": 3, "urn": 3, "lid": 1, "door": 1, "door_shut": 1, "bars": 1, "spikes": 1, "torch": 1, "drip": 5, "far": 2, "draught": 1, "chain": 4, "toll": 1,
	"tail_steel": 1, "tail_thud": 1, "tail_boom": 1, "tail_voice": 1}

func make(what: String, v := 0) -> AudioStreamWAV:
	start(); rng.seed = hash(what) + v * 977
	if not raw.has("meat"): await ready_raw(); await ready_things(); rng.seed = hash(what) + v * 977
	_l = []; var w: AudioStreamWAV = await call("_" + what, v); stop(); return w

# ------------------------------------------------------------------ small parts
## Things that are struck again and again are made once, with as many overtones as the real ones have; every blow plays them at another speed.
func ready_things() -> void:
	for i in 46: var h := 330.0 * pow(29.0, (i + rng.randf()) / 46.0); strike(r(0.0, 0.002), h, 0.95 * pow(h / 700.0, -0.45) * r(0.5, 1.5), r(0.05, 0.22))
	air(0.0, "high", 3600, 0.4, 0.0003, 0.02); air(0.0, "mid", 1500, 0.2, 0.0003, 0.05); raw.iron = await bake(1.0, {"lp": 9000.0})              # a plate: a crowd of overtones, none fits another
	for k in [1.0, 1.72, 2.76, 3.31, 4.3, 5.4, 6.1, 6.9, 8.2, 8.93, 11.1, 13.3]: for d in [0.9965, 1.0035]: strike(r(0.0, 0.001), 560.0 * k * d * r(0.99, 1.01), 1.25 * pow(k, -0.3) * r(0.8, 1.2), r(0.12, 0.25) * pow(k, 0.12) * (0.5 if k < 2.0 else 1.0))
	for i in 18: var h := r(1900.0, 9000.0); strike(0.0, h, r(0.05, 0.3), r(0.05, 0.16))
	air(0.0, "high", 4200, 0.45, 0.0002, 0.012); raw.blade = await bake(1.2, {"lp": 9500.0})                                                  # a bar that rings; every overtone is double and beats
	for i in 18: var h := 150.0 * pow(28.0, (i + rng.randf() * 0.9) / 18.0); strike(r(0.0, 0.0015), h, 0.17 * pow(h / 200.0, -0.72) * r(0.7, 1.3), r(0.2, 0.7) * pow(h / 200.0, -0.12))
	air(0.0, "mid", 1300, 0.55, 0.0003, 0.012); air(0.0, "mid", 520, 0.5, 0.0005, 0.05); raw.wood = await bake(0.24, {"lp": 8000.0})
	for i in 11: var h := 480.0 * pow(12.0, (i + rng.randf()) / 11.0); strike(r(0.0, 0.0012), h, r(0.012, 0.045) * pow(h / 900.0, -0.3), r(0.2, 0.7))
	air(0.0, "mid", 2100, 0.6, 0.0002, 0.008); raw.bone = await bake(0.07, {"lp": 9000.0})
	for i in 9: var h := 700.0 * pow(9.0, (i + rng.randf()) / 9.0); strike(r(0.0, 0.0008), h, r(0.005, 0.016), r(0.2, 0.6))
	air(0.0, "mid", 1900, 0.9, 0.0002, 0.012); air(0.0, "high", 3300, 0.4, 0.0002, 0.006); raw.stone = await bake(0.05, {"lp": 9000.0})
	for i in 9: var h := 1500.0 * pow(5.6, (i + rng.randf()) / 9.0); strike(0.0, h, r(0.03, 0.12), r(0.15, 0.6))
	air(0.0, "high", 4500, 0.3, 0.0002, 0.006); raw.link = await bake(0.12, {"lp": 9500.0})
	for k in 3:                                                      # wet: skin and meat let go of each other in small jerks
		var e := [[0.0, 0.2]]; var u := 0.0
		while u < 0.47: u += r(0.004, 0.022); e.append([u, pow(rng.randf(), 1.6)])
		e.append([0.52, 0.2]); air(0.0, ["low", "mid", "mid"][k], [420, 900, 1900][k], [0.9, 0.7, 0.34][k], 0, 0, {"env": e, "bend": [[0.0, 0.8], [0.2, 1.25], [0.35, 0.8], [0.52, 1.1]]})
	raw.meat = await bake(0.5, {"loop": true})
	var l := []
	for k in 24: l.append(pow(k + 1.0, -1.0) * (1.0 if (k + 1) % 5 else 0.2))
	raw.string = turn(l)

func grains(t0: float, t1: float, n: int, lo: float, hi: float, g: float, ring := 0.012, kind := "stone") -> void:      # crumbs, splinters, grit: more at first, fewer later
	for i in n:
		var t := t0 + (t1 - t0) * pow(rng.randf(), 1.7); var h := exp(r(log(lo), log(hi))); var l := g * r(0.25, 1.0) * (1.0 - 0.6 * (t - t0) / maxf(t1 - t0, 0.01))
		if raw.has(kind) and not HZ.has(kind): lay(t, raw[kind], h / 2000.0, l)
		else: air(t, kind, h, l * 0.5, 0.0003, ring * r(0.6, 1.7))
func thud(t: float, hz: float, g: float, ring := 0.14) -> void:       # a heavy thing meets a heavy thing: the pitch sinks; half of it sits an octave and more higher, or a phone gives nothing of it
	lay(t, raw.sine, hz * 256.0 / R, g * 0.72, {"a": 0.002, "d": ring, "bend": [[0.0, 1.7], [0.018, 1.2], [0.07, 1.0], [ring, 0.88]]}); lay(t, raw.sine, hz * 2.63 * 256.0 / R, g * 0.4, {"a": 0.001, "d": ring * 0.55, "bend": [[0.0, 1.5], [0.02, 1.1], [ring, 0.9]]})
	air(t, "low", hz * 2.2, g * 0.45, 0.001, ring * 0.7); air(t, "mid", hz * 5.5, g * 0.4, 0.0008, ring * 0.35)
func plate(t: float, hz: float, g: float, ring: float, dull := 0.0) -> void: lay(t, raw.iron, hz / 640.0, g * 2.0, {"d": ring * 1.5, "from": 0.0 if dull < 0.2 else 0.004})
func blade(t: float, hz: float, g: float, ring: float) -> void: lay(t, raw.blade, hz / 560.0, g * 2.0, {"d": ring * 1.5})
func plank(t: float, hz: float, g: float, ring := 0.16) -> void: lay(t, raw.wood, hz / 150.0, g, {"d": ring * 1.6}); strike(t, hz, ring, g * 0.3)
func bone(t: float, hz: float, g: float) -> void: lay(t, raw.bone, hz / 1000.0, g)
func links(t: float, secs: float, n: int, g: float, hz := 2600.0) -> void:      # a chain: small iron on small iron
	for i in n: var u := t + secs * (i + rng.randf()) / n; lay(u, raw.link, hz / 2600.0 * r(0.65, 1.5), g * r(0.25, 1.0)); lay(u + r(0.002, 0.012), raw.link, hz / 2600.0 * r(0.8, 1.7), g * r(0.1, 0.5))
func whoosh(t: float, secs: float, lo: float, hi: float, g: float) -> void:
	var m := secs * r(0.42, 0.55); var e := [[0.0, 0.0], [m * 0.6, 0.35], [m, 1.0], [m + (secs - m) * 0.35, 0.4], [secs, 0.0]]; var b := [[0.0, lo / hi], [m, 1.0], [secs, lo / hi * 0.8]]
	air(t, "thin", hi, g * 0.5, 0, 0, {"env": e, "bend": b}); air(t, "mid", hi * 1.1, g * 0.8, 0, 0, {"env": e, "bend": b}); air(t, "mid", hi * 2.6, g * 0.3, 0, 0, {"env": e, "bend": b}); air(t, "low", hi * 0.4, g * 0.3, 0, 0, {"env": e, "bend": b})
func drop(t: float, hz: float, g: float, ring := 0.05) -> void:       # a bubble closes: a tone that climbs
	lay(t, raw.sine, hz * 256.0 / R, g, {"a": 0.0015, "d": ring, "bend": [[0.0, 0.8], [ring * 0.5, 1.05], [ring, 1.3]]})
func squelch(t: float, g: float, n := 7, secs := 0.12) -> void:
	lay(t, raw.meat, r(0.75, 1.2), g, {"a": 0.003, "h": secs * 0.35, "d": secs * 0.9, "from": rng.randf() * 0.4}); lay(t + 0.004, raw.meat, r(1.5, 2.1), g * 0.5, {"a": 0.008, "h": secs * 0.3, "d": secs * 0.7, "from": rng.randf() * 0.4})
	for i in n / 4: drop(t + r(0.01, secs), r(190, 420), g * r(0.06, 0.16), r(0.015, 0.03))

# ------------------------------------------------------------------ feet and cloth
func _step_stone(_v: int) -> AudioStreamWAV:
	var toe := r(0.055, 0.08); thud(0.0, r(100, 128), 0.5, 0.07); lay(0.0, raw.stone, r(0.4, 0.55), 0.6); bone(0.0015, r(700, 900), 0.22); air(0.0, "mid", r(750, 1050), 0.2, 0.001, 0.03)
	lay(toe, raw.stone, r(0.5, 0.75), 0.36); air(toe, "mid", r(900, 1400), 0.09, 0.002, 0.045); grains(0.008, 0.2, 17, 1300, 4200, 0.17); air(toe, "mid", 2600, 0.03, 0.02, 0.1)
	return await bake(0.26, {"lp": 7500.0})
func _step_water(_v: int) -> AudioStreamWAV:
	thud(0.0, r(95, 115), 0.4, 0.07); air(0.0, "mid", r(700, 900), 0.36, 0.005, 0.09); air(0.012, "mid", r(1900, 2500), 0.26, 0.018, 0.17); air(0.04, "high", 3300, 0.1, 0.03, 0.24); lay(0.02, raw.meat, r(1.9, 2.6), 0.24, {"a": 0.02, "h": 0.08, "d": 0.24, "from": rng.randf() * 0.4})
	for i in 8: drop(0.04 + 0.32 * pow(rng.randf(), 1.3), r(500, 1500), r(0.02, 0.07), r(0.012, 0.03))
	return await bake(0.44, {"lp": 7000.0})
func _step_wood(_v: int) -> AudioStreamWAV:
	plank(0.0, r(160, 200), 1.0, 0.13); thud(0.0, r(88, 100), 0.25, 0.1); bone(0.001, r(620, 800), 0.34); lay(0.0, raw.stone, 0.6, 0.2); plank(r(0.055, 0.075), r(185, 220), 0.34, 0.09); grains(0.01, 0.14, 7, 1200, 3000, 0.1)
	if _v == 3: _groan(0.08, 0.22, r(260, 330), 0.12)
	return await bake(0.32, {"lp": 6000.0})
func _groan(t: float, secs: float, hz: float, g: float) -> void:     # wood or rope under load: it slips in small jerks
	var u := 0.0; var gap := 1.0 / hz * 7.0
	while u < secs: var k := sin(PI * u / secs); strike(t + u, hz * r(0.97, 1.03) * (1.0 + 0.5 * u / secs), 0.03, g * k * r(0.5, 1.0)); strike(t + u, hz * 2.7 * r(0.95, 1.05), 0.018, g * k * 0.7); u += gap * r(0.6, 1.5)
func _scuff(_v: int) -> AudioStreamWAV:
	air(0.0, "mid", r(1000, 1500), 0.5, 0.05, 0.16); grains(0.0, 0.2, 14, 1300, 4000, 0.3, 0.012); return await bake(0.26, {"lp": 6000.0})
func _land(_v: int) -> AudioStreamWAV:
	thud(0.0, r(62, 74), 1.0, 0.2); air(0.0, "mid", 700, 0.7, 0.001, 0.05); plate(0.012, r(620, 760), 0.09, 0.12, 0.3); links(0.02, 0.16, 6, 0.09); grains(0.02, 0.3, 16, 1200, 4000, 0.16); air(0.03, "mid", 1000, 0.2, 0.03, 0.2); return await bake(0.46, {"lp": 6000.0})
func _cloth(_v: int) -> AudioStreamWAV:
	var e := [[0.0, 0.0]]; var n := 9
	for i in n: e.append([(i + 1) * 0.036, sin(PI * (i + 1.0) / (n + 1.0)) * r(0.35, 1.0)])
	e.append([0.42, 0.0]); air(0.0, "mid", r(650, 850), 0.8, 0, 0, {"env": e}); air(0.0, "mid", r(1700, 2300), 0.22, 0, 0, {"env": e}); air(0.0, "low", 350, 0.7, 0.05, 0.25); links(0.05, 0.2, 3, 0.09, 2000)
	return await bake(0.44, {"lp": 6000.0, "hp": 170.0})

# ------------------------------------------------------------------ blades
func _swing(_v: int) -> AudioStreamWAV: whoosh(0.0, r(0.23, 0.29), 260, r(760, 980), 1.0); return await bake(0.31, {"lp": 5500.0, "hp": 170.0})
func _swing_small(_v: int) -> AudioStreamWAV: whoosh(0.0, r(0.15, 0.19), 500, r(1300, 1700), 1.0); return await bake(0.21, {"lp": 7000.0, "hp": 260.0})
func _swing_big(_v: int) -> AudioStreamWAV: whoosh(0.0, 0.44, 130, r(400, 480), 1.0); whoosh(0.05, 0.36, 90, 240, 0.8); air(0.02, "mid", 1300, 0.12, 0.12, 0.2); return await bake(0.48, {"lp": 4500.0, "hp": 80.0})
func _hit(_v: int) -> AudioStreamWAV:                             # steel in old meat and bone
	thud(0.0, r(105, 135), 0.85, 0.12); air(0.0, "mid", r(1500, 2100), 0.4, 0.0004, 0.014); air(0.002, "mid", r(620, 800), 0.4, 0.002, 0.055); squelch(0.008, 0.6, 6, 0.12)
	for i in 6: var t := 0.0 if i == 0 else 0.003 + 0.055 * pow(rng.randf(), 1.4); bone(t, r(650, 1350), r(0.2, 0.5) * (1.3 if i == 0 else 1.0))
	blade(0.0, r(700, 900), 0.085, 0.13); return await bake(0.3, {"lp": 8000.0, "drive": 0.8})
func _hit_big(_v: int) -> AudioStreamWAV:
	thud(0.0, r(66, 78), 1.2, 0.24); thud(0.004, r(125, 150), 0.7, 0.12); air(0.0, "mid", 1700, 0.45, 0.0004, 0.018); air(0.0, "mid", 560, 0.45, 0.002, 0.1); squelch(0.012, 0.8, 10, 0.22)
	for i in 13: var t := 0.0 if i < 2 else 0.004 + 0.14 * pow(rng.randf(), 1.5); bone(t, r(420, 1200), r(0.2, 0.6) * (1.2 if i < 2 else 1.0))
	blade(0.0, r(520, 640), 0.11, 0.24); return await bake(0.5, {"lp": 8000.0, "drive": 1.2})
func _crack(_v: int) -> AudioStreamWAV:                           # dry bone gives way
	for i in 11: var t := 0.0 if i == 0 else 0.075 * pow(rng.randf(), 1.3); var g := 1.0 if i == 0 else r(0.2, 0.6); bone(t, r(600, 1500), g); lay(t, raw.wood, r(3.0, 4.5), g * 0.4)
	return await bake(0.2, {"lp": 9000.0, "drive": 0.6})
func _wet(_v: int) -> AudioStreamWAV: squelch(0.0, 0.9, 8, 0.2); thud(0.0, 96, 0.35, 0.09); bone(0.004, 520, 0.15); return await bake(0.36, {"lp": 6000.0})
func _clang(_v: int) -> AudioStreamWAV:                           # steel on iron or stone: it does not go in
	air(0.0, "mid", 1500, 0.3, 0.0004, 0.02); thud(0.0, r(150, 185), 0.5, 0.08); blade(0.0, r(500, 640), 0.4, r(0.6, 0.8)); plate(0.0, r(560, 760), 0.3, r(0.35, 0.5)); lay(0.0, raw.stone, r(0.8, 1.1), 0.5); grains(0.005, 0.1, 7, 2300, 4600, 0.18)
	return await bake(0.75, {"lp": 9500.0, "drive": 0.6})
func _block(_v: int) -> AudioStreamWAV:                           # a shield of planks, rim and boss of iron, on an arm of bone; it bounces once
	var again := r(0.032, 0.055)
	for i in 2:
		var t: float = [0.0, again][i]; var g: float = [1.0, 0.34][i]
		thud(t, r(118, 136), 0.62 * g, 0.13); plank(t, r(185, 225), 1.1 * g, 0.18); plate(t, r(430, 520), 0.5 * g, r(0.36, 0.5)); blade(t, r(620, 760), 0.2 * g, 0.5); lay(t, raw.stone, 0.6, 0.6 * g)
	links(0.05, 0.2, 5, 0.09, 2300); return await bake(0.66, {"lp": 9000.0, "drive": 1.0})
func _bash(_v: int) -> AudioStreamWAV: whoosh(0.0, 0.16, 150, 420, 0.7); thud(0.07, 74, 1.2, 0.24); plank(0.07, 142, 0.9, 0.2); air(0.07, "mid", 900, 0.7, 0.0006, 0.04); plate(0.071, 360, 0.22, 0.42, 0.1); return await bake(0.6, {"lp": 5500.0, "drive": 0.9})
func _whirl(_v: int) -> AudioStreamWAV:                           # the shield in the air, turning
	for i in 6: whoosh(i * 0.1, 0.13, 220, 520 - i * 15, 0.9)
	plate(0.0, 700, 0.05, 0.6); return await bake(0.72, {"lp": 5000.0, "hp": 150.0})
func _catch(_v: int) -> AudioStreamWAV: thud(0.0, 125, 0.7, 0.09); plank(0.0, 210, 0.5, 0.1); plate(0.001, 520, 0.12, 0.22, 0.15); links(0.02, 0.1, 3, 0.07); return await bake(0.32, {"lp": 6000.0})
func _hurt(_v: int) -> AudioStreamWAV:                            # it goes through one's own ribs: close, dull, then one's own armour
	thud(0.0, r(74, 88), 1.2, 0.2); air(0.0, "mid", 560, 0.7, 0.001, 0.06); plank(0.0, 175, 0.4, 0.08)
	for i in 8: bone(0.002 + 0.1 * pow(rng.randf(), 1.3), r(420, 820), r(0.2, 0.5))
	links(0.03, 0.22, 8, 0.12, 1900); squelch(0.01, 0.5, 4, 0.12); return await bake(0.44, {"lp": 6500.0, "drive": 1.2})
func _fall(_v: int) -> AudioStreamWAV:                            # a body of bones and iron comes down piece by piece
	var t := 0.0
	for i in 15:
		var g := 1.0 - i * 0.052; var h := r(420, 1150); strike(t, h, r(0.025, 0.06), 0.5 * g); strike(t, h * r(1.6, 1.9), 0.025, 0.3 * g); air(t, "mid", r(900, 2100), 0.35 * g, 0.0004, 0.014)
		if i % 3 == 0: thud(t, r(85, 140), 0.8 * g, 0.13)
		if i in [2, 5, 9]: plate(t, r(430, 820), 0.17 * g, 0.36, 0.15)
		t += r(0.025, 0.075) * (1.0 + i * 0.09)
	air(0.1, "mid", 800, 0.18, 0.2, 0.7); links(0.2, 0.7, 9, 0.08); return await bake(1.55, {"lp": 6500.0, "drive": 0.4})
func _skull(_v: int) -> AudioStreamWAV:                           # it hops and rolls
	var t := 0.0; var gap := 0.24
	for i in 9: var g := pow(0.72, i); strike(t, r(610, 680), 0.05, 0.8 * g); strike(t, r(1180, 1320), 0.035, 0.5 * g); strike(t, r(2100, 2500), 0.015, 0.25 * g); air(t, "mid", 1500, 0.4 * g, 0.0004, 0.01); t += gap; gap = maxf(gap * 0.7, 0.03)
	grains(0.5, 1.1, 22, 700, 1700, 0.09, 0.014); return await bake(1.2, {"lp": 6000.0})
func _bite(_v: int) -> AudioStreamWAV:
	for t: float in [0.0, 0.014]: strike(t, r(1500, 1900), 0.018, 0.8); strike(t, r(2700, 3300), 0.01, 0.4); strike(t, r(560, 700), 0.03, 0.6); air(t, "mid", 2000, 0.6, 0.0003, 0.008)
	grains(0.02, 0.09, 5, 1200, 2600, 0.3); return await bake(0.16)
func _grow(_v: int) -> AudioStreamWAV:                            # the fall, the other way round: faster and faster, then it stands
	for i in 26: var u := 1.0 - pow(1.0 - i / 26.0, 1.9); var t := u * 1.15; var h := r(420, 1300); var g := 0.2 + 0.8 * u; strike(t, h, 0.035, 0.42 * g); strike(t, h * 1.75, 0.02, 0.25 * g); air(t, "mid", r(1000, 2200), 0.25 * g, 0.0004, 0.012)
	air(0.0, "low", 300, 0.5, 1.1, 0.25); air(0.0, "thin", 620, 0.2, 1.1, 0.3, {"bend": [[0.0, 0.5], [1.15, 1.2], [1.6, 0.9]]}); thud(1.2, 70, 1.2, 0.3); plate(1.2, 480, 0.14, 0.5, 0.15); return await bake(1.8, {"lp": 6000.0, "drive": 0.4})

# ------------------------------------------------------------------ what flies
func _bow(_v: int) -> AudioStreamWAV:                             # the string slaps, the limbs knock, the arrow leaves
	var h := r(145, 175); lay(0.0, raw.string, h * 256.0 / R, 0.5, {"d": 0.13, "bend": [[0.0, 1.06], [0.03, 1.0]]}); lay(0.0, raw.string, h * 2.02 * 256.0 / R, 0.25, {"d": 0.07}); plank(0.0, r(250, 300), 0.8, 0.09); bone(0.0, 1100, 0.4); air(0.0, "mid", 1700, 0.25, 0.0004, 0.02)
	air(0.008, "thin", 2300, 0.35, 0.012, 0.16, {"bend": [[0.0, 1.3], [0.17, 0.6]]}); air(0.008, "mid", 3000, 0.12, 0.012, 0.14); return await bake(0.3, {"lp": 8000.0, "hp": 90.0})
func _bow_big(_v: int) -> AudioStreamWAV:
	var h := r(98, 112); thud(0.0, 88, 0.5, 0.12); lay(0.0, raw.string, h * 256.0 / R, 0.7, {"d": 0.24, "bend": [[0.0, 1.07], [0.04, 1.0]]}); lay(0.0, raw.string, h * 2.02 * 256.0 / R, 0.35, {"d": 0.12}); plank(0.0, 190, 1.0, 0.13); bone(0.0, 900, 0.5); air(0.0, "mid", 1500, 0.35, 0.0004, 0.026)
	air(0.006, "thin", 1700, 0.6, 0.01, 0.27, {"bend": [[0.0, 1.5], [0.28, 0.5]]}); air(0.006, "mid", 2600, 0.2, 0.01, 0.2); return await bake(0.42, {"lp": 8000.0, "drive": 0.6, "hp": 60.0})
func _creak(_v: int) -> AudioStreamWAV: _groan(0.0, 0.5, r(230, 280), 0.7); air(0.0, "mid", 1300, 0.05, 0.3, 0.2); return await bake(0.55, {"lp": 4500.0, "hp": 180.0})
func _strain(_v: int) -> AudioStreamWAV:                          # a bow that is pulled: the wood gives, more and more, and its slips come quicker and higher
	var u := 0.0
	while u < 0.6: var k := u / 0.6; var hz := lerpf(170.0, 290.0, k) * r(0.97, 1.03); var g := (0.16 + 0.84 * k) * r(0.55, 1.0); strike(u, hz, 0.034, 0.8 * g); strike(u, hz * 2.7 * r(0.95, 1.05), 0.018, 0.55 * g); strike(u, hz * 5.3, 0.008, 0.25 * g * k); u += lerpf(0.040, 0.017, k) * r(0.7, 1.4)
	lay(0.0, raw.string, 0.9, 0.05, {"a": 0.5, "d": 0.2}); air(0.0, "mid", 1500, 0.07, 0.5, 0.1); return await bake(0.64, {"lp": 5000.0, "hp": 140.0})
func _stuck(_v: int) -> AudioStreamWAV:                           # an arrow in wood or between stones, shivering
	plank(0.0, r(260, 330), 1.0, 0.1); bone(0.0, r(900, 1200), 0.5); lay(0.0, raw.stone, 0.8, 0.3); lay(0.002, raw.string, r(85, 110) * 256.0 / R, 0.16, {"d": 0.17}); grains(0.004, 0.1, 7, 1500, 4000, 0.25); return await bake(0.26, {"lp": 8000.0, "hp": 90.0})
func _trap(_v: int) -> AudioStreamWAV: links(0.0, 0.05, 4, 0.3); plate(0.05, 620, 0.5, 0.35, 0.05); air(0.05, "mid", 1900, 0.8, 0.0003, 0.014); thud(0.05, 125, 0.7, 0.09); _groan(0.08, 0.16, 420, 0.12); return await bake(0.5, {"drive": 0.5})
func _rain(_v: int) -> AudioStreamWAV:                            # arrows come down for two seconds
	for i in 30: var t := 0.12 + 1.75 * i / 30.0 + r(0.0, 0.05); air(maxf(0.0, t - 0.1), "thin", 1900, 0.16, 0.08, 0.05, {"bend": [[0.0, 1.5], [0.13, 0.8]]}); strike(t, r(230, 420), 0.05, r(0.2, 0.5)); air(t, "mid", r(1400, 2500), r(0.2, 0.5), 0.0003, 0.013)
	return await bake(2.05, {"lp": 6000.0})
func _bolt(_v: int) -> AudioStreamWAV:                            # not a toy: air that is torn, a dull knock and a cold rest
	var h := r(250, 330); thud(0.0, r(105, 130), 0.8, 0.09); air(0.0, "mid", r(900, 1200), 0.9, 0.003, 0.16, {"bend": [[0.0, 1.35], [0.06, 1.0], [0.2, 0.6]]}); air(0.01, "low", 420, 0.6, 0.01, 0.2); air(0.0, "high", 3000, 0.12, 0.001, 0.05)
	lay(0.0, raw.wood, r(1.0, 1.5), 0.3); grains(0.02, 0.24, 9, 1200, 3600, 0.3, 0.005); strike(0.004, h, 0.2, 0.1); strike(0.004, h * 2.13, 0.14, 0.07); return await bake(0.32, {"lp": 5200.0, "drive": 0.5})
func _flames(t: float, secs: float, g: float) -> void:
	var e := [[0.0, 0.0]]; var u := 0.0
	while u < secs - 0.08: u += r(0.03, 0.08); e.append([u, r(0.4, 1.0) * minf(1.0, u * 8.0) * (1.0 - u / secs)])
	e.append([secs, 0.0]); air(t, "low", 300, g, 0, 0, {"env": e}); air(t, "mid", 900, g * 0.4, 0, 0, {"env": e}); grains(t, t + secs, int(secs * 26), 1500, 5000, g * 0.25, 0.006)
func _fire(_v: int) -> AudioStreamWAV: thud(0.0, 64, 0.8, 0.2); whoosh(0.0, 0.4, 160, 520, 0.9); _flames(0.05, 0.75, 0.9); return await bake(0.85, {"lp": 5000.0, "drive": 0.8})
func _boom(_v: int) -> AudioStreamWAV:
	air(0.0, "all", 1000, 0.7, 0.0004, 0.03); lay(0.0, raw.sine, 44 * 256.0 / R, 1.5, {"a": 0.004, "h": 0.05, "d": 0.75, "bend": [[0.0, 2.6], [0.05, 1.5], [0.2, 1.0], [0.8, 0.7]]}); air(0.0, "low", 330, 1.6, 0.002, 0.85, {"bend": [[0.0, 3.0], [0.1, 1.2], [0.8, 0.35]]}); air(0.0, "mid", 700, 0.8, 0.002, 0.3)
	_flames(0.1, 1.2, 0.45); grains(0.08, 1.1, 40, 700, 3800, 0.3, 0.016); return await bake(1.5, {"lp": 6000.0, "drive": 2.2})
func _burn(_v: int) -> AudioStreamWAV: _flames(0.0, 0.6, 0.8); return await bake(0.62, {"lp": 5500.0})
func _frost(_v: int) -> AudioStreamWAV:                           # cold runs over the floor and cracks
	thud(0.0, 72, 1.0, 0.22); air(0.0, "mid", 1500, 0.7, 0.02, 0.5, {"bend": [[0.0, 0.5], [0.12, 1.5], [0.55, 0.8]]})
	for i in 34: var t := 0.03 + 0.75 * pow(rng.randf(), 1.4); strike(t, r(1300, 3900), r(0.02, 0.09), r(0.05, 0.2)); air(t, "thin", r(2200, 4800), r(0.1, 0.35), 0.0003, 0.007)
	for h in [523.0, 784.0, 1245.0]: strike(0.02, h * r(0.99, 1.01), 0.9, 0.07)
	return await bake(1.1, {"lp": 6500.0, "drive": 0.3})
func _shatter(_v: int) -> AudioStreamWAV:
	thud(0.0, 95, 0.9, 0.12); air(0.0, "high", 3400, 0.7, 0.0003, 0.04)
	for i in 38: var t := 0.45 * pow(rng.randf(), 2.0); strike(t, r(1400, 4600), r(0.02, 0.11), r(0.08, 0.3) * (1.0 - t)); air(t, "thin", r(2000, 5000), r(0.1, 0.3), 0.0003, 0.008)
	return await bake(0.75, {"lp": 7000.0})
func _spark(_v: int) -> AudioStreamWAV:
	var t := 0.0
	while t < 0.2: air(t, "high", r(2200, 4200), r(0.3, 1.0), 0.0002, r(0.004, 0.014)); lay(t, raw.stone, r(0.3, 1.2), r(0.2, 0.6)); t += r(0.004, 0.02)
	return await bake(0.26, {"lp": 8000.0, "drive": 1.0, "hp": 260.0})

# ------------------------------------------------------------------ the cleric
func bronze(t: float, hz: float, g: float, ring: float) -> void:       # a small bell: hum, prime, a minor third, fifth, octave, and what jars
	for i in 8: strike(t, hz * [0.5, 1.0, 1.19, 1.5, 2.0, 2.67, 4.02, 5.4][i] * r(0.998, 1.002), ring * [1.0, 0.8, 0.65, 0.45, 0.5, 0.3, 0.18, 0.1][i], g * [0.5, 0.7, 0.5, 0.25, 0.7, 0.35, 0.25, 0.15][i])
func _censer(_v: int) -> AudioStreamWAV: links(0.0, 0.16, 6, 0.3, 2100); whoosh(0.03, 0.3, 200, 560, 0.8); bronze(0.13, r(560, 610), 0.14, 0.7); return await bake(0.65, {"lp": 6000.0})
func _bell(_v: int) -> AudioStreamWAV: bronze(0.0, 392, 0.5, 2.4); air(0.0, "mid", 1500, 0.3, 0.0004, 0.014); return await bake(1.9, {"lp": 5500.0})
func _circle(_v: int) -> AudioStreamWAV:                          # breath of many, low, that opens; warm
	var t := turn([1, 0.6, 0.35, 0.2, 0.1, 0.06])
	for h in [146.8, 220.0, 293.7, 349.2]: for d in [0.996, 1.004]: lay(r(0.0, 0.06), t, h * d * 256.0 / R, 0.16, {"a": 0.5, "h": 0.3, "d": 2.2, "from": 0.0})
	air(0.0, "thin", 880, 0.1, 0.6, 1.6); bronze(0.05, 293.7, 0.16, 1.8); return await bake(2.2, {"lp": 3200.0})
func _light(_v: int) -> AudioStreamWAV: thud(0.0, 80, 0.8, 0.18); air(0.0, "high", 3200, 0.35, 0.001, 0.09); bronze(0.0, 523, 0.4, 1.6); bronze(0.012, 784, 0.25, 1.2); air(0.0, "mid", 1200, 0.5, 0.003, 0.3, {"bend": [[0.0, 2.0], [0.3, 0.5]]}); return await bake(1.4, {"lp": 6000.0, "drive": 0.3})

# ------------------------------------------------------------------ stone, wood, iron, gold
func _slam(_v: int) -> AudioStreamWAV:
	thud(0.0, 47, 1.7, 0.5); thud(0.0, r(84, 96), 1.0, 0.2); air(0.0, "mid", 750, 1.8, 0.0006, 0.09); air(0.0, "mid", 1300, 0.7, 0.0006, 0.05); air(0.0, "low", 480, 1.0, 0.002, 0.3)
	for i in 9: var t := 0.0 if i < 2 else 0.22 * pow(rng.randf(), 1.4); lay(t, raw.stone, r(0.12, 0.4), r(0.5, 1.0)); lay(t, raw.wood, r(1.2, 2.4), r(0.2, 0.5))
	grains(0.03, 0.95, 60, 500, 3000, 0.42); return await bake(1.05, {"lp": 7000.0, "drive": 1.6})
func _coin(_v: int) -> AudioStreamWAV:
	for i in 4: var t := i * r(0.045, 0.075); var h := r(2300, 3000); var g := pow(0.7, i); strike(t, h, 0.16, 0.16 * g); strike(t, h * 1.63, 0.14, 0.2 * g); strike(t, h * 2.41, 0.07, 0.16 * g); lay(t, raw.link, r(1.1, 1.5), 0.8 * g)
	air(0.0, "mid", 900, 0.15, 0.03, 0.12); return await bake(0.45, {"lp": 6000.0})
func _paper(_v: int) -> AudioStreamWAV:
	var e := [[0.0, 0.0]]
	for i in 8: e.append([0.02 + i * 0.024, r(0.2, 1.0)])
	e.append([0.24, 0.0]); air(0.0, "mid", 1900, 0.6, 0, 0, {"env": e}); air(0.0, "mid", 800, 0.4, 0, 0, {"env": e}); grains(0.0, 0.2, 13, 1700, 4500, 0.4, 0.006); return await bake(0.27, {"lp": 5000.0})
func _urn(_v: int) -> AudioStreamWAV:
	thud(0.0, r(140, 170), 0.7, 0.08); air(0.0, "mid", 1300, 0.9, 0.0004, 0.03)
	plank(0.0, 310, 0.8, 0.08); lay(0.0, raw.stone, 0.4, 0.8)
	for i in 30: var t := 0.0 if i < 5 else 0.55 * pow(rng.randf(), 1.9); var h := r(700, 2700); strike(t, h, r(0.02, 0.05), r(0.15, 0.5) * (1.0 - t)); strike(t, h * 1.7, 0.02, r(0.1, 0.25)); air(t, "thin", r(1500, 4000), r(0.1, 0.35), 0.0003, 0.008)
	return await bake(0.68, {"lp": 6000.0, "drive": 0.4})
func _lid(_v: int) -> AudioStreamWAV: _groan(0.0, 0.5, 190, 0.6); air(0.0, "mid", 700, 0.2, 0.2, 0.3); links(0.1, 0.3, 4, 0.1, 1700); plank(0.56, 95, 1.0, 0.2); thud(0.56, 70, 0.8, 0.15); return await bake(0.95, {"lp": 5000.0})
func grind(t: float, secs: float, g: float, lo: float) -> void:       # a slab over a floor: it sticks and slips
	var e := [[0.0, 0.0]]; var u := 0.0
	while u < secs - 0.12: u += r(0.025, 0.07); e.append([u, r(0.3, 1.0) * minf(1.0, u * 6.0)])
	e.append([secs, 0.0]); air(t, "low", lo * 2.2, g, 0, 0, {"env": e}); air(t, "thin", lo * 4.0, g * 0.6, 0, 0, {"env": e, "bend": [[0.0, 0.8], [secs * 0.5, 1.15], [secs, 0.9]]}); air(t, "mid", lo * 9.0, g * 0.3, 0, 0, {"env": e})
	for i in int(secs * 24): u = t + rng.randf() * secs * 0.95; strike(u, lo * r(1.0, 3.2), r(0.03, 0.08), g * r(0.1, 0.42)); air(u, "thin", r(900, 3200), g * r(0.06, 0.24), 0.0005, 0.016)
func _door(_v: int) -> AudioStreamWAV: thud(0.0, 60, 0.8, 0.2); grind(0.05, 1.55, 0.9, 88.0); thud(1.6, 45, 1.4, 0.45); plank(1.6, 82, 0.6, 0.2); grains(1.62, 2.1, 14, 700, 2600, 0.2, 0.016); return await bake(2.2, {"lp": 4800.0, "drive": 0.9})
func _door_shut(_v: int) -> AudioStreamWAV: grind(0.0, 0.5, 0.8, 95.0); thud(0.5, 41, 1.8, 0.7); thud(0.5, 78, 1.0, 0.25); air(0.5, "mid", 600, 0.8, 0.0008, 0.08); grains(0.53, 1.3, 26, 600, 2600, 0.22, 0.018); return await bake(1.5, {"lp": 4800.0, "drive": 1.4})
func _bars(_v: int) -> AudioStreamWAV:                            # a portcullis: chain runs, iron bites into stone
	links(0.0, 0.42, 22, 0.3, 1500); air(0.0, "mid", 800, 0.3, 0.1, 0.35); thud(0.45, 58, 1.3, 0.3); plate(0.45, 212, 0.5, 1.1, 0.12); plate(0.452, 505, 0.25, 0.8, 0.12); air(0.45, "mid", 1300, 0.8, 0.0004, 0.03); plate(0.53, 240, 0.16, 0.6, 0.2); return await bake(1.5, {"lp": 5500.0, "drive": 0.8})
func _spikes(_v: int) -> AudioStreamWAV:
	for i in 3: air(i * 0.012, "high", 3200, 0.5, 0.004, 0.05); plate(i * 0.014 + 0.03, r(900, 1300), 0.3, 0.3, 0.1)
	thud(0.03, 100, 0.8, 0.1); return await bake(0.5, {"lp": 6500.0})
func _chain(v: int) -> AudioStreamWAV: links(0.0, r(0.25, 0.45), 9 + v * 2, 0.5, r(1500, 2200)); air(0.0, "mid", 700, 0.06, 0.1, 0.3); return await bake(0.62, {"lp": 6000.0})
func _toll(_v: int) -> AudioStreamWAV: bronze(0.0, 116.5, 0.6, 5.0); strike(0.0, 233.0 * 1.006, 3.2, 0.4); thud(0.0, 70, 0.7, 0.2); air(0.0, "mid", 700, 0.3, 0.0006, 0.03); return await bake(3.6, {"lp": 3200.0})      # a bell far below: more of them come

# ------------------------------------------------------------------ the place
func _torch(_v: int) -> AudioStreamWAV:                           # a loop of 2.4 s
	var e := [[0.0, 0.6]]; var u := 0.0
	while u < 2.25: u += r(0.05, 0.14); e.append([u, r(0.35, 1.0)])
	e.append([2.42, 0.6])
	air(0.0, "low", 260, 0.8, 0, 0, {"env": e}); air(0.0, "mid", 620, 0.22, 0, 0, {"env": e})
	for i in 26: var t := r(0.02, 2.36); air(t, "thin", r(1300, 4600), r(0.08, 0.5) * rng.randf(), 0.0003, r(0.004, 0.012)); strike(t, r(500, 1100), 0.012, 0.2 if i % 3 == 0 else 0.0)
	return await bake(2.4, {"lp": 5000.0, "loop": true, "seam": 0.1})
func _drip(_v: int) -> AudioStreamWAV:                            # one drop, and the vault that says it again
	var h := r(820, 1350); var w := 0.0
	for i in 6:
		var g: float = [1.0, 0.24, 0.17, 0.1, 0.06, 0.035][i]; drop(w, h * r(0.99, 1.01), 0.8 * g, 0.045); strike(w, h * 2.3, 0.012, 0.16 * g); air(w, "mid", 2300, 0.2 * g * g, 0.0004, 0.006)
		w += r(0.09, 0.19)
	return await bake(1.0, {"lp": 4200.0})
func _far(v: int) -> AudioStreamWAV:                              # something gives way, a long way down
	if v == 1: for i in 4: strike(0.2 + i * r(0.28, 0.36), 98, 0.7, 0.5); plate(0.2 + i * 0.33, 180, 0.1, 0.8, 0.5)
	for i in 5 if v != 1 else 0: var t := 0.05 + 1.1 * pow(rng.randf(), 1.3); thud(t, r(42, 70), r(0.3, 1.0), r(0.3, 0.6)); air(t, "low", 260, 0.5, 0.01, 0.4)
	grains(0.1, 1.9, 24, 300, 900, 0.14, 0.03, "mid"); var w := await bake(2.2, {"lp": 1000.0, "half": true}); return await hall(w, 3.4, 900.0, 0.8, true)
func _draught(_v: int) -> AudioStreamWAV:                         # a loop of 6 s: the building breathes
	air(0.0, "low", 120, 1.0, 0, 0, {"env": [[0.0, 0.7], [1.5, 1.0], [3.4, 0.55], [4.6, 0.95], [6.02, 0.7]]}); air(0.0, "thin", 210, 0.16, 0, 0, {"env": [[0.0, 0.3], [2.0, 1.0], [3.2, 0.3], [4.9, 0.8], [6.02, 0.3]], "bend": [[0.0, 1.0], [2.0, 1.25], [3.2, 0.95], [4.9, 1.15], [6.0, 1.0]]}); air(0.0, "thin", 520, 0.16, 0, 0, {"env": [[0.0, 0.0], [1.6, 0.3], [2.4, 1.0], [3.0, 0.1], [6.02, 0.0]], "bend": [[0.0, 0.9], [2.3, 1.2], [3.2, 1.0], [6.0, 0.9]]})
	return await bake(6.0, {"half": true, "loop": true, "lp": 900.0, "seam": 0.4})

# ------------------------------------------------------------------ the hall answers: one long rest for each family of sounds, played softly with it
func _tail_steel(_v: int) -> AudioStreamWAV: plate(0.0, 640, 0.5, 0.6); air(0.0, "mid", 1600, 0.8, 0.0005, 0.03); return await hall(await bake(0.6), 1.7, 3000.0)
func _tail_thud(_v: int) -> AudioStreamWAV: thud(0.0, 105, 1.0, 0.16); air(0.0, "mid", 900, 0.8, 0.0006, 0.05); grains(0.0, 0.1, 6, 900, 2400, 0.3); return await hall(await bake(0.25), 1.4, 1500.0)
func _tail_boom(_v: int) -> AudioStreamWAV: thud(0.0, 58, 1.2, 0.4); air(0.0, "low", 420, 1.2, 0.002, 0.3); return await hall(await bake(0.5), 2.5, 800.0)
func _tail_voice(_v: int) -> AudioStreamWAV: air(0.0, "thin", 480, 1.0, 0.05, 0.3); air(0.0, "thin", 900, 0.6, 0.05, 0.3); air(0.0, "low", 250, 0.5, 0.05, 0.3); return await hall(await bake(0.4), 1.9, 1700.0)
