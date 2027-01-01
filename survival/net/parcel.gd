extends RefCounted
## Big things (a whole world for somebody who comes late, a chunk that differs) go in numbered pieces that ride in the free room of the ordinary messages (link.gd, field 9). The receiver says which pieces are missing; whoever sends goes round over those.
##   send(to, name, bytes)    signal got(from, name, bytes)    share(name) -> 0..1 how much of it is here    gone(id)
## On the line: {"p": [number, to, pieces, piece, bytes, name (piece 0 only)], "w": {from: [number, [missing, at most 24] or [] = have it all]}}
signal got(from: String, name: String, b: PackedByteArray)
const PIECE := 1500
const MOST := 400                                               # pieces: 600 KB, nothing of ours is bigger
var _n := 0
var _out := []                                                  # {n, to, name, b, left: [pieces], i}
var _in := {}                                                   # from -> {n, name, parts, have}
var _say := {}                                                  # from -> [n, missing], until he sends something else
const Pack := preload("res://net/pack.gd")

func send(to: String, name: String, b: PackedByteArray) -> void:
	_n += 1; _out = _out.filter(func(o: Dictionary) -> bool: return o.to != to or o.name != name)
	_out.append({"n": _n, "to": to, "name": name, "b": b, "left": range(maxi(1, ceili(b.size() / float(PIECE)))), "i": 0, "all": maxi(1, ceili(b.size() / float(PIECE)))})
func busy() -> bool: return not _out.is_empty()
func share(name: String) -> float:
	for f: String in _in: if _in[f].name == name or _in[f].name == "": return _in[f].have / float(_in[f].parts.size())
	return 0.0
func gone(id: String) -> void: _in.erase(id); _say.erase(id); _out = _out.filter(func(o: Dictionary) -> bool: return o.to != id)
func clear() -> void: _in.clear(); _say.clear(); _out.clear()
func fill(room: int) -> Variant:                                # what goes into the next message, or null
	var o := {}
	if _say: o.w = _say.duplicate()
	if _out and room > 400:
		var p: Dictionary = _out[0]; p.i = p.i % p.left.size(); var k: int = p.left[p.i]; var m := mini(PIECE, room - 120)
		if m == PIECE or p.b.size() <= m: o.p = [p.n, p.to, p.all, k, p.b.slice(k * PIECE, mini((k + 1) * PIECE, p.b.size())), p.name if k == 0 else ""]; p.i += 1
		_out.push_back(_out.pop_front())
	return o if o else null
func read(from: String, me: String, x: Variant) -> void:
	var d := Pack.dict(x)
	var w := Pack.list(Pack.dict(d.get("w")).get(me), 2)
	if w:
		for i in range(_out.size() - 1, -1, -1):
			if _out[i].to != from or _out[i].n != Pack.whole(w[0]): continue
			var l := Pack.list(w[1]); if l.is_empty(): _out.remove_at(i); continue
			if l.size() < 24: _out[i].left = l.filter(func(y: Variant) -> bool: return y is int and y >= 0 and y < _out[i].all); if _out[i].left.is_empty(): _out[i].left = [0]
	var p := Pack.list(d.get("p"), 6)
	if p.is_empty() or str(p[1]) != me: return
	var n := Pack.whole(p[0]); var all := Pack.whole(p[2]); var k := Pack.whole(p[3]); if all < 1 or all > MOST or k < 0 or k >= all or not p[4] is PackedByteArray: return
	if not _in.has(from) or _in[from].n < n: var l := []; l.resize(all); _in[from] = {"n": n, "name": "", "parts": l, "have": 0, "done": false}
	var q: Dictionary = _in[from]; if q.n != n or q.parts.size() != all: return
	if k == 0: q.name = Pack.text(p[5])
	if q.parts[k] == null: q.parts[k] = p[4]; q.have += 1
	var miss := []
	for i in all:
		if q.parts[i] == null: miss.append(i); if miss.size() == 24: break
	_say[from] = [n, miss]
	if miss.is_empty() and not q.done:
		q.done = true; var b := PackedByteArray(); for y: PackedByteArray in q.parts: b.append_array(y)
		got.emit(from, q.name, b)
