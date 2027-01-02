#!/usr/bin/env node
// Several players on one train, played by bots, over a bad line. At the end: do they believe the same, and did every shell arrive?
//   node tools/coop.mjs via=relay|room n=2 secs=50 [seed=5] [lag=60 jitter=40 loss=0.05] [late=<s>: the last one comes later] [quit=<s>: the host goes] [run=1 quick=4: until the run is over or secs; the line is not faster, so take lag=8 jitter=5 loss=0]
//     [skill=.8] [fight=<name>: not for guests] [draw=1] [shots=<prefix> at=<s>] [args=hull=50&unlock=all] [say=1]
// relay: native players without a window and a server/relay.js of their own. room: pages of the built web page (node tools/web.mjs first) with tools/room_stub.js as their claude object; nothing is drawn there unless draw=1 or shots=.
// How they are compared: main.gd prints BELIEF twice a second (phase, place on the map, hull, guns, coins ...). Shells: what a guest asked ("load", "fire", "take") must be what the hosts got; what was refused goes back into his hands.
import {spawn} from "node:child_process";import path from "node:path";import {root,serve,browser} from "./lib.mjs";
const o=Object.fromEntries(process.argv.slice(2).map(a=>a.split(/=(.*)/s).slice(0,2))),via=o.via||"relay",n=+(o.n||2),quick=+(o.quick||1),secs=+(o.secs||50),web=via==="room",wait=s=>new Promise(k=>setTimeout(k,s*1000)),t0=Date.now();
const code=Array.from({length:4},()=>"ABCDEFGHJKLMNPQRSTUVWXYZ"[Math.floor(Math.random()*24)]).join(""),logs=[],odd=[],runs=[],stop=[],kill=[],port=7800+process.pid%900,line={lag:+(o.lag||60),jitter:+(o.jitter||40),loss:+(o.loss||.05)};
const hear=(i,l)=>{if(o.say&&!/^BELIEF|^HEAVY/.test(l))console.log(i,l.slice(0,+(o.say>1?o.say:200)));if(l.startsWith("BELIEF ")){try{logs[i].push({...JSON.parse(l.slice(7)),t:Date.now()-t0});}catch{}}else if(l.startsWith("HEAVY"))logs[i].heavy=l;else if(l.startsWith("RUN "))runs.push([i,l]);
  else if(/error|failed|invalid|leak|broken/i.test(l)&&!/global script cache|get_global_class_list|vsync|V-Sync|GL Driver/i.test(l))odd.push(i+": "+l.slice(0,220));};
const common=i=>[i?"join="+code:"host="+code,"who="+["gaskell","oona","pim","tipple"][i],"seed="+(o.seed||5),"dry=1","mute=1","info=1","beat="+.5*quick,...(quick>1?["quick="+quick]:[]),"bot=1","mates="+(o.late?n-1:n),"skill="+(o.skill||.8),"botseed="+(i+1),...(o.args?o.args.split("&"):[]),...(o.fight&&!i?["fight="+o.fight]:[])];
let srv,br,ctx;
if(!web){const r=spawn("node",[path.join(root,"server/relay.js"),port],{stdio:"ignore"});kill.push(()=>r.kill());await wait(.5);}
else{srv=await serve();br=await browser();ctx=await br.newContext({viewport:{width:844,height:390},deviceScaleFactor:1,hasTouch:true});await ctx.addInitScript("window.__line="+JSON.stringify(line));await ctx.addInitScript({path:path.join(root,"tools/room_stub.js")});
  if(!o.draw&&!o.shots)await ctx.addInitScript(()=>{const P=WebGL2RenderingContext.prototype;for(const k of ["drawArrays","drawElements","drawArraysInstanced","drawElementsInstanced","drawRangeElements"])P[k]=function(){};});kill.push(async()=>{await br.close();srv.close();});}
async function start(i){logs[i]=[];
  if(web){const p=await ctx.newPage();p.on("console",m=>hear(i,m.text()));p.on("pageerror",e=>odd.push(i+": PAGE "+e.message));await p.goto(srv.url+"/?"+i+"#"+common(i).join("&")+"&tier=low");await p.waitForFunction(()=>window.__up,undefined,{timeout:90000});
    stop[i]=()=>p.close({runBeforeUnload:false});logs[i].page=p;return;}
  const c=spawn("godot",["--headless","--path",root,"--","blank=1",...common(i),"relay=ws://127.0.0.1:"+port,"lag="+line.lag,"jitter="+line.jitter,"loss="+line.loss],{detached:true});let buf="";const d=x=>{buf+=x;const l=buf.split("\n");buf=l.pop();l.forEach(q=>hear(i,q));};c.stdout.on("data",d);c.stderr.on("data",d);
  const end=()=>{try{process.kill(-c.pid,"SIGKILL");}catch{}};stop[i]=end;kill.push(end);}
