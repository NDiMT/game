# The light takes the statues: a card battle of many statues (28/12)

The owner: a roguelike with cards, something between cards and Pokemon, statues gathered on the way, free roaming in a mysterious marble place; "more like
cards than like Pokemon"; "not a deck, just that I can play many statues"; "a very clever concept"; "clever mechanics, statues from simple to very
impressive, and very simple things, such as a lamp that does something" (about one card in four a simple thing); "much detail in the statues, but rules and
mechanics first".

**The rule.** Every statue lights the four places beside her. Every empty place takes the colour of the stronger light (even: of the side that came last). A statue
that touches a place lit by the other side goes over to him: into his hand, a card he can play. The place she leaves is judged at once, so one goes and pulls the next.

**A battle.** 5 by 6 places. Each side has its Great One at its end (yours is the heroine) with three flames; each time the other's light touches a Great One, one goes
out; at none the battle is lost. In a turn: two of his next statues show as outlines, you set down three from the hand (all your statues, nothing drawn), the light
settles, he sets down his three (the third unseen), the light settles. If the field fills, more flames wins, then more statues.

**How it was found.** Three rival rules by three helpers with simulators, two judges (`light` grew out of "The Empty Place": round an empty place the fewer go over to the
many; one judge preferred "The Late Water": what you set down rises against you a turn later, kept here as a boss, the Sculptor, who carves what you played). The third,
"what is looked at is stone", failed its own test (2% of moves change two or more others).

**Numbers** (`battle.js`, bots only, 200 battles; `PUSH=0 GSTR=2 ES=7 FOES=14 HAND=10 PER=3 ESHOW=2 EHIDE=1 H=6 node battle.js 200`): random wins 2%, greedy 52%, looking one
turn ahead 85%. Turns 2 / 6 / 11 (tenth, middle, ninetieth). The looker takes someone in 80% of his turns, two or more in 55%; 13 statues on the field. All 15 kinds of card
in the engine play; the strongest in twos amphora 87% and colossus 86%, the weakest column and gorgon 57%, plain hand 65%. No person has played it.
`light_rule.jpg`: one move in three pictures, its board and its chain from the engine (`field.py` renders a field from a json, `frames.py`, `sheet3.py`).
