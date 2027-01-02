import {lin,mixc,ss} from "../../tools/bake/sdf.mjs";
export const mat=(c,o={})=>({c:typeof c==="string"?lin(c):c,tr:0,tau:.06,gl:.4,code:0,...o});
// a colour that changes along y from y0 to y1; three colours with gy3
export const gy=(a,b,y0,y1)=>{a=lin(a);b=lin(b);return (x,y,z)=>mixc(a,b,ss(y0,y1,y));};
export const gy3=(a,b,c,y0,y1,y2)=>{a=lin(a);b=lin(b);c=lin(c);return (x,y)=>y<y1?mixc(a,b,ss(y0,y1,y)):mixc(b,c,ss(y1,y2,y));};
const m=mat;
export const K={
 bark:m("#7B4A5A",{gl:.35,code:1}), barkd:m("#4E2C4C",{gl:.3,code:1}), rose:m("#94697A",{gl:.32,code:1}), wood:m("#C98250",{tr:.1,tau:.03,gl:.3}), woodc:m("#F0C48C",{tr:.2,tau:.04,gl:.3}), rope:m("#F0CD8E",{tr:.3,tau:.03,gl:.2}),
 char:m("#2E2530",{gl:.42,code:1}), ash:m("#8E8792",{gl:.1}),
 resin:m("#FFB347",{tr:1,tau:.16,gl:.85}), steel:m("#B9C6DA",{gl:.95,code:2}), iron:m("#4B4460",{gl:.72,code:2}), brass:m("#E6A43C",{gl:.9,code:2}), brassd:m("#B87A30",{gl:.8,code:2}),
 ivory:m("#F6EBD8",{gl:.45,code:1}), stone:m("#A9A0B8",{gl:.5,code:1}), coral:m("#FF6F55",{tr:.5,tau:.05,gl:.5}), red:m("#D8323A",{tr:.15,tau:.03,gl:.5}), glow:m("#FFD98A",{code:4}), dark:m("#3A2644",{gl:.25,code:1}),
};
