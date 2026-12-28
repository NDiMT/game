extends RefCounted
## Keeps one game. On a machine of one's own: user://save.json. On a page: there too when the page may keep files, and through web/keep.js (localStorage, else the artifact's own store), which says what works.
##   write(d)   read() -> {} if there is none   there() -> bool   wipe()   where() -> "file" "page" "store" "" (nothing holds: then code() is the only way)   code() / from_code(text)   the whole game as letters to copy
const FILE := "user://save.json"
const OLD := "user://save.old.json"                               # the one before, in case the last was cut off
const V := 1
static var on := true                                           # tests and pictures switch it off
static var _mem := ""                                           # the last one written, whatever happens to the file
static var last := 0                                            # ms, when it was written

static func _page() -> JavaScriptObject: return JavaScriptBridge.get_interface("Keep") if OS.has_feature("web") else null
static func write(d: Dictionary) -> void:
	d.v = V; d.when = int(Time.get_unix_time_from_system()); _mem = JSON.stringify(d); last = Time.get_ticks_msec()
	if not on: return
	var p := _page(); if p: p.put(_mem)
	if p and not OS.is_userfs_persistent(): return
	if FileAccess.file_exists(FILE): DirAccess.rename_absolute(FILE, OLD)
	var f := FileAccess.open(FILE, FileAccess.WRITE); if f: f.store_string(_mem); f.close()
static func read() -> Dictionary:
	var l := [_mem]
	if on:
		var p := _page(); if p: l.append(str(p.text))
		for f in [FILE, OLD]: if FileAccess.file_exists(f): l.append(FileAccess.get_file_as_string(f))
	var best := {}
	for t: String in l: var d := _open(t); if d and int(d.get("when", 0)) >= int(best.get("when", 0)): best = d
	return best
static func _open(t: String) -> Dictionary:
	if t.length() < 2: return {}
	var j := JSON.new(); if j.parse(t) != OK or not j.data is Dictionary or int(j.data.get("v", 0)) != V: return {}
	return j.data
static func there() -> bool: return not read().is_empty()
static func wipe() -> void:
	_mem = ""; if not on: return
	for f in [FILE, OLD]: if FileAccess.file_exists(f): DirAccess.remove_absolute(f)
	var p := _page(); if p: p.put("")
static func where() -> String:
	if not OS.has_feature("web") or OS.is_userfs_persistent(): return "file"
	var p := _page(); return str(p.where) if p else ""
## Letters that survive a chat window. A page that keeps nothing at all still lets one go on tomorrow
static func code() -> String:
	var t := JSON.stringify(read()).to_utf8_buffer(); var z := t.compress(FileAccess.COMPRESSION_DEFLATE); return "UB1." + str(t.size()) + "." + Marshalls.raw_to_base64(z).replace("+", "-").replace("/", "_").rstrip("=")
static func from_code(c: String) -> Dictionary:
	var q := c.strip_edges().replace("\n", "").replace(" ", "").split("."); if q.size() != 3 or q[0] != "UB1" or not q[1].is_valid_int() or int(q[1]) > 2000000 or int(q[1]) < 2: return {}
	var b := q[2].replace("-", "+").replace("_", "/"); while b.length() % 4: b += "="
	var z := Marshalls.base64_to_raw(b); if z.is_empty(): return {}
	return _open(z.decompress(int(q[1]), FileAccess.COMPRESSION_DEFLATE).get_string_from_utf8())
