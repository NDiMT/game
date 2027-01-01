// A plain stand-in for the real world, for check.mjs and play.mjs only: same lands.json, own dice. Not used by the game.
import {readFileSync as R} from 'node:fs'
const D = new URL('.', import.meta.url).pathname
export const J = f => JSON.parse(R(D + f + '.json', 'utf8'))
export const dice = s => () => { s |= 0; s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296 }
const L = J('lands')
export const depth = (sh, x, z) => {               // metres inside a shape, negative = outside
  if (sh.ellipse) { const [a, b] = sh.radii, k = Math.hypot((x - sh.ellipse[0]) / a, (z - sh.ellipse[1]) / b); return (1 - k) * Math.min(a, b) }
  const [[ax, az], [bx, bz]] = sh.capsule, dx = bx - ax, dz = bz - az, t = Math.max(0, Math.min(1, ((x - ax) * dx + (z - az) * dz) / (dx * dx + dz * dz)))
  return sh.radius - Math.hypot(x - ax - t * dx, z - az - t * dz)
}
export const landAt = (x, z) => { let best = '', d = 0; if (Math.abs(x) > 80 || Math.abs(z) > 80) return ''; for (const k in L.lands) for (const s of L.lands[k].shapes) { const q = depth(s, x, z); if (q > d) { d = q; best = k } } return best }
export const areas = (() => { const a = {}; for (let x = -80; x < 80; x += 2) for (let z = -80; z < 80; z += 2) { const l = landAt(x + 1, z + 1); if (l) a[l] = (a[l] || 0) + 4 } return a })()
export function world(seed) {
  const r = dice(seed), things = [], free = (x, z) => Object.values(L.places).every(p => Math.hypot(x - p.at[0], z - p.at[1]) > p.free), put = (kind, x, z) => things.push({kind, x, z, land: landAt(x, z), at: 0})
  const start = L.start
  for (const k in start.always) for (let i = 0; i < start.always[k]; i++) { const a = r() * 6.283, d = 4 + (start.radius - 4) * Math.sqrt(r()); put(k, start.at[0] + Math.cos(a) * d, start.at[1] + Math.sin(a) * d) }
  for (const l in L.lands) { const A = L.lands[l], clump = A.clump || {}
    for (const k in A.per_1000) { let n = A.per_1000[k] * areas[l] / 1000; n = Math.floor(n) + (r() < n % 1 ? 1 : 0)
      while (n > 0) { let x, z, go = 0; do { x = r() * 160 - 80; z = r() * 160 - 80 } while ((landAt(x, z) != l || !free(x, z) || (start.never.includes(k) && Math.hypot(x - start.at[0], z - start.at[1]) < start.radius)) && go++ < 400)
        for (let c = Math.min(n, clump[k] ? 1 + Math.floor(r() * (clump[k] * 2 - 1)) : 1); c > 0; c--, n--) put(k, x + (r() - .5) * 5, z + (r() - .5) * 5) } }
    for (const k in A.one || {}) for (let i = 0; i < A.one[k]; i++) { let x, z; do { x = r() * 160 - 80; z = r() * 160 - 80 } while (landAt(x, z) != l || !free(x, z)); put(k, x, z) } }
  const t = L.trees_at_start
  for (const q of things) if (q.kind == 'tuliptree' || q.kind == 'wrackpine') { const x = r(); q.stage = x < t.young ? 'young' : x < t.young + t.grown ? 'grown' : 'old' } else if (q.kind == 'clinker_heap') q.stage = r() < .7 ? 'one' : 'two'
  const places = {}; for (const k in L.places) { const a = r() * 6.283, d = r() * 6; places[k] = {x: L.places[k].at[0] + Math.cos(a) * d, z: L.places[k].at[1] + Math.sin(a) * d} }
  return {seed, things, places, start: {x: start.at[0], z: start.at[1]}, r}
}
