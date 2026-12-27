extends "res://sound/hits.gd"
## Recipes of the monsters. A voice is a throat (forge.gd) of its own size; nothing here speaks, giggles or barks like a pet.
func _init() -> void:
	super(); ALL.merge({
		"hound_pant": 2, "hound_growl": 2, "hound_snap": 3, "hound_yelp": 2, "claw": 4,
		"slime_drag": 3, "slime_heave": 2, "slime_lunge": 2, "slime_burst": 2,
		"bats_shriek": 3, "wing": 4, "bats_stir": 2,
		"imp_gasp": 2, "imp_wheeze": 2, "sack": 2,
		"watcher_hum": 1, "watcher_loose": 2, "watcher_out": 1,
		"boulder_curl": 1, "boulder_roll": 1, "tread": 3, "boulder_crash": 1,
		"clerk_scrape": 1, "clerk_breath": 2, "clerk_lift": 1, "clerk_stamp": 2,
		"hollow_groan": 3, "hollow_draw": 2, "rattle": 3, "hollow_die": 2,
		"it_breath": 2, "it_roar": 2, "it_jaws": 2, "it_suck": 1, "it_heave": 2, "it_retch": 1, "robe": 2, "root": 2})

func breath(t: float, secs: float, hz: float, g: float, inward := false, wet := 0.0) -> void:      # in is brighter and swells, out is darker and sinks
	var e := [[0.0, 0.0], [secs * 0.25, 0.7], [secs * 0.7, 1.0], [secs, 0.0]] if inward else [[0.0, 0.0], [secs * 0.12, 1.0], [secs * 0.5, 0.55], [secs, 0.0]]
	var b := [[0.0, 0.8], [secs * 0.8, 1.25], [secs, 1.2]] if inward else [[0.0, 1.15], [secs * 0.3, 1.0], [secs, 0.75]]; var k := 1.25 if inward else 1.0
	air(t, "thin", hz * k, g * 0.4, 0, 0, {"env": e, "bend": b}); air(t, "thin", hz * 2.3 * k, g * 0.28, 0, 0, {"env": e, "bend": b}); air(t, "mid", hz * 1.15 * k, g * 0.7, 0, 0, {"env": e, "bend": b}); air(t, "mid", hz * 3.4 * k, g * 0.24, 0, 0, {"env": e})
	if wet > 0.0: lay(t, raw.meat, 1.5, g * wet, {"env": e, "from": rng.randf() * 0.4})

# ------------------------------------------------------------------ the Flayed Hound: no lips, so the breath whistles over teeth
func _hound_pant(_v: int) -> AudioStreamWAV: for_pant(0.0); for_pant(0.46); return await bake(0.95, {"lp": 6500.0, "hp": 160.0})
func for_pant(t: float) -> void: breath(t, r(0.17, 0.2), r(1000, 1150), 0.6, true, 0.1); breath(t + 0.22, r(0.2, 0.24), r(620, 740), 0.9, false, 0.25); grains(t + 0.24, t + 0.4, 4, 1200, 2600, 0.05)
func _hound_growl(_v: int) -> AudioStreamWAV:
	var f := r(68, 76); var a := await throat(1.05, [[0.0, f], [0.5, f * 1.15], [1.0, f * 1.55]], [[0.0, 0.0], [0.12, 0.5], [0.75, 0.9], [0.95, 1.0], [1.0, 0.0]], 0.34, [[460, 3.5, 0.8], [1200, 4.5, 1.1], [2600, 5.0, 0.9]], {"rough": 0.4, "sub": 0.45, "flap": [27.0, 0.65], "drive": 1.6})
	lay(0.0, a, 1.0, 0.8); lay(0.0, a, 0.71, 0.5, {"h": 0.85, "d": 0.4}); breath(0.0, 1.0, 900, 0.16, true, 0.3); return await bake(1.05, {"lp": 7000.0, "hp": 80.0, "drive": 0.8})
