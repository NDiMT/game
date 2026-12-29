extends "res://sound/score.gd"
## What THE LOW SKY needs besides the sounds of Dead Party: the murmur of people (never words), the heart, knocks, Agnes the great bell, wind over graves, the town at night, the nave, and one calm piece for each of the three.
func _init() -> void:
	super(); ALL.merge({"mur_man": 9, "mur_woman": 9, "mur_old": 7, "heart": 2, "knock": 3, "agnes": 1, "crash": 1, "splash": 1, "chain_run": 1, "choir": 1,
		"step_earth": 5, "door_wood": 2, "latch": 2, "wind": 1, "gust": 2, "crow": 3, "timber": 4, "rope": 2, "cough": 3, "dog": 2, "shutter": 2, "hammer_far": 2, "stir": 3,
		"score_grave": 1, "score_town": 1, "score_nave": 1})

# ------------------------------------------------------------------ people
## One syllable: a throat, a vowel that slides into another one, a soft consonant before it. sound/around.gd strings them to a sentence of the right length.
const VOWELS := [[620, 1080], [480, 1650], [400, 850], [330, 2050], [560, 1350], [440, 1000], [700, 1250], [380, 1500], [520, 920]]
func _syllable(v: int, hz: float, size: float, breath_: float, rough: float) -> AudioStreamWAV:
	var a: Array = VOWELS[v % VOWELS.size()]; var b: Array = VOWELS[(v * 5 + 2) % VOWELS.size()]; var secs := r(0.15, 0.25); var up := r(0.95, 1.12); var on := r(0.10, 0.2); var lips: bool = v % 3 != 1
	var f1 := [[0.0, 260.0 * size if lips else a[0] * size], [0.22, a[0] * size], [1.0, lerpf(a[0], b[0], 0.45) * size]]; var f2 := [[0.0, (900.0 if v % 2 else 1700.0) * size], [0.25, a[1] * size], [1.0, lerpf(a[1], b[1], 0.45) * size]]
	var w := await throat(secs, [[0.0, hz * 0.97], [0.4, hz * up], [1.0, hz * 0.90]], [[0.0, 0.0], [on, 0.85], [0.55, 0.8], [1.0, 0.0]], breath_, [[f1, 5.0, 1.0], [f2, 7.0, 0.42], [2500.0 * size, 7.0, 0.10]], {"rough": rough, "drive": 0.9})
	lay(0.012, w, 1.0, 0.9)
	if v % 3 == 1: air(0.0, "high", 3300, 0.055, 0.015, 0.05)          # an s
	elif v % 3 == 2: air(0.0, "mid", 1700, 0.07, 0.001, 0.018)         # a t
	return await bake(secs + 0.03, {"lp": 3000.0, "hp": 110.0, "half": true})
func _mur_man(v: int) -> AudioStreamWAV: return await _syllable(v, 112.0, 1.0, 0.24, 0.10)
func _mur_woman(v: int) -> AudioStreamWAV: return await _syllable(v, 196.0, 1.16, 0.28, 0.07)
func _mur_old(v: int) -> AudioStreamWAV: return await _syllable(v, 124.0, 1.02, 0.42, 0.26)
func _cough(v: int) -> AudioStreamWAV:
	for i: int in [1, 2, 2][v]: var t := i * r(0.30, 0.38); air(t, "mid", r(700, 900), 0.9, 0.004, 0.10); air(t, "low", 420, 0.6, 0.004, 0.09); air(t, "mid", 1900, 0.3, 0.002, 0.05); thud(t, 150, 0.3, 0.06)
	return await bake(0.75, {"lp": 2400.0, "hp": 160.0})
func _heart(v: int) -> AudioStreamWAV:                            # heard from inside: two valves, a wall of flesh before them. Its body lies at 90 to 250, or a phone gives nothing
	for i in 2: var t := i * 0.17; var g: float = [1.0, 0.72][i]; thud(t, [62.0, 78.0][i], g, 0.15); strike(t, [124.0, 158.0][i], 0.10, g * 0.55); strike(t, [235.0, 292.0][i], 0.07, g * 0.62); strike(t, [410.0, 505.0][i], 0.04, g * 0.34); air(t, "low", 420, g * 0.5, 0.006, 0.05)
	return await bake(0.5, {"lp": 1100.0 if v == 0 else 1500.0, "drive": 0.8, "half": true})
