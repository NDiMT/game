"""Things that several icons share. Every part draws into an Icon of paint.py; places in a square of 40."""
import numpy as np
from paint import Icon

def _ax(x0, y0, x1, y1): d = np.array([x1 - x0, y1 - y0], float); l = np.hypot(*d); u = d / l; return u, np.array([-u[1], u[0]]), l
def at(o, u, n, a, b): return (o[0] + u[0] * a + n[0] * b, o[1] + u[1] * a + n[1] * b)

def sword(i, x0, y0, x1, y1, w=2.0, mat="steel", hilt="brass", z=0., grip="leather", tint=0.):
    u, n, l = _ax(x0, y0, x1, y1); o = (x0, y0); g = l * .26
    i.poly([at(o, u, n, g, -w), at(o, u, n, l * .86, -w * .78), at(o, u, n, l, 0), at(o, u, n, l * .86, w * .78), at(o, u, n, g, w)], mat, z, h=1.5, bevel=w * .95, tint=tint)
    a, b = at(o, u, n, g + 1.5, 0), at(o, u, n, l * .7, 0); i.line(*a, *b, .38, -.26)
    i.path([at(o, u, n, 1, 0), at(o, u, n, g, 0)], 1.25, grip, z + .3, stripes=0, tint=tint)
    for k in np.arange(2, g, 1.6): p, q = at(o, u, n, k, -1.4), at(o, u, n, k + .7, 1.4); i.line(*p, *q, .3, -.2)
    i.path([at(o, u, n, g + .9, -w * 2.7), at(o, u, n, g, 0), at(o, u, n, g + .9, w * 2.7)], [.95, 1.35, .95], hilt, z + .9, tint=tint); i.ball(*at(o, u, n, .3, 0), 1.9, hilt, z + .4, tint=tint)
def dagger(i, x0, y0, x1, y1, **k): sword(i, x0, y0, x1, y1, **k)
def arrow(i, x0, y0, x1, y1, head="steel", wood="wood", vane="cream", z=0., s=1.):
    u, n, l = _ax(x0, y0, x1, y1); o = (x0, y0); i.cap(*at(o, u, n, 1, 0), *at(o, u, n, l - 4 * s, 0), .72 * s, .72 * s, wood, z)
    for k in (-1, 1): i.poly([at(o, u, n, .6, k * .4), at(o, u, n, -1.4 * s, k * 2.6 * s), at(o, u, n, 4.4 * s, k * 2.6 * s), at(o, u, n, 7.2 * s, k * .4)], vane, z - .2, h=.7, bevel=.8); [i.line(*at(o, u, n, a, k * 2.6), *at(o, u, n, a + 1.8, k * .5), .22, -.25) for a in (1, 3)]
    i.poly([at(o, u, n, l - 6.2 * s, -2.3 * s), at(o, u, n, l, 0), at(o, u, n, l - 6.2 * s, 2.3 * s), at(o, u, n, l - 4.7 * s, 0)], head, z + .3, h=1.3, bevel=1.7 * s)
