#!/usr/bin/env node
// Several players in one dungeon, played by simple bots; at the end: do they believe the same?
//   node tools/coop.mjs via=relay|room n=2 secs=40 [seed=5] [lag=60 jitter=40 loss=0.03] [late=<s>: the last one comes later] [quit=<s>: the host goes] [nap=<player>@<s>+<s>: one sleeps for a while, as a phone in a pocket does; native only] [shots=<file prefix> at=<s>[,<s>...]] [size=844x390@1] [web=1: relay, but in the web page] [bot=0]
// relay: native clients (headless, or with pictures under xvfb) and a relay of their own. room: pages of the built web page with tools/room_stub.js as their claude object.
import {spawn} from "node:child_process";import fs from "node:fs";import path from "node:path";
import {root,serve,browser} from "./lib.mjs";
const o=Object.fromEntries(process.argv.slice(2).map(a=>a.split(/=(.*)/s).slice(0,2))),via=o.via||"relay",n=+(o.n||2),secs=+(o.secs||40),web=via==="room"||o.web;
const code="AB"+"CDEFGHJK"[Math.floor(Math.random()*8)]+"XYZQRSTU"[Math.floor(Math.random()*8)],logs=[],odd=[],wait=s=>new Promise(k=>setTimeout(k,s*1000)),sinceStart=Date.now();
const line=(i,l)=>{if(l.startsWith("BELIEF "))logs[i].push(JSON.parse(l.slice(7)));else if(/error|failed|invalid|leak/i.test(l)&&!/global script cache|get_global_class_list|V-Sync|vsync/i.test(l))odd.push(i+": "+l.slice(0,300));};
const port=7800+process.pid%900,common=i=>[i?"join="+code:"open="+code,"via="+via,"relay=ws://127.0.0.1:"+port,"name="+["Ann","Bob","Cid","Dee"][i],"report=0.1",...(o.bot==="0"?[]:["bot=walk"]),"seed="+(o.seed||5),...(o.args?o.args.split("&"):[])];
const kill=[],stop=[],shot=[];
if(via==="relay"){const r=spawn("node",[path.join(root,"server/relay.js"),port],{stdio:"ignore"});kill.push(()=>r.kill());await wait(.4);}
let page0,srv,br,ctx;
if(web){srv=await serve();br=await browser();const [wh,d="1"]=(o.size||"844x390@1").split("@"),[w,h]=wh.split("x").map(Number);ctx=await br.newContext({viewport:{width:w,height:h},deviceScaleFactor:+d,hasTouch:true});
  if(via==="room"){await ctx.addInitScript("window.__line="+JSON.stringify({lag:+(o.lag||60),jitter:+(o.jitter||40),loss:+(o.loss||.03)}));await ctx.addInitScript({path:path.join(root,"tools/room_stub.js")});}
  kill.push(async()=>{await br.close();srv.close();});}
async function start(i){logs[i]=[];
  if(web){const p=await ctx.newPage();p.on("console",m=>line(i,m.text()));p.on("pageerror",e=>odd.push(i+": PAGE "+e.message));await p.goto(srv.url+"/?"+i+"#"+common(i).join("&"));await p.waitForFunction(()=>window.__up,undefined,{timeout:90000});
    stop[i]=()=>p.close({runBeforeUnload:false});shot[i]=t=>p.screenshot({path:o.shots+i+(t?"-"+t:"")+".png"});logs[i].page=p;return;}
  const extra=via==="relay"&&(o.lag||o.loss)?["lag="+(o.lag||0),"jitter="+(o.jitter||0),"loss="+(o.loss||0)]:[],g=["--path",root,"tools/old.tscn"],user=["--",...common(i),...extra,...(o.shots?["shot="+o.shots+i+".png","at="+(o.at||20)]:[])];
  const c=o.shots?spawn("xvfb-run",["-a","-s","-screen 0 2600x1400x24","godot","--rendering-driver","opengl3","--audio-driver","Dummy","--resolution",(o.size||"844x390").split("@")[0],...g,...user],{detached:true}):spawn("godot",["--headless",...g,...user],{detached:true});
  let buf="";const hear=d=>{buf+=d;const l=buf.split("\n");buf=l.pop();l.forEach(x=>line(i,x));};c.stdout.on("data",hear);c.stderr.on("data",hear);
  const end=()=>{try{process.kill(-c.pid);}catch{}};end.pid=c.pid;stop[i]=end;kill.push(end);}