func _knock(v: int) -> AudioStreamWAV:                            # three knuckles on wet stone, from the other side
	thud(0.0, 74.0 - v * 4.0, 1.4, 0.24); plank(0.0, 138.0 + v * 9.0, 0.8, 0.2); lay(0.0, raw.stone, 0.22, 1.1); air(0.0, "mid", 620, 1.2, 0.0006, 0.06); bone(0.0, 520, 0.8); plank(0.0, 330, 0.6, 0.1); grains(0.03, 0.4, 7, 600, 1800, 0.08)
	var dry := await bake(0.5, {"lp": 2600.0, "drive": 0.7}); var wet := await hall(dry, 2.4, 1100.0, 0.9, true); lay(0.0, dry, 1.0, 0.75); lay(0.0, wet, 1.0, 0.6); return await bake(2.4, {"lp": 2800.0, "half": true})
func _agnes(_v: int) -> AudioStreamWAV:                           # nine tons of bronze
	var hz := 73.4; for i in 11: strike(0.0, hz * [0.5, 1.0, 1.19, 1.5, 2.0, 2.52, 2.67, 3.01, 4.02, 5.4, 6.8][i] * r(0.998, 1.002), 9.0 * [1.0, 0.95, 0.8, 0.5, 0.75, 0.35, 0.4, 0.3, 0.24, 0.14, 0.08][i], [0.4, 0.6, 0.55, 0.35, 0.8, 0.42, 0.62, 0.55, 0.58, 0.42, 0.28][i])
	for i in 4: strike(0.0, hz * [1.0, 1.19, 2.0, 3.01][i] * 1.004, 7.0, [0.4, 0.3, 0.45, 0.16][i])
	thud(0.0, 58, 1.1, 0.4); air(0.0, "mid", 620, 0.6, 0.0008, 0.06); return await bake(8.0, {"half": true, "lp": 3000.0, "drive": 0.4})
func _choir(_v: int) -> AudioStreamWAV:                           # a word too large for a mouth: it opens from one note to all of them
	for x: Array in [[0.0, 50, 4.8], [0.25, 57, 4.6], [0.5, 62, 4.4], [0.8, 66, 4.0], [1.1, 69, 3.8], [1.4, 74, 3.4]]: choir(x[0], x[1], x[2], 0.3, 0.9)
	_strings(); bow(0.0, 38, 5.0, 0.2, {"a": 0.8}); var dry := await bake(5.6, {"half": true, "lp": 3600.0}); var wet := await hall(dry, 7.0, 2400.0, 0.9, true); lay(0.0, dry, 1.0, 0.6); lay(0.0, wet, 1.0, 0.6); return await bake(7.2, {"half": true, "peak": 0.85})

# ------------------------------------------------------------------ great things that break
func _chain_run(_v: int) -> AudioStreamWAV:                       # a chain as thick as an arm runs over a drum, faster and faster
	var t := 0.0; var gap := 0.17
	while t < 2.5: plate(t, r(300, 420), 0.3, 0.3, 0.2); lay(t, raw.link, r(0.35, 0.6), 0.9); links(t, 0.05, 2, 0.5, 1300); thud(t, r(90, 120), 0.35, 0.06); t += gap; gap = maxf(0.034, gap * 0.9)
	grind(0.0, 2.5, 0.35, 120.0); air(0.0, "mid", 900, 0.3, 1.8, 0.5); return await bake(2.8, {"lp": 5200.0, "drive": 0.8})
func _crash(_v: int) -> AudioStreamWAV:                           # a floor gives way: a crack, then all of it
	lay(0.0, raw.stone, 0.13, 2.0); plank(0.0, 120, 0.8, 0.2); thud(0.0, 60, 1.0, 0.3); grains(0.02, 0.5, 26, 500, 2600, 0.4)
	for i in 22: var t := 0.42 + 1.5 * pow(rng.randf(), 1.5); thud(t, r(38, 90), r(0.4, 1.3), r(0.2, 0.5)); lay(t, raw.stone, r(0.1, 0.4), r(0.5, 1.4)); lay(t, raw.wood, r(0.8, 2.0), r(0.1, 0.5))
	air(0.4, "low", 300, 1.3, 0.1, 2.0); air(0.42, "mid", 700, 0.8, 0.05, 1.3); grains(0.45, 3.2, 90, 400, 2800, 0.4); return await bake(3.4, {"lp": 5000.0, "drive": 1.8})
