extends RefCounted
## Reads dark/beasts/mesh/<name>.json (written by dark/beasts/bake/bake.mjs, which describes the layout). Kept once read.
static var _kept := {}
static func model(name: String) -> Dictionary:                  # {bones: [[name, parent, joint xyz, end xyz]], near: ArrayMesh, far: ArrayMesh}
	if _kept.has(name): return _kept[name]
	var f: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://dark/beasts/mesh/%s.json" % name))
	if f == null: push_error("no beast " + name); return {}
	_kept[name] = {"bones": f.bones, "near": _mesh(f.near), "far": _mesh(f.far)}
	return _kept[name]
static func _mesh(p: Dictionary) -> ArrayMesh:
	var n := int(p.n); var m := int(p.t) * 3; var b := Marshalls.base64_to_raw(p.d).decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	var v := PackedVector3Array(); v.resize(n); var k := PackedVector3Array(); k.resize(n); var c := PackedByteArray(); c.resize(n * 4); var e := c.duplicate(); var ix := PackedInt32Array(); ix.resize(m)
	var x := 0; var y := 0; var z := 0; var n2 := n * 2; var n4 := n * 4; var at := n * 6; var o := n * 9
	for i in n:
		x += b.decode_s16(i * 2); y += b.decode_s16(n2 + i * 2); z += b.decode_s16(n4 + i * 2)
		v[i] = Vector3(x, y, z) * 0.0009765625; k[i] = Vector3(b.decode_s8(at + i), b.decode_s8(at + n + i), b.decode_s8(at + n2 + i)) * 0.007874
		var i4 := i * 4
		c[i4] = b[o + i]; c[i4 + 1] = b[o + n + i]; c[i4 + 2] = b[o + n * 5 + i]; c[i4 + 3] = b[o + n * 6 + i]                 # material, occlusion, bone a, bone b
		e[i4] = b[o + n2 + i]; e[i4 + 1] = b[o + n * 3 + i]; e[i4 + 2] = b[o + n4 + i]; e[i4 + 3] = b[o + n * 7 + i]              # blood, dirt, edge, weight of a
	var top := 0; var q := n * 17
	for i in m:
		var d := b.decode_u16(q + i * 2); ix[i] = top - d
		if d == 0: top += 1
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = k; a[Mesh.ARRAY_CUSTOM0] = c; a[Mesh.ARRAY_CUSTOM1] = e; a[Mesh.ARRAY_INDEX] = ix
	var r := ArrayMesh.new(); var u := Mesh.ARRAY_CUSTOM_RGBA8_UNORM
	r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (u << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (u << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	return r
