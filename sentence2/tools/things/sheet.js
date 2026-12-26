/* node tools/things/sheet.js out.png "names=A,B&z=2&pal=0&cols=8&states=,burning&frames=1&icons=1"   pictures of what src/things.js really draws */
"use strict";
const fs=require("fs"),path=require("path"),{chromium}=require("playwright");
const PAL=[["#0b0a10","#2b2838","#8d8699","#ece5d5"],["#06110f","#143a38","#5fa08f","#e2f3df"],["#120708","#47181c","#c0604a","#f6dfc0"]];
(async()=>{const b=await chromium.launch(),a=process.argv.slice(2);
for(let i=0;i<a.length;i+=2){const q=Object.fromEntries(new URLSearchParams(a[i+1])),p=await b.newPage();p.on("pageerror",e=>console.log("PE",e.message));
  await p.setContent("<body style='margin:0'></body>");await p.evaluate(fs.readFileSync(path.join(__dirname,"../../src/things.js"),"utf8"));
  await p.evaluate(({q,PAL})=>{const z=+(q.z||2),names=q.names?q.names.split(","):Things.names,st=(q.states||"").split(","),P=PAL[+(q.pal||0)];Things.palette(P);
    const cells=[];names.forEach(n=>st.forEach(s=>{if(q.frames)for(let f=0;f<Things.frames(n);f++)cells.push([n,s,f]);else cells.push([n,s,+(q.f||0)]);}));
    const C=Things.CELL,cw=q.icons?(20+4)*z:(+(q.cw)||62)*z,ch=q.icons?24*z:(+(q.ch)||64)*z,cols=+(q.cols||8),k=document.createElement("canvas");k.width=cols*cw;k.height=Math.ceil(cells.length/cols)*ch;const x=k.getContext("2d");
    x.fillStyle=P[+(q.bg||1)];x.fillRect(0,0,k.width,k.height);
    cells.forEach((e,i)=>{const X=i%cols*cw,Y=(i/cols|0)*ch;if(q.icons){if((i/cols|0)&1){x.fillStyle=P[3];x.fillRect(X,Y,cw,ch);}x.drawImage(Things.icon(e[0],{scale:z,state:e[1]}),X+2*z,Y+2*z);}
      else{const c=Things.canvas(e[0],{scale:z,frame:e[2],state:e[1],step:+(q.step||2),k:q.k?+q.k:undefined,bites:+(q.bites||1)});x.drawImage(c,X+cw/2-C.x*z,Y+ch-C.y*z-4*z);}});
    k.style.display="block";document.body.append(k);},{q,PAL});
  await p.locator("canvas").screenshot({path:a[i]});await p.close();}
await b.close();})();
