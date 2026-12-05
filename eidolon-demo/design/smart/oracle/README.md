# Το μαντείο των αγαλμάτων (the oracle of the statues), deduction

The goddess's mirror "keeps whatever it looks at" (the script, truth 8): every statue on the oracle's island is one
person frozen in one moment of the story. The heroine walks among them, one swipe a place. Standing beside a statue, she
reads it from close up: how it stands, what it holds, whether it is veiled, where it looks, its shadow, its base and what
lies at its feet. In the book she names each statue: **who** and **when**. When three are named right they lock and a line
of the story wakes. When all are named, the gate opens.

Family: deduction, in the way of Return of the Obra Dinn (the manifest checked in threes), The Case of the Golden Idol
(the scene and the book side by side), and the notes in Blue Prince.

## Where the common brief does not fit

- **It is not a board of swipes.** The swipes walk her to the statues, and she can only read a statue standing beside it
  (or, for the empty plinth, standing on it). The puzzle itself is in the book. So there are no "shortest swipes" and no
  dead states. Nothing can be lost: a wrong name simply does not lock, and «Πίσω» undoes a step or an entry.
- **The solver** is a constraint model of the clues (`oracle_solver.py`), not a BFS. For each board it proves that exactly
  one naming fits, and it checks that the board's own order of reasoning settles every statue one forced step at a time.
- **The page check** compares the page with the solver on 6,288 cases. They cover the book's lock-in-threes (random books,
  with locks already set), the heroine's walk, and every book wrong in exactly one place.
- **«Λύση»** walks her to each statue in the order of reasoning, opens its card with the reason, and writes it in the
  book. A step takes about 2 s instead of 0.5 s, so that the reason can be read.
- **There are 3 boards, not 4-6**, as the task asked (2 or 3, growing). Their sizes, 3, 6 and 9, fit the locks in threes.
- **"A random player wins close to 0 in 400"** becomes: a book filled at random. See the numbers below.

## The rules (as on the page)

- **Κίνηση:** σύρε διαγώνια (ή βελάκια: πάνω ↗, δεξιά ↘, κάτω ↙, αριστερά ↖). Ένα σύρσιμο, ένα βήμα. Δίπλα σε άγαλμα,
  άγγιξέ το και το βλέπεις από κοντά.
- **Τα αγάλματα:** καθένα είναι ένα πρόσωπο σε μια στιγμή της ιστορίας, και κάθε πρόσωπο στέκεται εδώ μία φορά.
  Στέκεται, κρατά, φορά πέπλο και έχει στα πόδια ό,τι και τότε. Ό,τι έχει σπάσει, δεν το ξέρεις.
- **Το βλέμμα:** κοιτάζει όποιον κοίταζε τότε: το άγαλμά του, αν είναι εδώ· αλλιώς κανέναν.
- **Το φως:** η σκιά είναι η ώρα του: μακριά αριστερά πρωί, κοντή μεσημέρι, μακριά δεξιά δειλινό, καμία νύχτα, μαλακός
  κύκλος ομίχλη. Βάση με βρύα, μετά ραγισμένη, μετά καινούργια: πιο παλιά βάση, πιο νωρίς στιγμή.
- **Το βιβλίο:** ποιος και πότε, για το καθένα. Τρία σωστά κλειδώνουν και ξυπνά ένας στίχος· τα λάθη δεν λένε τίποτα.
  Όλα σωστά: ανοίγει η πύλη.
- **Το κόλπο:** one line for each board (below).

## What is known: the book (`oracle_kb.py`)

- **Twelve moments** are taken from the script's truths, a few split into their frozen images. Each has a time of day:
  1 Ο γλύπτης (μεσημέρι), 2 Ο όρος (δειλινό), 3 Το πρώτο πρωί (πρωί), 4 Το πέπλο (δειλινό), 5 Το όνομα στη βάρκα
  (μεσημέρι), 6 Το τραγούδι (νύχτα), 7 Η μέρα χωρίς κύμα (πρωί), 8 Τα χίλια πρόσωπα (νύχτα), 9 Ο καθρέφτης (δειλινό),
  10 Το λάθος (ομίχλη), 11 Ο Φύλακας (ομίχλη), 12 Η αρπαγή (ομίχλη).
- **Nine persons:** Ο Θήρων νέος, Ο Θήρων γέρος, Ο Φύλακας (his three forms), Η Ιόνη, Η ψυχή της Ιόνης, Η θεά, Μια
  Πενθούσα, Ο Παρατηρητής, Εσύ (the half statue).
- **25 rows (person in moment):** each gives the pose, what is held, the veil, where the person looks and what lies at the
  feet. The page writes them out under each moment, beside a short passage in Greek. Some rows are invented where the
  script is silent (the times of day, the poses). None goes against the script.
- **The statues are faceless.** Theron could not carve a face from outside, so no statue can be named by its face. A
  statue is named by what it lived through.

## The boards