func _hound_snap(_v: int) -> AudioStreamWAV:                      # torn out of the chest, then teeth on teeth
	var f := r(150, 185); var a := await throat(0.36, [[0.0, f], [0.18, f * 1.75], [1.0, f * 0.62]], [[0.0, 0.0], [0.06, 1.0], [0.5, 0.8], [1.0, 0.0]], 0.42, [[[[0.0, 520], [0.25, 1050], [1.0, 480]], 3.0, 1.0], [[[0.0, 1300], [0.25, 1900], [1.0, 1200]], 4.0, 0.9], [3100, 5.0, 0.5]], {"rough": 0.5, "sub": 0.5, "drive": 2.6})
	lay(0.0, a, 1.0, 0.9); lay(0.004, a, 0.66, 0.6); thud(0.0, 120, 0.3, 0.08); squelch(0.02, 0.3, 0, 0.1); bone(0.2, 1500, 0.5); bone(0.212, 1150, 0.7); lay(0.212, raw.wood, 3.4, 0.3); return await bake(0.56, {"lp": 8000.0, "drive": 1.0, "hp": 90.0})
func _hound_yelp(_v: int) -> AudioStreamWAV:
	var f := r(330, 390); var a := await throat(0.42, [[0.0, f * 0.8], [0.2, f * 1.7], [1.0, f * 0.7]], [[0.0, 0.0], [0.08, 1.0], [0.4, 0.55], [1.0, 0.0]], 0.35, [[950, 4.0, 1.0], [1750, 5.0, 0.8], [2900, 6.0, 0.4]], {"rough": 0.22, "sub": 0.2, "drive": 1.4})
	lay(0.0, a, 0.8, 0.9); breath(0.2, 0.4, 700, 0.3); return await bake(0.62, {"lp": 6500.0, "hp": 140.0})
func _claw(_v: int) -> AudioStreamWAV:
	for i in 3: var t := i * r(0.006, 0.016); lay(t, raw.stone, r(0.9, 1.6), r(0.3, 0.6)); bone(t, r(1500, 2300), r(0.2, 0.5))
	thud(0.004, 125, 0.22, 0.05); air(0.02, "mid", 2600, 0.08, 0.01, 0.05); return await bake(0.15, {"lp": 8500.0, "hp": 110.0})

# ------------------------------------------------------------------ the Bloat: too much meat in one skin
func _slime_drag(_v: int) -> AudioStreamWAV:
	var e := [[0.0, 0.0], [0.12, 0.8], [0.3, 1.0], [0.55, 0.35], [0.8, 0.0]]; lay(0.0, raw.meat, r(0.5, 0.62), 1.0, {"env": e, "from": rng.randf() * 0.4}); lay(0.0, raw.meat, r(1.1, 1.4), 0.4, {"env": e, "from": rng.randf() * 0.4}); air(0.0, "mid", 950, 0.35, 0, 0, {"env": e}); air(0.0, "low", 240, 0.5, 0, 0, {"env": e}); grains(0.1, 0.7, 12, 700, 2200, 0.12); return await bake(0.82, {"lp": 4500.0, "hp": 90.0})
func _slime_heave(_v: int) -> AudioStreamWAV:                     # several chests fill, one after the other
	var a := await throat(0.85, [[0.0, 74], [0.6, 96], [1.0, 128]], [[0.0, 0.0], [0.2, 0.5], [0.85, 1.0], [1.0, 0.0]], 0.5, [[340, 3.0, 0.8], [820, 4.0, 1.0], [2000, 5.0, 0.5]], {"rough": 0.55, "sub": 0.5, "flap": [13.0, 0.75], "drive": 1.4})
	lay(0.0, a, 0.8, 0.8); lay(0.05, a, 1.13, 0.4); breath(0.0, 0.7, 640, 0.3, true, 0.8)
	for i in 7: drop(r(0.1, 0.7), r(140, 330), r(0.1, 0.26), r(0.03, 0.06))
	return await bake(1.07, {"lp": 5000.0, "drive": 0.7})
func _slime_lunge(_v: int) -> AudioStreamWAV: squelch(0.0, 1.0, 6, 0.24); squelch(0.09, 0.8, 6, 0.2); thud(0.0, 84, 0.9, 0.17); thud(0.09, 110, 0.6, 0.12); breath(0.0, 0.3, 420, 0.6, false, 0.6); return await bake(0.5, {"lp": 5500.0, "drive": 0.9})
func _slime_burst(_v: int) -> AudioStreamWAV:
	thud(0.0, 66, 1.1, 0.25); squelch(0.0, 1.0, 8, 0.4); lay(0.0, raw.meat, 0.45, 0.9, {"d": 0.6}); lay(0.05, raw.meat, 2.1, 0.5, {"a": 0.05, "d": 0.7}); air(0.02, "mid", 1700, 0.3, 0.02, 0.5); breath(0.1, 0.8, 380, 0.5)
	for i in 8: bone(0.02 + 0.5 * pow(rng.randf(), 1.5), r(420, 900), r(0.1, 0.4))
	return await bake(1.05, {"lp": 5500.0, "drive": 0.9})

