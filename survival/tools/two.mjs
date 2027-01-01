#!/usr/bin/env node
// node tools/two.mjs [out=/x-] [folder=build/web] [tier=low]      two phones in one room, as two friends play: fingers open the door on one page, type the code on the other; both work on one tree, the guest dies, the host's thumb lifts him up, the host leaves and the guest plays on. Prints ok or BAD.
// Built page first (node tools/web.mjs). The room is tools/room_stub.js, never the real one of an artifact.
import path from "node:path";import {root,serve,browser} from "./lib.mjs";
const o=Object.fromEntries(process.argv.slice(2).map(a=>a.split(/=(.*)/s).slice(0,2))),s=await serve(o.folder&&path.resolve(o.folder)),b=await browser(),wait=ms=>new Promise(k=>setTimeout(k,ms));let bad=0;const say=(ok,...t)=>{if(!ok)bad++;console.log(ok?"ok ":"BAD",...t);};
const ctx=await b.newContext({viewport:{width:844,height:390},deviceScaleFactor:1,hasTouch:true,isMobile:true});await ctx.addInitScript("window.__line="+JSON.stringify({lag:60,jitter:40,loss:.05}));await ctx.addInitScript({path:path.join(root,"tools/room_stub.js")});
async function phone(name,hash){const p=await ctx.newPage(),d=await ctx.newCDPSession(p),v={p,name,sp:{},last:null,err:[],did:[]};
  p.on("console",m=>{const t=m.text();if(t.startsWith("SPOTS "))v.sp=JSON.parse(t.slice(6));else if(t.startsWith("BELIEF "))v.last=JSON.parse(t.slice(7));else if(t.startsWith("HAPPENED "))v.did.push(t.slice(9));else if(/SCRIPT ERROR|USER ERROR|ERROR:|GLSL/.test(t)&&v.err.length<6)v.err.push(t.slice(0,300));});p.on("pageerror",e=>v.err.push(e.message));
  await p.goto(s.url+"/?"+name+"#spots=1&info=1&beat=0.5&mute=1&dry=1&tier="+(o.tier||"low")+hash);await p.waitForFunction(()=>window.__up,undefined,{timeout:150000});
  v.till=async(q,ms=30000)=>{const e=Date.now()+ms;while(Date.now()<e){if(q())return true;await wait(60);}return false;};
  v.finger=(type,l)=>d.send("Input.dispatchTouchEvent",{type,touchPoints:l.map(([x,y,id=0])=>({x:Math.round(x),y:Math.round(y),id}))});
  v.at=n=>[v.sp[n][0]*844,v.sp[n][1]*390];
  v.tap=async n=>{if(!await v.till(()=>v.sp[n])){say(false,name,"no button",n,"there are",Object.keys(v.sp).join(" "));return;}await v.finger("touchStart",[v.at(n)]);await wait(250);await v.finger("touchEnd",[]);await wait(500);};
  v.shot=async n=>{if(o.out)await p.screenshot({path:o.out+n+".png"}).catch(e=>v.err.push("shot "+e.message));};return v;}
const A=await phone("host","&seed=5&who=odile");await A.tap("new");say(await A.till(()=>A.last&&A.last.status!=="title"&&A.sp.pause,60000),"host: a new world");
await A.tap("pause");await A.tap("door");say(await A.till(()=>A.last.code),"host: the door is open, code",A.last.code);await A.shot("door");await A.tap("resume");
// what the guest does with the thing he came with: stands beside the host, chops, falls
const B=await phone("guest","&who=barnaby&wait_title=1&do="+encodeURIComponent('wait 3; give axe 1; stand tuliptree:grown 1.6; wait 2; act 6; wait 5; x me.set("p", on_land(1.1, 22.6)); wait 3; x me.die("fall"); wait 60; x me.set("p", on_land(3.0, 26.0)); wait 900'));
await B.tap("joinp");for(const c of A.last.code)await B.tap("k_"+c);await B.shot("code");await B.tap("go");
say(await B.till(()=>B.last&&B.last.status==="in"&&Object.keys(B.last.players||{}).length>1,60000),"guest: in the same world");say(await A.till(()=>Object.keys(A.last.players).length>1),"host sees him");
say(await B.till(()=>B.last.log>2,40000)&&await A.till(()=>A.last.log>=B.last.log-1,15000),"the work of the guest is on both:",A.last.log,B.last.log);await A.shot("work_host");await B.shot("work_guest");
const down=v=>Object.values(v.last.players).some(q=>q[2]);say(await A.till(()=>down(A),60000),"the guest has fallen; the host sees it");await wait(1500);await A.shot("down");
say(await A.till(()=>/Lift/.test(A.last.target||""),8000),"the big button of the host says",A.last.target);await A.finger("touchStart",[A.at("act")]);const up=await A.till(()=>!down(A),25000);await A.shot("lifted");await A.finger("touchEnd",[]);say(up,"held: he stands again");
await wait(2500);say(A.last.sum===B.last.sum||await A.till(()=>A.last.sum===B.last.sum&&A.last.log===B.last.log,15000),"both believe the same: changes",A.last.log,B.last.log);await A.shot("both_host");await B.shot("both_guest");
const c0=B.last.clock;await A.p.close();say(await B.till(()=>B.last.host===B.last.me&&B.last.clock>c0+3,40000),"the host is gone: the guest's phone goes on, clock",Math.round(c0),"->",Math.round(B.last.clock));const l0=B.last.log;await B.finger("touchStart",[[150,210]]);await B.finger("touchMove",[[215,210]]);const p0=B.last.players[B.last.me];await wait(3500);await B.finger("touchEnd",[]);const p1=B.last.players[B.last.me];
say(Math.hypot(p1[0]-p0[0],p1[1]-p0[1])>1.5,"and walks:",Math.hypot(p1[0]-p0[0],p1[1]-p0[1]).toFixed(1),"m, changes",l0,"->",B.last.log);await B.shot("alone");
say(!A.err.length,"host: no errors",A.err.join(" | "));say(!B.err.length,"guest: no errors",B.err.join(" | "));console.log("TWO bad",bad);await b.close();s.close();process.exit(bad?1:0);
