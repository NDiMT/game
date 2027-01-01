extends "res://sound/living.gd"
## What the mystery sounds like, and the signals of the day. Five notes run through it: a' f' g' e' and then d', which is missing. The cup, the stairs, the spoon and the four strokes ring one each; the count hums them; only the last scene has all five.
const TUNE := [69.0, 65.0, 67.0, 64.0, 62.0]
func _init() -> void:
	super(); ALL.merge({"knock": 2, "knock_back": 2, "dusk": 1, "dawn": 1, "dark": 1, "hand": 1, "under": 1, "bell": 1, "howl": 1, "beat": 1, "ground_heart": 1, "hush": 1, "breath": 1, "count_1": 1, "count_2": 1, "count_3": 1, "count_4": 1, "count_5": 1, "tune_0": 1, "tune_1": 1, "tune_2": 1, "tune_3": 1, "tune_answer": 1,
		"fit": 1, "signal_wakes": 1, "cold": 1, "tap_wood": 2, "tap_far": 1, "nip": 1, "fish": 1, "bubble": 1, "bubble_pop": 1, "land_soft": 1, "land_wood": 1, "land_heavy": 1, "groan": 1, "lamp": 1, "sputter": 1, "ceiling": 1, "chain_far": 1, "chain_near": 1, "chain_taut": 1, "anchor_lands": 1, "knock_iron": 2, "knock_chain": 1, "knock_soft": 1,
		"rite": 1, "rite_light": 1, "rite_roots": 1, "rite_tide": 1, "misfire": 1})
func _far(secs: float, dark := 1800.0, wet := 0.7, dry := 0.35, len_ := -1.0) -> AudioStreamWAV: var d := await bake(len_ if len_ > 0.0 else secs * 0.6, {"half": true, "lp": dark * 1.6}); var h := await hall(d, secs, dark, 0.8, true); lay(0.0, d, 1.0, dry); lay(0.0, h, 1.0, wet); return await bake(secs, {"half": true})
func _knock(v: int) -> AudioStreamWAV:
	for i in 2: wood(i * 0.17, [205.0, 220.0][v], 1.0, 0.10); thump(i * 0.17, 98, 0.10, 0.6)
	return await bake(0.42, {"half": true})
func _knock_back(v: int) -> AudioStreamWAV: wood(0.0, [164.0, 156.0][v], 0.8, 0.18); thump(0.0, 66, 0.25, 0.9); return await _far(0.9, 1100.0, 0.5, 0.6, 0.35)
func _knock_iron(v: int) -> AudioStreamWAV:
	for i in 1:
		for k: float in [1.0, 1.48, 2.1, 2.9, 4.2]: strike(0.0, [132.0, 138.0][v] * k, 1.5 / sqrt(k), 0.6 / k)
	wood(0.0, 260, 0.7, 0.07); return await bake(1.4, {"half": true})
func _knock_chain(_v: int) -> AudioStreamWAV:
	for k: float in [1.0, 1.51, 2.24, 3.1, 4.6]: strike(0.0, 98.0 * k, 2.4 / sqrt(k), 0.8 / k)
	thump(0.0, 49, 0.5, 1.0, 1.4); wood(0.0, 300, 0.5, 0.05)
	for i in 5: strike(0.05 + 0.035 * i, r(900, 1700), 0.10, 0.07)
	return await _far(3.0, 1500.0, 0.8, 0.6, 1.9)
func _knock_soft(_v: int) -> AudioStreamWAV: wood(0.0, 330, 0.8, 0.09); thump(0.0, 140, 0.07, 0.4); return await bake(0.3, {"half": true})
func _tap_wood(v: int) -> AudioStreamWAV: wood(0.0, [296.0, 302.0][v], 1.0, 0.12); thump(0.0, 92, 0.10, 0.4); return await _far(0.8, 1300.0, 0.4, 0.7, 0.3)
func _tap_far(_v: int) -> AudioStreamWAV: wood(0.0, 250, 0.9, 0.14); return await _far(1.5, 800.0, 1.0, 0.1, 0.3)
func _dusk(_v: int) -> AudioStreamWAV: reed(0.0, hz_(45), 2.6, 0.6); reed(0.0, hz_(52), 2.5, 0.35); reed(0.3, hz_(57), 2.2, 0.3); bowl(0.1, 69, 0.35); bowl(1.2, 65, 0.3); return await _far(4.6, 2200.0, 0.5, 0.7, 3.2)
func _dawn(_v: int) -> AudioStreamWAV:
	for i in 4: bar(i * 0.22, [62.0, 69.0, 74.0, 78.0][i], 0.45)
	reed(0.66, hz_(62), 1.5, 0.22); reed(0.66, hz_(66), 1.5, 0.18); return await bake(2.8)
