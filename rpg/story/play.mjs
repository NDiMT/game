// The reader in small: what story/FORMAT.md means, as code, without pictures. check.mjs lets a player who chooses at random play
// the chapter with it. TECH may read it as the exact meaning of conditions, effects, conversations and scenes.
import fs from 'node:fs'
import path from 'node:path'

export const SKILLS = 'blade shield bow fire frost light shadow craft'.split(' ')
export const OUT = 'graveyard town nave'.split(' ')
export const CLASSES = 'knight ranger mage cleric'.split(' ')

const ATOM = /^(!?)(flag|quest|done|has|skill|level|class|origin|body|like|word|said|place|gold|part)(?::([a-z0-9_.]+))?(?:(>=|<=|=|<|>)(-?\d+))?$/
export function atoms(c) { return c.split('|').flatMap(p => p.split('&')).map(s => atom(s.trim())) }
function atom(s) {
  const m = ATOM.exec(s)
  if (!m) throw new Error(`condition not understood: ${s}`)
  const a = { not: !!m[1], k: m[2], id: m[3], op: m[4], n: m[5] === undefined ? undefined : +m[5] }
  if (!a.id && !['gold', 'level'].includes(a.k)) throw new Error(`condition without a name: ${s}`)
  if (['gold', 'level', 'skill', 'like'].includes(a.k) && !a.op) throw new Error(`condition without a number: ${s}`)
  return a
}
const EFFECT = [
  [/^flag:(-?)([a-z0-9_]+)$/, m => ({ k: 'flag', id: m[2], n: m[1] ? 0 : 1 })],
  [/^quest:([a-z_]+)=(\d+)$/, m => ({ k: 'quest', id: m[1], n: +m[2] })],
  [/^(done|scrap|shop|scene|fight|open|shut|time|word|sound|end):([a-z0-9_]+)$/, m => ({ k: m[1], id: m[2] })],
  [/^go:([a-z0-9_]+\.[a-z0-9_]+)$/, m => ({ k: 'go', id: m[1] })],
  [/^(give|take):([a-z0-9_]+)(?:\*(\d+))?$/, m => ({ k: m[1], id: m[2], n: +(m[3] || 1) })],
  [/^gear:(\d)$/, m => ({ k: 'gear', n: +m[1] })],
  [/^(gold|star):([+-]\d+)$/, m => ({ k: m[1], n: +m[2] })],
  [/^(skill|like):([a-z]+)([+-]\d+)$/, m => ({ k: m[1], id: m[2], n: +m[3] })],
  [/^rest$/, () => ({ k: 'rest' })],
]
export function effect(s) {
  for (const [r, f] of EFFECT) { const m = r.exec(s); if (m) return f(m) }
  throw new Error(`effect not understood: ${s}`)
}

export class Story {
  constructor(dir, no) {
    const get = f => { try { return JSON.parse(fs.readFileSync(path.join(dir, f), 'utf8')) } catch (e) { no(f, e.message); return {} } }
    const byId = l => Object.fromEntries((l || []).map(x => [x.id, x]))
    this.people = get('people.json').people
    this.places = get('places.json').places
    this.quests = get('quests.json').quests
    this.scenes = byId(get('scenes.json').scenes)
    this.scraps = byId(get('scraps.json').scraps)
    const i = get('items.json'); this.items = i.items; this.shops = i.shops
    this.barks = get('barks.json').barks
    this.loading = get('loading.json').lines
    this.words = byId(get('words.json').words)
    this.create = get('create.json')
    this.stars = get('stars.json').constellations
    this.flags = get('flags.json').flags
    this.talks = {}
    for (const f of fs.readdirSync(path.join(dir, 'talk')).sort()) if (f.endsWith('.json'))
      for (const t of get('talk/' + f).talk || []) { if (this.talks[t.id]) no('talk ' + t.id, 'twice'); t.by = byId(t.nodes); this.talks[t.id] = t }
    this.shapes = new Set([...fs.readFileSync(path.join(dir, '../world/shapes.txt'), 'utf8').matchAll(/^= (\w+)/gm)].map(m => m[1]))
  }
  quest(id) { return this.quests.find(q => q.id === id) }
  pack(id) { for (const p of Object.values(this.places)) for (const k of p.packs) if (k.id === id) return k }
  game(seed) { return new Game(this, seed) }
}

