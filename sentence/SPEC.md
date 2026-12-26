# SENTENCE — build spec (single source of truth)

A phone-first (390x844, portrait) roguelite. Your deck is a vocabulary. You build sentences out of words; everything
you say is remembered, and at the end of each floor it stands up as IT and says your sentences back, from its side.
Voice of all copy: dry, short, slightly menacing, funny. English. No lore dumps. No emoji.
Look: dithered 2-bit (four tones at any moment, nothing else; no alpha blending, no blur, no gradients, no rounded
corners). Reference: a 1-bit dithered skull poster that says "I KEPT THE DICE READY FOR YOU."

## Files and owners
- src/stage.js            renderer (done; only the lead edits it). Read it before using it.
- src/creatures-skull.js  exemplar creature (done)
- src/creatures-a.js      foes: slime bats boulder imp watcher
- src/creatures-b.js      foes: hound censor clerk parrot, bosses: it1 it2 it3, portraits: orator liar drunk mute
- src/rooms.js            rooms: crypt cistern archive (one per floor), title, well, grave, booth, wordroom
- src/engine.js           pure rules, no DOM (tools/sim.js plays it headless)
- src/audio.js            WebAudio sound + music
- src/index.html, src/style.css, src/ui.js   interface
- build.mjs               inlines everything into ../sentence.html (done)
Plain ES5-ish browser scripts, no bundler, no libraries, each file an IIFE. Never edit a file you do not own.

