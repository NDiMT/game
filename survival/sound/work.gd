extends "res://sound/forge.gd"
## Hands, tools, feet, fire, pockets. ALL: name -> how many versions. make(name, version) -> wave. Everything dry and close, as if it were knocked together on a kitchen table.
var ALL := {"tap": 2, "step_grass": 4, "step_wood": 4, "step_stone": 4, "step_sand": 4, "step_wet": 3, "pick": 4, "take": 3, "chop": 4, "fire": 2, "drop": 3, "no": 1, "open": 1, "close": 1, "page": 2, "paper": 1, "craft": 3, "build": 2, "mine": 4, "dig": 3, "feed": 2, "eat": 3, "swing": 3, "hit": 3, "hurt": 2, "break": 2,
	"chop_last": 1, "mine_last": 1, "dig_through": 1, "creak": 2, "fall": 1, "cook": 2, "ready": 1, "learn": 1, "give": 1, "coins": 2, "mend": 1, "oil": 1, "thin": 1, "plank": 1, "push": 1, "rot": 1, "splash": 1, "drip": 2, "torch_out": 1, "die": 1, "wake": 1, "catch": 1, "guard": 2, "stagger": 1, "empty": 1, "heart": 1, "bite": 2,
	"hit_flesh": 3, "hit_hard": 2, "hit_back": 1, "hit_heavy": 1, "swing_spear": 1, "swing_axe": 1, "swing_maul": 1, "swing_knife": 1, "sling_hum": 1, "sling_go": 1, "clang": 1, "ting": 1, "last_off": 1, "lead": 1, "hat_up": 1, "hat_down": 2}
func make(n: String, v: int) -> AudioStreamWAV: rng.seed = hash(n) + v * 977; return await call("_" + n, v)

# ------------------------------------------------------------------ what everything is put together from
func thump(t: float, hz: float, ring: float, g: float, from := 2.2) -> void: lay(t, own("drum", [1.0, 0.34, 0.26, 0.20, 0.13, 0.09, 0.06]) if hz < 100.0 else raw.sine, hz * 256.0 / R, g, {"a": 0.002, "d": ring, "bend": [[0.0, from], [0.018, 1.0 + (from - 1.0) * 0.3], [0.07, 1.0], [ring, 0.94]]})      # the overtones are for the speaker of a phone, which has nothing below 200
func wood(t: float, hz: float, g: float, ring := 0.09) -> void: strike(t, hz, ring, g); strike(t, hz * 2.76, ring * 0.5, g * 0.45); strike(t, hz * 5.4, ring * 0.25, g * 0.25); air(t, "mid", hz * 3.0, g * 0.25, 0.0006, 0.018)
func stone(t: float, hz: float, g: float, ring := 0.05) -> void:
	for k: float in [1.0, 1.63, 2.41, 3.87]: strike(t, hz * k * r(0.97, 1.03), ring * r(0.7, 1.3) / sqrt(k), g * 0.45 / k)
func snip(t: float, hz: float, g: float, ring := 0.012) -> void: air(t, "high", hz, g, 0.0005, ring)
func straw(t: float, secs: float, g: float, n := 9, hz := 3600.0) -> void:
	for i in n: air(t + secs * pow(rng.randf(), 1.3), "high", hz * r(0.6, 1.5), g * r(0.3, 1.0), 0.002, r(0.012, 0.05))
func grit(t: float, secs: float, g: float, n := 12, hz := 1700.0) -> void:
	for i in n: air(t + secs * rng.randf(), "mid", hz * r(0.5, 1.8), g * r(0.25, 1.0), 0.0005, r(0.004, 0.016))
func cloth(t: float, secs: float, g: float, hz := 900.0) -> void: air(t, "mid", hz, g, secs * 0.4, secs * 0.9); air(t, "high", hz * 2.5, g * 0.2, secs * 0.3, secs * 0.7)

