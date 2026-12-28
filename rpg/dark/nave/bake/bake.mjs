// node tools/bake/bake.mjs [name ...]   signed-distance GLSL (art/sdf) -> meshes (art/mesh/<name>.json)
// art/sdf/*.json list what to bake; format in ARCHITECTURE.md. Needs playwright with chromium.
import fs from "node:fs";import path from "node:path";import zlib from "node:zlib";import {createRequire} from "node:module";import {fileURLToPath} from "node:url";
const here=path.dirname(fileURLToPath(import.meta.url)),root=path.join(here,"..","..",".."),R=f=>fs.readFileSync(path.join(root,f),"utf8");
const {chromium}=createRequire(path.join(root,"..","x.js"))("playwright");
const all=Object.assign({},...fs.readdirSync(path.join(root,"dark/nave/sdf")).filter(f=>f.endsWith(".json")).map(f=>JSON.parse(R("dark/nave/sdf/"+f)))),want=process.argv.slice(2);
// "grades": n makes name_0 .. name_n-1 of one entry, with uSeed = the grade
for(const [k,e] of Object.entries(all))if(e.grades){delete all[k];for(let i=0;i<e.grades;i++)all[k+"_"+i]={...e,file:k,all:{...e.all,u:{...(e.all&&e.all.u),uSeed:i}}};}
const names=Object.keys(all).filter(n=>!want.length||want.includes(n)||want.includes(all[n].file));
for(const w of want)if(!names.some(n=>n===w||all[n].file===w))throw Error("not in art/sdf/*.json: "+w);
const b=await chromium.launch({args:["--use-angle=swiftshader","--enable-unsafe-swiftshader"]});const p=await b.newPage();
p.on("console",m=>/GL Driver/.test(m.text())||console.log("  "+m.text().slice(0,1500)));p.on("pageerror",e=>console.log("PAGE",e.message));
await p.setContent("<canvas></canvas>");await p.addScriptTag({content:fs.readFileSync(path.join(here,"mesher.js"),"utf8")});
// One buffer, gzipped: x y z as int16/1024 (differences, plane by plane), normal as int8/127, material*16 and occlusion as bytes,
// "far" (how many of the triangles, .28) and "away" (metres, 8): a second, coarser mesh in part.f, which the engine takes from there on by itself (a level of detail; edge length part.f.e).
// triangles as uint16: distance back from the highest corner seen so far. core/files.gd reads it.
// A model with bones (see "bones" in ARCHITECTURE.md) is one mesh of all its parts with two more bytes for each corner: the two bones it hangs on (4 bits each), and how much on the first.
const buf=x=>Buffer.from(x,"base64"),fl=x=>{const b=buf(x);return new Float32Array(b.buffer.slice(b.byteOffset,b.byteOffset+b.length));};
const raw=r=>{const ib=buf(r.i);return {n:r.n,V:fl(r.v),K:fl(r.k),C:buf(r.c),I:new Int32Array(ib.buffer.slice(ib.byteOffset,ib.byteOffset+ib.length))};};
function pack({n,V,K,C,I,W}){const m=I.length;
  const re=new Int32Array(n).fill(-1),ord=[];const J=Array.from(I,i=>{if(re[i]<0){re[i]=ord.length;ord.push(i);}return re[i];});
  const o=Buffer.alloc(n*(W?13:11)+m*2);let p=0;
  for(let j=0;j<3;j++){let l=0;for(const i of ord){const q=Math.round(V[i*3+j]*1024);o.writeInt16LE(((q-l+32768)&65535)-32768,p);l=q;p+=2;}}
  for(let j=0;j<3;j++)for(const i of ord){const L=Math.hypot(K[i*3],K[i*3+1],K[i*3+2])||1;o.writeInt8(Math.round(K[i*3+j]/L*127),p++);}
  for(let j=0;j<2;j++)for(const i of ord)o[p++]=C[i*4+j];
  if(W)for(let j=0;j<2;j++)for(const i of ord)o[p++]=W[i*2+j];
  let top=0;for(const i of J){o.writeUInt16LE(top-i,p);if(i===top)top++;p+=2;}
  return zlib.gzipSync(o,{level:9}).toString("base64");}
