// node dark/hands/bake/bake.mjs [name ...] [only=part,part]   bakes dark/{heroes,hands}/sdf/<name>.json -> dark/{heroes,hands}/mesh/<name>.json, read by dark/hands/mesh.gd
// Like dark/arms/bake/bake.mjs, but up to 32 bones and two coarse levels: `share` [middle, far] = parts of `tris`, `away` [m, m] from which they are used. Parts of an unchanged source come from a cache in the temp folder.
// <name>.json: {src: [glsl beside it or ../path], all: {for every part}, bones: {name: [parent or "", joint x y z, end x y z, pull]}, parts: {part: {fn, box, cell, tris, bones: [..], soft, ao, aoh, edge, crease, keep, share, away}}}
// fn is vec3 fn(vec3 p) = distance, material (quarters mean something, see dark/hands/gear.gdshader), paint 0..1.
// One buffer, gzipped: x y z as int16/8192 (differences, plane by plane), normal int8/127, then a byte each: material*16, occlusion, edge, paint, bone, bone, weight of the first; triangles as in tools/bake.
import fs from "node:fs";import os from "node:os";import path from "node:path";import zlib from "node:zlib";import crypto from "node:crypto";import {createRequire} from "node:module";import {fileURLToPath} from "node:url";
const here=path.dirname(fileURLToPath(import.meta.url)),dark=path.join(here,"..",".."),args=process.argv.slice(2),want=args.filter(a=>!a.includes("="));
const {chromium}=createRequire(path.join(dark,"..","..","x.js"))("playwright");const cache=path.join(os.tmpdir(),"gearbake");fs.mkdirSync(cache,{recursive:true});
const all={};for(const d of ["heroes","hands"]){const s=path.join(dark,d,"sdf");if(fs.existsSync(s))for(const f of fs.readdirSync(s))if(f.endsWith(".json"))all[f.slice(0,-5)]={dir:path.join(dark,d),...JSON.parse(fs.readFileSync(path.join(s,f),"utf8"))};}
const names=Object.keys(all).filter(n=>!want.length||want.includes(n));
let b=null,p=null;const mesher=fs.readFileSync(path.join(here,"mesher.js"),"utf8");
async function page(){if(p)return p;b=await chromium.launch({args:["--use-angle=swiftshader","--enable-unsafe-swiftshader"]});p=await b.newPage();
  p.on("console",m=>/GL Driver/.test(m.text())||console.log("  "+m.text().slice(0,1500)));p.on("pageerror",e=>console.log("PAGE",e.message));
  await p.setContent("<canvas></canvas>");await p.addScriptTag({content:mesher});return p;}
const buf=x=>Buffer.from(x,"base64"),fl=x=>{const b=buf(x);return new Float32Array(b.buffer.slice(b.byteOffset,b.byteOffset+b.length));};
const raw=r=>{const ib=buf(r.i);return {n:r.n,V:fl(r.v),K:fl(r.k),C:buf(r.c),I:new Int32Array(ib.buffer.slice(ib.byteOffset,ib.byteOffset+ib.length))};};
const Q=8192;
function pack({n,V,K,C,I,W}){const m=I.length,re=new Int32Array(n).fill(-1),ord=[],J=Array.from(I,i=>{if(re[i]<0){re[i]=ord.length;ord.push(i);}return re[i];});
  if(ord.length>65000)throw Error("too many corners "+ord.length);
  const N=ord.length,o=Buffer.alloc(N*16+m*2);let p=0;
  for(let j=0;j<3;j++){let l=0;for(const i of ord){const q=Math.round(V[i*3+j]*Q);o.writeInt16LE(((q-l+32768)&65535)-32768,p);l=q;p+=2;}}
  for(let j=0;j<3;j++)for(const i of ord){const L=Math.hypot(K[i*3],K[i*3+1],K[i*3+2])||1;o.writeInt8(Math.round(K[i*3+j]/L*127),p++);}
  for(let j=0;j<4;j++)for(const i of ord)o[p++]=C[i*4+j];
  for(let j=0;j<3;j++)for(const i of ord)o[p++]=W[i*3+j];
  let top=0;for(const i of J){o.writeUInt16LE(top-i,p);if(i===top)top++;p+=2;}
  return [N,zlib.gzipSync(o,{level:9}).toString("base64")];}