def skull(i, x, y, r, mat="bone", z=0., jaw=True, turn=0., eye=None, mouth=0., tint=0.):                    # turn: -1 looks left, 1 right; mouth 0..1 open
    t = turn * r * .22
    if jaw:
        i.blob([(x - r * .52 + t, y + r * .55), (x - r * .48 + t, y + r * (1.12 + mouth * .5)), (x - r * .2 + t * 1.4, y + r * (1.38 + mouth * .55)), (x + r * .2 + t * 1.4, y + r * (1.38 + mouth * .55)), (x + r * .48 + t, y + r * (1.12 + mouth * .5)), (x + r * .52 + t, y + r * .55)], mat, z=z - .2, h=r * .4, bevel=r * .35, tint=tint - .06)
        if mouth: i.dent(x + t * 1.3, y + r * (.92 + mouth * .22), r * .34, 1, .35 + mouth * .8)
    i.ball(x, y, r, mat, z, 1., .92, tint=tint); i.blob([(x - r * .78 + t, y + r * .1), (x - r * .62 + t, y + r * .72), (x - r * .3 + t * 1.2, y + r * .98), (x + r * .3 + t * 1.2, y + r * .98), (x + r * .62 + t, y + r * .72), (x + r * .78 + t, y + r * .1)], mat, z=z + r * .25, h=r * .36, bevel=r * .42, tint=tint)
    for k in (-1, 1): i.dent(x + k * r * .38 + t * 1.3, y + r * .20, r * .27, 1.05, 1.1, turn=k * 12)
    i.hole([(x + t * 1.8, y + r * .42), (x - r * .13 + t * 1.6, y + r * .68), (x + r * .13 + t * 1.6, y + r * .68)])
    if r > 6.5:                                                                                                  # two rows of teeth
        for q, h in ((.80, .17), (1.0 + mouth * .5, .15)):
            i.blob([(x - r * .4 + t * 1.3, y + r * q), (x + r * .4 + t * 1.3, y + r * q), (x + r * .36 + t * 1.3, y + r * (q + h)), (x - r * .36 + t * 1.3, y + r * (q + h))], "tooth" if mat in ("bone", "oldbone", "tooth") else mat, z=z + r * .62, h=.5, bevel=.6, tint=tint - (.12 if mat == "oldbone" else .02))
        for k in (-.27, -.09, .09, .27): i.line(x + k * r + t * 1.3, y + r * .84, x + k * r + t * 1.3, y + r * .95, r * .022 + .06, -.3); mouth or i.line(x + k * r + t * 1.3, y + r * 1.03, x + k * r + t * 1.3, y + r * 1.14, r * .022 + .06, -.3)
        if not mouth: i.line(x - r * .42 + t * 1.3, y + r * .985, x + r * .42 + t * 1.3, y + r * .985, r * .02 + .1, -.42)
    else: i.line(x - r * .38 + t * 1.3, y + r * .95, x + r * .38 + t * 1.3, y + r * .95, r * .02 + .16, -.34)
    if eye:
        for k in (-1, 1): i.dots([(x + k * r * .38 + t * 1.5, y + r * .22)], max(.6, r * .1), eye); i.shine(x + k * r * .38 + t * 1.5, y + r * .22, r * .42, eye, .7)
def bone(i, x0, y0, x1, y1, r=1.3, mat="bone", z=0., tint=0.):
    u, n, l = _ax(x0, y0, x1, y1); o = (x0, y0); i.path([at(o, u, n, 0, 0), at(o, u, n, l / 2, 0), at(o, u, n, l, 0)], [r * 1.05, r * .8, r * 1.05], mat, z, tint=tint)
    for a in (0, l):
        for k in (-1, 1): i.ball(*at(o, u, n, a + (.3 if a else -.3) * r, k * r * .85), r * 1.12, mat, z + .1, tint=tint)
def shield(i, x, y, r, z=0., wood="wood", rim="iron", boss="iron", tilt=1., boards=True, face=None, tint=0.):
    i.ball(x, y, r, wood, z, tilt, 1, flat=.22, tint=tint)
    if boards:
        for k in np.arange(-.72, .8, .36): h = np.sqrt(1 - k * k) * r; i.line(x + k * r * tilt, y - h, x + k * r * tilt, y + h, .26, -.32)
    if face: face()
    i.ring(x, y, r * .93, r * .11 + .25, rim, 1 if tilt == 1 else 1, z + .5, tint=tint) if tilt == 1 else i.path([(x + np.cos(a) * r * .93 * tilt, y + np.sin(a) * r * .93) for a in np.linspace(0, 6.283, 30)], r * .11 + .25, rim, z + .5, False, tint)
    for a in np.arange(0, 6.2, 1.0472): i.ball(x + np.cos(a) * r * .93 * tilt, y + np.sin(a) * r * .93, r * .09 + .2, "brass", z + 1.4)
    i.ball(x, y, r * .3, boss, z + r * .12, tilt, 1); i.ring(x, y, r * .34, .5, "brass", z=z + r * .1)
