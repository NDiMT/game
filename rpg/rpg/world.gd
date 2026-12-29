extends "res://game/play.gd"
## The world of THE LOW SKY on the machine of Dead Party's rooms: hand-made places (rpg/place.gd), people, what the story says (rpg/tale.gd) and the way from one place to the next. game/play.gd stays the base: hero, monsters, blows, magic, drops and sounds go on reading it.
## What screens may read:   tale rules place here people talk scene near marks barks      what they may call:   use() speak(who) go("town.well") play_scene(id) save_now() watch(quest)
signal spoke(who: String, line: String)                         # a line of a conversation or a scene stands there
signal arrived(place_: String)
signal shown(kind: String, id: String)                          # a page to open: "scrap" id, "shop" who
signal heard(sound: String)                                  # an effect sound:x of the story
signal barked(who: String, line: String, at: Vector3)

const Place := preload("res://rpg/place.gd")
const Story := preload("res://rpg/story.gd")
const Tale := preload("res://rpg/tale.gd")
const Talk := preload("res://rpg/talk.gd")
const Scene := preload("res://rpg/scene.gd")
const Person := preload("res://rpg/person.gd")
const Save := preload("res://rpg/save.gd")
const Keeper := preload("res://rpg/host.gd")
const KEEP := 2                                                # places kept standing besides the one he is in
const CUT := 0.35                                              # s until it is dark

var tale: RefCounted = Tale.new()
var rules: RefCounted
var place: RefCounted                                           # rpg/place.gd
var here := ""
var people := {}                                                # who -> rpg/person.gd, those of this place
var with: Node3D = null                                         # the one he speaks with
var talk: RefCounted = null
var scene: RefCounted = null
var near := {}                                                  # what "use" would do: {kind "person way thing chest scrap", id, words, see, p, do}
var had_pack := {}
var barks := []                                                 # over somebody's head: [{who, line, t}]
var dealing := ""                                               # whose goods lie open while reading is "shop": he keeps looking at one
var reading := ""                                               # a page is open (the hud says so): the world waits with it
var _have_ := {}                                                # place -> {name, place, room, solid, nav, view, people, done, t}
var _making := ""
var _open := {}                                                 # door -> bool
var _armed := {}
var _knocked := -1
var _through := {}
var _cut := {}
var _queue := []
var _near_t := 0.0
var _people_t := 0.0
var _greeted := {}
var _due := 0.0                                                # s until the game is written down; 0 nothing new
var _here_ := {}
var _map := {}

func setup(look_: Node, input_: Node, link_: RefCounted) -> void:
	super(look_, input_, link_); host = Keeper.new(self); path = []
	_new_rules()
func _new_rules() -> void:
	rules = load("res://rules/rules.gd").new() if ResourceLoader.exists("res://rules/rules.gd") else load("res://rpg/bag.gd").new()
	if rules.has_method("setup"): rules.setup(self)
	tale.rules = rules; tale.asked.connect(_asked); tale.quest_moved.connect(_moved_on); tale.liked.connect(func(_w: String, _n: int) -> void: _friends()); tale.flag_set.connect(func(_i: String, _o: bool) -> void: keep(4.0); _people_t = 0.0); tale.got.connect(_got)
func _moved_on(id: String, _n: int) -> void:                     # merchants fill their tables at every stage of the main quest
	keep(1.0); _people_t = 0.0; if id == "main" and rules.has_method("new_day"): rules.new_day()
func _friends() -> void: if rules.has_method("friend"): for w: String in Story.shops(): rules.friend(w, tale.test(Story.shops()[w].get("cheaper", "")))
func step() -> int: return 1
func late() -> float: return 1.0
func company() -> float: return 1.0
func quiet() -> bool: return talk != null or scene != null and scene.still() or reading != "" or not _cut.is_empty()
func _state(_room: int) -> Variant: return [null, null]

# ------------------------------------------------------------------ a new game, an old one
const OPENING := "beginning"                                     # the led scene a new game opens with, where it says "place"
static func start() -> String: return str(Story.scene(OPENING).get("place", "graveyard")) + ".grave"
func new_game(made := {}, at := "") -> void:
	for k in made: tale.made[k] = made[k]
	if made.has("class") and str(made["class"]) in Table.CLASSES: cls = made["class"]
	tale.made["class"] = cls; me.become(cls); rules.new_hero(tale.made); me.kit.gold = int(rules.gold); _paid_ = me.kit.gold; fallen.begin(); go_now(at if at != "" else start() if Place.has(start().get_slice(".", 0)) else "test_yard.gate"); if at == "" and Place.has(start().get_slice(".", 0)): play_scene(OPENING)
func snapshot() -> Dictionary:
	return {"tale": tale.save(), "rules": rules.save(), "kit": [cls, me.kit.ids, me.kit.weapon.id, me.kit.worn], "life": snappedf(me.life / maxf(1.0, me.most), 0.001), "at": [here, snappedf(me.p.x, 0.01), snappedf(me.p.z, 0.01), snappedf(me.yaw, 0.01)], "title": place.say() if place else ""}
func old_game(d: Dictionary) -> void:
	tale.load_(d.get("tale", {})); var k: Array = d.get("kit", []); cls = str(k[0]) if k and str(k[0]) in Table.CLASSES else "knight"; me.become(cls)
	if k.size() > 3:
		for id: String in k[1]: me.kit.take(id)
		if str(k[2]) != "": me.kit.wear(str(k[2]))
		for s: String in k[3]: if str(k[3][s]) != "": me.kit.wear(str(k[3][s]))
	rules.load_(d.get("rules", {})); me.kit.gold = int(rules.gold); _paid_ = me.kit.gold; me.fit(); me.life = clampf(me.most * float(d.get("life", 1.0)), me.most * 0.5, me.most); fallen.begin()
	var a: Array = d.get("at", ["", 0, 0, 0]); if not Place.has(str(a[0])): go_now(start() if Place.has(start().get_slice(".", 0)) else "test_yard.gate"); return
	_enter_place(str(a[0]), {"p": Vector3(a[1], 0, a[2]), "yaw": float(a[3])})
