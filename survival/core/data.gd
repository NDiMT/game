extends RefCounted
## data/*.json (DESIGN) as the code wants it. The only file that reads data/; whoever needs something else from there adds it here (ask FRAME).
##   no(kind) -> number on the line      kind(no)      name(kind)
##   item(k)    the line of things.json items, or of dishes.json: stack fuel food[hunger health mind] rot roast pot bed slot does uses harm reach light burn_time places plant heals more_slots stops ...
##   thing(k)   what stands in the world, its state worked in: "tuliptree:stump", "berry_bush:picked". Always there: name do size solid tall. Also:
##       do      [{verb, tool (item or ""), time (one go), strikes (blows) , gives [[item, least, most, chance]], left (kind afterwards, "" = nothing), mind, only [hours] ...}] best first
##       grows   {to (kind), secs, jitter}      light {reach [empty, full], most, start, gain, out (kind), takes, warm, cooks}      burns {secs catch spread to}      holds (chest)      opens "bench"
##   blow(k)    how one strikes with it: harm every sta reach arc shove guard edge heavy ...      load_of(k) its weight      arms skills rites folk defeat ruin   the RPG files as they are
##   beast(k) person(k) land(k) recipe(id) recipes groups dishes day lands places mystery
## STATES stand in saves: only ever append.
const STATES := ["sprout", "young", "grown", "old", "stump", "burnt", "picked", "gone", "emptied", "opened", "cracked", "cold", "one", "two", "three", "caught", "lit", "mended", "ripe", "empty", "cooking", "ready", "sunk", "growing"]
const PEOPLE := {"odile": {"name": "Odile"}, "barnaby": {"name": "Barnaby"}, "tuva": {"name": "Tuva"}, "lucian": {"name": "Lucian"}}
var ids := {}
var items := {}
var things := {}
var beasts := {}
var people := {}
var lands := {}                                                 # the whole of lands.json
var day := {}
var mystery := {}
var hands := {}
var recipes: Array = []
var groups: Array = []
var arms := {}                                                  # families fight load mend (arms.json); its items are in items
var skills := {}                                                # paths skills words buttons touch
var rites := {}
var folk := {}
var defeat := {}
var ruin := {}
var dishes: Array = []                                          # highest rank first
var _thing := {}
var _no := {}
var _kind := {}

static func read(n: String) -> Dictionary:
	var f := "res://data/%s.json" % n; if not FileAccess.file_exists(f): return {}
	var j := JSON.new(); if j.parse(FileAccess.get_file_as_string(f)) != OK or not j.data is Dictionary: push_error("data/%s.json line %d: %s" % [n, j.get_error_line(), j.get_error_message()]); return {}
	return whole(j.data)
static func whole(x: Variant) -> Variant:                        # JSON knows only floats
	if x is float and x == floorf(x) and absf(x) < 1e9: return int(x)
	if x is Array: return x.map(whole)
	if x is Dictionary:
		var o := {}; for k: String in x: o[k] = whole(x[k])
		return o
	return x
func _init() -> void:
	ids = read("ids"); var t := read("things"); items = t.get("items", {}); things = t.get("things", {}); hands = t.get("hands", {}); arms = read("arms"); items.merge(arms.get("items", {})); skills = read("skills"); rites = read("rites"); folk = read("folk"); defeat = read("defeat"); ruin = read("ruin"); day = read("day"); lands = read("lands"); mystery = read("mystery")
	beasts = read("creatures").get("creatures", {}); var r := read("recipes"); recipes = r.get("recipes", []); groups = r.get("groups", [])
	var p := read("people"); people = p.get("people", p); people.erase("note"); if people.is_empty(): people = PEOPLE
	dishes = read("dishes").get("dishes", []); dishes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.rank > b.rank)
	for d: Dictionary in dishes: items[d.id] = d.merged({"kind": "food", "stack": 10, "dish": true})
	for q: Dictionary in recipes: q.n = q.get("n", 1); q.makes = q.get("makes", q.id); if q.at == "hand": q.at = ""
	var at := 1
	for c: Array in [["items", items, 1], ["dishes", {}, 1], ["things", things, 64], ["creatures", beasts, 1]]:      # room for 500 each, states behind
		var names: Array = ids.get(c[0], []).duplicate(); for k: String in c[1]: if not names.has(k) and not ids.get("dishes", []).has(k): names.append(k)
		for i in names.size():
			var b: int = at + i * c[2]; if not _no.has(names[i]): _no[names[i]] = b
			_kind[b] = names[i]
			if c[2] > 1: for s in STATES.size(): _no[names[i] + ":" + STATES[s]] = b + s + 1; _kind[b + s + 1] = names[i] + ":" + STATES[s]
		at += 500 * c[2]
