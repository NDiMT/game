// node story/check.mjs [runs=400] [show=nodes]   Reads every file of story/, says what does not hold together, then plays
// the chapter by itself many times (story/play.mjs) and says what nobody ever saw. Ends with "N bad"; 0 is the only good number.
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { Story, atoms, effect, SKILLS, CLASSES } from './play.mjs'

const here = path.dirname(fileURLToPath(import.meta.url))
const opt = Object.fromEntries(process.argv.slice(2).map(a => a.split('=')))
const bad = []
const no = (where, what) => bad.push(`${where}: ${what}`)
const S = new Story(here, no)
// flasks and stuff of the bag belong to SYSTEMS
const things = JSON.parse(fs.readFileSync(path.join(here, '../rules/things.json'), 'utf8')).things
const item = id => S.items[id] || things[id]

const LINE = 90, CHOICE = 60, BARK = 60, RUN = 3
const MOODS = 'calm warm sad afraid angry wry stern tired'.split(' ')
const ACTS = 'nod shake point shrug write listen give wipe laugh kneel turn count'.split(' ')
const WHEN = 'greet pass bye shop bought sold poor fight hurt won word see idle'.split(' ')
const KINDS = 'slime slimelet bats imp hound watcher boulder clerk hollow it grave'.split(' ')
const HOW = 'tap hold drag look walk'.split(' ')
const ORIGINS = S.create.screens.find(s => s.id === 'origin').options.map(o => o.id)
const words = '{name} {he} {him} {his} {He} {His} {man} {goods}'.split(' ')

// ------------------------------------------------------------------ texts
function text(where, s, most = LINE) {
  if (typeof s !== 'string' || !s.trim()) return no(where, 'empty text')
  const long = s.replace(/\{name\}/g, 'Wilhelmina12').replace(/\{(\w+)\}/g, 'xxx')
  if (long.length > most) no(where, `${long.length} > ${most} characters: ${s}`)
  if (/[^\x20-\x7e]/.test(s)) no(where, `not plain ASCII: ${s}`)
  if (s.includes('"')) no(where, `double quote: ${s}`)
  if (/ {2}|^ | $/.test(s)) no(where, `stray space: ${s}`)
  for (const w of s.match(/\{[^}]*\}/g) || []) if (!words.includes(w)) no(where, `unknown word ${w}`)
}

// ------------------------------------------------------------------ conditions and effects
const read = new Set(), set = new Set(), given = new Set(), asked = new Set(), likes = { read: new Set(), set: new Set() }
const usedTalk = new Set(), usedScene = new Set(), usedScrap = new Set(), usedFight = new Set(), moved = new Set(), ended = new Set()
const opens = new Set()
for (const p of Object.values(S.places)) { for (const e of p.exits) opens.add(e.id); for (const t of p.things) opens.add(t.id); for (const k of Object.keys(p.spots)) opens.add(k) }

