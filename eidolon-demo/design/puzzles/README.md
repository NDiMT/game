# Ten puzzles (4/12/2026)

The owner: "put 5 agents on it and think of many clever puzzles that would make the game interesting; I'm very open to
proposals and styles of gameplay". Five agents, one angle each, with one brief (`BRIEF.md`: the game, what exists,
what was set aside, the owner's taste):

| Angle | File | Its two proven ideas |
|---|---|---|
| puzzle-game design | `ideas_design.md` | Leander's Lamp, Sunwise |
| the rule is the story (myth) | `ideas_myth.md` | Leucothea's Veil, the Grey Sisters' Eye |
| ancient physics and craft | `ideas_physics.md` | the Singing Bronze, the Chisel |
| other gameplay styles | `ideas_styles.md` | the Wake, the Veils |
| the structure is the puzzle | `ideas_structure.md` | the Quarry of Ione, the House at Four Ages |

43 distinct ideas. The top 2 of each were proven by a BFS solver (in the angle's folder) and then made playable,
isometric, by the same agent (`PLAY_SPEC.md`; `<angle>/play_<idea>.html`), each checked against its solver on 3,000+
random move strings with 0 mismatches and every solution played to the win.

The page for the owner: https://claude.ai/artifact/Edz6y5yYNZstxwxFV9D51h (`page/site/`: `index.html`, the ten play
pages with a back link, `img/` the paintings). Built by `page/build.py` from `cards.json`, `others.json`,
`index_tpl.html`. Each painting is the image model's repaint of the play page's proof board halfway through its
solution (`page/paint/<idea>.txt` its prompt; the second level's concept for the style, `ione5/views/front.jpg` for her).

Proposed first: 1 the Singing Bronze, 2 Leander's Lamp, 3 the Quarry of Ione.
