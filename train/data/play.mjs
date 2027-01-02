// node data/play.mjs [runs]   -> plays fights and whole runs in numbers. It proves rhythm, damage, money, and that no pair of trinkets ends the game. Last line: "bad 0"
import {J, R, T, A, F, W, TR, TL, rng, SKILL, Trinkets, fight, leave, hit, tickStates, harm} from './sim.mjs'
const M = J('map'), D = J('depot'), E = J('encounters'), N = +process.argv[2] || 40, ids = J('ids')
let bad = 0; const no = (ok, s) => { if (!ok) { bad++; console.log('BAD', s) } }, p0 = v => Math.round(v * 100) + '%', avg = a => a.reduce((x, y) => x + y, 0) / Math.max(1, a.length), f0 = v => v.toFixed(0)
const line = 'longnose', by = (v, n) => v[n - 1], guns0 = n => Array(by(R.guns_at_start, n)).fill(line)

// ---------- 1 rhythm ----------
console.log('1 RHYTHM  share of the time in a fight (mean of all fights of the region, full hull, doorknobs and 4 hot coals)')
const MID = ['crow_mile', 'henfall', 'the_cutting', 'long_bridge', 'gate_lane', 'telegraph_bend', 'market_day']
for (const s of ['new', 'ok', 'good']) for (const n of [1, 2, 3, 4]) { const U = {}; let secs = 0, k = 0, fired = 0
  for (const f of MID) for (let i = 0; i < 12; i++) { const r = fight({fight: f, n, skill: s, seed: 31 * i + 7, tr: new Trinkets([]), hull: 1000, hullFull: 1000, column: 3, guns: n == 4 ? Array(4).fill(line) : guns0(n), stock: {hotcoal: 4}}); for (const b in r.busy) U[b] = (U[b] || 0) + r.busy[b]; secs += r.secs; k++; fired += r.fired / r.secs * 60 / n }
  const g = (...a) => a.reduce((x, b) => x + (U[b] || 0), 0) / k
  const idle = g('idle'); console.log(`  ${s.padEnd(4)} ${n}p  run ${p0(g('run'))}  hands(take load) ${p0(g('take', 'load'))}  gun ${p0(g('aim', 'fire'))}  carry gun ${p0(g('carry gun'))}  mend+fire ${p0(g('mend', 'douse'))}  shovel ${p0(g('shovel'))}  coal+wind ${p0(g('coal', 'wind'))}  thinking ${p0(g('think'))}  nothing to do ${p0(idle)}   shots/min each ${f0(fired / k)}  secs ${f0(secs / k)}`)
  no(idle < 0.24, `${s} ${n}p stands about ${p0(idle)}`); if (s == 'ok') no(secs / k > 45 && secs / k < 130, `${n}p fights last ${f0(secs / k)} s`) }

// ---------- 2 whole runs ----------
const START = D.at_first, all = k => Object.entries(D.unlocks).flatMap(([id, u]) => u.does.filter(d => d[0] == k).map(d => [id, ...d.slice(1)]))
export function owned(list) { const o = {guns: [...START.guns], ammo: [...START.ammo], trinkets: [...START.trinkets], wagons: [...START.wagons], start: {}, coal: 1, helper: 1, hull: R.hull.full, shelf: R.shelf.places, shop: M.shop.trinkets}
  for (const u of list) for (const d of D.unlocks[u].does) { if (Array.isArray(o[d[0]])) o[d[0]].push(d[1]); else if (d[0] == 'start_ammo') o.start[d[1]] = d[2]; else if (d[0] == 'hull') o.hull += d[1]; else if (d[0] == 'shelf') o.shelf += d[1]; else if (d[0] == 'shop_trinkets') o.shop += d[1]; else o[d[0]] = d[1] } return o }
