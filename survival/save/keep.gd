extends RefCounted
## Keeps worlds: in the page (web/keep.js: localStorage, and the store of the artifact when there is one) or in user://keep/. Every player of a world keeps it, so anybody can go on with it later.
##   ready()    the page has answered (the store may be slow)    list() -> [{id, name, day, when, who}] newest first    read(id) -> bytes of World.pack() or empty    write(world, day, who)    forget(id)
##   token()    who I am, the same for ever in this browser: my pockets in every world are written under it     setting(k, or_) set_(k, v)
##   code(id) / open_code(text)    a world as letters to copy, and back
const World := preload("res://core/world.gd")
const DIR := "user://keep/"
var _js: JavaScriptObject
var _set := {}
var dry := false                                                # tests: nothing is written
func _init(dry_ := false) -> void:
	dry = dry_; if OS.has_feature("web"): _js = JavaScriptBridge.get_interface("Keep")
	if not _js and not dry: DirAccess.make_dir_recursive_absolute(DIR)
	_set = _obj(_read("settings")); if not _set.has("token"): set_("token", "%08x" % (randi() & 0x7fffffff))
func _obj(t: String) -> Dictionary:
	if t == "": return {}
	var j := JSON.new(); return j.data if j.parse(t) == OK and j.data is Dictionary else {}
func ready() -> bool: return _js == null or bool(_js.ready)
func _read(k: String) -> String:
	if _js: return str(_js.text(k))
	return FileAccess.get_file_as_string(DIR + k.validate_filename()) if FileAccess.file_exists(DIR + k.validate_filename()) else ""
func _write(k: String, t: String) -> void:
	if dry: return
	if _js: _js.put(k, t); return
	var f := FileAccess.open(DIR + k.validate_filename() + ".new", FileAccess.WRITE); if f: f.store_string(t); f.close(); DirAccess.rename_absolute(DIR + k.validate_filename() + ".new", DIR + k.validate_filename())
func token() -> String: return str(_set.token)
func setting(k: String, or_: Variant = null) -> Variant: return _set.get(k, or_)
func set_(k: String, v: Variant) -> void: _set[k] = v; _write("settings", JSON.stringify(_set))
func list() -> Array:
	var o := []; var names: Array = str(_js.names()).split("\n", false) if _js else Array(DirAccess.get_files_at(DIR)) if not dry else []
	for n: String in names: if n.begins_with("w-") and not n.ends_with(".new"): var d := _obj(_read(n)); if d.has("b"): o.append({"id": n.substr(2), "name": str(d.get("name", "")), "day": int(d.get("day", 1)), "when": float(d.get("when", 0)), "who": str(d.get("who", "")), "over": bool(d.get("over", false))})
	o.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.when > b.when); return o
func read(id: String) -> PackedByteArray: return Marshalls.base64_to_raw(str(_obj(_read("w-" + id)).get("b", "")))
func write(w: RefCounted, day: int, who: String) -> void: _write("w-" + w.id, JSON.stringify({"v": 1, "name": w.name, "day": day, "when": Time.get_unix_time_from_system(), "who": who, "over": w.fact("over") != null, "b": Marshalls.raw_to_base64(w.pack())}))
func forget(id: String) -> void:
	if _js: _js.drop("w-" + id)
	elif not dry: DirAccess.remove_absolute(DIR + ("w-" + id).validate_filename())
func code(id: String) -> String: return Marshalls.raw_to_base64(read(id))
func open_code(t: String) -> Array: return World.open(Marshalls.base64_to_raw(t.strip_edges()))
