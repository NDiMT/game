extends RefCounted
## The words of the game: reads story/*.json once (story/FORMAT.md says what is in them) and hands them out by id. No state here: what has happened is in rpg/tale.gd.
##   person talk quest place scene scrap item(id) -> Dictionary, {} if there is none      barks(who, when) -> [{say, if}]      put(kind, id, d) adds one by hand (test places)
const Files := preload("res://core/files.gd")
const DIR := "res://story/"
const LISTS := {"quests": "quest", "places": "place", "scenes": "scene", "scraps": "scrap", "items": "item"}
static var _d := {}
static var _barks := []
static var raw := {}                                            # file name -> what is in it, for whoever needs more: create, stars, words, loading, flags

static func read() -> Dictionary:
	if _d: return _d
	_d = {"person": {}, "talk": {}, "quest": {}, "place": {}, "scene": {}, "scrap": {}, "item": {}}
	for f in _list(DIR): if f.ends_with(".json"): _file(f.get_basename(), _json(DIR + f))
	for f in _list(DIR + "talk/"): if f.ends_with(".json"): _file("talk", _json(DIR + "talk/" + f))
	return _d
static func _list(dir: String) -> PackedStringArray: return DirAccess.get_files_at(dir) if DirAccess.dir_exists_absolute(dir) else PackedStringArray()
static func _json(path: String) -> Variant:
	var j := JSON.new(); if j.parse(FileAccess.get_file_as_string(path)) != OK: push_warning("%s line %d: %s" % [path, j.get_error_line(), j.get_error_message()]); return {}
	return j.data
static func _file(name_: String, x: Variant) -> void:
	raw[name_] = x
	match name_:
		"people": _add("person", _part(x, "people"))
		"talk": _add("talk", _part(x, "talk"))
		"barks": _barks = _part(x, "barks")
		_: if LISTS.has(name_): _add(LISTS[name_], _part(x, name_))
static func _part(x: Variant, k: String) -> Variant: return x.get(k, x) if x is Dictionary else x       # {"quests": [...]} or the list itself
static func _add(kind: String, l: Variant) -> void:               # a list of things with an id, or a dictionary by id
	if l is Array: for e: Variant in l: if e is Dictionary and e.has("id"): _d[kind][e.id] = e
	if l is Dictionary: for k: String in l: if l[k] is Dictionary: var e: Dictionary = l[k]; e.id = k; _d[kind][k] = e
static func put(kind: String, id: String, d: Dictionary) -> void: read(); d.id = id; _d[kind][id] = d

static func cast(d: Dictionary) -> void:                           # words that stand in a place file: test places
	read()
	for k: String in d:
		match k:
			"people": _add("person", d[k].duplicate(true))
			"talk": _add("talk", d[k].duplicate(true))
			"barks": _barks.append_array(d[k])
			_: _add(LISTS[k], d[k].duplicate(true))

static func person(id: String) -> Dictionary: return read().person.get(id, {})
static func talk(id: String) -> Dictionary: return read().talk.get(id, {})
static func quest(id: String) -> Dictionary: return read().quest.get(id, {})
static func place(id: String) -> Dictionary: return read().place.get(id, {})
static func scene(id: String) -> Dictionary: return read().scene.get(id, {})
static func scrap(id: String) -> Dictionary: return read().scrap.get(id, {})
static func item(id: String) -> Dictionary: return read().item.get(id, {})
static func shops() -> Dictionary: read(); return raw.get("items", {}).get("shops", {})
static func all(kind: String) -> Dictionary: return read()[kind]
static func barks(who: String, when: String) -> Array: read(); return _barks.filter(func(b: Dictionary) -> bool: return b.get("who", "") == who and b.get("when", "") == when)
static func add_barks(l: Array) -> void: read(); _barks.append_array(l)
static func name_of(who: String) -> String: return str(person(who).get("name", who.capitalize()))
static func stage(quest_: String, n: int) -> Dictionary:
	for s: Dictionary in quest(quest_).get("stages", []): if int(s.get("n", 0)) == n: return s
	return {}
static func lines(x: Variant) -> Array: return x if x is Array else [] if x == null or str(x) == "" else [str(x)]
static func doing(e: Dictionary, k := "do") -> Array: return lines(e.get(k))
