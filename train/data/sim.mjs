// The fight as numbers: crew with two hands each, guns, loads, foes, holes, fire, boiler, trinkets. Used by play.mjs.
// A picture of the game, not the game: it knows walking ways, hands' time, misses and slow thumbs, but not panic.
import fs from 'fs'; import path from 'path'; import {fileURLToPath} from 'url'
const here = path.dirname(fileURLToPath(import.meta.url))
export const J = f => JSON.parse(fs.readFileSync(path.join(here, f + '.json'), 'utf8'))
export const R = J('rules'), T = J('train'), A = J('arms'), F = J('foes'), W = J('fights'), TR = J('trinkets').trinkets, TL = J('trinkets')
export const rng = s => { let a = s >>> 0; return () => { a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296 } }
export const SKILL = {new: {aim: 0.58, think: 0.60, steady: 0.55, bat: 0.30, dodge: 0.35, spot: 0.55}, ok: {aim: 0.74, think: 0.36, steady: 0.35, bat: 0.55, dodge: 0.6, spot: 0.8}, good: {aim: 0.86, think: 0.20, steady: 0.20, bat: 0.78, dodge: 0.8, spot: 0.95}}
const DT = 0.05, by = (v, n) => Array.isArray(v) ? v[Math.min(n, v.length) - 1] : v

// ---------- trinkets: one reading of `does`, the same one the game has to have ----------
export class Trinkets {
  constructor(list, polish = {}) { this.list = list; this.c = {}; this.next = []; this.coinsHere = 0; this.polish = polish
    this.does = list.flatMap(id => TR[id].does.map(d => { d = {...d, id}; const p = polish[id]; if (p) { if (d.every) d.every = Math.max(2, d.every - 1); else if (d.n) d.n *= p }; return d })) }
  stat(k) { let v = 0; for (const d of this.does) if (d.do == 'stat' && d.key == k) v += d.n; return v }
  on(w) { return this.does.filter(d => d.when == w) }
}
// one shot as it leaves: -> {boost, states, echo}
export function leave(tr, {first, hot, coins}) {
  const s = {boost: 0, states: [], echo: 0}
  for (const d of tr.on('shot')) {
    if (d.every) { const c = tr.c[d.id] = (tr.c[d.id] || 0) + 1; if (c % d.every) continue }
    if (d.if == 'first_of_load' && !first) continue; if (d.if == 'hot' && !hot) continue
    if (d.do == 'echo') s.echo++; else if (d.do == 'state') s.states.push([d.state, d.secs])
    else if (d.do == 'boost') s.boost += d.per_coins ? Math.min(d.most, Math.floor(coins / d.per_coins) * d.n) : d.n
  }
  if (tr.next.length) s.boost += tr.next.shift()
  return s
}

// ---------- hitting a foe ----------
// world needs: foes (life, x, z, states), rnd, tr, coin(n), dead(foe)
const near = (w, f, r, most) => w.foes.filter(o => o != f && o.life > 0 && Math.hypot(o.x - f.x, o.z - f.z) <= r).sort((a, b) => Math.hypot(a.x - f.x, a.z - f.z) - Math.hypot(b.x - f.x, b.z - f.z)).slice(0, most)
export function harm(w, f, n, depth = 0) {
  if (!(f.life > 0)) return; w.dealt += Math.min(n, f.life); f.life -= n; if (f.life > 0) return
  w.kills++; w.dead?.(f)
  if (depth >= TL.depth) return
  for (const d of w.tr.on('kill')) { if (d.if == 'burning' && !(f.burning > 0)) continue
    if (d.do == 'bolt') bolt(w, f, d.n, d.jumps, d.radius, depth + 1)
    if (d.do == 'state') for (const o of near(w, f, d.radius, d.to)) state(w, o, d.state, d.secs) }
}
function bolt(w, f, n, jumps, radius, depth) { n += w.tr.stat('bolt_harm'); jumps += w.tr.stat('bolt_jumps'); for (const o of near(w, f, radius, jumps)) harm(w, o, n, depth) }
export function state(w, f, k, secs) {
  if (k == 'chilled') { if (f.boss) { f.chilled = secs; return } if (f.chilled > 0 && !(f.frozen > 0) && !(f.safe > 0)) { f.frozen = A.states.frozen.secs; f.chilled = 0 } else if (!(f.safe > 0)) f.chilled = secs }
  else f[k] = Math.max(f[k] || 0, secs)
}
export function hit(w, f, ammoId, times, s, echo = false) {
  if (!(f.life > 0)) return
  const a = A.ammo[ammoId]; let b = s.boost, n = a.harm * times
  const bull = w.rnd() < w.tr.stat('bullseye')
  for (const d of w.tr.on('hit')) { if (d.if == 'burning' && f.burning > 0 && d.do == 'boost') b += d.n
    if (d.if == 'bullseye' && bull && d.do == 'coin' && w.tr.coinsHere < d.most_per_fight) { w.tr.coinsHere += d.n; w.coin?.(d.n) } }
  n *= 1 + Math.min(TL.boost_most, b); if (bull) n *= 2; if (f.fireTimes && ammoId == 'hotcoal') n *= f.fireTimes
  let sh = false; if (f.frozen > 0) { n *= f.boss ? A.states.frozen.boss_hit_times : A.states.frozen.next_hit_times; f.frozen = 0; f.safe = A.states.frozen.then_safe_s; sh = true }
  if (f.boss) n *= f.open > 0 ? f.def.soft.times : f.def.soft.closed_times
  for (const [k, t] of [...(a.states || []), ...s.states]) state(w, f, k, t)
  harm(w, f, n)
  if (sh) for (const d of w.tr.on('shatter')) for (const o of near(w, f, d.radius, d.most)) harm(w, o, d.n, 1)
  if (a.burst) for (const o of near(w, f, a.burst.radius, a.burst.most)) harm(w, o, a.burst.harm * times, 1)
  if (a.bolt) bolt(w, f, a.bolt.harm * times, a.bolt.jumps, a.bolt.radius, 1)
}
export function tickStates(w, f) {
  if (f.burning > 0) { f.burning -= DT; harm(w, f, DT * A.states.burning.harm_per_s * (f.sticky > 0 ? A.states.burning.if_sticky : 1) * (f.fireTimes || 1) * (f.boss ? 1 : 1)) }
  for (const k of ['sticky', 'chilled', 'frozen', 'safe', 'driven']) if (f[k] > 0) { f[k] -= DT; if (k == 'frozen' && f[k] <= 0) f.safe = A.states.frozen.then_safe_s }
}

