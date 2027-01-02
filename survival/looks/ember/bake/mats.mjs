import {lin,mixc,ss} from "./sdf.mjs";
const m=(c,o={})=>({c:typeof c==="string"?lin(c):c,tr:0,tau:.06,gl:.4,code:0,...o});
// a colour that changes along y from y0 to y1
export const gy=(a,b,y0,y1)=>{a=lin(a);b=lin(b);return (x,y,z)=>mixc(a,b,ss(y0,y1,y));};
export const mat=m;
export const K={
 straw:m("#F3BE4A",{tr:.95,tau:.035,gl:.3}), strawd:m("#D9953A",{tr:.8,tau:.04,gl:.3}),
 sack:m("#F4CDA0",{tr:.5,tau:.07,gl:.22,th:()=>.34}), sackd:m("#C98F6B",{tr:.2,tau:.05,gl:.2}), cheek:m("#F0806A",{tr:.5,tau:.03,gl:.25}),
 eye:m("#1A0E26",{gl:.55,code:1}), spark:m("#FFF6E0",{code:4}), dark:m("#4A2E4F",{gl:.3,code:1}),
 steel:m("#B9C6DA",{gl:.95,code:2}), iron:m("#4B4460",{gl:.72,code:2}), ironl:m("#7C7592",{gl:.9,code:2}), brass:m("#E6A43C",{gl:.9,code:2}),
 ivory:m("#F6EBD8",{gl:.45,code:1}), ivoryw:m("#F7E8CF",{tr:.9,tau:.05,gl:.25}), cream:m("#F3DDB8",{tr:.5,tau:.05,gl:.3}),
 red:m("#D8323A",{tr:.15,tau:.03,gl:.5}), coral:m("#FF6F55",{tr:.5,tau:.05,gl:.5}), blue:m("#2F58B4",{tr:.25,tau:.05,gl:.3}), blued:m("#22387F",{tr:.15,tau:.05,gl:.3}), teal:m("#1E929A",{tr:.5,tau:.05,gl:.3}), teald:m("#15636F",{tr:.3,tau:.05,gl:.3}),
 plum:m("#7B3AA6",{tr:.95,tau:.05,gl:.45}), hem:m("#FFE3A1",{code:4}),
 boot:m("#7A3F3A",{gl:.55,code:1}), booth:m("#3C2340",{gl:.5,code:1}), tape:m("#FFD23C",{tr:.5,tau:.03,gl:.4}),
 bark:m("#7B4A5A",{gl:.35,code:1}), barkd:m("#4E2C4C",{gl:.3,code:1}), wood:m("#C98250",{tr:.1,tau:.03,gl:.3}), woodc:m("#F0C48C",{tr:.2,tau:.04,gl:.3}), rope:m("#F0CD8E",{tr:.3,tau:.03,gl:.2}),
 stone:m("#A9A0B8",{gl:.5,code:1}), stoned:m("#7B7296",{gl:.45,code:1}), frost:m("#10173A",{tr:1,tau:.045,gl:1,code:3}),
};