| # | Name | Statues | The idea (the aha) | Το κόλπο |
|---|---|---|---|---|
| 1 | Η σμίλη | 3 | Teaches reading, the gaze and "each person once". The statue with the chisel is not Theron, who is already found kneeling before the goddess: it is Ione, carving her name on her boat. The chisel was the only thing she ever carved with. | Ένα εργαλείο δεν λέει ποιος το κρατούσε. |
| 2 | Η θάλασσα χωρίς κύμα | 6 | The bases tell the order. A tempting pair fits by itself: Ione waking at dawn, arms raised, looking at Theron carving at noon with the chisel. Only the bases refute it: the veil-bearer's mossy base is older than the Mourner's, so he is young Theron, so the chisel is Ione's, so the arms raised at dawn are **the goddess holding the sea still** and looking at Ione. "It was not chance." | Δύο εξηγήσεις μπορεί να ταιριάζουν ζευγάρι· ρώτα τις βάσεις ποια ήρθε πρώτη. |
| 3 | Το άδειο βάθρο | 8 + an empty plinth | Nine names for eight statues. Old Theron, found because he "must stand somewhere", holds the mirror in the mist and looks at the **empty plinth**. In the mistake he looked at the half statue: the plinth is you. Ione's soul looks at it too. Standing on it, the light of its moment falls on you, and water appears at your feet: the abduction, the game's own opening. The arms raised at dawn, which board 2 taught to read as the goddess, are Ione here. | Μέτρα τα ονόματα και τα αγάλματα. |

Lines that wake: board 1 "Μια φορά μόνο σκάλισε κάτι η Ιόνη..."; board 2 "Δεν ήταν τύχη. Τη μέρα χωρίς κύμα η θεά
κρατούσε τη θάλασσα ακίνητη."; board 3, at the end, "Ο καθρέφτης δεν δίνει ψυχές, μόνο εικόνες. Στο μισό άγαλμα μπήκε
η εικόνα της: εσύ."

## Proof (`python3 -I oracle_trial.py`, the full output in `proof.txt`)

For each board:
- **Unique:** exactly one naming fits everything seen. The solver checks every assignment by backtracking over each
  statue's own candidates.
- **Each step forced:** the book's order of reasoning, checked step by step. A step may use only the statue's own look,
  the statues already known, and "a name that must stand somewhere" (no other statue can bear it).
- **Clues needed:** how many namings fit if one kind of clue is taken away.

| | Board 1 | Board 2 | Board 3 |
|---|---|---|---|
| Namings that fit | 1 | 1 | 1 |
| Candidates per statue from its own look | 1, 1, 2 | 2, 2, 2, 2, 2, 1 | 3, 4, 2, 3, 2, 2, 2, 1, 2 |
| Namings fitting each statue alone, names all different | 1 | 2 (the trap) | 4 |
| Without the gaze | 1 | 2 | 2 |
| Without the bases | 1 | 2 (the trap: 1 T1@1, 2 I@3, 3 T2@9, 4 A@2) | 2 |
| Without the shadows | 1 | 2 | 2 |
| Without the objects | 1 | 1 | 4 |
| Read alone (entry points) | 1, 2 | 6 | 8 (and 9, once she stands on it) |
| Steps "a name that must stand somewhere" | 0 | 1 | 2 |
| A book filled at random | 1 in 3.4e3, 0/400 won | 1 in 1.4e11, 0/400 | 1 in 2e18, 0/400 |
| Each statue filled from its own look only | 196/400 | 10/400 | 1/400 |

Board 1 is the lesson: its clues overlap. Board 2 needs the gaze, the bases and the shadows. Board 3 needs all four
kinds. Every statue can be read, and the gate reached, without crossing the empty plinth (`reachable`).

The order of reasoning for the last board:
1. 8 = young Theron, the sculptor. Bent with a chisel at noon, dust at its feet, looking at 7. Ione with the chisel
   looked down.
2. 7 = Ione, the first morning. Arms raised at dawn, looking at 8, at Theron. The goddess on the still sea looked at
   Ione, not at Theron.
3. 2 = the goddess, the mirror. She must stand somewhere, and only 2 can bear her: standing at dusk, so either the
   condition or the mirror. Its cracked base is newer than 7's moss, so it is the mirror.
4. 1 = old Theron, the mistake. He too must stand somewhere. At night he held a chisel, and 3 and 4 have empty hands; at
   dusk stands the goddess. That leaves 1, in the mist. It looks at the empty plinth, and in the mistake he looked at the
   half statue: **the plinth is you**.
5. 3 = the Mourner (the half statue is the plinth).
6. 4 = the Observer.
7. 9 = you, the abduction. Standing on it, mist falls on you and there is water at your feet.
8. 5 = Ione's soul. In the mist, empty hands, looking at you.
9. 6 = the Guardian. It looks at 5, at the soul.

## Page check (`node check.js`, output in `check.txt`)

- **6,288 cases, 0 mismatches:** 3,003 random books (some names right, some wrong, some empty, some already locked)
  through `__game.check`, 3,000 random walks through `__game.simulate`, and 285 books wrong in exactly one place, each
  against the Python twin. Every book wrong in one place is rejected: never complete, and the wrong statue is never
  locked.
