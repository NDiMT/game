#!/usr/bin/env node
// node tools/page.mjs [out=/x-] [folder=build/web] [only=touch|keep|store|none]   the built page as a player has it (node tools/web.mjs first), with real touches: title, a new world, the thumb stick, the big button, Make, pause, leave, Continue, a second tab; then a browser that keeps nothing, with the store of an artifact and without.
// Prints ok or BAD. Nothing here measures speed (tools/slowphone.mjs does). Buttons are found by the names face.spots() gives them (page setting spots=1: the line SPOTS, places as parts of the window).
import path from "node:path";import {serve,browser} from "./lib.mjs";
const o=Object.fromEntries(process.argv.slice(2).filter(a=>/^\w+=/.test(a)).map(a=>a.split(/=(.*)/s).slice(0,2))),s=await serve(o.folder&&path.resolve(o.folder)),b=await browser(),wait=ms=>new Promise(k=>setTimeout(k,ms)),does=n=>!o.only||o.only===n;
let bad=0;const say=(ok,...t)=>{if(!ok)bad++;console.log(ok?"ok ":"BAD",...t);};
const phone={viewport:{width:844,height:390},deviceScaleFactor:1,hasTouch:true,isMobile:true};
async function visit(ctx,hash=""){const p=await ctx.newPage(),d=await ctx.newCDPSession(p),v={p,sp:{},last:null,err:[]};
  p.on("console",m=>{const t=m.text();if(t.startsWith("SPOTS "))v.sp=JSON.parse(t.slice(6));else if(t.startsWith("BELIEF "))v.last=JSON.parse(t.slice(7));else if(/SCRIPT ERROR|USER ERROR|ERROR:|GLSL/.test(t)){if(v.err.length<6)v.err.push(t.slice(0,300));}});p.on("pageerror",e=>v.err.push(e.message));
  await p.goto(s.url+"/?"+Math.random()+"#spots=1&info=1&beat=0.5&tier=low&mute=1"+hash);await p.waitForFunction(()=>window.__up,undefined,{timeout:120000});
  v.till=async(q,ms=20000)=>{const e=Date.now()+ms;while(Date.now()<e){if(q())return true;await wait(50);}return false;};
  v.finger=(type,l)=>d.send("Input.dispatchTouchEvent",{type,touchPoints:l.map(([x,y,id=0])=>({x:Math.round(x),y:Math.round(y),id}))});
  v.tap=async(n,ms=120)=>{if(!await v.till(()=>v.sp[n],10000)){say(false,"no",n,"on page",v.sp.page,Object.keys(v.sp).join(" "));return;}const [x,y]=v.sp[n],q=[x*844,y*390];await v.finger("touchStart",[q]);await wait(ms);await v.finger("touchEnd",[]);await wait(250);};
  v.pic=async n=>{if(o.out)await p.screenshot({path:o.out+n+".png"});};v.me=()=>v.last?.players[v.last.me];return v;}