func _splash(_v: int) -> AudioStreamWAV:                          # as large as a house, far below
	thud(0.0, 46, 1.2, 0.5); air(0.0, "mid", 700, 1.2, 0.03, 0.7, {"bend": [[0.0, 1.3], [0.3, 0.9], [1.4, 0.6]]}); air(0.15, "high", 2600, 0.35, 0.25, 1.1); lay(0.1, raw.meat, 0.8, 0.6, {"a": 0.1, "h": 0.4, "d": 0.8})
	for i in 40: drop(0.4 + 1.5 * pow(rng.randf(), 1.2), r(240, 900), r(0.05, 0.18), r(0.02, 0.06))
	var dry := await bake(2.0, {"lp": 2600.0, "half": true}); var wet := await hall(dry, 3.6, 1300.0, 0.9, true); lay(0.0, dry, 1.0, 0.5); lay(0.0, wet, 1.0, 0.8); return await bake(3.8, {"half": true})

# ------------------------------------------------------------------ feet, doors, wood
func _step_earth(_v: int) -> AudioStreamWAV:                      # wet earth over gravel
	thud(0.0, r(84, 100), 0.55, 0.08); air(0.0, "mid", r(420, 560), 0.5, 0.006, 0.07); lay(0.004, raw.meat, r(1.0, 1.4), 0.16, {"a": 0.01, "h": 0.03, "d": 0.1, "from": rng.randf() * 0.4}); grains(0.004, 0.17, 15, 900, 3400, 0.26); air(r(0.06, 0.08), "mid", r(600, 900), 0.18, 0.008, 0.06)
	return await bake(0.26, {"lp": 4800.0})
func _door_wood(v: int) -> AudioStreamWAV:
	bone(0.0, 1500, 0.25); plate(0.01, 700, 0.12, 0.1); _groan(0.08, r(0.5, 0.65), 150 + v * 40, 0.55); air(0.1, "mid", 500, 0.15, 0.3, 0.3); plank(0.8, 92, 0.9, 0.2); thud(0.8, 64, 0.7, 0.16); plate(0.81, 520, 0.1, 0.2); return await bake(1.1, {"lp": 4200.0, "drive": 0.5})
func _latch(_v: int) -> AudioStreamWAV: plate(0.0, r(900, 1200), 0.35, 0.08); bone(0.004, 1700, 0.5); lay(0.09, raw.wood, 2.4, 0.5); plate(0.1, r(600, 800), 0.25, 0.1); return await bake(0.3, {"lp": 5500.0})
func _timber(v: int) -> AudioStreamWAV:
	_groan(0.0, r(0.5, 1.0), r(120, 210), 0.5); if v == 2: bone(0.4, 600, 0.4)
	return await hall(await bake(1.1, {"lp": 2200.0, "half": true}), 1.8, 1200.0, 0.8, true)
func _rope(_v: int) -> AudioStreamWAV: _groan(0.0, 0.7, r(260, 340), 0.4); _groan(0.85, 0.5, r(220, 280), 0.3); return await bake(1.5, {"lp": 2600.0, "half": true})
func _shutter(_v: int) -> AudioStreamWAV:
	_groan(0.0, 0.35, 230, 0.3); for t: float in [0.4, 0.58]: plank(t, r(150, 190), 1.0 if t < 0.5 else 0.45, 0.1); bone(t, 700, 0.3)
	return await bake(0.8, {"lp": 2400.0, "half": true})
func _hammer_far(_v: int) -> AudioStreamWAV:                      # Hesper, three streets away
	for i in 3: var t := i * r(0.50, 0.56); plate(t, 980, 0.4, 0.5); strike(t, 1410, 0.4, 0.2); strike(t + 0.13, 1400, 0.16, 0.06); bone(t, 900, 0.3)
	return await hall(await bake(1.8, {"lp": 3000.0, "half": true}), 2.6, 1900.0, 0.8, true)
func _stir(_v: int) -> AudioStreamWAV:                            # somebody in the pews moves: cloth, a dry joint, the bench
	air(0.0, "mid", 620, 0.35, 0.12, 0.3); air(0.1, "mid", 1400, 0.12, 0.1, 0.25); for i in 3: bone(0.2 + i * r(0.05, 0.09), r(500, 800), r(0.1, 0.3))
	_groan(0.25, 0.3, r(150, 200), 0.18); return await hall(await bake(0.7, {"lp": 2600.0, "half": true}), 1.6, 1500.0, 0.8, true)

