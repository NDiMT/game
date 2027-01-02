extends RefCounted
## What is drawn now, by name, and what posing it takes: tools/shot.sh new=1 "do=wait 5; x train.costs(); quit"
const Mesh_ := preload("res://core/mesh.gd")
func of(g: Node) -> String:
	var l := []; var all := 0
	for m: Mesh in g.pic._now:
		var q: RefCounted = g.pic._now[m]; var n: int = q.node.multimesh.visible_instance_count if q.node and q.node.visible else 0
		var t: int = m.get_meta("t", 0); if t == 0: t = (m as ArrayMesh).surface_get_array_index_len(0) / 3 if m is ArrayMesh and m.get_surface_count() > 0 else 0
		all += t * n
		l.append([t * n, n, m.resource_name if m.resource_name else _name(m)])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); var o := "ALL %d of %d\n" % [all, l.size()]; for q: Array in l.slice(0, 34): o += "%6d  x%d  %s\n" % q
	var best := 1e9; for i in 12: var a := Time.get_ticks_usec(); g.train.pose(0.0); best = minf(best, Time.get_ticks_usec() - a)
	var fx_ := 1e9; for i in 12: var a := Time.get_ticks_usec(); g.fx.tick(0.0); fx_ = minf(fx_, Time.get_ticks_usec() - a)
	return o + "train.pose %.2f ms, fx.tick %.2f ms (the quickest of twelve)" % [best * 0.001, fx_ * 0.001]
func _name(m: Mesh) -> String:
	for k: Variant in Mesh_._all: if Mesh_._all[k] == m: return str(k)
	return "?"
