#!/usr/bin/env node
// node sound/tools/page.mjs [folder=build/web] [secs=25] [args="new=1&seed=5"] [cpu=1]      the built page (node tools/web.mjs first): does it sound in a browser, how soon after the first touch, how loud? All that goes to the loudspeaker is measured on its way there.
import path from "node:path";import {serve,browser} from "../../tools/lib.mjs";
const o=Object.fromEntries(process.argv.slice(2).map(a=>a.split(/=(.*)/s).slice(0,2))),wait=s=>new Promise(k=>setTimeout(k,s*1000));
const s=await serve(o.folder&&path.resolve(o.folder)),b=await browser(),c=await b.newContext({viewport:{width:422,height:196},hasTouch:true});
await c.addInitScript(()=>{
  window.__a={starts:0,first:0,states:[],top:0,lv:[]};const A=window.__a,real=AudioNode.prototype.connect;
  AudioNode.prototype.connect=function(d,...r){if(d instanceof AudioDestinationNode&&!this.__m){const x=this.context;if(!x.__an){x.__an=x.createAnalyser();x.__an.fftSize=4096;x.__an.__m=1;real.call(x.__an,d);A.x=x;const f=new Float32Array(4096);setInterval(()=>{x.__an.getFloatTimeDomainData(f);let e=0,t=0;for(const v of f){e+=v*v;t=Math.max(t,Math.abs(v));}e=Math.sqrt(e/4096);A.top=Math.max(A.top,t);A.lv.push(e);if(e>1e-4&&!A.first)A.first=performance.now();},80);}return real.call(this,x.__an,...r);}return real.call(this,d,...r);};
  const st=AudioBufferSourceNode.prototype.start;AudioBufferSourceNode.prototype.start=function(...r){A.starts++;return st.apply(this,r);};
  addEventListener("pointerdown",()=>{A.touch??=performance.now();},true);addEventListener("touchstart",()=>{A.touch??=performance.now();},true);});
const p=await c.newPage();let bad=0;p.on("pageerror",e=>{bad++;console.log("PAGE",e.message);});p.on("console",m=>{const t=m.text();if(o.say||/rror|SOUND/.test(t))console.log(t.slice(0,300));});
if(+o.cpu>1){const q=await c.newCDPSession(p);await q.send("Emulation.setCPUThrottlingRate",{rate:+o.cpu});}
const t=Date.now();await p.goto(s.url+"/#dry=1&info=1&tier=low&"+(o.args||"new=1&seed=5"));await p.waitForFunction(()=>window.__up,undefined,{timeout:200000}).catch(()=>console.log("NOT UP"));console.log("up after s",(Date.now()-t)/1000);
await wait(1);const q=[350,150];await p.touchscreen.tap(...q);for(let i=0;i<Math.floor((+(o.secs||25))/3);i++){await wait(3);await p.touchscreen.tap(...q).catch(()=>{});}
const a=await p.evaluate(()=>{const A=window.__a,l=A.lv.slice().sort((x,y)=>x-y),d=v=>+(20*Math.log10(v+1e-6)).toFixed(1);return{state:A.x?.state,rate:A.x?.sampleRate,starts:A.starts,"first sound after first touch, ms":A.first&&A.touch?Math.round(A.first-A.touch):null,"highest peak":+A.top.toFixed(3),"middle dB":d(l[l.length>>1]||0),"loudest dB":d(l.at(-1)||0)};});
console.log(a);await b.close();s.close();process.exit(bad?1:0);
