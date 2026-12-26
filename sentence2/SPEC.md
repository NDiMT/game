# SENTENCE, second core: build spec (single source of truth)

A phone-first (390x844, portrait, one thumb) roguelite. You make real sentences out of words. Whatever you say comes true; whatever you
name comes to stand in the room; and IT heard you. DESIGN.md holds the seven promises, this file holds everything an interface needs.
Voice of all copy: dry, short, slightly menacing, funny. English. No lore dumps. No emoji.
Look: dithered 2-bit (four tones at any moment, nothing else; no alpha blending, no blur, no gradients, no rounded corners).
Reference: a 1-bit dithered skull poster that says "I KEPT THE DICE READY FOR YOU."

## Files and owners
- src/stage.js            renderer (done; only the lead edits it). Read it before using it.
- src/creatures-skull.js  exemplar creature (done)
- src/creatures-a.js      foes: slime bats boulder imp watcher
- src/creatures-b.js      foes: hound censor clerk parrot, bosses: it1 it2 it3, portraits: orator liar drunk mute
- src/rooms.js            rooms: crypt cistern archive (one per floor), title, well, grave, booth, wordroom
- src/things.js           the 36 nouns, tile icons and glyphs (artist; baked by tools/things, its header is its manual)
- src/engine.js           pure rules, no DOM
- src/audio.js            WebAudio sound + music
- src/index.html, src/style.css, src/ui.js   interface
- tools/play.js           the game in a terminal, showing only what the phone would show: the quickest way to learn it
- tools/test-engine.js    node tools/test-engine.js [runs] [processes]
- tools/sim.js            node tools/sim.js [runs] careful,casual,greedy,random [speakers] [floors] · node tools/sim.js [runs] shapes [speakers]
                          SIM_TUNE='{"life":{"mute":30}}' in front of it tries other numbers without touching the engine
- build.mjs               inlines everything into ../sentence2.html (done)
Plain ES5-ish browser scripts, no bundler, no libraries, each file an IIFE. Never edit a file you do not own.

## 1. A sentence
WHO + VERB + WHOM, and then, if you like, one joint that opens a second thought.
- WHO and WHOM are a noun tile from the hand, a thing that stands in the room, ME, or the foe. ME and the foe are always there: they are
  not tiles, you tap the figures. The mute has no ME.
- An adjective goes in front of any noun (or in front of the foe: you call it paper, so it is). The boss keeps its name: "MY SHADOW BURIES THE BURNING IT".
- AND: "THE RIVER DROWNS THE SLIME AND KISSES ME" (same doer: tap a verb), "... AND THE KNIFE CUTS IT" (another doer: tap a noun, then a
  verb), "THE RIVER DROWNS THE CANDLE AND THE MOTH" (stop after the noun: two victims), "THE DOG AND THE WOLF EAT IT" (AND before the verb).
