"""The masses of tower.json as points and rays see them (shared by check_space.py and paint.py)."""
import json, math
import numpy as np
J=json.load(open('tower.json')); S=J['space']; M=S['masses']; W=json.load(open('whole.json'))
def eye(b): b=math.radians(b); c=math.cos(math.radians(30)); return np.array([math.sin(b)*c,.5,math.cos(b)*c])      # toward the eye
def inbox(P,q,e=0): return (P[:,0]>q['x'][0]-e)&(P[:,0]<q['x'][1]+e)&(P[:,1]>q['y'][0]-e)&(P[:,1]<q['y'][1]+e)&(P[:,2]>q['z'][0]-e)&(P[:,2]<q['z'][1]+e)
def inside(P,m):
    if m['kind']=='box':
        r=inbox(P,m)
        for v in m.get('voids',[]): r&=~inbox(P,v)
        return r
    x,z=m['at']; dx,dz=P[:,0]-x,P[:,2]-z; d=np.hypot(dx,dz); y0,y1=m['y']; r=(P[:,1]>y0)&(P[:,1]<y1)
    if m['kind']=='cone': return r&(d<m['r']*(y1-P[:,1])/(y1-y0))
    r&=d<m['r']
    if m['kind']=='tube': r&=d>m['r_in']; r&=~opening(m,dx,dz,P[:,1]-y0)
    return r
def opening(m,dx,dz,h):
    r=np.zeros(len(dx),bool)
    for o in m['openings']: a=math.radians(o['bearing']); f=dx*math.sin(a)+dz*math.cos(a); s=dx*math.cos(a)-dz*math.sin(a); w=o['width']/2; r|=(f>0)&(np.abs(s)<w)&(h<o['height']-w+np.sqrt(np.maximum(w*w-s*s,0)))
    return r
def solid(P,skip=()):
    r=np.zeros(len(P),bool)
    for m in M:
        if m['name'] not in skip: r|=inside(P,m)
    return r
def who(P): return sorted({m['name'] for m in M if inside(P,m).any()})
