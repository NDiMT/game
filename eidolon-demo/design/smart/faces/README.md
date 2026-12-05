# Faces (5/12/2026)

The owner: "completely other ideas, the size of the change doesn't matter, I want the smartest puzzle game." This is one of
four families tried at once: rules you change, like Baba Is You, but the rules are faces you wear.

Theron carved a thousand bodies, and the face is what gives a body its soul. The heroine is a soul in marble with no face
of her own. She wears one face at a time, and the face drives whoever wears it, statues and her alike.

## The rules (as on the page)

- **Moving.** One swipe moves her one square, and she faces that way.
- **The one verb.** A swipe into a statue swaps faces: she takes its face, and it takes hers. She does not move, and now
  faces it. The swap is blocked when neither has a face.
- **What the faces do.** After every swipe that is not blocked, each face acts on whoever wears it:
  - **Ione's face:** it moves no one. The Faithful come to it, and only its wearer passes the gate.
  - **The Faithful's face:** its wearer steps one square toward Ione's face, wherever that is. It tries the farther way
    first, then the other. If a Faithful steps onto her while she wears Ione's face, it takes her. If she wears the
    Faithful's face, she is dragged.
  - **The Gorgon's face:** its wearer's gaze runs straight ahead, to the first body. A body with a face turns to stone,
    her included. A body with no face is only marble, and the gaze stops at it.
- **Plates and bridges.** Plates hold up the bridges of their letter while anything stands on them.
- **Losing.** If Ione's face turns to stone or sinks, it is lost.
- **The trick.** The rules apply to her too. And when she takes a face, she is looking at whoever takes hers.

## The boards (`faces_trial.py`, `BOARDS`)

| Board | Swipes | Shortest ways | States (dead) | Random player, 400 tries | The idea |
|---|---|---|---|---|---|
| 1. Her face | 5 | 1 | 17 (0) | 78% | She has no face. The gate lets only Ione's face through. Swipe into Ione's statue and the faces trade places. |
| 2. The Gorgon | 13 | 1 | 236 (94) | 1.2% | Faceless she crosses the gaze; with Ione's face she cannot. Take the Gorgon's face and give it to a statue that looks away. Looking at Ione's statue while she wears it turns Ione's face to stone. |
| 3. The Faithful | 9 | 1 | 73 (14) | 23% | The Faithful comes for Ione's face, farther way first. Step left first so it walks along the top and down into the gaze, where its stone shields her way up. Going straight right, it comes down in her column and she is caught or blocked. |
| 4. The stone on the plate | 13 | 1 | 4,437 (2,921) | 1.8% | The bridge needs a weight on the plate for good. Faceless, she stands in the Faithful's way and steers it onto the plate inside the gaze: its stone holds the bridge and shields her crossing. Take Ione's face first and it comes for her. |
| 5. The trade | 11 | 1 | 235 (110) | 0.2% | Take the Faithful's face to disarm it, and it drags her. Trade it for the Gorgon's: the statue that takes her old face walks into her own gaze and turns to stone. Then give the Gorgon's face to Ione's statue, which looks out to sea, and take Ione's. |

## The page

- `play_faces.html`, built by `build.py` from `page_tpl.html`.
- Isometric, swipes and arrow keys, with Back, Start over and Solution.
- Statues are veiled and coloured by their face: rose for Ione, lilac for the Faithful, bronze with snakes for the Gorgon.
- A small wedge shows the way each body looks, and the gaze is a red line.
- Masks fly across when faces are swapped.

**Check.** `mkcheck.py` + `check.js` ran 7,500 random move strings against the solver, with 0 mismatches. Each solution
was played through the page's own controls to the gate (`shot.js`).

## What is weak

- **Easy boards.** Boards 1 and 3 are easy (78% and 23% for a random player). The hardest, board 5, is 0.2%: close to 0, not 0.
- **Designed by hand.** Random search gave boards that solve by dancing back and forth between two statues. They were
  dropped; the five kept were designed by hand, except board 4, which a search found on a hand-laid layout (plate, bridge, Gorgon) and which reads clean: one swap, no step back.
- **The Faithful.** The Faithful is the hardest face to design for, because it moves every turn while Ione's face is
  anywhere. A decoy board (give Ione's face to a statue by a plate, so the Faithful stands on it) only came out as long
  walks round a ring.