# ------------------------------------------------------------------ Wretches: a child's size, an old man's throat
func _bats_shriek(_v: int) -> AudioStreamWAV:
	var f := r(540, 680); var a := await throat(0.5, [[0.0, f * 0.7], [0.2, f * 1.35], [0.7, f * 1.1], [1.0, f * 0.6]], [[0.0, 0.0], [0.15, 1.0], [0.7, 0.8], [1.0, 0.0]], 0.24, [[1250, 4.0, 1.0], [2250, 5.0, 0.9], [3500, 7.0, 0.4]], {"rough": 0.45, "sub": 0.55, "flap": [44.0, 0.5], "drive": 2.2})
	lay(0.0, a, 0.84, 0.7); lay(0.01, a, 0.59, 0.5); return await bake(0.86, {"lp": 5200.0, "hp": 200.0})
func _bats_stir(_v: int) -> AudioStreamWAV:
	breath(0.0, 0.4, 900, 0.3)
	for i in 7: bone(r(0.0, 0.5), r(900, 1700), r(0.1, 0.35))
	lay(0.05, raw.meat, 2.4, 0.3, {"a": 0.1, "d": 0.4}); return await bake(0.6, {"lp": 5000.0, "hp": 200.0})
func _wing(_v: int) -> AudioStreamWAV:                            # skin that is pulled tight
	air(0.0, "low", r(330, 430), 0.9, 0.02, 0.1); air(0.0, "mid", r(700, 1000), 0.6, 0.022, 0.08); air(0.028, "mid", 2100, 0.2, 0.004, 0.04); lay(0.026, raw.wood, 2.2, 0.16); return await bake(0.17, {"lp": 5000.0, "hp": 130.0})

# ------------------------------------------------------------------ the Grave Robber
func _imp_gasp(_v: int) -> AudioStreamWAV: breath(0.0, r(0.3, 0.38), r(1100, 1300), 1.0, true, 0.15); links(0.05, 0.3, 4, 0.12, 2400); return await bake(0.42, {"lp": 7000.0, "hp": 300.0})
func _imp_wheeze(_v: int) -> AudioStreamWAV:                      # he is pleased, and has no breath for it
	var a := await throat(0.8, [[0.0, 118], [0.3, 138], [1.0, 96]], [[0.0, 0.0], [0.06, 1.0], [0.18, 0.1], [0.27, 0.9], [0.38, 0.08], [0.48, 0.75], [0.6, 0.05], [0.7, 0.5], [1.0, 0.0]], 0.72, [[640, 4.0, 1.0], [1420, 6.0, 0.8], [2600, 7.0, 0.5]], {"rough": 0.35, "sub": 0.4, "drive": 1.5})
	lay(0.0, a, 1.0, 0.9); links(0.1, 0.6, 6, 0.14, 2300); return await bake(0.85, {"lp": 6000.0, "hp": 150.0})
func _sack(_v: int) -> AudioStreamWAV: links(0.0, 0.26, 12, 0.4, 3000); air(0.0, "mid", 800, 0.4, 0.05, 0.2); thud(0.12, 130, 0.2, 0.07); return await bake(0.36, {"lp": 7000.0, "hp": 150.0})

