/* packs baked.json into src/things.js: an adaptive binary range coder, one stream per thing (the decoder is in runtime.js) */
"use strict";
const fs=require("fs"),path=require("path");
const ORDER="NAME TEETH MOTHER SHADOW TONGUE HEART HAND EYE DOG WOLF RAT MOTH CROW KING WITCH WIDOW GHOST CANDLE KNIFE LETTER BELL KEY COFFIN CROWN MIRROR ROPE HAMMER BREAD DOLL BONE RIVER RAIN STORM MOON FIRE GRAVE".split(" ");
function Enc(){let low=0n,range=0xffffffff,cache=0,size=1n;const out=[];
  const shift=()=>{if(low<0xff000000n||low>0xffffffffn){let c=cache;do{out.push((c+Number(low>>32n))&255);c=255;}while(--size);cache=Number((low>>24n)&255n);}size++;low=(low&0xffffffn)<<8n;};
  return {bit(P,i,b){const p=P[i],bound=(range>>>11)*p;if(!b){range=bound;P[i]=p+((2048-p)>>4);}else{low+=BigInt(bound);range=(range-bound)>>>0;P[i]=p-(p>>4);}while(range<16777216){range=(range*256)>>>0;shift();}},
    end(){for(let i=0;i<5;i++)shift();return Buffer.from(out);}};}
/* the same walk as in runtime.js */
function pack(frames,n){const e=Enc(),P=new Uint16Array(4*1024).fill(1024);let prev=null;
  for(const f of frames){for(let y=0;y<n;y++)for(let x=0;x<n;x++){const q=y*n+x,g=(a,i,j)=>i<0||j<0||i>=n?4:a[j*n+i];
      const c=prev?125+g(f,x-1,y)+5*g(f,x,y-1)+25*g(prev,x,y)+125*(g(prev,x+1,y)===4?1:0):g(f,x-1,y)+5*g(f,x,y-1)+25*g(f,x-1,y-1),s=f[q];
      e.bit(P,c*4,s===4?1:0);if(s!==4){e.bit(P,c*4+1,s>>1);e.bit(P,c*4+2+(s>>1),s&1);}}prev=f;}
  return e.end().toString("base64").replace(/=+$/,"");}
module.exports=function(baked,D,SRC){
  const names=ORDER.filter(n=>baked[n]).concat(Object.keys(baked).filter(n=>!ORDER.includes(n)).sort()),L=[];
  names.forEach(n=>{const b=baked[n],fr=b.f.map(s=>Array.from(s,Number));
    L.push(n+":["+JSON.stringify(b.ms)+","+b.up+","+fr.length+',"'+pack(fr,b.n||56)+'","'+pack([Array.from(b.i,Number)],20)+'"'+(b.n&&b.n!==56?","+b.n:"")+']');});
  const out=fs.readFileSync(path.join(D,"runtime.js"),"utf8").replace("/*GLYPHS*/",()=>fs.readFileSync(path.join(D,"glyphs.js"),"utf8").trim()).replace("/*DATA*/",()=>"\n"+L.join(",\n")+"\n");
  fs.writeFileSync(path.join(SRC,"things.js"),out);
  console.log("src/things.js",names.length+" things",out.length+" bytes; missing: "+(ORDER.filter(n=>!baked[n]).join(" ")||"none"));};
