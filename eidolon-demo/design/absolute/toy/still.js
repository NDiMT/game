const {chromium}=require('playwright');const fs=require('fs');(async()=>{
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});
const p=await b.newPage({viewport:{width:390,height:693},deviceScaleFactor:2.77});p.on('pageerror',e=>console.log('ERR',String(e).slice(0,400)));
await p.addInitScript(()=>{const q=window.requestAnimationFrame.bind(window);let n=0;window.requestAnimationFrame=f=>n++<1?q(f):0});
await p.goto('file://'+__dirname+'/sea_toy.html');await p.waitForFunction(()=>{try{return !!G.view}catch(e){return false}},null,{timeout:30000});
for(const c of JSON.parse(process.argv[2])){const d=await p.evaluate(c=>{dbg=1;QL=3;G.fading=false;G.dv=1;G.ring=0;G.stir=0;G.a=1;G.fr=8;G.flip=1;G.stone=0;Object.assign(G,c.G);for(let i=0;i<NB;i++){const z=(i+.5)*10;ages[i]=z<G.L?0:Math.min(12,(z-G.L)/(c.sp||400))}setPose();draw(c.t||41234);return cv.toDataURL('image/jpeg',.93)},c);fs.writeFileSync('shots/'+c.n+'.jpg',Buffer.from(d.split(',')[1],'base64'))}
await b.close()})();
