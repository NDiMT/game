"""One picture for every thing of game/items.gd, every skill, every class. add(id)(function of an Icon). See sheet.py for looking at them."""
import numpy as np
from parts import *
ALL = {}
def add(name):
    def f(g): ALL[name] = g; return g
    return f
P = lambda *a: [(a[k], a[k + 1]) for k in range(0, len(a), 2)]

# ------------------------------------------------------------------ KNIGHT, upgrades
@add("wave")
def _(i):
    for k, r in ((0, 10), (1, 13), (2, 16)): a = np.linspace(-1.05, .95, 7); i.streak([(11 + k * 5 + np.cos(t) * r * .62, 21 + np.sin(t) * r) for t in a], 1.0 + .75 * k, "ghost" if k < 2 else "holy")
    sword(i, 3, 34, 19, 9, 1.9)
@add("whirl")
def _(i):
    a = np.linspace(2.4, -3.1, 16); i.streak([(20 + np.cos(t) * 15.5, 20 + np.sin(t) * 15.5) for t in a], [.1, 1.2, 2.8], "holy"); a = np.linspace(1.9, -2.4, 14); i.streak([(20 + np.cos(t) * 10.5, 20 + np.sin(t) * 10.5) for t in a], [.1, .6, 1.4], "ember")
    sword(i, 24, 25, 4.5, 14, 1.9, hilt="gold")
@add("echo")
def _(i):
    sword(i, 6, 36, 27, 4, 2.1)
    for k in (1, 2): u = np.array([21, -32]) / 38.3; p = np.array([6 + 7.2 * k, 36.]); i.streak([p + u * 12, p + u * 25, p + u * 37], [1.9 - k * .5, 1.9 - k * .5, .2], "ghost", 2.6); i.streak([p + u * 10 + (-4, -2.6), p + u * 10 + (4, 2.6)], .9 - k * .2, "ghost", 2)
@add("ricochet")
def _(i):
    i.streak(P(2, 5, 15, 13), [.2, 1.3], "holy"); i.streak(P(15, 13, 31, 4), 1., "holy"); i.streak(P(31, 4, 25, 20), [1, 1.4], "holy")
    for x, y in ((15.5, 13), (31.5, 5)): i.dots([(x + dx, y + dy) for dx, dy in ((-2.6, 1.6), (2.4, 2.6), (-.6, -3), (3, -1.6))], .55, "fire")
    shield(i, 21, 26, 11.5)
@add("saw")
def _(i):
    for k in range(14): a = k * 6.283 / 14; b = a + .34; i.poly([(20 + np.cos(a) * 11.5, 21 + np.sin(a) * 11.5), (20 + np.cos(b) * 17.4, 21 + np.sin(b) * 17.4), (20 + np.cos(a + .45) * 11.5, 21 + np.sin(a + .45) * 11.5)], "steel", 0, 1.2, 1.4)
    shield(i, 20, 21, 12, wood="darkwood", rim="steel", boss="rust"); i.dots(P(37, 30, 34.6, 35, 38, 36, 31, 37.6), .6, "fire"); i.streak(P(30, 33, 38.6, 38), [1.2, .2], "fire")
@add("mirror")
def _(i):
    i.poly(i.smooth(P(8, 6, 20, 3, 32, 6, 32.4, 20, 27, 31, 20, 36.6, 13, 31, 7.6, 20)), "gold", 0, 2, 2.4); i.poly(i.smooth(P(10.6, 8.6, 20, 6.2, 29.4, 8.6, 29.6, 20, 25, 29, 20, 33, 15, 29, 10.4, 20)), "steel", 2.4, .9, 3, curve=.2, tint=.02)
    i.line(13, 24, 24, 9, .9, .3); i.line(17, 27, 28, 12, .45, .26); arrow(i, 21, 21, 38, 5, s=.9, z=5); i.shine(22, 20, 6, "holy", .8); i.dots(P(18, 17, 26, 24, 20, 25), .6, "holy")
@add("embered")
def _(i):
    shield(i, 20, 23, 14, wood="darkwood", rim="iron", boss="rust")
    for k, a in enumerate((-2.35, -1.96, -1.57, -1.18, -.79)):
        x, y = 20 + np.cos(a) * 13.4, 23 + np.sin(a) * 13.4; hot = k in (1, 2); i.streak([(x - np.cos(a) * 3, y - np.sin(a) * 3), (x + np.cos(a) * 4, y + np.sin(a) * 4)], 1.7, "fire" if hot else "ghost", 7) if hot else i.dent(x, y, 1.8, 1, 1)
        if hot: i.shine(x, y, 7, "fire", .8)
@add("knell")
def _(i):
    for r, w in ((13.5, 1.), (17.2, .7)): i.streak([(20 + np.cos(t) * r, 20 + np.sin(t) * r) for t in np.linspace(-.7, .7, 7)], [.2, w * 1.5, .2], "holy"); i.streak([(20 + np.cos(t) * r, 20 + np.sin(t) * r) for t in np.linspace(2.44, 3.84, 7)], [.2, w * 1.5, .2], "holy")
    shield(i, 20, 21, 10.4, wood="red", rim="steel", boss="gold"); sword(i, 33, 1, 22, 17, 1.7, z=9); i.dots(P(21, 13, 26, 18, 17, 15), .7, "fire")
@add("quake")
def _(i):
    i.poly(P(1, 30, 7, 27, 33, 27, 39, 31, 34, 37, 20, 39, 6, 37), "stone", 0, 1.6, 2)
    for p in (P(18, 28, 12, 31, 7, 30, 3, 34), P(20, 28, 21, 33, 17, 38), P(23, 28, 30, 31, 36, 30), P(28, 30, 30, 36)): i.streak(p, [.9, .8, .3], "fire")
    i.ring(20, 29, 17, .7, "stone", .34, 1.5, tint=.2); boot(i, 13, 29, 1.06, "steel", "iron", 4, True)
@add("drag")
def _(i):
    chain(i, P(3, 4, 9, 10, 17, 13, 22, 20), 1.7); i.path(P(22, 20, 25, 27, 22, 34, 14, 35, 9.6, 30.6), [1.9, 2., 2.1, 1.6, .5], "steel", 1.5); i.poly(P(7.6, 33.6, 9.2, 27, 13.6, 32), "steel", 1.6, 1, 1.2); i.ring(21.6, 19.4, 2.2, .8, "rust", z=3)
    for x, y, a in ((35, 10, 2.6), (37, 24, 3.3), (30, 3, 2.0)): i.streak([(x, y), (x + np.cos(a) * 9, y + np.sin(a) * 6)], [.2, 1.3], "ghost")
@add("again")
def _(i):
    skull(i, 21, 27, 8.6, "oldbone", turn=.5); boot(i, 8, 21, .92, "steel", "iron", 9, True); i.line(20, 21, 16, 27, .4, -.5); i.line(20, 21, 23, 25, .4, -.5)
    a = np.linspace(.5, -2.2, 9); i.streak([(27 + np.cos(t) * 9, 13 + np.sin(t) * 9) for t in a], [.4, 1.4, 1.2], "holy"); i.poly(P(15.5, 5.5, 23.5, 1.6, 23.5, 9), "gold", 12, .8, .9)
@add("ram")
def _(i):
    i.blob(P(5, 28, 7, 15, 17, 8, 28, 11, 34, 21, 34, 30, 24, 27, 14, 29), "steel", z=0, h=5, bevel=8, curve=.5)
    for y in (0, 5, 10): i.path(P(6 + y * .1, 28 + y * .75, 18, 23.6 + y, 34.6, 30 + y * .6), [1.3, 1.8, 1.3], "iron", 3.4 - y * .1); 
    for x, y, a, l in ((12, 13, -2.1, 11), (20, 10, -1.55, 10), (28, 13, -.95, 11)): i.poly([(x + np.cos(a + 1.57) * 2.4, y + np.sin(a + 1.57) * 2.4), (x + np.cos(a) * l, y + np.sin(a) * l), (x - np.cos(a + 1.57) * 2.4, y - np.sin(a + 1.57) * 2.4)], "gold", 4, 1.6, 2)
    for p in P(9, 26, 20, 21, 31, 26): i.ball(*p, 1.2, "brass", 6)
@add("brace")
def _(i):
    for k in range(4): y = 32 - k * 6; w = 14 - k * 1.7; i.path(P(20 - w, y - 3, 20, y + 3.2, 20 + w, y - 3), [2.2, 3.3, 2.2], "steel", k * .9, tint=-.03 * (3 - k))
    i.path(P(8.8, 9.4, 20, 14.6, 31.2, 9.4), [1.1, 1.3, 1.1], "gold", 5); i.path(P(6, 33, 3, 37), [2, 1], "iron"); i.path(P(34, 33, 37, 37), [2, 1], "iron")
    for x, y in P(12, 32.6, 28, 32.6, 13.4, 21.2, 26.6, 21.2): i.ball(x, y, 1.15, "brass", 6)
    i.ball(20, 8, 9.4, "ink", -4, 1, .3)
@add("twice")
def _(i):
    def foot(x, y, z, t):
        i.path([(x + 3.4, y - 20), (x + 3.6, y - 9)], [2.3, 1.7], "bone", z, tint=t); i.path([(x + 6.8, y - 20), (x + 6.4, y - 9)], [1.1, .9], "bone", z - .3, tint=t); i.ball(x + 4.6, y - 7.2, 3.3, "bone", z + .3, 1.1, .9, tint=t); i.ball(x + 1.6, y - 3, 3.1, "bone", z, 1, .9, tint=t)
        for k in range(4): j = [(x + 6.6, y - 6 + k * .7), (x + 12 + k * .3, y - 4.6 + k * 1.15), (x + 16.4 - k * .4, y - 3 + k * .95), (x + 19.4 - k * 1.1, y - 1.6 + k * .55)]; [i.cap(*j[m], *j[m + 1], 1.15, 1., "bone", z + k * .5, tint=t) for m in range(3)]; [i.ball(*j[m], 1.25, "bone", z + k * .5, tint=t) for m in (1, 2)]
    foot(1, 22, 0, -.14); foot(17, 37, 6, 0)
    for y, a, b in ((28, 1, 11), (32, 3, 14), (36, 1, 12), (8, 21, 33), (13, 23, 37)): i.streak(P(a, y, b, y), [.1, .8], "ghost")
# ------------------------------------------------------------------ RANGER, upgrades
@add("split")
def _(i):
    arrow(i, 2, 37, 24, 15, s=1.2)
    for p in (P(15, 20, 20, 12, 21, 1, 24.4, 11, 22, 17), P(19, 25, 27, 20, 39, 19, 29, 23.6, 23, 26), P(18, 19, 26, 11, 38, 2, 30, 13.6, 22, 23)): i.poly(p, "wood", 3, 1.3, 1.3)
    for a, b in (((21, 2), (22, 13)), ((37, 3), (24, 17)), ((38, 19.4), (26, 22))): i.line(*a, *b, .4, .22)
    i.poly(P(19, 1, 22, -1, 23.6, 5, 20, 5), "steel", 5, 1, 1); i.poly(P(34, 2, 39.6, .4, 37.6, 6, 34.6, 5.4), "steel", 5, 1, 1); i.poly(P(35, 17, 40, 19.4, 35, 21.6), "steel", 5, 1, 1); i.dots(P(12, 13, 30, 29, 28, 5, 9, 21, 34, 13), .7, "holy")
@add("thread")
def _(i):
    i.path(P(3, 9, 12, 4, 20, 9, 13, 16, 6, 21, 12, 30, 25, 29), .75, "red", 0); i.poly(P(6, 35.6, 34, 5, 35.6, 3.6, 34.8, 6, 9.4, 38), "steel", 1, 1.3, 1.4); i.ring(9.6, 33.4, 2.5, 1.0, "steel", .6, 1.6, turn=-47)
    i.path(P(3, 9, 12, 4, 20, 9), .75, "red", 0); i.path(P(12, 30, 25, 29, 33, 24, 36, 33), .75, "red", 3); i.shine(34, 5, 5, "holy", .9)
@add("mark")
def _(i):
    i.shine(17, 25, 15, "fire", .8); skull(i, 17, 24, 9.5, "bone", eye="fire")
    for x, y, a, b in ((36, 8, 22, 21), (27, 2, 18, 17), (38, 20, 25, 27)): arrow(i, x, y, a, b, s=.85, z=9, vane="red")
    i.streak(P(8, 15, 2, 9), [1.2, .1], "fire"); i.streak(P(6, 25, 1, 26), [1.2, .1], "fire"); i.streak(P(9, 34, 4, 38), [1.2, .1], "fire")
@add("web")
def _(i):
    web(i, 20, 19, 19); i.ball(21, 24, 5, "black", 3, .85, 1.1); i.ball(21, 17.6, 2.9, "black", 3.4); i.poly(P(19, 21.4, 23, 21.4, 21, 24, 23, 26.6, 19, 26.6, 21, 24), "blood", 9, .5, .5)
    for k in (-1, 1):
        for a, b, c, d in ((3, 15, 8, 9), (4, 18, 11, 16), (4, 20, 11, 24), (3, 23, 8, 32)): i.path([(21 + k * 1.6, 18.4), (21 + k * a * 1.4, b - 2), (21 + k * c, d)], [.95, .85, .45], "black", 3)
    i.dots(P(20, 17, 22, 17), .5, "blood")
@add("spring")
def _(i):
    i.shine(21, 11, 14, "fire", .9); i.flame(21, 16, 14, 6, "fire")
    for k in range(6): y = 34 - k * 3.3; i.path(P(11, y, 20, y + 2.2, 31, y - 1.8), [1.2, 1.45, 1.2], "steel", 2 + .1 * k); i.path(P(31, y - 1.8, 20, y - 3.4, 11, y - 3.3), [1.1, 1., 1.1], "iron", -1)
    i.poly(P(7, 34, 35, 34, 36, 38.6, 6, 38.6), "darkwood", 0, 1.4, 1.2); i.poly(P(11, 14.6, 31, 13, 31, 15.6, 11, 17), "rust", 5, 1, 1); i.dots(P(7, 8, 34, 6, 12, 3, 36, 14, 5, 15), .7, "fire")
@add("triplets")
def _(i): snare(i, 12, 12, .56, -30); snare(i, 28, 20, .56, 0); snare(i, 13, 31, .60, 30)
@add("weather")
def _(i):
    for x, y in P(9, 17, 17, 21, 25, 17, 33, 21, 13, 30, 29, 29): arrow(i, x + 2, y - 4, x - 1.4, y + 12, s=.62, vane="grey")
    for x, y, r in ((10, 11, 6.4), (18, 7.5, 7.4), (27, 9, 7), (33, 12.6, 5.2), (21, 13, 6.4)): i.ball(x, y, r, "grey", 5, 1.1, .85)
    i.bolt(24, 17, 20, 33, .9, "spark", 2.6)
@add("hail")
def _(i):
    for x, y, h, w, t in ((10, 16, 10, 3.6, 170), (21, 14, 14, 4.4, 184), (31, 17, 10, 3.6, 192)): crystal(i, x, y - 8, h, w, t)
    for x, y in ((12, 38), (28, 36)): arrow(i, x + 3, y - 22, x, y, head="ice", vane="frost", s=.95, z=5)
    crystal(i, 20, 38, 9, 3, 6, z=2); crystal(i, 36, 38, 7, 2.4, 14, z=2); crystal(i, 4, 38, 7, 2.4, -14, z=2); i.shine(20, 20, 12, "frost", .3)
@add("allatonce")
def _(i):
    for a in (-1.02, -.52, 0, .52, 1.02): d = np.array([np.sin(a), -np.cos(a)]); p = np.array([20, 41.]); arrow(i, *(p + d * 11), *(p + d * 37), s=.86, z=2 - abs(a), vane="green")
    i.ball(20, 36, 4, "leather", 4, 1.3, .8); i.path(P(15, 36, 20, 38, 25, 36), 1., "brass", 7)
@add("ghost")
def _(i):
    i.blob(P(20, 2, 30, 8, 33, 20, 36, 31, 38, 38, 27, 36, 20, 39, 13, 36, 2, 38, 4, 31, 7, 20, 10, 8), "green", z=0, h=5, bevel=8, curve=.5); i.blob(P(20, 7.4, 26.4, 12, 26.6, 20, 20, 26, 13.4, 20, 13.6, 12), "ink", z=5, h=-1.5, bevel=2, over=True)
    for p in (P(11, 24, 8, 36), P(20, 28, 20, 38), P(29, 24, 32, 36), P(15, 28, 14, 37), P(25, 28, 26, 37)): i.line(*p[0], *p[1], .55, -.2)
    i.path(P(13.4, 12, 14.4, 23, 20, 27, 25.6, 23, 26.6, 12), .8, "brass", 5); i.streak(P(1, 25, 9, 22, 17, 25), [.1, .8, .1], "soul"); i.streak(P(38, 14, 32, 17, 25, 15), [.1, .8, .1], "soul"); i.dots(P(16.6, 16, 23.4, 16), .5, "soul")
@add("parting")
def _(i):
    for a, x in ((-.42, 14), (0, 20), (.42, 26)): d = np.array([np.sin(a), -np.cos(a)]); p = np.array([x, 24.]); arrow(i, *(p + d * -6), *(p + d * 21), s=.85, vane="cream")
    i.poly(P(5, 22, 35, 22, 35, 38, 5, 38), "red", 4, 1.6, 1.6); i.poly(P(3.6, 18.6, 36.4, 18.6, 36.4, 24, 3.6, 24), "red", 5.4, 1.4, 1.4, tint=.08); i.poly(P(17.6, 18.6, 22.4, 18.6, 22.4, 38, 17.6, 38), "gold", 6.6, .7, .8)
    for k in (-1, 1): i.path([(20, 19), (20 + k * 6, 13.6), (20 + k * 8.6, 17), (20 + k * 2, 19.4)], [1.3, 1.6, 1.4, .8], "gold", 8)
    i.ball(20, 19, 1.9, "gold", 9)
