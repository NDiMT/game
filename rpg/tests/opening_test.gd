extends SceneTree
## tools/gd.sh 50 -s tests/opening_test.gd   the first six minutes: do scene, place, book and sky still fit together? Prints what is wrong in plain words.
const Night := preload("res://dark/sky/sky.gd")
const Files := preload("res://core/files.gd")
const Rules := preload("res://rules/rules.gd")
const Stars := preload("res://rules/stars.gd")
const Flesh := preload("res://dark/people/flesh.gd")
const Place := preload("res://rpg/place.gd")
var n := 0
var bad := 0
func ok(yes: bool, what: String) -> void:
	n += 1
	if not yes: bad += 1; print("BAD ", what)
func _init() -> void:
	_scenes(); _place(); _sky(); _book()
	print("OPENING ", n, " checks, ", bad, " bad"); quit(1 if bad else 0)
func _beats(id: String) -> Array:
	for s: Dictionary in Files.json("story/scenes.json").scenes: if s.id == id: return s.beats
	return []
func _scenes() -> void:                                            # rpg/opening.gd knows the beats by their numbers
	var b := _beats("beginning"); ok(b.size() >= 17, "beginning has %d beats" % b.size())
	for i: int in [0, 5, 11, 14]: ok(b[i].has("see"), "beginning beat %d is no longer something to see" % i)
	for q: Array in [[4, "KNOCK", "tap"], [8, "KNOCK", "tap"], [10, "PUSH", "hold"], [16, "CLIMB OUT", "hold"]]: ok(b[q[0]].get("word", "") == q[1] and b[q[0]].get("how", "") == q[2], "beginning beat %d is no longer %s" % [q[0], q[1]])
	var l := _beats("look_up"); ok(l[0].get("how", "") == "look" and l[1].has("see") and l[4].get("how", "") == "drag" and l[5].has("see"), "look_up is another scene now")
func _place() -> void:
	var p: RefCounted = Place.of("graveyard"); var g: Vector3 = p.at("grave")
	for s: String in ["odo_stands", "dean_stands", "tobit_stands", "josse_stands", "wenna_stands", "graveside"]:
		var q: Vector3 = p.at(s); ok(q.is_finite(), "no spot " + s); ok(q.distance_to(g) > 0.9 and q.distance_to(g) < 7.0, "%s stands %.1f m from the grave" % [s, q.distance_to(g)])
	for s: String in ["lunt", "risers", "gate", "rest", "tam"]: ok(p.at(s).is_finite(), "no spot " + s)
	ok(p.at("lunt").distance_to(g) < 9.0, "Lunt comes up far away")
func _sky() -> void:
	var fig: Dictionary = Files.json("dark/sky/figures.json"); var all := Stars.all(); ok(all.size() == 72, "there are %d stars" % all.size()); var hole := Night.dir(Night.HOLE.x, Night.HOLE.y)
	for c: String in Night.AT:
		ok(fig.has(c), "nobody has engraved " + c); var near := {}
		for s: Dictionary in Stars.of(c):
			var best := 9.0
			for st: Array in fig[c]: for i in range(1, st.size() - 3, 2): best = minf(best, Geometry2D.get_closest_point_to_segment(Vector2(s.x, s.y), Vector2(st[i], st[i + 1]), Vector2(st[i + 2], st[i + 3])).distance_to(Vector2(s.x, s.y)))
			if best > 0.13: near[s.id] = snappedf(best, 0.01)
		ok(near.is_empty(), "stars beside their figure: %s" % near)
	for a in 72:
		var r := Night.at(all[a]); ok(rad_to_deg(r.angle_to(hole)) > Night.HOLE.z, all[a].id + " stands in the round place"); ok(r.y > 0.2, all[a].id + " stands behind the hills")
		for b in a: if rad_to_deg(r.angle_to(Night.at(all[b]))) < 1.6: ok(false, "a finger cannot tell %s from %s" % [all[a].id, all[b].id])
	var who := {}
	for c: Dictionary in Files.json("story/stars.json").constellations: for s: Dictionary in c.stars: who["%s%d" % [c.id, int(s.n)]] = s
	for s: Dictionary in all: ok(who.has("%s%d" % [s.constellation, int(s.order)]), "nobody is " + s.id)
	for c: String in ["knight", "ranger", "mage", "cleric"]:           # the first star: everybody has at least one to choose
		var r: RefCounted = Rules.new(); r.new_hero({"class": c, "name": "x"}); r.stars = 1; var may := all.filter(func(s: Dictionary) -> bool: return r.why_not(s.id) == ""); ok(may.size() > 0, "a %s has no star to light" % c)
		if may: ok(r.light(may[0].id) and r.stars == 0 and r.lit.has(may[0].id), "it does not light for a " + c)
func _book() -> void:
	var B: GDScript = load("res://rpg/ui/book.gd"); var d: Dictionary = Files.json("story/create.json"); var by := {}
	for s: Dictionary in d.screens: by[s.id] = s
	for l: Array in B.LINES: ok(by.has(l[0]) and str(by[l[0]].odo) != "", "Odo says nothing at " + l[0])
	var c: Dictionary = B.get_script_constant_map()
	ok(c.SKINS.size() == Flesh.TONES.size() and c.EYES.size() == Flesh.IRIS.size() and c.HUES.size() == Flesh.LOCKS.size(), "the words for colours do not fit the colours")
	for h: String in c.HAIR: ok(h == "" or Flesh.hairs().has(h), "no such hair " + h); ok(c.STYLES.has(h), "no word for " + h)
	for o: Dictionary in by.marks.options: ok(c.SCARS.has(o.id), "no such mark " + o.id)
	var b: Control = B.new(); b._d = d
	for i in 300:
		b.touched_ = {}; b._rng.seed = i; b._by_eye(); b.made.name = "x"; var m: Dictionary = b._made_()
		if not (m.look.body == (1 if m.body == "woman" else 0) and m.look.hair in c.HAIR and int(m.look.beard) in range(8) and (m.look.body == 0 or m.look.beard == 0) and m["class"] in ["knight", "ranger", "mage", "cleric"]): ok(false, "a strange body: %s" % m); break
		for l: Array in B.LINES: if b._value(l[0]) == "": ok(false, "an empty line " + l[0])
	ok(true, ""); b.free()
