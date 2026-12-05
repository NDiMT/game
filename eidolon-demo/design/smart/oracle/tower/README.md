# Ο πύργος του μαντείου (the oracle as a tower), deduction

The oracle of the statues, built as one tower out of the sea. It has five floors, and each floor is one age of the story,
with the oldest at the sea. Every statue is one person at one moment of that floor's age. The heroine walks the floors one
swipe at a time and reads a statue from close up only when she stands beside it. In the book she names it: **who** and
**when**, chosen from the pictures of that floor's age.

When every statue on a floor is named right, the floor locks, its line of the story wakes, and the stair of the floor
above opens. The summit holds the empty plinth. She names it standing on it, because the plinth is her.

The floors combine. A look that leaves its floor, seen only from the mark in front of the statue, tells who is *not* on
that floor. A name settled upstairs is what turns that look into an answer downstairs. So she goes up to learn and back
down to read anew, twice.

Rules: the same as the oracle's. One small rule is added, the one the links need. A look follows its person to the
nearest floor that has them (the floor below on a tie), and it can be seen only from its lookout.

## How the common brief fits

- **It is not a puzzle of swipes.** The swipes walk her: 49 of them, between 12 namings. The puzzle is in the book and in
  the order of the floors. "One plan" is proven two ways:
  - **One naming.** The whole book has exactly one solution, and it is reached by 12 steps, each forced by what she has
    seen so far.
  - **One route.** The shortest route of floor visits to the top is unique: 1→2→1→2→3→4→3→4→5.
- **No dead states.** Nothing can be lost:
  - a wrong name only keeps a floor from locking, and it can be written over;
  - a locked floor stays locked (its names freeze);
  - an open stair never shuts;
  - walking is reversible.

  So from every state the top can still be reached.
- **The simulation alphabet.** `U R D L` swipe. `W` writes the true name of every statue beside her, and of the plinth
  under her; `X` writes a wrong one. This stands for picking the right or a wrong picture on the page.

## The floors (bottom to top) and their ideas

| # | Floor | Statues (answer) | Its idea |
|---|---|---|---|
| 1 | Τα Κύθηρα (moments 1-3) | K the young Theron kneeling (moment 2, "the condition"); U Ione as raw marble (moment 1), worn away whole | **A look that leaves the floor tells who is missing.** K kneels and looks *up*: from the mark in front of him his look runs to statue 4 on floor 2. Read alone, the floor has 2 namings. Once 4 is known to be the goddess, the person she is is not on floor 1, so K is Theron before her (the condition), and the broken figure is Ione (the sculptor). |
| 2 | Το πέπλο (4-7) | W the goddess, hands up at dawn with water at her feet (7, the day without a wave); T the young Theron with the veil (4) | **The key floor.** Both statues read clearly. It is the first floor to lock, and it unlocks floor 1's meaning. |
| 3 | Τα χίλια πρόσωπα (8-9) | A the goddess with broken arms (9, the mirror); P a Mourner (8); O the Observer (8) | **A trap only the floor above resolves.** A is settled at once. P and O are two night figures, and one of them, the dust-footed one, could be the half statue: the floor has 4 namings. Floor 4 says the half statue is not here, and only then do they split. |
| 4 | Το λάθος (10-11) | G the old Theron in mist (10, the mistake); F the Guardian with the mirror (11) | **A look up, not down.** From his mark, G looks up at the empty plinth on floor 5. Floors 3 and 5 are equally near, and a tie goes to the floor below, so the look going up means the half statue he looked at is not on floor 3. And the plinth is it: you. |
| 5 | Η αρπαγή (12) | Q the Guardian (12); S Ione's soul (12), which looks at you; E the empty plinth (12) | **The summit.** Q looks at 10 (S), and S looks at the plinth: so S is the soul and Q the Guardian who watched her. Standing on the plinth: mist, water at your feet. You, the abduction. |

The page's trick line (Το κόλπο): «Ένα βλέμμα που φεύγει από τον όροφο λέει και ποιος λείπει από αυτόν.» ("A look that
leaves its floor also tells who is missing from it.")

The story lines that wake, one per floor:
1. Η θεά της έδωσε ζωή, με έναν όρο: άφησε το πρόσωπό της λείο.
2. Της σκέπασε το πρόσωπο. Η θάλασσα έμεινε ακίνητη, για να το δει.
3. Σκάλισε χίλια πρόσωπα απ' έξω, και πήρε τον καθρέφτη της θεάς.
4. Ο καθρέφτης δεν δίνει ψυχές, μόνο εικόνες.
5. Στο μισό άγαλμα μπήκε η εικόνα της: εσύ.

## The links between floors

1. **Looks that cross floors**, each seen only from its own lookout (a bronze eye on the slab in front of the statue;
   walking there is the only way to see it):
   - K on floor 1 → W on floor 2;
   - G on floor 4 → the plinth E on floor 5.

   Once seen, the look is drawn as a line of light climbing the tower.
2. **A name settled on one floor settles another:**
   - W, named on floor 2, makes K's look mean "the goddess is not here" on floor 1;
   - G, named on floor 4, makes his look mean "the half statue is not on floor 3".