@add("nails")
def _(i):
    def nail(x, y, a, l, z):
        c, q = np.cos(a), np.sin(a); i.poly([(x - q * 1.3, y + c * 1.3), (x + c * l, y + q * l), (x + q * 1.3, y - c * 1.3)], "iron", z, 1.3, 1.1, tint=.05); i.ball(x, y, 3., "iron", z + .8, .5, 1, turn=np.degrees(a), tint=.1)
    for x, y, a, l, z in ((8, 8, .9, 17, 0), (30, 5, 1.9, 18, 1), (36, 17, 2.6, 19, 2), (4, 25, -.15, 18, 3), (12, 36, -.75, 21, 5), (33, 36, -2.1, 18, 4)): nail(x, y, a, l, z)
    i.ball(24, 33, 2.4, "blood", 0, 1.5, .5); i.ball(18, 38, 1.2, "blood", 0, 1.4, .6)
# ------------------------------------------------------------------ MAGE, upgrades
@add("fork")
def _(i):
    i.shine(12, 27, 12, "spark", .8); i.bolt(2, 38, 17, 23, 2.0, "spark", 1.4, 3); i.bolt(17, 23, 38, 3, 1.6, "spark", 2.4, 5); i.bolt(17, 23, 19, 2, 1.0, "spark", 1.9, 4); i.bolt(17, 23, 39, 24, 1.0, "spark", 1.9, 4); i.streak(P(15, 25, 19, 21), 2.6, "spark"); i.dots(P(26, 30, 11, 14, 33, 15, 28, 7), .6, "spark")
@add("jolt")
def _(i):
    for x, y in ((8, 9), (32, 31)):
        i.ball(x, y, 6.6, "bronze"); i.ring(x, y, 6.4, .8, "brass", .4, 3, turn=-40); i.shine(x, y, 9, "spark", .5)
        for k in range(3): i.path([(x - 5 + k * 1.4, y - 5.4 + k * 2.6), (x + k, y - 1 + k * 2.4), (x + 5, y - 3 + k * 2.4)], .7, "rust", 5)
    i.bolt(12, 13, 28, 27, 1.5, "spark", 3.6, 5); i.bolt(9, 16, 25, 33, .8, "spark", 2.6, 6); i.bolt(15, 7, 32, 24, .8, "spark", 2.6, 6)
@add("seeker")
def _(i):
    i.cap(4, 34, 15, 25, 4.2, 4.6, "brass"); i.cap(14, 26, 24, 17.6, 5.2, 5.6, "leather", 1); i.cap(23, 18.6, 31, 11.8, 6.4, 7., "brass", 2)
    for x, y, r in ((14.6, 25.4, 6), (23.6, 18, 6.9), (4.6, 33.4, 5)): i.path([(x - r * .62, y - r * .74), (x + r * .3, y + r * .1 - .2), (x + r * .62, y + r * .74)], .9, "gold", 7)
    i.ball(33, 10, 7.2, "gold", 6, .72, 1, turn=-50, flat=.3); i.ball(33.4, 9.6, 5.6, "glass", 8, .7, 1, turn=-50, flat=.5, over=True); i.shine(34, 9, 7, "spark", 1.); i.dots(P(32, 7.4), .8, "spark")
