// Meshes (core/mesh.gd LAYOUT) come folded to the page (tools/mesh.mjs) and are laid out again here, before the engine sees them: unfold(bytes) -> bytes of the .bin.
// Folded: u8 levels, per level u32 corners, u32 indices, f32 lowest x y z and step; then streams of bytes, each the difference to the corner before: places 3 x (low, high), normals on an octahedron 2, uv 2, uv2 4 x (x low high, y low high, in 1/256; x may be below 0), colours 4; indices as how far behind the newest corner (7 bits a byte).
(function (root) {
	function unfold(b) {
		var d = new DataView(b.buffer, b.byteOffset, b.byteLength), k = b[0], at = 1, heads = [], size = 4 + 8 * k, l, i, c;
		for (l = 0; l < k; l++) { var h = { n: d.getUint32(at, true), m: d.getUint32(at + 4, true), lo: [d.getFloat32(at + 8, true), d.getFloat32(at + 12, true), d.getFloat32(at + 16, true)], step: d.getFloat32(at + 20, true) }; at += 24; heads.push(h); size += h.n * 44 + h.m * 4; }
		var out = new Uint8Array(size), o = new DataView(out.buffer), to = 4 + 8 * k; o.setUint32(0, k, true);
		heads.forEach(function (h, l) {
			o.setUint32(4 + 8 * l, h.n, true); o.setUint32(8 + 8 * l, h.m, true); var n = h.n;
			function one() { var r = new Uint8Array(n), v = 0; for (var i = 0; i < n; i++) { v = v + b[at++] & 255; r[i] = v; } return r; }
			function two() { var r = new Uint16Array(n), v = 0, hi = at + n; for (var i = 0; i < n; i++) { var z = b[at + i] | b[hi + i] << 8; v = v + (z >> 1 ^ -(z & 1)) & 65535; r[i] = v; } at += 2 * n; return r; }
			var p = [two(), two(), two()], q = [one(), one()], uv = [one(), one()], w = [two(), two()], col = [one(), one(), one(), one()];
			for (c = 0; c < 3; c++) for (i = 0; i < n; i++) o.setFloat32(to + i * 12 + c * 4, h.lo[c] + p[c][i] * h.step, true);
			to += n * 12;
			for (i = 0; i < n; i++) { var x = q[0][i] / 127.5 - 1, y = q[1][i] / 127.5 - 1, z = 1 - Math.abs(x) - Math.abs(y); if (z < 0) { var t = x; x = (1 - Math.abs(y)) * (x >= 0 ? 1 : -1); y = (1 - Math.abs(t)) * (y >= 0 ? 1 : -1); } var s = 1 / (Math.sqrt(x * x + y * y + z * z) || 1); o.setFloat32(to + i * 12, x * s, true); o.setFloat32(to + i * 12 + 4, y * s, true); o.setFloat32(to + i * 12 + 8, z * s, true); }
			to += n * 12;
			for (i = 0; i < n; i++) { o.setFloat32(to + i * 8, uv[0][i] / 255, true); o.setFloat32(to + i * 8 + 4, uv[1][i] / 255, true); }
			to += n * 8;
			for (i = 0; i < n; i++) { o.setFloat32(to + i * 8, (w[0][i] - 32768) / 256, true); o.setFloat32(to + i * 8 + 4, w[1][i] / 256, true); }
			to += n * 8;
			for (i = 0; i < n; i++) for (c = 0; c < 4; c++) out[to + i * 4 + c] = col[c][i];
			to += n * 4; var top = 0;
			for (i = 0; i < h.m; i++) { var g = 0, sh = 0, e; do { e = b[at++]; g |= (e & 127) << sh; sh += 7; } while (e > 127); var j = top - g; o.setUint32(to + i * 4, j, true); if (g === 0) top++; }
			to += h.m * 4;
		});
		return out;
	}
	if (typeof module !== "undefined" && module.exports) module.exports = unfold; else root.__unfold = unfold;
})(this);
