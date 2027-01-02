# story/ : the words of the game as data
Written by hand, read by the reader (TECH). `node story/check.mjs` must say `0 bad` after every change; it also lets a random player play the chapter 400 times. `play.mjs` is this page as code: where the page is unclear, the code is right. Plain ASCII, no double quotes inside texts. STORY.md says why things are as they are; the files here say what is said.

| file | holds |
|---|---|
| `people.json` | who there is, look, voice, home, which conversation opens when |
| `talk/*.json` | conversations, any number of files, each `{"talk": [conversation, ...]}` |
| `quests.json` | quests, stages, goals, journal lines, endings |
| `places.json` | hand-made places: shape, exits, spots, things one uses, chests, who lives there |
| `scenes.json` | led scenes: a list of beats (beginning, word, king, end) |
| `scraps.json` `items.json` | things to read; name and words of the things of the story, of flasks and named gear; what the two shops sell. What they do and cost: `rules/things.json` (SYSTEMS) |
| `barks.json` `loading.json` | short things said without a conversation; loading lines |
| `stars.json` `words.json` | eight constellations with nine dead each; the words of power |
| `create.json` | the undertaker's book: screens and texts of the character creation |
| `flags.json` | every flag and what it means. A flag that is not here is a mistake |

## Conditions (`if`, `need`): one string
`&` and, `|` or (binds weaker than `&`), `!` in front of a word = not. No brackets. Empty or missing = true.

| word | true when |
|---|---|
| `flag:x` | flag x is set |
| `quest:main` | the quest runs or has ended |
| `quest:main=3` `>=3` `<3` | its stage. Not begun = 0, ended = 100 |
| `done:id` | the quest has ended, in whatever way |
| `has:item` `has:item>=2` | in the bag (worn counts) |
| `gold>=30` `level>=3` | |
| `skill:blade>=25` | blade shield bow fire frost light shadow craft |
| `class:knight` `origin:hills` `body:woman` | what was written in the book |
| `like:tobit>=1` | how a person thinks of you, -5..5, begins at 0 |
| `word:hael` | the word is known |
| `said:talk_id.node_id` | that node was shown before |
| `part:2` | this version of the game goes as far as the 2nd part (`rpg/tale.gd` `part` and `OUT`: the places that are finished). `end:part` shows the card To be continued |
| `place:town` | one is there or has been there |

## Effects (`do`): a list of strings, carried out in order
| word | does |
|---|---|
| `flag:x` `flag:-x` | sets, clears |
| `quest:id=3` | begins the quest or moves it to that stage; never backwards |
| `done:id` | ends it (stage 100) with the ending whose `if` holds first |
| `give:item` `give:item*2` `take:item` | from `items.json` or `rules/things.json`. |
| `gear:2` | a rolled piece for this class, at least that rarity 0..4 |
| `gold:+20` `gold:-20` `star:+1` `skill:shadow+2` | star = a star point |
| `like:tobit+1` `like:tobit-1` | |
| `word:hael` | learns the word |
| `scrap:id` | puts it into the journal and shows it |
| `shop:josse` | opens the shop when the conversation is over |
| `scene:id` | plays that scene when the conversation is over |
| `fight:id` | wakes the pack with that id in the place |
| `go:town.well` | puts the player at that spot (behind a fade) |
| `rest` | full life, saves |
| `open:id` `shut:id` | an exit or thing of the place |
| `time:dusk` `night` `late` `dawn` | the hour of the sky |
| `sound:bell` | a sound: `bell knock heart crash choir` |
| `end:chapter` | the last picture, then the title |

The effects of a node happen when it appears; those of a choice when it is chosen, before `to`.

## A person (`people.json`, `people: {id: ..}`)
`name age body(man woman) build look{hair face clothes colour thing} voice{pitch pace grain words}` pitch and pace 1 = middle; `grain` 0 clear .. 1 rough. `home` = place.spot, `spots [{if, at}]` the first that holds is where they stand (an `at` of `""` = not there). `talk [{if, talk}]` the first whose `if` holds is opened by TALK; the last has no `if`.