def boot(i, x, y, s=1., mat="leather", sole="darkwood", z=0., iron=False, flip=1, tint=0.):                   # x, y: the heel on the floor
    f = lambda a, b: (x + a * s * flip, y + b * s)
    i.poly([f(-.6, -.2), f(15.2, -.2), f(15.6, -1.9), f(-.8, -1.9)], sole, z - .2, h=1., bevel=.7, tint=tint)
    i.blob([f(-.4, -1.4), f(0, -8), f(-.6, -16), f(.4, -21), f(7, -21.6), f(8.2, -20), f(7.4, -14), f(7.8, -9), f(11, -7), f(14.6, -5.2), f(15.6, -2.6), f(14, -1.2)], mat, z=z, h=3.0 * s, bevel=3.6 * s, curve=.5, tint=tint)
    if iron:
        for q in ((-8.6, 0, 8), (-11.6, -.4, 7.8), (-14.6, -.6, 7.8), (-17.6, -.4, 8)): i.line(*f(q[1], q[0]), *f(q[2], q[0] + .8), .34 * s, -.36); i.line(*f(q[1] + .4, q[0] + .8), *f(q[2] - .6, q[0] + 1.6), .28 * s, .16)
        for q in ((9, -8, 8, -2), (11.6, -7, 11, -1.8)): i.line(*f(q[0], q[1]), *f(q[2], q[3]), .32 * s, -.34)
        i.ball(*f(3.4, -9), 1.1 * s, "brass", z + 3.); i.ball(*f(3.4, -17.6), 1. * s, "brass", z + 3.)
    else:
        i.path([f(-.8, -19.6), f(3.6, -18.6), f(8.4, -19.4)], 1.25 * s, "hide", z + 2.4); i.path([f(-.4, -8.4), f(4, -7.4), f(8, -8.6)], .8 * s, "hide", z + 2.6); i.ball(*f(3.8, -7.4), 1.15 * s, "brass", z + 3.4)
        i.line(*f(9.6, -6.6), *f(8.4, -2.4), .3, -.25)
def chain(i, pts, s=1.5, mat="iron", z=0.):
    p = np.array(pts, float); d = np.concatenate([[0], np.cumsum(np.hypot(*(p[1:] - p[:-1]).T))]); n = max(2, int(d[-1] / (s * 1.9)))
    for k in range(n + 1):
        t = d[-1] * k / n; x, y = np.interp(t, d, p[:, 0]), np.interp(t, d, p[:, 1]); t2 = min(t + .3, d[-1]); a = np.degrees(np.arctan2(np.interp(t2, d, p[:, 1]) - np.interp(t2 - .3, d, p[:, 1]), np.interp(t2, d, p[:, 0]) - np.interp(t2 - .3, d, p[:, 0])))
        if k % 2: i.ring(x, y, s * 1.15, s * .36, mat, .62, z, turn=a)
        else: i.cap(x - np.cos(np.radians(a)) * s, y - np.sin(np.radians(a)) * s, x + np.cos(np.radians(a)) * s, y + np.sin(np.radians(a)) * s, s * .42, s * .42, mat, z + .6)
def candle(i, x, y, h, r=2.4, z=0., lit=True, mat="wax", s=1.):
    i.cap(x, y, x, y - h + r * .5, r, r * .92, mat, z); i.ball(x, y - h, r * .9, mat, z + .5, 1, .45, tint=.12); i.path([(x - r * .7, y - h + .6), (x - r * .8, y - h * .62)], [r * .32, r * .42], mat, z + r * .7); i.path([(x + r * .4, y - h + .6), (x + r * .45, y - h * .45)], [r * .3, r * .4], mat, z + r * .8)
    i.cap(x, y - h, x + .2, y - h - 1.4, .35, .35, "ink", z + 2)
    if lit: i.flame(x + .1, y - h - .8, 7.5 * s, 2.1 * s); i.lamp(x, y - h - 3, 6, "ffb060", 1., 15)
def hand(i, x, y, s=1., mat="bone", z=0., flip=1, curl=0., spread=1., palm="bone", up=True, turn=0.):     # an open hand of bones, fingers up; x, y: the wrist
    c, q = np.cos(np.radians(turn)), np.sin(np.radians(turn)); f = lambda a, b: (x + (a * c * flip - b * q) * s, y + (a * q * flip + b * c) * s)
    for k in (-1.3, 1.3): i.cap(*f(k, 5), *f(k * .9, .5), 1.05 * s, 1.15 * s, mat, z - .5)
    for k in range(4): a = (k - 1.5) * 2.1; i.cap(*f(a * .55, -.5), *f(a, -6), .85 * s, .95 * s, mat, z); 
    for k, l in enumerate((9.2, 11, 10.4, 8.)):
        a = (k - 1.5) * 2.1; b = a + (k - 1.5) * 1.3 * spread; j = [f(a, -6.4), f(a + (b - a) * .45, -6.4 - l * .42 * (1 - curl * .3)), f(a + (b - a) * .75, -6.4 - l * .74 * (1 - curl * .6)), f(b, -6.4 - l * (1 - curl * .9))]
        for m in range(3): i.cap(*j[m], *j[m + 1], .92 * s, .72 * s, mat, z + .3 + m * curl * 1.6); i.ball(*j[m], 1.08 * s, mat, z + .4 + m * curl * 1.6)
    j = [f(-3.4, -2), f(-6.4, -4.4), f(-7.6, -8.2)]
    for m in range(2): i.cap(*j[m], *j[m + 1], .95 * s, .75 * s, mat, z + .4); i.ball(*j[m + 1], .95 * s, mat, z + .4)
