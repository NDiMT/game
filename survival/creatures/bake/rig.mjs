// Bones for bodies made with tools/bake/sdf.mjs. A corner is moved by at most two bones: UV2 = [second bone + its weight * 0.98, code of the material + 8 * first bone].
//   const r=rig({name:[parent, [x,y,z] the joint, [x,y,z] the other end, how thick there], ...})     the first is the root
//   r.on(part of Body, "a","b",...)  which bones move this part: one = stiff; more: the two nearest by their lines, soft over `soft` metres where they meet
//   r.put(body, shape, material, "bone bone", {k ...})    r.code("bone", code) for patches: {sway, code}
//   r.list  [[name, number of the parent, x, y, z], ...]  for creatures/mesh/rigs.json
import * as s from "../../tools/bake/sdf.mjs";
const H=Math.hypot;
export function rig(b,soft=.07){const names=Object.keys(b),no=n=>{const i=names.indexOf(n);if(i<0)throw Error("no bone "+n);return i;};
  const far=(n,x,y,z)=>{const[,a,e,r]=b[n],q=e||a,d=[q[0]-a[0],q[1]-a[1],q[2]-a[2]],l=d[0]**2+d[1]**2+d[2]**2||1e-9,t=Math.max(0,Math.min(1,((x-a[0])*d[0]+(y-a[1])*d[1]+(z-a[2])*d[2])/l));return H(x-a[0]-d[0]*t,y-a[1]-d[1]*t,z-a[2]-d[2]*t)-(r||0);};
  const r={names,no,list:names.map(n=>[n,b[n][0]?no(b[n][0]):-1,...b[n][1]]),
    bind(p,l,sf=soft){let A=no(l[0]);Object.defineProperty(p,"bone",{get:()=>A});p.sway=(x,y,z)=>{A=no(l[0]);if(l.length===1)return 0;const q=l.map(n=>[far(n,x,y,z),no(n)]).sort((u,v)=>u[0]-v[0]),w=Math.max(0,.5-(q[1][0]-q[0][0])/(2*sf));A=q[0][1];return w<.01?q[1][1]:q[1][1]+w*.98;};return p;},
    put(body,shape,m,l,o={}){const{soft:sf,...rest}=o;body.add(shape,m,rest);r.bind(body.p[body.p.length-1],l.split(" "),sf||soft);return body;},
    skin(l,sf=soft){l=l.split(" ");const q={};r.bind(q,l,sf);return p=>{const w=q.sway(...p);return [w,8*q.bone];};},
    code:(n,c=0)=>({sway:0,code:c+8*no(n)})};
  return r;}
// both sides: f(k) with k=1 (its left, +x) and -1
export const two=f=>{f(1,"l");f(-1,"r");};
export const flip=(a,k)=>k>0?a:{f:(x,y,z)=>a.f(-x,y,z),b:a.b&&[-a.b[0],a.b[1],a.b[2],a.b[3]]};