func no(k: String) -> int:
	if not _no.has(k): push_error("no such kind: " + k)
	return _no.get(k, 0)
func has(k: String) -> bool: return _no.has(k)
func kind(i: int) -> String: return _kind.get(i, "")
func load_of(k: String) -> float: return float(arms.get("load", {}).get("weights", {}).get(k, arms.get("load", {}).get("dish", 0.5) if item(k).has("dish") else 0.3))
var _blow := {}
func blow(k: String) -> Dictionary:                                # how one strikes with it: the item over its family over bare hands; always harm every sta reach arc shove guard edge heavy{harm sta shove time}
	if _blow.has(k): return _blow[k]
	var f: Dictionary = arms.get("families", {}); var o: Dictionary = {"harm": 8, "every": 0.5, "sta": 6, "reach": 1.4, "arc": 60, "shove": 4, "guard": 0, "edge": 1, "heavy": {}}
	o.merge(f.get("fists", {}), true); var i := item(k); o.merge(f.get(i.get("family", ""), {}), true)
	for q: String in ["harm", "every", "sta", "reach", "arc", "shove", "guard", "edge", "behind", "extra", "two", "shot", "speed", "family", "rings", "burns"]: if i.has(q): o[q] = i[q]
	_blow[k] = o; return o
func item(k: String) -> Dictionary: return items.get(k, {})
func beast(k: String) -> Dictionary: return beasts.get(k, {})
func person(k: String) -> Dictionary: return people.get(k, {})
func land(k: String) -> Dictionary: return lands.get("lands", {}).get(k, {})
func recipe(id: String) -> Dictionary:
	for r: Dictionary in recipes: if r.id == id: return r
	return {}
func name(k: String) -> String: return str(items.get(k, {}).get("name", thing(k).get("name", beasts.get(k, {}).get("name", k.capitalize()))))

const NOTHING := {"name": "", "do": [], "size": 0.0, "solid": 0.0, "tall": 0.0}
func thing(k: String) -> Dictionary:
	if _thing.has(k): return _thing[k]
	var b := k.get_slice(":", 0); var s := k.get_slice(":", 1) if k.contains(":") else ""; var o := {}
	if things.has(b): o = _made(b, s, things[b])
	elif items.has(b): o = {"name": items[b].name, "do": [{"verb": "take", "tool": "", "time": 0.25, "strikes": 0, "gives": [], "left": ""}], "lies": true, "size": 0.3, "solid": 0.0, "tall": 0.35}
	else: o = NOTHING.duplicate()
	_thing[k] = o; return o
func _after(b: String, then: String, raw: Dictionary) -> String:    # what stands there when it has given
	if then == "gone" and not raw.has("comes_again"): return ""
	return b + ":" + then if STATES.has(then) else ""