# ------------------------------------------------------------------ the Lantern Saint: one note held by a hundred mouths; the game lets it climb while it aims
func _watcher_hum(_v: int) -> AudioStreamWAV:                     # a loop of 3 s, whole numbers of turns so that it closes
	var t := turn([1.0, 0.5, 0.32, 0.1, 0.16, 0.05, 0.09, 0.03, 0.05]); var u := turn([0.0, 0.0, 1.0, 0.0, 0.7, 0.0, 0.8, 0.0, 0.4, 0.0, 0.3])
	for h in [110.0, 164.667, 165.667, 220.333, 233.0]: lay(0.0, t, h * 256.0 / R, 0.2, {"env": [[0.0, 0.7], [r(0.8, 1.3), 1.0], [r(1.7, 2.3), 0.6], [3.01, 0.7]]})
	lay(0.0, u, 220.0 * 256.0 / R, 0.14, {"env": [[0.0, 0.3], [1.4, 1.0], [3.01, 0.3]]}); lay(0.0, u, 221.0 * 256.0 / R, 0.14); air(0.0, "thin", 1320, 0.05, 0, 0, {"env": [[0.0, 0.5], [1.5, 1.0], [3.01, 0.5]]}); return await bake(3.0, {"loop": true, "lp": 5000.0, "hp": 60.0})
func _watcher_loose(_v: int) -> AudioStreamWAV: thud(0.0, 92, 0.8, 0.16); air(0.0, "mid", 1300, 0.7, 0.001, 0.16, {"bend": [[0.0, 2.2], [0.17, 0.5]]}); _flames(0.0, 0.45, 0.5); plate(0.0, 480, 0.12, 0.5); lay(0.0, raw.string, 165 * 256.0 / R, 0.3, {"d": 0.4, "bend": [[0.0, 2.0], [0.08, 1.0], [0.4, 0.8]]}); return await bake(0.6, {"lp": 7000.0, "drive": 1.0})
func _watcher_out(_v: int) -> AudioStreamWAV: plate(0.0, 420, 0.4, 0.8); links(0.0, 0.5, 10, 0.3, 1900); breath(0.0, 0.9, 520, 0.9); lay(0.0, raw.string, 220 * 256.0 / R, 0.3, {"d": 0.9, "bend": [[0.0, 1.0], [0.9, 0.45]]}); return await bake(1.2, {"lp": 6000.0})

# ------------------------------------------------------------------ the Penitent
func _boulder_curl(_v: int) -> AudioStreamWAV:
	grind(0.0, 0.95, 0.9, 105.0)
	for i in 5: var t := i * 0.17 + r(0.0, 0.05); lay(t, raw.stone, r(0.15, 0.3), 0.8); plank(t, r(95, 130), 0.5, 0.12)
	var a := await throat(0.9, [[0.0, 52], [1.0, 70]], [[0.0, 0.0], [0.3, 0.8], [0.9, 1.0], [1.0, 0.0]], 0.5, [[240, 3.0, 1.0], [620, 4.0, 0.6], [1500, 5.0, 0.2]], {"rough": 0.4, "sub": 0.5, "drive": 1.4})
	lay(0.0, a, 1.0, 0.5); return await bake(1.0, {"lp": 5500.0, "drive": 0.9})
func _boulder_roll(_v: int) -> AudioStreamWAV:                    # a loop of 1.6 s: six plates come round, and round again
	air(0.0, "low", 190, 0.9, 0, 0, {"env": [[0.0, 1.0], [0.4, 0.7], [0.8, 1.0], [1.2, 0.75], [1.62, 1.0]]}); air(0.0, "mid", 560, 0.4, 0, 0); air(0.0, "mid", 1200, 0.3, 0, 0)
	for i in 12: var t := (i + r(0.05, 0.3)) * 1.6 / 12.0; var g: float = [1.0, 0.5, 0.7, 0.45, 0.85, 0.55][i % 6]; thud(t, [62, 80, 70, 88, 66, 76][i % 6], 0.7 * g, 0.12); lay(t, raw.stone, r(0.22, 0.45), 1.4 * g); lay(t, raw.wood, [0.8, 1.1, 0.9, 1.3, 0.85, 1.0][i % 6], 0.5 * g)
	grains(0.0, 1.5, 50, 600, 2800, 0.24); return await bake(1.6, {"loop": true, "seam": 0.08, "lp": 5500.0, "drive": 1.2})
