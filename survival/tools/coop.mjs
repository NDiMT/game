#!/usr/bin/env node
// Several players in one world, played by bots, over a bad line; at the end: do they believe the same?
//   node tools/coop.mjs via=relay|room n=2 secs=40 [seed=5] [lag=60 jitter=40 loss=0.05] [late=<s>: the last one comes later] [quit=<s>: the host goes] [days=5 quick=8: the world runs 8 times as fast, the line does not; only sums and hours are compared] [draw=1] [shots=<prefix> at=<s>] [args=hour=20&at=house] [say=1]
// relay: native players without a window and a server/relay.js of their own. room: pages of the built web page (node tools/web.mjs first) with tools/room_stub.js as their claude object; nothing is drawn there (software would need a tenth of a second a picture) unless draw=1 or shots=.
// How they are compared: main.gd prints BELIEF twice a second: number of changes, sum over all chunks, clock, places. Two that stand at the same number of changes must have the same sum, and see each other where the other has been.
import {spawn} from "node:child_process";import path from "node:path";import {root,serve,browser} from "./lib.mjs";
const o=Object.fromEntries(process.argv.slice(2).map(a=>a.split(/=(.*)/s).slice(0,2))),via=o.via||"relay",n=+(o.n||2),quick=+(o.quick||1),secs=o.days?Math.ceil(+o.days*480/quick):+(o.secs||40),web=via==="room",wait=s=>new Promise(k=>setTimeout(k,s*1000)),t0=Date.now();
const code=Array.from({length:4},()=>"ABCDEFGHJKLMNPQRSTUVWXYZ"[Math.floor(Math.random()*24)]).join(""),logs=[],odd=[],stop=[],kill=[],port=7800+process.pid%900,line={lag:+(o.lag||60),jitter:+(o.jitter||40),loss:+(o.loss||.05)};
const hear=(i,l)=>{if(o.say&&!/^BELIEF|^HEAVY/.test(l))console.log(i,l.slice(0,200));if(l.startsWith("BELIEF "))logs[i].push({...JSON.parse(l.slice(7)),t:Date.now()-t0});else if(l.startsWith("HEAVY"))logs[i].heavy=l;else if(/error|failed|invalid|leak/i.test(l)&&!/global script cache|get_global_class_list|vsync|V-Sync|GL Driver/i.test(l))odd.push(i+": "+l.slice(0,300));};
const common=i=>[i?"join="+code:"host="+code,"who="+["odile","barnaby","tuva","lucian"][i],"seed="+(o.seed||5),"dry=1","mute=1","info=1","beat="+.5*quick,...(quick>1?["quick="+quick]:[]),"bot=day","botseed="+(i+1),...(o.args?o.args.split("&"):[])];
let srv,br,ctx;
if(!web){const r=spawn("node",[path.join(root,"server/relay.js"),port],{stdio:"ignore"});kill.push(()=>r.kill());await wait(.5);}
else{srv=await serve();br=await browser();ctx=await br.newContext({viewport:{width:844,height:390},deviceScaleFactor:1,hasTouch:true});await ctx.addInitScript("window.__line="+JSON.stringify(line));await ctx.addInitScript({path:path.join(root,"tools/room_stub.js")});
  if(!o.draw&&!o.shots)await ctx.addInitScript(()=>{const P=WebGL2RenderingContext.prototype;for(const k of ["drawArrays","drawElements","drawArraysInstanced","drawElementsInstanced","drawRangeElements"])P[k]=function(){};});kill.push(async()=>{await br.close();srv.close();});}
async function start(i){logs[i]=[];
  if(web){const p=await ctx.newPage();p.on("console",m=>hear(i,m.text()));p.on("pageerror",e=>odd.push(i+": PAGE "+e.message));await p.goto(srv.url+"/?"+i+"#"+common(i).join("&")+"&tier=low");await p.waitForFunction(()=>window.__up,undefined,{timeout:90000});
    stop[i]=()=>p.close({runBeforeUnload:false});logs[i].page=p;return;}
  const c=spawn("godot",["--headless","--path",root,"--",...common(i),"relay=ws://127.0.0.1:"+port,"lag="+line.lag,"jitter="+line.jitter,"loss="+line.loss],{detached:true});let buf="";const d=x=>{buf+=x;const l=buf.split("\n");buf=l.pop();l.forEach(q=>hear(i,q));};c.stdout.on("data",d);c.stderr.on("data",d);
  const end=()=>{try{process.kill(-c.pid,"SIGKILL");}catch{}};stop[i]=end;kill.push(end);}