func keep(s := 2.0) -> void: _due = minf(_due, s) if _due > 0.0 else s      # something is worth writing down: soon
func save_now() -> bool:
	if me == null or not me.alive() or phase == "over" or here == "" or phase == "shut": return false
	_note_drops(); _due = 0.0; Save.write(snapshot()); return true

# ------------------------------------------------------------------ places, made ahead and kept for a while
func _entry(n: String) -> Dictionary: var e := {"name": n, "place": null, "view": null, "people": {}, "done": false, "t": ticks, "plan": 0}; return e
func _plan(e: Dictionary) -> void:                                # the plan of a place, in five pieces: the map, the walls, the shell, its own things, its people
	var t0 := Time.get_ticks_usec(); var n: String = e.name
	match int(e.plan):
		0: e.place = Place.of(n); e.spec = e.place.spec()
		1: e.room = e.place.laid_out()
		2: e.solid = Solid.new(e.room); e.nav = Nav.new(e.solid)
		3: var v: Node3D = bare.view(e.room) if bare else View.new(); look.world.add_child(v); e.view = v; v.setup(e.room); v.visible = false
		4:
			if not bare:
				var jobs: Array = e.view._d._jobs; var at := maxi(0, jobs.size() - 3)
				if e.place.calls("build"): for j: Callable in e.place.code.build(e.view._d, e.room): jobs.insert(at, j); at += 1
				for who in _who_is_in(n): jobs.append(_make_person.bind(e, who))
	e.plan += 1; var ms := (Time.get_ticks_usec() - t0) / 1000.0; worst = maxf(worst, ms); if ms > 4.0 and not bare: Heavy.heavy.append([snappedf(ms, 0.1), "plan %d of %s" % [e.plan - 1, n]])
func want(n: String) -> bool:                                    # is it ready? If not, it is made from now on
	if n == here: return true
	if _have_.has(n): _have_[n].t = ticks; return _have_[n].done
	if _making == "" and Place.has(n): _have_[n] = _entry(n); _making = n; _forget(n)
	return false
func _forget(but := "") -> void:                                  # the one he has not been near for the longest time goes
	while _have_.size() > KEEP + int(but != ""):
		var old := ""; for n: String in _have_: if n != but and n != _making and (old == "" or _have_[n].t < _have_[old].t): old = n
		if old == "": return
		_drop_place(_have_[old]); _have_.erase(old)
func _drop_place(e: Dictionary) -> void:
	if not is_instance_valid(e.view): return
	for p: Node in e.people.values(): if is_instance_valid(p): p.give_back()
	e.view.queue_free()
func _build(budget: int) -> void:
	if _making == "" or not _have_.has(_making): _making = ""; return
	var e: Dictionary = _have_[_making]; var t := Time.get_ticks_usec()
	while e.plan < 5 and Time.get_ticks_usec() - t < budget: _plan(e)
	if e.plan == 5 and Time.get_ticks_usec() - t < budget and e.view.step(budget - (Time.get_ticks_usec() - t)): e.done = e.nav.step(maxi(500, budget - (Time.get_ticks_usec() - t)))
	if e.done: _making = ""
	worst = maxf(worst, (Time.get_ticks_usec() - t) / 1000.0)
const Heavy := preload("res://dark/rooms/view.gd")
var wanted := ""                                                  # main.gd: the place to make while one is still at the title or the book
func make_ahead() -> void:
	if _making != "": _build(3500)
	elif wanted != "" and not _have_.has(wanted): want(wanted)
func _ahead() -> void:                                           # what lies behind the nearest way out is made before he asks
	if _making != "" or phase == "shut": return
	var best := ""; var bd := 60.0
	for w: Dictionary in place.ways.values():
		if _have_.has(w.to) and _have_[w.to].done or not Place.has(w.to) or not Tale.out(w.to) or w.to == here: continue
		var p: Vector3 = _way_at(w); var d := p.distance_to(me.p)
		var free := way_free(w); if not free and _have_.size() >= KEEP: continue
		if free: d *= 0.5                                             # one that is still shut only while there is room for it, and after the others
		if d < bd: bd = d; best = w.to
	if best != "": want(best)
func _way_at(w: Dictionary) -> Vector3:
	if w.letter == "": return place.at(w.id)
	var d := Room.door(room, Place.number(w.letter)); return Vector3(d.x, d.y, d.z)
func way_free(w: Dictionary) -> bool: return (tale.test(w.get("if", "")) or tale.has_note(here, "free", w.id)) and not tale.has_note(here, "shut", w.id)

func go(to: String) -> void:                                     # behind a short dark
	if not Tale.out(to.get_slice(".", 0)): shown.emit("end", "part"); return      # that far this version goes
	if _cut.is_empty(): _cut = {"to": to, "t": 0.0}; input.clear()
func go_now(to: String) -> void: _enter_place(to.get_slice(".", 0), {"spot": to.get_slice(".", 1)})
func _cutting() -> void:
	if _cut.is_empty(): return
	_cut.t += dt; look.fade = clampf(_cut.t / CUT, 0.0, 1.0); var n: String = _cut.to.get_slice(".", 0)
	if not Place.has(n): push_warning("no such place: " + str(_cut.to)); _cut = {}; look.fade = 0.0; return
	if want(n) and _cut.t > CUT or _cut.t > 12.0:
		var to: String = _cut.to; _cut = {}; look.fade = 1.0
		if n == here: _stand_at(to.get_slice(".", 1))
		else: go_now(to)
func _stand_at(spot: String) -> void:
	var p: Vector3 = place.at(spot); if not p.is_finite() or absf(p.y) > 50.0: var d0 := Room.door(room, 0); me.place(Room.from_door(d0, Vector3(0, 0, -1.6)), Room.yaw_out(d0) + PI); return
	me.place(solid.resolve(p, Table.HERO.r), place.turn(spot, me.yaw))