func _made(b: String, s: String, raw: Dictionary) -> Dictionary:
	var o := raw.duplicate(true); var size := float(raw.get("size", 0.5)); o.tall = float(raw.get("tall", maxf(0.3, size))); o.solid = float(raw.get("solid", 0.0)); o["do"] = []; o.base = b; o.state = s; if b == "farm_bed": o.grows_ = o.grows; o.erase("grows")
	if raw.has("stages"):
		var st: Dictionary = raw.stages; if s == "": s = st.keys()[0]; o.state = s
		if s == "gone": o.grows = {"to": b, "secs": raw.get("comes_again", 99999), "jitter": 0.2}; o.solid = 0.0; return o
		var q: Dictionary = st.get(s, {}); var after: String = raw.get("after", "gone") if s not in ["stump", "burnt"] else "gone"; if s == "sprout": after = "gone"
		o["do"] = [{"verb": q.get("verb", raw.get("verb", "chop")), "tool": q.get("tool", raw.get("tool", "")), "strikes": q.get("strikes", 1), "time": 0.0, "gives": q.get("gives", []), "left": _after(b, after, raw)}]
		var order: Array = st.keys(); var i := order.find(s)
		if float(q.get("lasts", 0)) > 0.0 and i + 1 < order.size(): o.grows = {"to": b + ":" + order[i + 1], "secs": q.lasts, "jitter": 0.3}
		if s in ["sprout", "stump"]: o.solid = 0.0; o.tall = 0.6
		if q.has("holds"): o.home_for = q.holds
		o.falls = raw.get("verb", "") == "chop" and s not in ["sprout", "stump"]
	else:
		if s == "": o["do"] = raw.get("do", []).map(func(v: Dictionary) -> Dictionary:
			var w := v.duplicate(true); w.tool = v.get("tool", ""); w.time = float(v.get("time", 0.4)); w.strikes = int(v.get("strikes", 0)); w.gives = v.get("gives", []); w.left = _after(b, v.get("then", ""), raw) if v.has("then") else "="      # "=" it stays as it is
			if v.has("only"): w.only = [v.only] if v.only is String else v.only
			return w)
		elif s == "picked":
			o.grows = {"to": b, "secs": raw.get("regrow", 720), "jitter": 0.2}; o["do"] = raw.get("do", []).filter(func(v: Dictionary) -> bool: return v.verb == "dig").map(func(v: Dictionary) -> Dictionary: return {"verb": "dig", "tool": v.get("tool", ""), "strikes": int(v.get("strikes", 1)), "time": 0.0, "gives": v.get("gives", []), "left": ""})
		elif s in ["gone", "emptied"] and raw.has("comes_again"): o.grows = {"to": b, "secs": raw.comes_again, "jitter": 0.2}
		elif b + ":" + s in ["pot:ready", "snare_set:caught", "farm_bed:ripe"]: o["do"] = [{"verb": "pick" if b == "farm_bed" else "take", "tool": "", "time": 0.5, "strikes": 0, "gives": [], "left": "="}]      # play/host.gd knows what comes out
		if s == "gone": o.solid = 0.0; o.tall = 0.0
		if raw.has("fire"):
			var f: Dictionary = raw.fire; if s == "cold": o["do"] = [{"verb": "feed", "tool": "", "time": 0.4, "strikes": 0, "gives": [], "left": "="}]
			else: o.light = {"reach": f.light, "most": f.most, "start": f.start, "gain": f.get("gain", 1.0), "out": "" if f.get("ends", "gone") == "gone" else b + ":cold", "warm": f.get("warm", 0), "cooks": f.get("cooks", false), "takes": f.get("takes", [])}
	if o.get("holds") is String or o.get("holds_sorted") or o.get("holds_dragged"): o.holds = 24
	if b == "pack_down": o["do"] = [{"verb": "open", "tool": "", "time": 0.3, "strikes": 0, "gives": [], "left": "="}, {"verb": "wear", "tool": "", "time": 0.5, "strikes": 0, "gives": [], "left": "="}]
	if b == "dropped_bag": o["do"] = [{"verb": "open", "tool": "", "time": 0.5, "strikes": 0, "gives": [], "left": ""}]
	if b == "snare_set" and s == "": o["do"] = [{"verb": "take", "tool": "", "time": 0.5, "strikes": 0, "gives": [["snare", 1, 1, 1]], "left": ""}]
	if raw.has("folk"): o["do"] = [{"verb": "talk", "tool": "", "time": 0.1, "strikes": 0, "gives": [], "left": "="}]
	o.life = 1.0
	for v: Dictionary in o["do"]: if v.strikes > 0: o.life = float(v.strikes); break
	return o
## The stage a wild thing with stages begins in; x 0..1 from the seed
func first(b: String, x: float) -> String:
	var st: Dictionary = things.get(b, {}).get("stages", {}); if st.is_empty(): return b
	if st.has("young"): var q: Dictionary = lands.get("trees_at_start", {"young": 0.25, "grown": 0.5, "old": 0.25}); return b + (":young" if x < q.young else ":grown" if x < q.young + q.grown else ":old")
	return b + ":" + st.keys()[0 if x < 0.7 else mini(1, st.size() - 1)]
func dish(three: Array) -> String:                                 # what comes out of the pot
	var sum := {}; for k: String in three: for t: String in item(k).get("pot", {}): sum[t] = float(sum.get(t, 0.0)) + float(item(k).pot[t])
	for d: Dictionary in dishes: if d.least.keys().all(func(t: String) -> bool: return float(sum.get(t, 0.0)) >= float(d.least[t])) and not d.get("none", []).any(func(t: String) -> bool: return sum.has(t)): return d.id
	return "slop"