func _bell(_v: int) -> AudioStreamWAV:
	for k: Array in [[0.5, 3.0, 0.3], [1.0, 2.6, 0.5], [1.19, 2.0, 0.25], [1.5, 1.6, 0.2], [2.0, 1.4, 0.3], [2.74, 0.7, 0.12], [4.1, 0.3, 0.08]]: strike(0.0, 392.0 * k[0], k[1], k[2])
	wood(0.0, 500, 0.3, 0.03); return await bake(3.0)
func _howl(_v: int) -> AudioStreamWAV: return await _skulk_howl(0)
func _dark(_v: int) -> AudioStreamWAV: hum(0.0, 38, 1.9, 0.6, 0.9, 3); hum(0.0, 39, 1.9, 0.35, 1.1, 2); air(0.0, "thin", 300, 0.3, 1.2, 1.0); return await bake(2.6, {"half": true})
func _hand(_v: int) -> AudioStreamWAV: air(0.0, "low", 200, 1.0, 0.5, 0.25); thump(0.62, 40, 0.8, 1.8, 1.8); thump(0.62, 84, 0.4, 0.9); air(0.62, "mid", 600, 0.9, 0.003, 0.2); hum(0.5, 33, 1.4, 0.7, 0.2, 3); return await bake(2.4, {"half": true, "drive": 1.0})
func _under(_v: int) -> AudioStreamWAV:
	air(0.0, "low", 240, 1.0, 0.25, 1.4, {"bend": [[0.0, 1.8], [1.5, 0.5]]}); hum(0.2, 33, 2.0, 0.5, 0.8, 2)
	for i in 7: drop_(0.3 + i * 0.2 + r(0, 0.1), r(260, 700), 0.2, 0.08)
	return await bake(2.8, {"half": true})