for(let i=0;i<n;i++){if(i===n-1&&o.late)await wait(+o.late);await start(i);await wait(web?1:1.2);}
if(o.quit)setTimeout(()=>stop[0](),+o.quit*1000);
if(web&&o.shots){await wait(+(o.at||20));for(let i=0;i<n;i++)await logs[i].page.screenshot({path:o.shots+i+".png"}).catch(()=>{});await wait(Math.max(0,secs-(+(o.at||20))));}else await wait(secs);
let room=[];if(web)for(const l of logs)room.push(await l.page.evaluate(()=>window.__room).catch(()=>null));
for(const k of kill)await k();
let bad=0;const say=(ok,...t)=>{if(!ok)bad++;console.log(ok?"ok ":"BAD",...t);},ids=logs.map(l=>l.at(-1)?.me),med=a=>a.length?a.slice().sort((x,y)=>x-y)[a.length>>1]:null,top=a=>a.length?a.slice().sort((x,y)=>x-y)[Math.floor(a.length*.98)]:null;
logs.forEach((l,i)=>{const e=l.at(-1);if(!e)return say(false,"player",i,"never got in");console.log(`player ${i} ${e.me.slice(0,6)}: ${l.length} looks, host ${e.host===e.me?"me":ids.indexOf(e.host)}, clock ${e.clock}, changes ${e.n}, beasts ${e.beasts}, has [${e.has.join(" ")}], way there and back ${e.rtt} ms, biggest ${e.big} B, longest event ${e.long} B, log ${e.log}, facts ${e.facts}, day ${e.day}`);if(quick>1)console.log("   ",JSON.stringify(e.did));});
const live=logs.filter((l,i)=>l.length&&!(o.quit&&i===0)),sums=new Map();let same=0,other=0;
logs.forEach((l,i)=>l.forEach(e=>{const k=e.n;if(!sums.has(k))sums.set(k,new Map());sums.get(k).set(i,e.sum);}));for(const m of sums.values())if(m.size>1){if(new Set(m.values()).size===1)same++;else other++;}
say(same>5&&other<=same*.1,`same number of changes, same world: ${same} times, ${other} not (a change lost or swapped on the way is put right within seconds)`);
if(live.length>1){const a=live[0].at(-1);say(live.every(l=>Object.keys(l.at(-1).players).sort().join()===Object.keys(a.players).sort().join()&&l.at(-1).host===a.host),"same people, same host");say(live.every(l=>{const e=l.at(-1),z=live[0].findLast(x=>Math.abs(x.t-e.t)<400);return !z||Math.abs(z.clock-e.clock)<1.2*quick;}),"same hour");}
const near=(tr,x,z,t)=>{let b=1e9;for(let i=1;i<tr.length;i++){const p=tr[i-1],q=tr[i];if(q.t<t-1800||p.t>t+600)continue;const dx=q.x-p.x,dz=q.z-p.z,l=dx*dx+dz*dz,k=l?Math.max(0,Math.min(1,((x-p.x)*dx+(z-p.z)*dz)/l)):0;b=Math.min(b,Math.hypot(p.x+dx*k-x,p.z+dz*k-z));}return b<1e9?b:null;};
if(quick===1)for(let i=0;i<n;i++)for(let j=0;j<n;j++)if(i!==j&&logs[i].length&&logs[j].length){const tr=logs[i].filter(e=>e.players[ids[i]]).map(e=>({t:e.t,x:e.players[ids[i]][0],z:e.players[ids[i]][1]})),d=logs[j].slice(6).filter(e=>e.players[ids[i]]&&e.t<=tr.at(-1).t).map(e=>near(tr,e.players[ids[i]][0],e.players[ids[i]][1],e.t)).filter(x=>x!==null);say(d.length>5&&med(d)<.5&&top(d)<2.5,`${j} sees ${i} where ${i} has been: middle ${med(d)?.toFixed(2)} m, 98% within ${top(d)?.toFixed(2)} m, ${d.length} looks`);}
if(room.length)console.log("room",JSON.stringify(room));logs.forEach((l,i)=>l.heavy&&console.log(i,l.heavy.slice(0,230)));[...new Set(odd)].slice(0,12).forEach(l=>console.log("LOG",l));
console.log("COOP bad",bad,"odd lines",odd.length,"in",((Date.now()-t0)/1000).toFixed(0),"s");process.exit(bad?1:0);
