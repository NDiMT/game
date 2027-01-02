#!/usr/bin/env node
// node tools/touchrun.mjs [folder=build/web] [out=/x-] [to=town] [most=900] [cls=quick] [args="tier=low"]     a player with two thumbs on the built page: title, the book, the funeral, the first fights and through the gate into `to` (town or nave), with nothing but touches. Prints ok or BAD, exit code 1 when it does not get there.
// Nothing is drawn between the pictures (software needs half a second for one), so it runs about as fast as on a phone. It steers by what the page reports (BELIEF: main.gd _report, _where_to).
import path from "node:path";import {serve,browser,root} from "./lib.mjs";
const o=Object.fromEntries(process.argv.slice(2).filter(a=>/^\w+=/.test(a)).map(a=>a.split(/=(.*)/s).slice(0,2))),wait=ms=>new Promise(k=>setTimeout(k,ms)),W=844,H=390;
const s=await serve(o.folder&&path.resolve(o.folder)),b=await browser(),c=await b.newContext({viewport:{width:W,height:H},deviceScaleFactor:1,hasTouch:true,isMobile:true});
await c.addInitScript(()=>{window.__blind=false;const P=window.WebGL2RenderingContext.prototype;for(const k of ["drawArrays","drawElements","drawArraysInstanced","drawElementsInstanced","drawRangeElements"]){const f=P[k];P[k]=function(){if(!window.__blind)return f.apply(this,arguments);};}});
const p=await c.newPage(),d=await c.newCDPSession(p),sp={},err=[];let last=null,bad=0,n=0;const t0=Date.now(),clock=()=>((Date.now()-t0)/1000).toFixed(0).padStart(4)+" s",say=(ok,...t)=>{if(!ok)bad++;console.log(clock(),ok?"ok ":"BAD",...t);};
p.on("console",m=>{const t=m.text(),q=t.match(/^SPOTS (\w+) (.*)/);if(q)sp[q[1]]=Object.fromEntries(JSON.parse(q[2]).map(z=>[z[0],z.slice(1)]));else if(t.startsWith("BELIEF "))last=JSON.parse(t.slice(7));else if(/SCRIPT ERROR|USER ERROR/.test(t)&&err.length<6)err.push(t.slice(0,300));});
const blind=v=>p.evaluate(v=>{window.__blind=v;},v),pic=async name=>{if(!o.out)return;await blind(false);await wait(3500);await p.screenshot({path:o.out+String(n++).padStart(2,"0")+"-"+name+".png"});await blind(true);};
const down=new Map(),send=type=>d.send("Input.dispatchTouchEvent",{type,touchPoints:[...down].map(([id,[x,y]])=>({id,x,y,radiusX:6,radiusY:6,force:1}))});
const put=async(id,x,y)=>{const was=down.has(id);down.set(id,[x,y]);await send(was?"touchMove":"touchStart");},lift=async id=>{const q=down.get(id);if(!q)return;down.delete(id);await d.send("Input.dispatchTouchEvent",{type:"touchEnd",touchPoints:[{id,x:q[0],y:q[1]}]});};      // the one that is lifted, not those that stay
const tap=async(x,y,ms=90)=>{await put(9,x,y);await wait(ms);await lift(9);},till=async(q,ms)=>{const e=Date.now()+ms;while(Date.now()<e){if(q())return true;await wait(50);}return false;};
const hit=async(pg,id)=>{if(!await till(()=>sp[pg]?.[id],40000)){say(false,"no",id,"on",pg,Object.keys(sp[pg]||{}).join(" "));return false;}await tap(...sp[pg][id]);await wait(300);return true;};
await p.goto(s.url+"/?"+Math.random()+"#spots=1&report=0.12&"+(o.args||"tier=low"));await p.waitForFunction(()=>window.__up,undefined,{timeout:240000});
say(await till(()=>sp.front?.new,60000),"the title stands");await wait(1500);await pic("title");await blind(true);await hit("front","new");
if(await till(()=>sp.book?.quick,60000)){say(true,"the book is open");await pic("book");if(o.cls&&o.cls!=="quick")await hit("book","c:"+o.cls);await hit("book","quick");await wait(2500);await pic("filled");await hit("book","blot");}else say(false,"no book");
say(await till(()=>last,120000),"the story begins:",last?.scene);
const seen=new Set(),mark=async k=>{if(seen.has(k))return;seen.add(k);console.log(clock(),"   ",k,"life",last.life);await pic(k.replace(/\W+/g,"_"));};
const stop=async()=>{await lift(1);},STICK=[120,H-110],LOOK=[W*.62,H*.38];
let sway=1,goal=o.to||"town",strikes=0,said="",same=0,uses=0,stuck=0,was=null;
while((Date.now()-t0)/1000<+(o.most||900)&&last){
  const l=last;
  if(l.place===goal){await stop();say(true,"through the door into",goal);await wait(2500);await pic(goal);break;}
  if(sp.over?.again){say(false,"died");await hit("over","again");continue;}
  if(l.talk||l.scene||l.reading){
    await stop();if(l.scene)await mark("scene "+l.scene);
    const say_=Object.keys(sp.talk||{}).filter(k=>/^say\d/.test(k));
    if(l.hand==="look"){await put(2,...LOOK);for(let i=1;i<12;i++){await put(2,LOOK[0]-i*14,LOOK[1]);await wait(40);}await lift(2);}
    else if(l.hand==="walk"){await put(1,...STICK);await put(1,STICK[0],STICK[1]-44);await wait(500);}
    else if(sp.talk?.hand&&l.hand){await tap(...sp.talk.hand,l.hand==="hold"?3500:120);}
    else if(sp.sky?.light){await mark("a star");await tap(...sp.sky.light);await wait(600);}
    else if(sp.sky&&Object.keys(sp.sky).some(k=>k.startsWith("star:"))){await mark("the sky");await tap(...sp.sky[Object.keys(sp.sky).find(k=>k.startsWith("star:"))]);await wait(600);}
    else if(sp.sky?.back&&l.reading==="sky"){await tap(...sp.sky.back);await wait(500);}
    else if(say_.length){await mark("first answers");await tap(...sp.talk[say_[0]]);await wait(250);}
    else {await tap(W*.5,H*.45);await wait(260);}
    await wait(60);continue;}
  const [turn,far,what]=l.to||[0,0,""];
  if(!what){await stop();await wait(120);continue;}
  if(l.phase==="fight")await mark("fight "+(l.quests.main>=2?"on the path":"with Lunt"));
  if(Math.abs(turn)>.06){const dx=-Math.max(-60,Math.min(60,turn*34));await put(2,...LOOK);await put(2,LOOK[0]+dx,LOOK[1]);await wait(40);await lift(2);}
  if(far>(what==="foe"?1.7:l.near?1.6:.1)&&Math.abs(turn)<.9){if(!down.has(1))await put(1,...STICK);const aside=stuck>20&&far>4?(Math.floor(stuck/24)%2?44:-44):0;await put(1,STICK[0]+(sway=-sway)+aside,STICK[1]-(aside?12:44));}else await stop();
  if(what==="foe"&&far<2.6){await put(3,W-12-66,H-9-70);await wait(90);await lift(3);strikes++;}
  if(what==="goal"&&far<3&&l.near){await stop();await tap(W-12-208,H-9-60);uses++;await wait(400);}
  if(was&&Math.hypot(l.p[0]-was[0],l.p[2]-was[2])<.3){if(++stuck>200){say(false,"stands still at",l.p.join(" "),"to",JSON.stringify(l.to));await pic("stuck");break;}}else{stuck=0;was=l.p;}
  const at=last.t;await till(()=>last.t!==at,400);
}
await stop();say(last?.place===goal,"arrived in",last?.place,"life",last?.life,"strokes",strikes,"uses",uses);say(!err.length,"no errors",err.join("\n    "));
await b.close();s.close();console.log("TOUCHRUN bad",bad);process.exit(bad?1:0);