func _enter_place(n: String, how: Dictionary) -> void:            # how: {spot} | {p, yaw} | {door, from}: he comes through a door, `from` the room and the door he left by
	var was := {"room": room, "view": view}; var old := here
	if here != "": _leave_place()
	if not _have_.has(n): _have_[n] = _entry(n)
	var e: Dictionary = _have_[n]; _have_.erase(n); if _making == n: _making = ""
	while e.plan < 5: _plan(e)
	if not e.done: e.view.step(); e.nav.step(); e.done = true
	_here_ = e; here = n; place = e.place; spec = e.spec; room = e.room; solid = e.solid; nav = e.nav; view = e.view; people = e.people; _bridge = []
	var visits: int = tale.notes(n, "seen").size(); if visits < 9: tale.note(n, "seen", visits)
	seed_ = hash([n, visits, tale.made.get("name", "")]) % 1000000; tale.here = n
	den = Keeper.plan(place); task = {}; marks = []; _full.clear(); _calm_t = 0.0; stay = 0.0; running = 0.0; offers = []; cards = {}; due.clear(); wall = []
	shots.clear(); zones.clear(); waves.clear(); _later.clear(); _claims.clear(); _kills.clear(); _broken.clear(); _spiked.clear(); used.clear(); pings.clear(); threats.clear(); _moves.clear(); _stands.clear(); _fell = Vector3.INF; _lit = -1
	for m in monsters.values(): m.queue_free()
	monsters.clear(); _dead.clear(); carried.clear(); had_pack.clear(); near = {}; barks.clear(); _open.clear(); _armed.clear(); _knocked = -1; _through = {}; _greeted.clear(); led.clear(); _ajar.clear()
	for d in room.doors: solid.shut[d.id] = true
	var j: int = how.get("door", -1)
	if j >= 0:
		var c := Room.carry(how.from[0], how.from[1], room, me.p, j); me.p = c[0]; me.safe = Room.from_door(Room.door(room, j), Vector3(0, 0, -1.2)); me.turn_world(c[1]); _open[j] = true; solid.shut[j] = false
		if not tale.has_note(n, "seen", "in"): tale.note(n, "seen", "in"); _inward = [Room.yaw_out(Room.door(room, j)) + PI, 1.6, j]
	elif how.has("p") and absf(solid.floor_at(how.p)) < 50.0: me.place(solid.resolve(how.p + Vector3(0, solid.floor_at(how.p) - how.p.y, 0), Table.HERO.r), how.yaw)
	else: _stand_at(str(how.get("spot", "")))
	if was.view and was.view != view: was.view.visible = false; if not bare: was.view._d.visible = false
	look.theme(spec.floor); view.activate()
	if not bare:
		var v: Node3D = view._d; if v.passages.has(0): v.passages[0].visible = j == 0; v.light.shine(0, j == 0)
		view.light.tick(0.0, me.p)
	if j >= 0: view.door(j, true)
	for id in tale.notes(n, "broke"): _smash(int(id), false)
	for c: Dictionary in place.all("chests"): if tale.has_note(n, "open", c.id): var t := _chest(c); if t >= 0 and view.things.has(t): view.things[t].act("open", 1.0)
	phase = ""; since = 0.0; count = 0.0; door = 0; me.arts.enter(); me.kit.tell("enter")
	for d in tale.notes(n, "drops"): if d is Array and d.size() > 3: fallen.put(str(d[0]), Vector3(d[1], d[2], d[3]))
	_settle(true); host.enter(); _forget()
	for k: Variant in tale.notes(n, "called"): if not tale.has_note(n, "won", k): host.call_pack(str(k))      # whom the story had called up and nobody has laid down again
	if place.calls("hour"): place.code.hour(self, tale.hour)
	if place.calls("ready"): place.code.ready(self)
	entered.emit(); arrived.emit(n); if old != "": keep(1.5)
func _leave_place() -> void:
	_note_drops(); for d: Dictionary in fallen.list: if is_instance_valid(d.node): d.node.queue_free()
	fallen.list.clear(); fallen.leave(); _here_.t = ticks
	for i in _stands: if is_instance_valid(i): i.queue_free()
	_have_[here] = _here_
func _note_drops() -> void:
	if here == "": return
	if not tale.places.has(here): tale.places[here] = {}
	tale.places[here].drops = fallen.list.map(func(d: Dictionary) -> Array: return [d.id, snappedf(d.p.x, 0.01), snappedf(d.p.y, 0.01), snappedf(d.p.z, 0.01)])

# ------------------------------------------------------------------ doors
func _doors() -> void:
	if not _through.is_empty():
		_through.t += dt; if _through.t > 0.45 and want(_through.way.to): var q := _through; _through = {}; host.phase = "calm"; tale.run(q.way.get("do")); _enter_place(q.way.to, {"door": q.far, "from": [room, q.door]})
		return
	if phase == "over" or not me.alive(): return
	for d in room.doors:
		var q := Room.to_door(d, me.p); var i: int = d.id; var side := absf(q.x); var in_it := Room.passage_at(room, me.p.x, me.p.z) == i
		if _open.get(i, false):
			if q.z < 0.2 and not in_it: _armed[i] = true
			if in_it and q.z > 0.9 and _armed.get(i, false):
				var w: Dictionary = place.way(i); if w.is_empty() or place.far(w) < 0: continue
				_shut(i); _through = {"door": i, "way": w, "far": place.far(w), "t": 0.0}; host.set_phase("shut"); return
			if not in_it and (q.z < -3.1 or side > 2.6): _shut(i)
			continue
		if side > 1.3 or q.z < -2.2 or q.z > 0.6 or absf(q.y) > 1.2:
			if _knocked == i and (q.z < -3.0 or side > 2.6): _knocked = -1
			continue
		var w: Dictionary = place.way(i); if w.is_empty() or q.z < -float(w.get("near", 2.2)): continue
		if not way_free(w):
			if _knocked != i: _knocked = i; said.emit(str(w.get("shut", "Locked"))); feel.emit("poor", 0.6)
		elif not want(w.to): _pressed = 0.5
		elif unstuck():
			if place.far(w) < 0:                                              # the other side has no door on its map
				if _cut.is_empty(): tale.run(w.get("do")); go(w.to + "." + w.spot)
			else: _open[i] = true; _armed[i] = true; solid.shut[i] = false; view.door(i, true); feel.emit("door", 1.0)      # armed at once: he may stand on the sill already while the place behind is still being made