func _tap(v: int) -> AudioStreamWAV: wood(0.0, [620.0, 700.0][v], 0.6, 0.05); return await bake(0.09, {"half": true})
func _step_grass(_v: int) -> AudioStreamWAV: thump(0.0, r(70, 85), 0.07, 0.5, 1.6); straw(0.0, 0.10, 0.35, 8, 3000); air(0.005, "mid", 700, 0.25, 0.015, 0.07); return await bake(0.19, {"lp": 6500.0})
func _step_wood(_v: int) -> AudioStreamWAV:
	thump(0.0, r(62, 74), 0.09, 0.8, 1.5); air(0.0, "mid", 480, 0.4, 0.012, 0.09); straw(0.01, 0.08, 0.12, 4, 2200)
	if rng.randf() < 0.5: wood(r(0.02, 0.05), r(900, 1400), 0.10, 0.02)
	return await bake(0.2, {"half": true})
func _step_stone(_v: int) -> AudioStreamWAV: thump(0.0, 110, 0.05, 0.45, 1.4); stone(0.0, r(420, 520), 0.35, 0.03); grit(0.0, 0.08, 0.35, 9, 2400); return await bake(0.16)
func _step_sand(_v: int) -> AudioStreamWAV: air(0.0, "mid", 1300, 0.5, 0.02, 0.11); air(0.03, "high", 3000, 0.18, 0.03, 0.09); thump(0.0, 74, 0.06, 0.35, 1.4); return await bake(0.2, {"lp": 5200.0})
func _step_wet(_v: int) -> AudioStreamWAV:
	air(0.0, "mid", 700, 0.5, 0.01, 0.08)
	for i in 4: drop_(r(0.02, 0.12), r(420, 900), 0.2)
	thump(0.0, 80, 0.06, 0.4); return await bake(0.24, {"half": true})
func drop_(t: float, hz: float, g: float, ring := 0.05) -> void: lay(t, raw.sine, hz * 256.0 / R, g, {"a": 0.002, "d": ring, "bend": [[0.0, 0.75], [ring * 0.6, 1.25], [ring, 1.5]]})      # a round drop: the note goes up
func _pick(v: int) -> AudioStreamWAV: straw(0.0, 0.16, 0.5, 11, 2900); air(0.0, "mid", 1200, 0.3, 0.05, 0.11); snip(0.13 + 0.01 * v, 2600, 0.9); wood(0.131 + 0.01 * v, r(900, 1200), 0.25, 0.03); return await bake(0.3)
func _take(v: int) -> AudioStreamWAV: cloth(0.0, 0.07, 0.35); strike(0.03, [523.0, 587.0, 659.0][v], 0.12, 0.35); strike(0.03, [523.0, 587.0, 659.0][v] * 3.9, 0.03, 0.14); return await bake(0.22, {"lp": 6000.0})
func _drop(_v: int) -> AudioStreamWAV: thump(0.0, r(95, 120), 0.09, 0.8, 1.7); air(0.0, "mid", 800, 0.3, 0.002, 0.05); wood(0.07, r(260, 320), 0.18, 0.05); return await bake(0.22, {"half": true})
func _chop(v: int) -> AudioStreamWAV:
	var hz: float = [235.0, 252.0, 226.0, 262.0][v]; snip(0.0, 3400, 0.8, 0.016); air(0.0, "mid", 1500, 0.9, 0.0005, 0.035); wood(0.0, hz, 0.9, 0.13); thump(0.0, 96, 0.13, 0.9, 1.9); wood(0.004, hz * 1.49, 0.35, 0.10); grit(0.05, 0.16, 0.10, 6, 2600); return await bake(0.38, {"drive": 0.6})
func _chop_last(_v: int) -> AudioStreamWAV:
	wood(0.0, 190, 1.0, 0.2); thump(0.0, 84, 0.2, 1.0); air(0.0, "mid", 1400, 1.0, 0.0005, 0.05)
	for i in 14: snip(0.05 + 0.03 * i + r(0, 0.02), r(1500, 3200), 0.5 * (1.0 - i / 20.0), 0.02)
	return await bake(0.75, {"drive": 0.8})