export function run({n, skill, seed, have, express}) {
  const o = owned(have), rnd = rng(seed), pick = a => a[Math.floor(rnd() * a.length)], amount = by(R.ammo.amount, n)
  const s = {hull: o.hull, coins: 0, cogs: 0, tr: [], guns: guns0(n), stock: {}, wagons: [], polish: {}, secs: 30, log: [], earned: 0, spent: 0, behind: R.gulp.columns_behind, fights: 0, seen: new Set()}
  const addAmmo = (k, l) => { if (!(k in s.stock) && Object.keys(s.stock).length >= R.ammo.special_places) k = pick(Object.keys(s.stock)); s.stock[k] = Math.min(R.ammo.loads_most, (s.stock[k] || 0) + Math.round(l * amount)) }
  for (const [k, l] of R.ammo.start) addAmmo(k, l); for (const k in o.start) addAmmo(k, o.start[k])
  const pool = () => o.trinkets.filter(t => !s.tr.includes(t)), draw = () => { const p = pool(); if (!p.length) return null; const w = p.map(t => TL.weights[TR[t].rank]); let r = rnd() * w.reduce((a, b) => a + b); for (let i = 0; i < p.length; i++) if ((r -= w[i]) < 0) return p[i]; return p[0] }
  const fit = t => TL.pairs.reduce((v, [a, b]) => v + ((a == t && s.tr.includes(b)) || (b == t && s.tr.includes(a)) ? 1 : 0), 0) * (skill == 'new' ? 0.3 : 1) + TR[t].rank * 0.35 + rnd() * 0.8
  const addTr = k => { const show = [...new Set(Array.from({length: k}, draw).filter(Boolean))].sort((a, b) => fit(b) - fit(a)); if (show.length && s.tr.length < o.shelf) s.tr.push(show[0]); else s.coins += 15 }
  const couple = q => { s.wagons.push(q); o.hull += T.wagons[q].does.hull; s.hull += T.wagons[q].does.hull }
  const coins = (a, b) => { const c = a + Math.floor(rnd() * (b - a + 1)); s.coins += c; s.earned += c }
  const doFight = (id, c, hard, loot) => { s.fights++; s.seen.add(id); const r = fight({fight: id, n, skill, seed: Math.floor(rnd() * 1e9), tr: new Trinkets(s.tr, s.polish), hull: s.hull, hullFull: o.hull, column: c, hard, guns: s.guns, stock: s.stock, wagons: s.wagons, coins: s.coins, coal: o.coal, helper: o.helper, soft: (have.length ? 1 : R.first_runs.harm[0]) * (express ? D.express.harm : 1), foes: express ? D.express.foes : 1})
    s.secs += r.secs + 10; s.log.push({id, c, hard, took: s.hull - r.hull, hull: r.hull, secs: r.secs, lost: r.lost, got: r.got, kills: r.kills, dps: r.dealt / r.secs}); s.hull = r.hull; s.coins = r.coins; s.earned += r.got; s.stock = r.stock
    if (r.lost) return false; s.hull = Math.min(o.hull, s.hull + R.hull.after_fight_back + (s.wagons.includes('canteen') ? T.wagons.canteen.does.hull_after_fight : 0)); for (const k in s.stock) if (!s.stock[k]) delete s.stock[k]
    if (id == 'aunt_thresher') { s.cogs += D.cogs.boss; return true } if (loot == 'none') return true
    coins(M.loot.always.coins[0] + c, M.loot.always.coins[1] + c); s.cogs += hard ? D.cogs.hard : D.cogs.fight; if (s.fights == 1) for (let i = 0; i < by(R.guns_gift.after_first_fight, n); i++) s.guns.push(line)
    if (loot == 'trinket') addTr(2); if (loot == 'ammo') for (let i = 0; i < 2; i++) addAmmo(pick(o.ammo.filter(a => a != 'doorknob')), 4); if (loot == 'coins') coins(...M.loot.coins.coins)
    if (loot == 'trinket2') { const k = s.tr.length; addTr(3); if (s.tr.length > k) s.polish[s.tr.at(-1)] = 1.5 } if (loot == 'gun') { if (s.guns.length < R.guns_most) s.guns.push(pick(o.guns)); else addTr(3) } if (loot == 'wagon') { const q = o.wagons.filter(x => !s.wagons.includes(x)); if (q.length && s.wagons.length < T.wagons_most) couple(pick(q)); else addTr(2) } return true }
  const canFight = c => { const q = Object.keys(W.fights).filter(k => W.fights[k].columns[0] <= c && W.fights[k].columns[1] >= c && !s.seen.has(k)); return q.length ? pick(q) : 'market_day' }
  const buy = p => { s.coins -= p; s.spent += p }
  for (const col of M.columns.slice(1)) { const c = col.c; s.secs += 18; s.cogs += D.cogs.column
    if (c == M.columns.length - 1) { s.boss = true; const ok = doFight('aunt_thresher', c, false, 'none'); s.won = ok; break }
    const offer = [...col.stops].sort(() => rnd() - 0.5).slice(0, 2), val = k => k == 'shop' ? (s.coins > 35 || s.hull < o.hull * 0.5 ? 3 : 0.5) : k == 'shed' ? (s.hull < o.hull * 0.65 ? 3.5 : 1.5) : k == 'hard' ? (s.hull > o.hull * (skill == 'new' ? 0.9 : 0.78) ? 2.4 : 0.3) : k == 'stranger' ? (s.hull < 45 ? 2.5 : 1.3) : s.hull > 40 ? 2 : 1
    offer.sort((a, b) => val(b) + rnd() * 0.8 - val(a) - rnd() * 0.8); const k = offer[0]
    if (k == 'fight' || k == 'hard') { const first = c == 1 && !have.length; if (!doFight(first ? 'first_furrow' : canFight(c), c, k == 'hard', k == 'hard' ? pick(['wagon', 'trinket2', 'gun']) : pick(['trinket', 'trinket', 'trinket', 'trinket', 'ammo', 'ammo', 'ammo', 'coins', 'coins', 'coins']))) break }
    else if (k == 'shop') { s.secs += 30; let u = 4; while (u-- && s.hull < o.hull - 20 && s.coins >= M.shop.mend.price) { buy(M.shop.mend.price); s.hull = Math.min(o.hull, s.hull + M.shop.mend.hull) } const shelf = [...new Set(Array.from({length: o.shop}, draw).filter(Boolean))].sort((a, b) => fit(b) - fit(a)); for (const t of shelf) if (s.coins >= TL.prices[TR[t].rank] && s.tr.length < o.shelf) { buy(TL.prices[TR[t].rank]); s.tr.push(t) } const q = pick(o.wagons); if (s.coins >= T.wagons[q].price && !s.wagons.includes(q) && s.wagons.length < T.wagons_most) { buy(T.wagons[q].price); couple(q) } const a = pick(o.ammo.filter(a => a != 'doorknob')); if (s.coins >= A.ammo[a].price) { buy(A.ammo[a].price); addAmmo(a, A.ammo[a].loads) } }
    else if (k == 'shed') { s.secs += 10; if (s.hull < o.hull - 30) s.hull = Math.min(o.hull, s.hull + 45); else if (s.tr.length) s.polish[pick(s.tr)] = 1.5; else for (let i = 0; i < 3; i++) addAmmo(pick(o.ammo.filter(a => a != 'doorknob')), 4) }
    else { s.secs += 20; const e = pick(['cow', 'piano', 'small_gulp', 'inspectors']); if (s.hull < o.hull - 25) s.hull += 12; else if (s.coins >= 15) { buy(15); addTr(1) } else addAmmo('hotcoal', 4) }
  }
  if (!have.length) s.cogs = Math.max(s.cogs, D.cogs.at_least_first_run); return s }