var _pressed := 0.0                                                 # he stands before a door whose other side is not made yet: that comes first, whatever the picture says
func _shut(i: int) -> void: _open[i] = false; _armed.erase(i); solid.shut[i] = true; view.door(i, false); feel.emit("door", 0.6)
## The first step from here to another place: BFS over all exits. {} if there is none or he is there
func toward(to: String, locked := false) -> Dictionary:                # locked: also through what is shut for him (the people of the town have their own keys)
	if _map.is_empty(): for n: String in Place.names(): _map[n] = Place.of(n).ways
	var from := {here: {}}; var l := [here]
	while l:
		var n: String = l.pop_front()
		for w: Dictionary in _map.get(n, {}).values():
			if from.has(w.to) or n == here and w.has("if") and not locked and not way_free(w): continue
			from[w.to] = w if n == here else from[n]; if w.to == to: return from[w.to]
			l.append(w.to)
	return {}

# ------------------------------------------------------------------ people
func spot_of(who: String) -> String:                             # "place.spot" or "" when he is nowhere
	var d := Story.person(who); var home: String = str(d.get("home", "")); var at := home
	for s: Dictionary in d.get("spots", []): if tale.test(s.get("if", "")): at = str(s.get("at", "")); break
	return at if at == "" or at.contains(".") else home.get_slice(".", 0) + "." + at
func _who_is_in(n: String) -> Array: return Story.all("person").keys().filter(func(w: String) -> bool: return spot_of(w).get_slice(".", 0) == n and spot_of(w) != "")
func _make_person(e: Dictionary, who: String) -> void:
	if e.people.has(who) or not is_instance_valid(e.view): return
	var p := Person.new(); e.view.add_child(p); p.setup(self, who); e.people[who] = p; p.visible = false; var s := spot_of(who).get_slice(".", 1); _put_person(e, p, s)
func _put_person(e: Dictionary, p: Node3D, spot: String) -> void:
	var at: Vector3 = e.place.at(spot); if not at.is_finite(): p.gone(e.solid); return
	p.put(spot, at, e.place.turn(spot, 0.0), e.solid); p.visible = true
func _settle(all := false) -> void:                               # everybody stands where the story wants him. Whoever is seen walks there, or out by the door that leads there; whoever is not seen is simply there
	for who: String in people.keys() + _who_is_in(here):
		var s := spot_of(who); var spot := s.get_slice(".", 1) if s.get_slice(".", 0) == here else ""
		if not people.has(who):
			if spot != "" and (all or not _sees(place.at(spot))): _make_person(_here_, who); if not all: return
			continue
		var p: Node3D = people[who]; if p == with or p.at == spot and (p.visible or spot == "") or p.after or led.has(who): continue
		if all or not (p.visible and _sees(p.p)) and (spot == "" and not p.going or spot != "" and not _sees(place.at(spot)) and p.p.distance_to(me.p) > 12.0): _put_person(_here_, p, spot)
		elif not p.visible: continue
		elif spot != "": p.walk_to(spot, p.WALK)
		elif not p.going and not p.leave("", p.WALK): _put_person(_here_, p, spot)
var led := {}                                                    # who -> true: a led scene moves him now, the story's spots wait (places/*.gd see() sets and clears it)
var _ajar := {}                                                  # door -> s it still stands open for somebody who goes out by it
func lets_out(door_: int) -> bool:                                # a person goes through a door: it opens for him and falls to behind him
	if not solid.shut.has(door_): return false
	if not _open.get(door_, false): solid.shut[door_] = false; view.door(door_, true); if not _ajar.has(door_): feel.emit("door", 0.5)
	_ajar[door_] = 4.0; return true
func left(who: String, w: Dictionary) -> void: if w.door >= 0: _ajar[w.door] = minf(_ajar.get(w.door, 0.0), 1.2)      # he is through and away
func _ajars(dt_: float) -> void:
	for i: int in _ajar.keys():
		_ajar[i] -= dt_; if _open.get(i, false): _ajar.erase(i); continue
		if Room.passage_at(room, me.p.x, me.p.z) == i or people.values().any(func(q: Node3D) -> bool: return q.visible and q.going.get("door", -1) == i and q.p.distance_to(_door_at(i)) < 6.0): _ajar[i] = maxf(_ajar[i], 0.6)
		if _ajar[i] <= 0.0: _ajar.erase(i); solid.shut[i] = true; view.door(i, false); feel.emit("door", 0.4)
func _door_at(i: int) -> Vector3: var d := Room.door(room, i); return Vector3(d.x, d.y, d.z)
func _sees(p: Vector3) -> bool: return p.is_finite() and in_view(p, 0.5) and p.distance_to(me.p) < 40.0
func _people(dt_: float) -> void:
	if _ajar: _ajars(dt_)
	for p: Node3D in people.values(): if p.visible: p.tick(dt_)
	_people_t -= dt_; if _people_t > 0.0: return
	_people_t = 0.5; _settle()
	if quiet(): return
	for p: Node3D in people.values():                                 # a word in passing: when one comes near, when one goes again, and now and then
		if not p.visible: continue
		var far: float = p.p.distance_to(me.p); var g: Array = _greeted.get(p.who, [])      # [when he spoke last, what]
		if phase == "fight":
			if far < 14.0 and bark(p.who, "fight"): return
			continue
		var when := ""
		if g.is_empty(): when = "greet" if far < 4.6 else ""
		elif g[1] == "greet" and far > 4.0 and far < 7.0 and stay - g[0] > 5.0: when = "pass"
		elif stay - g[0] > 45.0 and far < 5.0: when = "pass" if randf() < 0.6 else "greet"
		if when != "" and bark(p.who, when): _greeted[p.who] = [stay, "greet" if g.is_empty() else "pass"]; return
	for m: Node in monsters.values():                                  # the dead talk too, mostly to themselves
		if m.hp <= 0.0 or m.p.distance_to(me.p) > 8.0: continue
		if m.aware():
			if not _greeted.has(m.id): _greeted[m.id] = [stay, "see"]; if randf() < 0.7 and bark(m.kind, "see", m): return
		elif not _greeted.has(-m.id) and bark(m.kind, "idle", m): _greeted[-m.id] = [stay, "idle"]; return
