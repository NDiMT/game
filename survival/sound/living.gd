extends "res://sound/work.gd"
## Who lives here: beasts by name (<kind>_idle wind bite hurt die step ...), voices of the four and of Eaves (say_<who>: sounds of a mouth, never words), birds, insects, wind.
func _init() -> void:
	super(); ALL.merge({"hopkin_idle": 2, "hopkin_hurt": 1, "hopkin_die": 1, "hopkin_scream": 1, "hopkin_step": 1, "thatcher_idle": 2, "thatcher_hum": 1, "thatcher_wind": 1, "thatcher_bite": 1, "thatcher_hurt": 2, "thatcher_die": 1, "thatcher_step": 2, "thatcher_turn": 1, "thatcher_lean": 1,
		"clinker_idle": 2, "clinker_wind": 1, "clinker_bite": 1, "clinker_hurt": 2, "clinker_die": 1, "clinker_step": 2, "clinker_fold": 1, "filch_idle": 2, "filch_steal": 1, "filch_hurt": 1, "filch_die": 1, "skulk_idle": 2, "skulk_wind": 1, "skulk_bite": 1, "skulk_hurt": 2, "skulk_die": 1, "skulk_howl": 1, "skulk_step": 1,
		"bystander_idle": 1, "bystander_gone": 1, "hand_beat": 1, "hand_light": 1, "hand_sorry": 1, "nib_idle": 2, "nib_zip": 1, "nib_hurt": 1, "nib_die": 1, "attendant_idle": 1, "attendant_ring": 1, "attendant_cut": 1, "attendant_hooks": 1, "attendant_hurt": 1, "attendant_step": 2, "nib_step": 1, "dodge": 2, "slam": 1,
		"say_odile": 6, "say_barnaby": 6, "say_tuva": 6, "say_lucian": 6, "say_captain": 2, "say_sevens": 2, "say_hush": 2, "say_mark": 2, "shout": 2, "all_hands": 1, "hare": 1,
		"lark": 3, "bird": 3, "woodbird": 2, "owl": 2, "cricket": 3, "frog": 2, "bee": 1, "leaf": 2, "timber": 2, "rolling": 2,
		"wind": 1, "leaves": 1, "surf": 1, "crickets": 1, "embers": 1, "rain": 1, "below": 1})
# ------------------------------------------------------------------ beasts
func _chirp(t: float, a: float, b: float, secs: float, g: float, over := 0.15) -> void: lay(t, own("pipe", [1.0, over, 0.08, 0.03]), a * 256.0 / R, g, {"env": [[0.0, 0.0], [secs * 0.25, 1.0], [secs * 0.7, 0.8], [secs, 0.0]], "bend": [[0.0, 1.0], [secs, b / a]]})
func _hopkin_idle(v: int) -> AudioStreamWAV:
	for i in 2 + v: _chirp(i * 0.11, 1250, 1600, 0.05, 0.4, 0.3)
	air(0.0, "high", 2600, 0.12, 0.02, 0.1); return await bake(0.42, {"lp": 5000.0})      # it grinds its teeth, pleased