const segd=(p,a,b)=>{const e=[0,1,2].map(i=>b[i]-a[i]),q=[0,1,2].map(i=>p[i]-a[i]),l=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],h=l?Math.min(1,Math.max(0,(q[0]*e[0]+q[1]*e[1]+q[2]*e[2])/l)):0;return Math.hypot(...q.map((x,i)=>x-e[i]*h));};
// bones: {name: [parent or "", joint x y z, end x y z]} in the units of the SDF. A corner hangs on the nearest of the bones its part names; near the border of two (soft) it follows both.
function weigh(r,use,bones,scale,soft){const names=Object.keys(bones),W=Buffer.alloc(r.n*2);
  for(let i=0;i<r.n;i++){const p=[0,1,2].map(j=>r.V[i*3+j]/scale);let a=[-1,1e9],b=[-1,1e9];
    for(const u of use){const B=bones[u],s=B.slice(1,4),e=B.length>6?B.slice(4,7):s,d=segd(p,s,e)*(B[7]||1),x=[names.indexOf(u),d];if(d<a[1]){b=a;a=x;}else if(d<b[1])b=x;}
    let w=1;if(b[0]>=0&&soft>0){const k=Math.min(1,(b[1]-a[1])/soft);w=.5+.5*k*(2-k);}if(b[0]<0)b[0]=a[0];
    W[i*2]=a[0]*16+b[0];W[i*2+1]=Math.round(w*255);}
  return W;}
const lib=fs.readFileSync(path.join(here,"lib.glsl"),"utf8");let bad=0;
for(const n of names){if(bad)break;
  const e=all[n],src=[].concat(e.src||n+".glsl").map(f=>R("dark/nave/sdf/"+f)).join("\n"),out={parts:{}},new_=()=>({n:0,V:[],K:[],C:[],I:[],W:[]}),rig=e.bones&&new_(),rig2=e.bones&&new_();let size=0,rep=[];
  if(rig)for(const k in e.bones)if(e.bones[k][0]&&!(e.bones[k][0] in e.bones))throw Error(n+": no bone "+e.bones[k][0]);
  for(const [pn,o] of Object.entries(e.parts)){
    const q={fn:"creature",cell:.05,tris:3000,scale:1,at:[0,0,0],u:{},share:.28,away:8,...e.all,...o};q.far=q.share?Math.max(q.tris>200?48:0,Math.round(q.tris*q.share)):0;const edge=+(q.away*.0059).toFixed(4);q.u={...(e.all&&e.all.u),...o.u};
    const t=Date.now(),r=await p.evaluate(a=>window.bake(a),{lib,src,...q}).catch(x=>({error:x.message}));
    if(r.error){console.log("FAIL",n,pn,r.error.split("    at ")[0].slice(0,500));bad=1;break;}
    if(rig){const put=(rg,y)=>{const x=raw(y),w=weigh(x,q.bones||[Object.keys(e.bones)[0]],e.bones,q.scale,q.soft??.12);for(const i of x.I)rg.I.push(i+rg.n);
      for(const v of x.V)rg.V.push(v);for(const v of x.K)rg.K.push(v);for(const v of x.C)rg.C.push(v);for(const v of w)rg.W.push(v);rg.n+=x.n;};
      put(rig,r);if(q.share){put(rig2,r.far||r);rig2.e=edge;}rep.push(`${pn} ${r.t}t of ${r.from} ${Date.now()-t}ms`);continue;}
    const part={n:r.n,t:r.t,d:pack(raw(r))};if(r.far)part.f={n:r.far.n,t:r.far.t,e:edge,d:pack(raw(r.far))};if(q.at.some(x=>x))part.at=q.at;
    out.parts[pn]=part;const s=JSON.stringify(part).length;size+=s;rep.push(`${pn} ${r.t}t (${r.far?r.far.t:"-"}) ${(s/1024).toFixed(0)}K ${Date.now()-t}ms`);
  }
  if(rig&&!bad){const S=(e.all&&e.all.scale)||1,names=Object.keys(e.bones);out.parts.all={n:rig.n,t:rig.I.length/3,w:1,d:pack(rig)};if(rig2.e)out.parts.all.f={n:rig2.n,t:rig2.I.length/3,e:rig2.e,d:pack(rig2)};size=JSON.stringify(out).length;
    out.bones=names.map(k=>[k,names.indexOf(e.bones[k][0]),...e.bones[k].slice(1,4).map(x=>+(x*S).toFixed(4))]);rep.unshift(`${rig.I.length/3} (${rig2.I.length/3}) triangles ${rig.n} corners ${names.length} bones`);}
  if(!bad){fs.mkdirSync(path.join(root,"dark/nave/mesh"),{recursive:true});fs.writeFileSync(path.join(root,"dark/nave/mesh",n+".json"),JSON.stringify(out));}
  console.log(n,(size/1024).toFixed(0)+"K |",rep.join(" | "));
}
await b.close();process.exit(bad);
