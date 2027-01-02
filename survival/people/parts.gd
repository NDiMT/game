extends RefCounted
## The pieces of a figure out of people/body/<who>.bin and people/gear/worn/<item>.bin, kept as plain arrays so that what somebody has on can be put together to one mesh (one draw). Corners: bake/kit.mjs
const PIECES := ["body", "hat", "hands", "boots", "socks", "cape", "straps"]
static var _raw := {}                                           # file -> [[fine, coarse] of each piece]; a level = [places, normals, uv, uv2, colours, indices]
static var _made := {}                                          # outfit -> [mesh, coarse]
static var _order: Array[String] = []
static func has(file: String) -> bool: return _raw.has(file) or FileAccess.file_exists("res://people/%s.bin" % file)
static func read(file: String) -> Array:
	if _raw.has(file): return _raw[file]
	var b := FileAccess.get_file_as_bytes("res://people/%s.bin" % file); var o := []; _raw[file] = o
	if b.is_empty(): push_error("people: no " + file); return o
	var k := b.decode_u32(0); var at := 4 + 8 * k
	for i in k:
		var v := b.decode_u32(4 + 8 * i); var m := b.decode_u32(8 + 8 * i); var l := []
		if v == 0: l = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedVector2Array(), PackedColorArray(), PackedInt32Array()]
		else:
			l.append(b.slice(at, at + v * 12).to_vector3_array()); at += v * 12
			l.append(b.slice(at, at + v * 12).to_vector3_array()); at += v * 12
			l.append(b.slice(at, at + v * 8).to_vector2_array()); at += v * 8
			l.append(b.slice(at, at + v * 8).to_vector2_array()); at += v * 8
			var im := Image.create_from_data(v, 1, false, Image.FORMAT_RGBA8, b.slice(at, at + v * 4)); im.convert(Image.FORMAT_RGBAF); l.append(im.get_data().to_color_array()); at += v * 4
			l.append(b.slice(at, at + m * 4).to_int32_array()); at += m * 4
		if i % 2 == 0: o.append([l])
		else: o[-1].append(l)
	return o
## list: [[file, number of the piece, place to put it (Transform3D) or null], ...] -> [mesh, coarse mesh]. Kept by key. lies: no bones in the corners, and its foot at 0 (for "thing"). only: 0 or 1 makes just that level (the other may still be null): half the work in one frame
static func together(key: String, list: Array, lies := false, only := -1) -> Array:
	var r: Array = _made.get(key, [null, null])
	for lv in 2:
		if r[lv] or only >= 0 and lv != only: continue
		var p := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
		for e: Array in list:
			var q: Array = read(e[0]); if e[1] >= q.size(): continue
			var l: Array = q[e[1]][lv]; var z := p.size(); if l[0].is_empty(): continue
			if e[2] is Transform3D:
				var x: Transform3D = e[2]; p.append_array(x * (l[0] as PackedVector3Array))
				if absf(x.basis.x.z) > 0.001 or x.basis.x.x < 0.0: n.append_array(Transform3D(x.basis.orthonormalized(), Vector3.ZERO) * (l[1] as PackedVector3Array))
				else: n.append_array(l[1])
			else:
				p.append_array(l[0]); n.append_array(l[1])
			uv.append_array(l[2]); uv2.append_array(l[3]); c.append_array(l[4])
			if z == 0: ix.append_array(l[5])
			else: var s: PackedInt32Array = l[5]; var a := ix.size(); ix.resize(a + s.size()); for i in s.size(): ix[a + i] = s[i] + z
		if lies:
			var low := 9.0; for v: Vector3 in p: low = minf(low, v.y)
			for i in p.size(): p[i].y -= low
			for i in uv2.size(): uv2[i] = Vector2(0, fmod(uv2[i].y, 8.0))
		var m := ArrayMesh.new()
		if p.size(): var g := []; g.resize(Mesh.ARRAY_MAX); g[Mesh.ARRAY_VERTEX] = p; g[Mesh.ARRAY_NORMAL] = n; g[Mesh.ARRAY_TEX_UV] = uv; g[Mesh.ARRAY_TEX_UV2] = uv2; g[Mesh.ARRAY_COLOR] = c; g[Mesh.ARRAY_INDEX] = ix; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, g)
		r[lv] = m
	if _made.has(key): return r
	_made[key] = r; _order.append(key)
	if _order.size() > 24: _made.erase(_order.pop_front())       # a mesh in use lives on in its node
	return r