if(does("touch")||does("keep")){const c=await b.newContext(phone);let v=await visit(c,"&seed=5");
  say(await v.till(()=>v.sp.new),"the title offers a new world:",Object.keys(v.sp).join(" "));await v.pic("title");await v.tap("new");say(await v.till(()=>v.last),"in the world");const a=v.me();
  await v.finger("touchStart",[[150,260]]);for(let i=1;i<=6;i++){await v.finger("touchMove",[[150+i*9,260-i*4]]);await wait(60);}await wait(1600);await v.finger("touchEnd",[]);await wait(900);const e=v.me(),far=Math.hypot(e[0]-a[0],e[1]-a[1]);say(far>2,"the left thumb walks:",far.toFixed(1),"m");
  const x=v.me();await v.finger("touchStart",[[560,150]]);for(let i=1;i<=8;i++){await v.finger("touchMove",[[560+i*12,150]]);await wait(40);}await v.finger("touchEnd",[]);await wait(900);const y=v.me();say(Math.hypot(y[0]-x[0],y[1]-x[1])<.6,"swiping free ground turns the camera and walks nowhere");
  for(let k=0;k<5&&!v.last.has.length;k++){if(await v.till(()=>v.sp.thing,800)){const had=v.sp.thing[2];await v.tap("thing",60);await v.till(()=>v.last.has.length,6000);if(v.last.has.length)say(true,"a tap on a thing walks there and takes it:",had,"->",v.last.has.join(" "));}
    else{await v.finger("touchStart",[[150,260]]);const r=k*1.9;for(let i=1;i<=4;i++)await v.finger("touchMove",[[150+Math.cos(r)*i*12,260+Math.sin(r)*i*12]]);await wait(1300);await v.finger("touchEnd",[]);await wait(500);}}
  if(!v.last.has.length)say(false,"nothing was gathered by tapping");
  {const n=v.last.has.join();await v.tap("act",2500);await wait(700);say(true,"the big button held for 2.5 s:",n,"->",v.last.has.join());}
  await v.tap("make");say(await v.till(()=>v.sp.page==="make",4000),"Make opens");await v.pic("make");
  await v.p.keyboard.press("Escape");say(await v.till(()=>v.sp.page==="",3000),"Escape closes it");await v.pic("hud");
  await v.tap("pause");say(await v.till(()=>v.sp.page==="pause",4000),"the pause");const t=v.last.clock;await wait(1500);say(Math.abs(v.last.clock-t)<.3,"alone the world waits",t,v.last.clock);await v.pic("pause");
  const had=v.last.has.join(" "),n=v.last.n;await v.tap("home");say(await v.till(()=>v.sp.continue,8000),"left: the title offers to go on");await v.pic("again");v.last=null;
  {const w=await visit(c,"");say(await w.till(()=>w.sp.continue,8000),"a second tab: Continue is there");await w.tap("continue");say(await w.till(()=>w.last),"it goes on there");await wait(600);say(w.last?.has.join(" ")===had,"with what I had:",w.last?.has.join(" "),"| changes",w.last?.n,"was",n);say(!w.err.length,"no errors",w.err.join("\n    "));await w.pic("second");await w.p.close();}
  say(!v.err.length,"no errors",v.err.join("\n    "));await c.close();}
const shut=()=>{const no=()=>{throw new DOMException("not here","SecurityError");};for(const k of ["localStorage","sessionStorage"])Object.defineProperty(window,k,{get:no});Object.defineProperty(window,"indexedDB",{get:no});};
const store=()=>{const kept=JSON.parse(window.name||"{}"),save=()=>{window.name=JSON.stringify(kept);};window.__kept=kept;const even=p=>{if(p.split("/").length%2)throw Error("a document path needs an even number of parts: "+p);return p;};
  const snap=(p)=>({id:p.split("/").pop(),exists:p in kept,data:()=>kept[p]}),doc=p=>{even(p);return {get:async()=>snap(p),set:async d=>{kept[p]=d;save();},delete:async()=>{delete kept[p];save();}};};
  window.claude={use:async n=>n==="db"?{doc,collection:p=>{if(p.split("/").length%2===0)throw Error("a collection path needs an odd number of parts: "+p);return {get:async()=>({docs:Object.keys(kept).filter(k=>k.startsWith(p+"/")).map(snap)})};}}:n==="user"?{id:async()=>"u1"}:null};};
if(does("store")){const c=await b.newContext(phone);await c.addInitScript(shut);await c.addInitScript(store);const v=await visit(c,"&seed=6&new=1");await v.till(()=>v.last);await v.tap("pause");await v.tap("home");await wait(6500);
  const k=await v.p.evaluate(()=>[Keep.where,...Object.entries(window.__kept).map(([a,b])=>a+" "+b.text.length)]);say(k[0]==="store"&&k.length===3,"nothing but the artifact's store: written there",k.join(" | "));
  await v.p.reload();v.sp={};await v.p.waitForFunction(()=>window.__up,undefined,{timeout:60000});await wait(1500);say(await v.p.evaluate(()=>Keep.names().includes("w-")),"and found again after a reload");say(!v.err.length,"no errors",v.err.join("\n    "));await c.close();}
if(does("none")){const c=await b.newContext(phone);await c.addInitScript(shut);const v=await visit(c,"&seed=6");await v.tap("new");say(await v.till(()=>v.last),"nothing holds at all: the game still runs");say(!v.err.length,"no errors",v.err.join("\n    "));await c.close();}
await b.close();s.close();console.log("PAGE bad",bad);process.exit(bad?1:0);