- WHENEVER + a chip: not now; the doer keeps the sentence over its head and does it each time that happens, 3 times (the mute's: for good), as long as it
  stands here. If it is eaten, struck out or stolen by just what it was waiting for, it does it first and goes then ("One last thing. THE DOG EATS THE IMP WHENEVER IT STEALS.").
- BECAUSE + a chip: something the foe really did to you in this fight. Twice as hard. Each reason is good once.
Small words (THE, MY, ITS, FROM, HIMSELF ...) print themselves, verbs and pronouns bend by themselves (I BURN, THE BATS BURN, IT, THEM, HER).
Never print an error. A tile that does not fit is unlit; that is all. Dead ends in meaning are unlit too: a doer that cannot do the verb may still be sent at the
foe (one dud, one joke; the verb is flagged fizzle) but at nobody else, and gets no BECAUSE and no WHENEVER; a thing of mine that the verb cannot touch, a kiss that would
leave nothing and a WHENEVER aimed at a bystander are never lit.
In a fight against IT every word IT in a sentence is the boss, never a thing: give that word its own type style there. In captions the boss is IT, a thing is "it".

## 2. A turn
You say one sentence. It happens. The foe says one. It happens. New words come.
- Hand 7 words (the drunk 8, COMMA +1, TONGUE standing +1). Words you did not use stay. Used words go to the discard; a noun stays with its thing
  and comes back into the deck when the thing is gone.
- Room: your things have 4 places; when a fifth comes, the oldest leaves ("No room."). A foe holds at most 3 things. IT keeps 2 of its own, but
  a sentence of yours with four nouns brings four: draw room for 4 on your side and 4 on the other (more than 3 there is rare).
- hush: say nothing, throw the hand away, draw a new one. The foe still acts. swallow: once a turn, throw away chosen words and draw as many; costs no turn.
- Fire: 1 life a turn for two turns. From its 6th turn on the foe hits 1 harder every turn ("is losing patience").
- Nobody can be stopped (coffin, rope, toad, stolen word) two turns running: foe.wary is true on the turn after.
- "Next blow −2" (a kiss) and "−1" (a cough) count for the next blow it says at my side, whoever carries it: its own hands, its knife, its river.
- What was destroyed in a round cannot be used in that round: "IT reaches for the knife. No knife."
- LOVES between two others: the lover steps in front of the next blow meant for the loved one (MOTHER twice), and slaps a thief's hand away.
- After a won fight you heal 2, 4, 3 (by floor). The room empties, except the one thing that came home with you (s.mine): it already stands there when the next fight starts.
There are 3 hints for the first minute, E.HINTS, one per line: "Name something. It comes." "What it is decides what it can do." "IT hears every word."
The first hand of a run is dealt, not drawn: 7 plain words (8 for the drunk), no joints except the liar's BECAUSE. The first room holds nothing but a creature.
Every speaker has 8 or 9 openings (E.CHARS[c].open). The first of them is the guided hand: it is dealt only when newRun gets first:true, which the interface passes for the very first
run on this phone. Every other run gets one of the others by chance; an opening may bring a guest (KING, WITCH, BREAD ...) in place of one of the speaker's own words.

## 3. Speakers
| id | name | line | rule | life |
|---|---|---|---|---|
| orator | THE ORATOR | Never uses one breath for one thing. | Sentences with AND, BECAUSE or WHENEVER hit 1 harder. | 21 |
| liar | THE LIAR | Every word of it is true. | May give reasons that never happened. | 18 |
| drunk | THE DRUNK | Meant to say something else. | Holds 8 words. Each turn one noun slurs. | 23 |
| mute | THE MUTE | ... | Cannot say I or ME. IT hears half. WHENEVER never ends. | 28 |

## 4. Marks (punctuation, at most 6 carried, shown as a big glyph)
| id | glyph | name | text |
|---|---|---|---|
| bang | ! | EXCLAMATION | The first harm you say in a fight hits twice. |
| query | ? | QUESTION | Every offer of words has one more word. |
| comma | , | COMMA | Hold one more word. |
| dots | … | ELLIPSIS | WHENEVER goes off two more times. |
| paren | ( ) | ASIDE | IT never hears the first sentence of a fight. |
| amp | & | AMPERSAND | Gain an AND. Sentences with AND hit 1 harder. |
| star | * | FOOTNOTE | The first time you die, you don't. It burns up. |
| semi | ; | SEMICOLON | The first thing you lose in a fight stays. |
| quote | “ ” | QUOTATION | Say the same verb again: it hits 1 harder. |
| hash | # | HASH | A true reason works a second time. |
star goes from s.marks to s.burnt when it has saved you.

## 5. Foes and IT
| id | floor | life | natures | trick (one line on screen) | when it appears | when it falls |
|---|---|---|---|---|---|---|
| slime | 1 | 12 | MOUTH | Eats what stands here. Becomes what it eats. | It has been licking the dictionary. | It lets go of the word. |
| bats | 1 | 12 | MOUTH | One bite for each bat. One blow, one bat. | They heard you. They heard you. | Gone. Gone. |
| imp | 1 | 14 | BLADE | Steals what stands here, then uses it on you. | It is already holding one of yours. | Its pockets were full of you. |
| boulder | 2 | 17 | IRON | Refuses the last thing you did to it. | It has heard worse. | It took that one personally. |
| watcher | 2 | 18 | - | Hits 1 harder for each thing standing here. | It read ahead. | It did not see that coming. |
| hound | 2 | 18 | MOUTH | Eats whatever loves you. Then you. | It only wants to hear you say please. | Good dog. |
| censor | 3 | 26 | BLADE | Your last verb is struck out for a turn. | Parts of you are not suitable. | Approved. |
| clerk | 3 | 26 | PAPER | One item for every three words you say. | He bills by the word. | Account closed. |
| parrot | 3 | 24 | PAPER | Says your last sentence back, at you. | Go on. Say something you can live with. | It had nothing of its own to say. |
| it1 | 1 | 26 | - | Made of what you say most. That does not hurt it. | You talked. IT listened. | IT runs out of your words. |
| it2 | 2 | 27 | - | Made of what you say most. That does not hurt it. | IT has been practising you. | IT forgets how you sound. |
| it3 | 3 | 37 | - | Made of what you say most. That does not hurt it. | IT knows how this sentence ends. | Nobody left to repeat you. |
Hard fights: life x1.35, blows +1 (the bats only come as more bats), and a mark as well as a word.
What they say (always taken from E.intent(s).text, already complete with punctuation):
slime "I EAT THE CANDLE. MINE." "I MARRY YOU. FOREVER." · bats "WE EAT YOU AND YOU AND YOUR MOTHER." · imp "I STEAL YOUR HAMMER. FINDERS KEEPERS." then
"YOUR HAMMER BREAKS YOU. HA." · hound "I EAT YOUR MOTHER. GOOD DOG." "I EAT YOU. PLEASE." · parrot: your last sentence with I and YOU turned round, then "I CUT YOU. HELLO."
Four of them answer what you just said and what stands here, so their line changes the moment you speak (the intent on screen is what they say if you say nothing new):
boulder "I WAS LAVA ONCE. NOBODY BURNS ME." "TELL THE KNIFE TO STOP. NOBODY CUTS ME." "I BREAK YOU. YOUR MOTHER IS NOT A WALL." · watcher "I SEE YOUR MOTHER AND A KNIFE. I BURY YOU.
THERE WAS ALSO A DOG." "I BURY YOUR MOTHER. I HAVE SEEN ENOUGH OF HER." · censor "WE DO NOT SAY BURNS. I CUT YOU." "YOU SAID LOVES IN FRONT OF THE DOG. I CUT YOU."
"THERE IS NO MOTH. THERE NEVER WAS." · clerk "ITEM ONE, THE FIRE: I CUT YOU. ITEM TWO, BECAUSE: I CUT THE DOG. SIGN HERE."
Leave room: the longest lines seen are the watcher's with four things (22 words) and the clerk's with two items (19; three or four items are rare and run to about 30).
IT: its body (foe.nat) is made of the three nouns you named most (foe.made). A verb that belongs to its natures does nothing to it ("IT is made of that."); an
adjective you give it wins over that. It says your sentences back from its side, with one of four captions: "You said that to the bats." · "You never finished that one. IT
has." · "You never said that. You would have." · "IT has a mouth of its own." From its first turn it shows the sentence it saves (intent.saved, with a count of turns).
On floor 3 it says two sentences a turn from its 5th turn on (intent.lines has both).
If you destroy the thing its sentence needs, that sentence fails this turn. Your things that love you, or hate IT, will not obey it ("Your mother will not."); the others do ("Your knife does as it is told.").

## 6. Map and rooms
Per floor 6 rows, widths [2,3,3,3,2,1]; the last is IT, the one before always has a well. Edges never cross. At least 3 fights on every path; no hard fight in rows 1-2.
- fight, hard, it: see above. After a fight, any or all of: a word (1 of 3), a mark (hard 1 of 2, IT 1 of 3), and one of your things that was standing at the end
  may come home as MY thing (it replaces the one you had; it keeps its adjective; if it is lost in a later fight it is gone for good).
- word: 1 of 4. well: heal 40% of your life, or grow: 3 more life for good. grave: bury up to 2 words for good. booth (CONFESSION): unsay up to 3 of the
  sentences IT has heard. The list is s.heard; E.back(s, s.heard[i]) is how it will sound from ITS mouth.
- between floors: 3 more life for good (the drunk 4, the mute 11) and back to full, s.heard starts empty; IT keeps your two hardest sentences of each floor for the last fight (s.past).

## 7. engine.js API (UMD: window.Engine / module.exports). Frozen: names and shapes below do not change any more, only numbers and lines of text may
Data: E.WORDS[w] = {w, kind:"noun"|"verb"|"adj"|"joint", text, rarity, n, nat:[], can:[], my, plural} · E.NATURES · E.CHARS · E.MARKS · E.FOES · E.HINTS · E.TUNE (all numbers).
Calls:
- E.newRun({char, seed, first, last}) -> s: plain JSON with its own seeded chance. Save it with JSON.stringify at any moment, go on from the copy.
  first: true for the very first run on this phone (the guided hand). last: s.open of the run before, so that the same opening never comes twice running. Both may be left out.
- E.act(s, action) -> events[]: changes s. An illegal action returns [] and changes nothing. A legal one always returns at least one event.
- E.canAct(s, action) -> bool
- E.next(s, ids) -> {id: flags}: exactly the tiles, figures and chips to light now, given what is placed. Nothing lit ever leads to a dead end.
  flags: fizzle (this doer cannot do that: show the verb limp) · none (nothing would come of it) · twice (a soft spot: show it) · hurts (this is ME, and it is harm: light it dimly) · mine (this is my own thing, and it is harm)
  · saves (after LOVES: this is what the foe is after right now). fizzle should be hard to miss: dim that verb a lot.
- E.chips(s, ids) -> [{id, text, lie}]: after WHENEVER or BECAUSE, the choices, in words ("IT EATS", "I AM HURT", "IT ATE MY LETTER"); 1 to 4 of them. Else []. lie: the liar's inventions.
- E.preview(s, ids) -> see below. null when the ids are not legal.
- E.intent(s) -> see below. E.reachable(s) -> node indexes in the next row.
- E.natures(s, id) -> the nature names of "me", "foe" or a thing, for the icons. E.can(s, id, verb). E.name(s, id) -> "your mother". E.handSize(s). E.kindOf(w). E.back(s, heard).
Ids to put in a sentence, in the order they are tapped: a hand tile is its id ("w12", a stolen word "x3"); a thing in the room is its noun ("CANDLE"); "me"; "foe"; a chip is its id.
If the thing already stands, its spare tile in the hand is not lit: tap the figure.

### preview(s, ids)
{ ok       the sentence can be said now (it may still go on: next is not empty)
  words    [{t, id, small}] the English so far, one entry per printed word; id = the tile, thing or chip it came from (tap it to take it back); small: printed by itself
  text     the same as one string, no full stop: "MY MOTHER LOVES THE LETTER"
  next     same as E.next(s, ids)      need  what is missing: "who" "verb" "whom" "when" "why" "more" or ""
  result   what will happen, at most 12 words, ready to print: "The slime −3. Then: the candle is eaten. It −2." or, with the reason for an odd number,
           "The hound −9 (twice: fire). Then: you −3." Whatever of mine is lost, stolen or has to leave is always named (unless the sentence ends the fight or kills you); small numbers go first when room is short.
  now, then   the same in two halves: what my sentence does, what the foe's answer does
  fizzle   nobody is hurt by it because the doer cannot       wins  the fight ends       dies  THIS WOULD KILL YOU: warn. result then says how close it was: "IT −5. You −7. This kills you."
  heard    1 if IT will remember it, else 0
  effects  {foe:{hp, d, fire, adj, stopped}, me:{same}, things:{NOUN:{comes, owner, taken, gone, leaves, loves, hates, weds, line, adj}}}
           hp after the whole round, d the change; only what changes is there. gone is the word for how ("eaten", "burned"); leaves: no room; taken: whose it is now
  (now and then may be empty when that half has nothing to tell; result never is)
  events   exactly the events that act() will return first, up to the new hand      after  the nouns that stand here afterwards }
Not ok yet: ok false, words/text/next/need are filled, the rest is empty.
A preview is exact, always: act() gives the same events. New words are drawn after it, so they are not in it.

### intent(s)
{ text     what the foe says next, complete. "\u2026" when it is stopped       stopped  "" "tied" "shut" "toad" "robbed"
  cost     life you lose if you do nothing       dies  that would kill you      targets  ["me","CANDLE",..] point at them
  after    with my EYE standing: the sentence after this one, else ""
  only IT: lines [{text, at, caption, words}] · caption · saved {text, in, caption} or null }
It is read from the room, so ask again after every action. While a sentence is being built, preview.events has the foe's real answer (its "say" event).

### state
{ v:3, seed, rng, char, open, phase:"map"|"fight"|"reward"|"well"|"grave"|"booth"|"won"|"lost", floor:0..2,
  map:{rows:[[{type, links, done, foe}]], row, col},
  me:{hp, max, fire, adj, love, hate, wed, hidden}     hidden: MY NAME was lost, the next blow finds nobody
  foe: null | {fid, name, trick, note, hp, max, nat, adj, fire, hard, isIt, turn, rage, weak, calm, stop, wary, no, love, hate, wed, belly, words, made, saved}
       note: one short line that changes: "THREE BATS" "NOBODY BURNS IT" "INSIDE: CANDLE" "HAS YOUR WORD EATS" "ITEMS NEXT: 2" "MADE OF WOLF, KNIFE" "ONCE BITTEN: NO MORE FIRE, IRON"
       weak, calm: how much weaker its next blow is
  room:[{id, w, adj, owner:"me"|"foe", mine, love, hate, wed, line, slip, as, tile}]   id is the noun. This is all the automatic things there are; draw each on its thing:
       love {to, n}: steps in front of the next n blows meant for "to"      hate "foe": the foe goes for it next, and it hits back
       wed: the other one shares the next loss      line {text, left}: a WHENEVER sentence and how many times it still goes off (99: for good, the mute)
       slip: the first blow misses it (RAT, ENORMOUS)      as: what a BECOMES made of it
  hand:[{id, w, black?, was?, loan?}]   black: struck out this turn, never lit · was: what the word was before the drunk slurred it · loan: a stolen word, gone after use
  why:[{id, v, w, my, used}] true reasons · heard:[{at, text, v}] · mine: null | {w, adj} · marks, burnt:[ids] · draw, disc, vocab:[{id, w}]
  fx:{turn, swallowed, ..} the fight's own notes · reward:{words, marks, home:[{w, adj}], from} · left: burials or confessions left · lastFoe · stats:{turns, said, best:{text, amount}, rooms} }

### actions
{t:"enter", node} {t:"say", ids} {t:"hush"} {t:"swallow", ids} · reward: {t:"take", i} {t:"takeMark", i} {t:"home", i} {t:"skipWord"} {t:"skipHome"} {t:"skip"} (everything left)
· {t:"heal"} {t:"grow"} · {t:"bury", id} · {t:"unsay", i} · {t:"leave"} (well, grave, booth). The reward closes by itself when nothing is left to choose.

### events, in the order to animate them. Every one has text: a caption of its own, or "" when there is nothing to read
| e | fields | what it is |
|---|---|---|
| say | who, text, at, saved, done | a sentence is said, by "me" or "foe". IT: where you said it |
| come | id, owner | a thing walks in |
| leave | id | no room: it goes (or the foe drops it) |
| adj | id, adj | a thing, me or the foe is something else now ("" = back to itself) |
| hurt | to, n, hp, v, by, twice, why | life lost by "me" or "foe"; twice: a soft spot; why: one to seven words to print beside the number when it is not the plain size of the doer, else "": "twice: fire" "four times: paper, a good reason" "+1: angry" "married" "fire" "it was holding that" "twice: loud" |
| heal | to, n, hp | |
| fire | to, on | catches fire, or is put out |
| gone | id, how, owner, by | a thing is lost: "eaten" "burned" "cut to pieces" "struck out" "gone" ... |
| fizzle | id, v | cannot do that. One dry line |
| immune | id, v, by | it can, and it does nothing |
| refuse | id | it loves the one it was sent at ("will not touch"), or will not obey IT ("will not") |
| miss | id | nothing is hit: it lost its nerve, asked for somebody who hides, or reached for a thing that is gone |
| guard | id, to | steps in front of "to" (or slaps the hand that would steal it) |
| stands | id | took the blow for somebody and is still there |
| instead | id | the foe goes for this one instead (hate) |
| back2 | id, to | hits back |
| return | id, to | the mirror sends it back |
| slip | id | gets away from the blow |
| ring | id | the bell: somebody comes back |
| back | ids, w | words come back to the hand |
| love, hate, wed, kiss, become | id, to | a bond; draw it on both |
| steal | id, by, to | a thing changes sides |
| word | w, to, id | a word is taken: out of its mouth into my hand (to "me") or out of my hand (to "foe") |
| line | id | a WHENEVER sentence now stands over this thing |
| goes | id, left, last | that sentence goes off now; text is the sentence. last: its doer is about to go, the gone or steal event follows |
| lineEnd | id | it has said enough |
| reason | good | BECAUSE: twice as hard, or nobody remembers that |
| turned | id | my thing does what IT says |
| stop | how | the foe will not speak next |
| skip | how | its turn passes |
| rage | n | losing patience |
| note | id | anything else worth a line |
| mark | id, burn or gain | a mark did something, or is new |
| heard | n | IT will remember this one (n so far) |
| turn | who, n | my turn starts |
| draw | ids | these tiles are new in the hand |
| slur | id, from, to | the drunk: "WIDOW. No. WITCH." |
| black | id | the censor strikes out this tile |
| die | who | the last line of the fight |
| phase | phase | the screen changes |
| take, home, skipped, bury, unsay, grow, floor | w, what, id, i, n, floor | outside of fights |
Rule of thumb: say, then one beat per event with its caption, hurt and gone with a hit of the stage. A normal round has 4 to 9 captions; let a tap hurry them.

## 8. Words
What a thing does without being told is its last column, always shown when the tile or the figure is held.
| noun | size | natures | also | rarity | text |
|---|---|---|---|---|---|
| NAME | 1 | PAPER | - | 2 | Lose it and nothing finds you for a turn. |
| TEETH | 2 | MOUTH | - | 1 | What they eat, you taste. Heals you 2. |
| MOTHER | 2 | - | BREAKS BURIES | 1 | Takes two blows for whoever she loves. |
| SHADOW | 2 | DEAD | - | 1 | Twice as big when something burns. |
| TONGUE | 2 | BLADE | - | 2 | While it is out you hold one more word. |
| HEART | 1 | - | - | 2 | Heals you 1 a turn. If it breaks, you lose 3. |
| HAND | 2 | - | BREAKS STEALS | 1 | Can use whatever else is standing here. |
| EYE | 2 | WATER | - | 2 | Weeps. Sees one sentence further ahead. |
| DOG | 2 | MOUTH | BURIES | 1 | Bites whoever hits the one it loves. |
| WOLF | 3 | MOUTH | - | 2 | Eats more than its share. |
| RAT | 1 | MOUTH | STEALS | 1 | Slips away from the first blow. |
| MOTH | 1 | MOUTH | - | 1 | Small. Eats paper by the pound. |
| CROW | 2 | BLADE MOUTH | STEALS | 2 | Heals you 1 whenever something dies here. |
| KING | 2 | BLADE | BURIES | 2 | Lets somebody else take the blow. |
| WITCH | 2 | PAPER | BURNS DROWNS | 2 | Her kiss makes a toad of it for a turn. |
| WIDOW | 2 | - | BURIES | 2 | Whoever she marries loses 1 every turn. |
| GHOST | 2 | DEAD | - | 2 | Comes back to your hand when it is gone. |
| CANDLE | 2 | FIRE | - | 1 | Burns whoever eats it. |
| KNIFE | 3 | BLADE | - | 1 | Cuts whoever eats it, or steals it. |
| LETTER | 1 | PAPER | CUTS | 1 | Bad news. Whoever takes it loses 2. |
| BELL | 2 | IRON | - | 2 | Hit it, and whoever left last wakes up. |
| KEY | 1 | IRON | STEALS | 2 | Everything the foe took comes back out. |
| COFFIN | 2 | DEAD PAPER | - | 2 | Shuts a foe in for a turn. |
| CROWN | 2 | IRON | - | 2 | They all go for it first. |
| MIRROR | 2 | BLADE | - | 2 | Sends the blow back, then it is gone. |
| ROPE | 1 | PAPER | - | 2 | Whoever hits it is tied up for a turn. |
| HAMMER | 3 | IRON | - | 1 | Does not take no for an answer. |
| BREAD | 1 | - | - | 1 | Eat it: heals 5. Mouths prefer it to you. |
| DOLL | 1 | PAPER | - | 2 | Takes what was meant for you. |
| BONE | 1 | DEAD | BREAKS | 1 | Every mouth goes for it first. |
| RIVER | 3 | WATER | - | 1 | Nothing can hurt a river. |
| RAIN | 2 | WATER | - | 1 | While it rains nothing burns. |
| STORM | 3 | WATER | BREAKS BURNS | 3 | Also takes one thing of yours with it. |
| MOON | 1 | - | DROWNS | 3 | Under it every mouth bites twice as hard. |
| FIRE | 3 | FIRE | - | 2 | Takes everything made of paper with it. |
| GRAVE | 1 | DEAD | - | 2 | One deeper for every thing lost here. |

| verb | rarity | text |
|---|---|---|
| BURNS | 1 | Leaves it on fire: 1 more, two turns. |
| DROWNS | 1 | Its next blow is 1 weaker. |
| EATS | 1 | Feeds you 1. You are what you eat. |
| CUTS | 1 | Paper twice. Iron never. |
| BREAKS | 1 | Iron twice. The only thing iron minds. |
| BURIES | 1 | The dead twice. |
| LOVES | 1 | Steps in front of the next blow. |
| HATES | 1 | The two go for each other next. |
| MARRIES | 2 | What hurts one next hurts both. |
| STEALS | 2 | Takes the word out of its mouth. |
| KISSES | 1 | Leaves behind what it is made of. Or heals. |
| BECOMES | 3 | Is that now. A foe, for one turn. |

| adjective | rarity | text |
|---|---|---|
| HUNGRY | 1 | Has a mouth now. Can eat. |
| BURNING | 1 | Is on fire now. Can burn. |
| DROWNED | 2 | Is wet through now. Can drown. |
| SHARP | 1 | Has an edge now. Can cut. |
| IRON | 1 | Only breaking hurts it now. Can break. |
| DEAD | 2 | Can bury. Burying hurts it twice. |
| PAPER | 1 | Burns and cuts twice as easily now. |
| ANGRY | 1 | Hits 1 harder, for good. |
| ENORMOUS | 3 | Hits 1 harder. It takes two blows to move. |
| SECRET | 2 | IT hears nothing said about it. |

| joint | rarity | text |
|---|---|---|
| AND | 1 | Say another thing in the same breath. |
| WHENEVER | 2 | Not now. Every time that happens, 3 times. |
| BECAUSE | 1 | A true reason. Twice as hard. |

| nature | as adjective | can | text |
|---|---|---|---|
| FIRE | BURNING | BURNS | Can burn. Water ends it. |
| WATER | DROWNED | DROWNS | Can drown. Does not burn. |
| MOUTH | HUNGRY | EATS | Can eat. |
| BLADE | SHARP | CUTS | Can cut. |
| IRON | IRON | BREAKS | Can break things. Only breaking hurts it. |
| DEAD | DEAD | BURIES | Can bury. Burying hurts it twice. |
| PAPER | PAPER | - | Burns and cuts twice as easily. |
Harm needs a doer with the right nature (or "also"): BURNS FIRE · DROWNS WATER · EATS MOUTH · CUTS BLADE · BREAKS IRON · BURIES DEAD. The harm is the doer's size.
LOVES HATES MARRIES KISSES BECOMES anybody can. STEALS needs hands (HAND RAT CROW KEY, ME).
Art names: every noun is a key of Things; adjectives map to its states (BURNING burning, DROWNED wet, DEAD dead, ANGRY angry, PAPER paper, IRON iron, HUNGRY hungry, SHARP sharp, SECRET secret, ENORMOUS enormous).

## 9. Stage use
s=Stage.create(canvas,{pixel:2}); s.set(room,creature,{grow}); s.hit(k) s.attack() s.speak(ms) s.die() s.shake() s.palette([4 hex]).
Stage.portrait(id,w,h,{palette,frame,grow,time}) -> Promise<canvas>. Everything must still be playable if WebGL is missing (s.ok false).
Creature: GLSL `vec2 creature(vec3 p)` (+ helper functions, names prefixed with the creature id) returning (distance, material).
 Box: x -1.15..1.15, y 0..2.4 (feet at y=0), z -.9..1; camera looks from +z (0,1.75,6.6). Bounding sphere centre (0,1.15,0) r 1.9: nothing outside it.
 Use uTime idle motion, uSpeak (mouth), uGrow 0..1, uAtk 0..1. Keep it a true-ish SDF (no holes, no overshoot). Under ~60 primitive evals.
Room: GLSL `vec2 room(vec3 p)`, `float roomLight(vec3 p,vec3 n)`, `float air(vec2 uv,vec3 p)`; ground y=0 around the origin, keep |x|<1.6,z>-2 clear.
Palettes (tone0..3), one per floor, UI follows with CSS vars --c0..--c3:
 crypt #0b0a10 #2b2838 #8d8699 #ece5d5 · cistern #06110f #143a38 #5fa08f #e2f3df · archive #120708 #47181c #c0604a #f6dfc0
