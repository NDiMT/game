# LOUD
*The mountain shouts back.*

A new phone game, separate from SENTENCE. The person who asked for it said, in short: remember Fus Ro Dah? Dozens of spells and attacks with logic behind them; combine wind and fire; some come out strong, some fumble. They like Dicey Dungeons, a 2-bit dithered look, humour and a world. They dislike reading rules, clones, bare mechanisms and arithmetic. English throughout. Nothing from Skyrim is used: no names, words, dragons or runes.

## The story, in one breath
Every night the mountain shouts and nobody in the village sleeps. A tiny GRANDMOTHER with an enormous voice puts on her scarf and climbs up to tell it to shut up.

## The shout
Eight syllables. Press on one, drag through up to three, let go: she shouts them. (Tapping them one by one works too.)

| syllable | is |
|---|---|
| KA | fire |
| VEL | wind |
| OSH | water |
| ZAR | lightning |
| DUR | stone |
| ISK | ice |
| GRO | growing things |
| AH | breath: said after, it pulls the thing in to her; said first, it makes the next one louder |

**One rule: each syllable happens to what is already there.** Order is everything, and life already taught you the answers. There is no recipe table: a body of stuff is simulated and each syllable acts on it. Results are never random. The guiding examples (keep their spirit; improve them if play says so):

- KA VEL firestorm. VEL KA blown back in her face (fumble). KA OSH steam, blinds. OSH KA boiling water. KA OSH VEL steam into its eyes. KA GRO bonfire. KA ISK lukewarm (fumble). KA DUR smothered (fumble) unless something keeps it hot. KA ZAR explosion, too close.
- VEL OSH driving rain, everybody wet. VEL ZAR thunder, deafens. VEL ISK blizzard. VEL DUR flying grit. VEL GRO seeds everywhere.
- OSH VEL wave. OSH ZAR electrified water, enormous, and bad for anybody wet. OSH ISK ice spear. OSH DUR mud. OSH GRO jungle.
- ZAR OSH electrocutes the shouter (fumble). ZAR DUR goes to earth (fumble). ZAR KA lightning starts a fire. ZAR GRO splits a tree on it. ZAR VEL static, tickles. ZAR ISK a pretty light that dazzles.
- DUR KA lava. DUR KA OSH obsidian blade. DUR ISK rock split by frost. DUR OSH landslide. DUR VEL dust in all eyes. DUR GRO roots break the rock.
- ISK VEL hail. ISK KA slush. ISK OSH thicker ice. ISK ZAR shatters. ISK DUR glacier. ISK GRO frostbitten (fumble).
- GRO KA wildfire. GRO VEL pollen: it sneezes. GRO OSH a huge tree. GRO DUR petrified club. GRO ISK bare branches (fumble).
- OSH AH a drink. GRO AH herb tea. DUR AH stone skin. ISK AH ice armour and brain freeze. ZAR AH hair on end, next shout charged. KA AH warm and dry. VEL AH a deep breath.

A fumble is always logical, always funny, always shows why, and most of them are the right answer to something (steam against an eye, slush under a goat, earth against its lightning).

**Three things that make it a game**
1. **The echo.** The mountain repeats the end of what she shouts. The LAST syllable of a shout hangs in the air and is the FIRST syllable of the next one, free and unavoidable. End on KA and the next shout already burns: VEL alone is a firestorm. End on VEL and KA will blow back at her.
2. **Hoarse.** A syllable she has just said rests for her next shout. No best combo for ever.
3. **The snow.** Loud shouts loosen the snow above, visibly. When it comes down it buries both. It can be her worst fumble or her best weapon.

**You see it before you say it.** As the finger touches syllables the thing really forms in front of her: a flame, then a firestorm. A shout she has said before shows its name and what it will do. A new one shows only itself, honestly formed, and "?" with a warning face if it would hurt her. New ones are written in THE BOOK, which stays between runs.

Everything stays in the world: wet, burning, frozen, muddy, blind, asleep, overgrown, electrified, on both sides. Next turn those matter.

## The climb (this first version)
About ten minutes: SNOWMAN, then a fork (GOAT or BELL), then the HUT (soup, or a trinket), then THE MOUNTAIN. She starts with five syllables (guided set on the first run, varied after) and gains one after each fight, chosen from two.

- **SNOWMAN**. Far too friendly. Snow and a carrot. Fire makes a puddle of him; water and cold make him bigger; stones become buttons.
- **GOAT**. Wool, horns, no fear. Burns, soaks up water, conducts when wet, eats anything that grows, slips on ice.
- **BELL**. An iron bell that walks. Lightning loves it, wind makes it ring, ringing loosens the snow, stone dents it, ice makes it brittle.
- **THE MOUNTAIN**. A face the size of the screen, a beard of pine trees, snow for hair. It shouts HER last shout back at her, whole. So the best shout is also the most dangerous one, and a fumble is worth saying to it. In the end it says sorry; it had a bad dream.

Each foe shows what it will do next, in its own voice, in one short line.

## The look
2-bit, four tones, big pixels, Bayer dither, 3D raymarched creatures and mountain (the renderer is src/stage.js, shared with SENTENCE), but its own world: open air, blinding snow, night sky, weather, a tiny figure in front of enormous things. She stands low in the foreground, seen from behind, scarf blowing. The shout must be the best thing on the screen: syllables as huge hand-drawn letters bursting out of her mouth, air visibly bending, snow flying, the thing itself crossing the screen, the foe reacting to that very thing (melting, soaked, on fire, frozen, blown), then the silence, then the echo coming back small.

Palettes (dark to light): slope `#0c1222 #34507a #9db8d2 #f6f3e6`, dusk (fork) `#190f24 #5a2d55 #d98873 #fff0d2`, summit `#08080f #3b2f6b #a58fd6 #f7f0ff`.

## Shared contract between engine and effects
A body is `{fire,water,ice,stone,plant,charge,wind,steam,dust,mud,lava,glass}` each 0..3 (float), plus `move`: `still|push|fall|swirl|burst|rise|inward|back`, `size` 0..3, `at`: `mouth|foe|you|both`, and `form`: a short id such as `firestorm`. The engine returns the body after every syllable (including the echo). Effects draw ANY body from its numbers, and give special care to the well-known forms.

## Promises
1. A stranger can predict most pairs before saying them, and laughs at the rest.
2. Every ordered shout gives its own result; no two syllables are interchangeable.
3. The best shout depends on the foe, its state, the echo, the hoarse syllables and the snow. No single shout wins.
4. Fumbles are never random and never a wasted click: something visible happens.
5. No rule page is needed. Three one-line hints at most.
6. Text on screen is short. No arithmetic to read: damage appears as it happens.
