// node dark/king/bake/bake.mjs <name> [part ...]   signed distances (dark/king/sdf/<name>.glsl + .json) -> dark/king/mesh/<name>.json
// dark/beasts/bake/bake.mjs for the King: up to 64 bones, and a part may say itself how its corners hang on them: "mix": "javascript of x,y,z -> [bone, bone, weight of the first]" (helpers sst, "drop": the same -> true: this triangle is left out). With parts named only these are baked anew, the others come from the cache (CACHE=folder).
// Layout, gzipped, read by dark/beasts/mesh.gd: x y z int16/1024 (differences, plane by plane), normal int8 x3, then byte planes: material*16, occlusion, blood, dirt, edge (128 = flat), bone a, bone b, weight of a;
// triangles uint16: distance back from the highest corner seen so far.
import fs from "node:fs";import os from "node:os";import path from "node:path";import zlib from "node:zlib";import {createRequire} from "node:module";import {fileURLToPath} from "node:url";
const here=path.dirname(fileURLToPath(import.meta.url)),root=path.join(here,"..","..",".."),out_=path.join(here,"..","mesh"),sdf=path.join(here,"..","sdf");
const {chromium}=createRequire(path.join(root,"..","x.js"))("playwright");
const cache=process.env.CACHE||path.join(os.tmpdir(),"king-cache");fs.mkdirSync(cache,{recursive:true});
const [name,...only]=process.argv.slice(2),e=JSON.parse(fs.readFileSync(path.join(sdf,name+".json"),"utf8")),quick=+(process.env.QUICK||1);
const src=fs.readFileSync(path.join(sdf,name+".glsl"),"utf8"),lib=fs.readFileSync(path.join(root,"tools/bake/lib.glsl"),"utf8")+fs.readFileSync(path.join(root,"dark/beasts/sdf/more.glsl"),"utf8");
const buf=x=>Buffer.from(x,"base64"),fl=x=>{const b=buf(x);return new Float32Array(b.buffer.slice(b.byteOffset,b.byteOffset+b.length));};
const raw=r=>{const ib=buf(r.i);return {n:r.n,V:fl(r.v),K:fl(r.k),C:buf(r.c),I:new Int32Array(ib.buffer.slice(ib.byteOffset,ib.byteOffset+ib.length))};};
function pack({n,V,K,C,I,W}){const m=I.length;if(n>65535)throw Error("too many corners");
  const re=new Int32Array(n).fill(-1),ord=[];const J=Array.from(I,i=>{if(re[i]<0){re[i]=ord.length;ord.push(i);}return re[i];});
  const o=Buffer.alloc(n*17+m*2);let p=0;
  for(let j=0;j<3;j++){let l=0;for(const i of ord){const q=Math.round(V[i*3+j]*1024);o.writeInt16LE(((q-l+32768)&65535)-32768,p);l=q;p+=2;}}
  for(let j=0;j<3;j++)for(const i of ord){const L=Math.hypot(K[i*3],K[i*3+1],K[i*3+2])||1;o.writeInt8(Math.round(K[i*3+j]/L*127),p++);}
  for(let j=0;j<5;j++)for(const i of ord)o[p++]=C[i*5+j];
  for(let j=0;j<3;j++)for(const i of ord)o[p++]=W[i*3+j];
  let top=0;for(const i of J){o.writeUInt16LE(top-i,p);if(i===top)top++;p+=2;}
  return zlib.gzipSync(o,{level:9}).toString("base64");}
const segd=(p,a,b)=>{const e=[0,1,2].map(i=>b[i]-a[i]),q=[0,1,2].map(i=>p[i]-a[i]),l=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],h=l?Math.min(1,Math.max(0,(q[0]*e[0]+q[1]*e[1]+q[2]*e[2])/l)):0;return Math.hypot(...q.map((x,i)=>x-e[i]*h));};
const names=Object.keys(e.bones);for(const k of names)if(e.bones[k][0]&&!(e.bones[k][0] in e.bones))throw Error("no bone "+e.bones[k][0]);
const sst=(a,b,x)=>{x=Math.min(1,Math.max(0,(x-a)/(b-a)));return x*x*(3-2*x);};
function weigh(r,use,soft,mix){const W=Buffer.alloc(r.n*3);
  if(mix){const f=new Function("x","y","z","sst",mix);for(let i=0;i<r.n;i++){const [a,b,w]=f(r.V[i*3],r.V[i*3+1],r.V[i*3+2],sst),A=names.indexOf(a),B=names.indexOf(b||a);if(A<0||B<0)throw Error("no bone "+a+" "+b);W[i*3]=A;W[i*3+1]=B;W[i*3+2]=Math.round(Math.min(1,Math.max(0,w??1))*255);}return W;}
  for(let i=0;i<r.n;i++){const p=[0,1,2].map(j=>r.V[i*3+j]);let a=[-1,1e9],b=[-1,1e9];
    for(const u of use){const B=e.bones[u];if(!B)throw Error("no bone "+u);const s=B.slice(1,4),t=B.length>6?B.slice(4,7):s,d=segd(p,s,t)*(B[7]||1),x=[names.indexOf(u),d];if(d<a[1]){b=a;a=x;}else if(d<b[1])b=x;}
    let w=1;if(b[0]>=0&&soft>0){const k=Math.min(1,(b[1]-a[1])/soft);w=.5+.5*k*(2-k);}if(b[0]<0)b[0]=a[0];
    W[i*3]=a[0];W[i*3+1]=b[0];W[i*3+2]=Math.round(w*255);}
  return W;}