func _tread(_v: int) -> AudioStreamWAV: thud(0.0, r(54, 64), 1.1, 0.24); lay(0.0, raw.stone, r(0.28, 0.42), 1.5); air(0.0, "mid", 800, 0.7, 0.0008, 0.06); plank(0.0, 190, 0.6, 0.12); grains(0.02, 0.4, 16, 600, 2600, 0.24); links(0.05, 0.25, 3, 0.08, 1700); return await bake(0.5, {"lp": 6000.0, "drive": 0.8})
func _boulder_crash(_v: int) -> AudioStreamWAV:
	thud(0.0, 56, 1.3, 0.5); air(0.0, "mid", 850, 1.3, 0.0006, 0.12)
	for i in 14: var t := 0.0 if i < 3 else 0.6 * pow(rng.randf(), 1.4); lay(t, raw.stone, r(0.2, 0.55), r(0.7, 1.3)); lay(t, raw.wood, r(0.9, 2.2), r(0.3, 0.7)); thud(t, r(70, 130), r(0.1, 0.4), 0.12)
	grains(0.0, 1.2, 70, 500, 3200, 0.5); return await bake(1.35, {"lp": 7000.0, "drive": 1.6})

# ------------------------------------------------------------------ the Executioner drags a gravestone on a haft
func _clerk_scrape(_v: int) -> AudioStreamWAV:                    # a loop of 2 s
	var e := [[0.0, 0.7]]; var u := 0.0
	while u < 1.85: u += r(0.03, 0.09); e.append([u, r(0.12, 1.0)])
	e.append([2.02, 0.7]); air(0.0, "mid", 420, 0.45, 0, 0, {"env": e}); air(0.0, "mid", 1050, 0.6, 0, 0, {"env": e}); air(0.0, "mid", 2300, 0.16, 0, 0, {"env": e}); air(0.0, "low", 200, 0.5, 0, 0, {"env": e})
	for i in 40: var t := r(0.0, 1.94); lay(t, raw.stone, r(0.3, 1.4), r(0.1, 0.6)); if i % 9 == 0: plate(t, r(300, 420), 0.05, 0.2)
	return await bake(2.0, {"loop": true, "seam": 0.08, "lp": 4400.0, "hp": 90.0})
func _clerk_breath(_v: int) -> AudioStreamWAV: breath(0.0, 0.9, 420, 0.5, true); breath(1.05, 1.3, 300, 0.9, false, 0.12); links(0.7, 0.6, 3, 0.06, 1500); return await bake(2.4, {"lp": 2600.0, "hp": 90.0})
func _clerk_lift(_v: int) -> AudioStreamWAV:
	var a := await throat(0.8, [[0.0, 66], [0.7, 92], [1.0, 104]], [[0.0, 0.0], [0.25, 0.6], [0.9, 1.0], [1.0, 0.0]], 0.45, [[330, 3.0, 0.8], [790, 4.0, 0.9], [1900, 5.0, 0.45]], {"rough": 0.3, "sub": 0.4, "drive": 1.6})
	lay(0.0, a, 0.88, 1.0); grind(0.0, 0.35, 0.6, 130); links(0.1, 0.65, 14, 0.22, 1700); whoosh(0.35, 0.5, 90, 260, 0.6); return await bake(1.0, {"lp": 5000.0, "drive": 0.5})
func _clerk_stamp(_v: int) -> AudioStreamWAV:
	thud(0.0, 44, 1.8, 0.55); thud(0.0, 92, 1.0, 0.2); lay(0.0, raw.stone, 0.13, 1.4); lay(0.0, raw.stone, 0.3, 1.8); air(0.0, "mid", 700, 1.7, 0.0006, 0.11); air(0.0, "mid", 1400, 0.6, 0.0006, 0.05); plank(0.0, 160, 0.9, 0.2); plate(0.0, 240, 0.3, 0.7)
	for i in 8: lay(0.01 + 0.3 * pow(rng.randf(), 1.4), raw.stone, r(0.2, 0.6), r(0.3, 0.8))
	grains(0.02, 1.0, 54, 500, 3000, 0.42); links(0.05, 0.4, 8, 0.16, 1700); return await bake(1.2, {"lp": 7000.0, "drive": 1.9})

# ------------------------------------------------------------------ the Hollow: he has forgotten how to breathe and tries
func _hollow_groan(_v: int) -> AudioStreamWAV:
	var f := r(84, 100); var a := await throat(1.0, [[0.0, f], [0.35, f * 1.18], [1.0, f * 0.8]], [[0.0, 0.0], [0.15, 0.8], [0.6, 0.7], [1.0, 0.0]], 0.62, [[[[0.0, 380], [0.4, 560], [1.0, 360]], 5.0, 1.0], [[[0.0, 900], [0.4, 1150], [1.0, 820]], 7.0, 0.7], [2500, 7.0, 0.25]], {"rough": 0.3, "sub": 0.35, "drive": 1.2})
	lay(0.0, a, 1.0, 0.9); breath(0.0, 0.9, 700, 0.25); return await bake(1.1, {"lp": 5000.0, "hp": 90.0})