var _last_bark := {}
var _hush := 0.0                                                  # s until somebody may speak again: one voice at a time
## Something said in passing. Only one at a time, and only somebody one sees within 7 m (or `from`, a monster). barks holds {who, line, t, p: over his head}. true: he said it
func bark(who: String, when: String, from: Node = null) -> bool:
	if _hush > 0.0 or not barks.is_empty() or quiet(): return false
	var n: Node = from if from else people.get(who); if who != "you" and (n == null or n.p.distance_to(me.p) > (14.0 if when == "fight" else 8.0) or not in_view(n.p, 0.3) or not solid.sees(me.eye(), n.p + Vector3.UP * 1.5)): return false
	var l := Story.barks(who, when).filter(func(b: Dictionary) -> bool: return tale.test(b.get("if", "")) and b.say != _last_bark.get(who, "")); if l.is_empty(): return false
	var t: String = str(l[randi() % l.size()].say); _last_bark[who] = t; var b := {"who": who, "line": tale.text(t), "t": 1.6 + t.length() * 0.055, "n": n, "own": n != null, "p": _over(n)}; barks = [b]; _hush = b.t + randf_range(3.0, 6.0); barked.emit(who, t, n.p if n else me.p); return true
func _over(n: Node) -> Vector3: return me.eye() + me.forward() if n == null else n.face() + Vector3.UP * 0.42 if n.has_method("face") else n.p + Vector3.UP * (float(n.k.h) + 0.3)
func _barks(dt_: float) -> void:
	_hush -= dt_; if barks.is_empty(): return
	var b: Dictionary = barks[0]; b.t -= dt_; if b.t <= 0.0 or b.own and (not is_instance_valid(b.n) or b.n is Node3D and not b.n.visible or b.n.get("hp") != null and b.n.hp <= 0.0): barks = []; return
	b.p = _over(b.n)
func speak(who: String) -> void:
	for t: Dictionary in Story.person(who).get("talk", []): if tale.test(t.get("if", "")): speak_id(str(t.talk), who); return
	_hush = 0.0; barks = []; bark(who, "greet")
func speak_id(id: String, who := "") -> void:
	if talk != null: return
	var t := Talk.new(tale, id); if t.over: push_warning("no such conversation: " + id); return
	if who == "": who = t.with
	_shot = -1; talk = t; with = people.get(who); barks.clear(); input.clear(); near = {}; me.arts.stop()
	t.moved.connect(_line); t.ended.connect(_talked); _line()
func _line() -> void:
	if talk == null: return
	if talk.line != "": _shot += 1; _shot_t = 0.0 if _shot % 2 == 0 else _shot_t
	if talk.line != "" and people.has(talk.who) and people[talk.who].visible: with = people[talk.who]; _light_up()      # one looks at whoever speaks
	for p: Node3D in people.values(): p.says(p.who == talk.who and talk.line != "", talk.mood, talk.act)
	_sight = _seen_to(str(talk.node.get("look", ""))) if talk.line != "" else Vector3.INF; spoke.emit(talk.who, talk.line)
func _talked() -> void:
	for p: Node3D in people.values(): p.says(false)
	talk = null; with = null; _sight = Vector3.INF; _light_up(); input.clear(); keep(1.0); _use_again = now() + 400; _run_queue()
func play_scene(id: String) -> void:
	if Story.scene(id).is_empty(): push_warning("no such scene: " + id); return
	if scene: scene.leave()
	input.clear(); near = {}; var s := Scene.new(self, id); if s.over: _run_queue(); return
	scene = s; s.ended.connect(func() -> void: scene = null; input.clear(); keep(1.0); _use_again = now() + 400; _run_queue())
func see(scene_: String, what: String, beat: int) -> float: return place.code.see(self, scene_, what, beat) if place and place.calls("see") else 0.0

# ------------------------------------------------------------------ what the story does to the world
func _asked(verb: String, id: String, n: int) -> void:
	if verb in ["shop", "scene", "go", "end"] and (talk != null or scene != null and verb != "scene"): _queue.append([verb, id, n]); return
	match verb:
		"go": go(id)
		"scene": play_scene(id)
		"shop": dealing = id; shown.emit("shop", id)
		"fight": tale.note(here, "called", id); host.call_pack(id)
		"rest":
			if rules.has_method("kneel"): rules.kneel()
			me.heal(me.most, true, true); tale.knelt = [here, snappedf(me.p.x, 0.01), snappedf(me.p.z, 0.01), snappedf(me.yaw, 0.01)]; _knee = KNEEL; feel.emit("kneel", 1.0); keep(KNEEL)
		"open": tale.unnote(here, "shut", id); tale.note(here, "free", id); feel.emit("door", 0.4)
		"shut": tale.unnote(here, "free", id); tale.note(here, "shut", id)
		"end": shown.emit("end", id)
		"sound": heard.emit(id)
		"time": if place.calls("hour"): place.code.hour(self, id)
		"gear": var p: Vector3 = _gift_at if _gift_at.is_finite() else me.p + me.forward() * 1.2; fallen._several(p, p + Vector3.UP * 0.7, 1, 0.5 + n, _rng("gear%d" % ticks), "gear%d" % ticks, n)