function cond(where, c) {
  if (c === undefined || c === '') return
  let list
  try { list = atoms(c) } catch (e) { return no(where, e.message) }
  for (const a of list) {
    const { k, id, op, n } = a
    if (k === 'flag') { read.add(id); if (!S.flags[id]) no(where, `flag ${id} is not in flags.json`) }
    else if (k === 'quest') { const q = S.quest(id); if (!q) no(where, `no quest ${id}`); else if (op && n > 0 && n < 100 && !q.stages.some(s => s.n === n)) no(where, `quest ${id} has no stage ${n}`) }
    else if (k === 'done') { if (!S.quest(id)) no(where, `no quest ${id}`) }
    else if (k === 'has') { asked.add(id); if (!item(id)) no(where, `no item ${id}`) }
    else if (k === 'skill') { if (!SKILLS.includes(id)) no(where, `no skill ${id}`) }
    else if (k === 'class') { if (!CLASSES.includes(id)) no(where, `no class ${id}`) }
    else if (k === 'origin') { if (!ORIGINS.includes(id)) no(where, `no origin ${id}`) }
    else if (k === 'like') { likes.read.add(id); if (!S.people[id]) no(where, `no person ${id}`) }
    else if (k === 'word') { if (!S.words[id]) no(where, `no word ${id}`) }
    else if (k === 'said') { const [t, n2] = id.split('.'); if (!S.talks[t]?.by[n2]) no(where, `no node ${id}`) }
    else if (k === 'place') { if (!S.places[id]) no(where, `no place ${id}`) }
    else if (!['gold', 'level', 'body', 'part'].includes(k)) no(where, `unknown word ${k}`)
  }
}
function fx(where, list) {
  if (list === undefined) return
  if (!Array.isArray(list)) return no(where, 'effects must be a list')
  for (const s of list) {
    let e
    try { e = effect(s) } catch (x) { no(where, x.message); continue }
    const { k, id, n } = e
    if (k === 'flag') { set.add(id); if (!S.flags[id]) no(where, `flag ${id} is not in flags.json`) }
    else if (k === 'quest') { const q = S.quest(id); moved.add(id + '=' + n); if (!q) no(where, `no quest ${id}`); else if (!q.stages.some(x => x.n === n)) no(where, `quest ${id} has no stage ${n}`) }
    else if (k === 'done') { ended.add(id); if (!S.quest(id)) no(where, `no quest ${id}`) }
    else if (k === 'give' || k === 'take') { if (k === 'give') given.add(id); if (!item(id)) no(where, `no item ${id}`) }
    else if (k === 'like') { likes.set.add(id); if (!S.people[id]) no(where, `no person ${id}`) }
    else if (k === 'skill') { if (!SKILLS.includes(id)) no(where, `no skill ${id}`) }
    else if (k === 'word') { if (!S.words[id]) no(where, `no word ${id}`) }
    else if (k === 'scrap') { usedScrap.add(id); if (!S.scraps[id]) no(where, `no scrap ${id}`) }
    else if (k === 'shop') { if (!S.shops[id]) no(where, `no shop ${id}`) }
    else if (k === 'scene') { usedScene.add(id); if (!S.scenes[id]) no(where, `no scene ${id}`) }
    else if (k === 'fight') { usedFight.add(id); if (!S.pack(id)) no(where, `no pack ${id}`) }
    else if (k === 'go') spot(where, id)
    else if (k === 'open' || k === 'shut') { if (!opens.has(id)) no(where, `nothing called ${id} to ${k}`) }
    else if (k === 'time') { if (!['dusk', 'night', 'late', 'dawn'].includes(id)) no(where, `no time ${id}`) }
    else if (k === 'sound') { if (!'bell knock heart crash choir'.split(' ').includes(id)) no(where, `no sound ${id}`) }
    else if (k === 'gear') { if (!(n >= 0 && n <= 4)) no(where, `gear ${n}`) }
    else if (k === 'end') { if (id !== 'chapter' && id !== 'part') no(where, `end ${id}`) }
  }
}
function spot(where, at) {
  const [p, s] = String(at).split('.')
  if (!S.places[p]) return no(where, `no place ${p}`)
  if (!(s in S.places[p].spots) && !S.places[p].exits.some(e => e.id === s)) no(where, `no spot ${at}`)
}
const talkRef = (where, id) => { usedTalk.add(id); if (!S.talks[id]) no(where, `no conversation ${id}`) }
const sceneRef = (where, id) => { usedScene.add(id); if (!S.scenes[id]) no(where, `no scene ${id}`) }
const scrapRef = (where, id) => { usedScrap.add(id); if (!S.scraps[id]) no(where, `no scrap ${id}`) }
const keys = (where, o, ok) => { for (const k of Object.keys(o)) if (!ok.split(' ').includes(k)) no(where, `unknown key ${k}`) }