func _hollow_draw(_v: int) -> AudioStreamWAV: breath(0.0, 0.6, 640, 0.9, true, 0.1); links(0.1, 0.4, 5, 0.2, 2300); lay(0.12, raw.blade, 1.5, 0.12, {"a": 0.15, "d": 0.5, "from": 0.05}); air(0.1, "thin", 3300, 0.12, 0.2, 0.2); return await bake(0.72, {"lp": 7000.0, "hp": 160.0})
func _rattle(_v: int) -> AudioStreamWAV: links(0.0, 0.16, 5, 0.4, 1900); plate(r(0.0, 0.04), r(600, 900), 0.12, 0.14, 0.3); bone(0.0, 800, 0.3); air(0.0, "mid", 900, 0.12, 0.02, 0.08); return await bake(0.26, {"lp": 7000.0, "hp": 130.0})
func _hollow_die(_v: int) -> AudioStreamWAV:
	var a := await throat(1.1, [[0.0, 120], [0.2, 108], [1.0, 58]], [[0.0, 0.0], [0.05, 1.0], [0.5, 0.5], [1.0, 0.0]], 0.6, [[470, 5.0, 1.0], [1050, 7.0, 0.7], [2400, 7.0, 0.3]], {"rough": 0.4, "sub": 0.5, "drive": 1.3})
	lay(0.0, a, 1.0, 0.7)
	for t: float in [0.35, 0.47, 0.62]: thud(t, r(80, 120), 0.7, 0.14); plate(t, r(420, 800), 0.24, 0.35); links(t, 0.2, 5, 0.25, 1900); bone(t + 0.02, r(500, 900), 0.6)
	plate(0.95, 900, 0.2, 0.6); return await bake(1.5, {"lp": 7000.0, "drive": 0.5})

# ------------------------------------------------------------------ the King Below
func _it_breath(_v: int) -> AudioStreamWAV:                       # through the mouth in his chest: as long as a man can hold his own
	var a := await throat(1.7, [[0.0, 38], [0.4, 43], [1.0, 33]], [[0.0, 0.0], [0.15, 0.8], [0.6, 0.6], [1.0, 0.0]], 0.6, [[190, 3.0, 1.0], [430, 4.0, 0.7], [1100, 5.0, 0.3]], {"rough": 0.35, "sub": 0.5, "flap": [9.0, 0.4], "drive": 1.5})
	breath(0.0, 1.5, 340, 0.55, true, 0.35); lay(1.75, a, 1.0, 0.8); breath(1.7, 1.8, 250, 0.8, false, 0.5)
	for i in 5: drop(1.9 + r(0.0, 1.2), r(120, 240), 0.12, 0.06)
	return await bake(3.6, {"lp": 3200.0, "hp": 45.0, "drive": 0.5})
func _it_roar(_v: int) -> AudioStreamWAV:
	var f := r(62, 70); var o := {"rough": 0.6, "sub": 0.55, "flap": [31.0, 0.5], "drive": 3.0}; var l := [[0.0, 0.0], [0.07, 0.7], [0.2, 1.0], [0.6, 0.95], [1.0, 0.0]]
	var a := await throat(2.0, [[0.0, f * 0.8], [0.2, f * 1.6], [0.55, f * 1.45], [1.0, f * 0.6]], l, 0.4, [[[[0.0, 260], [0.25, 620], [0.7, 520], [1.0, 280]], 2.5, 0.8], [[[0.0, 700], [0.25, 1250], [1.0, 800]], 3.5, 1.2], [[[0.0, 2000], [0.3, 2700], [1.0, 2100]], 4.0, 1.0]], o)
	lay(0.0, a, 1.0, 1.0); lay(0.02, a, 0.7, 0.8); lay(0.05, a, 0.5, 0.5, {"h": 1.9, "d": 1.4}); lay(0.01, a, 1.43, 0.7); air(0.0, "low", 130, 0.8, 0.3, 2.2); air(0.05, "mid", 1700, 0.5, 0.2, 1.6); air(0.05, "high", 3200, 0.12, 0.2, 1.2); lay(0.1, raw.meat, 0.8, 0.4, {"a": 0.2, "d": 2.0})
	return await bake(3.0, {"lp": 6500.0, "hp": 60.0, "drive": 0.9})