func _beat(_v: int) -> AudioStreamWAV: return await beat_(1.0)
func _ground_heart(_v: int) -> AudioStreamWAV: thump(0.0, 43, 0.5, 1.2, 1.3); thump(0.0, 86, 0.3, 0.45, 1.2); thump(0.46, 39, 0.6, 0.9, 1.2); thump(0.46, 78, 0.3, 0.3, 1.2); return await bake(1.3, {"half": true, "lp": 900.0})
func _hush(_v: int) -> AudioStreamWAV: air(0.0, "mid", 1400, 0.6, 0.9, 0.15, {"bend": [[0.0, 1.3], [1.0, 0.5]]}); return await bake(1.1, {"half": true})
func _breath(_v: int) -> AudioStreamWAV: air(0.0, "low", 260, 1.0, 1.3, 1.9, {"bend": [[0.0, 0.7], [1.3, 1.5], [3.2, 0.7]]}); air(0.0, "thin", 430, 0.5, 1.4, 1.7); air(0.1, "mid", 760, 0.2, 1.3, 1.3); return await bake(3.4, {"half": true})
## the numbers: no voice, a tone as from a very large mouth that means well
func count_(n: float, lift := 1.0, secs := 1.0) -> AudioStreamWAV: hum(0.0, n - 24.0, secs, 0.8, 0.25, 3); hum(0.02, n - 12.0, secs, 0.25, 0.3, 2); lay(0.0, raw.sine, hz_(n - 12.0) * 256.0 / R, 0.35, {"env": [[0.0, 0.0], [0.2, 1.0], [secs, 0.6], [secs + 0.6, 0.0]], "bend": [[0.0, 0.985], [0.2, 1.0], [secs, lift], [secs + 0.6, lift]]}); return await _far(2.4, 1400.0, 0.55, 0.7, 1.7)
func _count_1(_v: int) -> AudioStreamWAV: return await count_(TUNE[0])
func _count_2(_v: int) -> AudioStreamWAV: return await count_(TUNE[1])
func _count_3(_v: int) -> AudioStreamWAV: return await count_(TUNE[2])
func _count_4(_v: int) -> AudioStreamWAV: return await count_(TUNE[3])
func _count_5(_v: int) -> AudioStreamWAV: hum(0.0, 40, 1.7, 0.5, 0.4, 2); lay(0.0, raw.sine, hz_(52) * 256.0 / R, 0.7, {"env": [[0.0, 0.0], [0.3, 1.0], [1.2, 0.8], [2.1, 0.0]], "bend": [[0.0, 0.94], [0.5, 1.0], [0.9, 1.0], [1.9, 1.335]]}); lay(0.0, raw.sine, hz_(64) * 256.0 / R, 0.25, {"env": [[0.0, 0.0], [0.3, 1.0], [1.2, 0.8], [2.1, 0.0]], "bend": [[0.0, 0.94], [0.5, 1.0], [0.9, 1.0], [1.9, 1.335]]}); return await _far(3.4, 1600.0, 0.6, 0.7, 2.3)
func _tune_0(_v: int) -> AudioStreamWAV: stone(0.0, 300, 0.5, 0.05); bowl(0.0, TUNE[0], 0.7, 3.4); bowl(0.0, TUNE[0] - 12, 0.4, 3.0); return await _far(4.2, 2600.0, 0.35, 0.8, 3.2)
func _tune_1(_v: int) -> AudioStreamWAV: wood(0.0, 220, 0.7, 0.08); bowl(0.0, TUNE[1], 0.7, 3.4); bar(0.0, TUNE[1], 0.5); return await _far(4.2, 2600.0, 0.35, 0.8, 3.2)
func _tune_2(_v: int) -> AudioStreamWAV: bowl(0.0, TUNE[2], 0.7, 4.0); bowl(0.0, TUNE[2] + 12, 0.35, 3.2); snip(0.0, 3600, 0.15); return await _far(4.4, 3200.0, 0.35, 0.8, 3.6)
func _tune_3(_v: int) -> AudioStreamWAV: bowl(0.0, TUNE[3], 0.7, 3.4); strike(0.0, hz_(TUNE[3]) * 3.3, 0.9, 0.12); return await _far(4.2, 2600.0, 0.35, 0.8, 3.2)
func _tune_answer(_v: int) -> AudioStreamWAV:
	for i in 4: hum(i * 0.9, TUNE[i] - 24.0, 0.7, 0.7, 0.2, 3); lay(i * 0.9, raw.sine, hz_(TUNE[i] - 12.0) * 256.0 / R, 0.3, {"env": [[0.0, 0.0], [0.15, 1.0], [0.7, 0.6], [1.2, 0.0]]})
	return await _far(6.2, 1500.0, 0.6, 0.6, 4.4)
func _fit(_v: int) -> AudioStreamWAV:
	wood(0.0, 420, 0.7, 0.05); strike(0.06, 980, 0.3, 0.35); strike(0.06, 1470, 0.2, 0.2)
	for i in 4: wood(0.12 + i * 0.05, 1200, 0.2, 0.015)
	wood(0.36, 300, 0.9, 0.09); return await bake(0.6)
func _signal_wakes(_v: int) -> AudioStreamWAV:
	for i in 8: wood(i * 0.11, 520.0 + 20.0 * i, 0.3, 0.03)
	for i in 4: bowl(0.5 + i * 0.28, TUNE[i], 0.4, 2.0)
	return await bake(3.4)
func _cold(_v: int) -> AudioStreamWAV:
	for i in 6: strike(i * 0.03, r(2400, 5000), 0.5, 0.15)
	air(0.0, "thin", 1900, 0.5, 0.02, 0.8); hum(0.0, 41, 0.9, 0.4, 0.05, 2); return await bake(1.5)
func _nip(_v: int) -> AudioStreamWAV:
	for i in 2: wood(i * 0.05, 1500, 0.6, 0.015)
	drop_(0.04, 900, 0.3, 0.04); return await bake(0.16)
