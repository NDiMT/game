# Project memory: EIDOLON (and how the owner works)

Read this first in every session. The deep method for levels, looks, the heroine, the intro and the music is the
project skill `.claude/skills/go-level/SKILL.md`: load it for any work on the game.

## Working with the owner
- Reply in **Greek**, short, direct, actionable. The owner judges by **images and videos**: show the result (a
  contact sheet, a short clip, a before/after), not a description of it.
- Do exactly what was asked. **Never change what was not asked for**: the heroine was once turned to a profile so
  her pose would read, and the owner answered "you turned her and I didn't tell you to". When a change of staging
  or design would help, ask first.
- When the owner names a side ("the right arm"), it may be the side **of the picture**, not hers. Check both.
- Videos only when asked; short check clips of the thing being fixed are fine.
- Show the **whole level**, its full frame, not only a crop of what changed (the owner, 23/11: "and show me the whole
  level"); a close-up may go beside it.
- Game text is English. Controls are swipes. The title is plain "EIDOLON".
- Commit and push at the end of every turn (see Git below).

## Security (always)
- API keys live outside the repo (`~/.config/eidolon/`, `~/.tripo/`). Never print, log or commit them; never open
  the curl config files. Filter tool output with `grep -v -iE "key|token|secret|auth"`.
- Before every commit, after `git add`: `python3 eidolon-demo/tools/keyscan.py` must print `clean`.
- Do not add new scripts that call paid APIs to the repo without the owner's OK. Use the copies in
  `eidolon-world/dev/intro/amphora/tools/` (`gen.py` images, `genvid.py` video, `genmus.py` music, `gentts.py`
  voice); run them from a scratch directory.
- Never put the owner's email or personal details in anything sent outside.

## The game (state on 17/11/2026)
- Godot 4.5.1, Compatibility renderer. `eidolon-demo/`: `main.gd` (engine), `ch1.gd` (the chapter and the GO levels:
  Lara-Croft-GO-like, turn-based, swipes). Levels: `FLIP=gowake` (1, The Waking), `goveil` (2, The Veiled), `gosea`
  (the Drowned Sanctuary), `gomoon`, `goquarry`. Autoplay: `-- godemo`.
- **Level 1, The Waking**: intro film (the amphora; the Theme under the narrator; drawn by Godot itself, not a video:
  the owner found the video poor; see the skill) → start screen (faded level, black thin EIDOLON logo and PLAY, the Theme) → PLAY → the Lament. Ione
  kneels facing her way, both hands on the front knee, back and head bowed; after a second of stone stillness she
  rises in moments (8 s clip: breath, hands to the knee, weight forward, push, lunge, step, back up, head last).
  She turns the winch; the stones come up out of the water with foam on the water and on them (the owner, 20/11: "when
  the rocks come out of the water they make a strange flash": foam round each stone's own slab was tried, and he liked
  the first, the foam drawn from the shore map, better; the flash was "a white flash passing over the whole stone": now
  the stones are wet already under the water, so nothing about them changes at once as they break the surface, they dry
  softly from the top down, their sheen and foam fainter, the foam coming in over a moment, its blobs from a hash with no
  `sin` in it, which a phone's graphics can take so loosely that every cell comes out foam; and then, still "a strange
  flash like a glint": the shore map holds all the rising stones' outlines as one, so as the first broke the water its
  foam ran out as a white line round the stones still under; now each stone's foam keeps to the water nearer it than the
  others' middles, `others` in `IVW_CHURN_SH`, `_ivw_riser_middles`; and then "they start dark and make a strange
  flash": wet, darker and cooler, they came up grey-blue and whitened all at once as they dried; now they are never wet,
  `wet_k` 0, and come up in their own colours, only the foam on the water and a little on them; and then (21/11) "this
  ridiculous flash": the fine line of light where stone meets water (`wline_k`, a band 5 cm over it) lay on each flat top
  as it came through the water, so the whole top went white for a frame: off on the rising stones while they move, back
  once still (`_ivw_wline`); and the foam that boiled over each stone as it neared (from the winch's first turn, their
  tops lying 0.32 under) and the burst read the shore map's green, all their outlines as one, so white lines ran round
  the stones still under: no boiling now, and each stone's foam reads its own outline, `gowake/shore_risers.png` (a
  channel each, `tools/go/shore_risers.py`; run it again after a rebuild), coming in over 0.5 s a breath (0.3 s) after its
  top breaks the water, when its rock has come up to where it meets the water; its drops fewer and softer; no `sin` in
  the foam's hashes); she climbs to the
  glowing gate, steps into its light, and is lost in it in a flash (the gate alone lights) and rising motes; a
  moment's hold, then the light fills the picture and level 2 begins in it (`_ivw_to_veil`: the scene reloads with
  `Engine` meta `ivw_next`; `IV_ONE=1` stops after level 1). The dark end screen (EIDOLON alone: no "tap to ..." words,
  the owner, but the film's "tap to skip") comes after level 2 (the owner, 18/11: "after level 1"). **The story is in
  `eidolon-world/dev/EIDOLON_SCRIPT.md`: read it before writing any line.** The player is one of the statues Theron
  carved to make Ione's face again (not Ione). **One line only, at the start of each level; nothing in its middle,
  nothing at its end** (the owner, 18/11). Short and clipped ("πιο κοφτά"), the levels telling the story in turn:
  level 1 "Theron searched for her / long after hope was gone." (the owner: "Theron attempted to find her", a little
  more beautiful); level 2 "He tried to find her face again, / so he carved a thousand statues, / but none was her." (the owner's own
  words, 18/11; three lines, each within a phone's width: a line wider than about 0.85 of it runs off the screen). Letter: the
  Cormorant Garamond upright (`fonts/CormorantGaramond-Variable.ttf`, weight 520, 47 px at 720 wide), high in the sky,
  its lines coming one after the other, each rising a little (`_ivw_story_write`; the owner chose it of three, 18/11);
  at the screen's foot was tried (`IVW_STORY_AT`) and he kept it high ("leave the texts at the top", 20/11).
- **The film's textures** (`intro/vase/`): three texture arrays (`strips.jpg`, `pans.jpg`, `texts.png`, sliced in
  their `.import`), the vase and the words at the film's full size. A phone gives a canvas shader 16 textures, and
  Godot takes three of them plus the six highest units for itself. With one texture per piece (17 sampled) the film
  was not drawn at all on phones, while a desktop browser (32) showed it. Keep any canvas shader to 8 textures or fewer.
  On a phone taller than 16:9 the film fills the height, enlarged up to 1.22 so the scenes' frames still show. Fitted to
  the width, the bands were drawn out in streaks above and below.
- **The Observer** (the veiled colossus in the sea at the waking) is smooth marble softly lit, as the concepts paint
  statues (the owner, 18/11: "smoother and better lit"): `smooth_k` 4, its own light from the front left (`form_key`;
  never `key_dir`, which `light()` uses to keep the sun), shade baked into its folds (`tools/go/bake_ao.py`).
- **Backdrops in one piece, without a horizon** (the owner, 18/11: "no horizon line", "in general, backdrops in one
  piece, without a horizon"): the line is taken out of the painting by an edit in Gemini (`gen.py` with the painting as
  its reference and "keep everything exactly as it is, change only one thing: there must be no horizon line ... the
  statues stay whole, bases included"); done on all three levels' backdrops. A mist laid over the band by code was
  turned down: it ate the far statues' bases ("the base of the statues is missing"). In the game the water's glints and
  small waves come in slowly over 0.22 of the screen below the haze (`far_w` in `IV_SEA_SH`), so no line marks where the
  sea begins.
- **What stands in a backdrop is seen as the level is** (the owner, 26/11, of the sixth level's crowd of veiled statues
  painted at eye level: "I want care with the background, it does not match the perspective at all"): statues, islands,
  ruins in a backdrop are seen from the game's own eye, from above at its pitch (35°) and yaw, as the level's own things
  are: never frontal, at eye level or from below. Build them in 3D and have the image model repaint the render (the
  skill's "Where perspective and fit matter, 3D first"), or paint them into the game's own frame, where the model sees
  the level's perspective and its statues; check them beside the level in a whole still before showing.
- **Each map a series of clever puzzles on a great structure** (the owner, 27/11, after asking what kind of puzzles
  Monument Valley has and how long its chapters last: "I don't want the perspective thing, but I want each map to be a
  series of clever puzzles on large structures"): a level is one large built structure (a sanctuary rising in tiers out
  of the sea, a tower, a ruin over many islands), five to fifteen minutes of play, a run of three to six puzzles in a row
  joined by the way (each opens the way to the next), its mechanism growing through them, and things carried from one to
  the next; never the eye's perspective as a rule (paths that join because they look joined). As every level, it is
  first a playable isometric preview, then built in the game.
- **Something adorns the foot of the screen** (the owner, 26/11, of the sixth level: "I also want something to adorn the
  bottom part of the screen"): no level leaves the bottom of the picture as empty water; things in the water there, part
  of the scene (not before the eye: "Nothing before the eye; details in the water instead").
- **Start screen**: plum dark, cream EIDOLON and PLAY, a subdued veiled statue behind (`ui/start_statue.jpg`); the
  film opens and closes in the same plum. **For the tests** (the owner, 19/11: "while we test it, a choice at the start
  of which level I begin from"): under PLAY, "level" and the numbers 1 2 3 in the story's letter; 1 is PLAY, 2 and 3 go
  through a warm white straight into that level (`_ivw_jump`, as a gate leads on); a touch anywhere else is PLAY.
  `IVW_LEVEL_PICK` false takes them away for the game itself. `IV_TEST_PICK=<n>` makes the autoplay touch one.
- **Play it in a browser**: https://ndimt.github.io/game/eidolon-waking/ (the owner OK'd publishing there). **Upload
  each new build there without asking** (the owner, 19/11: "don't ask me every time, upload it"); check it in a headless
  browser first (every level it can reach), and say it is up.
- **Sounds: none since 20/11, only the music** (the owner: "I don't like the sounds at all; what if you left only
  music?"): `IVW_SFX_ON` false in `ch1.gd` (the film keeps its own sound); the effects are left out of the builds
  (`sfx/*` in the presets' exclude filter), not made ready in the warm-up, her steps not followed; `IV_SFX=1` plays
  them again on a desktop. How they were made and played, kept for the record:
- **Sounds** (`sfx/`, `_ivw_sfx`): **only real sound effects** (the owner, 18/11: "cut the melodic sounds, only normal
  sound effects"). The Lyria cues (a note at PLAY, a sigh on each story line, a swell for the stones, the gate's rise, a
  pluck for a swipe where she cannot go) are no longer played and are left out of the builds (the presets' exclude
  filter); their files and notes stay in `sfx/` and `design/sfx/README.md`. The real sounds, cut from CC0 recordings
  (`tools/sfx_real.py`, sources and levels in the README): a step at each footfall of her walk (`IVW_STEP_AT`, read from
  the walk clip's place), a stone's water and foam as each breaks the sea, the winch's ratchet and clank, the block
  dragged and falling, the gate's light on the flash. No audio bus made while the game runs and no dip under the sounds:
  with one, a phone's browser played nothing in the level. `IV_SFX_LOG=1` logs their moments. A phone's speaker plays
  little under 300 Hz: give a sound its presence (2-4 kHz) and judge loudness by ebur128 beside the music, not by peak
  (on an Android phone the owner heard nothing 5-10 LU under the music). `#sfxtest` after a page's address plays each
  sound in turn every 3 s with its name (`IV_SFXTEST=1` on a desktop).
- **Smoothness** (the owner, 18/11: "it catches a little, above all where the stones come up"):
  - A phone's browser builds each new shader the moment it is first drawn, and the picture stops while it builds. Make
    one `Shader` per kind of effect (`_ivw_shader`), never `Shader.new()` per effect. Draw each kind once, unseen,
    while the plum covers the level (`_ivw_warm`: at the film's end, or behind the start screen).
  - In a browser a sound is decoded whole the first time it plays, and copied whole every time it starts. Keep every
    stream (`_ivw_stream`) and make it ready at a quiet moment (`_ivw_sounds_ready`): the film's sound and the theme on
    the film's first plum, the lament and the effects under the warm-up. Let a long piece's start pass before anything
    moves.
  - Pose nothing hidden each frame. Hidden drawn figures (`fig`/`wfig` in `main.gd`) and her hidden bodies
    (`_go_bodies_rest`) cost a phone most of its frame.
  - The 3D is always at full resolution in the GO levels (the owner: "I want it in high resolution"). The engine's own
    watch (`main.gd` `_keep_smooth`) lowered it to half, without shadow detail or MSAA, when frames came late; `ch1.gd`
    turns it off for `go_demo`.
  - `IV_HITCH=1` prints long frames, and every 3 s the frame's work, draws and triangles. Script work for the waking,
    measured without a screen: 5.9 → 1.7 ms a frame.
- **A long way at one swipe** (the owner, 19/11: "on long ways it takes ages with swipes from node to node"): a swipe
  takes her on **straight** along the way while it has only one way on and nothing beside it to work (`_ivg_run_path`),
  and stops where it turns, where there is a choice, beside a stone, a mirror or the volute, at a gap, before a shut
  gate, at the gate's ring, or where her standing changes the trial (level 3: where the light would reach the ring,
  `_ivm_open_at`); one smooth walk, each node still a move. Round the corners too, at first, it walked level 1 to the
  gate at one swipe: "if she walks the whole way by herself the game has no point" (the owner). A swipe during it along
  the same way is let be; another way stops her at the next node and is done from there (`_ivg_run_keep`). Swipes:
  level 1 four, level 2 seven, level 3 eleven (a node a swipe: 9, 9, 18). The autoplay follows its solution on by the
  nodes walked (`ivg_last_run`). `IV_RUN=0`: a node a swipe.
- **The change of level after the gate** (the owner, 19/11: "a little shorter"): the motes' hold 0.6 s (was 1.6), the
  end of the vanishing 0.3 (0.8), the light filling the picture 1.0 (1.6), the next level out of it 1.2 (1.8).
- **The old island is not built in the waking's levels** (`iv_no_old`; `IV_OLD_WORLD=1` builds it): main.gd built the
  first chapter's whole world (5,409 pieces joined into 178 meshes) under every level, far off and never seen; it was
  1.5 of the 1.7 s each level took to make on the cloud machine (a phone some seconds, at the start and at each change
  of level). Now 0.16 s. `IV_HITCH=1` prints how long a level took to make.
- **The builds leave out what no level opens** (found by tracing the files a whole play opens, film included): the old
  props and their pictures, the mirrors, the old heads (`WebWake`/`AndroidWake` exclude filter), about 10 of 69 MB.
  A prop a level comes to open must come out of that filter: level 5's veiled bust (`props/observer.glb`) was in it,
  and its page crashed in the browser check (21/11); check the pack with `tools/pck_list.py` for each new prop.
- **The camera** holds the whole map and follows her a little, smoothly and a little behind; on larger maps it goes
  with her but shows little past the edges (`_ivr_follow` in `ch1.gd`).
- **Music per level** (`_go_level_music` in `ch1.gd`): waking Lament, sanctuary Requiem, moon Elegy, quarry Stone,
  any other Last Light; the Theme under the intro and the start screen. The owner liked the Theme, the Lament and
  its four variations. Dark orchestral, never piano, a wordless female voice only at moments. The waking's levels'
  music runs on from level to level, the piece changing as it ends (the owner, 18/11): `music_radio.gd`, a node at the
  tree's root, outlives each level's scene; its `LIST` (Lament, Last Light) does not loop: at a piece's end, after a
  breath, the next begins; a level that follows another leaves it playing (`_ivw_music_on`); it fades only at the
  game's end. The list's pieces are made ready (decoded, in a browser) in the first level's warm-up and kept; the Theme
  is let go after PLAY. `IV_MUSIC_END=<s>` starts each piece that many seconds before its end, to try the changes.
- **The heroine Ione** is the owner's own design (`eidolon-demo/design/ione5/`): marble woman in spiral terracotta
  bands. Model: multiview → smart low-poly (owner's choice), rigged and built by `tools/ione4_build.py` into
  `hero_models/ione4r*.glb`. Review her clips with `tools/go/hero_look.py` (her colours, the game's eye).
- **Level 2, The Veiled** (`goveil/`, `FLIP=goveil`; built 18/11, the owner: "the second level, again a tutorial, where
  you push a box"): a marble block on a small quay at sea; a causeway of stepping stones with one stone missing; push
  the block onto the causeway's line, go round behind it, push it twice: it falls into the gap and becomes the missing
  stone; over it, up the stair, into the gate's light. Board `tools/go/push_trial.py gap` (9 swipes, unique, no dead
  end, the block needed), plan `tools/go/veil_plan.py`. `go_veil` rides the waking's sea, light, sounds and gate
  (`go_wake` is true for it too); what is the waking's own (film, menu, kneel and rise, winch) asks `not go_veil`.
  It begins by itself out of a warm light (`_ivv_begin`), she standing; its piece is Last Light; its one line "So he
  tried to find her face again, / so he carved a thousand statues, / but none was her." The hole (`holes` in the puzzle; `gaps` is the quarry's chasms): no
  walking into it; the block pushed into it falls in, its top flush with the way (`_ivv_push_in`), foam thrown out round
  it and kept round it after (the owner; its place in the shore map by `tools/go/shore_hole.py`: run it again after
  rebuilding the level), and the way's line and disc over it come up out of the water (`_ivv_way_parent`). Five statues, each different (the owner): kneeling,
  standing hand on breast, half out of an uncut block, seated, arms open (`props/statue_*.glb`: painted designs, Tripo
  P1 without texture, 40 credits each, welded and shaded by `tools/go/bake_ao.py --weld`); each model faces its own +x
  (the plan's turn sets that face toward the eye). **The three in the sea, since 20/11** (the owner: "the three statues on
  the left a little bigger, a little further out and a little more random, lit like the statue of the first"): about
  15% larger, 0.75 to 1.3 m further out, not in a row, on their pedestals still; then a little bigger still (2.2, 3.1,
  3.05 m) and each turned a little its own way from facing the eye (13, -17, 9 degrees; the owner: "a little bigger still,
  and turned at random, but slightly"), their pedestals grown with them (0.47; the kneeling one's 0.57, a little wider than its own base) and turned with them
  (the owner: "I want the statues turned together with their base": a pedestal's fifth value in the plan turns it about the
  up as the game turns its statue; the statues' own bases are square to their models) (`veil_plan.py` `sea_statues`, `turn`; the eye framed as before, on where they first stood, `sea_statues_first`); lit as the Observer is
  (`IVV_LIT_AS_OBSERVER`: its far haze, no shadow of their own, the low sun a little stronger on their edges). Its backdrop is its own (`goveil/backdrop.jpg`: the golden morning,
  far veiled statues at the horizon, horizon 0.362). Concept: `design/level2/concept.jpg`. Its block is a sandier
  marble than the slabs, a little uneven, with a few discreet veins a little darker than it, its own so they go with it
  when pushed (`vein_local`; the owner, 18/11, after a grey-blue with white veins was tried in levels 2 and 3 and turned
  down: "leave it yellowish as it was, with a few discreet marble veins"); its meander cut unevenly by hand, a darker
  shade of the same stone, not terracotta (the owner) (`props/block_meander.glb`, `tools/go/block_meander.py`, kept for
  the record). **Since 20/11 a true cube that tumbles, as level 4's** (the owner: "this holds for maps 2 and 3 with the
  cube too"): `props/block_cube.glb`, 0.92 m, its own colours, beige since 20/11 in every level (the owner: "not gold but beige"; then, of an outline of a smaller
  square in place of the meander, made and turned down the same day: "leave it with the meander, just make it beige";
  then "a more brown beige", "and the meander a little lighter"; and "in all levels the cube with the meander like the
  first": the fourth level's own lighter, softer colours for it are gone, it is the second level's; since 21/11 a light brown, `d6b18a` lit, in every level: "the stone with the meander in
  all levels light brown"; then a little lighter and greyer, `d2baa0` lit: "the cube with the meander a little lighter
  brown and greyer"; on 22/11 a lilac grey, `bfb4c9` lit, its meander white, `f6f1ef`, of ten offered: "the lilac
  grey with white, I liked it", see level 5; later on 22/11 in each level's own slabs' colours, its meander the colour
  of the way's line, drawn flat as the line is (the owner: "make the cube in the slab's colours, and the meander the
  colour of the path's line"), and then not liked ("I don't like the colour of the cube with the meander"); **since 23/11
  the lilac grey again, its meander plum, shaded as the stone is** (`bfb4c9` lit, `5e4a66`; of eight offered with a
  meander of its own colour, the owner: "make others, I don't want the meander white", then "lilac grey", m1 in
  `design/cube/options.txt`; `block`, `meander` in `IV_WAKE_PAL`, every level), its veins as discreet as before;
  its single great key cut in each face (`tools/go/block_cube.py ... one`; four small square keys on each face, two by
  two, as the fifth level's concept has them, were tried on 21/11, `four`, and the same day the owner: "put back the
  previous cube you push"); it tumbles over onto the next place, and into the gap
  too, as at every push (the owner, 20/11: "the same movement as the basic push"): shoved to its stone's edge, it rises
  onto that edge and goes over, out and down into the water (`_ivt_over_into`), a small splash as it breaks the water
  (`_ivv_splash`; the owner: "a small splash"), its top flush with the way (`_ivv_bside`); its foam is laid round the
  gap's own middle, where it comes to rest (`_ivv_plunge`), never round its origin (the owner: "the foam should be at the
  centre of the cube": round its origin it stood half a cube off). Once it has tumbled its origin (the middle of the face
  it was made standing on) is on a side, so every move that is not a tumble goes by the middle of its foot (`_ivb_off`;
  the owner, 20/11: "the cube falling into the water looks very strange, half of it goes into the stone"). In the empty sea at the bottom right, a
  rock and a smaller one beside it (the owner, 18/11), and the brown rock under the quay where she starts made stronger
  (its tops near the slab's, two more toward the eye; the owner): `rocks_after` in its plan, made after all the rest so
  nothing else of the level changes; it is built `ivory_level.py -- goveil/level.glb goveil/level.json 11 48 goveil/plan.json`, then
  `shore_hole.py goveil`. No leaves above it (the owner, 18/11). Bare branches at the top right were tried and turned
  down ("I don't like the branches, put something else, blurred"); the top right is narrow (the story's lines reach
  0.92 of the width). In their place a veiled statue stands before the eye at the lower right, blurred, dark against the
  light, one of the thousand (the owner: "fantastic, the blurred statue"; `goveil/statue_fg.png`: painted alone by Gemini
  on white, keyed, blurred into the picture (sigma 0.008 of the width), under the leaves' plum (0.55, 0.42, 0.58, 0.95);
  clear of the way, the gate and the rocks in the sea). A veil, a temple's corner and a rock ledge at the top right
  were tried first: too small there to read.
- **Both levels** (the owner, 18/11): the whole opening of each gate is white, and she stops just before it so she is
  seen until the flash. The way's line stays as it was: a pink and a neon terracotta glow were tried and turned down.
- **Level 3, The Mirror, built 18/11** (`gomilos/`, `FLIP=gomilos`; the owner: "a level 3, the script's third line, a matching map, a
  puzzle with no tutorial"): the sanctuary of Aphrodite on Milos in a pale blue and lilac sea; no busts by the way or the
  gate (the owner found them "staged"). Line (the script's next truth, the mirror): "He stole the goddess's mirror. / She
  let him." Puzzle, the owner's own rule ("the gate closed; moving the stone sends the light to the circle and the gate
  opens"): a beam of light, seen, leaves a statue (the owner: "the beam should leave from a statue, and be blocked by a
  stone"): a veiled marble woman standing in the water at the channel's lower end, a light in her hands (no plinth: the
  busts on plinths looked staged); it runs up the channel to the goddess's bronze mirror (on its square marble plinth,
  its light a light sky blue since 22/11 (`IVM_LIGHT_COL` 0.55, 0.82, 1.0, its core `IVM_CORE_COL` a white touched with
  the blue; the owner: "in the third map can you make the beam of light light blue?"; white the same day before it, "in 3
  make the light's colour white", and a white tried on 21/11 was turned down then, "the yellow beam was better";
  `IV_L3_GOLD=1` shows the warm gold);
  the bronze under its stand a round foot since 21/11, `_ivq_mirror`: the owner, "the metal part below round"; the
  plinth made round instead was turned down: "I didn't ask you to raise anything and break something else"; the
  fifth level uses the same mirror); a swipe into the mirror turns
  it; the stone and she herself (where she stands she casts a shadow) stop the light; the ring before the gate is unlit
  and the gate's door shut until the light reaches the ring (the owner: "the mirror lights the circle, which is off, and
  it lights and the door opens"), and then it stays open; the ring is entered only open. Laid on the concept's own map
  (the owner: "the same general map, the puzzle as it should be"): board `milos()` in `tools/go/light_trial.py` (18
  swipes, one way, no dead end, 60 states). The stair up beside the channel to the mirror (its only side on land) and
  turn it: the light goes onto the stone at the bridge's head; back down, over the crossing at the channel's mouth (her
  body cuts the light at its root there), up the other side; push the stone north into its niche under the highest rock;
  she stands in the light herself: one step back, the ring lights and the door opens; over the bridge over the chasm to
  the ring. The first design, `mirror_holster` in `tools/go/trials_designs.py`, made no sense to the owner. Concept
  `design/level3/concept.jpg` (the first, `concept_first.jpg`; the first concepts `concept_c/d/e` gave the rock its
  grey-blue), the light step by step `board.png`. Plan `tools/go/milos_plan.py` (asserts the plan is the solver's board).
  `go_milos` rides `go_veil` (its start, block, statues), and level 2's gate leads on into it (`_ivw_next_level`); the end
  screen comes after the last. The light (`_ivm_*` in `ch1.gd`): traced on the board as the solver has it, drawn live each
  frame and cut where her body or the stone stands; past the mirror it goes out while the mirror turns; the ring is a
  light lilac grey, unlit (`b6b1cc`; the owner: "darker", then "lighter"), until the light reaches it, then turns to the
  ochre of every level's ring (`_ivm_ring_tick`); the gate keeps its veil, its two leaves hung behind
  it swing open inward (the cloth never goes through them). The statue in the sea is still level 2's `standing` model (a
  placeholder); the sea's foam hugs her (`shore_statues` in the plan). No dark shapes before the eye here.
  **Its look, as the owner settled it (18/11, after many rounds)**: its own map and board as above ("I liked the base we
  had"), in the colours of a concept he chose (`design/level3/concept_colours.jpg`: the old map's blockout through the
  game's eye, repainted by Gemini in the colours of a concept made for a stepped redesign he did not keep,
  `tools/go/terraces_plan.py`, board `light_trial.py terraces`). Built like the other levels by `tools/ivory_level.py`
  (`-- gomilos/level.glb gomilos/level.json 731 24 gomilos/plan.json`): white slabs with chamfered, broken edges on
  slate grey-blue rock cut sharper and more aslant than the other levels' (`rock_style`), a few round white rocks like
  salt in the water (`salt_rocks`, `salt_rock()`), all coloured from the concept (`IV_MILOS_PAL`); no leaves above
  (the owner: "no blurry leaves above"), only rocks before the eye at the bottom corners, the concept's own dark slate
  cut out of it with their soft edges (`gomilos/rock_bl.png`, `rock_br.png`; the owner: "like the second picture"); the
  stone she pushes level 2's own sandy block with its few discreet veins (a grey-blue was asked for, tried and turned
  down), since 20/11 the cube, here 1.06 m on every side (`_ivv_bscale`): as high as the light runs over its floor (the
  mirror's disc 1.02 m up), so it still stops it; its one push, into the niche under the rock, slides (the niche's roof is
  too low for it to go over: its corner would rise 1.5 m); its backdrop the concept's own sky and sea
  painted alone by Gemini (no horizon line; a band of bright haze at 0.30, `horizon` 0.33 so the sea's glints come in
  below it). The light leaves the statue at the height of her eyes (the owner). The goddess a colossus (the owner: "a
  big statue of Aphrodite"),
  painted far off in the level's backdrop, which Gemini painted whole, in one piece (the owner, 19/11: "make Aphrodite in
  Gemini, further back, like low poly but big"; "no, the low poly is better"; "strange rocks in the depth"; "Aphrodite as
  she is, I liked her; the rocks behind"; "Aphrodite must be in front of the rocks, the rocks much further back; make the
  whole image in Gemini", not cut and sewn): `gomilos/backdrop.jpg` (source `design/level3/backdrop_whole.jpg`) is
  Gemini's edit of the backdrop he liked (the low-poly goddess, `goddess_lowpoly.png`, laid into the plain backdrop by
  `tools/go/backdrop_figure.py`: at the left, her head at 0.085 of its height, her hips into the bright haze band at
  about 0.33), with only the prompt he asked for, "Add a few strange rock formations far in the distance, behind the
  statue, subdued and faded into the haze. Keep everything else exactly as it is." (`design/level3/backdrop_prompt.txt`;
  the owner: "send the sky with the Aphrodite I liked as a picture and just tell it to add strange rocks, subdued, far
  behind"); the level's `horizon` stays 0.33. **Since 20/11 the goddess in it is the painted one, a little bigger and
  lower** (the owner: "in map 3 and map 4 the statue not low poly, but painted"; "Aphrodite a little bigger and a little
  lower"): `python3 -I tools/go/backdrop_figure.py design/level3/goddess_painted.png design/level3/backdrop_plain.jpg
  gomilos/backdrop.jpg 0.25 0.105 0.395 0.3 1 --onto design/level3/backdrop_whole.jpg 70,130,458,1240` (laid on the plain
  backdrop, then only the box about her, its edge feathered, set into the whole one, so its far rocks stay as they are);
  a little more haze over her (0.3, was 0.2; the owner: "the statue here a little more subdued"). On 22/11 (the owner: "can the backgrounds in 3 and 4 look more 3D? In 3 Aphrodite, in 4 the head") her
  light and shade were drawn out and she was shaded as a turning form (`tools/go/figure_volume.py round`), and turned
  down at once: "you didn't make them like 3D, you just made them more intense, I didn't want that"; the backdrop is back
  as it was. Then he said what he meant (22/11: "the 3D ones, make them slightly more intense, not much, and look more
  3D, slightly polygonal"): Gemini repainted her alone on green as a finely faceted low-poly marble statue, the same in
  all else (`design/level3/goddess_facets_gemini.jpg`, `goddess_facets_prompt.txt`); it kept her drawing and place (no
  shift, no change of scale) but not her colours, so only its light and shade are laid over hers within her, at 0.75,
  a little stronger than hers about their mean (1.18: at 1 she read paler than before), her colours kept (`tools/go/figure_facets.py` → `goddess_facets.png`), and she is laid in as before with a little
  less haze (0.25, was 0.3): `backdrop_figure.py design/level3/goddess_facets.png ... 0.25 1 --onto ...`
  (`figure_facets.py ... goddess_facets.png 0.75 green - 1.18`). A triangulation
  of our own (each triangle the mean of the painting in it) read as a filter over a picture: not used.
  Turned down on the way: the goddess smooth and polished or softly painted, darker, a whole backdrop with her big and the
  haze low, rocks laid in by us (`tools/go/far_rocks.py`) or painted too near, too many or below her. No birds over this level (the owner: "take
  those stupid birds out of the third level"). The 3D goddess is out of the plan
  (`GODDESS` kept in `milos_plan.py` for the record). Her 3D models, all turned down: a painted picture of her on a card
  in the world ("it's bad"), the Tripo P1 model smooth (11,660 faces) and flat with her light baked into its faces (4,200
  and 11,660: `props/statue_goddess.glb`, `tools/go/bake_painted_vc.py`), a Tripo P2 model with her light baked into its
  texture (a texture read raw from a .glb needs mipmaps, `_iv_mipped`, or it sparkles in dark specks far off). The story's line crosses her neck at the level's start; the camera's follow lifts the whole
  picture about 0.085 of the screen there, so her head is kept under the top by that. Turned down on the way: a smooth
  white island of marching cubes (`tools/go/milos_island.py`, still in the repo), a way of separate crooked stones
  (`node_slabs`), a deep blue-violet sky, a crisp sky with 25 grey rocks in the sea, the white island round slabs on a
  grey-blue course, and the stepped redesign's map. No rock tip comes through a slab (the owner: "grey stone passes
  through the white"): the builder sinks every rock vertex a little over a floor, in it or at its edge, under it
  (`rock_clamp` [below, above, margin] in the plan). Its rock and slabs are built with smooth normals (`smooth_normals`)
  for painted light and shade, a trial not yet on by default (the owner asked for "the actual light and shade painted, not
  a texture on the rock"): `IV_PAINT_LIGHT=1 IV_PAINT_AO=0.5` (`paint_light`: the light on smoothed normals in soft
  bands); levels 1 and 2 would need their own rebuild with `smooth_normals`.
- **Nothing before the eye; details in the water instead** (the owner, 23/11: "take the blurred things in front out of
  all the levels, but I'd like details in the water, like the ones you made at some point in between, in all the
  levels"; "the water lilies in 4 I liked"; "and they needn't all be striking"): the things before the eye at the
  corners (the leaves above, the rocks below, level 2's veiled statue, level 4's lilies with leaves, level 5's fallen
  column, the last two made dark and blurred as the second level's statue just before) are all hidden (`IV_FG_ON` false
  in `ch1.gd`; `IV_FG=1` shows them again). In their place things in each level's water, part of the scene
  (`IV_WATER_DETAILS`, `_iv_water_details`). First one each (an amphora, a statue's marble hand, a fallen capital, a
  bronze hand mirror: "I don't like these"); then twelve natural ones offered, lilies with a bud, reeds, petals and
  leaves, three a level (`design/water/options/`), all three a level for a while; **he chose one a level: level 2 the
  petals (2c), level 3 the lilies (3a), level 4 keeps the lilies he liked, level 5 a fallen Ionic column at the lower
  right with a drum broken off it beside it** ("the column doesn't look 3D": made to look carved and slightly polygonal
  as the third level's goddess, see `design/water/README.txt`; "lower right"; "and a second piece of column"); **level
  1 is being settled, one level at a time from it** (the owner: "let's go to 5, then we'll start from 1 again and do them
  one by one"; things that fit, "surprise me", looking 3D as the others we made). Each was painted by the image
  model into the level's own frame (the game's still at her start, 720 by 1280, with nothing before the eye: "keep the
  whole picture exactly as it is ... add only one thing, in the open water ... a quiet, natural detail of the scene, not
  a striking one ... small, about a sixth of the frame's width"), then the same painting with its open water made flat
  green; `tools/go/water_lift.py` lifts the thing from the green take (whole where the take has it whole, even a green
  bronze; with `--new` only what the painting added, never the level's own rocks and slabs the take kept) and, about it,
  what it does to the water (its ripples, its image, its part under the water) from the painting against the game's
  frame, its colours always the painting's own, so laid over the game's water it gives back the painting; it prints the
  cut's place in the frame and its foot. `design/water/lift_all.py` does them all and prints their entries (the three of
  a level were each painted at one place: `place.json` moves them apart). The game stands each in the world as a card
  facing the eye (`StandardMaterial3D` unshaded, its texture imported with mipmaps), placed from those pixels by the
  level's own eye and its follow at her start on a 9:16 screen (`_ivr_follow_tg`), its foot on the sea along the eye's
  ray: it goes with the level as the eye follows her, and the level's rocks nearer the eye than its foot hide it. Drawn
  after the sea and its foam (7), level 4's after its mist sheets (22), as painted. The lilies of level 4 were cut from
  the very take he liked (`tools/go/water_cut.py`: its dark rock behind the bud, its half-green pad given back its colour
  from the painting), their pads cut by the frame's edges completed by the model in a green margin, so a taller screen
  never shows a straight cut. A thing painted into a frame where the tutorial hand shows takes the hand's place: paint
  the hand out of the frame first. Sources: `design/water/` (each level's frame, prompts, painting, green take; the
  lilies' canvas and completion). `IV_WD=0` leaves them out; `IV_WD_ADD="file,left,top,width,height,x,y[,after]"` tries
  one.
- **Water lilies all round the first level's island** (the owner, 23/11: "impress me with level 1; all around I want
  water lilies"): painted by the image model into its frame at her start, lifted as one layer over the whole frame and
  laid on the water's own plane (`IV_WATER_DECALS` in `ch1.gd`, `gowake/wd_lily_ring.png`; `design/level1/lilies/`):
  the frame's corners taken down to the sea along the eye's rays, so it lies where it was painted, goes with the level
  as the eye follows her, and the island hides what lies behind it. Kept to the clean frame's open water, or the model's
  small repaints of the text and the figures come back as ghosts on the water. The three details of before are out.
  Then far fewer and discreet ("you overdid it, I want much fewer, and discreet"); then "not near the statue, and I want
  better water lilies": three small groups in the fourth level's style he liked (pale, softly faceted pads, closed lotus
  buds on curved stems), at the left, at the island's right and at the lower right; then without the tall buds ("the
  lily is pointless") and the group at the island's right, and of the takes he chose the one with small open pink lotus
  flowers on the pads ("this I liked, only one lily is cut abruptly"): cut out of that green take itself, whole pads
  only, none at the frame's edge, at the left and the lower right.
  **Then turned down** (23/11, after their buds were given images in the water: "bro I don't like them, do something
  else in 1"): `IV_WATER_DECALS` is empty, `gowake/wd_lily_ring.png` gone (its making in `design/level1/lilies/`). Three
  things painted at the lower right in their place (a fallen veiled head, a fallen column, an empty boat) he liked but
  kept for another map ("make others too; I liked these, but keep them for elsewhere"): `design/fg_spare/level1_water/`.
  A take that names the place by the start slab may move the slab and her: name all that must stay ("nothing moves").
  **The lilies of level 4 out too** (24/11: "bro why do I still see water lilies?", then "in 2 and in 3 leave them, from
  4 take them out"): level 2's petals and level 3's lilies stay; level 4's picture and entry in `design/fg_spare/water/`.
  The rules he has given for painted things are in the skill (`go-level`, "Things painted into a level").
- **The ring before every gate stands clear of its door** (the owner, 22/11: "the bright circles should never be right at
  the door"; and of the first level: "no second-to-last dot: the stair's path takes you straight to the last bright
  circle"): each ring set back along the way to 1.15 m from its arch's middle (level 4's 1.1; 0.6 to 0.9 before, its
  stone band all but touching the door), and in the first two levels the dot at the stair's head, 0.9 m short of the
  ring, taken out (the second's was the same, and the ring set back would have lain on it): one swipe takes her up the
  stair and to the ring (levels 1 and 2 are 8 swipes). `tools/go/ring_clear.py` does it to a level's puzzle.json (the
  game reads its nodes there; the built level is untouched): run it again whenever a plan script makes a puzzle.json anew.
- **The way's line never runs onto a ring or a square** (the owner, 22/11: "the path's line should never fall on a
  bright circle, ever: it should stop as soon as the bright circle's frame begins"): it stops where the frame's outer
  stone begins, the ring's low brown ring (`IV_RING_OUT` + its tube) and the start square's brown square (`IVGL_PAD_OUT`
  + its tube), a centimetre short (`_ivr_way_gap`); on stairs too (over the stair's last stretch it ran on into the first
  two levels' rings, to their middles).
- **The ring before every gate** is a soft white light (`fbf9f4`, `emit` 0.3, a soft white glow; the owner, 19/11: "the
  ring white light", after a bright yellowish ochre read as lemon and a very soft ochre); level 3's unlit ring a light
  grey-lilac (`d2cee0`; the owner asked twice for it lighter) that lights to the white; the brown stone within it, and
  since 22/11 a low ring of the same brown stone round its white (`IV_RING_OUT` 0.495, tube 0.055, its inner edge under
  the white; the owner: "on the round rings at the gate another small outer layer in the colour of the inside, round the
  white", then "the darker outer circle a little further in": at 0.52 a line of the floor showed between them), flat
  (squashed to 0.16) so its top is lit as the stone within and reads its colour (squashed to 0.3, as the squares'
  stone, it read darker). A
  terracotta disc within and a terracotta ring round it were tried for a day (20/11) and the owner had it back "exactly
  as it was".
- **The levels are painted in brushstrokes** (the owner, 19/11: "softly, as with a brush", "the brushstrokes on the
  other maps too"; before, "I want the light and shade painted, not a texture on the rock"): in the waking's levels the
  rock and the slabs (`rock2`, `marble2`) take `paint_light` 1 (the smooth form's light mixed into the facets', its steps
  soft; the levels are built with `smooth_normals` for it) and `brush_k` (1, the slabs 0.6): strokes laid on the canvas,
  held to the world (the screen's own axes at each place: the eye never turns), long and near upright, a little aslant,
  some over others, some ground left bare, their edges soft; each stroke shifts the light where it lies (so the light's
  steps break in strokes) and has its own tone, the darker a little cooler. The rock's hollows shaded (`ao_k` 0.5).
  `IV_BRUSH=0` shows the levels as before; `IV_BRUSH=<k>` another strength. Turned down on the way: soft gradients alone
  ("not like that"), small noisy strokes (they read as a grainy texture), strokes per face (cut at every facet).
- **No bloom** (the owner, 25/11, a few hours after it went up: "I didn't like the bloom after all"): `IV_BLOOM_ON`
  false; `IV_BLOOM=<k>` shows it again on a desktop. As it was made, kept for the record:
- **A cheap bloom over the levels** (the owner, 25/11: "can we give the other maps a cheap bloom effect?"): one canvas
  pass over the 3D, under the corners and the story (`IV_BLOOM_SH`, a CanvasLayer at -1 made in `_ivr_build`, so in
  all five levels): the picture's copy and its mip levels read at twelve places about each point at two widths, and the
  part over a soft threshold of lightness (`IV_BLOOM_TH` 0.905, by luminance, so a warm sky stays as it is) added back a
  little warm (`IV_BLOOM_K` 0.28); no extra copies or passes. The sun, the gate's light, the rings, the light beam and
  the brightest marble glow softly. A threshold on the brightest channel at 0.86 washed the whole sky out.
  `IV_BLOOM=<k>` and `IV_BLOOM_TH=<t>` try it.
- **No stain where two slabs meet** (the owner, 22/11, of the fourth level's terrace by her start: "here there's a stain
  from the brown slab behind, try not to let it happen"; then of pieces of marble laid in the joint at runtime: "don't
  add nonsense, I just want it not to show"): where two floors of one height meet edge to edge, their eased edges (9 to
  17 cm across, as much as 16 cm down) make a groove, and the rock the clamp holds 4 cm under the floors showed in it
  dark. The builder now sinks the rock under such a meeting below the groove, 24 cm under the floors (`joint_lines`, in
  the rock clamp); nothing is added. Levels 3, 4 and 5 rebuilt with it (their own seeds as below; only those rock
  vertices moved, 14, 11 and 36, everything else the same to the vertex; their level.json the same); levels 1 and 2 have
  no such meetings.
- **No rock through things** (the owner, 18/11: "make sure the rocks are clean, none through objects, one in another"):
  the builder's `rock_clamp` [below, above, margin, clear, edge] sinks rock tips under the floors (the stones that rise
  too: in level 1 their rock lay level with their slabs' tops), cuts tall rock reaching in over a floor back to its edge,
  or lifts it clear deeper in; `rock_carve` boxes are cut out of the rock (level 3: the niche for the block, the space
  over the gate's landing). Check a level with the audits kept in the scratchpad's way: rock over each floor's outline,
  in each stair, in each statue, and through the block's place where it comes to rest (all clear on 18/11; level 2
  needed nothing). A 6th value of `rock_clamp` keeps a slab's white side whole where it faces the eye: no rock before it
  over its foot that far out, except at a floor in the sea (level 3: the rock that rose before the side of the gate's
  landing; the owner: "the rock goes strangely into the slab"). Rebuilds: level 1 `ivory_level.py -- gowake/level.glb
  gowake/level.json 7 32 gowake/plan.json` (keep its old level.json: the new build writes null keys it lacked), level 2
  `-- goveil/level.glb goveil/level.json 11 48 goveil/plan.json` then `shore_hole.py goveil`; their plans regenerate
  exactly from `wake_plan.py`, `veil_plan.py`. The grey star on level 3's bridge (the owner, 19/11: "remove the smudge"; it was there before the brushstrokes): a
  slab's corner buried under another stone (a bridge's end on its floor, a pillar's foot) bakes black in the shade of
  corners, and the faces round it on the white top drew a star; the builder now gives such a corner its face's other
  corners' shade (all levels rebuilt). `IV_BG_FILE=<png>` tries another backdrop without importing it.
- **Level 4, the glass (`goglass/`, `FLIP=goglass`, in the game since 19/11)**: **now an opposite island, not a glass**
  (the owner, 19/11: "could it be not a glass with a reflection, just an opposite island?"): `IVGL_ISLAND` hides the
  pane, its sheens and its clip; the image is drawn in the level's own colours, only a little given to a grey-blue haze
  with its distance. **In the concept's colours and blurred** (the owner, 20/11: "I don't like the reflection's colours at
  all; I want it blurred, but colour-wise we're a bit off our style"; before, the great face's pink-to-light-blue
  gradient was laid over it, `IVGL_ISLE_GRAD` 0.88, now 0): its colours drawn to the concept's image beyond the glass
  (about `bfbece`, `b4b9cc`, sampled region by region): a cool grey duotone (`IVGL_ISLE_TINT` 0.6, `IVGL_ISLE_LO`,
  `IVGL_ISLE_HI`, `IVGL_ISLE_DARK` 0.9) given to a pale grey-lilac haze (`IVGL_ISLE_HAZE`, `IVGL_ISLE_FADE`; `IV_ISLE_TINT`,
  `_LO`, `_HI`, `_DARK`, `_MIST`, `_FADE`, `_GRAD` try others); and seen as through frosted glass (`_ivgl_veil`,
  `IVGL_VEIL_SH`, `IVGL_VEIL_PX` 6 px at 720 wide, `IV_ISLE_BLUR=<px>`, 0 none): a pane on the glass's plane, as tall as the
  island reaches up the screen, reads the screen and the depth and blurs only what lies behind the plane near the island
  (its edges soften into the sky), never what stands before it (the real place) nor the painting away from it (the great
  head stays sharp). The screen copy holds only what was drawn opaque (the transparent sea is not in it), so it is drawn
  after the sea (priority 5) and under her shadow, the square and the lights (6), which stay clear over it. **Then in
  mist, not blurred** (the owner, 20/11: "the blurred back is too grey"; "I said mist, not blurred; look here, I want such
  colours", showing `design/level4/slide/concept_solved.jpg`; "just a little more intense, the reflection and the statue,
  with better, more spread-out mist"): no blur (`IVGL_VEIL_PX` 0) and no duotone (`IVGL_ISLE_TINT` 0): the island in its
  own colours given to the concept's white-lavender mist (`IVGL_ISLE_HAZE`, `IVGL_ISLE_FADE`), its foot dissolving into
  it (`IVGL_ISLE_FOOT`: from the sea up 1.9 m, 0.82 of it at the water; `img_foot` in IV_SH), a little stronger than the
  concept's image; the near mists (`IVGL_MISTS`) larger and denser (`IV_MIST_DBG=1` draws each in its own colour: sheets
  lying on the water behind the glass are under the island, unseen). The glass may
  be implied, but the island must never lie over the face (the owner: "what I don't want is the second island falling on
  the statue"); her twin over there stays a blurred shadow, grey-blue; the glass's
  notes below still hold for all else (the turn about x + z + k = 0, the pairs, the square, the gate's light). **Its
  colours brought back to its concept's** (the owner: "fix the colours, you have strayed far from the style"; sampled
  from `design/level4/slide/concept_start.jpg`: a pale grey-blue sea, lum about 0.66, saturation 0.2, where it had
  become a dark saturated indigo): the painted sea graded to it in the sea's shader (`grade_k` 0.88, `grade_far`,
  `grade_near`, its light and dark kept about them, nothing at the far rim; `IV_SEA_GRADE=0` shows the painting as it
  is), no tint gradient (`IVS_GRAD_GLASS` empty). The owner's puzzle (19/11: "she does not
  cross; the block must go somewhere in the reflection and the gate opens in the real view"): a wall of glass stands
  across the screen in the still sea; before it the real place (a corridor low over the water from her start to the
  shut gate; a terrace a step above it with the block), beyond it its exact image (only the real side is
  built: `_ivgl_setup` turns the level over about the glass, x + z + k = 0 in the level's axes, gives it to the air the
  further it lies behind the glass, `img_k`/`img_fade` in IV_SH, and draws it only through the pane, `img_clip`; every
  moving thing's image follows it, `_ivgl_pair`/`_ivgl_tick`). In the image alone a bright outline of a square (the
  owner) hangs still; the ring and the gate are unlit and shut until the block's image stands in it (level 3's
  `_ivm_gate_shut`/`_ivm_open`, shared; `_ivgl_check`). **As the owner settled it (19/11): the glass stands still and
  there is no winch** ("take the winch out"; a glass slid or hauled by a winch was not understood: "why should the glass
  need pulling? I don't understand"; before it, a sliding block stopped by low thresholds was turned down): the square
  lies on the image of the terrace's corner by the glass; push the block there (four pushes, two ways; the block from
  the terrace's back, down the stair's head, then along the front row) and its image stands in it. **The same square of
  light lies at her start** (the owner: "the same bright square at the start too, and if you step on it, it resets the
  block"): stepping back onto it, the block sinks into the stone where it stands and rises where it began
  (`_ivgl_reset`). It is made as the ring before the gate is, square, so it stands out at the game's eye (the owner:
  "the square that resets doesn't stand out"; a bold flat square was "awful"; "brown inside and bright outside, as the
  circle is"): a frame of the ring's own lit white (`_iv_mat("ring")`, `fbf9f4`, emit 0.3; four round bars and round
  corners, squashed to 0.62 as the ring's torus is), brown stone within (`rock2`), the ring's soft glow over it
  (`IVGL_PAD_HALF` 0.39, `IVGL_PAD_TUBE` 0.075); no disc of the way in it, the way's lines stopping at its rim; it flares
  as it resets. **Since 20/11 both squares, the one at her start and the one in the image, have a square of the same
  brown stone round their light too** (the owner asked for a golden light with terracotta in and round it, then kept the
  form and not its colours: "I like the square as it became; make it with white light and replace the terracotta with the
  colour you had"): the white frame, `rock2` within, a low square of `rock2` round it (`IVGL_PAD_OUT` 0.53); the square in
  the image built the same (`_ivgl_pad`; the owner: "the start's square differs from the target's in the reflection; I
  want it as the real one"), its stone given a little to the island's haze, its light flaring and staying brighter as the
  block's image stands in it; it has no twin on the island (the owner, 19/11: "the shadow doesn't need a start square"). Five places the block cannot come out of (the corners), and no true dead end with the square
  (`tools/go/still_glass_trial.py`, plan `tools/go/still_plan.py`; the level.glb of the moving glass is the same, its
  floors unchanged). **The real place and its image stand a little apart** (the owner: "let the two sections have a
  little distance between them"): the glass 2.4 m past the terrace's nearest row (`GAP`, plane 11.4; 0.8 before), the
  eye a little lower (`bottom_room` 0.12). The moving glass (`move_glass_trial.py`, `move_plan.py`, `_ivgl_slide`) is
  kept for the record. For pictures: `IV_BLOCK_AT=<node>`, `IV_GATE_OPEN=1`; `IV_SOL="<nodes>"` plays another way
  through (a block into a corner, back to the square at the start, and on); `IV_FAST_TO=<step>` plays the way to that
  step four times faster (a short check clip of one move), `IV_SFX_ONLY=1` keeps the sounds with `IV_NO_MUSIC`.
  **The block tumbles** here (the owner, 19/11: "would it not be better to tumble it than drag it?"), **a true cube**
  (20/11: "the cube looks rectangular rather than square, not the same height on every side"): `props/block_cube.glb`
  (`python3.11 -I tools/go/block_cube.py -- props/block_cube.glb 0.92 11`), 0.92 m on every side, the same uneven carved
  sandy marble as level 2's block, its square-spiral meander cut into all six faces, so it looks the same however it
  lands, a few corners broken; a little lighter and warmer here, as the concept's `e7ccb8` (`block` in `IV_GLASS_PAL`); its meander softer than the
  second level's, a little over half way to the cube's own stone (`meander` in `IV_GLASS_PAL`; the owner, 20/11: "can we
  make the meander on the cube less intense?").
  Levels 2 and 3 have it too since 20/11 (see them). **It goes over as a heavy stone shoved** (20/11: "a little more natural when it rolls", "and a
  little dust"; `_ivt_tumble`, `IVT_ON`): it slides first what the step (1.5 m) is longer than the cube (`IVT_SLIDE`,
  her hands with it), rises slowly onto its leading edge, slowing as it comes to balance (`IVT_RISE`), falls faster and
  faster onto its next face (`IVT_FALL`), never lifted off that edge, lands with a knock (the fall's thud without its
  water, a heel's tap lowered), rocks back a hair (`IVT_ROCK`) and is still; a little dust where its edge scrapes, and a
  puff out from under it all round as it lands (`_ivt_dust`: soft puffs of `goiv/glow.png`, `IVT_DUST_COL`, after the
  sea). The square at the start sinks it straight down and raises it where and as it began (`ivt_home`). **Its meander
  lights white** while it stands where its image is in the square, on the block and on its image, the ring's own soft
  white light (`_ivgl_meander`, `IVGL_MEA_EMIT`; the owner, 20/11: "when the cube reaches the square, the meander lights
  up white"); pushed off, it goes out. **The squares' line is thin and
  sharp but bright** (the owner: "a thinner line, sharp but bright"): a centimetre or so, never under a pixel and a
  third, its edges a pixel wide, a breath of light at its rim (`IVGL_SQUARE_SH`). Three rocks in the empty
  sea at the picture's foot (the owner, 19/11: "two, three rocks down in the empty space"; `rocks_after` in
  `still_plan.py`, made after the rest; rebuilt `ivory_level.py -- goglass/level.glb goglass/level.json 406 24
  goglass/plan.json`, which also makes its shore map); the mist sheets at the lower corners lie just over the water, so
  the rocks stand through them at their foot. The glass shows no image of them (in it they stood in the sky, beyond the
  sea's end): a `rocks_after` entry with `{'noimg': True}` is built with its vertices' alpha 0, and the image's shader
  leaves out what has it (`COLOR.a`). Brown rocks pass through her start (the owner, 19/11: "brown rocks passing
  through the starting point"; **meant about it, never through the slab**: the owner, 20/11, "I've told you a hundred
  times, no brown rocks through the slab"; for a day they stood up through its edges, let through by `noclamp`, which is
  never to be used): three more in `rocks_after` about it, sunk under the slab by the builder's `rock_clamp` as every
  rock is. The sea's gradient (the owner: "can we play a little with the sea's
  gradient?"): tints over the painted sea in `IVS_GRADS` (`deep`, `sun`, `mist`), the level's own in `IVS_GRAD_GLASS`;
  `IV_SEA_GRAD=<name>` tries one; `deep` is the level's own until the owner picks. Her image in the glass is a blurred
  shadow of her (the owner, 19/11: "if Ione's reflection shows, let it be like a black blurred shadow"; `IVGL_SHADE_SH`),
  grey-blue since (the owner, 19/11: "the reflection's shadow more grey-blue, not black": `IVGL_SHADE_COL` 0.42, 0.48,
  0.62; a lighter 0.52, 0.58, 0.72 read too faint; `IV_SHADE_COL="r,g,b"` tries another). When the puzzle is solved it
  goes in a puff and does not come back (the owner, 20/11: "when the puzzle is solved the shadow goes poof and
  disappears"; `_ivgl_shade_poof`, a breath after the square flares): it swells a little as it fades, and a cloud of
  large soft puffs in its grey-blue, lighter (`IVGL_POOF_COL`, the dust's own material), bursts out of it and thins in
  about a second; small puffs read as dots. It is drawn after the sea
  (`render_priority` 6, as the foam and the lights; so are the island's square and the start square's glow): drawn
  without depth at 0, the transparent sea was laid over it wherever only sky and sea lay behind it, and as she walked
  to the gate her shadow was cut off along the island's edge (the owner, 20/11: "the shadow passes under the
  background").
  **The image is pale and airy, as its concept has it** (the owner, 19/11: "I don't like this dark after all", after
  asking for a darker blue), **in the great face's own blue-pink** ("the reflection too, this blue-pink of the
  statue"): a duotone, its shade the face's blue-lilac (`img_lo`), its light its rose (`img_hi`), `img_tint_k` 0.72,
  given to a lilac haze of one colour (`img_mist` 0.84, 0.8, 0.9: never the painting itself, whose face showed through
  the stones), a third at the glass and more for each metre behind it (`IVGL_IMG_FADE`); her shadow is grey-blue.
  **Since 20/11 the image has no gate** (the owner: "in 4 the reflection without a gate"): the arch is in the level's
  marble, so a box about it is cut out of the marble's image and of its image in the image's water (`img_cut_lo`,
  `img_cut_hi` in IV_SH, in the mesh's own axes; `_ivgl_cut_gate`), the floor under it kept; its leaves and its light have
  no image; its ring's image stays and lights. Before, the gate's light and its ring lit in the glass too as it opened
  (the owner: "when the gate opens, light in the reflection too"): the white opening, the light before it, its motes and glow paired with their own materials
  (`_ivgl_gate_images`, made after the gate), the ring's image lit with it (`ivgl_ring_img_mat`). **The great face is
  painted in the backdrop** (the owner asked "is the statue like a picture?": yes), a little further back since 19/11
  ("the statue a liiittle further back"): Gemini's edit of the backdrop, the face about 85% of its size, lower and paler,
  nothing else changed (`design/level4/game/backdrop_far.jpg`, its prompt beside it); then moved up and to the right,
  under the sun, so the opposite island never lies over it (`backdrop_moved.jpg`); then further back again (the owner:
  "the statue further back"): about two thirds of that size and a little higher, its chin clear of the island's top at
  her start, where the camera's follow sets the island highest on the screen (`backdrop_farther.jpg`; each with its
  prompt beside it). **Then much better, bigger and more solid** (the owner, 20/11: "a much better statue head in the
  background, more visible and bigger"; "can the head look a bit more 3D?"): a new painting in five steps
  (`design/level4/game/backdrop_head_prompt.txt`, source `backdrop_head.jpg`): a beautifully carved colossal head of a
  young goddess, grey-white marble, modelled strongly in light and shade (warm light on its brow, nose and hair from the
  sun behind it at the upper right, cool blue-lilac shadow in the eye sockets and on its far side), high at the right,
  its waterline just above the opposite island's top (it moves with the level, so that holds as the eye follows her); the
  story's line crosses its hair at the start and fades. Gemini made the head huge and low when asked to repaint freely;
  so: the painting with the head, the same without it, the head laid on that plate at its size and place by hand, then
  Gemini asked only to make it one seamless painting, and to model it more strongly, each step checked by a
  cross-correlation that the head had not moved. In the game's file the pinks of its haze are pulled toward the
  concept's lavender. A low-poly look for it was asked and then turned down the same day ("in map 3 and map 4 the
  statue not low poly, 3D but painted"): it stays painted. **Then laid back into its haze** (the owner, 20/11: "the
  statue less intense, about as it is in the first frame", the concept; of three strengths, "10% more intense than the
  third and we're done"): `tools/go/backdrop_haze.py` lays the painting back toward its clean plate within the head's
  mask, keeping 0.46 of its own light and shade (`design/level4/game/`: `backdrop_head_game.jpg` the strong one as it
  was in the game, `backdrop_plate.jpg` the plate without the head, `head_mask.png`).
  On 22/11 the head was modelled more strongly by Gemini and kept stronger in its haze (`backdrop_head_3d*.jpg`,
  `figure_volume.py relief`, 0.58), and turned down with the goddess's: "just more intense"; the backdrop is back as it
  was (0.46). **Then slightly polygonal and a little more intense**, as the goddess (the owner, 22/11, of both): Gemini
  repainted a crop of the head (430,180, 650 square) finely faceted (`backdrop_head_facets_gemini.jpg`,
  `head_facets_prompt.txt`); its light and shade at 0.85 within the head (`head_tight.png`: where the head painting
  differs from the plate), the colours kept (`figure_facets.py` → `backdrop_head_facets.jpg`), and laid into its haze at
  0.52 (was 0.46). **The sky's fine horizontal lines taken out** (the owner, 22/11: "in 4 it makes some strange lines
  behind, in the sky, in the background": the image model had painted its haze in long faint horizontal strokes, in the
  plate and in the head painting alike): `tools/go/backdrop_destreak.py` (a row's residue against the rows about it, held
  along the row, taken out in three passes; the sky down to 0.40 of the height, fading out by 0.47, never within the
  head) → `backdrop_plate_clean.jpg`, `backdrop_head_game_clean.jpg`, from which the game's is made. The fifth level's sky
  was cleaned the same way when the owner saw its lines too, and the third's when he said yes to it (22/11): its
  finished backdrop through `backdrop_destreak.py gomilos/backdrop.jpg gomilos/backdrop.jpg 0.40 0.47
  design/level3/goddess_mask.png` (her mask: where the backdrop differs from the plain one within her box), the far
  rocks keeping their shapes.
  **No darkening at the screen's edges here** (`vr` hidden for `go_glass`): its concept is clear to
  the corners, and the waking's plum vignette turned its sky pink there. The slabs a touch warmer (`marble2`, the
  concept's `ddcfd4` lit) and the near sea a little lighter (`grade_near`, its `99a6bb`), measured against the concept
  region by region (sky, sea, the image's stones, slabs, rock, block, mist).
  The sea mirrors the level and has its foam and its gradient as every other sea (the owner, 19/11: "the sea, the
  gradient, the foam and the reflections are not like the other seas we made"): the level's image in the water is back,
  the foam is read about the glass too for the image's stones (`shore_mir`), and its backdrop's sea was painted again in
  the other levels' style (`design/level4/game/backdrop_sea.jpg`); its sea reads the painting where the painting lies
  (`bg_off`, `world_uv` 0), so the face is never seen twice at the sea's far edge. The sliding trial (`plate_trial.py`
  `slide`, `slide_plan.py`) is kept for the record. The sea mirrored nothing for a while (the owner, earlier: "with what you
  set up we have two reflections"). **It is built in the game in its Gemini concept's style** (the owner, 19/11: "we had a
  nice blue atmosphere with a statue", "why did you ruin it?", "I want it set up in Gemini's style"; a version in level
  1's pink dawn was "ruined"): the concepts' (`design/level4/concept.jpg`, `slide/concept_start.jpg`) blue-lilac haze,
  their backdrop painted alone by Gemini from the concept (the sky, the soft sun at the upper right, the great face
  lying in the sea; `goglass/backdrop.jpg`, source `design/level4/game/backdrop_sea.jpg`, its sea repainted as the other
  levels' from `backdrop_concept.jpg`; horizon 0.38), its palette sampled from it (`IV_GLASS_PAL`: slabs of a lilac white, dark plum-grey
  rock; a blue-lilac shade), the glass a pane whose left edge and top are seen (`IVGL_PANE`; the image is drawn only
  through it, `img_clip`), a bank of mist at the left over the pane's edge (`goglass/mist_l.png`), no rocks before the
  eye. **The back of a statue's head before the eye at the lower right, blurred** (the owner, 23/11: "at the lower right
  in 4 put the back of a statue's head, blurred"): `goglass/fg_head.png` by `tools/go/fg_head.py` (our goddess's model
  rendered from behind in Blender, turned 28 degrees and seen 14 from above, lit from the upper right, then brought into
  the level's blue-lilac, `4f4a64` to `aeabc6`, and blurred); laid on at `IVGL_FG_HEAD` (left 430, top 215 over the
  picture's foot, 380 wide, at 720 wide): only the head shows, its neck and shoulder below the edge (the owner, 23/11:
  "less of the statue, only the head"; its top was 400, its shoulder in the picture); `IV_FG4=head` shows it. **Since
  23/11 short reeds instead** (the owner: "I want other blurred things in front, in 4 and in 5"; of grasses: "lower, not
  half the screen", "lower and more horizontal", "more monochrome", "maybe like reeds?"): `goglass/fg_grass.png`, short
  reeds with a few cattail heads painted alone by the image model as a flat grey silhouette
  (`design/level4/fg_edit/reeds_a.png`, its prompt beside it), cut out by its lightness and laid in one tone of the
  level's blue-lilac (`60627c`, 0.88), at `IVGL_FG_GRASS` (`IVGL_FG` "grass"; `IV_FG4=0` leaves it out). **Then two
  pale lily buds with ordinary long leaves** in the same `goglass/fg_grass.png` (the owner: "I liked the lily", of a lotus
  bud the model painted into the level's frame among lily pads; "without the pads", "more leaves and another lily",
  "normal leaves", "lower"): painted alone by the image model on green after its own (`design/level4/fg_edit/
  lilies3_b.png`, `lilies3_alone_prompt.txt`), keyed against its measured green with the green unmixed out of its soft
  edges, 300 px high, low at the lower left. Things lifted
  out of the image model's edit of a level's frame (`tools/go/fg_from_edit.py`) carry ghosts of what it repainted near
  them (her, a second time, beside her): paint a thing alone, or cut it against a green the model makes of the water.
  **Kept for another map** (the owner, 23/11, of three painted into level 4's frame at the lower right, where he had not
  asked for anything: "keep the objects you made in the sea for another map, I liked them"): a fallen Corinthian capital,
  an ancient bronze hand mirror and a statue's marble hand rising from the water, each half sunk; `design/fg_spare/`
  (the painting, its prompt, the water made green, the thing cut out by `tools/go/fg_from_edit.py`). Level 4's thing
  before the eye stays at the lower left.
  **More atmospheric** (the owner, 19/11): soft banks of mist standing on the water before the glass and two sheets
  lying on the open sea at the picture's lower corners (`IVGL_MISTS`, `IVGL_MIST_SH`: drifting billows, thinning to
  nothing at the water; a mist painted on the glass itself ended on a hard line at its foot), the glass's light in wide
  slanting sheens (its thin upright streaks read as lines over the story's words), no birds (they stood by the line as
  specks). But never the painting itself as the level: Gemini paints a mirror freely, so its concepts broke the puzzle's
  logic (the owner: "what you sent makes no sense"); the game's exact image is the mirror. Its line, still to be settled
  with the owner: "But a mirror gives no souls, / only images." A pearl-white backdrop
  (`design/level4/game/backdrop_painted.jpg`) was tried and is not the one.
  Earlier designs kept for the record: `tools/go/glass_trial.py` (cracks to cross), `plate_plan.py`,
  `design/level4/` (the concepts, the face in the sea, `face_ref.png`).
- **Level 5, the Guardian (`goguard/`, `FLIP=goguard`, being built since 21/11)**: the script's tenth truth ("He looked
  into the mirror with longing, / and it kept him."). The Guardian of the Glass, a hooded man of cracked glass
  (`props/statue_guardian.glb`, Tripo P1 from `design/level5/guardian_design.jpg`, the owner's OK for 40 credits), 2.6 m
  tall (the owner, 21/11: "smaller", then "even shorter"; 4.0, then 3.2 before; `height` in `guard_plan.py`); his model faces its own +x, as every statue made from a picture (`IVGD_YAW0` 0; π/2 had him a quarter off: the owner,
  21/11, "you have the guardian turned wrong by 90 degrees"); a dark smoky plum glass with pale cracks since 21/11
  (`IVGD_GLASS`; the owner: "I'd like him in another colour", and only his: "I didn't tell you to change the level's
  colours, only the guardian's"; of smoke, amethyst and honey he chose "the first"; a pale blue-white glass first; amber and jade tried too;
  `IV_GUARD_COL="tint;deep;cracks"` tries another). **Since 22/11 he stands in the pool's water** at the island's
  middle, no pedestal, his eyes 0.62 m over the walk, within the cube's 0.92, so the stone stops his gaze where it
  stands (the owner: "what if the guardian were just a head at the height of the cube?", then "maybe not on a pedestal
  but in the water, so his gaze is at the cube's height"; `IVGD_IN_WATER`, `IVGD_EYE_OVER`; `IV_GUARD_PED=1` sets him on
  his round pedestal again, `IV_GUARD_EYE` tries another height): nothing of him under the water is drawn (`water_y` in
  `IVGD_GLASS_SH`), his image lies in it and turns as he turns (`img_k`, `ivgd_img`), the still water's thin foam round
  him (`_ivv_churn_box`), and his gaze runs level at his eyes' height (to the mirror it rises to its disc). He turns a
  quarter clockwise at each of her moves; his gaze, a line of red light from his eyes (red since the owner, 21/11; bright, its own
  shader `IVGD_BEAM_SH`, `IVGD_BEAM_K` 1.7 and 1.35, going out softly over its last part from `IVGD_BEAM_FADE` 0.55 of
  its length: the owner, "the main laser brighter and ending in a fade out"), runs along the ways and over the water
  until the stone, she or the mirror stops it, and the discs of the way it falls on go a little red (`IVGD_DISC_A`,
  laid over each disc, `ivp_disc`), and under it whatever it passes over glows a soft red, the walk, the brown rock and the water alike (the owner,
  21/11: "the laser should light whatever surface it passes over, even the brown rocks, a little fainter and blurry"):
  the level's shader and the sea's take his line from two global uniforms (`iv_gaze`: its two ends in x and z;
  `iv_gaze2`: its breadth and strength; added in `main.gd` `_ready`, set each frame by `_ivgd_draw`, 0 in every other
  level) and light what lies within it, soft as a gaussian across, its ends fading, only on faces turned up
  (`gaze_light` in IV_SH; `IVGD_LINE_W` 0.3 m, 0.42 before: "the laser's light on the floor a little thinner and
  slightly less blurry"; `IVGD_LINE_A` 0.26). Before: strips laid over the walk and the sea
  (`IVGD_LINE_SH`, still made, kept hidden), which stopped at the rock (the owner: "along the circles that light, the
  laser should show as a blurry shadow", "the laser below, over the whole surface it passes over", "a little more
  subdued"); over the lit discs alone, and a thinner line with a bright middle, before that. Before, a broad band of light on the floor from his pedestal along it was "a
  pointless laser blur" and a ring on each place "an extra circle" (the owner, 21/11); where he will look next, a fainter
  band then, is no longer shown; where he looks now or
  next she may not end a move: seen, back to the start (`_ivg_fail`). **Seen, she goes into a red shadow and is gone
  in a red puff** (the owner, 22/11: "if the laser finds you, fade to a red shadow and then black, and go poof like the
  black shadow does"; then the same day "when it goes poof, a red shadow -> poof": no black; `_ivgd_seen_out`): the
  fourth level's shadow (`IVGL_SHADE_SH`, its three passes, denser) laid over her as it reddens, her image in the water
  going with it (0.5 s); then only the shadow, her own look and her cast shadow gone, a breath (0.2 s); the puff as the
  fourth level's (`_iv_puff`), in red smoke a little lighter than the shadow (`IVGD_POOF_COL`); his look runs
  on past where she stood; then a shorter fade back to the start, she herself again (`_ivgd_her_back`). Stepped into his
  look as it lies, she is seen there before he turns (unless his turn now brings his look back off the mirror). **Smoother**
  (the owner, 22/11: "improve the gameplay in the fifth map a little, everything a little smoother"): at each turn his old
  look goes out where it lies, he comes round slowly (`IVGD_TURN_T` 0.5 s, in and out of it), and the new look comes in
  as he arrives (before, it dimmed and jumped at once to its new way while he turned), and her next move waits till he
  is round; his look is cut where she and the stone really are as they move (`_ivgd_cut`: before, at the node they were
  going to, ahead of them). She hides behind the stone on the pier, turns the
  goddess's mirror (level 3's, flat here, a quarter a swipe) to face him, pushes the stone off the walk into the deep
  water (it sinks), steps off his line; he looks into the mirror, sees himself, frosts over, and the gate opens. Board
  `gaze_trial.py guardian()` (19 swipes, one way, the stone needed), plan `tools/go/guard_plan.py`, build
  `ivory_level.py -- goguard/level.glb goguard/level.json 505 32 goguard/plan.json`; `_ivgd_*` in `ch1.gd`; concept
  `design/level5/concept.jpg`, board `board.png`. **Its backdrop**, since 21/11 a colossal seated sculptor in marble far
  off at the left, gazing into a hand mirror, painted as level 3's goddess is (Gemini's edit of the plain backdrop, with
  level 3's backdrop for its style and a screenshot of the level for its colours: `backdrop_sculptor_prompt.txt`,
  `backdrop_sculptor.jpg`), of four offered (2 a veiled maiden with a mirror, 3 Narcissus over his reflection, their
  prompts and paintings beside it; 4 none), the owner to choose; then of these, "another background": three more, not
  statues (5 tall rocks far off, 6 a temple on a steep island, 7 an ancient lighthouse: `backdrop_rocks`, `_temple`,
  `_lighthouse`, each with its prompt), offered 21/11; a sky of great clouds was made too and not shown (it painted a
  second sun). Then the owner: "put something else in the background, and let it be 3D": three of our own 3D statues
  standing far out in the sea at the left, as level 1's Observer stands (`observer` in the level's json, built by
  `_ivw_observer`, its image in the water; `IV_OBS="x,foot,z,height,turn,model[,haze]"` tries one: about
  -10,-1.6,-5.8 for a whole statue 6.8 m tall, its head under the story's lines; the veiled bust -11.3,-3.2,-7.1, 6.5 m),
  offered 21/11: 8 the bearded colossus (`iv_colossus`), 9 the goddess (`statue_goddess`), 10 the veiled bust
  (`observer`), on the plain backdrop; 10 in the game (`observer` in `guard_plan.py` and the level's json, no rebuild
  needed) and the plain backdrop back (`goguard/backdrop.jpg`), until the owner chooses; then he said "another
  background", and of the ways put to him chose "a 3D island with ruins": **since 21/11 a far island of ruins in the sea
  at the upper left**, built as the level is by `tools/ivory_level.py` from its own plan (`tools/go/guard_far_plan.py` →
  `goguard/far_plan.json`, built in a scratch folder so no json or shore map of the level's is touched, then
  `goguard/far.glb`, `importer="keep"`): an upper terrace of slabs with a broken colonnade at its back, a lower terrace,
  its rock, two columns half sunk beside it; the game sets it down (`_ivgd_far`) a little nearer than built
  (`IVGD_FAR_AT` 1.2, 0, 1.2, so its columns stay under the story's lines), in the level's materials given to the haze
  (`IVGD_FAR_K` 0.3), its image in the water; `IV_FAR=0` leaves it out, `IV_FAR_AT="dx,dz[,scale]"`, `IV_FAR_K` try others.
  **Then painted into the backdrop** (the owner, 21/11: "can't you make the island as a picture?"): Gemini's edit of
  the plain backdrop, given a screenshot of the level with the 3D island and the island close up
  (`design/level5/backdrop_isle_prompt.txt`, its raw edit `backdrop_isle_edit.jpg`); the island cut out of it by its
  difference from the plain one (the edit lies on it exactly), made 0.85 its size about its top's middle and lowered
  0.07 of the height, so it stays under the story's lines, and laid on the plain backdrop (`backdrop_isle.jpg`, then
  cropped to 1080x1920 as `goguard/backdrop.jpg`). The 3D island is off (`IVGD_FAR_ON` false; `IV_FAR=1` brings it
  back; `goguard/far.glb` is left out of the builds).
  **Then a more surreal island, five offered** (the owner, 21/11: "shall we try another background? an island again,
  but more surreal"): each Gemini's edit of the plain backdrop, given a screenshot of the level for the island's place,
  size and look (`design/level5/surreal/`: its prompt and its raw edit), laid in smaller and lower by
  `tools/go/backdrop_place.py` so it stays under the story's lines and clear of the level (scale, x, top): 1 a floating
  island, a thread of water falling from it (0.68, 0.25, 0.225); 2 an island on a slender stem of rock, a round temple
  on it and a stair winding up (0.62, 0.24, 0.235); 3 an island coming apart upward, its stones drifting into the sky
  (0.6, 0.25, 0.146, faded out above 0.17 to 0.24); 4 an island held up in a colossal marble hand (0.6, 0.25, 0.23); 5 an
  island and its upside-down twin in the sky (0.5, 0.25, 0.215). None was liked (22/11: "I don't like the background").
  **Since 22/11 the 3D island in the air, on the plain sky** (the owner, of it: "I liked this background"): the far
  island built again by `python3 -I tools/go/guard_far_plan.py goguard/far_plan.json float` (then `ivory_level.py --
  <scratch>/far.glb <scratch>/far.json 77 24 goguard/far_plan.json`, copied to `goguard/far.glb`): no rocks or columns in
  the sea about it, the back row's middle column gone, every column turned and leaning a little its own way (a column's
  third value in a plan, [turn, lean, lean's way] in degrees, `turn_column` in the builder; the owner, of the first 3D
  one: "shadows, more detail, a column less, randomly slightly turned"), its rock under the old water line drawn into
  one jagged point under it (`hang` in a plan); the game lifts it 2 m off the water (`IVGD_FAR_LIFT`) and sets it
  nearer than built (`IVGD_FAR_AT` 3.98, 0, 2.9 since 22/11, "the island a little more to the right and lower": about
  0.07 of the screen's width right and 0.035 of its height down from 2.6, 0, 2.6, the picture the owner chose; then
  "lower and more to the right" again, 5.72, 0, 3.56, and the owner: "the floating island, leave it where it was"), its
  image in the water, and it casts its shadows (`IVGD_FAR_ON` true; `IV_FAR_FILE`,
  `IV_FAR_LIFT`, `IV_FAR_AT="dx,dz[,scale about its own middle]"` try others). **More detail on it** (the owner, 22/11:
  "on the island let's put more detail, and the short column in the trio a little more to the left"): its upper terrace
  paved in four slabs a little out of level, meeting edge to edge so the joints are thin steps (0.14 m apart the rock
  showed between them and it fell into pieces); drums of fallen columns on their sides and cut blocks lying about, an
  architrave fallen before the colonnade (the builder's `drums` [x, y, z, length, radius, yaw] and `stones` [x, y, z,
  length, depth, height, yaw] in a plan); the back row's short column a little to the left on the screen (-10.2, -7.95,
  was -9.95, -8.2). `goguard/backdrop.jpg` is the plain sky
  again (`backdrop_source.jpg` at 1080 wide, its middle 1920); `goguard/far.glb` is packed again.
  **Columns standing out of the water far behind the level** (the owner, 22/11: "in the background, in the depth, add
  columns that stick up out of the water"; then "a little crooked, and more random"): seven, one whole and six broken,
  each turned and leaning 5 to 14 degrees its own way, of other heights and girths, scattered in depth, not in a row, a
  drowned colonnade in the haze under the sun at the upper right, clear of the island and the level (`FAR_COLS` in
  `tools/go/guard_far_plan.py`, `cols` → `goguard/far_cols_plan.json`; built `ivory_level.py -- <scratch>/far_cols.glb
  <scratch>/far_cols.json 91 24 goguard/far_cols_plan.json`, copied to `goguard/far_cols.glb`, packed; a sea column's
  seventh value turns and leans it as a column's third does), laid further in the haze than the island (`IVGD_COLS_K`
  0.6; at 0.45 they stood as white as the slabs), their image in the water (`_ivgd_far_cols`; `IV_COLS=0` leaves them
  out, `IV_COLS_K` tries another haze). **Then further back still** (the owner, 22/11: "the crooked columns in 5 even
  further back"): the game sets them 1.4 m back along both ways, up the picture toward the haze, at 0.6 their size about
  their middle at the water, as farther things are smaller and closer together (`IVGD_COLS_AT`, `IVGD_COLS_C`;
  `IV_COLS_AT="dx,dz[,scale]"` tries others), and further in the haze (`IVGD_COLS_K` 0.72): their feet about 0.33 to 0.37
  of the screen's height at the start, their tops under 0.29. **Then more of them, most whole with Ionic capitals, as
  faint** (the owner, 23/11: "can we put here, faint as they are, but more columns with capitals?"): fourteen, seven
  whole with their capitals, made as the near ones are but lighter (`FAR_LOD`: a sea column's `{'lod': 1}`, twelve
  flutes, no spirals), scattered further out; then "actually not more: more massive": the same seven again, much
  stouter (0.38 to 0.42 before the game's 0.6), three whole with their capitals (`FAR_COLS`; 10.6k triangles). **The sky without its horizontal lines** (the owner,
  22/11: "the sky there has lines too", as the fourth level's): `goguard/backdrop.jpg` through
  `tools/go/backdrop_destreak.py ... 0.40 0.47` (no mask: nothing painted in it).
  **Blurred columns before the eye** (the owner, 22/11: "can we have blurred columns at the front of the screen?"): two
  broken fluted columns of our own, at the left and the right edges, their feet behind the rocks before the eye
  (`goguard/col_l.png`, `col_r.png` by `tools/go/fg_columns.py`: rendered from the game's eye, lit from behind, darkened
  toward the rocks' plum and blurred, lit from the right so their flutes read; laid on in `ch1.gd` for `go_guard`); no
  rocks before the eye in this level (the owner: "you've left blurred rocks in front too"), so each shaft runs on below
  the picture's edge (`below` in the tool: a drum of its own dice, the rest as it was). **Then figures of the story in
  their place** (the owner, 22/11: "in the fifth I don't like the blurred columns below, put something else"): painted
  alone by Gemini, then on flat green (`design/level5/fg/`, their prompts beside them), cut out, brought into the plum of
  the things before the eye and blurred by `tools/go/fg_figure.py` → `goguard/fg_youth.png` (a marble youth seen from
  behind, gazing into a hand mirror, at the lower left, facing in) and `goguard/fg_hand.png` (a marble hand holding a
  mirror up, at the lower right); `IVGD_FG` "both" (`IVGD_FG_YOUTH`, `IVGD_FG_HAND`: left, top over the foot, width at
  720 wide; `IV_FG5=youth|hand|both|cols` tries others); offered as three, the owner to choose. Then more discreet
  (23/11: "and in 5 something more discreet"): `IVGD_FG_K` scales them about their outer foot, `IVGD_FG_A` fades them
  (`IV_FG5_K`, `IV_FG5_A` try others); offered: both at 0.75 and 0.75, the hand alone or the youth alone at 0.8 and
  0.85, the owner to choose; then "put something else for the blurred one in 5", and "it needn't be 3D, it can be
  something from Gemini": one thing alone at a corner, our own statues rendered by `tools/go/fg_head.py` (a veiled
  woman from behind, the statue half out of its block, an amphora; `IVGD_FG_MORE`, `IV_FG5=veiled|amphora|mask`),
  turned down ("they don't look natural and don't match the colours"). **Since 23/11 a fallen Ionic column at the lower
  right** (`IVGD_FG` "column", `goguard/fg_column.png`): the image model added things into the level's own frame (rocks,
  reeds, a fallen column; the owner: "the column is fantastic"), then painted the column anew at the lower right, lying
  in the water with no rock under it (the owner: "make it anew from the right", "not on stupid rocks", "and blurred";
  `design/level5/fg_edit/column_water*.png`), turned the water about it green (`water_green_prompt.txt`), and it is cut
  out of the painting itself (the first of two takes, "put the first column"): its cover from how much it differs from the
  level's frame, so its own soft out-of-focus edge is kept, its colour unmixed from the frame, its inside solid, only
  the light marble where it meets the level's rocks; laid 40 px lower than painted ("just a liiittle lower"). Cut
  against the green the model made of the water, it came out harder ("here it looked very good, what did you do, it's
  badly cut again"); darkened and blurred by us, "blurred too much, I liked it as it was". Lifted out by difference or mirrored, it looked "badly cut".
  **The island in the air
  painted by Gemini, a trial** (the owner, 22/11: "try making the floating island in Gemini"): the 3D island cut from a
  still of the level (with it, without it) and laid into the clean plain backdrop where it lies in the game (the screen
  to the painting: uv = screen + `bg_off`, the painting 1.5 times the 720 screen; the follow at that moment from
  `IVR_FOLLOW_LOG`), then Gemini asked to repaint only it in the painting's style (it made the back row a colonnade with
  its architrave, and drew its rock down into a longer point); only the island's region of its picture set into the
  plain backdrop: `design/level5/isle_painted/` (backdrop.jpg, its prompt, what Gemini was given and gave); offered
  beside the 3D one (`IV_FAR=0 IV_BG_FILE=design/level5/isle_painted/backdrop.jpg` shows it). **He chose the painted
  one, a little to the right** (22/11: "the new floating island!! but a little more to the right"): `goguard/backdrop.jpg`
  is the plain sky with it laid in 40 px (27 on a 720 screen) to the right, as a difference from the sky it was painted
  on, so its soft edge leaves no seam (`python3 -I design/level5/isle_painted/lay_in.py 40 goguard/backdrop.jpg`): as far
  as it goes clear of the far columns, which are drawn over the painting (at 76, 0.07 of the width, the leftmost broken
  one stood before the island's rock; further right, move the columns with it; the
  plain sky kept as `design/level5/backdrop_plain_clean.jpg`, the 3D island's place as `island3d_mask.png`); the 3D island
  is off (`IVGD_FAR_ON` false) and `goguard/far.glb` out of the builds (`IV_FAR=1
  IV_BG_FILE=design/level5/backdrop_plain_clean.jpg` shows it on a desktop). **The painted island's image in the
  water** (the owner, 23/11: "shouldn't the floating island in 5 show a reflection below too?"): tried with the 3D
  island it was painted from, drawn only as its image (`IVGD_FAR_IMG`, `IVGD_FAR_IMG_AT`; `IV_FAR_IMG_AT="dx,dy,dz"`):
  where the 3D one stood its image fell over the painted island's own rock (the painting draws the rock's point longer),
  and raised 5.2 m so it falls under the point it lies wholly behind the walk and the gate: from the game's eye it does
  not show. Off (`IVGD_FAR_IMG` false). **Painted into the backdrop instead** (the owner: "yes" to a faint one just
  under the point; then "fix the damn reflection", "the reflection is too dark"): `design/level5/isle_painted/reflect.py`
  turns the painted island over about a line a little under its point, faint, rippled, given half to the sky's colour,
  and lays it into `goguard/backdrop.jpg` (from `backdrop_noreflect.jpg`, the backdrop without it); the sea lets the
  backdrop through where it lies open, so it shows between the island's point and the walk, and the level hides the
  rest. **Since 23/11 no island: the island's colonnade stands in the sea in its place** (the owner: "instead of the
  island, can we put the triptych of the island's columns in the water, and another 2 random columns?"; "3D with
  facets"; of the faceted repaint taken as it is beside its light laid on the painting: "make them again and not so
  subdued", "the second one I liked"): `goguard/backdrop.jpg` is the plain sky with the three columns and their
  architrave standing in the water at the left, where the island was (then 180 backdrop pixels higher, further off: "it
  looks a little out of place, I would like it higher"), and two lone broken columns, one leaning, each
  with its image in the water; painted by the image model after the island's own colonnade, then repainted by it as
  finely faceted low-poly marble and laid in as it is (`design/level5/columns_painted/`, `lay_in.py`), the two lone
  ones moved clear of the gate and the rock before them; the backdrop with the island kept as
  `design/level5/backdrop_island.jpg`. **Then real 3D columns there, on the plain sky** (the owner: "a little lower
  the upper one, but make other columns"; of three painted Ionic ones, "I don't like them"; "make columns again so they
  fit the place better"): built as the far columns are (`python3 -I tools/go/guard_far_plan.py
  goguard/near_cols_plan.json near`, then `ivory_level.py -- <scratch>/near_cols.glb <scratch>/near_cols.json 93 24
  goguard/near_cols_plan.json`, copied to `goguard/near_cols.glb`, `importer="keep"`, packed): three whole columns 2.7 m
  in a row going away to the right, an architrave across them, and two lone broken ones leaning, their feet at the
  frame's pixels in `NEAR_COLS` (a little lower than the painted one raised 120 px); the game lays them in the haze at
  0.48 with their image in the water (`_ivgd_near_cols`, `IVGD_NEAR_K`; `IV_NEAR=0` leaves them out, `IV_NEAR_K` tries
  another); `goguard/backdrop.jpg` is the plain sky again (`design/level5/backdrop_plain_clean.jpg`). A frame's pixel
  to the sea: `IV_WD_PICK="x,y;x,y"` prints the level-local point. Then in detail (the owner: "not bad, but with more
  detail, and another one near the island"): Ionic columns of drums, fluted, their capitals' volutes and spirals, the
  architrave in three fasciae in two blocks, a piece fallen (`column_fine`, `ionic_capital`, `architrave` in the
  builder, a sea column's eighth value `{'style': 'ionic'}`, a plan's `architraves`), and one whole column by the
  island (`guard_far_plan.py isle` → `goguard/isle_col.glb`, set by `IVGD_ISLE_COL`). **Then painted, as the fallen
  column below** (the owner: "I liked it more from Gemini", "a little more intense, with facets", "make it like the ones
  below, they came out very well, but standing, with a capital"; of the result, "the last one I liked"): the 3D ones
  rendered from the game at twice the size, repainted by the image model in the lower column's style and lifted as
  water details (`goguard/wd_cols.png`; `design/level5/columns_facets/README.txt`); the 3D ones are off
  (`IVGD_NEAR_ON`, `IVGD_ISLE_ON` false; `IV_NEAR=1`, `IV_ISLE=1` show them) and out of the builds. **Then edited by
  the image model directly** (the owner: "why not Gemini directly?"; "random columns where I marked", "more massive",
  "the triptych slightly fainter", "the lower and the upper ones should match the colours of the rest of the map",
  "remove these" (the lone column at the far left and the column by the island), "a little more random"): the card on
  the game's frame repainted by it (stouter, two broken columns, one leaning, and a drum in the open water between the
  row, the gate and the island), lifted again, the row a quarter into the haze behind it; the fallen column and drum at
  the lower right graded into the same marble (`design/level5/columns_facets/grade.py`); then the two broken columns
  made irregular, of offset, chipped drums with jagged tops ("they are straight like cucumbers"), and the fallen column
  and drum at the lower right at 0.85 of their size ("a little smaller still"). Tried and taken back the same day (23/11): the far
  columns out of focus ("I want them blurry"; `design/level5/far_painted/blur.py`) and the fallen column as painted, at
  its full size and place, alone (he sent the painting itself: "this here is fantastic, can you put it in 5 actually?");
  seen in the game: "bring 5 back as it was before these two changes". `IV_WD_SUB="res://a.png=res://b.png"` tries
  another picture in a card's place. **Then the painted island in the air back, higher, and of the columns only the far
  ones** (the owner, 23/11: "in 5 bring only the columns, not the lower ones, only the upper ones, and the new
  background", the floating island, of two put to him; then "keep the floating island, but higher" and "leave the text
  at the top, move only the island"): `goguard/backdrop.jpg` is `lay_in.py 40 <noreflect> -150` (150 px higher, 100 on
  the screen; its columns now reach behind the story's first line) then `reflect.py <noreflect> goguard/backdrop.jpg 24
  0.8 700 0.5 1.0 1227` (its image turned over about the same water as before, so it goes as far down as the island
  went up, behind the walk); `IV_WATER_DETAILS` holds only `wd_far`; the colonnade in the water at the upper left (it
  lay over the island) and the fallen column and its drum at the lower right are kept in `design/fg_spare/level5/`
  with their entries. He asked whether the story's lines should come at the foot, where there is more room, and then:
  "leave the text at the top". **Then (24/11) the old far columns and the island's image at a distance** ("can we have a blurred
  reflection under the island, at a distance, fading? and I want the old background", of two put to him: the old far
  columns): `goguard/far_cols.glb` is again the crooked seven of 22/11 (from 22644707; `IVGD_COLS_ON` true, packed
  again), the painted far columns (`wd_far`) kept in `design/fg_spare/level5/`; the island's image turned over about a
  water line 50 px under its point (so it starts 100 px under it), soft (9 up, 3.5 across) and fading over 320 px:
  `reflect.py <noreflect, the island 150 px higher> goguard/backdrop.jpg 24 0.75 320 0.5 1.0 1115 9 3.5`; it shows in the
  open water between the island and the walk. **Their image in the water is made
  from the card itself** (the owner: "the reflection in the water is tragic": the model's painted one was faint,
  broken and cut short): `tools/go/card_reflect.py` takes the painted water away and turns each thing over about where
  it meets the water, as the game's own images are (a column about its foot; the row and its architrave about the line
  through its legs' feet), going toward the sea's colour as it goes down as `img_k` does, never whole, a little shaken;
  about where each really meets the water at each x, the painted water kept in a band where it goes in (turned over
  about its lowest point, with no painted water left, they looked as if they flew: "they look like they're flying");
  touching things split apart (`--part` where two overlap), leaning ones about their foot, every image gone by 0.85 of its
  thing's height ("they should fade toward the bottom"). **The far columns painted the same way** (the owner, of the 3D
  ones made stouter: "you made them shit, I want them about like the ones at the left"): `goguard/wd_far.png`,
  `design/level5/far_painted/README.txt`; the 3D ones off (`IVGD_COLS_ON` false, out of the builds; `IV_COLS=1`). Made
  from the stout 3D ones they read squat ("why do you make the far ones so stubby?"): painted again from slender ones (the
  whole ones about six and a half times as tall as wide). The model will not change a thing's proportions in an edit:
  change them in the 3D it paints from. A model's green take may keep
  the haze band at a crop's top: make it green there, all but the things, before the lift. **The Guardian casts his
  shadow** on his pedestal and the way (22/11: "the guardian looks as if he stands in the air": his glass cast none).
  **Frosted, his shade is a soft lilac grey** (`frost_fill` in `IVGD_GLASS_SH`, as the slabs' shade): lit by the sun
  alone, the side away from it and his own shadow on him stayed near black as he whitened (the owner, 22/11: "when he
  whitens some spots look black"); `IV_FROST=1` frosts him from the start, for a picture.
  **The cube, four offered** (22/11: "for the square with the meander I want something else, try something yourself,
  to match in colour, and in style if you want"; `IV_CUBE_PAL="block:h,h,h,h;meander:h,h,h,h"` tries one): 1 white
  marble, its meander the rock's dark plum (`f2ebe3`; `6e5f6e`), 2 dark plum stone, its meander ivory (`857684`;
  `f1eae2`), 3 lavender grey, ivory (`bfb4c9`; `f6f1ef`), 4 terracotta, cream (`c98d76`; `f2e4d6`); then six more (the
  owner: "give a few more options for the cube"): 5 pale blue-grey, ivory (`c3cad6`; `f5f6f9`), 6 dusty rose, ivory
  (`d4aeb0`; `f8f0ef`), 7 rose-white marble, lilac-grey meander (`f3e6e6`; `9d93ad`), 8 dark slate blue-grey, ivory
  (`7b8499`; `f2f1f4`), 9 warm grey, dark meander (`cfc6bd`; `6b6160`), 10 amethyst, ivory (`a38fb3`; `f4eef6`); every
  option's four tones, lit to shade, in `IV_CUBE_PAL` form in `design/cube/options.txt`. He chose 3, the lilac grey
  with white ("the lilac grey with white, I liked it"): `block`, `meander` in `IV_WAKE_PAL`, every level. Then, the
  same day, "I want another colour and style for the cube with the meander, suggest something": four offered, its key
  kept, its stone and finish new (`design/cube/options.txt` s1-s4; `IV_CUBE_EX="block:k=v,...;meander:k=v"` sets its
  materials' own values, emit, flat_mode, veins): 1 bronze, its meander a green patina; 2 terracotta, its meander a
  black glaze, as a black-figure vase; 3 white marble, its meander gold; 4 dark veined stone, its meander a white light
  as the rings'; then eight bodies with the meander in the way's line colour (k1-k8), and eight with a meander of its own
  colour, shaded (m1-m8, 23/11: lilac grey/plum, beige/terracotta, white marble/terracotta, dusty rose/burgundy,
  blue-grey/dark blue, ochre/dark bronze, dark plum/gold, sage/dark green); he chose m1 (see level 2). Then (23/11: "is
  there something other than one big meander in the middle we can try?") six other carvings, each cut on every face by
  `tools/go/block_cube.py -- <out.glb> 0.92 11 <rosette|sun|spiral|eye|zigzag|mirror>` (a rosette of eight petals, the
  Vergina sun, a volute, the eye of ships and cups, three geometric zigzags as the film's amphora, a hand mirror), tried
  in the game with `IV_CUBE_GLB=<path>`; then patterns over the whole face (23/11: "can you try other designs too? as
  patterns?"): `checker`, `scales`, `diamonds`, `teeth`, `rings`, `waves`, `keyband` (two bands of a running meander),
  `spirals` (four small ones; 36k faces, too heavy for the game as it is); and eight more (23/11: "try other designs
  too"): `frame` (a running meander round the face's edge), `wreath`, `palmette`, `eggdart`, `basket`, `flutes`,
  `scroll`, `herringbone`. He liked `frame` ("I liked 1; can we do something around it with softer lines?"): `frame_thin`
  (finer, less deep) and `frame_calm` (two larger keys a side), each also with a lighter plum, offered. **Its lines
  light when the cube is set right, in every level** (the owner: "and they light up when the cube is activated
  correctly"; `_ivgl_meander`, the fourth level's white light on its meander, IVGL_MEA_EMIT): the second's as it comes to
  rest in its gap, the third's as it comes into its niche (`IVM_BLOCK_HOME` "NI"), the fourth's as before while its image
  stands in the square, the fifth's as it comes to rest in the deep water, before it sinks (dark again if the level
  starts over). In the water too (the owner, 23/11: "in the water I WANT it to light, just no line should come out;
  that's all I asked": it was put out there for a moment on a misreading); `IV_MEA_LIT=1` lights it from the first,
  for a picture. Of the frame cut true he said "it's too much relief, does it need so much?":
  `block_cube.py` takes a depth (its 5th value, in the source block's units, 0.726 a side; the frames were 0.026, 3.3 cm
  at 0.92 m), and the frame was offered at 0.006 (0.8 cm); then (23/11: "what if the design on the cube had lines and
  circles in the middle, like the path's?") `path4` (a ring where four ways meet, its lines running on over the edges to
  the next face's), `path2`, `path3`, `pathsq`, each line stopping at a ring's rim as the way's does, cut 0.006, subdued;
  and eight colours on `path4` ("I'd like to see other colours too"; `design/cube/options.txt` p1-p8, its lines a soft
  tone of its own colour). **He chose 1, `path4` in the lilac grey** (23/11: "I like 1; when it activates, the path and
  the circle at its centre should light"): `props/block_cube.glb` is `block_cube.py -- props/block_cube.glb 0.92 11
  path4` (cut 0.6 cm), its colours `block` `bfb4c9`, `meander` (its lines and ring) `8a7a93` in `IV_WAKE_PAL`, every
  level (the meander cube kept in the scratchpad's way only; `one` rebuilds it); lit, its lines and ring take the
  rings' white, **and the whole circle with them, never more** ("the whole inside of the circle should turn white when it
  activates"; "I asked only the inside of the circle to become white, besides the lines"): the stone within each ring is
  its own part, `disc` (`DISCS` in the builder), the block's stone with its own material, lit with the lines. A face is
  the disc only if every corner of it lies within the ring: at first the builder took a face's middle by its corners,
  which lay within the ring for the four fields round it too (their many corners run along its arc), so they were the
  disc, and lit, the whole cube went white (the owner, 23/11: "why did you make it all white"). **Since 24/11 a rose quartz, its lines a
  plum** (`dcbfc4`, `8e6878`; the owner, of six more colours on the path design, n1-n6 in `design/cube/options.txt`:
  "of the cubes I want the one that says pink"), `block`, `meander` in `IV_WAKE_PAL`, every level. Check the parts' areas
  after a build (the discs about 0.19 m2 in all). **Level 2: it lights in its gap, and no mark of the way over it or
  to it**
  ("in the first level no extra path should come out on the square, it should just activate"; "no path line should
  come out at all in 2"): the hole's node has no disc and no line of the way runs to it (their lines once rose out of the
  water as it filled). **The stone hewn** ("can we make the cube more crooked, cut and hewn? it's too straight";
  `HEWN` for the way's designs): its faces out of true 1.45 times the first cube's, seven corners broken (4.4 to 10 cm
  along the cut's normal, more along an edge), five chips (2 to 3.8 cm) running out along its edges; its marks cut
  true. Softer cuts (five corners of 1.5 to 3.3 cm, three small chips) were made when the owner said "make the cuts
  less intense", and seen beside these he kept these (23/11: "I liked this cut more after all").
  The veiled bust is out again (`observer` None). Before it (the owner, 21/11: "make something else for the
  background, whatever you like, but matching the perspective and the colours"; then of it: "I don't like the new
  background"): the ruins of a drowned sanctuary far
  off in the still sea, two rows of white columns going away into the haze, seen from above as the island is: Gemini's
  edit of the plain backdrop (`backdrop_source.jpg`) with a screenshot of the level given for its perspective
  (`design/level5/backdrop_drowned_prompt.txt`, the painting `backdrop_drowned.jpg`), laid back toward the plain one,
  0.3 of its own kept down to 0.27 of its height (under the story's lines), 0.75 from 0.36 to 0.42, 0.3 again at 0.56, where
  the ruins come near the island's top (the
  edit is aligned with the plain backdrop, so the blend leaves no ghost). Turned down: a glass colossus and the
  Colossus of Rhodes (painted from below, not as the island is seen); tried and not used: islets with a ruined temple
  (`backdrop_isles_prompt.txt`: they read as part of the level). Level 4's gate leads on into it; the end screen
  after it.
- **Level 6, being chosen (24/11)**: the twin across the water (`tools/go/twin_trial.py level6`, `design/level6/twin/`)
  kept for later ("not something with reflection, keep it for later"); the ruin's columns toppled into bridges
  (`tools/go/topple_trial.py level6`, `design/level6/columns/`) built as a scene and turned down ("no, I don't like it, I
  want something else"; its code kept in `scene_code.gd.txt`, out of the game). Ideas offered after it: the boat gliding
  on still water, the lamp at night, a turning disc ("the boat was a good direction"); a tide, shallow and deep water, a
  harbour of moored boats ("other, more open minded"); her echoes, a reclining colossus, the living Mourners, walking on
  shadows ("other?"); eight more, islands in the sky on pulleys, her boat on a sea of clouds with a weather vane, a ship
  that sails by itself, a flooding temple, the seabed, the surface of an amphora, a sea turtle, a raft on a current
  ("something out of the box?"); then walking on the still sea between the rings of the Mourners' tears, the
  sculptor's maquette that moves the real things, what looks joined is joined, her image passing from statue to statue,
  carved words that rewrite the level's rules ("give me 10 completely out of the box and clever"); then ten: the island
  that tilts under her weight, the great block she rolls by stepping off its edges (its smooth face up at the gate), the
  veil showing the temple then and now, the masks (stone, wind, sea: the water a floor, the islands walls), the mosaic of
  her face in sliding islands, leaps over statues that crumble (peg solitaire), her trail hardening into marble to carve
  the gate's pattern in one stroke, turning to stone at will, the sea that wraps round, ropes between columns that may
  not cross ("no, come on, you can do better, do a big research"). **Then a large research** (puzzle-game mechanics
  2008-2026, puzzle-design theory and classic puzzles, Greek myths and ancient machines) and ten ideas from it, each
  painted in the game's style and shown as a page (https://claude.ai/artifact/Mnp2XUPGTunAEDFvhK6Sny):
  `design/level6/ideas/` (README with rules, catches, sources and what was kept for later; the paintings and prompts).
  **The owner asked how 2 would be made ("To 2 πως θα το καναμε;")**: The Faithful, a veiled statue that takes two
  steps toward her for each of hers, sideways (the board's x) first, never a step away (water between them holds it);
  reaching her is level 5's red puff and the start again; the cracked slab holds her (a soul), not it: stepping onto it,
  it sinks and becomes stone (the script's Mourner "that she never go to the sea"; "when one is quieted it becomes
  stone"). A plate held by the statue before the gate was tried first: almost no puzzles on islet boards. Solver
  `tools/go/faithful_trial.py` (`LEVEL6`: 13 swipes, one way, 6 dead states that all end caught, no limbo; found by a
  search scored by the real decisions along the way), its film `design/level6/faithful/board_anim.py board.json <dir>`
  (a try caught at the second swipe, then the way, Greek captions); sent to the owner as a video, the build not begun.
  He: "it doesn't look very hard" (a player looking two moves ahead for danger, else heading for the ring or the crack,
  solved it 93 in 100: `tools/go/faithful_hard.py`). Now `LEVEL6` is a hard board found by a search scored by how rarely
  that player solves it (0 in 200 looking 2 to 4 ahead), 5x6, 22 swipes, one way: send it away to shut it in at the
  pier's end first, then on the crack a step up and back down brings it above her, and stepping off it she makes it
  step onto the crack; the first board is `LEVEL6_FIRST` (`board_first.json`). Then "is there no way to make it harder
  with one Faithful?": three harder boards, one statue, found by `tools/go/faithful_anneal.py` (simulated annealing,
  pruned of slabs that changed nothing; `LADDER` in the solver: 33, 37 and 44 swipes, one way each, no limbo), and all
  five made playable on a page for his phone (`design/level6/faithful/play.html`, published as
  https://claude.ai/artifact/QooUd2rD6gT39Sjr9nUfcW: swipes or arrows, the statue's rules checked against the solver on
  2,000 random move strings, the solution played on request): a solution watched looks easier than it is.
  Then "find another ten, completely original, research well, with multi-mechanism steps and cleverness": four research
  passes (chained mechanisms in games, ancient machines and automata, multi-step mechanical puzzles, myths that hide a
  mechanism) and ten ideas, each chaining three to five mechanisms, painted and shown as a page
  (https://claude.ai/artifact/2yP7BimHGKAoAJtbtgcx2Z): `design/level6/ideas2/` (README with the chains, the catches and
  the sources; the paintings, the prompts, the page). The owner: "what the hell are these, I want something very
  clever". His "πολυμήχανα" was Odysseus' word, cunning, not many machines; the ten read as contraptions. In their place
  one idea of cunning, playable: **the gaze that turns to stone** (`tools/go/stone_gaze_trial.py`): the Faithful and the
  Guardian, both already known, and one new rule: his gaze turns to stone the first statue it falls on, and the stone
  stops his gaze and her. She lures the Faithful to where, as he turns, it turns to stone at the foot of the corridor
  to the gate and shields her climb; sunk in the crack (level 6's trick), it shields no one. `LEVEL` (27 swipes) and
  `LEVEL_B` (24, a column), each one way, no limbo, the stone needed; found by `tools/go/stone_gaze_anneal.py`; both
  playable at https://claude.ai/artifact/JPUtgawNumdfmgEtrPJvDH (`design/level6/stone_gaze/play.html`, its rules
  checked against the solver on 3,000 move strings).
  The owner: "nice but a bit complicated, we keep it for future levels, can you think of something else?" **Then the
  balance** (`tools/go/lever_trial.py`): one new rule, a long marble beam on a rock in the water that tips toward the
  heavier side (weight times distance from the pivot; she weighs 1, the stone 2, so with a 5-place beam the stone's side
  always goes down; nothing on the pivot counts; empty, it stays as it was). Its ends meet the low quay (down) or the
  high terrace (up), the pivot the pier's height; stairs join heights; the stone never goes up a stair. Three boards,
  each one way, the stone needed: the counterweight (7), down to go up (18, no dead end: tip the beam with your own
  weight, push the stone onto the raised end so it rides down, come back onto the pivot by the stair and walk out to the
  end it holds up), around the stone (13, it can stick: push it past the pivot, slip out by the pier, come round onto
  the far end and push it back). Playable at https://claude.ai/artifact/N11635EHuhBfvD4A3g5Xki
  (`design/level6/balance/play.html`, its rules checked against the solver on 4,500 move strings; `boards.png`).
  Annealing (`ann2.py`-style, in the scratchpad's way) only found variants of the hand-made boards; good lever boards
  were designed by hand and proven.
  The owner, of the balance: "let's go with 2, show me", then "actually I didn't like it, something else". In its place
  the obedient ones (`tools/go/obedient_trial.py`: veiled statues take every step she takes, at once and front first,
  even when she cannot move; into the sea they sink and become stones flush with the way, so the second walks out over
  the first; off the board the open sea takes them; boards by an annealer in a frame, the gate's islet on top, a strait,
  the shore; `design/level6/obedient/play.html`, its first board only), laid aside for later when he came back: "the
  balance wasn't bad, a little smarter if we made it". **Then the scale** (`tools/go/scale_trial.py`): the same beam,
  one rule changed: when both sides weigh the same (weight times distance) it lies level, and level every place on it
  is at the pier's height and meets the piers beside it (empty, it lies level; the old rule kept it as it was). So the
  stone, twice her weight, holds her end level only at half the distance; it is loaded from a pier only while the beam
  lies level; and at the far end it raises her past a ring standing at the pier's height. Three boards, each one way,
  the stone and the level needed: the balance (7), high (16, no dead end), at half the distance (19). Playable at
  https://claude.ai/artifact/2LJpgX1E2ki1r9mWFPVpTJ (`design/level6/scale/play.html`, its rules checked against the
  solver on 4,500 move strings; `boards.png`). Found by annealing about the hand-made first board (rewarding the three
  heights used and the level at an end with the stone on the beam), then pruned of cells that changed nothing.
  The owner: "something better with a scale"; a two-pan scale was begun (`pans.py` in the scratchpad's way: the heavier
  pan sinks, she rises by throwing ballast out of hers) and stopped: "damn it, think of something clever in general",
  "not something different: completely, clever, out of the box". **Then the eye** (`tools/go/eye_trial.py`): inside the
  glass only what is seen is real, so the game's own eye is a rule: sea hidden behind something tall is not there and she
  walks over it. The eye looks down the board's diagonal from the front (the game's camera is near isometric); a pier or
  the stone one place high hides the place right behind it (in a true isometric eye its top covers that place exactly),
  a tall pier two. She pushes the stone (onto slabs only) to hide the gap she needs, then walks behind it. Four boards,
  each one way, no dead end: behind the pier (4), the stone hides (13), two stones (17), the piers (20); playable at
  https://claude.ai/artifact/NBZMKpSm3dck7Uw1eAz4KU (`design/level6/eye/play.html`, drawn isometric so the stone truly
  hides the sea, "look behind" shows what it hides; its rules checked against the solver on 6,000 move strings;
  `boards.png`). In the game it would want an orthographic camera at the isometric angle for this level.
  The owner: "not again with stones you push". **Then the island that turns** (`tools/go/turn_trial.py`): the eye's
  rule with no stones: piers hide the sea behind them as the eye sees it, and stepping onto a round disc turns the whole
  island a quarter on the sea (clockwise), so the eye sees it from the next corner and other gaps are hidden. Four
  boards, each one way: the disc (3), round and round (14, no dead end), four corners (16), the great turn (18); found
  by annealing (rewarding the views used, the turns and the crossings over hidden sea; punishing a step back and forth
  on a disc, which the first boards needed to cycle the views); playable at
  https://claude.ai/artifact/BrGTV9f9fF4oZmXtHnDK5b (`design/level6/turn/play.html`, drawn isometric and turning, its
  rules checked against the solver on 6,000 move strings; `boards.png`).
  **How the owner wants new levels chosen (26/11)**: "make them as previews I can play, the way you make them", "I meant
  the way you made it that I can play", "and then we move it into the game with proper graphics". So each idea for a
  level is first a small playable page (a solver in `tools/go/<idea>_trial.py`, boards proven one way, the page's rules
  checked against the solver on thousands of random move strings, an undo where she can be lost), sent with a sheet of
  its boards; only the one he chooses is built in the game. Three more on 26/11, none with a stone pushed:
  **the obedient ones** with four boards (`obedient_trial.py`; the fourth, the pier, 16; playable at
  https://claude.ai/artifact/54wXm7T3cJQUPZd39uEF51, `design/level6/obedient/play.html`); **the still water**
  (`tools/go/boats_trial.py`): boats glide on glass water until they strike a slab, a rock or a boat; a boat struck
  passes the knock through the row touching it to the last, which glides on, as in Newton's cradle (and may strike
  another); off the board the open sea takes a boat, and her with it; she steps onto boats, from boat to boat and off,
  and nothing is pushed from land. Six boards, each one way: the boat (4), the knock (4), the cradle (6), the round
  (13), the row (18), the passage (18); the last three annealed (rewarding knocks, cascades, boats reused after a knock,
  every boat needed; the way's length capped and its repeats punished: uncapped, it found ways of 115 swipes going round
  and round) and pruned; playable at https://claude.ai/artifact/Ei1EWQ82GmwsNZ3C69N3q2 (`design/level6/boats/`);
  **don't look back**, Orpheus (`tools/go/orpheus_trial.py`): her soul follows one step behind, stepping where she
  stood, unless that place would not bear it (a bridge whose plate it would leave): then it waits, holding its plate,
  and follows again once she passes beside it; if after her step the soul stands on the line she faces (over slabs and
  water, as far as a rock), she has looked back and it is lost; a plate holds its bridges up while someone stands on it,
  and a bridge that sinks under her takes her; the gate lets her through only with the soul right behind. The soul always
  one step behind made a maze (her place and the soul's one and the same choice); the waiting soul is what gives the
  board a memory. Four boards, each one way: the bridge (4), the turn (7: to turn back, let it wait on the plate and
  walk round the bridges it holds), the wait (15), the great round (20); playable at
  https://claude.ai/artifact/3GwtpacpYW76JPH45WN7NB (`design/level6/orpheus/`, her look drawn as a band ahead of her).
  The owner, of these three: "wtf no". And: "also I'd like you to make the samples in isometric, as you did before at
  some point": **every playable sample is drawn isometric**, as the eye's and the turning island's pages are
  (`design/level6/eye/play.html`, `turn/play.html`), never flat from above as these three were. His "the way you made
  it that I can play it" had pointed at the turning island's page. Asked what next, he chose "new ideas, isometric".
  **From statue to statue** (`tools/go/swap_trial.py`): where she cannot step she looks that way, over the sea and flat
  stone as far as a column, and her soul passes into the first statue she sees: they change places, so she crosses the
  sea and the statue stays where she stood (on a plate it holds that plate's bridge up). Five boards, each one way: the
  look (3), the plate (4), three islands (14), beside the gate (18), four islands (16; a player swiping at random wins
  6% of tries in 150 swipes, the others 12-31%); found by annealing (rewarding swaps, statues set on plates, a statue
  used twice, a near statue hiding a far one; every statue, plate and bridge needed) and pruned. Playable, isometric, at
  https://claude.ai/artifact/X9ntEnGJRqipxXn6GNwm92 (`design/level6/swap/`, a dotted light toward each statue she sees;
  its islands fitted to the page, not the whole sea; rules checked against the solver on 10,000 move strings).
  **Behind your back** (`tools/go/back_trial.py`): she looks the way she last stepped; after each of her steps every
  statue not in front of her (in the half of the world she faces) takes one step toward her, along the way it is
  farther first; one that reaches her takes her; on a plate a statue holds its bridge, and a bridge that sinks takes
  whoever stands on it. Four boards, each one way: behind you (3), two plates (20), the lure (15), the bridge that
  sinks (18: a random player wins none of 400); annealed with a step back and forth punished (the first finds lured the
  statues by dancing on one spot) and pruned. Playable, isometric, at https://claude.ai/artifact/JeViP75fc6SZWn2Crknzac
  (`design/level6/back/`, her look a band of light, the statues she sees lit about; checked on 8,000 move strings).
  Tried first and dropped the same day: a sun turning the shadows of columns into ways over the sea (`shade.py` in the
  scratchpad's way): a maze, 22 to 46 states.
- **Level 6, behind her back (`goback/`, `FLIP=goback`, in the game since 26/11)**: the owner chose the sample "Behind
  your back" ("το δυο πλακες, 2 μου αρεσει, φτιαχτο σε πιστα"; then "βασικα το 4 φτιαξε πρωτα": its fourth board, "the
  bridge that sinks", first; "two plates" after). The script's seventh truth: the goddess woke every statue he carved
  from outside, and he could not bear to look at them; its line "The goddess woke his statues. / He could not bear / to
  look at them." (to be settled with the owner). The rules are `tools/go/back_trial.py`'s `move`, ported as they are
  (`_ivb_move` in `ch1.gd`; the autoplay's `IV back step` lines give the solver's own trace, 18 swipes): she faces the
  way she last stepped; after each of her steps every veiled statue not in front of her (the half she faces) glides one
  place toward her, the way it is farther first, the other if that is shut; one that reaches her takes her (a shadow of
  its stone, a puff, the start again: `_ivb_out` through `_ivgd_seen_out`, which takes its colours); a plate holds the
  bridges of its letter up while she or a statue stands on it; a bridge sinks when no plate of its letter is held,
  taking whoever stands on it (a statue goes down into the water and is gone; she to the water and her knees in it,
  then a puff in the water's colour). One node a swipe (no long walks). Plan `tools/go/back_plan.py <plan.json> [board]`
  (its puzzle's `back`: cells, statues, plates, bridges, riser_of, bridge_edges, size, step, origin, face0), build
  `ivory_level.py -- goback/level.glb goback/level.json 606 24 goback/plan.json`; the bridges are its risers (`B0`,
  `B1`), sunk 0.32 under the water as pale shapes (`_ivb_risers_apply`, their foam and rings as the waking's stones).
  The plates are squares of light as level 4's (`_ivgl_pad`), unlit in the third level's unlit grey-lilac, white while
  held; the way's lines stop at their frames, no disc in them. The statues (`statue_welcome` by the gate,
  `statue_standing`; 1.95 m, their images in the water following them) glide a moment after she sets off, turning their
  way and leaning a little into it, dust at their feet; the ones she looks at are lit, white marble with a warm light in
  it and at its edges and a pale light about them; behind her back they are a grey-lilac stone in their own shade
  (`_ivb_statue_lit`, `IVB_SEEN_*`, `IVB_STONE_PAL`; white either way, the one she looked at hardly told apart). Her look as a band of light on the ground ahead of her, as
  the sample draws it, was tried with the Guardian's `iv_gaze` (`iv_gaze2.z` 1 its warm white): in 3D it lay on the
  water 0.9 m under the walk, apart from her, and read as a light of its own; off (`IV_LOOK_A` tries it). Backdrop: dusk,
  painted by the image model with the first and fifth levels' backdrops as style references: a crowd of tall veiled
  statues standing in the shallow sea far off in the haze, turned toward the eye, the sun low at the upper right
  (`design/level6/back/backdrop_b_raw.jpg`, its prompt `backdrop_prompt_b.txt`; `a` had the second level's statues over
  again, the raised arm, the one lying), its sky's streaks taken out (`backdrop_destreak.py ... 0.4 0.46 <sun mask>`);
  `horizon` 0.54, `sun` [0.758, 0.348]. **Then (26/11) its crowd seen as the level is** (the owner: "it does not match
  the perspective at all"): `goback/backdrop.jpg` is the same dusk sky without statues (the image model's edit, its
  streaks out down to 0.56), and the crowd is a water-details card (`goback/wd_statues.png`): ten statues stood in 3D in
  the level's sea for a render (`IV_STATUES_ADD`), repainted by the image model in the old crowd's haze, lifted; the two
  that stood where the great rocks now are left out; the card at its farthest statues' depth so the rocks stand before
  it (`design/level6/back/far/README.txt`). **Great rocks at the island's back** (the owner, 26/11: "and big rocks at the
  upper part of the platform, in the others we have richer rocks"): eight in `rocks_after` (`BACK_ROCKS` in
  `back_plan.py`: the greatest at the top corner, in the water between the gate's islet and the first bridge's end, the
  highest behind it, others behind the gate and down along the long walk's back, lower toward her start); clear of the
  bridges and of every floor (the corner's water is theirs now). After a rebuild run `godot --import` (the shore map is an
  imported texture: the game read the old one with the new rect). **The foot of the screen** (the owner: "I also want
  something to adorn the bottom part of the screen"): three offered, painted into its frame and lifted
  (`design/level6/back/bottom/`): a toppled veiled statue lying half sunk, the colossal veiled head fallen (the first
  level's spare, liked there), an empty boat. **Then "redesign the level in Gemini first"**: five concepts painted from
  the game's frame (`design/level6/back/concept/`, README); **he chose 5, a silver dusk in mist**, and the level is
  brought to it: `goback/backdrop.jpg` its sky and sea painted alone from it (shifted by the eye's follow at her start,
  0.06 of the height down; its streaks out; the haze band softened so no line shows; `horizon` 0.56, `sun` [0.782,
  0.244]); no darkening at the edges (`vr` hidden, as the fourth level's); no birds; a line of foam all round its stone
  (`IVB_LIP`: the sea shader's `lip_k`, `lip_all`, `lip_w`); soft banks of mist on the water where the concept has them
  (`IVB_MISTS`, the fourth level's mist shader, placed by `IV_WD_PICK`; `IV_MISTS=0`); the far crowd restaged at the
  concept's places and sizes, upper left, six statues seen from above, in its mist (`design/level6/back/far2/README.txt`);
  then (the owner: "the head with facets and the statues behind as in concept 5?") the concept's own statues lifted from
  it (`goback/wd_statues.png`, `design/level6/back/c5stat/README.txt`); at the foot, the colossal veiled head half sunk
  at the lower right, as the concept has it, repainted with facets and then softer ones ("less visible facets":
  `goback/wd_head.png` from `head_facets_soft*`, `design/level6/back/head/`). Level 5's gate leads
  on into it; the end screen after it; the start screen's numbers 1 to 6. `IV_SOL="c16 c15 c16"` is taken,
  `IV_SOL="c36 c35 c34 c33 c23"` sinks with a bridge.
- **Level 7, a proposal (27/11): the counterweights** (the owner, after asking about Monument Valley's puzzles and the
  length of its chapters: "each map a series of clever puzzles on large structures", then "make a new proposal"):
  Theron's workshop, a tower of five tiers out of the sea where the marble was hoisted on counterweights; each tier a
  puzzle, its ring's light taking her up to the next (in the game the eye shows one tier at a time). Two rules, one of
  them known: hoists (two platforms on one rope over wheels, one tier apart; after every step the heavier side goes down,
  equal they stay; she weighs 1, a statue 2) and the sixth level's statues that move only behind her back, which ride
  the hoists and climb the stairs as she does; stairs join a tier to the next. Solver `tools/go/tower_trial.py`
  (`STAGES`: the counterweight 6, the ride 15, two weights 17, two ropes 17, the summit 19; each one way; found by
  annealing about an all-floor grid, its score for the way's length, one way, the hoists moved, every statue and hoist
  needed, few stairs and no step back, then pruned of cells that changed nothing; the scripts in the scratchpad's way).
  Playable, isometric, at https://claude.ai/artifact/BWSHyjRTVmXJQB3Sf5wLzo (`design/level7/tower/play.html`: the
  frames, ropes and wheels drawn, the platforms riding; its rules checked against the solver on 6,000 move strings;
  `boards.png`); the whole tower as one structure, the five tiers stacked on a rock core as a blockout
  (`blockout.jpg`) and painted by the image model in the second level's style (`concept_first.jpg`, `concept_prompt.txt`).
  **Then more ancient Greek** (the owner: "can we make the tower more ancient Greek?"): the model kept the first
  painting's arches and rough masonry when asked only to edit it (meanders and friezes laid on, nothing more), so it was
  painted again from the blockout with the Greek named first (Doric colonnades between the floors with their architrave,
  triglyphs and metopes and cornice, ashlar walls, a stepped crepidoma into the water, a temple front with acroteria on
  top, meander bands, faint paint on the frieze, the hoists as Greek builders' cranes; post and lintel only, not one
  arch), then edited once more to take out the arches it still kept: `concept.jpg` (`concept_greek_prompt.txt`, then
  `concept_greek_noarch_prompt.txt`); B, the first painting edited twice, a colonnade on a crepidoma at its foot
  (`concept_greek_b.jpg`); `greek_compare.jpg` the three side by side. Name post and lintel and "not one arch"
  explicitly: the model paints a tower with Romanesque arches by default.
  Asked "how can you put clever puzzles that combine?", ways were put to him (one rule a tool of the other, a rope or a
  water level shared by floors, a statue carried up from floor to floor, coming back down, the move that looks wrong) and
  six ideas when he asked for more; then **"instead of the hoists, can we think of something else?"**: five put to him
  (the Tower of the Winds, the light down through the tower, the water of the cistern, plinths that raise stairs, floors
  that turn), and of the first, recommended: "make the preview and show me".
- **Level 7, a proposal (27/11): the Tower of the Winds** (in the hoists' place): the tower in tiers as the Tower of the
  Winds in Athens, the winds carved in its frieze, a bronze Triton vane on its roof. One new rule beside the sixth
  level's statues behind her back: stepping onto a wind's bronze disc sets the wind to blow the way of its arrow, and it
  blows on until another disc turns it; after the statues' steps it pushes every statue she does not see one place
  downwind (their veils catch it; her it does not move): along the floor or down off a ledge, never up, never into a
  column or another statue; off the edge into the sea it is gone; onto her, it takes her. What she sees holds still, so
  she anchors a statue by looking at it; with the wind at their backs they come two places a step, against it they stand
  still. Plates and bridges are in the rules (the sixth level's) but no tier uses them: the annealer's plates came out
  unreachable, their bridges only holes, and were taken out. Solver `tools/go/winds_trial.py` (`STAGES`: the wind 6
  (made by hand), against the wind 7, the stairs 12, the turn 13, the look 16, four winds 18; each one way; annealed
  about an all-floor grid, rewarding winds turned, pushes, statues held by her look, lost and fallen, every statue and
  disc needed, no step back, then pruned; the annealer and pruner in the scratchpad's way). Playable, isometric, at
  https://claude.ai/artifact/NpDJcMCzchJWyMEnGXye2T (`design/level7/winds/play.html`: the discs with their arrows, the
  wind's streaks drifting over the tier, the veils leaning downwind, the wind named in the stats; its rules checked
  against the solver on 6,000 move strings; `boards.png`); the six tiers stacked as a blockout (`blockout.jpg`) painted
  by the image model in the Greek tower's style (`concept.jpg`, `concept_prompt.txt`: Doric colonnades, the winged
  winds' frieze, the conical roof and its vane, the discs, veils and mist streaming).
  The owner: "no, something smarter". Two put to him (the tries; everyone's eyes: what anyone sees does not move, the
  statues seeing straight ahead, pinning each other); he: "let's see the one", and "in general, can you find me puzzles
  where you control many statues?".
- **Level 7, a proposal (27/11): the tries** (the script's "he carved a thousand statues, but none was her": each of
  her failed tries is one of them): she may step off into the sea (or onto a bridge that is down) and fall; her try is
  carved, a statue of her that walks the very same walk again: the floor begins over, she and every statue of her tries
  at the start, each taking its recorded step at each of her steps; at the end of its walk it stands still for good,
  where she stood when she fell. The statues pass through her and each other but weigh: a plate holds its bridges up
  while she or any of them stands on it (the sixth level's plates and bridges). A floor carves at most K statues; a fall
  beyond them begins the floor over with the same statues. So she must fail on purpose and plan where and when; a try
  that passes over a plate holds it only for those steps. (The statues are the same walks in a world where more stand on
  plates, so every bridge one of them crossed is up again when it crosses it.) Solver `tools/go/tries_trial.py` (a try
  kept as the plates it holds and when; four floors made by hand: the first try 8, the wait 9 (her try is slower than
  she is: a step back), two jobs 15 (one try passes over the near plates at the very steps she crosses their bridge and
  ends on the far plate), two tries 17 (the first holds the near bridge, the second crosses it to the far plate); an
  annealer was too slow, its unsolvable boards searching to the end of time; in the scratchpad's way). Playable,
  isometric, at https://claude.ai/artifact/6jFY7BEx1DwWEZZfXwXCU6 (`design/level7/tries/play.html`: the tries drawn
  as her figure in stone with their numbers, the statues the floor still has as slots by the count; its rules checked
  against the solver on 6,000 move strings; `boards.png`); a moment of the fourth floor painted by the image model in
  the second level's style (`concept.jpg` from `concept_frame.jpg`, `concept_prompt.txt`: two marble statues of her on
  the plates).
  Then four kinds of puzzle where she moves many statues were put to him (the dance: every statue takes her step; the
  procession: they follow in a line; the soul that changes body; the mirror); he: "4, the one goes up, the other goes
  down".
- **Level 7, a proposal (28/11): the mirror** (`tools/go/mirror_trial.py`): her image, a statue of her in a pale lilac
  stone with a light about it, takes every step she takes, mirrored as an image in still water: up the board (screen
  ↗) it goes down (↙), down it goes up, left and right her way. Each swipe moves both one place; the sea, a column or a
  bridge that is down stops each on its own (the one stays, the other goes: that is how she sets them apart); they are
  bodies, neither steps into the other, and if both would come to one place or pass through each other neither moves;
  plates and bridges as the sixth level's, a sinking bridge taking either and the floor beginning again; done when she
  stands in her white ring and her image in its lilac one, at once. A column and the sea stop alike (no one falls), so
  a hole within an island is drawn as a column. Five floors found by annealing (`anneal_m.py` in the scratchpad's way:
  a score for the way's length, one way, the steps where one is stopped and the other goes, bridges crossed, every
  bridge needed, no step back) and pruned: the image 9, apart 13, the bridge 15, the plate 19 (98 places they can no
  longer come out of), two bridges 22; each one way. Playable, isometric, at
  https://claude.ai/artifact/KhLD5mmShVY7xNfEXxkRHp (`design/level7/mirror/play.html`, its rules checked against the
  solver on 7,500 move strings; `boards.png`); a painting of its look from the third floor (`concept.jpg`; the model did
  not keep the layout). **The boards sheets' titles are drawn in FreeSerif** (`/usr/share/fonts/truetype/freefont/`):
  the repo's Cormorant variable font has no Greek, and the first sheets of the tower, the winds and the tries showed
  boxes for every Greek letter (all four rebuilt). **The owner, 28/11: "nice, keep it for one of the maps"**, and "find
  me others, more mechanical". Five put to him, each an ancient machine, none with a stone pushed or a hoist: the gears
  (the Antikythera mechanism: round floors of slabs meshed as gears, a quarter turn at a bronze handle, the meshed ones
  turning the other way, whatever stands on them riding round; recommended), the water clock (Ctesibius: valves, the
  water rising a step at each of her steps, floating slabs), the music box (Hero's cam drum: a pedal turns it a notch,
  pillars rise and sink in its pattern, she rides them up), the clock hand (a long bridge sweeping one place a step
  about a pivot, she rides it, a lever turns it back), the automata (Hero's theatre: platforms on carved tracks, one
  cord moves them all a place along their own tracks).
- **Level 7, a proposal (28/11): the gears** (the owner chose "1" of the five: the Antikythera mechanism): Theron's great
  bronze mechanism in the sea, its floors round wheels three places across, a marble hub and up to four marble spokes to
  a bronze toothed rim, open water between them. A crank (a bronze pinion on a post at a wheel's corner, a handle on it)
  is turned by a swipe into it, she not moving: the wheel turns a quarter the way she pushes the handle round its hub
  (pushed from the east, west round; the sign of r × d, r the crank's corner from the hub); wheels whose hubs are three
  places apart in a row or a column mesh and turn each the other way, the whole train at once; whatever stands on a
  wheel rides it round (she from spoke to spoke). The sea and columns stop her, no one falls, so there are no dead
  ends; a crank may be pushed from a slab or from a spoke of another wheel beside it. Solver `tools/go/gears_trial.py`
  (`STAGES`: the wheel 10, two wheels 16, the pair 15, from afar 16 (a wheel with no spoke turns the train from the far
  slab), the mechanism 22 (four wheels, two trains); each one way; found by annealing (`anneal_g.py` in the
  scratchpad's way: the way's length, one way, turns, rides, cranks used, every crank and wheel needed, the meshing
  needed, few slabs, and how rarely a player swiping at random comes through, `rw.py`: 0.06% for the mechanism in 150
  swipes) and pruned). Playable, isometric, at https://claude.ai/artifact/Xk5jCQ3NrcLZZqFniWiSjF
  (`design/level7/gears/play.html`: the wheels turning, the pinions spinning against their rims, an arrow on the rim
  showing which way a crank beside her would turn it; its rules checked against the solver on 7,500 move strings;
  `boards.png`); the mechanism's floor painted by the image model from its own frame (`concept.jpg` from
  `concept_frame.jpg`, `concept_prompt.txt`: patinated bronze gear wheels with meander bands on their rims, marble
  spokes, pinions with handles; it kept the layout).
  **As one great structure** (the owner: "how would we make these into large structures?"): a stepped sanctuary that is
  a machine, four terraces of ashlar out of the sea, the top of each a shallow pool holding its floor of wheels (one
  puzzle a terrace), stairs between them; the walls between terraces hold fluted columns whose flutes are gear teeth,
  each meshing a wheel of the terrace below with one of the terrace above, so the whole is one train from the sea to the
  summit (a turn below turns the floor above: how she leaves one floor sets the next, and she may go back down); on the
  summit the great dial lies flat in its pool, its hand a marble bridge to the gate, driven by every train beneath
  (the last puzzle: set the whole machine so the hand points to the gate). Blockout drawn in the page's own isometric
  code (`design/level7/gears/structure_blockout.html` → `structure_blockout.jpg`), painted by the image model with the
  gears concept and the second level's for style (`structure.jpg`, `structure_prompt.txt`; it kept the layout). Not yet
  a playable whole: the columns' links between floors are not in the solver.
  **As a tower** (the owner: "in the form of a tower?"): floors stacked as full decks hid one another from the game's
  eye (`tower1` in the scratchpad's way), so the tower's core is a colossal fluted drum whose flutes are gear teeth, bound
  in bronze at each floor, and the floors stand out round it in a spiral (right, left, right, left, rising), each a
  marble platform on Doric columns holding a pool of wheels, its innermost wheel meshed with the drum, so a turn on any
  floor turns the drum and every floor's inner wheel; a stair winds up round the drum's front; the dial crowns it, its
  hand a bridge to the gate. Blockout `design/level7/gears/tower_blockout.html` → `tower_blockout.jpg`, painted as
  `tower.jpg` (`tower_prompt.txt`; it kept the layout and added a winding stair round the drum).
  Asked "is it clear though?": one floor is, the link between floors is not (an effect on a floor the eye does not show
  reads as chance; the drum's flutes read as ornament; solving above undoing below annoys); put to him: link only the
  next floor and keep both in view, make the link seen (the meshed wheels alike, a marker on the drum, a first floor
  that teaches it), a bronze pin locking a floor once left. **Then "I'd like the player never to be hidden at all"**:
  the rule for any structure: on every line the eye looks along (x - y the same, toward +x+y) the floors only get lower
  toward the eye, so a higher floor is always further back and never above or before a place she can stand; stairs and
  toothed columns stand at a floor's sides or back, or before a floor only below its top; and in the game, as a safety
  net, anything that still comes between her and the eye fades. **The open tower** (`tower_open*`): the fluted core and
  its dial at the very back, the four floors coming down its front toward the sea in a zigzag (front, left, right, left,
  each a block of ashlar with its pool of wheels), stairs at their sides, a toothed column between two of them;
  blockout `design/level7/gears/tower_open_blockout.html` → `tower_open_blockout.jpg`, painted as `tower_open.jpg`
  (`tower_open_prompt.txt`; it kept the layout, every floor's top in view).
  **Richer and more ancient Greek** (the owner: "can we make it richer and more ancient Greek?"): the image model's edit
  of `tower_open.jpg` alone, keeping all else, with the rule written into the prompt (nothing on or over a floor's top,
  its pool, wheels, spokes, slabs or her, nothing before them; new things only on the faces toward the eye, the back
  edges, the tower, the summit and the sea at the foot): Doric half-columns and an entablature of triglyphs and painted
  metopes (zodiac, sea creatures, gear wheels) on the blocks, a crepidoma into the sea, an Ionic tholos with a zodiac
  frieze round the tower, the gate a temple front with pediment and acroteria, statues, tripods and a brazier at the
  back corners, fallen drums, a capital and a moored ship at the foot: `tower_open_rich.jpg`
  (`tower_open_rich_prompt.txt`; beside the plain one in `tower_open_rich_compare.jpg`). Painted again from the
  blockout instead (`tower_open_rich_b.jpg`), the model gave the gate an arched opening: not used.
  **The whole tower, playable** (the owner, 2/12, of the rich painting: "how will this work with our logic? I mean what
  we do with a swipe a square", then "make me the whole tower in the preview's form"): `tools/go/gears_tower.py`, the
  gears' rules on many floors in one grid: each floor a basin at its own height; a stair one swipe up or down between
  its foot and its head; wheels on one floor mesh as before; `links` mesh a wheel below with one above (the toothed
  column) and the last floor's wheel with the dial (the core); the dial `D` is a bar two places each way with no crank,
  set only from below, the bridge from the stair's head to the gate. Floor 1 is 9 swipes and its stair. Floors 2 and 3
  are 30: the third's exit is reached only over the linked wheel, which has no crank of its own, so how she leaves the
  second sets it. Floor 4 and the summit are 21: she must leave the fourth with the bar along the way to the gate.
  Found stretch by stretch by annealing (`anneal_t.py`, `layout.py`, `combine.py` in the scratchpad's way): the layout
  fixed (floors, stairs, linked hubs, the dial), the floors' wheels, spokes, cranks and slabs searched, scored as the
  gears' plus every link needed (without it, no way), turns on every floor, no crank pushed over and over. Joined and
  proven: 62 swipes, one way, no way at all without either link, a random player through 0 of 400 tries. Laid out by
  the never-hidden rule (floors higher toward the back in a zigzag, front, left, right, left; the core behind).
  Playable, isometric, the eye following her (a button shows the whole tower), at
  https://claude.ai/artifact/GHs3xK1qkKtrgRiRsKjJnK (`design/level7/gears/tower/play.html`, its rules checked against
  the solver on 8,000 move strings; `boards.jpg`; the rich painting at its foot). Before it, the rich painting was
  annotated with the route and the links (`tower_open_rich_logic.jpg`); its floor 3 has its two stairs side by side.
  **Then laid by hand, one idea a floor** (the owner, 2/12: "I like the logic but not how it's solved"; the annealed
  tower pushed one crank twice running, walked on and on, and read as chance): floor 1, the wheel (turn it, step on, ride
  it round twice, step off); floor 2, the pair (ride the near wheel and the far one's spoke comes round to meet you, ride
  that one, then one last push at the stair's foot, which turns floor 3's wheel through the column); floor 3, the column
  (a small landing, its bar with no crank, laid from floor 2; the stair down leaves from its arm); floor 4, the tower
  (ride, don't walk across: the ride turns the dial through the core; walked across, the bar lies wrong at the summit);
  the summit, the bar to the gate (arms one place, the dial smaller). 33 swipes, one way, no crank pushed twice running,
  no way at all without either link; a random player through 3 of 400 tries. `TOWER` in `gears_tower.py` (the first,
  annealed, kept only in this note); the page republished at the same address, checked on 8,000 move strings. Searching
  about hand-laid skeletons with a score for a clean way (`anneal2.py`, `tpl*.py` in the scratchpad's way) still gave
  floors that only walked or rode three quarters round: good floors here are designed by hand and proven.
  **Then another puzzle** (the owner, 2/12: "can you think of another puzzle"), the logic kept, laid by hand round a side
  room: floor 2, the bridge (its wheel a bar lying across the way to floor 4, with no crank of its own); floor 3, the
  crank room, up a second stair from floor 2 and going nowhere else (walk out to the wheel's far spoke and push: the
  wheel carries you back to the stair, and through the column the bar below swings into line; pushed from the near
  spoke it carries you off the other way and back, the bar unchanged); down again and over the bar to floor 4; floor 4
  as before (ride, don't walk); the summit, the dial's hand one arm with a crank of its own beside it: it must point at
  the landing when she comes up (set from floor 4), then she rides it round to the gate at its side. 33 swipes, one way,
  one stair taken back down; no way without either link; a random player through 6 of 400. `TOWER` in `gears_tower.py`;
  the page (same address) draws cranks on the summit and a gate facing either way; checked on 8,000 move strings.
  **Painted much more masterfully and strangely** (the owner, 2/12: "can you design it much more masterful and strange
  in Gemini?"): four directions, each the image model's repaint of the playable tower's own whole view with the rich
  painting for the look, the layout kept and nothing on or over a floor's top (`design/level7/gears/tower/paint/`,
  README, prompts, `sheet.jpg`): 1 the astronomer (armillary rings round the tower, star maps inlaid, a starry sea), 2
  the sleeper (a colossal marble woman under the water, hands holding gears; its first take lost the front floor), 3
  the hands (marble hands hold the floors up, the tower in a carved veil, statues hung upside down in the sky; an extra
  figure painted out), 4 the clockwork sea (great gears half sunk, waterfalls into water wheels, bronze birds and fish).
  The model adds a second figure unless told "only one figure"; name every floor that must stay.
  **Then (2/12) "can you think of other puzzles with the logic of floors and tower? not necessarily with gears"**: five
  put to him, each living on the tower's up and down: the cistern (water flows only down: a valve on a floor drains its
  pool into the floor below, floating slabs rise and fall with the level, an Archimedes' screw at the foot lifts one
  measure a floor; recommended), the falling light (one shaft of sun down through holes in the floors, the goddess's
  mirrors on each floor send it down other shafts, lighting rings that open doors below; her body casts a shadow), the
  fallen (a tower she goes down; the sixth level's statues move behind her back and, stepping into a hole, fall to the
  same place on the floor below and stay, so she drops them ahead onto the plates and gaps she will need), the tide (a
  water clock: the sea rises a step every few swipes and falls again, floating stones ride it to the stairs, the low
  floors drown), the tower and its image (the mirror kept on 28/11: as she climbs the tower her image climbs down its
  reflection in the water, plates in the image holding bridges in the real tower).
- **Level 7, a proposal (2/12): the cistern** (the owner: "make a demo", of the five above: the first). A tower of
  cisterns out of the sea, each floor a basin of water at a level from empty to its brim, in measures; the water only
  goes down. Floating slabs (cedar rafts in the preview) stand at the water's level and carry her; pillars are under
  the water when it stands above them; the rim never; a cistern's floor is walked only when it is empty. She steps only
  between things of one height on her floor; floors join only by stairs (a cistern's water is held by its walls: a
  "rim of one is the floor of the next" world was tried and dropped, she would have walked through the walls). A swipe
  into a bronze wheel pours one measure from its cistern down into the one below, if there is water above and room
  below, and not over the stone she stands on; the Archimedes screw at the foot lifts one from the sea into the first,
  the sluice beside it lets one out. Solver `tools/go/cistern_trial.py` (`TOWER`, laid by hand, one idea a floor:
  the screw, the pull (pull floor 3's water down to you: you rise, and its landing comes out of the water), room below,
  the gate on the emptied top's floor; 22 swipes, one way, 134 of 323 states dead; the water passes down the tower as
  she climbs it, so each floor must pass a measure down before she leaves it; forget it and a stair back down lets her
  mend it). An annealer about it (`anneal_s.py` in the scratchpad's way) gave cluttered floors that read as noise:
  designed by hand, as the gears tower. Playable, isometric, the eye following her, at
  https://claude.ai/artifact/UAAmy28b8jpVGsdfb7Ypgb (`design/level7/cistern/play.html`: the water rising and falling,
  a stream down each spout as it pours, an arrow along the spout of the wheel beside her, a line saying why a wheel
  will not turn, the levels under the picture; its rules checked against the solver on 6,000 move strings);
  `boards.jpg` the way in six whole-tower stills with captions.
  **Then stood up as a tower** (the owner, of the first, a zigzag of floors with stairs across the gaps between them,
  two of them side by side: "the stairs confuse as they are, and I'd like it all more vertical, in a tower's logic"):
  floors of 5 x 3 stacked straight up the picture, each 3 places back along the eye's line (so each one's top shows
  above the last, and nothing above hides her); every stair is the same, a short flight from a floor's back corner
  (0, 0) over the wall to the next one's landing (3, 2), up (↗); every spout a lion's head in the upper floor's front
  wall at (4, 2), its water falling straight into the floor below at (1, 0). The same ideas re-laid (`TOWER`): 24
  swipes, one way, 22 of 89 states dead (forget the sluice and only "back" mends it); the page, its sheet and its
  check redone (the same address).
  **Then (2/12) "I'd like something where the waters go from floor to floor, and give me some more ideas"**: six put
  to him, each with water travelling through the tower: the cascade you steer (one stream from the summit, bronze
  sluice gates on each floor send it left or right down other channels; where it runs it fills basins and lifts
  slabs, where it stops they drain; a gate high up changes where it lands on every floor below; recommended), the
  water mill (the falling stream turns wheels that turn the gears floors only while it runs: the gears' logic driven
  by water), the cup of Pythagoras (a cistern filled to its brim empties all at once through its siphon into the one
  below, which may fill and empty in turn: chain reactions down the tower), communicating vessels (a pipe opened
  between two floors' cisterns brings them to one height, so water rises to a floor above from one higher still),
  the jar (she carries one measure in an amphora, up or down the stairs: she is the only pump), Hero's fountain
  (water sent down into a sealed vessel drives as much up out of another into the summit: the only way up).
- **Level 7, a proposal (2/12): the waters, six demos** (the owner, of the six above: "a demo for all"): one engine,
  `tools/go/waters_trial.py` (the cistern's rules, many basins a floor (`bas` rows), devices worked by a swipe: `spout`,
  `lever` (the stream's gates), `pipe` (communicating vessels: a measure at a time from the higher surface while the
  two stand two or more apart), `jar` (her amphora, one measure), `hero` (a measure from a into b drives one from c into
  s); the cascade's `flow` (a spring, each basin running on into another, by a gate into one of two, or into the sea;
  the stream's basins full, the rest empty); `wheels` (a mill's bar at the rim's height turning a quarter after each
  swipe while its basin is full, carrying her); `siphon` (a basin at its brim empties at once into the one below, the
  overflow to the sea, in chains)), and six small towers stacked as the cistern's, each laid by hand and proven one way
  (`TOWERS`): the cascade 21 swipes (each floor's lever, then at the top the stream sent out of the tower dries every
  floor below), the mill 14 (ride the turning bar across), the cup of Pythagoras 15 (fill floor 1 and it empties under
  her; fill floor 2 and it empties into floor 1, which empties in turn), communicating vessels 8 (the full basin and the
  empty one meet at half, level with the pillar), the jar 9 (two trips: down again for the second measure), Hero's
  fountain 12 (floor 2 sinks as the summit rises). They are demos of each way, not yet a great structure; the chosen one
  is to be made one. Playable, isometric, six tabs, at https://claude.ai/artifact/AFAGsNPqzp8xywjNDG4z5U
  (`design/level7/waters/play.html`: the stream running by the clock, the levers leaning the way they send it, the
  mill's bar turning, the siphons' bronze tubes, her amphora, Hero's pipe up the tower's face; its rules checked against
  the solver on 9,000 move strings, each solution played to the gate); `boards.jpg` a still of each.
  **Then (2/12) "more"**: seven more put to him, each water going from floor to floor: the shaft lift (a well through
  the tower's core with a floating platform; the water in the shaft decides at which floor it stands, the floors' spouts
  fill it and its sluices drain it; she rides it up and down; recommended), screws on every floor (she turns an
  Archimedes screw to lift a measure one floor up; the spouts let it fall), the well bucket (a bucket on a rope down
  through holes in every floor, wound from a winch on any floor, carrying a measure between any two), the water clock
  (a valve left open keeps pouring a measure at each of her moves until shut or empty: the levels change as she walks),
  the dam (each floor's water held behind a wall she can break once: everything below floods at once, for good; the
  order is the puzzle), the water as a key (Hero's temple doors: a basin filled weighs down a counterweight that opens
  a door or raises a bridge on another floor; drained, it shuts), the float and the hand (Ctesibius' clock: the
  summit's float turns a dial whose hand is the bridge to the gate: the water's level sets the angle).
- **Ten puzzles from five agents (4/12)** (the owner: "put 5 agents on it and think of many clever puzzles that would
  make the game interesting; I'm very open to proposals and styles of gameplay"): five agents, one angle each (puzzle
  design, myth, ancient physics, other styles, the structure), one brief of what exists and was set aside; 43 ideas,
  the top 2 of each proven by a solver and made playable, isometric, each page checked against its solver
  (`eidolon-demo/design/puzzles/`, README). On one page, painted and playable:
  https://claude.ai/artifact/Edz6y5yYNZstxwxFV9D51h. The ten: the Singing Bronze (a struck gong swings every bronze
  bridge of its joined land, the one under her held by her weight), Leander's Lamp (lamp light stills the sea and holds
  her; she casts a shadow, so she walks on light only toward its lamp), the Quarry of Ione (each lettered stone has two
  homes; a hole calls its stone, never the one under her), Leucothea's Veil (ashore, the veil drifts back opposite her
  last stroke; arches pass the veil, not her), Sunwise (a brazier passed on her right lights, on her left dies; fires
  hold their stones up), the Veils (one stroke, slabs sink behind; passing a statue lifts or lays a veil), the Wake
  (she glides on glass sea; the water she breaks stops her), the House at Four Ages (a ring swings its gate in its age
  and every age above), the Chisel (strike a stack two higher, its top block falls), the Grey Sisters' Eye (take the
  eye as it is passed). Proposed first: the Bronze, the Lamp, the Quarry.
- **Ten whole towers (4-5/12)** (the owner: "I'd like them as whole towers and great structures, the floors played in
  combination", then "can you find more complex, more compound, smarter ones? on your own, five, and gather them with the
  previous five in one artifact"): one page, painted and playable, https://claude.ai/artifact/JvMHN3mhGjbyKSwxNitq2C
  (`eidolon-demo/design/puzzles/towers10/`, built by `page/tbuild2.py` from `page/tcards.json` and `page/mcards.json`).
  The first five, one mechanism each over a tower, built by the five agents (`design/puzzles/<angle>/tower/`, each with
  its solver, check and README): the Bronze Voices (41 swipes, one way; 3 of its 4 links needed, the 3-4 one can be
  bypassed), the Hill of Ione (40), Hero's Tower (38), Leucothea's sanctuary (47), the Mourners' road (49). The five of
  cunning (Metis), laid by hand without agents on one engine (`tools/go/metis_trial.py`; pages, paintings, README in
  `design/puzzles/metis/`), each binding the game's own mechanisms (level 6's statues behind her back, level 3's light
  and mirrors, the Gorgon's gaze that turns statues to stone, wells, shafts carrying lines between floors, plates holding
  bridges on other floors): the Lighthouse (37: the one beam up the tower; the plug drowned from the floor below), the
  Gorgon (46: the shield-stone on the plate; the gaze sent up; turned back on its own head), the Well (42: statues as
  weights sent down wells), Perseus' shield (35, proposed: a mirror between light and gaze sends one down and one up;
  light, stone and shadow each needed), the One who Falls (34: one statue on three floors, the gate at the foot). Each
  one plan, a random player 0 in 400, every page checked against its solver on 6,000 move strings.
- **Four families of smart (5/12)** (the owner: "completely other ideas, the size of the change doesn't matter, I want
  the smartest puzzle game"): one game for each way the best puzzle games are clever, each on our story, playable,
  isometric, its boards proven one way and its page checked against its solver; one page, painted:
  https://claude.ai/artifact/H7QpRfuULwmCiEkEvYpc8K (`eidolon-demo/design/smart/`, `page/sbuild.py` from
  `page/cards.json`). **Faces** (rules you change, the recommendation; by me, `tools/go/faces_trial.py`, `smart/faces/`):
  a swipe into a statue swaps faces; Ione's face passes the gate and draws the Faithful, the Faithful's walks its wearer
  toward it, the Gorgon's turns whatever has a face to stone along its look; the rules act on her too, and taking a face
  she looks at whoever takes hers; 5 boards (5, 13, 9, 13, 11). Random search gave dances between two statues: design by
  hand. **The thread** (one line laid as you go; agent): Ariadne's thread is her wall, the Minotaur's fence and the
  plates' weight at once, and winding it back takes all three; 6 boards (8 to 22). **The mirror in the mirror** (worlds
  inside worlds; agent): every world in a bronze hand mirror, the island too (Ν), carried and set anywhere, even inside
  itself; the threshold leads to where its mirror stands now; 5 boards (5 to 21). **The oracle of the statues**
  (deduction; agent): name each statue (who, when) in a book from pose, gaze, shadow and base age, locked in threes;
  3 boards; a layer, not a core. Put to the owner: Faces as the core, the thread as the Glass Labyrinth's chapter, the
  mirror for the goddess's mirror, the oracle as the book of the thousand statues between levels.
- **The four as whole towers (5/12)** (the owner: "Ρε θελω μεγαλες ολόκληρες κατασκευες με οροφους που συνδυάζονται
  μεταξυ τους"): each family as one tower of 4-5 floors, a puzzle a floor, floors linked (plates holding bridges on
  other floors, lines through shafts, faces or mirrors carried on the stairs, going back down), each one plan with
  every link needed (cut it: no way), checked against its solver on 6,000+ strings; one page, painted:
  https://claude.ai/artifact/6cZG25tajV4J6NvhiwtPJz (`design/smart/page/tbuild.py`, `cards_t.json`; each in
  `design/smart/<family>/tower/`, brief `TOWER_BRIEF.md` in the scratchpad's way). **Recommended: the thread's** (46,
  one way: one thread through every floor, three plates holding bridges on other floors, the Minotaur penned on a bridge
  by the thread and drowned as she winds it back). Faces (mine, `tools/go/faces_tower.py`, `smart/faces/tower/`): 44;
  a Gorgon on floor 3 looks down a shaft onto floor 2's plate row; she takes Ione's face on floor 3, goes back down to
  wake the Faithful and draws it into the gaze onto the plate, whose stone holds the summit's bridge; the gaze falls
  from the start, else the solver found a 90-swipe plan (disarm the Faithful asleep on the plate). Mirror 39 (the tower
  inside its own mirror, its sea-door opening where that mirror stands, boxes α β set on ledges, wells back down).
  Oracle 49 walk + 12 names (five ages, looks across floors, stairs opening as floors lock, the empty plinth on top).
- **Five more put to him in words only (5/12)** (the owner: "without making an artifact, so as not to spend tokens,
  can you think of clever big puzzles in big buildings? just think"): the colossus (a giant statue whose limbs are the
  floors; a swipe into a joint's bronze pin turns that limb a quarter with all beyond it and whoever stands on it, a
  parent carrying its children, so the order of joints matters; the gate is the face: make it kneel; recommended), the
  casting (lost wax: wax set in molds floor by floor, bronze poured from the summit's crucible runs down, melts the wax,
  takes its shape and cools into a lasting stair or bridge), the tower that remembers (each slab she treads raises the
  one above it, a slab holds her once: her walk on one floor is the next floor's way), the hourglass (the whole tower
  turned over; what is loose falls to the new bottom, the floors change order), the theatre (periaktoi, three-faced
  prisms of stair, bridge and wall, each turn changing all three sides; the mechane crane lifting what stands on the
  stage to the top tier).
- **The scope question (15/12)** (the owner: "should we change the game's scope completely? how could we make it more
  interesting?"). My answer, in words: keep the scope, change the core. The game has no verb of its own: each level a
  new mechanism, none returning or deepening, so since 24/11 every new idea starts from nothing and reads as arbitrary;
  and each level a unique painted scene does not scale. Proposed: one system, the gaze (what she sees holds still, a
  gaze turns to stone or sends back, mirrors turn it, veils hide, faces change who is who), pieces already in levels 3,
  5, 6 and the faces; chapters as great structures of 6-8 puzzles each on it; about 5 chapters, 35 puzzles, 3-4 hours,
  premium mobile; puzzles from a kit, painting per chapter; first a vertical slice of one chapter played by 5 people who
  do not know it. Bolder alternative: the tries (each failure carved into a statue that walks her way again).
  He: "but is it clever and original?" Answered honestly: the gaze's rules are known (Boos that move when unseen, the
  Weeping Angels and SCP-173, light and mirrors everywhere); the tries are The Company of Myself (2009) and Chronotron;
  "from statue to statue" is The Swapper (2013); the faces the nearest to original (kin to Baba Is You's "X is you",
  but roles carried as faces); none is proven clever, which only 30 puzzles show. From now on every idea is checked
  against known games before it reaches him, its nearest named; the test of a core: a rule no known game has, born of
  the story, deep enough for 30 puzzles. Offered: ten boards of the faces alone, growing harder, as the test of depth.
  Then "can you think of unique puzzles and gameplay that are ours?": three rules drawn from the script's truths, each
  searched for on the web first (none found as such): **the mirror that keeps** (Aphrodite's mirror "keeps what it looks
  at": an empty mirror keeps the first thing in its look at the end of a move, statue, cube or her; it holds one; turned,
  it gives it back at the first place in its new look; kept, her swipes turn the mirror she is in; two facing mirrors
  pass a thing between them; the finale frees Theron by turning the great mirror away; nearest Viewfinder; recommended as
  the core), **the face life carves** (marks that never leave, a fall a scar, the sea salt; Theron's statues let a smooth
  face pass, a marked one is a stranger; each gate opens for one face, its marks exactly; the order of living is the
  puzzle; recommended as the game's spine, the ending "Πρόσωπο"), **the sea without a wave** (still sea is glass, each step
  a ripple growing a place a turn for three turns, liquid where it runs; nearest Ripple, Calm Waters; one chapter).
  Dropped after the search: turning to stone when seen (itch.io's "Stoned", clickmazes' "Turn to stone").
- **The mirror that keeps, playable (16/12)** (the owner: "yes, make it", to eight boards of it growing harder as the
  test of its depth): `tools/go/keep_trial.py` (the rules exactly; nothing is pushed, the mirrors move things): a swipe
  into a mirror turns it to look the way she pushed it, so she is never in its new look and a mirror on a rock is turned
  only from inside; its look runs over slabs and sea to the first column, mirror, statue or her; an empty mirror keeps
  whatever comes into its look (she walks in, it is turned onto a statue, a thing is set down in it, or what stood
  behind is uncovered; what was already first in its look when the move began does not come in, so it never takes back
  what it has just set down); a full mirror, turned, sets what it keeps down on the farthest free slab before what stops
  its look, or gives it to the empty mirror its look stops at; kept, her swipe turns her mirror and sets her down so;
  the nearer of two mirrors keeps a thing; plates and bridges as the sixth level's. Eight boards, each one way, on one
  page, isometric, at https://claude.ai/artifact/J9ztota4FG959oXEKJtFdN (`design/keep/`: `play.html` built by
  `build.py` from `page_tpl.html`, its rules checked against the solver on 6,500 move strings by `mkcheck.py` and
  `check.js`, every way played to its win card on the page; `boards.jpg`; README): the look 5, the statue 12, fill it 13,
  mirror to mirror 8, what you leave behind 9 (uncovered, the statue in the way is kept), as far as it sees 14 (a statue
  set as the stop of her flight), the guard 17 (turn the rock guard away from inside, then a statue onto the plate under
  its old look), the gate that watches 27 (a rock mirror beside the gate keeps whatever lands on it, her too: fill it
  with the statue first, by every lesson before it; found by annealing, `anneal_k.py` and `prune.py` in the scratchpad's
  way, rewarding the kinds of mechanism on the one way, then pruned; a random player wins boards 1 to 7 13 to 173 times
  in 400, board 8 none). Boards 1 to 7 laid by hand; a ninth, "from inside" (`aim`, 10), kept in the solver only.
- **A third-person eye, an experiment (16/12)** (the owner: "can we try a 3rd person view in one of the levels, as an
  experiment?"): `_ivt3_cam` in `ch1.gd`, `IV_TPS=1` on a desktop, `#tps` after the page's address (not yet in a web
  build): a perspective eye 4.6 m behind her and 2.7 m over her, looking 2.2 m ahead of her, its height of view 50
  degrees, coming round behind her as she turns (0.35 s); the painting and the sea's far rim moved to its horizon
  (`bg_off`, `hz_v`); the painting stays on the screen as she turns. Swipes go by the screen already
  (`_ivg_dir_nbr`), so up is ahead of her. First frames of level 1 shown: the sea's own plane ends in a hard line well
  short of the horizon (it was made for the corner eye), to mend if he wants it; `IV_TPS_CAM="back,up,ahead,fov"`.
- **"Out of the box: what kind of game, keeping only Ione" (16/12)**, put to him in words: the return (a statue in a
  foreign museum today, moving only unseen, night after night home to the Aegean; stealth; recommended), your face (a
  companion on the phone whose smooth face your own life carves day by day: walks, the sea shown to her; kept on the
  device; recommended), the vase (2D on the surface of turning amphorae, the painted myths the levels), the boat (the
  Aegean as a roguelite, statues' pieces dredged up), the workshop (cozy: islanders bring what is left of the ones they
  lost, she carves them with the finger).
  He: "hmm, others". Six more, in words: the puzzle-box (she is the box: her spiral bands are dials, panels slide in
  the marble, each chapter another object, an amphora, the Antikythera; nearest The Room; recommended), the sun (you
  are the light, she moves only where it falls; indirect control), the day that returns (the day without a wave in a
  loop, the islanders' hours learnt; nearest Outer Wilds, 12 Minutes), the restoration (clean salt off statues, join
  fragments, find her face; nearest PowerWash Simulator, Unpacking), her body as the deck (roguelike cards, each card a
  part of her, chipped as she loses; nearest Slay the Spire, Inscryption), the real places (location and AR at real
  Greek sites; nearest Pokémon GO; tourism partners).
  He: "others". Six more: the chisel to the beat (rhythm: each tap a chisel's stroke on the music's beat, she carved
  as the piece goes; nearest Thumper, Rhythm Doctor), the glide (she slides over the sea stilling under her at dawn, a
  calm endless run; nearest Alto's Odyssey), the toy island (tap to raise an island and its temple, she lives in it, no
  goal; nearest Townscaper), talk to her (an AI conversation: she remembers in pieces what you ask; nearest Facade,
  Character.AI; costs per player), a thousand faces (a narrative incremental: carve, faster, by machines, a thousand,
  none is her; nearest Universal Paperclips, A Dark Room), the statues of others (each player's Ione, left, stands in
  the others' worlds as a statue with a pose; nearest Journey, Sky).
  He: "no" (to these and to the question of the feeling). Then ways that break the frame of a game: lend her your face
  (the front camera reads your face on the device and she learns her face from yours; nearest Before Your Eyes), she
  writes to you (a story in messages in real time from the bottom of the sea; nearest Lifeline), at the foot of your
  screen (a desktop strip she lives in while you work; nearest Rusty's Retirement, Bongo Cat), the figurine (a small
  statue of her with a chip that opens the game; nearest Amiibo, Skylanders), in the dark (sound only; nearest A Blind
  Legend), the statue in your room (AR: she moves only when the phone does not see her; nearest The Lonely Assassins).
  He: "I want something in adventure". Five adventures put to him: the sea and the seabed (an archipelago without
  markers, by boat and on foot; marble needs no breath, so she sinks and walks the seabed, a second world under the
  first; nearest Sable, Wind Waker, Abzu; recommended), the carved body (she begins an uncut block and each region
  carves her a part that is an ability: hands, feet, eyes, mouth; nearest Hollow Knight, Ori, Rime), the wordless
  journey (side on, painted, each chapter a stage of grief; nearest Gris, Inside, Journey), the isometric island (a
  small statue on a great island, the story's pieces as a manual of fragments found, the GO levels its rooms; nearest
  Tunic, Death's Door; quickest from what is built), the day that returns (one archipelago, the day without a wave in a
  loop, knowledge the only progress; nearest Outer Wilds).
  He: "no". Menus of short ideas had not worked (he said yes only to one concrete thing, the mirror that keeps), so one
  adventure was put to him in depth instead: **Ione stays, the world passes** (one cove of an Aegean island, Ione a
  votive statue in its sanctuary, eight eras from 520 BC to today, one night each in which she can move while none
  sees her; what she leaves stays through the ages (a seed becomes the olive tree she climbs centuries later, the
  mirror hidden in a wall the monks find, her name carved on a stone the divers read), so the puzzles run across
  time; the sanctuary becomes a Roman villa, a chapel with her built into its wall, a pirates' cove, a wreck, the
  sponge divers' find, a museum; nearest Day of the Tentacle (puzzles across time), the graphic novel and film Here
  (one place across ages), The Forgotten City; one place in many eras costs less than many places).
  He: "don't you have something better?" A world of artworks to walk into was thought of and dropped after the search
  (Nubla, The Forever Labyrinth, The Master's Pupil, Four Last Things exist). Put to him instead, with one painting
  (`eidolon-demo/design/frozen/concept.jpg`, its prompt beside it): **the only one who moves** (a Greek harbour town
  turned to stone in one instant mid-festival; only Ione, stone already, can move; she climbs the frozen motion (a wave
  frozen mid-crash a stair, arrows and doves footholds), reads the moment (a touch on a stone person shows its last
  seconds) and follows the gazes (everyone looked one way at the instant); at the end, undoing it makes her a statue
  again; nearest the Devpost concept Stillwater (a town frozen at a tsunami's instant), The Forgotten City's gold
  statues, Return of the Obra Dinn's last moments).
  He: "no" to it too. Then asked four questions, **his answers (16/12): like Journey / ABZU; the player mostly solves
  puzzles; the eye isometric; on the phone.** Put to him from them: one continuous pilgrimage instead of separate
  levels (the goal seen far off from the first screen, a light on a summit in the sea; chapters as Journey's, dawn on the
  sea, the islands at noon, dusk at the mountain's foot, the seabed (ABZU: marble needs no breath, she sinks and walks
  it among shoals and drowned temples), night and storm, the climb, the light); no words at all (the story in pictures,
  music and light); one mechanism deepening through the whole journey (the mirror that keeps) in place of a new one a
  level; no fail screens, the eye going on from place to place; kept: the engine, the isometric eye, the sea, the
  marble, the music, Ione.
  He: "I did not understand the mechanism": shown as six frames of the page with captions (`design/keep/mechanism.jpg`,
  shot by `design/keep/story.js`): the look is the band of light; walk into it and it keeps you; swipe and it sets you
  down as far as it sees; the same with a statue, set on the plate that raises the bridge.
  He: "I did not like it"; asked what most, **he chose: not moving, not beautiful, not fun** (rules to learn was not
  among them); asked whose puzzles ours should recall (The Gardens Between, Old Man's Journey, Gorogoa, Lara Croft GO),
  "not sure". So puzzles are to be judged as moments that move, not as boards: four moments painted in the game's own
  view and style (`eidolon-demo/design/moments/`, `sheet.jpg`, each with its prompt), each the act a puzzle would be
  built on, for him to choose by feeling: 1 the drowned statues rise (she touches the water, veiled statues rise
  streaming and kneel into a bridge, others still under), 2 life comes back where she passes (a grey petrified island,
  colour, grass, flowers and running water following her steps; nearest Flower, Gris), 3 the sea turns to glass (it
  stills under her feet and melts back behind her, shoals and a turtle under it; ABZU), 4 the stone birds wake (they
  crack into feathers and a flock carries a fallen beam across as her bridge).
  **Then the owner's direction (16/12): "how can we make it all one continuous great adventure? like an old classic
  adventure? no levels, puzzles you solve with items etc."** Put to him how: one continuous world (areas joined, the
  way back always open, a hub that opens as things are found; the current levels become its places and their machines
  its devices); puzzles with items (carry, use on the world, combine, give to someone); characters without words
  (statues that answer with pictures in a bubble, as Machinarium does); tap where to walk and on what to touch, the
  things carried in a strip at the foot of the screen, dragged onto the world; the old script's items fit (the lamp,
  the shard, the plaster, the amphora, the cymbal, the chisel, the hand mirror). Nearest: Machinarium, Botanicula,
  Broken Age (classic item adventures), with Journey's feeling. Next steps offered: the first chapter's map and its
  puzzle dependency chart, a painted screen with the things carried, then a playable slice of 20-30 minutes.
  **Then (16/12) "don't stick to the old style and what we did before; impressive scenes like Machinarium, not
  necessarily isometric, make some images"**: six adventure screens, landscape 16:9, seen from the side as a stage,
  hand-drawn in pencil and ink, painted in gouache and watercolour on grainy paper, rich in detail and small stories,
  Ione small in each (her front view given as reference): 1 the harbour (a colossal marble hand as the pier, a crane
  without its crank), 2 the sculptor's workshop as a cut-away of three floors, 3 the seabed (sunken temple, wreck,
  bronze gear), 4 the tower of machines (water clocks, singing birds, gears), 5 the fallen giant with a village on
  it, 6 the oracle's sea cave at night: `eidolon-demo/design/adventure/` (each with its prompt, the shared
  `style_prompt.txt`, `sheet.jpg`; now in `adventure/cartoon/`). The style is described, never named after a game.
  **He: "bro, not cartoon, in the style we already had"**: the same six painted again in the game's own look (its
  concepts given as style references: `level2/concept.jpg`, `level4/concept.jpg`, `level6/back/concept/c5.jpg`, and
  her front view first; "paint it in exactly that look, do not copy their layouts"): soft painted forms, marble with
  chamfered edges, faceted rock, pastel haze, mist, still water mirroring; no ink outlines, no cute animals; but wide
  side-on three-quarter screens, not isometric: `eidolon-demo/design/adventure/` (each with its prompt, `sheet.jpg`).
  He asked whether I like it as an idea (18/12): yes, with reasons (it answers his "not moving, not beautiful";
  items need no rules learnt; the story becomes places and things) and risks (puzzles that are fair, not moon logic;
  many screens to paint and keep consistent; most of the GO code does not carry over). Proposed 2.5D: painted screens
  with her rigged 3D model walking in them, and first a small chapter (harbour, workshop, cave) as a test.
  Asked for games of the kind ("how exactly is Journey?"), then for one he could not name: **it was Tunic** (18/12).
  Put to him: Tunic is the nearest to what we have (an isometric 3D eye, a small figure in a large joined world, ways
  hidden behind walls, a manual of found pages in an unknown script whose pictures teach and hide secrets); ours
  without fighting: our levels as places of one island, puzzles and items, and Theron's notebook as the manual.
  Then "in Journey's style, what could we do?" (18/12), put to him in words: one pilgrimage to a light seen from the
  first screen (the mirror on the summit that keeps Theron); her terracotta bands as Journey's scarf (longer with what
  she finds, a short glide over the water; the Guardian's gaze tears them); one call (a tap, a note) that wakes stone
  (statues rise into a bridge, stone birds, colour returning); chapters as feelings (waking at dawn, gliding on the
  glass sea, Theron's quarry and reliefs, the seabed, the storm and the climb, the light); the story in his reliefs,
  no words; another of the thousand statues as a companion (another player, or traces of others, cheaper); light
  puzzles as Omno or ABZU, more than Journey's. Risks: Journey lives by feel (movement, camera, music), a real-time
  companion costs servers, RIME is near.
  He: "go, paint": four chapters in the game's look (the same style references as the adventure screens), wide
  cinematic third-person views, she small, the peak with its light always far off: 1 the waking (she kneels among
  hundreds of veiled statues in the shallow sea at dawn), 2 the glass sea (gliding, her bands streaming), 3 the seabed
  (a shoal circling her, the glass Guardian's red eyes in the gloom), 4 the climb (a storm, the stair up the peak to
  the shrine of the mirror; first take gave her a bare head with a bun, edited to her wrapped head):
  `eidolon-demo/design/journey/` (prompts, `sheet.jpg`).
  He: "but tell me, what interest will it have?" (18/12). Answered honestly: Journey alone has feeling, not challenge,
  too little for a player who mostly solves puzzles; the interest is a mystery, a wonder every few minutes, movement
  that feels good and above all one puzzle mechanic that deepens. Proposed: **the pose is the power** (her call wakes a
  statue for a while and it does what its pose shows: the kneeling one a step, the one with the amphora pours, the
  one with the mirror turns the light, the one with open arms catches and holds, the veiled one hides her from the
  Guardian; each pose a memory of Ione that Theron carved, seen for a moment as it wakes, so the story is told by the
  puzzles). Searched: no game found with exactly this; nearest Lemmings and Pikmin (an ability per creature), The
  Sojourn (statues swapped), small itch.io games with statues giving abilities. Offered: a playable preview, 6-8 puzzles.
  **He (18/12): "the feeling doesn't bother me, but it should have a little challenge too."** Put to him: the feeling
  as the frame, the puzzles as the substance, medium in difficulty, never blocking: each place 3-5 puzzles that grow
  (the first teaches, the last combines); danger without a game-over screen (seen by the Guardian, a few steps back);
  harder optional secrets for who wants more (as Tunic's); help without words when stuck long (Theron's sketch on a
  wall). An example of order mattering: the kneeling one must kneel into the gap first, out of the amphora's line, or
  its water is spilt on it. Asked whether to make the playable preview.
  **The owner's direction (18/12): "I want it as the Journey kind; forget the puzzle game for now."** Put to him:
  a 2-3 hour journey to the light on the peak, no words, no game over; on the phone, drag to walk, glide on the still
  water, tap to call (a note that wakes stone), hold to float a little on her bands, terracotta shards that lengthen
  them, Theron's reliefs for the story; the six chapters as before; obstacles light (statues woken into a bridge, the
  way found, hiding from the Guardian), not puzzles. Kept: Godot, her rigged model, the sea, the marble, the music,
  the third-person eye tried on 16/12. New: free movement instead of swipes, large open places, the eye behind her.
  First step offered: a five-minute prototype of the first chapter (the waking) in the browser and on the phone.
  **He: "bro, only the feeling and the camera, not the same gameplay: something completely new"** (18/12). Three put
  to him, each searched first: **the road of light** (recommended; marble sinks, the sea holds her only where light
  lies on it: the sun's glitter road, always from the sun toward the eye, the moon's fainter one at night, roads thrown
  by bronze mirrors, lighthouses and lamps; a cloud over the sun and she sinks gently to the seabed until the light
  returns, never a game over; at dawn the road runs straight to the mirror on the peak; nothing found as such, nearest
  Puddle Moon and jam games with reflections as platforms), **her pieces** (she gives parts of herself that stay in
  the world as tools, a hand holding a chain, an eye keeping a light; others' gifts seen in your world; nearest Pulled
  a Part, Limbpunk, Unravel), **the chisel** (each strike carves a stair, a bridge, a hold, and is a note of the music;
  nearest sandbox carving: Hedra, Stonescape). Dropped after the search: stillness making centuries pass (400 Years, a
  stone statue that waits seasons; Arise: A Simple Story, time in a third-person journey).
  He: "make images": six in the game's look, the eye low behind her (`eidolon-demo/design/newplay/`, prompts,
  `sheet.jpg`): the road of light at dawn (a faceted road of light-glass on the sun's glitter path), by the moon (a
  silver road, statues with lamps in the water), sinking (half under the water: a cloud over the sun, the road broken
  above, she down among drowned columns), the bronze mirror throwing a road sideways to an island; her pieces (her
  hand on the chain holding a gate open, a foot on a scale, an eye on a pedestal); the chisel (a stair carved up a
  white cliff, a fallen column carved into a bridge).
  He: "is it boring?" (18/12). Answered honestly: as pictures no, as play it can be: a road that only leads to the
  sun is holding forward, a cloud and the seabed are waiting; her pieces read as a scene more than a play, the chisel
  at marked places as a button. It lives only if the light moves and she moves with it: clouds' sunlit patches
  racing over the sea (run and leap from patch to patch), a lighthouse's sweeping beam (run with it), lightning in
  the storm (glass for a moment, leap flash to flash), glowing creatures carrying their light under the sea, her own
  lamp; a new kind of light every 10-15 minutes, 2-3 hours in all. Offered: a five-minute playable test of the road
  with moving light, since boredom shows only in play.
  He: "another" (19/12). Put to him, with four paintings: **the thousand bodies** ("he carved a thousand statues,
  but none was her": her soul is the ribbon of terracotta bands, and it passes from statue to statue, wrapping the one
  it enters as her design is wrapped; each of Theron's attempts moves its own way: the winged Victory glides, the
  colossus wades through the sea and lays columns as bridges, the archaic wooden xoanon floats as a boat with a band
  for a sail, the kneeling one slides, the small figurine is carried by the wind; out of a body the ribbon fades, so
  she must reach the next; at the end the body that is hers). Not boring: a new way to move every few minutes.
  Searched: nearest Super Mario Odyssey's capture and Transient (itch.io, top-down, a spirit swapping statue bodies);
  a Journey-like third-person journey of it not found. The bodies by the image model: `eidolon-demo/design/bodies/`.
  Before it, dropped after the search: stillness making centuries pass, the blind statue led by sound (Beyond Eyes),
  heavy and light bound by a rope (Pode, Brothers, Unravel Two).
  He: "have you more such ideas? an idea with one statue only?" (19/12). Three put to him with four paintings
  (`eidolon-demo/design/onestatue/`, prompts, `sheet.jpg`): **warm she lives, cold she is stone** (recommended; as
  Pygmalion's statue warmed to life: in sunlight she is alive, light and quick, leaps, swims, climbs; in shade or cold
  she turns to heavy stone, sinks, cannot be moved by a storm wave, holds a door, breaks glass; clouds' shadows race
  over the sea, so it is a race with the light and a use of both states; searched: not found, nearest Chiaroscuro
  (a jam platformer with statues and shadow), a jam game whose monsters turn to stone by day, Hello Sunshine (UV
  survival)), **stone and feather** (heavy at will she dives and sinks fast, light she shoots out of the sea and
  glides, the swell her slope; nearest Tiny Wings, Ballance), **she grows** (a figurine at the start, a colossus at
  the end, the same world another place at each size; nearest Shrinko, SizeShift, size at will).
  He: "something else?" (19/12). Three more, one statue, with four paintings (`design/onestatue/4a`-`6`, `sheet2.jpg`):
  **the sea parts round her** (the sea that took Ione gives way before her statue: wherever she walks it opens in a
  wide circle and she walks the dry sea floor between walls of water, fish in them as in glass, things the sea hid
  lying open; what floated settles on the floor inside the circle and the returning sea lifts it again, so she moves
  boats and wrecks by walking under them; searched: not found as a mechanic), **the ruins remember** (her touch makes
  a ruin remember its whole form in pale light for a few seconds, and she crosses on the memory before it fades;
  people of the past seen in it, Theron among them; not found as such, nearest a torch puzzle with paths shown
  briefly), **she shatters and re-forms** (into a flock of marble shards through a crack, whole again beyond; nearest
  small prototypes: Fracture, a glass person whose shards become platforms, From Fossil to Fame). Dropped after the
  search: walking on her own long shadow (Overshadowed, SCHiM, Shadow Shift).
  He: "bro no, I want something else". Asked what spoils the one-statue ideas, **he answered (19/12): "small
  tricks" (one movement gimmick, not a big idea for a whole game) and "not fun"; and none of them drew him even a
  little.** So a whole-game idea with a fun loop was put to him, with five paintings (`eidolon-demo/design/thousand/`,
  prompts, `sheet.jpg`): **the Thousand** (the script's "he carved a thousand statues": they lie asleep across the
  Aegean; she wakes them one by one with a touch and they follow her, a procession growing from one to a thousand; she
  spends them: they kneel in the deep water as a bridge of bodies, climb one onto another, haul a gate's ropes, weigh a
  raft; each obstacle needs a number, and those left as a bridge stay there for good, so spend now or keep for later is
  the decision, the road behind her paved with them; a storm scatters the line, the Guardian's gaze puts back to sleep
  what it sees; never a game over, she loses statues, not the game; at the summit the thousand stand together and make
  her face, "none alone was her; together they are"). Searched: no procession of statues growing to a thousand found;
  nearest Herdling (2025, Okomotive: a wordless Journey-like crossing leading a herd, but the herd is protected, not
  spent), Pikmin (a crowd with tasks), Lemmings and Follow Me (Ludum Dare 43: followers sacrificed as platforms),
  Crowd City (the growing crowd). The model painted the finale first as a carved face ringed by statues; asked that the
  face exist only in how they stand, it drew it in dots of statues (`5_face`). In 4 she came with hair and a bun: edited
  to her wrapped head (`4_together_fix_prompt.txt`).
  **He (20/12): "I want something close to the script we have"**, then, seeing where it went: "nice, and as an
  enchanting adventure like Journey?". Put to him: **the reflection**, the script's own core made the whole game
  (`EIDOLON_SCRIPT.md`: you are Theron's image of Ione inside the glass; the real Ione, faceless, stands in the real
  world, and every still water and mirror shows that world and her, half a second late, looking elsewhere; only still
  water and cracked glass let things through; the Guardian feels every crossing). As Journey: one wordless pilgrimage to
  the light on the summit, and the companion who walks beside you exists only in the reflection; what the reflection
  holds is real (a bridge only in the water is walked on the open water along its line); she passes things up through
  still water (the lamp), you hide from the Guardian moving in the glass, you sink and walk the seabed (the surface a
  mirror from below, she on its underside); the script's runes deepen the one rule (Stillness, Hands, Weight, Hours,
  Face, Threshold); the end palm to palm at the Last Mirror, her face beginning from within. Painted twice in the game's
  look (`eidolon-demo/design/reflection/`): `journey/` five wide frames, the eye low behind her (the mirror sea at dawn,
  the bridge that is only in the reflection, the storm of mirrors and the Guardian, the seabed, the summit), and five in
  the game's high view, 9:16 (the waking at the pool, the lamp pushed up through the basin, the two sides of the great
  mirror, hiding from the Guardian, the last mirror); prompts beside them, `sheet.jpg` each. The model keeps putting her
  above the water: edits told to remove her and the bridge from above the surface and keep them only in the reflection
  (`*_fix.txt`); in the high view's first take two heroines, one painted out. Searched: a reflection that is another
  person and helps you, not found as such (A MIRROR PUZZLE, 2024, a water elf and a mirror elf; Dark Inside and
  Reflection, a reflection that copies you); nearest in kind Journey (the pilgrimage, the companion), Ico and Brothers
  (the bond), The Medium (two worlds at once), A Link Between Worlds.
  **The prototype of it, being built (20/12)** (the owner: "yes, make the prototype"; "an enchanting Journey, with beautiful
  music, with things that play a lot with the reflection"): its own Godot project, `eidolon-reflection/` (the game's
  hero model, music, fonts and statues linked from `eidolon-demo/`, not copied). Free movement (a thumb dragged anywhere is
  a ring that walks her; WASD on a desktop), the eye low behind her, the Theme as she wakes, the still sea's piece after,
  the Lament from the gate. The sea is a mirror of the other world: a second eye under the water (`rcam` in a SubViewport,
  the main eye turned over about y = 0, its picture read by the sea at the screen's x turned over) draws layer 2 (the
  other world: Ione, the bridge and its piers, the colonnade whole where above the water only stumps stand, the plate, the
  motes) and not her (layer 3), so in every still water Ione walks where she is, half a second behind (`LAG`); nothing
  under the water is drawn for it (the shaders drop what lies below y = 0 when the eye is below it). Beats: she kneels at
  the edge, Ione kneels in the water under her; she rises (Ione half a second after); the shallows; at the strait the wind
  ruffles the deep water until she stands still, then the bridge shows in the reflection and Ione walks out on it and
  waits for her; she walks on the open water along its line, rings of light under her steps; at the far landing a plate
  lies only in the water: when her image stands on it the veil in the gate lifts; through it, down to an islet in a
  lagoon, she kneels and Ione kneels facing her in the water; white, EIDOLON. The world built by the levels' builder from
  `tools/world_plan.py` (`real_plan`, `other_plan`, `greek_plan`, `walk.json`; `tools/sea_mask.py`; `tools/decimate.py`
  thins a glb for the phone). Run: `godot --path eidolon-reflection`; stills `-- auto` with `SHOTS`, `SHOT_DIR`,
  `QUIT_AT`, `CHECKPOINT=strait|cove|gate`, `NO_MUSIC=1` (about a second a frame here: use `--fixed-fps 10` at 960x540).
  The whole way plays through under the autoplay. **Its look, not yet right**: the first stills (pale, brown boulders,
  then marble ones as blocks) the owner called "the scenery is crap and does not fade softly into the water", "I want
  bigger, more impressive structures and scenery", "it's crap, it has no magic", and then "design them first in Gemini".
  So five frames of the prototype's own eye were repainted by the image model as concepts, the layout kept, the scenery
  made grand and magical (colossal Ionic colonnades and temples with pediments, veiled colossi, their feet lost in
  luminous mist and still water, golden dawn, light shafts, motes): `eidolon-demo/design/reflection/concepts/` (each
  frame beside its concept, the prompts, `sheet.jpg`), sent to the owner; the build follows them once he says. Learnt:
  the builder's Ionic columns decimated to 30% look shattered (build `lod` columns whole, fewer of them); a fade into the
  water must end in exactly the colour the water shows there (the stone shader's `water_fade`: the sky's colour mirrored
  and the sea's own mix), or it reads as a band.
  He asked what scenery Journey has (its chapters: the desert, the broken bridge, the pink desert, the sunken city's
  golden slide, the dark underground, the tower, the snow, the summit; what makes it magic: few things but colossal and
  simple, light the protagonist, a palette of its own a chapter, the goal's light always seen, something moving), then
  **"yes, paint the chapters in Gemini" (20/12)**: seven chapters of our journey on that logic, each with its own light,
  the pillar of light always far off, Ione only in reflections (`eidolon-demo/design/reflection/chapters/`, prompts,
  `sheet.jpg` with Greek captions): 1 the waking (rose dawn, a lone slab, three veiled colossi in the mist), 2 the islands
  (golden noon, stepped marble platforms, a temple, fallen drums, turquoise shallows), 3 the avenue of columns (sunset,
  a colossal half-sunk colonnade, a glittering road of light she glides along), 4 the seabed (deep blue, a drowned
  temple, a reclining veiled statue, Ione walking upside down on the surface above, the Guardian's cold glow), 5 the
  storm of mirrors (violet night, the Guardian striding in the glass), 6 the ascent (silver cold, a stair up a temple
  mountain, the sculptor's story carved in colossal reliefs), 7 the Last Mirror (above the clouds, palm to palm). Fixed
  by edits: in 2 Ione stood above the water beside her, in 5 a second figure, in 6 hair, in 7 a white dress
  (`prompt_*_fix.txt`).
  He: "yes, but how will someone play, what will they do?" (20/12). Put to him in words: three things at every moment,
  walk, look in the water, solve with her, on one rule (the water shows the real world and Ione, and what is there
  counts); on the phone a thumb drags her, let go and stand still and the water settles to show her world, a tap on the
  water knocks on the glass and calls her, a hold on still water passes a thing through; the loop: the light far off, a
  thing stops you, the water shows the answer in her world, make the two worlds agree, the way opens; no death (the
  Guardian sends you a few steps back). A power a chapter on the one rule: 1 the waking (the plate only in the water),
  2 the islands (Hands: the lamp passed up, keys passed down, doors only in her world), 3 the avenue (glide on the road of
  light, the sinking sun moving it, light gathered lengthens her bands), 4 the seabed (Weight: she walks upside down on
  the surface's underside, a map from above), 5 the storm (hide from the Guardian walking in the mirrors; turn mirrors;
  she knocks a warning), 6 the ascent (Hours: reliefs show Theron's story; stairs that exist while she stands still),
  7 the Last Mirror (Threshold; letting go). Three to five small puzzles a chapter, secrets for who wants more, two to
  three hours. Offered next: one chapter shown as captioned frames, or chapter 3 built playable.
  He: "does it need water everywhere? can't it be just small puddles?" (20/12). Answered: no need, and likely better:
  a mostly dry world (marble city, temples, quarry, olive grove, the mountain) with still water only in small places
  (rain puddles, a fountain's basin, water in a statue's palms, an upturned shield, wet marble), each a window onto
  Ione's world, so finding her is a moment; puzzles from it (pour water from an amphora to open a window where it is
  needed, rain makes puddles and the sun dries them, move round a puddle to see another part, a small window shows only
  a piece); cheaper on a phone (the reflection drawn only while a puddle is on the screen). Risks: less of the mirror
  sea's spectacle and of Ione's company (keep two or three great still waters as climaxes, the first lake, the last
  sea); from a high eye a small puddle truly mirrors mostly sky, so it is a window rather than a true reflection, or
  the eye stays low. Nearest: The Reflection (Steam: the water's surface a portal to an inverted world), jam games with
  a reflection in a puddle (Reflexio); windows poured from an amphora not found. Offered: four frames painted, or the
  prototype's first chapter changed to puddles.
  He: "paint the frames with the puddles, but as actual gameplay" (20/12): four gameplay screenshots, 16:9, the game's
  third-person eye behind her, a thumb ring at the lower left, a dry marble city after rain (`eidolon-demo/design/
  puddles/`: `base.txt` and each moment's prompt, `full*.txt` as sent, the fix prompts, `sheet.jpg` with Greek captions):
  1 the first puddle (Ione walks in it where her own reflection should be), 2 the bridge only in the water (the bridge
  whole in a puddle at the gorge's lip, she walks on air along its line, rings of light under her feet), 3 the amphora
  (she pours water before a blank wall; the puddle shows the doorway open with Ione in it, the real wall begins to
  trace it in light; an amphora slot at the top right), 4 the lamp through the water (kneeling at a fountain, she has
  let the lamp go; it glows in Ione's world). The model put Ione above the ground in every first take: each fixed by
  an edit naming her removal and keeping her image in the water; in the fountain it put her back above the rim twice
  until told "nobody stands above; the water shows her though nobody stands above".
  **Then "make them playable in the prototype" (20/12)**: the four moments built in `eidolon-reflection/` as its main
  scene (`puddles.tscn`, `puddles.gd`; the sea version stays in `main.tscn`/`main.gd`). A dry marble city on hilltops
  over a sea of mist, built in GDScript (boxes with `shaders/ground.gdshader`: wet paving in long slabs on top, ashlar
  on what stands, the hilltops' sides fading into the mist; columns and architraves from a kit made by the levels'
  builder, `world/kit/` col, col_lod, col_broken, arch, each instanced; statues from `props/`); far off two paintings by
  the image model on arcs of 160 degrees about the eye (`world/panorama.jpg` ahead with the pillar of light,
  `panorama_back.jpg` behind with the low sun; prompts in `eidolon-demo/design/puddles/game/`). The water's eye is the
  eye turned over about the water it looks into (`mirror_h`, a global: the ground's 0.006 for the puddles, 0.42 for the
  fountain); a fifth layer, 16, is only this world (the door's stone, the bridge's light, the doorway's trace, the
  rings). Standing still by a puddle the eye comes down to look in (`_peek_pose`: from beyond an ordinary puddle,
  looking back at her across it, so Ione shows in it; low over the gorge's puddle looking along it, so the bridge's
  balustrade shows; over the wall's and the fountain's water from her side). The moments: she wakes kneeling at a
  puddle before a portico and Ione kneels in it; at the gorge's lip she stands still, Ione walks out on the bridge in
  the water, its light comes into this world (`ghost.gdshader`) and holds her, rings of light under her steps; the
  amphora on a plinth past it, a tap before the blank wall pours a puddle (`pour_fill`), in it the doorway open with
  Ione standing there, the wall traced in light (`trace.gdshader`), its stone gone into light; the lamp on an altar in
  the yard, Ione comes round the fountain to kneel on its far rim, a hold at the near rim kneels her and the lamp goes
  down through the water into Ione's hands; Ione carries it to the gate, braziers lit beyond the glass, the gate opens
  here; into its light, white, EIDOLON. Controls: drag a ring to walk, tap to pour, hold to give (E or space on a
  desktop), the thing carried in a round slot at the top right, a line of hint at the foot. `-- auto` plays it all;
  `CHECKPOINT=gorge|court|wall|yard|fountain|gate`. **The sky had covered every transparent thing** (its shader's
  `depth_draw_never` put it in the transparent pass, and centred on the eye it was drawn last, over the mists and the
  painting; in the sea version too): it writes depth now. Web build at
  https://ndimt.github.io/game/eidolon-waking/reflection/ (checked headless: no errors, she wakes and rises).
  **He: "tragic" (21/12)**; asked what most, all three: the graphics, how it plays, and the idea itself. The puddles
  and the reflection as a whole game are set aside; nothing more to be built on them unless he asks.
  **Then (21/12): "without locking into a concept, how do we make something that tells the story continuously?"**
  Answered in words: the story is made continuous by the structure, not by the mechanic: one way without cuts (each
  place opening into the next in the same eye, the goal seen from the first screen); the place is the chapter (each of
  the script's truths a place walked through in order: the workshop, the house of hidden mirrors, the boat with ΙΟΝΗ,
  the sea without a wave, the thousand statues, Milos, the mirror); one thread that changes all the way (the day, the
  Theme in variations, the Guardian first far off and at the end following broken); the act is the scene (the way past
  an obstacle is the story's moment, not text then puzzle then text); the place remembers (the past for a few seconds
  in the same place and eye, no words, so his one-line rule holds); things carried (the script's own items, given back
  at the end); always one open question (the chapters' closing questions in section 4 of the script). The step offered:
  the story's spine first (per chapter: place, truth, how without words, what changes in the thread, how it hands on),
  any gameplay laid on it after; as a strip of 8-10 painted frames. Noted: the script's stages of grief are Gris's
  structure (its chapters the stages, in colour); ours differ in that the grief is Theron's, not the heroine's.
  He: "yes" to the strip, then before seeing it: **"this doesn't say anything as a game"** (21/12). Right: the spine
  says where the story goes, not what you do. The strip (9 frames: prologue, I-VII, the end, one high three-quarter eye,
  frame 1 the anchor for look and camera) is in `eidolon-demo/design/spine/` (prompts, `frame0-8.jpg`), not sent.
  Put to him instead: what is missing is a verb (fun in itself in ten seconds, deepening, carrying the story); of all
  ideas the one with the most game in it is the Thousand (wake, gather, spend statues as bridges and weights; the
  Guardian puts to sleep what he sees; at the end they make her face); nearest Pikmin, Lemmings, Herdling; offered as
  one playable level in the existing game, in the looks he already likes, not as pictures.
  Then **"find me 10 of the top games of the genre and describe their gameplay"** (21/12), answered in words: Monument
  Valley, Lara Croft GO, The Room, Gorogoa, The Gardens Between, Journey, Inside, Tunic, The Witness, Machinarium, each
  with its one verb (turn the building, read the enemy, touch and open, fit pictures, move time, glide and call, control
  bodies, find the hidden, draw a line, use an item); asked which is nearest, **he: "I don't know, damn it"**. Put to him:
  he need not know; his own four answers (Journey's feeling, puzzles, isometric, phone) already are Monument Valley and
  Lara Croft GO, which is what EIDOLON is; keep the genre and the look, only the verb is missing; I choose it and he
  judges by playing: the Thousand as one five-minute level in the game; or 15 minutes each of Monument Valley and Lara
  Croft GO on his phone, the one he does not want to put down being the answer.
- **Level 7, the Thousand (`gothou/`, `FLIP=gothou`, in the game since 21/12)** (the owner: "go, make the level", to the
  Thousand as one five-minute level in the game, in the looks he likes): veiled statues lie asleep on the walks, bowed, in
  grey-lilac stone; a swipe into one wakes it (she does not move): it straightens, turns white, and follows her, the newly
  woken one right behind her; her line walks where she walked and never stands in her way. A swipe into a gap of deep water
  (a sunken stone's pale shape) sends the first of her line past her into the water beside the stone, where it kneels to
  its waist and turns to stone, and the stone comes up; stepping off a plate, the first of her line takes her place on it
  and holds it for good (its bridge, or the gate: the gate opens when a statue holds the gate's plate). Three trials up
  one island: the first one (wake, kneel, cross), two ways up (straight up two gaps, two statues; round by the plate in
  its nook, one statue holds the bridge: the gaps are a dead end), the gate (one more asleep, one gap, the last of her
  line stays on the gate's plate). Four statues, four uses. When no way to the gate is left the trial begins again (the
  solver's live states in its puzzle.json, `live`; a fade, the statues asleep again). Solver `tools/go/thou_trial.py`
  (23 swipes; every statue, the plate and the bridge needed), plan `tools/go/thou_plan.py gothou/plan.json`, build
  `ivory_level.py -- gothou/level.glb gothou/level.json 707 24 gothou/plan.json`; it rides the sixth level's look and
  code (`go_thou` sets `go_back`; `_ivk_*` in `ch1.gd`, the gaps as bridges of their own that rise when filled); its
  backdrop is the sixth's, and at the foot the sixth's fallen veiled head for now (its own to be painted). Its line, to
  be settled: "Each statue was a wish of his. / One by one, / he let them go." (the script's Mourners: each one quieted,
  he lets go a wish). The sixth level's gate leads on into it; the start screen's numbers 1 to 7. `IV_THOU_LIT` tries
  another light for the awake ones (0.62; fully lit they read as white blots).
  Up on the site as build 0a4f572a (21/12; every level checked in the browser, bad 0); its sheet for the owner
  `eidolon-demo/design/thousand/level7_sheet.jpg`.
- **The absolute idea for mobile (22/12)** (the owner: "find me, based on the script, the absolute idea for mobile"; one
  idea, not a menu): **the great one lives only in the water, the small one only out of it, and the sea is your thumb.**
  A colossal veiled woman in the sea is the whole map (her body, four poses, no levels); under the water she is alive, out
  of it marble; the small one (our heroine) lives in the air and is stone when the water covers her. Drag anywhere: the
  sea; tap: the small one's step. Under the water the great hand always comes to the small one, as far as the water lets
  it; pull the sea down and it is a stone bridge. They are never alive together, but at the surface itself, which is never
  still because you keep moving it: the ending is taking your finger off (the script's day without a wave; the small one
  sees her face in the still sea, and it is alive). Found by ten ideas, three judges, then a fused idea attacked by five
  helpers (its first law, "what you uncover is stone", fell: the small one walked uncovered, and it was a slider).
  `eidolon-demo/design/absolute/` (README with the nearest games and risks, `sheet.jpg`, the paintings, prompts). Its
  first minute is playable, made of the paintings themselves (each pose painted in marble and alive as edits of one
  picture, heights from a depth estimate, a shader sea with the marble setting behind the falling water):
  https://claude.ai/artifact/K5AZL2jWpEPQ8vPEpKNNzy. Not yet proven: puzzles that need the height (rare, by hand).
  He could not tell how it was played ("bro I haven't understood how it is played", "with the waters I didn't understand
  what I'm doing"): the page showed no goal and no next move, and the sea came back by itself. Now the temple is lit from
  the first pull, a hand and one Greek line show each move and what it does ("drag down: the water leaves"), and the sea
  stays where he leaves it. Any preview must show its goal and its next move from the first second (`toy/guide.js` plays
  as someone who does only what the page says).
  **He loves it (22/12): "I like it very much as an idea ... an excellent idea".** His notes: "sometimes the real Ione
  shows behind the statue, as if a layer had fallen over her" (now life and stone meet only at the water's line, nothing of
  one through the other, and while she moves the milk hides her); "her walk is a bit fake" (every frame of the clip, drawn
  from the side she really goes, paced so the planted foot stays: 0.027 of her height a frame, `toy/stride.py`);
  **"instructions always in English"**; "leave the first level simple like that!"; harder puzzles after it, "such as you
  get onto something that floats, then if you take it up"; "is there a chance we do all this in 3D? I have credits in
  Tripo" (yes: the great one must be 3D in the game, so the water cuts her at any height and her hand really moves; first
  only she, from the paintings, to see how near their beauty it comes; Tripo's CLI and key are not on this machine);
  "how many puzzles in all?" (told him about 25 over her four poses, two hours; the first 5-6 to begin with).
- **The sea idea in real 3D: `eidolon-tide/`** (22/12; the owner, of the hand: "the way the hand moves has no logic, I
  don't understand it"; then "let's do it in 3D so that the movement shows"; "keep the first level simple like that!"; "harder
  puzzles, such as you get onto something that floats, then if you take it up"). Its own small Godot project (its README says
  how each thing is made): one body, one journey of three puzzles without a cut, up her and back down.
  - **The hand's one rule**: under the water it comes to Ione's feet; with Ione on it, it lifts her as high as the water goes;
    where the water leaves it, it is stone; her arm reaches no higher than her shoulder; when Ione is in the boat it comes
    under the boat, and the boat rests on her palm. Nothing the hand does may break it.
  - 1 the terrace to the temple (the hand; simple, every move told). 2 the temple to the tree on her head (a boat that stands on
    the water: whoever is in it is never covered). 3 back down to the terrace: ride down, and her hand, which always comes
    under Ione, catches the boat and holds it; she must step off onto the landing and let the water cover her, so the hand
    comes to her and leaves the boat free. Then the sea rises by itself till only the island is left, as it began.
    `tools/puzzle/legs.py` plays the game's own rules and proves them (6, 4 and 8 gestures, no dead end, a random thumb 0 to 1
    in 400 in the third). The third gives no hint until she has stood 26 seconds without a way.
  - **The body was made for nothing**: sculpted from our own painting with the open TripoSG weights on the cloud machine's
    processor (`tools/sculpt/README.md`), the head sculpted closer and joined in. Then the sculpture itself, rendered from the
    game's own eye (it never turns), was painted alive by the image model ("NOTHING MAY MOVE") and laid back on it from that
    eye (`portrait.py`, `lay.py`): so life lies exactly on the stone. A picture painted before the sculpture, or from another
    height, never fits its face. After changing a picture run `godot --headless --path eidolon-tide --import`, or the game
    shows the old one.
  - Her arm is a model of its own (two bones): the hand turns with the forearm (`turn_low`, `turn_top`) so the wrist never
    folds, the elbow end draws in so nothing comes out through her cloak. Under the thumb the water has a notch where the boat
    lies level with a place (`_drag`, `_moor`): without it a thumb passes it by.
  - `LEG=1|2` (on the web `#2`, `#3`) begins at the second or third; `-- auto` plays it; `LOOK` takes chosen stills; the web
    build is checked by `tools/page_check.js`, which touches only what the hints say.
  - The other poses (lying, standing) and about 20 more puzzles are still to come; what she could bring next: air under a
    dome (alive below the sea's level), a door that a float opens. `tools/puzzle/find.py` searches boards of hand and rafts.
- **The first 3D of the sea idea turned down, and made anew (22/12)** (the owner, of `eidolon-tide/`: "the idea is good but
  what you made makes no sense"; asked what: what the water does, "I'm not solving anything", the scenery, why I do it, and
  "the whole flow is very bad, as if badly staged; it was more impressive before, when it was a picture"). Five fresh readers
  had said the same: the water reads as a filter line, the captions dictate every move, the light runs away twice. Do not
  extend it. My own fault, admitted: I kept adding instructions instead of changing the game.
  - **The new design, "Wake her"** (`eidolon-demo/design/wake/`, README; rules in `tools/rules.js`): one figure from the front,
    one still framing, the sea's line always in the picture; one law (what the sea covers lives and floats, what it leaves is
    stone as it was), one limit (the small one's feet), one wish (the sea over her eyes), one gesture (hold and drag lifts the
    sea with all that floats; letting go drops it and all is stone; a tap walks). An arm rises only from the joint that is
    wet: the elbow, then the shoulder. A lock of hair bars the sash; lifted from the hand's highest and left as stone, the
    way under it is open. Her hand comes for the small one at her neck and takes her to the eyes. Two words of text, no
    captions. Tested on paper by eight helpers; their harder boards are kept for later rooms.
  - **Its camera and look since the evening of 22/12: the first painting's** (the owner, of the side view with the water's line
    across it: "I don't like it, I'd want it much more smooth and with a view like the first camera, where the real one shows
    through the water; look at some details"; "I also want reflections and maybe more detail in the texture"; "what is under
    the water should look normal, blurred"): from above at 26 degrees, no buildings on her, satin marble with veins, a still
    lavender and rose sea at dawn, one soft white line round her, her reflection on the open water, and under it she herself in
    her true colours, only blurred (never washed out by mist). **She fades softly into the water toward her foot, and no
    reflection or ripple ever lies over her** (the owner, 22/12, later); the marble's reflection only on the open water. `eidolon-demo/design/wake/high/` (README; the page to try:
    https://claude.ai/artifact/96bhntgkxJWBnv1JXfaqz8). The game is to be made in Godot (he asked, 22/12); he has Tripo
    credits and offered them (the key is not on the machine: ask by the secure form when needed).
  - **In Godot since 22/12: `eidolon-wake/`** (the owner: "yes, start the game in Godot"; its README: how each thing is made, how
    to run and check it, what phones need). The first level from start to end, live at
    https://ndimt.github.io/game/eidolon-waking/wake/: hold and drag up, both hands float to her breast; let go, they stay as
    stone; tap the other hand, Ione walks over the fingers; hold again, the sea goes over her, she opens her eyes. The fade must
    be long and soft everywhere, also toward her outline when little of her is under (the owner: "much smoother, it looks cut
    abruptly"). Four fresh reviewers played it; the phone's found that a browser breaks the sea with `scaling_3d_scale` and
    that iPhones number their touches at random: check every build at `deviceScaleFactor` 3 too. Not yet seen on a real phone.
  - **The look of `eidolon-wake/` turned down (24/12)**: "the hands do not even look like part of her, the whole looks out of
    place; since we go for this, better in the style of Monument Valley" (her body was a relief of a painting, her arms separate
    3D: two languages never read as one figure). A figure built by us from clean mathematical forms, seen by him half made, was
    "awful": "can't you make it entirely in Tripo?". So: **she is one Tripo model, body, arms and hands together**, clean and
    simple in shape and colour, then rigged so the arms move with the sea. Not that game's characters or levels, only the kind of
    look. Show him the model before building on it. The idea and the rules stay ("an excellent idea").
  - Keys now go through the environment's network secrets (`api.tripo3d.ai`, Bearer), on the cloud environment "game".
  - **`eidolon-sea/`, the new look, playable since 24/12** (its README: the logic, how the model was made, how to run and check it),
    live at https://ndimt.github.io/game/eidolon-waking/sea/ . The great woman is one Tripo model, made with the owner's own credits
    ("I want you to do it", "I don't want the free one"): her balcony, stair, windows are part of her (its small temple is cut off,
    a gate made by us in its place); clean soft shapes, peach stone, a pale sun behind her; over
    the water stone, under it alive (red robe, gold veil). I took concept 2 of four (`eidolon-demo/design/kore/concepts/`) without
    his word: ask if he wants another.
  - **Her arms must be natural in every pose** (the owner, 25/12: "the pose with the arms lowered looks completely unnatural"): bending Tripo's own
    arms (one closed lump with her sides) by bones never looked right. Since 25/12 they are cut off, and each arm is sleeve (true cloth, by its own
    weight), forearm and Tripo's hand, made ready for every height of the palm (`tools/pose.py`, `cloth.py`, `arms.py`); the free hand stays low at her
    side; the balcony stands under her belt, its side open, so Ione steps out onto the palm. A new pose is a line in `pose.py` and 30 seconds.
  - **The owner's five points of 26/12**, after the natural arms: "I shouldn't have to take my fingers all the way up for the water to rise, a
    little more sensitive; the temple at the very top, I would rather it were a gate that Ione enters; I want some control of the water, it
    shouldn't behave like rubber; if I do something stupid Ione dies and it resets, for instance if the hand goes down again she falls in the
    water; the water a little more seamless, not looking like a cube of water". Done: the sea is the thumb's (1.8 times its way, no spring, stays
    where it is left, both ways), her hands float on it; the hand let down under Ione, or the sea over her, and she is lost and comes out
    of her door again; one sheet of sea without end or edge, melting into the air; a lit arch on her head. Nobody may lose her by doing what
    the screen says (a second swipe up, a drag right after the tap once did): `eidolon-sea/tools/rules_check.gd` proves it; run it after any
    change of the control. Fresh players found this, not our own autoplay.
  - **It must read as water** (the owner, 26/12, of the seamless sea: "can we make it a little clearer that it goes in and out of water?"): a flat
    swell and the sun's road, foam that follows her true outline (`tex/shore.png` by `tools/shore.py`: run it again whenever her body, arms or the gate change),
    rings that leave her while the sea moves, stone wet and dripping as it comes out, drying from the top. Still: nothing of the water's light over her
    under it, no drawn white dashes, no cube, no horizon.
  - **The owner, 24/12: "remember the water puzzle must have logic too"**: every sea puzzle must be sayable in three plain lines
    (goal, what stops you, what you have). Here: cover her eyes; the sea never rises over Ione's feet; her hands float on
    the sea, up and down (since 26/12; before, they stayed as stone where it was let go). Harder ones come from stops (what holds one floating thing while others go on up).
  - **The owner's six points of 26/12 (evening)**: "yes, go on to the harder puzzles, and let it not be only statues, great buildings; and the water should
    not stop where Ione does something, it gets nailed; the camera should turn too; and in general make the round about a little richer, rocks, water lilies; and
    the water should not look as if it swallows the sun". So: the sea never stops for anything (no notch; she goes in at a door beside her, waits at an
    edge, holds out 0.7 s under it); a finger sideways turns the eye all round; the sun whole and clear at every height; faceted rocks and lilies
    (`tools/rocks.py`, `round.gd`); the gate on her head seen from every side. The first level stays simple.
  - **The second level, the drowned house** (`eidolon-sea/tower.gd`, `#2` after the address, `#2t3` at its third puzzle): one great round house, five
    puzzles up it (3, 5, 6, 8, 8 moves), each opening the way to the next: a raft that stops while the sea does not, a lift hung from a float, a cistern
    that keeps the sea, a bell of air, the way up that goes down. Proven by `tools/tower/rules.py` on the built house itself, the same rules in the game
    (`parity.py`), from every state there is a way on. One law for the look and the rules: what the sea covers is whole, what it leaves is a
    ruin. Built by `tools/tower/house.py` with our own kit (`kit.py`; Greek: columns, pediments, meanders, terracotta; no onion domes). Its README table says each puzzle's three lines.
    Three designers made three whole boards at once and the best was built: cheap and far better than one alone.
    Live since 26/12 (`#2` after the address). Fresh players and a random finger (`tools/tower/play/monkey.gd`) found what the autoplay never does: twelve faults, and that they lost Ione behind the house
    and got no answer from places not yet ready. So: she shows through walls, her doorway lights, dots show the way she was sent and in red what is missing, handles are the sea's green, help only after stillness; a small quiet light on every
    place she can step to now, a ring about her that fills as the water climbs on her, and one line that says why she was lost. A second
    building, the House of Four Towers, is designed and proven for a later level (`eidolon-demo/design/sea/four_towers/`).
  - **Designed anew in all it does, 26/12** (the owner, of the two levels: "it's not bad, but it must be designed much better: in the rotation especially it looks strange, in the
    movements, the lilies must not look as if they fly; design everything much better"). What came of it, to be kept in every new sea level:
    - **One world goes round** (`world.gd` `_far`, `shaders/sky.gdshaderinc`, `light.gdshaderinc`): the sky is a painting all round (`tools/sky.py` → `tex/sky.png`), the sun on one side
      and the moon over against it, the clouds, the water's marks, its glitter and the light on the stone all turn with the eye, each by its own distance. Before, sky and sun stood still
      while the house spun on the spot. The house's face is lit from every side; a flick goes on at the finger's own speed and comes to rest softly.
    - **A lily lies only on open water**: none may ever stand in the picture over a wall that is under the sea (that is what read as flying), nor on such a wall's edge, where it comes and goes half seen. In level 2
      they lie beside and behind the house, their places found by a search over the house's own depth, each drift whole at its puzzle's bearing at every height of the sea (`tools/rocks_tower.py`); level 1's the same way, each at its own corner (`rocks_woman.py`); the shader takes away
      what the turning brings over a wall (`OPEN_WATER`, how deep a wall is still seen: `open_d`). Ruined columns stand on the sea's floor, coral under it.
    - **Only the machines of the puzzle in hand are blue**, the others sleep in the stone's own grey (`wake`); each puzzle is seen from its own bearing (45, 166, 218, 318, 98).
    - **Weight**: Ione's body in `ione.gd` (leans, looks, takes a breath before a leap, knees as she lands), rafts and lifts lag and settle, the chain and the wheel are really pulled.
    - The drawn finger shows the stroke at the length this thumb really needs (`reach`); `tools/copy_check.gd` proves that whoever copies it exactly comes to the gate.
    - Small things that read as faults at once: a one-frame flash as she passes a post, her outline left as a paper cut-out when she is lost, a second tap that sends her back, marks drawn over her, a sun hidden
      behind the house in the first picture. Fresh reviewers with film strips (many frames a second) find these; stills do not.
    - **Nothing may come and go because the eye turns** (the owner, 26/12, of the water lilies: "bro, water lilies appear and disappear, it is annoying; it wants steadier things"). The lilies are out of both levels (the lily rule above is kept for the record): what floats must be hidden
      somewhere on the round, and that is what he saw. What stands about is stone on the sea's floor, or far off with the sky, there at every bearing; only the water covers it. Level 1: she stands on a paved round floor under the water, two pieces of a colonnade, one fallen shaft
      (`tools/rocks_woman.py`), and four far isles in the haze, one for each corner the eye rests at (`tools/isles.py` → `tex/isles.png`); level 2 none (behind the house they only flitted by). The water's pattern is one still picture fixed to the world (`tools/water.py`), no streaks that
      face the eye; the haze stands still in the world; the eye does not sway by itself; a hint stays till it is done (`shown` in `woman.gd`). Turned down on the way: a ring of floor open in the middle (it read as a swimming ring, and without joints it seemed not to turn), seven isles, a red
      roof on a far one (a second gate), a blue veil always at the foot (it dirtied dry stone), a strong net of light (a swimming pool).
    - Merge several helpers' work by `git` clones of one working copy, never by hand; then rebuild rocks → foam maps → `--import`, and run every check again.
  - **Tripo V3 from this machine**: `tripo` CLI 0.11.6 on `openapi.tripo3d.ai` (files from `openapi-dl.data.tripo3d.com`), the key put in by
    the environment's network secret, the CLI given a placeholder. Prices: picture 15-25, `image-to-model` H3.5 detailed 65, P2 110 (its
    textures came torn), `model texture` with another picture 20. 2,645 credits left on 24/12 (385 spent on her).
  - A painted version with a moving cut-out arm was nearly done; the owner: "it does not look very 3D", then "**I want it in 3D,
    but of very high quality**". So: **a real sculpture out of the painting itself, for nothing**: the marble painting's
    surface normals by the open Lotus weights (Apache-2.0), turned into depth (bilateral normal integration), lit in Blender
    with true light; flat colour maps without light painted by the image model; the arm bent by its own bones, the lock along
    its line; the same body in marble above the sea and alive under it. It is far better than any image-to-3D model we tried:
    every fold and the face are the painting's own. The first picture goes to the owner before the game is built on it.
- **A pause on the sea; a card roguelike with statues to collect, in words only (28/12)** (the owner: "take a break here; what if we made the game a
  roguelike with cards? something combining cards and Pokemon, but you collect statues on the way, with free roaming in a mysterious marble place; first
  tell me how the battle is played, make some thoughts first"). `eidolon-sea/` stays as it is, live. Put to him, one design, not a menu: **the statues' bodies are
  the deck**. Three of yours against one to three; each statue is a head, two arms and a body, and each piece gives its cards (the arm with the spear the
  spear's); a turn: the enemy's blows are shown first, five cards, three breaths, a card is dragged onto a piece; a broken arm does not strike, falls, and
  can be fitted to a statue of yours; yours lose pieces and cards the same way. A statue is won whole only if its body is cracked and it cannot strike in that
  turn (then she touches it), never by dice. Three materials (bronze breaks marble, marble clay, clay holds bronze); a statue given back all its own pieces
  wakes in its true form (the evolution). Lost, she stays there as a statue the next run finds. Nearest found: Montabi and Decktamer (creatures and decks),
  Medabots (pieces broken one by one), Deadhand Theater, Draft and Graft (limbs); the whole of it not found. Offered next: one battle playable, before the roaming.
  **Then "I'd want the battle to be more like cards than like Pokemon", and "not a deck, just that I can play many statues"**: the pieces and the deck are out.
  Each statue he has gathered is one card, all of them in his hand, nothing drawn. Put to him in words: a marble field, two rows of four places a side; breath
  grows each turn, he sets down as many statues as it pays for; each statue's pose is what it does, often for those beside it (open arms shield its
  neighbours, the archer shoots from the back row, the kneeling one bears the one behind); all strike together at what stands before them, through an empty
  way at the enemy's leader; a statue broken is gone for that journey; the battle won when the leader falls, and one of the enemy's statues still standing comes with
  him (break them and be safe, or spare them and win them). Nearest: Hearthstone, Inscryption (strike what is opposite), Decktamer (enemy cards won over).
  **Then "but think of a very clever concept", "clever mechanics, statues from simple to very impressive, and very simple things like a lamp that does something" (about one
  card in four), "much detail in the statues, but rules and mechanics first"**: three rival rules simulated by helpers, two judges, then one system of my own from the best:
  **the light takes the statues** (`eidolon-demo/design/cards/`, README: the rule, the numbers, the engine `light.js`, `battle.js`): each statue lights the four places beside her;
  an empty place takes the stronger light's colour; a statue touching the other side's light goes over into his hand, and the place she leaves is judged at once (chains). Each side a
  Great One with three flames. Every card bends the light in one way (lamp, mirror, column, amphora; colossus, dancer, gorgon, siren, Atlas...). Bots: random 2%, greedy 52%, one turn
  ahead 85%, about six turns. Not played by a person (now in `cards/light/`). **Of its picture: "bro, like this the statues do not seem to stand out much"**: every statue needs its own stone,
  size and outline, the side shown only by the slab's rim (`battle_screen.jpg`, `cards_sheet.jpg`, from our own models); "**I would like it to remind a little of Magic**": a second version with a cost, light and
  stone, back turned after shining (`cards/turn/`); then "**I would like more sophisticated mechanics though, not simply points and energy**": a third with no number at all, the light says what it passes
  through, each statue a word of a sentence (`cards/word/`, README). It was cut short, half painted, by "bro, basically can you think of a few proposals for a completely new interesting game that fits the script?" (28/12).
- **Proposals for a completely new game from the script (28/12)**, in words, waiting for his word (`eidolon-demo/design/newgame/README.md`: ten ideas, judged): recommended **the house my lies built** (Ione alive slips out at night and
  comes back with a trace; each excuse she gives, Theron builds, where he found the trace: "it rained on me" roofs the yard; the next night she must get out through the palace her lies made); **more like her** (a glass giant
  goes each night to whoever looks most like his picture of her: dress the statues, stand still, be the second likest; caught, she wakes looking more like it); **the house of wishes** (each statue he carves mends one trouble and never
  stops; she is the next trouble); **the red veil** (statues charge at the veil, and what they run into falls). The same day the cards were set aside for this.
  **Of them: "bro, I want complete games, what is all this?"**: never again a mechanic with a story on it; a proposal is a whole game (genre one knows at once, world, hero who grows, things to own, foes and bosses, story with a turn, hours,
  first chapter), with a picture of its world. Three put to him so, with posters of our own paintings (`design/newgame/WHOLE_GAMES.md`, `1_`-`3_*.jpg`): **A Thousand Faces** (recommended: roam the Greek islands, win living
  statues, three beside you in turn battles, a home that fills; faces lived or carved with his chisel, and halfway the carved ones go over to the Guardian), **The Thousand Days** (a roguelike: Theron carves her each morning; the one who makes
  her is the one who breaks her each night), **The Island of Masks** (action adventure: beat a statue, wear her mask).
  **Then "do you have other ideas?", and while pictures of them were being made for half an hour: "bro, I wanted ideas"**: when he asks for ideas, answer at once with ideas in a few plain lines each, no pictures first. Five more whole games
  (`design/newgame/WHOLE_GAMES_2.md`): **The Marble Thieves** (recommended: a heist where the thieves are statues; drag and she runs, lift the thumb and she is marble; found, she is carried in; no plinth may stay empty), **The Eighth Giant** (the sea on the
  thumb wakes giants and stops them, a stopped arm is the road), **The Statue Fisher** (by day he hauls up broken statues, by night what he joined walks), The Sea Wakes Them (night defence with the tide), Who Was Ione (a detective in marble scenes). 3D pictures of
  their play from our own models: `design/newgame/play/` (its `src/kit.py`), the thieves' poster `4_the_marble_thieves.jpg`; the other two half done, stopped.
  **Of the five: "bro, I want something like Journey, or generally another aesthetic adventure"**: not a heist, a defence or a detective. Three put to him in words, each searched first: **The Horse of the Sea** (recommended: a white marble horse that runs
  on the sea only while it gallops, as Erichthonius' horses in the Iliad; slow down and it sinks; islands of ruins on foot between the rides; at the end the sea without a wave, where it can stand still; nearest Sword of the Sea, Shadow of the
  Colossus' rides; no horse on the sea found), **The Island that Breathes** (an island one walks for hours is a sleeping woman; halfway she stands up and carries you over the sea; nearest Cecelia, Minute of Islands, Keeper), **The Red Veil** (you
  are Ione's veil in the wind, flying through a marble world, what you wrap wakes; nearest Flower, Scarf). Dropped: a child led by the hand who grows (Neva).
  **He: "no" to all three.** Every idea so far was the same world (white marble, sea, a Greek island), so three with a world of their own, in words: **The Small One** (recommended: she is a clay figurine a finger tall in the sculptor's real house; the house
  is the world (a table a plateau, a basin a lake, the cat a beast); each time she comes back to life he is years older; the end in his hand; nearest Tinykin, Unravel), **Don't Turn Round** (the sculptor goes down to the underworld for her and brings her up
  behind him; the eye can turn back at any time and must not: she is known by steps, shadow, reflection; nearest a Way aWay, Don't Look Back), **The Night Sky** (she walks among the stars, what she joins comes alive and is ridden; nearest A Night Sky).
- Open: puzzles "The Mirror" and "The Thousand Gazes"; the quarry restyle; faster recordings (below).

## Tools and where they are
- Images: Gemini image model, 2K by default, 4K for hero art. Video: Gemini Omni Flash (image to video, 6–15 s).
  Music: Lyria 3.5 (prompts in `eidolon-demo/design/music/`; never name an artist or a game). Voice: Gemini TTS.
  Sound effects: melodic cues from Lyria, melancholic (the owner turned down the first set and asked for sadder ones);
  Lyria ignores keys, so retune each cut onto A C D E F G (`eidolon-demo/design/sfx/README.md`). Physical sounds:
  recordings (Sonniss GDC bundle) when we can reach them.
- 3D: Tripo CLI `/opt/node22/bin/tripo` (multiview-to-model, `anim rig --spec mixamo`, `anim retarget`). Try
  parameters with `tripo make ... --dry-run` first: `-p` values are charged unchecked.
- Blender 5.0 as a Python module (`python3.11 -I script.py -- args`) for builds, data pictures, review renders.
- Recording the game: `xvfb-run ... godot --rendering-driver opengl3 --fixed-fps 30 --write-movie out.avi
  res://chapter1.tscn -- godemo`, then ffmpeg to MP4. Env: `IV_ZOOM` close-up (`IV_ZOOM_AT=dx,dz` aims it that far
  from her start), `IVW_SNAPS=1` + `SHOT_DIR` + `IVW_QUIT_AT=<snap>` stills, `IVW_SKIP=1` start awake,
  `IV_NO_MUSIC=1`, `HAND=1` tutorial hand; `--quit-after <frames>` for a short check clip.
- **Build and check in one go**: `bash eidolon-demo/tools/web_build.sh <v> [work dir]` (the web build, stamped, its pack
  listed, the APK, then every level in a headless browser by `tools/web_check.js`: the film skipped, PLAY or the level's
  number touched, the level run 45 s; it waits on the game's logs "IV the start screen", "IV play", "IV start at the
  level"; a line "LEVEL n logs .. bad 0 reached play|true" each). Then deploy (below) and check `version.txt` on the site.
- **A fresh container** (the cloud machine is replaced now and then: the scratchpad, `/opt/godot`, the templates, the
  Android SDK, the Python packages and the API keys in `~/.config/eidolon/`, `~/.tripo/` are all gone; 23/11): Godot
  4.5.1 from github.com/godotengine/godot/releases (`Godot_v4.5.1-stable_linux.x86_64.zip` → `/opt/godot/godot`); from
  its `..._export_templates.tpz` only `web_nothreads_release/debug.zip`, `web_release/debug.zip`, `android_debug.apk`,
  `android_release.apk`, `android_source.zip`, `version.txt` into `~/.local/share/godot/export_templates/4.5.1.stable/`;
  `python3 -m pip install numpy scipy` and `--ignore-installed pillow` (the system's Pillow is another Python's);
  `python3.11 -m pip install bpy` (5.0.1); the APK's needs below, and in `~/.config/godot/editor_settings-4.5.tres` (made
  by a first `godot --headless --path eidolon-demo --import`) `export/android/android_sdk_path`, `java_sdk_path`
  (`/usr/lib/jvm/java-21-openjdk-amd64`), `debug_keystore`, `debug_keystore_user` (androiddebugkey), `debug_keystore_pass`
  (android); the site's branch as a worktree (`git fetch --depth 1 origin claude/solo-game-ideas-balatro-yj6hqw`, then
  `git worktree add --detach <dir> FETCH_HEAD`). The API keys must come from the owner again (on 23/11 he pasted the
  Gemini key in the chat; it was stored, never shown, in `~/.config/eidolon/gemini_curl` and `gemini_key` with umask 077).
- Browser build: export preset `WebWake` (feature `gowake`; other levels and unused music left out) into an empty
  folder as `eidolon-<v>.html` (`<v>` the commit's short hash), then `python3 eidolon-demo/tools/web_stamp.py <folder> <v>`:
  every file carries the version in its name, and `index.html` checks `version.txt` past all caches and moves an old
  page or an open tab onto the current version; it also resumes the page's sound at every touch and plays it as media
  on iPhone (not muted by the silent switch); it also gives the game `window.eidolonSound()` ("on" once the browser has
  let sound go). Deploy = the folder's files in place of the old ones (~120 MB). The site's Pages workflow (`.github/workflows/pages.yml` on the site's branch)
  builds and deploys in two jobs since 24/11 (the owner's OK): in one job `deploy-pages` looked for the artifact right
  after its upload and did not find it ("Found 0 artifact(s)", five runs in a row). On the web a
  film starts by itself (the owner). Its sound is a player of its own (`intro/intro_audio.ogg`) held to the picture
  (`_ivw_film_sync_tick`): in a browser it is put where the picture is once, when sound is let go. Never seek a
  sample over and over: a browser reports a sample's place a second late, and each start copies the whole sound (the
  old sync restarted it every half second, stopping the film each time). A
  touch on the film shows "tap to skip" a while; a second touch while it shows skips (`_ivw_skip_tap`). Code that reads a file raw (`FileAccess`, the `.glb` levels and props)
  needs it kept raw in the pack (`importer="keep"` or the preset's include filter); for imported pictures check with
  `ResourceLoader.exists`, never `FileAccess.file_exists`. A level's `level.glb` must be `importer="keep"` in its
  `.import`: `godot --import` imports a new one as a scene, and then its raw file is left out of the pack even though
  the include filter names it (level 3 did not load in the browser, a blue screen, 19/11). Check a build's pack with
  `tools/pck_list.py <pck> | grep -E "go[a-z]+/level"`: each level's `level.glb` must be listed. An imported font's raw `.ttf` is not packed even when the
  include filter names it: load fonts with `load()` (`_ivw_font_file`); read raw, the Cormorant letters were missing on
  the web and the story fell back to another font (found 18/11). Earlier demos were published to GitHub Pages from the branch
  `claude/solo-game-ideas-balatro-yj6hqw` (`site/<name>/` → https://ndimt.github.io/game/<name>/); the owner (19/11)
  lets new builds of the game go up there without asking each time (only the game's own folder, `site/eidolon-waking/`).
- APK: preset `AndroidWake` (arm64, the browser build's filters, `com.eidolon.waking`) →
  `godot --headless --path eidolon-demo --export-debug "AndroidWake" build/android/eidolon-waking.apk` (~92 MB). A new
  machine needs: the 4.5.1 templates' `android_debug.apk`/`android_release.apk` (from `export_templates.tpz` at
  downloads.godotengine.org) in `~/.local/share/godot/export_templates/4.5.1.stable/`; `build-tools_r35.0.1_linux.zip`
  and `platform-tools` from dl.google.com in `/root/Android/Sdk/`; a debug keystore made with `keytool` at
  `~/.local/share/godot/keystores/debug.keystore`. Google Drive takes only 10 MB from here: the owner gets the APK from
  the site, https://ndimt.github.io/game/eidolon-waking/EIDOLON-waking.apk (it goes up with the web build, without asking).
- The cloud machine has 4 cores and no GPU: about 1 s per 720x1280 frame, so a 50 s level video takes ~35 min.
  Drive every motion by the game's time (`iv_t`, shader `TIME`), never the wall clock, or it races in recordings.
  Faster options: cheaper render settings for recordings; splitting a video over parallel cloud sessions; a machine
  with a GPU (the owner's computer via Remote Control, or a self-hosted GPU environment).

## Costs (to 18/11/2026)
- Gemini, 10–16/11/2026: about $95–100 (video ~$60, images ~$32, music ~$1.5, voice <$0.5). Tripo: 70 credits left (18/11: five statues at 40, the goddess at 40, then her P2 model and its texture at 110).
- Cheaper: draft videos at 720p and only finals at 1080p; non-urgent images through the batch API (about half).

## Git
- Work on branch `claude/arrow-pro-3d-game-2tki08` (draft PR #2). Never push elsewhere without permission.
- End commit messages with the trailer the session gives. Large binaries (models, music, intro) are committed as
  the game needs them; never commit scratch renders or videos.