// ------------------------------------------------------------------ conversations
let nodes = 0, lines = 0, choices = 0
for (const t of Object.values(S.talks)) {
  const w = `talk ${t.id}`
  if (t.who !== 'none' && !S.people[t.who]) no(w, `no person ${t.who}`)
  if (!t.by[t.start]) { no(w, `no start ${t.start}`); continue }
  if (Object.keys(t.by).length !== t.nodes.length) no(w, 'two nodes with one id')
  const seen = new Set(), todo = [t.start]
  while (todo.length) {
    const id = todo.pop()
    if (id === 'end' || seen.has(id)) continue
    seen.add(id)
    const n = t.by[id]
    if (!n) { no(w, `link to ${id}, which does not exist`); continue }
    for (const x of [n.to, n.else, ...(n.choices || []).map(c => c.to)]) if (x) todo.push(x)
  }
  for (const n of t.nodes) {
    const at = `${w}.${n.id}`
    nodes++
    keys(at, n, 'id who mood act look if else say do to choices')
    if (!seen.has(n.id)) no(at, 'unreachable')
    if (n.who && n.who !== 'none' && !S.people[n.who]) no(at, `no person ${n.who}`)
    if (n.mood && !MOODS.includes(n.mood)) no(at, `mood ${n.mood}`)
    if (n.look && !/^-?\d+,-?\d+$/.test(n.look) && !Object.values(S.places).some(p => n.look.split('^')[0] in p.spots)) no(at, `look ${n.look}`)
    if (n.act && !ACTS.includes(n.act)) no(at, `act ${n.act}`)
    if (!!n.if !== !!n.else) no(at, 'if and else belong together')
    if (n.say) { if (n.say.length > RUN) no(at, `${n.say.length} lines`); for (const s of n.say) { lines++; text(at, s) } }
    if (!n.say && !n.choices && !n.to) no(at, 'nothing said and nowhere to go')
    if (n.to && n.choices) no(at, 'both to and choices')
    cond(at, n.if); fx(at, n.do)
    if (n.choices) {
      if (n.choices.length < 2) no(at, 'one choice is none')
      if (!n.choices.some(c => !c.if && !c.need && !c.once)) no(at, 'no choice that always works')
      const last = n.choices.at(-1)
      if (n.choices.length > 5 && (last.if || last.need || last.once)) no(at, 'more than five choices: the last must always work')
      for (const c of n.choices) { choices++; keys(at, c, 'say to if need hint do once'); if (c.hint) text(at, c.hint, 40); if (c.need && c.need.includes('flag:') && !c.hint) no(at, `need a flag, but no hint says what is missing: ${c.say}`); text(at, c.say, CHOICE); if (!c.to) no(at, `choice without to: ${c.say}`); cond(at, c.if); cond(at, c.need); fx(at, c.do) }
    }
  }
  // never more than three lines from one choice to the next
  const run = (id, k, way) => {
    if (id === 'end' || !t.by[id]) return
    if (way.includes(id)) return no(`${w}.${id}`, 'goes round without a choice')
    const n = t.by[id], sum = k + (n.say?.length || 0)
    if (sum > RUN) no(`${w}.${id}`, `${sum} lines in a row (${[...way, id].join(' > ')})`)
    if (n.else) run(n.else, k, [...way, id])
    if (n.to) run(n.to, sum, [...way, id])
  }
  run(t.start, 0, [])
  for (const n of t.nodes) for (const c of n.choices || []) run(c.to, 0, [])
}

// ------------------------------------------------------------------ people
for (const [id, p] of Object.entries(S.people)) {
  const w = `person ${id}`
  keys(w, p, 'name age body tall build look voice home spots talk role')
  for (const k of ['name', 'body', 'look', 'voice', 'home', 'spots', 'talk']) if (p[k] === undefined) no(w, `no ${k}`)
  spot(w, p.home)
  for (const s of p.spots) { cond(w, s.if); if (s.at) spot(w, s.at) }
  for (const t of p.talk) { cond(w, t.if); talkRef(w, t.talk) }
  if (p.talk.at(-1).if) no(w, 'the last talk must have no condition')
  if (p.spots.at(-1).if) no(w, 'the last spot must have no condition')
}

// ------------------------------------------------------------------ quests
for (const q of S.quests) {
  const w = `quest ${q.id}`
  text(w, q.name)
  q.stages.forEach((s, i) => {
    const at = `${w} ${s.n}`
    if (s.n !== i + 1) no(at, 'stages count 1, 2, 3')
    text(at, s.name)
    if (!s.journal?.length || s.journal.length > RUN) no(at, 'journal needs 1 to 3 lines')
    for (const j of s.journal || []) text(at, j)
    if (!s.goals?.length) no(at, 'no goals')
    for (const g of s.goals || []) { text(at, g.say, CHOICE); if (g.at) spot(at, g.at); cond(at, g.if); cond(at, g.done); if (!g.done) no(at, `goal without done: ${g.say}`) }
  })
  cond(w, q.late); if (q.late && q.kind === 'main') no(w, 'a main quest is never too late')
  for (const e of q.ends) { cond(w, e.if); text(w, e.journal) }
  if (!q.ends.length || q.ends.at(-1).if) no(w, 'the last ending must have no condition')
}