func _fish(v: int) -> AudioStreamWAV: return await _nip(v)
func _bubble(_v: int) -> AudioStreamWAV:
	for i in 16: drop_(i * 0.10 + r(0, 0.06), 130.0 + 34.0 * i * r(0.8, 1.2), 0.5, 0.14)
	air(0.0, "low", 300, 0.4, 1.0, 1.2); return await bake(2.6, {"half": true})
func _bubble_pop(_v: int) -> AudioStreamWAV:
	drop_(0.0, 180, 1.0, 0.16); thump(0.0, 60, 0.3, 0.8)
	for i in 5: bowl(0.1 + i * 0.07, [86.0, 81.0, 89.0, 84.0, 93.0][i], 0.14, 1.4)
	air(0.02, "high", 2600, 0.2, 0.02, 0.9); return await _far(2.6, 3000.0, 0.4, 0.7, 1.7)
func _land_soft(_v: int) -> AudioStreamWAV: air(0.0, "mid", 500, 0.5, 0.05, 0.2); drop_(0.02, 300, 0.2, 0.06); return await bake(0.35, {"half": true})
func _land_wood(_v: int) -> AudioStreamWAV:
	for i in 4: wood(i * 0.045, r(300, 420), 0.4, 0.05)
	return await bake(0.35, {"half": true})
func _land_heavy(_v: int) -> AudioStreamWAV:
	thump(0.0, 62, 0.3, 1.0, 1.5); cloth(0.0, 0.2, 0.6, 420); wood(0.02, 190, 0.3, 0.1)
	for i in 4: drop_(0.2 + i * 0.12, r(300, 600), 0.2, 0.06)
	return await bake(0.9, {"half": true})
func _groan(_v: int) -> AudioStreamWAV:      # a ship that changes its mind
	lay(0.0, await throat(4.6, [[0.0, 52.0], [0.2, 64.0], [0.45, 58.0], [0.6, 88.0], [0.8, 80.0], [1.0, 49.0]], [[0.0, 0.0], [0.15, 0.7], [0.5, 1.0], [0.8, 0.7], [1.0, 0.0]], 0.05, [[[[0.0, 190.0], [0.5, 330.0], [1.0, 170.0]], 9.0, 1.0], [[[0.0, 560.0], [0.55, 760.0], [1.0, 480.0]], 12.0, 0.5], [1250.0, 12.0, 0.15]], {"rough": 0.5, "sub": 0.5}), 1.0, 0.9)
	for i in 26: strike(0.4 + i * 0.14, 210.0 + 70.0 * sin(i * 0.5), 0.3, 0.05)
	return await _far(6.5, 900.0, 0.8, 0.35, 4.8)
func _lamp(_v: int) -> AudioStreamWAV:
	for i in 7: wood(i * 0.16, 260.0 + 6.0 * i, 0.5, 0.05); strike(i * 0.16 + 0.02, 1300, 0.07, 0.10)
	air(1.0, "low", 400, 1.0, 0.3, 1.0); hum(1.0, 50, 2.0, 0.5, 0.9, 3); bowl(1.15, 69, 0.4, 2.5); return await bake(4.0)
func _sputter(_v: int) -> AudioStreamWAV: _crackle(0.0, 1.0, 40, 0.8); air(0.0, "low", 500, 0.7, 0.1, 0.5); air(1.0, "high", 3400, 0.4, 0.02, 0.5); return await bake(1.6)
func _ceiling(_v: int) -> AudioStreamWAV:
	for i in 9: bowl(i * 0.33 + r(0, 0.1), [74.0, 81.0, 77.0, 86.0, 79.0, 84.0, 89.0, 81.0, 93.0][i], 0.28, 3.0)
	hum(0.0, 50, 4.0, 0.3, 1.5, 3); hum(0.3, 57, 3.6, 0.22, 1.5, 3); return await _far(6.5, 3000.0, 0.5, 0.6, 5.0)
func _links(t: float, secs: float, n: int, g0: float, g1: float, hz: float) -> void:
	for i in n: var u := t + secs * (i + rng.randf() * 0.7) / n; var g := lerpf(g0, g1, float(i) / n) * r(0.6, 1.0); var h := hz * r(0.85, 1.2); strike(u, h, 0.35, g * 0.5); strike(u, h * 1.53, 0.25, g * 0.35); strike(u, h * 2.7, 0.10, g * 0.2); thump(u, 120, 0.05, g * 0.4)
