// node dark/tools/shot.mjs <folder of the page> out.png [WxH[@ratio]] [settings, e.g. "t=18.5"] [seconds]   a picture of the proof as a web page
import {serve,browser} from "../../tools/lib.mjs";
const [dir,out,size="844x390@2",args="",sec="3"]=process.argv.slice(2),[wh,dpr="1"]=size.split("@"),[w,h]=wh.split("x").map(Number);
const s=await serve(dir),b=await browser(),p=await (await b.newContext({viewport:{width:w,height:h},deviceScaleFactor:+dpr,hasTouch:true})).newPage();
p.on("console",m=>console.log(m.type(),m.text().slice(0,400)));p.on("pageerror",e=>console.log("PAGE",e.message));
const t=Date.now();await p.goto(s.url+"/#"+args);await p.waitForFunction(()=>window.__up,{timeout:55000}).then(()=>console.log("up after ms",Date.now()-t),()=>console.log("NOT UP"));
await p.waitForTimeout(sec*1000);await p.screenshot({path:out});await b.close();s.close();
