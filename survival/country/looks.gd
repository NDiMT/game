extends RefCounted
## STAND-IN of FRAME, for COUNTRY to fill: what each kind looks like. layers(kind) -> Array of {key (one MultiMesh each), mesh, coarse (for the sun's picture, or null: throws none), size, tint, lift}
## Names of meshes: see core/mesh.gd. Same key = same draw: kinds that differ only in size and tint should share one.
const M := preload("res://core/mesh.gd")
const B := "country/mesh/"
static var _l := {}
static func bin(n: String, size := 1.0, tint := Color.WHITE, casts := true, lift := 0.0) -> Dictionary: return {"key": n, "mesh": M.get_(B + n), "coarse": M.get_(B + n, 1) if casts else null, "size": size, "tint": tint, "lift": lift}
static func own(key: String, parts: Array, size := 1.0, tint := Color.WHITE, casts := true) -> Dictionary: var m := M.of(key, parts); return {"key": key, "mesh": m, "coarse": m if casts else null, "size": size, "tint": tint, "lift": 0.0}
static func V(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
static func layers(kind: String) -> Array:
	if not _l.has(kind): _l[kind] = _make(kind)
	return _l[kind]
const LEAF := {"through": 0.7, "polish": 0.35, "give": 0.05, "dark": 0.35}
const BARK := {"through": 0.0, "polish": 0.25}
const STONE := {"through": 0.0, "polish": 0.45, "code": 1}
static func _make(k: String) -> Array:
	var b := k.get_slice(":", 0); var s := k.get_slice(":", 1) if k.contains(":") else ""
	if s == "gone" or s == "sunk": return []
	match b:
		"grass_tuft": return [bin("tuft", 1.7 if s == "" else 0.55, Color(1.15, 1.02, 0.55))]
		"sapling": return [own("sapling_" + s, [["rod", V(0, 0, 0), V(0, 0, 6), V(0.07, 0.9, 0.07), "8a5a44", BARK], ["rod", V(0, 0.2, 0), V(18, 0, -28), V(0.05, 0.8, 0.05), "9a6a4c", BARK], ["rod", V(0, 0.1, 0), V(-24, 0, 24), V(0.05, 0.85, 0.05), "9a6a4c", BARK]] + ([["ball", V(-0.34, 0.9, -0.3), V(0, 0, 30), V(0.24, 0.12, 0.14), "b9d25a", LEAF], ["ball", V(0.34, 0.9, 0.24), V(0, 0, -30), V(0.24, 0.12, 0.14), "c9d860", LEAF], ["ball", V(-0.06, 0.98, 0), V(0, 0, 60), V(0.26, 0.12, 0.14), "a8cc58", LEAF]] if s == "" else []), 1.0 if s == "" else 0.55)]
		"berry_bush":
			var l := [["ball", V(0, 0.42, 0), V(0, 0, 0), V(1.0, 0.85, 0.95), "4f9a5c", LEAF], ["ball", V(0.42, 0.34, 0.2), V(0, 30, 0), V(0.7, 0.62, 0.66), "6cb25c", LEAF], ["ball", V(-0.4, 0.32, 0.16), V(0, 0, 0), V(0.66, 0.6, 0.7), "5aa860", LEAF], ["ball", V(0.02, 0.72, -0.12), V(0, 0, 0), V(0.6, 0.5, 0.6), "86c460", LEAF]]
			if s == "": for i in 11: var a := i * 2.4; l.append(["ball", V(cos(a) * 0.5, 0.42 + 0.3 * sin(i * 1.7), sin(a) * 0.5), V(0, 0, 0), 0.15, "e8344e", {"through": 0.5, "polish": 0.7}])
			return [own("berry_bush_" + s, l)]
		"flower": return [bin("flower", 1.0, Color.WHITE, false)]
		"flint_bit": return [own("flint_bit", [["cone", V(0, 0, 0), V(70, 20, 0), V(0.18, 0.34, 0.1), "5f6c94", STONE], ["cone", V(0.1, 0, 0.1), V(60, 140, 0), V(0.14, 0.26, 0.09), "7c8ab4", STONE]])]
		"stone_bit": return [bin("stones", 0.42)]
		"root_top", "hopkin_hole": return [bin("sprout", 0.9)]
		"mushroom_ring": return [bin("mush", 1.7 if s == "" else 0.5)]
		"tuliptree":
			match s:
				"stump": return [own("stump", [["rod", V(0, -0.1, 0), V(0, 0, 0), V(0.8, 0.5, 0.75), "7b4a5a", BARK], ["disc", V(0, 0.38, 0), V(0, 0, 0), V(0.58, 0.05, 0.55), "f0c48c", {"through": 0.1, "dark": 0.0}], ["rod", V(0.2, -0.05, 0.1), V(0, 0, -70), V(0.24, 0.6, 0.2), "6e4454", BARK]])]
				"burnt": return [own("burnt", [["rod", V(0, 0, 0), V(0, 0, 4), V(0.42, 2.6, 0.4), "3a2c34", BARK], ["rod", V(0, 1.6, 0), V(0, 0, 50), V(0.16, 1.1, 0.16), "30242c", BARK], ["rod", V(0, 1.9, 0), V(30, 0, -50), V(0.14, 0.9, 0.14), "30242c", BARK]])]
			return [bin("sapling", {"sprout": 0.2, "young": 0.62, "old": 1.3}.get(s, 1.0))]
		"wrackpine":
			if s in ["stump", "burnt"]: return _make("tuliptree:" + s)
			return [own("wrackpine", [["rod", V(0, 0, 0), V(0, 0, 3), V(0.34, 3.0, 0.34), "6e4a5c", BARK], ["cone", V(0, 1.3, 0), V(0, 0, 5), V(2.3, 1.9, 2.2), "2f8a78", LEAF], ["cone", V(0.14, 2.4, 0), V(0, 40, -6), V(1.8, 1.8, 1.7), "3f9f80", LEAF], ["cone", V(0, 3.5, 0.05), V(0, 80, 8), V(1.25, 1.9, 1.2), "64b488", LEAF]], {"sprout": 0.2, "young": 0.6, "old": 1.25}.get(s, 1.0))]
		"boulder": return [bin("stones", 2.1)]
		"salt_crust": return [own("salt_crust", [["ball", V(0, 0.1, 0), V(0, 0, 0), V(1.2, 0.5, 1.0), "f0e4e0", {"through": 0.5, "polish": 0.8}], ["cone", V(0.3, 0, 0.1), V(0, 0, -15), V(0.4, 0.7, 0.4), "ffffff", {"through": 0.6, "polish": 0.9}], ["cone", V(-0.3, 0, 0.1), V(0, 0, 15), V(0.3, 0.5, 0.3), "ffeef2", {"through": 0.6, "polish": 0.9}]])]
		"clinker_heap": return [own("clinker_heap", [["cone", V(0, 0, 0), V(0, 0, 0), V(1.9, 1.3, 1.8), "6c6688", STONE], ["ball", V(0.5, 0.2, 0.4), V(0, 0, 0), 0.5, "8c84a4", STONE], ["ball", V(-0.5, 0.25, 0.3), V(0, 0, 0), 0.6, "7a7296", STONE]], {"two": 1.2, "three": 1.45}.get(s, 1.0))]
		"campfire", "firepit": return [bin("ring", 1.0 if b == "campfire" else 1.25)] + ([bin("flame", 1.0, Color.WHITE, false, 0.16)] if s == "" else [])
		"resin_lamp": return [own("resin_lamp", [["rod", V(0, 0, 0), V(0, 0, 5), V(0.12, 1.3, 0.12), "4a3a56", BARK], ["ball", V(-0.11, 1.45, 0), V(0, 0, 0), V(0.34, 0.4, 0.34), "ffb050" if s == "" else "8a6a50", {"code": 4 if s == "" else 0, "through": 0.5}]])]
		"bench": return [own("bench", [["box", V(0, 0.62, 0), V(0, 0, 0), V(1.5, 0.14, 0.8), "c98250", BARK], ["rod", V(-0.6, 0, 0.25), V(0, 0, 0), V(0.14, 0.6, 0.14), "7b4a5a", BARK], ["rod", V(0.6, 0, 0.25), V(0, 0, 0), V(0.14, 0.6, 0.14), "7b4a5a", BARK], ["rod", V(-0.6, 0, -0.25), V(0, 0, 0), V(0.14, 0.6, 0.14), "7b4a5a", BARK], ["rod", V(0.6, 0, -0.25), V(0, 0, 0), V(0.14, 0.6, 0.14), "7b4a5a", BARK], ["disc", V(0.3, 1.0, 0.05), V(90, 0, 0), V(0.7, 0.1, 0.7), "a9a0b8", STONE], ["rod", V(0.3, 1.0, 0.1), V(0, 0, -60), V(0.08, 0.5, 0.08), "e6a43c", {"code": 2, "polish": 0.8}]])]
		"chest": return [own("chest", [["box", V(0, 0.28, 0), V(0, 0, 0), V(1.0, 0.5, 0.65), "a5643c", BARK], ["disc", V(-0.5, 0.52, 0), V(0, 0, -90), V(0.62, 1.0, 0.62), "c98250", BARK], ["box", V(0, 0.5, 0.33), V(0, 0, 0), V(0.18, 0.2, 0.06), "e6a43c", {"code": 2, "polish": 0.8}]])]
		"pot": return [own("pot", [["ball", V(0, 0.45, 0), V(0, 0, 0), V(0.95, 0.8, 0.95), "d8a890", {"through": 0.3, "polish": 0.7}], ["disc", V(0, 0.78, 0), V(0, 0, 0), V(0.7, 0.06, 0.7), "5a3a50", BARK]])]
		"farm_bed": return [own("farm_bed", [["box", V(0, 0.08, 0), V(0, 0, 0), V(1.9, 0.2, 1.2), "7a4a3a", BARK], ["box", V(0, 0.14, 0.62), V(0, 0, 0), V(2.0, 0.26, 0.1), "c98250", BARK], ["box", V(0, 0.14, -0.62), V(0, 0, 0), V(2.0, 0.26, 0.1), "c98250", BARK]])] + ([bin("sprout", 1.0)] if s in ["ripe", "cooking"] else [])
		"bed_roll", "cot": return [own(b, [["box", V(0, 0.14 if b == "bed_roll" else 0.25, 0), V(0, 0, 0), V(0.9, 0.2 if b == "bed_roll" else 0.5, 2.0), "d9b04a" if b == "bed_roll" else "a9a0b8", LEAF if b == "bed_roll" else STONE], ["ball", V(0, 0.3 if b == "bed_roll" else 0.52, -0.75), V(0, 0, 0), V(0.7, 0.22, 0.4), "f4cda0" if b == "bed_roll" else "b9b0c8", {"through": 0.3}]])]
		"stool": return [own("stool", [["rod", V(0, 0, 0), V(0, 0, 0), V(0.5, 0.45, 0.5), "8a5a48", BARK], ["disc", V(0, 0.44, 0), V(0, 0, 0), V(0.45, 0.06, 0.45), "f0c48c", BARK]])]
		"house": return [own("house", [["box", V(0, 1.4, 0), V(0, 0, 0), V(5.0, 2.8, 4.0), "f0dcc8", STONE], ["disc", V(-2.9, 2.6, 0), V(0, 0, -90), V(4.8, 5.8, 4.8), "e0584a", {"polish": 0.5, "through": 0.05}], ["box", V(1.4, 4.9, 0.6), V(0, 0, 0), V(0.6, 1.3, 0.6), "b08a90", STONE], ["box", V(0, 0.9, 2.02), V(0, 0, 0), V(1.0, 1.8, 0.06), "a03a3a", BARK], ["box", V(-1.5, 1.5, 2.02), V(0, 0, 0), V(0.8, 0.8, 0.06), "ffd070", {"code": 4}], ["box", V(1.5, 1.5, 2.02), V(0, 0, 0), V(0.8, 0.8, 0.06), "ffd070", {"code": 4}]])]
		"signal": return [own("signal", [["rod", V(0, 0, 0), V(0, 0, 0), V(1.5, 5.6, 1.5), "8a829c", STONE], ["ball", V(0, 6.1, 0), V(0, 0, 0), V(1.6, 1.5, 1.6), "4b4460", {"code": 2, "polish": 0.7}], ["disc", V(0, 6.1, 0.5), V(90, 0, 0), V(1.0, 0.4, 1.0), "2a2440", STONE]])]
		"spoon": return [own("spoon", [["rod", V(0, 0, 0), V(0, 0, 12), V(0.34, 5.4, 0.2), "c8d0e4", {"code": 2, "polish": 0.95}], ["ball", V(-1.3, 6.0, 0), V(0, 0, 12), V(1.4, 2.2, 0.35), "d8e0f0", {"code": 2, "polish": 0.95}]])]
		"teacup": return [own("teacup", [["rod", V(0, 3.0, 0), V(180, 0, 0), V(4.4, 3.0, 4.4), "f0f0f4", {"code": 1, "polish": 0.9, "through": 0.1}], ["disc", V(0, 2.95, 0), V(0, 0, 0), V(4.0, 0.08, 4.0), "5a90a8", {"polish": 0.9}]])]
		"stair":
			var l := []; for i in 11: l.append(["box", V(0, 0.2 + i * 0.44, -i * 0.5), V(0, 0, 0), V(1.8, 0.16, 0.6), "8a5a48", BARK]); l.append(["box", V(0, 0.27 + i * 0.44, 0.3 - i * 0.5), V(0, 0, 0), V(1.8, 0.05, 0.06), "e6a43c", {"code": 2, "polish": 0.8}])
			return [own("stair", l)]
		"tally": return [own("tally", [["box", V(0, 1.5, 0), V(0, 0, 0), V(3.2, 3.4, 0.9), "8a829c", STONE]] + range(4).map(func(i: int) -> Array: return ["box", V(-0.9 + i * 0.6, 1.6, 0.46), V(0, 0, 6), V(0.12, 2.2, 0.06), "3a3450", STONE]))]
		"anchor": return [own("anchor", [["rod", V(0, 0, 0), V(0, 0, 14), V(1.2, 12.0, 1.2), "3f5068", {"code": 2, "polish": 0.5}], ["ball", V(0, 0.4, 0), V(0, 0, 0), V(7.0, 1.6, 1.6), "3f5068", {"code": 2, "polish": 0.5}]])]
		"late_camp": return [bin("ring", 1.0)] + ([bin("flame", 1.0, Color.WHITE, false, 0.16)] if s == "lit" else [])
		"suitcase", "dropped_bag": return [own(b, [["box", V(0, 0.24, 0), V(0, 0, 0), V(0.9, 0.45, 0.35), "7a3f3a" if b == "suitcase" else "c0a070", {"polish": 0.6}], ["box", V(0, 0.5, 0), V(0, 0, 0), V(0.3, 0.08, 0.08), "e6a43c", {"code": 2}]])]
		"roof_captain", "roof_sevens", "roof_hush", "roof_mark":          # a roof on the ground and the hat of who lives under it
			var c: String = {"roof_captain": "c89a3c", "roof_sevens": "c8506a", "roof_hush": "7ac8c0", "roof_mark": "4a4458"}[b]
			return [own(b, [["cone", V(0, 0, -0.6), V(0, 20, 0), V(4.6, 3.8, 4.6), c, {"polish": 0.5}], ["rod", V(0, 3.4, -0.6), V(0, 0, 0), V(0.1, 0.9, 0.1), "6a4a3c", BARK], ["rod", V(0, 0.2, 1.9), V(0, 0, 0), V(0.5, 1.1, 0.4), "5a4a6c"], ["disc", V(0, 1.45, 1.9), V(0, 0, 0), V(0.95, 0.08, 0.95), c], ["rod", V(0, 1.5, 1.9), V(0, 0, 0), V(0.55, 0.35, 0.55), c]])]
		"footprints": return []
	return [item(b)]
## An item as it lies on the ground, flies into a pocket or sits in a hand (foot at 0, points up)
static func item(k: String) -> Dictionary:
	match k:
		"log": return own("i_log", [["rod", V(-0.4, 0.15, 0), V(0, 0, -90), V(0.3, 0.8, 0.3), "8a5a48", BARK], ["disc", V(0.38, 0.15, 0), V(0, 0, -90), V(0.22, 0.04, 0.22), "f0c48c", BARK]])
		"twigs": return own("i_twigs", [["rod", V(-0.3, 0.05, 0), V(0, 10, -88), V(0.06, 0.65, 0.06), "9a6a4c", BARK], ["rod", V(-0.25, 0.08, 0.05), V(0, -25, -85), V(0.05, 0.6, 0.05), "8a5a44", BARK], ["rod", V(-0.28, 0.1, -0.03), V(0, 35, -86), V(0.05, 0.6, 0.05), "a87858", BARK]])
		"grass", "thatch": return own("i_grass", [["cone", V(-0.3, 0.1, 0), V(0, 0, -84), V(0.2, 0.75, 0.18), "d8cc58", LEAF], ["ball", V(0.0, 0.12, 0), V(0, 0, 0), V(0.1, 0.2, 0.2), "b08a50", BARK]])
		"axe", "pick", "spade": return own("i_" + k, [["rod", V(0, 0, 0), V(0, 0, 0), V(0.075, 0.85, 0.075), "a8703c", BARK]] + ({"axe": [["box", V(0.14, 0.72, 0), V(0, 0, 8), V(0.30, 0.24, 0.06), "b9c6da", {"code": 2, "polish": 0.9}]], "pick": [["cone", V(0.0, 0.78, 0), V(0, 0, -100), V(0.12, 0.45, 0.1), "b9c6da", {"code": 2, "polish": 0.9}], ["cone", V(0.0, 0.78, 0), V(0, 0, 100), V(0.12, 0.45, 0.1), "b9c6da", {"code": 2, "polish": 0.9}]], "spade": [["ball", V(0, 0.9, 0), V(0, 0, 0), V(0.26, 0.4, 0.07), "b9c6da", {"code": 2, "polish": 0.9}]]}[k]))
		"spear": return own("i_spear", [["rod", V(0, -0.3, 0), V(0, 0, 0), V(0.07, 1.5, 0.07), "a8703c", BARK], ["cone", V(0, 1.15, 0), V(0, 0, 0), V(0.14, 0.34, 0.07), "b9c6da", {"code": 2, "polish": 0.9}]])
		"torch": return own("i_torch", [["rod", V(0, 0, 0), V(0, 0, 0), V(0.09, 0.7, 0.09), "8a5a44", BARK], ["ball", V(0, 0.78, 0), V(0, 0, 0), V(0.22, 0.26, 0.22), "ffb850", {"code": 4}]])
		"berries", "roast_berries": return own("i_" + k, range(4).map(func(i: int) -> Array: return ["ball", V(cos(i * 1.6) * 0.1, 0.09 + 0.08 * (i % 2), sin(i * 1.6) * 0.1), V(0, 0, 0), 0.17, "e8344e" if k == "berries" else "8a2430", {"through": 0.5, "polish": 0.7}]))
		"stone", "flint": return bin("stones", 0.36, Color(1, 1, 1) if k == "stone" else Color(0.62, 0.72, 0.95))
	var c: int = absi(hash(k)); return own("i_any", [["ball", V(0, 0.14, 0), V(0, 0, 0), V(0.34, 0.28, 0.3), "ffffff", {"through": 0.3, "polish": 0.5}]], 1.0, Color.from_hsv(float(c % 97) / 97.0, 0.45, 0.95))
