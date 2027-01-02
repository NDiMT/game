# The next round

State on 01.01.: the demo stands from the title to the lit Signal. A new world, four people with their own bodies and voices, three lands, seven kinds of beasts, fights, making, Eaves with four who talk, sell and teach, the Left Luggage below, three nights, the anchor. Co-op by code, up to four. All in a page of 3.0 MB plus the engine (9.4 MB packed).

## First: one evening with real phones (nobody could do that here)
1. Two phones, one of them three years old. Look at: seconds to the title, heat after 20 minutes, whether tier low comes by itself, whether the thumb reaches skills and guard.
2. Two people who do not know the game. Say nothing. Write down the minute in which each of them first asks "what now?".
3. What to do with it: tier limits in `picture/picture.gd`, sizes in `face/sheet.gd`, wants in `data/people.json`.

## What is weak today, the worst first
| what | why it matters | where |
|---|---|---|
| One bot of three (Barnaby, world 11) went from a new world to the lit Signal without gifts, on night 3; Tuva (world 7) had it whole on day 4 and died before lighting it, Odile (world 5) never found her way in six days. The same start, filmed again, went another way and did not get there. No human has done it | pace of days 2 to 4 is a guess | `tests/player.gd`, `bot=story` |
| Food and light kill a careless player often on nights 1 to 3 (bots died mostly of the dark hand, skulks and hunger) | may be too hard for two who talk | `data/day.json`, `data/creatures.json`, `data/defeat.json` |
| Nights look alike: blue-green, one fire | a third of the time | hours in `picture/picture.gd`; give each land its own night |
| Foes are small and dark in dusk grass | unfair hits | `creatures/beast.gdshader`, a rim of light in the fight only |
| House, Signal and anchor do not open when they hide the player | blind for a second | material "hole" in `mystery/` |
| Attendant and the fight on the square with three or four players: only tried with one | may fall apart | `creatures/attendant.gd`, `folk/rites.gd` |
| 27 programs (budget 25), sun draws to 40 on the square (30) | long start on old phones | fold `face` shaders; houses of Eaves into one mesh |
| 3042 of 3072 KB used | nothing new fits | see below |

## Then: what makes them come back (in this order)
1. **Days 4 to 10.** After the anchor comes down the world goes on, but nobody wants anything. One thing each night that answers the knock: the chain can be climbed a little further each time.
2. **Three paths** are written (`data/skills.json`, sworn at Eaves) and hardly seen in three days. Bring the first choice to day 2.
3. **A fourth land** under the Clatter, with its own beast and its own light. Needs about 250 KB: take the music in two voices instead of three and bake the trees at two levels.
4. **Seasons of the tide**: every fifth day the water stands higher, other finds on the beach.
5. Drawings for the book of what was found; a name for each world; a page "how we ended".

## Rules that proved good
- Look at the game every few seconds of a film, not at single pictures: `bot=story film=<folder>/ every=3`. Most faults (trapped in a hedge, resin burnt as firewood, the house nobody could mine) were only found that way.
- The page is built with `node tools/web.mjs` before anybody else sees it, never with `glsl=keep`. Then `page.mjs`, `two.mjs`, `face/try/touch.mjs`.
- Whoever adds a picture or a mesh says what goes for it: `node tools/size.mjs`.
- The page needs from where it stands: `room` (co-op), `db` (saves), `user` (whose save). Without `room` one plays alone, without `db` it keeps in the browser, without anything it still runs.