- **Lock-in-threes through the page's own book:** for each board, one statue is first named wrong, then all are named
  right one by one. The locks and lines come exactly as the rule says (0, 0, 0, 3/1, ... up to 9/3).
- **Each board's solution is played to the gate:** 3/3, 6/6 and 9/9 locked, the gate open, and she walks through.
- **By hand:** a drag on the stage and the arrow key ↑ both take her beside statue 2 of board 1, and Enter opens its card.
- No page errors.

## Files (all here, in `smart/oracle/`)

- `play_oracle.html`: the page. It is built by `build_page.py` from `page_tpl.html` and `oracle_data.json`.
  `window.__game` gives `boards`, `tableaux` (with each answer), `answer(t)`, `check(t, json)` and `simulate(t, moves)`,
  plus `playSolution`, `setEntry`, `read` and `state` for the test.
- `oracle_trial.py`: the boards, the proofs, the export, and the cases (`python3 -I oracle_trial.py cases 6000`).
- `oracle_kb.py`: the book (moments, persons, rows, the Greek passages).
- `oracle_solver.py`: the constraint model.
- `design_search.py`, `exh.py`, `smart_search.py`: the searches that were used to find which parts to wear away (the
  answers were chosen by hand).
- `check.js`, `cases.json`, `check.txt`, `proof.txt`.
- `shot_whole.png`: the last board at its start, 390x844 at scale 2.
- `shot_oracle.png`: the same board after four steps of its solution, three statues locked.
- `boards.png`: the three boards at phone size.
- `cards.png`: six close-up cards.

## What is weak (honestly)

- **Reading is most of the work.** Once each statue's candidates are listed correctly, board 3 has only 4 namings with
  distinct names. The clever steps are a handful: who must stand somewhere, the gaze, the base order. The rest is careful
  matching against the book, more diligence than insight. Obra Dinn hides this because it has 60 people and the whole
  ship.
- **Look-alike rows need broken statues.** The rows are distinctive, so ambiguity comes mostly from wear (broken heads,
  hands, bases). On board 3, one statue has lost head, hands and base. It reads as "an old oracle", but wear is the
  designer's lever, and it can feel arbitrary.
- **The text load on a phone is real.** Twelve moments with their rows, and the selects. The close-up card carries its own
  book line, so naming does not need scrolling, but reading the story does.
- **The walking is a frame, not logic.** It only brings her to the clues. The one place where space matters is the empty
  plinth, which shows its light only while she stands on it.
- **One "aha" per board,** and it is a story aha as much as a logic aha. That is good for EIDOLON, but thinner than Obra
  Dinn's cross-referencing over many scenes.
- **The figures are coarse 2D:** five poses and a few props. The game would need modular 3D statues (one body, five poses,
  the props, breakable head and hands, the three base ages).

## How it would grow into a whole game

- **One book for the whole game.** Each level's statues (Mourners, the Observer, the Guardian, the thousand faces) enter a
  single book of about 40-60 names. It is checked in threes across the game, as the Obra Dinn manifest is. The book
  becomes the "thousand faces" the script already has.
- **A new kind of clue per chapter, each from the script:**
  - mirror-written inscriptions ("you are inside the glass");
  - still water that shows what a broken statue held;
  - the lamp that shows footprints (where a statue walked);
  - the cymbal that makes bronze remember;
  - the Hours rune (see a statue as it was 10 s ago, whole);
  - the masks (statues see you as what you wear).
- **Theron's lies against Ione's truth.** The script says the truth comes out of the contradictions between his wax
  tablets and her memories. Some statues would be his: carved from outside, they show what he wished, a false clue. The
  player must find which statues lie: a deduction about the clues themselves, as in Golden Idol.
- **Space that matters:** a gaze seen only from its own line, a shadow only when a sun-stone is turned, the plinth that
  must be stood on. The clues are earned by walking, without pushing anything.
- **Production:** a tableau is data (rows, wear, layout) over modular statues. The knowledge base is the script itself.

## Can deduction be the core of EIDOLON, or a layer?

**My view: a layer, and a strong one. Not the core.**

- **For deduction as the core:**
  - EIDOLON is a mystery of faces and identities. The script is built to be assembled piece by piece ("Ο παίκτης δεν τη
    μαθαίνει ποτέ με αυτή τη σειρά").
  - Naming statues earns the story line by line, which no spatial puzzle does.
  - Obra Dinn and Golden Idol prove that deduction can carry a whole game.
- **Against it as the core:**
  - The swipe-and-space game the owner has built becomes only a way to walk to the clues.
  - Deduction content costs art per statue, and it scales with hand-made scenes.
  - It is text-heavy on a phone, and the owner judges by pictures.
  - Its cleverness lives in a few relational steps per board, around a lot of matching.
- **Where it is best:** as the game-long book of the thousand statues, with one oracle chamber per chapter between the
  spatial levels. Each chamber names the statues the player has just walked among. Each lock wakes a line or a memory,
  and the complete chamber opens the next level.
- **What it could add to the core:** a chamber could hand the spatial levels one fact as a tool, for example "this
  statue's gaze is the Guardian's". That ties the two together without making the walking a mere interface.
