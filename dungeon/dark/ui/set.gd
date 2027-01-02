extends RefCounted
## What one has chosen, kept on this machine: sound, looking, hand, picture, name, class, and which lines of the first run have been said.
const Kit := preload("res://dark/ui/kit.gd")
const FILE := "user://settings.json"
const NAMES := ["Hob", "Maud", "Odo", "Agnes", "Wulf", "Edda", "Piers", "Ysolde", "Cuthbert", "Gisela", "Rolf", "Beatrix", "Osric", "Hilde", "Bertram", "Winifred"]
const PICTURE := ["auto", "high", "middle", "low"]
const PIXELS := ["Fine", "Pixels", "Big pixels"]                  # dark/look.gd restyle()
static var on := true                                           # pictures and tests switch it off: nothing is kept
static var v := {"sound": 4, "music": 3, "sense": 3, "left": false, "picture": "auto", "pixels": 1, "name": "", "cls": "", "taught": []}
static var _read := false
static func read() -> void:
	if _read: return
	_read = true
	if on and FileAccess.file_exists(FILE):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE))
		if d is Dictionary: for k in v: if d.has(k) and typeof(d[k]) == typeof(v[k]) or d.get(k) is float: v[k] = int(d[k]) if d[k] is float else d[k]
	if v.name == "": v.name = NAMES[randi() % NAMES.size()]; write()
static func write() -> void:
	if not on: return
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(v))
static func put(k: String, x: Variant, look: Node, input: Node) -> void: v[k] = x; write(); apply(look, input, k)
static func apply(look: Node, input: Node, what := "") -> void:       # what: only this one
	if what in ["", "sound", "music"]:
		for b in [["Effects", v.sound], ["Music", v.music]]: var i := AudioServer.get_bus_index(b[0]); if i >= 0: AudioServer.set_bus_volume_db(i, linear_to_db(maxf(0.0001, pow(b[1] / 5.0, 1.6) * 1.25)))
	if input: input.sense = [0.5, 0.65, 0.8, 1.0, 1.35, 1.8][v.sense]; input.left = v.left
	if what in ["", "pixels"] and look.has_method("restyle") and not (look.get_parent() and look.get_parent().get("args") is Dictionary and look.get_parent().args.has("pixels")): look.restyle(v.pixels)
	if what in ["", "picture"] and look.has_method("set_tier") and not (look.get_parent() and look.get_parent().get("args") is Dictionary and look.get_parent().args.keys().any(func(q: String) -> bool: return q in ["tier", "shot"])):
		if v.picture != "auto": look.own = false; look.set_tier(PICTURE.find(v.picture) - 1)
		elif what != "": look.own = true
static func taught(k: String) -> bool: return v.taught.has(k)
static func teach(k: String) -> void: if not taught(k): v.taught.append(k); write()