const jobs=Object.entries(e.parts).filter(([k])=>!only.length||only.includes(k)||!fs.existsSync(path.join(cache,name+"-"+k+".json"))),N=Math.min(+(process.env.JOBS||2),jobs.length);let bad=0;
const b=N&&await chromium.launch({args:["--use-angle=swiftshader","--enable-unsafe-swiftshader"]});
await Promise.all(Array.from({length:N},async()=>{const p=await b.newPage();
  p.on("console",m=>/GL Driver|GroupMarker/.test(m.text())||console.log("  "+m.text().slice(0,900)));p.on("pageerror",x=>console.log("PAGE",x.message));
  await p.setContent("<canvas></canvas>");await p.addScriptTag({content:fs.readFileSync(path.join(root,"dark/beasts/bake/mesher.js"),"utf8")});
  while(jobs.length&&!bad){const [k,o]=jobs.shift(),q={cell:.012,tris:1500,scale:1,at:[0,0,0],u:{},...e.all,...o};q.cell*=quick;q.far=Math.max(40,Math.round(q.tris*(q.share||.24)));
    const t=Date.now(),r=await p.evaluate(a=>{const r=window.bake(a);return r;},{lib,src,...q}).catch(x=>({error:x.message}));
    if(r.error){console.log("FAIL",name,k,r.error.split("    at ")[0].slice(0,900));bad=1;break;}
    fs.writeFileSync(path.join(cache,name+"-"+k+".json"),JSON.stringify(r));console.log(k,r.t+"t of "+r.from+" far "+(r.far?r.far.t:"-"),r.n+" corners",Date.now()-t+"ms");}}));
if(b)await b.close();
if(!bad){const new_=()=>({n:0,V:[],K:[],C:[],I:[],W:[]}),A=new_(),B=new_();
  for(const [k,o] of Object.entries(e.parts)){const r=JSON.parse(fs.readFileSync(path.join(cache,name+"-"+k+".json"),"utf8"));
    const put=(g,y)=>{const x=raw(y);if(o.drop){const f=new Function("x","y","z",o.drop),J=[];for(let i=0;i<x.I.length;i+=3){const c=[0,1,2].map(j=>(x.V[x.I[i]*3+j]+x.V[x.I[i+1]*3+j]+x.V[x.I[i+2]*3+j])/3);if(!f(...c))J.push(x.I[i],x.I[i+1],x.I[i+2]);}const re=new Map(),V=[],K=[],C=[];for(const i of J)if(!re.has(i)){re.set(i,re.size);V.push(...x.V.slice(i*3,i*3+3));K.push(...x.K.slice(i*3,i*3+3));C.push(...x.C.slice(i*5,i*5+5));}x.I=J.map(i=>re.get(i));x.V=V;x.K=K;x.C=C;x.n=re.size;}
      const w=weigh(x,o.bones||[names[0]],o.soft??.1,o.mix);for(const i of x.I)g.I.push(i+g.n);for(const v of x.V)g.V.push(v);for(const v of x.K)g.K.push(v);for(const v of x.C)g.C.push(v);for(const v of w)g.W.push(v);g.n+=x.n;};
    put(A,r);if(o.share!==0)put(B,r.far||r);}
  const s=JSON.stringify({bones:names.map(k=>[k,names.indexOf(e.bones[k][0]),...e.bones[k].slice(1,4),...(e.bones[k].length>6?e.bones[k].slice(4,7):e.bones[k].slice(1,4))]),near:{n:A.n,t:A.I.length/3,d:pack(A)},far:{n:B.n,t:B.I.length/3,d:pack(B)}});
  fs.mkdirSync(out_,{recursive:true});fs.writeFileSync(path.join(out_,name+".json"),s);console.log(name,(s.length/1024).toFixed(0)+"K",A.I.length/3+"t ("+B.I.length/3+" far)",A.n+" corners",names.length+" bones");}
process.exit(bad);