// ------------------------------------------------------------------ places
for (const [id, p] of Object.entries(S.places)) {
  const w = `place ${id}`
  text(w, p.name)
  if (p.shape && !S.shapes.has(p.shape)) no(w, `no shape ${p.shape} in world/shapes.txt`)
  for (const e of p.exits) { spot(`${w} exit ${e.id}`, e.to); text(w, e.say, CHOICE); cond(w, e.if); fx(w, e.do); keys(`${w} exit ${e.id}`, e, 'id to say shut if do'); if (e.if && !e.shut) no(w, `exit ${e.id} can be shut but does not say why`); if (e.shut) text(w, e.shut) }
  for (const t of p.things) {
    const at = `${w} thing ${t.id}`
    keys(at, t, 'id at see use r if talk scrap scene do once')
    if (!(t.at in p.spots)) no(at, `no spot ${t.at}`)
    if (!t.r) { text(at, t.see, 30); text(at, t.use, 10) } cond(at, t.if); fx(at, t.do)
    if (!t.talk && !t.scrap && !t.scene && !t.do) no(at, 'does nothing')
    if (t.talk) talkRef(at, t.talk); if (t.scrap) scrapRef(at, t.scrap); if (t.scene) sceneRef(at, t.scene)
  }
  for (const c of p.chests) { if (!(c.at in p.spots)) no(w, `chest ${c.id}: no spot ${c.at}`); fx(`${w} chest ${c.id}`, c.loot); cond(w, c.if) }
  for (const k of p.packs) {
    const at = `${w} pack ${k.id}`
    if (!(k.at in p.spots)) no(at, `no spot ${k.at}`)
    for (const m of Object.keys(k.who)) if (!KINDS.includes(m)) no(at, `no monster ${m}`)
    if (!['sight', 'noise', 'call'].includes(k.wakes)) no(at, `wakes ${k.wakes}`)
    cond(at, k.if); fx(at, k.then)
  }
}

// ------------------------------------------------------------------ scenes
usedScene.add('beginning')
for (const s of Object.values(S.scenes)) {
  const w = `scene ${s.id}`
  if (!S.places[s.place]) no(w, `no place ${s.place}`)
  s.beats.forEach((b, i) => {
    const at = `${w} beat ${i + 1}`
    keys(at, b, 'if who say see hand word how times talk do wait')
    if (['say', 'see', 'hand', 'talk', 'do', 'wait'].filter(k => k in b).length !== 1) no(at, 'a beat is one thing')
    cond(at, b.if); fx(at, b.do)
    if (b.say !== undefined) { lines++; text(at, b.say); if (b.who !== 'none' && !S.people[b.who]) no(at, `no person ${b.who}`) }
    if (b.hand) { text(at, b.word, 18); if (!HOW.includes(b.how)) no(at, `how ${b.how}`) }
    if (b.talk) talkRef(at, b.talk)
  })
}

// ------------------------------------------------------------------ the rest
for (const [id, r] of Object.entries(S.scraps)) { text(`scrap ${id}`, r.name); if (r.text.length > 4) no(`scrap ${id}`, 'more than 4 lines'); for (const s of r.text) { lines++; text(`scrap ${id}`, s) } }
for (const [id, i] of Object.entries(S.items)) { text(`item ${id}`, i.name, 32); text(`item ${id}`, i.text) }
for (const [id, s] of Object.entries(S.shops)) { if (!S.people[id]) no(`shop ${id}`, 'nobody'); cond(`shop ${id}`, s.cheaper); for (const x of s.sells) if (!x.startsWith('gear:') && !item(x)) no(`shop ${id}`, `no item ${x}`); else given.add(x) }
for (const b of S.barks) { const w = `bark ${b.who} ${b.when}`; if (!S.people[b.who] && !KINDS.includes(b.who) && b.who !== 'you') no(w, 'nobody'); if (!WHEN.includes(b.when)) no(w, 'unknown when'); text(w, b.say, BARK); cond(w, b.if); lines++ }
for (const s of S.loading) text('loading', s)
const con = S.stars.map(c => c.id)
if (con.join() !== SKILLS.join()) no('stars', `constellations must be ${SKILLS.join(' ')}`)
const called = new Set()
for (const c of S.stars) { if (c.stars.length !== 9) no(`stars ${c.id}`, `${c.stars.length} stars`); text(`stars ${c.id}`, c.name, 30); for (const s of c.stars) { text(`star ${s.name}`, s.name, 30); text(`star ${s.name}`, s.line); lines++; if (called.has(s.name)) no(`star ${s.name}`, 'twice'); called.add(s.name) } }
for (const s of S.create.screens) { const w = `create ${s.id}`; text(w, s.title, 34); text(w, s.odo); for (const e of s.echo || []) text(w, e); for (const o of s.options) { text(w, o.say, 34); text(w, o.echo); if (o.text) text(w, o.text); if (o.gift) text(w, o.gift); for (const k of o.skills || []) if (!SKILLS.includes(k)) no(w, `no skill ${k}`) } }
if (S.create.screens.find(s => s.id === 'class').options.map(o => o.id).join() !== CLASSES.join()) no('create class', `must be ${CLASSES.join(' ')}`)