func _mine(v: int) -> AudioStreamWAV:
	var hz: float = [1180.0, 1320.0, 1090.0, 1250.0][v]; stone(0.0, hz * 0.42, 1.0, 0.06); strike(0.0, hz, 0.16, 0.40); strike(0.0, hz * 2.32, 0.09, 0.22); strike(0.0, hz * 1.006, 0.15, 0.2); thump(0.0, 130, 0.06, 0.7, 1.5); air(0.0, "high", 4200, 0.35, 0.0004, 0.02); grit(0.03, 0.24, 0.22, 12, 1900); return await bake(0.42, {"drive": 0.4})
func _mine_last(_v: int) -> AudioStreamWAV:
	stone(0.0, 340, 1.0, 0.09); thump(0.0, 82, 0.2, 1.0); air(0.0, "mid", 900, 1.0, 0.001, 0.09)
	for i in 16: stone(0.06 + 0.5 * pow(rng.randf(), 1.4), r(300, 900), r(0.1, 0.4), 0.03)
	return await bake(0.8, {"drive": 0.7})
func _dig(_v: int) -> AudioStreamWAV: air(0.0, "mid", 1000, 0.8, 0.03, 0.10); grit(0.0, 0.14, 0.6, 14, 1500); thump(0.03, 84, 0.11, 0.7, 1.5); air(0.22, "low", 420, 0.6, 0.04, 0.12); grit(0.24, 0.16, 0.25, 10, 1200); return await bake(0.46, {"lp": 5200.0})
func _dig_through(_v: int) -> AudioStreamWAV:
	wood(0.0, 150, 1.0, 0.25); thump(0.0, 62, 0.35, 1.0)
	for i in 9: wood(0.05 + 0.05 * i + r(0, 0.03), r(180, 420), 0.5 * (1.0 - i / 12.0), 0.08)
	air(0.35, "low", 300, 0.9, 0.5, 1.5); air(0.35, "thin", 520, 0.35, 0.6, 1.5); return await bake(2.4, {"half": true})
func _creak(v: int) -> AudioStreamWAV:
	var t := 0.0; var s := 0.030
	while t < 0.9: wood(t, [330.0, 270.0][v] * (1.0 + 0.5 * t) * r(0.98, 1.02), 0.5 * minf(1.0, t * 3.0 + 0.2), 0.05); t += s * r(0.85, 1.2); s = maxf(0.008, s * 0.965)
	return await bake(1.05, {"lp": 3800.0})
func _fall(_v: int) -> AudioStreamWAV:
	var t := 0.0; var s := 0.07
	while t < 0.9: wood(t, 210.0 * (1.0 + t * 0.6), 0.45, 0.07); snip(t, 2200, 0.2, 0.02); t += s; s = maxf(0.02, s * 0.94)
	air(0.35, "mid", 900, 0.45, 0.85, 0.35, {"bend": [[0.0, 0.6], [0.9, 1.7]]}); straw(0.5, 0.9, 0.4, 30, 2600); var b := 1.28; thump(b, 46, 0.5, 1.6, 2.0); thump(b, 82, 0.3, 1.0); air(b, "low", 300, 1.4, 0.004, 0.35); wood(b, 120, 0.9, 0.3); straw(b, 0.8, 0.5, 30, 2400); thump(b + 0.28, 58, 0.25, 0.6)
	for i in 8: wood(b + 0.1 + r(0, 0.7), r(240, 600), r(0.08, 0.3), 0.06)
	return await bake(2.5, {"drive": 0.9})
func _break(v: int) -> AudioStreamWAV:
	for i in 7 + v * 4: wood(0.028 * i + r(0, 0.02), r(300, 900), 0.7 * (1.0 - i / 14.0), 0.06)
	thump(0.0, 100, 0.14, 0.8); air(0.0, "mid", 1300, 0.8, 0.0008, 0.07); return await bake(0.5, {"drive": 0.5})