func _it_jaws(_v: int) -> AudioStreamWAV:
	whoosh(0.0, 0.14, 120, 420, 0.8); thud(0.08, 58, 1.4, 0.35)
	for i in 12: var t := 0.075 + 0.05 * pow(rng.randf(), 1.5); bone(t, r(260, 620), r(0.4, 1.0)); lay(t, raw.wood, r(1.6, 3.0), r(0.2, 0.6))
	squelch(0.1, 0.7, 6, 0.25); return await bake(0.65, {"lp": 7000.0, "drive": 1.4})
func _it_suck(_v: int) -> AudioStreamWAV: breath(0.0, 1.35, 380, 1.0, true, 0.6); air(0.0, "thin", 760, 0.5, 0, 0, {"env": [[0.0, 0.0], [1.2, 1.0], [1.4, 0.0]], "bend": [[0.0, 0.5], [1.3, 1.6]]}); air(0.0, "low", 150, 0.8, 1.1, 0.3); grains(0.0, 1.3, 30, 700, 2600, 0.2); return await bake(1.45, {"lp": 5000.0, "hp": 50.0, "drive": 0.8})
func _it_heave(_v: int) -> AudioStreamWAV:
	var a := await throat(1.0, [[0.0, 42], [0.7, 60], [1.0, 74]], [[0.0, 0.0], [0.3, 0.7], [0.9, 1.0], [1.0, 0.0]], 0.45, [[250, 3.0, 1.0], [600, 4.0, 0.8], [1500, 5.0, 0.35]], {"rough": 0.5, "sub": 0.55, "flap": [19.0, 0.6], "drive": 2.0})
	lay(0.0, a, 1.0, 0.8); lay(0.0, a, 0.66, 0.5, {"h": 0.95, "d": 0.3}); breath(0.0, 1.0, 330, 0.5, true, 0.5); links(0.2, 0.8, 9, 0.12, 1300); return await bake(1.2, {"lp": 5000.0, "hp": 45.0, "drive": 0.9})
func _it_retch(_v: int) -> AudioStreamWAV:
	var a := await throat(0.5, [[0.0, 70], [0.3, 96], [1.0, 48]], [[0.0, 0.0], [0.1, 1.0], [1.0, 0.0]], 0.5, [[420, 2.5, 1.0], [900, 3.5, 0.9], [2300, 4.0, 0.5]], {"rough": 0.7, "sub": 0.5, "flap": [24.0, 0.7], "drive": 3.0})
	lay(0.0, a, 0.9, 1.0); squelch(0.0, 1.0, 8, 0.35)
	for i in 14: bone(0.03 + 0.4 * pow(rng.randf(), 1.3), r(420, 1300), r(0.2, 0.7))
	return await bake(0.8, {"lp": 6500.0, "drive": 1.2})
func _robe(_v: int) -> AudioStreamWAV:
	var e := [[0.0, 0.0], [0.3, 0.9], [0.7, 1.0], [1.2, 0.0]]; air(0.0, "mid", 620, 0.8, 0, 0, {"env": e}); air(0.0, "mid", 1700, 0.2, 0, 0, {"env": e}); lay(0.0, raw.meat, 0.45, 0.35, {"env": e})
	for i in 7: bone(r(0.1, 1.0), r(500, 1100), r(0.1, 0.35))
	links(0.2, 0.8, 5, 0.1, 1500); thud(0.5, 56, 0.5, 0.22); return await bake(1.25, {"lp": 4500.0, "hp": 60.0})
func _root(_v: int) -> AudioStreamWAV:
	_groan(0.0, 0.9, r(120, 150), 0.8); _groan(0.3, 0.7, r(200, 240), 0.4); lay(0.0, raw.meat, 0.5, 0.5, {"a": 0.4, "d": 0.8})
	for i in 5: lay(r(0.1, 0.9), raw.wood, r(0.9, 2.0), r(0.2, 0.7))
	return await bake(1.1, {"lp": 5000.0, "hp": 60.0})