def drop(i, x, y, r, mat="blood", z=2.): i.poly(i.smooth([(x, y - r * 1.9), (x + r * .75, y - r * .3), (x + r * .7, y + r * .55), (x, y + r), (x - r * .7, y + r * .55), (x - r * .75, y - r * .3)]), mat, z, h=r * .8, bevel=r * .8)
def coin(i, x, y, r, mat="gold", z=0., sy=1., mark=True, thick=0.):
    if thick: i.cap(x, y, x, y + thick, r * .98, r * .98, mat, z - r * .9, flat=.4, tint=-.22) if sy == 1 else i.ball(x, y + thick, r, mat, z - .6, 1, sy, flat=.1, tint=-.25)
    i.ball(x, y, r, mat, z, 1, sy, flat=.12); i.ring(x, y, r * .82, r * .1 + .16, mat, sy, z + .5, tint=.08)
    if mark and sy == 1: i.ball(x, y - r * .1, r * .34, mat, z + .6, flat=.6); i.poly([(x - r * .22, y + r * .15), (x - r * .18, y + r * .46), (x + r * .18, y + r * .46), (x + r * .22, y + r * .15)], mat, z + .8, h=.5, bevel=.5); [i.dent(x + k * r * .14, y - r * .08, r * .1) for k in (-1, 1)]
def jaws(i, x, y, s=1., z=0., open_=1., mat="iron", tooth="steel"):                                         # the ranger's trap, half from the side
    for k, e in ((-1, -1), (1, 1)):
        i.ring(x, y, 11 * s, 1.5 * s, mat, .56, z, 180 if k < 0 else 0, 360 if k < 0 else 180, front=2.)
    for a in np.linspace(200, 340, 6): c, q = np.cos(np.radians(a)), np.sin(np.radians(a)); px, py = x + c * 11 * s, y + q * 5.7 * s; i.poly([(px - 1.3 * s, py), (px + c * .8 * s - .1, py - 5.4 * s), (px + 1.3 * s, py)], tooth, z - 1., h=1., bevel=1.)
    for a in np.linspace(20, 160, 6): c, q = np.cos(np.radians(a)), np.sin(np.radians(a)); px, py = x + c * 11 * s, y + q * 5.7 * s; i.poly([(px - 1.4 * s, py + .4), (px + c * .8 * s, py - 6. * s), (px + 1.4 * s, py + .4)], tooth, z + 3., h=1.1, bevel=1.1)
    i.ball(x, y + .4 * s, 4.2 * s, mat, z, 1, .5, flat=.5); i.ball(x, y - .3 * s, 2. * s, "rust", z + 1.6, 1, .5)
    for k in (-1, 1): i.cap(x + k * 11 * s, y, x + k * 14.6 * s, y + .6 * s, 1.9 * s, 1.3 * s, mat, z + 1); i.ball(x + k * 12 * s, y, 1.7 * s, "rust", z + 2)
def web(i, x, y, r, z=0., mat="cream", turns=4, legs=8):
    for k in range(legs): a = k * 6.283 / legs + .2; i.cap(x, y, x + np.cos(a) * r, y + np.sin(a) * r, .42, .42, mat, z)
    for t in range(1, turns + 1):
        q = r * t / (turns + .35)
        for k in range(legs): a, b = k * 6.283 / legs + .2, (k + 1) * 6.283 / legs + .2; m = (a + b) / 2; i.path([(x + np.cos(a) * q, y + np.sin(a) * q), (x + np.cos(m) * q * .84, y + np.sin(m) * q * .84), (x + np.cos(b) * q, y + np.sin(b) * q)], .36, mat, z)