func _plank(_v: int) -> AudioStreamWAV: wood(0.0, 410, 1.0, 0.07); wood(0.022, 388, 0.9, 0.09); snip(0.0, 3000, 0.9, 0.02); snip(0.022, 2600, 0.8, 0.02); return await bake(0.24, {"drive": 0.8})
func _push(_v: int) -> AudioStreamWAV: cloth(0.0, 0.16, 0.9, 620); thump(0.05, 72, 0.16, 0.9, 1.5); return await bake(0.34, {"half": true})

func _craft(v: int) -> AudioStreamWAV:
	for i: int in [3, 4, 2][v]: var t := i * r(0.13, 0.17); wood(t, r(460, 620), 0.7, 0.05); thump(t, 130, 0.05, 0.3)
	cloth(0.05, 0.3, 0.2, 1600); straw(0.1, 0.4, 0.2, 10, 2500); return await bake(0.72)
func _build(v: int) -> AudioStreamWAV:
	for i in 4: var t := i * 0.17 + r(0, 0.02); wood(t, [300.0, 340.0][v] * (1.0 + 0.06 * i), 0.9, 0.09); thump(t, 105, 0.09, 0.7)
	thump(0.74, 70, 0.22, 1.1); air(0.74, "mid", 700, 0.5, 0.003, 0.1); return await bake(1.05, {"drive": 0.4})
func _mend(_v: int) -> AudioStreamWAV:
	for i in 3: air(i * 0.22, "high", 2600 + 300 * i, 0.35, 0.07, 0.10)
	wood(0.66, 520, 0.6, 0.06); return await bake(0.85)
func _oil(_v: int) -> AudioStreamWAV:
	air(0.0, "mid", 1100, 0.35, 0.18, 0.25)
	for i in 3: drop_(0.08 + i * 0.13, 380.0 + 60.0 * i, 0.3, 0.06)
	return await bake(0.6, {"half": true})
func _thin(_v: int) -> AudioStreamWAV: wood(0.0, 1500, 0.6, 0.02); wood(0.07, 1240, 0.5, 0.025); snip(0.0, 3600, 0.3); return await bake(0.16)
func _learn(_v: int) -> AudioStreamWAV:
	for i in 4: reed(i * 0.14, 293.66 * [1.0, 1.1892, 1.4983, 2.0][i], 0.2 if i < 3 else 0.8, 0.30); wood(i * 0.14, 590.0 * [1.0, 1.1892, 1.4983, 2.0][i], 0.35, 0.10)
	return await bake(1.5)
func _page(_v: int) -> AudioStreamWAV: air(0.0, "high", 3300, 0.5, 0.05, 0.08, {"bend": [[0.0, 0.7], [0.12, 1.4]]}); air(0.07, "mid", 1500, 0.3, 0.02, 0.05); snip(0.11, 2700, 0.3, 0.014); return await bake(0.24, {"lp": 5200.0})
func _paper(_v: int) -> AudioStreamWAV: straw(0.0, 0.22, 0.6, 14, 3600); air(0.0, "high", 3000, 0.3, 0.06, 0.14); return await bake(0.34, {"lp": 5000.0})
func _no(_v: int) -> AudioStreamWAV: wood(0.0, 247, 0.9, 0.06); wood(0.10, 208, 0.9, 0.08); return await bake(0.24, {"half": true})
func _open(_v: int) -> AudioStreamWAV:
	wood(0.0, 380, 0.4, 0.05)
	for i in 7: wood(0.05 + i * 0.022, 420.0 + i * 24.0, 0.22, 0.03)
	cloth(0.05, 0.14, 0.3, 900); return await bake(0.34, {"half": true})
func _close(_v: int) -> AudioStreamWAV: cloth(0.0, 0.1, 0.25, 800); wood(0.10, 290, 0.9, 0.09); thump(0.10, 120, 0.09, 0.7); return await bake(0.3, {"half": true})
func _coins(v: int) -> AudioStreamWAV:
	for i in 3 + v: var t := i * 0.055 + r(0, 0.02); var hz := r(2300, 3100); strike(t, hz, 0.16, 0.5); strike(t, hz * 1.47, 0.11, 0.35); strike(t, hz * 2.09, 0.06, 0.2)
	return await bake(0.42)