func _hopkin_hurt(_v: int) -> AudioStreamWAV: _chirp(0.0, 2100, 1300, 0.14, 0.7, 0.5); return await bake(0.2)
func _hopkin_die(_v: int) -> AudioStreamWAV: _chirp(0.0, 2000, 900, 0.3, 0.7, 0.5); thump(0.28, 130, 0.08, 0.6); return await bake(0.45)
func _hopkin_scream(_v: int) -> AudioStreamWAV: lay(0.0, await throat(0.7, [[0.0, 700.0], [0.15, 1050.0], [0.6, 980.0], [1.0, 620.0]], [[0.0, 0.0], [0.08, 1.0], [0.7, 0.9], [1.0, 0.0]], 0.3, [[1500, 4.0, 1.0], [2900, 6.0, 0.5]], {"rough": 0.3}), 1.0, 0.9); return await bake(0.75)
func _hopkin_step(_v: int) -> AudioStreamWAV: thump(0.0, 120, 0.05, 0.6); straw(0.0, 0.06, 0.25, 5); return await bake(0.12, {"half": true})
func _big(secs: float, a: float, b: float, br: float, f1 := 330.0, rough := 0.35, flap := [0.0, 0.0]) -> AudioStreamWAV: return await throat(secs, [[0.0, a], [0.4, (a + b) * 0.55], [1.0, b]], [[0.0, 0.0], [0.15, 0.9], [0.6, 1.0], [1.0, 0.0]], br, [[f1, 4.0, 1.0], [f1 * 2.5, 5.0, 0.5], [2100.0, 5.0, 0.08]], {"rough": rough, "sub": 0.3, "flap": flap, "drive": 1.3})
func _thatcher_idle(v: int) -> AudioStreamWAV: lay(0.0, await _big(0.8, [74.0, 66.0][v], 60, 0.25, 280), 1.0, 0.7); straw(0.1, 0.8, 0.14, 14, 2400); return await bake(1.0, {"half": true})
func _thatcher_hum(_v: int) -> AudioStreamWAV: hum(0.0, 38.0, 5.2, 0.6, 1.4, 3); hum(0.3, 45.0, 4.6, 0.2, 1.6, 2); straw(0.5, 4.5, 0.05, 20, 2200); return await bake(6.0, {"half": true, "lp": 2400.0})
func _thatcher_wind(_v: int) -> AudioStreamWAV: lay(0.0, await _big(0.9, 62, 118, 0.3, 300, 0.4), 1.0, 1.0); straw(0.0, 0.8, 0.3, 26, 2600); return await bake(0.95)
func _thatcher_bite(_v: int) -> AudioStreamWAV: thump(0.0, 54, 0.4, 1.5, 2.2); thump(0.0, 96, 0.25, 0.9); air(0.0, "low", 300, 1.2, 0.002, 0.2); straw(0.0, 0.3, 0.5, 20, 2400); grit(0.04, 0.3, 0.3); return await bake(0.65, {"drive": 1.0})
func _thatcher_hurt(v: int) -> AudioStreamWAV: lay(0.0, await _big(0.45, [150.0, 138.0][v], 84, 0.3, 420, 0.5), 1.0, 1.0); straw(0.0, 0.25, 0.4, 14); return await bake(0.5)
func _thatcher_die(_v: int) -> AudioStreamWAV: lay(0.0, await _big(1.5, 120, 46, 0.4, 340, 0.5), 1.0, 0.9); thump(1.25, 44, 0.5, 1.4); straw(1.2, 0.8, 0.5, 34, 2400); return await bake(2.2, {"half": true})
func _thatcher_step(_v: int) -> AudioStreamWAV: thump(0.0, r(48, 56), 0.2, 1.2, 1.6); air(0.0, "low", 260, 0.7, 0.004, 0.1); straw(0.0, 0.2, 0.25, 9, 2400); return await bake(0.36, {"half": true})
func _thatcher_turn(_v: int) -> AudioStreamWAV: air(0.0, "mid", 520, 0.9, 0.7, 0.9); straw(0.0, 1.5, 0.25, 30, 2500); return await bake(1.8)
func _thatcher_lean(_v: int) -> AudioStreamWAV: return await _creak(1)
func _clinker_idle(v: int) -> AudioStreamWAV:
	for i in 5 + v * 2: stone(i * 0.075 + r(0, 0.02), r(700, 1000), 0.5 * r(0.5, 1.0), 0.03)
	return await bake(0.65)
func _clinker_wind(_v: int) -> AudioStreamWAV:
	for i in 12: stone(0.6 * pow(i / 12.0, 0.7), 500.0 + 40.0 * i, 0.2 + 0.05 * i, 0.03)
	return await bake(0.7)
func _clinker_bite(_v: int) -> AudioStreamWAV: stone(0.0, 430, 1.1, 0.07); stone(0.02, 620, 0.9, 0.05); thump(0.0, 100, 0.12, 0.9); return await bake(0.28, {"drive": 0.7})
func _clinker_hurt(v: int) -> AudioStreamWAV: stone(0.0, [900.0, 820.0][v], 1.0, 0.08); strike(0.0, 1900, 0.18, 0.3); grit(0.02, 0.2, 0.3); return await bake(0.34)
func _clinker_die(_v: int) -> AudioStreamWAV:
	for i in 22: stone(0.9 * pow(rng.randf(), 1.2), r(300, 1000), r(0.2, 0.8), 0.05)
	thump(0.1, 76, 0.2, 0.9); grit(0.2, 0.9, 0.3, 24); return await bake(1.3)
