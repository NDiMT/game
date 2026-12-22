// close looks: the water falling and rising past her, her hand coming up, the small one's walk (crops)
const {chromium}=require('playwright');const fs=require('fs');(async()=>{
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const p=await b.newPage({viewport:{width:390,height:844},deviceScaleFactor:1});p.on('pageerror',e=>console.log('ERR',String(e).slice(0,400)));
await p.addInitScript(()=>{const q=window.requestAnimationFrame.bind(window);let n=0;window.requestAnimationFrame=f=>n++<1?q(f):0});
await p.goto('file://'+__dirname+'/sea_toy.html');await p.waitForFunction(()=>{try{return !!G.view}catch(e){return false}},null,{timeout:30000});
await p.evaluate(()=>{dbg=1;window.T=performance.now();performance.now=()=>window.T;window.pe=(t,y)=>cv.dispatchEvent(new PointerEvent(t,{clientX:200,clientY:y,pointerId:1,bubbles:true}));window.adv=(s,f)=>{const n=Math.max(1,Math.round(s*30));for(let i=0;i<n;i++){window.T+=1000/30;if(f)f((i+1)/n);step(1/30,window.T)}}});
const cap=async n=>{const d=await p.evaluate(()=>{draw(window.T);return cv.toDataURL('image/jpeg',.9)});fs.writeFileSync('shots/m_'+n+'.jpg',Buffer.from(d.split(',')[1],'base64'))};
const sw=async(y0,y1,s,n,tag)=>{await p.evaluate(y=>pe('pointerdown',y),y0);for(let i=0;i<n;i++){await p.evaluate(([a,b,s])=>adv(s,q=>pe('pointermove',a+(b-a)*q)),[y0+(y1-y0)*i/n,y0+(y1-y0)*(i+1)/n,s/n]);if(tag)await cap(tag+i)}await p.evaluate(y=>pe('pointerup',y),y1)};
await p.evaluate(()=>adv(1));await sw(200,700,.8,6,'a');await p.evaluate(()=>adv(1.5));
await sw(700,150,.7,4,'b');for(let i=0;i<8;i++){await p.evaluate(()=>adv(.36));await cap('c'+i)}
await sw(200,600,.8,1);await p.evaluate(()=>adv(2.6));await p.evaluate(()=>{pe('pointerdown',400);pe('pointerup',400)});
for(let i=0;i<14;i++){await p.evaluate(()=>adv(.14));await cap('w'+String(i).padStart(2,'0'))}
console.log(await p.evaluate(()=>JSON.stringify([G.pose,G.at,G.walk&&G.walk.d,G.view])));
await b.close()})();
