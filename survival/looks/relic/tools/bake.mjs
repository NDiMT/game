// node tools/bake.mjs [name ...]   sdf/<name>.glsl -> mesh/<name>.bin. Lines "//@ fn=.. box=.. cell=.. tris=.. ao=.. " name the parts.
// bin: u32 corners, u32 triangles, f32 xyz, i8 normal+pad, u8 (material id, occlusion, edge, paint), u32 index
import fs from "node:fs";import os from "node:os";import path from "node:path";import crypto from "node:crypto";import {createRequire} from "node:module";import {fileURLToPath} from "node:url";
const here=path.dirname(fileURLToPath(import.meta.url)),root=path.join(here,"..");const {chromium}=createRequire("/home/user/game/x.js")("playwright");
const cache=path.join(os.tmpdir(),"claude-0/s/055610348836/scratchpad/survival/relicbake");fs.mkdirSync(cache,{recursive:true});
const want=process.argv.slice(2),names=fs.readdirSync(path.join(root,"sdf")).filter(f=>f.endsWith(".glsl")).map(f=>f.slice(0,-5)).filter(n=>!want.length||want.includes(n));
const lib=fs.readFileSync(path.join(here,"lib.glsl"),"utf8"),mesher=fs.readFileSync(path.join(here,"mesher.js"),"utf8");let b,p;
async function page(){if(p)return p;b=await chromium.launch({args:["--use-angle=swiftshader","--enable-unsafe-swiftshader"]});p=await b.newPage();p.on("console",m=>/GL Driver/.test(m.text())||console.log(m.text().slice(0,900)));await p.setContent("<canvas></canvas>");await p.addScriptTag({content:mesher});return p;}
const buf=x=>Buffer.from(x,"base64");let bad=0;
for(const n of names){const src=fs.readFileSync(path.join(root,"sdf",n+".glsl"),"utf8");const parts=[...src.matchAll(/^\/\/@ (.*)$/gm)].map(m=>{const o={};for(const w of m[1].trim().split(/\s+/)){const [k,v]=w.split("=");o[k]=/^[-\d.,]+$/.test(v)?(v.includes(",")?v.split(",").map(Number):+v):v;}return o;});
  const t0=Date.now();const mk=()=>({V:[],K:[],C:[],I:[],base:0});const full=mk(),low=mk();
  for(const o of parts){o.low??=.22;const q={cell:.02,tris:1000,scale:1,at:[0,0,0],u:{},far:[],aoh:.07,crease:.8,dust:40,keep:.6,...o};q.far=q.low?[Math.max(24,Math.round(q.tris*q.low))]:[];const key=crypto.createHash("md5").update(JSON.stringify([lib,src.replace(/^\/\/@.*$/gm,""),mesher,q])).digest("hex"),cf=path.join(cache,key);let r;
    if(fs.existsSync(cf))r=JSON.parse(fs.readFileSync(cf,"utf8"));else{r=await (await page()).evaluate(a=>window.bake(a),{lib,src,...q}).catch(x=>({error:x.message}));if(r.error){console.log("FAIL",n,o.fn,r.error.slice(0,1200));bad=1;break;}fs.writeFileSync(cf,JSON.stringify(r));}
    const add=(G,r)=>{G.V.push(buf(r.v));const k=buf(r.k),kf=new Float32Array(k.buffer.slice(k.byteOffset,k.byteOffset+k.length)),kb=Buffer.alloc(r.n*4);for(let i=0;i<r.n;i++)for(let j=0;j<3;j++)kb.writeInt8(Math.round(Math.max(-1,Math.min(1,kf[i*3+j]))*127),i*4+j);G.K.push(kb);
      const c=buf(r.c);for(let i=0;i<r.n;i++)c[i*4]=Math.round(c[i*4]/4);G.C.push(c);const ib=buf(r.i),ix=Buffer.alloc(ib.length);for(let i=0;i<ib.length;i+=4)ix.writeUInt32LE(ib.readInt32LE(i)+G.base,i);G.I.push(ix);G.base+=r.n;};
    add(full,r);add(low,r.far&&r.far[0]||r);o.t=r.t;}
  if(bad)break;let say="";for(const [G,e] of [[full,""],[low,".c"]]){const h=Buffer.alloc(8);h.writeUInt32LE(G.base,0);const ix=Buffer.concat(G.I);h.writeUInt32LE(ix.length/12,4);fs.writeFileSync(path.join(root,"mesh",n+e+".bin"),Buffer.concat([h,...G.V,...G.K,...G.C,ix]));say+=" "+ix.length/12;}
  console.log(n,"tris"+say,parts.map(o=>o.fn+":"+o.t).join(" "),Date.now()-t0,"ms");}
if(b)await b.close();process.exit(bad);
