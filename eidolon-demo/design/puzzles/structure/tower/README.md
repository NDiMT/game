# The Quarry of Ione as one tower: the quarry hill

A hill of white marble rises out of the sea in five tiers to a small temple. The rule is the quarry's own:
- Every lettered stone has two homes, often on different tiers. It lies in one of them; the other is a pit with the
  same letter.
- A swipe into a pit on her tier calls its stone from wherever it lies, above or below, and leaves a pit there.
- She can never call the stone she stands on.
- A stair whose end has lost its stone cannot be used.

It is one board, one solver and one proof. The tiers are stacked straight up the screen: each tier is three places
back and a storey up, so a higher tier never stands before her. The stairs climb from a tier's back row to the front
row of the tier above.

## The tower, tier by tier (the way: 40 swipes)

The stones' letters as drawn on the page are Α, Β, Γ (P), Δ (Q), and the name Ι Ο Ν Η in gold.

| Tier | Swipes | What it teaches |
|---|---|---|
| I. The quarry floor | `U U L(Α) L L ↑` | **The call.** The gap before the stair is Α's seat, and Α lies in its bed beside it. She walks over Ι and Β on the way. |
| II. The cut, west | `R(Β) R U U ↑` | **A stone flies up the hill.** The cut's gap is Β's seat. Β is the stone she just crossed on the quarry floor, and calling it leaves a pit there. |
| III. The ledges, east | `U L(Δ) L L D ↓` | **The trap, then the way down.** See below. |
| II. The cut, east | `L L ↑` | **Back down.** She lands on Γ, the stone at the foot of the stair, and walks over Ν to the stair up. |
| III. The ledges, west | `L U U ↑` | |
| IV. The high cut | `L(Δ) L L U(Ο) U U ↑` | **The lent stones.** Δ, lent to the ledges below, is called home. Then Ο is called down out of the temple's threshold to be the step here. |
| V. The temple | `U(Ι) U L(Ο) L L(Ν) L L(Η) L L` | **Her name.** She spells ΙΟΝΗ into the threshold as she walks to the gate. |

The ledges in detail:
- She lands at the east end, and the stair down to the cut's east side is two places away.
- The pit right before her is Γ's seat, and Γ is the stone at the foot of that very stair.
- The way round goes through Δ's pit, whose stone the high cut above lends: Δ flies down a tier.
- Then she goes back down to the cut's other side.

The temple in detail:
- Ι comes from the quarry floor, Ο comes back from the high cut, and Ν comes from the cut.
- Η comes from the landing she arrived on, so the last climb unbuilds the way she came.
- The gate can only be reached over all four letters.

## What crosses between the tiers

| Stone | Homes | What it does |
|---|---|---|
| Β | I ↔ II | Up the hill. |
| Δ | III ↔ IV | Lent by the high cut to the ledges, then called home. |
| Ο | IV ↔ V | Lent by the threshold to the high cut, then called home. |
| Ι | I ↔ V | Unbuilt from below at the end. |
| Ν | II ↔ V | Unbuilt from below at the end. |
| Γ | II ↔ III | The trap: the foot of the stair down. |
| Α | I only | The lesson. |
| Η | V only | The landing. |

Every call between tiers is animated as the stone flies from one tier to the other. The eye pulls back to hold both
tiers, and a line under the picture says what moved where.

## Proof (`tower_trial.py`; its output is in `proof.txt`)

- 40 swipes and one way: a single shortest solution.
- 284 states can be reached, and from 117 of them the gate can no longer be reached.
- A random player gets through 0 of 400 tries of 150 swipes.
- She goes back down once, from the ledges to the cut's east side, and the order of the tiers' calls matters:
  - Δ must come down before she crosses the ledges, and go back up after she comes round.
  - Ο must leave the threshold before the high cut, and come back at the end.

**Each link cut** (the stone frozen where it starts, so it can no longer be called):

| Stone frozen | Result |
|---|---|
| Β (I↔II) | No way. |
| Δ (III↔IV) | No way. |
| Ο (IV↔V) | No way. |
| Ι (I↔V) | No way. |
| Ν (II↔V) | No way. |
| Α (I only) | No way. |
| Η (V only) | No way. |
| Γ (II↔III) | Still a way in 40. It is never called in the solution. |

**The obvious local solution is wrong because of another tier.** On the ledges, the shortest local way to the stair
down is 3 swipes through Γ's pit, against 5 round by Δ. Taking it calls Γ away from the foot of that same stair on the
tier below. From then on there is no way left: 43 states can still be reached and none of them reaches the gate. She
cannot call Γ back, because she would have to stand on the cut's east side, beside the stair's empty foot.

## Files

| File | What it is |
|---|---|
| `tower_trial.py` | The solver and the proof. |
| `play_tower.html` | The playable page: isometric, the eye following her, with "Όλος ο λόφος" for the whole hill. Every call flies its stone between tiers. A chalk line runs from a pit beside her to its stone on any tier. A dead state dims the gate. |
| `check_tower.js` | Plays 5,240 move strings (5,200 random plus every prefix of the way) through the page's `simulate` against `tsig.py`, the Python solver's state, with 0 mismatches. It plays the solution through the page's moves and through its Λύση button; both reach the win card. It also takes the two shots. |
| `shot_tower_moment.png` | Swipe 13: Δ flying down from the high cut to the ledges, the eye pulled back to hold both tiers. |
| `shot_tower_whole.png` | The whole hill after 23 swipes. |