## A conversation
```
{"id":"odo_shop", "who":"odo", "start":"a", "nodes":[
  {"id":"a", "who":"odo", "mood":"calm", "act":"write", "say":["..",".."], "choices":[
     {"say":"You heard him.", "to":"b", "if":"flag:x", "need":"skill:shadow>=25", "do":["flag:y"], "once":true}]},
  {"id":"b", "say":[".."], "to":"a"},
  {"id":"c", "say":[".."]} ]}
```
- `who` of a node: who speaks, missing = the conversation's `who`; `"none"` = nobody, what one sees or feels (shown without a name, in italics or paler).
- `say` 1 to 3 lines, at most 90 characters each, one tap a line. Never more than 3 lines from one choice to the next, also over several nodes.
- `to` without `choices`: goes on by itself. Neither: the conversation is over. `"to":"end"` in a choice: over at once.
- `choices` 2 or more (at most 60 characters). Shown are the first four that hold and always the last one of the list (the way out), so never more than five. `if` = not shown; `need` = shown but grey, with the need written in front: `[Shadow 12]`; when the need is a flag, `hint` says in words what is missing. `once` = gone after it was taken, for good. Every node with choices has one that always works.
- A node's `if` with `else`: on arriving, if it does not hold, go to `else` instead, nothing of this node happens.
- `mood` calm warm sad afraid angry wry stern tired. `act` nod shake point shrug write listen give wipe laugh kneel turn count. Both only colour the figure; leave them out if there is no picture. `look`: (`spot^1.3` = so high over the ground) while these lines stand one looks at a spot of this place (`lunt`) or into a direction (`0,24`: north, 24 degrees up) instead of at the speaker.
- In texts: `{name}` and `{he} {him} {his} {He} {His} {man}` by the body written in the book.

## Quests
`{id, name, kind "main"|"side", from, late, stages [{n, name, journal, goals [{say, at "place.spot", if, done}]}], ends [{if, journal}], reward}`. `journal` at most 3 lines, written by the player's own hand. A goal is shown while its `if` holds and struck through when `done` holds; the compass points to `at` of the first open one (`at` may be `""`: no mark). A stage changes only by effects `quest:id=n`. `late` (side quests): as soon as it holds while the quest runs, the quest ends by itself; its first ending then says so, so that nothing stands open for ever.

## Places
`{id, name, shape, large, sky, mood, palette, exits [{id, to "place.spot", say, if, shut, do}], spots {id: "what is there"}, things [..], chests [..], packs [..]}`
- `shape` names a block in `world/shapes.txt` to start from, `""` = new. An exit whose `if` does not hold shows `shut`. `place.spot` may also name an exit of that place: one stands before it. `do`: effects each time one goes through, so only such as may happen twice.
- `things [{id, at, see, use, if, talk | scrap | scene | do, once}]`: `see` the name over it, `use` the word on the button (at most 10 letters). Several with the same `id`: the first whose `if` holds. With `r` (metres) instead of `see` and `use` it happens when one walks that near.
- `chests [{id, at, loot [effects], hard}]`; `packs [{id, at, who {kind: n}, does, wakes, then [effects]}]`: `wakes` `sight`, `noise` or `call` (only by `fight:id`); `then` when the last one lies.

## Scenes
`{id, place, beats [..]}`. A beat is one of: `{who, say}` one line; `{see}` what the picture does (for whoever builds it, never shown); `{hand, word, how, times}` the player does something: `word` on the button, `how` tap hold drag look walk; `{talk}` a conversation; `{do}` effects; `{wait}` seconds. Any beat may have `if`: skipped if it does not hold. At most 3 lines between two `hand` or `talk` beats.

## Barks
`[{who, when, if, say}]`, at most 60 characters, over the head, no tap. `when`: `greet` (one walks up) `pass` (one walks by) `bye` `shop` `bought` `sold` `poor` `fight` `hurt` `won` `word` (you shouted near them) `see` (monsters: they noticed you) `idle`. Choose a random one of those that hold, not the last one.