func _give(_v: int) -> AudioStreamWAV: cloth(0.0, 0.12, 0.5); wood(0.1, 660, 0.35, 0.08); wood(0.19, 880, 0.35, 0.10); return await bake(0.4)
func _rot(_v: int) -> AudioStreamWAV:
	for i in 5: drop_(i * 0.06 + r(0, 0.02), r(150, 300), 0.5, 0.07)
	air(0.0, "mid", 600, 0.3, 0.05, 0.22); return await bake(0.45, {"half": true})

func _feed(_v: int) -> AudioStreamWAV: wood(0.0, 240, 0.7, 0.07); wood(0.06, 310, 0.4, 0.05); air(0.04, "low", 420, 0.8, 0.10, 0.35); _crackle(0.08, 0.5, 10, 0.5); return await bake(0.75)
func _fire(_v: int) -> AudioStreamWAV: air(0.0, "low", 330, 1.2, 0.14, 0.55, {"bend": [[0.0, 0.7], [0.2, 1.5], [0.7, 0.9]]}); air(0.02, "mid", 800, 0.4, 0.12, 0.4); _crackle(0.1, 0.8, 16, 0.45); return await bake(1.1)
func _crackle(t: float, secs: float, n: int, g: float) -> void:
	for i in n:
		var u := t + secs * rng.randf(); var q := g * pow(rng.randf(), 2.0) + 0.05; snip(u, r(1400, 4200), q, r(0.002, 0.009))
		if rng.randf() < 0.3: strike(u, r(600, 1500), 0.012, q * 0.5)
func _cook(_v: int) -> AudioStreamWAV: air(0.0, "high", 3600, 0.35, 0.06, 0.8); _crackle(0.0, 0.9, 40, 0.35); return await bake(1.0, {"lp": 5200.0})
func _ready(_v: int) -> AudioStreamWAV:
	for i in 3: wood(i * 0.11, [784.0, 988.0, 1175.0][i], 0.5, 0.16)
	air(0.0, "high", 3000, 0.15, 0.08, 0.5); return await bake(0.7)
func _torch_out(_v: int) -> AudioStreamWAV: air(0.0, "high", 3800, 0.8, 0.01, 0.6, {"bend": [[0.0, 1.2], [0.6, 0.6]]}); air(0.0, "mid", 1200, 0.5, 0.01, 0.35); return await bake(0.75, {"lp": 5000.0})
func _eat(v: int) -> AudioStreamWAV:
	for i in 3: var t := i * 0.19 + r(0, 0.03); grit(t, 0.07, 0.8, 9, 1100.0 + 200.0 * v); air(t, "mid", 620, 0.5, 0.01, 0.06)
	thump(0.62, 150, 0.07, 0.35, 0.6); return await bake(0.76, {"half": true})
func _splash(_v: int) -> AudioStreamWAV:
	air(0.0, "mid", 1100, 1.0, 0.008, 0.28); air(0.0, "high", 3000, 0.4, 0.02, 0.3); thump(0.0, 90, 0.14, 0.7)
	for i in 10: drop_(0.08 + r(0, 0.45), r(380, 1200), r(0.1, 0.35), 0.05)
	return await bake(0.8)
func _drip(v: int) -> AudioStreamWAV: drop_(0.0, [760.0, 620.0][v], 0.6, 0.07); drop_(0.10, [980.0, 840.0][v], 0.16, 0.05); return await bake(0.3, {"half": true})

