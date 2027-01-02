/* node shot.js out.png "c=skull&room=crypt&speak=1" [more out/query pairs]  -> screenshots of the stage renderer */
const {chromium}=require('playwright');const path=require('path');
(async()=>{const a=process.argv.slice(2);const b=await chromium.launch();
for(let i=0;i<a.length;i+=2){const q=new URLSearchParams(a[i+1]);const W=+(q.get('w')||195),H=+(q.get('h')||215),z=+(q.get('z')||2);
const p=await b.newPage({viewport:{width:W*z,height:H*z}});p.on('console',m=>{if(/error|warn/.test(m.type()))console.log(m.text().slice(0,900))});p.on('pageerror',e=>console.log('PE',e.message));
const t=Date.now();await p.goto('file://'+path.join(__dirname,'shot.html')+'?'+a[i+1]);await p.waitForFunction(()=>document.title==='done',null,{timeout:60000});
await p.screenshot({path:a[i]});console.log(a[i],Date.now()-t+'ms');await p.close();}await b.close();})();