func _clinker_step(_v: int) -> AudioStreamWAV: stone(0.0, r(560, 760), 0.6, 0.035); return await bake(0.1)
func _clinker_fold(_v: int) -> AudioStreamWAV:
	stone(0.0, 360, 0.5, 0.05)
	for i in 6: stone(0.05 + i * 0.05, 400.0 - i * 15.0, 0.3, 0.03)
	stone(0.38, 250, 1.1, 0.10); thump(0.38, 96, 0.12, 0.8); return await bake(0.62, {"half": true})
func _filch_idle(v: int) -> AudioStreamWAV:
	for i in 2: lay(i * 0.16, await throat(0.11, [[0.0, 420.0 + 60.0 * v], [1.0, 520.0 - 90.0 * i]], [[0.0, 0.0], [0.2, 1.0], [1.0, 0.0]], 0.4, [[900, 5.0, 1.0], [1900, 6.0, 0.6]], {"rough": 0.3}), 1.0, 0.7)
	return await bake(0.34, {"half": true})
func _filch_steal(_v: int) -> AudioStreamWAV:
	for i in 2: air(i * 0.17, "mid", 1000, 0.7, 0.004, 0.05); lay(i * 0.17, await throat(0.07, [[0.0, 380.0], [1.0, 300.0]], [[0.0, 0.0], [0.15, 1.0], [1.0, 0.0]], 0.7, [[800, 4.0, 1.0], [1700, 5.0, 0.6]]), 1.0, 0.5)
	return await bake(0.3, {"half": true})
func _filch_hurt(_v: int) -> AudioStreamWAV: lay(0.0, await throat(0.2, [[0.0, 800.0], [1.0, 480.0]], [[0.0, 0.0], [0.1, 1.0], [1.0, 0.0]], 0.3, [[1200, 4.0, 1.0], [2300, 6.0, 0.5]], {"rough": 0.4}), 1.0, 0.9); return await bake(0.24)
func _filch_die(_v: int) -> AudioStreamWAV:
	lay(0.0, await throat(0.5, [[0.0, 760.0], [1.0, 260.0]], [[0.0, 0.0], [0.1, 1.0], [0.6, 0.6], [1.0, 0.0]], 0.4, [[1000, 4.0, 1.0], [2100, 6.0, 0.5]], {"rough": 0.4}), 1.0, 0.9)
	for i in 5: strike(0.35 + r(0, 0.3), r(1800, 3000), 0.15, 0.25)
	return await bake(0.85)
func _skulk_idle(v: int) -> AudioStreamWAV: lay(0.0, await _big(0.7, [96.0, 84.0][v], 78, 0.35, 420, 0.5, [27.0, 0.6]), 1.0, 0.8); return await bake(0.75, {"half": true})
func _skulk_wind(_v: int) -> AudioStreamWAV: lay(0.0, await _big(0.6, 82, 168, 0.3, 480, 0.5, [31.0, 0.5]), 1.0, 1.0); return await bake(0.62)
func _skulk_bite(_v: int) -> AudioStreamWAV: wood(0.0, 700, 0.9, 0.03); wood(0.015, 930, 0.8, 0.03); lay(0.0, await _big(0.22, 180, 120, 0.3, 560, 0.4), 1.0, 0.8); return await bake(0.28, {"drive": 0.6})
func _skulk_hurt(v: int) -> AudioStreamWAV: lay(0.0, await throat(0.28, [[0.0, [420.0, 380.0][v]], [0.3, 560.0], [1.0, 300.0]], [[0.0, 0.0], [0.1, 1.0], [0.5, 0.7], [1.0, 0.0]], 0.25, [[780, 5.0, 1.0], [1500, 6.0, 0.5]], {"rough": 0.3}), 1.0, 0.9); return await bake(0.3)
func _skulk_die(_v: int) -> AudioStreamWAV: lay(0.0, await throat(0.9, [[0.0, 420.0], [1.0, 130.0]], [[0.0, 0.0], [0.1, 1.0], [0.5, 0.6], [1.0, 0.0]], 0.35, [[620, 5.0, 1.0], [1200, 6.0, 0.4]], {"rough": 0.4}), 1.0, 0.9); thump(0.75, 76, 0.2, 0.9); return await bake(1.1)
func _howl1(t: float, k: float, g: float) -> void: lay(t, await throat(2.2, [[0.0, 210.0 * k], [0.18, 330.0 * k], [0.55, 345.0 * k], [0.8, 300.0 * k], [1.0, 225.0 * k]], [[0.0, 0.0], [0.15, 0.8], [0.6, 1.0], [1.0, 0.0]], 0.18, [[430, 6.0, 1.0], [900, 7.0, 0.35]], {"rough": 0.05}), 1.0, g)
func _skulk_howl(_v: int) -> AudioStreamWAV: await _howl1(0.0, 1.0, 0.8); await _howl1(0.62, 0.84, 0.55); var d := await bake(3.1, {"half": true, "lp": 2200.0}); var h := await hall(d, 4.2, 1500.0, 0.8, true); lay(0.0, d, 1.0, 0.45); lay(0.0, h, 1.0, 0.7); return await bake(4.4, {"half": true})
func _skulk_step(_v: int) -> AudioStreamWAV: thump(0.0, 96, 0.05, 0.6); return await bake(0.1, {"half": true})
func _bystander_idle(_v: int) -> AudioStreamWAV: hum(0.0, 57.0, 0.5, 0.5, 0.15, 1); return await bake(1.0, {"half": true})
func _bystander_gone(_v: int) -> AudioStreamWAV: air(0.0, "mid", 700, 0.9, 0.002, 0.07); drop_(0.02, 260, 0.6, 0.10); drop_(0.20, 520, 0.2, 0.05); return await bake(0.35, {"half": true})
func _hand_beat(_v: int) -> AudioStreamWAV: return await beat_(1.0)
func beat_(g: float) -> AudioStreamWAV: thump(0.0, 41, 0.9, 1.6 * g, 1.5); thump(0.0, 82, 0.5, 0.8, 1.3); thump(0.0, 123, 0.35, 0.4, 1.2); air(0.0, "low", 180, 0.7, 0.01, 0.5); return await bake(1.3, {"half": true, "lp": 1500.0, "drive": 0.8})
func _hand_light(_v: int) -> AudioStreamWAV:
	for i in 4: bowl(i * 0.20, [81.0, 77.0, 79.0, 76.0][i], 0.5, 1.4)
	return await bake(2.2)      # five steps, the fifth is missing