func _swing(v: int) -> AudioStreamWAV: return await _whoosh([760.0, 680.0, 820.0][v], 0.2)
func _whoosh(hz: float, secs: float) -> AudioStreamWAV: air(0.0, "mid", hz, 1.0, secs * 0.5, secs * 0.55, {"bend": [[0.0, 0.6], [secs * 0.5, 1.4], [secs, 0.7]]}); air(0.0, "high", hz * 2.6, 0.2, secs * 0.5, secs * 0.4); return await bake(secs * 1.3, {"lp": 5500.0})
func _swing_spear(_v: int) -> AudioStreamWAV: return await _whoosh(1150.0, 0.13)
func _swing_axe(_v: int) -> AudioStreamWAV: return await _whoosh(620.0, 0.24)
func _swing_maul(_v: int) -> AudioStreamWAV: return await _whoosh(360.0, 0.36)
func _swing_knife(_v: int) -> AudioStreamWAV: return await _whoosh(1500.0, 0.09)
func _sling_hum(_v: int) -> AudioStreamWAV:
	for i in 5: air(i * 0.13, "mid", 520.0 + 40.0 * i, 0.5 + 0.1 * i, 0.06, 0.08)
	return await bake(0.75, {"half": true})
func _sling_go(_v: int) -> AudioStreamWAV: air(0.0, "high", 2300, 0.6, 0.004, 0.10); wood(0.0, 300, 0.5, 0.05); return await bake(0.18)
func _hit(v: int) -> AudioStreamWAV: thump(0.0, [104.0, 92.0, 112.0][v], 0.13, 1.1, 2.0); air(0.0, "mid", 800, 0.8, 0.001, 0.05); air(0.0, "low", 380, 0.7, 0.002, 0.08); return await bake(0.24, {"drive": 0.7, "half": true})
func _hit_flesh(v: int) -> AudioStreamWAV: thump(0.0, [96.0, 108.0, 88.0][v], 0.12, 1.1, 1.8); air(0.0, "mid", 620, 1.0, 0.001, 0.06); cloth(0.005, 0.08, 0.5, 1100); return await bake(0.24, {"drive": 0.5})
func _hit_hard(v: int) -> AudioStreamWAV: stone(0.0, [520.0, 610.0][v], 1.0, 0.06); wood(0.0, 260, 0.5, 0.07); thump(0.0, 120, 0.08, 0.7); return await bake(0.24, {"drive": 0.4})
func _hit_back(_v: int) -> AudioStreamWAV: thump(0.0, 84, 0.2, 1.3, 2.2); wood(0.0, 190, 0.7, 0.12); air(0.0, "mid", 700, 1.0, 0.001, 0.09); strike(0.0, 740, 0.25, 0.14); return await bake(0.38, {"drive": 0.8})
func _hit_heavy(_v: int) -> AudioStreamWAV: thump(0.0, 62, 0.34, 1.5, 2.3); air(0.0, "low", 300, 1.1, 0.002, 0.16); wood(0.0, 150, 0.7, 0.16); air(0.0, "mid", 1100, 0.7, 0.001, 0.06); return await bake(0.5, {"drive": 1.1})
func _hurt(v: int) -> AudioStreamWAV: thump(0.0, 92, 0.14, 1.0); air(0.0, "mid", 760, 0.8, 0.001, 0.06); lay(0.02, await throat(0.24, [[0.0, [250.0, 225.0][v]], [1.0, [170.0, 160.0][v]]], [[0.0, 0.0], [0.1, 1.0], [0.5, 0.7], [1.0, 0.0]], 0.35, [[620, 5.0, 1.0], [1150, 7.0, 0.4]], {"rough": 0.2}), 1.0, 0.7); return await bake(0.36, {"half": true})
func _die(_v: int) -> AudioStreamWAV:
	thump(0.25, 70, 0.3, 1.2); cloth(0.1, 0.4, 0.6, 600)
	for i in 4: reed(0.5 + i * 0.22, 220.0 * pow(2.0, -[0, 3, 5, 9][i] / 12.0), 0.25 if i < 3 else 0.9, 0.35)
	return await bake(2.3, {"half": true})
func _wake(_v: int) -> AudioStreamWAV:
	air(0.0, "mid", 900, 0.5, 0.35, 0.3)
	for i in 3: reed(0.25 + i * 0.16, 293.66 * [1.0, 1.335, 2.0][i], 0.2 if i < 2 else 0.6, 0.28)
	return await bake(1.5)
