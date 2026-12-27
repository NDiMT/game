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
	print("%d bad" % bad); quit(1 if bad else 0)
