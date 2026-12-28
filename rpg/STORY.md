# THE LOW SKY: chapter one, "Who Opens"
The words themselves stand in `story/` (format: `story/FORMAT.md`; `node story/check.mjs` must say `0 bad`). This file says why. VISION.md wins.

**Title.** Chosen: **THE LOW SKY**. Easy words, an image one has not seen, and it is a place one stands in after 25 minutes: under the cathedral lies a second sky, full of stars that were pulled down. The town is called Low Vesper and the two answer each other. The others: *One Star Short* (dry, warm, but "one star" reads like a review) and *Late of This Parish* (the words on a gravestone; the funniest, but lost on whoever did not grow up with English). UNBURIED stays a working title. As far as I know no known game has this name; nobody has searched shops or trade marks yet.

**What it is about, in one sentence:** when it knocks at night, who gets up? Everybody here has once heard a knocking and stayed in bed. You are the one who went, and the last picture of the chapter is a town that gets up.

## The truth
1. Who dies becomes a star. They go up by themselves, following the bell that is rung for them.
2. Three hundred years ago King Aumer lost his daughter Linnet, six, with a quick little heart. He could not find her in the sky.
3. He had been told that from the bottom of a shaft one sees the stars by day. He dug the shaft, built the cathedral over it, and sat down there to look up.
4. At the bottom was a hole, and something under it that knocks. It draws stars down. He put his chair on the hole and his mouth in the way, and has caught what fell ever since.
5. He was given one dead person each spring, as a tithe, for quiet. The Deans kept the list: three hundred names, chosen among people nobody would miss.
6. Forty nights ago the pull became stronger. Now every star of the land falls. He catches what he can; the rest lies in the black water of the cistern. Bodies without a star cannot lie still: they knock, get up, and walk towards it.
7. You heard the knocking, asked the whole inn who would come and open, and nobody looked up from the soup. You went alone. The Dean had the door locked behind you, for she thought that somebody brave might fill him up. Tobit heard you knock till two.
8. Your star rose, fell, and the King caught it. In him, unnoticed, since the first night, was Linnet. She did what she always did when somebody knocked: she got out of bed. She pushed you out and came with you.
9. So the heart in your chest is hers, and beats too quickly. That is why it let YOU go. He has looked up for her for three hundred years with his mouth shut on her.
10. What the chapter answers: who pulled you down, whose heart it is, who locked the door. What it leaves open: who knocks.

**Where it goes**
- **2, The Drowned Road.** Stars that went past the King come out on the salt coast, where a queen buys them to burn in lamps. Second word, VOR (away).
- **3, The House with No Dead.** A city where nobody has died for a hundred years: they lend their deaths to other people. Yours was one of theirs.
- **4, The Sky from Below.** Down the well, through the other side of the night, to where your own dark star hangs. Third word, ANN (home), and Linnet has to decide.
- **5, Knock.** Below sits the first person who ever died. There was nobody above to go up to, so they went down, and have knocked since. Open, or hold the door.

## Low Vesper
Two hundred people under a cathedral much too large for them, who once lived from making its candles. One street, one square with a well, thirty one lamps. Nobody sleeps any more, the ground is too loud: so shops are open all night, and the whole chapter is one night, from the funeral at dusk to the first grey.