const KNEEL := 2.2
var _knee := 0.0
func _kneeling(dt_: float) -> void:                                # down on one knee, and up again
	if _knee <= 0.0: return
	_knee -= dt_; var k := smoothstep(0.0, 0.28, 1.0 - _knee / KNEEL) * smoothstep(0.0, 0.30, _knee / KNEEL); me.cam.position.y -= 0.62 * k; me.cam.rotation.x -= 0.07 * k; look.fade = maxf(look.fade, 0.30 * k); input.move = Vector2.ZERO
## After a death (main.gd wake): he gets up where he knelt last, whole, with all he had but the undertaker's tenth. What lies there stays there; whoever still stood stands at his place again. SYSTEMS.md 7
func rise() -> void:
	var fee: int = rules.fell() if rules.has_method("fell") else 0; host.phase = "calm"; phase = "calm"; me.held = {}; me.grow(1.0); me.life = me.most; look.pain = 0.0; look.fade = 1.0; scene = null; talk = null; with = null; reading = ""; _queue.clear(); _cut = {}; _through = {}
	var a: Array = tale.knelt; if a.size() < 4 or not Place.has(str(a[0])): go_now(start() if not Place.of("graveyard").at("graveside").is_finite() else "graveyard.graveside")
	else: _enter_place(str(a[0]), {"p": Vector3(a[1], 0, a[2]), "yaw": float(a[3])})
	_paid_ = int(rules.gold); me.kit.gold = _paid_; after(1.2, func() -> void: said.emit("The undertaker charges by the visit. %d gold" % fee if fee > 0 else "Again. Nobody charged for it.")); keep(1.0)
var _gift_at := Vector3.INF
func _run_queue() -> void:
	while _queue and talk == null and scene == null: var q: Array = _queue.pop_front(); _asked(q[0], q[1], q[2])
func _got(kind: String, id: String, n: int) -> void:
	match kind:
		"item": if n > 0: said.emit(str(Story.item(id).get("name", id.capitalize())) + (" x%d" % n if n > 1 else "")); feel.emit("card", 0.8)
		"gold": feel.emit("gold", 1.0); if n > 0: _coins(me.p + me.forward() * 0.8 + Vector3.UP * 0.6, n)
		"star": said.emit("A star has your name on it"); feel.emit("card", 1.0)
		"skill": said.emit("%s is now %d" % [id.capitalize(), rules.skill(id)])
		"word":
			if rules.has_method("word"): rules.word(id)
			said.emit("You know a word: %s" % id.to_upper()); feel.emit("grow", 1.0)
		"scrap": shown.emit("scrap", id)
	keep(3.0)

# ------------------------------------------------------------------ what one can use
func _chest(c: Dictionary) -> int:                                # its number among the things of the room
	var p: Vector3 = place.at(c.at); for t in room.things: if t.kind == "chest" and Vector2(t.x - p.x, t.z - p.z).length() < 0.3: return t.id
	return -1
func _offers() -> Array:                                          # everything that could be used here and now, each with its place
	var o := []
	for p: Node3D in people.values(): if p.visible and Story.person(p.who).get("talk", []): o.append({"kind": "person", "id": p.who, "p": p.p, "r": 2.7, "words": "Talk", "see": Story.name_of(p.who), "do": speak.bind(p.who)})
	for w: Dictionary in place.ways.values(): if w.letter == "": o.append({"kind": "way", "id": w.id, "p": place.at(w.id), "r": 2.1, "words": str(w.get("say", "Go")), "see": "", "do": _by_way.bind(w)})
	for c: Dictionary in place.all("chests"): if not tale.has_note(here, "open", c.id) and tale.test(c.get("if", "")): o.append({"kind": "chest", "id": c.id, "p": place.at(c.at), "r": 2.2, "words": "Open", "see": "", "do": _open_chest.bind(c)})
	var had := {}
	for t: Dictionary in place.all("things"):
		if had.has(t.id) or t.has("r") or not tale.test(t.get("if", "")): continue
		had[t.id] = true; if t.get("once", false) and tale.has_note(here, "used", t.id): continue
		o.append({"kind": "scrap" if t.has("scrap") else "thing", "id": t.id, "p": place.at(t.at), "r": float(t.get("reach", 2.0)), "words": str(t.get("use", "Look")), "see": str(t.get("see", "")), "do": _use_thing.bind(t)})
	return o
func _look_for() -> void:
	near = {}; if quiet() or not me.alive() or phase in ["over", "shut"] or not me.held.is_empty(): return
	var hot: bool = phase == "fight" and fallen.danger(); var best := 9.0
	for q: Dictionary in _offers():
		if not q.p.is_finite() or hot and q.kind != "way" or phase == "fight" and q.kind == "person": continue      # nobody chats beside a fight
		var d := Vector2(q.p.x - me.p.x, q.p.z - me.p.z).length(); if d > q.r or absf(q.p.y - me.p.y) > 1.6: continue
		var a := absf(side_of(q.p)) if d > 0.7 else 0.0; if a > 1.0: continue
		var s := d + a * 1.4; if s < best: best = s; near = q
func _by_way(w: Dictionary) -> void:
	if not way_free(w): said.emit(str(w.get("shut", "It does not move"))); feel.emit("poor", 0.6); return
	feel.emit("door", 0.8); tale.run(w.get("do")); go(w.to + "." + w.spot)
func _open_chest(c: Dictionary) -> void:
	var hard := int(c.get("hard", 0))
	if hard > 0 and (not rules.unlock(c.id, hard) if rules.has_method("unlock") else rules.skill("craft") < hard): said.emit("Locked. It takes Craft %d" % hard); feel.emit("poor", 0.6); return
	tale.note(here, "open", c.id); var t := _chest(c); if t >= 0 and view.things.has(t): _moves.append([view.things[t], "open", 0.0, 0.55])
	feel.emit("card", 1.0); _gift_at = place.at(c.at); tale.run(c.get("loot")); if fallen.has_method("chest") and rules.has_method("fell") and not bare: fallen.chest(c.id, place.at(c.at), hard > 0)
	_gift_at = Vector3.INF; keep(1.0)
