// node tools/bake/bake.mjs [name ...]   signed-distance GLSL (art/sdf) -> meshes (art/mesh/<name>.json)
// art/sdf/bake.json lists what to bake; format in ARCHITECTURE.md. Needs playwright with chromium.
import fs from "node:fs";import path from "node:path";import zlib from "node:zlib";import {createRequire} from "node:module";import {fileURLToPath} from "node:url";
const here=path.dirname(fileURLToPath(import.meta.url)),root=path.join(here,"..",".."),R=f=>fs.readFileSync(path.join(root,f),"utf8");
const {chromium}=createRequire(path.join(root,"..","x.js"))("playwright");
const all=JSON.parse(R("art/sdf/bake.json")),want=process.argv.slice(2),names=Object.keys(all).filter(n=>!want.length||want.includes(n));
for(const w of want)if(!all[w])throw Error("not in bake.json: "+w);
const b=await chromium.launch({args:["--use-angle=swiftshader","--enable-unsafe-swiftshader"]});const p=await b.newPage();
p.on("console",m=>console.log("  "+m.text().slice(0,1500)));p.on("pageerror",e=>console.log("PAGE",e.message));
await p.setContent("<canvas></canvas>");await p.addScriptTag({content:fs.readFileSync(path.join(here,"mesher.js"),"utf8")});
const lib=fs.readFileSync(path.join(here,"lib.glsl"),"utf8");let bad=0;
for(const n of names){
  const e=all[n],src=[].concat(e.src||n+".glsl").map(f=>R("art/sdf/"+f)).join("\n"),out={parts:{}};let size=0,rep=[];
  for(const [pn,o] of Object.entries(e.parts)){
    const q={fn:"creature",cell:.05,tris:3000,scale:1,at:[0,0,0],u:{},...e.all,...o};q.u={...(e.all&&e.all.u),...o.u};
    const t=Date.now(),r=await p.evaluate(a=>window.bake(a),{lib,src,...q}).catch(x=>({error:x.message}));
    if(r.error){console.log("FAIL",n,pn,r.error.slice(0,1200));bad=1;continue;}
    const z=x=>zlib.gzipSync(Buffer.from(x,"base64"),{level:9}).toString("base64");
    const part={n:r.n,t:r.t,v:z(r.v),k:z(r.k),c:z(r.c),i:z(r.i)};for(const key of ["at"])if(q.at.some(x=>x))part.at=q.at;
    out.parts[pn]=part;const s=JSON.stringify(part).length;size+=s;rep.push(`${pn} ${r.t}t ${(s/1024).toFixed(0)}K ${Date.now()-t}ms`);
  }
  if(!bad){fs.mkdirSync(path.join(root,"art/mesh"),{recursive:true});fs.writeFileSync(path.join(root,"art/mesh",n+".json"),JSON.stringify(out));}
  console.log(n,(size/1024).toFixed(0)+"K |",rep.join(" | "));
}
await b.close();process.exit(bad);