func _chain_far(_v: int) -> AudioStreamWAV: await _links(0.0, 8.6, 32, 0.08, 0.8, 420.0); return await _far(10.5, 1300.0, 0.9, 0.15, 9.0)
func _chain_near(_v: int) -> AudioStreamWAV: await _links(0.0, 8.4, 46, 0.3, 1.0, 360.0); air(0.0, "low", 220, 0.7, 8.0, 0.5, {"bend": [[0.0, 0.6], [8.5, 1.5]]}); return await _far(9.2, 2000.0, 0.4, 0.8, 8.6)
func _chain_taut(_v: int) -> AudioStreamWAV:
	await _links(0.0, 0.8, 9, 0.8, 1.0, 330.0); lay(0.7, raw.sine, 55.0 * 256.0 / R, 1.0, {"env": [[0.0, 0.0], [0.1, 1.0], [1.5, 0.6], [4.0, 0.0]], "bend": [[0.0, 0.8], [0.5, 1.0], [4.0, 1.04]]}); strike(0.75, 110, 3.0, 0.5); strike(0.75, 166, 2.4, 0.3); strike(0.75, 331, 1.4, 0.15); var q := 0.9; var s := 0.02
	while q < 2.6: wood(q, 190.0 + 40.0 * q, 0.25, 0.06); q += s; s *= 1.12
	return await _far(5.5, 1400.0, 0.6, 0.6, 4.6)
func _anchor_lands(_v: int) -> AudioStreamWAV:
	thump(0.0, 31, 1.6, 2.4, 2.4); thump(0.0, 62, 1.0, 1.4, 2.0); thump(0.0, 110, 0.5, 0.9); air(0.0, "low", 200, 1.8, 0.004, 1.0); air(0.0, "mid", 700, 1.0, 0.004, 0.45)
	for k: float in [1.0, 1.47, 2.09, 2.9, 4.3]: strike(0.01, 74.0 * k, 4.0 / sqrt(k), 0.9 / k)
	grit(0.1, 1.6, 0.5, 50, 900)
	for i in 7: thump(0.5 + r(0, 1.2), r(60, 120), 0.15, r(0.2, 0.6))
	return await _far(6.5, 1700.0, 0.6, 0.9, 4.6)
func _rite(_v: int) -> AudioStreamWAV: air(0.0, "low", 240, 1.1, 1.8, 0.3, {"bend": [[0.0, 0.6], [1.9, 1.7]]}); hum(0.3, 38, 1.5, 0.5, 1.2, 3); return await bake(2.4, {"half": true})
func _rite_light(_v: int) -> AudioStreamWAV:
	hum(0.0, 50, 1.6, 0.5, 0.2, 3)
	for i in 4: bowl(i * 0.12, [69.0, 74.0, 78.0, 81.0][i], 0.4, 2.4)
	return await bake(3.0)
func _rite_roots(_v: int) -> AudioStreamWAV:
	for i in 14: wood(i * 0.06 + r(0, 0.03), r(110, 260), 0.6, 0.12)
	thump(0.1, 50, 0.6, 1.2); hum(0.1, 38, 1.2, 0.5, 0.2, 3); return await bake(2.0, {"half": true, "drive": 0.4})
func _rite_tide(_v: int) -> AudioStreamWAV:
	air(0.0, "mid", 700, 1.2, 0.5, 1.2, {"bend": [[0.0, 0.6], [0.6, 1.5], [1.8, 0.7]]}); air(0.1, "low", 300, 1.2, 0.5, 1.2)
	for i in 12: drop_(0.5 + r(0, 1.2), r(300, 1000), 0.25, 0.06)
	hum(0.0, 45, 1.4, 0.4, 0.4, 3); return await bake(2.4)
func _misfire(_v: int) -> AudioStreamWAV: drop_(0.0, 240, 0.9, 0.16); air(0.08, "mid", 600, 0.6, 0.02, 0.35, {"bend": [[0.0, 1.3], [0.4, 0.5]]}); reed(0.1, 196, 0.16, 0.25); reed(0.30, 185, 0.5, 0.25); return await bake(1.0, {"half": true})
