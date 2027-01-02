// node dark/things/bake/bake.mjs [name ...]   dark/{things,magic}/sdf/<name>.json -> dark/{things,magic}/mesh/<name>.json; dark/arms/bake/bake.mjs with its mesher and library, read by dark/arms/mesh.gd
// <name>.json: {src: [glsl files beside it], all: {for every part}, bones: {name: [parent or "", joint x y z, end x y z]}, parts: {part: {fn, box, cell, tris, bones: [..], soft, ao, aoh, edge, crease, keep, share, away, thin}}}  (thin: corners of the far mesh closer than this many metres become one, for things the mesher cannot make coarse)
// fn is vec3 fn(vec3 p) = distance, material (dark/surface.gdshaderinc numbers), paint 0..1 (grime and rust put there on purpose).
// One buffer, gzipped: x y z as int16/8192 (differences, plane by plane), normal as int8/127, then a byte each: material*16, occlusion, edge, paint, two bones (4 bits each), weight of the first; triangles as in tools/bake.
import fs from "node:fs";import path from "node:path";import zlib from "node:zlib";import {createRequire} from "node:module";import {fileURLToPath} from "node:url";
const here=path.dirname(fileURLToPath(import.meta.url)),dark=path.join(here,"..",".."),want=process.argv.slice(2);
const {chromium}=createRequire(path.join(dark,"..","..","x.js"))("playwright");
const all={};for(const d of ["things","magic"]){const s=path.join(dark,d,"sdf");if(fs.existsSync(s))for(const f of fs.readdirSync(s))if(f.endsWith(".json"))all[f.slice(0,-5)]={dir:path.join(dark,d),...JSON.parse(fs.readFileSync(path.join(s,f),"utf8"))};}
const names=Object.keys(all).filter(n=>!want.length||want.includes(n));
const b=await chromium.launch({args:["--use-angle=swiftshader","--enable-unsafe-swiftshader"]});const p=await b.newPage();
p.on("console",m=>/GL Driver/.test(m.text())||console.log("  "+m.text().slice(0,1500)));p.on("pageerror",e=>console.log("PAGE",e.message));
await p.setContent("<canvas></canvas>");await p.addScriptTag({content:fs.readFileSync(path.join(dark,"arms/bake/mesher.js"),"utf8")});
const buf=x=>Buffer.from(x,"base64"),fl=x=>{const b=buf(x);return new Float32Array(b.buffer.slice(b.byteOffset,b.byteOffset+b.length));};
const raw=r=>{const ib=buf(r.i);return {n:r.n,V:fl(r.v),K:fl(r.k),C:buf(r.c),I:new Int32Array(ib.buffer.slice(ib.byteOffset,ib.byteOffset+ib.length))};};
const Q=8192;
function pack({n,V,K,C,I,W}){const m=I.length,re=new Int32Array(n).fill(-1),ord=[],J=Array.from(I,i=>{if(re[i]<0){re[i]=ord.length;ord.push(i);}return re[i];});
  if(ord.length>65000)throw Error("too many corners "+ord.length);
  const N=ord.length,o=Buffer.alloc(N*15+m*2);let p=0;
  for(let j=0;j<3;j++){let l=0;for(const i of ord){const q=Math.round(V[i*3+j]*Q);o.writeInt16LE(((q-l+32768)&65535)-32768,p);l=q;p+=2;}}
  for(let j=0;j<3;j++)for(const i of ord){const L=Math.hypot(K[i*3],K[i*3+1],K[i*3+2])||1;o.writeInt8(Math.round(K[i*3+j]/L*127),p++);}
  for(let j=0;j<4;j++)for(const i of ord)o[p++]=C[i*4+j];
  for(let j=0;j<2;j++)for(const i of ord)o[p++]=W[i*2+j];
  let top=0;for(const i of J){o.writeUInt16LE(top-i,p);if(i===top)top++;p+=2;}
  return [N,zlib.gzipSync(o,{level:9}).toString("base64")];}
const segd=(p,a,b)=>{const e=[0,1,2].map(i=>b[i]-a[i]),q=[0,1,2].map(i=>p[i]-a[i]),l=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],h=l?Math.min(1,Math.max(0,(q[0]*e[0]+q[1]*e[1]+q[2]*e[2])/l)):0;return Math.hypot(...q.map((x,i)=>x-e[i]*h));};
function weigh(r,use,bones,scale,soft){const names=Object.keys(bones),W=Buffer.alloc(r.n*2);
  for(let i=0;i<r.n;i++){const p=[0,1,2].map(j=>r.V[i*3+j]/scale);let a=[-1,1e9],b=[-1,1e9];
    for(const u of use){const B=bones[u];if(!B)throw Error("no bone "+u);const s=B.slice(1,4),e=B.length>6?B.slice(4,7):s,d=segd(p,s,e)*(B[7]||1),x=[names.indexOf(u),d];if(d<a[1]){b=a;a=x;}else if(d<b[1])b=x;}
    let w=1;if(b[0]>=0&&soft>0){const k=Math.min(1,(b[1]-a[1])/soft);w=.5+.5*k*(2-k);}if(b[0]<0)b[0]=a[0];W[i*2]=a[0]*16+b[0];W[i*2+1]=Math.round(w*255);}
  return W;}
