// node tools/touch.mjs [out.png] [WxH@ratio]   real touches on the built page: opens a room from the menu, walks with one thumb while the other looks and a third finger strikes; a second page types the code; a wrong code is refused
import path from "node:path";import {serve,browser,root} from "./lib.mjs";
const out=process.argv[2],[wh,dpr="2"]=(process.argv[3]||"844x390@2").split("@"),[W,H]=wh.split("x").map(Number),s=await serve(),b=await browser(),ctx=await b.newContext({viewport:{width:W,height:H},deviceScaleFactor:+dpr,hasTouch:true,isMobile:true});
await ctx.addInitScript({path:path.join(root,"tools/room_stub.js")});
let bad=0;const say=(ok,...t)=>{if(!ok)bad++;console.log(ok?"ok ":"BAD",...t);},wait=ms=>new Promise(k=>setTimeout(k,ms));
async function open(hash){const p=await ctx.newPage(),o={p,last:null};p.on("console",m=>{const t=m.text();if(t.startsWith("BELIEF "))o.last=JSON.parse(t.slice(7));else if(/SCRIPT ERROR|USER ERROR/.test(t))say(false,t.slice(0,200));});
  await p.goto(s.url+"/?"+Math.random()+"#report=0.1"+hash);await p.waitForFunction(()=>window.__up,undefined,{timeout:90000});await wait(700);o.c=await ctx.newCDPSession(p);
  o.t=(type,pts)=>o.c.send("Input.dispatchTouchEvent",{type,touchPoints:pts.map(([id,x,y])=>({id,x,y,radiusX:6,radiusY:6,force:1}))});o.tap=async(x,y)=>{await o.t("touchStart",[[0,x,y]]);await wait(120);await o.t("touchEnd",[]);await wait(350);};return o;}
// the size of an art pixel in CSS px, as core/look.gd chooses it, is read from the picture of the menu's own places
const a=await open("&seed=5"),px=await a.p.evaluate(()=>{const c=document.getElementById("canvas");return {w:c.clientWidth,h:c.clientHeight};});
const art=async()=>JSON.parse(process.env.ART||"null")||{w:W/2,h:H/2};const A=await art(),k=W/A.w;const at=(x,y)=>[x*k,y*k];
if(out)await a.p.screenshot({path:out+"-menu.png"});
await a.tap(...at(A.w/2,113));for(let i=0;i<30&&!a.last;i++)await wait(300);say(a.last&&/^[A-Z]{4}$/.test(a.last.code),"a tap on Open opens a room:",a.last?.code);
const me=()=>a.last.heroes[a.last.me],p0=me().slice(),y0=a.last.yaw,d0=a.last.deed,L=[70*k,(A.h-60)*k],R=[(A.w-150)*k,A.h*.35*k],F=[(A.w-44)*k,(A.h-46)*k];
await a.t("touchStart",[[1,...L]]);await wait(60);await a.t("touchMove",[[1,L[0],L[1]-40*k]]);await wait(500);const p1=me().slice(),y1=a.last.yaw;
say(Math.hypot(p1[0]-p0[0],p1[2]-p0[2])>.8,"left thumb walks",Math.hypot(p1[0]-p0[0],p1[2]-p0[2]).toFixed(1),"m");say(Math.abs(y1-y0)<.02,"and does not turn");
await a.t("touchStart",[[1,L[0],L[1]-40*k],[2,...R]]);for(let i=1;i<=8;i++){await a.t("touchMove",[[1,L[0],L[1]-40*k],[2,R[0]-i*9,R[1]]]);await wait(40);}await wait(200);const p2=me().slice();
say(a.last.yaw-y1>.25,"right thumb turns left meanwhile",(a.last.yaw-y1).toFixed(2));say(Math.hypot(p2[0]-p1[0],p2[2]-p1[2])>.8,"while the left one goes on walking");
await a.t("touchStart",[[1,L[0],L[1]-40*k],[2,R[0]-72,R[1]],[3,...F]]);await wait(1300);say(a.last.deed-d0>=2,"holding the button strikes again and again",a.last.deed-d0);if(out)await a.p.screenshot({path:out+"-play.png"});
await a.t("touchEnd",[]);await wait(500);const p3=me().slice(),d3=a.last.deed;await wait(700);say(Math.hypot(me()[0]-p3[0],me()[2]-p3[2])<.1&&a.last.deed===d3,"all fingers up: stands still");
const b2=await open("");await b2.tap(...at(A.w/2+104,113));const KEYS="ABCDEFGHJKLMNPQRSTUVWXYZ",type=async c=>{for(const l of c){const i=KEYS.indexOf(l);await b2.tap(...at(A.w/2-146+i%12*24.5+11,78+Math.floor(i/12)*28+12));}};
await type("QQQQ");await wait(9000);say(!b2.last,"a code nobody has opened is refused");if(out)await b2.p.screenshot({path:out+"-no.png"});
await b2.tap(...at(A.w/2+104,113));if(out)await b2.p.screenshot({path:out+"-pad.png"});await type(a.last.code);for(let i=0;i<30&&!b2.last;i++)await wait(300);await wait(1200);
say(b2.last&&b2.last.seats.length===2&&a.last.seats.length===2&&b2.last.seed===a.last.seed,"the right letters bring two together",b2.last?.seats,a.last.seats);if(out)await b2.p.screenshot({path:out+"-two.png"});
await b.close();s.close();console.log("TOUCH bad",bad);process.exit(bad?1:0);