| who | look | voice | wants | hides | thinks of you |
|---|---|---|---|---|---|
| **Odo Pell**, 58, undertaker, joiner, clerk of the book | tall, stooped, long hollow face, grey side whiskers, wire spectacles, shiny black frock coat, ink on three fingers | exact, polite, worst news in best grammar | a book that is right | heard Tam's grave bell and stopped it with wool | a clerical error he is glad about |
| **Nettie Rudd**, 19, gravedigger's apprentice | small, freckled, gap in the teeth, copper hair under a red cap, a man's digging coat, slates on a string | quick, counts, never softens a fact | to get every star back on her slate | put only two nails in your lid | the first one who helped |
| **Dean Philippa Orme**, 66 | tiny, very upright, white plait to the waist, one milky eye, rust red robe with tin stars, stick with a brass foot | warm, slow, "my dear"; answers the question beside yours | that the town stays quiet and alive | chose the names, for years; yours too | her last line in the register |
| **Tobit Ganney**, 52, the whole night watch | barrel on thin legs, straw moustache, broken nose, pot helmet, blue tunic buttoned wrong, YOUR long coat, a lantern | speaks like a report | that somebody else decides | locked the door, heard you knock till two; fears the dark | cannot look at you |
| **Josse Barrow**, 37, landlord and dealer | stout, light on his feet, oiled black curls, gold tooth, bottle green velvet, yellow scarf, brass scales round the neck | a price in each sentence, shame under it | to be liked and to be paid | false scales, his dying father asked him to put them right | his best customer, both times |
| **Hesper Dunn**, 43, smith | broad, shaved head under a grey rag, burn scar ear to jaw, leather apron, ginger cat | few words, all meant | not to hear her husband knock | hammers all night so as not to | you breathe, that will do |
| **Wenna Crake**, 34, lamplighter | thin, dark hair hacked off by herself, straight look, yellow shawl with a child's glove pinned to it, a lamplighter's pole | plain, numbers where others put feelings | to see her boy's star | went to dig him up one night, and could not | glad, and not sure she is allowed to say so |
| **Ivo Marrable**, 83, rang the great bell | folded under a plaid blanket, enormous white eyebrows, your spoon in his soup | too loud, answers another question and is right | to feel Agnes ring again | knows far more than people tell him | thinks you got married. Or lets you think so |

Not people of the town: **Tam Crake**, eight and a half, a star as large as an egg; **King Aumer**, courteous, worn out, dangerous; **somebody** in the well, very polite. Full descriptions for the figure maker: `story/people.json`.

## Places
| id | name | shape to start from | what it is for |
|---|---|---|---|
| `graveyard` | The Lying Ground | graveyard | coffin, first view, first fight, first star; Tam's grave |
| `town` | Low Vesper | **new** | hub: square with well and empty bell frame, Odo's open shop with a roof to climb, inn counter, smithy, watch box, cathedral stair, chapel, own house, three doors that matter, a bridge |
| `nave` | The Nave of Saint Orrin | basilica | the seated dead, the great bell on the hole, the winch in the gallery |
| `cistern` | The Low Sky | reservoir | three sluices, the stars under the water, THE WORD |
| `stacks` | The Registers | stacks | quiet hunt for a year, the blindfold clerk, the hidden nursery |
| `cloister` | The Cloister | cloister | side quest early, the Dean and her tea later |
| `basilica` | The Church Below | basilica, other end, other light | the procession one walks in |
| `forge` | The King's Forge | forge | a rest, Hesper if she likes you |
| `hall` | The Bottom of the Shaft | pit_of_it | the King |

The town is the only wholly new place. Nave and Church Below share a shape: the second must be mirrored, darker, lamps standing on the floor, and be crossed the other way, else it is seen twice. All spots, exits, things, chests and packs: `story/places.json`.

## Monsters, and why
None of them is evil. Each does the last thing it was good at. **Hollows**: dead without a star, on their way down to it. **Wretches** (bats): the choir. **Grave Robber**: alive, steals for Josse, the only one who talks business. **Hounds**: the Dean's old kennel. **Bloats**: pilgrims who went into the water to catch a light. **Lantern Saints**: vergers who took a star for a lamp and put it on as a head; they check faces. **Penitent**: a mason, asks pardon of every skull. **Executioner**: the Registrar, stamps whoever makes a noise. **The King Below** and his roots.

## Main quest, about 63 minutes
| | goal and place | what the hands do | surprise | reward | min |
|---|---|---|---|---|---|
| 1 | **The Late (name)**: get out, graveyard | write the book, knock, push the lid, first fight, look up and choose a star | they go on singing; the next grave knocks too | weapon, first star | 7 |
| 2 | **Among the Living**: the key, town | talk, trade, climb a roof, blow out a lantern or lift a key | the watchman who refuses you the key is the one who locked you in | key, shops, side quests | 9 |
| 3 | **The Door You Died Behind**: a way down, nave | put your fingers into your own scratches, walk softly between the pews, knock out two wedges, let go of a brake | the bell falls through the floor of the church and you go after it | gear, first big sight | 8 |
| 4 | **The Low Sky**: the small light, cistern | turn three wheels, wade, cup a star, shout; lift nine tons of bronze | there is a sky under the water, and one star in it talks | HAEL, first great choice | 10 |
| 5 | **In the Dean's Hand**: the register, stacks, then cloister | follow three written hints past somebody who only hears; throw over a shelf | the last line is your name; and she offers you tea | register, King's ring, second choice | 9 |
| 6 | **Who Opens**: the dead come home, town | lift three latches, or hold the square against a crowd | they do not want to hurt anyone, they want to come in | third choice | 8 |
| 7 | **The King Below**: church, forge, hall | walk in a procession of the dead at their pace, kneel, fight, then listen or strike | he is no thief, he is a lid | the ending | 12 |

