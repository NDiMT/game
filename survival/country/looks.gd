extends RefCounted
## What each kind looks like (COUNTRY). layers(kind) -> Array of {key (one MultiMesh each), mesh, coarse (for the sun's picture, or null: throws no shadow), size, tint, lift} and, when wanted:
##   far  mesh for weak phones    warm  its leaves follow the colour of the land    at  [Vector3 and size, ...] several copies on one thing (flames)    vary  other layers to choose from by its number
## Same key = same draw: kinds that differ only in size and tint share one.
## Whoever brings a body of his own: put a file  face/mesh/b_<thing>[_<state>].bin  mystery|folk|ruin/mesh/<thing>[_<state>].bin  face/mesh/i_<item>.bin  (layout: core/mesh.gd) and it is taken, or append a Callable to `more`: kind -> Array of layers, [] = not mine. Asked first.
const M := preload("res://core/mesh.gd")
const B := "country/mesh/"
static var more: Array = []
static var _l := {}
static var _i := {}
static func bin(n: String, size := 1.0, tint := Color.WHITE, casts := true, lift := 0.0) -> Dictionary: return file(B + n, n, size, tint, casts, lift)
static func file(path: String, key: String, size := 1.0, tint := Color.WHITE, casts := true, lift := 0.0) -> Dictionary: return {"key": key, "mesh": M.get_(path), "coarse": M.get_(path, 2) if casts else null, "far": M.get_(path, 1), "size": size, "tint": tint, "lift": lift}
static func own(key: String, parts: Array, size := 1.0, tint := Color.WHITE, casts := true) -> Dictionary: var m := M.of(key, parts); return {"key": key, "mesh": m, "coarse": m if casts else null, "size": size, "tint": tint, "lift": 0.0}
static func _leafy(q: Dictionary) -> Dictionary: q.warm = true; return q
static func layers(kind: String) -> Array:
	if not _l.has(kind): _l[kind] = _make(kind)
	return _l[kind]
## The flames a burning thing carries: [place, size] in metres on a thing of size 1
static func flames(kind: String) -> Dictionary:
	var b := kind.get_slice(":", 0); var s := kind.get_slice(":", 1) if kind.contains(":") else ""; var at := [[Vector3(0, 0.15, 0), 1.0], [Vector3(0.28, 0.1, 0.12), 0.7]]
	if b in ["tuliptree", "wrackpine"]:
		var h: float = {"sprout": 0.14, "young": 0.55, "old": 1.35}.get(s, 1.0)
		at = [[Vector3(0, 0.3, 0.2), 1.3], [Vector3(0.55, 1.3, 0.35), 1.9], [Vector3(-0.5, 1.9, 0.3), 1.7], [Vector3(0.1, 2.8, 0.2), 2.2], [Vector3(0.25, 3.8, 0.0), 1.5]].map(func(q: Array) -> Array: return [q[0] * h, q[1] * sqrt(h)])
	elif b == "berry_bush": at = [[Vector3(0, 0.35, 0.1), 1.5], [Vector3(0.4, 0.2, 0.2), 1.1], [Vector3(-0.35, 0.25, 0.1), 1.2]]
	elif b in ["grass_tuft", "flower", "mushroom_ring"]: at = [[Vector3(0, 0.05, 0), 0.9]]
	elif b in ["bench", "chest", "bed_roll"]: at = [[Vector3(0, 0.35, 0), 1.6], [Vector3(0.4, 0.25, 0.1), 1.2], [Vector3(-0.4, 0.25, 0), 1.2]]
	var f := bin("flame", 1.0, Color.WHITE, false); f.at = at; return f
static func fire_of(b: String) -> Dictionary: return bin("flame", {"firepit": 1.25, "campfire": 1.05}.get(b, 1.0), Color.WHITE, false, {"firepit": 0.22, "late_camp": 0.12}.get(b, 0.14))
static func _make(k: String) -> Array:
	for f: Callable in more: if f.is_valid(): var l: Array = f.call(k); if l: return l
	var b := k.get_slice(":", 0); var s := k.get_slice(":", 1) if k.contains(":") else ""
	if s in ["gone", "sunk"]: return []
	match b:
		"grass_tuft": return [bin("tuft" if s == "" else "tuft_picked", 1.2)]
		"sapling": return [bin("sapling" if s == "" else "sapling_picked", 1.2)]
		"berry_bush": return [bin("bush" if s == "" else "bush_picked")]
		"flower": return [bin("flower", 1.3, Color.WHITE, false)]
		"flint_bit": return [bin("flint", 1.7)]
		"stone_bit": return [bin("pebble", 1.25)]
		"root_top", "hopkin_hole": return [bin("root", 1.25)]
		"mushroom_ring": return [bin("mush" if s == "" else "mush_picked", 1.25)]
		"tuliptree": return [_leafy(bin("tulip_" + (s if s else "grown")))]
		"wrackpine": return [_leafy(bin("pine_" + (s if s else "grown")))]
		"boulder": return [bin("boulder")]
		"salt_crust": return [bin("salt")]
		"clinker_heap": return [bin("heap_" + (s if s else "one"))]
		"filch_hoard": return [bin("hoard" if s != "emptied" else "hoard_empty")]
		"roof_captain", "roof_sevens", "roof_hush", "roof_mark": return [bin(b)]
		"lamp_post": return [bin("lamp_post"), bin("lamp_glass", 1.0, Color.WHITE, false)]
		"hedge", "slab_a", "slab_b", "slab_c", "log_down": return [bin("log" if b == "log_down" else b)]
		"footprints": return [file("mystery/mesh/print", "print", 1.0, Color.WHITE, false)] if M.has("mystery/mesh/print") else []
		"cot":
			if M.has("mystery/mesh/cot1") and s == "":
				var l: Array = range(1, 6).map(func(i: int) -> Dictionary: return file("mystery/mesh/cot%d" % i, "cot%d" % i)); var o: Dictionary = l[0].duplicate(); o.vary = l; return [o]
	var out := []
	for n: String in ([b + "_" + s, b] if s else [b]):
		for q: Array in [["face/mesh/b_", "b_"], ["mystery/mesh/", "m_"], ["folk/mesh/", "f_"], ["ruin/mesh/", "r_"]]:
			if out.is_empty() and M.has(q[0] + n): out = [file(q[0] + n, q[1] + n)]
	if out.is_empty(): out = [item(b)] if M.has("face/mesh/i_" + b) or not _gear(b).is_empty() else [own("box", [["box", Vector3(0, 0.3, 0), Vector3.ZERO, Vector3(0.6, 0.6, 0.6), "a08a9c", {"code": 1}]])]
	if b in ["campfire", "firepit"] and s == "" or b == "late_camp" and s == "lit": out = out + [fire_of(b)]
	return out
static func _gear(k: String) -> Dictionary: return load("res://people/gear.gd").item(k) if ResourceLoader.exists("res://people/gear.gd") else {}
## An item as it lies on the ground, flies into a pocket or sits in a hand (foot at 0, points up)
static func item(k: String) -> Dictionary:
	if not _i.has(k): _i[k] = _item(k)
	return _i[k]
static func _item(k: String) -> Dictionary:
	var g := _gear(k); if not g.is_empty(): return g
	if M.has("face/mesh/i_" + k): return file("face/mesh/i_" + k, "i_" + k)
	var c: int = absi(hash(k)); return own("i_any", [["ball", Vector3(0, 0.14, 0), Vector3.ZERO, Vector3(0.34, 0.28, 0.3), "ffffff", {"through": 0.3, "polish": 0.5}]], 1.0, Color.from_hsv(float(c % 97) / 97.0, 0.45, 0.95))