# ------------------------------------------------------------------ out of doors
func _wind(_v: int) -> AudioStreamWAV:                            # a loop of 11 s over an open hill: it comes, goes round the stones and goes
	var e := [[0.0, 0.5], [2.2, 1.0], [4.1, 0.45], [6.3, 0.8], [8.4, 0.3], [11.02, 0.5]]; air(0.0, "low", 210, 0.8, 0, 0, {"env": e}); air(0.0, "mid", 430, 0.34, 0, 0, {"env": e, "bend": [[0.0, 0.9], [2.2, 1.3], [4.1, 0.85], [6.3, 1.2], [8.4, 0.8], [11.0, 0.9]]})
	air(0.0, "thin", 640, 0.10, 0, 0, {"env": [[0.0, 0.0], [1.6, 0.4], [2.5, 1.0], [3.6, 0.0], [5.8, 0.6], [6.8, 0.8], [7.8, 0.0], [11.02, 0.0]], "bend": [[0.0, 0.8], [2.4, 1.18], [3.6, 0.9], [6.4, 1.1], [7.8, 0.85], [11.0, 0.8]]}); air(0.0, "high", 2600, 0.05, 0, 0, {"env": e})
	return await bake(11.0, {"half": true, "loop": true, "lp": 1900.0, "seam": 0.5})
func _gust(_v: int) -> AudioStreamWAV:                            # one breath through a dead tree
	var h := r(520, 640); air(0.0, "mid", 480, 0.7, 1.0, 1.3, {"bend": [[0.0, 0.8], [1.0, 1.3], [2.3, 0.7]]}); air(0.2, "thin", h, 0.3, 1.0, 1.0, {"bend": [[0.0, 0.85], [1.0, 1.12], [2.0, 0.85]]}); air(0.3, "high", 2900, 0.12, 0.8, 0.9)
	for i in 5: bone(r(0.6, 1.9), r(500, 900), r(0.03, 0.1))
	return await bake(2.8, {"half": true, "lp": 2600.0})
func _crow(v: int) -> AudioStreamWAV:
	for i: int in [1, 2, 3][v]:
		var f := r(430, 480); var a := await throat(0.30, [[0.0, f], [0.3, f * 1.12], [1.0, f * 0.86]], [[0.0, 0.0], [0.1, 1.0], [0.7, 0.8], [1.0, 0.0]], 0.45, [[1150, 3.0, 1.0], [1900, 4.0, 0.8], [3000, 5.0, 0.3]], {"rough": 0.6, "sub": 0.5, "drive": 2.2}); lay(i * r(0.42, 0.5), a, 1.0, 0.8)
	return await hall(await bake(1.6, {"lp": 3200.0, "hp": 300.0, "half": true}), 2.6, 2200.0, 0.8, true)
func _dog(v: int) -> AudioStreamWAV:                              # far down the hill
	for i in 2 + v: var f := r(260, 300); var a := await throat(0.2, [[0.0, f], [0.25, f * 1.4], [1.0, f * 0.7]], [[0.0, 0.0], [0.08, 1.0], [0.5, 0.5], [1.0, 0.0]], 0.3, [[620, 3.0, 1.0], [1250, 4.0, 0.6]], {"rough": 0.3, "sub": 0.4, "drive": 1.6}); lay(i * r(0.38, 0.6), a, 1.0, 0.8)
	return await hall(await bake(2.0, {"lp": 1600.0, "hp": 200.0, "half": true}), 2.8, 1100.0, 0.8, true)