func _catch(_v: int) -> AudioStreamWAV: strike(0.0, 1318, 0.5, 0.5); strike(0.0, 1976, 0.35, 0.3); wood(0.0, 420, 0.8, 0.07); snip(0.0, 3800, 0.5); return await bake(0.55)
func _guard(v: int) -> AudioStreamWAV: wood(0.0, [215.0, 240.0][v], 1.0, 0.13); thump(0.0, 110, 0.1, 0.7); air(0.0, "mid", 1200, 0.5, 0.001, 0.03); return await bake(0.28, {"drive": 0.6})
func _stagger(_v: int) -> AudioStreamWAV: thump(0.0, 66, 0.25, 1.1); thump(0.16, 78, 0.18, 0.8); cloth(0.0, 0.35, 0.7, 700); return await bake(0.55, {"half": true})
func _empty(_v: int) -> AudioStreamWAV: air(0.0, "mid", 1300, 0.7, 0.12, 0.14); air(0.28, "mid", 800, 0.6, 0.06, 0.25); return await bake(0.65, {"half": true})
func _heart(_v: int) -> AudioStreamWAV: thump(0.0, 54, 0.14, 1.1, 1.5); thump(0.0, 108, 0.08, 0.5); thump(0.24, 48, 0.15, 0.8, 1.4); thump(0.24, 98, 0.08, 0.35); return await bake(0.5, {"half": true, "lp": 1100.0})
func _bite(_v: int) -> AudioStreamWAV: wood(0.0, 820, 0.9, 0.03); wood(0.012, 1100, 0.7, 0.03); thump(0.0, 110, 0.10, 0.9); air(0.0, "mid", 900, 0.8, 0.001, 0.06); return await bake(0.2, {"drive": 0.6})
func _clang(_v: int) -> AudioStreamWAV:
	for k: float in [1.0, 1.51, 2.02, 2.74, 3.76, 5.1]: strike(0.0, 410.0 * k, 1.5 / sqrt(k), 0.5 / k)
	wood(0.0, 300, 0.7, 0.08); air(0.0, "high", 3200, 0.5, 0.0005, 0.03); return await bake(1.6, {"drive": 0.3})
func _ting(_v: int) -> AudioStreamWAV: strike(0.0, 2093, 0.9, 0.6); strike(0.0, 2099, 0.8, 0.3); strike(0.0, 5200, 0.25, 0.2); snip(0.0, 4200, 0.25); return await bake(0.95)
func _last_off(_v: int) -> AudioStreamWAV:
	for i in 2: lay(i * 0.24, raw.sine, 1480.0 * 256.0 / R, 0.5, {"env": [[0.0, 0.0], [0.03, 1.0], [0.16, 0.9], [0.20, 0.0]] if i == 0 else [[0.0, 0.0], [0.04, 1.0], [0.55, 0.8], [0.72, 0.0]], "bend": [[0.0, 0.8], [0.08, 1.0], [0.6, 1.26]]})
	air(0.0, "high", 3000, 0.10, 0.05, 0.8); return await bake(1.0)
func _lead(_v: int) -> AudioStreamWAV:
	air(0.0, "mid", 1100, 0.3, 0.3, 0.1); drop_(0.35, 320, 0.8, 0.14); thump(0.35, 70, 0.3, 0.9)
	for i in 3: strike(0.75 + i * 0.4, 740, 0.5, 0.3 / (i + 1))
	return await bake(2.0, {"half": true})
func _hat_down(_v: int) -> AudioStreamWAV: thump(0.0, 130, 0.07, 0.6, 1.3); cloth(0.0, 0.08, 0.8, 560); return await bake(0.18, {"half": true})
func _hat_up(_v: int) -> AudioStreamWAV: cloth(0.0, 0.2, 0.7, 800); drop_(0.14, 300, 0.25, 0.08); return await bake(0.34, {"half": true})

