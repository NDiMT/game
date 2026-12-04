"""how often a player swiping at random comes through (100 swipes a try); scratch measure"""
import random
import veil_trial as V, graeae_trial as Gr

def rv(b, tries=2000, n=100, seed=1):
    rng = random.Random(seed); ok = 0
    for _ in range(tries):
        st = (b.S, False, b.V)
        for i in range(n):
            k, nst, _ = V.move(b, st, rng.choice('UDLR'))
            if k == 'win': ok += 1; break
            if k == 'move': st = nst
    return ok / tries

def rg(b, tries=2000, n=100, seed=1):
    rng = random.Random(seed); ok = 0
    for _ in range(tries):
        st = (b.S, 0)
        for i in range(n):
            k, nst = Gr.move(b, st, rng.choice('UDLR'))
            if k == 'win': ok += 1; break
            if k == 'seen': st = (b.S, 0)
            elif k == 'move': st = nst
    return ok / tries

for b in V.BOARDS: print(f'veil  {b.name}: {rv(b):.1%} of random tries of 100 swipes come through')
for b in Gr.BOARDS: print(f'eye   {b.name}: {rg(b):.1%} of random tries of 100 swipes come through')
