#!/usr/bin/env node
// node tools/size.mjs [n=12]    what the page's game data weighs, folder by folder and the heaviest files, packed by themselves (gzip). Budget: 3 MB for all.
import zlib from "node:zlib";import {pack} from "./pack.mjs";import {fold} from "./mesh.mjs";
const n=+((process.argv.find(a=>a.startsWith("n="))||"n=12").slice(2)),l=pack().map(f=>({p:f.path,z:zlib.deflateSync(f.path.endsWith(".bin")&&fold(f.data)||f.data,{level:9}).length,s:f.data.length})),d={},K=x=>(x/1024).toFixed(0).padStart(6)+"K";
for(const f of l){const k=f.p.includes("/")?f.p.split("/")[0]:".";(d[k]||=[0,0,0]);d[k][0]+=f.z;d[k][1]+=f.s;d[k][2]++;}
for(const [k,v] of Object.entries(d).sort((a,b)=>b[1][0]-a[1][0]))console.log(K(v[0]),"packed",K(v[1]),"plain",String(v[2]).padStart(4),"files ",k);
console.log(K(l.reduce((a,f)=>a+f.z,0)),"together\n");l.sort((a,b)=>b.z-a.z).slice(0,n).forEach(f=>console.log(K(f.z),f.p));