func _hand_sorry(_v: int) -> AudioStreamWAV:
	for i in 4: lay(i * 0.13, raw.sine, hz_([76.0, 74.0, 71.0, 67.0][i]) * 256.0 / R, 0.4, {"env": [[0.0, 0.0], [0.04, 1.0], [0.25, 0.5], [0.5, 0.0]], "bend": [[0.0, 1.0], [0.5, 0.88]]})
	return await bake(1.0)
func _nib_idle(v: int) -> AudioStreamWAV:
	for i in 3: _chirp(i * 0.07, [3100.0, 2800.0][v], 3500, 0.035, 0.4)
	return await bake(0.26)
func _nib_zip(_v: int) -> AudioStreamWAV: _chirp(0.0, 1800, 4200, 0.10, 0.5); air(0.0, "high", 4000, 0.4, 0.03, 0.08); return await bake(0.15)
func _nib_hurt(_v: int) -> AudioStreamWAV: _chirp(0.0, 3800, 2200, 0.08, 0.6); return await bake(0.11)
func _nib_die(_v: int) -> AudioStreamWAV: _chirp(0.0, 3600, 1100, 0.22, 0.6); return await bake(0.27)
func _attendant_ring(_v: int) -> AudioStreamWAV: strike(0.0, 1245, 1.9, 0.5); strike(0.0, 1250, 1.7, 0.35); strike(0.0, 3120, 0.6, 0.18); strike(0.0, 5900, 0.2, 0.08); wood(0.0, 480, 0.2, 0.02); return await bake(2.0)
func _attendant_cut(_v: int) -> AudioStreamWAV: strike(0.0, 1245, 1.9, 0.5); strike(0.0, 3120, 0.6, 0.2); return await bake(0.16)
func _attendant_hooks(_v: int) -> AudioStreamWAV:
	for i in 9: strike(i * 0.07 + r(0, 0.03), r(1900, 2900), 0.06, r(0.2, 0.5))
	air(0.0, "high", 2600, 0.3, 0.2, 0.5); return await bake(0.85)
func _attendant_idle(_v: int) -> AudioStreamWAV:
	cloth(0.0, 0.6, 0.8, 480)
	for i in 3: drop_(0.2 + i * 0.22, r(500, 800), 0.12)
	return await bake(1.1, {"half": true})
func _attendant_hurt(_v: int) -> AudioStreamWAV: cloth(0.0, 0.2, 1.0, 520); thump(0.0, 84, 0.14, 0.9); return await bake(0.34, {"half": true})

