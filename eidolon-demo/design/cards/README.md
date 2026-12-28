# A card battle of statues (from 28/12)

The owner: a roguelike with cards, something between cards and Pokemon, statues gathered on the way, free roaming in a mysterious marble place; "more like cards than like Pokemon"; "not a
deck, just that I can play many statues"; "a very clever concept"; "clever mechanics, statues from simple to very impressive, and very simple things, such as a lamp that does something" (about
one card in four a simple thing); "much detail in the statues, but rules and mechanics first".

**First version, `light/`: the light takes the statues** (a field of 5 by 6 places, each lit by the stronger side; `light/light.js`, `battle.js`, `light_rule.jpg`). Of its picture: "bro, like this the
statues do not seem to stand out much", and "I would like it to remind a little of Magic: The Gathering". Small figures all in their side's one colour on a floor louder than they were.

**Second version, `turn/`: she changes side** (`turn/RULES.md`). Kept from the first: light, and that nobody is broken, she goes over. From Magic: a cost, light and stone on each card, who has shone turns her back,
a statue may step before another, small things at any moment. `turn/shine.js` is the engine (it needs `duel.js`, the first try: Magic's own fight with "who loses changes side", which stalled: two thinking
players attacked in one turn of five).

Its numbers (`SEC=1 NIGHT=8 FL=16 node turn/shine.js 90`, after a Magic player's reading: a guard stops one light, a full row may be exchanged, statues of one stone shine 1 stronger together): thinker against
thinker nobody favoured, no draws, 6/9/13 turns; thinker beats greedy 97%, greedy beats random 100%, only burning the Great One 2%. `turn/RULES.md` is still the first wording. Pictures: `battle_screen.jpg` (every
statue her own stone, size and outline; a side shown only by the slab's rim), `cards_sheet.jpg`; how they are made: `art/` (`art.py` one statue, `bat.py` the field, `cards.py`, `screen.py`, `sheet.py`).

**Third version, `word/`: the light says what it passes through** (the owner: "I would like more sophisticated mechanics though, not simply points and energy"). No cost, no numbers. Each statue is a word: the
light runs along your row from one to the next, gathers their words, and comes out of the last onto the one opposite: the Siren "Come to me", the Colossus "all of you", the Gorgon "be stone", the Twins "and the one
beside you", the Veiled "no one may answer", the Unfinished "say that again". A light is as strong as the statues it has passed, a statue as strong as the awake ones standing with her. On one awake: she sleeps; on one asleep: she
comes over; through an empty place, three strong: a flame of the Great One goes out (three flames each), and all his wake. Whoever the light passed sleeps till your next turn and cannot answer. One who was yours comes home at the
first light that reaches her. The great ones ask not a price but a place (the Colossus only between two, the Gorgon only alone).
`W=4 START=1,2 EXTRA=0 node word/word.js 100`: 4 places a side, 3/10/12 turns, first wins 46%, 19% of wins from far behind; who builds sentences beats who uses one statue at a time 96 to 99%.
Set aside there on 28/12, half painted (`art/say.py` the field for its picture, `cards.py` its cards' texts), when the owner asked for proposals for a completely new game instead. No person has played any of the three.
