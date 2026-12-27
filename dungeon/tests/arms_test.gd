extends SceneTree
## tools/gd.sh 58 -s tests/arms_test.gd   every family of weapon is there in three cuts and five rarities, is held by its class and by a friend, and stays cheap; two legendaries are never alike
const Arm := preload("res://dark/hands/arm.gd")
const Hands := preload("res://dark/hands/hands.gd")
const Hero := preload("res://dark/heroes/hero.gd")
const Mesh_ := preload("res://dark/hands/mesh.gd")
var bad := 0
func no(t: String) -> void: bad += 1; print("BAD ", t)
func _init() -> void: _run.call_deferred()
func seen(r: RefCounted) -> int:                                # triangles that are not folded away
	var a: Array = Mesh_._part(Mesh_.json(_path).levels[0]); var c: PackedByteArray = a[Mesh.ARRAY_CUSTOM0]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var on := []; for i in r._n: on.append((r._all[i] as Transform3D).basis.get_scale().x > 0.01)
	var n := 0; for i in range(0, ix.size(), 3): if on[c[ix[i] * 4 + 2]]: n += 1
	return n
var _path := ""
func _run() -> void:
	var Gear: GDScript = load("res://game/gear.gd"); var Items: GDScript = load("res://game/items.gd"); var fams: Array = Items.WEAPONS.keys() if "WEAPONS" in Items else Arm.WHOSE.keys(); var most := 0; var dear := ""; var looks := {}
	for f: String in Arm.WHOSE:
		if not FileAccess.file_exists("res://dark/hands/mesh/w_%s.json" % f): no("no mesh " + f); continue
		if not Hands.R.has(f) and not Hands.REST_OF.has(f): no("nobody knows how to hold " + f)
		if not load("res://dark/heroes/deeds.gd").STAND.has(f): no("no stand for " + f)
		if not Arm.SPOT.has(f): no("no place for what is odd on " + f)
		_path = "hands/w_" + f; var cuts := {}
		for s in [3, 4, 5]:
			var a := Arm.new(); a.setup("w:%s:-:%d:%d" % [f, 3, s], 0, true); var shown := []; for b: String in a.rig.names: if b[0] == "k" and a._of_cut(b): shown.append(b)
			cuts[str(shown)] = 1; var n := seen(a.rig); if n > most: most = n; dear = "%s cut %d" % [f, a.look.cut]
			if n > 9600: no("%s cut %d: %d triangles in the hand" % [f, a.look.cut, n])
			a.free()
		if cuts.size() < 3: no("%s has %d cuts" % [f, cuts.size()])
		for s in 40:
			var a := Arm.new(); a.setup("w:%s:-:4:%d" % [f, s], 0, false); if a._odds.size() != 2: no("a legendary without its odd thing: " + f)
			else: looks["%s %d %d %d %s" % [f, a.look.cut, a.look.metal, a.look.cord, a._odds[1].what]] = 1
			a.free()
	for l: String in Arm.LEGEND: if not FileAccess.file_exists("res://dark/hands/mesh/o_%s.json" % Arm.LEGEND[l][1]): no("no odd thing for " + l)
	var tones := {}; for l: String in Arm.LEGEND: tones[Arm.LEGEND[l][0]] = 1
	if tones.size() < Arm.LEGEND.size(): no("two legendaries burn in the same colour")
	print("dearest in the hand: %d triangles (%s); 40 seeds of each legendary look %d ways" % [most, dear, looks.size()])
	for f: String in Arm.WHOSE:                                      # everything one can do with it, in the hand and as a friend
		var c: String = Arm.WHOSE[f]; var h := Hands.new(); root.add_child(h); h.setup(c); h.arm("w:%s:frost:4:11" % f); h.settle(); var e := Hero.new(); root.add_child(e); e.setup(0, c); e.arm("w:%s:frost:4:11" % f)
		if h.weapon.fam != f or e.weapon.fam != f: no("not in the hand: " + f)
		for d in ["swing", "swing2", "heavy", "poke", "shieldup", "bash3", "arrow", "knife", "pierce", "volley", "trap", "bolt", "ring", "fireball", "bead", "censer", "circle", "light", "dodge", "switch"]:
			h.act(d); e.act(d); for i in 9: h.move(3.0, i * 0.1, Vector2(0.01, 0), 0.0, 0.05); e.pose(3.0, 0.0, 0.0, 0.05)
			for n: Node3D in [h.weapon, h._hands[0].n, h._hands[1].n, e.weapon]: if not n.transform.is_finite(): no("%s breaks %s" % [d, f]); break
		h.free(); e.free()
	for f: String in ["bow", "longbow"]:                             # the string: it moves in the frame of the press, comes to the cheek and stays, goes slack with the arrow, and the next one is there before the string can be pulled again; neither hand ever jumps
		var h := Hands.new(); root.add_child(h); h.setup("ranger"); h.arm("w:%s:-:2:5" % f); h.settle(); h.feed = 0.0; var near: float = h._hands[0].n.position.z; var was := [h._hands[0].n.position, h._hands[1].n.position]; var far := 0.0; var pull := 0.45 if f == "bow" else 0.7; var back_ := 0
		for i in 120:
			h.feed = minf(1.0, (i + 1) / 60.0 / pull) if i < 60 else 0.0
			if i == 60: h.act("pierce")
			h.move(0.0, 0.0, Vector2.ZERO, 0.0, 1.0 / 60.0); var now := [h._hands[0].n.position, h._hands[1].n.position]; for k in 2: far = maxf(far, (now[k] as Vector3).distance_to(was[k])); was = now
			if i == 0 and h._draw < 0.08: no("%s: nothing moves in the frame of the press" % f)
			if i == 59 and (h._draw < 0.80 or now[0].z < near + 0.10): no("%s: the string is not at the cheek" % f)
			if i == 60 and (h._draw > 0.01 or h.weapon.loaded): no("%s: the string holds on to the arrow" % f)
			if i > 60 and h._fetch >= 1.0 and back_ == 0: back_ = i - 60
		if far > 0.13: no("%s: a hand jumps %.0f cm in a frame" % [f, far * 100.0])
		if back_ == 0 or back_ > 24: no("%s: the next arrow comes after %d frames" % [f, back_])
		h.free()
	print("%d bad" % bad); quit(1 if bad else 0)