## 1. Grammar
Slots, in reading order: HOW? VERB [AND VERB2]? WHOM (for) AMOUNT WHEN?  The "for" is not a tile: the interface prints it ("Strike them for seven").
VERB, AMOUNT, WHOM are required. A word is {id (unique per copy), w (token)}.
Kinds: how, verb, and, amt, whom, when.
- verb: STRIKE (damage), SHIELD (armour), BLEED (bleed stacks = ceil(n/2)), MEND (heal), DRAIN (damage, speaker heals half
  of the damage that lands), CURSE (target's next sentence/attack is weakened by n, min 0)
- and: the word AND. Lets a second verb join: "STRIKE AND SHIELD BOTH FIVE" does both verbs with the same amount and target.
- amt, spelled out: ONE TWO THREE FOUR FIVE SIX SEVEN EIGHT NINE; and expressions evaluated from the SPEAKER's side:
  "MY WOUNDS" (missing life / 5, 2..10), "THEIR ARMOUR" (their armour, max 12), "MY BREATH" (words left in hand; for IT: 4)
- whom: ME, THEM, BOTH
- how: TWICE (amount x2), DEEPLY (ignores armour), QUIETLY (never learned by IT), LOUDLY (+3, learned twice),
  SLOWLY (happens at the start of the speaker's next turn, x2)
- when: IF HURT (speaker at or under half life), IF ARMOURED (speaker has armour), IF BLEEDING (the other is bleeding),
  IF SECOND (second thing said this turn). True = x2. All read from the speaker's side.
Alliteration (the reason letters matter): every word has an initial letter; IF-words use the letter after IF, expressions use
their second word (WOUNDS, ARMOUR, BREATH); AND does not count. Each letter that starts k>=2 words in the sentence adds +k.
"STRIKE THEM SIX" = 6+2. "BLEED BOTH ... IF BLEEDING" = +3. "TWICE STRIKE THEM TWO" T,T,T = (2+3)x2.
amount = (base + LOUDLY 3 + alliteration + marks) * TWICE * condition * SLOWLY, minus curse. Order matters only as written.
When IT says a sentence it is evaluated by exactly the same function with speaker and target swapped.

## 2. Turn
Hand of 7 words, 2 sentences per turn. Unsaid words stay in hand. After each sentence the hand refills to hand size.
Hand always contains at least one usable STRIKE, DRAIN or BLEED, one amt, one THEM or BOTH (silently swap a spare otherwise; never swap a word already placed
in a slot; no infinite loop). SWALLOW: once per turn discard the placed words, or with nothing placed the whole hand, and draw as many. Saying is always optional.
Armour of a side drops to 0 at the start of that side's own turn. Bleed: at the start of a side's turn it loses life equal
to its bleed, then bleed falls by 1. Foes telegraph their exact next action. IT telegraphs its next two sentences WITH results.

## 3. Characters (chosen at start; each rewrites one rule)
orator THE ORATOR: "Says it plainly." alliteration adds +1 more per matching word. 70 life.
liar   THE LIAR: conditions double when they are FALSE (for the player only; IT is honest). 60 life.
drunk  THE DRUNK: hand of 9; each turn one random word in hand slurs into another of the same kind. 62 life.
mute   THE MUTE: one sentence per turn, everything x2, IT learns each at the printed value like anyone else's. 78 life.
Each has its own ~26-word starting vocabulary with at least one how and one when. The lead words must teach alliteration early.

## 4. Marks (relics = punctuation). Max 6 carried. Shown as a big glyph.
"!" first sentence each turn +2 · "?" rewards offer one more word · "," hand size +1 · "…" if you say only one sentence,
the next turn's first is x2 · "( )" the first sentence of every fight is not learned · "&" every deck gains one AND, and AND
sentences get +2 · "*" the first time you would die, stay at 1 life; then the mark burns · ";" armour halves instead of dropping
to 0 · "“ ”" repeating the verb you said last gets +3 · "#" number words count one higher

## 5. Foes. 3 floors x 3 regular foes; each has one word-based trick, clearly told in one line on screen
Floor 1 crypt: slime (STICKY: glues one word in your hand each turn; it cannot be placed this turn) · bats (hit twice) ·
 imp (POCKETS: each time it hits you it steals a word from your hand; you get them all back when it dies)
Floor 2 cistern: boulder (alternates big armour and big hit; SHRUGS amounts under 4 after modifiers) · watcher (HAS READ YOU:
 the same verb twice in a turn does half the second time) · hound (gets +2 hit for each sentence aimed at ME)
Floor 3 archive: censor (BLACKS OUT one kind (how/when/and or one initial letter) each turn, announced a turn ahead) ·
 clerk (CHARGES you 1 life per word past the third in a sentence) · parrot (its next hit equals your last sentence's amount, capped)
Hard fights: same foes, +35% life, +20% damage, reward a mark as well as a word.
IT (it1,it2,it3): deck = sentences learned this floor (dedupe nothing; if under 6, pad with plain ones). Says 2 per turn.
Name from most used verb: THE STRIKER, THE WALL, THE BLEEDER, THE MENDER, THE DRAIN, THE CURSE. Life scales with floor and
only mildly with the number learned, so talking less is not simply better. Floor-3 IT also remembers the best sentence of each earlier floor.
IT must never stall: if its sentences heal/shield it forever, fatigue: from its 6th turn on it takes 3,6,9… "hoarse" damage.

## 6. Map
Per floor 6 rows, widths [2,3,3,3,2,1]; last is IT, second last always contains a well. Rooms: fight, hard, word (pick 1 of 4,
or skip), well (choose: heal 35% OR remove nothing and max life +4), grave (bury up to 2 words), booth (CONFESSION: unsay up to 4
learned sentences of your choice). Row 1 fights only. Edges never cross. At least 3 fights on every path; hard never in rows 1-2.
After a fight: +word reward (1 of 3, skip allowed). Between floors: heal 60% of missing life, learned list resets.

## 7. engine.js API (UMD: window.Engine / module.exports)
Engine.WORDS[token] = {w, kind, letter, text(short rule, <=48 chars), rarity 1..3}
Engine.CHARS[id] = {id,name,line,rule,life,words:[tokens]}, Engine.MARKS[id]={id,glyph,name,text}, Engine.FOES[id]={id,name,trick,floor,...}
Engine.newRun({char, seed}) -> state (plain JSON-serialisable object; seeded RNG lives inside it)
Engine.act(state, action) -> events[]   (mutates state; illegal action returns [] and changes nothing)
Engine.canAct(state, action) -> bool
Actions: {t:"enter",node:i} {t:"say",ids:[...]} {t:"swallow",ids:[...]} {t:"end"} {t:"take",i} {t:"takeMark",i} {t:"skip"}
 {t:"bury",id} {t:"unsay",i} {t:"heal"} {t:"grow"} {t:"leave"}
 {t:"skipWord"} (reward: refuses the words, keeps the marks)
Engine.preview(state, ids) -> null | {ok, why, order:[ids in reading order], amount, base, letters:[{l,k}], mults:[labels],
  text:"It hurts them 8.", effects:{foe:{dmg,arm,bleed,heal,curse}, me:{...}}, back:{text:"...", effects}, learned:0|1|2}
  Works for partial sentences too: ok:false with why = "Needs a number." etc. Must equal exactly what "say" then does.
 Also: when, met (the IF word and whether it doubles now), loud, markAdds:[{id,n}], bleedHalf, gift. All tuned numbers live in Engine.TUNE.
Engine.intent(state) -> foe: {kind:"hit"|"block"|"special", label:"HITS FOR 7", n, times} ; IT: {kind:"say", says:[{words:[tokens],text,effects},..], due:[{words,effects}] (its slow sentences that land first)}
state: {v:2, seed, rng, char, phase:"map"|"fight"|"reward"|"well"|"grave"|"booth"|"won"|"lost", floor:0..2, map:{rows:[[{type,links:[..],done,foe}]],row,col},
 me:{hp,max,arm,bleed,curse}, foe:null|{id,name,hp,max,arm,bleed,curse,isIt,trick,hard,...}, vocab:[{id,w}], hand:[{id,w,stuck?,struck?}], draw:[], disc:[],
 says, swallows, said:[{words:[tokens]}] , marks:[ids], reward:{words:[tokens],marks:[ids],from}, stats:{turns,said,best:{text,amount},rooms}}
Events (UI animates them in order): {e:"turn",who} {e:"say",who:"me"|"foe",words:[tokens],text,amount} {e:"dmg",to,n,blocked,src} {e:"arm",to,n}
 {e:"bleed",to,n} {e:"heal",to,n} {e:"curse",to,n} {e:"learn",n} {e:"trick",text} {e:"steal",id,w} {e:"slur",id,from,to} {e:"stuck",id} {e:"draw",ids}
 {e:"attack"} {e:"die",who} {e:"phase",phase} {e:"mark",id} {e:"slow",text} {e:"hoarse",n}

## 8. Stage use
s=Stage.create(canvas,{pixel:2}); s.set(room,creature,{grow}); s.hit(k) s.attack() s.speak(ms) s.die() s.shake() s.palette([4 hex]).
Stage.portrait(id,w,h,{palette,frame,grow,time}) -> Promise<canvas>. Everything must still be playable if WebGL is missing (s.ok false).
Creature: GLSL `vec2 creature(vec3 p)` (+ helper functions, names prefixed with the creature id) returning (distance, material).
 Box: x -1.15..1.15, y 0..2.4 (feet at y=0), z -.9..1; camera looks from +z (0,1.75,6.6). Bounding sphere centre (0,1.15,0) r 1.9: nothing outside it.
 Use uTime idle motion, uSpeak (mouth), uGrow 0..1, uAtk 0..1. Keep it a true-ish SDF (no holes, no overshoot). Under ~60 primitive evals.
Room: GLSL `vec2 room(vec3 p)`, `float roomLight(vec3 p,vec3 n)`, `float air(vec2 uv,vec3 p)`; ground y=0 around the origin, keep |x|<1.6,z>-2 clear.
Palettes (tone0..3), one per floor, UI follows with CSS vars --c0..--c3:
 crypt #0b0a10 #2b2838 #8d8699 #ece5d5 · cistern #06110f #143a38 #5fa08f #e2f3df · archive #120708 #47181c #c0604a #f6dfc0
