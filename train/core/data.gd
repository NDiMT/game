extends RefCounted
## All numbers of the game: data/*.json (DESIGN writes them), read once. Nobody else opens these files.
##   ids.<list> -> Array; no(list, id) -> int; id(list, n) -> String        what travels on the line is the place in the list
##   rules wagons(train.json) guns ammo states trinkets crew foes fights map encounters bosses ...: d.<file>.<key>
##   by(list, n)    a number for n players out of a list of four (a plain number stays what it is)
var d := {}
var ids := {}
var _no := {}
func _init() -> void:
	for f in DirAccess.get_files_at("res://data"):
		if f.ends_with(".json"): var j := JSON.new(); var e := j.parse(FileAccess.get_file_as_string("res://data/" + f)); if e != OK: push_error("data/%s line %d: %s" % [f, j.get_error_line(), j.get_error_message()])
		else: d[f.trim_suffix(".json")] = j.data
	ids = d.get("ids", {}); for l: String in ids: if ids[l] is Array: _no[l] = {}; for i: int in ids[l].size(): _no[l][ids[l][i]] = i
func no(l: String, k: String) -> int: return _no.get(l, {}).get(k, -1)
func id(l: String, n: int) -> String: var q: Array = ids.get(l, [""]); return q[clampi(n, 0, q.size() - 1)]
func get_(f: String, k: String, or_: Variant = {}) -> Variant: return d.get(f, {}).get(k, or_)
func gun(k: String) -> Dictionary: return d.arms.guns.get(k, d.arms.guns.values()[0])
func ammo(k: String) -> Dictionary: return d.arms.ammo.get(k, d.arms.ammo.values()[0])
func who(k: String) -> Dictionary: return d.crew.crew.get(k, d.crew.crew.values()[0])
func foe(k: String) -> Dictionary: return _all_foes().get(k, {})
func _all_foes() -> Dictionary: return d.get("foes", {}).get("foes", {})
func trinket(k: String) -> Dictionary: return d.trinkets.trinkets.get(k, {})
func rule(a: String, b: String, or_: Variant = 0.0) -> Variant: return d.rules.get(a, {}).get(b, or_)
static func by(v: Variant, n: int) -> float: return float(v[clampi(n, 1, v.size()) - 1]) if v is Array else float(v)