func _attendant_step(v: int) -> AudioStreamWAV: cloth(0.0, 0.14, 0.7, 420); thump(0.05, [78.0, 72.0][v], 0.12, 0.8, 1.4); strike(0.03, r(1900, 2400), 0.07, 0.12); return await bake(0.3, {"half": true})      # a heavy coat with hooks in it
func _nib_step(_v: int) -> AudioStreamWAV: straw(0.0, 0.05, 0.4, 4, 3800); return await bake(0.08)
func _dodge(v: int) -> AudioStreamWAV: cloth(0.0, 0.15, 0.9, [760.0, 680.0][v]); straw(0.05, 0.1, 0.25, 6, 2600); thump(0.13, 92, 0.07, 0.6, 1.4); return await bake(0.27)
func _slam(_v: int) -> AudioStreamWAV:
	thump(0.0, 58, 0.35, 1.4, 2.2); wood(0.0, 170, 0.9, 0.2); air(0.0, "low", 320, 1.0, 0.002, 0.2)
	for i in 6: stone(r(0.05, 0.4), r(300, 800), 0.25, 0.04)
	return await bake(0.7, {"drive": 0.9})

# ------------------------------------------------------------------ mouths
const VOWELS := [[620, 1080], [480, 1650], [400, 850], [330, 2050], [560, 1350], [440, 1000]]
func _word(v: int, hz: float, size: float, br: float, rough: float, secs: float, lift := 0.0) -> AudioStreamWAV:
	var a: Array = VOWELS[v % 6]; var b: Array = VOWELS[(v * 5 + 2) % 6]; var lips: bool = v % 3 != 1; var up := r(0.96, 1.14)
	var f1 := [[0.0, 260.0 * size if lips else a[0] * size], [0.22, a[0] * size], [1.0, lerpf(a[0], b[0], 0.45) * size]]; var f2 := [[0.0, (900.0 if v % 2 else 1700.0) * size], [0.25, a[1] * size], [1.0, lerpf(a[1], b[1], 0.45) * size]]
	lay(0.012, await throat(secs, [[0.0, hz * 0.97], [0.4, hz * up], [1.0, hz * (0.9 + lift)]], [[0.0, 0.0], [0.15, 0.85], [0.55, 0.8], [1.0, 0.0]], br, [[f1, 5.0, 1.0], [f2, 7.0, 0.42], [2500.0 * size, 7.0, 0.10]], {"rough": rough, "drive": 0.9}), 1.0, 0.9)
	if v % 3 == 1: air(0.0, "high", 3300, 0.05, 0.015, 0.05)
	elif v % 3 == 2: air(0.0, "mid", 1700, 0.07, 0.001, 0.018)
	return await bake(secs + 0.03, {"lp": 3200.0, "hp": 100.0, "half": true})
func _say_odile(v: int) -> AudioStreamWAV: return await _word(v, 172.0, 1.06, 0.14, 0.05, r(0.16, 0.26), -0.06)      # low for a woman, dry, never in a hurry
func _say_barnaby(v: int) -> AudioStreamWAV: return await _word(v, 116.0, 0.94, 0.42, 0.10, r(0.10, 0.16), 0.08)      # quick and out of breath, in the beard
func _say_tuva(v: int) -> AudioStreamWAV: return await _word(v, 142.0, 0.98, 0.28, 0.22, r(0.10, 0.15), -0.10)      # short, from the chest
func _say_lucian(v: int) -> AudioStreamWAV: return await _word(v, 132.0, 1.02, 0.15, 0.03, r(0.20, 0.34), 0.06 if v % 2 else 0.24)      # smooth, and up at the end like a bill
func _say_captain(v: int) -> AudioStreamWAV:
	var l: Array = []
	for i in 3: l.append(await _word(i + v, 118, 1.0, 0.2, 0.1, 0.2))
	wood(0.0, 900, 0.5, 0.02); air(0.0, "mid", 1200, 0.10, 0.02, 1.1)
	for i in 3: lay(0.1 + i * 0.24, l[i], 1.0, 0.8)
	wood(0.95, 700, 0.5, 0.02); return await bake(1.05, {"half": true, "hp": 420.0, "drive": 1.6, "lp": 2600.0})      # out of a tube in a wall