class Game {
  constructor(story, seed) {
    this.s = story
    this.r = seed * 2654435761 >>> 0
    this.f = {}; this.q = {}; this.bag = {}; this.likes = {}; this.words = {}; this.said = {}; this.gone = {}
    this.been = {}; this.used = new Set(); this.nodes = new Set(); this.picks = new Set(); this.trouble = new Set()
    this.part = 2; this.gold = this.dice(40); this.skill = Object.fromEntries(SKILLS.map(k => [k, 5 + this.dice(12)]))
    this.cls = CLASSES[this.dice(4)]; this.body = this.dice(2) ? 'man' : 'woman'; this.origin = 'parish'
    this.place = 'graveyard'; this.been.graveyard = 1; this.steps = 0; this.run = 0; this.over = false; this.after = []
  }
  dice(n) { this.r ^= this.r << 13; this.r >>>= 0; this.r ^= this.r >>> 17; this.r ^= this.r << 5; this.r >>>= 0; return this.r % n }

  test(c) { return !c || c.split('|').some(p => p.split('&').every(x => { const a = atom(x.trim()); return this.holds(a) !== a.not })) }
  holds({ k, id, op, n }) {
    const cmp = v => op === '=' ? v === n : op === '>=' ? v >= n : op === '<=' ? v <= n : op === '<' ? v < n : v > n
    switch (k) {
      case 'flag': return !!this.f[id]
      case 'quest': return op ? cmp(this.q[id] || 0) : (this.q[id] || 0) > 0
      case 'done': return this.q[id] === 100
      case 'has': return op ? cmp(this.bag[id] || 0) : (this.bag[id] || 0) > 0
      case 'gold': return cmp(this.gold)
      case 'level': return cmp(1 + (this.q.main || 0))
      case 'skill': return cmp(this.skill[id])
      case 'like': return cmp(this.likes[id] || 0)
      case 'class': return this.cls === id
      case 'origin': return this.origin === id
      case 'body': return this.body === id
      case 'word': return !!this.words[id]
      case 'said': return !!this.said[id]
      case 'place': return !!this.been[id]
      case 'part': return this.part >= +id
    }
  }
  // scenes and shops of a conversation wait until it is over; in a scene they come at once
  do(list) {
    for (const s of list || []) {
      const { k, id, n } = effect(s)
      if (k === 'flag') { if (n) this.f[id] = true; else delete this.f[id] }
      else if (k === 'quest') { this.q[id] = Math.max(this.q[id] || 0, n); this.late() }
      else if (k === 'done') this.q[id] = 100
      else if (k === 'give') this.bag[id] = (this.bag[id] || 0) + n
      else if (k === 'take') { if (!this.bag[id]) this.trouble.add(`takes ${id}, which is not there`); this.bag[id] = Math.max(0, (this.bag[id] || 0) - n) }
      else if (k === 'gold') { this.gold += n; if (this.gold < 0) this.trouble.add('gold below nothing') }
      else if (k === 'like') this.likes[id] = Math.max(-5, Math.min(5, (this.likes[id] || 0) + n))
      else if (k === 'skill') this.skill[id] += n
      else if (k === 'word') this.words[id] = true
      else if (k === 'go') this.goto(id)
      else if (k === 'scene' || k === 'fight') this.after.push([k, id])
      else if (k === 'end') this.over = true
    }
  }
  // a side quest the night has overtaken ends by itself
  late() { for (const q of this.s.quests) if (q.late && this.q[q.id] > 0 && this.q[q.id] < 100 && this.test(q.late)) this.q[q.id] = 100 }
  // nobody stands inside somebody else
  crowd() {
    const by = {}
    for (const [id, w] of Object.entries(this.s.people)) {
      const at = w.spots.find(x => this.test(x.if))?.at
      if (at && by[at]) this.trouble.add(`${by[at]} and ${id} both stand at ${at}`)
      if (at) by[at] = id
    }
  }
  goto(at) {
    if (this.part < 2 && !OUT.includes(at.split('.')[0])) { this.over = true; return }
    this.place = at.split('.')[0]; this.been[this.place] = 1
  }
  settle() {
    while (this.after.length && !this.over) {
      const [k, id] = this.after.shift()
      if (k === 'scene') this.scene(id); else this.beat(this.s.pack(id))
    }
  }
  beat(p) { this.gone[p.id] = true; this.run = 0; this.do(p.then); this.settle() }
  speak(n, where) { this.run += n; if (this.run > 3) this.trouble.add(`${this.run} lines in a row at ${where}`) }

