// plays the page through with real pointer events on a clock of its own; logs the state, and keeps frames if asked
const {chromium}=require('playwright');const fs=require('fs');(async()=>{
const cap=process.argv[2]=='cap';const W=cap?270:195,H=cap?584:422;
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const p=await b.newPage({viewport:{width:390,height:844},deviceScaleFactor:cap?+(process.argv[5]||.7):.25});p.on('pageerror',e=>console.log('ERR',String(e).slice(0,400)));
await p.goto('file://'+__dirname+'/sea_toy.html');await p.waitForFunction(()=>{try{return !!G.view}catch(e){return false}},null,{timeout:30000});
await p.evaluate(()=>{dbg=1;$('l').style.display='none';window.now=performance.now();window.pe=(t,y)=>cv.dispatchEvent(new PointerEvent(t,{clientX:200,clientY:y,pointerId:1,bubbles:true}));const P=performance.now.bind(performance);performance.now=()=>window.now;window.ndraw=draw;window.requestAnimationFrame=()=>0});await p.waitForTimeout(300);
const STEP=+(process.argv[3]||2),OUT=process.argv[4]||'frames';let n=0;const run=async(sec,fn)=>{const f=Math.round(sec*30);for(let i=0;i<f;i++){await p.evaluate(([s])=>{window.now+=1000/30;if(s)eval(s);step(1/30,window.now)},[fn?fn(i/f,i):null]);
 if(cap&&n%STEP==0){const d=await p.evaluate(()=>{draw(window.now);return cv.toDataURL('image/jpeg',.92)});fs.writeFileSync(OUT+'/'+String(n/STEP).padStart(4,'0')+'.jpg',Buffer.from(d.split(',')[1],'base64'))}n++}};
const st=async t=>console.log(t,JSON.stringify(await p.evaluate(()=>({pose:G.pose,L:Math.round(G.L),at:G.at,fad:G.fading,ready:G.ready,done:G.done,p:G.p.map(Math.round),H:Math.round(G.cam[2])}))));
const swipe=async(y0,y1,s)=>{await p.evaluate(y=>pe('pointerdown',y),y0);await run(s,k=>`pe('pointermove',${y0+(y1-y0)*(k*k*(3-2*k))})`);await p.evaluate(y=>pe('pointerup',y),y1)};
const tap=async()=>{await p.evaluate(()=>{pe('pointerdown',500);pe('pointerup',500)})};
fs.mkdirSync(OUT,{recursive:true});
await run(1.6);await st('start');
await swipe(250,700,1.1);await run(.5);await swipe(200,760,1.2);await run(1.5);await st('pulled A');
await swipe(760,300,1.3);await run(.4);await swipe(700,430,1.4);await run(1.2);await st('eyes');
await swipe(600,200,1.2);await run(3.0);await st('covered -> C?');
await swipe(200,760,1.2);await run(2.2);await st('pulled C');
await tap();await run(6.4);await st('walked to the palm');
await swipe(760,150,1.0);await swipe(760,150,.9);await run(3.2);await st('covered with her -> D?');
await swipe(200,760,1.2);await run(.2);await swipe(200,760,1);await run(2.4);await st('pulled D');
await tap();await run(7.2);await st('into the temple');
await b.close()})();
