extends RefCounted
## One conversation on its way (story/talk/*.json): which line is said, what can be answered. No picture: rpg/ui/talk.gd draws it, a finger calls tap() and pick(i).
##   line "" or what is said now      who: who says it, "none" nobody      mood act      choices [{say, ok, need}] only when the last line stands there      over
signal moved                                                    # another line or another node
signal ended
const Story := preload("res://rpg/story.gd")
const Tale := preload("res://rpg/tale.gd")
var tale: RefCounted
var id := ""
var with := ""                                                  # whom one talks to
var who := ""
var mood := "calm"
var act := ""
var line := ""
var choices := []
var over := false
var node := {}
var _nodes := {}
var _lines := []
var _i := 0
var _hops := 0

func _init(tale_: RefCounted, id_: String) -> void:
	tale = tale_; id = id_; var t := Story.talk(id); with = str(t.get("who", ""))
	for n: Dictionary in t.get("nodes", []): _nodes[n.id] = n
	if _nodes.is_empty(): over = true; return
	_go(str(t.get("start", t.nodes[0].id)))
func _go(n: String) -> void:
	_hops += 1
	if n in ["", "end"] or not _nodes.has(n) or _hops > 40: _end(); return
	var d: Dictionary = _nodes[n]
	if d.has("if") and not tale.test(d["if"]): _go(str(d.get("else", ""))); return
	node = d; who = str(d.get("who", with)); mood = str(d.get("mood", "calm")); act = str(d.get("act", "")); _lines = Story.lines(d.get("say")).map(func(s): return tale.text(str(s))); _i = 0
	tale.said[id + "." + n] = true; tale.run(d.get("do"))
	if _lines.is_empty() and not d.has("choices"): _go(str(d.get("to", ""))); return
	_show()
func _show() -> void:
	line = _lines[_i] if _i < _lines.size() else ""; choices = []
	if _i >= _lines.size() - 1:
		for i in node.get("choices", []).size():
			var c: Dictionary = node.choices[i]; if not tale.test(c.get("if", "")) or c.get("once", false) and tale.said.has(_key(i)): continue
			var ok: bool = tale.test(c.get("need", "")); choices.append({"say": tale.text(str(c.say)), "ok": ok, "need": "" if not c.has("need") else "[%s]" % c.hint if c.has("hint") else Tale.need(c.need), "i": i})
		if choices.size() > 5: choices = choices.slice(0, 4) + [choices[-1]]      # the first four that hold and always the last, the way out
	moved.emit()
func _key(i: int) -> String: return "%s.%s#%d" % [id, node.id, i]
func tap() -> void:                                              # a tap anywhere: the next line
	if over or not choices.is_empty(): return
	_hops = 0
	if _i < _lines.size() - 1: _i += 1; _show()
	else: _go(str(node.get("to", "")))
func pick(k: int) -> void:
	if over or k < 0 or k >= choices.size() or not choices[k].ok: return
	_hops = 0; var i: int = choices[k].i; var c: Dictionary = node.choices[i]; tale.said[_key(i)] = true; choices = []; tale.run(c.get("do")); _go(str(c.get("to", "")))
func _end() -> void: over = true; line = ""; choices = []; ended.emit()
func leave() -> void: if not over: _end()
