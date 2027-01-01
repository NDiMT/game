#!/usr/bin/env node
// Meshes folded small for the web page (about a third of what gzip alone makes of them): import {fold} from "./mesh.mjs"; fold(bytes of a .bin) -> Buffer for web/mesh.js, or null when it is no mesh of core/mesh.gd's layout (then it goes as it is).
// Thrown away: places to 1/8192 of the mesh's largest side (a quarter of a millimetre at the finest), normals to 8 + 8 bits (about half a degree), occlusion and polish to 8 bits, wind and bones to 1/256. Corners are put in the order in which the triangles meet them. node tools/mesh.mjs  prints what it does to all of ours.
import {createRequire} from "node:module";import {fileURLToPath} from "node:url";import path from "node:path";import zlib from "node:zlib";
export const unfold=createRequire(import.meta.url)("../web/mesh.js");
export function fold(raw){
  if(raw.length<12)return null;const b=Buffer.from(raw),k=b.readUInt32LE(0);if(k<1||k>4||b.length<4+8*k)return null;let size=4+8*k;const H=[];for(let l=0;l<k;l++){const n=b.readUInt32LE(4+8*l),m=b.readUInt32LE(8+8*l);H.push([n,m]);size+=n*44+m*4;}if(size!==b.length)return null;
  const heads=[],out=[];let at=4+8*k;
  for(const [n,m] of H){
    const F=(o,c)=>{const r=new Float32Array(n*c);for(let i=0;i<n*c;i++)r[i]=b.readFloatLE(o+i*4);return r;},V=F(at,3),N=F(at+n*12,3),U=F(at+n*24,2),W=F(at+n*32,2),C=b.subarray(at+n*40,at+n*44),I=[];for(let i=0;i<m;i++)I.push(b.readUInt32LE(at+n*44+i*4));at+=n*44+m*4;
    const no=new Int32Array(n).fill(-1),ord=[];for(const i of I){if(i>=n)return null;if(no[i]<0){no[i]=ord.length;ord.push(i);}}const N2=ord.length;
    const lo=[0,1,2].map(c=>ord.reduce((a,i)=>Math.min(a,V[i*3+c]),1e9)),hi=[0,1,2].map(c=>ord.reduce((a,i)=>Math.max(a,V[i*3+c]),-1e9)),wide=Math.max(1e-6,...hi.map((v,c)=>v-lo[c])),step=Math.max(1/4096,wide/8192);
    const h=Buffer.alloc(24);h.writeUInt32LE(N2,0);h.writeUInt32LE(m,4);lo.forEach((v,c)=>h.writeFloatLE(N2?v:0,8+c*4));h.writeFloatLE(step,20);heads.push(h);
    const one=f=>{const r=Buffer.alloc(N2);let v=0;ord.forEach((i,j)=>{const x=Math.max(0,Math.min(255,Math.round(f(i))));r[j]=x-v&255;v=x;});out.push(r);},two=f=>{const r=Buffer.alloc(N2*2);let v=0;ord.forEach((i,j)=>{const x=Math.max(0,Math.min(65535,Math.round(f(i))));let d=x-v;if(d>32767)d-=65536;if(d<-32768)d+=65536;const z=d>=0?d*2:-d*2-1;r[j]=z&255;r[N2+j]=z>>8;v=x;});out.push(r);};
    for(let c=0;c<3;c++)two(i=>(V[i*3+c]-lo[c])/step);
    const oct=i=>{let x=N[i*3],y=N[i*3+1],z=N[i*3+2];if(!(Math.abs(x)+Math.abs(y)+Math.abs(z)>.01))y=1;const l=Math.abs(x)+Math.abs(y)+Math.abs(z)||1;x/=l;y/=l;if(z<0){const t=x;x=(1-Math.abs(y))*(x>=0?1:-1);y=(1-Math.abs(t))*(y>=0?1:-1);}return [(x+1)*127.5,(y+1)*127.5];};one(i=>oct(i)[0]);one(i=>oct(i)[1]);
    one(i=>U[i*2]*255);one(i=>U[i*2+1]*255);const whole=v=>{let q=Math.round(v*256);if(Math.floor(q/256)>Math.floor(v+1e-6))q--;return q;};two(i=>whole(W[i*2])+32768);two(i=>whole(W[i*2+1]));for(let c=0;c<4;c++)one(i=>C[i*4+c]);
    let top=0;const x=[];for(const i of I){let g=top-no[i];if(g===0)top++;do{x.push(g&127|(g>127?128:0));g>>=7;}while(g);}out.push(Buffer.from(x));}
  return Buffer.concat([Buffer.from([k]),...heads,...out]);}
export function off(raw,small){                                            // how far the worst place, normal and bone number has moved; the corners are in another order, so triangle by triangle
  const b=Buffer.from(unfold(small)),r=Buffer.from(raw),o={place:0,normal:0,uv:0,bone:0};const k=r.readUInt32LE(0);let a=4+8*k,c=a;
  for(let l=0;l<k;l++){const n=r.readUInt32LE(4+8*l),m=r.readUInt32LE(8+8*l),n2=b.readUInt32LE(4+8*l);for(let t=0;t<m;t++){const i=r.readUInt32LE(a+n*44+t*4),j=b.readUInt32LE(c+n2*44+t*4),q=(B,at,N,i,w)=>w===0?[0,4,8].map(x=>B.readFloatLE(at+i*12+x)):w===1?[0,4,8].map(x=>B.readFloatLE(at+N*12+i*12+x)):[0,4].map(x=>B.readFloatLE(at+N*(w===2?24:32)+i*8+x)),d=w=>{const x=q(r,a,n,i,w),y=q(b,c,n2,j,w);return Math.max(...x.map((v,z)=>Math.abs(v-y[z])));};o.place=Math.max(o.place,d(0));if([0,4,8].some(x=>Math.abs(r.readFloatLE(a+n*12+i*12+x))>.01))o.normal=Math.max(o.normal,d(1));o.uv=Math.max(o.uv,d(2));o.bone=Math.max(o.bone,d(3));
    for(let z=0;z<4;z++)if(r[a+n*40+i*4+z]!==b[c+n2*40+j*4+z])o.colour=1;}a+=n*44+m*4;c+=n2*44+m*4;}
  return o;}
if(process.argv[1]===fileURLToPath(import.meta.url))import("./pack.mjs").then(({pack})=>{let w=0,s=0,n=0;const bad=[],top={place:0,normal:0,uv:0,bone:0};for(const f of pack().filter(f=>f.path.endsWith(".bin"))){const z=x=>zlib.deflateSync(x,{level:9}).length,q=fold(f.data);if(!q){bad.push(f.path);continue;}n++;w+=z(f.data);s+=z(q);const o=off(f.data,q);for(const k in o)if(o[k]>(top[k]||0))top[k]=o[k];if(o.bone>.003)console.log("  bones or wind out of range:",f.path,o.bone);}
  console.log(`${n} meshes: ${(w/1024).toFixed(0)}K -> ${(s/1024).toFixed(0)}K; moved at most`,top,"no mesh:",bad.join(" ")||"none");});      // not awaited: pack.mjs imports this file