console.log(`\n2 RUNS  (${N} each)   nothing unlocked = the very first run; half = 6 unlocks; all = everything`)
const have = {nothing: [], half: ['start_kit', 'gun_widemouth', 'ammo_jam', 'ammo_icepudding', 'hull_1', 'trinkets_warm'], all: Object.keys(D.unlocks), express: Object.keys(D.unlocks)}, goals = {}
for (const h in have) for (const sk of h == 'nothing' ? ['new', 'ok'] : h == 'half' ? ['ok'] : h == 'express' ? ['good'] : ['ok', 'good']) { const wins = []
  for (const n of [1, 2, 3, 4]) { const r = Array.from({length: N}, (_, i) => run({n, skill: sk, seed: i * 101 + n, have: have[h], express: h == 'express'})), won = r.filter(x => x.won), b = r.filter(x => x.boss), bl = b.map(x => x.log.at(-1))
    wins.push(won.length / N); goals[h + sk + n] = won.length / N
    console.log(`  ${h.padEnd(7)} ${sk.padEnd(4)} ${n}p  won ${p0(won.length / N).padStart(4)}  reached her ${p0(b.length / N).padStart(4)}  mins ${(avg(r.map(x => x.secs)) / 60).toFixed(1)} (won ${(avg(won.map(x => x.secs)) / 60).toFixed(1)})  fights ${avg(r.map(x => x.fights)).toFixed(1)}  coins ${f0(avg(r.map(x => x.earned)))}  spent ${f0(avg(r.map(x => x.spent)))}  trinkets ${avg(b.map(x => x.tr.length)).toFixed(1)}  boss ${f0(avg(bl.filter(x => !x.lost).map(x => x.secs)))}s takes ${f0(avg(bl.filter(x => !x.lost).map(x => x.took)))}  cogs ${f0(avg(r.map(x => x.cogs)))}`) }
  const a = Math.min(...wins), b = Math.max(...wins); if (h != 'express') no(b - a <= (N < 80 ? 0.46 : 0.36), `${h} ${sk}: crew size decides too much (${p0(a)}..${p0(b)})`) }