// ---------- a fight ----------
// o: {fight, n, skill, seed, tr, hull, hullFull, column, hard, guns:[ids], stock:{ammo:loads}, wagons:[ids], coins, coal, helper, trace}
export function fight(o) {
  const rnd = rng(o.seed), sk = SKILL[o.skill], n = o.n, def = W.fights[o.fight], L = T.wagons.larder, tr = o.tr
  const tail = T.wagons.larder.x[0] - (o.wagons || []).length * 6.7, tailAt = [tail + T.tail.from_end, 0]
  const at = {nose: T.wagons.engine.mounts.nose.at, tail: tailAt}; for (const m in L.mounts) at[m] = L.mounts[m].at
  const ti = (o.wagons || []).indexOf('turret'); if (ti >= 0) at.top = [-7.35 - 0.7 - 3 - ti * 6.7, 0]
  const canteen = (o.wagons || []).includes('canteen'), hen = (o.wagons || []).includes('henhouse')
  const w = {t: 0, foes: [], rnd, tr, dealt: 0, kills: 0, hull: o.hull, holes: [], fires: [], fly: [], shots: [], coins: o.coins || 0, got: 0, steam: R.boiler.start, lost: false, harms: {}, hits: 0, fired: 0, blows: 0, offs: 0, batted: 0, harmBy: {}}
  tr.c = {}; tr.next = []; tr.coinsHere = 0
  const full = o.hullFull || R.hull.full, S = R.scale, H = R.hands
  w.coin = k => { w.coins += k; w.got += k }
  w.dead = f => { const c = f.def.coins; w.coin(f.stolen ? Math.ceil(f.stolen * (f.def.pays_back || 1)) : c[0] + Math.floor(rnd() * (c[1] - c[0] + 1)) + (f.gold ? F.gold.coins : 0)) }
  const stock = {...o.stock}
  const guns = o.guns.map((id, i) => ({id, m: T.start_guns[i], loads: [], out: 0, by: null, last: 0})); if (at.top && o.topGun !== false) guns.push({id: 'longnose', m: 'top', loads: [], out: 0, by: null, last: 0, fixed: true})
  for (const g of guns) g.loads.push({a: 'doorknob', left: shotsOf(g), first: true})
  function shotsOf(g) { return A.guns[g.id].shots + tr.stat('shots') }
  const ps = Array.from({length: n}, (_, i) => ({i, x: -3.6 + i, z: i % 2 ? 1.2 : -1.2, hearts: R.crew.hearts, safe: 0, off: 0, busy: {}, hold: null, job: '', gen: null, think: 0}))
  const helper = by(R.helper.comes, n) ? {wound: R.helper.start_wound, t: 1} : null
  const steamAt = () => w.steam >= R.boiler.red_from ? 'red' : w.steam >= R.boiler.hot_from + tr.stat('hot_from') ? 'hot' : w.steam < R.boiler.cold_below ? 'cold' : 'warm'
  // --- can a gun at mount m see foe f
  const sees = (m, f) => { if (m == 'top') return true
    const side = f.side; if (m == 'nose') return side == 'front' || (side == 'air' && f.x > 0); if (m == 'tail') return side == 'back' || (side == 'air' && f.x < -4) || (f.lane != 'track' && (side == 'l' || side == 'r') && f.x < tail - 1)
    return side == m[0] || side == 'air' }
  const open = (g, f) => !f.def.shield || f.openT > 0 || f.sign > 0 || g.m == 'nose' || g.m == 'tail' || g.m == 'top'
  const inReach = (g, f) => A.guns[g.id].reach >= Math.abs(f.z) * 0.9
  const targets = g => w.foes.filter(f => f.life > 0 && f.here && sees(g.m, f) && inReach(g, f) && open(g, f))
  const lanes = T.lanes
  function spawn(id, side, gold) {
    const d = F.foes[id]; if (side == 'x') side = pick; else if (side == 'o') side = pick == 'l' ? 'r' : 'l'
    const life = d.life * by(S.life, n) * (1 + S.life_per_column * Math.max(0, (o.column || 1) - 1)) * (o.hard ? W.hard.life : 1) * (gold ? F.gold.life : 1)
    const real = (side == 'back' && d.lane != 'tail') ? (rnd() < 0.5 ? 'l' : 'r') : side, z0 = 1.9 + (lanes[d.lane] || (d.lane == 'air' ? 3 : d.lane == 'wire' ? 7.5 : 2))
    const x = d.lane == 'track' ? 30 : d.lane == 'tail' ? tail - 3 : (() => { const e = o.wagons?.length || 0, a = R.aim_at, r = rnd() * (a.engine + a.larder + e * a.extra); return r < a.larder ? -7 + rnd() * 6.4 : r < a.larder + a.engine ? 0.6 + rnd() * 6.8 : tail + 1 + rnd() * (-8 - tail) })()
    w.foes.push({id, def: d, life, full: life, gold, side: real == 'air' ? 'air' : real, lane: d.lane, x, z: real == 'l' ? -z0 : real == 'r' ? z0 : d.lane == 'air' ? (rnd() - 0.5) * 6 : 0, here: d.lane == 'track', come: 1.6 + 3.5 / Math.max(1, d.pace) + rnd(), wait: (d.leap_after ?? d.pause * 0.55) * (0.7 + rnd() * 0.6), sign: 0, openT: 0, fireTimes: d.fire_times, age: 0, goldHarm: gold ? F.gold.harm : 1})
  }
  let pick = rnd() < 0.5 ? 'l' : 'r'
  const waves = def.waves.map(x => x); if (o.hard) waves.push(W.hard.extra_wave); let wi = 0, since = 0; const queue = []
  const things = (def.things || []).map(x => ({k: x[0], t: x[1]}))
  let boss = null; if (def.boss) { const d = F.bosses[def.boss], life = d.life * by(S.boss_life, n); boss = {boss: true, id: def.boss, def: d, life, full: life, part: 0, side: 'r', x: 0, z: 7, here: false, come: 5, wait: 2, sign: 0, open: 0, k: 0, lane: 'mid', moveT: 0}; w.foes.push(boss) }
  // --- harm to the train
  function hurtHull(k, n_, x, z, hole) { const h = n_ * by(S.harm, n) * (x < -7.35 ? R.wagon.hull_share : 1) * (o.soft || 1); w.hull -= h; w.harmBy[k] = (w.harmBy[k] || 0) + h; if (hole && w.holes.length < R.hull.holes_most) w.holes.push({x: Math.max(tail + 0.4, Math.min(7.8, x)), z, harm: h, by: null, k}) }
  function hurtCrew(k, x, z, r = 1.2) { const c = R.harm_to_crew[k] || 0; if (!c) return; for (const p of ps) if (!p.off && p.safe <= 0 && Math.hypot(p.x - x, p.z - z) < r && rnd() > sk.dodge) hurt(p, c) }
  function hurt(p, c) { p.hearts -= c; w.hits++; p.safe = R.crew.after_hit_safe; if (p.hearts <= 0) { p.off = by(R.fall.handcar_s, n); p.hearts = R.fall.hearts_back; w.offs++; p.hold = null; p.gen = null; for (const q of [...guns, ...w.holes, ...w.fires, ...w.foes, ...w.fly]) if (q.by == p) q.by = null } }
  const fire = (x, z) => { if (w.fires.length < R.fire.most) w.fires.push({x, z, t: 0, s: 0, by: null}) }
  // --- crew: each one is a small generator, one yield = one tick
  const use = (p, k) => { p.busy[k] = (p.busy[k] || 0) + DT }
  function* wait(p, s, k) { for (let t = 0; t < s; t += DT) { use(p, k); yield } }
  const carries = p => 1, runs = p => (p.hold ? R.crew.carry_run : R.crew.run)
  function* go(p, x, z, k = 'run', till = null) { for (;;) { const dx = x - p.x, dz = z - p.z, d = Math.hypot(dx, dz); if (d < 0.55) return true; if (till && till()) return false
    const s = runs(p) * DT * (Math.abs(dz) > 1 && Math.abs(dx) < 2 ? 0.8 : 0.93); p.x += dx / d * s; p.z += dz / d * s; use(p, k); yield } }
  const P = T.wagons.larder.places
  const ammoPick = g => { const ts = w.foes.filter(f => f.life > 0 && sees(g.m, f)), big = ts.some(f => f.full > 40), many = ts.length >= 3; let best = null
    for (const k in stock) if (stock[k] > 0) { const a = A.ammo[k], v = (many && (a.burst || a.bolt) ? 3 : 0) + (big && a.states ? 2 : 0) + (ts.length ? 1 : 0); if (v > (best?.v || 1.5)) best = {k, v} } return best?.k || 'doorknob' }
  function* loadGun(p, g) { const k = ammoPick(g), q = k == 'doorknob' ? P.bin : P.special1; yield* go(p, q[0], q[1] + (p.z > 0 ? 0.7 : -0.7)); yield* wait(p, H.take, 'take'); if (k != 'doorknob') { if (!(stock[k] > 0)) return; stock[k]-- }; p.hold = k
    const m = at[g.m]; yield* go(p, m[0], m[1]); if (g.loads.length < A.guns[g.id].holds) { yield* wait(p, H.load, 'load'); g.loads.push({a: k, left: shotsOf(g), first: true}) } p.hold = null }
  function* fireGun(p, g) { const m = at[g.m]; if (!(yield* go(p, m[0], m[1], 'run', () => !targets(g).length))) return; yield* wait(p, sk.steady + 0.15, 'aim')
    while (g.loads.length && g.out <= 0) { const ts = targets(g); if (!ts.length) break; if (urgent(p)) break
      ts.sort((a, b) => worth(b, g) - worth(a, g)); const f = ts[0]; const since_ = w.t - g.last, G = A.guns[g.id], pause = G.pause * R.boiler.gun_pause[steamAt()]; if (since_ < pause) { yield* wait(p, pause - since_, 'aim') ; if (!targets(g).includes(f)) continue }
      shoot(g, f); use(p, 'fire'); yield* wait(p, 0.12 + sk.steady * 0.6, 'aim') } }
  const worth = (f, g) => (f.boss ? 1 : 0) + (f.sign > 0 ? 2.5 : 0) + (f.id == 'bellwether' ? 3 : 0) + (f.id == 'wirewalker' ? 2 : 0) + (f.id == 'bale' ? 4 : 0) + (f.life < 12 ? 1.5 : 0) - Math.abs(f.x - at[g.m][0]) * 0.06
  function shoot(g, f) { const G = A.guns[g.id], l = g.loads[0]; g.last = w.t; l.left--; w.fired++; const s = leave(tr, {first: l.first, hot: ['hot', 'red'].includes(steamAt()), coins: w.coins}); l.first = false; if (l.left <= 0) g.loads.shift()
    const far = f.boss ? 1.15 : f.lane == 'far' || f.lane == 'wire' ? 0.85 : f.lane == 'air' ? 0.9 : 1, d = Math.hypot(f.x - at[g.m][0], f.z - at[g.m][1])
    const one = (t, s) => { if (G.pellets == 1) { if (rnd() < sk.aim * far) w.shots.push({t, f, a: l.a, times: G.times, s}) } else for (let i = 0; i < G.pellets; i++) { const c = f.boss ? 0.9 : Math.min(0.9, 3.2 / Math.max(1, d)) ; if (rnd() < sk.aim ** 0.5 * (i ? c : 0.95)) w.shots.push({t, f, a: l.a, times: G.times, s}); else { const o2 = w.foes.filter(q => q != f && q.life > 0 && q.here && q.side == f.side); if (o2.length && rnd() < 0.5) w.shots.push({t, f: o2[Math.floor(rnd() * o2.length)], a: l.a, times: G.times, s}) } } }
    one(w.t + d / G.speed, s); for (let i = 0; i < s.echo; i++) one(w.t + d / G.speed + 0.12, {...s, echo: 0}) }
  function* swat(p, f) { if (!(yield* go(p, f.x, f.z, 'run', () => f.life <= 0))) return; while (f.life > 0) { yield* wait(p, R.shovel.time, 'shovel'); harm(w, f, R.shovel.harm); yield* wait(p, R.shovel.again - R.shovel.time, 'shovel') } }
  function* bat(p, b) { if (!(yield* go(p, b.x, b.z, 'run', () => b.t <= w.t))) return; while (b.t - w.t > 0.15) { use(p, 'shovel'); yield } if (rnd() < sk.bat) { b.gone = true; w.batted++; let n = R.shovel.bat_harm * (1 + tr.stat('bat_times')), bull = tr.on('bat').length > 0; if (bull) { n *= 1; for (const d of tr.on('hit')) if (d.if == 'bullseye' && d.do == 'coin' && tr.coinsHere < d.most_per_fight) { tr.coinsHere += d.n; w.coin(d.n) } } if (b.from.life > 0) { if (b.from.boss) n *= 1; harm(w, b.from, n) } } yield* wait(p, 0.3, 'shovel') }
  function* rail(p, f, z) { if (yield* go(p, f.x, z, 'run', () => f.life <= 0 || f.sign <= 0)) { yield* wait(p, R.shovel.time * 0.6, 'shovel'); if (f.life > 0 && f.sign > 0 && rnd() < sk.bat + 0.15) { f.sign = 0; f.wait = f.def.pause * 1.1; w.shoved = (w.shoved || 0) + 1; harm(w, f, R.shovel.harm) } yield* wait(p, 0.2, 'shovel') } }
  function* stamp(p, f) { if (yield* go(p, f.x, f.z, 'run', () => f.out)) { yield* wait(p, R.shovel.again, 'douse'); f.out = true } f.by = null }
  function* mend(p, h) { if (yield* go(p, h.x, h.z * 1.2, 'run', () => urgent(p))) { for (let t = 0; t < H.mend; t += DT) { if (urgent(p)) { h.by = null; return } use(p, 'mend'); yield } h.done = true; w.hull = Math.min(full, w.hull + h.harm * R.hull.hole_gives_back); for (const d of tr.on('mend')) if (d.do == 'boost_next') for (let i = 0; i < d.shots && tr.next.length < d.most_waiting; i++) tr.next.push(d.n) } h.by = null }
  function* coal(p) { const q = T.wagons.engine.places.firebox; w.coalBy = p; yield* go(p, q[0], q[1] - 0.6); const aimAt = tr.stat('no_blow') ? 92 : 86; do { yield* wait(p, H.coal, 'coal'); w.steam = Math.min(R.boiler.full, w.steam + R.boiler.shovelful * (o.coal || 1)) } while (w.steam + 18 < aimAt && !urgent(p)); w.coalBy = null }
  function* moveGun(p, g, m) { const a = at[g.m], b = at[m]; yield* go(p, a[0], a[1]); yield* wait(p, H.lift_gun, 'carry gun'); g.m = m; p.hold = 'gun'; yield* go(p, b[0], b[1], 'carry gun'); yield* wait(p, H.set_gun, 'carry gun'); p.hold = null }
  function* wind(p) { const m = at[R.helper.stands_on]; yield* go(p, m[0], m[1]); yield* wait(p, H.wind_helper, 'wind'); helper.wound = R.helper.wound_s }
  function* fix(p, g) { const m = at[g.m]; yield* go(p, m[0], m[1]); yield* wait(p, R.shovel.again * R.shovel.gun_fix_hits, 'shovel'); g.out = 0 }
  const dist = (p, x, z) => Math.hypot(p.x - x, p.z - z)
  const urgent = p => w.foes.some(f => f.aboard && f.life > 0 && !f.by && dist(p, f.x, f.z) < 3)
  function choose(p) { const c = [], add = (v, x, z, mk, on) => c.push({v: v - dist(p, x, z) * 0.32 + rnd() * 0.6, mk, on})
    const live = w.foes.filter(f => f.life > 0 && f.here && !f.aboard), calm = !live.length
    for (const f of w.foes) if (f.aboard && f.life > 0 && !f.by) add(9, f.x, f.z, () => swat(p, f), f)
    for (const b of w.fly) if (!b.by && !b.gone) { const d = dist(p, b.x, b.z); if (d / R.crew.run < b.t - w.t - 0.1 && d < 4.5 && rnd() < sk.spot) add(8.5 + tr.stat('bat_times'), b.x, b.z, () => bat(p, b), b) }
    for (const f of w.fires) if (!f.by && !f.out) add(5 + w.fires.length, f.x, f.z, () => stamp(p, f), f)
    for (const h of w.holes) if (!h.by && !h.done) add((calm ? 7 : 2.6) + w.holes.length * 0.9 + (w.hull < full * 0.5 ? 1.5 : 0) + h.harm * 0.08, h.x, h.z, () => mend(p, h), h)
    if (!w.coalBy) add(w.steam < 20 ? 8 : w.steam < 38 ? 5.6 : w.steam < 62 ? 3.6 : 0, 1.95, 0, () => coal(p), null)
    if (helper) add(helper.wound < 1 ? 8 : helper.wound < 7 ? 5.5 : 0, -6, -1.5, () => wind(p), null)
    for (const g of guns) if (!g.by && g.out > 0) add(5.5, ...at[g.m], () => fix(p, g), g)
    for (const g of guns) if (!g.by && g.out <= 0) { const ts = targets(g), all = w.foes.filter(f => f.life > 0 && f.here && sees(g.m, f) && inReach(g, f))
      if (g.loads.length && ts.length) add(6.3 + Math.min(2, ts.length * 0.35) + (ts.some(f => f.id == 'bale') ? 2 : 0) + (g.loads.length > 1 ? 0.7 : 0), ...at[g.m], () => fireGun(p, g), g)
      if (g.loads.length < A.guns[g.id].holds) add((all.length ? 6.1 : 3.6) - g.loads.length * 1.1, (at[g.m][0] - 3.6) / 2, at[g.m][1], () => loadGun(p, g), g)
      if (!all.length && !g.fixed) { const lone = live.filter(f => !guns.some(q => sees(q.m, f) && inReach(q, f))); if (lone.length) { const f = lone.sort((a, b) => (b.id == 'bale') - (a.id == 'bale') || (b.boss ? 1 : 0) - (a.boss ? 1 : 0))[0]; const ms = Object.keys(at).filter(m => m != 'top' && !guns.some(q => q.m == m) && sees(m, f) && !(helper && m == R.helper.stands_on)); if (ms.length) add(7, ...at[g.m], () => moveGun(p, g, ms[0]), g) } } }
    // one side is crowded, this gun looks at nothing: carry it over
    for (const g of guns) if (!g.by && !g.fixed && g.out <= 0 && !targets(g).length && !w.foes.some(f => f.life > 0 && sees(g.m, f) && inReach(g, f))) { const s = ['l', 'r'].find(s => live.filter(f => f.side == s && f.lane != 'track').length >= 2), ms = s ? ['1', '2'].map(k => s + k).filter(m => !guns.some(q => q.m == m) && !(helper && m == R.helper.stands_on)) : []; if (ms.length) add(6.2, ...at[g.m], () => moveGun(p, g, ms[0]), g) }
    // a butt is coming: shovel it back at the rail
    for (const f of live) if (f.sign > 0.2 && f.def.how == 'ram' && !f.by) { const z = f.side == 'l' ? -1.5 : 1.5; if (dist(p, f.x, z) / R.crew.run < f.sign - 0.05) add(7.6, f.x, z, () => rail(p, f, z), f) }
    for (const f of live) if (f.lane == 'tail' && !f.by) add(5, ...tailAt, () => tailSwat(p, f), f)
    if (w.post && !w.post.by) add(4.4, w.post.x, w.post.z, () => hook(p, w.post), w.post)
    c.sort((a, b) => b.v - a.v); return c[0] && c[0].v > 0.5 ? c[0] : null }
  function* tailSwat(p, f) { yield* go(p, ...tailAt); for (let i = 0; i < 6 && f.life > 0; i++) { yield* wait(p, R.shovel.again, 'shovel'); if (rnd() < 0.7) harm(w, f, R.shovel.harm) } }
  function* hook(p, h) { if (yield* go(p, h.x, h.z, 'run', () => w.post != h)) { yield* wait(p, 0.3, 'hook'); if (w.post == h) { const k = rnd(); if (k < 0.5) w.coin(3 + Math.floor(rnd() * 3)); else if (k < 0.75) { const s = Object.keys(stock); if (s.length) stock[s[Math.floor(rnd() * s.length)]]++ } else p.hearts = Math.min(R.crew.hearts, p.hearts + 1); w.post = null; w.hooked = (w.hooked || 0) + 1 } } }
  // --- ticks
  let postT = 18, henT = 9, done = 0, tunnel = 0, bridge = 0, beat = {}
  while (w.t < 420) {
    w.t += DT; since += DT
    // waves
    const alive = w.foes.filter(f => f.life > 0 && !f.boss).length + queue.length
    if (w.t > W.start_calm && wi < waves.length && (wi == 0 || alive < waves[wi][0] || since > waves[wi][1])) { pick = rnd() < 0.5 ? 'l' : 'r'; let gold = o.hard && wi == 1; for (const [id, k, side] of waves[wi][2]) { const m = Math.max(1, Math.round(k * by(S.foes, n) * (o.foes || 1) * (o.hard ? W.hard.foes : 1))); for (let i = 0; i < m; i++) { queue.push([w.t + queue.length * 0.45, id, side, gold]); gold = false } } wi++; since = 0 }
    while (queue.length && queue[0][0] <= w.t && w.foes.filter(f => f.life > 0).length < by(S.foes_most, n)) { const q = queue.shift(); spawn(q[1], q[2], q[3]) }
    for (const th of things) if (!th.done && w.t >= th.t) { th.done = true
      if (th.k == 'tunnel') for (const f of w.foes) if (['far', 'air', 'wire'].includes(f.lane) && f.here) harm(w, f, W.features.tunnel.harm_to_foes, 9)
      if (th.k == 'bridge') for (const f of w.foes) if ((f.side == 'l' || f.side == 'r') && !f.boss && !f.aboard && f.life > 0) { f.life = 0; w.kills++ }
      if (th.k == 'beam') { for (const f of w.foes) if (f.aboard) harm(w, f, 20, 9); for (const p of ps) if (!p.off && rnd() > sk.dodge + 0.15) hurt(p, 1) }
      if (th.k == 'points' && rnd() < sk.aim * 0.8) w.coin(W.features.points.gives.coins) }
    if (w.t > postT) { const s = rnd() < 0.5 ? -1.4 : 1.4; w.post = {x: -6 + rnd() * 12, z: s, t: w.t + 3.2}; postT = w.t + W.hook.every[0] + rnd() * 8 } if (w.post && w.t > w.post.t) w.post = null
    if (hen && (henT -= DT) < 0) { henT = T.wagons.henhouse.does.load_every * 1.8; const s = Object.keys(stock); if (s.length) stock[s[Math.floor(rnd() * s.length)]]++ }
    // boiler
    const st = steamAt(); w.steam = Math.max(0, w.steam - R.boiler.burns_per_s * DT); beat[st] = (beat[st] || 0) + DT
    // shots that arrive
    w.shots = w.shots.filter(s => { if (s.t > w.t) return true; hit(w, s.f, s.a, s.times, s.s); return false })
    // things that fly at us
    w.fly = w.fly.filter(b => { if (b.gone) return false; if (b.t > w.t) return true; hurtHull(b.k, b.harm, b.x, b.z, b.hole); hurtCrew(b.k, b.x, b.z); for (let i = 0; i < (b.fire || 0); i++) fire(b.x, b.z); return false })
    const pauseK = by(S.foe_pause, n)
    for (const f of w.foes) { if (!(f.life > 0)) continue; tickStates(w, f); if (!(f.life > 0)) continue; f.age += DT
      if (f.frozen > 0) continue
      const slow = f.sticky > 0 ? A.states.sticky.pause : f.chilled > 0 ? 1.15 : 1, dt = DT / slow / pauseK * (f.driven > 0 ? 1 / (1 - 0) * 1.7 : 1)
      if (f.boss) { bossTick(f, dt); continue }
      if (!f.here) { if ((f.come -= DT * (f.sticky > 0 ? 0.5 : 1)) <= 0) f.here = true; continue }
      if (f.lane == 'track') { if (f.age >= f.def.sign) { hurtHull('bale', f.def.harm, 7.6, 0, true); hurtCrew('bale', 7.6, 0, 2); w.blows++; f.life = 0 } continue }
      if (f.aboard) { f.wait -= dt; if (f.sign > 0) { f.sign -= dt; if (f.sign <= 0) { hurtHull('gnaw', f.def.harm, f.x, f.z, true); w.blows++; f.wait = f.def.pause } } else if (f.wait <= 0) f.sign = f.def.sign; continue }
      if (f.openT > 0) f.openT -= DT
      if (f.sign > 0) { f.sign -= dt; if (f.sign <= 0) { w.blows++; blow(f); f.wait = f.def.pause * (0.8 + rnd() * 0.4) } continue }
      f.wait -= dt
      if (f.wait <= 0 && w.foes.filter(q => q.sign > 0 && !q.boss && !q.aboard && q.life > 0).length < by(S.signs_at_once, n)) { f.sign = f.def.sign; if (f.def.shield) f.openT = f.def.sign + f.def.shield.open_after }
      if (f.def.stays && f.age > f.def.stays) { f.life = 0; w.gone = (w.gone || 0) + 1 } }
    w.foes = w.foes.filter(f => f.life > 0 || f.boss)
    // fire, holes, helper
    for (const f of w.fires) { f.t += DT; f.s += DT; if (f.t > R.fire.hull_every) { f.t = 0; hurtHull('fire', R.fire.hull_harm, f.x, f.z, false) } if (f.s > R.fire.spreads_every) { f.s = 0; fire(f.x + (rnd() - 0.5) * 3, f.z) } }
    w.fires = w.fires.filter(f => !f.out); w.holes = w.holes.filter(h => !h.done)
    for (const g of guns) if (g.out > 0) g.out -= DT
    if (helper && helper.wound > 0) { helper.wound -= DT; if ((helper.t -= DT) <= 0) { helper.t = R.helper.pause; const ts = w.foes.filter(f => f.life > 0 && f.here && !f.aboard && Math.abs(f.x + 6) < R.helper.reach && (!f.def.shield || f.openT > 0)); if (ts.length && rnd() < R.helper.hits) { const f = ts.sort((a, b) => (b.sign > 0) - (a.sign > 0))[0]; harm(w, f, R.helper.harm * (o.helper || 1) * (f.boss ? f.open > 0 ? 1.6 : 0.8 : 1)) } } }
    // crew
    for (const p of ps) { p.safe -= DT; if (p.off > 0) { p.off -= DT; use(p, 'handcar'); if (p.off <= 0) { p.x = tailAt[0]; p.z = 0 } continue }
      if (p.think > 0) { p.think -= DT; use(p, 'think'); continue }
      if (!p.gen) { const c = choose(p); if (c) { if (c.on) c.on.by = p; p.on = c.on; p.gen = c.mk() } else { use(p, 'idle'); continue } }
      const r = p.gen.next(); if (r.done) { if (p.on && p.on.by == p) p.on.by = null; p.gen = null; p.think = sk.think * (0.6 + rnd() * 0.8) } }
    if (w.coalBy && (w.coalBy.off > 0)) w.coalBy = null
    if (w.hull <= 0) { w.lost = true; break }
    if (boss ? boss.life <= 0 : wi >= waves.length && !queue.length && !w.foes.length) { done = 1; break }
  }
  function blow(f) { const d = f.def, h = d.harm * (o.hard ? 1 : 1) * f.goldHarm, zz = f.side == 'l' ? -1.5 : 1.5
    if (d.how == 'ram' || d.how == 'gate') { hurtHull(d.how, h, f.x, zz, true); hurtCrew(d.how, f.x, zz) }
    else if (d.how == 'gnaw') { f.aboard = true; f.z = zz * 0.6; f.x = Math.max(tail + 1, Math.min(7, f.x)); f.wait = 1.2; f.side = 'deck' }
    else if (d.how == 'fork' || d.how == 'egg') { const x = rnd() < 0.5 ? f.x : (ps[Math.floor(rnd() * n)].x), z = (rnd() - 0.5) * 2.6; w.fly.push({k: d.how, x: Math.max(tail + 1, Math.min(7, x)), z, t: w.t + d.flight, harm: h, hole: d.hole, fire: d.fire, from: f}) }
    else if (d.how == 'steal') { const s = Math.min(d.steals, w.coins, d.steals_most - (f.stolen || 0)); if (s > 0) { w.coins -= s; w.got -= s; f.stolen = (f.stolen || 0) + s } }
    else if (d.how == 'bell') { for (const q of w.foes) if (q != f) q.driven = d.drives.secs }
    else if (d.how == 'zap') { const g = guns[Math.floor(rnd() * guns.length)]; g.out = d.gun_out } }
  function bossTick(f, dt) { const d = f.def; if (!f.here) { if ((f.come -= DT) <= 0) f.here = true; return }
    const part = f.life / f.full > d.parts[0].until ? 0 : f.life / f.full > d.parts[1].until ? 1 : 2
    if (part != f.part) { f.part = part; f.side = 'gone'; f.moveT = 5; f.open = 0; f.sign = 0; f.k = 0; w.partAt = [...(w.partAt || []), w.t] }
    if (f.moveT > 0) { if ((f.moveT -= DT) <= 0) { f.side = d.parts[part].side; f.x = part == 2 ? 14 : 0; f.z = part == 2 ? 0 : part ? -7 : 7; f.wait = 1.5 } return }
    if (f.open > 0) f.open -= DT
    const B = d.blows[f.now]; if (f.sign > 0) { f.sign -= dt; if (f.sign <= 0) { f.wait = d.parts[part].pause; w.blows++
      const zz = part == 2 ? 0 : part ? -1.5 : 1.5, x = part == 2 ? 6.8 : -6 + rnd() * 10
      if (f.now == 'reel') { hurtHull('reel', B.harm, x, zz, true); hurtCrew('reel', x, zz, 2); f.open = d.soft.open_after_blow; f.wait += 1 }
      if (f.now == 'straw') for (let i = 0; i < B.shots; i++) w.fly.push({k: 'straw', x: ps[Math.floor(rnd() * n)].x * 0.7 + (rnd() - 0.5) * 3, z: (rnd() - 0.5) * 2.6, t: w.t + B.flight + i * 0.5, harm: B.harm, hole: true, from: f})
      if (f.now == 'spill') for (const [id, k] of B.foes) for (let i = 0; i < Math.max(1, Math.round(k * by(S.foes, n))); i++) queue.push([w.t + i * 0.4, id, rnd() < 0.5 ? 'l' : 'r']) } return }
    if ((f.wait -= dt) <= 0) { f.now = d.parts[part].blows[f.k++ % 3]; f.sign = d.blows[f.now].sign } }
  const busy = {}; for (const p of ps) for (const k in p.busy) busy[k] = (busy[k] || 0) + p.busy[k] / n / w.t
  return {secs: w.t + W.start_calm * 0 + W.end_calm, lost: w.lost || !done, hull: Math.max(0, Math.round(w.hull)), took: o.hull - w.hull, kills: w.kills, got: w.got, coins: w.coins, stock, busy, fired: w.fired, blows: w.blows, offs: w.offs, hits: w.hits, batted: w.batted, shoved: w.shoved || 0, dealt: w.dealt, harmBy: w.harmBy, steam: beat, partAt: w.partAt, holes: w.holes.length}
}