for(let i=0;i<n;i++){if(i===n-1&&o.late)await wait(+o.late);await start(i);await wait(web?1:1.0);}
if(o.quit)setTimeout(()=>stop[0](),+o.quit*1000);
if(web&&o.shots){await wait(+(o.at||20));for(let i=0;i<n;i++)await logs[i].page.screenshot({path:o.shots+i+".png"}).catch(()=>{});await wait(Math.max(0,secs-(+(o.at||20))));}
else for(let t=0;t<secs&&!(o.run&&runs.length>=(o.quit?1:n));t+=.5)await wait(.5);
for(const k of kill)await k();
let bad=0;const say=(ok,...t)=>{if(!ok)bad++;console.log(ok?"ok ":"BAD",...t);},ids=logs.map(l=>l.at(-1)?.me);
logs.forEach((l,i)=>{const e=l.at(-1);if(!e)return say(false,"player",i,"never got in");console.log(`player ${i} ${e.me.slice(0,6)}: ${l.length} looks, host ${e.host===e.me?"me":ids.indexOf(e.host)}, ${e.phase} node ${e.node} hull ${e.hull} coins ${e.coins} foes ${e.foes} shots ${e.shots}, asked ${JSON.stringify(e.tally.asked)} refused ${JSON.stringify(e.tally.no)}`);});
if(o.keep){const fs=await import("node:fs");fs.writeFileSync(o.keep,JSON.stringify(logs.map(l=>[...l])));}      // keep=/x.json: all that was believed, to look at afterwards
const live=logs.filter((l,i)=>l.length&&!(o.quit&&i===0));
if(live.length>1){const a=live[0].at(-1);say(live.every(l=>Object.keys(l.at(-1).players).sort().join()===Object.keys(a.players).sort().join()&&l.at(-1).host===a.host),"same people, same host");
  const keys=["phase","node","seed","coins","cars","shelf","guns","holes","fires"],off=Object.fromEntries(keys.map(k=>[k,0]));let looks=0,hull=0;
  for(const l of live.slice(1))for(const e of l){const z=live[0].filter(x=>Math.abs(x.t-e.t)<700&&x.host===e.host);if(!z.length)continue;looks++;for(const k of keys){const f=x=>JSON.stringify(k==="guns"?x.guns.map(g=>[g[0],g[1]]):x[k]);if(!z.some(x=>f(x)===f(e)))off[k]++;}hull=Math.max(hull,Math.min(...z.map(x=>Math.abs(x.hull-e.hull))));}
  // the same metre of the line (between two looks of the host something may come and go, hence a few): what a guest believes must be what the host believed there, however late it came (a slow machine, a bad line)
  let same=0;const odd2=[],mid=(v,x,y)=>v>=Math.min(x,y)&&v<=Math.max(x,y);for(const l of live.slice(1))for(const e of l){const c=live[0].filter(x=>x.host===e.host&&x.phase===e.phase&&x.node===e.node),lo=c.findLast(x=>x.sdist<=e.sdist+.02),hi=c.find(x=>x.sdist>=e.sdist-.02);if(!lo||!hi||e.open)continue;same++;for(const k of ["coins","holes","fires","cars","shelf","hull"])if(!mid(e[k],lo[k],hi[k]))odd2.push([k,e[k],lo[k],hi[k]].join(" "));}
  say(odd2.length<=Math.max(2,same*.05),`same belief at the same metre of the line: of ${same} looks ${odd2.length} differ ${odd2.slice(0,4).join(", ")}`);
  if(o.draw)console.log("    (drawn pages on this machine are late, so this line is not judged:)",JSON.stringify(off),"of",looks);else say(looks>5&&(quick>1||Object.values(off).every(v=>v<=Math.max(1,looks*.06))),`same belief within .7 s${quick>1?" (fast run: not judged)":""}: of ${looks} looks differ ${JSON.stringify(off)}, hull at most ${hull} apart`);}
// every ask of a guest arrived (the last second may be on its way)
logs.forEach((l,i)=>{const e=l.at(-1);if(!e||(o.quit&&i===0))return;const then=l.findLast(x=>x.t<e.t-2500)??l[0];for(const k of ["take","load","fire","coal","mend"]){let got=0;for(const m of logs){const z=m.at(-1);got+=z?.tally.got[e.me+":"+k]||0;}const asked=e.tally.asked[k]||0,old=then.tally.asked[k]||0;if(asked)say(got<=asked&&got>=(o.quit?0:old),`player ${i} ${k}: asked ${asked}, arrived ${got}`);}});
for(const [i,l] of runs)console.log("player",i,l.slice(0,+(o.long||330)));
logs.forEach((l,i)=>l.heavy&&console.log(i,l.heavy.slice(0,230)));[...new Set(odd)].slice(0,12).forEach(l=>console.log("LOG",l));
console.log("COOP bad",bad,"odd lines",odd.length,"in",((Date.now()-t0)/1000).toFixed(0),"s");process.exit(bad?1:0);
