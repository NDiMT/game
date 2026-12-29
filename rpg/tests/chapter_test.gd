extends SceneTree
## tools/gd.sh 58 -s tests/chapter_test.gd [-- runs=60]     The whole chapter with the game's own reader (rpg/tale.gd, rpg/talk.gd) and the real rules, without places and without fights: somebody who does anything at random.
## story/check.mjs plays the same with its own small reader. Both must come to the end: then the format, the texts, the reader and the rules mean the same.
const Story := preload("res://rpg/story.gd")
const Tale := preload("res://rpg/tale.gd")
const Talk := preload("res://rpg/talk.gd")
const Rules := preload("res://rules/rules.gd")
const MADE := [{"class": "knight", "body": "man"}, {"class": "ranger", "body": "woman"}, {"class": "mage", "body": "man"}, {"class": "cleric", "body": "woman"}]
var tale: RefCounted
var rng := RandomNumberGenerator.new()
var used := {}
var after := []
var over := false
var bad := {}
var seen := {}

func _initialize() -> void:
	Tale.part = 2
	var runs := 60; for a in OS.get_cmdline_user_args(): if a.begins_with("runs="): runs = int(a.get_slice("=", 1))
	var ends := {}; var steps := 0; var stars := 0
	for i in runs:
		var n := _run(i); steps += n; stars += tale.rules.stars
		if not over: _bad("run %d stands still in %s at %s" % [i, tale.here, tale.quests])
		for q: String in tale.quests: var k := "%s/%d" % [q, tale.ends.get(q, -2)]; ends[k] = ends.get(k, 0) + 1
	var missing := []; for t: String in Story.all("talk"): for n: Dictionary in Story.talk(t).get("nodes", []): if not seen.has(t + "." + n.id): missing.append(t + "." + n.id)
	if runs >= 60 and missing.size() > 25: _bad("never seen: " + str(missing))
	for b: String in bad: print("  ", b, "  x", bad[b])
	print("%d runs, %d steps each, %.1f story stars each, %d nodes not seen, endings %s" % [runs, steps / runs, stars / float(runs), missing.size(), ends]); print("CHAPTER bad ", bad.size()); quit(1 if bad else 0)
func _bad(s: String) -> void: bad[s] = bad.get(s, 0) + 1

func _run(i: int) -> int:
	rng.seed = i + 1; used = {}; after = []; over = false; var r := Rules.new(); tale = Tale.new(); tale.rules = r
	tale.made = MADE[i % 4].merged({"name": "Wilhelmina12", "origin": "river"}); r.new_hero(tale.made); tale.asked.connect(_asked)
	tale.liked.connect(func(_w: String, _n: int) -> void: for w: String in Story.shops(): r.friend(w, tale.test(Story.shops()[w].get("cheaper", ""))))
	_to("graveyard.grave"); _scene("beginning"); _settle(); var n := 0
	while not over and n < 4000:
		n += 1; var l := _can(); if l.is_empty(): break
		l[rng.randi() % l.size()].call(); _settle()
		if n == 300: tale.load_(JSON.parse_string(JSON.stringify(tale.save()))); r.load_(JSON.parse_string(JSON.stringify(r.save())))      # and once a night's sleep between
	return n
func _to(at: String) -> void: tale.here = at.get_slice(".", 0); tale.note(tale.here, "seen", 0)
func _asked(verb: String, id: String, _n: int) -> void:
	match verb:
		"go": _to(id)
		"scene", "fight": after.append([verb, id])
		"end": over = true
		"shop": if not Story.shops().has(id): _bad("no shop " + id)
func _settle() -> void:
	while after and not over:
		var a: Array = after.pop_front()
		if a[0] == "scene": _scene(a[1])
		else: for p: Dictionary in Story.all("place").values(): for k: Dictionary in p.get("packs", []): if k.id == a[1]: _fight(p.id, k)
func _fight(p: String, k: Dictionary) -> void: tale.note(p, "won", k.id); tale.run(k.get("then"))
func _talk(id: String) -> void:
	var t := Talk.new(tale, id); var n := 0
	while not t.over:
		n += 1; if n > 400: _bad("talk %s never ends" % id); return
		seen[id + "." + str(t.node.id)] = true; if t.line.contains("{") or t.line.length() > 90: _bad("line in %s: %s" % [id, t.line])
		if t.choices.is_empty(): t.tap(); continue
		var l := range(t.choices.size()).filter(func(i: int) -> bool: return t.choices[i].ok); if l.is_empty() or t.choices.size() > 5: _bad("choices in %s.%s" % [id, t.node.id]); return
		for c: Dictionary in t.choices: if not c.ok and (c.need == "" or c.need == "[]"): _bad("grey without a word: " + c.say)
		t.pick(l[rng.randi() % l.size()])
func _scene(id: String) -> void:
	if Story.scene(id).is_empty(): _bad("no scene " + id); return
	for b: Dictionary in Story.scene(id).beats:
		if over or not tale.test(b.get("if", "")): continue
		tale.run(b.get("do")); if b.has("talk"): _talk(b.talk)
func _can() -> Array:
	var p: Dictionary = Story.place(tale.here); var l := []; var had := {}
	for e: Dictionary in p.exits: if tale.test(e.get("if", "")): l.append(func() -> void: tale.run(e.get("do")); _to(e.to))
	for w: String in Story.all("person"):
		var at := ""; for s: Dictionary in Story.person(w).spots: if tale.test(s.get("if", "")): at = s.at; break
		if at.get_slice(".", 0) == tale.here and w != "king": l.append(func() -> void: for t: Dictionary in Story.person(w).talk: if tale.test(t.get("if", "")): _talk(t.talk); return)
	for t: Dictionary in p.things:
		if had.has(t.id) or not tale.test(t.get("if", "")) or t.get("once", false) and tale.has_note(tale.here, "used", t.id): continue
		had[t.id] = true; l.append(func() -> void: _use(t))
	for c: Dictionary in p.chests: if not tale.has_note(tale.here, "open", c.id) and tale.test(c.get("if", "")): l.append(func() -> void: tale.note(tale.here, "open", c.id); tale.run(c.loot))
	for k: Dictionary in p.packs: if k.wakes != "call" and not tale.has_note(tale.here, "won", k.id) and tale.test(k.get("if", "")): l.append(_fight.bind(tale.here, k))
	return l
func _use(t: Dictionary) -> void:                                 # exactly as rpg/world.gd _use_thing
	if t.get("once", false): tale.note(tale.here, "used", t.id)
	tale.run(t.get("do")); if t.has("scrap"): tale.run("scrap:" + str(t.scrap))
	if t.has("scene"): _scene(str(t.scene))
	elif t.has("talk"): _talk(str(t.talk))
