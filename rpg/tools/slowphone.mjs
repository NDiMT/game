#!/usr/bin/env node
// node tools/slowphone.mjs [page folder] [cost=600] [parallel=1] [workers=4] [cpu=1] [play=40] [title=8] [again=1] [first=180] [draw=0] [out=/x-] [args="tier=low"]
// How long the page freezes on a phone whose driver needs `cost` ms for a program of ordinary size (tools/driver.js imitates it; the bigger a program is after the preprocessor, the longer). parallel=0: without KHR_parallel_shader_compile. again=1: a second visit with what the first one remembered.
// It goes the way of a player: title (stays title= s), Begin, the first place, then the bot plays play= s. For each: longest freeze, sum of freezes over 100 ms, and which of them waited for programs. Nothing is really drawn (draw=1 does, for pictures; software then needs half a second a frame): with cost=0 it tells how much of the freezes has nothing to do with programs. title=0 taps Play as soon as it is there. first= seconds after the title for the sum in the end.
import fs from "node:fs";import path from "node:path";import {serve,browser,root} from "./lib.mjs";
const a=process.argv.slice(2),o=Object.fromEntries(a.filter(x=>/^\w+=/.test(x)).map(x=>x.split(/=(.*)/s).slice(0,2))),dir=a.find(x=>!/^\w+=/.test(x)),wait=ms=>new Promise(k=>setTimeout(k,ms)),num=(k,d)=>o[k]===undefined?d:+o[k];
const s=await serve(dir),b=await browser(),c=await b.newContext({viewport:{width:844,height:390},deviceScaleFactor:1,hasTouch:true,isMobile:true}),S={cost:num("cost",600),parallel:num("parallel",1)>0,workers:num("workers",4),size:num("size",30000),keep:!!o.keep,draw:!!num("draw",0)};
await c.addInitScript("window.__slow="+JSON.stringify(S));await c.addInitScript({path:path.join(root,"tools/driver.js")});
for(let visit=1;visit<=1+num("again",0);visit++){
  const p=await c.newPage(),d=await c.newCDPSession(p);let sp={},belief=0,bad=0;
  p.on("console",m=>{const t=m.text(),q=t.match(/^SPOTS (\w+) (.*)/);if(q){sp[q[1]]=Object.fromEntries(JSON.parse(q[2]).map(z=>[z[0],z.slice(1)]));return;}if(t.startsWith("BELIEF ")){belief++;return;}if(/ERROR|WARM|GLSL/.test(t)||m.type()==="error"){if(bad++<12)console.log("  LOG",t.slice(0,240));}});p.on("pageerror",e=>console.log("  PAGE",e.message));
  if(num("cpu",1)>1)await d.send("Emulation.setCPUThrottlingRate",{rate:num("cpu",1)});
  const T0=Date.now(),marks=[],now=()=>p.evaluate(()=>performance.now()),mark=async n=>marks.push([n,await now()]),till=async(q,ms)=>{const e=Date.now()+ms;while(Date.now()<e){if(q())return true;await wait(30);}return false;};
  await p.goto(s.url+"/#spots=1&report=1&seed=5&bot=walk&"+(o.args||""),{waitUntil:"commit"});await p.waitForFunction(()=>window.__up,undefined,{timeout:num("patience",240000)});await mark("title");
  const loaded=await p.evaluate(()=>window.__times);await wait(num("title",8)*1000);
  const tap=async(n,pg="front")=>{const q=sp[pg]?.[n];if(!q)return console.log("  nothing to tap:",n,Object.keys(sp[pg]||{}).join(" "));const [x,y]=q;await d.send("Input.dispatchTouchEvent",{type:"touchStart",touchPoints:[{x,y,id:0}]});await wait(120);await d.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[]});};
  if(o.out)await p.screenshot({path:o.out+visit+"title.png"});if(!await till(()=>sp.front?.new||sp.front?.begin,60000))console.log("  no way on");await mark("begin");if(sp.front?.new)await tap("new");else{await tap("begin");await wait(600);await tap("new");}
  if(await till(()=>sp.book?.quick,40000)){await wait(3000);await tap("quick","book");await wait(2500);await tap("blot","book");}else console.log("  no book");      // Odo fills the page in, and it is blotted
  if(!await till(()=>belief,120000))console.log("  the run did not begin");await mark("first place");await wait(6000);await mark("play");const n=num("play",40);await wait(n*1000);await now();if(o.out)await p.screenshot({path:o.out+visit+"play.png"});
  const D=await p.evaluate(()=>({...window.__drv,src:undefined,glsl:window.__glsl&&window.__glsl.told?window.__glsl.told():null})),end=await now();if(o.keep)fs.writeFileSync(o.keep,JSON.stringify(await p.evaluate(()=>window.__drv.src)));
  const sum=l=>l.reduce((x,y)=>x+y,0),sec=x=>(x/1000).toFixed(1)+" s";
  console.log(`VISIT ${visit}  cost ${S.cost} ms, ${S.parallel?S.workers+" workers":"no parallel compiling"}: ${D.links.length} programs linked, ${sec(sum(D.links.map(x=>x[1])))} of work for the driver, middle size ${D.links.map(x=>x[2]).sort((x,y)=>x-y)[D.links.length>>1]}`);
  console.log(`  loaded ${sec(loaded.loaded)}, engine ${sec(loaded.running||0)}, TITLE after ${sec(marks[0][1])}`);marks.unshift(["loading",0]);
  marks.forEach(([m,t],i)=>{const e=marks[i+1]?.[1]??end,f=D.frames.filter(x=>x[0]+x[1]>t&&x[0]<e&&x[1]>100).map(x=>x[1]),w=D.waits.filter(x=>x[0]>=t&&x[0]<e);console.log(`  ${m.padEnd(11)} ${sec(e-t).padStart(7)}  longest freeze ${String(Math.max(0,...f)).padStart(6)} ms, over 100 ms ${String(f.length).padStart(3)} = ${sec(sum(f)).padStart(7)};  waits for programs ${String(w.length).padStart(3)} = ${sec(sum(w.map(x=>x[1]))).padStart(7)}`);});
  {const t=marks[1][1],f=D.frames.filter(x=>x[0]>=t&&x[0]<t+num("first",180)*1000&&x[1]>100).map(x=>x[1]);console.log(`  SUM title ${sec(t)}; the ${num("first",180)} s after it (${sec(end-t)} seen): longest freeze ${Math.max(0,...f)} ms, all over 100 ms ${sec(sum(f))}, over 250 ms ${f.filter(x=>x>250).length}`);}
  if(D.glsl)console.log("  GLSL",JSON.stringify(D.glsl));if(o.out)fs.writeFileSync(o.out+visit+".json",JSON.stringify({...D,marks}));await p.close();
}
await b.close();s.close();process.exit(0);
