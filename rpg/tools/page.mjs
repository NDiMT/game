// node tools/page.mjs [out=/x-] [folder=build/web]   the built page as a player has it (node tools/web.mjs first): real touches from the title into the test yard, a talk with choices, the pause, back, Continue, a new visit; then where the browser keeps nothing, with the store of an artifact and without.
// Prints ok or BAD for each, and the longest time without a picture. Nothing is really measured about speed here: tools/slowphone.mjs does that.
import path from "node:path";import {serve,browser,root} from "./lib.mjs";
const o=Object.fromEntries(process.argv.slice(2).filter(a=>/^\w+=/.test(a)).map(a=>a.split(/=(.*)/s).slice(0,2))),s=await serve(o.folder&&path.resolve(o.folder)),b=await browser(),wait=ms=>new Promise(k=>setTimeout(k,ms));
let bad=0;const say=(ok,...t)=>{if(!ok)bad++;console.log(ok?"ok ":"BAD",...t);};
async function visit(ctx,hash=""){const p=await ctx.newPage(),v={p,sp:{},last:null,err:[]};
  p.on("console",m=>{const t=m.text(),q=t.match(/^SPOTS (\w+) (.*)/);if(q)v.sp[q[1]]=Object.fromEntries(JSON.parse(q[2]).map(z=>[z[0],z.slice(1)]));else if(t.startsWith("BELIEF "))v.last=JSON.parse(t.slice(7));else if(/SCRIPT ERROR|USER ERROR|ERROR:/.test(t)){if(v.err.length<6)v.err.push(t.slice(0,300));}});p.on("pageerror",e=>v.err.push(e.message));
  await p.goto(s.url+"/?"+Math.random()+"#spots=1&report=0.5&tier=low"+hash);await p.waitForFunction(()=>window.__up,undefined,{timeout:240000});
  v.till=async(q,ms=40000)=>{const e=Date.now()+ms;while(Date.now()<e){if(q())return true;await wait(60);}return false;};
  v.tap=async(page,n)=>{if(!await v.till(()=>v.sp[page]?.[n],30000)){say(false,"no",n,"on",page,Object.keys(v.sp[page]||{}).join(" "));return;}const [x,y]=v.sp[page][n];await p.touchscreen.tap(x,y);await wait(250);};
  v.pic=async n=>{if(o.out)await p.screenshot({path:o.out+n+".png"});};return v;}
const phone={viewport:{width:844,height:390},deviceScaleFactor:1,hasTouch:true,isMobile:true};
{ const c=await b.newContext(phone),v=await visit(c);say(await v.till(()=>v.sp.front?.new),"a title with one way on",Object.keys(v.sp.front||{}).join(" "));await wait(1500);await v.pic("title");
  await c.close();}
const c=await b.newContext(phone);let v=await visit(c,"&at=test_yard.hob");
say(await v.till(()=>v.last?.near==="hob"),"in the yard, beside Hob",v.last?.place,v.last?.near);say(v.last?.saves==="file"||v.last?.saves==="page","the page can keep the game:",v.last?.saves);
await v.till(()=>v.last?.ready.length>0,60000);say(v.last?.ready.length>0,"the place behind the door is made meanwhile",v.last?.ready.join(" "));
await v.p.keyboard.press("e");say(await v.till(()=>v.last?.talk),"E: he speaks:",v.last?.talk);await v.p.touchscreen.tap(400,120);await wait(500);say(await v.till(()=>v.sp.talk?.say0),"a tap anywhere: the next line, and what one can answer");await v.pic("talk");
await v.tap("talk","say0");await wait(400);await v.p.touchscreen.tap(400,120);say(await v.till(()=>v.last?.quests.test===1&&!v.last.talk),"the first answer begins the quest");
await v.tap("hud","pause");await wait(700);await v.pic("pause");await v.tap("over","leave");say(await v.till(()=>v.sp.front?.old,30000),"left: the title offers to go on");const at=v.last.p;v.last=null;await v.pic("again");
await v.tap("front","old");say(await v.till(()=>v.last?.place==="test_yard"&&v.last.quests.test===1),"Continue: same place, same quest",v.last?.p,"was",at);say(!v.err.length,"no errors",v.err.join("\n    "));await v.p.close();
v=await visit(c);say(await v.till(()=>v.sp.front?.old,8000),"a new visit the next day: Continue is there");await v.p.close();
const shut=()=>{const no=()=>{throw new DOMException("not here","SecurityError");};for(const k of ["localStorage","sessionStorage"])Object.defineProperty(window,k,{get:no});Object.defineProperty(window,"indexedDB",{get:no});};
{ const c=await b.newContext(phone);await c.addInitScript(shut);await c.addInitScript(()=>{const kept={};window.__kept=kept;window.claude={use:async n=>n==="db"?{doc:p=>({get:async()=>({exists:p in kept,data:()=>kept[p]}),set:async d=>{kept[p]=d;}})}:n==="user"?{id:async()=>"u1"}:null};});
  const v=await visit(c,"&at=test_yard.gate");await v.till(()=>v.last?.saves==="store",15000);say(v.last?.saves==="store","nothing but the artifact's store: used",v.last?.saves);await v.tap("hud","pause");await wait(6000);
  const k=await v.p.evaluate(()=>Object.entries(window.__kept).map(([a,b])=>[a,b.text.length]));say(k.length===1&&k[0][1]>200,"written there:",JSON.stringify(k));say(!v.err.length,"no errors",v.err.join("\n    "));await c.close();}
{ const c=await b.newContext(phone);await c.addInitScript(shut);const v=await visit(c,"&at=test_yard.gate");await v.till(()=>v.last,20000);say(v.last&&v.last.saves==="","nothing holds at all: the game still runs, and says so");await v.tap("hud","pause");await wait(300);await v.tap("over","book");say(await v.till(()=>v.sp.over?.copy,8000),"the journal offers the letters to copy");await v.pic("copy");await c.close();}
await b.close();s.close();console.log("PAGE bad",bad);process.exit(bad?1:0);