@add("winter")
def _(i):
    i.shine(20, 24, 18, "frost", .5); skull(i, 20, 17, 10.4, "bone", eye="frost"); i.ring(20, 27, 16.4, 2.1, "ice", .36, 4, 0, 180, front=3); i.ring(20, 27, 16.4, 1.7, "ice", .36, -12, 180, 360)
    for a in np.linspace(6, 174, 7): x, y = 20 + np.cos(np.radians(a)) * 16.6, 27 + np.sin(np.radians(a)) * 6; crystal(i, x, y + 2, 10.5 - 2.5 * abs(a - 90) / 90, 2.4, (x - 20) * 1.6, z=9)
    for x, y in P(4, 8, 35, 6, 37, 18, 2.4, 19): i.dots([(x, y), (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], .5, "frost")
@add("glassware")
def _(i):
    i.blob(P(10, 4, 11, 16, 17.6, 22, 22.4, 22, 29, 16, 30, 4), "ice", z=0, h=4, bevel=5, curve=.4); i.ball(20, 4.4, 10, "ice", 2, 1, .24, flat=.2, tint=.1); i.cap(20, 22, 20, 33, 1.5, 1.2, "ice"); i.ball(20, 26, 2.4, "ice", 1, 1, .8); i.ball(20, 35, 8.4, "ice", 0, 1, .34)
    i.clear(P(24, 1, 26, 8, 23, 11, 29, 17, 33, 1)); 
    for p in (P(30, 5, 36, 2, 34, 9), P(31, 13, 38, 12, 34, 19), P(27, 10, 30, 8, 30, 13), P(4, 26, 9, 24, 8, 30), P(33, 25, 36, 22, 37, 28)): i.poly(p, "ice", 3, 1, 1)
    i.line(23, 11, 17, 14, .35, -.4); i.line(17, 14, 19, 19, .35, -.4); i.line(13.4, 7, 14.6, 15, .7, .35); i.shine(16, 12, 9, "frost", .35)
@add("toss")
def _(i):
    for a, z in ((180, -2), (0, 5)): i.ring(23, 13, 13.6, 2.3, "ice", .52, z, a, a + 180, turn=-28, front=2)
    for t in np.radians(np.arange(0, 360, 45)): u, v = np.cos(t) * 13.6, np.sin(t) * 7; x, y = 23 + u * .88 + v * .47, 13 - u * .47 + v * .88; crystal(i, x, y + 1, 5.4, 1.5, u * 3.4, z=7 if v > 0 else -1)
    i.cap(4, 39, 12, 28, 4.6, 4.2, "leather", 4); i.path(P(6.6, 31.6, 13.6, 34.8), 1.6, "gold", 8); i.ball(14, 25, 4.6, "bone", 5, 1, .9)
    for k in range(4): i.path([(12 + k * 2.4, 23.4 + k * .8), (14 + k * 2.5, 18.6 + k * 1.2), (17 + k * 2., 19.4 + k * 1.5)], [1.3, 1.2, 1.], "bone", 9)
    i.shine(23, 13, 14, "frost", .25)
@add("carpet")
def _(i):
    i.poly(P(2, 30, 30, 22, 39, 30, 12, 39), "red", 0, 1, 1); i.poly(P(5.6, 30.4, 28.6, 24, 35, 29.8, 12.6, 36.8), "gold", 1.1, .1, .4); i.poly(P(8, 30.6, 28, 25, 32.4, 29.6, 13, 35), "red", 1.4, .1, .4, tint=-.06); i.poly(P(14, 31, 20, 28.4, 27, 29, 20, 32), "gold", 1.7, .1, .4)
    i.cap(7, 30, 30, 23, 4.4, 4.4, "red", 3, tint=.02); i.ring(6.6, 30, 2.8, .7, "gold", z=7); i.ring(6.6, 30, 1, .6, "gold", z=7); 
    for a, b in ((14, 23.8), (22, 21.4)): i.line(a, b, a + 2.6, b + 8, .7, .22)
    for x, y, h in ((12, 25, 14), (19, 24, 19), (27, 22, 15), (34, 28, 10)): i.flame(x, y, h, lean=1)
    i.lamp(20, 18, 8, "ff9040", 1, 18)
@add("litter")
def _(i):
    for x, y, r in ((29, 9, 5), (12, 17, 5.6), (28, 29, 6.4)):
        i.shine(x, y, r * 1.9, "fire", .8); i.streak([(x - r * 2.2, y + r * 1.5), (x - r * 1.1, y + r * 1.), (x, y)], [.2, r * .55, r * .95], "fire"); i.streak([(x - r * 1.9, y + r * .2), (x - r * .6, y + r * .1)], [.1, r * .5], "ember"); i.streak([(x - r * .8, y + r * 2.1), (x, y + r * .8)], [.1, r * .45], "ember"); i.light(r - np.hypot(i.X - x, i.Y - y), "fire", r * .8)
@add("breath")
def _(i):
    i.shine(20, 19, 15, "fire", .9); i.light(5.4 - np.hypot(i.X - 20, (i.Y - 20) / 1.25), "fire", 5); i.path(P(20, 2, 20.4, 18, 20, 37), [2, 1.6, 1.8], "bone", -3)
    for k in range(5):
        y, w = 8 + k * 5.4, (8.5, 12, 13.6, 13, 10)[k]
        for q in (-1, 1): i.path([(20, y - 1), (20 + q * w * .72, y - 1.8), (20 + q * w, y + 3), (20 + q * w * .74, y + 7), (20 + q * 2.8, y + 6.4 - (k > 3) * 3)], [1.1, 1.45, 1.5, 1.3, .9], "bone", 2)
    i.poly(P(18, 9, 22, 9, 21.6, 27, 20, 31, 18.4, 27), "bone", 5, 1, 1); i.lamp(20, 20, 3, "ff9040", 1.2, 14)
    i.G = [g for g in i.G if g[0] == "add"]; i.dots(P(15, 15, 25, 15, 14, 21, 26, 21, 16, 26.6, 24, 26.6), 1.1, "fire"); i.dots(P(12, 15.6, 28, 15.6, 15.6, 10, 24.4, 10), .7, "ember")
@add("blink")
def _(i):
    for k in range(4):
        if k != 2: x, y = 1 + k * 9, 38 - k * 8; i.poly([(x, y + 1), (x + 11, y + 1), (x + 11, y - 5.6), (x, y - 5.6)], "stone", 0, 1.8, 1.4); i.line(x + 1, y - 5, x + 10, y - 5, .5, .2); i.line(x + 3 + k, y - 3, x + 5, y + 1, .35, -.3)
    for x, y in ((21, 21), (24, 18), (27, 22), (23, 24), (28, 18), (25, 26), (19.6, 17)): i.dots([(x, y)], .9, "spark")
    i.streak(P(9, 24, 14, 5, 27, 5), [.4, 2.2, 1], "spark"); i.poly(P(26, .6, 34, 5.4, 26, 10.6), "ice", 2, 1.2, 1.2); i.shine(33, 8, 9, "spark", .6); i.shine(8, 27, 7, "spark", .7)
@add("decoy")
def _(i):
    i.poly(P(24, 22, 36, 37, 33, 38, 21, 26), "darkwood", -2, 1, 1); i.poly(P(13, 15, 27, 15, 32, 37, 8, 37), "crust", 0, .8, .7); i.poly(P(15, 17, 25, 17, 29, 35, 11, 35), "blue", 1, .2, .5); i.poly(P(5, 15.6, 35, 14, 34, 11.6, 26, 10.6, 21, 0.6, 14, 11, 6, 13), "crust", 2, .8, .7); i.poly(P(9, 13.6, 31, 12.6, 24.6, 11.4, 20.6, 3.4, 15.6, 12), "blue", 3, .2, .5)
    i.ball(20, 18, 4.4, "paper", 3, 1, 1, flat=.2); i.dots(P(18.4, 17.6, 21.8, 17.6), .7, "ember"); i.path(P(26, 4, 30, 1, 34, 3), .5, "rope", 3); i.dots(P(35, 3), 1, "fire"); i.shine(35, 3, 6, "fire", 1); i.line(17.6, 20.6, 22.4, 20.6, .4, -.4)
@add("coldfeet")
def _(i):
    i.poly(P(3, 14, 30, 9, 37, 15, 37, 33, 12, 39, 3, 32), "ice", 0, 2.4, 2.4, tint=-.12); i.path([(14, 1), (14.6, 13)], [2.3, 1.8], "bone", 4); i.path([(18, 1), (17.6, 13)], [1.1, .9], "bone", 4); i.ball(16, 16, 3.4, "bone", 5); i.ball(12.6, 21, 3.3, "bone", 5)
    for k in range(4): j = [(17.6, 17.6 + k * .8), (23.6 + k * .3, 19.4 + k * 1.5), (28 - k * .4, 21 + k * 1.4), (31 - k * 1.2, 22.8 + k * 1.1)]; [i.cap(*j[m], *j[m + 1], 1.15, 1., "bone", 5 + k * .5) for m in range(3)]
    i.shine(22, 24, 15, "frost", .55); crystal(i, 6, 39, 11, 2.6, -12, z=8); crystal(i, 34, 39, 13, 3, 10, z=8); crystal(i, 25, 39.4, 7, 2.2, 3, z=9); i.line(6, 16, 8, 29, .7, .3); i.line(30, 11, 35, 15.6, .5, .3)
# ------------------------------------------------------------------ CLERIC, upgrades
@add("embers")
def _(i):
    for p, r in ((P(20, 20, 10, 13, 13, 5, 5, 1), [2, 4, 3.4, 1]), (P(20, 20, 29, 12, 25, 4, 34, 0), [2, 4.2, 3.6, 1])): smoke(i, p, r, "grey", -6)
    censer(i, 20, 28, 1.02); i.dots(P(8, 24, 33, 22, 5, 16, 36, 14, 12, 18, 30, 30, 9, 33, 35, 34, 28, 8, 11, 8), .8, "fire")
@add("guided")
def _(i):
    for p in (P(3, 36, 5, 20, 16, 14, 26, 14), P(12, 39, 17, 27, 27, 25, 30, 18), P(2, 22, 7, 8, 20, 4, 28, 10)): i.streak(p, [.2, .9, 1.9], "fire")
    i.shine(31, 13, 11, "holy", 1); i.poly([(31 + np.cos(a) * r, 13 + np.sin(a) * r) for a, r in zip(np.arange(0, 6.28, .3927) - .39, [8.6, 2.6] * 8)], "gold", 3, 1.6, 2); i.ball(31, 13, 2.8, "blood", 4); i.dots(P(31, 13), .9, "holy")
@add("incense")
def _(i):
    smoke(i, P(15, 18, 10, 12, 16, 7, 11, 1), [.5, 1.6, 1.9, .8], "wool", -2); smoke(i, P(25, 16, 30, 10, 24, 6, 29, 0), [.5, 1.6, 1.9, .8], "wool", -2)
    for a, x in ((-.3, 15), (0, 20), (.24, 25)): i.cap(20 + (x - 20) * .5, 31, x + a * 6, 14 + abs(a) * 8, .7, .55, "red", 1); i.dots([(x + a * 6, 13.4 + abs(a) * 8)], .9, "fire"); i.shine(x + a * 6, 13.4 + abs(a) * 8, 4, "fire", .7)
    i.blob(P(6, 27, 8, 34, 14, 37.6, 26, 37.6, 32, 34, 34, 27), "bronze", z=2, h=4, bevel=5, curve=.4); i.ball(20, 27, 14, "bronze", 3, 1, .24, flat=.2, tint=.1); i.ball(20, 27.2, 12, "grey", 4, 1, .2, flat=.2, over=True); [i.ball(x, 36.8, 2, "bronze", 6) for x in (11, 29)]; i.path(P(9, 32, 20, 35, 31, 32), .7, "gold", 7)
@add("housecall")
def _(i):
    i.streak([(20 + np.cos(a) * 17.6, 25 + np.sin(a) * 6.6 + 7) for a in np.linspace(0, 6.283, 28)], 1.3, "holy"); i.shine(20, 30, 17, "holy", .4)
    i.path(P(13.6, 14, 15, 7, 25, 7, 26.4, 14), 1.5, "darkwood", 0); i.blob(P(6, 32, 7, 18, 11, 13, 29, 13, 33, 18, 34, 32, 30, 34.4, 10, 34.4), "leather", z=0, h=4.6, bevel=5, curve=.4); i.path(P(7.6, 17.4, 20, 15.6, 32.4, 17.4), 1.1, "brass", 5); i.ball(20, 16.4, 1.9, "gold", 6)
    i.poly(P(18, 20, 22, 20, 22, 23.4, 25.6, 23.4, 25.6, 27, 22, 27, 22, 30.6, 18, 30.6, 18, 27, 14.4, 27, 14.4, 23.4, 18, 23.4), "cream", 6, .8, .9)
@add("amen")
def _(i):
    for a in np.linspace(-2.75, -.39, 9): i.streak([(20 + np.cos(a) * 11, 19 + np.sin(a) * 11), (20 + np.cos(a) * 19.6, 19 + np.sin(a) * 19)], [1.2, .2], "holy")
    i.shine(20, 14, 14, "holy", .8)
    for q, z in ((1, 0), (-1, 1)):
        for k in range(4): i.path([(20 + q * (1.2 + k * 1.1), 25 - k * .4), (20 + q * (1 + k * 1.2), 15 + k * 1.1), (20 + q * (.6 + k * .7), 6.6 + k * 2)], [1.3, 1.2, .9], "bone", z + 3 - k * .7); i.ball(20 + q * (1 + k * 1.2), 15 + k * 1.1, 1.5, "bone", z + 3.4 - k * .7)
        i.path([(20 + q * 2, 27), (20 + q * 5, 22), (20 + q * 2.8, 17)], [1.4, 1.4, 1.], "bone", 4); i.poly([(20 + q * .4, 27), (20 + q * 6.4, 26), (20 + q * 12, 38.6), (20 + q * 2, 38.6)], "cream", 3, 2.6, 3); i.path([(20 + q * 1, 28.4), (20 + q * 6.8, 27)], 1.3, "gold", 7)
@add("rising")
def _(i):
    i.shine(20, 21, 19, "holy", .7); i.light(np.where(i.Y < 27, 12.6 - np.hypot(i.X - 20, i.Y - 25), -1), "holy", 12)
    for a in np.linspace(-3.0, -.14, 9): i.streak([(20 + np.cos(a) * 14, 25 + np.sin(a) * 14), (20 + np.cos(a) * 19.4, 25 + np.sin(a) * 19.4)], [1.1, .3], "holy")
    skull(i, 20, 21, 7.6, "bone", eye="holy", jaw=False); g = i.G; i.G = [g[0]] + g[2:]; i.ball(20, 23, 12, "gold", -8, flat=.1, tint=.2); i.poly(P(1, 29, 39, 29, 39, 37, 1, 37), "dirt", 6, 2, 2.4); i.ring(20, 30, 14, .9, "gold", .2, 9); [i.ball(x, y, 1.6, "stone", 8, 1.3, .8) for x, y in P(6, 32, 33, 34, 14, 35, 26, 32)]
@add("nightlight")
def _(i):
    i.shine(20, 22, 19, "holy", .6); i.ring(20, 6, 4, .9, "iron"); i.poly(P(12, 13, 20, 7, 28, 13), "iron", 2, 2, 2.4); i.poly(P(12.6, 14, 27.4, 14, 29, 33, 11, 33), "glass", -1, 1.4, 2, tint=-.1); i.poly(P(9, 32.6, 31, 32.6, 32, 37, 8, 37), "iron", 2, 1.6, 1.4)
    for x, d in ((12, -1), (20, 0), (28, 1)): i.cap(x, 14, x + d, 33, .9, .9, "iron", 3 if d else -3)
    i.path(P(11.6, 13.8, 28.4, 13.8), 1.1, "brass", 4); candle(i, 20, 33, 7, 2.4, z=1, s=.9); i.lamp(20, 24, 7, "ffc070", 1, 18)
@add("verdict")
def _(i):
    i.shine(29, 31, 12, "holy", .9); i.cap(2, 6, 18, 20, 1.9, 2.2, "wood"); [i.line(4 + k * 4, 6 + k * 3.6, 6 + k * 4, 5.4 + k * 3.6, .4, -.25) for k in range(3)]
    i.poly(P(10, 25.4, 23.4, 10, 33, 18.4, 19.6, 33.8), "darkwood", 2, 4, 5, curve=.4); i.path(P(10.4, 25.4, 19.8, 33.6), 2.5, "gold", 5); i.path(P(23.2, 10.6, 32.8, 18.8), 2.5, "gold", 5); i.path(P(15, 19.6, 24.6, 28), 1.4, "brass", 6)
    i.poly(P(21, 35, 39, 35, 40, 39.6, 20, 39.6), "darkwood", 0, 1.6, 1.4)
    for a in (-.95, -.5, -.05, 3.5): i.streak([(29 + np.cos(a) * 3, 32 + np.sin(a) * 3), (29 + np.cos(a) * 11, 32 + np.sin(a) * 10)], [1.5, .2], "holy")
@add("warmth")
def _(i):
    i.shine(20, 19, 19, "holy", .8); i.blob(P(20, 34, 7, 22, 5, 13, 10, 7, 17, 8, 20, 13, 23, 8, 30, 7, 35, 13, 33, 22), "gold", z=0, h=5, bevel=8, curve=.4); i.flame(20, 26, 14, 5.4, "fire"); i.lamp(20, 18, 8, "ffb050", 1, 14)
    for a in np.linspace(0, 6.283, 13)[:-1]: i.streak([(20 + np.cos(a) * 16.5, 19 + np.sin(a) * 16.5), (20 + np.cos(a) * 19.6, 19 + np.sin(a) * 19.6)], [.9, .3], "holy")
@add("mercy")
def _(i):
    hand(i, 21, 33, 1.5, spread=1.2); i.poly(P(12, 32, 30, 32, 33, 40, 9, 40), "cream", 6, 3, 3.4); i.path(P(12, 32.6, 21, 34.6, 30, 32.6), 1.3, "gold", 9); i.shine(20.6, 21, 13, "holy", .9); i.light(3.8 - np.hypot(i.X - 20.6, i.Y - 24.6), "holy", 3.4)
    for x, y in P(4, 8, 37, 24, 4, 27): i.dots([(x, y), (x - 1.2, y), (x + 1.2, y), (x, y - 1.2), (x, y + 1.2)], .6, "holy")
@add("lefton")
def _(i):
    i.blob(P(3, 23, 9, 21, 12, 24, 22, 23, 32, 25, 36, 30, 28, 36, 16, 37, 9, 33), "brass", z=0, h=5, bevel=6, curve=.4); i.ring(33, 29.4, 5, 1.2, "brass", .9, -1); i.ball(20, 25.4, 6, "brass", 3, 1, .5); i.ball(20, 21.8, 1.6, "gold", 5); i.poly(P(13, 36, 27, 36, 29, 39, 11, 39), "brass", 1, 1.4, 1.2); i.path(P(10, 29, 20, 31.4, 30, 29.4), .7, "gold", 6)
    i.flame(5, 22, 17, 5, lean=2); i.lamp(6, 14, 8, "ffa050", 1.2, 20)
@add("halo")
def _(i):
    skull(i, 20, 23, 9.8, "bone"); i.shine(20, 8, 16, "holy", .7); i.streak([(20 + np.cos(a) * 12.5, 8 + np.sin(a) * 4.4) for a in np.linspace(0, 6.283, 28)], 1.6, "holy")
# ------------------------------------------------------------------ KNIGHT, items
@add("sixshields")
def _(i):
    for k, (x, y) in enumerate(P(20, 8, 9, 15, 31, 15, 9, 28, 31, 28, 20, 24)): shield(i, x, y, 8.4 if k < 5 else 10, z=k * 3, wood=("wood", "red", "blue", "green", "cloth", "darkwood")[k], rim="iron" if k < 5 else "steel")
@add("secondsword")
def _(i): sword(i, 6, 37, 32, 3, 2.2, hilt="brass"); sword(i, 34, 37, 8, 3, 2.2, hilt="rust", z=5, mat="steel", grip="red")
@add("heavyheart")
def _(i):
    chain(i, P(20, 0, 20, 8), 1.7, "iron", -1); i.blob(P(20, 38, 6, 25, 3, 14, 9, 7, 16, 8, 20, 13, 24, 8, 31, 7, 37, 14, 34, 25), "iron", z=0, h=7, bevel=11, curve=.5); i.path(P(20, 13, 20.6, 25, 20, 37), 1.2, "rust", 6)
    for x, y in P(10, 12, 7.6, 19, 12, 27, 30, 12, 32.4, 19, 28, 27): i.ball(x, y, 1.3, "brass", 5)
    i.dent(20, 22, 2, 1, 1); i.poly(P(19, 23, 21, 23, 21.8, 28, 18.2, 28), "void", 9, .1, .5); i.line(26, 15, 29, 23, .4, -.35); i.line(29, 23, 26, 27, .4, -.35)
@add("ironjaw")
def _(i):
    i.path(P(4, 7, 5, 20, 11, 30, 20, 34, 29, 30, 35, 20, 36, 7), [2.6, 3.6, 4.4, 5, 4.4, 3.6, 2.6], "iron", 0)
    for k in range(8): a = np.pi * (k + .5) / 8; x, y = 20 - np.cos(a) * 12.4, 14 + np.sin(a) * 13.6; i.poly([(x - 2, y + 1), (x - 1.6, y - 5.6), (x + 1.6, y - 5.6), (x + 2, y + 1)], "tooth" if k not in (2, 6) else "gold", 5, 1.6, 1.6)
    for x, y in P(5.4, 18, 34.6, 18, 13, 32, 27, 32): i.ball(x, y, 1.5, "brass", 6)
    i.ball(4, 6, 3, "rust", 2); i.ball(36, 6, 3, "rust", 2)
@add("grudge")
def _(i):
    i.poly(P(10, 25, 30, 25, 33, 39, 7, 39), "steel", 0, 3.4, 5, curve=.4); i.path(P(8.6, 32, 20, 34.6, 31.4, 32), 1.2, "gold", 6); i.blob(P(8, 26, 7, 13, 11, 8, 29, 8, 33, 13, 32, 26), "steel", z=1, h=4, bevel=5, curve=.4)
    for k in range(4): x = 11.4 + k * 5.8; i.cap(x, 9.4 + abs(k - 1.4) * .8, x, 17, 2.9, 2.9, "steel", 4, tint=-.02 * k); i.ball(x, 9 + abs(k - 1.4) * .8, 3, "steel", 5.4)
    i.path(P(7.4, 19, 13, 23.4, 24, 22), [2.6, 2.9, 2.4], "steel", 7); drop(i, 14, 31, 1.6); i.path(P(12, 13, 13.6, 20, 14, 27), [.9, 1., .7], "blood", 8); drop(i, 25, 27, 1.2, z=9)
@add("nailcrown")
def _(i):
    for a in np.linspace(180, 360, 7): c, q = np.cos(np.radians(a)), np.sin(np.radians(a)); x, y = 20 + c * 14, 24 + q * 5; i.poly([(x - 1.1, y), (x + c * 3, y - 15), (x + 1.1, y)], "iron", -5, 1, 1)
    i.ring(20, 25, 14, 2.2, "rust", .36, 0, front=3)
    for a in np.linspace(12, 168, 6): c, q = np.cos(np.radians(a)), np.sin(np.radians(a)); x, y = 20 + c * 14, 25 + q * 5; i.poly([(x - 1.5, y + 3), (x + c * 3.6, y - 19), (x + 1.5, y + 3)], "steel", 4, 1.4, 1.4); i.ball(x - c * .4, y + 3.4, 2.2, "iron", 5, 1, .6)
    drop(i, 12, 35, 1.5); drop(i, 27, 36.4, 1.3)
@add("hood")
def _(i):
    i.blob(P(20, 1, 29, 7, 31, 19, 35, 31, 37, 38, 20, 40, 3, 38, 5, 31, 9, 19, 11, 7), "black", z=0, h=7, bevel=10, curve=.5, tint=.1)
    for q in (-1, 1): i.poly([(20 + q * 2.6, 17.4), (20 + q * 8, 15), (20 + q * 8.4, 18.6), (20 + q * 4, 20)], "void", 9, .1, .5); i.dots([(20 + q * 5.6, 17.6)], .75, "ember"); i.shine(20 + q * 5.6, 17.6, 4, "ember", .8)
    for p in (P(20, 21, 20, 37), P(10, 24, 7, 36), P(30, 24, 33, 36), P(15, 26, 14, 38), P(25, 26, 26, 38), P(20, 3, 20, 12)): i.line(*p[0], *p[1], .5, -.16)
    for k in range(4): i.line(18.4, 24 + k * 3.4, 21.6, 24.6 + k * 3.4, .35, .3)
@add("temper")
def _(i):
    i.flame(20, 15, 15, 7, lean=2); i.blob(P(20, 9, 30, 13, 33, 23, 31, 33, 25, 38.6, 15, 38.6, 9, 33, 7, 23, 10, 13), "iron", z=0, h=6, bevel=8, curve=.5); i.path(P(20, 9, 20.8, 22, 20, 38), [1.3, 1.6, 1.3], "rust", 6)
    for q in (-1, 1): i.poly([(20 + q * 2, 21), (20 + q * 11, 19), (20 + q * 11, 22), (20 + q * 2, 24)], "void", 9, .1, .5); i.dots([(20 + q * 5.6, 22)], .8, "fire"); i.shine(20 + q * 6, 21.6, 5, "fire", .9); [i.dent(20 + q * (4 + k * 2.6), 30 + (k % 2) * 2, .8) for k in range(3)]
    i.lamp(20, 7, 8, "ff8030", 1.2, 16)
@add("manners")
def _(i):
    i.poly(P(12, 24, 28, 24, 32, 38.6, 8, 38.6), "cream", 0, 3, 5, curve=.4); i.blob(P(10.6, 26, 9.6, 17, 13, 13, 27, 13, 30.4, 17, 29.4, 26), "cream", z=1, h=3, bevel=4, curve=.4)
    for k, l in enumerate((9, 11.4, 11, 8)): x = 12.4 + k * 5; i.path([(x, 16), (x + (k - 1.5) * .6, 14 - l)], [2.4, 2.1], "cream", 3)
    i.path(P(10.6, 22, 5.4, 17, 4.4, 11), [2.6, 2.3, 1.9], "cream", 3); i.path(P(11, 27.4, 20, 29.4, 29, 27.4), 1.1, "gold", 6); i.ball(20, 29, 2, "gold", 7); i.ring(27.8, 9.4, 2.6, .9, "gold", .5, 5); i.ball(28.4, 7, 1.7, "blood", 8); [i.line(x, 17, x, 23, .35, -.18) for x in (16, 20, 24)]
@add("anvil")
def _(i):
    boot(i, 9, 26, 1.12, "steel", "iron", 3, True); i.poly(P(2, 26, 38, 26, 37, 30, 28, 32, 27, 35, 33, 39, 7, 39, 13, 35, 12, 32, 6, 30), "black", 2, 2.2, 2, tint=.16); i.line(4, 27, 36, 27, .6, .25); i.dots(P(3, 23, 36, 22, 38, 17, 1, 18), .7, "fire")
# ------------------------------------------------------------------ RANGER, items
@add("onearrow")
def _(i):
    a = np.linspace(-1.1, 3.6, 18); i.streak([(20 + np.cos(t) * 15.5, 21 + np.sin(t) * 15.5) for t in a], [.3, 1.6, 1.4], "holy"); i.poly(P(3.4, 9, 4, 18, 11, 12.6), "gold", 1, 1, 1); arrow(i, 11, 35, 31, 3, head="gold", vane="red", wood="gold", s=1.4, z=5)
@add("cheapstring")
def _(i):
    i.path(P(29, 2, 19, 6, 10, 17, 9, 28, 14, 38), [1.1, 2.1, 2.7, 2.1, 1.1], "bone", 0); i.path(P(12.6, 14, 10, 21, 10.4, 27), 3.1, "leather", 1.4, stripes=2); i.path(P(29, 2, 31, 17, 21, 20, 14, 38), .75, "flesh", 1); i.ball(29, 2.4, 1.6, "flesh", 3); i.ball(14, 37.6, 1.6, "flesh", 3)
    skull(i, 32, 29, 5.4, "oldbone", jaw=True); i.path(P(31, 17, 34, 20, 32, 24), .6, "flesh", 1)
@add("owleye")
def _(i):
    for a in np.linspace(0, 6.283, 17)[:-1]: c, q = np.cos(a), np.sin(a); i.poly([(20 + c * 10 - q * 3.2, 20 + q * 10 + c * 3.2), (20 + c * 19.6, 20 + q * 19.6), (20 + c * 10 + q * 3.2, 20 + q * 10 - c * 3.2)], "brown" if int(round(a * 2.546)) % 2 else "wool", 0, 1.2, 1.6)
    i.ball(20, 20, 13.4, "darkwood", 1, flat=.3); i.ball(20, 20, 11, "cheese", 3, flat=.6); i.ball(20, 20, 5.6, "void", 9.6, flat=.2, over=True); i.dots(P(17, 16.4, 18, 16.4, 17, 17.4), .8, "holy"); i.ring(20, 20, 8.6, .4, "bronze", z=7.6); i.poly(P(7, 11, 20, 5, 33, 11, 33, 13, 20, 9.4, 7, 13), "brown", 11, 1.4, 1.4)
@add("quiver")
def _(i):
    for x, y in ((9, 2), (15.6, 0), (22, 3)): arrow(i, x, y, x + 9, y + 30, s=1.05, z=0, vane=("cream", "red", "green")[int(y) % 3])
    i.poly(P(8.4, 17, 26, 12.6, 33, 35, 28, 39, 20, 38.6), "leather", 4, 4, 6, curve=.5); i.path(P(8.4, 17.6, 17.6, 17.6, 26.4, 13), 1.8, "hide", 8); i.path(P(14, 31, 22, 31.4, 31.4, 27.6), 1.5, "hide", 8); i.ball(19, 24.6, 2.6, "brass", 9, flat=.5); i.path(P(9, 18, 2, 28, 12, 38, 21, 38), .9, "hide", 1)
@add("longstory")
def _(i):
    i.poly(P(9, 6, 31, 6, 31, 34, 9, 34), "paper", 0, .4, .6); i.cap(7, 5, 33, 5, 2.9, 2.9, "paper", 1); i.cap(7, 35, 33, 35, 2.9, 2.9, "paper", 1); [i.ball(x, y, 1.9, "red", 2) for x in (5, 35) for y in (5, 35)]
    for k in range(7): i.line(12, 11.4 + k * 3., 28 - (k * 5 % 7), 11.4 + k * 3., .42, -.46)
    arrow(i, 2, 28, 39, 13, s=1.15, z=5)
@add("gravedirt")
def _(i):
    hand(i, 15, 30, 1.25, "bone", 1, curl=.3, spread=1.7); i.blob(P(0, 39.6, 5, 32, 12, 27, 22, 26, 32, 31, 40, 39.6), "dirt", z=5, h=5, bevel=7, curve=.4); i.blob(P(24, 39, 27, 33, 33, 32, 39, 36, 40, 39.6), "dirt", z=8, h=3, bevel=4, curve=.4)
    i.cap(36, 4, 30, 26, 1.4, 1.4, "wood", 8); i.poly(P(26.6, 24, 33.6, 26, 32, 35, 26, 36.4, 23.6, 32), "iron", 9, 1.4, 2); i.cap(33.2, 2.4, 38.6, 4, 1.5, 1.5, "wood", 8); [i.ball(x, y, 1.2, "stone", 12, 1.3, .8) for x, y in P(12, 34, 20, 32, 34, 37.6, 6, 37)]
@add("softshoes")
def _(i):
    for x, y, z, t in ((1, 25, 0, -.1), (7, 38.6, 8, 0)):
        i.blob([(x + a, y + b) for a, b in P(0, 0, -.6, -8, .6, -15, 10.6, -15, 11.6, -9.6, 18, -7, 25, -6.6, 29, -11, 31.6, -9, 29.6, -3, 24, 0)], "green", z=z, h=4, bevel=5, curve=.45, tint=t); i.path([(x + .2, y - 15.6), (x + 5.4, y - 14.4), (x + 11, y - 15.6)], 2.6, "wool", z + 3.6, tint=t); i.path([(x + 1, y - .6), (x + 24, y - .6)], 1., "hide", z + 3, tint=t)
        for k in range(4): i.line(x + 13 + k * 2.6, y - 8 + k * .4, x + 11.8 + k * 2.6, y - 4.6 + k * .3, .4, .3)
        i.ball(x + 30.6, y - 10.4, 1.5, "gold", z + 5)
@add("secondlook")
def _(i):
    i.cap(9, 38, 15, 27, 2.1, 1.8, "brass"); i.ball(9, 37.6, 2.6, "brass"); i.ball(22, 16, 14.6, "brass", 0, .92, 1.05, turn=28, flat=.3); i.ring(22, 16, 13.4, 1.5, "gold", z=2); i.ball(22, 16, 12, "steel", 3, flat=.12, over=True, tint=-.2)
    i.poly(i.smooth(P(12.4, 17, 21, 10.6, 31.6, 16, 22, 21.6)), "tooth", 5, 1, 1.4); i.ball(22, 16, 4.2, "green", 5.6, flat=.4, tint=.1); i.ball(22, 16, 2, "void", 8, flat=.2, over=True); i.dots(P(20.6, 14.4), .7, "holy"); i.line(13, 12, 17.6, 6.6, .7, .3); i.line(28, 25, 31, 20.6, .5, .25)
@add("trapper")
def _(i):
    i.path(P(2, 2, 8, 11, 17, 15, 27, 13, 38, 3), .95, "rope", 0, stripes=2); i.blob(P(14, 14, 25, 13.4, 26.6, 21, 23, 31, 14.4, 39, 16.6, 28, 13.6, 20), "tooth", z=1, h=4, bevel=5, curve=.4); i.path(P(13.4, 15, 19.6, 17.6, 26, 14.4), 2, "brass", 5); i.path(P(14, 18.4, 20, 20.6, 26, 18), 1, "brass", 5); i.ball(8, 11, 2.2, "blood", 2); i.ball(32, 9.4, 2.2, "blood", 2); i.line(22, 22, 19, 32, .45, -.2)
@add("hatfeather")
def _(i):
    i.path(P(29, 25, 34, 14, 28, 2), [2.6, 3.4, .5], "red", -1); i.line(29.6, 23, 33, 13, .35, .3); i.line(33, 13, 28.4, 3, .35, .3); [i.line(33 - k * .2, 10 + k * 3, 36.4, 7.4 + k * 3, .3, -.3) for k in range(4)]
    i.ball(20, 29, 18.6, "green", 0, 1, .32, turn=-6, flat=.6); i.blob(P(9, 28, 10, 15, 16, 10, 25, 11, 29.6, 17, 31, 27, 20, 31), "green", z=1, h=5, bevel=7, curve=.4, tint=-.03); i.path(P(9.4, 25, 20, 28.6, 30.4, 24), 1.6, "hide", 6); i.ball(27, 25.6, 2, "gold", 8); i.dent(17, 13.4, 2.6, 1.7, .6, "green", -10)
# ------------------------------------------------------------------ MAGE, items
@add("allburns")
def _(i):
    for x, h in ((9, 15), (31, 14), (20, 24)): i.flame(x, 26, h, h * .34)
    crystal(i, 20, 39, 25, 6.4, 0, z=3); crystal(i, 10, 39, 16, 4.4, -12, z=2); crystal(i, 30, 39, 15, 4.2, 12, z=2); i.G = [("add", g[1], g[2]) if g[0] == "add" else (g[0], np.where((i.H > -50) & (i.Y > 22), -1, g[1]), g[2]) for g in i.G]; i.lamp(20, 14, 10, "ff8030", 1, 20)
@add("twoleft")
def _(i):
    hand(i, 12, 31, 1.12, "bone", 0, spread=1.1, turn=-8); hand(i, 28, 34, 1.12, "bone", 8, spread=1.1, turn=8)
    for x, y, t in ((12, 34, 0), (28.6, 37, 8)): i.poly([(x - 6, y - 2.4), (x + 6, y - 2.4), (x + 7, y + 7), (x - 7, y + 7)], "blue", t + 3, 2.6, 3); i.path([(x - 6, y - 2), (x, y - .6), (x + 6, y - 2)], 1.1, "gold", t + 6)
    i.shine(11, 22, 7, "spark", .6); i.shine(28, 25, 7, "fire", .7)
@add("glasshead")
def _(i):
    skull(i, 20, 18, 12.6, "glass"); i.line(24, 7, 21, 13, .45, .5); i.line(21, 13, 26, 18, .45, .5); i.line(21, 13, 15, 15, .45, .5); i.line(26, 18, 31, 17, .4, .5); i.line(12, 11, 16, 7.4, 1, .35); i.shine(20, 19, 12, "fire", .6); i.dots(P(20, 14, 21.4, 12.6, 18.6, 12.8), .7, "fire")
@add("candlehat")
def _(i):
    i.ball(20, 33, 18.6, "blue", 0, 1, .3, flat=.6); i.blob(P(8.6, 32, 11, 24, 29, 24, 31.4, 32, 20, 36), "blue", z=1, h=5, bevel=6, curve=.4); i.path(P(9.4, 30.4, 20, 33.6, 30.6, 30.4), 1.4, "gold", 7)
    candle(i, 13, 25, 7, 2.6, z=4); candle(i, 27.6, 25, 8.4, 2.6, z=4); candle(i, 20, 26.6, 13, 3.2, z=6, s=1.2); i.path(P(11, 24, 10.6, 28), 1.1, "wax", 7); i.path(P(23, 26, 23.6, 31), 1.1, "wax", 8); i.path(P(30, 24, 30.4, 29), 1., "wax", 7)
@add("borrowed")
def _(i):
    for y in (4, 36): i.poly(P(7, y - 2.4, 33, y - 2.4, 33, y + 2.4, 7, y + 2.4), "brass", 4, 1.6, 1.4)
    for x in (9.4, 30.6): i.cap(x, 6, x, 34, 1.2, 1.2, "darkwood", 1); i.ball(x, 20, 1.9, "brass", 1.4)
    i.blob(P(12, 7, 28, 7, 27, 14, 21.6, 20, 27, 26, 28, 33, 12, 33, 13, 26, 18.4, 20, 13, 14), "glass", z=0, h=3.4, bevel=5, curve=.4, tint=-.1); i.poly(P(15, 12.4, 25, 12.4, 20.4, 18.6, 19.6, 18.6), "cheese", 4, .8, 1.2); i.poly(P(13, 32.6, 27, 32.6, 25, 28.6, 20, 25.6, 15, 28.6), "cheese", 4, 1.2, 1.6); i.cap(20, 18, 20, 27, .4, .4, "cheese", 5); i.line(14.6, 9, 15, 13, .7, .35); i.line(14.6, 28, 14, 31, .6, .3)
@add("lastword")
def _(i):
    i.shine(20, 24, 18, "ember", .8); i.poly(P(8, 38, 8, 14, 11, 7, 20, 3, 29, 7, 32, 14, 32, 38), "stone", 0, 2.4, 2.2)
    for p in (P(20, 3, 18, 11, 23, 18, 17, 26, 21, 32, 19, 38), P(23, 18, 30, 21, 32, 27), P(17, 26, 11, 29, 8, 35)): i.streak(p, [.7, 1.1, .8], "fire")
    for y in (13, 17): i.line(12, y, 17, y, .5, -.4)
    i.line(24, 12, 28, 12, .5, -.4); i.poly(P(2, 6, 7, 3, 7, 9), "stone", 1, 1, 1); i.poly(P(34, 4, 39, 8, 34, 10), "stone", 1, 1, 1); i.poly(P(35, 18, 39, 17, 38, 22), "stone", 1, 1, 1); i.poly(P(4, 39.6, 36, 39.6, 34, 35.6, 6, 35.6), "dirt", 4, 1.6, 2)
@add("sleeves")
def _(i):
    i.blob(P(2, 3, 14, 2, 30, 13, 38, 24, 38, 36, 26, 37, 15, 27, 5, 14), "blue", z=0, h=6, bevel=8, curve=.5); i.ball(30.4, 29.6, 8.6, "ink", 3, .8, 1.05, turn=-45, flat=.2, over=True); i.ring(30.4, 29.6, 8.8, 1.5, "gold", 1, 4)
    for p in (P(8, 6, 24, 26), P(14, 5, 31, 20), P(5, 11, 20, 28)): i.line(*p[0], *p[1], .5, -.16)
    for k in range(4): i.path([(27 + k * 2.2, 28 + k * 1.1), (25 + k * 3.2, 34 + k * .4), (24.6 + k * 3.6, 39 - k * .3)], [1.4, 1.2, .9], "bone", 7 + k * .2)
    i.path([(27, 27), (22, 29.6), (20.6, 33)], [1.3, 1.1, .8], "bone", 7); i.dots(P(12, 10, 18, 17, 24, 13), .8, "spark")
@add("socks")
def _(i):
    for x, y, z, t in ((3, 27, 0, -.12), (16, 38, 6, 0)):
        i.blob([(x + a, y + b) for a, b in P(1, -23, 10, -23, 10.6, -11, 19, -7, 21.6, -2.6, 18, 0, 5, 0, .4, -4, .6, -12)], "wool", z=z, h=4, bevel=5, curve=.45, tint=t)
        for k in range(3): m = (i.Y > y - 19 + k * 5) & (i.Y < y - 16.8 + k * 5) & (i.X > x - 1) & (i.X < x + 12) & (i.H >= z - .1) & (i.H < z + 5.2); i.dye(m & (i.M == "wool"), "red")
        i.dye((np.hypot(i.X - x - 21, i.Y - y + 2) < 6) & (i.M == "wool") & (i.H < z + 5.2) & (i.H >= z - .1), "red"); i.path([(x + 1, y - 22.4), (x + 5.4, y - 21.4), (x + 10, y - 22.4)], 1.8, "wool", z + 3, tint=t)
    i.bolt(20, 5, 29, 14, 1., "spark", 2.4, 4); i.bolt(33, 6, 37, 21, .8, "spark", 2, 4); i.dots(P(25, 4, 37, 27), .7, "spark")
@add("icedrink")
def _(i):
    i.ring(30, 25, 6.4, 1.9, "darkwood", 1.15, 0); i.poly(P(7, 13, 28, 13, 27, 37.6, 8.6, 37.6), "wood", 1, 4, 6, curve=.5); [i.line(x, 14, x + (17.5 - x) * .06, 37, .35, -.3) for x in (11.6, 15.6, 19.6, 23.6)]; i.path(P(7.4, 19, 17.6, 21, 27.6, 19), 1.3, "iron", 5); i.path(P(8.4, 33, 17.6, 35, 27, 33), 1.3, "iron", 5)
    i.ball(17.6, 13, 10.6, "wool", 4, 1, .3, flat=.3, tint=.1); 
    for x, y, t in ((9, 12, -14), (19, 10.6, 10), (13, 5.6, 24)): c, q = np.cos(np.radians(t)), np.sin(np.radians(t)); i.poly([(x + a * c - b * q, y + a * q + b * c) for a, b in P(0, 0, 8.4, 0, 8.4, -7.6, 0, -7.6)], "ice", 6, 1.8, 1.8)
    i.streak(P(24, 38, 27, 30), [.2, .5], "frost"); drop(i, 11, 27, 1.2, "ice", 7); drop(i, 22, 29, 1.2, "ice", 7)
@add("homework")
def _(i):
    for k, (x, y, t) in enumerate(((4, 9, -7), (7, 6, 6), (6, 8, -1))): c, q = np.cos(np.radians(t)), np.sin(np.radians(t)); i.poly([(x + a * c - b * q, y + a * q + b * c) for a, b in P(0, 0, 24, 0, 24, 29, 0, 29)], "paper", k * 1.4, .5, .6, tint=-.08 * (2 - k))
    for k in range(6): i.line(9, 13 + k * 3.6, 26 - k * 7 % 6, 12.6 + k * 3.6, .42, -.46)
    i.path(P(10, 21, 15, 27, 25, 12), [1.1, 1.3, .9], "blood", 5); i.path(P(11, 32, 17, 30.6, 26, 32.6), .8, "blood", 5); i.path(P(24, 36, 31, 22, 37, 3), [.5, .9, .5], "bone", 8); i.blob(P(29, 24, 30, 12, 37.6, 1, 38, 12, 33.6, 21), "cream", z=7, h=1.4, bevel=2); i.line(30.6, 23, 37, 4, .35, -.3); drop(i, 23.6, 38, 1.1, "blood", 8)
# ------------------------------------------------------------------ CLERIC, items
@add("casket")
def _(i):
    i.poly(P(14, 3, 27, 2, 32, 12, 28, 38, 13, 38.6, 8, 13), "darkwood", 0, 2, 1.6); i.poly(P(15.6, 5.6, 25.6, 4.8, 29.4, 12.6, 26, 35.4, 14.6, 36, 11, 13.4), "ink", 3, -1, 1.4, over=True); i.shine(20, 21, 15, "fire", 1.); i.flame(20, 34, 19, 5.4, glow=False); i.flame(16, 35, 11, 3, glow=False); i.flame(24.6, 34.6, 12, 3, glow=False)
    i.poly(P(29, 6, 35, 4, 39.6, 14, 37, 39, 30.4, 39.6, 33.4, 14), "wood", 6, 1.6, 1.4); i.poly(P(34.6, 12, 36.4, 12, 36.4, 15, 38, 15, 38, 17, 36.4, 17, 36, 25, 34.6, 25, 34.8, 17, 33.6, 17, 33.6, 15, 34.6, 15), "gold", 8, .7, .6); [i.ball(x, y, 1., "brass", 4) for x, y in P(13, 5, 9.6, 14, 14, 37, 28, 4)]
@add("opinion")
def _(i):
    i.poly(P(6, 3, 31, 2, 34, 6, 33, 37, 8, 38, 5, 33), "paper", 0, .6, .8); [i.line(10, 9 + k * 3.4, 28 - k * 5 % 9, 8.6 + k * 3.4, .42, -.46) for k in range(5)]; i.line(10, 28, 16, 27.6, .42, -.46)
    i.path(P(24, 30, 21, 38), 1.9, "red", 2, flat=.4); i.path(P(27, 30, 31, 38.6), 1.9, "red", 2, flat=.4); i.blob([(26 + np.cos(a) * r, 28 + np.sin(a) * r) for a, r in zip(np.linspace(0, 6.283, 11)[:-1], [8.6, 7.4, 8.4, 7.6, 8.8, 7.4, 8.2, 7.6, 8.6, 7.4])], "blood", z=3, h=1.6, bevel=2); i.ring(26, 28, 5.6, .6, "blood", z=4.4, tint=.1); skull(i, 26, 26.4, 3.6, "blood", 5); i.path(P(9, 34, 12, 31.6, 14, 35, 18, 32), .55, "ink", 2)
@add("plate")
def _(i):
    i.ball(20, 27, 18.4, "gold", 0, 1, .52, flat=.35); i.ring(20, 26.4, 17.4, 1.4, "gold", .5, 2, front=1); i.ball(20, 26.6, 14.6, "red", 3, 1, .44, flat=.12, over=True, tint=-.05)
    for k, (x, y) in enumerate(P(13, 26, 24, 28, 18, 30, 28, 24, 19, 22, 14, 22, 23, 21)): coin(i, x, y - k * .4, 4.2, "gold" if k % 3 else "steel", 5 + k * .8, .62, False, 1.2)
    i.ball(27, 27, 1.6, "tooth", 13, 1, .8); i.streak(P(20, 13, 20, 3), [1.1, .2], "holy"); i.streak(P(12, 14, 8, 6), [1, .2], "holy"); i.streak(P(28, 14, 32, 6), [1, .2], "holy")
@add("bread")
def _(i):
    i.blob(P(3, 26, 6, 15, 16, 9, 29, 11, 37, 19, 36, 29, 25, 34, 10, 33), "bread", z=0, h=8, bevel=11, curve=.5)
    for k in range(3): x = 11 + k * 8; i.path([(x + 3, 11.6 + k * .6), (x + 1, 17 + k), (x - 2, 23 + k)], [.9, 1.7, .9], "crust", 5.4); i.path([(x + 4.6, 12.6 + k * .6), (x + 2.6, 18 + k), (x - .4, 24 + k)], .7, "cheese", 6, tint=.1)
    i.clear(i.smooth(P(29, 8, 42, 8, 42, 28, 35, 27, 34, 22, 30.6, 20, 31, 15))); i.blob(P(28, 12, 31.4, 15, 31, 20, 34.6, 22, 35.6, 27, 32, 29, 28.6, 24, 27, 17), "paper", z=2, h=1.4, bevel=2); [i.ball(x, y, 1.1, "crust", 1) for x, y in P(37, 34, 33, 37, 38, 30)]
@add("choir")
def _(i):
    skull(i, 9.6, 21, 7, "oldbone", 0, mouth=.9, turn=.4); skull(i, 30.4, 21, 7, "oldbone", 0, mouth=.7, turn=-.4); skull(i, 20, 18, 8.4, "bone", 7, mouth=1.)
    i.blob(P(1, 40, 3, 33, 9, 31, 20, 34, 31, 31, 37, 33, 39, 40), "red", z=2, h=3, bevel=4, curve=.4); [i.poly([(x - 4.6, y), (x + 4.6, y), (x + 3, y + 4.4), (x, y + 2.6), (x - 3, y + 4.4)], "cream", 8, 1, 1.2) for x, y in P(9.6, 31.4, 20, 32.6, 30.4, 31.4)]
    for x, y in P(4, 7, 35, 6, 11, 3, 28, 2.4): i.dots([(x, y + 3)], 1.0, "holy"); i.streak([(x + .9, y + 3), (x + .9, y - 1.6), (x + 3, y - .4)], .5, "holy")
@add("matchbox")
def _(i):
    i.poly(P(3, 22, 25, 16, 32, 26, 10, 33), "red", 2, 1, 1); i.poly(P(3, 22, 10, 33, 10, 39, 3, 28), "darkwood", 0, 1, .8); i.poly(P(10, 33, 32, 26, 32, 32, 10, 39), "crust", 1, 1, .8); i.poly(P(15.6, 21.6, 18.4, 20.8, 19.8, 23, 22.4, 22.2, 23.8, 24.4, 21.2, 25.2, 22.6, 27.4, 19.8, 28.2, 18.4, 26, 15.8, 26.8, 14.4, 24.6, 17, 23.8), "gold", 3.6, .5, .5)
    i.cap(20, 21, 31, 7.6, 1.1, 1.1, "paper", 6); i.ball(31.6, 7, 2., "blood", 6); i.flame(31.4, 8, 12, 4.4, lean=-1); i.lamp(31, 5, 8, "ff9a40", 1.2, 20); i.cap(25, 34, 38, 38, .9, .9, "paper", 3); i.ball(38, 38, 1.5, "red", 3.4)
@add("thickair")
def _(i):
    i.poly(P(5, 34, 35, 34, 37, 39, 3, 39), "darkwood", 2, 1.8, 1.4); i.blob(P(8, 34.6, 7.6, 17, 12, 7, 20, 4, 28, 7, 32.4, 17, 32, 34.6), "glass", z=-3, h=5, bevel=8, curve=.4, tint=-.16); i.ball(20, 3, 2.4, "brass", 2)
    for p, r in ((P(11, 30, 17, 25, 25, 29, 30, 25), [1, 2.2, 2.4, 1]), (P(29, 21, 22, 23, 16, 18, 11, 21), [.8, 2, 2.2, .9]), (P(14, 13, 20, 16, 26, 11), [.6, 1.7, .7])): i.streak(p, r, "soul", 2.8)
    i.line(11.4, 13, 10.6, 24, .8, .4); i.line(13.4, 9, 12, 12, .7, .4); i.path(P(6, 34, 20, 35.6, 34, 34), 1.1, "brass", 5)
@add("hairshirt")
def _(i):
    i.blob(P(14, 5, 26, 5, 34, 9, 39, 20, 33, 23, 30, 18, 31, 36, 9, 36, 10, 18, 7, 23, 1, 20, 6, 9), "brown", z=0, h=3.4, bevel=4.4, curve=.4); i.poly(i.smooth(P(14.4, 4.6, 20, 10.6, 25.6, 4.6, 20, 6.6)), "ink", 5, .1, .5)
    for k in range(70): x, y = 8 + i.rng.random() * 24, 8 + i.rng.random() * 28; i.line(x, y, x + i.rng.random() * 2 - 1, y + 2.6, .3, (-.24, .2)[k % 2])
    for k in range(12): x = 9.6 + k * 1.9; i.poly([(x, 35), (x + .9, 39.4 - k % 3 * .8), (x + 1.9, 35)], "brown", 1, 1, .8)
    i.path(P(8.6, 27, 20, 29.4, 31.6, 27), 1.3, "rope", 5, stripes=2); i.path(P(20, 29, 18, 36), .9, "rope", 5, stripes=2); drop(i, 13, 21, 1.2, z=6); drop(i, 27, 14, 1.2, z=6)
@add("bellrope")
def _(i):
    i.path(P(30, 0, 30.6, 12, 30, 22), 1.9, "rope", 2, stripes=2); i.ball(30, 23, 3., "red", 4); i.poly(P(26.6, 24, 33.4, 24, 35.6, 37, 24.4, 37), "red", 3, 2.4, 3); [i.line(27 + k * 2, 27, 26 + k * 2.6, 36.6, .4, -.25) for k in range(4)]
    i.blob(P(12, 6, 16.4, 9, 18, 18, 22.6, 25, 1.4, 25, 6, 18, 7.6, 9), "brass", z=0, h=6, bevel=7, curve=.5); i.path(P(2, 25, 12, 27.4, 22, 25), 1.7, "gold", 4); i.ball(12, 29.4, 2.7, "iron", 1); i.ring(12, 4.6, 2.6, 1, "iron"); i.path(P(7, 18, 12, 19.4, 17, 18), .8, "gold", 6); i.path(P(12, 2, 22, -1, 30, 3), 1.4, "rope", 0, stripes=2)
@add("tithe")
def _(i): coin(i, 18, 23, 15.6, "gold", 0, 1, True, 1.6); i.clear(P(18, 23, 26, 3, 42, 10, 36, 17)); coin(i, 25, 15.6, 15.6, "gold", 0, 1, False, 1.6) if False else None; j = Icon(i.n, i.ss); coin(j, 24, 19, 15.6, "gold", 2, 1, False, 1.6); d, ins, _, _ = i._sdf(P(24, 19, 32, -1, 48, 6, 42, 13)); m = ins & (j.H > -50); i.H[m] = j.H[m]; i.M[m] = j.M[m]; i.N[m] = j.N[m]; i.S[m] = j.S[m]; i.shine(24, 18, 6, "holy", .7)
# ------------------------------------------------------------------ everybody
@add("rib")
def _(i):
    for k, (y, t) in enumerate(((28, -.12), (17, 0))): i.path([(4 + k * 3, y + 8), (10 + k * 2, y - 8), (24 + k, y - 13), (35, y - 4)], [1.8, 3.2, 3.2, 1.7], "bone", k * 5, tint=t); i.ball(4 + k * 3, y + 8.4, 2.8, "bone", k * 5 + .3, tint=t); i.ball(35, y - 4, 2.4, "bone", k * 5 + .3, tint=t)
    i.blob(P(16, 27, 28, 24, 36, 30, 32, 37, 20, 38, 12, 34), "flesh", z=-1, h=4, bevel=5, curve=.4); i.path(P(16, 29, 24, 27, 33, 31), 1.1, "cream", 3); drop(i, 9, 33, 1.3)
@add("tooth")
def _(i):
    i.blob(P(7, 9, 13, 4.6, 20, 7, 27, 4.6, 33, 9, 33, 18, 29.6, 25, 30, 37, 25, 36, 21.6, 26, 18.4, 26, 15, 36, 10, 37, 10.4, 25, 7, 18), "tooth", z=0, h=6, bevel=7, curve=.5); i.line(20, 8, 20, 15, .6, -.2); i.line(14, 10, 20, 13, .5, -.16); i.line(26, 10, 20, 13, .5, -.16)
    i.dye((i.Y > 31) & (i.M == "tooth"), "blood"); i.path(P(11, 31, 13, 32.6, 15.6, 31), .9, "blood", 4); i.path(P(24.4, 31, 27, 33, 29.6, 31), .9, "blood", 4); drop(i, 12, 40, 1.2)
@add("shoes")
def _(i): boot(i, 2, 27, 1.02, "hide", "ink", 0, tint=.08); boot(i, 15, 39, 1.22, "leather", "hide", 9)
@add("tea")
def _(i):
    smoke(i, P(13, 14, 9, 9, 15, 5, 11, 0), [1, 1.5, 1.3, .4], "wool", -4); smoke(i, P(22, 14, 27, 9, 20, 5, 25, 0), [1, 1.5, 1.3, .4], "wool", -4); i.ring(30.6, 23, 5.4, 1.5, "cream", 1, 0); i.ball(18, 35, 16.6, "cream", 0, 1, .26, flat=.4); i.blob(P(4.6, 17, 6, 27, 12, 34, 24, 34, 30, 27, 31.4, 17), "cream", z=1, h=5, bevel=7, curve=.45)
    i.ball(18, 17, 13.4, "cream", 5, 1, .28, flat=.2, tint=.08); i.ball(18, 17.4, 11.6, "bronze", 6, 1, .23, flat=.15, over=True); i.path(P(7, 25, 18, 28.6, 29, 25), .7, "blue", 7); [i.dots([(x, y)], .1, "holy") for x, y in ()]; i.path(P(24, 17, 26, 24, 25, 29), .4, "cream", 8); i.poly(P(23, 29, 27, 29, 27, 33.6, 23, 33.6), "red", 8, .5, .5)
@add("thickbook")
def _(i):
    i.poly(P(5, 13, 25, 5, 37, 12, 17, 21), "red", 3, 1.2, 1.2); i.poly(P(5, 13, 17, 21, 17, 38, 5, 29), "red", 1, 1.2, 1, tint=-.04); i.poly(P(17, 21, 37, 12, 37, 28.6, 17, 38), "paper", 2, .8, .8); [i.line(18, 23.4 + k * 2.6, 36, 14.8 + k * 2.6, .3, -.3) for k in range(6)]; i.path(P(17, 38, 37, 28.8), 1.1, "red", 3); i.path(P(17, 21, 37, 12), 1.1, "red", 4)
    for a in (.2, .72): x = 17 + 20 * a; y = 21 - 9 * a; i.poly([(x, y - .8), (x + 3.4, y - 2.4), (x + 3.4, y + 15), (x, y + 16.4)], "brass", 5, .8, .7)
    i.poly(P(13, 13, 21, 9.6, 27, 13, 19, 16.6), "gold", 5, .6, .7); i.ball(20, 13, 1.7, "blood", 6, 1.2, .8); [i.path([(5, 17 + k * 5), (11, 20.6 + k * 5), (17, 25 + k * 5)], .8, "gold", 3) for k in (0, 2)]
@add("opinionated")
def _(i): dagger(i, 6, 36, 35, 4, w=3.1, hilt="gold", grip="red"); i.line(17, 26, 30, 11, .4, .2); drop(i, 33, 14, 1.7); drop(i, 29, 20, 1.1); i.shine(35, 4, 6, "holy", .9)
@add("salt")
def _(i):
    i.blob(P(12, 11, 8, 20, 5, 30, 9, 37, 27, 37, 31, 30, 28, 20, 24, 11), "wool", z=0, h=7, bevel=9, curve=.5); i.blob(P(9, 5, 14, 9, 18, 4.6, 22, 9, 27.6, 5, 25, 12, 11, 12), "wool", z=2, h=2, bevel=2.4); i.path(P(11, 12, 18, 14, 25.6, 12), 1.4, "red", 6); i.path(P(24, 13, 29, 17, 28, 22), .8, "red", 6)
    i.poly(P(12, 27, 15, 21, 21, 21, 24, 27, 18, 33), "salt", 8, .6, .8); i.blob(P(22, 39, 27, 32, 33, 31, 39, 39), "salt", z=5, h=3, bevel=3.4); [i.ball(x, y, .8, "salt", 6) for x, y in P(20, 37.6, 36, 29, 31, 28.6, 38, 33)]
@add("matches")
def _(i):
    for k in range(7): a = (k - 3) * .13; z = -abs(k - 3) * .4; x, y = 20 + (k - 3) * 2.2, 38; tx, ty = x + np.sin(a) * 27, y - np.cos(a) * (27 + (k * 3) % 4); i.cap(x, y, tx, ty, 1.15, 1.15, "paper", z); i.ball(tx, ty - .4, 2., "red" if k != 4 else "fire" if False else "red", z + .3, .9, 1.15)
    i.path(P(12, 27, 20, 29.4, 28, 27), 1.5, "rope", 4, stripes=2); i.path(P(12.6, 30, 20, 32, 27.4, 30), 1.5, "rope", 4, stripes=2); i.path(P(27, 28, 33, 26, 34, 32), .9, "rope", 4); i.flame(24.4, 11, 10.6, 3.6); i.lamp(24, 6, 8, "ff9a40", 1., 16)
@add("wetfinger")
def _(i):
    j = P(13, 39, 14, 26, 18, 16, 20, 7); [i.cap(*j[m], *j[m + 1], 3.2 - m * .4, 2.8 - m * .4, "bone", m * .4) for m in range(3)]; [i.ball(*j[m], 3.6 - m * .4, "bone", m * .4 + .4) for m in (1, 2)]; i.path(P(17, 12, 15.4, 8, 18.6, 3.6, 23, 6, 22.8, 12), [1.5, 1.7, 1.8, 1.7, 1.4], "blue", 3.4, tint=.2); drop(i, 25.4, 18, 1.9, "ice"); drop(i, 13.4, 19, 1.3, "ice")
    i.bolt(24, 6, 37, 2, .9, "spark", 2, 4); i.bolt(25, 10, 38, 17, .9, "spark", 2.2, 5); i.bolt(16, 5, 4, 10, .9, "spark", 2, 4); i.shine(20, 6, 9, "spark", .7); i.poly(P(7, 35, 20, 34, 21, 41, 6, 41), "cloth", 5, 2, 2)
@add("coldcoin")
def _(i):
    coin(i, 20, 20, 15, "frost", 0, 1, False, 1.8); [i.path([(20 - np.cos(a) * 9, 20 - np.sin(a) * 9), (20 + np.cos(a) * 9, 20 + np.sin(a) * 9)], .9, "ice", 1.6) for a in (0.2, 1.247, 2.294)]; i.shine(20, 20, 18, "frost", .3); [crystal(i, 20 + np.cos(a) * 13.5, 20 + np.sin(a) * 13.5, 7 + k % 2 * 3, 2, np.degrees(a) + 90, z=3) for k, a in enumerate(np.linspace(0, 6.283, 9)[:-1] + .3)]
@add("cheese")
def _(i):
    i.poly(P(3, 21, 25, 7, 37, 14, 16, 25), "cheese", 3, .8, 1); i.poly(P(3, 21, 16, 25, 16, 38, 3, 33), "crust", 1, 1, 1); i.poly(P(16, 25, 37, 14, 37, 27, 16, 38), "cheese", 2, .8, 1, tint=-.05)
    for x, y, r in ((22, 28, 2.5), (31, 22, 2.8), (27, 32, 1.5), (20, 34, 1.3), (22, 15, 2), (30, 13, 1.4)): i.dent(x, y, r, 1, .85 if y > 17 else .5, "bronze")
    i.blob(P(5, 21, 12, 15, 19, 17, 17, 22, 11, 23), "rot", z=4.6, h=1, bevel=1.4); i.blob(P(31, 26, 37, 21, 37, 27, 33, 30), "rot", z=4, h=1, bevel=1.4); [i.ball(x, y, 1, "rot", 5.6, tint=.15) for x, y in P(10, 18, 14, 17, 35, 25)]; i.streak(P(9, 11, 6, 7, 10, 3), [.2, .9, .2], "rot"); i.streak(P(20, 6, 17, 3, 20, 0), [.2, .8, .2], "rot")
@add("luckyrib")
def _(i):
    i.path(P(8, 38, 8.6, 24, 15, 11, 20, 7), [2.2, 2.4, 2.6, 3], "bone", 0); i.path(P(32, 38, 31.4, 24, 25, 11, 20, 7), [2.2, 2.4, 2.6, 3], "bone", 0); i.ball(20, 6.4, 3.8, "bone", 1, 1, 1.1); i.ball(8, 37, 3, "bone", 1); i.ball(32, 37, 3, "bone", 1); i.path(P(15.6, 12, 20, 15, 24.4, 12), 1.3, "red", 5); i.path(P(20, 14, 17, 22), .9, "red", 5); i.path(P(20, 14, 23.6, 21), .9, "red", 5)
    i.shine(20, 7, 12, "holy", .6); [i.dots([(x, y), (x - 1.2, y), (x + 1.2, y), (x, y - 1.2), (x, y + 1.2)], .6, "holy") for x, y in P(20, 28, 5, 9, 35, 12)]
@add("wallet")
def _(i):
    i.blob(P(14, 12, 5, 21, 3, 32, 11, 38, 29, 38, 37, 32, 35, 21, 26, 12), "leather", z=0, h=9, bevel=11, curve=.5); i.blob(P(10, 5, 16, 9, 20, 4, 24, 9, 30.6, 5, 27, 13, 13, 13), "leather", z=2, h=2, bevel=2.4); i.path(P(13, 13, 20, 15.4, 27, 13), 1.6, "gold", 8); [i.line(14 + k * 4, 17, 12 + k * 5.4, 23, .45, -.2) for k in range(4)]
    coin(i, 9, 36, 4.6, "gold", 9, .6, False, 1.2); coin(i, 31, 36.6, 4.6, "gold", 9, .6, False, 1.2); coin(i, 25.6, 33.4, 4.4, "gold", 11, 1, False); coin(i, 20, 6, 4, "gold", 1, 1, False); i.shine(26, 32, 5, "holy", .8)
@add("smelling")
def _(i):
    i.blob(P(14, 17, 8, 23, 7, 34, 11, 38.6, 27, 38.6, 31, 34, 30, 23, 24, 17), "glass", z=0, h=5, bevel=7, curve=.45); i.cap(19, 18, 19, 12, 3.4, 3.4, "glass", 0); i.path(P(15, 11.6, 23, 11.6), 1.6, "glass", 4); i.poly(P(9.6, 28, 28.4, 28, 28.4, 35, 26, 37, 12, 37, 9.6, 35), "salt", 5, .8, 1); i.poly(P(32, 6, 38, 9, 35, 15, 29.6, 12), "darkwood", 2, 2, 2)
    i.poly(P(12, 22.6, 26, 22.6, 26, 27, 12, 27), "paper", 7, .5, .5); i.line(14, 24.8, 24, 24.8, .4, -.4); i.streak(P(19, 10, 14, 5, 20, 2, 16, -2), [.6, 1.7, .4], "soul"); i.streak(P(20, 9, 26, 5, 23, 0), [.4, 1.2, .3], "soul"); i.line(11.4, 23, 10.4, 32, .8, .4)
@add("polish")
def _(i):
    skull(i, 16.6, 17, 10.4, "tooth"); [i.dots([(x, y), (x - 1.2, y), (x + 1.2, y), (x, y - 1.2), (x, y + 1.2)], .6, "holy") for x, y in P(11, 9, 25, 6)]; i.ball(31, 35.6, 7.4, "brass", 6, 1, .42); i.cap(31, 30.4, 31, 34, 7.2, 7.2, "brass", 0, flat=.5); i.ball(31, 29.4, 7.2, "brass", 8, 1, .4, flat=.3); i.ball(31, 29.2, 5.8, "wax", 9.6, 1, .36, flat=.3, over=True)
    i.blob(P(3, 26, 12, 24, 20, 29, 21, 37, 13, 35, 9, 39, 2, 35), "red", z=8, h=2.6, bevel=3, curve=.4); i.line(6, 28, 12, 33, .5, -.2); i.line(12, 27, 17, 33, .5, -.2)
@add("crumbs")
def _(i):
    i.poly(P(2, 28, 20, 18, 38, 28, 20, 39), "cream", 0, 1, 1); i.line(8, 28, 20, 34.6, .5, -.12); i.line(32, 28, 20, 34.6, .5, -.12); i.line(20, 21, 20, 36, .5, -.1); i.blob(P(10, 21, 14, 13, 24, 10, 31, 15, 30, 23, 21, 27), "crust", z=3, h=5, bevel=6, curve=.5); i.blob(P(13, 22, 17, 17, 26, 16, 28, 21, 21, 25), "bread", z=8, h=.8, bevel=1.4, tint=.05); [i.dent(x, y, 1, 1, .8, "crust") for x, y in P(18, 20, 23, 19, 21, 23)]
    for x, y, r in ((9, 29, 1.6), (13, 33, 1.3), (29, 29, 1.8), (25, 33, 1.3), (20, 31, 1.6), (33, 27, 1), (16, 29.6, .9), (27, 26, 1)): i.ball(x, y, r, "crust", 2, 1.1, .9)
@add("hollowleg")
def _(i):
    i.path(P(29, 7, 24, 17, 15, 30, 11, 35), [4.6, 3.6, 3.6, 4], "oldbone", 0); i.ball(32, 7, 4.4, "oldbone", 1); i.ball(26, 4.4, 3.8, "oldbone", 1); i.ball(8.6, 33, 3.6, "oldbone", 1); i.ball(14, 37, 3.6, "oldbone", 1); i.poly(i.smooth(P(24.6, 11.6, 27, 13.6, 18.6, 27.6, 14.8, 30.6, 14.6, 27)), "ink", 6, .1, .4)
    i.poly(i.smooth(P(20.4, 19, 23, 20, 18, 27.6, 15.4, 29.6, 15.4, 26.6)), "blood", 7, .5, .7); i.dots(P(19, 23), .5, "blood"); drop(i, 29, 25, 2.2); drop(i, 33, 31, 1.6); drop(i, 25.6, 33, 1.4); i.line(27, 9, 29.4, 12, .4, -.4)
@add("lastbreath")
def _(i):
    i.shine(27, 13, 15, "soul", .5); skull(i, 14, 19, 11, "oldbone", turn=.7, mouth=.6, eye="soul"); i.streak(P(16, 34, 27, 33, 34, 24, 27, 17, 33, 9, 27, 1), [.8, 2.4, 2.8, 2.6, 1.8, .3], "soul", 2.6); i.streak(P(18, 35, 30, 38, 38, 31), [.4, 1.2, .2], "soul")
# ------------------------------------------------------------------ what a merchant and a shrine offer
@add("!heal")
def _(i):
    i.cap(12, 29, 24, 14, 9.4, 9.4, "cream", 0, flat=.8); i.ball(25.6, 12, 9.6, "cream", 6, .72, 1, turn=-50, flat=.3); [i.ring(25.6, 12, r, .45, "wool", .74, 9, turn=40, tint=-.2) for r in (6.8, 4.6)]; i.ball(25.6, 12, 1.8, "ink", 10, .8, 1, turn=-50); [i.line(6 + k * 3.6, 24 - k * 4, 13 + k * 4, 36 - k * 4.4, .5, -.2) for k in range(4)]
    i.poly(P(13, 34, 20, 31, 37, 34, 38, 39, 18, 39), "cream", 1, 1.4, 1.6); i.poly(P(12.6, 19.6, 16, 17, 18.4, 20, 21.8, 17.6, 24, 20.8, 20.8, 23.2, 23.2, 26.4, 19.8, 28.8, 17.4, 25.8, 14, 28.2, 11.8, 25, 15, 22.6), "blood", 9, .5, .6); i.ball(31, 36.4, 2.2, "blood", 3, 1.5, .5, flat=.3)
@add("!blood")
def _(i):
    chalice(i, 17, 25, 1.18); i.path(P(8, 17, 7.4, 23, 8.6, 27), [.9, 1.1, .8], "blood", 5); drop(i, 17, 5, 2.4); drop(i, 17.6, 11, 1.4); dagger(i, 37, 3, 24, 13.6, w=1.7, hilt="iron", z=8) if False else sword(i, 38, 26, 27, 4, 1.7, hilt="iron", z=2, grip="ink"); i.dye((i.Y < 12) & (i.X > 25) & (i.M == "steel"), "blood")
@add("!coin")
def _(i):
    i.blob(P(3, 25, 5, 33, 12, 37.6, 28, 37.6, 35, 33, 37, 25), "stone", z=2, h=4, bevel=5, curve=.4); i.ball(20, 25, 17, "stone", 4, 1, .24, flat=.2, tint=.08); i.ball(20, 25, 15, "ink", 5, 1, .19, flat=.1, over=True); i.poly(P(12, 37, 28, 37, 31, 40, 9, 40), "stone", 2, 1.2, 1.2)
    for x, h in ((12, 11), (28, 12), (20, 17)): i.flame(x, 26, h, h * .36)
    for x, y, q in ((13, 7, 1), (25, 4, .55), (30, 13, .8)): coin(i, x, y, 4.2, "gold", 9, q, False, .8)
    i.path(P(6, 31, 20, 34.6, 34, 31), .8, "gold", 7)
@add("!limb")
def _(i):
    i.cap(4, 38, 15, 27, 2.1, 1.7, "bone"); i.cap(8, 40, 18, 29.6, 1.7, 1.5, "bone", .4); i.ball(16, 27.6, 2.6, "bone", 1); i.path(P(10, 27, 15, 34), 2.5, "red", 3); i.path(P(14, 25.4, 20, 30.6), 1.4, "red", 3); hand(i, 20, 25, 1.18, "bone", 2, spread=1.3, turn=42); i.streak(P(31, 36, 37, 28, 34, 20), [.4, 1.3, .3], "soul"); i.streak(P(4, 24, 3, 14, 9, 7), [.4, 1.3, .3], "soul"); drop(i, 5, 35, 1.4)
@add("!pray")
def _(i):
    i.poly(P(3, 32, 37, 32, 39, 39.6, 1, 39.6), "stone", 0, 2, 1.6); candle(i, 9, 33, 9, 2.6, z=3); candle(i, 31, 33, 7, 2.6, z=3); candle(i, 20, 33.6, 17, 3.3, z=4, s=1.25); [i.ball(x, 33, 3.4, "wax", 4, 1.3, .5) for x in (9, 20, 31)]
# ------------------------------------------------------------------ WEAPONS
@add("w:sword")
def _(i): sword(i, 5, 36, 35, 4, 2.6)
@add("w:mace")
def _(i):
    i.cap(4, 37, 25, 14, 1.7, 1.9, "darkwood"); i.path(P(6, 34.6, 13, 27), 2.3, "leather", 1, stripes=1); i.ball(4.4, 36.6, 2.2, "iron", 1)
    for a in np.linspace(0, 6.283, 9)[:-1]: c, q = np.cos(a), np.sin(a); i.poly([(28 - q * 3.4, 11 + c * 3.4), (28 + c * 11.4, 11 + q * 11.4), (28 + q * 3.4, 11 - c * 3.4)], "steel", 1, 1.6, 1.8)
    i.ball(28, 11, 7.4, "iron", 1); i.ball(28, 11, 3, "steel", 7); i.path(P(21, 15, 25, 19), 1.5, "brass", 4)
@add("w:spear")
def _(i):
    i.cap(2, 39, 26, 13, 1.35, 1.35, "wood"); i.poly(P(23, 11.6, 31.4, 8, 39, 1, 32.4, 9.4, 28.6, 17, 25.4, 14.4), "steel", 2, 1.8, 2.2); i.line(26, 14, 37, 3, .4, -.25); i.path(P(21, 14.6, 25, 18), 1.7, "brass", 2); i.path(P(20, 19, 24, 22, 22, 29), [1.6, 1.9, .5], "red", 1.4); i.path(P(19, 20, 17, 27), [1.3, .4], "red", 1); i.path(P(8, 32.4, 12, 28), 1.9, "leather", 1, stripes=1)
@add("w:flail")
def _(i):
    i.cap(4, 38, 15, 15, 1.9, 1.7, "darkwood"); i.path(P(5, 36, 9, 27.6), 2.4, "leather", 1, stripes=1); i.path(P(13, 15, 18, 16), 1.7, "brass", 2); chain(i, P(15.6, 14, 20, 5, 28, 7, 29, 17), 1.5)
    for a in np.linspace(0, 6.283, 10)[:-1]: c, q = np.cos(a), np.sin(a); i.poly([(29 - q * 2.2, 26 + c * 2.2), (29 + c * 11.6, 26 + q * 11.6), (29 + q * 2.2, 26 - c * 2.2)], "steel", 2, 1.4, 1.4)
    i.ball(29, 26, 7.4, "iron", 1); [i.poly([(x - 1.7, y + 1), (x, y - 4), (x + 1.7, y + 1)], "steel", 8, 1.2, 1.2) for x, y in P(27, 25, 32, 28, 28, 30.4)]
@add("w:bow")
def _(i):
    i.path(P(33, 3, 22, 5, 12, 14, 7, 25, 6, 36), [.9, 2, 2.5, 2, .9], "wood", 1); i.path(P(16.6, 9.6, 12, 14, 9.6, 19), 2.8, "leather", 2.4, stripes=2); i.path(P(33, 3, 6, 36), .42, "cream", 0, False); arrow(i, 34, 35, 5, 6.4, s=1.0, z=3); i.ball(33, 3, 1.4, "bone", 2); i.ball(6, 36, 1.4, "bone", 2)
@add("w:crossbow")
def _(i):
    i.path(P(3, 17, 9, 7, 20, 5, 31, 9, 37, 19), [1.1, 2.3, 2.9, 2.3, 1.1], "steel", 1) if False else i.path(P(4, 22, 6, 12, 15, 5, 26, 3, 35, 7), [1, 2.2, 2.8, 2.2, 1], "steel", 1); i.path(P(4, 22, 21, 19, 35, 7), .5, "cream", 5, False); i.poly(P(11, 5, 16, 1.6, 36, 31, 34, 38, 28, 37, 24, 28), "wood", 2, 2.6, 2.6); i.line(15, 6, 27, 25, .5, -.35); arrow(i, 22, 21, 9, 1, s=.95, z=7); i.path(P(23, 30, 19, 34, 21, 37), 1, "iron", 3); i.ball(22, 20, 2., "brass", 7); i.path(P(10, 6, 7, 2, 13, 1), .9, "iron", 0)
@add("w:knives")
def _(i):
    for k, (a, z) in enumerate(((-.62, 0), (0, 4), (.62, 2))): d = np.array([np.sin(a), -np.cos(a)]); p = np.array([20, 40.]); o = p + d * 5; t = p + d * 38; n = np.array([-d[1], d[0]]); i.poly([o + d * 11 - n * 2.6, o + d * 27 - n * 2.4, t, o + d * 24 + n * 2.6, o + d * 11 + n * 2.6], "steel", z, 1.4, 2.4); i.path([o, o + d * 10.4], 1.7, "ink" if k % 2 == 0 else "leather", z + .6, stripes=0); i.path([o + d * 10.6 - n * 3.2, o + d * 10.6 + n * 3.2], 1.2, "brass", z + 1); i.ring(*o, 1.8, .7, "iron", z=z + .6)
@add("w:longbow")
def _(i):
    i.path(P(36, 1, 34, 7, 25, 10, 14, 20, 9, 32, 6, 35, 1, 37), [1., 1.5, 2.2, 2.7, 2.2, 1.5, 1.], "darkwood", 1); i.path(P(20, 13.6, 14, 20, 11.6, 26), 2.9, "red", 2.4, stripes=2); i.path(P(36, 1, 38, 38, 1, 37), .42, "cream", 0, False); arrow(i, 38, 38.4, 6, 9, s=1.15, z=4, vane="red"); [i.path([(x - 1, y - 1.4), (x + 1.4, y + 1)], 1.3, "gold", 4) for x, y in P(27, 9.4, 8.8, 31)]
@add("w:wand")
def _(i):
    i.path(P(5, 37, 12, 29, 17, 26, 26, 13), [1.9, 1.7, 2.1, 1.3], "darkwood", 0); i.path(P(5, 37, 11, 30), 2.4, "blue", 1, stripes=1); i.path(P(24, 17, 23, 10, 28, 6, 33, 9, 31, 14), [1.4, 1.3, 1.2, 1., .5], "darkwood", 1); i.ball(28, 11, 3.4, "ice", 2); i.shine(28, 11, 13, "spark", 1.); i.dots(P(28, 11), 1.3, "spark"); i.dots(P(35, 4, 20, 5, 37, 17, 14, 14), .6, "spark"); i.lamp(28, 11, 5, "80a0ff", 1, 14)
@add("w:staff")
def _(i):
    i.path(P(6, 40, 10, 30, 12, 24, 19, 13), [1.8, 1.7, 2, 1.7], "wood", 0); i.path(P(18, 15, 14, 8, 19, 2), [1.7, 1.5, .7], "wood", 1); i.path(P(19, 13, 27, 15, 33, 11), [1.7, 1.5, .7], "wood", 1); i.path(P(19, 13, 22, 11), 1.6, "gold", 2); i.ball(25.6, 7, 6., "purple", 3, tint=.1); i.shine(25.6, 7, 13, "spark", .9); i.dots(P(25.6, 7), 1.7, "spark"); [i.path([(10 + k * 1.6, 29.6 - k * 3), (13.6 + k * 1.6, 31 - k * 3)], 1.1, "brass", 2) for k in range(2)]; i.lamp(25, 7, 7, "a090ff", 1, 16)
@add("w:tome")
def _(i):
    i.poly(P(1, 14, 18, 18, 39, 13, 39, 32, 20, 38, 1, 33), "darkwood", 0, 1.2, 1.2); i.blob(P(3, 12, 11, 10, 19.4, 15, 19.4, 34.6, 11, 30, 3, 31), "paper", z=1.4, h=2, bevel=3); i.blob(P(37, 11, 28, 9.6, 20.6, 15, 20.6, 34.6, 29, 29, 37, 30), "paper", z=1.4, h=2, bevel=3); i.path(P(20, 14, 20, 36), 1., "red", 3)
    for k in range(5): i.line(6, 15.4 + k * 3, 16, 17 + k * 3, .4, -.42); i.line(24, 17 + k * 3, 34, 14.6 + k * 3, .4, -.42)
    i.shine(20, 14, 16, "spark", .8); [i.streak([(x, 15), (x + d, 8), (x + d * .2, 1)], [1., 1.3, .2], "spark") for x, d in ((13, -3), (20, 1), (27, 3))]
@add("w:skulls")
def _(i):
    i.streak(P(1, 36, 6, 30, 12, 20), [.2, 3, 5], "spark", 5); i.streak(P(20, 39.6, 26, 36, 29, 29), [.2, 3, 5], "spark", 5); skull(i, 13, 12, 8.6, "bone", eye="spark", turn=.6, mouth=.8); skull(i, 29, 23, 8.2, "oldbone", eye="spark", turn=-.5, mouth=.3)
@add("w:censer")
def _(i): chain(i, P(34, 1, 26, 8, 19, 14), 1.4, "brass"); censer(i, 18, 27, 1.24); i.ring(35, 2.4, 2.4, .9, "gold", z=2); i.dots(P(31, 20, 5, 20, 34, 30, 3, 34), .7, "fire"); i.streak(P(10, 18, 6, 12, 10, 6), [.3, 1.4, .3], "ghost")
@add("w:bell")
def _(i):
    i.cap(27, 3, 21, 14, 2.3, 1.9, "darkwood", 1); i.ball(27.4, 2.8, 2.6, "brass", 1); i.blob(P(16, 12, 25.6, 17, 27, 26, 31, 34, 3, 23, 11, 19), "brass", z=0, h=6, bevel=7, curve=.5); i.path(P(3, 22.6, 16, 30.4, 31, 34.4), 2.1, "gold", 4); i.ball(13.6, 33, 3.3, "iron", 1); i.path(P(12.6, 18.6, 18, 22, 26, 23.6), .8, "gold", 6)
    for r in (8, 12): i.streak([(4 + np.cos(a) * r - 1, 32 + np.sin(a) * r) for a in np.linspace(1.4, 3.4, 6)][:0] or [(32 + np.cos(a) * r * .8, 22 + np.sin(a) * r) for a in np.linspace(-1.1, .9, 6)], .8, "holy")
@add("w:candlestick")
def _(i):
    i.path(P(4, 38, 24, 15), [1.7, 1.5], "gold", 0); [i.ball(4 + 20 * t, 38 - 23 * t, 2.7, "gold", .4) for t in (.22, .5, .78)]; i.ball(4, 37.6, 3.4, "gold", 1, 1, 1); i.ball(25, 14, 5.6, "gold", 1, 1, .5, turn=-49); i.cap(26, 13, 32, 6, 2.4, 2.1, "wax", 2); i.flame(33.4, 6, 9, 3.4, lean=.5); i.lamp(33, 4, 7, "ffa040", 1.2, 20); i.path(P(24, 16, 22.6, 20), .9, "wax", 4)
@add("w:beads")
def _(i):
    i.path(i.smooth(P(20, 3, 31, 7, 34, 16, 27, 24, 20, 27, 13, 24, 6, 16, 9, 7)) + [(20, 3)], .4, "rope", 0, False)
    q = np.array(i.smooth(P(20, 3, 31, 7, 34, 16, 27, 24, 20, 27, 13, 24, 6, 16, 9, 7), 12)); d = np.concatenate([[0], np.cumsum(np.hypot(*(q[1:] - q[:-1]).T))])
    for k in range(17): t = d[-1] * k / 17; i.ball(np.interp(t, d, q[:, 0]), np.interp(t, d, q[:, 1]), 2.35 if k % 4 else 3., "bone" if k % 4 else "blood", .5)
    i.cap(20, 28, 20, 32, .5, .5, "rope"); i.poly(P(18.2, 30.6, 21.8, 30.6, 21.8, 33, 24.6, 33, 24.6, 35.6, 21.8, 35.6, 21.8, 40, 18.2, 40, 18.2, 35.6, 15.4, 35.6, 15.4, 33, 18.2, 33), "gold", 1, 1, 1); i.shine(20, 34, 7, "holy", .6)
# ------------------------------------------------------------------ SKILLS, for the buttons and the choice of a class
@add("s:knight1")
def _(i): shield(i, 20, 20, 17, face=lambda: i.poly(P(17, 5, 23, 5, 23, 35, 17, 35), "red", 3.4, .4, .6))
@add("s:knight2")
def _(i):
    boot(i, 13, 24, 1.1, "steel", "iron", 4, True); i.streak(P(2, 34, 10, 30, 20, 29, 30, 30, 38, 34), [.4, 2.2, .4], "fire"); i.streak(P(5, 39, 20, 34, 35, 39), [.3, 1.6, .3], "fire"); [i.streak(P(x, 2, x, 14), [.2, .8], "ghost") for x in (7, 32, 36)]
def snare(i, x, y, s=1., z=0.):                                                # open jaws, seen a little from above
    e = lambda a, rx, ry, dy=0.: (x + np.cos(np.radians(a)) * rx * s, y + (dy + np.sin(np.radians(a)) * ry) * s)
    for a in range(200, 341, 20): q = e(a, 14, 7, -2); i.poly([e(a - 7, 16, 7.4, -2), (q[0], q[1] - 9.5 * s), e(a + 7, 16, 7.4, -2)], "steel", z - 6, 1.6, 1.4 * s)
    i.path([e(a, 16, 7.4, -2) for a in np.linspace(180, 360, 24)], 2.2 * s, "iron", z - 5); i.path([(x - 17 * s, y), (x + 17 * s, y)], 1.5 * s, "iron", z - 3); i.ball(x, y + s, 6.4 * s, "rust", z, .5, .5); i.ball(x, y + .4 * s, 2.4 * s, "blood", z + 3, .6, .5)
    i.path([e(a, 17, 9.4) for a in np.linspace(0, 180, 26)], 2.7 * s, "iron", z + 5)
    for a in range(24, 157, 22): q = e(a, 14.6, 8.4); i.poly([e(a - 7, 17, 9.4), (q[0], q[1] - 11 * s), e(a + 7, 17, 9.4)], "steel", z + 6, 1.8, 1.6 * s)
    for k in (-16.6, 16.6): i.ball(x + k * s, y, 3.6 * s, "rust", z + 7); i.ball(x + k * s, y, 1.4 * s, "brass", z + 11)
@add("s:ranger1")
def _(i): snare(i, 20, 23); i.path([(30, 32), (34, 36), (38, 38)], 1.3, "iron", 2)
@add("s:ranger2")
def _(i):
    for x, y in P(7, 24, 34, 25, 14, 31, 27, 32, 20.4, 38.6): arrow(i, x + 5.4, y - 23, x, y, s=1.02, vane="green", z=(y - 24) * .5)
@add("s:mage1")
def _(i):
    i.shine(20, 21, 18, "frost", .5); i.ring(20, 26, 15.6, 2., "ice", .5, 0, front=3); [crystal(i, 20 + np.cos(a) * 15.4, 27 + np.sin(a) * 7.4, 13 + 4 * np.sin(a), 3.4, np.cos(a) * 26, z=2 + 6 * np.sin(a)) for a in np.linspace(0, 6.283, 9)[:-1] + .39]
@add("s:mage2")
def _(i):
    i.shine(23, 17, 17, "fire", 1); i.streak(P(1, 39, 9, 30, 21, 19), [.3, 5, 9], "fire", 8); i.streak(P(1, 27, 8, 21, 18, 15), [.2, 2.4, 6], "ember"); i.streak(P(13, 39, 20, 31, 27, 22), [.2, 2.4, 6], "ember"); i.light(10.4 - np.hypot(i.X - 24, i.Y - 16), "fire", 8)
@add("s:cleric1")
def _(i):
    i.shine(20, 24, 19, "holy", .7); [i.streak([(20 + np.cos(a) * r, 28 + np.sin(a) * r * .46) for a in np.linspace(0, 6.283, 30)], w, "holy") for r, w in ((17.4, 1.9), (12.4, .8))]
    for x, y, h in ((-15.6, 24, 11), (15.6, 24, 11), (-10, 36, 9), (10, 36, 9)): i.streak([(20 + x, y), (20 + x, y - h)], [1.3, .2], "holy")
    i.streak(P(20, 31, 20, 3), 2.6, "holy", 2.4); i.streak(P(12, 12.4, 28, 12.4), 2.5, "holy", 2.4)
@add("s:cleric2")
def _(i):
    i.shine(20, 19, 20, "holy", .9); [i.streak([(20 + np.cos(a) * 6, 19 + np.sin(a) * 6), (20 + np.cos(a) * (19 if k % 2 else 13), 19 + np.sin(a) * (19 if k % 2 else 13))], [2.4, .3], "holy") for k, a in enumerate(np.linspace(0, 6.283, 17)[:-1] + .19)]; i.light(8 - np.hypot(i.X - 20, i.Y - 19), "holy", 7)
def _dodge(i, body):
    [i.streak(P(a, y, b, y), [.1, 1.], "ghost") for y, a, b in ((9, 0, 11), (16, 2, 13), (23, 0, 11), (31, 3, 12))]; body()
@add("s:knight0")
def _(i): _dodge(i, lambda: boot(i, 15, 34, 1.42, "steel", "iron", 4, True))
@add("s:ranger0")
def _(i): _dodge(i, lambda: boot(i, 15, 34, 1.42, "leather", "hide", 4))
@add("s:mage0")
def _(i): _dodge(i, lambda: (i.blob(P(14, 2, 29, 2, 34, 20, 39, 37, 31, 34, 25, 39, 18, 34, 10, 37, 13, 20), "blue", z=1, h=5, bevel=7, curve=.45), [i.line(*a, *b, .5, -.18) for a, b in ((P(20, 6)[0], P(18, 34)[0]), (P(26, 8)[0], P(31, 34)[0]), (P(23, 12)[0], P(25, 38)[0]))], i.path(P(11, 35, 18, 32.6, 25, 37, 31, 32.6, 38, 35.4), 1., "gold", 7)))
@add("s:cleric0")
def _(i): _dodge(i, lambda: (ALL["twice"](j := Icon(i.n, i.ss)), i.path(P(18, 2, 19, 18), 3.2, "bone", 2), i.path(P(25, 2, 24, 18), 1.7, "bone", 2), i.ball(21, 21, 5, "bone", 3), i.ball(16.6, 28, 4.6, "bone", 3), [i.path([(24, 23 + k * 1.2), (30, 26 + k * 1.6), (38.6 - k * 1.8, 30.6 + k * 1.1)], 1.7, "bone", 3 + k * .5) for k in range(4)], i.path(P(14, 34.6, 27, 36.4, 37, 36.4), 1.3, "leather", 2), i.path(P(21, 26, 26, 31, 27, 36), 1.3, "leather", 8), i.path(P(15, 19, 21, 21.6, 27, 19), 1.4, "leather", 8)))
# ------------------------------------------------------------------ WHO
def _shoulders(i, mat, trim): i.blob(P(1, 41, 4, 33, 13, 30, 27, 30, 36, 33, 39, 41), mat, z=-3, h=4, bevel=5, curve=.4); i.path(P(12, 32, 20, 35, 28, 32), 1.2, trim, 2)
@add("c:knight")
def _(i):
    _shoulders(i, "red", "gold"); skull(i, 20, 19, 9.6, "bone", eye="fire"); i.blob(P(9, 19, 9.6, 9, 15, 3.6, 25, 3.6, 30.4, 9, 31, 19, 28, 17.4, 24, 16.6, 16, 16.6, 12, 17.4), "steel", z=8, h=5, bevel=6, curve=.45); i.poly(P(18.6, 15, 21.4, 15, 21, 25, 20, 26, 19, 25), "steel", 13, 1, 1); i.path(P(9.4, 17.6, 14, 16.4, 20, 16, 26, 16.4, 30.6, 17.6), 1.2, "gold", 13); i.path(P(20, 3, 20, 14), 1.2, "gold", 13)
    for q in (-1, 1): i.poly([(20 + q * 10.6, 17), (20 + q * 11, 28), (20 + q * 7.4, 30), (20 + q * 8.4, 18)], "steel", 9, 1.4, 1.4)
    i.path(P(20, 4, 14, 0, 6, 3), [1.4, 2.6, .8], "red", 7)
@add("c:ranger")
def _(i):
    _shoulders(i, "green", "brass"); i.blob(P(20, 1, 30, 7, 34, 20, 31, 33, 25, 36, 15, 36, 9, 33, 6, 20, 10, 7), "green", z=0, h=6, bevel=8, curve=.5); i.blob(P(20, 8, 27.4, 13, 28, 23, 24, 31.4, 16, 31.4, 12, 23, 12.6, 13), "ink", z=6, h=-1, bevel=2, over=True); skull(i, 20, 20, 7.4, "oldbone", z=2, eye="soul"); m = (np.hypot((i.X - 20) / 8, (i.Y - 21) / 11.6) < 1) & (i.M != "oldbone") & (i.M != "void"); i.dye(m, "ink"); i.path(P(12.4, 12.6, 20, 7.6, 27.6, 12.6), 1., "brass", 8); i.poly(P(31, 9, 38, -1, 39, 9, 33, 17), "cream", 5, 1, 1.4); i.line(32, 14, 37.6, 2, .4, -.3)
@add("c:mage")
def _(i):
    _shoulders(i, "blue", "gold"); skull(i, 20, 23, 8.6, "bone", eye="spark"); i.ball(20, 17, 18.6, "blue", 6, 1, .28, turn=-5, flat=.6); i.blob(P(10, 16, 13, 8, 18, 3, 30, -1, 34, 3, 28, 6, 29.6, 14, 20, 18.6), "blue", z=8, h=5, bevel=6, curve=.45); i.path(P(10.6, 14.6, 20, 17.6, 29.6, 13.4), 1.5, "gold", 13); i.ball(20, 16.6, 1.9, "ice", 15); i.dots(P(20, 16.4), .6, "spark")
@add("c:cleric")
def _(i):
    _shoulders(i, "cream", "gold"); i.streak([(20 + np.cos(a) * 16.6, 17 + np.sin(a) * 16.6) for a in np.linspace(2.5, 7.0, 28)], 1.1, "holy"); i.shine(20, 14, 18, "holy", .35); i.blob(P(20, 3, 30, 8, 32.6, 20, 31, 33, 25, 37, 15, 37, 9, 33, 7.4, 20, 10, 8), "cream", z=0, h=5, bevel=7, curve=.5); i.ball(20, 21, 9.4, "ink", 5, 1, 1.15, flat=.1, over=True); skull(i, 20, 19.6, 8.2, "bone", z=3, eye="holy"); i.path(P(11, 14, 14, 10, 20, 8.6, 26, 10, 29, 14), 1.3, "gold", 9); i.ball(20, 8.6, 1.7, "blood", 10)
@add("c:skull")
def _(i): skull(i, 20, 17, 14, "bone")
@add("c:king")
def _(i):
    skull(i, 20, 23, 11.6, "bone", eye="ember", mouth=.7); [i.poly([(20 + x - 2.6, 13), (20 + x * 1.35, h), (20 + x + 2.6, 13)], "gold", 9 - abs(x) * .4, 1.8, 1.8) for x, h in ((-10, 2), (-5, 4), (0, -.4), (5, 4), (10, 2))]; i.path(P(8.6, 14, 20, 17.4, 31.4, 14), 2.2, "gold", 11); [i.ball(x, y, 1.5, "blood", 14) for x, y in P(12.6, 15, 20, 16.6, 27.4, 15)]
# ------------------------------------------------------------------ what waits behind a door, what it pays
@add("d:gold")
def _(i): [coin(i, x, y, 6.4, "gold", z, .6, False, 2.2) for x, y, z in ((11, 33, 0), (28, 33, 1), (20, 29, 5), (12, 25, 7), (26, 23, 9), (19, 18, 12))]; i.shine(20, 16, 7, "holy", .8)
@add("d:life")
def _(i): i.blob(P(20, 37, 6, 24, 4, 13, 10, 6, 17, 7, 20, 12, 23, 7, 30, 6, 36, 13, 34, 24), "blood", z=0, h=8, bevel=11, curve=.5); i.line(11, 11, 9, 16, 1., .35); i.shine(14, 15, 8, "blood", .5)
@add("d:lost")
def _(i): i.streak(P(12, 13, 14, 5, 22, 3.6, 28, 9, 26, 17, 20, 21, 20, 27), 2.6, "ghost", 2.6); i.light(3 - np.hypot(i.X - 20, i.Y - 34), "ghost", 2.6)

# ------------------------------------------------------------------ what an element does to a weapon
def element(i, e):
    m = i.H > -50; up = np.roll(m, int(2 * i.ss * i.n / 40.), 0); edge = m & ~up & (i.Y < 34); ys, xs = np.nonzero(edge); r = np.random.default_rng(7); k = np.argsort(i.X[ys, xs]); pts = [(i.X[ys[j], xs[j]], i.Y[ys[j], xs[j]]) for j in k[np.linspace(2, len(k) - 3, 7).astype(int)]] if len(k) > 8 else []
    metal = np.isin(i.M.astype(str), ["steel", "iron", "gold", "brass", "bone", "cream", "paper", "wax"])
    if e == "fire":
        for q, (x, y) in enumerate(pts): h = 7 + (q * 5 % 4) * 1.7; i.flame(x, min(y + 2.4, 39), min(h, y + 3), 2.3 + q % 3 * .4, glow=q % 2 == 0); i.lamp(x, y, 5, "ff8a30", .6, 13)
    if e == "frost":
        i.dye(metal, "ice")
        for q, (x, y) in enumerate(pts): crystal(i, x, y + 2.6, 5.6 + q % 3 * 1.6, 1.5, (q % 3 - 1) * 24, z=9)
        i.shine(20, 18, 17, "frost", .35); i.dots(P(5, 7, 35, 30, 31, 3, 9, 33), .6, "frost")
    if e == "spark":
        for a, b in zip(pts[:-1:2], pts[1::2]): i.bolt(a[0], a[1] + 1, b[0], b[1] - 2, .8, "spark", 2.6, 4)
        if pts: i.bolt(*pts[1], max(pts[1][0] - 7, 1), max(pts[1][1] - 8, 1), .7, "spark", 1.8, 3); i.bolt(*pts[5], min(pts[5][0] + 7, 39), min(pts[5][1] + 11, 39), .7, "spark", 1.8, 4)
        i.shine(20, 18, 18, "spark", .45); i.lamp(20, 15, 9, "7088ff", .9, 22)
    if e == "rot":
        i.dye(metal, "rot")
        for q, (x, y) in enumerate(pts[1:6]): below = i.Y[(i.H > -50) & (abs(i.X - x) < .3)]; yb = float(below.max()) if len(below) else y; drop(i, x, min(yb + 3.4 + q % 2 * 2, 38), 1.3 + q % 2 * .4, "rot", 9); i.ball(x, y + .6, 1.5, "rot", 9, tint=.1)
        i.shine(20, 20, 17, "rot", .3); i.dots(P(6, 9, 34, 8, 36, 24), .7, "rot")
for _w in "sword mace spear flail bow crossbow knives longbow wand staff tome skulls censer bell candlestick beads".split():
    for _e in "fire frost spark rot".split(): ALL["w:%s:%s" % (_w, _e)] = (lambda w, e: lambda i: (ALL["w:" + w](i), element(i, e)))(_w, _e)

# ------------------------------------------------------------------ signs of the hud. Sixteen ways: 0 up, clockwise
def way(k, r, a=0.): t = k * .3926991 + np.radians(a); return 20 + np.sin(t) * r, 20 - np.cos(t) * r
def threat(k):
    def f(i):
        out = [way(k, 16.4, a) for a in np.linspace(-50, 50, 21)]; w = np.sin(np.linspace(0, np.pi, 21)) ** .8; i.streak(out, list(.4 + 3.4 * w), "fire", 4); i.streak([way(k, 10.6, a) for a in np.linspace(-30, 30, 11)], list(.2 + 1.3 * np.sin(np.linspace(0, np.pi, 11))), "ember", 2)
        for a, l in ((-27, 5), (-10, 8.4), (10, 8.4), (27, 5)): i.streak([way(k, 15, a), way(k, 15 - l, a * .7)], [1.5, .2], "fire", 3)
    return f
def wound(k):
    def f(i):
        w = np.sin(np.linspace(0, np.pi, 21)); i.path([way(k, 16, a) for a in np.linspace(-48, 48, 21)], list(.3 + 3.2 * w), "blood", 3)
        for a, l in ((-20, 5), (3, 8), (19, 4)): i.path([way(k, 15, a), way(k, 15 - l, a)], [1.3, .3], "blood", 2)
    return f
def pointer(k): return lambda i: i.poly([way(k, 17), way(k, 17, 132), way(k, 6, 180), way(k, 17, 228)], "bone", 0, 5, 3)
for _k in range(16): ALL["threat:%d" % _k] = threat(_k); ALL["wound:%d" % _k] = wound(_k); ALL["way:%d" % _k] = pointer(_k)
@add("p:help")
def _(i): i.shine(20, 20, 18, "blood", .8); hand(i, 20, 21, 1.02); i.lamp(20, 40, 12, "ff3020", 1., 26)
@add("p:here")
def _(i): i.path([(14, 38), (14, 4)], 1.5, "wood"); i.poly([(14.5, 5), (36, 8), (30, 14), (35, 21), (14.5, 21)], "red", 1, 2, 2); i.ball(14, 3.6, 2.4, "gold", 2); i.ball(22, 13, 3, "gold", 4, .8, .4)
@add("p:run")
def _(i): boot(i, 21, 21, 1.02, "leather"); [i.streak([(1, y), (9, y)], [.3, 1.4], "fire") for y in (13, 20, 27, 34)]
@add("p:hold")
def _(i): [i.path([(13 + k * 14, 8), (13 + k * 14, 32)], 3.6, "bone") for k in (0, 1)]
@add("p:cog")
def _(i):
    for a in range(8): i.path([way(a * 2, 8), way(a * 2, 17)], 3.2, "iron")
    i.ring(20, 20, 11, 4., "iron", .9, 1); i.ball(20, 20, 3, "ink", -4)
@add("p:back")
def _(i): i.path([(33, 20), (12, 20)], 2.8, "bone"); i.path([(19, 10), (9, 20), (19, 30)], 2.8, "bone", 1)
@add("p:friends")
def _(i): skull(i, 11.5, 22, 8, "oldbone"); skull(i, 28.5, 22, 8, "oldbone"); skull(i, 20, 18, 9.4, "bone", z=9)
@add("p:lock")
def _(i): i.path([(13, 20), (13, 13), (16, 8), (20, 6.6), (24, 8), (27, 13), (27, 20)], 2.2, "iron"); i.poly([(8, 19), (32, 19), (32, 36), (8, 36)], "brass", 1, 3, 2); i.ball(20, 26, 2.6, "ink", 6); i.path([(20, 27), (20, 32)], 1.3, "ink", 6)

# ------------------------------------------------------------------ THE LOW SKY: what one carries ("t:" + its name in rules/things.json and story/items.json), and signs
def flask(i, mat, glow, x=20, y=0, wax="red"):                                       # round, stoppered, half full of something
    i.ball(x, y + 26, 12.6, "glass", 0, flat=.6); i.cap(x, y + 14, x, y + 8, 4.2, 4.2, "glass", 1); i.path(P(x - 5, y + 8.4, x + 5, y + 8.4), 1.8, "glass", 4); i.cap(x, y + 6.4, x, y + 2.6, 3.4, 3., "darkwood", 0); i.path(P(x - 3, y + 6.6, x + 3, y + 6.6), 1.5, wax, 3)
    i.blob(P(x - 11, y + 24, x - 5, y + 25.4, x + 3, y + 23.6, x + 11, y + 24.6, x + 10, y + 31, x + 5, y + 36.6, x - 5, y + 36.6, x - 10, y + 31), mat, z=7, h=5, bevel=7, curve=.5); i.shine(x + 2, y + 30, 11, glow, .55); i.line(x - 8.4, y + 21, x - 6, y + 17.6, .9, .45); i.line(x - 9.4, y + 27, x - 9.4, y + 24, .7, .4)
@add("t:red_flask")
def _(i): flask(i, "blood", "blood")
@add("t:green_flask")
def _(i): flask(i, "rot", "rot", wax="green")
@add("t:blue_flask")
def _(i): flask(i, "blue", "frost", wax="blue")
@add("t:still")
def _(i): flask(i, "salt", "ghost", wax="cream"); i.path(P(13, 11.6, 20, 13.4, 27, 11.6), 1.1, "rope", 6, stripes=2)
@add("t:again")
def _(i): flask(i, "purple", "soul", wax="gold"); i.streak([(20 + np.cos(t) * 6, 30 + np.sin(t) * 5) for t in np.linspace(.4, 5.4, 11)], [.3, 1.2, .5], "soul")
@add("t:knock")
def _(i):
    flask(i, "ink", "ember", wax="ink"); i.streak(P(20, 26, 17, 30, 21, 32, 19, 36), [.4, 1.2, .3], "ember"); [i.streak([(20 + d * (14 + k * 3), 20 + k * -2), (20 + d * (15.6 + k * 3), 26), (20 + d * (14 + k * 3), 32 + k * 2)], [.2, 1., .2], "ghost") for d in (-1, 1) for k in (0, 1)]
@add("t:soup")
def _(i):
    smoke(i, P(15, 13, 11, 8, 17, 5, 14, 0), [1, 1.6, 1.3, .4], "wool", -4); smoke(i, P(25, 13, 29, 8, 23, 4, 27, 0), [1, 1.6, 1.3, .4], "wool", -4)
    i.blob(P(4, 19, 36, 19, 34, 29, 27, 36, 13, 36, 6, 29), "darkwood", z=0, h=8, bevel=10, curve=.5); i.ball(20, 19, 16.4, "wood", 8, 1, .30, flat=.2); i.ball(20, 19.4, 14, "bronze", 9, 1, .24, flat=.15, over=True); [i.ball(x, y, r, m, 11, 1, .6) for x, y, r, m in ((13, 19, 2., "cheese"), (22, 20.6, 1.8, "red"), (27, 18.4, 1.6, "green"))]; i.cap(27, 16, 36, 4, 1.3, 1.7, "wood", 12)
@add("t:lamp_oil")
def _(i):
    i.blob(P(12, 16, 28, 16, 31, 22, 31, 36, 9, 36, 9, 22), "bronze", z=0, h=7, bevel=8, curve=.5); i.cap(20, 16, 20, 9, 3.6, 3., "brass", 1); i.path(P(27, 20, 34, 15, 38, 8), [2.2, 1.7, 1.2], "bronze", 1); i.ring(8, 25, 5.4, 1.4, "brass", 1.2, -1); i.path(P(9.4, 27, 20, 29, 30.6, 27), 1.3, "brass", 8); drop(i, 37, 16, 2., "cheese", 6); i.flame(20, 8.6, 8.4, 3.)
@add("t:moss")
def _(i):
    i.blob(P(4, 34, 9, 24, 19, 21, 31, 24, 37, 33, 30, 38, 11, 38), "stone", z=0, h=6, bevel=7, curve=.4); r = np.random.default_rng(3)
    for k in range(46): a, q = r.random() * 6.28, r.random() ** .5; x, y = 20 + np.cos(a) * 14 * q, 23 + np.sin(a) * 8 * q; i.ball(x, y, 1.6 + r.random() * 2., "green", 7 + (1 - q) * 4 + r.random(), tint=r.random() * .16 - .05)
    [i.streak([(x, y + 6), (x + d, y)], [.5, .3], "rot") for x, y, d in ((13, 9, -1), (20, 6, 1), (27, 10, 1.5))]; i.dots(P(12, 9, 21, 6, 28.6, 10), 1., "rot")
@add("t:milk")
def _(i):
    i.blob(P(11, 14, 29, 14, 32, 24, 29, 37, 11, 37, 8, 24), "cream", z=0, h=7, bevel=9, curve=.5, tint=-.12); i.ring(32, 24, 6, 1.7, "cream", 1.2, -1); i.ball(20, 13, 9.6, "cream", 6, 1, .32, flat=.3); i.ball(20, 13.4, 7.6, "salt", 8, 1, .26, flat=.15, over=True); i.path(P(27, 14, 28.6, 20, 27.4, 26), [1.2, 1.2, 1.6], "salt", 9); i.line(14, 22, 16, 30, .5, -.3); i.line(16, 30, 13, 34, .5, -.3)
@add("t:feather")
def _(i):
    i.blob(P(34, 3, 25, 6, 13, 18, 8, 30, 14, 31, 26, 25, 35, 14), "ink", z=0, h=2.6, bevel=4, curve=.4, tint=.22); i.path(P(33, 4, 20, 18, 11, 29, 5, 38), [.5, .9, 1.1, 1.2], "tooth", 4); [i.line(20 + k * 3.4 - 6, 21 - k * 3.6 + 5, 27 + k * 3 - 6, 23 - k * 3.6 + 3, .5, -.3) for k in range(5)]; i.clear(P(28, 27, 23, 20.6, 33, 22)); i.streak(P(29, 7, 17, 17, 12, 25), [.2, .7, .2], "ghost")
@add("t:wax")
def _(i): candle(i, 20, 33, 13, 6.4, 0, True); i.ball(20, 35, 12.6, "wax", -2, 1, .30, flat=.5, tint=-.06); i.ball(12, 34, 3, "wax", 2, 1, .6); i.ball(29, 35, 2.6, "wax", 2, 1, .6)
@add("t:salt")
def _(i): ALL["salt"](i)
@add("t:tooth")
def _(i):
    i.blob(P(14, 5, 22, 3, 29, 7, 30, 16, 26, 27, 17, 38, 14.6, 37, 17, 25, 12, 14), "tooth", z=0, h=6, bevel=7, curve=.5); i.blob(P(13, 6, 21, 2.6, 30, 7, 28, 12, 21, 10, 14, 12), "blood", z=4, h=2, bevel=3, tint=-.05); i.line(21, 15, 20.6, 26, .5, -.2); i.line(25, 14, 23, 24, .4, .2)
@add("t:iron")
def _(i):
    ALL["nails"](i); i.poly(P(4, 29, 14, 23, 33, 27, 24, 35), "iron", 9, 2.6, 2, tint=.05); i.poly(P(4, 29, 24, 35, 24, 39, 4, 33), "iron", 9, 1, 1, tint=-.05); i.poly(P(24, 35, 33, 27, 33, 31, 24, 39), "iron", 9, 1, 1); i.ball(15, 28.4, 1.6, "ink", 13); i.ball(23.6, 30.4, 1.6, "ink", 13)
def band(i, mat, gem, glow): i.ring(20, 24, 12, 3.0, mat, .92, 0, front=2); i.poly(P(14, 11, 17, 6, 23, 6, 26, 11, 20, 17), gem, 8, 2.6, 2.4); i.shine(20, 11, 8, glow, .7); i.path(P(13.4, 13.4, 16, 16, 20, 18, 24, 16, 26.6, 13.4), 1.3, mat, 7)
@add("t:marrable_ring")
def _(i): band(i, "gold", "ice", "frost")
@add("t:odd_ring")
def _(i): band(i, "bronze", "blood", "ember")
@add("t:kings_ring")
def _(i): band(i, "gold", "ink", "soul")
def key(i, mat, s=1.):
    i.ring(12, 12, 6.4, 2.2, mat, 1, 1); i.cap(16.4, 16.4, 33, 33, 1.9, 1.9, mat, 0); i.poly(P(27, 30, 31, 26, 36, 31, 32, 35), mat, 1, 1.4, 1.2); i.poly(P(22.4, 26, 26, 22.4, 30, 26.4, 26.4, 30), mat, 1, 1.4, 1.2); i.ball(12, 4.6, 2.2, mat, 2); i.ball(4.8, 12, 2.2, mat, 2)
@add("t:cathedral_key")
def _(i): key(i, "gold"); i.shine(12, 12, 12, "holy", .5)
@add("t:house_key")
def _(i): key(i, "iron"); i.path(P(10, 6, 6, 1, 14, 0, 18, 6), .9, "red", 3)
@add("t:register")
def _(i): ALL["thickbook"](i)
@add("t:my_spoon")
def _(i): i.cap(17, 21, 34, 38, 1.4, 2.2, "oldbone", 0); i.blob(P(5, 8, 11, 3, 18, 7, 22, 15, 20, 22, 13, 21, 6, 16), "steel", z=1, h=3, bevel=4, curve=.5); i.blob(P(8, 9, 12, 6, 17, 10, 19, 16, 17.6, 19, 13, 18, 9, 14), "iron", z=2, h=1, bevel=3, over=True)
@add("t:linnet_shoe")
def _(i): boot(i, 13, 27, .92, "red", "hide", 0); i.path(P(12, 17, 17, 19, 21, 17), 1.1, "cream", 6); i.streak(P(21, 17, 26, 12), [.5, .3], "holy")
@add("t:tam_star")
def _(i): i.shine(20, 20, 19, "frost", .9); i.light(np.minimum(7.5 - abs(i.X - 20) * .9 - abs(i.Y - 20) * .34 + 3, 7.5 - abs(i.Y - 20) * .9 - abs(i.X - 20) * .34 + 3) * .8, "spark", 5.); i.dots(P(8, 9, 32, 30, 31, 8), .8, "holy")
@add("t:agnes_tongue")
def _(i): i.cap(20, 4, 20, 27, 2.2, 3.2, "bronze", 0); i.ring(20, 5, 4, 1.4, "bronze", 1, 1); i.ball(20, 31, 6.8, "bronze", 2); i.path(P(14, 29, 20, 32, 26, 29), .8, "gold", 8); i.shine(20, 31, 13, "ember", .4)
@add("t:letter")
def _(i): i.poly(P(5, 10, 34, 7, 36, 30, 7, 34), "paper", 0, 1, 1); i.line(5, 10, 21, 22, .6, -.4); i.line(34, 7, 21, 22, .6, -.4); i.ball(21, 22, 4.4, "red", 3, flat=.6); i.ball(21, 22, 2.2, "blood", 6, flat=.3)
@add("p:bag")
def _(i):
    i.path(P(8, 17, 9, 6, 20, 2, 31, 6, 32, 17), 1.7, "hide", -2); i.blob(P(5, 14, 35, 14, 37, 26, 34, 37, 6, 37, 3, 26), "leather", z=0, h=8, bevel=9, curve=.5); i.blob(P(4, 13, 36, 13, 36, 21, 29, 28, 11, 28, 4, 21), "leather", z=6, h=3, bevel=4, curve=.4, tint=.07); i.path(P(5, 21, 11, 27.4, 29, 27.4, 35, 21), .7, "hide", 10, stripes=2)
    i.poly(P(16.6, 23, 23.4, 23, 23.4, 33, 16.6, 33), "hide", 9, 1.4, 1.2); i.ring(20, 30, 3.4, 1.3, "gold", .9, 12)
@add("p:journal")
def _(i):
    i.poly(P(3, 9, 19, 12, 19, 36, 3, 32), "paper", 0, 1.6, 3, curve=.3); i.poly(P(37, 9, 21, 12, 21, 36, 37, 32), "paper", 0, 1.6, 3, curve=.3); i.path(P(2, 33.6, 20, 38, 38, 33.6), 1.5, "red", -1); [i.line(6, 15 + k * 4, 16, 16.8 + k * 4, .5, -.45) for k in range(4)]; [i.line(24, 16.8 + k * 4, 34 - (k % 2) * 4, 15 + k * 4, .5, -.45) for k in range(4)]
    i.path(P(38, 1, 31, 8, 25, 19), [2.6, 2., .5], "cream", 6); i.line(36, 3, 27, 15, .4, -.3)
@add("p:talk")
def _(i): i.blob(P(4, 12, 9, 5, 20, 3, 31, 5, 36, 12, 34, 21, 26, 26, 19, 26.6, 10, 36, 11.6, 25, 5, 20), "bone", z=0, h=3, bevel=4, curve=.4); [i.ball(x, 15, 1.9, "ink", 6, flat=.4) for x in (12.6, 20, 27.4)]
@add("p:door")
def _(i):
    i.poly([(6, 38), (6, 14), (9, 7), (20, 2), (31, 7), (34, 14), (34, 38)], "stone", 0, 2, 2.4); i.poly([(10, 38), (10, 15), (13, 10), (20, 6.4), (27, 10), (30, 15), (30, 38)], "wood", 1, .8, 1.); [i.line(x, 9, x, 37, .5, -.35) for x in (15, 20, 25)]; [i.path(P(10, y, 24, y), 1.3, "iron", 4) for y in (16, 30)]; i.ring(25.6, 24, 2.4, 1., "gold", 1, 6)
@add("p:chest")
def _(i):
    i.poly(P(4, 21, 36, 21, 35, 37, 5, 37), "wood", 0, 3, 3); i.blob(P(3, 20, 5, 10, 12, 6, 28, 6, 35, 10, 37, 20), "wood", z=2, h=5, bevel=6, curve=.4, tint=.05); [i.path(P(x, 7, x, 37), 1.6, "iron", 7) for x in (9.6, 30.4)]; i.path(P(3, 20.6, 37, 20.6), 1.5, "iron", 7); i.poly(P(16, 17, 24, 17, 24, 27, 20, 30, 16, 27), "gold", 9, 1.6, 1.4); i.ball(20, 22, 1.5, "ink", 13)
@add("p:hand")
def _(i): hand(i, 20, 21, 1.02)