func _use_thing(t: Dictionary) -> void:
	if t.get("once", false): tale.note(here, "used", t.id)
	tale.run(t.get("do")); if t.has("scrap"): tale.run("scrap:" + str(t.scrap))
	if t.has("scene"): play_scene(str(t.scene))
	elif t.has("talk"): speak_id(str(t.talk))
	keep(1.0)
func _walked() -> void:                                           # things with "r": they happen when one comes that near
	for t: Dictionary in place.all("things"):
		if not t.has("r") or t.get("once", false) and tale.has_note(here, "used", t.id): continue
		var p: Vector3 = place.at(t.at); var in_: bool = p.is_finite() and Vector2(p.x - me.p.x, p.z - me.p.z).length() < float(t.r) and absf(p.y - me.p.y) < 1.8
		if not in_: used.erase("r" + str(t.id)); continue
		if used.has("r" + str(t.id)) or not tale.test(t.get("if", "")): continue
		used["r" + str(t.id)] = true; _use_thing(t); if quiet(): return
func usable() -> String:                                         # the hud picks the sign by it
	if quiet() or not me.alive(): return ""
	if not fallen.near().is_empty() and (near.is_empty() or fallen.near().p.distance_to(me.p) < near.p.distance_to(me.p)): return "loot"
	return {"person": "talk", "way": "way", "chest": "open", "thing": "thing", "scrap": "read"}.get(near.get("kind", ""), "")
func use_words() -> String: return "" if usable() == "" else super() if usable() == "loot" else str(near.words)
func use() -> void:
	if now() < _use_again or usable() == "": return
	_use_again = now() + 400
	if usable() == "loot": fallen.take(); keep(2.0); return
	var q := near; near = {}; if me.hands.has_method("reach") and me.hands.get_method_argument_count("reach") == 0: me.hands.reach()
	q.do.call()

# ------------------------------------------------------------------ every frame
func tick(dt_: float) -> void:
	dt = dt_; ticks += 1; link.poll(dt)
	if room.is_empty(): return
	_doors(); _cutting()                                          # first of all: whoever comes into another place must be seen from there in this very picture
	since += dt; stay += dt; tally.time += dt; tale.seconds += dt; if _inward: _look_in()
	_purse()
	if talk or scene and scene.still() or not _cut.is_empty() or reading != "": input.take_look(); input.move = Vector2.ZERO; input.release("attack"); for n in ["dodge", "skill1", "skill2", "use"]: input.pressed(n)
	if with or talk and _sight.is_finite(): _face(dt)
	if _low != (talk != null or reading != ""): _low = not _low; me.hands.show_hands(not _low)      # nobody speaks past a sword
	for l in _later.duplicate():
		l[0] -= dt
		if l[0] <= 0.0: _later.erase(l); l[1].call()
	_hurry(); me.tick(dt); _closer(dt); _kneeling(dt); fallen.tick(dt); _quietly(); _marks(dt); shots.tick(dt); zones.tick(dt); _shocks(dt); _spikes()
	if not _claims.is_empty(): link.tell("hits", _claims.values(), Link.HOST); _claims = {}
	host.tick(dt); phase_is(host.phase); since = host.since
	for m in monsters.values(): if m.hp > 0.0: m.every_tick(dt)
	_threats(); _people(dt); if scene: scene.tick(dt)
	if place.calls("tick"): place.code.tick(self, dt)
	_near_t -= dt; if _near_t <= 0.0: _near_t = 0.1; _look_for(); if not quiet() and phase in ["calm", "fight"] and me.alive(): _walked()
	if input.pressed("use"): use()
	input.show_use = usable() != ""
	_barks(dt)
	_pressed -= dt; _build(9000 if _pressed > 0.0 else 4000); if ticks % 20 == 0: _ahead()
	if _due > 0.0 and not quiet() and phase == "calm": _due -= dt; if _due <= 0.0: save_now()
	view.light.tick(dt, me.eye() if gaze == null else gaze)
var _low := false
var _inward := []                                                # [yaw, s]: the first look into a new place, whichever way he came through the door
func _look_in() -> void:                                         # his own thumb, a talk or a fight end it at once
	_inward[1] -= dt; if _inward[1] <= 0.0 or input._look != Vector2.ZERO or talk or scene and scene.still() or phase == "fight": _inward = []; return
	me.yaw = lerp_angle(me.yaw, _inward[0], minf(1.0, dt * 3.4)); me.pitch = lerpf(me.pitch, 0.0, minf(1.0, dt * 3.4))
	if Room.passage_at(room, me.p.x, me.p.z) != _inward[2]: return
	var d: Dictionary = Room.door(room, _inward[2]); var q: Vector3 = Room.from_door(d, Vector3(0, 0, Room.to_door(d, me.p).z)) - me.p; q.y = 0.0      # and to the middle of the gateway: not into its post
	me.p = solid.move(me.p, q * minf(1.0, dt * 4.0), Table.HERO.r)
var _paid_ := 0
func _purse() -> void:                                            # fights and shops of Dead Party count in the kit, the story in the rules: one purse
	if me.kit.gold != _paid_: rules.gold = maxi(0, int(rules.gold) + me.kit.gold - _paid_)
	me.kit.gold = int(rules.gold); _paid_ = me.kit.gold
## While one talks: the eyes go to the speaker and the view closes in until head and shoulders fill the upper part of the picture. A place whose led scene holds the camera itself sets close_up = false (and true again)
var close_up := true
var _close := 0.0                                                 # 0..1
var _near_fov := 40.0
var _lamped: Node3D = null
var _sight := Vector3.INF                                         # "look" of a node of the talk: while its lines stand one looks there and not at the speaker
func _seen_to(s: String) -> Vector3:
	if s == "": return Vector3.INF
	if s.contains(","): var y := -deg_to_rad(float(s.get_slice(",", 0))); var x := deg_to_rad(float(s.get_slice(",", 1))); return me.eye() + Vector3(-sin(y) * cos(x), sin(x), -cos(y) * cos(x)) * 60.0
	var p: Vector3 = place.at(s.get_slice("^", 0)) if place else Vector3.INF; return p + Vector3.UP * (float(s.get_slice("^", 1)) if s.contains("^") else 0.7) if p.is_finite() and absf(p.y) < 50.0 else Vector3.INF