# ------------------------------------------------------------------ the instruments: a small squeezebox, a plucked string, a row of woods, a bowl, humming
var _own := {}
func own(n: String, l: Array) -> AudioStreamWAV:
	if not _own.has(n): _own[n] = turn(l)
	return _own[n]
static func hz_(n: float) -> float: return 440.0 * pow(2.0, (n - 69.0) / 12.0)      # 69 is a', 62 d', 50 the d below
func reed(t: float, hz: float, secs: float, g: float, swell := 0.5) -> void:      # two tongues of brass, not quite together, and the bellows
	var w := own("reed", [1.0, 0.75, 0.55, 0.42, 0.30, 0.24, 0.16, 0.12, 0.09, 0.06, 0.05, 0.03]); var e := [[0.0, 0.0], [0.035, 0.75], [secs * 0.5, 0.75 + 0.35 * swell], [secs, 0.6], [secs + 0.09, 0.0]]
	for d: float in [0.9978, 1.0027]: lay(t + r(0.0, 0.006), w, hz * d * 256.0 / R, g * 0.5, {"env": e})
	air(t, "thin", minf(hz * 4.0, 2400.0), g * 0.03, 0, 0, {"env": e})
func string(t: float, n: float, g: float, ring := 1.6) -> void:  # gut, plucked with the thumb: bright at first, then round
	var hz := hz_(n); var k := clampf(1.25 - (n - 50.0) / 60.0, 0.45, 1.3); var b := own("bright", [0.6, 0.9, 1.0, 0.8, 0.7, 0.5, 0.45, 0.3, 0.3, 0.2, 0.15, 0.12]); var m := own("round", [1.0, 0.42, 0.20, 0.08, 0.04])
	lay(t, b, hz * 256.0 / R, g * 0.38, {"a": 0.0015, "d": 0.20 * k}); lay(t, m, hz * r(0.9992, 1.0008) * 256.0 / R, g * 0.8, {"a": 0.003, "d": ring * k, "bend": [[0.0, 1.006], [0.06, 1.0], [3.0, 1.0]]}); air(t, "mid", 1400, g * 0.10, 0.0006, 0.012)
func bar(t: float, n: float, g: float) -> void: var hz := hz_(n); strike(t, hz, 0.55, g * 0.8); strike(t, hz * 3.93, 0.10, g * 0.25); strike(t, hz * 9.2, 0.03, g * 0.08); strike(t, 210, 0.03, g * 0.25); air(t, "mid", 900, g * 0.07, 0.0008, 0.015)
func bowl(t: float, n: float, g: float, ring := 3.2) -> void: var hz := hz_(n); strike(t, hz, ring, g * 0.5); strike(t, hz * 1.0028, ring * 0.9, g * 0.4); strike(t, hz * 2.71, ring * 0.45, g * 0.16); strike(t, hz * 5.15, ring * 0.15, g * 0.07); air(t, "mid", 700, g * 0.05, 0.002, 0.03)
func hum(t: float, n: float, secs: float, g: float, a := 0.4, many := 3) -> void:      # mouths closed
	var hz := hz_(n); var l := []
	for k in 20: var h := hz * (k + 1); l.append((exp(-pow((h - 300.0) / 160.0, 2)) + 0.35 * exp(-pow((h - 950.0) / 260.0, 2)) + 0.03) / sqrt(k + 1.0) if h < 4200.0 else 0.0)
	var w := own("hum%d" % int(n), l); var e := [[0.0, 0.0], [a, 1.0], [maxf(a, secs * 0.75), 0.9], [maxf(a, secs), 0.6], [secs + 0.5, 0.0]]
	for i in many:
		var b := []; var u := 0.0; var p := rng.randf(); var d := r(0.995, 1.005); var v := r(4.0, 5.4)
		while u < secs + 0.6: b.append([u, d * (1.0 + 0.005 * sin(TAU * (p + u * v)))]); u += 0.08
		lay(t + r(0.0, 0.08), w, hz * 256.0 / R, g * 0.55, {"env": e, "bend": b})
	air(t, "thin", 700.0, g * 0.04, 0, 0, {"env": e})