const mean = k => avg([1, 2, 3, 4].map(n => goals[k + n])), band = (k, a, b) => no(mean(k) >= a && mean(k) <= b, `${k}: won ${p0(mean(k))}, wanted ${p0(a)}..${p0(b)}`)
console.log('  won, mean of the crew sizes: ' + ['nothingnew', 'nothingok', 'halfok', 'allok', 'allgood', 'expressgood'].map(k => k + ' ' + p0(mean(k))).join('  '))
band('nothingnew', 0.01, 0.3); band('nothingok', 0.3, 0.8); band('halfok', 0.4, 0.8); band('allok', 0.5, 0.85); band('allgood', 0.75, 1); band('expressgood', 0.3, 0.85); no(mean('allok') > mean('halfok') - 0.1, 'unlocks make it worse')

// ---------- 3 curves ----------
console.log('\n3 CURVES  two ok players, half unlocked: by column, what a fight takes and gives')
{ const r = Array.from({length: N * 3}, (_, i) => run({n: 2, skill: 'ok', seed: i * 13 + 5, have: have.half})), L = r.flatMap(x => x.log); for (let c = 1; c < M.columns.length; c++) { const q = L.filter(x => x.c == c); if (q.length) console.log(`  column ${c}: fights ${String(q.length).padStart(3)}  takes ${f0(avg(q.map(x => x.took))).padStart(3)} hull  lost there ${p0(avg(q.map(x => +x.lost)))}  secs ${f0(avg(q.map(x => x.secs)))}  harm/s of the crew ${avg(q.map(x => x.dps)).toFixed(1)}  coins in it ${avg(q.map(x => x.got)).toFixed(0)}`) }
  const names = {}; for (const x of L) (names[x.id + (x.hard ? '+' : '')] ||= []).push(x); console.log('  ' + Object.entries(names).map(([k, v]) => `${k} ${f0(avg(v.map(x => x.took)))}/${f0(avg(v.map(x => x.secs)))}s`).join('  ')) }
{ let c = 0, i = 0; const have_ = [], order = ['start_kit', 'ammo_jam', 'gun_widemouth', 'trinkets_warm', 'ammo_icepudding', 'hull_1', 'trinkets_cold', 'coal_1', 'trinkets_rich', 'wagon_canteen', 'ammo_thunderjar', 'wagon_henhouse', 'helper_1', 'shelf_1', 'shop_1', 'hull_2'], hist = []; while (order.length && i < 80) { const r = run({n: 2, skill: i < 2 ? 'new' : i < 8 ? 'ok' : 'good', seed: 900 + i, have: have_}); c += r.cogs; i++; let k = 0; while (order.length && c >= D.unlocks[order[0]].price) { c -= D.unlocks[order[0]].price; have_.push(order.shift()); k++ } hist.push(k + (r.won ? '*' : '')) } console.log(`  depot: everything bought after ${i} runs; bought per run (* = won): ${hist.join(' ')}`); no(i >= 9 && i <= 22, 'depot takes ' + i + ' runs'); no(hist[0][0] >= 1, 'the first run must buy something') }

// ---------- 4 trinkets ----------
console.log('\n4 TRINKETS  harm per second into an endless crowd of six, against the same without trinkets')
function bench(list, kind, secs = 400, polish = {}) { const rnd = rng(5), tr = new Trinkets(list, polish), w = {foes: [], rnd, tr, dealt: 0, kills: 0, t: 0, coin() { tr.coinsHere = Math.max(0, tr.coinsHere - 0.97) }}
  const put = () => { const r = rnd(), life = r < 0.5 ? 18 : r < 0.7 ? 36 : r < 0.9 ? 24 : 62; w.foes.push({life, full: life, x: rnd() * 12 - 6, z: 5 + rnd() * 3, def: {}}) }; for (let i = 0; i < 6; i++) put()
  const shots = A.guns.longnose.shots + tr.stat('shots'), cyc = 2.5 / 2 + shots * 0.62 / 2; let t = 0, next = 0, left = shots, q = [] // two guns, a load costs 2.5 s beside its shots
  const kinds = kind == 'mix' ? ['doorknob', 'hotcoal', 'doorknob', 'pincushion', 'doorknob', 'icepudding'] : [kind]; let ki = 0, mended = 0
  while (t < secs) { t += 0.05; w.t = t; if (t - mended > 9) { mended = t; for (const d of tr.on('mend')) for (let i = 0; i < d.shots && tr.next.length < d.most_waiting; i++) tr.next.push(d.n) }
    if (t >= next) { const first = left == shots, s = leave(tr, {first, hot: rnd() < (tr.stat('no_blow') ? 0.85 : 0.4), coins: 60}), f = w.foes[Math.floor(rnd() * Math.min(3, w.foes.length))]; const a = kinds[ki % kinds.length]; for (let i = 0; i <= s.echo; i++) if (f && rnd() < 0.8) { const g = f.life > 0 ? f : w.foes.find(x => x.life > 0); if (g) hit(w, g, a, 1, s) } left--; next = t + 0.31; if (left <= 0) { left = shots; ki++; next = t + 1.25 + 0.31 } }
    for (const f of w.foes) if (f.life > 0) tickStates(w, f); w.foes = w.foes.filter(f => f.life > 0); while (w.foes.length < 6) put() }
  return w.dealt / secs }
