// node face/bake/icons.mjs <folder for the raw pictures> [part/of] [only=a,b] [size=128]     looks at every sculpture of items.mjs: <folder>/<name>.rgba (float32, linear, premultiplied). Then: python3 face/bake/atlas.py
import fs from "node:fs";import {I,T,FAT} from "./items.mjs";import {shot} from "./look.mjs";
const a=process.argv.slice(2),dir=a[0],o=Object.fromEntries(a.filter(x=>x.includes("=")).map(x=>x.split("="))),[p,n]=(a.find(x=>/^\d+\/\d+$/.test(x))||"0/1").split("/").map(Number),size=+(o.size||128);fs.mkdirSync(dir,{recursive:true});
const LATER=["garter","tray","steward_jacket","oven_gloves"],l=[...Object.entries(I).filter(([k])=>!LATER.includes(k)),...Object.entries(T).map(([k,f])=>["b_"+k,f])].filter(([k],i)=>o.only?o.only.split(",").includes(k):i%n===p);
for(const[k,f]of l){const t=Date.now(),q=f();fs.writeFileSync(`${dir}/${k}.rgba`,Buffer.from(shot(q.icon?q.icon():q.b,{turn:q.turn,size,grow:q.grow,fat:FAT[k]||0}).buffer));if(o.say)console.log(k,Date.now()-t);}