Then **One Line to a Person** (4 min): the town looks up, eight short talks that differ by what you did, Odo writes one word after your name, and you sit down by the well when you are ready. Fights are the main thing only in 1 (short), 6 (only if doors are barred) and 7.

## Side quests
- **The Estate of the Deceased** (8 min, town). Your things were shared out: boots, coat, spoon. Get them back or let them be. In the left boot is a letter in your own hand; it tells you why you died. Reward: your own house with bed and chest, quiet boots.
- **What Odo Heard** (7 min, graveyard and town). Wenna thinks she heard her dead boy's bell. She did. You find the wool in it and decide who tells her, or that nobody does.
- **The Tongue of Agnes** (8 min, cloister). The great bell's tongue lies in a fountain, beside sleeping hounds: drain it, or come back with the Word. Then either the town has a bell again, which tolls once in the last fight and stops the King in mid blow, or you have a legendary mace.

## Choices one sees afterwards
| choice | one way | the other |
|---|---|---|
| **Tam's star** (4) | open your hands: the first star in forty nights, seen from everywhere, the town shouts, Wenna puts out the lamps of the square to see him | keep him: two star points, a black sky, something knocks low down at Wenna's door. You can still give him up later; the last chance is worse than the first |
| **Tobit** (2, 3) | "Next time, open it": he does, even against orders, and is the first to get up at the end | shame, bribe or rob him: he bolts his door |
| **The Dean** (5) | she tells it herself, or stands beside you while you do: she has no keys in the morning and asks for a shovel | keep her secret: everybody thanks her, and she asks how you sleep |
| **The doors** (6) | open: no fight, lit windows with the dead at their own tables; Josse, Hesper and Marrable are other people afterwards | bar: a fight in the square, dents in doors, dead in the street, three people who will always have heard it |
| **The King** (7) | let him hear the heart: every star goes up, he holds the door till winter | strike: eighty seven go up, the rest fall past his hand; nobody holds the door |
| **What one leaves open** | side quests that are not done when the dead come home end by themselves with one line in the journal | |
| **The book** (after) | Late, Living, or See next page: stands on the title screen of the save | |

Small ones people remember: first words in the coffin, the lie to Nettie, the lie to Wenna, coat, spoon. What each flag means: `story/flags.json`.

## The Word
**HAEL** (say "hail"). It means **up**. A hard breath in, the voice jumps, the l lasts until the air is gone. All that is loose in front of you goes up: bodies two or three metres, water, coffins, arrows, candle flames; it hangs for half a second, turns over and falls. Looking down it lifts yourself over a gap. It opens four ways in this chapter and sends the stars home at the end. Later words make it a sentence: HAEL, VOR (away), ANN (home).

**Where one learns it, the scene to remember** (`scenes.json the_word`). All sluices open, the black water sinks, a tongue of stone comes up, and on it lies one light in a hand of water. You kneel; both hands go in and close; the light shines red through the fingers. It is a boy, and he is out of breath: he has been saying the word for nineteen nights and is not loud enough. "It's what you think when you're under water and you'd like not to be." HOLD: a cough, one ring on the water. "That was rubbish. From lower down." HOLD: the water jumps to the knee. "Nearly run out first." HOLD, and the whole cistern stands up round you in a ring as high as the roof, with every star in it, for three slow seconds, and comes down as rain. In your hands one still pulls upward. Open them, or close them.

For whoever builds it: three seconds of near silence before the third shout; the stars in the air must light your hands and the vault; nothing else on the screen.

## The King
He does not attack until spoken to. He catches a falling star the way one catches a cup that slides off a table, then says: "Come in or go out. You are letting the cold down." Knowing Linnet's name (the nursery) or that he was a father (the Dean) shakes him: he begins with a third less life. The fight is that of Dead Party's King, with two things of ours: HAEL throws his mouth open and lights fly out (a moment of weakness), and the town bell, if it hangs, stops him once. At a third of his life he kneels, pushes the chair back over the hole and asks for a moment to breathe.
- **Strike.** "Then you hold it." The mouth opens and does not shut. You shout what stars you can up the shaft, three times, and see the rest go by.
- **Listen.** He lays his head to your ribs. "I counted that one through a wall. Eleven nights, when she had the fever." Then he opens the mouth himself, as one opens shutters.