3. **Stairs that open only when a floor is locked.** Floor 2's stair opens when floor 1 locks, floor 3's when floor 2
   locks, and floor 4's when floor 3 locks. When a floor locks, the page shows its light climbing to the stair above,
   the stair's bronze grille lifting, and a line under the picture.
4. **The empty plinth at the summit.** It is the last name, and it is written standing on it.

The route these force goes back down twice:
1. Floor 1 cannot be read until floor 2 is known, so she goes up to 2, locks it, and comes back down to lock floor 1.
2. Floor 3 cannot be split until floor 4 is read, so she goes up to 4, comes back down to 3, and only floor 3 locked opens
   the stair to the summit.

## The proof (`python3 -I tower_trial.py cases 6000 > proof.txt`)

**Namings that fit everything seen: 1.**

Each floor judged only with what is seen up to it:

| Floor | Namings |
|---|---|
| 1 | 2 |
| 2 | 1 |
| 3 | 4 |
| 4 | 1 |
| 5 | 1 |

**Each link cut:**

| Link cut | Result |
|---|---|
| K's look hidden | 4 namings fit: no way |
| G's look hidden | 4 namings fit: no way |
| A stair gate shut for good | no way |
| Every gate open from the start | 3 shortest routes instead of 1: `1→2→1→2→3→4→3→4→5`, `1→2→1→2→3→4→5→4→3`, `1→2→3→4→5→4→3→2→1` |

The gates are what make the plan one.

**The order of reasoning:** 12 steps, each checked to be forced by what has been seen and what is already known:
- W, T (floor 2);
- K, U (floor 1);
- A (floor 3);
- G, F (floor 4);
- P, O (floor 3);
- Q, S, E (floor 5).

**Shortest routes of floor visits: 1** (`1→2→1→2→3→4→3→4→5`).

**The walk:** 49 swipes and 12 writings, with no pacing:

`ULLLUUULWWRDDWDRRWLLUULLLUUUWLULULULLWRUWDRDWRWLULUULLULWUWRW`

**A random player:**
- a book filled at random wins 0 of 400;
- a player walking and writing right or wrong at random wins 0 of 400.

**Never hidden.** Each floor sits 3 places further back along the eye's line than the one below it, at
`at(k) = (3(N-1-k), 3(N-1-k))`, and 2.6 higher. On every line the eye looks along, the floors only get lower toward
the eye. Every stair is the same short flight up from the floor's back corner.

## The check (`node check.js`, output in `check.txt`)

- **6,001 move strings** (47 of them reach the top) through `window.__game.simulate`: **0 mismatches**.
- **The solution through «Λύση»** plays to the win: floors 0-4 locked, both looks seen.
- **At 390 px:** page width 390, no horizontal scroll.
- **No page errors.**

## Files (all in this folder)

| File | What it is |
|---|---|
| `tower_trial.py` | The solver and proof: the floors, the statues, the rules, the order of reasoning, the routes, the walk, the random player. It writes `tower_data.json`, `cases.json` and `proof.txt`. It reads the story's rows from `../oracle_kb.py`. |
| `page_tpl.html`, `_parts.js` | The page template and the oracle page's statue drawings. |
| `build_page.py` | Builds them into `play_tower.html`. |
| `play_tower.html` | The page. It is isometric and shows the whole tower; the eye follows her, and «Όλος ο πύργος» shows the whole structure. A close-up card comes up as a bottom sheet with era pictures to pick from. It has the buttons Πίσω / Από την αρχή / Λύση, the Greek rules box with «Το κόλπο:», and `window.__game`. |
| `check.js` | The page against the solver, the width, and the solution. It also saves `shot_whole.png` and `shot_follow.png`. |
| `stills.js` | Stage stills along the way. |
| `cardshot.js` | A close-up card. |
| `shot.js` | Screenshots. |
| `shot_whole.png` | The whole tower at its start, 390x844 at scale 2. |
| `frame.png` | The stage alone, whole view, mid-solution: on floor 4, both looks lit, floors 1-2 locked. |
| `boards.jpg` | The way in eight whole-tower stills with Greek captions (FreeSerif). |

## What is weak (honest)

- **Floors 2 and 4 are nearly trivial.** Every statue on them is settled by its own look. They are keys for the floors
  around them, not puzzles of their own. The real reasoning is on floors 1, 3 and 5.
- **The links are mostly looks.** The two kinds that carry knowledge are the cross-floor look and the name that settles
  it. The stair gates carry order, not knowledge. Nothing is carried or dropped between floors, and no floor's state
  changes another's.
- **The book's pictures are needed.** The player must learn each age's vocabulary of pose, object, feet and hour from
  the book. On a phone, a card is light (a big picture, three chips, the pictures to pick from), but a first-time player
  will keep the book open.
- **Floor 1 is heavily worn.** Ione as raw marble has her head, hands and base all worn away, so she is named only by
  elimination. That is the point, but she gives the eye little to read.
- **"A shadow seen only from a floor's edge" is not used.** The back row's shadow is simply unknown, because it stands in
  the shade of the floor above. Walking matters only for the two lookouts.
- **The walk is long for 12 namings.** Of the 49 swipes, most are transit between floors. That is the price of going
  back down twice.
- **0 of 400 random says little here.** A book has many wrong pictures, so random guessing can never win. The real
  difficulty is whether a player sees *why* a look up means "not on the floor below". On a first try, that may need the
  trick line.