func _say_sevens(v: int) -> AudioStreamWAV:
	var l: Array = []
	for i in 3: l.append(await _word(i * 2 + v, 205, 1.14, 0.25, 0.06, 0.17)); l.append(await _word(i + v, 112, 0.98, 0.25, 0.1, 0.18))
	for i in 3: lay(i * 0.20, l[i * 2], 1.0, 0.7); lay(0.11 + i * 0.21, l[i * 2 + 1], 1.0, 0.7)
	return await bake(0.85, {"half": true})
func _say_hush(v: int) -> AudioStreamWAV:
	for i in 3: hum(i * 0.42, [[69.0, 66.0, 62.0], [66.0, 69.0, 64.0]][v][i], 0.34, 0.5, 0.08, 1)
	return await bake(1.9, {"half": true})
func _say_mark(v: int) -> AudioStreamWAV:
	var l: Array = []
	for i in 2: l.append(await _word(i * 2 + 2 + v, 82, 0.88, 0.3, 0.2, 0.3, -0.08))
	for i in 2: lay(i * 0.42, l[i], 1.0, 0.9)
	return await bake(0.85, {"half": true})
func _shout(v: int) -> AudioStreamWAV: lay(0.0, await throat(0.5, [[0.0, [190.0, 170.0][v]], [0.3, [330.0, 290.0][v]], [1.0, 240.0]], [[0.0, 0.0], [0.1, 1.0], [0.7, 0.9], [1.0, 0.0]], 0.2, [[680, 4.0, 1.0], [1150, 5.0, 0.6], [2700, 5.0, 0.2]], {"rough": 0.15, "drive": 1.6}), 1.0, 1.0); return await bake(0.55)
func _all_hands(_v: int) -> AudioStreamWAV: var a := await _shout(0); var b := await _shout(1); lay(0.0, a, 0.9, 0.8); lay(0.34, b, 1.12, 1.0); return await bake(0.95)
func _hare(_v: int) -> AudioStreamWAV: return await _hopkin_scream(0)

# ------------------------------------------------------------------ air, birds, insects
func _lark(v: int) -> AudioStreamWAV:
	var a: float = [2400.0, 2700.0, 2200.0][v]
	for i in 9 + v * 2: var up := i % 2 == 0; _chirp(i * 0.085 + r(0, 0.01), a * (1.0 if up else 1.2599), a * (1.03 if up else 1.22), 0.07, 0.35 * sin(PI * (i + 1) / (11.0 + v * 2)))
	return await bake(1.25)      # larks made of two notes
func _bird(v: int) -> AudioStreamWAV:
	for i: int in [3, 2, 4][v]: _chirp(i * [0.18, 0.3, 0.12][v], [1900.0, 1500.0, 2900.0][v] * (1.0 - 0.08 * i), [2300.0, 1450.0, 2500.0][v], [0.12, 0.24, 0.07][v], 0.4)
	return await bake(0.8)
func _woodbird(v: int) -> AudioStreamWAV:
	for i in 2: lay(i * 0.5, own("flute", [1.0, 0.05, 0.12]), [740.0, 622.0][v] * (1.0 - 0.16 * i) * 256.0 / R, 0.4, {"env": [[0.0, 0.0], [0.06, 1.0], [0.3, 0.7], [0.42, 0.0]]})
	return await bake(1.1, {"half": true})
func _owl(v: int) -> AudioStreamWAV:
	for i in 3: lay([0.0, 0.5, 0.72][i], own("flute", [1.0, 0.05, 0.12]), [330.0, 294.0][v] * 256.0 / R, [0.5, 0.35, 0.5][i], {"env": [[0.0, 0.0], [0.07, 1.0], [0.16 if i == 1 else 0.34, 0.6], [0.24 if i == 1 else 0.5, 0.0]], "bend": [[0.0, 0.94], [0.1, 1.0], [0.5, 0.95]]})
	air(0.0, "thin", 700, 0.08, 0.2, 1.0); return await bake(1.4, {"half": true})
func _cricket(v: int) -> AudioStreamWAV:
	for k in 3:
		for i in 4: _chirp(k * 0.42 + i * 0.034, [4300.0, 4650.0, 4050.0][v], [4300.0, 4650.0, 4050.0][v], 0.026, 0.3, 0.02)
	return await bake(1.2)
func _frog(v: int) -> AudioStreamWAV:
	for i in 2 + v: lay(i * 0.24, await throat(0.15, [[0.0, 150.0 + 30.0 * v], [1.0, 185.0 + 30.0 * v]], [[0.0, 0.0], [0.3, 1.0], [1.0, 0.0]], 0.1, [[620, 7.0, 1.0], [1700, 7.0, 0.4]], {"flap": [52.0, 0.8]}), 1.0, 0.7)
	return await bake(0.95, {"half": true})