Everybody may choose to listen; whoever found the nursery can say her name.

## The end
Before dawn, by the well, all on doorsteps, somebody has brought the soup out. Three knocks. Not from a door: the water in the well shakes. "I'm sorry to call so late. Is anybody up?" This time nobody looks at their soup. The one you forgave says he'll get his lantern. The button says GET UP. *End of chapter one.*

## The first five minutes
| time | seen and heard | hands |
|---|---|---|
| 0:00 | Dark. A pen scratches. A book by one candle, left third of the picture; right of it somebody stands as Odo remembers them, in warm light from the candle and cold from a window. "Now. Who have we here." | turn the figure, name, woman or man |
| 0:20 | One page, eight lines, any order. He writes what you choose, and has a dry word for each: build, age, face and skin, hair, scars ("The cheek. That was the goose."), where from. BLOT THE PAGE is always there; WRITE WHAT YOU SEE does the lot | choose; each choice is written and seen at once |
| 1:00 | "And what goes in beside them?" Sword and shield, bow and six arrows, staff and burnt gloves, censer and a loaf: laid on the lid, taken in the hand by the figure | choose the class |
| 1:15 | He reads the line aloud and blots it. A hand lays your things on your chest. The lid slides over. Hammer: twice. "That's all four nails, Mr Pell." A heart begins, too quick | KNOCK |
| 1:35 | The singing stops. "That is the wood settling." "It's pine, Mr Pell. Pine doesn't do that." | KNOCK, KNOCK, then PUSH three times, a hand wider each time |
| 2:00 | **The wide view**: you sit up on the highest grave of the hill; the coffin still stands on two planks over the hole. Eleven candles, six faces, the town with its lamps, the black cathedral above it, all the stars, and one round place without any | look round, three seconds, nothing asked |
| 2:15 | "Oh. This is most irregular. I have already blotted it." First words, the Dean sends everybody home, they walk faster than people leave a funeral | two short answers, climb out |
| 2:50 | Nettie stays. Ear to your chest: "It goes like a bird's." Your star went up, and came back down, there | two answers |
| 3:20 | Three knocks from the next grave. Gaffer Lunt, buried on Tuesday. She throws you your weapon | first fight, one slow Hollow |
| 4:00 | "He sold eggs. He always put one extra in." They all crawl towards the cathedral | close his eyes, or not |
| 4:20 | "Look up." The sky grows, lines join, eight figures; one star leans towards you and says who it was. Gaffer Lunt has just made you level 2: this is the point it gave | LOOK UP, choose the first star |
| 5:00 | It is night now. "Two more by the path, look. They're helping each other out." "Will they hit me?" "Only if you're in the way." | the star you have just chosen, on two at once; or walk round them |
| 6:00 | The gate, the path down, **the town**: one street of lamps, the stair above it. Everybody you know stands somewhere and has a word for you | walk |
| 6:30 | Odo's open shop. "Do sit. No, not there. That one is Mrs Abbot's." | talk, first coins, first side quest |
| 7:30 | The outside stair, the roof, Nettie and her slates, a box behind the chimney | climb, find |
| 8:30 | Josse has your boots on his counter, Hesper listens to you breathe | shop, first thing bought |
| 9:30 | Tobit does not look at you. Four ways to the key: ask who had it, pay, lift it, blow out his lantern | choose |
| 10:30 | The door you died behind, from the other side | put your fingers in the scratches |

What must never happen in these ten minutes: more than three lines without a hand moving, two talks in a row without ten steps between them, a page that explains.

**The sky is a person in this story** and must be able to do what is said of it: hundreds of stars, not a cloud before them; one round place without any, over the cathedral, seen from the grave and from the square; eight figures one can find again; one small star left of the Kettle once Tam is up; 87 or all of them at the end, and only yours missing. No full moon in the way of it.

## Rules for whoever adds a line
Short words. Somebody wants something in every line. The joke is that they are serious. No line explains the world to somebody who lives in it. No "destiny", no "chosen", no capital letters for ideas. Soup, boots, nails, lids: things before feelings.
