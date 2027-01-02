// Meshes (core/mesh.gd) come folded to the page (tools/mesh.mjs) and are laid out again here, before the engine sees them: unfold(bytes) -> bytes of the .bin.
// Folded: u8 77, u32 corners, indices, solid, f32 lowest x y z and step; then streams of bytes, each the difference to the corner before: places 3 x (low, high), normals on an octahedron 2, uv 2 x (low, high; in 1/256, may be below 0), kind, black in 1/64, colours 4, bones 4; indices as how far behind the newest corner (7 bits a byte).
(function (root) {
	function unfold(b) {
		var d = new DataView(b.buffer, b.byteOffset, b.byteLength), n = d.getUint32(1, true), m = d.getUint32(5, true), lo = [d.getFloat32(13, true), d.getFloat32(17, true), d.getFloat32(21, true)], step = d.getFloat32(25, true), at = 29, to = 12, i, c;
		var out = new Uint8Array(12 + n * 60 + m * 4), o = new DataView(out.buffer); o.setUint32(0, n, true); o.setUint32(4, m, true); o.setUint32(8, d.getUint32(9, true), true);
		function one() { var r = new Uint8Array(n), v = 0; for (var i = 0; i < n; i++) { v = v + b[at++] & 255; r[i] = v; } return r; }
		function two() { var r = new Uint16Array(n), v = 0, hi = at + n; for (var i = 0; i < n; i++) { var z = b[at + i] | b[hi + i] << 8; v = v + (z >> 1 ^ -(z & 1)) & 65535; r[i] = v; } at += 2 * n; return r; }
		var p = [two(), two(), two()], q = [one(), one()], uv = [two(), two()], k = [one(), one()], col = [one(), one(), one(), one()], bone = [one(), one(), one(), one()];
		for (c = 0; c < 3; c++) for (i = 0; i < n; i++) o.setFloat32(to + i * 12 + c * 4, lo[c] + p[c][i] * step, true);
		to += n * 12;
		for (i = 0; i < n; i++) { var x = q[0][i] / 127.5 - 1, y = q[1][i] / 127.5 - 1, z = 1 - Math.abs(x) - Math.abs(y); if (z < 0) { var t = x; x = (1 - Math.abs(y)) * (x >= 0 ? 1 : -1); y = (1 - Math.abs(t)) * (y >= 0 ? 1 : -1); } var s = 1 / (Math.sqrt(x * x + y * y + z * z) || 1); o.setFloat32(to + i * 12, x * s, true); o.setFloat32(to + i * 12 + 4, y * s, true); o.setFloat32(to + i * 12 + 8, z * s, true); }
		to += n * 12;
		for (i = 0; i < n; i++) for (c = 0; c < 2; c++) o.setFloat32(to + i * 8 + c * 4, (uv[c][i] - 32768) / 256, true);
		to += n * 8;
		for (i = 0; i < n; i++) { o.setFloat32(to + i * 8, k[0][i], true); o.setFloat32(to + i * 8 + 4, k[1][i] / 64, true); }
		to += n * 8;
		for (i = 0; i < n; i++) for (c = 0; c < 4; c++) { o.setFloat32(to + i * 16 + c * 4, col[c][i] / 255, true); out[to + n * 16 + i * 4 + c] = bone[c][i]; }
		to += n * 20; var top = 0;
		for (i = 0; i < m; i++) { var g = 0, sh = 0, e; do { e = b[at++]; g |= (e & 127) << sh; sh += 7; } while (e > 127); var j = top - g; o.setUint32(to + i * 4, j, true); if (g === 0) top++; }
		return out;
	}
	if (typeof module !== "undefined" && module.exports) module.exports = unfold; else root.__unfold = unfold;
})(this);