const segd=(p,a,b)=>{const e=[0,1,2].map(i=>b[i]-a[i]),q=[0,1,2].map(i=>p[i]-a[i]),l=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],h=l?Math.min(1,Math.max(0,(q[0]*e[0]+q[1]*e[1]+q[2]*e[2])/l)):0;return Math.hypot(...q.map((x,i)=>x-e[i]*h));};
function weigh(r,use,bones,scale,soft){const names=Object.keys(bones),W=Buffer.alloc(r.n*3);
  for(let i=0;i<r.n;i++){const p=[0,1,2].map(j=>r.V[i*3+j]/scale);let a=[-1,1e9],b=[-1,1e9];
    for(const u of use){const B=bones[u];if(!B)throw Error("no bone "+u);const s=B.slice(1,4),e=B.length>6?B.slice(4,7):s,d=segd(p,s,e)*(B[7]||1),x=[names.indexOf(u),d];if(d<a[1]){b=a;a=x;}else if(d<b[1])b=x;}
    let w=1;if(b[0]>=0&&soft>0){const k=Math.min(1,(b[1]-a[1])/soft);w=.5+.5*k*(2-k);}if(b[0]<0)b[0]=a[0];W[i*3]=a[0];W[i*3+1]=b[0];W[i*3+2]=Math.round(w*255);}
  return W;}
const lib=fs.readFileSync(path.join(here,"lib.glsl"),"utf8");let bad=0;
for(const n of names){if(bad)break;const e=all[n],src=[].concat(e.src||n+".glsl").map(f=>fs.readFileSync(path.join(e.dir,"sdf",f),"utf8")).join("\n"),bones=e.bones||{all:["",0,0,0]};
  if(Object.keys(bones).length>24)throw Error("more than 24 bones");
  const mk=()=>({n:0,V:[],K:[],C:[],I:[],W:[]}),L=[mk(),mk(),mk()],rep=[];let edges=null,hit=0;
  for(const [pn,o] of Object.entries(e.parts)){
    const q={cell:.05,tris:3000,scale:1,at:[0,0,0],u:{},share:[],away:[4,10],soft:0,...e.all,...o};q.far=q.share.map(s=>Math.max(8,Math.round(q.tris*s)));if(q.share.length)edges=q.away.map(a=>+(a*.0059).toFixed(4));
    const key=crypto.createHash("md5").update(JSON.stringify([lib,src,mesher,q])).digest("hex"),cf=path.join(cache,key+".json");let r;const t=Date.now();
    if(fs.existsSync(cf)){r=JSON.parse(fs.readFileSync(cf,"utf8"));hit++;}
    else{r=await (await page()).evaluate(a=>window.bake(a),{lib,src,...q}).catch(x=>({error:x.message}));
      if(r.error){console.log("FAIL",n,pn,r.error.split("    at ")[0].slice(0,900));bad=1;break;}fs.writeFileSync(cf,JSON.stringify(r));rep.push(`${pn} ${r.t}/${r.from} ${Date.now()-t}ms`);}
    const put=(g,y)=>{const x=raw(y),w=weigh(x,q.bones||[Object.keys(bones)[0]],bones,q.scale,q.soft);for(const i of x.I)g.I.push(i+g.n);for(const v of x.V)g.V.push(v);for(const v of x.K)g.K.push(v);for(const v of x.C)g.C.push(v);for(const v of w)g.W.push(v);g.n+=x.n;};
    put(L[0],r);if(q.share.length){put(L[1],r.far[0]);put(L[2],r.far[1]||r.far[0]);}}
  if(bad)break;
  const S=(e.all&&e.all.scale)||1,bn=Object.keys(bones),lv=L.slice(0,edges?3:1).map((g,i)=>{const [N,d]=pack(g);return {n:N,t:g.I.length/3,...(i?{e:edges[i-1]}:{}),d};});
  const out={levels:lv,bones:bn.map(k=>[k,bn.indexOf(bones[k][0]),...bones[k].slice(1,4).map(x=>+(x*S).toFixed(4))])};
  fs.mkdirSync(path.join(e.dir,"mesh"),{recursive:true});const s=JSON.stringify(out);fs.writeFileSync(path.join(e.dir,"mesh",n+".json"),s);
  console.log(n,(s.length/1024).toFixed(0)+"K",lv.map(l=>l.t).join(" / "),"triangles",lv[0].n,"corners |",hit,"cached |",rep.join(" | "));}
if(b)await b.close();process.exit(bad);
