extends RefCounted
## Keeps what belongs to this player: in the page (web/keep.js: localStorage, and the store of the artifact when there is one) or in user://keep/.
##   ready()  the page has answered     token()  who I am, the same for ever in this browser     setting(k, or_) set_(k, v)
##   cogs unlocks: what I own, for all runs; earn(n) buy(id, price) -> bool; save_()       best: {runs, won, far}
##   run() -> Array the run I can go on with, or []       keep_run(a) [] forgets it       (kept by every player of a run: whoever has it can go on with it)
const Pack := preload("res://net/pack.gd")
const DIR := "user://keep/"
var _js: JavaScriptObject
var _set := {}
var cogs := 0
var unlocks: Array = []
var best := {"runs": 0, "won": 0, "far": 0}
var dry := false                                                # tests: nothing is written
func _init(dry_ := false) -> void:
	dry = dry_; if OS.has_feature("web"): _js = JavaScriptBridge.get_interface("Keep")
	if not _js and not dry: DirAccess.make_dir_recursive_absolute(DIR)
	open()
func open() -> void:                                             # again when the page's store has answered
	_set = _obj(_read("settings")); if not _set.has("token"): set_("token", "%08x" % (randi() & 0x7fffffff))
	var q := _obj(_read("depot")); cogs = int(q.get("cogs", 0)); unlocks = (q.get("unlocks", []) as Array).map(func(x: Variant) -> String: return str(x)); best.merge(q.get("best", {}), true)
func _obj(t: String) -> Dictionary:
	if t == "": return {}
	var j := JSON.new(); return j.data if j.parse(t) == OK and j.data is Dictionary else {}
func ready() -> bool: return _js == null or bool(_js.ready)
func _read(k: String) -> String:
	if dry: return ""
	if _js: return str(_js.text(k))
	return FileAccess.get_file_as_string(DIR + k.validate_filename()) if FileAccess.file_exists(DIR + k.validate_filename()) else ""
func _write(k: String, t: String) -> void:
	if dry: return
	if _js: _js.put(k, t); return
	var f := FileAccess.open(DIR + k.validate_filename() + ".new", FileAccess.WRITE); if f: f.store_string(t); f.close(); DirAccess.rename_absolute(DIR + k.validate_filename() + ".new", DIR + k.validate_filename())
func token() -> String: return str(_set.token)
func setting(k: String, or_: Variant = null) -> Variant: return _set.get(k, or_)
func set_(k: String, v: Variant) -> void: _set[k] = v; _set["when"] = Time.get_unix_time_from_system(); _write("settings", JSON.stringify(_set))
func save_() -> void: _write("depot", JSON.stringify({"v": 1, "when": Time.get_unix_time_from_system(), "cogs": cogs, "unlocks": unlocks, "best": best}))
func earn(n: int) -> void: cogs += n; save_()
func buy(id: String, price: int) -> bool:
	if unlocks.has(id) or cogs < price: return false
	cogs -= price; unlocks.append(id); save_(); return true
var _run := []
func run() -> Array:
	if _run: return _run
	var b := Marshalls.base64_to_raw(str(_obj(_read("run")).get("b", ""))); var x: Variant = Pack.decode(b) if b else null; return x if x is Array else []
func keep_run(a: Array) -> void: _run = a; _write("run", JSON.stringify({"v": 1, "b": Marshalls.raw_to_base64(Pack.encode(a)) if a else "", "when": Time.get_unix_time_from_system()}))
