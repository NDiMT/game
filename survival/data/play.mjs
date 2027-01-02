// node data/play.mjs [worlds=60]   Five days played by a careful and by three careless players, alone and with four, on many worlds: wilderness, Eaves, the Left Luggage, the Signal.
// Honest limits: people walk straight (x1.15), a team shares one purse (6 s lost at each shared making), fights are sums, no map to remember: they know what lies near. 'think' = seconds lost before every single deed (looking, aiming, wondering): 2.5 is a player who knows the genre, 6 a slow one.
import {J, world, dice, landAt} from './world.mjs'
import {duel, item} from './fight.mjs'
const DE = J('defeat'), FO = J('folk'), SK = J('skills').skills, AR = J('arms'), DAYS = J('day').demo.days
const T = J('things'), C = J('creatures').creatures, R = J('recipes').recipes, DI = J('dishes').dishes, DAY = J('day'), P = J('people').people, IDS = J('ids'), L = J('lands')
const I = {...T.items, ...AR.items}, TH = T.things, H = DAY.hours, LEN = DAY.length, M = DAY.meters, rec = Object.fromEntries(R.map(r => [r.id, r])), dishes = [...DI].sort((a, b) => b.rank - a.rank)
const DT = .5, RUN = 4.6 / 1.15, hyp = Math.hypot, hour = t => { const c = t % LEN; return c < H.dawn ? 'dawn' : c < H.dawn + H.day ? 'day' : c < LEN - H.night ? 'dusk' : 'night' }, left = t => LEN - H.night - t % LEN
const dish = m => { const s = {}; for (const k of m) for (const g in I[k].pot) s[g] = (s[g] || 0) + I[k].pot[g]; return dishes.find(d => Object.keys(d.least).every(g => (s[g] || 0) >= d.least[g]) && !(d.none || []).some(g => s[g])) }
const SRC = {grass: ['grass_tuft'], twigs: ['sapling'], flint: ['flint_bit', 'boulder'], stone: ['stone_bit', 'boulder'], log: ['tuliptree', 'wrackpine'], resin: ['wrackpine'], berries: ['berry_bush'], root: ['root_top'], mushroom: ['mushroom_ring'], petals: ['flower'], salt: ['salt_crust'], shell: ['clinker_heap'], nut: ['tuliptree'], char: ['tuliptree']}
const TOOL = {tuliptree: 'axe', wrackpine: 'axe', boulder: 'pick', salt_crust: 'pick', clinker_heap: 'pick'}
const FOOD_ = ['berries', 'root', 'mushroom', 'scrap', 'meat', 'nut']
export function play(seed, kind, n, think = 2.5) {
  const w = world(seed), r = dice(seed * 7919 + n * 13 + kind.length), team = kind == 'careful'
  const S = {t: 0, bag: {}, food: [], fire: null, built: {}, got: {}, lit: 0, log: [], first: {}, falls: [], sold: 0, once: false, ate: 0, cooked: 0}
  const people = IDS.people.slice(0, n).map((id, i) => ({id, P: P[id], x: w.start.x + i, z: w.start.z, hunger: M.start.hunger, health: P[id].health, mind: P[id].mind * .9, job: null, dark: 0, torch: 0, cause: '', dead: 0, armour: 0, warned: 0, falls: 0, away: 0, crease: 0, skills: [], full: P[id].health}))
  const bag = k => S.bag[k] || 0, add = (k, c = 1) => { if (I[k]?.rot || DI.some(d => d.id == k)) for (; c > 0; c--) S.food.push({k, till: S.t + (I[k]?.rot || DI.find(d => d.id == k).rot)}); else S.bag[k] = bag(k) + c }
  const foods = k => S.food.filter(f => f.k == k).length, have = k => I[k]?.rot ? foods(k) : bag(k)
  const take = (k, c) => { if (I[k]?.rot) { for (; c > 0; c--) S.food.splice(S.food.findIndex(f => f.k == k), 1) } else S.bag[k] -= c }
  const note = (k, v = S.t) => { if (S.first[k] === undefined) S.first[k] = v }
  const near = (p, kinds, far = 45) => { let b = 1e9, q = null; for (const g of w.things) if (g.at <= S.t && kinds.includes(g.kind) && !g.by) { if (TOOL[g.kind] && !bag(TOOL[g.kind]) || team && g.kind == 'clinker_heap' && (p.health < 70 || n == 1 && g.stage != 'one' && !bag('maul'))) continue; const d = hyp(g.x - p.x, g.z - p.z) * (g.kind == 'boulder' || g.kind == 'clinker_heap' ? 1.3 : 1); if (d < b) { b = d; q = g } } return b < far || !q ? q : q }
  const go = (p, x, z, time, done, what) => { p.job = {x, z, time: time + (what == 'sit' ? 0 : think * (.4 + 1.2 * r())), done, what} }
  const gather = (p, kinds) => { const g = near(p, kinds); if (!g) return false; g.by = p; const d = TH[g.kind], st = d.stages?.[g.stage]; const v = d.do?.[0]
    const time = st ? st.strikes * .5 / p.P.strong + .6 : v.strikes ? v.strikes * .5 / p.P.strong : v.time
    go(p, g.x, g.z, time + (g.kind == 'tuliptree' || g.kind == 'wrackpine' ? 1.5 : .4), () => { g.by = null; if (g.at > S.t) return; for (const [k, a, b, c] of st ? st.gives : v.gives) if (r() < c) add(k, a + Math.floor(r() * (b - a + 1))); g.at = v?.then == 'picked' ? S.t + d.regrow : 1e9
      if (g.kind == 'clinker_heap') { const m = st.holds; const d = fight([p, ...people.filter(q => q != p && !q.away && hyp(q.x - p.x, q.z - p.z) < 12)], 'clinker', C.clinker, m); if (p.job) p.job.time += d.secs }
      if (g.kind == 'flower') p.mind += v.mind }, g.kind); return true }
  // what each of them has on: the team's purse is shared, so the first two spears belong to the first two people
  const gear = p => { const i = people.indexOf(p), has = k => bag(k) > i, hand = ['boarding_axe', 'spear', 'axe', 'knife'].find(has); return {life: p.health, strong: p.P.strong, hand, off: has('lid') ? 'lid' : undefined, wear: ['slate_cap', 'jerkin', 'slate_vest', 'thatch_hat', 'hide_gloves'].filter(has), skills: p.skills, care: team ? 1 : .6} }
  const fight = (who, kind, c, count, more = {}, before = {}) => { const d = duel(kind, count, who.map(p => ({...gear(p), ...more})), r, before); who.forEach((p, i) => { p.health = d.life[i]; if (p.health <= 0) p.cause = kind }); if (d.won) for (let i = 0; i < count; i++) for (const [k, x, y, q] of c.drops) if (r() < q) add(k, x); return d }
  const fall = p => { p.falls++; const by = p.cause || 'food', land = p.below ? 'ruin' : landAt(p.x, p.z) || 'honeygrass', hh = hour(S.t), day = Math.floor(S.t / LEN) + 1, kind = ({hunger: 'hunger', 'the dark': 'hand'})[by] || by; p.job = null; p.dark = 0; p.cause = ''; for (const g of w.things) if (g.by == p) g.by = null
    const friend = !p.below && people.find(q => q != p && !q.away && hyp(q.x - p.x, q.z - p.z) < 40); S.falls.push([by, S.t, friend ? 'lifted' : ''])
    if (friend) { p.health = 15; if (foods('petals') >= 3 && bag('resin')) { take('petals', 3); S.bag.resin--; p.health = 40 } p.away = S.t + 8; p.hunger = Math.max(p.hunger, 12); return }
    const o = DE.outcomes.find(o => (o.in ? land == o.in : true) && (o.by.includes('any') || o.by.includes(kind) || (o.or_land || []).includes(land)) && !(o.not_by || []).includes(kind) && (!o.hours || o.hours.includes(hh)) && (!o.land || o.land.includes(land)) && day >= (o.from_day || 1) && !(o.once && S.once) && !(p.last == o.id && !['sorted', 'tucked_in', 'resold'].includes(o.id))); p.last = o.id; if (o.once) S.once = true; S.falls.at(-1)[2] = o.id
    const skip = n == 1 && (hh == 'dusk' || hh == 'night'), till = o.until == 'dawn' || skip ? (Math.floor(S.t / LEN) + 1) * LEN : S.t + (o.wait.alone) + (+(o.until || '0') || 0) * (n > 1 ? .4 : 1); p.away = till; p.crease = Math.min(3, p.crease + 1); p.full = p.P.health - 10 * p.crease; p.health = Math.min(p.full, o.wake.health); p.hunger = Math.max(5, Math.min(100, p.hunger + o.wake.hunger - (n == 1 ? (till - S.t) * -M.hunger_per_sec : 0))); p.hunger = Math.max(10, p.hunger); p.mind = Math.max(25, p.mind + o.wake.mind); p.torch = 0; p.starved = 0; p.below = false
    const at = o.where in w.places ? w.places[o.where] : {x: p.x, z: p.z}; p.x = at.x; p.z = at.z
    if (o.lost?.what && /pack|pockets/.test(o.lost.what)) for (const k in S.bag) if (!I[k].fits) S.bag[k] = Math.ceil(S.bag[k] * (1 - .5 / n)); if (o.id == 'larder' || o.id == 'resold') S.food.splice(0, Math.floor(S.food.length / n * (o.id == 'larder' ? .8 : .5))); if (o.id == 'tucked_in') S.bag.tag = Math.ceil(bag('tag') * (1 - .5 / n)) }
  const lack = id => Object.entries(rec[id].needs).filter(([k, c]) => have(k) < c)
  const want = {}                                                 // what the team still collects: item -> number
  const make = (p, id) => {                                       // one step towards a recipe; true = busy
    const l = lack(id)
    if (!l.length) { if (rec[id].at == 'bench' && !S.built.bench) return make(p, 'bench'); const b = rec[id].builds || rec[id].at == 'bench', c = S.camp; for (const k in rec[id].needs) take(k, rec[id].needs[k]); go(p, b && c ? c.x : p.x, b && c ? c.z : p.z, rec[id].time + (n > 1 ? 6 : 1.5), () => { if (rec[id].builds) { S.built[id] = S.t; if (id == 'campfire' || id == 'firepit') S.fire = {id, ...(c || p), fuel: 60, most: TH[id].fire.most, gain: TH[id].fire.gain} } else add(id); note(id) }, 'make ' + id); return true }
    for (const [k] of l.sort(() => r() - .5)) { if (rec[k]) { if (make(p, k)) return true; continue } if (k == 'muck') { if (S.t > LEN && !bag('muck') || bag('muck') < 2) { go(p, p.x + 10, p.z, 6, () => add('muck'), 'muck'); return true } } if (TOOL[SRC[k]?.[0]] && !SRC[k].some(s => !TOOL[s] || bag(TOOL[s]))) { if (make(p, TOOL[SRC[k][0]])) return true; continue } if (SRC[k] && gather(p, SRC[k])) return true }
    return false }
  const eat = (p, raw) => { if (!S.food.length) return false; const val = k => (I[k]?.food || DI.find(d => d.id == k).food), ok = S.food.filter(f => raw || val(f.k)[1] > -2 && val(f.k)[2] > -6); if (!ok.length) return false; ok.sort((a, b) => a.till - b.till); let f = ok.find(q => val(q.k)[0] <= 100 - p.hunger + 8) || ok[0]; S.food.splice(S.food.indexOf(f), 1); const v = val(f.k), d = DI.some(q => q.id == f.k); const up = d && team && n > 3 ? 1.2 : 1; p.hunger = Math.min(100, p.hunger + v[0] * up); p.health = Math.min(p.full, p.health + v[1]); p.mind = Math.min(p.P.mind, p.mind + v[2]); S.ate += v[0] * up; return true }
  const atFire = p => S.fire?.fuel > 0 && hyp(p.x - S.fire.x, p.z - S.fire.z) < 4.5 + 4 * S.fire.fuel / S.fire.most
  const roast = p => { const f = S.food.find(q => I[q.k]?.roast); if (!f) return false; go(p, S.fire.x, S.fire.z, 1.2, () => { const i = S.food.indexOf(f); if (i >= 0) { S.food.splice(i, 1); add(I[f.k].roast) } }, 'roast'); return true }
  const pot = p => { const raw = S.food.filter(q => I[q.k]?.pot).slice(0, 12).concat(bag('salt') ? [{k: 'salt'}] : [], bag('shell') > 2 ? [{k: 'shell'}] : []); if (S.potTill > S.t || raw.length < 3) return false; let best = null, bv = 0; for (let a = 0; a < raw.length; a++) for (let b = a + 1; b < raw.length; b++) for (let c = b + 1; c < raw.length; c++) { const d = dish([raw[a].k, raw[b].k, raw[c].k]), v = d.food[0] - [raw[a], raw[b], raw[c]].reduce((s, q) => s + (I[q.k].food?.[0] || 2) * 1.3, 0); if (v > bv) { bv = v; best = [d, raw[a], raw[b], raw[c]] } } if (!best) return false
    for (const q of best.slice(1)) if (q.till) S.food.splice(S.food.indexOf(q), 1); else S.bag[q.k]--; S.potTill = S.t + best[0].time; go(p, S.camp.x, S.camp.z, best[0].time + 3, () => { add(best[0].id); S.cooked++; note('pot dish') }, 'pot'); return true }
  const fuelWant = () => { const dy = Math.floor(S.t / LEN) + 1; return dy % DAY.deep_nights.every == 0 && dy >= DAY.deep_nights.first ? H.night * DAY.deep_nights.fuel_burns + 15 : H.night + 15 }
  const feed = (p, upTo) => { const f = S.fire; for (const k of ['log', 'cone', 'grass', 'twigs']) while (bag(k) > 0 && f.fuel + I[k].fuel * f.gain <= Math.min(f.most, upTo + 20)) { S.bag[k]--; f.fuel += I[k].fuel * f.gain } }
  // ---------- the careful one
  const alive_ = () => people.filter(q => !q.away)
  const careful = p => { const day = Math.floor(S.t / LEN) + 1, hh = hour(S.t), home = S.camp || w.start, way = hyp(p.x - home.x, p.z - home.z) / RUN
    const foodNow = S.food.reduce((s, f) => s + (I[f.k]?.food || DI.find(d => d.id == f.k).food)[0], 0)
    if (p.hunger < 45 && eat(p, p.hunger < 15)) return
    if (p.health < p.full - 25 && foods('petals') >= 3 && bag('resin') >= 1) { take('petals', 3); S.bag.resin--; p.health = Math.min(p.full, p.health + 25); go(p, p.x, p.z, 1.5, () => 0, 'heal'); return }
    if (p.health < p.full * .6 && hh == 'day' && left(S.t) > 110) { if (gather(p, foods('petals') < 3 ? ['flower'] : ['wrackpine'])) return }
    if (hh == 'night' || hh == 'dusk' && left(S.t) < way + (day > 1 ? 66 : 30)) {  // be at the fire, feed it
      if (!S.fire || S.fire.fuel <= 0) { if (!lack(S.fire?.id == 'firepit' ? 'campfire' : 'campfire').length) return void make(p, 'campfire'); if (S.fire && bag('log') + bag('grass') > 0) { go(p, S.fire.x, S.fire.z, 0, () => { feed(p, 60) }, 'relight'); p.job.time = 1; return } if (hh == 'dusk' && make(p, 'campfire')) return; if (!p.torch && !lack('torch').length) { take('grass', 3); take('twigs', 1); p.torch = 75; note('torch used'); return } if (!p.torch) { make(p, 'torch'); return } return void gather(p, ['grass_tuft', 'sapling']) }
      if (hyp(p.x - S.fire.x, p.z - S.fire.z) > 2.5) return void go(p, S.fire.x + r() * 2 - 1, S.fire.z + r() * 2 - 1, .5, () => 0, 'home')
      const rest = hh == 'night' ? (LEN - S.t % LEN) * (fuelWant() > H.night + 20 ? DAY.deep_nights.fuel_burns : 1) + 10 : left(S.t) + 40
      if (S.fire.fuel < Math.min(rest, 45)) { feed(p, rest); if (S.fire.fuel < 20) return void gather(p, ['grass_tuft', 'sapling']) }
      if (hh == 'night' && !S.lit && S.mended && !(S.goLight && !S.goLight.away && S.goLight.job)) { S.goLight = p; const q = w.places.signal; if (!lack('torch').length) { take('grass', 3); take('twigs', 1) } p.torch = 75; go(p, q.x, q.z, 4, () => { S.lit = S.t; note('signal lit') }, 'signal'); return }
      if (S.built.pot && pot(p)) return; if (roast(p)) return; if (p.hunger < 60 && eat(p)) return
      if (!S.built.snooze && make2(p)) return; if (S.built.bed_roll && p.slept != day && hh == 'night' && S.fire.fuel > 40 && (n > 1 || p.health < 70)) { p.slept = day; go(p, p.x, p.z, 30, () => { p.health = Math.min(p.full, p.health + 15); p.mind = Math.min(p.P.mind, p.mind + 30) }, 'sleep'); return } go(p, p.x, p.z, 2, () => 0, 'sit'); return }
    if (!S.camp && S.t > 40) { S.camp = {x: w.start.x + 3, z: w.start.z} }
    const roles = people.filter(q => !q.away), me = roles.indexOf(p)
    if (!bag('axe')) { if (make(p, 'axe')) return }
    const woodGoal = Math.ceil(fuelWant() / 40) + 2 + (day == 1 ? 2 : 0)
    if (foodNow < 30 * roles.length && (me % 2 == 1 || roles.length == 1 || foodNow < 8 * roles.length || p.hunger < 40) && p.hunger < 85) { if (S.fire?.fuel > 0 && atFire(p) && roast(p)) return; if (gather(p, me == 1 ? ['mushroom_ring', 'berry_bush', 'root_top'] : ['berry_bush', 'root_top', 'mushroom_ring'])) return }
    if (!S.built.bench && me % 4 != 1) { if (make(p, 'bench')) return }
    if (left(S.t) < 150 && bag('log') < woodGoal) { if (gather(p, ['tuliptree', 'wrackpine'])) return }
    if (!S.fire && left(S.t) < 50) { if (make(p, 'campfire')) return }
    if (!bag('pick')) { if (make(p, 'pick')) return }
    // places: one goes, the others build
    for (const [pl, k] of [['cots', 'lens'], ['house', 'crank']]) if (!S.got[k] && !S.got['_' + k] && left(S.t) > 90 && p.hunger > 50 && (me == roles.length - 1)) { S.got['_' + k] = 1; const q = w.places[pl]; go(p, q.x, q.z, k == 'crank' ? 5 / p.P.strong + 3 : 12, () => { S.got[k] = S.t; note(k) }, pl); return }
    if (day >= 3 && !S.got.case) { S.got.case = 1; S.bag.hide = bag('hide') + 1; S.bag.tag = bag('tag') + 4 }
    if (S.got.crank && !S.got.hoard && day >= 2 && left(S.t) > 80 && me == roles.length - 1) { S.got.hoard = 1; const q = w.things.find(g => g.kind == 'filch_hoard'); go(p, q.x, q.z, 2, () => { S.bag.tag = bag('tag') + 3; if (r() < .4) add('char') }, 'hoard'); return }
    if (S.got.lens && S.got.crank && S.got.wick && S.got.wick <= S.t && !S.mended && !S.got._mend) { if (have('resin') < 3) { if (gather(p, ['wrackpine'])) return } if (have('plank') < 2) { if (make(p, 'plank')) return } S.got._mend = 1; S.bag.plank -= 2; S.bag.resin -= 3; const q = w.places.signal; go(p, q.x, q.z, 6, () => { S.mended = S.t; note('signal mended') }, 'mend'); return }
    for (const g of ['spear', 'firepit', 'pot']) { if (S.built[g] || g == 'spear' && bag('spear') || g == 'pot' && !bag('spear')) continue; if (make(p, g)) return }
    // Eaves: from the second day, when there is something to sell or a thing to learn; one goes for all
    const worth = Math.min(FO.shop.purse[n - 1], Math.max(0, bag('resin') - 4) + Math.max(0, bag('salt') - 2) + Math.max(0, bag('shell') - 6) + foods('nut') * .3 + Math.max(0, foods('petals') - 6) * .25) * (people.some(q => q.id == 'lucian') ? 1.25 : 1), cheap = k => Math.ceil(SK[k].price * (people.some(q => q.P.leaning.path == SK[k].path) ? .5 : 1))
    if (day >= 2 && me == 0 && left(S.t) > 130 && p.hunger > 35 && (S.visit || 0) < day && (bag('tag') + worth >= 9 || S.t % LEN > 170 && day == 2)) { S.visit = day; const q = w.places.eaves; go(p, q.x, q.z, (S.met ? 20 : 70), () => { note('met folk'); S.met = S.t; const v = Math.floor(worth); S.sold += v; S.bag.tag = bag('tag') + v; if (v) { S.bag.resin = Math.min(bag('resin'), 4); S.bag.salt = Math.min(bag('salt'), 2); S.bag.shell = Math.min(bag('shell'), 6); S.food = S.food.filter(f => f.k != 'nut') }
      const tuva = people.find(q => q.id == 'tuva' && !q.away) || p; if (!tuva.skills.includes('stand_fast') && bag('tag') >= cheap('stand_fast')) { S.bag.tag -= cheap('stand_fast'); tuva.skills.push('stand_fast'); note('skill') } let left_ = 2; while (bag('char') < 3 && bag('tag') >= 3 && left_-- > 0) { S.bag.tag -= 3; add('char'); note('bought') } if (bag('tag') >= 6 && !bag('jerkin')) { S.bag.tag -= 6; add('hide'); note('bought') } }, 'eaves'); return }
    if (day >= 2 && me == roles.length - 1 && (S.visit || 0) < day && bag('tag') + worth < 12 && hh == 'day' && left(S.t) > 180 && bag('pick')) { if (gather(p, ['salt_crust', 'wrackpine', 'boulder'])) return }
    if (S.met && day >= 2 && !S.soup && me == roles.length - 1 && left(S.t) < 110 && p.hunger > 30 && p.health > 60 && !lack('torch').length) { S.soup = 1; take('grass', 3); take('twigs', 1); const q = w.places.eaves, z = w.places.late_camp; go(p, q.x, q.z, 5, () => go(p, z.x, z.z, Math.max(1, left(S.t) - 75 - 19 + 2), () => { if (hour(S.t) == 'dusk') { S.bag.tag = bag('tag') + 8; note('soup') } p.torch = 75 }, 'soup'), 'soup'); return }
    if (day >= 3 && !bag('spade') && make(p, 'spade')) return
    // the Left Luggage: a spade, a lamp, oil and something in the hand; who is not ready on day 4 uses a ticket
    const fit = !S.lostBoss && bag('spade') && bag('hand_lamp') && bag('ember_oil') >= Math.max(3, n) && bag('spear') >= Math.min(n, 3) && bag('lid') && bag('slate_cap'), stair = w.things.find(q => q.kind == 'stair')
    if (day >= 3 && !S.got.wick && !S.ruin && left(S.t) > 75 + (!fit ? 95 : n > 1 ? 130 : 150) && bag('spade') && roles.every(q => q.health > q.full * (fit ? .7 : .45)) && (fit || day >= 4)) { S.ruin = {t: S.t, fit, in: []}; note('ruin') }
    if (S.ruin && !S.ruin.done && !S.ruin.in.includes(p) && p.hunger > 20) { S.ruin.in.push(p); go(p, stair.x, stair.z, 1, () => { p.waits = true }, 'ruin'); return }
    if (p.waits) { const R_ = S.ruin; if (R_.done) { p.waits = false; return } const all = alive_().filter(q => R_.in.includes(q)); if (all.every(q => q.waits) || S.t - R_.t > 70) { R_.done = true; for (const q of all) { q.waits = false; q.below = true } const look = n > 1 ? 48 : 70; let secs = look; fight(all, 'nib', C.nib, 4 + n, {off: 'hand_lamp'})
        const up = all.filter(q => q.health > 0); if (R_.fit && up.length) { const d = fight(up, 'attendant', C.attendant, 1, {oil: 'ember_oil', oils: Math.max(1, Math.floor(bag('ember_oil') / up.length)), poultice: foods('petals') >= 3 * up.length ? 1 : 0, gifts: 3}); secs += d.secs; S.bag.ember_oil = 0; note('boss'); if (d.won) { S.got.wick = S.t + secs; note('boss won', S.t + secs); note('wick', S.t + secs); S.bag.tag = bag('tag') + 10 } else { S.ruin = null; S.lostBoss = (S.lostBoss || 0) + 1 } } else if (up.length) { S.got.wick = S.t + secs; note('wick', S.t + secs); note('by ticket', S.t + secs) }
        for (const q of all) if (q.health > 0) go(q, q.x, q.z, secs, () => { q.below = false }, 'below') } else go(p, p.x, p.z, 2, () => 0, 'sit'); return }
    for (const g of ['lid', 'spade', 'hand_lamp', 'ember_oil', 'ember_oil', 'slate_cap', 'jerkin']) { if (day < 2 || g == 'hand_lamp' && !have('shell') || g == 'jerkin' && bag('hide') < 3 || g == 'ember_oil' && !bag('char') && (day < 2 || hh != 'day')) continue; const goal = g == 'ember_oil' ? Math.max(3, n) : g == 'lid' || g == 'slate_cap' ? Math.ceil(n / 2) : 1; if (bag(g) >= goal) continue; if (g == 'ember_oil' && !bag('char')) { go(p, p.x + 12, p.z, 14, () => add('char', 1 + (r() < .5 ? 1 : 0)), 'burn a tree'); return } if (make(p, g)) return }
    if (n > 1 && bag('spear') < n && S.built.pot && day >= 2) { if (make(p, 'spear')) return }
    for (const g of ['spear', 'firepit', 'pot', 'thatch_coat', 'chest', 'farm_bed', 'bed_roll', 'stool']) { if (S.built[g] || g == 'spear' && bag('spear') || g == 'thatch_coat') continue; if (g == 'pot' && !bag('spear')) continue; if (make(p, g)) return }
    if (bag('log') < 12) { if (gather(p, ['tuliptree', 'wrackpine'])) return }
    if (gather(p, ['berry_bush', 'root_top', 'mushroom_ring', 'grass_tuft'])) return
    go(p, p.x, p.z, 3, () => 0, 'idle') }
  const make2 = p => { for (const g of ['cord', 'plank']) if (have(g) < 2 && !lack(g).length && S.built.bench) return make(p, g); return false }
  // ---------- the careless ones: 'dark' forgets the night, 'food' forgets to eat, 'fist' picks fights
  const careless = p => { const hh = hour(S.t)
    if (kind != 'food' && p.hunger < 20 && eat(p, true)) return
    if (kind == 'food' || kind == 'fist') { if (hh == 'night' || hh == 'dusk' && left(S.t) < 25) { const rest = hh == 'night' ? LEN - S.t % LEN : 120; if (S.fire?.fuel > 0) { if (hyp(p.x - S.fire.x, p.z - S.fire.z) > 2.5) return void go(p, S.fire.x + 1, S.fire.z, .5, () => 0, 'home'); if (S.fire.fuel < 30) feed(p, rest); return void go(p, p.x, p.z, 2, () => 0, 'sit') } if (!lack('campfire').length) { S.camp = null; return void make(p, 'campfire') } if (!p.torch && !lack('torch').length) { take('grass', 3); take('twigs', 1); p.torch = 75; return } } }
    else if (hh == 'night' && p.dark > 1 && !p.torch) { if (!lack('torch').length) { take('grass', 3); take('twigs', 1); p.torch = 75; note('torch used'); return } }
    if (kind == 'fist' && S.t > 120 && hh == 'day' && r() < .03) { go(p, p.x + 15, p.z - 10, 1, () => { let hp = 0; const hs = 5; for (let i = 0; i < hs && p.health > 0 && i * 4 < 16; i++) { p.health -= C.thatcher.harm * (.6 + r() * .8); hp++ } if (p.health <= 0) p.cause = 'thatcher' }, 'thatcher'); return }
    if (!bag('axe') && make(p, 'axe')) return
    if (kind != 'dark' && bag('log') < 6 && r() < .5) { if (gather(p, ['tuliptree'])) return } if (r() < .3 && gather(p, ['tuliptree'])) return
    gather(p, r() < .4 ? ['flower', 'flint_bit', 'stone_bit'] : kind == 'food' ? ['grass_tuft', 'sapling', 'flower'] : ['grass_tuft', 'sapling', 'berry_bush', 'mushroom_ring', 'flower']) }
  // ---------- the clock
  let skulked = 0
  for (; S.t < DAYS * LEN + 1; S.t += DT) { const hh = hour(S.t), day = Math.floor(S.t / LEN) + 1, deep = day >= DAY.deep_nights.first && day % DAY.deep_nights.every == 0
    if (S.fire) S.fire.fuel = Math.max(0, S.fire.fuel - DT * (deep && hh == 'night' ? DAY.deep_nights.fuel_burns : 1)); if (S.fire && S.fire.fuel <= 0 && S.fire.id == 'campfire') { S.fire = null; S.built.campfire = 0 }
    for (const f of S.food) if (f.till < S.t) { f.k = null; add('muck') } S.food = S.food.filter(f => f.k)
    for (const p of people) if (p.away && p.away <= S.t) p.away = 0; const alive = people.filter(p => !p.away)
    if (day >= 2 && skulked < day && hh == 'dusk' && left(S.t) < 50) { skulked = day; const c = C.skulk.waves.count_by_players[n - 1] + (day >= 3 ? C.skulk.waves.third_day_more_by_players[n - 1] : 0), out = alive.filter(p => !atFire(p) && !p.torch && !p.below && !(team && S.fire && hyp(p.x - S.fire.x, p.z - S.fire.z) < 35 && r() < .75)); if (out.length) { const p = out.find(q => q.id == 'barnaby') || out[0], f = alive.filter(q => q == p || hyp(q.x - p.x, q.z - p.z) < 15); const d = fight(f, 'skulk', C.skulk, Math.ceil(c * (f.length == 1 && n > 1 ? .6 : 1))); for (const q of f) if (q.job && q.health > 0) q.job.time += 0; note('skulk fight') } }
    if (S.t % LEN == 2) for (const p of people) if (p.crease && S.built.bed_roll) { p.crease--; p.full = p.P.health - 10 * p.crease }
    if (S.t % LEN == LEN - H.night + 60) for (const p of alive) p.mind -= day == 2 ? 9 : 6           // the count, the sinking
    for (const p of alive) { const u = p.P.rules
      p.hunger = Math.max(0, p.hunger + (M.hunger_per_sec + (p.job && p.job.time < 9 ? M.hunger_work_extra * .5 : 0)) * DT * (u.hunger_rate || 1)); if (p.hunger <= 0) { p.health += M.starving_health_per_sec * DT; p.starved = (p.starved || 0) + DT; if (p.health <= 0) p.cause = 'hunger' }
      if (p.torch) p.torch = Math.max(0, p.torch - DT)
      const light = hh != 'night' || p.below || p.torch > 0 || atFire(p), q = M.mind_per_sec
      p.mind = Math.max(0, Math.min(p.P.mind, p.mind + DT * ((hh == 'night' ? light ? q.night_by_light * (u.night_mind || 1) : q.dark * (u.dark_mind || 1) : q[hh]) + (alive.length > 1 ? q.friend_within_6m * .4 : 0))))
      if (!light) { const b = p.dark; p.dark += DT; const h = C.hand; if (p.dark >= h.first_after && Math.floor((p.dark - h.first_after) / h.every) != Math.floor((b - h.first_after) / h.every)) { p.health -= h.harm; if (p.health <= 0) p.cause = 'the dark' } } else p.dark = Math.max(0, p.dark - DT * 2)
      if (p.health <= 0) { fall(p); continue }
      if (!p.job) team ? careful(p) : careless(p)
      const j = p.job; if (j) { const d = hyp(j.x - p.x, j.z - p.z), s = RUN * p.P.speed * DT; if (d > s) { p.x += (j.x - p.x) / d * s; p.z += (j.z - p.z) / d * s } else { p.x = j.x; p.z = j.z; j.time -= DT; if (j.time <= 0) { p.job = null; j.done() } } }
    } }
  return {people, S}
}
if (process.argv[1]?.endsWith('play.mjs')) {
  const N = +process.argv[2] || 60, clock = t => `day ${Math.floor(t / LEN) + 1} ${hour(t)}`, f0 = x => x.toFixed(0), bad = []
  for (const [kind, n, think = 2.5] of [['careful', 1], ['careful', 2], ['careful', 4], ['careful', 1, 6], ['careful', 4, 6], ['dark', 1], ['dark', 4], ['food', 1], ['food', 4], ['fist', 1]]) {
    let clean = 0, falls = 0, lit = 0, hp = 0, hu = 0, mi = 0, cook = 0, lost = 0, sold = 0, f3 = 0; const why = {}, how = {}, F = {}, by = {}
    for (let s = 1; s <= N; s++) { const {people, S} = play(s, kind, n, think); for (const p of people) { falls += p.falls; if (!p.falls) clean++; hp += p.health; hu += p.hunger; mi += p.mind; (by[p.id] ||= []).push(p.mind) } for (const [y, t, o] of S.falls) { why[y] = (why[y] || 0) + 1; how[o] = (how[o] || 0) + 1; if (t < 3 * LEN) f3++ } lit += S.lit ? 1 : 0; cook += S.cooked; lost += S.lostBoss || 0; sold += S.sold; for (const k in S.first) (F[k] ||= []).push(S.first[k]) }
    const A = N * n, list = x => Object.entries(x).sort((a, b) => b[1] - a[1]).map(q => q.join(' ')).join(', '); console.log(`\n${kind}${think > 3 ? ' but slow' : ''} x${n}: never fell ${clean} of ${A}; ${(falls / A).toFixed(1)} falls each in ${DAYS} days (${(f3 / A).toFixed(1)} in the first 3); at the end health ${f0(hp / A)}, hunger ${f0(hu / A)}, mind ${f0(mi / A)}` + (falls ? `\n  by ${list(why)}\n  then ${list(how)}` : ''))
    if (kind == 'careful') { const m = k => F[k] ? (F[k].sort((a, b) => a - b)[F[k].length >> 1] / 60).toFixed(1) + (F[k].length < N ? ` (${F[k].length}/${N})` : '') : '-'; console.log('  minutes: ' + ['axe', 'bench', 'pick', 'spear', 'firepit', 'pot', 'lens', 'crank', 'met folk', 'skill', 'bought', 'soup', 'lid', 'hand_lamp', 'ember_oil', 'ruin', 'boss', 'boss won', 'by ticket', 'wick', 'signal mended', 'signal lit', 'skulk fight'].map(k => k + ' ' + m(k)).join(', ') + `\n  dishes ${f0(cook / N)}; sold for ${f0(sold / N)} tags; boss lost ${lost}; signal lit in ${lit} of ${N}; mind ` + Object.entries(by).map(([k, v]) => k + ' ' + f0(v.reduce((a, b) => a + b) / v.length)).join(', '))
      if (falls / A > (think > 3 ? 1.5 : 1)) bad.push(kind + n + ' falls too often'); if (lit / N < (think > 3 ? .5 : .85)) bad.push(kind + n + ' does not reach the end') }
    else if (falls / A < 2) bad.push(kind + n + ' gets away with it') }
  console.log('\nbad', bad.length, bad.join('; ')); process.exitCode = bad.length ? 1 : 0
}
