// node tools/shot.mjs out.png [WxH[@ratio]] [seconds] [settings, e.g. "alone=1&bot=walk&seed=5"]   a picture of the built web page (node tools/web.mjs first)
import {serve,browser} from "./lib.mjs";
const [out,size="844x390@2",sec="6",args=""]=process.argv.slice(2),[wh,dpr="1"]=size.split("@"),[w,h]=wh.split("x").map(Number);
const s=await serve(),b=await browser(),p=await (await b.newContext({viewport:{width:w,height:h},deviceScaleFactor:+dpr,hasTouch:true})).newPage();
p.on("console",m=>{const t=m.text();if(!t.startsWith("BELIEF"))console.log(m.type(),t.slice(0,400));});p.on("pageerror",e=>console.log("PAGE",e.message));
const t=Date.now();await p.goto(s.url+"/#"+args);await p.waitForFunction(()=>window.__up,undefined,{timeout:90000}).then(()=>console.log("up after ms",Date.now()-t),()=>console.log("NOT UP"));
await p.waitForTimeout(sec*1000);await p.screenshot({path:out});await b.close();s.close();