// ------------------------------------------------------------------ nothing hangs in the air
for (const [id, f] of Object.entries(S.flags)) {
  if (!set.has(id) && !S.flags[id].world) no(`flag ${id}`, 'never set')
  if (!read.has(id) && !f.kept) no(`flag ${id}`, 'never read (or say who keeps it)')
}
for (const id of Object.keys(S.talks)) if (!usedTalk.has(id)) no(`talk ${id}`, 'nobody opens it')
for (const id of Object.keys(S.scenes)) if (!usedScene.has(id)) no(`scene ${id}`, 'nobody plays it')
for (const id of Object.keys(S.scraps)) if (!usedScrap.has(id)) no(`scrap ${id}`, 'lies nowhere')
for (const id of Object.keys(S.items)) if (!given.has(id)) no(`item ${id}`, 'nobody gives it')
for (const id of asked) if (S.items[id] && !given.has(id)) no(`item ${id}`, 'asked for, never given')
for (const p of Object.values(S.places)) for (const k of p.packs) if (k.wakes === 'call' && !usedFight.has(k.id)) no(`pack ${k.id}`, 'nobody calls it')
for (const id of likes.read) if (!likes.set.has(id)) no(`like ${id}`, 'read, never changed')
for (const id of likes.set) if (!likes.read.has(id)) no(`like ${id}`, 'changed, never read')
for (const q of S.quests) { for (const s of q.stages) if (!moved.has(`${q.id}=${s.n}`)) no(`quest ${q.id}`, `stage ${s.n} never begins`); if (!ended.has(q.id)) no(`quest ${q.id}`, 'never ends') }

// ------------------------------------------------------------------ play it
const still = bad.length
let told = ''
if (!still) {
  const N = +(opt.runs || 400), sum = { nodes: new Set(), picks: new Set(), ends: {}, steps: 0, lost: 0 }
  for (let i = 1; i <= N; i++) {
    const g = S.game(i)
    g.play(6000, i % 3 ? 2 : 1)
    if (i % 3 === 0 && !g.first) no(`run ${i}`, `part 1 stands still at main ${g.q.main} in ${g.place}`)
    sum.steps += g.steps
    for (const n of g.nodes) sum.nodes.add(n)
    for (const p of g.picks) sum.picks.add(p)
    for (const p of g.trouble) no(`run ${i}`, p)
    if (!g.over) { sum.lost++; if (sum.lost < 4) no(`run ${i}`, `stuck at main ${g.q.main}, book ${g.q.book}, in ${g.place}: ${g.open().join('; ')}`) }
    for (const q of S.quests) if (g.q[q.id] === 100) { const k = q.id + '/' + (q.ends.findIndex(e => g.test(e.if)) + 1); sum.ends[k] = (sum.ends[k] || 0) + 1 }
  }
  if (sum.lost > 3) no('play', `${sum.lost} of ${N} runs never came to the end`)
  for (const t of Object.values(S.talks)) for (const n of t.nodes) {
    if (!sum.nodes.has(`${t.id}.${n.id}`)) no(`talk ${t.id}.${n.id}`, `never reached in ${N} runs`)
    else (n.choices || []).forEach((c, k) => { if (!sum.picks.has(`${t.id}.${n.id}.${k}`)) no(`talk ${t.id}.${n.id}`, `never possible: ${c.say}`) })
  }
  for (const q of S.quests) q.ends.forEach((e, k) => { if (!sum.ends[`${q.id}/${k + 1}`]) no(`quest ${q.id}`, `ending ${k + 1} never came`) })
  told = `, ${N} runs played to the end in ${Math.round(sum.steps / N)} steps each`
  if (opt.show) console.log(sum.ends)
} else told = ', not played because of the above'

for (const b of [...new Set(bad)]) console.log('  ' + b)
console.log(`${Object.keys(S.talks).length} conversations, ${nodes} nodes, ${choices} choices, ${lines} spoken or readable lines, ${Object.keys(S.flags).length} flags, ${S.quests.length} quests, ${called.size} stars${told}`)
console.log(`${new Set(bad).size} bad`)
process.exit(bad.length ? 1 : 0)
