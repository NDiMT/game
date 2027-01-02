#!/usr/bin/env node
// Meshes folded small for the web page (about a third of what gzip alone makes of them): import {fold} from "./mesh.mjs"; fold(bytes of a .bin) -> Buffer for web/mesh.js, or null when it is no mesh of core/mesh.gd's layout (then it goes as it is: pictures, sounds).
// Thrown away: places to 1/8192 of the mesh's largest side (or a millimetre), normals to 8 + 8 bits (about half a degree). Corners are put in the order in which the triangles meet them. node tools/mesh.mjs  prints what it does to all of ours.
import {createRequire} from "node:module";import {fileURLToPath} from "node:url";import zlib from "node:zlib";
export const unfold=createRequire(import.meta.url)("../web/mesh.js");
export function fold(raw){
  if(raw.length<12)return null;const b=Buffer.from(raw),n=b.readUInt32LE(0),m=b.readUInt32LE(4);if(n<1||n>1e6||m>1e7||12+n*60+m*4!==b.length)return null;
  const F=(o,c)=>{const r=new Float32Array(n*c);for(let i=0;i<n*c;i++)r[i]=b.readFloatLE(o+i*4);return r;},V=F(12,3),N=F(12+n*12,3),U=F(12+n*24,2),K=F(12+n*32,2),C=F(12+n*40,4),B=b.subarray(12+n*56,12+n*60),I=[];for(let i=0;i<m;i++)I.push(b.readUInt32LE(12+n*60+i*4));
  const no=new Int32Array(n).fill(-1),ord=[];for(const i of I){if(i>=n)return null;if(no[i]<0){no[i]=ord.length;ord.push(i);}}const N2=ord.length,out=[];
  const lo=[0,1,2].map(c=>ord.reduce((a,i)=>Math.min(a,V[i*3+c]),1e9)),hi=[0,1,2].map(c=>ord.reduce((a,i)=>Math.max(a,V[i*3+c]),-1e9)),wide=Math.max(1e-6,...hi.map((v,c)=>v-lo[c])),step=Math.max(1/1024,wide/8192);
  const h=Buffer.alloc(29);h[0]=77;h.writeUInt32LE(N2,1);h.writeUInt32LE(m,5);h.writeUInt32LE(b.readUInt32LE(8),9);lo.forEach((v,c)=>h.writeFloatLE(N2?v:0,13+c*4));h.writeFloatLE(step,25);out.push(h);
  const one=f=>{const r=Buffer.alloc(N2);let v=0;ord.forEach((i,j)=>{const x=Math.max(0,Math.min(255,Math.round(f(i))));r[j]=x-v&255;v=x;});out.push(r);},two=f=>{const r=Buffer.alloc(N2*2);let v=0;ord.forEach((i,j)=>{const x=Math.max(0,Math.min(65535,Math.round(f(i))));let d=x-v;if(d>32767)d-=65536;if(d<-32768)d+=65536;const z=d>=0?d*2:-d*2-1;r[j]=z&255;r[N2+j]=z>>8;v=x;});out.push(r);};
  for(let c=0;c<3;c++)two(i=>(V[i*3+c]-lo[c])/step);
  const oct=i=>{let x=N[i*3],y=N[i*3+1],z=N[i*3+2];if(!(Math.abs(x)+Math.abs(y)+Math.abs(z)>.01))y=1;const l=Math.abs(x)+Math.abs(y)+Math.abs(z)||1;x/=l;y/=l;if(z<0){const t=x;x=(1-Math.abs(y))*(x>=0?1:-1);y=(1-Math.abs(t))*(y>=0?1:-1);}return [(x+1)*127.5,(y+1)*127.5];};one(i=>oct(i)[0]);one(i=>oct(i)[1]);
  for(let c=0;c<2;c++)two(i=>U[i*2+c]*256+32768);one(i=>K[i*2]);one(i=>K[i*2+1]*64);for(let c=0;c<4;c++)one(i=>C[i*4+c]*255);for(let c=0;c<4;c++)one(i=>B[i*4+c]);
  let top=0;const x=[];for(const i of I){let g=top-no[i];if(g===0)top++;do{x.push(g&127|(g>127?128:0));g>>=7;}while(g);}out.push(Buffer.from(x));
  return Buffer.concat(out);}
export function off(raw,small){                                            // how far the worst corner has moved; they are in another order, so index by index
  const b=Buffer.from(unfold(small)),r=Buffer.from(raw),n=r.readUInt32LE(0),m=r.readUInt32LE(4),n2=b.readUInt32LE(0),o={};
  for(const [name,at,c] of [["place",0,3],["normal",12,3],["uv",24,2],["kind",32,2],["colour",40,4]]){let w=0;for(let t=0;t<m;t++){const i=r.readUInt32LE(12+n*60+t*4),j=b.readUInt32LE(12+n2*60+t*4);for(let z=0;z<c;z++)w=Math.max(w,Math.abs(r.readFloatLE(12+n*at+(i*c+z)*4)-b.readFloatLE(12+n2*at+(j*c+z)*4)));}o[name]=w;}
  o.bones=0;for(let t=0;t<m;t++){const i=r.readUInt32LE(12+n*60+t*4),j=b.readUInt32LE(12+n2*60+t*4);if(r.readUInt32LE(12+n*56+i*4)!==b.readUInt32LE(12+n2*56+j*4))o.bones=1;}return o;}
if(process.argv[1]===fileURLToPath(import.meta.url))import("./pack.mjs").then(({pack})=>{let w=0,s=0,n=0;const bad=[],top={};for(const f of pack().filter(f=>f.path.endsWith(".bin"))){const z=x=>zlib.deflateSync(x,{level:9}).length,q=fold(f.data);if(!q){bad.push(f.path);continue;}n++;w+=z(f.data);s+=z(q);const o=off(f.data,q);for(const k in o)top[k]=Math.max(top[k]||0,o[k]);if(o.place>.01||o.uv>.01||o.bones)console.log("  out of range:",f.path,o);}
  console.log(`${n} meshes: ${(w/1024).toFixed(0)}K -> ${(s/1024).toFixed(0)}K; moved at most`,top,"no mesh:",bad.join(" ")||"none");});      // not awaited: pack.mjs imports this file
