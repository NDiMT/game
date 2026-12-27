// node dark/ui/touch.mjs <built page> [out-] [WxH@ratio] [alone]   real fingers on the built page in the dark look: title, class, walking, looking, striking, dodging, pause, a party by its letters, the ping wheel
import path from "node:path";import {serve,browser,root} from "../../tools/lib.mjs";
const out=process.argv[3],[wh,dpr="3"]=(process.argv[4]||"844x390@3").split("@"),[W,H]=wh.split("x").map(Number),s=await serve(process.argv[2]),b=await browser(),ctx=await b.newContext({viewport:{width:W,height:H},deviceScaleFactor:+dpr,hasTouch:true,isMobile:true});
await ctx.addInitScript({path:path.join(root,"tools/room_stub.js")});
let bad=0;const say=(ok,...t)=>{if(!ok)bad++;console.log(ok?"ok ":"BAD",...t);},wait=ms=>new Promise(k=>setTimeout(k,ms));
async function open(hash){const p=await ctx.newPage(),o={p,last:null,sp:{}};p.on("console",m=>{const t=m.text();if(t.startsWith("BELIEF "))o.last=JSON.parse(t.slice(7));else if(t.startsWith("SPOTS ")){const [,n,j]=t.match(/^SPOTS (\w+) (.*)$/);o.sp[n]=Object.fromEntries(JSON.parse(j).map(q=>[q[0],[q[1],q[2]]]));}else if(/SCRIPT ERROR|USER ERROR/.test(t))say(false,t.slice(0,300));});
  const t0=Date.now();await p.goto(s.url+"/?"+Math.random()+"#look=dark&tier=low&report=0.1&spots=1"+hash);await p.waitForFunction(()=>window.__up,undefined,{timeout:120000});o.up=Date.now()-t0;o.c=await ctx.newCDPSession(p);
  o.t=(type,pts)=>o.c.send("Input.dispatchTouchEvent",{type,touchPoints:pts.map(([id,x,y])=>({id,x,y,radiusX:6,radiusY:6,force:1}))});
  o.until=async(f,ms=40000)=>{const t=Date.now();while(Date.now()-t<ms){if(f())return true;await wait(100);}return false;};
  o.tap=async(page,id)=>{if(!await o.until(()=>o.sp[page]?.[id],20000)){say(false,"nothing to tap:",page,id,Object.keys(o.sp[page]||{}).join(" "));return;}const [x,y]=o.sp[page][id];await o.t("touchStart",[[0,x,y]]);await wait(150);await o.t("touchEnd",[]);await wait(400);};
  o.pic=async n=>{if(out)await p.screenshot({path:out+n+".png"});};return o;}
const a=await open("&seed=5");say(true,"the page is up after",a.up,"ms");await wait(6000);await a.pic("title");await a.tap("front","party");await a.pic("party");await a.tap("front","open");await a.until(()=>a.sp.front?.hero1,15000);await wait(4000);await a.pic("class");await a.tap("front","hero1");await a.tap("front","choose");
await a.until(()=>a.last);say(a.last&&/^[A-Z]{4}$/.test(a.last.code),"title, party, open, the ranger, down:",a.last?.code);await wait(1500);const at=(x,y)=>[W-12-x,H-9-y];
const me=()=>a.last.heroes[a.last.me],p0=me().slice(),y0=a.last.yaw,d0=a.last.deed,L=[110,H-80],R=[W-260,H*.35],F=at(66,70);
await a.t("touchStart",[[1,...L]]);await wait(80);await a.t("touchMove",[[1,L[0],L[1]-40]]);await wait(900);const p1=me().slice(),y1=a.last.yaw;
say(Math.hypot(p1[0]-p0[0],p1[2]-p0[2])>.5,"left thumb walks",Math.hypot(p1[0]-p0[0],p1[2]-p0[2]).toFixed(1),"m");say(Math.abs(y1-y0)<.02,"and does not turn");
await a.t("touchStart",[[1,L[0],L[1]-40],[2,...R]]);for(let i=1;i<=8;i++){await a.t("touchMove",[[1,L[0],L[1]-40],[2,R[0]-i*9,R[1]]]);await wait(60);}await wait(400);const p2=me().slice();
say(a.last.yaw-y1>.2,"right thumb turns left meanwhile",(a.last.yaw-y1).toFixed(2));say(Math.hypot(p2[0]-p1[0],p2[2]-p1[2])>.5,"while the left one goes on walking");
await a.t("touchStart",[[1,L[0],L[1]-40],[2,R[0]-72,R[1]],[3,...F]]);await wait(2200);say(a.last.deed-d0>=1,"holding the button draws and looses",a.last.deed-d0);await a.pic("play");
await a.t("touchEnd",[]);await wait(700);const p3=me().slice(),d3=a.last.deed;await wait(700);say(Math.hypot(me()[0]-p3[0],me()[2]-p3[2])<.1&&a.last.deed===d3,"all fingers up: stands still");
if(process.argv[5]!=="alone"){const b2=await open("&cls=mage");await b2.tap("front","party");await b2.tap("front","join");for(const l of "QQQQ")await b2.tap("front",l);await wait(3000);await b2.until(()=>b2.sp.front?.party,90000);say(!b2.last&&b2.sp.front?.party,"a code nobody has opened is refused");await b2.pic("no");
let tries=0;while(!b2.last&&tries<4){tries++;await b2.tap("front","party");await b2.tap("front","join");for(const l of a.last.code)await b2.tap("front",l);await b2.until(()=>b2.last,a.last.seats.length>1?60000:20000);if(!b2.last&&a.last.seats.length>1)await b2.until(()=>b2.last,60000);}await wait(2500);say(b2.last&&b2.last.seats.length===2&&a.last.seats.length===2&&b2.last.seed===a.last.seed,"the right letters bring two together, try",tries,b2.last?.seats,a.last.seats);await b2.pic("two");}
const U=at(208,60);await a.p.bringToFront();await wait(500);await a.t("touchStart",[[0,...U]]);await wait(700);await a.t("touchMove",[[0,U[0]-14,U[1]-60]]);await wait(500);await a.pic("wheel");await a.t("touchEnd",[]);await wait(800);await a.pic("call");
await a.tap("hud","pause");say(await a.until(()=>a.sp.over?.leave,5000),"pause");await a.pic("pause");await a.tap("over","leave");say(await a.until(()=>a.sp.front?.play,15000),"and back to the door");
await b.close();s.close();console.log("TOUCH bad",bad);process.exit(bad?1:0);
