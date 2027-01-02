/* node tools/things/final.js out.png   the contact sheet: every thing at doubled size, the same in a room with a creature in all
   three palettes, the states, the icons and the signs */
"use strict";
const fs=require("fs"),path=require("path"),{chromium}=require("playwright");
const PAL=[["#0b0a10","#2b2838","#8d8699","#ece5d5"],["#06110f","#143a38","#5fa08f","#e2f3df"],["#120708","#47181c","#c0604a","#f6dfc0"]],FOE=[["crypt","slime"],["cistern","watcher"],["archive","clerk"]];
const SRC=path.join(__dirname,"../../src/");
(async()=>{const b=await chromium.launch(),p=await b.newPage();p.on("pageerror",e=>console.log("PE",e.message));await p.setContent("<body style='margin:0;background:#000'></body>");
for(const f of ["stage.js","creatures-skull.js","creatures-a.js","creatures-b.js","rooms.js","things.js"])await p.evaluate(fs.readFileSync(SRC+f,"utf8"));
await p.evaluate(async({PAL,FOE})=>{
  const N=Things.names,W=1560,k=document.createElement("canvas");k.width=W;k.height=3*860+3*3*150+560+130;const x=k.getContext("2d");let y=0;
  for(let f=0;f<3;f++){Things.palette(PAL[f]);
    const h=Math.max(3.05,2.75/(195/215)),s=await Stage.portrait(FOE[f][1],195,215,{room:FOE[f][0],palette:PAL[f],frame:[h,-.42,0,0]});x.imageSmoothingEnabled=false;
    for(let i=0;i<8;i++){const X=i%4*390,Y=y+(i/4|0)*430;x.drawImage(s,X,Y,390,430);
      for(let j=0;j<4;j++){const n=N[(i*4+j+f*4)%36];Things.draw(x,n,X+50+j*97,Y+416-(j%2?0:8),{frame:n==="MOTHER"&&f===2?4:0,shadow:true,halo:true});}}
    y+=860;}
  for(let f=0;f<3;f++){Things.palette(PAL[f]);x.fillStyle=PAL[f][1];x.fillRect(0,y,W,450);
    N.forEach((n,i)=>Things.draw(x,n,65+i%12*130,y+142+(i/12|0)*150,{frame:0}));y+=450;}
  Things.palette(PAL[0]);x.fillStyle=PAL[0][1];x.fillRect(0,y,W,560);
  ["MOTHER","TEETH","CANDLE"].forEach((n,j)=>["burning","wet","dead","angry","paper","iron","hungry","sharp","soft","secret","asleep","hurt"].forEach((s,i)=>Things.draw(x,n,65+i*130,y+172+j*185,{t:330,frame:0,state:s})));y+=560;
  x.fillStyle=PAL[0][3];x.fillRect(0,y,W,60);x.fillStyle=PAL[0][0];x.fillRect(0,y+60,W,70);
  N.forEach((n,i)=>x.drawImage(Things.icon(n,{scale:2}),2+i*43,y+10));Things.glyphs.forEach((g,i)=>x.drawImage(Things.glyph(g,{scale:2}),10+i*56,y+80));
  k.style.display="block";document.body.append(k);},{PAL,FOE});
await p.locator("canvas").screenshot({path:process.argv[2]});await b.close();})();