func _bee(_v: int) -> AudioStreamWAV: lay(0.0, own("reed", [1.0, 0.75, 0.55, 0.42, 0.30, 0.24, 0.16, 0.12, 0.09, 0.06, 0.05, 0.03]), 196.0 * 256.0 / R, 0.4, {"env": [[0.0, 0.0], [0.6, 0.5], [1.1, 1.0], [1.5, 0.4], [2.2, 0.0]], "bend": [[0.0, 1.06], [0.9, 1.1], [1.2, 0.95], [2.2, 0.9]]}); return await bake(2.3, {"half": true})
func _leaf(_v: int) -> AudioStreamWAV: straw(0.0, 0.7, 0.4, 24, 2600); air(0.0, "mid", 1500, 0.3, 0.3, 0.5); return await bake(1.0)
func _timber(_v: int) -> AudioStreamWAV: return await _creak(_v)
func _rolling(_v: int) -> AudioStreamWAV:
	var t := 0.0; var s := 0.09
	while t < 1.3: stone(t, r(380, 620), 0.5 * (1.0 - t / 1.8), 0.04); t += s * r(0.8, 1.25); s *= 1.13 if t > 0.5 else 0.97
	return await bake(1.7)      # a stone that rolls and then stops
func _swell(n: int, secs: float, low: float, turns := 1.0) -> Array:
	var e := []; var p := rng.randf()
	for i in n + 1: e.append([secs * i / n + (0.02 if i == n else 0.0), low + (1.0 - low) * (0.5 + 0.5 * sin(TAU * (p + turns * i / n)))])
	return e      # comes back to where it began: for loops
func _loop(l: Array, secs: float, o := {}) -> AudioStreamWAV:
	for x: Array in l: air(0.0, x[0], x[1], x[2], 0, 0, {"env": _swell(16, secs + 0.8, x[3], x[4])})
	return await bake(secs, {"half": true, "loop": true, "seam": 0.7}.merged(o, true))
func _wind(_v: int) -> AudioStreamWAV: return await _loop([["low", 300.0, 0.6, 0.35, 1.0], ["mid", 560.0, 0.35, 0.2, 2.0], ["thin", 820.0, 0.12, 0.0, 3.0]], 8.0)
func _leaves(_v: int) -> AudioStreamWAV: return await _loop([["mid", 1700.0, 0.4, 0.15, 2.0], ["high", 2900.0, 0.3, 0.1, 1.0], ["low", 420.0, 0.2, 0.3, 1.0]], 8.0)
func _surf(_v: int) -> AudioStreamWAV: return await _loop([["low", 340.0, 0.6, 0.15, 2.0], ["mid", 900.0, 0.5, 0.02, 2.0], ["high", 2600.0, 0.12, 0.0, 2.0]], 9.0)
func _rain(_v: int) -> AudioStreamWAV:
	for i in 90: snip(r(0.0, 5.9), r(1500, 4000), r(0.05, 0.3), 0.01)
	return await _loop([["high", 3000.0, 0.35, 0.8, 1.0], ["mid", 1300.0, 0.25, 0.7, 1.0]], 6.0, {"half": false, "lp": 5000.0})
func _below(_v: int) -> AudioStreamWAV: return await _loop([["low", 130.0, 0.8, 0.4, 1.0], ["thin", 246.0, 0.25, 0.0, 2.0], ["thin", 392.0, 0.12, 0.0, 3.0]], 9.0)
func _embers(_v: int) -> AudioStreamWAV: _crackle(0.0, 5.9, 60, 0.9); return await _loop([["low", 260.0, 0.35, 0.5, 2.0], ["mid", 620.0, 0.10, 0.4, 3.0]], 6.0, {"half": false})
func _crickets(_v: int) -> AudioStreamWAV:
	for k in 17:
		for i in 3:
			_chirp(k * 0.4 + i * 0.036, 4100, 4100, 0.026, 0.10, 0.0)
			if k % 2: _chirp(k * 0.4 + 0.21 + i * 0.03, 4700, 4700, 0.022, 0.05, 0.0)
	return await _loop([["low", 260.0, 0.05, 0.5, 1.0]], 6.8, {"half": false, "seam": 0.05})