const KT = Object.keys(TR), base = {}; const kinds = ['doorknob', 'mix', 'thunderjar', 'hotcoal', 'icepudding']; for (const k of kinds) base[k] = bench([], k)
console.log('  without: ' + kinds.map(k => `${k} ${base[k].toFixed(1)}`).join('  '))
const best = (list, pol) => Math.max(...kinds.map(k => bench(list, k, 220, pol) / base[k]))
const single = Object.fromEntries(KT.map(t => [t, best([t])])); console.log('  alone: ' + Object.entries(single).sort((a, b) => b[1] - a[1]).map(([k, v]) => `${k} ${v.toFixed(2)}`).join('  '))
for (const t of KT) no(single[t] < 1.6, `${t} alone is worth ${single[t].toFixed(2)}`)
const pairs = []; for (let i = 0; i < KT.length; i++) for (let j = i + 1; j < KT.length; j++) pairs.push([KT[i], KT[j], best([KT[i], KT[j]])]); pairs.sort((a, b) => b[2] - a[2])
console.log('  best pairs: ' + pairs.slice(0, 8).map(p => `${p[0]}+${p[1]} ${p[2].toFixed(2)}`).join('  ')); for (const p of pairs) no(p[2] < 2.3, `pair ${p[0]}+${p[1]} ${p[2].toFixed(2)}`)
const nice = TL.pairs.filter(p => !['peppermint', 'hot_mitts', 'tennis_racket', 'glue_pot'].includes(p[0]) || p[0] == 'hot_mitts'); for (const [a, b] of TL.pairs) { const v = pairs.find(p => (p[0] == a && p[1] == b) || (p[0] == b && p[1] == a)); if (['peppermint', 'tennis_racket'].includes(a)) continue; console.log(`  promised: ${a}+${b} ${v[2].toFixed(2)}  (apart ${single[a].toFixed(2)} x ${single[b].toFixed(2)})`) }
let top = [], left_ = [...KT]; while (top.length < 8) { const q = left_.map(t => [t, best([...top, t])]).sort((a, b) => b[1] - a[1])[0]; top.push(q[0]); left_ = left_.filter(t => t != q[0]); if ([3, 5, 8].includes(top.length)) console.log(`  best ${top.length} together: x${q[1].toFixed(2)}  ${top.join(' ')}`); if (top.length == 8) { no(q[1] < 6, 'eight best are worth ' + q[1].toFixed(2)); no(q[1] > 2.5, 'nobody ever feels overpowered') } }
console.log('  the same in real fights, two ok players, column 7, and against her'); for (const [nm, l] of [['none', []], ...pairs.slice(0, 3).map(p => [p[0] + '+' + p[1], p.slice(0, 2)]), ['best eight', top]]) { const a = [], b = []; for (let i = 0; i < 24; i++) { a.push(fight({fight: 'market_day', n: 2, skill: 'ok', seed: i, tr: new Trinkets(l), hull: 400, hullFull: 400, column: 7, guns: [line, line], stock: {hotcoal: 5, pincushion: 5}, coins: 60})); b.push(fight({fight: 'aunt_thresher', n: 2, skill: 'ok', seed: i, tr: new Trinkets(l), hull: 400, hullFull: 400, column: 8, guns: [line, line], stock: {hotcoal: 5, pincushion: 5}, coins: 60})) }
  const bs = avg(b.map(x => x.secs)); console.log(`    ${nm.padEnd(28)} market_day ${f0(avg(a.map(x => x.secs)))}s takes ${f0(avg(a.map(x => x.took)))}   aunt ${f0(bs)}s takes ${f0(avg(b.map(x => x.took)))}`); no(bs > 40, `${nm}: she falls in ${f0(bs)} s`) }
console.log('\nbad ' + bad)