function thin(g,c){const of=new Map(),at=new Map(),to=[],o={n:0,V:[],K:[],C:[],W:[],I:[]},m=[];
  for(let i=0;i<g.n;i++){const L=Math.hypot(g.K[i*3],g.K[i*3+1],g.K[i*3+2])||1,s=[0,1,2].map(j=>Math.round(g.V[i*3+j]/c)).join(),k=s+"|"+[0,1,2].map(j=>Math.round(g.K[i*3+j]/L*.9)).join();
    if(!of.has(k)){of.set(k,o.n++);o.K.push(0,0,0);for(let j=0;j<4;j++)o.C.push(g.C[i*4+j]);o.W.push(g.W[i*2],g.W[i*2+1]);m.push(s);}const q=of.get(k);to.push(q);if(!at.has(s))at.set(s,[0,0,0,0]);const a=at.get(s);for(let j=0;j<3;j++){a[j]+=g.V[i*3+j];o.K[q*3+j]+=g.K[i*3+j]/L;}a[3]++;}
  for(const s of m){const a=at.get(s);o.V.push(a[0]/a[3],a[1]/a[3],a[2]/a[3]);}
  const have=new Set();for(let i=0;i<g.I.length;i+=3){const t=[to[g.I[i]],to[g.I[i+1]],to[g.I[i+2]]],s=t.map(x=>m[x]);if(s[0]===s[1]||s[1]===s[2]||s[0]===s[2])continue;const k=[...s].sort().join("|")+t.join();if(!have.has(k)){have.add(k);o.I.push(...t);}}
  return o;}
const lib=fs.readFileSync(path.join(dark,"arms/bake/lib.glsl"),"utf8");let bad=0;
for(const n of names){if(bad)break;const e=all[n],src=[].concat(e.src||n+".glsl").map(f=>fs.readFileSync(path.join(e.dir,"sdf",f),"utf8")).join("\n"),bones=e.bones||{all:["",0,0,0]};
  const mk=()=>({n:0,V:[],K:[],C:[],I:[],W:[]}),A=mk();let B=mk();const rep=[];let edge=0;
  for(const [pn,o] of Object.entries(e.parts)){
    const q={cell:.05,tris:3000,scale:1,at:[0,0,0],u:{},share:.25,away:3,soft:0,...e.all,...o};q.far=q.share?Math.max(24,Math.round(q.tris*q.share)):0;if(q.share)edge=+(q.away*.0059).toFixed(4);
    const t=Date.now(),r=await p.evaluate(a=>window.bake(a),{lib,src,...q}).catch(x=>({error:x.message}));
    if(r.error){console.log("FAIL",n,pn,r.error.split("    at ")[0].slice(0,900));bad=1;break;}
    const put=(g,y)=>{const x=raw(y),w=weigh(x,q.bones||[Object.keys(bones)[0]],bones,q.scale,q.soft);for(const i of x.I)g.I.push(i+g.n);for(const v of x.V)g.V.push(v);for(const v of x.K)g.K.push(v);for(const v of x.C)g.C.push(v);for(const v of w)g.W.push(v);g.n+=x.n;};
    put(A,r);if(q.share)put(B,r.far||r);rep.push(`${pn} ${r.t}t of ${r.from} ${Date.now()-t}ms`);}
  if(bad)break;if(e.all&&e.all.thin)B=thin(B,e.all.thin);
  const S=(e.all&&e.all.scale)||1,bn=Object.keys(bones),[an,ad]=pack(A),out={parts:{all:{n:an,t:A.I.length/3,d:ad}}};if(edge){const [fn,fd]=pack(B);out.parts.all.f={n:fn,t:B.I.length/3,e:edge,d:fd};}
  out.bones=bn.map(k=>[k,bn.indexOf(bones[k][0]),...bones[k].slice(1,4).map(x=>+(x*S).toFixed(4))]);
  fs.mkdirSync(path.join(e.dir,"mesh"),{recursive:true});const s=JSON.stringify(out);fs.writeFileSync(path.join(e.dir,"mesh",n+".json"),s);
  console.log(n,(s.length/1024).toFixed(0)+"K",A.I.length/3,"("+B.I.length/3+") triangles",an,"corners |",rep.join(" | "));}
await b.close();process.exit(bad);