# ------------------------------------------------------------------ calm pieces, loops that lie under everything; D as all of the score
func _score_grave(_v: int) -> AudioStreamWAV:                     # 44 s: one bowed line, low, with long rests; a choir that is not there, behind it
	_strings(); for x: Array in [[1.0, 50, 4.6], [6.0, 53, 2.2], [8.4, 52, 4.2], [17.0, 57, 3.6], [20.8, 58, 1.6], [22.6, 57, 2.4], [25.2, 53, 5.0], [34.0, 48, 2.2], [36.4, 50, 5.6]]: bow(x[0], x[1], x[2], 0.26, {"a": 1.1, "off": 1.0, "many": [0.997, 1.003]}); await rest()
	for x: Array in [[0.0, 38, 9.0], [11.0, 34, 8.0], [21.0, 41, 8.0], [31.0, 36, 4.6], [36.0, 38, 7.0]]: bow(x[0], x[1], x[2], 0.15, {"a": 2.2, "off": 1.2, "many": [0.998, 1.002]})
	for x: Array in [[12.4, 62, 3.6], [12.6, 65, 3.4], [29.6, 60, 3.4], [29.8, 64, 3.2]]: choir(x[0], x[1], x[2], 0.12, 1.3)
	return await bake(44.0, {"half": true, "loop": true, "seam": 1.0, "lp": 2600.0, "hp": 40.0})
func pluck(t: float, n: float, g: float) -> void:                 # a lute with old strings
	var hz := note(n); for d: float in [0.9985, 1.0015]: lay(t, raw.string, hz * d * 256.0 / R, g * 0.5, {"a": 0.003, "d": clampf(320.0 / hz, 0.9, 2.6)})
	strike(t, hz, clampf(420.0 / hz, 1.0, 3.0), g * 0.35); air(t, "mid", 1500, g * 0.12, 0.0006, 0.012); bone(t, 900, g * 0.05)
func _score_town(_v: int) -> AudioStreamWAV:                      # 40 s: somebody practises on a lute behind a shutter; a drone under it, nearly warm
	_strings(); var q := 0.62; var t := 0.4
	for b: Array in [[50, 57, 62, 65, 64, 62], [48, 55, 60, 64, 62, -1], [46, 53, 58, 62, 60, 58], [45, 52, 57, 61, -1, -1], [50, 57, 62, 65, 67, 69], [53, 60, 65, 69, 67, 65], [46, 53, 62, 60, 58, 57], [45, 52, 57, 61, 64, -1], [50, 57, 62, -1, -1, -1], [-1, -1, 57, 58, 57, 53]]:
		for i in 6: if b[i] > 0: pluck(t + i * q + r(-0.012, 0.02), b[i], (0.5 if i == 0 else 0.34) * r(0.75, 1.05))
		t += 6.0 * q + r(0.0, 0.05); await rest()
	for x: Array in [[0.0, 38, 7.0], [7.6, 34, 6.6], [15.0, 38, 7.0], [22.4, 34, 6.8], [30.0, 38, 7.6]]: bow(x[0], x[1], x[2], 0.10, {"a": 1.8, "off": 1.0, "many": [0.998, 1.002]}); bow(x[0], x[1] + 7, x[2], 0.06, {"a": 2.0, "off": 1.0, "many": [1.0]})
	return await bake(38.4, {"half": true, "loop": true, "seam": 0.6, "lp": 3400.0, "hp": 45.0})
func _score_nave(_v: int) -> AudioStreamWAV:                      # 48 s: an organ with nobody at it: air in the pipes, one chord that never closes
	var p := turn([1.0, 0.42, 0.16, 0.30, 0.05, 0.08, 0.03, 0.12]); _strings()
	for x: Array in [[0.5, 38, 14.0], [2.0, 45, 11.0], [4.0, 53, 7.5], [15.5, 36, 12.0], [17.0, 48, 9.0], [18.5, 52, 6.5], [28.5, 34, 9.0], [29.5, 50, 6.5], [38.0, 38, 8.5], [39.0, 45, 7.0], [40.5, 51, 4.0], [44.0, 50, 2.6]]:
		var hz := note(x[1]); var e := [[0.0, 0.0], [0.5, 0.7], [1.6, 1.0], [x[2] - 0.8, 0.9], [x[2], 0.0]]; for d: float in [0.9975, 1.0025]: lay(x[0], p, hz * d * 256.0 / R, 0.17 if x[1] < 44 else 0.11, {"env": e})
		air(x[0], "thin", hz * 4.0, 0.03, 0, 0, {"env": e})
	for x: Array in [[10.0, 62, 4.0], [10.4, 69, 3.6], [24.0, 60, 3.6], [24.4, 67, 3.2]]: choir(x[0], x[1], x[2], 0.13, 1.5)
	return await bake(48.0, {"half": true, "loop": true, "seam": 0.8, "lp": 2400.0, "hp": 35.0})