for(let i=0;i<n;i++){if(i===n-1&&o.late)await wait(+o.late);await start(i);await wait(web?1:.8);}
if(o.nap){const [,i,at,len]=/(\d+)@(\d+)\+(\d+)/.exec(o.nap);setTimeout(()=>stop[i].pid&&process.kill(-stop[i].pid,"SIGSTOP"),at*1000);setTimeout(()=>stop[i].pid&&process.kill(-stop[i].pid,"SIGCONT"),(+at+ +len)*1000);}
if(web&&o.shots)String(o.at||20).split(",").forEach((t,_,a)=>setTimeout(()=>shot.forEach(f=>f(a.length>1?t:"").catch(()=>{})),t*1000));
if(o.quit)setTimeout(()=>stop[0](),+o.quit*1000);
await wait(secs);
let room=[];if(via==="room")for(const l of logs)try{room.push(await l.page.evaluate(()=>window.__room));}catch{room.push(null);}
for(const k of kill)await k();
// ---- what they believed
const med=a=>a.length?a.slice().sort((x,y)=>x-y)[a.length>>1]:null,top=a=>a.length?a.slice().sort((x,y)=>x-y)[Math.floor(a.length*.98)]:null,r2=x=>x===null?"-":x.toFixed(2);
const along=(tr,x,z,c)=>{let b=1e9;for(let i=1;i<tr.length;i++){const p=tr[i-1],q=tr[i];if(q.c<c-1.3||p.c>c+.1)continue;const dx=q.x-p.x,dz=q.z-p.z,l=dx*dx+dz*dz,k=l&&l<9?Math.max(0,Math.min(1,((x-p.x)*dx+(z-p.z)*dz)/l)):1;b=Math.min(b,Math.hypot(p.x+dx*k-x,p.z+dz*k-z));}return b<1e9?b:null;};
let bad=0;const say=(ok,...t)=>{if(!ok)bad++;console.log(ok?"ok ":"BAD",...t);};
const ids=logs.map(l=>l.length?l[l.length-1].me:"?");
logs.forEach((l,i)=>{if(!l.length)return say(false,"player",i,"never got in");const e=l[l.length-1];console.log(`player ${i} ${e.me.slice(0,6)}: ${l.length} reports, rooms ${e.path.length} [${e.path}] ${e.phase}, seats ${e.seats.length}, host ${e.host===e.me?"me":ids.indexOf(e.host)}, monsters ${Object.keys(e.monsters).length}, delay ${e.delay} ms, biggest ${e.biggest} B, out ${(e.out/(e.t/1000)/1024).toFixed(1)} K/s, slowest frame ${Math.max(...l.slice(5).map(x=>x.slow))} ms, room preparation at most ${e.prep.toFixed(1)} ms a frame`);});
const live=logs.filter((l,i)=>l.length&&!(o.quit&&i===0));
if(live.length){const a=live[0].at(-1);say(live.every(l=>l.at(-1).seed===a.seed&&Math.abs(l.at(-1).path.length-a.path.length)<=1&&l.at(-1).path.every((d,i)=>a.path[i]===undefined||a.path[i]===d)),"same run, same way");say(live.every(l=>l.at(-1).seats.join()===a.seats.join()&&l.at(-1).host===a.host),"same people, same host");}
for(let i=0;i<n;i++)for(let j=0;j<n;j++){if(i===j||!logs[i]?.length||!logs[j]?.length)continue;const id=ids[i],own=new Map();
  for(const e of logs[i]){const h=e.heroes[id];if(!own.has(h[5]))own.set(h[5],[]);own.get(h[5]).push({c:e.clock,x:h[0],z:h[2],m:h[3]});}
  /* the first 2.5 s of a newcomer do not count: his clock settles */const d=[],far=[];let mode=0,all=0;for(const e of logs[j]){const h=e.heroes[id];if(e.t<logs[j][0].t+2500||!h||h[5]!==e.path.length||!own.has(h[5]))continue;const b=along(own.get(h[5]),h[0],h[2],e.clock);if(b!==null){d.push(b);if(b>1.5&&far.length<4){const t=own.get(h[5]).filter(p=>Math.abs(p.c-e.clock)<.7).map(p=>`${(p.c-e.clock).toFixed(2)}:${p.x},${p.z}`);far.push(`   room ${h[5]} ${e.phase} at ${(e.t/1000).toFixed(1)}s seen ${h[0]},${h[2]} (${b.toFixed(1)} m off), own ${t.filter((x,i)=>i%3===0).join(' ')}`);}}const near=own.get(h[5]).filter(p=>p.c<=e.clock+.1&&p.c>e.clock-1.3);if(near.length){all++;if(!near.some(p=>p.m===h[3]))mode++;}}
  say(d.length>10&&med(d)<.25&&top(d)<1.5,`${j} sees ${i} where ${i} has been: median ${r2(med(d))} m, 98% within ${r2(top(d))} m, ${d.length} looks; wrong shape ${mode}/${all}`);if(d.length&&top(d)>=1.5)far.forEach(x=>console.log(x));}
for(let j=1;j<n;j++){if(!logs[j]?.length)continue;const d=[];let extra=0,cnt=0;const tr=new Map();for(const e of logs[0])for(const [k,m] of Object.entries(e.monsters)){if(!tr.has(k))tr.set(k,[]);tr.get(k).push({c:e.clock,x:m[0],z:m[1]});}
  for(const e of logs[j]){if(e.host!==ids[0]||!logs[0].some(x=>x.host===ids[0]&&Math.abs(x.clock-e.clock)<.4))continue;for(const [k,m] of Object.entries(e.monsters)){cnt++;const b=tr.has(k)?along(tr.get(k),m[0],m[1],e.clock):null;if(b===null)extra++;else d.push(b);}}
  say(d.length?med(d)<.25&&top(d)<1.5&&extra<cnt*.02:false,`${j} sees the host's monsters where they were: median ${r2(med(d))} m, 98% within ${r2(top(d))} m, ${d.length} looks, ${extra} the host did not have`);}
const falls=logs.map((l,i)=>l.filter((e,k)=>k&&e.heroes[ids[i]][3]===1&&l[k-1].heroes[ids[i]][3]===0).length),carried=logs[0].filter((e,k)=>k&&Object.keys(e.carried).length&&!Object.keys(logs[0][k-1].carried).length).length;
const up=logs.map((l,i)=>l.filter((e,k)=>k&&e.phase==="fight"&&e.heroes[ids[i]][3]===0&&l[k-1].heroes[ids[i]][3]===1).length);
console.log("fell",falls.join(" "),"| grown back in a fight",up.join(" "),"| skulls taken up",carried,room.length?"| room "+JSON.stringify(room):"");
[...new Set(odd)].slice(0,20).forEach(l=>console.log("LOG",l));console.log("COOP bad",bad,"odd lines",odd.length,"in",((Date.now()-sinceStart)/1000).toFixed(0),"s");process.exit(bad?1:0);