def smoke(i, pts, r, mat="grey", z=0.): i.path(pts, r, mat, z, tint=.05)
def crystal(i, x, y, h, w, turn=0., mat="ice", z=0.):
    a = np.radians(turn); c, q = np.cos(a), np.sin(a); f = lambda u, v: (x + u * c - v * q, y + u * q + v * c)
    i.poly([f(-w, 0), f(-w * .8, -h * .72), f(0, -h), f(0, 0)], mat, z, h=w * .8, bevel=w * .9, tint=.08); i.poly([f(0, 0), f(0, -h), f(w * .8, -h * .66), f(w, 0)], mat, z, h=w * .8, bevel=w * .9, tint=-.16)
def censer(i, x, y, s=1., z=0., glow="ember", mat="brass"):                                                 # x, y: its middle
    for k in (-1, 0, 1): i.path([(x + k * 4.6 * s, y - 2 * s), (x + k * 1.2 * s, y - 11 * s)], .42 * s, mat, z + (1 if k == 0 else 0))
    i.ball(x, y + 1.2 * s, 6.2 * s, mat, z, 1, .82); i.ball(x, y - 2.6 * s, 5.2 * s, mat, z + .6, 1, .8); i.path([(x - 6.2 * s, y - .8 * s), (x, y + .7 * s), (x + 6.2 * s, y - .8 * s)], .95 * s, mat, z + 4.2 * s, tint=.05)
    for k in (-1, 0, 1): i.dent(x + k * 3. * s, y - 3.4 * s, 1.1 * s, .8, 1.25); i.dots([(x + k * 3. * s, y - 3.2 * s)], .75 * s, glow)
    i.shine(x, y - 3.4 * s, 7 * s, glow, .6); i.cap(x, y - 6.6 * s, x, y - 8.2 * s, 1.4 * s, .7 * s, mat, z + 3); i.cap(x, y + 6 * s, x, y + 8 * s, 2.2 * s, 1. * s, mat, z)
def scroll(i, x, y, w, h, z=0., mat="paper"):
    i.poly([(x, y), (x + w, y), (x + w, y + h), (x, y + h)], mat, z, h=.4, bevel=.6); i.cap(x - 1, y, x + w + 1, y, 1.7, 1.7, mat, z + .3); i.cap(x - 1, y + h, x + w + 1, y + h, 1.7, 1.7, mat, z + .3)
def chalice(i, x, y, s=1., mat="gold", fill="blood", z=0.):
    i.blob([(x - 7 * s, y - 9 * s), (x - 6.4 * s, y - 3 * s), (x - 2 * s, y + 1.4 * s), (x + 2 * s, y + 1.4 * s), (x + 6.4 * s, y - 3 * s), (x + 7 * s, y - 9 * s)], mat, z=z, h=3.4 * s, bevel=4 * s, curve=.4); i.cap(x, y + 1 * s, x, y + 7 * s, 1.3 * s, 1.1 * s, mat, z); i.ball(x, y + 3.6 * s, 2. * s, mat, z + .3, 1, .8); i.ball(x, y + 8.4 * s, 5.4 * s, mat, z, 1, .42)
    i.ball(x, y - 9 * s, 7.1 * s, mat, z + 1.6, 1, .32, flat=.3, tint=.1); i.ball(x, y - 8.8 * s, 6. * s, fill, z + 2.4, 1, .26, flat=.2, over=True)
def trap(i, x, y, s=1., z=0., turn=-18.):                                                                       # the same from above, open
    c, q = np.cos(np.radians(turn)), np.sin(np.radians(turn)); f = lambda a, b: (x + (a * c - b * q) * s, y + (a * q + b * c) * s)
    i.ring(x, y, 13 * s, 1.9 * s, "iron", 1, z); i.poly([f(-3.4, -3.4), f(3.4, -3.4), f(3.4, 3.4), f(-3.4, 3.4)], "rust", z + .4, 1, 1); i.path([f(-13, 0), f(13, 0)], 1. * s, "iron", z - .6)
    for k in range(12):
        a = np.radians(15 + k * 30); i.poly([f(np.cos(a - .19) * 13, np.sin(a - .19) * 13), f(np.cos(a) * 5.6, np.sin(a) * 5.6), f(np.cos(a + .19) * 13, np.sin(a + .19) * 13)], "steel", z + 1.2, 1.4, 1.4)
    for k in (-1, 1): i.ball(*f(k * 14, 0), 3. * s, "rust", z + 1.6); i.ball(*f(k * 14, 0), 1.3 * s, "brass", z + 4)