## how a talk is framed: every second line another picture, near, half, a little aside (never towards the answers on the right), and each comes slowly nearer
const SHOTS := [[0.47, 0.0], [0.72, 0.10], [0.40, 0.03], [0.62, 0.0]]
var _shot := 0; var _shot_t := 0.0
func _framed() -> Array: return SHOTS[(_shot / 2) % SHOTS.size()]
func _face(dt_: float) -> void:
	if not close_up: return
	if _sight.is_finite():
		var q: Vector3 = _sight - me.eye(); me.yaw = lerp_angle(me.yaw, atan2(-q.x, -q.z), minf(1.0, dt_ * 3.2)); me.pitch = lerpf(me.pitch, clampf(atan2(q.y, Vector2(q.x, q.z).length()) - deg_to_rad(look.fov) * 0.09, -0.8, 0.8), minf(1.0, dt_ * 3.2)); return
	var d: Vector3 = with.face() - me.eye(); var y := atan2(-d.x, -d.z); var x := atan2(d.y, Vector2(d.x, d.z).length()) - deg_to_rad(look.fov) * 0.11; y -= deg_to_rad(look.fov) * 1.9 * float(_framed()[1])
	me.yaw = lerp_angle(me.yaw, y, minf(1.0, dt_ * 5.0)); me.pitch = lerpf(me.pitch, x, minf(1.0, dt_ * 5.0))
func _closer(dt_: float) -> void:                                 # after me.tick, which sets the view anew each frame
	var on := (with != null or _sight.is_finite()) and close_up and talk != null; _close = move_toward(_close, 1.0 if on else 0.0, dt_ * (1.8 if on else 2.6))
	if on and _sight.is_finite(): _near_fov = lerpf(_near_fov, 46.0, minf(1.0, dt_ * 2.5))
	elif on: _shot_t += dt_; _near_fov = lerpf(_near_fov, clampf(rad_to_deg(2.0 * atan(float(_framed()[0]) * (1.0 - 0.08 * smoothstep(0.0, 7.0, _shot_t)) / maxf(0.5, with.face().distance_to(me.eye())))), 20.0, 66.0), minf(1.0, dt_ * 4.0) if _close > 0.1 else 1.0)
	if _close > 0.0: look.fov = lerpf(look.fov, _near_fov, smoothstep(0.0, 1.0, _close))
func _light_up() -> void:                                         # a talk has its own light: a low warm one from the side, a cold edge (dark/people/person.gd)
	if _lamped == with: return
	if is_instance_valid(_lamped) and _lamped.alive: _lamped.body.talk_over()
	_lamped = with if close_up else null; if _lamped and _lamped.alive and not bare: _lamped.body.lit_for_talk(view.light, me.eye(), -1.0 if hash(_lamped.who) % 2 else 1.0, 0.45)
func _quietly() -> void:
	for m in _moves.duplicate():
		m[2] += dt
		if not is_instance_valid(m[0]): _moves.erase(m); continue
		m[0].act(m[1], clampf(m[2] / m[3], 0.0, 1.0)); if m[2] >= m[3]: _moves.erase(m)
	var hold := [me.kit.weapon.id]; if hold != _told: _told = hold; link.tell("arm", [me.kit.weapon.id])
func phase_is(s: String) -> void:
	if s == phase: return
	var was := phase; phase = s
	if s == "fight" and was != "": feel.emit("wake", 1.0)
	if s == "calm" and was == "fight": keep(2.0)
func _look_about() -> void:                                       # where the quest he follows leads: the spot itself or the way out towards it
	marks = []; task = {}; var id: String = tale.watch(); if id == "": return
	for g: Dictionary in tale.goals(id):
		if g.done: continue
		if task.is_empty(): task = {"kind": "goal", "words": g.say, "left": 0, "all": 0, "quest": id}
		if g.at == "": continue
		var to: String = g.at.get_slice(".", 0); var p := Vector3.INF
		if to == here:
			p = place.at(g.at.get_slice(".", 1))
			for q: Node3D in people.values(): if q.visible and q.at == g.at.get_slice(".", 1): p = q.p
		else: var w := toward(to); if w: p = _way_at(w)
		if p.is_finite(): _mark("goal", p + Vector3.UP * 0.6); return
func _marks(dt_: float) -> void:
	_marks_t -= dt_
	if _marks_t <= 0.0: _marks_t = 0.25; _look_about()
	for m in marks: m.side = side_of(m.p); m.far = m.p.distance_to(me.p); m.seen = absf(m.side) < 0.8 and solid.sees(me.p + Vector3.UP * 1.5, m.p)
func watch(quest: String) -> void: tale.watched = quest; _marks_t = 0.0

# ------------------------------------------------------------------ what happens
func alive_in(i: int) -> int: return monsters.values().reduce(func(n: int, m: Node) -> int: return n + int(m.hp > 0.0 and (m.pack_ == i or m.pack_ < 0 and m.get("again") == true)), 0)
func add_monster(id: int, kind: String, p: Vector3, yaw: float, rule := "") -> Node:
	var m := super(id, kind, p, yaw, rule)
	if m.pack_ >= 0: had_pack[m.pack_] = true
	return m
func _dies(id: int, by: String, frozen: bool, away: bool) -> void:
	var i: int = Packs.pack_of(id); if i >= 0 and i < place.all("packs").size(): tale.note(here, "dead", "%s:%d" % [place.all("packs")[i].id, (id % 1000 - 1) % Packs.EACH])
	super(id, by, frozen, away)
func _smash(id: int, loud: bool) -> void:
	if loud: tale.note(here, "broke", id)
	super(id, loud)
func _heard(from: String, what: String, a: Array) -> void: if what != "clear": super(from, what, a)
func close() -> void:
	for e in _have_.values(): _drop_place(e)
	_have_.clear(); super()