  talk(id) {
    const t = this.s.talks[id]
    let at = t.start, k = 0
    while (at && at !== 'end') {
      if (++k > 300) { this.trouble.add(`talk ${id} never ends`); break }
      const n = t.by[at], name = `${id}.${at}`
      if (n.if && !this.test(n.if)) { at = n.else; continue }
      this.nodes.add(name); this.said[name] = true
      this.speak(n.say?.length || 0, name)
      this.do(n.do)
      if (!n.choices) { at = n.to; continue }
      const all = n.choices.map((c, i) => [c, i]).filter(([c, i]) => (!c.if || this.test(c.if)) && !(c.once && this.used.has(`${name}.${i}`)))
      const last = n.choices.length - 1
      const shown = all.length > 5 ? [...all.filter(([, i]) => i !== last).slice(0, 4), all.at(-1)] : all
      const can = shown.filter(([c]) => !c.need || this.test(c.need))
      if (!can.length) { this.trouble.add(`no choice at ${name}`); break }
      const [c, i] = can[this.dice(can.length)]
      this.used.add(`${name}.${i}`); this.picks.add(`${name}.${i}`)
      this.run = 0
      this.do(c.do); at = c.to
    }
    this.settle()
  }
  scene(id) {
    this.crowd()
    for (const b of this.s.scenes[id].beats) {
      if (this.over) return
      if (b.if && !this.test(b.if)) continue
      if (b.say !== undefined) this.speak(1, `scene ${id}`)
      if (b.hand) this.run = 0
      if (b.do) { this.do(b.do); this.settle() }
      if (b.talk) this.talk(b.talk)
    }
  }
  // everything one could do here and now
  can() {
    this.crowd()
    const p = this.s.places[this.place], l = []
    for (const e of p.exits) if (this.test(e.if)) l.push(['exit ' + e.id, () => { this.do(e.do); this.goto(e.to); this.settle() }])
    for (const [id, w] of Object.entries(this.s.people)) {
      const at = w.spots.find(x => this.test(x.if))?.at
      if (at && at.split('.')[0] === this.place && id !== 'king') l.push(['talk ' + id, () => this.talk(w.talk.find(x => this.test(x.if)).talk)])
    }
    const seen = new Set()
    for (const t of p.things) {
      const key = `${this.place}/${t.id}/${t.use}`
      if (seen.has(t.id) || !this.test(t.if) || this.used.has(key)) continue
      seen.add(t.id)
      l.push(['use ' + t.id, () => {
        if (t.once) this.used.add(key)
        this.do(t.do)
        if (t.talk) this.talk(t.talk)
        if (t.scene) this.scene(t.scene)
        this.settle()
      }])
    }
    for (const c of p.chests) if (this.test(c.if) && !this.used.has('chest ' + c.id)) l.push(['chest ' + c.id, () => { this.used.add('chest ' + c.id); this.do(c.loot) }])
    for (const k of p.packs) if (k.wakes !== 'call' && !this.gone[k.id] && this.test(k.if)) l.push(['fight ' + k.id, () => this.beat(k)])
    return l
  }
  open() { return this.can().map(x => x[0]) }
  // part 1: as far as this version goes (places of OUT only); then the same game goes on in part 2
  play(most, part = 2) {
    this.part = part
    this.scene('beginning')
    while (!this.over && this.steps++ < most) {
      const l = this.can()
      if (!l.length) return
      this.run = 0
      l[this.dice(l.length)][1]()
      this.settle()
      if (this.over && this.part < 2) { if (!this.f.bell_down) this.trouble.add('part 1 ends without the bell'); this.first ??= this.steps; this.over = false; if (this.steps > this.first + 60) this.part = 2 }
    }
  }
}
