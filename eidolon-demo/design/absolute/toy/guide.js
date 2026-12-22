// a player who knows nothing and does only what the page tells: does it bring them to the end?
const {chromium}=require('playwright');(async()=>{
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const p=await b.newPage({viewport:{width:390,height:844},deviceScaleFactor:1.3});p.on('pageerror',e=>console.log('ERR',String(e).slice(0,400)));
await p.addInitScript(()=>{const q=window.requestAnimationFrame.bind(window);let n=0;window.requestAnimationFrame=f=>n++<1?q(f):0});
await p.goto('file://'+__dirname+'/sea_toy.html');await p.waitForFunction(()=>{try{return !!G.view}catch(e){return false}},null,{timeout:30000});
await p.evaluate(()=>{dbg=1;$('l').style.display='none';for(const i of 'th')$(i).style.transition='none';window.T=performance.now();performance.now=()=>window.T;window.pe=(t,y)=>cv.dispatchEvent(new PointerEvent(t,{clientX:200,clientY:y,pointerId:1,bubbles:true}));
 window.adv=(s,f)=>{const n=Math.round(s*30);for(let i=0;i<n;i++){window.T+=1000/30;if(f)f(i/n);step(1/30,window.T)}}});
let k=0,last='';for(let i=0;i<22;i++){await p.evaluate(()=>{adv(2.0);draw(window.T);adv(.04);draw(window.T)});
 const s=await p.evaluate(()=>({d:G.done,t:todo(),pose:G.pose,L:Math.round(G.L),at:G.at,shown:$('t').textContent,o:$('t').style.opacity}));
 if(s.d){console.log('REACHED THE LIGHT after',i,'gestures');break}
 if(s.t&&s.t[1]!=last){last=s.t[1];console.log(k,JSON.stringify(s));await p.screenshot({path:'shots/gd'+k+++'.png'})}
 if(!s.t){await p.evaluate(()=>adv(1.5));continue}
 await p.evaluate(a=>{if(a=='tap'){pe('pointerdown',400);pe('pointerup',400);adv(6.8)}else{const y0=a=='down'?300:600,y1=a=='down'?620:280;pe('pointerdown',y0);adv(.7,q=>pe('pointermove',y0+(y1-y0)*q));pe('pointerup',y1)}},s.t[0])}
console.log(k,'steps shown');await b.close()})();
